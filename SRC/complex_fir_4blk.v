`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/13/2026 06:57:47 PM
// Design Name: 
// Module Name: complex_fir_4blk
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


module complex_fir_4blk (
    input  wire        aclk,
    input  wire        aresetn,

    // Input AXI4-Stream dari BRAM Port B: [31:16] = I, [15:0] = Q
    input  wire        s_axis_tvalid,
    output wire        s_axis_tready,
    input  wire [31:0] s_axis_tdata,

    // Output AXI4-Stream menuju Square-Law Detector (I^2 + Q^2)
    output reg         m_axis_tvalid,
    output reg  [31:0] m_axis_tdata
);

    // 1. Pisahkan komponen I dan Q (16-bit signed)
    wire [15:0] in_I = s_axis_tdata[31:16];
    wire [15:0] in_Q = s_axis_tdata[15:0];

    // Sinyal handshake dan keluaran tiap blok FIR
    wire rdy_ii, rdy_qq, rdy_iq, rdy_qi;
    wire vld_ii, vld_qq, vld_iq, vld_qi;
    wire signed [15:0] y_ii, y_qq, y_iq, y_qi;

    // Siap menerima data jika keempat blok FIR siap
    assign s_axis_tready = rdy_ii & rdy_qq & rdy_iq & rdy_qi;

    // 2. Instansiasi 4 Blok FIR Compiler
    // FIR 1: I * h_I
    fir_h_i u_fir_ii (
        .aclk               (aclk),
        .s_axis_data_tvalid (s_axis_tvalid),
        .s_axis_data_tready (rdy_ii),
        .s_axis_data_tdata  (in_I),
        .m_axis_data_tvalid (vld_ii),
        .m_axis_data_tdata  (y_ii)
    );

    // FIR 2: Q * h_Q
    fir_h_q u_fir_qq (
        .aclk               (aclk),
        .s_axis_data_tvalid (s_axis_tvalid),
        .s_axis_data_tready (rdy_qq),
        .s_axis_data_tdata  (in_Q),
        .m_axis_data_tvalid (vld_qq),
        .m_axis_data_tdata  (y_qq)
    );

    // FIR 3: I * h_Q
    fir_h_q u_fir_iq (
        .aclk               (aclk),
        .s_axis_data_tvalid (s_axis_tvalid),
        .s_axis_data_tready (rdy_iq),
        .s_axis_data_tdata  (in_I),
        .m_axis_data_tvalid (vld_iq),
        .m_axis_data_tdata  (y_iq)
    );

    // FIR 4: Q * h_I
    fir_h_i u_fir_qi (
        .aclk               (aclk),
        .s_axis_data_tvalid (s_axis_tvalid),
        .s_axis_data_tready (rdy_qi),
        .s_axis_data_tdata  (in_Q),
        .m_axis_data_tvalid (vld_qi),
        .m_axis_data_tdata  (y_qi)
    );

    // 3. Penggabungan Hasil (Sign-extension ke 17-bit agar bebas overflow)
    wire fir_out_valid = vld_ii & vld_qq & vld_iq & vld_qi;
    wire signed [16:0] diff_I = {y_ii[15], y_ii} - {y_qq[15], y_qq}; // (I*h_I) - (Q*h_Q)
    wire signed [16:0] sum_Q  = {y_iq[15], y_iq} + {y_qi[15], y_qi}; // (I*h_Q) + (Q*h_I)

    // 4. Register Pipeline Keluaran (ambil [16:1] / dibagi 2 agar kembali 16-bit)
    always @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            m_axis_tvalid <= 1'b0;
            m_axis_tdata  <= 32'd0;
        end else begin
            m_axis_tvalid <= fir_out_valid;
            if (fir_out_valid) begin
                m_axis_tdata <= {diff_I[16:1], sum_Q[16:1]};
            end
        end
    end

endmodule

