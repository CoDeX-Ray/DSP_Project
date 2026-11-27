%% Digital Signal Sampling and Aliasing Simulator
% Project 05 - Digital Signal Processing (BS Computer Engineering)
% Samar State University
%
% Description:
%   Interactive terminal-based MATLAB simulator that compares a high-resolution
%   reference sinusoid with discrete samples taken at adjustable sampling rates.
%   Computes the one-sided FFT spectrum, checks the Nyquist sampling criterion,
%   estimates apparent (aliased) frequencies, and runs a 4-case comparison table.

clear; clc; close all;

while true
    clc;
    print_banner();
    fprintf('  [1] Run Custom Simulation (Enter your own f, fs, A, T)\n');
    fprintf('  [2] Run Standard Test Cases & Comparison Table (Below / At / Above 2*f)\n');
    fprintf('  [3] Exit Simulator\n');
    fprintf('  =========================================================================\n');
    
    choice = input('  Select an option (1-3): ');
    
    if isempty(choice) || ~isnumeric(choice)
        continue;
    end
    
    switch choice
        case 1
            fprintf('\n  --- CUSTOM SIMULATION SETUP ---------------------------------------------\n');
            fprintf('  Suggested signal frequencies (f)   : 50, 100, 200, or 400 Hz\n');
            fprintf('  Suggested sampling frequencies (fs): 100, 200, 500, 1000, or 2000 Hz\n\n');
            
            f  = get_valid_input('  Enter Signal Frequency f (Hz) [default 100]: ', 100);
            fs = get_valid_input('  Enter Sampling Frequency fs (Hz) [default 500]: ', 500);
            A  = get_valid_input('  Enter Amplitude A [default 1]: ', 1);
            T  = get_valid_input('  Enter Simulation Duration T in sec (0.05-0.1) [default 0.05]: ', 0.05);
            
            res = run_simulation(f, fs, A, T, true);
            print_single_result(res);
            
            fprintf('\n  Press Enter to return to the main menu...');
            input('', 's');
            
        case 2
            fprintf('\n  --- RUNNING STANDARD NYQUIST & ALIASING TEST CASES ----------------------\n');
            fprintf('  Using A = 1, T = 0.05 s across 4 key conditions...\n\n');
            
            % Test cases using Project 05 suggested frequencies:
            % Case 1: Below Nyquist (aliases to 0 Hz DC)
            % Case 2: Below Nyquist (aliases to non-zero 100 Hz)
            % Case 3: Exactly at Nyquist Boundary (2*f)
            % Case 4: Above Nyquist (accurate sampling)
            test_cases = [
                100,  100, 1, 0.05;   % Below 2*f (100 < 200) -> aliases to 0 Hz
                400,  500, 1, 0.05;   % Below 2*f (500 < 800) -> aliases to 100 Hz
                100,  200, 1, 0.05;   % At Nyquist boundary (200 == 2*100)
                100, 1000, 1, 0.05    % Above Nyquist (1000 > 200) -> 100 Hz
            ];
            
            num_cases = size(test_cases, 1);
            results = struct([]);
            
            for k = 1:num_cases
                f_k  = test_cases(k, 1);
                fs_k = test_cases(k, 2);
                A_k  = test_cases(k, 3);
                T_k  = test_cases(k, 4);
                
                res = run_simulation(f_k, fs_k, A_k, T_k, true);
                if k == 1
                    results = res;
                else
                    results(k) = res;
                end
            end
            
            print_comparison_table(results);
            fprintf('\n  All 4 figures are open for inspection and report screenshots.\n');
            fprintf('  Press Enter to return to the main menu...');
            input('', 's');
            
        case 3
            fprintf('\n  Exiting Digital Signal Sampling & Aliasing Simulator. Good luck!\n\n');
            break;
            
        otherwise
            fprintf('\n  Invalid selection. Press Enter and choose 1, 2, or 3...');
            input('', 's');
    end
end

%% ========================================================================
%  HELPER FUNCTIONS
%  ========================================================================

function print_banner()
    disp('  =========================================================================');
    disp('     ____  ____  ____    ____ ___ __  __ _   _ _        _  _____ ___  ____ ');
    disp('    |  _ \/ ___||  _ \  / ___|_ _|  \/  | | | | |      / \|_   _/ _ \|  _ \');
    disp('    | | | \___ \| |_) | \___ \| || |\/| | | | | |     / _ \ | || | | | |_) |');
    disp('    | |_| |___) |  __/   ___) | || |  | | |_| | |___ / ___ \| || |_| |  _ < ');
    disp('    |____/|____/|_|     |____/___|_|  |_|\___/|_____/_/   \_\_| \___/|_| \_\');
    disp('                                                                           ');
    disp('        DIGITAL SIGNAL SAMPLING & ALIASING SIMULATOR  |  PROJECT 05        ');
    disp('           BS Computer Engineering  -  Digital Signal Processing           ');
    disp('  =========================================================================');
end

function val = get_valid_input(prompt_str, default_val)
    raw = input(prompt_str);
    if isempty(raw) || ~isnumeric(raw) || raw <= 0
        val = default_val;
        fprintf('    -> Using default: %.4g\n', val);
    else
        val = raw;
    end
end

function res = run_simulation(f, fs, A, T, make_plot)
    % 1. High-resolution reference time vector & continuous-like sinusoid
    f_ref = max(20 * max(f, fs), 10000);
    t_ref = 0 : (1 / f_ref) : T;
    x_ref = A * sin(2 * pi * f * t_ref);
    
    % 2. Sample times & discrete-time sampled sinusoid
    t_s = 0 : (1 / fs) : T;
    x_s = A * sin(2 * pi * f * t_s);
    N   = length(x_s);
    
    % 3. Nyquist threshold check
    f_nyquist = 2 * f;
    if fs > f_nyquist
        status = 'ABOVE Nyquist (Valid)';
    elseif abs(fs - f_nyquist) < 1e-9
        status = 'AT Nyquist Boundary';
    else
        status = 'BELOW Nyquist (Aliased)';
    end
    
    % 4. Theoretical apparent (aliased) frequency: |f - round(f/fs)*fs|
    f_alias_theory = abs(f - round(f / fs) * fs);
    
    % 5. One-sided FFT magnitude spectrum of sampled signal
    X = fft(x_s);
    P2 = abs(X) / N;
    half_N = floor(N / 2) + 1;
    P1 = P2(1:half_N);
    if half_N > 2
        P1(2:end-1) = 2 * P1(2:end-1);
    elseif half_N == 2 && mod(N, 2) ~= 0
        P1(2) = 2 * P1(2);
    end
    freq_axis = fs * (0:(half_N - 1)) / N;
    
    % Estimate peak frequency from FFT
    [peak_mag, idx] = max(P1);
    if peak_mag < 1e-6
        f_fft_peak = NaN; % Sampled at zero-crossings (near-zero amplitude)
    else
        f_fft_peak = freq_axis(idx);
    end
    
    % Store results
    res.f              = f;
    res.fs             = fs;
    res.A              = A;
    res.T              = T;
    res.N              = N;
    res.f_nyquist      = f_nyquist;
    res.status         = status;
    res.f_alias_theory = f_alias_theory;
    res.f_fft_peak     = f_fft_peak;
    
    % 6. Plot time-domain and frequency-domain representations
    if make_plot
        fig_title = sprintf('f = %g Hz | fs = %g Hz | %s', f, fs, status);
        figure('Name', fig_title, 'Color', 'w', 'NumberTitle', 'off');
        
        % Subplot 1: Time-Domain Comparison
        subplot(2, 1, 1);
        plot(t_ref, x_ref, 'b-', 'LineWidth', 1.2); hold on;
        stem(t_s, x_s, 'r', 'filled', 'MarkerSize', 5, 'LineWidth', 1.1);
        
        % Overlay reconstructed/aliased sinusoid when aliased (and non-zero)
        if fs < f_nyquist && f_alias_theory > 0
            x_alias = A * sin(2 * pi * f_alias_theory * t_ref);
            % Match phase sign if folded
            if mod(round(f / fs), 2) == 1 && (f - round(f / fs) * fs) < 0
                x_alias = -x_alias;
            end
            plot(t_ref, x_alias, 'g--', 'LineWidth', 1.2);
            legend('Reference Sinusoid', 'Sampled Points', ...
                   sprintf('Apparent Aliased Wave (%g Hz)', f_alias_theory), ...
                   'Location', 'northeast');
        else
            legend('Reference Sinusoid', 'Sampled Points', 'Location', 'northeast');
        end
        hold off;
        grid on;
        ylim([-1.35 * A, 1.35 * A]);
        xlabel('Time (s)');
        ylabel('Amplitude');
        title(sprintf('Time Domain: f = %g Hz, fs = %g Hz, Nyquist = %g Hz [%s]', ...
              f, fs, f_nyquist, status));
        
        % Subplot 2: Frequency-Domain Magnitude Spectrum
        subplot(2, 1, 2);
        stem(freq_axis, P1, 'b', 'filled', 'LineWidth', 1.3); hold on;
        yl = ylim;
        if yl(2) < A
            ylim([0, 1.25 * A]);
            yl = ylim;
        end
        line([fs/2, fs/2], yl, 'Color', 'r', 'LineStyle', '--', 'LineWidth', 1.2);
        hold off;
        grid on;
        xlim([0, max(fs/2 * 1.1, 10)]);
        xlabel('Frequency (Hz)');
        ylabel('Magnitude |X(f)|');
        if isnan(f_fft_peak)
            title('One-Sided FFT Spectrum (Zero-Crossing Sampling: ~0 Amplitude)');
        else
            title(sprintf('One-Sided FFT Spectrum (Detected Peak = %.1f Hz | Theoretical Apparent = %.1f Hz)', ...
                  f_fft_peak, f_alias_theory));
        end
        legend('Sampled Spectrum', sprintf('Folding Limit fs/2 = %g Hz', fs/2), ...
               'Location', 'northeast');
    end
end

function print_single_result(res)
    fprintf('\n  =========================================================================\n');
    fprintf('  SIMULATION SUMMARY\n');
    fprintf('  -------------------------------------------------------------------------\n');
    fprintf('  Signal Frequency (f)       : %.2f Hz\n', res.f);
    fprintf('  Sampling Frequency (fs)    : %.2f Hz\n', res.fs);
    fprintf('  Nyquist Threshold (2*f)    : %.2f Hz\n', res.f_nyquist);
    fprintf('  Nyquist Status             : %s\n', res.status);
    fprintf('  Total Samples (N)          : %d\n', res.N);
    fprintf('  Theoretical Apparent Freq  : %.2f Hz\n', res.f_alias_theory);
    if isnan(res.f_fft_peak)
        fprintf('  FFT Estimated Peak Freq    : N/A (sampled at zero crossings)\n');
    else
        fprintf('  FFT Estimated Peak Freq    : %.2f Hz\n', res.f_fft_peak);
    end
    fprintf('  =========================================================================\n');
end

function print_comparison_table(results)
    fprintf('  =====================================================================================================\n');
    fprintf('  %-6s | %-8s | %-8s | %-11s | %-24s | %-13s | %-13s\n', ...
            'Case', 'f (Hz)', 'fs (Hz)', 'Nyquist 2f', 'Condition', 'Theory Alias', 'FFT Peak');
    fprintf('  -----------------------------------------------------------------------------------------------------\n');
    for k = 1:length(results)
        r = results(k);
        if isnan(r.f_fft_peak)
            fft_str = '0 Amp (Zero-X)';
        else
            fft_str = sprintf('%.1f Hz', r.f_fft_peak);
        end
        fprintf('  %-6d | %-8.1f | %-8.1f | %-11.1f | %-24s | %-13.1f | %-13s\n', ...
                k, r.f, r.fs, r.f_nyquist, r.status, r.f_alias_theory, fft_str);
    end
    fprintf('  =====================================================================================================\n');
end
