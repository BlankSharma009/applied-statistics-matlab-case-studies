% --- Base Rate ---
lambda_per_metre = 2.6; 

% --- (a) Exactly two defects in a single metre ---
% Use poisspdf for exact probabilities P(X = k)
mu_a = lambda_per_metre * 1; 
k_a = 2;
prob_a = poisspdf(k_a, mu_a);

fprintf('(a) Probability of exactly 2 defects in 1m: %.4f (or %.2f%%)\n', prob_a, prob_a * 100);

% --- (b) More than eight defects in a 5-metre length ---
% Use poisscdf for cumulative probabilities P(X <= k)
% We want P(X > 8), which is 1 - P(X <= 8)
mu_b = lambda_per_metre * 5; 
k_b = 8;
prob_b = 1 - poisscdf(k_b, mu_b);

fprintf('(b) Probability of more than 8 defects in 5m: %.4f (or %.2f%%)\n', prob_b, prob_b * 100);

% --- (c) Fewer than twenty defects in a 10-metre length ---
% We want P(X < 20), which is exactly the same as P(X <= 19) since it's discrete
mu_c = lambda_per_metre * 10; 
k_c = 19;
prob_c = poisscdf(k_c, mu_c);

fprintf('(c) Probability of fewer than 20 defects in 10m: %.4f (or %.2f%%)\n', prob_c, prob_c * 100);
% 2(B)
% ## Data Given
viscosity = [33.75, 33.05, 34.00, 33.81, 33.46,34.02, 33.58, 33.27, 33.49, 33.20, 34.62, 33.00, 33.54, 34.12, 33.84];
target_mu = 34.0;
LSL = 33.0; 
USL = 35.0; 
n = length(viscosity);
% ### Descriptive Statistics
x_bar  = mean(viscosity);
x_med  = median(viscosity);
s      = std(viscosity);
v_min  = min(viscosity);
v_max  = max(viscosity);
Q1     = prctile(viscosity, 25);
Q3     = prctile(viscosity, 75);
IQR    = Q3 - Q1;

fprintf('--- STEP 1: Descriptive Statistics ---\n');
fprintf('Count (n) : %d\n', n);
fprintf('Mean      : %.4f secs\n', x_bar);
fprintf('Median    : %.4f secs\n', x_med);
fprintf('Std Dev   : %.4f secs\n', s);
fprintf('Min - Max : %.2f - %.2f secs\n', v_min, v_max);
% ### Visualization
figure('Color', 'w', 'Position', [100, 100, 900, 400]);

% Subplot 1: Boxplot with Individual Data Points
subplot(1,3,1);
boxchart(viscosity, 'BoxFaceColor', [0.2 0.6 0.8]);
hold on;
% Overlay the data points using swarmchart for better visibility (prevents overlap)
swarmchart(ones(size(viscosity)), viscosity, 25, 'k', 'filled', 'MarkerFaceAlpha', 0.6);
hold off;
title('Boxplot of Viscosity');
ylabel('Seconds');
grid on;

% Subplot 2: Histogram
subplot(1,3,2);
histogram(viscosity, 5, 'FaceColor', [0.3 0.4 0.7]);
title('Histogram');
xlabel('Viscosity (secs)');
ylabel('Frequency');
grid on;

% Subplot 3: Normal Q-Q Plot (for Model Assumption checking)
subplot(1,3,3);
qqplot(viscosity);
title('Normal Q-Q Plot');
grid on;
% ### Outlier Detection and Decision
lower_bound = Q1 - 1.5 * IQR;
upper_bound = Q3 + 1.5 * IQR;
outliers = viscosity(viscosity < lower_bound | viscosity > upper_bound);

fprintf('\n--- STEP 3: Outlier Detection ---\n');
fprintf('IQR Bounds: [%.3f, %.3f]\n', lower_bound, upper_bound);
if isempty(outliers)
    fprintf('Decision: No outliers detected. Proceeding with full dataset (n=15).\n');
    clean_data = viscosity;
else
    fprintf('Outliers found: '); disp(outliers);
    fprintf('Decision: Removing outliers to prevent skewing the small sample size.\n');
    clean_data = viscosity(viscosity >= lower_bound & viscosity <= upper_bound);
end

% Update parameters based on cleaned data
n_clean = length(clean_data);
x_bar_clean = mean(clean_data);
s_clean = std(clean_data);
% ### Pearson's Chi Sqaure Test
% --- STEP 4: Model Selection & Assumption Checks ---
fprintf('\n--- STEP 4: Model Selection & Assumption Checks ---\n');

% 1. Pearson's Chi-Square Test for Normality with Custom Bins
min_val = floor(min(clean_data) * 10) / 10;
max_val = ceil(max(clean_data) * 10) / 10;
custom_edges = linspace(min_val, max_val, 4); % Creates 3 bins

[h_norm, p_norm, stats_norm] = chi2gof(clean_data, 'Edges', custom_edges, ...
    'CDF', @(z) normcdf(z, mean(clean_data), std(clean_data)), ...
    'NParams', 2);

fprintf('1. Normality Check (Pearson''s Chi-Square):\n');
fprintf('   p-value = %.4f\n', p_norm);

if h_norm == 0
    fprintf('   Result: Fail to reject H0. Data is normally distributed.\n');
else
    fprintf('   Result: Reject H0. Data deviates from normality.\n');
end
% ### Extra Test 
% --- STEP 4: Model Selection & Assumption Checks ---
fprintf('\n--- STEP 4: Model Selection & Assumption Checks ---\n');

% 1. Normality Check using Lilliefors Test (ideal for small n)
[h_norm, p_norm] = lillietest(clean_data);

fprintf('1. Normality Check (Lilliefors Test):\n');
fprintf('   p-value = %.4f\n', p_norm);

if h_norm == 0
    fprintf('   Result: Fail to reject H0. Data is normally distributed.\n');
else
    fprintf('   Result: Reject H0. Data deviates from normality.\n');
end
% ### Variance Check
target_variance = 1.0; 
[h_var, p_var] = vartest(clean_data, target_variance);
fprintf('\n2. Variance Check (One-Sample Variance Test vs target %.2f):\n', target_variance);
fprintf('   p-value = %.4f\n', p_var);
if h_var == 0
    fprintf('   Result: Fail to reject H0. Variance is consistent with the target.\n');
else
    fprintf('   Result: Reject H0. Variance significantly differs from the target.\n');
end
% ### One Sample T test
df = n_clean - 1;
alpha = 0.05;
t_stat = (x_bar_clean - target_mu) / (s_clean / sqrt(n_clean));
t_crit = tinv(1 - alpha/2, df);
p_value = 2 * (1 - tcdf(abs(t_stat), df));

fprintf('\n(a) Does the mean seem on target (34s)?\n');
fprintf('    t-statistic = %.4f (Critical t = +/-%.4f)\n', t_stat, t_crit);
fprintf('    p-value     = %.4f\n', p_value);
if abs(t_stat) > t_crit
    fprintf('    Conclusion  : Reject H0. The mean viscosity is statistically OFF target.\n');
else
    fprintf('    Conclusion  : Fail to reject H0. The mean viscosity is ON target.\n');
end
% --- (b) 95% Confidence Interval for Population Mean ---
t_margin = t_crit * (s_clean / sqrt(n_clean));
ci_lower = x_bar_clean - t_margin;
ci_upper = x_bar_clean + t_margin;

fprintf('\n(b) 95%% Confidence Interval for the Population Mean:\n');
fprintf('    95%% CI = [%.4f, %.4f] seconds\n', ci_lower, ci_upper);
% --- (c) Percentage Outside Specification in the Long Run ---
prob_below = normcdf(LSL, x_bar_clean, s_clean);
prob_above = 1 - normcdf(USL, x_bar_clean, s_clean);
pct_outside = (prob_below + prob_above) * 100;

fprintf('\n(c) Percentage of batches likely outside specification:\n');
fprintf('    Probability below LSL (%.1f) : %.2f%%\n', LSL, prob_below * 100);
fprintf('    Probability above USL (%.1f) : %.2f%%\n', USL, prob_above * 100);
fprintf('    Total Out-of-Spec Rate       : %.2f%%\n', pct_outside);
% ### Visualization
visc = [33.75 33.05 34.00 33.81 33.46 34.02 33.58 33.27 33.49 33.20 ...
        34.62 33.00 33.54 34.12 33.84]';                 % 15 batches
target_mu = 34;                                          % target mean (s)
LSL = target_mu - 1;   USL = target_mu + 1;              % specification limits
alpha = 0.05;                                            % significance level
 
% Outlier check with the 1.5 x IQR box-plot rule; "clean" = inside the fences
Qv   = prctile(visc, [25 75]);
IQRv = Qv(2) - Qv(1);
inside     = visc >= Qv(1) - 1.5*IQRv & visc <= Qv(2) + 1.5*IQRv;
data_clean = visc(inside);
fprintf('Outliers found: %d | Observations kept: %d\n', sum(~inside), numel(data_clean));
 
n_clean     = numel(data_clean);
x_bar_clean = mean(data_clean);
s_clean     = std(data_clean);
df          = n_clean - 1;
 
% (a) One-sample t-test:  H0: mu = 34   vs   H1: mu ~= 34
t_stat = (x_bar_clean - target_mu) / (s_clean / sqrt(n_clean));
t_crit = tinv(1 - alpha/2, df);
p_val  = 2 * (1 - tcdf(abs(t_stat), df));
 
% (b) 95% confidence interval for the population mean
t_margin = t_crit * s_clean / sqrt(n_clean);
CI = [x_bar_clean - t_margin, x_bar_clean + t_margin];
 
% (c) Percentage outside the specification (Normal model with sample mean and SD)
p_below     = normcdf(LSL, x_bar_clean, s_clean);
p_above     = 1 - normcdf(USL, x_bar_clean, s_clean);
pct_outside = (p_below + p_above) * 100;
 
fprintf('Mean = %.4f, SD = %.4f, SE = %.4f\n', x_bar_clean, s_clean, s_clean/sqrt(n_clean));
fprintf('(a) t = %.4f, df = %d, t critical = %.4f, p = %.6f\n', t_stat, df, t_crit, p_val);
if p_val < alpha
    fprintf('    Reject H0: the mean is NOT on target.\n');
else
    fprintf('    Fail to reject H0: no evidence the mean is off target.\n');
end
fprintf('(b) 95%% CI = [%.4f, %.4f]\n', CI);
fprintf('(c) P(X < %.0f) = %.4f, P(X > %.0f) = %.4f, total outside = %.2f%%\n', ...
        LSL, p_below, USL, p_above, pct_outside);
 
%%\ --- FIGURE 1: Hypothesis Test for Population Mean (Part a) ---
figure('Name', 'Hypothesis Test - Part (a)', 'Color', 'w');
x_lim  = max(4, ceil(abs(t_stat)) + 1);                  % keeps the observed t inside the plot
x_vals = linspace(-x_lim, x_lim, 500);
y_vals = tpdf(x_vals, df);
plot(x_vals, y_vals, 'LineWidth', 2, 'Color', [0 0.447 0.741]);
hold on;
 
% Shade critical regions (closed polygons: start and end on the x-axis)
x_crit_left  = linspace(-x_lim, -t_crit, 100);
x_crit_right = linspace(t_crit, x_lim, 100);
fill([x_crit_left(1),  x_crit_left,  x_crit_left(end)],  [0, tpdf(x_crit_left,  df), 0], ...
     'r', 'FaceAlpha', 0.3, 'EdgeColor', 'none');
fill([x_crit_right(1), x_crit_right, x_crit_right(end)], [0, tpdf(x_crit_right, df), 0], ...
     'r', 'FaceAlpha', 0.3, 'EdgeColor', 'none');
 
% Observed t-statistic and critical values
xline(t_stat, '--r', 'LineWidth', 2, 'Label', sprintf('Observed t = %.2f', t_stat), ...
      'LabelVerticalAlignment', 'top', 'FontWeight', 'bold');
xline(-t_crit, ':k', 'LineWidth', 1.5);
xline(t_crit, ':k', 'LineWidth', 1.5, 'Label', sprintf('Critical t = +/-%.2f', t_crit), ...
      'LabelVerticalAlignment', 'middle');
 
title(sprintf('One-Sample t-Test Rejection Region (Part a), p = %.4f', p_val), ...
      'FontSize', 12, 'FontWeight', 'bold');
xlabel('t-statistic Value');
ylabel('Probability Density');
grid on;
hold off;
 
%%\ --- FIGURE 2: 95% Confidence Interval vs Target (Part b) ---
figure('Name', 'Confidence Interval - Part (b)', 'Color', 'w');
errorbar(1, x_bar_clean, t_margin, 'ks', 'MarkerSize', 8, 'MarkerFaceColor', 'b', 'LineWidth', 2);
hold on;
yline(target_mu, '--r', 'LineWidth', 2, 'Label', sprintf('Target Mean (%.1f s)', target_mu), ...
      'LabelHorizontalAlignment', 'left', 'FontWeight', 'bold');
text(1.04, x_bar_clean, sprintf('Mean = %.3f', x_bar_clean), 'FontSize', 10);
text(1.04, CI(1), sprintf('Lower = %.3f', CI(1)), 'FontSize', 10);
text(1.04, CI(2), sprintf('Upper = %.3f', CI(2)), 'FontSize', 10);
 
xlim([0.5, 1.5]);
ylim([min(CI(1), target_mu) - 0.3, max(CI(2), target_mu) + 0.3]);
set(gca, 'XTick', 1, 'XTickLabel', {'Sample Mean'});      % FIXED: was set(xticks(1), ...)
ylabel('Viscosity (seconds)');
title('95% Confidence Interval for Population Mean (Part b)', 'FontSize', 12, 'FontWeight', 'bold');
grid on;
hold off;
 
%%\ --- FIGURE 3: Process Capability & Out-of-Spec Tails (Part c) ---
figure('Name', 'Process Capability - Part (c)', 'Color', 'w');
x_spec = linspace(31.5, 36.5, 500);
y_spec = normpdf(x_spec, x_bar_clean, s_clean);
plot(x_spec, y_spec, 'LineWidth', 2, 'Color', [0 0.5 0]);
hold on;
 
% Shade out-of-spec tails (closed polygons)
x_below = linspace(31.5, LSL, 100);
x_above = linspace(USL, 36.5, 100);
fill([x_below(1), x_below, x_below(end)], [0, normpdf(x_below, x_bar_clean, s_clean), 0], ...
     'r', 'FaceAlpha', 0.4, 'EdgeColor', 'none');
fill([x_above(1), x_above, x_above(end)], [0, normpdf(x_above, x_bar_clean, s_clean), 0], ...
     'r', 'FaceAlpha', 0.4, 'EdgeColor', 'none');
 
% Specification limits and target
xline(LSL, '-r', 'LineWidth', 2, 'Label', sprintf('LSL = %.1f s', LSL), 'LabelVerticalAlignment', 'bottom');
xline(USL, '-r', 'LineWidth', 2, 'Label', sprintf('USL = %.1f s', USL), 'LabelVerticalAlignment', 'bottom');
xline(target_mu, '--k', 'LineWidth', 1.5, 'Label', sprintf('Target (%.0f s)', target_mu), ...
      'LabelVerticalAlignment', 'top');
 
title(sprintf('Process Capability & Out-of-Spec Area = %.2f%% (Part c)', pct_outside), ...
      'FontSize', 12, 'FontWeight', 'bold');
xlabel('Viscosity (seconds)');
ylabel('Estimated Density');
grid on;
hold off;
