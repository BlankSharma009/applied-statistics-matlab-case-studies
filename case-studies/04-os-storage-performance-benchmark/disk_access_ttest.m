disc1 = [55, 72, 26, 65, 104, 62, 89, 52, 76, 46, 100, 72, 35];
disc2 = [71, 62, 37, 46, 36, 44, 63, 71, 49, 44, 41, 76, 55, 64, 41];
alpha = 0.05;
% ### % --- STEP 1: Descriptive Statistics ---
n1 = length(disc1);
n2 = length(disc2);
mean1 = mean(disc1);
mean2 = mean(disc2);
std1 = std(disc1); % Sample standard deviation (n-1)
std2 = std(disc2);

fprintf('--- STEP 1: Descriptive Statistics ---\n');
fprintf('  Disc #1 -> n = %d | Mean = %.4f | Std Dev = %.4f\n', n1, mean1, std1);
fprintf('  Disc #2 -> n = %d | Mean = %.4f | Std Dev = %.4f\n\n', n2, mean2, std2);
% ### % --- STEP 2: Outlier Detection (IQR Method) ---
Q1_1 = prctile(disc1, 25); Q3_1 = prctile(disc1, 75); IQR_1 = Q3_1 - Q1_1;
Q1_2 = prctile(disc2, 25); Q3_2 = prctile(disc2, 75); IQR_2 = Q3_2 - Q1_2;

clean_disc1 = disc1(disc1 >= (Q1_1 - 1.5*IQR_1) & disc1 <= (Q3_1 + 1.5*IQR_1));
clean_disc2 = disc2(disc2 >= (Q1_2 - 1.5*IQR_2) & disc2 <= (Q3_2 + 1.5*IQR_2));

fprintf('--- STEP 2: Outlier Detection ---\n');
fprintf('  Clean Disc #1 Size: %d (Original: %d)\n', length(clean_disc1), n1);
fprintf('  Clean Disc #2 Size: %d (Original: %d)\n\n', length(clean_disc2), n2);
% ### % --- STEP 3: Assumption Checks ---

%%\ ================================================================
% STEP 3: ASSUMPTION CHECKS - CHI-SQUARE NORMALITY TEST
% Bootstrap-calibrated Pearson Chi-square goodness-of-fit test
% ================================================================

clc;

fprintf('\n========================================\n');
fprintf(' STEP 3: ASSUMPTION CHECKS\n');
fprintf('========================================\n');

% 1. Prepare the cleaned datasets
disc1_test = clean_disc1(:);
disc2_test = clean_disc2(:);

disc1_test = disc1_test(isfinite(disc1_test));
disc2_test = disc2_test(isfinite(disc2_test));

datasets = {disc1_test, disc2_test};
dataset_names = {'Distribution 1', 'Distribution 2'};

% 2. Test configuration
alpha = 0.05;
B = 9999;                   % Bootstrap simulations
k = 4;                      % Four equal-probability bins
rng(42);                    % Reproducible results

% Results storage
ChiSq_Statistic = nan(2,1);
Bootstrap_P_Value = nan(2,1);
Sample_Size = zeros(2,1);
Expected_Count = nan(2,1);
Decision = strings(2,1);

% 3. Process each distribution
for j = 1:2

    data = datasets{j};
    n = length(data);

    Sample_Size(j) = n;

    fprintf('\n--- %s ---\n', dataset_names{j});
    fprintf('Sample size: %d\n', n);

    % Check whether data can be analysed
    if n < 4 || std(data) == 0

        fprintf('Insufficient data or zero variance.\n');
        Decision(j) = "Test unavailable";
        continue;

    end

    % ------------------------------------------------------------
    % STEP 3.1: Estimate normal distribution parameters
    % ------------------------------------------------------------

    mu = mean(data);
    sigma = std(data, 0);

    fprintf('Mean: %.4f\n', mu);
    fprintf('Standard deviation: %.4f\n', sigma);

    % ------------------------------------------------------------
    % STEP 3.2: Construct four equal-probability bins
    % ------------------------------------------------------------

    probabilities = [0.25 0.50 0.75];

    bin_edges = [-Inf, ...
        norminv(probabilities, mu, sigma), Inf];

    % Observed frequencies
    observed = histcounts(data, bin_edges);

    % Expected frequencies under normality
    expected = (n/k) * ones(1,k);

    Expected_Count(j) = n/k;

    % ------------------------------------------------------------
    % STEP 3.3: Calculate Pearson Chi-square statistic
    % ------------------------------------------------------------

    chi_components = ...
        ((observed - expected).^2) ./ expected;

    chi_stat = sum(chi_components);

    ChiSq_Statistic(j) = chi_stat;

    fprintf('\nObserved frequencies:\n');
    disp(observed);

    fprintf('Expected frequencies:\n');
    disp(expected);

    fprintf('Chi-square statistic: %.4f\n', chi_stat);

    % ------------------------------------------------------------
    % STEP 3.4: Bootstrap calibration
    % ------------------------------------------------------------

    bootstrap_stats = nan(B,1);

    for b = 1:B

        % Generate simulated data under fitted normal model
        simulated = mu + sigma * randn(n,1);

        % Re-estimate parameters for each simulated sample
        mu_b = mean(simulated);
        sigma_b = std(simulated, 0);

        if sigma_b <= 0
            continue;
        end

        % Reconstruct bins using simulated fitted parameters
        edges_b = [-Inf, ...
            norminv(probabilities, mu_b, sigma_b), Inf];

        % Calculate simulated observed frequencies
        observed_b = histcounts(simulated, edges_b);

        % Expected frequencies
        expected_b = (n/k) * ones(1,k);

        % Pearson Chi-square statistic
        bootstrap_stats(b) = sum( ...
            ((observed_b - expected_b).^2) ./ expected_b);

    end

    % Remove invalid bootstrap simulations
    bootstrap_stats = bootstrap_stats( ...
        isfinite(bootstrap_stats));

    valid_B = length(bootstrap_stats);

    % Empirical bootstrap p-value
    p_boot = (1 + sum(bootstrap_stats >= chi_stat)) ...
             / (valid_B + 1);

    Bootstrap_P_Value(j) = p_boot;

    fprintf('Valid bootstrap simulations: %d\n', valid_B);
    fprintf('Bootstrap Chi-square p-value: %.5f\n', p_boot);

    % ------------------------------------------------------------
    % STEP 3.5: Hypothesis testing
    % ------------------------------------------------------------

    if p_boot < alpha

        Decision(j) = "Reject H0";

        fprintf('\nDecision: Reject H0.\n');
        fprintf('Evidence suggests the distribution is not normal.\n');

    else

        Decision(j) = "Fail to reject H0";

        fprintf('\nDecision: Fail to reject H0.\n');
        fprintf('Insufficient evidence to conclude non-normality.\n');

    end

    % ------------------------------------------------------------
    % STEP 3.6: Display Chi-square contribution table
    % ------------------------------------------------------------

    ChiTable = table( ...
        (1:k)', observed', expected', chi_components', ...
        'VariableNames', ...
        {'Bin','Observed','Expected','ChiSquareContribution'});

    disp(ChiTable);

end

% ------------------------------------------------------------
% STEP 3.7: Summary of normality results
% ------------------------------------------------------------

Normality_Results = table( ...
    dataset_names', ...
    Sample_Size, ...
    Expected_Count, ...
    ChiSq_Statistic, ...
    Bootstrap_P_Value, ...
    Decision, ...
    'VariableNames', ...
    {'Distribution','SampleSize','ExpectedPerBin', ...
     'ChiSquareStatistic','BootstrapPValue','Decision'});

fprintf('\n========================================\n');
fprintf(' NORMALITY TEST SUMMARY\n');
fprintf('========================================\n');

disp(Normality_Results);


%%\ ================================================================
% STEP 3.8: VISUAL NORMALITY CHECKS
% ================================================================

figure('Color','w','Position',[100 100 1000 420]);

for j = 1:2

    data = datasets{j};

    if length(data) < 4 || std(data) == 0
        continue;
    end

    mu = mean(data);
    sigma = std(data,0);

    % Histogram with fitted normal distribution
    subplot(2,2,j);

    histogram(data, 'Normalization','pdf', ...
        'FaceAlpha',0.65);

    hold on;

    x_grid = linspace(min(data),max(data),200);

    y_pdf = normpdf(x_grid,mu,sigma);

    plot(x_grid,y_pdf,'r-','LineWidth',2);

    title(['Histogram - ',dataset_names{j}]);
    xlabel('Value');
    ylabel('Probability Density');

    legend('Observed Data','Fitted Normal Curve');
    grid on;
    hold off;

    % Q-Q plot
    subplot(2,2,j+2);

    qqplot(data);

    title(['Normal Q-Q Plot - ',dataset_names{j}]);
    grid on;

end

sgtitle('Normality Assessment: Both Distributions');


fprintf('\nSTEP 3 COMPLETED SUCCESSFULLY.\n');
% ### Variance Test
% 2. Variance Equality Check using F-test (vartest2)
[h_var, p_var] = vartest2(clean_disc1, clean_disc2, 'Alpha', alpha);
fprintf('  2. F-Test Variance Equality p-value:     %.4f (h = %d)\n', p_var, h_var);

if h_var == 0
    fprintf('     Result: Fail to reject H0. Variances are assumed to be equal.\n\n');
else
    fprintf('     Result: Reject H0. Variances are significantly different.\n\n');
end
% ### Pooled T Test 
% --- STEP 4: Pooled Two-Sample t-Test (Assuming Equal Variances) ---
fprintf('--- STEP 4: Hypothesis Test for Mean Difference ---\n');

% Using 'Vartype', 'equal' runs the standard Pooled Two-Sample t-test
alpha = 0.05;
[h_t, p_t, ci_t, stats_t] = ttest2(clean_disc1, clean_disc2, 'Vartype', 'equal', 'Alpha', alpha);

fprintf('  Selected Test Method:  Pooled Two-Sample t-Test (Equal Variances)\n');
fprintf('  Test Statistic (t):    %.4f\n', stats_t.tstat);
fprintf('  Degrees of Freedom:    %d\n', stats_t.df); % df = n1 + n2 - 2
fprintf('  p-value:               %.4f\n', p_t);

if h_t == 1
    fprintf('  Conclusion:            Reject H0. Significant difference between operating systems.\n\n');
else
    fprintf('  Conclusion:            Fail to reject H0. No significant difference between operating systems.\n\n');
end
% ### Visualization
df_pooled = stats_t.df; 
alpha = 0.05;
t_crit = tinv(1 - alpha/2, df_pooled);
t_stat = stats_t.tstat; 

% --- FIGURE 1: Pooled t-Test Distribution & Rejection Region ---
figure('Name', 'Pooled t-Test Distribution', 'Color', 'w');
x_vals = linspace(-4, 4, 500);
y_vals = tpdf(x_vals, df_pooled);
plot(x_vals, y_vals, 'LineWidth', 2, 'Color', [0 0.447 0.741]);
hold on;

% Shade critical regions (Rejection Zones)
x_crit_left = linspace(-4, -t_crit, 100);
x_crit_right = linspace(t_crit, 4, 100);
fill([x_crit_left, -t_crit], [tpdf(x_crit_left, df_pooled), 0], 'r', 'FaceAlpha', 0.3, 'EdgeColor', 'none');
fill([x_crit_right, t_crit], [tpdf(x_crit_right, df_pooled), 0], 'r', 'FaceAlpha', 0.3, 'EdgeColor', 'none');

% Plot observed t-statistic
xline(t_stat, '--r', 'LineWidth', 2, 'Label', sprintf('Observed t = %.4f', t_stat), ...
    'LabelVerticalAlignment', 'top', 'FontWeight', 'bold');
xline(-t_crit, ':k', 'LineWidth', 1.5);
xline(t_crit, ':k', 'LineWidth', 1.5, 'Label', sprintf('Critical t = ±%.4f', t_crit), ...
    'LabelVerticalAlignment', 'middle');

title(sprintf('Pooled Two-Sample t-Test (df = %d)', df_pooled), 'FontSize', 12, 'FontWeight', 'bold');
xlabel('t-statistic Value');
ylabel('Probability Density');
grid on;
hold off;


% --- FIGURE 2: Boxplot & Means with 95% CI Error Bars ---
figure('Name', 'OS Disc Access Response Times', 'Color', 'w', 'Position', [100, 100, 800, 400]);

% Subplot 1: Boxplot for Data Distribution
subplot(1, 2, 1);
grouping = [repmat({'Disc #1'}, length(clean_disc1), 1); repmat({'Disc #2'}, length(clean_disc2), 1)];
boxplot([clean_disc1(:); clean_disc2(:)], grouping);
ylabel('Response Time (\mu s)');
title('Data Distribution (Boxplot)');
grid on;

% Subplot 2: Mean Comparison with 95% Confidence Interval Error Bars
subplot(1, 2, 2);
mean1 = mean(clean_disc1);
mean2 = mean(clean_disc2);
se1 = std(clean_disc1) / sqrt(length(clean_disc1));
se2 = std(clean_disc2) / sqrt(length(clean_disc2));

% Create Bar Chart
b = bar([1, 2], [mean1, mean2], 0.6, 'FaceColor', [0.2 0.6 0.8]);
hold on;

% Add Error Bars representing 95% CI around the mean
errorbar([1, 2], [mean1, mean2], [se1*t_crit, se2*t_crit], 'k', 'LineStyle', 'none', 'LineWidth', 1.5);
set(gca, 'XTick', [1, 2], 'XTickLabel', {'Disc #1', 'Disc #2'});
ylabel('Mean Response Time (\mu s)');
title('Means with 95% CI Error Bars');
grid on;
hold off;
