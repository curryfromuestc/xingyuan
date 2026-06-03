// Out-of-order streaming MAC unit with transaction ids.
//
// Each of a/b/c carries a 4-bit id. The three operands of one transaction share
// an id and may arrive on different cycles. A 16-entry id-indexed table gathers
// operands, the completed triples are issued into the shared elastic datapath,
// results are written back by id, and a round-robin arbiter emits them through a
// registered output stage. Results may leave out-of-order; every id returns
// exactly once (no loss, no duplication).
//
// Per-id flags (set at receipt, held until the result drains, so an id is locked
// for its whole lifetime):
//   ga/gb/gc : operand present       -> a_rdy = ~ga[a_id] backpressures id reuse
//   issued   : triple sent to pipe   -> prevents double issue
//   done     : result written back   -> eligible for output
//
// No combinational valid<-ready path: a_rdy/b_rdy/c_rdy depend only on flag
// registers; out_vld comes from the output skid register. The datapath result
// side is never stalled (dp out_rdy tied high) because the destination entry is
// always reserved; output backpressure is absorbed by the table + skid.
module mac_unit_ooo
  import mac_pkg::*;
#(
  parameter int unsigned PIPE_STAGES = 1
) (
  input  logic            clk,
  input  logic            rst_n,

  input  logic [DW-1:0]   a,
  input  logic [IDW-1:0]  a_id,
  input  logic            a_vld,
  output logic            a_rdy,

  input  logic [DW-1:0]   b,
  input  logic [IDW-1:0]  b_id,
  input  logic            b_vld,
  output logic            b_rdy,

  input  logic [DW-1:0]   c,
  input  logic [IDW-1:0]  c_id,
  input  logic            c_vld,
  output logic            c_rdy,

  output logic [OW-1:0]   out,
  output logic [IDW-1:0]  out_id,
  output logic            out_vld,
  input  logic            out_rdy
);
  // ---- id table -----------------------------------------------------------
  logic [NID-1:0]       ga, gb, gc, issued, done;
  logic [DW-1:0]        da   [NID];
  logic [DW-1:0]        db   [NID];
  logic [DW-1:0]        dc   [NID];
  logic signed [OW-1:0] res  [NID];
  logic [IDW-1:0]       rr_iss, rr_out;

  // ---- input accept (ready depends only on flag regs) ---------------------
  assign a_rdy = ~ga[a_id];
  assign b_rdy = ~gb[b_id];
  assign c_rdy = ~gc[c_id];
  wire a_fire = a_vld & a_rdy;
  wire b_fire = b_vld & b_rdy;
  wire c_fire = c_vld & c_rdy;

  // ---- rotating-priority selection ----------------------------------------
  function automatic logic [IDW:0] rr_pick(input logic [NID-1:0] req,
                                           input logic [IDW-1:0] ptr);
    logic [IDW-1:0] idx;
    for (int k = 0; k < NID; k++) begin
      idx = ptr + IDW'(k);
      if (req[idx]) return {1'b1, idx};
    end
    return {1'b0, {IDW{1'b0}}};
  endfunction

  wire [NID-1:0] iss_req = ga & gb & gc & ~issued;  // gathered, not yet issued
  logic          iss_found, out_found;
  logic [IDW-1:0] iss_sel, out_sel;
  always_comb {iss_found, iss_sel} = rr_pick(iss_req, rr_iss);
  always_comb {out_found, out_sel} = rr_pick(done,    rr_out);

  // ---- shared datapath ----------------------------------------------------
  logic                 dp_in_rdy, dp_out_vld;
  logic signed [OW-1:0] ret_data;
  logic [IDW-1:0]       ret_id;

  // Issue register stage: a skid buffer decouples the round-robin arbiter and
  // the 16:1 operand mux from the arithmetic, so neither the (arbiter+mux) cone
  // nor the datapath alone sits on the critical path. The entry is marked issued
  // when it enters this register. The datapath result side never stalls, so this
  // skid is always drainable (in_rdy high); it only adds one cycle of latency.
  localparam int unsigned ISSW = 3*DW + IDW;
  wire [ISSW-1:0] iss_in   = {iss_sel, dc[iss_sel], db[iss_sel], da[iss_sel]};
  wire            iss_reg_rdy;
  wire [ISSW-1:0] iss_out;
  wire            iss_q_vld;
  skid_buffer #(.W(ISSW)) u_sbi (
    .clk, .rst_n,
    .in_data (iss_in), .in_vld (iss_found), .in_rdy (iss_reg_rdy),
    .out_data (iss_out), .out_vld (iss_q_vld), .out_rdy (dp_in_rdy)
  );
  wire [DW-1:0]  q_a  = iss_out[DW-1:0];
  wire [DW-1:0]  q_b  = iss_out[2*DW-1:DW];
  wire [DW-1:0]  q_c  = iss_out[3*DW-1:2*DW];
  wire [IDW-1:0] q_id = iss_out[ISSW-1:3*DW];

  mac_datapath #(.PIPE_STAGES(PIPE_STAGES)) u_dp (
    .clk, .rst_n,
    .a (q_a), .b (q_b), .c (q_c), .in_id (q_id),
    .in_vld (iss_q_vld), .in_rdy (dp_in_rdy),
    .out_data (ret_data), .out_id (ret_id),
    .out_vld (dp_out_vld), .out_rdy (1'b1)        // result side never stalls
  );
  wire iss_fire = iss_found & iss_reg_rdy;        // entry consumed into issue reg
  wire ret_fire = dp_out_vld;

  // ---- registered output stage (round-robin over completed entries) -------
  wire                    arb_vld  = out_found;
  wire [IDW+OW-1:0]       arb_data = {out_sel, res[out_sel]};
  logic                   arb_rdy;
  skid_buffer #(.W(IDW + OW)) u_sbo (
    .clk, .rst_n,
    .in_data (arb_data), .in_vld (arb_vld), .in_rdy (arb_rdy),
    .out_data ({out_id, out}), .out_vld (out_vld), .out_rdy (out_rdy)
  );
  wire out_fire = arb_vld & arb_rdy;             // entry leaves table into skid

  // ---- table state machine ------------------------------------------------
  integer i;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      ga <= '0; gb <= '0; gc <= '0; issued <= '0; done <= '0;
      rr_iss <= '0; rr_out <= '0;
    end else begin
      if (a_fire) begin da[a_id] <= a; ga[a_id] <= 1'b1; end
      if (b_fire) begin db[b_id] <= b; gb[b_id] <= 1'b1; end
      if (c_fire) begin dc[c_id] <= c; gc[c_id] <= 1'b1; end

      if (iss_fire) begin issued[iss_sel] <= 1'b1; rr_iss <= iss_sel + 1'b1; end
      if (ret_fire) begin res[ret_id] <= ret_data; done[ret_id] <= 1'b1; end

      if (out_fire) begin
        ga[out_sel] <= 1'b0; gb[out_sel] <= 1'b0; gc[out_sel] <= 1'b0;
        issued[out_sel] <= 1'b0; done[out_sel] <= 1'b0;
        rr_out <= out_sel + 1'b1;
      end
    end
  end
endmodule
