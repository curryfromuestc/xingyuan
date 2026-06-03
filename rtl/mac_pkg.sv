// Shared widths for the streaming MAC unit.
// out = a*b + c, signed 8-bit operands.
package mac_pkg;
  localparam int unsigned DW  = 8;            // signed operand width
  localparam int unsigned IDW = 4;            // transaction id width
  localparam int unsigned NID = (1 << IDW);   // number of distinct ids (16)
  localparam int unsigned PW  = 2 * DW;       // product width (16)
  localparam int unsigned OW  = 2 * DW + 1;   // result width (17), bit OW-1 is sign
endpackage
