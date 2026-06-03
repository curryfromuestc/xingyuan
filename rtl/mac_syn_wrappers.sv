// Fixed-PIPE_STAGES wrapper tops for synthesis.
//
// Design Compiler's elaborate step here takes no parameter override, so each
// PPA design point is a thin wrapper that pins PIPE_STAGES. Ports are identical
// to the wrapped module; the wrapper adds no logic.

module mac_basic_p1 import mac_pkg::*; (
  input  logic clk, rst_n,
  input  logic [DW-1:0] a, input logic a_vld, output logic a_rdy,
  input  logic [DW-1:0] b, input logic b_vld, output logic b_rdy,
  input  logic [DW-1:0] c, input logic c_vld, output logic c_rdy,
  output logic [OW-1:0] out, output logic out_vld, input logic out_rdy);
  mac_unit #(.PIPE_STAGES(1)) u (.*);
endmodule

module mac_basic_p2 import mac_pkg::*; (
  input  logic clk, rst_n,
  input  logic [DW-1:0] a, input logic a_vld, output logic a_rdy,
  input  logic [DW-1:0] b, input logic b_vld, output logic b_rdy,
  input  logic [DW-1:0] c, input logic c_vld, output logic c_rdy,
  output logic [OW-1:0] out, output logic out_vld, input logic out_rdy);
  mac_unit #(.PIPE_STAGES(2)) u (.*);
endmodule

module mac_basic_p3 import mac_pkg::*; (
  input  logic clk, rst_n,
  input  logic [DW-1:0] a, input logic a_vld, output logic a_rdy,
  input  logic [DW-1:0] b, input logic b_vld, output logic b_rdy,
  input  logic [DW-1:0] c, input logic c_vld, output logic c_rdy,
  output logic [OW-1:0] out, output logic out_vld, input logic out_rdy);
  mac_unit #(.PIPE_STAGES(3)) u (.*);
endmodule

module mac_ooo_p1 import mac_pkg::*; (
  input  logic clk, rst_n,
  input  logic [DW-1:0] a, input logic [IDW-1:0] a_id, input logic a_vld, output logic a_rdy,
  input  logic [DW-1:0] b, input logic [IDW-1:0] b_id, input logic b_vld, output logic b_rdy,
  input  logic [DW-1:0] c, input logic [IDW-1:0] c_id, input logic c_vld, output logic c_rdy,
  output logic [OW-1:0] out, output logic [IDW-1:0] out_id, output logic out_vld, input logic out_rdy);
  mac_unit_ooo #(.PIPE_STAGES(1)) u (.*);
endmodule

module mac_ooo_p2 import mac_pkg::*; (
  input  logic clk, rst_n,
  input  logic [DW-1:0] a, input logic [IDW-1:0] a_id, input logic a_vld, output logic a_rdy,
  input  logic [DW-1:0] b, input logic [IDW-1:0] b_id, input logic b_vld, output logic b_rdy,
  input  logic [DW-1:0] c, input logic [IDW-1:0] c_id, input logic c_vld, output logic c_rdy,
  output logic [OW-1:0] out, output logic [IDW-1:0] out_id, output logic out_vld, input logic out_rdy);
  mac_unit_ooo #(.PIPE_STAGES(2)) u (.*);
endmodule

module mac_ooo_p3 import mac_pkg::*; (
  input  logic clk, rst_n,
  input  logic [DW-1:0] a, input logic [IDW-1:0] a_id, input logic a_vld, output logic a_rdy,
  input  logic [DW-1:0] b, input logic [IDW-1:0] b_id, input logic b_vld, output logic b_rdy,
  input  logic [DW-1:0] c, input logic [IDW-1:0] c_id, input logic c_vld, output logic c_rdy,
  output logic [OW-1:0] out, output logic [IDW-1:0] out_id, output logic out_vld, input logic out_rdy);
  mac_unit_ooo #(.PIPE_STAGES(3)) u (.*);
endmodule
