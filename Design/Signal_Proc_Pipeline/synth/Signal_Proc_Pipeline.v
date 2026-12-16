//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2024.2.2 (win64) Build 6060944 Thu Mar 06 19:10:01 MST 2025
//Date        : Tue Dec 15 23:35:29 2026
//Host        : OCPCBench running 64-bit major release  (build 9200)
//Command     : generate_target Signal_Proc_Pipeline.bd
//Design      : Signal_Proc_Pipeline
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

(* CORE_GENERATION_INFO = "Signal_Proc_Pipeline,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=Signal_Proc_Pipeline,x_ipVersion=1.00.a,x_ipLanguage=VERILOG,numBlks=15,numReposBlks=15,numNonXlnxBlks=0,numHierBlks=0,maxHierDepth=0,numSysgenBlks=0,numHlsBlks=0,numHdlrefBlks=0,numPkgbdBlks=0,bdsource=USER,synth_mode=None}" *) (* HW_HANDOFF = "Signal_Proc_Pipeline.hwdef" *) 
module Signal_Proc_Pipeline
   (Add,
    Subtract,
    clk,
    m_axis_data_tvalid,
    m_axis_data_tvalid_power,
    o_power,
    s_axis_data_tdata_I,
    s_axis_data_tdata_Q,
    s_axis_data_tvalid,
    tready_I,
    tready_Q);
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.ADD DATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.ADD, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {DATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value data} bitwidth {attribs {resolve_type generated dependency bitwidth format long minimum {} maximum {}} value 24} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} integer {signed {attribs {resolve_type generated dependency signed format bool minimum {} maximum {}} value TRUE}}}} DATA_WIDTH 24}" *) output [23:0]Add;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.SUBTRACT DATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.SUBTRACT, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {DATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value data} bitwidth {attribs {resolve_type generated dependency bitwidth format long minimum {} maximum {}} value 24} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} integer {signed {attribs {resolve_type generated dependency signed format bool minimum {} maximum {}} value TRUE}}}} DATA_WIDTH 24}" *) output [23:0]Subtract;
  input clk;
  output [0:0]m_axis_data_tvalid;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.M_AXIS_DATA_TVALID_POWER DATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.M_AXIS_DATA_TVALID_POWER, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {DATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value data} bitwidth {attribs {resolve_type generated dependency data_bitwidth format long minimum {} maximum {}} value 1} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0}}} DATA_WIDTH 1}" *) output [0:0]m_axis_data_tvalid_power;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.O_POWER DATA" *) (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.O_POWER, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {DATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value data} bitwidth {attribs {resolve_type generated dependency bitwidth format long minimum {} maximum {}} value 49} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} integer {signed {attribs {resolve_type generated dependency signed format bool minimum {} maximum {}} value TRUE}}}} DATA_WIDTH 49}" *) output [48:0]o_power;
  input [15:0]s_axis_data_tdata_I;
  input [15:0]s_axis_data_tdata_Q;
  input s_axis_data_tvalid;
  output [0:0]tready_I;
  output [0:0]tready_Q;

  wire [23:0]Add;
  wire [23:0]Subtract;
  wire clk;
  wire fir_compiler_0_I_m_axis_data_tvalid;
  wire fir_compiler_0_I_s_axis_data_tready;
  wire [23:0]fir_compiler_0_m_axis_data_tdata;
  wire fir_compiler_1_Q_m_axis_data_tvalid;
  wire fir_compiler_1_Q_s_axis_data_tready;
  wire [23:0]fir_compiler_1_m_axis_data_tdata;
  wire fir_compiler_2_Q_m_axis_data_tvalid;
  wire fir_compiler_2_Q_s_axis_data_tready;
  wire [23:0]fir_compiler_2_m_axis_data_tdata;
  wire fir_compiler_3_I_m_axis_data_tvalid;
  wire fir_compiler_3_I_s_axis_data_tready;
  wire [23:0]fir_compiler_3_m_axis_data_tdata;
  wire [0:0]m_axis_data_tvalid;
  wire [0:0]m_axis_data_tvalid_power;
  wire [47:0]mult_gen_0_P;
  wire [47:0]mult_gen_1_P;
  wire [48:0]o_power;
  wire [15:0]s_axis_data_tdata_I;
  wire [15:0]s_axis_data_tdata_Q;
  wire s_axis_data_tvalid;
  wire [0:0]tready_I;
  wire [0:0]tready_Q;
  wire [0:0]util_vector_logic_2_Res;
  wire [0:0]util_vector_logic_3_Res;

  Signal_Proc_Pipeline_c_addsub_0_1 c_addsub_0
       (.A(fir_compiler_0_m_axis_data_tdata),
        .B(fir_compiler_1_m_axis_data_tdata),
        .S(Subtract));
  Signal_Proc_Pipeline_c_addsub_1_0 c_addsub_1
       (.A(fir_compiler_2_m_axis_data_tdata),
        .B(fir_compiler_3_m_axis_data_tdata),
        .S(Add));
  Signal_Proc_Pipeline_c_addsub_0_2 c_addsub_2
       (.A(mult_gen_0_P),
        .B(mult_gen_1_P),
        .S(o_power));
  Signal_Proc_Pipeline_c_shift_ram_0_0 c_shift_ram_0
       (.CLK(clk),
        .D(m_axis_data_tvalid),
        .Q(m_axis_data_tvalid_power));
  Signal_Proc_Pipeline_fir_compiler_0_0 fir_compiler_0_I
       (.aclk(clk),
        .m_axis_data_tdata(fir_compiler_0_m_axis_data_tdata),
        .m_axis_data_tvalid(fir_compiler_0_I_m_axis_data_tvalid),
        .s_axis_data_tdata(s_axis_data_tdata_I),
        .s_axis_data_tready(fir_compiler_0_I_s_axis_data_tready),
        .s_axis_data_tvalid(s_axis_data_tvalid));
  Signal_Proc_Pipeline_fir_compiler_1_1 fir_compiler_1_Q
       (.aclk(clk),
        .m_axis_data_tdata(fir_compiler_1_m_axis_data_tdata),
        .m_axis_data_tvalid(fir_compiler_1_Q_m_axis_data_tvalid),
        .s_axis_data_tdata(s_axis_data_tdata_I),
        .s_axis_data_tready(fir_compiler_1_Q_s_axis_data_tready),
        .s_axis_data_tvalid(s_axis_data_tvalid));
  Signal_Proc_Pipeline_fir_compiler_2_0 fir_compiler_2_Q
       (.aclk(clk),
        .m_axis_data_tdata(fir_compiler_2_m_axis_data_tdata),
        .m_axis_data_tvalid(fir_compiler_2_Q_m_axis_data_tvalid),
        .s_axis_data_tdata(s_axis_data_tdata_Q),
        .s_axis_data_tready(fir_compiler_2_Q_s_axis_data_tready),
        .s_axis_data_tvalid(s_axis_data_tvalid));
  Signal_Proc_Pipeline_fir_compiler_3_0 fir_compiler_3_I
       (.aclk(clk),
        .m_axis_data_tdata(fir_compiler_3_m_axis_data_tdata),
        .m_axis_data_tvalid(fir_compiler_3_I_m_axis_data_tvalid),
        .s_axis_data_tdata(s_axis_data_tdata_Q),
        .s_axis_data_tready(fir_compiler_3_I_s_axis_data_tready),
        .s_axis_data_tvalid(s_axis_data_tvalid));
  Signal_Proc_Pipeline_mult_gen_0_1 mult_gen_0
       (.A(Subtract),
        .B(Subtract),
        .CLK(clk),
        .P(mult_gen_0_P));
  Signal_Proc_Pipeline_mult_gen_0_2 mult_gen_1
       (.A(Add),
        .B(Add),
        .CLK(clk),
        .P(mult_gen_1_P));
  Signal_Proc_Pipeline_util_vector_logic_0_0 util_vector_logic_0
       (.Op1(fir_compiler_0_I_s_axis_data_tready),
        .Op2(fir_compiler_1_Q_s_axis_data_tready),
        .Res(tready_I));
  Signal_Proc_Pipeline_util_vector_logic_1_0 util_vector_logic_1
       (.Op1(fir_compiler_2_Q_s_axis_data_tready),
        .Op2(fir_compiler_3_I_s_axis_data_tready),
        .Res(tready_Q));
  Signal_Proc_Pipeline_util_vector_logic_2_0 util_vector_logic_2
       (.Op1(fir_compiler_0_I_m_axis_data_tvalid),
        .Op2(fir_compiler_1_Q_m_axis_data_tvalid),
        .Res(util_vector_logic_2_Res));
  Signal_Proc_Pipeline_util_vector_logic_2_1 util_vector_logic_3
       (.Op1(fir_compiler_2_Q_m_axis_data_tvalid),
        .Op2(fir_compiler_3_I_m_axis_data_tvalid),
        .Res(util_vector_logic_3_Res));
  Signal_Proc_Pipeline_util_vector_logic_2_2 util_vector_logic_4
       (.Op1(util_vector_logic_2_Res),
        .Op2(util_vector_logic_3_Res),
        .Res(m_axis_data_tvalid));
endmodule
