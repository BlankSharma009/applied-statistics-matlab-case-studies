clc; clear; close all;
% ## Read a Table from Excel
Table_use = readtable(fullfile("data", "resistor_lifetimes.csv"));
Table_use.Properties.VariableNames = {'old_H','new_H'};
head(Table_use);
summary(Table_use);
% ## Descriptive statistics
num_old=numel(Table_use.old_H);
num_new=numel(Table_use.new_H);
meanOld = mean(Table_use.old_H, "omitnan");
meanNew = mean(Table_use.new_H, "omitnan");
stdOld = std(Table_use.old_H, "omitnan");
stdNew = std(Table_use.new_H, "omitnan");
meanOld
meanNew
stdOld
stdNew
%Old quantile 
Q1_old=quantile(Table_use.old_H,0.25);
Q3_old = quantile(Table_use.old_H, 0.75);
IQR_old = Q3_old - Q1_old;
% New Quantiles and inter-quartile range
Q1_new = quantile(Table_use.new_H, 0.25);
Q3_new = quantile(Table_use.new_H, 0.75);
IQR_new = Q3_new - Q1_new;
IQR_old
IQR_new
% Skewness of the old 
kurt_Old   = kurtosis(Table_use.old_H);
skew_Old   = skewness(Table_use.old_H);
kurt_Old
skew_Old
% Skewness of the new 
kurt_New  = kurtosis(Table_use.new_H);
skew_New   = skewness(Table_use.new_H);
kurt_New
skew_New

% ## Compare distributions visually
figure;
boxchart([Table_use.old_H, Table_use.new_H]);
xticklabels(["Old H","New H"]);
ylabel("H");
title("Comparison of Old and New H");
% ## Outlier Detection
Q1_P_Old  = prctile(Table_use.old_H,25);           % 25th percentile
Q2_P_Old  = prctile(Table_use.old_H,50);           % Median
Q3_P_Old  = prctile(Table_use.old_H,75);         % 75th percentile
IQRv_Old = Q3_P_Old - Q1_P_Old;
Q1_P_New = prctile(Table_use.new_H,25);
Q2_P_New = prctile(Table_use.new_H,50);
Q3_P_New = prctile(Table_use.new_H,75);
IQRv_New = Q3_P_New - Q1_P_New;
% Outlier boundaries (Tukey's rule)
lowerBound_Old = Q1_P_Old - 1.5 * IQRv_Old;
upperBound_Old = Q3_P_Old + 1.5 * IQRv_Old;
lowerBound_New = Q1_P_New - 1.5 * IQRv_New;
upperBound_New = Q3_P_New + 1.5 * IQRv_New;
% ## Table Summary
% ## Table Summary
medianOld = median(Table_use.old_H, "omitnan");
varOld    = var(Table_use.old_H, "omitnan");
minOld    = min(Table_use.old_H);
maxOld    = max(Table_use.old_H);
rangeOld  = maxOld - minOld;
seOld     = stdOld / sqrt(num_old);

medianNew = median(Table_use.new_H, "omitnan");
varNew    = var(Table_use.new_H, "omitnan");
minNew    = min(Table_use.new_H);
maxNew    = max(Table_use.new_H);
rangeNew  = maxNew - minNew;
seNew     = stdNew / sqrt(num_new);

row_names = {'N', 'Mean', 'Std_Error', 'Median', 'Std_Dev', ...
    'Variance', 'Min', 'Max', 'Range', 'IQR', 'LowerBound', 'UpperBound'};

old_stats = [num_old; meanOld; seOld; medianOld; stdOld; varOld; ...
    minOld; maxOld; rangeOld; IQR_old; lowerBound_Old; upperBound_Old];

new_stats = [num_new; meanNew; seNew; medianNew; stdNew; varNew; ...
    minNew; maxNew; rangeNew; IQR_new; lowerBound_New; upperBound_New];

Desc = array2table([old_stats new_stats], ...
    'VariableNames', {'H_Old', 'H_New'}, ...
    'RowNames', row_names);

disp('--- DESCRIPTIVE STATISTICS ---');
disp(Desc);
% ## Individual Plots
% ## Individual Plots
allH = [Table_use.old_H; Table_use.new_H];

% Option 1: use full data range with a little padding
binMin = floor(min(allH) / 5) * 5;
binMax = ceil(max(allH) / 5) * 5;
binWidth = 5;

figure
histogram(Table_use.old_H, BinLimits=[binMin binMax], BinWidth=binWidth);
title('Distribution of accelerated life test lasting hours - old resistance');
xlabel('Hours');
ylabel('Count');
grid on;

figure
histogram(Table_use.new_H, BinLimits=[binMin binMax], BinWidth=binWidth);
title('Distribution of accelerated life test lasting hours - new resistance');
xlabel('Hours');
ylabel('Count');
grid on;
% ## Combined Plots

% ## Combined Plots
figure
histogram(Table_use.old_H, BinLimits=[binMin binMax], BinWidth=binWidth, ...
    FaceAlpha=0.55, FaceColor=[0.85 0.33 0.10], EdgeColor='none');
hold on
histogram(Table_use.new_H, BinLimits=[binMin binMax], BinWidth=binWidth, ...
    FaceAlpha=0.55, FaceColor=[0.00 0.45 0.74], EdgeColor='none');

title('Combined Distribution of Old and New H');
xlabel('Hours');
ylabel('Count');
legend('Old H', 'New H', 'Location', 'best');
grid on
hold off
% ## Standardizing the Dataset
mean_scaled_old = (Table_use.old_H - meanOld) / stdOld;
robust_scaled_old = (Table_use.old_H - medianOld) / IQR_old;
mean_scaled_new = (Table_use.new_H - meanNew) / stdNew;
robust_scaled_new = (Table_use.new_H - medianNew) / IQR_new;
% Compare standardized distributions
figure;
histogram(mean_scaled_old, 'Normalization', 'pdf', 'FaceAlpha', 0.5);
hold on;
histogram(mean_scaled_new, 'Normalization', 'pdf', 'FaceAlpha', 0.5);
xlabel('Standardized H');
ylabel('Density');
legend('Old H', 'New H', 'Location', 'best');
title('Standardized Distributions of Old and New H');
grid on;
hold off;
% Comparsion of Indivisual
figure
subplot(2,3,1)
plot(Table_use.old_H, 'r.');
title('Original Data');
xlabel('Data point');
ylabel('Hours');
grid on

subplot(2,3,2)
plot(mean_scaled_old, 'g.')
title('Standard Scaling');
xlabel('Data point');
ylabel('Hours');
grid on

subplot(2,3,3)
plot(robust_scaled_old, 'b.')
title('Robust Scaling');
xlabel('Data point');
ylabel('Hours');
grid on

subplot(2,3,4)
histogram(Table_use.old_H,'FaceColor', 'r');
title('Original Data');
xlabel('Hours');
ylabel('Count');
ylim([0 13]);
grid on

subplot(2,3,5)
histogram(mean_scaled_old,'FaceColor', 'g')
title('Standard Scaling');
xlabel('Z-score');
ylabel('Count');
ylim([0 10]);
grid on

subplot(2,3,6)
histogram(robust_scaled_old, 'FaceColor', 'b')
title('Robust Scaling');
xlabel('Robust score');
ylabel('Count');
ylim([0 10]);
grid on
% ## Extra: Correlation
[C_t, P_t] = corrcoef( ...
    table2array(Table_use), ...
    'Rows', ...
    'pairwise')
figure
heatmap( ...
    Table_use.Properties.VariableNames, ...
    Table_use.Properties.VariableNames, ...
    C_t);
% ## Normality Testing
figure
qqplot(Table_use.old_H)
title('QQ plot - old resistance')
% ## NEW
figure
qqplot(Table_use.new_H)
title('QQ plot - new resistance')
% ## Z-score & CDF
%%


% --- Old Resistance Z-Score & CDF ---
% Formula: Z = (X - μ) / σ
mu_old = mean(Table_use.old_H);
sigma_old = std(Table_use.old_H);
z_values_old = (Table_use.old_H - mu_old) / sigma_old;

% The cumulative probability function (CDF) gives P(X ≤ x)
p_values_old = normcdf(Table_use.old_H, mu_old, sigma_old);
y_old = normpdf(Table_use.old_H, mu_old, sigma_old);

ZTable_old = table(Table_use.old_H, z_values_old, 100 * p_values_old, ...
    'VariableNames', {'Hour', 'Z_value', 'P(X≤x)_percent'});

disp('--- Normal Distribution and Z-Value Lookup Table : Old Resistance ---');
disp(ZTable_old);

figure;
histfit(z_values_old, 5);
title('Normal Fit: Old Resistance Z-Values');

% --- New Resistance Z-Score & CDF ---
mu_new = mean(Table_use.new_H);
sigma_new = std(Table_use.new_H);
z_values_new = (Table_use.new_H - mu_new) / sigma_new;
p_values_new = normcdf(Table_use.new_H, mu_new, sigma_new);

ZTable_new = table(Table_use.new_H, z_values_new, 100 * p_values_new, ...
    'VariableNames', {'Hour', 'Z_value', 'P(X≤x)_percent'});

disp('--- Normal Distribution and Z-Value Lookup Table : New Resistance ---');
disp(ZTable_new);

figure;
histfit(z_values_new, 5);
title('Normal Fit: New Resistance Z-Values');
% ## Pearson's $\\chi^2${"editStyle":"visual"} Test "Goodness of fit" for Old resistors
% Assumption: Two data set are under the same circumstance (parameters exposed)
% $H\_0${"editStyle":"visual"}: The data derives from a normal distribution
% $H\_1${"editStyle":"visual"}: The data does not derive from a normal distribution
% 
% =========================================================================
% Pearson's Test "Goodness of Fit" for Old Resistors
% =========================================================================

% --- Preliminaries: Define Variables for the Analysis ---
data_old = Table_use.old_H;
nOld = length(data_old);
mu_old = mean(data_old, 'omitnan');
std_Old = std(data_old, 'omitnan');
min_Old = min(data_old);
max_Old = max(data_old);

% Outlier boundaries (Tukey's rule) for the boxplot
Q1_Old = prctile(data_old, 25);
Q3_Old = prctile(data_old, 75);
IQRv_Old = Q3_Old - Q1_Old;
lowerBound_Old = Q1_Old - 1.5 * IQRv_Old;
upperBound_Old = Q3_Old + 1.5 * IQRv_Old;

% -------------------------------------------------------------------------
% Step 3. Determine Bins using Sturges' Rule
% -------------------------------------------------------------------------
k_Old = round(1 + 3.322 * log10(nOld));
[observed_freq_Old, edges_Old] = histcounts(data_old, k_Old);

centres_Old = edges_Old(1:end-1) + diff(edges_Old)/2;  % Bin centres
range_res_old = range(data_old);
ClassRange_Old = range_res_old / k_Old;

fprintf('\n--- Chi-Square Test Setup ---\n');
fprintf('Classes = %d, Class Width = %.4f\n', k_Old, ClassRange_Old);

% -------------------------------------------------------------------------
% Step 4. Visualization
% -------------------------------------------------------------------------
figure('Color','w','Position',[100 100 950 400]);

% Plot 1: Boxplot (detect outliers, spread, symmetry)
subplot(1,2,1);
boxplot(data_old, 'orientation', 'horizontal');
hold on;
xline(mu_old,'r--','Mean','LabelHorizontalAlignment','left');
xline(lowerBound_Old,'k:','Lower Bound');
xline(upperBound_Old,'k:','Upper Bound');
title('Boxplot of Old Resistors');
xlabel('Hours');
grid on; hold off;

% Plot 2: Histogram with Normal PDF overlay
subplot(1,2,2);
histogram(data_old, 'BinEdges', edges_Old, 'FaceColor', [0.3 0.6 0.8], 'FaceAlpha', 0.8);
hold on;

% normpdf() computes Normal probability density
x_old = linspace(min_Old, max_Old, 400);
y_old = normpdf(x_old, mu_old, std_Old) * nOld * ClassRange_Old;  % Scale PDF to frequency scale
plot(x_old, y_old, 'r-', 'LineWidth', 1.8);

title('Histogram with Normal Overlay');
xlabel('Hours'); ylabel('Frequency');
legend('Observed','Normal(μ̂,σ̂)','Location','best');
grid on; hold off;

% -------------------------------------------------------------------------
% Step 5 & 6. Observed vs Expected Frequencies
% -------------------------------------------------------------------------
LengthBins_Old = centres_Old';
Frequency_old  = observed_freq_Old';

% normcdf() gives cumulative probability of the Normal distribution
cdf_edges_old = normcdf(edges_Old, mu_old, std_Old);

% diff() computes differences between consecutive CDF values
bin_prob_old = diff(cdf_edges_old);

% Expected count = n × Pᵢ
expected_old = nOld * bin_prob_old;

fprintf('\nSum Observed = %.3f, Sum Expected = %.3f\n', sum(Frequency_old), sum(expected_old));

% -------------------------------------------------------------------------
% Step 7. χ² Contributions and Test Statistic
% -------------------------------------------------------------------------
% χ² contribution for each bin: (Observed - Expected)² / Expected
chi_contrib_old = (Frequency_old - expected_old').^2 ./ expected_old';

Chi2Table_old = table(LengthBins_Old, Frequency_old, bin_prob_old', expected_old', chi_contrib_old, ...
    'VariableNames', {'BinCenter','Observed','BinProb','Expected','Chi2Contribution'});

disp(' ');
disp(Chi2Table_old);

Chi2_Stat_old = sum(chi_contrib_old);            % χ² statistic
df_old = k_Old - 1 - 2;                          % Subtract 2 estimated parameters (μ, σ)
p_val_old = 1 - chi2cdf(Chi2_Stat_old, df_old);  % Right-tail p-value using chi2cdf()

fprintf('\nChi-square Statistic = %.3f\nDegrees of Freedom = %d\np-value = %.3f\n', ...
    Chi2_Stat_old, df_old, p_val_old);

% -------------------------------------------------------------------------
% Step 8 & 9. Decision at α = 0.05 and Interpretation
% -------------------------------------------------------------------------
alpha = 0.05;
if p_val_old > alpha
    decision_old = "Fail to reject H₀ → Data consistent with Normality.";
    final_conc_old = "fail to reject H₀ → Old resistors data consistent with normality.";
else
    decision_old = "Reject H₀ → Data deviate from Normality.";
    final_conc_old = "reject H₀ → Old resistors data deviates from normality.";
end

fprintf('\n--- Interpretation ---\n');
fprintf('Decision: %s\n', decision_old);
fprintf('χ²(%d) = %.3f, p = %.3f\n', df_old, Chi2_Stat_old, p_val_old);
fprintf('Conclusion: The χ² test suggests %s\n\n', final_conc_old);
% ## New Team
% =========================================================================
% Pearson's Test "Goodness of Fit" for New Resistors
% =========================================================================

% --- Preliminaries: Define Variables for the Analysis ---
data_new = Table_use.new_H;
nNew = length(data_new);
mu_new = mean(data_new, 'omitnan');
std_New = std(data_new, 'omitnan');
min_New = min(data_new);
max_New = max(data_new);

% Outlier boundaries (Tukey's rule) for the boxplot
Q1_New = prctile(data_new, 25);
Q3_New = prctile(data_new, 75);
IQRv_New = Q3_New - Q1_New;
lowerBound_New = Q1_New - 1.5 * IQRv_New;
upperBound_New = Q3_New + 1.5 * IQRv_New;

% -------------------------------------------------------------------------
% Step 3. Determine Bins using Sturges' Rule
% -------------------------------------------------------------------------
k_New = round(1 + 3.322 * log10(nNew));
[observed_freq_New, edges_New] = histcounts(data_new, k_New);

centres_New = edges_New(1:end-1) + diff(edges_New)/2;  % Bin centres
range_res_new = range(data_new);
ClassRange_New = range_res_new / k_New;

fprintf('\n--- Chi-Square Test Setup (New Resistors) ---\n');
fprintf('Classes = %d, Class Width = %.4f\n', k_New, ClassRange_New);

% -------------------------------------------------------------------------
% Step 4. Visualization
% -------------------------------------------------------------------------
figure('Color','w','Position',[100 100 950 400]);

% Plot 1: Boxplot (detect outliers, spread, symmetry)
subplot(1,2,1);
boxplot(data_new, 'orientation', 'horizontal');
hold on;
xline(mu_new,'r--','Mean','LabelHorizontalAlignment','left');
xline(lowerBound_New,'k:','Lower Bound');
xline(upperBound_New,'k:','Upper Bound');
title('Boxplot of New Resistors');
xlabel('Hours');
grid on; hold off;

% Plot 2: Histogram with Normal PDF overlay
subplot(1,2,2);
histogram(data_new, 'BinEdges', edges_New, 'FaceColor', [0.8 0.4 0.3], 'FaceAlpha', 0.8);
hold on;

% normpdf() computes Normal probability density
x_new = linspace(min_New, max_New, 400);
y_new = normpdf(x_new, mu_new, std_New) * nNew * ClassRange_New;  % Scale PDF to frequency scale
plot(x_new, y_new, 'r-', 'LineWidth', 1.8);

title('Histogram with Normal Overlay (New)');
xlabel('Hours'); ylabel('Frequency');
legend('Observed','Normal(μ̂,σ̂)','Location','best');
grid on; hold off;

% -------------------------------------------------------------------------
% Step 5 & 6. Observed vs Expected Frequencies
% -------------------------------------------------------------------------
LengthBins_New = centres_New';
Frequency_new  = observed_freq_New';

% normcdf() gives cumulative probability of the Normal distribution
cdf_edges_new = normcdf(edges_New, mu_new, std_New);

% diff() computes differences between consecutive CDF values
bin_prob_new = diff(cdf_edges_new);

% Expected count = n × Pᵢ
expected_new = nNew * bin_prob_new;

fprintf('\nSum Observed = %.3f, Sum Expected = %.3f\n', sum(Frequency_new), sum(expected_new));

% -------------------------------------------------------------------------
% Step 7. χ² Contributions and Test Statistic
% -------------------------------------------------------------------------
% χ² contribution for each bin: (Observed - Expected)² / Expected
chi_contrib_new = (Frequency_new - expected_new').^2 ./ expected_new';

Chi2Table_new = table(LengthBins_New, Frequency_new, bin_prob_new', expected_new', chi_contrib_new, ...
    'VariableNames', {'BinCenter','Observed','BinProb','Expected','Chi2Contribution'});

disp(' ');
disp(Chi2Table_new);

Chi2_Stat_new = sum(chi_contrib_new);            % χ² statistic
df_new = k_New - 1 - 2;                          % Subtract 2 estimated parameters (μ, σ)
p_val_new = 1 - chi2cdf(Chi2_Stat_new, df_new);  % Right-tail p-value using chi2cdf()

fprintf('\nChi-square Statistic = %.3f\nDegrees of Freedom = %d\np-value = %.3f\n', ...
    Chi2_Stat_new, df_new, p_val_new);

% -------------------------------------------------------------------------
% Step 8 & 9. Decision at α = 0.05 and Interpretation
% -------------------------------------------------------------------------
alpha = 0.05;
if p_val_new > alpha
    decision_new = "Fail to reject H₀ → Data consistent with Normality.";
    final_conc_new = "fail to reject H₀ → New resistors data consistent with normality.";
else
    decision_new = "Reject H₀ → Data deviate from Normality.";
    final_conc_new = "reject H₀ → New resistors data deviates from normality.";
end

fprintf('\n--- Interpretation ---\n');
fprintf('Decision: %s\n', decision_new);
fprintf('χ²(%d) = %.3f, p = %.3f\n', df_new, Chi2_Stat_new, p_val_new);
fprintf('Conclusion: The χ² test suggests %s\n\n', final_conc_new);
% ## F Test
%%
%F test for the equality for two variances 
alpha = 0.05;
df1_F = nOld - 1;
df2_F = nNew - 1;
F_stat = varOld / varNew;
F_crit_low  = finv(alpha/2,     df1_F, df2_F);
F_crit_high = finv(1 - alpha/2, df1_F, df2_F);
p_F = 2 * min(fcdf(F_stat, df1_F, df2_F), 1 - fcdf(F_stat, df1_F, df2_F));

fprintf('F(%d,%d) = %.3f, p = %.3f\n', df1_F, df2_F, F_stat, p_F);
fprintf('Critical values: %.3f and %.3f\n', F_crit_low, F_crit_high);
[h_vt, p_vt, ci_vt, stats_vt] = vartest2(Table_use.old_H, Table_use.new_H, 'Alpha', alpha)
% ## Two-Sample Independent T-Test 
% =========================================================================
% Two-Sample Independent T-Test (Assuming Equal Variances)
% =========================================================================
% H0: The mean lifetimes of old and new resistors are equal.
% H1: The mean lifetimes of old and new resistors are different.

alpha = 0.05;

% Run the t-test specifying 'equal' variances based on the F-test results
[h_t, p_t, ci_t, stats_t] = ttest2(Table_use.old_H, Table_use.new_H, 'Vartype', 'equal', 'Alpha', alpha);

fprintf('\n--- Two-Sample T-Test Results ---\n');
fprintf('t-statistic = %.4f\n', stats_t.tstat);
fprintf('Degrees of Freedom = %d\n', stats_t.df);
fprintf('p-value = %.4f\n', p_t);
fprintf('95%% Confidence Interval for the difference in means: [%.4f, %.4f]\n\n', ci_t(1), ci_t(2));

if h_t == 0
    disp('Decision: Fail to reject H0.');
    disp('Conclusion: There is NO statistically significant difference in mean lifetimes at the 5% level.');
else
    disp('Decision: Reject H0.');
    disp('Conclusion: There IS a statistically significant difference in mean lifetimes at the 5% level.');
end
