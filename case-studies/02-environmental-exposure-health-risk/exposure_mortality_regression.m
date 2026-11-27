% ## Indivisual Assessment
% ### Question -1 
counties = ["Clatsop"; "Columbia"; "Gilliam"; "Hood River"; "Morrow"; "Portland"; "Sherman"; "Umatilla"; "Wasco"];
REI = [8.3; 6.4; 3.4; 3.8; 2.6; 11.6; 1.2; 2.5; 1.6]; % Independent variable (X)
mortality = [210; 180; 130; 170; 130; 210; 120; 150; 140]; % Dependent variable (Y)
data = table(counties, REI, mortality, 'VariableNames', {'County', 'REI', 'MortalityRate'});
disp(data)
% ### Fit the model and extract the key results
mdl = fitlm(data, 'MortalityRate ~ REI');
disp(mdl);
intercept = mdl.Coefficients.Estimate('(Intercept)');
slope = mdl.Coefficients.Estimate('REI');
r_squared = mdl.Rsquared.Ordinary;
correlation = corr(REI, mortality);
p_value = mdl.Coefficients.pValue('REI');
Y_pred = predict(mdl, table(REI, 'VariableNames', {'REI'})); 
RMSE    = mdl.RMSE;
intercept_est = mdl.Coefficients.Estimate('(Intercept)');
intercept_SE  = mdl.Coefficients.SE('(Intercept)');
intercept_pval = mdl.Coefficients.pValue('(Intercept)');
intercept_CI  = coefCI(mdl);
intercept_ci95 = intercept_CI(1, :); 

fprintf('\n--- Origin Test (Intercept Analysis) ---\n');
fprintf('Estimated Intercept: %.4f\n', intercept_est);
fprintf('Standard Error: %.4f\n', intercept_SE);
fprintf('95%% Confidence Interval: [%.4f, %.4f]\n', intercept_ci95(1), intercept_ci95(2));
fprintf('P-value for Intercept = 0: %.4e\n', intercept_pval);

alpha_orig = 0.05;
if intercept_ci95(1) <= 0 && intercept_ci95(2) >= 0
    fprintf('Decision: The 95%% CI includes zero. The data SUPPORTS the possibility that the line passes through the origin.\n');
else
    fprintf('Decision: The 95%% CI does NOT include zero. The data suggests the line DOES NOT pass through the origin.\n');
end

fprintf('\n--- Summary Statistics ---\n');
fprintf('Regression Equation: Y = %.4f * X + %.4f\n', slope, intercept);
fprintf('Correlation Coefficient (r): %.4f\n', correlation);
fprintf('Coefficient of Determination (R^2): %.4f\n', r_squared);
fprintf('The Root Mean square of the model is :%.4f\n',RMSE);
fprintf('P-value for REI slope: %.4e\n', p_value);
fprintf("Predicted table given is %.4f\n",Y_pred);
% ### Residuals table: raw, z-score and standardised residuals
residuals_tbl = table(mdl.Fitted, mdl.Residuals.Raw, zscore(mdl.Residuals.Raw), mdl.Residuals.Standardized, ...
    'VariableNames', {'Fitted Vals', 'Residuals', 'zscore residuals', 'Standardised'});

residuals_tbl
% ### Visualization of the residuals

raw_resid          = mdl.Residuals.Raw;        
standardised_res   = zscore(mdl.Residuals.Raw);  
fitted_vals        = mdl.Fitted;                 
obs_index          = (1:numel(REI))';              

X_line = linspace(min(REI)*0.98, max(REI)*1.02, 200)';    
Y_line = predict(mdl, table(X_line, 'VariableNames', {'REI'}));

figure('Color','w','Position',[200 200 900 600]);
hold on;
plot(X_line, Y_line, 'r-', 'LineWidth', 2.2);
scatter(REI, mortality, 70, 'blue', 'filled', 'MarkerEdgeColor', [0.4 0 0]);

% Fixed: changed X(i) to REI(i)
for i = 1:length(REI)
    plot([REI(i) REI(i)], [Y_pred(i) mortality(i)], 'k--', 'LineWidth', 1);
end

[~, worstIdx] = max(abs(mdl.Residuals.Raw));
text(REI(worstIdx), (mortality(worstIdx) + Y_pred(worstIdx)) / 2, '\epsilon_i', ...
    'FontSize', 11, 'Color', 'k', 'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom');

x_min = min(X_line);
x_max = max(X_line);
y_min = min([mortality; Y_line]);
y_max = max([mortality; Y_line]);

eqnStr = sprintf('\\ity\\^ = %.2f + %.2f x', intercept, slope);
text(x_max - 0.35*(x_max - x_min), ...
    y_min + 0.08*(y_max - y_min), ...
    eqnStr, ...
    'Color','b','FontSize',12,'FontAngle','italic', ...
    'BackgroundColor',[0.95 0.95 1], 'EdgeColor',[0.7 0.7 1], ...
    'Margin',6,'Clipping','on');

statsStr = sprintf('R^2 = %.4f\nRMSE = %.2f', r_squared, RMSE);
text(x_min + 0.02*(x_max - x_min), ...
    y_max - 0.15*(y_max - y_min), ...
    statsStr, ...
    'Color',[0.1 0.1 0.1],'FontSize',11, ...
    'BackgroundColor',[0.97 0.97 0.97], 'EdgeColor',[0.7 0.7 0.7], ...
    'Margin',6,'Clipping','on');

% Axes labels & appearance
xlabel('Radioactive Exposure Index (REI)','FontSize',12);
ylabel('Cancer Mortality Rate (deaths per 10^5 person-years)','FontSize',12);
set(gca,'LineWidth',1.2,'FontSize',12,'Box','on');

xlim([x_min x_max]);
ylim([y_min - 0.05*(y_max - y_min), y_max + 0.08*(y_max - y_min)]);

% Legend
legend({'Regression Line (\ity\^)', 'Observed Data Points', 'Residuals (\epsilon_i)'}, ...
    'Location','northwest','Box','off','Interpreter','tex');

title('Linear Regression Fit with Residuals','FontSize',13);
hold off;
% ### Visual Analysis of Residuals
%%\ --- 1. Residual diagnostics plot ---
figure('Color','w','Position',[250 250 560 420]);
scatter(REI, raw_resid, 60, 'filled');
yline(0,'k-','LineWidth',1.2);
xlabel('Radioactive Exposure Index (REI)','FontSize',12);
ylabel('Residual (Observed - Predicted)','FontSize',12);
title('Residuals vs Predictor','FontSize',13);
set(gca,'LineWidth',1.2,'FontSize',12,'Box','on');


%%\ --- 2. Residuals vs Order (Independence check) ---
figure('Color','w','Position',[260 260 560 420]);
plot(obs_index, raw_resid, '-o', 'LineWidth',1.2, 'MarkerFaceColor',[0.2 0.4 0.8]);
yline(0,'k--','LineWidth',1.2);
xlabel('Order','FontSize',12);
ylabel('Residual (Observed - Predicted)','FontSize',12);
title('Residuals vs Order','FontSize',13);
set(gca,'LineWidth',1.2,'FontSize',12,'Box','on');


% Interpretation:
% - We want randomness around 0, not clear upward/downward trends or cycles.
% - Obvious structure would suggest non-independence / time effects / drift.


%%\ --- 3. Standardised Residuals vs Fitted Values ---
figure('Color','w','Position',[280 280 560 420]);
scatter(fitted_vals, standardised_res, 60, 'filled');
yline(0,'k--','LineWidth',1.2);
xlabel('Fitted value','FontSize',12);
ylabel('Standardized Res.','FontSize',12);
title('Standardized Residuals vs Fitted Values','FontSize',13);
set(gca,'LineWidth',1.2,'FontSize',12,'Box','on');


%%\ --- 4. Standardised Residuals vs Order ---
figure('Color','w','Position',[270 270 560 420]);
plot(obs_index, standardised_res, '-o', 'LineWidth',1.2, 'MarkerFaceColor',[0.2 0.4 0.8]);
yline(0,'k--','LineWidth',1.2);
xlabel('Order','FontSize',12);
ylabel('Standardized Res.','FontSize',12);
title('Standardized Residuals vs Order','FontSize',13);
set(gca,'LineWidth',1.2,'FontSize',12,'Box','on');
% ### Normality Test for Residuals-
% --- Descriptive statistics on standardised residuals ---

n         = numel(standardised_res);      
MeanVal   = mean(standardised_res);       
StdVal    = std(standardised_res);        
MinVal    = min(standardised_res);  
MaxVal    = max(standardised_res);
RangeVal  = range(standardised_res);      

Q1        = prctile(standardised_res, 25);
Q3        = prctile(standardised_res, 75);
IQR       = Q3 - Q1;                      

lower_bound = Q1 - 1.5 * IQR;
upper_bound = Q3 + 1.5 * IQR;

residualStats = table(n, MeanVal, StdVal, MinVal, MaxVal, RangeVal, Q1, Q3, IQR, lower_bound, upper_bound, ...
    'VariableNames', {'Count', 'Mean', 'Std', 'Min', 'Max', 'Range', 'Q1', 'Q3', 'IQR', 'LowerBound', 'UpperBound'});

disp('--- Descriptive Statistics of Standardised Residuals ---');
disp(residualStats);
% ### Box Plot of Residuals
% --- Create the boxplot ---
figure('Color','w','Position',[300 300 500 500]);
boxchart(standardised_res, 'BoxFaceColor', [0.2 0.6 0.8]);
hold on;

% --- Highlight IQR bounds on the plot ---
yline(lower_bound, '--r', 'Lower Bound (Q1 - 1.5*IQR)', 'LabelHorizontalAlignment','left');
yline(upper_bound, '--r', 'Upper Bound (Q3 + 1.5*IQR)', 'LabelHorizontalAlignment','left');

% --- Enhance visual appearance ---
title('Standardised Residuals Boxplot', 'FontSize', 13);
ylabel('Residual Value', 'FontSize', 12);
set(gca, 'LineWidth', 1.2, 'FontSize', 12, 'Box', 'on');
grid on;
hold off;
% ### Histogram with a normal overelay
k = round(1 + 3.322 * log10(n));
classRange = (MaxVal - MinVal) / k;

fprintf('\nChi-Square Test Setup:\n');
fprintf('Number of classes = %d, Class range = %.2f\n', k, classRange);

[histCounts, binEdges] = histcounts(standardised_res, k);

binCenters = binEdges(1:end-1) + diff(binEdges)/2;

figure('Color','w','Position',[100 100 950 360]);
boxplot(standardised_res, 'orientation', 'horizontal');
hold on;
xline(MeanVal,'r--','Mean','LabelHorizontalAlignment','left');
xline(lower_bound,'k:','Lower Bound');
xline(upper_bound,'k:','Upper Bound');
title('Boxplot of Standardised Residuals');
xlabel('Standardised Residual');
grid on; hold off;

figure('Color','w','Position',[100 100 950 360]);
hObs = histogram(standardised_res, 'BinEdges', binEdges, ...
    'FaceColor', [0.3 0.6 0.8], 'FaceAlpha', 0.8, 'EdgeColor', 'none');
hold on;

x = linspace(binEdges(1), binEdges(end), 400);
y = normpdf(x, MeanVal, StdVal) * n * classRange;
hPdf = plot(x, y, 'r-', 'LineWidth', 1.8);

title('Histogram with Normal Overlay');
xlabel('Standardised Residual');
ylabel('Frequency');

legend([hObs, hPdf], {'Observed', 'Normal'}, ...
    'Location', 'northeast', 'Box', 'off');
grid on; hold off;

cdf_edges = normcdf(binEdges, MeanVal, StdVal);

bin_prob = diff(cdf_edges);

expected = n * bin_prob;

ResidualBins = binCenters(:);
Observed   = histCounts(:);
Expected   = expected(:);

Classes_number = (1:k)';  
Table_Observed = table(Classes_number, ResidualBins, Observed, Expected, ...
    'VariableNames', {'Class', 'Standard_Residuals','Observed','Expected'});
disp(Table_Observed);

fprintf('Sum Observed = %.0f, Sum Expected = %.0f (should both be ~ n=%d)\n', ...
    sum(histCounts), sum(expected), n);


figure;
histogram(standardised_res, k, 'FaceColor', [0 0 1], 'EdgeColor', 'none');
hold on;

yl = ylim;
plot([MeanVal MeanVal], yl, 'r--', 'LineWidth', 1.5);

title('Histogram of Standardized Residuals');
xlabel('Standardized Res.');
ylabel('Frequency');
legend({'Observed','Mean'}, 'Location', 'northeast');
grid on;
hold off;

figure('Color','w');
probplot('normal', standardised_res);
title('Normal Probability Plot (Q-Q)');
grid on;
% ###  Chi-square statistic, degrees of freedom and p-value
chiSqValues = ((Observed - Expected).^2) ./ Expected;
chiSqTotal  = sum(chiSqValues);  
df = k - 1 - 2;                
pValue = 1 - chi2cdf(chiSqTotal, df);  

Chi2Table = table(ResidualBins, Observed, bin_prob', Expected, chiSqValues, ...
    'VariableNames', {'BinCenter','Observed','BinProb','Expected','ChiSq'});
disp(Chi2Table);
fprintf('                    %-6s %11.4f %11.4f %11.4f\n', ...
    'Sum =', sum(bin_prob), sum(Expected), chiSqTotal);

fprintf('Summary:');
fprintf('Number of observations (n): %d\n', n);
fprintf('Sturges bins (k): %d\n', k);
fprintf('Class range: %.4f\n', classRange);
fprintf('Mean of standardized residuals: %.4f\n', MeanVal);
fprintf('Standard deviation: %.4f\n', StdVal);

fprintf('\nGoodness-of-fit test (Normality via Chi-square):\n');
fprintf('   Chi-square statistic: %.4f\n', chiSqTotal);
fprintf('   Degrees of freedom : %d\n', df);
fprintf('   p-value            : %.6f\n', pValue);
% ### Decision Made
alpha = 0.05;
if pValue > alpha
    decision = "Fail to reject H₀ → Data consistent with Normality.";
else
    decision = "Reject H₀ → Data deviate from Normality.";
end
fprintf('\nDecision: %s\n', decision);
fprintf('\n--- Interpretation ---\n');
fprintf('χ²(%d) = %.3f, p = %.3f\n', df, chiSqTotal, pValue);
fprintf('→ %s\n', decision);
fprintf('Conclusion: The χ² test suggests %s\n', lower(decision));
% ### Predictions and Prediction Intervals
n       = numel(REI);
x_bar   = mean(REI);
s_x     = std(REI);             

RSE = sqrt( sum(raw_resid.^2) / (n - 2) );

REI_values = [4.0; 5.0; 8.0];   
alpha = 0.05;                     
conf_level = 1 - alpha;           
df_t = n - 2;                     

t_value = tinv(1 - alpha/2, df_t);

SE_pred_arr      = zeros(size(REI_values));
point_pred_arr   = zeros(size(REI_values));
err_arr          = zeros(size(REI_values));
lower_arr        = zeros(size(REI_values));
upper_arr        = zeros(size(REI_values));

for i = 1:numel(REI_values)
    x_new = REI_values(i);

    SE_pred = RSE * sqrt( 1 + (1/n) + ((x_new - x_bar).^2) / ( (s_x.^2) * (n - 1) ) );

    y_hat = predict(mdl, table(REI_values(i), 'VariableNames', {'REI'}));
    
    pred_error = t_value * SE_pred;

    lower_bound = y_hat - pred_error;
    upper_bound = y_hat + pred_error;

    SE_pred_arr(i)    = SE_pred;
    point_pred_arr(i) = y_hat;
    err_arr(i)        = pred_error;
    lower_arr(i)      = lower_bound;
    upper_arr(i)      = upper_bound;
end

prediction_tbl = table( ...
    REI_values, ...
    repmat(t_value, numel(REI_values), 1), ...
    SE_pred_arr, ...
    err_arr, ...
    lower_arr, ...
    point_pred_arr, ...
    upper_arr, ...
    'VariableNames', { ...
        'REI_x', ...
        't_value', ...
        'St_Error_of_Prediction', ...
        'Error', ...
        'Lower_Bound', ...
        'Point_Prediction', ...
        'Upper_Bound' ...
    } ...
);

disp('Prediction Results (95% interval):');
disp(prediction_tbl);

fprintf('\nParameters:\n');
fprintf('   Significance level (alpha): %.2f\n', alpha);
fprintf('   Prediction level (1-alpha): %.2f\n', conf_level);
fprintf('   x_bar (mean REI): %.4f\n', x_bar);
fprintf('   s_x  (std REI)  : %.4f\n', s_x);
fprintf('   t_value         : %.4f (df = %d)\n', t_value, df_t);
fprintf('   RSE             : %.4f\n', RSE);
fprintf('   R^2             : %.4f\n', r_squared);
fprintf('   RMSE            : %.4f\n', RMSE);

X_line = linspace(min(REI), max(REI), 200)';
Y_line = predict(mdl, table(X_line, 'VariableNames', {'REI'}));

figure('Color','w','Position',[200 200 900 540]); hold on;

h_data = scatter(REI, mortality, 60, 'filled', ...
    'MarkerFaceColor',[0.2 0.2 0.8], ...
    'MarkerEdgeColor','k');

h_line = plot(X_line, Y_line, 'k-', 'LineWidth', 2.0);

h_pred = gobjects(numel(REI_values),1); 

for i = 1:numel(REI_values)
    x0  = REI_values(i);
    y0  = point_pred_arr(i);
    ylo = lower_arr(i);
    yhi = upper_arr(i);

    plot([x0 x0], [ylo yhi], 'r-', 'LineWidth', 2, 'HandleVisibility','off');
    cap_width = range(REI) * 0.01;
    plot([x0-cap_width x0+cap_width], [ylo ylo], 'r-', 'LineWidth', 2, 'HandleVisibility','off');
    plot([x0-cap_width x0+cap_width], [yhi yhi], 'r-', 'LineWidth', 2, 'HandleVisibility','off');

    h_pred(i) = scatter(x0, y0, 80, 'r', 'filled', 'MarkerEdgeColor','k');

    % Staggered vertical offset (i-2)*10 keeps text boxes separated
    txt = sprintf('REI = %.1f\nŷ = %.1f\n95%% PI: [%.1f, %.1f]', x0, y0, ylo, yhi);
    text(x0 + 0.02*range(REI), y0 + (i-2)*10, txt, ...
        'FontSize',9, 'BackgroundColor',[1 0.9 0.9], ...
        'EdgeColor',[0.6 0 0], 'Color',[0.3 0 0], 'Margin',5);
end

xlabel('Radioactive Exposure Index (REI)','FontSize',12);
ylabel('Cancer Mortality Rate','FontSize',12);
title('Regression Line with 95% Prediction Intervals at Selected REI','FontSize',13);

legend([h_data, h_line, h_pred(1)], ...
    {'Observed data','Regression line (ŷ)','Predicted values (with 95% PI)'}, ...
    'Location','northwest','Box','off','FontSize',11);

set(gca,'LineWidth',1.2,'FontSize',12,'Box','on');
hold off;
