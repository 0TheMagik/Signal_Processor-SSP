%% 1. Radar & Dataset Parameters (Table 1 & Table 2)
fc          = 3.13344e9;       % Carrier frequency (Hz)
fs          = 491.52e6;        % Sampling frequency (Hz)
bandwidth   = 120e6;           % Chirp bandwidth (Hz)
pulsewidth  = 2.0835e-6;       % Pulse duration (s)
c           = 299792458;       % Speed of light (m/s)
Rc          = 227.66;          % Radar hardware range correction offset (m)
R_gate      = 0;               % For Data3, Range Gate 0 corresponds to 0 m

N_channel   = 8;               % Number of receiving channels
N_chirp     = 128;             % Pulses per file
N_sample    = 8192;            % Fast-time samples
num_files   = 8;               % 8 files = 1024 pulses (as described in Section 4)

chirp_rate  = bandwidth / pulsewidth;

%% 2. Load 8 Consecutive Files Using file_process
projectRoot = fileparts(mfilename('fullpath'));
addpath(fullfile(projectRoot, '附件：数据读取'));
rawPath = fullfile(projectRoot, '数据集', 'Data1', 'raw');

% Load 8 files starting from file index 1
data_total = file_process(rawPath, 1, num_files);

% Concatenate along the slow-time (pulse) dimension: [8 channels, 1024 pulses, 8192 fast-time]
total_pulses = num_files * N_chirp;
raw_data = zeros(N_channel, total_pulses, N_sample);

for i = 1:num_files
    idx_start = (i - 1) * N_chirp + 1;
    idx_end   = i * N_chirp;
    raw_data(:, idx_start:idx_end, :) = data_total(i).value;
end

%% 3. Digital Beamforming (DBF)
theta_rel = deg2rad(149.97 - 180); 

% Antenna element spacing (d = lambda / 2)
lambda = c / fc;
d = lambda / 2;

% Channel steering vector for 8 elements
ch_idx = (0:7).';
steering_vec = exp(1j * 2 * pi * d * sin(theta_rel) * ch_idx / lambda);
w = steering_vec / norm(steering_vec); % DBF weights

% Apply beamforming across the 8 channels
% raw_data has size [8, total_pulses, 8192]
dbf_data = zeros(total_pulses, N_sample);
for p = 1:total_pulses
    ch_slice = squeeze(raw_data(:, p, :)); % [8 x 8192]
    dbf_data(p, :) = w' * ch_slice;        % 1 x 8192
end

%% 4. Reference Chirp & Pulse Compression (Matched Filtering)
numRefSamples = round(pulsewidth * fs);
t_ref = (0:numRefSamples - 1)' / fs;
reference = exp(1j * pi * chirp_rate * t_ref.^2);

% Frequency-domain matched filter padded to fast-time FFT size
H_ref = conj(fft(reference, N_sample)).';

% Range compression
pc_matrix = ifft(fft(dbf_data, N_sample, 2) .* H_ref, [], 2);

range_profile = mean(abs(pc_matrix), 1);
% Axis calibration
fast_time_axis = (0:N_sample - 1) * (c / (2 * fs));
R_HRRP = fast_time_axis;
range_radial = R_gate + R_HRRP - Rc; % Eq. (1)

%% 6. Plotting
figure('Color', 'w', 'Position', [100, 100, 900, 600]);

subplot(2, 1, 1);
plot(R_HRRP, range_profile, 'b', 'LineWidth', 1.2);
grid on;
xlim([0, 2500]);
xlabel('Raw Instrument Range R_{HRRP} (m)');
ylabel('Amplitude');
title('1D Range Profile (Before Calibration)');

subplot(2, 1, 2);
plot(range_radial, range_profile, 'r', 'LineWidth', 1.2);
grid on;
% xlim([0, 2500]);
xlabel('Calibrated Slant Range R_{radial} (m)');
ylabel('Amplitude');
title('1D Range Profile (Calibrated: R_{radial} = R_{gate} + R_{HRRP} - R_c)');