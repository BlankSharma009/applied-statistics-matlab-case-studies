# Public Health Risk: Quantifying the Link Between Radiation Exposure and Cancer Mortality

> **Individual project** · MATLAB · Linear regression · Prediction intervals · Residual diagnostics

## Business problem

A regional public-health authority is examining nine counties near a nuclear facility. Each county has been given a **Radioactive Exposure Index (REI)**, and the authority wants to know:

1. Is there a statistically reliable relationship between exposure and **cancer mortality**? How strong is it?
2. What mortality rate should be expected for a county with **REI = 5.0**?
3. Does mortality fall to zero when exposure is zero, or is there a baseline cancer rate unrelated to radiation?
4. How far can these findings be trusted, and what would improve the model?

The answers feed into how monitoring and healthcare resources are allocated.

## Data

| County | REI | Mortality (deaths per 100,000 person-years) |
|---|---|---|
| Clatsop | 8.3 | 210 |
| Columbia | 6.4 | 180 |
| Gilliam | 3.4 | 130 |
| Hood River | 3.8 | 170 |
| Morrow | 2.6 | 130 |
| Portland | 11.6 | 210 |
| Sherman | 1.2 | 120 |
| Umatilla | 2.5 | 150 |
| Wasco | 1.6 | 140 |

## Approach

1. **Simple linear regression** with `fitlm`: Mortality ~ REI.
2. **Inference on coefficients.** A 95% confidence interval for the slope and a test of whether the intercept is zero (does the line pass through the origin?).
3. **Prediction intervals**, built by hand, for new counties at REI = 4, 5 and 8.
4. **Residual diagnostics.** Residuals against the predictor, the fitted values and the observation order, plus a boxplot, histogram, Q-Q plot and χ² normality test.

![Regression fit](figures/regression_fit.png)

## Key results

| Metric | Value |
|---|---|
| Fitted model | **Mortality = 118.45 + 9.03 × REI** |
| R² | **0.842**: exposure explains about 84% of the variation in mortality |
| Correlation r | 0.9175 |
| Slope p-value | 0.00049 |
| 95% CI for the slope | **[5.53, 12.53]**: entirely positive |
| Intercept 95% CI | [98.67, 138.23], p = 2.1 × 10⁻⁶: **not zero** |
| Residual normality (χ²) | χ²(1) = 1.30, p = 0.255: assumption holds |
| RMSE | 14.58 |

**Prediction for a county with REI = 5.0:** a point estimate of **163.6** deaths per 100,000, with a **95% prediction interval of 127.3 to 200.0**.

![Prediction intervals](figures/prediction_intervals.png)

## Interpretation and recommendation

- **There is a strong positive association.** Each 1-unit increase in REI is linked to about **9 extra deaths per 100,000 person-years**. Because the confidence interval for the slope excludes zero, an effect of zero is ruled out at the 95% level.
- **There is a baseline cancer rate.** An intercept of about 118 deaths means substantial cancer mortality would exist even with no measured exposure. Other factors such as age profile, smoking and industrial pollution are clearly at work.
- **Plan using intervals, not single numbers.** For a county with REI = 5, budgets and capacity plans should cover anything from about 127 to 200 deaths per 100,000, not just 164.

**Recommended next steps:**
- Collect data from many more counties. With **n = 9**, one high-leverage point such as Portland (REI 11.6) can move the line a long way.
- Move to **multiple regression** with confounders (median age, urbanisation, smoking prevalence, industrial density) before reading the slope as a causal effect.

## Limitations

- **The sample is very small** (9 observations, 7 degrees of freedom).
- **The data is observational.** It shows correlation, not proven causation.
- **There are likely omitted confounders**, as the large intercept suggests.

![Residuals](figures/residuals_vs_predictor.png)

## How to run

```matlab
cd case-studies/02-environmental-exposure-health-risk
exposure_mortality_regression
```

This needs MATLAB with the **Statistics and Machine Learning Toolbox**. The data is defined inside the script.
