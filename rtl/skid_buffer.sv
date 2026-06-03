// One-deep elastic buffer (registered skid stage).
//
// Decouples a valid/ready producer from a consumer:
//   - out_vld / out_data are registered, so they never depend combinationally
//     on out_rdy  (satisfies "valid must not wait for ready");
//   - once asserted, out_vld stays high until a handshake (held under backpressure);
//   - no data is lost or recomputed when out_rdy is low;
//   - full throughput: when full && out_rdy && in_vld it drains and reloads in
//     the same cycle.
// in_rdy may depend on out_rdy (a ready depending on a ready is legal and
// introduces no combinational valid<-ready cycle).
module skid_buffer #(
  parameter int unsigned W = 8
) (
  input  logic         clk,
  input  logic         rst_n,
  // upstream
  input  logic [W-1:0] in_data,
  input  logic         in_vld,
  output logic         in_rdy,
  // downstream
  output logic [W-1:0] out_data,
  output logic         out_vld,
  input  logic         out_rdy
);
  logic         full;
  logic [W-1:0] data;

  assign in_rdy   = ~full | out_rdy;   // accept when empty or draining this cycle
  assign out_vld  = full;
  assign out_data = data;

  wire load = in_vld & in_rdy;         // a new item is captured this cycle

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      full <= 1'b0;
      data <= '0;
    end else begin
      // stays full if reloaded, or if held (not drained); empties only when
      // drained without a reload.
      full <= load | (full & ~out_rdy);
      if (load)
        data <= in_data;
    end
  end
endmodule
