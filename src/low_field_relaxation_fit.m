function low_field_relaxation_fit
% LOW_FIELD_RELAXATION_FIT
% MATLAB tool for fitting low-field NMR relaxation data.
%
% Supports:
%   1) T2 mono-exponential fit from CPMG decay
%   2) T1 inversion-recovery fit
%   3) T1 saturation-recovery fit
%
% Author: Festus M. Slade
% Repository: https://github.com/Festus0/low-field-relaxation-fit
% License: MIT

clear; clc; close all;

%% ================= USER SETTINGS =================
fit_type = 'T2';
% Options:
%   'T2'    = CPMG mono-exponential: S(t) = A*exp(-t/T2) + C
%   'T1_IR' = inversion recovery:    S(t) = A - B*exp(-t/T1)
%   'T1_SR' = saturation recovery:   S(t) = A*(1 - exp(-t/T1)) + C

time_unit = 'ms';   % for display only
save_outputs = true;

%% ================= LOAD DATA =================
[file, path] = uigetfile({'*.csv;*.txt;*.dat','Data files (*.csv,*.txt,*.dat)'}, ...
                         'Select relaxation data file');

if isequal(file,0)
    error('No file selected.');
end

fullfile_in = fullfile(path, file);

% Try robust import
raw = readmatrix(fullfile_in);

if isempty(raw) || size(raw,2) < 2
    error('File must contain at least 2 numeric columns: time, signal.');
end

t = raw(:,1);
y = raw(:,2);

% Remove NaNs
valid = ~(isnan(t) | isnan(y));
t = t(valid);
y = y(valid);

% Sort by time
[t, idx] = sort(t);
y = y(idx);

if numel(t) < 4
    error('Not enough valid data points for fitting.');
end

%% ================= INITIAL GUESSES =================
switch upper(fit_type)
    case 'T2'
        % S(t) = A*exp(-t/T2) + C
        C0  = min(y);
        A0  = max(y) - C0;
        T20 = max((max(t)-min(t))/3, eps);
        p0  = [A0, T20, C0];
        lb  = [0, 0, -Inf];
        ub  = [Inf, Inf, Inf];

        model_fun = @(p, x) p(1).*exp(-x./p(2)) + p(3);
        param_names = {'A','T2','C'};

    case 'T1_IR'
        % S(t) = A - B*exp(-t/T1)
        A0  = max(y);
        B0  = max(y) - min(y);
        T10 = max((max(t)-min(t))/3, eps);
        p0  = [A0, B0, T10];
        lb  = [-Inf, 0, 0];
        ub  = [ Inf, Inf, Inf];

        model_fun = @(p, x) p(1) - p(2).*exp(-x./p(3));
        param_names = {'A','B','T1'};

    case 'T1_SR'
        % S(t) = A*(1 - exp(-t/T1)) + C
        C0  = min(y);
        A0  = max(y) - C0;
        T10 = max((max(t)-min(t))/3, eps);
        p0  = [A0, T10, C0];
        lb  = [0, 0, -Inf];
        ub  = [Inf, Inf, Inf];

        model_fun = @(p, x) p(1).*(1 - exp(-x./p(2))) + p(3);
        param_names = {'A','T1','C'};

    otherwise
        error('Unknown fit_type. Use ''T2'', ''T1_IR'', or ''T1_SR''.');
end

%% ================= FIT =================
obj_fun = @(p) sum((y - model_fun(p,t)).^2);

opts = optimset('Display','off', 'MaxFunEvals', 1e5, 'MaxIter', 1e5);

% Use fminsearch if Optimization Toolbox is unavailable
try
    has_lsqcurvefit = exist('lsqcurvefit','file') == 2;
catch
    has_lsqcurvefit = false;
end

if has_lsqcurvefit
    opts_lsq = optimoptions('lsqcurvefit', ...
        'Display','off', ...
        'MaxFunctionEvaluations',1e5, ...
        'MaxIterations',1e5);
    pfit = lsqcurvefit(@(p,x) model_fun(p,x), p0, t, y, lb, ub, opts_lsq);
else
    warning('lsqcurvefit not found. Falling back to unconstrained fminsearch.');
    pfit = fminsearch(obj_fun, p0, opts);
end

yfit = model_fun(pfit, t);
residuals = y - yfit;

%% ================= GOODNESS OF FIT =================
SS_res = sum((y - yfit).^2);
SS_tot = sum((y - mean(y)).^2);
R2 = 1 - SS_res/SS_tot;
RMSE = sqrt(mean((y - yfit).^2));

% Approximate confidence intervals via Jacobian if lsqcurvefit available
ci95 = nan(numel(pfit), 2);
param_se = nan(size(pfit));

if has_lsqcurvefit
    try
        [~,~,resid,~,~,~,J] = lsqcurvefit(@(p,x) model_fun(p,x), pfit, t, y, lb, ub, opts_lsq);
        dof = max(length(y) - length(pfit), 1);
        mse = sum(resid.^2)/dof;
        covp = mse * inv(J'*J);
        param_se = sqrt(diag(covp))';
        ci95(:,1) = pfit(:) - 1.96*param_se(:);
        ci95(:,2) = pfit(:) + 1.96*param_se(:);
    catch
        warning('Could not compute confidence intervals.');
    end
end

%% ================= REPORT TO COMMAND WINDOW =================
fprintf('\n========================================\n');
fprintf('Low-field relaxation fit complete\n');
fprintf('File      : %s\n', file);
fprintf('Fit type  : %s\n', fit_type);
fprintf('R^2       : %.6f\n', R2);
fprintf('RMSE      : %.6g\n', RMSE);
fprintf('----------------------------------------\n');

for k = 1:numel(pfit)
    if all(~isnan(ci95(k,:)))
        fprintf('%-4s = %.6g   (95%% CI: %.6g to %.6g)\n', ...
            param_names{k}, pfit(k), ci95(k,1), ci95(k,2));
    else
        fprintf('%-4s = %.6g\n', param_names{k}, pfit(k));
    end
end
fprintf('========================================\n\n');

%% ================= PLOT =================
tfine = linspace(min(t), max(t), 1000);
yfine = model_fun(pfit, tfine);

figure('Color','w','Position',[100 100 900 650]);

subplot(2,1,1);
plot(t, y, 'o', 'LineWidth', 1.5, 'MarkerSize', 7); hold on;
plot(tfine, yfine, '-', 'LineWidth', 2);
grid on;
xlabel(['Time (' time_unit ')']);
ylabel('Signal');
title(sprintf('%s fit: %s', fit_type, file), 'Interpreter', 'none');
legend('Data','Fit','Location','best');

txt = sprintf('R^2 = %.5f\nRMSE = %.4g', R2, RMSE);
for k = 1:numel(pfit)
    txt = sprintf('%s\n%s = %.4g', txt, param_names{k}, pfit(k));
end
xpos = min(t) + 0.05*(max(t)-min(t));
ypos = min(y) + 0.75*(max(y)-min(y) + eps);
text(xpos, ypos, txt, 'FontSize', 10, 'BackgroundColor', 'w', 'EdgeColor', 'k');

subplot(2,1,2);
plot(t, residuals, 'o-', 'LineWidth', 1.2, 'MarkerSize', 5);
yline(0, '--');
grid on;
xlabel(['Time (' time_unit ')']);
ylabel('Residual');
title('Fit residuals');

%% ================= SAVE OUTPUTS =================
if save_outputs
    [~, base, ~] = fileparts(file);

    out_png = fullfile(path, [base '_' fit_type '_fit.png']);
    out_csv = fullfile(path, [base '_' fit_type '_results.csv']);

    exportgraphics(gcf, out_png, 'Resolution', 300);

    fid = fopen(out_csv, 'w');
    fprintf(fid, 'File,%s\n', file);
    fprintf(fid, 'FitType,%s\n', fit_type);
    fprintf(fid, 'R2,%.10g\n', R2);
    fprintf(fid, 'RMSE,%.10g\n', RMSE);

    for k = 1:numel(pfit)
        fprintf(fid, '%s,%.10g\n', param_names{k}, pfit(k));
        if all(~isnan(ci95(k,:)))
            fprintf(fid, '%s_CI_low,%.10g\n', param_names{k}, ci95(k,1));
            fprintf(fid, '%s_CI_high,%.10g\n', param_names{k}, ci95(k,2));
        end
    end

    fprintf(fid, '\nTime,Signal,Fitted,Residual\n');
    for i = 1:numel(t)
        fprintf(fid, '%.10g,%.10g,%.10g,%.10g\n', t(i), y(i), yfit(i), residuals(i));
    end
    fclose(fid);

    fprintf('Saved figure : %s\n', out_png);
    fprintf('Saved results: %s\n', out_csv);
end
