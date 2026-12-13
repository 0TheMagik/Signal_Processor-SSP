clc; clear;

%% 1. Konfigurasi Path & Parameter Ekstraksi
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

% Ekstrak 1 channel, 1 chirp -> ukuran [8192 x 1]
% (Ubah chirp_select menjadi ':' jika ingin mengekspor seluruh 128 chirp)
sig_1ch = data_total(1).value(ch_select, chirp_select, :);
sig_1ch = sig_1ch(:);

% Konversi eksplisit ke 16-bit signed integer (rentang -32768 s.d. 32767)
I_int16 = int16(round(real(sig_1ch)));
Q_int16 = int16(round(imag(sig_1ch)));

%% 3. Ekspor Format 1: Desimal Signed 16-bit ("I Q" per baris untuk $fscanf)
out_dec_file = fullfile(projectRoot, sprintf('tb_ch%d_chirp%d_dec16.txt', ch_select, chirp_select));
fid_dec = fopen(out_dec_file, 'wt');
if fid_dec == -1
    error('Gagal membuat file: %s', out_dec_file);
end
fprintf(fid_dec, '%d %d\n', [I_int16, Q_int16].');
fclose(fid_dec);

fprintf('Berhasil mengekspor %d sampel (Desimal 16-bit) ke:\n%s\n', numel(sig_1ch), out_dec_file);

%% 4. Ekspor Format 2: Hex 16-bit Two's Complement terpisah (untuk $readmemh)
% typecast ke uint16 mempertahankan pola bit two's complement (misal -1 -> FFFF)
I_hex16 = typecast(I_int16, 'uint16');
Q_hex16 = typecast(Q_int16, 'uint16');

out_hex_I = fullfile(projectRoot, sprintf('tb_ch%d_chirp%d_I_hex16.txt', ch_select, chirp_select));
out_hex_Q = fullfile(projectRoot, sprintf('tb_ch%d_chirp%d_Q_hex16.txt', ch_select, chirp_select));

fid_I = fopen(out_hex_I, 'wt');
if fid_I == -1, error('Gagal membuat file: %s', out_hex_I); end
fprintf(fid_I, '%04X\n', I_hex16);
fclose(fid_I);

fid_Q = fopen(out_hex_Q, 'wt');
if fid_Q == -1, error('Gagal membuat file: %s', out_hex_Q); end
fprintf(fid_Q, '%04X\n', Q_hex16);
fclose(fid_Q);

fprintf('Berhasil mengekspor %d sampel (Hex 16-bit) ke:\n%s\n%s\n', numel(sig_1ch), out_hex_I, out_hex_Q);