`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/31/2026 10:10:30 PM
// Design Name: 
// Module Name: bram_controller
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


module bram_controller(
    input wire i_clk,
    input wire i_rst,
    input wire i_start,
    output reg o_done,
    
    output reg  [31:0] o_bram_addr_b,    // Byte address (0, 4, 8 ... 32764)
    output wire        o_bram_clk_b,
    output reg  [31:0] o_bram_din_b,     // Data written from PL -> BRAM
    input  wire [31:0] i_bram_dout_b,    // Data read from BRAM -> PL
    output reg         o_bram_en_b,
    output wire        o_bram_rst_b,
    output reg  [3:0]  o_bram_we_b       // 4'b0000 = Read, 4'b1111 = Write 32-bit word
    );
    
    
    
endmodule
