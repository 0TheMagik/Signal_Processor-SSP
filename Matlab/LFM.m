
%% Radar LFM Parameter 
fc = 3.13344e9;                         % Carrier Frequency
fs = 491.52e6;                          % Sampling frequency
bandwidth = 120e6;                      % Bandwidth
pulsewidth = 2.0835e-6;                 % Pulsewidth

chirp_rate = bandwidth / pulsewidth;    % Chirp rate
numReferenceSamples = round(pulsewidth * fs);

referenceTime = (0:numReferenceSamples - 1).' / fs;
reference = exp(1j * pi * chirp_rate * referenceTime.^2);

inPhase = real(reference);
quadrature = imag(reference);

figure('Name','Reference Signal');
% figure('Name', 'LFM In-Phase Signal');
subplot(2,1,1);
plot(referenceTime * 1e6 ,inPhase);
title('Reference Signal - In-Phase')
xlabel('Time (\mus)');
ylabel('Amplitude');
grid on;

subplot(2,1,2);
% figure('Name', 'LFM Quadrature Signal');
plot(referenceTime * 1e6 ,quadrature);
title('Reference Signal - Quadrature')
xlabel('Time (\mus)');
ylabel('Amplitude');
grid on;

%% 16-bit Conversion

% % Convert normalized I/Q values to signed 16-bit two's-complement words.
% inPhaseInt16 = int16(round(inPhase * 32767));
% quadratureInt16 = int16(round(quadrature * 32767));
% 
% % Write one 16-bit hexadecimal word per line for each signal.
% outputDirectory = fileparts(mfilename('fullpath'));
% inPhaseFile = fullfile(outputDirectory, 'LFM_I_int16.hex');
% quadratureFile = fullfile(outputDirectory, 'LFM_Q_int16.hex');
% 
% fileId = fopen(inPhaseFile, 'wt');
% if fileId == -1
%     error('LFM:OpenFailed', 'Could not create output file "%s".', inPhaseFile);
% end
% cleanup = onCleanup(@() fclose(fileId));
% fprintf(fileId, '%04X\n', typecast(inPhaseInt16, 'uint16'));
% clear cleanup;
% 
% fileId = fopen(quadratureFile, 'wt');
% if fileId == -1
%     error('LFM:OpenFailed', 'Could not create output file "%s".', quadratureFile);
% end
% cleanup = onCleanup(@() fclose(fileId));
% fprintf(fileId, '%04X\n', typecast(quadratureInt16, 'uint16'));
% clear cleanup;
% 
% fprintf('Wrote %d I samples to:\n%s\n', numel(inPhaseInt16), inPhaseFile);
% fprintf('Wrote %d Q samples to:\n%s\n', numel(quadratureInt16), quadratureFile);
