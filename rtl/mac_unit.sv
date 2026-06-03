// Basic streaming MAC unit: out = a*b + c, signed.
//
// Three independent valid/ready inputs, one valid/ready output. Each input is
// captured into its own skid buffer, so a channel's ready never waits on the
// other channels (no cross-channel combinational coupling -> no deadlock, and
// the protocol "valid must not wait for ready" is preserved). When all three
// operands are present they are issued together into the elastic datapath; the
// datapath's registered output drives the output channel and holds the result
// under backpressure (no loss, no recompute).
//
// Single transaction outstanding in the join; PIPE_STAGES sets datapath depth.
module mac_unit
  import mac_pkg::*;
#(
  parameter int unsigned PIPE_STAGES = 1
) (
  input  logic            clk,
  input  logic            rst_n,

  input  logic [DW-1:0]   a,
  input  logic            a_vld,
  output logic            a_rdy,

  input  logic [DW-1:0]   b,
  input  logic            b_vld,
  output logic            b_rdy,

  input  logic [DW-1:0]   c,
  input  logic            c_vld,
  output logic            c_rdy,

  output logic [OW-1:0]   out,
  output logic            out_vld,
  input  logic            out_rdy
);
  logic [DW-1:0] qa, qb, qc;
  logic          qa_vld, qb_vld, qc_vld;
  logic          qa_rdy, qb_rdy, qc_rdy;

  skid_buffer #(.W(DW)) sb_a (
    .clk, .rst_n, .in_data(a), .in_vld(a_vld), .in_rdy(a_rdy),
    .out_data(qa), .out_vld(qa_vld), .out_rdy(qa_rdy));
  skid_buffer #(.W(DW)) sb_b (
    .clk, .rst_n, .in_data(b), .in_vld(b_vld), .in_rdy(b_rdy),
    .out_data(qb), .out_vld(qb_vld), .out_rdy(qb_rdy));
  skid_buffer #(.W(DW)) sb_c (
    .clk, .rst_n, .in_data(c), .in_vld(c_vld), .in_rdy(c_rdy),
    .out_data(qc), .out_vld(qc_vld), .out_rdy(qc_rdy));

  // Join: issue when all three operands are buffered and the datapath accepts.
  logic dp_in_vld, dp_in_rdy;
  assign dp_in_vld = qa_vld & qb_vld & qc_vld;
  wire   consume   = dp_in_vld & dp_in_rdy;
  assign qa_rdy    = consume;
  assign qb_rdy    = consume;
  assign qc_rdy    = consume;

  mac_datapath #(.PIPE_STAGES(PIPE_STAGES)) u_dp (
    .clk, .rst_n,
    .a(qa), .b(qb), .c(qc), .in_id('0),
    .in_vld(dp_in_vld), .in_rdy(dp_in_rdy),
    .out_data(out), .out_id(/*unused*/), .out_vld(out_vld), .out_rdy(out_rdy)
  );
endmodule
