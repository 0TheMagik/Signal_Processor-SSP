//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2024.2.2 (win64) Build 6060944 Thu Mar 06 19:10:01 MST 2025
//Date        : Tue Dec 15 00:21:21 2026
//Host        : OCPCBench running 64-bit major release  (build 9200)
//Command     : generate_target Signal_Proc_Pipeline_wrapper.bd
//Design      : Signal_Proc_Pipeline_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module Signal_Proc_Pipeline_wrapper
   (Add,
    Subtract,
    clk,
    m_axis_data_tvalid,
    s_axis_data_tdata_I,
    s_axis_data_tdata_Q,
    s_axis_data_tvalid,
    tready_I,
    tready_Q);
  output [47:0]Add;
  output [47:0]Subtract;
  input clk;
  output [0:0]m_axis_data_tvalid;
  input [15:0]s_axis_data_tdata_I;
  input [15:0]s_axis_data_tdata_Q;
  input s_axis_data_tvalid;
  output [0:0]tready_I;
  output [0:0]tready_Q;

  wire [47:0]Add;
  wire [47:0]Subtract;
  wire clk;
  wire [0:0]m_axis_data_tvalid;
  wire [15:0]s_axis_data_tdata_I;
  wire [15:0]s_axis_data_tdata_Q;
  wire s_axis_data_tvalid;
  wire [0:0]tready_I;
  wire [0:0]tready_Q;

  Signal_Proc_Pipeline Signal_Proc_Pipeline_i
       (.Add(Add),
        .Subtract(Subtract),
        .clk(clk),
        .m_axis_data_tvalid(m_axis_data_tvalid),
        .s_axis_data_tdata_I(s_axis_data_tdata_I),
        .s_axis_data_tdata_Q(s_axis_data_tdata_Q),
        .s_axis_data_tvalid(s_axis_data_tvalid),
        .tready_I(tready_I),
        .tready_Q(tready_Q));
endmodule
