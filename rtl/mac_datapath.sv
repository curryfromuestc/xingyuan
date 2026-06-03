// Parameterized elastic MAC datapath: out = a*b + c  (signed).
//
// Implements a fixed-latency pipeline of PIPE_STAGES register stages wrapped in
// a valid/ready handshake with backpressure:
//   - the whole pipeline advances only when adv = (last stage empty) | out_rdy;
//   - when stalled (out_vld && !out_rdy) every stage register holds, so no datum
//     is dropped or recomputed;
//   - out_vld is a register (never depends combinationally on out_rdy);
//   - in_rdy = adv (a ready may depend on out_rdy; no valid<-ready cycle).
// The transaction id rides alongside the data and is emitted with the result.
//
// PIPE_STAGES selects where the arithmetic is cut. The three configurations are
// functionally identical (all compute a*b+c); they differ only in latency and in
// the length of the worst combinational path:
//   1 : combinational multiply-add, single output register.
//   2 : stage0 = a*b ; stage1 = (+c).
//   3 : the 8x8 multiply is split by b's nibbles into two 8x4 sub-products
//       (stage0), recombined (stage1), then c is added (stage2). Splitting the
//       multiplier is what actually shortens the critical path at 3 stages.
module mac_datapath
  import mac_pkg::*;
#(
  parameter int unsigned PIPE_STAGES = 1
) (
  input  logic                   clk,
  input  logic                   rst_n,
  // input transaction
  input  logic signed [DW-1:0]   a,
  input  logic signed [DW-1:0]   b,
  input  logic signed [DW-1:0]   c,
  input  logic       [IDW-1:0]   in_id,
  input  logic                   in_vld,
  output logic                   in_rdy,
  // output result
  output logic signed [OW-1:0]   out_data,
  output logic       [IDW-1:0]   out_id,
  output logic                   out_vld,
  input  logic                   out_rdy
);
  localparam int unsigned L = PIPE_STAGES;

  // ---- shared handshake / valid+id pipeline -------------------------------
  logic [L-1:0]   vld;
  logic [IDW-1:0] idr [0:L-1];
  logic           adv;

  assign adv     = ~vld[L-1] | out_rdy;   // advance: drain or fill a bubble
  assign in_rdy  = adv;
  assign out_vld = vld[L-1];
  assign out_id  = idr[L-1];

  integer k;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      vld <= '0;
      for (k = 0; k < L; k = k + 1) idr[k] <= '0;
    end else if (adv) begin
      vld[0]  <= in_vld;
      idr[0]  <= in_id;
      for (k = 1; k < L; k = k + 1) begin
        vld[k] <= vld[k-1];
        idr[k] <= idr[k-1];
      end
    end
  end

  // ---- data pipeline (configuration-specific) -----------------------------
  generate
    if (L == 1) begin : g_p1
      logic signed [OW-1:0] r_out;
      always_ff @(posedge clk) if (adv) r_out <= a * b + c;
      assign out_data = r_out;

    end else if (L == 2) begin : g_p2
      logic signed [PW-1:0] r_p;   // a*b
      logic signed [DW-1:0] r_c;   // carried addend
      logic signed [OW-1:0] r_out;
      always_ff @(posedge clk) if (adv) begin
        r_p   <= a * b;            // stage0
        r_c   <= c;
        r_out <= r_p + r_c;        // stage1
      end
      assign out_data = r_out;

    end else begin : g_p3
      // b = 16*bhi + blo, with bhi = signed(b[7:4]) in [-8,7], blo in [0,15].
      wire signed [3:0] bhi = $signed(b[7:4]);
      wire signed [4:0] blo = $signed({1'b0, b[3:0]});
      logic signed [PW-1:0] r_pp_hi, r_pp_lo; // a*bhi, a*blo
      logic signed [DW-1:0] r_c0, r_c1;
      logic signed [PW-1:0] r_p;
      logic signed [OW-1:0] r_out;
      always_ff @(posedge clk) if (adv) begin
        r_pp_hi <= a * bhi;                    // stage0: two narrow multiplies
        r_pp_lo <= a * blo;
        r_c0    <= c;
        r_p     <= (r_pp_hi <<< 4) + r_pp_lo;  // stage1: recombine to a*b
        r_c1    <= r_c0;
        r_out   <= r_p + r_c1;                 // stage2: add c
      end
      assign out_data = r_out;
    end
  endgenerate
endmodule
