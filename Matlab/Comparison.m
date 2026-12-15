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


%% 7. Baca & Pra-Proses File Output Testbench FPGA (.txt)
file_16bit = fullfile(projectRoot, 'Output', 'tb_output_16bit_truncatelsb.txt');
file_24bit = fullfile(projectRoot, 'Output', 'tb_output_24bit_symetricroundinginfinity.txt');
file_48bit = fullfile(projectRoot, 'Output', 'tb_output_48bit_fullprecision.txt');

raw_16 = load(file_16bit); % Kolom 1 = Add, Kolom 2 = Subtract
raw_24 = load(file_24bit);
raw_48 = load(file_48bit);

% --- Pengaturan Pemetaan Kolom I & Q ---
% Sesuai arsitektur 4-FIR: Subtract = I_out, Add = Q_out
% (Ubah swap_IQ = false jika di testbench Kolom 1 = I dan Kolom 2 = Q)
swap_IQ = true;

if swap_IQ
    fpga16_raw = raw_16(:, 2) + 1j * raw_16(:, 1);
    fpga24_raw = raw_24(:, 2) + 1j * raw_24(:, 1);
    fpga48_raw = raw_48(:, 2) + 1j * raw_48(:, 1);
else
    fpga16_raw = raw_16(:, 1) + 1j * raw_16(:, 2);
    fpga24_raw = raw_24(:, 1) + 1j * raw_24(:, 2);
    fpga48_raw = raw_48(:, 1) + 1j * raw_48(:, 2);
end

% --- Downsampling (Hilangkan duplikasi akibat Hardware Oversampling) ---
OSR_16 = 128; % File 16-bit berulang setiap 128 clock
OSR_24 = 64;  % File 24-bit berulang setiap 64 clock
OSR_48 = 1;   % File 48-bit sudah 1 sampel per baris (memakai m_axis_data_tvalid)

idx16_start = find(fpga16_raw ~= 0, 1, 'first');
idx24_start = find(fpga24_raw ~= 0, 1, 'first');
idx48_start = 1; % Sudah valid sejak awal

sig_fpga16 = fpga16_raw(idx16_start : OSR_16 : end);
sig_fpga24 = fpga24_raw(idx24_start : OSR_24 : end);
sig_fpga48 = fpga48_raw(idx48_start : OSR_48 : end);

%% 8. Penyelarasan Delay (Cross-Correlation) & Normalisasi
ref_sig  = sig_fir;
ref_norm = ref_sig / max(abs(ref_sig) + eps);

% Kumpulkan ketiga hasil FPGA dalam struct agar mudah di-loop
fpga_list = {
    struct('name', '16-bit Truncate LSB',        'sig', sig_fpga16, 'color', [0.85, 0.33, 0.10]); % Oranye
    struct('name', '24-bit Sym. Round Infinity', 'sig', sig_fpga24, 'color', [0.00, 0.62, 0.45]); % Hijau Zamrud
    struct('name', '48-bit Full Precision',      'sig', sig_fpga48, 'color', [0.58, 0.00, 0.83]); % Ungu
};

% Warna referensi MATLAB (Biru Dongker / Dark Navy)
col_matlab = [0.10, 0.20, 0.40];

fprintf('\n================== HASIL PERBANDINGAN FPGA vs MATLAB ==================\n');
fprintf('Metode                     | Lag (sampel) | Korelasi | NRMSE    | SQNR (dB)\n');
fprintf('---------------------------|--------------|----------|----------|----------\n');

%% 9. Perhitungan Metrik & Visualisasi Terpisah (Masing-Masing FPGA vs MATLAB)
for idx = 1:numel(fpga_list)
    item = fpga_list{idx};
    
    % Penyelarasan & Normalisasi
    [sig_aligned, best_lag] = align_and_trim(ref_sig, item.sig);
    sig_norm = sig_aligned / max(abs(sig_aligned) + eps);
    
    % Hitung Metrik
    [corr_val, nrmse_val, sqnr_val] = calc_metrics(ref_norm, sig_norm);
    fprintf('%-26s | %12d | %8.5f | %8.5f | %8.2f\n', ...
        item.name, best_lag, corr_val, nrmse_val, sqnr_val);
    
    % Buat 1 Figure khusus untuk perbandingan metode ini vs MATLAB
    figure('Color', 'w', ...
        'Name', sprintf('Perbandingan MATLAB vs FPGA (%s)', item.name), ...
        'Position', [80 + (idx-1)*50, 80 + (idx-1)*40, 1000, 750]);
    
    % Subplot 1: Magnitudo dalam dB
    subplot(3, 1, 1);
    plot(t_us, 20*log10(abs(ref_norm) + 1e-6), 'Color', col_matlab, 'LineWidth', 1.4); hold on;
    plot(t_us, 20*log10(abs(sig_norm) + 1e-6), '--', 'Color', item.color, 'LineWidth', 1.2);
    grid on; xlim([t_us(1), t_us(end)]); ylim([-80, 5]);
    xlabel('Waktu (\mus)'); ylabel('Magnitudo (dB)');
    title(sprintf('Magnitudo (dB): MATLAB vs FPGA %s (Korelasi = %.5f, SQNR = %.2f dB)', ...
        item.name, corr_val, sqnr_val));
    legend('MATLAB (Floating-Point)', sprintf('FPGA (%s)', item.name), 'Location', 'northeast');
    
    % Subplot 2: Komponen I (In-Phase)
    subplot(3, 1, 2);
    plot(t_us, real(ref_norm), 'Color', col_matlab, 'LineWidth', 1.2); hold on;
    plot(t_us, real(sig_norm), '--', 'Color', item.color, 'LineWidth', 1.1);
    grid on; xlim([t_us(1), t_us(end)]);
    xlabel('Waktu (\mus)'); ylabel('Amplitudo Norm.');
    title(sprintf('Komponen I (In-Phase): MATLAB vs FPGA %s', item.name));
    legend('MATLAB', sprintf('FPGA (%s)', item.name), 'Location', 'northeast');
    
    % Subplot 3: Komponen Q (Quadrature)
    subplot(3, 1, 3);
    plot(t_us, imag(ref_norm), 'Color', col_matlab, 'LineWidth', 1.2); hold on;
    plot(t_us, imag(sig_norm), '--', 'Color', item.color, 'LineWidth', 1.1);
    grid on; xlim([t_us(1), t_us(end)]);
    xlabel('Waktu (\mus)'); ylabel('Amplitudo Norm.');
    title(sprintf('Komponen Q (Quadrature): MATLAB vs FPGA %s', item.name));
    legend('MATLAB', sprintf('FPGA (%s)', item.name), 'Location', 'northeast');
end
fprintf('=======================================================================\n');

%% Fungsi Bantu (Letakkan di bagian paling bawah file .m)
function [sig_aligned, best_lag] = align_and_trim(ref, test)
    N = numel(ref);
    [c, lags] = xcorr(abs(test), abs(ref));
    [~, max_idx] = max(c);
    best_lag = lags(max_idx);
    
    sig_aligned = zeros(N, 1);
    for k = 1:N
        src_idx = k + best_lag;
        if src_idx >= 1 && src_idx <= numel(test)
            sig_aligned(k) = test(src_idx);
        end
    end
end

function [r, nrmse, sqnr_db] = calc_metrics(ref, test)
    R = corrcoef(abs(ref), abs(test));
    r = R(1, 2);
    
    err = ref - test;
    nrmse = sqrt(mean(abs(err).^2)) / (max(abs(ref)) - min(abs(ref)) + eps);
    
    sig_pow = mean(abs(ref).^2);
    err_pow = mean(abs(err).^2) + eps;
    sqnr_db = 10 * log10(sig_pow / err_pow);
end
% Ambil data 48-bit yang sudah sejajar (lag = 1023)
[fpga48_al, ~] = align_and_trim(sig_fir, sig_fpga48);
I_in = double(I_int16);  Q_in = double(Q_int16);
hI   = real(h_matched);  hQ   = imag(h_matched);

% Hitung 4 komponen konvolusi terpisah seperti di FPGA (dengan kompensasi delay)
comp = @(x,h) [filter(h,1,x); zeros(0,1)];
c_ii = comp(I_in, hI); c_qq = comp(Q_in, hQ);
c_iq = comp(I_in, hQ); c_qi = comp(Q_in, hI);
shift = @(v) [v(numRefSamples:end); zeros(numRefSamples-1,1)];
c_ii = shift(c_ii); c_qq = shift(c_qq); c_iq = shift(c_iq); c_qi = shift(c_qi);

% Uji beberapa kemungkinan salah tanda / salah kabel di FPGA:
tests = {
    '1. Normal: (II-QQ) + j(IQ+QI)',       (c_ii - c_qq) + 1j*(c_iq + c_qi);
    '2. h_Q terbalik (tanpa conj)',        (c_ii + c_qq) + 1j*(-c_iq + c_qi);
    '3. Q_in terbalik (conj input)',       (c_ii + c_qq) + 1j*(c_iq - c_qi);
    '4. Subtract jadi Add (II+QQ)',        (c_ii + c_qq) + 1j*(c_iq + c_qi);
    '5. Input I & Q tertukar',             (c_qi - c_iq) + 1j*(c_qq + c_ii);
};

for k = 1:size(tests, 1)
    R = corrcoef(abs(tests{k,2}), abs(fpga48_al));
    fprintf('%-32s -> Korelasi = %.5f\n', tests{k,1}, R(1,2));
end

% Sejajarkan: pasangkan Subtract(1:end-1) dengan Add(2:end)
sig_fpga48_fix = raw_48(1:end-1, 2) + 1j * raw_48(2:end, 1);

[fpga48_al, lag48] = align_and_trim(sig_fir, sig_fpga48_fix);
ref_norm   = sig_fir   / max(abs(sig_fir) + eps);
fpga48_norm = fpga48_al / max(abs(fpga48_al) + eps);

[r48, nrmse48, sqnr48] = calc_metrics(ref_norm, fpga48_norm);
fprintf('48-bit (Fixed 1-sample Add) -> Lag = %d | Korelasi = %.5f | NRMSE = %.5f | SQNR = %.2f dB\n', ...
    lag48, r48, nrmse48, sqnr48);