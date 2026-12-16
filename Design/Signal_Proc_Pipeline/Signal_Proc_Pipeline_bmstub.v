// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2026 Advanced Micro Devices, Inc. All Rights Reserved.
// -------------------------------------------------------------------------------

`timescale 1 ps / 1 ps

(* BLOCK_STUB = "true" *)
module Signal_Proc_Pipeline (
  clk,
  s_axis_data_tdata_I,
  s_axis_data_tvalid,
  s_axis_data_tdata_Q,
  tready_I,
  tready_Q,
  m_axis_data_tvalid,
  Subtract,
  Add,
  m_axis_data_tvalid_power,
  o_power
);

  (* X_INTERFACE_IGNORE = "true" *)
  input clk;
  (* X_INTERFACE_IGNORE = "true" *)
  input [15:0]s_axis_data_tdata_I;
  (* X_INTERFACE_IGNORE = "true" *)
  input s_axis_data_tvalid;
  (* X_INTERFACE_IGNORE = "true" *)
  input [15:0]s_axis_data_tdata_Q;
  (* X_INTERFACE_IGNORE = "true" *)
  output [0:0]tready_I;
  (* X_INTERFACE_IGNORE = "true" *)
  output [0:0]tready_Q;
  (* X_INTERFACE_IGNORE = "true" *)
  output [0:0]m_axis_data_tvalid;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.SUBTRACT DATA" *)
  (* X_INTERFACE_MODE = "master DATA.SUBTRACT" *)
  (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.SUBTRACT, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {DATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value data} bitwidth {attribs {resolve_type generated dependency bitwidth format long minimum {} maximum {}} value 24} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} integer {signed {attribs {resolve_type generated dependency signed format bool minimum {} maximum {}} value TRUE}}}} DATA_WIDTH 24}" *)
  output [23:0]Subtract;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.ADD DATA" *)
  (* X_INTERFACE_MODE = "master DATA.ADD" *)
  (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.ADD, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {DATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value data} bitwidth {attribs {resolve_type generated dependency bitwidth format long minimum {} maximum {}} value 24} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} integer {signed {attribs {resolve_type generated dependency signed format bool minimum {} maximum {}} value TRUE}}}} DATA_WIDTH 24}" *)
  output [23:0]Add;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.M_AXIS_DATA_TVALID_POWER DATA" *)
  (* X_INTERFACE_MODE = "master DATA.M_AXIS_DATA_TVALID_POWER" *)
  (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.M_AXIS_DATA_TVALID_POWER, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {DATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value data} bitwidth {attribs {resolve_type generated dependency data_bitwidth format long minimum {} maximum {}} value 1} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0}}} DATA_WIDTH 1}" *)
  output [0:0]m_axis_data_tvalid_power;
  (* X_INTERFACE_INFO = "xilinx.com:signal:data:1.0 DATA.O_POWER DATA" *)
  (* X_INTERFACE_MODE = "master DATA.O_POWER" *)
  (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME DATA.O_POWER, LAYERED_METADATA xilinx.com:interface:datatypes:1.0 {DATA {datatype {name {attribs {resolve_type immediate dependency {} format string minimum {} maximum {}} value data} bitwidth {attribs {resolve_type generated dependency bitwidth format long minimum {} maximum {}} value 49} bitoffset {attribs {resolve_type immediate dependency {} format long minimum {} maximum {}} value 0} integer {signed {attribs {resolve_type generated dependency signed format bool minimum {} maximum {}} value TRUE}}}} DATA_WIDTH 49}" *)
  output [48:0]o_power;

  // stub module has no contents

endmodule
