`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/13/2026 10:26:17 AM
// Design Name: 
// Module Name: IQ_Converter
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module IQ_Converter(
    input wire i_clk,
    input wire i_rst,
    
    input wire  [31:0] i_data,
    
    input wire i_valid,
    
    output wire [31:0] o_data
    );
    
    wire signed [15:0] data_I = i_data[31:16];
    wire signed [15:0] data_Q = i_data[15:0];;
endmodule
