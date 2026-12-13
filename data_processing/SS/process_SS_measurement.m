% This function is intended to be used by the GUI to calculate result of SS, so
% calling the calculation from the control software is as simple as possible.
% Script laods measurement, sets verbosity off, non-visible plots, calls
% calculation using P_SS, print out results to console ouput.
%
% Script process every reading, or only the optional 1 reading according to the reading_index parameter.
%
% Outputs values:
%   A_rms_values: vector of amplitudes based on RMS for each reading
%   A_fft_values: vector of amplitudes based on RMS for each reading
%   A_rms_mean: mean of A_rms_values
%   A_fft_mean: mean of A_fft_values

function [A_rms_values, A_fft_values, A_rms_mean, A_fft_mean] = process_SS_measurement(infofile, reading_index)
    % Parse and check inputs %<<<1
    if isempty(infofile) || ~ischar(infofile) || ~isfile(infofile)
        error('process_SS_measurement: info file %s does not exist!', infofile);
    end
    if not(exist('reading_index', 'var'))
        reading_index = 0; % 0 means all readings
    end
    if isempty(reading_index)
        reading_index = 0; % 0 means all readings
    end
    if ~isnumeric(reading_index) || ~isreal(reading_index) || ~isscalar(reading_index) || ...
            ~isfinite(reading_index) || reading_index ~= fix(reading_index)
        error('process_SS_measurement: reading index must be an integer.');
    end

    % find out which readings to process  %<<<1
                                                                % directories = get_SS_sample_directories(infoload(infofile));
    directories = infogettextmatrix(infoload(infofile), 'TWM data directory relative');
    if isempty(directories)
        error('process_SS_measurement: no readings found in info file %s. Maybe failed measurement?', infofile);
    end
    if reading_index > numel(directories) || reading_index < 0
        error('process_SS_measurement: reading index must be an integer from 0 to %d (0 means all readings).', numel(directories));
    end
    if reading_index == 0
        reading_index = 1:numel(directories);
    end

    % start calculation for selected readings %<<<1
    [outdir, fn] = fileparts(infofile);
    if isempty(outdir)
        outdir = '.';
    end
    A_rms_values = zeros(1, numel(reading_index));
    A_fft_values = zeros(1, numel(reading_index));
    for idx = reading_index
        % TODO: it would be usefull the read_M_SS_from_sampled_data function
        % could read all needed readings at once, maybe as array of M_SS.
        [M_SS, FR_fit, CE_fit] = read_M_SS_from_sampled_data(infofile, idx, 0);
        M_SS.verbose.v = 1;
        M_SS.plot.v = 1;
        M_SS.plot_visible.v = 'off';
        M_SS.output_path.v = outdir;
        M_SS.label.v = sprintf('%s_reading_%03d', fn, idx);
        [A_rms, A_fft] = P_SS(M_SS, FR_fit, CE_fit);
        A_rms_values(idx) = A_rms;
        A_fft_values(idx) = A_fft;
    end

    A_rms_mean = mean(A_rms_values);
    A_fft_mean = mean(A_fft_values);

    % Print results
    format long;
    disp('A_rms_values:')
    disp(A_rms_values)
    disp('A_fft_values:')
    disp(A_fft_values)

    fprintf('A_rms_mean: %.9g\n', A_rms_mean);
    fprintf('A_fft_mean: %.9g\n', A_fft_mean);
    fprintf('FINISHEDCR\n');
    format
end % function

% vim settings modeline: vim: foldmarker=%<<<,%>>> fdm=marker fen ft=matlab
