clc; clear;

% Variables
num_files   = 1;               % 8 files = 1024 pulses (as described in Section 4)

% Read Signal File
projectRoot = fileparts(mfilename('fullpath'));
addpath(fullfile(projectRoot, '附件：数据读取'));
rawPath = fullfile(projectRoot, '数据集', 'Data3', 'raw');

data_total = file_process(rawPath, 1, num_files);


channel_idx = 1; % Select Channel 1 (1 to 8)
chirp_idx   = 1; % Select Chirp/Pulse 1 (1 to 128)
N_sample    = 8192;

signal = squeeze(data_total(1).value(channel_idx, chirp_idx, :));

Q_imag = int16(imag(signal)); % 8192 x 1 int16
I_real = int16(real(signal)); % 8192 x 1 int16

tx_data = zeros(N_sample * 2, 1, 'int16');
tx_data(1:2:end) = Q_imag;
tx_data(2:2:end) = I_real;

% 1. Connect to Z7-Lite lwIP Server
fpga_ip = "192.168.2.10";
fpga_port = 7;
t = tcpclient(fpga_ip, fpga_port, "Timeout", 5);

% % 2. Prepare 32-bit Unsigned Integer Data to send to BRAM
% tx_data = uint32([10, 20, 30, 40, 50, 60, 70, 80]);
% num_elements = length(tx_data);

disp("Sending data to FPGA BRAM:");
disp(tx_data);

% 3. Send data over Ethernet (MATLAB sends uint32 as 4 bytes each, Little-Endian)
fprintf('Sent Channel %d, Chirp %d (8192 complex samples) to FPGA.\n', channel_idx, chirp_idx);

% Read back 16384 x int16 (8192 processed complex samples) from FPGA
rx_data = read(t, N_sample * 2, 'int16');
fprintf('Received 8192 processed complex samples from FPGA.\n');

clear t; % Close TCP connection

%% 4. Reconstruct Complex Signal from FPGA Response
rx_Q_imag = double(rx_data(1:2:end));
rx_I_real = double(rx_data(2:2:end));
processed_signal = complex(rx_I_real, rx_Q_imag); % 8192 x 1 complex double

%% 5. Quick Verification Plot
figure;
subplot(2,1,1);
plot(real(signal), 'b'); hold on; plot(imag(signal), 'r');
title(sprintf('Original Signal Sent to FPGA (Ch %d, Chirp %d)', channel_idx, chirp_idx));
legend('Real (I)', 'Imag (Q)'); grid on;

subplot(2,1,2);
plot(real(processed_signal), 'b'); hold on; plot(imag(processed_signal), 'r');
title('Processed Signal Received from FPGA');
legend('Real (I)', 'Imag (Q)'); grid on;