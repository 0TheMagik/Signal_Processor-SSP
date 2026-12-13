clc; clear;

projectRoot = fileparts(mfilename('fullpath'));
if isempty(projectRoot)
    projectRoot = pwd; % Fallback jika dijalankan via Run Section
end

% Tambahkan folder fungsi file_process dan tentukan lokasi folder .raw
addpath(fullfile(projectRoot, '附件：数据读取'));
rawPath = fullfile(projectRoot, '数据集', 'Data3', 'raw');

file_start   = 1; % Indeks file .raw pertama yang dibaca
num_files    = 1; % Jumlah file yang dibaca (1 file = 128 chirp)
ch_select    = 1; % Pilih channel (1 s.d. 8)
chirp_select = 1; % Pilih chirp/pulsa (1 s.d. 128)

%% 2. Baca Data Menggunakan file_process
data_total = file_process(rawPath, file_start, num_files);

% Ekstrak 1 channel, 1 chirp -> ukuran [8192 x 1] kompleks
sig_1ch = squeeze(data_total(1).value(ch_select, chirp_select, :));
sig_1ch = sig_1ch(:);

%% 3. Konversi ke Signed 16-bit
% Nilai asli sudah dalam rentang int16, pembulatan hanya memastikan tipe data
I_int16 = int16(round(real(sig_1ch)));
Q_int16 = int16(round(imag(sig_1ch)));

%% 4. Visualisasi Sinyal Yang Dibuka
fs = 491.52e6;                             % Sampling frequency (Hz)
N_sample = numel(sig_1ch);
t_us = (0:N_sample - 1).' / fs * 1e6;      % Sumbu waktu (\mus)

% 4.1 Sinyal asli: subplot I dan subplot Q
% figure('Color', 'w', 'Name', sprintf('Sinyal Asli Ch %d Chirp %d', ch_select, chirp_select), ...
%     'Position', [100, 100, 900, 600]);

% subplot(2, 1, 1);
% plot(t_us, real(sig_1ch), 'b');
% grid on;
% xlim([t_us(1), t_us(end)]);
% xlabel('Waktu (\mus)');
% ylabel('Amplitudo');
% title(sprintf('Sinyal I (Real) - Channel %d, Chirp %d', ch_select, chirp_select));
% 
% subplot(2, 1, 2);
% plot(t_us, imag(sig_1ch), 'r');
% grid on;
% xlim([t_us(1), t_us(end)]);
% xlabel('Waktu (\mus)');
% ylabel('Amplitudo');
% title(sprintf('Sinyal Q (Imag) - Channel %d, Chirp %d', ch_select, chirp_select));

% 4.2 Sinyal hasil konversi signed 16-bit: subplot I dan subplot Q
figure('Color', 'w', 'Name', sprintf('Sinyal int16 Ch %d Chirp %d', ch_select, chirp_select), ...
    'Position', [140, 160, 900, 600]);

subplot(2, 1, 1);
plot(t_us, double(I_int16), 'b');
grid on;
xlim([t_us(1), t_us(end)]);
xlabel('Waktu (\mus)');
ylabel('Amplitudo (LSB)');
title(sprintf('Sinyal I (Signed 16-bit) - Channel %d, Chirp %d', ch_select, chirp_select));

subplot(2, 1, 2);
plot(t_us, double(Q_int16), 'r');
grid on;
xlim([t_us(1), t_us(end)]);
xlabel('Waktu (\mus)');
ylabel('Amplitudo (LSB)');
title(sprintf('Sinyal Q (Signed 16-bit) - Channel %d, Chirp %d', ch_select, chirp_select));

%% 5. FIR Filter (Pulse Compression) dengan Waveform LFM
% Parameter waveform LFM
bandwidth  = 120e6;                        % Bandwidth (Hz)
pulsewidth = 2.0835e-6;                    % Pulsewidth (s)
chirp_rate = bandwidth / pulsewidth;       % Chirp rate (Hz/s)
numRefSamples = round(pulsewidth * fs);    % Jumlah sampel referensi (1024)

% Referensi chirp LFM
t_ref = (0:numRefSamples - 1).' / fs;
reference = exp(1j * pi * chirp_rate * t_ref.^2);

% Koefisien FIR matched filter: time-reversed & complex conjugate
h_matched = conj(flip(reference));

% (Opsional) Aktifkan baris di bawah untuk menekan sidelobe dengan Hamming window:
% h_matched = h_matched .* hamming(numRefSamples);

% Filtering sinyal hasil konversi signed 16-bit dengan FIR LFM
sig_iq_int16 = double(I_int16) + 1j * double(Q_int16);
sig_fir = filter(h_matched, 1, sig_iq_int16);

% Kompensasi group delay FIR (numRefSamples - 1 sampel) agar sejajar dengan sinyal asli
sig_fir = [sig_fir(numRefSamples:end); zeros(numRefSamples - 1, 1)];

%% 6. Visualisasi Hasil FIR Filter
figure('Color', 'w', 'Name', sprintf('Sinyal FIR LFM Ch %d Chirp %d', ch_select, chirp_select), ...
    'Position', [180, 220, 900, 600]);

subplot(2, 1, 1);
plot(t_us, real(sig_fir), 'b');
grid on;
xlim([t_us(1), t_us(end)]);
xlabel('Waktu (\mus)');
ylabel('Amplitudo');
title(sprintf('Keluaran FIR I - Channel %d, Chirp %d', ch_select, chirp_select));

subplot(2, 1, 2);
plot(t_us, imag(sig_fir), 'r');
grid on;
xlim([t_us(1), t_us(end)]);
xlabel('Waktu (\mus)');
ylabel('Amplitudo');
title(sprintf('Keluaran FIR Q - Channel %d, Chirp %d', ch_select, chirp_select));


