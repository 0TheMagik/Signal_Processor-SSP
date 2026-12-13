%% Radar LFM Parameter 
fc = 3.13344e9;                         % Carrier Frequency
fs = 491.52e6;                          % Sampling frequency
bandwidth = 120e6;                      % Bandwidth
pulsewidth = 2.0835e-6;                 % Pulsewidth

chirp_rate = bandwidth / pulsewidth;    % Chirp rate
numReferenceSamples = round(pulsewidth * fs); % 1024 sampel

referenceTime = (0:numReferenceSamples - 1).' / fs;
reference = exp(1j * pi * chirp_rate * referenceTime.^2);

% Matched Filter Impulse Response: time-reversed & complex conjugate
% h[n] = conj(s[N-1-n]) agar konvolusi FIR menghasilkan pulse compression
h_matched = conj(flip(reference));

% (Opsional) Aktifkan baris di bawah jika ingin menekan sidelobe dengan Hamming window:
% h_matched = h_matched .* hamming(numReferenceSamples);

inPhase = real(h_matched);
quadrature = imag(h_matched);

%% Plot Reference / Matched Filter Coefficients
figure('Name','Matched Filter Coefficients');
subplot(2,1,1);
plot(referenceTime * 1e6, inPhase);
title('Matched Filter Coeffs - In-Phase (h_I)');
xlabel('Time (\mus)');
ylabel('Amplitude');
grid on;

subplot(2,1,2);
plot(referenceTime * 1e6, quadrature);
title('Matched Filter Coeffs - Quadrature (h_Q)');
xlabel('Time (\mus)');
ylabel('Amplitude');
grid on;

%% 16-bit Signed Conversion & Export to Vivado .coe Files
% Konversi ke 16-bit signed integer (-32768 s.d. 32767)
inPhaseInt16    = int16(round(inPhase * 32767));
quadratureInt16 = int16(round(quadrature * 32767));

% Tentukan folder output (fallback ke folder kerja saat ini jika dijalankan dari Live Script/Command Window)
outputDirectory = fileparts(mfilename('fullpath'));
if isempty(outputDirectory)
    outputDirectory = pwd;
end

inPhaseCoeFile    = fullfile(outputDirectory, 'Signal/LFM_matched_I.coe');
quadratureCoeFile = fullfile(outputDirectory, 'Signal/LFM_matched_Q.coe');

% Tulis berkas .coe menggunakan fungsi bantu
write_fir_coe(inPhaseCoeFile, inPhaseInt16);
write_fir_coe(quadratureCoeFile, quadratureInt16);

fprintf('Berhasil menulis %d koefisien I ke:\n%s\n', numel(inPhaseInt16), inPhaseCoeFile);
fprintf('Berhasil menulis %d koefisien Q ke:\n%s\n', numel(quadratureInt16), quadratureCoeFile);

%% Helper Function: Write Xilinx FIR Compiler .coe File (Radix 10)
function write_fir_coe(filename, coeffs)
    fileId = fopen(filename, 'wt');
    if fileId == -1
        error('LFM:OpenFailed', 'Could not create output file "%s".', filename);
    end
    cleanup = onCleanup(@() fclose(fileId));
    
    fprintf(fileId, 'radix=10;\n');
    fprintf(fileId, 'coefdata=\n');
    fprintf(fileId, '%d,\n', coeffs(1:end-1));
    fprintf(fileId, '%d;\n', coeffs(end));
end
