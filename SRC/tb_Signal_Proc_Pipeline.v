`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/13/2026 07:58:29 PM
// Design Name: 
// Module Name: tb_Signal_Proc_Pipeline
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


module tb_Signal_Proc_Pipeline;

    // 1. Parameter Simulasi
    localparam CLK_PERIOD  = 10;    // 10 ns = 100 MHz
    localparam NUM_SAMPLES = 8192;  // Jumlah sampel dalam 1 chirp

    // 2. Deklarasi Sinyal untuk DUT (Device Under Test)
    reg                clk;
    reg  signed [15:0] s_axis_data_tdata_I;
    reg  signed [15:0] s_axis_data_tdata_Q;
    reg                s_axis_data_tvalid;
    wire [0:0]         tready_I;
    wire [0:0]         tready_Q;
    wire [0:0]         m_axis_data_tvalid;
    wire [0:0]         m_axis_data_tvalid_power; // <-- BARU
    wire signed [23:0] Add;
    wire signed [23:0] Subtract;
    wire [48:0]        o_power;                  // <-- BARU (49-bit unsigned power)

    // Array memori untuk menyimpan 8192 sampel 16-bit signed (I dan Q)
    reg signed [15:0] mem_I [0:NUM_SAMPLES-1];
    reg signed [15:0] mem_Q [0:NUM_SAMPLES-1];

    // Variabel bantu simulasi & file output
    integer fd_out;
    integer fd_power;                            // <-- BARU (file khusus output power)
    integer sample_cnt;

    // 3. Instansiasi DUT (Signal_Proc_Pipeline_wrapper)
    Signal_Proc_Pipeline_wrapper uut (
        .Add                      (Add),
        .Subtract                 (Subtract),
        .clk                      (clk),
        .m_axis_data_tvalid       (m_axis_data_tvalid),
        .m_axis_data_tvalid_power (m_axis_data_tvalid_power), // <-- BARU
        .o_power                  (o_power),                  // <-- BARU
        .s_axis_data_tdata_I      (s_axis_data_tdata_I),
        .s_axis_data_tdata_Q      (s_axis_data_tdata_Q),
        .s_axis_data_tvalid       (s_axis_data_tvalid),
        .tready_I                 (tready_I),
        .tready_Q                 (tready_Q)
    );

    // 4. Generator Clock (100 MHz)
    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    // 5. Stimulus Utama: Kirim Data I dan Q dengan Handshake AXI-Stream (tvalid & tready)
    initial begin
        // Inisialisasi sinyal
        s_axis_data_tdata_I = 16'sd0;
        s_axis_data_tdata_Q = 16'sd0;
        s_axis_data_tvalid  = 1'b0;
        sample_cnt          = 0;

        // Muat file hex 16-bit untuk kanal I dan Q
        $readmemh("tb_ch1_chirp1_I_hex16.txt", mem_I);
        $readmemh("tb_ch1_chirp1_Q_hex16.txt", mem_Q);
        fd_out   = $fopen("tb_output.txt", "w");
        fd_power = $fopen("tb_output_power.txt", "w");

        // Tunggu stabilisasi awal
        repeat (10) @(posedge clk);
        $display("Mulai mengirim %0d sampel kompleks (I & Q) ke Signal_Proc_Pipeline...", NUM_SAMPLES);

        for (sample_cnt = 0; sample_cnt < NUM_SAMPLES; sample_cnt = sample_cnt + 1) begin
            s_axis_data_tdata_I <= mem_I[sample_cnt];
            s_axis_data_tdata_Q <= mem_Q[sample_cnt];
            s_axis_data_tvalid  <= 1'b1;

            // Tunggu hingga DUT menerima sampel (handshake terjadi saat tready_I & tready_Q == 1)
            @(posedge clk);
            while (!(tready_I && tready_Q)) begin
                @(posedge clk);
            end
        end

        // Selesai mengirim seluruh sampel
        s_axis_data_tvalid  <= 1'b0;
        s_axis_data_tdata_I <= 16'sd0;
        s_axis_data_tdata_Q <= 16'sd0;

        // Tunggu flushing pipeline FIR + Square-Law Detector
        repeat (2000) @(posedge clk);

        $display("Simulasi selesai. Total sampel terkirim: %0d", sample_cnt);
        $fclose(fd_out);
        $fclose(fd_power);
        $finish;
    end

    // 6. Rekam Output FIR (Add dan Subtract)
    always @(posedge clk) begin
        if (fd_out != 0 && m_axis_data_tvalid) begin
            $fwrite(fd_out, "%0d %0d\n", Add, Subtract);
        end
    end

    // 7. Rekam Output Power (o_power) HANYA saat m_axis_data_tvalid_power aktif
    always @(posedge clk) begin
        if (fd_power != 0 && m_axis_data_tvalid_power) begin
            $fwrite(fd_power, "%0d\n", o_power);
        end
    end

endmodule