% ### Data Given 
alpha = 0.05;   % significance level used throughout
engagement = [4174; 4507; 1860; 2294; 2130; 2095; 4772; 4092; 2638; 3169; 1466; 2238; ...
    1330; 2482; 3135; 4444; 4171; 3919; 4735; 1130; 2685; 4380; 1769; 3391];

sales = [43733.69; 40867.71; 18153.32; 21248.07; 18954.22; 21034.44; 45208.04; 40848.70; 26005.26; 30055.20; 13297.41; 21862.11; ...
    13369.99; 24975.03; 31345.29; 45667.05; 44238.92; 37214.39; 48760.05; 12242.88; 22868.30; 46516.17; 17518.32; 35302.87];

fprintf('====================================================\n');
fprintf('     RETAIL ANALYTICS: DESCRIPTIVE ANALYSIS         \n');
fprintf('====================================================\n\n');
% ### Descriptive Analysis
n = length(engagement);
mean_eng = mean(engagement);
std_eng = std(engagement);
mean_sales = mean(sales);
std_sales = std(sales);

fprintf('--- STEP 1: Descriptive Statistics ---\n');
fprintf('  Sample Size (n): %d months\n\n', n);
fprintf('  Social Media Engagement:\n');
fprintf('    Mean:      %.2f interactions\n', mean_eng);
fprintf('    Std Dev:   %.2f interactions\n\n', std_eng);
fprintf('  E-commerce Sales:\n');
fprintf('    Mean:      £%.2f\n', mean_sales);
fprintf('    Std Dev:   £%.2f\n\n', std_sales);
% ### Outlier Detection
Q1_eng = prctile(engagement, 25);
Q3_eng = prctile(engagement, 75);
IQR_eng = Q3_eng - Q1_eng;
lb_eng = Q1_eng - 1.5 * IQR_eng;
ub_eng = Q3_eng + 1.5 * IQR_eng;

outliers_eng = engagement(engagement < lb_eng | engagement > ub_eng);

% Sales Outliers
Q1_sales = prctile(sales, 25);
Q3_sales = prctile(sales, 75);
IQR_sales = Q3_sales - Q1_sales;
lb_sales = Q1_sales - 1.5 * IQR_sales;
ub_sales = Q3_sales + 1.5 * IQR_sales;

outliers_sales = sales(sales < lb_sales | sales > ub_sales);

% Print Engagement Bounds & Decision
fprintf('  Engagement IQR Bounds: [%.2f, %.2f]\n', lb_eng, ub_eng);
if isempty(outliers_eng)
    fprintf('  Decision (Engagement): No outliers detected.\n');
else
    fprintf('  Decision (Engagement): Outliers detected.\n');
end

% Print Sales Bounds & Decision
fprintf('\n  Sales IQR Bounds: [£%.2f, £%.2f]\n', lb_sales, ub_sales);
if isempty(outliers_sales)
    fprintf('  Decision (Sales): No outliers detected. Proceeding with full dataset (n=%d).\n\n', n);
else
    fprintf('  Decision (Sales): Outliers detected.\n\n');
end

% --- STEP 3: Visualization (Boxplots) ---
figure('Name', 'Retail Descriptive Analysis', 'Color', 'w', 'Position', [100, 100, 800, 400]);

% Engagement Boxplot
subplot(1, 2, 1);
boxplot(engagement, 'Labels', {'Engagement'}, 'Colors', 'k', 'Symbol', 'r+');
ylabel('Total Interactions (Likes, Comments, Shares)');
title('Distribution of Social Media Engagement', 'FontSize', 10, 'FontWeight', 'bold');
grid on;

% Sales Boxplot
subplot(1, 2, 2);
boxplot(sales, 'Labels', {'Sales'}, 'Colors', 'k', 'Symbol', 'r+');
ylabel('Revenue (GBP)');
title('Distribution of E-commerce Sales', 'FontSize', 10, 'FontWeight', 'bold');
grid on;
% ### Normality Test 

fprintf('--- STEP 2: Assumption & Hypothesis Checks ---\n');

% --- A. Normality Test (Pearson Chi-Square Goodness-of-Fit) ---
fprintf('\n [Test 1] Pearson Chi-Square Goodness-of-Fit (Normality)\n');
fprintf('   • Null Hypothesis (H0): The data follows a normal distribution.\n');
fprintf('   • Alternative Hypothesis (H1): The data does NOT follow a normal distribution.\n');

n_bins = 4;
df_chi = n_bins - 1 - 2; % bins - 1 - estimated parameters (mu, sigma)

% Engagement Chi-Square
[obs_eng, edges_eng] = histcounts(engagement, n_bins);
exp_probs_eng = diff(normcdf(edges_eng, mean_eng, std_eng));
exp_eng = exp_probs_eng * n;
chi2_eng = sum((obs_eng - exp_eng).^2 ./ exp_eng);
p_norm_eng = 1 - chi2cdf(chi2_eng, df_chi);
h_norm_eng = (p_norm_eng < alpha);

fprintf('   -> Engagement Chi-Square Stat = %.4f, p-value = %.4f\n', chi2_eng, p_norm_eng);
if p_norm_eng > alpha
    fprintf('      Decision: Fail to reject H0. Normality assumption accepted for Engagement.\n');
else
    fprintf('      Decision: Reject H0. Normality assumption rejected for Engagement.\n');
end

% Sales Chi-Square
[obs_sales, edges_sales] = histcounts(sales, n_bins);
exp_probs_sales = diff(normcdf(edges_sales, mean_sales, std_sales));
exp_sales = exp_probs_sales * n;
chi2_sales = sum((obs_sales - exp_sales).^2 ./ exp_sales);
p_norm_sales = 1 - chi2cdf(chi2_sales, df_chi);
h_norm_sales = (p_norm_sales < alpha);

fprintf('   -> Sales Chi-Square Stat      = %.4f, p-value = %.4f\n', chi2_sales, p_norm_sales);
if p_norm_sales > alpha
    fprintf('      Decision: Fail to reject H0. Normality assumption accepted for Sales.\n\n');
else
    fprintf('      Decision: Reject H0. Normality assumption rejected for Sales.\n\n');
end
% ### Variance F test
fprintf(' [Test 2] F-Test for Variances (vartest2)\n');
fprintf('   • Null Hypothesis (H0): Population variances are equal (sigma1^2 = sigma2^2).\n');
fprintf('   • Alternative Hypothesis (H1): Population variances are NOT equal (sigma1^2 ~= sigma2^2).\n');

[h_var, p_var] = vartest2(engagement, sales, 'Alpha', alpha);
fprintf('   -> F-Test p-value:     %.4f (h = %d)\n', p_var, h_var);
if h_var == 0
    fprintf('      Decision: Fail to reject H0. Variances are assumed equal.\n\n');
else
    fprintf('      Decision: Reject H0. Variances are significantly different.\n\n');
end
% ### Correlation Analysis
fprintf('--- STEP 3: Pearson Correlation Analysis ---\n');
fprintf('   • Null Hypothesis (H0): There is no linear correlation between engagement and sales (rho = 0).\n');
fprintf('   • Alternative Hypothesis (H1): There is a significant linear correlation (rho ~= 0).\n');

[r_pearson, pval_pearson] = corr(engagement, sales, 'Type', 'Pearson');

fprintf('   -> Pearson Correlation Coefficient (r): %.4f\n', r_pearson);
fprintf('   -> p-value:                             %.2e\n', pval_pearson);

if pval_pearson < alpha
    fprintf('      Decision: Reject H0. Statistically significant linear correlation detected.\n\n');
else
    fprintf('      Decision: Fail to reject H0. No significant correlation detected.\n\n');
end
% ### Visualization
% 1. Correlation Scatter Plot
figure('Name', 'Engagement vs Sales Correlation', 'Color', 'w', 'Position', [100, 100, 700, 450]);
scatter(engagement, sales, 60, 'filled', 'MarkerFaceColor', [0.2 0.6 0.9], 'MarkerEdgeColor', 'k');
hold on;
p = polyfit(engagement, sales, 1);
yfit = polyval(p, engagement);
plot(engagement, yfit, '-r', 'LineWidth', 2);
title('Relationship Between Social Media Engagement and E-commerce Sales', 'FontSize', 11, 'FontWeight', 'bold');
xlabel('Social Media Engagement (Total Interactions)');
ylabel('E-commerce Sales (GBP)');
grid on;
legend('Monthly Data', sprintf('Linear Trend (r = %.4f)', r_pearson), 'Location', 'northwest');
hold off;

% 2. Normality Visualizations: Histograms with Normal Overlay & QQ Plots
figure('Name', 'Normality Diagnostics', 'Color', 'w', 'Position', [150, 150, 1000, 700]);

% Engagement Histogram
subplot(2, 2, 1);
histogram(engagement, n_bins, 'FaceAlpha', 0.6, 'EdgeColor', 'k');
hold on;
x_eng_vals = linspace(min(engagement), max(engagement), 100);
y_eng_pdf = normpdf(x_eng_vals, mean_eng, std_eng) * diff(edges_eng(1:2)) * n;
plot(x_eng_vals, y_eng_pdf, 'r-', 'LineWidth', 2);
title('Engagement: Histogram & Normal Fit');
xlabel('Engagement'); ylabel('Frequency');
grid on; hold off;

% Engagement QQ Plot
subplot(2, 2, 2);
qqplot(engagement);
title('Engagement: Q-Q Plot');
grid on;

% Sales Histogram
subplot(2, 2, 3);
histogram(sales, n_bins, 'FaceAlpha', 0.6, 'EdgeColor', 'k');
hold on;
x_sales_vals = linspace(min(sales), max(sales), 100);
y_sales_pdf = normpdf(x_sales_vals, mean_sales, std_sales) * diff(edges_sales(1:2)) * n;
plot(x_sales_vals, y_sales_pdf, 'r-', 'LineWidth', 2);
title('Sales: Histogram & Normal Fit');
xlabel('Sales (GBP)'); ylabel('Frequency');
grid on; hold off;

% Sales QQ Plot
subplot(2, 2, 4);
qqplot(sales);
title('Sales: Q-Q Plot');
grid on;
