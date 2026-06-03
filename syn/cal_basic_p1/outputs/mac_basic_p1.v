/////////////////////////////////////////////////////////////
// Created by: Synopsys DC Ultra(TM) in wire load mode
// Version   : O-2018.06-SP1
// Date      : Wed Jun  3 02:11:31 2026
/////////////////////////////////////////////////////////////


module mac_basic_p1 ( clk, rst_n, a, a_vld, a_rdy, b, b_vld, b_rdy, c, c_vld, 
        c_rdy, out, out_vld, out_rdy );
  input [7:0] a;
  input [7:0] b;
  input [7:0] c;
  output [16:0] out;
  input clk, rst_n, a_vld, b_vld, c_vld, out_rdy;
  output a_rdy, b_rdy, c_rdy, out_vld;
  wire   u_qc_vld, u_qb_vld, u_qa_vld, u_sb_a_N1, u_u_dp_N19, u_u_dp_N18,
         u_sb_c_N1, u_sb_b_N1, n58, n59, n60, n61, n62, n63, n64, n65, n66,
         n67, n68, n69, n70, n71, n72, n73, n74, n75, n76, n77, n78, n79, n80,
         n81, n82, DP_OP_3J1_122_166_n270, DP_OP_3J1_122_166_n269,
         DP_OP_3J1_122_166_n268, DP_OP_3J1_122_166_n267,
         DP_OP_3J1_122_166_n254, DP_OP_3J1_122_166_n253,
         DP_OP_3J1_122_166_n252, DP_OP_3J1_122_166_n251,
         DP_OP_3J1_122_166_n250, DP_OP_3J1_122_166_n249,
         DP_OP_3J1_122_166_n248, DP_OP_3J1_122_166_n247,
         DP_OP_3J1_122_166_n245, DP_OP_3J1_122_166_n244,
         DP_OP_3J1_122_166_n243, DP_OP_3J1_122_166_n242,
         DP_OP_3J1_122_166_n241, DP_OP_3J1_122_166_n240,
         DP_OP_3J1_122_166_n239, DP_OP_3J1_122_166_n238,
         DP_OP_3J1_122_166_n236, DP_OP_3J1_122_166_n235,
         DP_OP_3J1_122_166_n234, DP_OP_3J1_122_166_n233,
         DP_OP_3J1_122_166_n232, DP_OP_3J1_122_166_n231,
         DP_OP_3J1_122_166_n230, DP_OP_3J1_122_166_n229,
         DP_OP_3J1_122_166_n227, DP_OP_3J1_122_166_n226,
         DP_OP_3J1_122_166_n225, DP_OP_3J1_122_166_n224,
         DP_OP_3J1_122_166_n223, DP_OP_3J1_122_166_n222,
         DP_OP_3J1_122_166_n221, DP_OP_3J1_122_166_n191,
         DP_OP_3J1_122_166_n189, DP_OP_3J1_122_166_n188,
         DP_OP_3J1_122_166_n187, DP_OP_3J1_122_166_n186,
         DP_OP_3J1_122_166_n185, DP_OP_3J1_122_166_n184,
         DP_OP_3J1_122_166_n183, DP_OP_3J1_122_166_n181,
         DP_OP_3J1_122_166_n179, DP_OP_3J1_122_166_n178,
         DP_OP_3J1_122_166_n177, DP_OP_3J1_122_166_n176,
         DP_OP_3J1_122_166_n175, DP_OP_3J1_122_166_n174,
         DP_OP_3J1_122_166_n173, DP_OP_3J1_122_166_n171,
         DP_OP_3J1_122_166_n169, DP_OP_3J1_122_166_n168,
         DP_OP_3J1_122_166_n167, DP_OP_3J1_122_166_n166,
         DP_OP_3J1_122_166_n165, DP_OP_3J1_122_166_n164,
         DP_OP_3J1_122_166_n163, DP_OP_3J1_122_166_n161,
         DP_OP_3J1_122_166_n159, DP_OP_3J1_122_166_n158,
         DP_OP_3J1_122_166_n157, DP_OP_3J1_122_166_n156,
         DP_OP_3J1_122_166_n155, DP_OP_3J1_122_166_n154,
         DP_OP_3J1_122_166_n153, DP_OP_3J1_122_166_n105, n84, n85, n86, n87,
         n88, n89, n90, n91, n92, n93, n94, n95, n96, n97, n98, n99, n100,
         n101, n102, n103, n104, n105, n106, n107, n108, n109, n110, n111,
         n112, n113, n114, n115, n116, n117, n118, n119, n120, n121, n122,
         n123, n124, n125, n126, n127, n128, n129, n130, n131, n132, n135,
         n137, n138, n139, n140, n141, n142, n143, n144, n145, n146, n147,
         n148, n149, n150, n151, n152, n153, n154, n155, n156, n157, n158,
         n159, n160, n161, n162, n163, n164, n165, n166, n167, n168, n169,
         n170, n171, n172, n173, n174, n175, n176, n177, n178, n179, n180,
         n181, n182, n183, n184, n185, n186, n187, n188, n189, n190, n191,
         n192, n193, n194, n195, n196, n197, n198, n199, n200, n201, n202,
         n203, n204, n205, n206, n207, n208, n209, n210, n211, n212, n213,
         n214, n215, n216, n217, n218, n219, n220, n221, n222, n223, n224,
         n225, n226, n227, n228, n229, n230, n231, n232, n233, n234, n235,
         n236, n237, n238, n239, n240, n241, n242, n243, n244, n245, n246,
         n247, n248, n249, n250, n251, n252, n253, n254, n255, n256, n257,
         n258, n259, n260, n261, n262, n263, n264, n265, n266, n267, n268,
         n269, n270, n271, n272, n273, n274, n275, n276, n277, n278, n279,
         n280, n281, n282, n283, n284, n285, n286, n287, n288, n289, n290,
         n291, n292, n293, n294, n295, n296, n297, n298, n299, n300, n301,
         n302, n303, n304, n305, n306, n307, n308, n309, n310, n311, n312,
         n313, n315, n316, n317, n318, n319, n320, n321, n322, n323, n324,
         n325, n326, n327, n328, n329, n330, n331, n332, n333, n334, n335,
         n336;
  wire   [7:0] u_qc;
  wire   [7:0] u_qb;
  wire   [7:0] u_qa;

  FD2 u_sb_b_full_reg ( .D(u_sb_b_N1), .CP(clk), .CD(rst_n), .Q(u_qb_vld) );
  FD2 u_sb_c_full_reg ( .D(u_sb_c_N1), .CP(clk), .CD(rst_n), .Q(u_qc_vld) );
  FD2 u_sb_c_data_reg_0_ ( .D(n82), .CP(clk), .CD(rst_n), .Q(u_qc[0]) );
  FD2 u_sb_c_data_reg_7_ ( .D(n81), .CP(clk), .CD(rst_n), .Q(u_qc[7]), .QN(n91) );
  FD2 u_sb_c_data_reg_6_ ( .D(n80), .CP(clk), .CD(rst_n), .Q(u_qc[6]) );
  FD2 u_sb_c_data_reg_5_ ( .D(n79), .CP(clk), .CD(rst_n), .Q(u_qc[5]) );
  FD2 u_sb_c_data_reg_4_ ( .D(n78), .CP(clk), .CD(rst_n), .Q(u_qc[4]) );
  FD2 u_sb_c_data_reg_3_ ( .D(n77), .CP(clk), .CD(rst_n), .Q(u_qc[3]) );
  FD2 u_sb_c_data_reg_2_ ( .D(n76), .CP(clk), .CD(rst_n), .Q(u_qc[2]) );
  FD2 u_sb_a_full_reg ( .D(u_sb_a_N1), .CP(clk), .CD(rst_n), .Q(u_qa_vld) );
  FD2 u_sb_b_data_reg_7_ ( .D(n59), .CP(clk), .CD(rst_n), .Q(u_qb[7]), .QN(n88) );
  FD2P u_sb_b_data_reg_3_ ( .D(n63), .CP(clk), .CD(rst_n), .Q(u_qb[3]), .QN(
        n145) );
  FD2P u_sb_a_data_reg_2_ ( .D(n68), .CP(clk), .CD(rst_n), .Q(u_qa[2]) );
  FD2P u_sb_a_data_reg_1_ ( .D(n67), .CP(clk), .CD(rst_n), .Q(u_qa[1]) );
  FD2P u_sb_b_data_reg_6_ ( .D(n60), .CP(clk), .CD(rst_n), .Q(u_qb[6]) );
  FD2P u_sb_a_data_reg_5_ ( .D(n71), .CP(clk), .CD(rst_n), .Q(u_qa[5]) );
  FD2P u_sb_a_data_reg_7_ ( .D(n73), .CP(clk), .CD(rst_n), .Q(u_qa[7]) );
  FD2P u_sb_a_data_reg_4_ ( .D(n70), .CP(clk), .CD(rst_n), .Q(u_qa[4]) );
  FD2P u_sb_b_data_reg_2_ ( .D(n64), .CP(clk), .CD(rst_n), .Q(u_qb[2]) );
  FD2P u_sb_a_data_reg_6_ ( .D(n72), .CP(clk), .CD(rst_n), .Q(u_qa[6]) );
  FD2P u_sb_b_data_reg_0_ ( .D(n66), .CP(clk), .CD(rst_n), .Q(u_qb[0]), .QN(
        n135) );
  FD2P u_sb_a_data_reg_0_ ( .D(n74), .CP(clk), .CD(rst_n), .Q(u_qa[0]) );
  FD2P u_sb_a_data_reg_3_ ( .D(n69), .CP(clk), .CD(rst_n), .Q(u_qa[3]) );
  FDS2L u_u_dp_g_p1_r_out_reg_1_ ( .CR(1'b1), .D(u_u_dp_N18), .LD(n336), .CP(
        clk), .Q(out[1]) );
  FDS2L u_u_dp_g_p1_r_out_reg_2_ ( .CR(1'b1), .D(u_u_dp_N19), .LD(n336), .CP(
        clk), .Q(out[2]) );
  MUX21LP DP_OP_3J1_122_166_U209 ( .A(n334), .B(n333), .S(
        DP_OP_3J1_122_166_n183), .Z(DP_OP_3J1_122_166_n247) );
  MUX21L DP_OP_3J1_122_166_U217 ( .A(n334), .B(n333), .S(
        DP_OP_3J1_122_166_n187), .Z(DP_OP_3J1_122_166_n251) );
  MUX21L DP_OP_3J1_122_166_U201 ( .A(n332), .B(DP_OP_3J1_122_166_n269), .S(
        DP_OP_3J1_122_166_n179), .Z(DP_OP_3J1_122_166_n244) );
  MUX21L DP_OP_3J1_122_166_U199 ( .A(n332), .B(DP_OP_3J1_122_166_n269), .S(
        DP_OP_3J1_122_166_n178), .Z(DP_OP_3J1_122_166_n243) );
  MUX21L DP_OP_3J1_122_166_U195 ( .A(n332), .B(DP_OP_3J1_122_166_n269), .S(
        DP_OP_3J1_122_166_n176), .Z(DP_OP_3J1_122_166_n241) );
  MUX21L DP_OP_3J1_122_166_U181 ( .A(n331), .B(DP_OP_3J1_122_166_n268), .S(
        DP_OP_3J1_122_166_n169), .Z(DP_OP_3J1_122_166_n235) );
  MUX21L DP_OP_3J1_122_166_U175 ( .A(n331), .B(DP_OP_3J1_122_166_n268), .S(
        DP_OP_3J1_122_166_n166), .Z(DP_OP_3J1_122_166_n232) );
  MUX21L DP_OP_3J1_122_166_U171 ( .A(n331), .B(DP_OP_3J1_122_166_n268), .S(
        DP_OP_3J1_122_166_n164), .Z(DP_OP_3J1_122_166_n230) );
  MUX21L DP_OP_3J1_122_166_U163 ( .A(n330), .B(DP_OP_3J1_122_166_n267), .S(
        DP_OP_3J1_122_166_n161), .Z(DP_OP_3J1_122_166_n227) );
  MUX21L DP_OP_3J1_122_166_U161 ( .A(n330), .B(DP_OP_3J1_122_166_n267), .S(
        DP_OP_3J1_122_166_n159), .Z(DP_OP_3J1_122_166_n226) );
  MUX21L DP_OP_3J1_122_166_U159 ( .A(n330), .B(DP_OP_3J1_122_166_n267), .S(
        DP_OP_3J1_122_166_n158), .Z(DP_OP_3J1_122_166_n225) );
  MUX21L DP_OP_3J1_122_166_U157 ( .A(n330), .B(DP_OP_3J1_122_166_n267), .S(
        DP_OP_3J1_122_166_n157), .Z(DP_OP_3J1_122_166_n224) );
  MUX21L DP_OP_3J1_122_166_U155 ( .A(n330), .B(DP_OP_3J1_122_166_n267), .S(
        DP_OP_3J1_122_166_n156), .Z(DP_OP_3J1_122_166_n223) );
  MUX21L DP_OP_3J1_122_166_U153 ( .A(n330), .B(DP_OP_3J1_122_166_n267), .S(
        DP_OP_3J1_122_166_n155), .Z(DP_OP_3J1_122_166_n222) );
  MUX21L DP_OP_3J1_122_166_U151 ( .A(n330), .B(DP_OP_3J1_122_166_n267), .S(
        DP_OP_3J1_122_166_n154), .Z(DP_OP_3J1_122_166_n221) );
  MUX21L DP_OP_3J1_122_166_U149 ( .A(n330), .B(DP_OP_3J1_122_166_n267), .S(
        DP_OP_3J1_122_166_n153), .Z(DP_OP_3J1_122_166_n105) );
  FD1 u_u_dp_g_p1_r_out_reg_0_ ( .D(n329), .CP(clk), .QN(out[0]) );
  FD1 u_u_dp_g_p1_r_out_reg_3_ ( .D(n328), .CP(clk), .QN(out[3]) );
  FD1 u_u_dp_g_p1_r_out_reg_4_ ( .D(n327), .CP(clk), .QN(out[4]) );
  FD1 u_u_dp_g_p1_r_out_reg_5_ ( .D(n326), .CP(clk), .QN(out[5]) );
  FD1 u_u_dp_g_p1_r_out_reg_7_ ( .D(n325), .CP(clk), .QN(out[7]) );
  FD1 u_u_dp_g_p1_r_out_reg_6_ ( .D(n324), .CP(clk), .QN(out[6]) );
  FD1 u_u_dp_g_p1_r_out_reg_14_ ( .D(n323), .CP(clk), .QN(out[14]) );
  FD1 u_u_dp_g_p1_r_out_reg_9_ ( .D(n322), .CP(clk), .QN(out[9]) );
  FD1 u_u_dp_g_p1_r_out_reg_16_ ( .D(n321), .CP(clk), .QN(out[16]) );
  FD1 u_u_dp_g_p1_r_out_reg_15_ ( .D(n320), .CP(clk), .QN(out[15]) );
  FD1 u_u_dp_g_p1_r_out_reg_13_ ( .D(n319), .CP(clk), .QN(out[13]) );
  FD1 u_u_dp_g_p1_r_out_reg_10_ ( .D(n318), .CP(clk), .QN(out[10]) );
  FD1 u_u_dp_g_p1_r_out_reg_11_ ( .D(n317), .CP(clk), .QN(out[11]) );
  FD1 u_u_dp_g_p1_r_out_reg_8_ ( .D(n316), .CP(clk), .QN(out[8]) );
  FD1 u_u_dp_g_p1_r_out_reg_12_ ( .D(n315), .CP(clk), .QN(out[12]) );
  FD3 u_u_dp_vld_reg_0_ ( .D(n58), .CP(clk), .CD(rst_n), .SD(1'b1), .Q(out_vld) );
  FD2P u_sb_b_data_reg_5_ ( .D(n61), .CP(clk), .CD(rst_n), .Q(n335) );
  FD2P u_sb_b_data_reg_1_ ( .D(n65), .CP(clk), .CD(rst_n), .Q(u_qb[1]), .QN(
        DP_OP_3J1_122_166_n270) );
  MUX21LP DP_OP_3J1_122_166_U223 ( .A(n334), .B(n333), .S(
        DP_OP_3J1_122_166_n191), .Z(DP_OP_3J1_122_166_n254) );
  MUX21L DP_OP_3J1_122_166_U219 ( .A(n151), .B(n121), .S(
        DP_OP_3J1_122_166_n188), .Z(DP_OP_3J1_122_166_n252) );
  FD2 u_sb_b_data_reg_4_ ( .D(n62), .CP(clk), .CD(rst_n), .Q(u_qb[4]), .QN(
        n147) );
  MUX21L DP_OP_3J1_122_166_U193 ( .A(n332), .B(DP_OP_3J1_122_166_n269), .S(
        DP_OP_3J1_122_166_n175), .Z(DP_OP_3J1_122_166_n240) );
  MUX21L DP_OP_3J1_122_166_U215 ( .A(n334), .B(n333), .S(
        DP_OP_3J1_122_166_n186), .Z(DP_OP_3J1_122_166_n250) );
  MUX21L DP_OP_3J1_122_166_U213 ( .A(n334), .B(n333), .S(
        DP_OP_3J1_122_166_n185), .Z(DP_OP_3J1_122_166_n249) );
  MUX21L DP_OP_3J1_122_166_U211 ( .A(n334), .B(n333), .S(
        DP_OP_3J1_122_166_n184), .Z(DP_OP_3J1_122_166_n248) );
  MUX21L DP_OP_3J1_122_166_U179 ( .A(n331), .B(DP_OP_3J1_122_166_n268), .S(
        DP_OP_3J1_122_166_n168), .Z(DP_OP_3J1_122_166_n234) );
  MUX21L DP_OP_3J1_122_166_U169 ( .A(n331), .B(DP_OP_3J1_122_166_n268), .S(
        DP_OP_3J1_122_166_n163), .Z(DP_OP_3J1_122_166_n229) );
  MUX21L DP_OP_3J1_122_166_U183 ( .A(n331), .B(DP_OP_3J1_122_166_n268), .S(
        DP_OP_3J1_122_166_n171), .Z(DP_OP_3J1_122_166_n236) );
  MUX21L DP_OP_3J1_122_166_U197 ( .A(n332), .B(DP_OP_3J1_122_166_n269), .S(
        DP_OP_3J1_122_166_n177), .Z(DP_OP_3J1_122_166_n242) );
  MUX21L DP_OP_3J1_122_166_U177 ( .A(n331), .B(DP_OP_3J1_122_166_n268), .S(
        DP_OP_3J1_122_166_n167), .Z(DP_OP_3J1_122_166_n233) );
  MUX21L DP_OP_3J1_122_166_U191 ( .A(n332), .B(DP_OP_3J1_122_166_n269), .S(
        DP_OP_3J1_122_166_n174), .Z(DP_OP_3J1_122_166_n239) );
  MUX21L DP_OP_3J1_122_166_U173 ( .A(n331), .B(DP_OP_3J1_122_166_n268), .S(
        DP_OP_3J1_122_166_n165), .Z(DP_OP_3J1_122_166_n231) );
  FD2 u_sb_c_data_reg_1_ ( .D(n75), .CP(clk), .CD(rst_n), .Q(u_qc[1]) );
  MUX21L DP_OP_3J1_122_166_U189 ( .A(n332), .B(DP_OP_3J1_122_166_n269), .S(
        DP_OP_3J1_122_166_n173), .Z(DP_OP_3J1_122_166_n238) );
  MUX21L DP_OP_3J1_122_166_U221 ( .A(n334), .B(n333), .S(
        DP_OP_3J1_122_166_n189), .Z(DP_OP_3J1_122_166_n253) );
  MUX21L DP_OP_3J1_122_166_U203 ( .A(n332), .B(DP_OP_3J1_122_166_n269), .S(
        DP_OP_3J1_122_166_n181), .Z(DP_OP_3J1_122_166_n245) );
  MUX21H U90 ( .A(n206), .B(n205), .S(n272), .Z(n97) );
  EN U91 ( .A(n222), .B(n224), .Z(n226) );
  ND2 U92 ( .A(u_qc_vld), .B(n308), .Z(c_rdy) );
  IVDA U93 ( .A(DP_OP_3J1_122_166_n254), .Z(n85) );
  MUX21L U94 ( .A(n205), .B(n206), .S(n162), .Z(n119) );
  EO U95 ( .A(n221), .B(n220), .Z(n224) );
  EO U96 ( .A(n214), .B(n213), .Z(n218) );
  EO U97 ( .A(n127), .B(n214), .Z(n217) );
  ND2 U98 ( .A(n204), .B(n336), .Z(n115) );
  EO U99 ( .A(n212), .B(n211), .Z(n214) );
  MUX21L U100 ( .A(n105), .B(n191), .S(n270), .Z(n205) );
  MUX21L U101 ( .A(n105), .B(n191), .S(n269), .Z(n206) );
  MUX21L U102 ( .A(n172), .B(n171), .S(n215), .Z(n157) );
  MUX21L U103 ( .A(n172), .B(n171), .S(n213), .Z(n184) );
  IVDA U104 ( .A(n208), .Z(n86) );
  B2I U105 ( .A(n306), .Z2(n336) );
  ND2 U106 ( .A(n212), .B(n211), .Z(n171) );
  FA1A U107 ( .A(n181), .B(n180), .CI(n179), .CO(n141), .S(n208) );
  FA1A U108 ( .A(n193), .B(DP_OP_3J1_122_166_n235), .CI(n192), .CO(n263), .S(
        n278) );
  EN U109 ( .A(n230), .B(n229), .Z(n204) );
  ND2 U110 ( .A(out_vld), .B(n163), .Z(n306) );
  FA1AP U111 ( .A(n187), .B(n186), .CI(n185), .CO(n207), .S(n268) );
  FA1A U112 ( .A(DP_OP_3J1_122_166_n248), .B(u_qc[6]), .CI(
        DP_OP_3J1_122_166_n241), .CO(n186), .S(n189) );
  AO7 U113 ( .A(n138), .B(n175), .C(n140), .Z(n155) );
  NR2 U114 ( .A(n288), .B(n287), .Z(n156) );
  ND2 U115 ( .A(n138), .B(n175), .Z(n154) );
  IVDA U116 ( .A(DP_OP_3J1_122_166_n231), .Z(n84) );
  IVA U117 ( .A(n153), .Z(n167) );
  ND2 U118 ( .A(n94), .B(n90), .Z(DP_OP_3J1_122_166_n171) );
  IVDA U119 ( .A(n298), .Z(n297) );
  FA1A U120 ( .A(n168), .B(n91), .CI(DP_OP_3J1_122_166_n239), .CO(n175), .S(
        n173) );
  MUX21L U121 ( .A(n158), .B(n332), .S(u_qa[7]), .Z(n153) );
  IVDA U122 ( .A(n299), .Y(n94), .Z(n161) );
  B2I U123 ( .A(n237), .Z2(n330) );
  ND2 U124 ( .A(u_qb[6]), .B(n236), .Z(n106) );
  IVDAP U125 ( .A(u_qa[0]), .Y(n89), .Z(n90) );
  IVDA U126 ( .A(u_qb[1]), .Y(n121), .Z(n152) );
  ND2 U127 ( .A(n311), .B(u_qb[1]), .Z(n159) );
  IVDA U128 ( .A(n303), .Y(n87) );
  MUX21LP U129 ( .A(n128), .B(n142), .S(n250), .Z(n216) );
  ND2 U130 ( .A(n263), .B(n129), .Z(n269) );
  IVDA U131 ( .A(u_qb[3]), .Y(n93), .Z(n310) );
  EO3P U132 ( .A(n176), .B(n175), .C(n174), .Z(n95) );
  FA1AP U133 ( .A(DP_OP_3J1_122_166_n224), .B(n84), .CI(n139), .S(n138) );
  NR2P U134 ( .A(n268), .B(n267), .Z(n105) );
  IVA U135 ( .A(n275), .Z(n276) );
  EO U136 ( .A(n162), .B(n265), .Z(n266) );
  ND2 U137 ( .A(n112), .B(n119), .Z(n111) );
  IVA U138 ( .A(n117), .Z(n112) );
  EO U139 ( .A(n259), .B(n258), .Z(n260) );
  MUX21L U140 ( .A(n245), .B(n244), .S(n257), .Z(n247) );
  MUX21L U141 ( .A(n245), .B(n244), .S(n259), .Z(n246) );
  EO U142 ( .A(n257), .B(n258), .Z(n261) );
  IVA U143 ( .A(n115), .Z(n109) );
  EO U144 ( .A(n271), .B(n270), .Z(n273) );
  MUX21L U145 ( .A(n243), .B(n242), .S(n240), .Z(n257) );
  IVA U146 ( .A(n204), .Z(n118) );
  MUX21L U147 ( .A(n243), .B(n242), .S(n241), .Z(n259) );
  EN U148 ( .A(n240), .B(n231), .Z(n233) );
  EN U149 ( .A(n280), .B(n279), .Z(n281) );
  EN U150 ( .A(n241), .B(n231), .Z(n232) );
  EO U151 ( .A(n271), .B(n269), .Z(n274) );
  EN U152 ( .A(n268), .B(n99), .Z(n271) );
  EN U153 ( .A(n120), .B(n282), .Z(n284) );
  ND2 U154 ( .A(n288), .B(n287), .Z(n200) );
  EO U155 ( .A(n239), .B(n238), .Z(n231) );
  FA1A U156 ( .A(DP_OP_3J1_122_166_n252), .B(u_qc[2]), .CI(
        DP_OP_3J1_122_166_n245), .S(n143) );
  ND2 U157 ( .A(DP_OP_3J1_122_166_n253), .B(u_qc[1]), .Z(n198) );
  IVA U158 ( .A(DP_OP_3J1_122_166_n229), .Z(n203) );
  IVA U159 ( .A(DP_OP_3J1_122_166_n105), .Z(n238) );
  ND2 U160 ( .A(b_vld), .B(b_rdy), .Z(n312) );
  ND2 U161 ( .A(a_vld), .B(a_rdy), .Z(n309) );
  ND2 U162 ( .A(c_vld), .B(c_rdy), .Z(n313) );
  IVA U163 ( .A(DP_OP_3J1_122_166_n267), .Z(n235) );
  IVDAP U164 ( .A(n301), .Z(n300) );
  IVA U165 ( .A(n147), .Z(n148) );
  IVAP U166 ( .A(n145), .Z(n146) );
  EO U167 ( .A(n95), .B(n141), .Z(n251) );
  EO U168 ( .A(n150), .B(n251), .Z(n253) );
  EO U169 ( .A(n251), .B(n137), .Z(n254) );
  AO5 U170 ( .A(n92), .B(n295), .C(n294), .Z(n96) );
  MUX21H U171 ( .A(n206), .B(n205), .S(n272), .Z(n144) );
  MUX21LP U172 ( .A(n201), .B(n100), .S(n219), .Z(n98) );
  MUX21LP U173 ( .A(n205), .B(n206), .S(n162), .Z(n219) );
  MUX21L U174 ( .A(n116), .B(n114), .S(n201), .Z(n113) );
  FA1A U175 ( .A(n189), .B(n190), .CI(n188), .CO(n267), .S(n264) );
  ND2 U176 ( .A(n268), .B(n99), .Z(n191) );
  ND3 U177 ( .A(n100), .B(n109), .C(n119), .Z(n108) );
  OR2P U178 ( .A(n100), .B(n111), .Z(n110) );
  MUX21LP U179 ( .A(n201), .B(n100), .S(n219), .Z(n149) );
  MUX21LP U180 ( .A(n184), .B(n157), .S(n216), .Z(n100) );
  B4IP U181 ( .A(u_qb[0]), .Z(n303) );
  MUX21L U182 ( .A(n156), .B(n200), .S(n290), .Z(n285) );
  MUX21LP U183 ( .A(n104), .B(n103), .S(n280), .Z(n162) );
  MUX21L U184 ( .A(n102), .B(n101), .S(n285), .Z(n280) );
  OR2P U185 ( .A(n282), .B(n283), .Z(n101) );
  AN2P U186 ( .A(n282), .B(n120), .Z(n102) );
  AN2P U187 ( .A(n277), .B(n278), .Z(n103) );
  OR2P U188 ( .A(n277), .B(n278), .Z(n104) );
  NR2P U189 ( .A(n264), .B(n263), .Z(n270) );
  ND2P U190 ( .A(u_qb[7]), .B(n106), .Z(DP_OP_3J1_122_166_n267) );
  ND4P U191 ( .A(n113), .B(n110), .C(n108), .D(n107), .Z(n315) );
  OR2P U192 ( .A(n336), .B(out[12]), .Z(n107) );
  NR2P U193 ( .A(n119), .B(n115), .Z(n114) );
  NR2P U194 ( .A(n119), .B(n117), .Z(n116) );
  ND2P U195 ( .A(n336), .B(n118), .Z(n117) );
  MUX21LP U196 ( .A(n184), .B(n157), .S(n223), .Z(n201) );
  FA1A U197 ( .A(n125), .B(DP_OP_3J1_122_166_n236), .CI(n194), .S(n120) );
  MUX21LP U198 ( .A(n123), .B(n124), .S(n119), .Z(n122) );
  MUX21H U199 ( .A(n217), .B(n218), .S(n132), .Z(n123) );
  MUX21H U200 ( .A(n217), .B(n218), .S(n131), .Z(n124) );
  FA1A U201 ( .A(n189), .B(n190), .CI(n188), .CO(n99), .S(n129) );
  AO6 U202 ( .A(n146), .B(n148), .C(n165), .Z(n125) );
  MUX21L U203 ( .A(n183), .B(n182), .S(n252), .Z(n223) );
  MUX21L U204 ( .A(n247), .B(n246), .S(n149), .Z(n126) );
  MUX21L U205 ( .A(n247), .B(n246), .S(n149), .Z(n248) );
  NR2 U206 ( .A(n220), .B(n221), .Z(n127) );
  FA1A U207 ( .A(DP_OP_3J1_122_166_n236), .B(n125), .CI(n194), .CO(n277), .S(
        n283) );
  NR2P U208 ( .A(n249), .B(n95), .Z(n128) );
  ENP U209 ( .A(u_qb[1]), .B(u_qb[2]), .Z(n130) );
  IVDA U210 ( .A(n216), .Y(n131), .Z(n222) );
  FA1P U211 ( .A(DP_OP_3J1_122_166_n226), .B(DP_OP_3J1_122_166_n233), .CI(n177), .CO(n179), .S(n185) );
  IVDA U212 ( .A(n250), .Z(n137) );
  FA1A U213 ( .A(n181), .B(n180), .CI(n179), .CO(n249), .S(n178) );
  IVDA U214 ( .A(n174), .Z(n140) );
  ND2 U215 ( .A(n141), .B(n95), .Z(n142) );
  ND2 U216 ( .A(n249), .B(n95), .Z(n182) );
  FA1A U217 ( .A(DP_OP_3J1_122_166_n252), .B(u_qc[2]), .CI(
        DP_OP_3J1_122_166_n245), .CO(n288), .S(n294) );
  AO7P U218 ( .A(n148), .B(n310), .C(n165), .Z(n166) );
  EN U219 ( .A(n129), .B(n263), .Z(n265) );
  B2I U220 ( .A(DP_OP_3J1_122_166_n270), .Z2(n333) );
  NR2 U221 ( .A(n86), .B(n207), .Z(n150) );
  MUX21L U222 ( .A(u_qa[2]), .B(u_qa[1]), .S(n299), .Z(DP_OP_3J1_122_166_n168)
         );
  MUX21L U223 ( .A(u_qa[3]), .B(u_qa[2]), .S(n299), .Z(DP_OP_3J1_122_166_n167)
         );
  MUX21L U224 ( .A(u_qa[6]), .B(u_qa[5]), .S(n299), .Z(DP_OP_3J1_122_166_n164)
         );
  B2I U225 ( .A(n302), .Z2(n151) );
  IVDAP U226 ( .A(n335), .Y(n165), .Z(n236) );
  IVDA U227 ( .A(DP_OP_3J1_122_166_n238), .Y(n139) );
  IVP U228 ( .A(n195), .Z(DP_OP_3J1_122_166_n268) );
  ND2P U229 ( .A(n155), .B(n154), .Z(n220) );
  AO7P U230 ( .A(n311), .B(n152), .C(n93), .Z(n164) );
  MUX21L U231 ( .A(n197), .B(n196), .S(DP_OP_3J1_122_166_n254), .Z(n305) );
  AO5P U232 ( .A(n92), .B(n295), .C(n294), .Z(n290) );
  MUX21LP U233 ( .A(n199), .B(n198), .S(n305), .Z(n295) );
  NR2P U234 ( .A(n178), .B(n207), .Z(n252) );
  NR2P U235 ( .A(n249), .B(n95), .Z(n183) );
  NR2P U236 ( .A(n220), .B(n221), .Z(n215) );
  ND2P U237 ( .A(n220), .B(n221), .Z(n213) );
  MUX21L U238 ( .A(u_qa[5]), .B(u_qa[4]), .S(n299), .Z(DP_OP_3J1_122_166_n165)
         );
  ENP U239 ( .A(u_qb[4]), .B(u_qb[3]), .Z(n299) );
  IVA U240 ( .A(n162), .Z(n272) );
  B2I U241 ( .A(DP_OP_3J1_122_166_n269), .Z1(n92), .Z2(n158) );
  EO U242 ( .A(n143), .B(n158), .Z(n296) );
  ND2P U243 ( .A(n159), .B(n310), .Z(DP_OP_3J1_122_166_n269) );
  ENP U244 ( .A(n160), .B(n224), .Z(n225) );
  IVDA U245 ( .A(n223), .Y(n132), .Z(n160) );
  MUX21L U246 ( .A(u_qa[4]), .B(u_qa[3]), .S(n299), .Z(DP_OP_3J1_122_166_n166)
         );
  MUX21LP U247 ( .A(out[9]), .B(n255), .S(n336), .Z(n322) );
  MUX21LP U248 ( .A(out[10]), .B(n227), .S(n336), .Z(n318) );
  MUX21LP U249 ( .A(out[13]), .B(n234), .S(n336), .Z(n319) );
  MUX21LP U250 ( .A(out[14]), .B(n262), .S(n336), .Z(n323) );
  MUX21L U251 ( .A(n254), .B(n253), .S(n97), .Z(n255) );
  MUX21L U252 ( .A(n226), .B(n225), .S(n97), .Z(n227) );
  MUX21LP U253 ( .A(out[11]), .B(n122), .S(n336), .Z(n317) );
  MUX21LP U254 ( .A(out[16]), .B(n126), .S(n336), .Z(n321) );
  MUX21LP U255 ( .A(out[15]), .B(n248), .S(n336), .Z(n320) );
  MUX21L U256 ( .A(n233), .B(n232), .S(n98), .Z(n234) );
  IVP U258 ( .A(out_rdy), .Z(n163) );
  B2I U259 ( .A(u_qb[2]), .Z2(n311) );
  B2IP U260 ( .A(n164), .Z2(n332) );
  AO6 U261 ( .A(n146), .B(n148), .C(n165), .Z(n195) );
  B2IP U262 ( .A(n166), .Z2(n331) );
  FA1AP U263 ( .A(DP_OP_3J1_122_166_n230), .B(DP_OP_3J1_122_166_n238), .CI(
        n167), .CO(n202), .S(n170) );
  NR2 U264 ( .A(n212), .B(n211), .Z(n172) );
  FA1AP U265 ( .A(DP_OP_3J1_122_166_n224), .B(DP_OP_3J1_122_166_n231), .CI(
        n139), .CO(n169), .S(n176) );
  ND2P U266 ( .A(DP_OP_3J1_122_166_n270), .B(u_qb[0]), .Z(n302) );
  MUX21H U267 ( .A(DP_OP_3J1_122_166_n270), .B(n302), .S(u_qa[7]), .Z(n168) );
  FA1P U268 ( .A(n170), .B(DP_OP_3J1_122_166_n223), .CI(n169), .CO(n212), .S(
        n221) );
  FA1AP U269 ( .A(DP_OP_3J1_122_166_n232), .B(DP_OP_3J1_122_166_n225), .CI(
        n173), .CO(n174), .S(n181) );
  FA1AP U270 ( .A(DP_OP_3J1_122_166_n247), .B(u_qc[7]), .CI(
        DP_OP_3J1_122_166_n240), .CO(n180), .S(n177) );
  ND2P U271 ( .A(n208), .B(n207), .Z(n250) );
  FA1P U272 ( .A(DP_OP_3J1_122_166_n227), .B(DP_OP_3J1_122_166_n234), .CI(n235), .CO(n187), .S(n188) );
  FA1A U273 ( .A(DP_OP_3J1_122_166_n249), .B(u_qc[5]), .CI(
        DP_OP_3J1_122_166_n242), .CO(n190), .S(n193) );
  FA1AP U274 ( .A(DP_OP_3J1_122_166_n250), .B(u_qc[4]), .CI(
        DP_OP_3J1_122_166_n243), .CO(n192), .S(n194) );
  FA1AP U275 ( .A(DP_OP_3J1_122_166_n251), .B(u_qc[3]), .CI(
        DP_OP_3J1_122_166_n244), .CO(n282), .S(n287) );
  NR2 U276 ( .A(DP_OP_3J1_122_166_n253), .B(u_qc[1]), .Z(n199) );
  AN2P U277 ( .A(n152), .B(u_qc[0]), .Z(n197) );
  OR2P U278 ( .A(n152), .B(u_qc[0]), .Z(n196) );
  FA1AP U279 ( .A(n203), .B(DP_OP_3J1_122_166_n222), .CI(n202), .CO(n230), .S(
        n211) );
  MUX21H U280 ( .A(DP_OP_3J1_122_166_n268), .B(n331), .S(u_qa[7]), .Z(n228) );
  EN U281 ( .A(n86), .B(n207), .Z(n209) );
  ENP U282 ( .A(n144), .B(n209), .Z(n210) );
  MUX21L U283 ( .A(out[8]), .B(n210), .S(n336), .Z(n316) );
  AN2P U284 ( .A(n230), .B(n229), .Z(n240) );
  FA1AP U285 ( .A(DP_OP_3J1_122_166_n221), .B(DP_OP_3J1_122_166_n229), .CI(
        n228), .CO(n239), .S(n229) );
  OR2P U286 ( .A(n230), .B(n229), .Z(n241) );
  AO7 U287 ( .A(u_qb[6]), .B(n236), .C(n88), .Z(n237) );
  MUX21H U288 ( .A(DP_OP_3J1_122_166_n267), .B(n330), .S(u_qa[7]), .Z(n256) );
  NR2 U289 ( .A(n256), .B(DP_OP_3J1_122_166_n105), .Z(n245) );
  ND2 U290 ( .A(n256), .B(DP_OP_3J1_122_166_n105), .Z(n244) );
  AN2P U291 ( .A(n239), .B(n238), .Z(n243) );
  OR2P U292 ( .A(n239), .B(n238), .Z(n242) );
  EO U293 ( .A(n256), .B(DP_OP_3J1_122_166_n105), .Z(n258) );
  MUX21L U294 ( .A(n261), .B(n260), .S(n98), .Z(n262) );
  MUX21L U295 ( .A(out[6]), .B(n266), .S(n336), .Z(n324) );
  MUX21L U296 ( .A(n274), .B(n273), .S(n272), .Z(n275) );
  MUX21L U297 ( .A(out[7]), .B(n276), .S(n336), .Z(n325) );
  EO U298 ( .A(n278), .B(n277), .Z(n279) );
  MUX21L U299 ( .A(out[5]), .B(n281), .S(n336), .Z(n326) );
  EN U300 ( .A(n285), .B(n284), .Z(n286) );
  MUX21L U301 ( .A(out[4]), .B(n286), .S(n336), .Z(n327) );
  EN U302 ( .A(n288), .B(n287), .Z(n289) );
  EO U303 ( .A(n96), .B(n289), .Z(n291) );
  MUX21L U304 ( .A(out[3]), .B(n291), .S(n336), .Z(n328) );
  EN U305 ( .A(n152), .B(u_qc[0]), .Z(n292) );
  EN U306 ( .A(n292), .B(n85), .Z(n293) );
  MUX21L U307 ( .A(out[0]), .B(n293), .S(n336), .Z(n329) );
  EN U308 ( .A(n295), .B(n296), .Z(u_u_dp_N19) );
  ENP U309 ( .A(u_qb[6]), .B(n335), .Z(n298) );
  MUX21L U310 ( .A(u_qa[7]), .B(u_qa[6]), .S(n297), .Z(DP_OP_3J1_122_166_n153)
         );
  MUX21L U311 ( .A(u_qa[6]), .B(u_qa[5]), .S(n297), .Z(DP_OP_3J1_122_166_n154)
         );
  MUX21L U312 ( .A(u_qa[5]), .B(u_qa[4]), .S(n297), .Z(DP_OP_3J1_122_166_n155)
         );
  MUX21L U313 ( .A(u_qa[4]), .B(u_qa[3]), .S(n297), .Z(DP_OP_3J1_122_166_n156)
         );
  MUX21L U314 ( .A(u_qa[3]), .B(u_qa[2]), .S(n298), .Z(DP_OP_3J1_122_166_n157)
         );
  MUX21L U315 ( .A(u_qa[2]), .B(u_qa[1]), .S(n298), .Z(DP_OP_3J1_122_166_n158)
         );
  MUX21L U316 ( .A(u_qa[1]), .B(n90), .S(n298), .Z(DP_OP_3J1_122_166_n159) );
  OR2P U317 ( .A(n298), .B(n89), .Z(DP_OP_3J1_122_166_n161) );
  MUX21L U318 ( .A(u_qa[7]), .B(u_qa[6]), .S(n161), .Z(DP_OP_3J1_122_166_n163)
         );
  MUX21L U319 ( .A(u_qa[1]), .B(n90), .S(n161), .Z(DP_OP_3J1_122_166_n169) );
  ENP U320 ( .A(u_qb[1]), .B(u_qb[2]), .Z(n301) );
  MUX21L U321 ( .A(u_qa[7]), .B(u_qa[6]), .S(n130), .Z(DP_OP_3J1_122_166_n173)
         );
  MUX21L U322 ( .A(u_qa[6]), .B(u_qa[5]), .S(n130), .Z(DP_OP_3J1_122_166_n174)
         );
  MUX21L U323 ( .A(u_qa[5]), .B(u_qa[4]), .S(n301), .Z(DP_OP_3J1_122_166_n175)
         );
  MUX21L U324 ( .A(u_qa[4]), .B(u_qa[3]), .S(n300), .Z(DP_OP_3J1_122_166_n176)
         );
  MUX21L U325 ( .A(u_qa[3]), .B(u_qa[2]), .S(n130), .Z(DP_OP_3J1_122_166_n177)
         );
  MUX21L U326 ( .A(u_qa[2]), .B(u_qa[1]), .S(n301), .Z(DP_OP_3J1_122_166_n178)
         );
  MUX21L U327 ( .A(u_qa[1]), .B(n90), .S(n300), .Z(DP_OP_3J1_122_166_n179) );
  OR2P U328 ( .A(n301), .B(n89), .Z(DP_OP_3J1_122_166_n181) );
  MUX21L U329 ( .A(u_qa[3]), .B(u_qa[2]), .S(n303), .Z(DP_OP_3J1_122_166_n187)
         );
  MUX21L U330 ( .A(u_qa[2]), .B(u_qa[1]), .S(n303), .Z(DP_OP_3J1_122_166_n188)
         );
  MUX21L U331 ( .A(u_qa[1]), .B(n90), .S(n303), .Z(DP_OP_3J1_122_166_n189) );
  OR2P U332 ( .A(n303), .B(n89), .Z(DP_OP_3J1_122_166_n191) );
  MUX21L U333 ( .A(u_qa[5]), .B(u_qa[4]), .S(n303), .Z(DP_OP_3J1_122_166_n185)
         );
  MUX21L U334 ( .A(u_qa[6]), .B(u_qa[5]), .S(n135), .Z(DP_OP_3J1_122_166_n184)
         );
  MUX21L U335 ( .A(u_qa[7]), .B(u_qa[6]), .S(n303), .Z(DP_OP_3J1_122_166_n183)
         );
  B2IP U336 ( .A(n302), .Z2(n334) );
  MUX21L U337 ( .A(u_qa[4]), .B(u_qa[3]), .S(n135), .Z(DP_OP_3J1_122_166_n186)
         );
  EN U338 ( .A(DP_OP_3J1_122_166_n253), .B(u_qc[1]), .Z(n304) );
  EO U339 ( .A(n305), .B(n304), .Z(u_u_dp_N18) );
  AN3 U340 ( .A(u_qa_vld), .B(u_qc_vld), .C(u_qb_vld), .Z(n307) );
  ND2P U341 ( .A(n307), .B(n306), .Z(n308) );
  ND2 U342 ( .A(u_qa_vld), .B(n308), .Z(a_rdy) );
  ND2 U343 ( .A(u_qb_vld), .B(n308), .Z(b_rdy) );
  ND2 U344 ( .A(n336), .B(n308), .Z(n58) );
  ND2 U345 ( .A(b_rdy), .B(n312), .Z(u_sb_b_N1) );
  ND2 U346 ( .A(c_rdy), .B(n313), .Z(u_sb_c_N1) );
  ND2 U347 ( .A(a_rdy), .B(n309), .Z(u_sb_a_N1) );
  MUX21H U348 ( .A(a[7]), .B(u_qa[7]), .S(n309), .Z(n73) );
  MUX21H U349 ( .A(a[6]), .B(u_qa[6]), .S(n309), .Z(n72) );
  MUX21H U350 ( .A(a[5]), .B(u_qa[5]), .S(n309), .Z(n71) );
  MUX21H U351 ( .A(a[4]), .B(u_qa[4]), .S(n309), .Z(n70) );
  MUX21H U352 ( .A(a[3]), .B(u_qa[3]), .S(n309), .Z(n69) );
  MUX21H U353 ( .A(a[2]), .B(u_qa[2]), .S(n309), .Z(n68) );
  MUX21H U354 ( .A(a[1]), .B(u_qa[1]), .S(n309), .Z(n67) );
  MUX21H U355 ( .A(a[0]), .B(n90), .S(n309), .Z(n74) );
  MUX21H U356 ( .A(b[7]), .B(u_qb[7]), .S(n312), .Z(n59) );
  MUX21H U357 ( .A(b[6]), .B(u_qb[6]), .S(n312), .Z(n60) );
  MUX21H U358 ( .A(b[5]), .B(n335), .S(n312), .Z(n61) );
  MUX21H U359 ( .A(b[4]), .B(n148), .S(n312), .Z(n62) );
  MUX21H U360 ( .A(b[3]), .B(n310), .S(n312), .Z(n63) );
  MUX21H U361 ( .A(b[2]), .B(n311), .S(n312), .Z(n64) );
  MUX21H U362 ( .A(b[1]), .B(u_qb[1]), .S(n312), .Z(n65) );
  MUX21H U363 ( .A(b[0]), .B(n87), .S(n312), .Z(n66) );
  MUX21H U364 ( .A(c[7]), .B(u_qc[7]), .S(n313), .Z(n81) );
  MUX21H U365 ( .A(c[6]), .B(u_qc[6]), .S(n313), .Z(n80) );
  MUX21H U366 ( .A(c[5]), .B(u_qc[5]), .S(n313), .Z(n79) );
  MUX21H U367 ( .A(c[4]), .B(u_qc[4]), .S(n313), .Z(n78) );
  MUX21H U368 ( .A(c[3]), .B(u_qc[3]), .S(n313), .Z(n77) );
  MUX21H U369 ( .A(c[2]), .B(u_qc[2]), .S(n313), .Z(n76) );
  MUX21H U370 ( .A(c[1]), .B(u_qc[1]), .S(n313), .Z(n75) );
  MUX21H U371 ( .A(c[0]), .B(u_qc[0]), .S(n313), .Z(n82) );
endmodule

