# Retail Analytics: Does Social Media Engagement Drive E-commerce Sales?

> **Individual project** · MATLAB · Correlation analysis · Assumption testing

## Business problem

An online retailer's marketing team is arguing over whether likes, comments and shares bring in revenue or are just **vanity metrics**. Finance wants evidence before raising the social media budget. The team pulled **24 months** of data on:

- **Social media engagement**: total monthly interactions
- **E-commerce sales**: monthly revenue in GBP

The questions:

1. What do the two metrics look like, and is the data clean?
2. Which statistical measure suits the relationship between them?
3. How strong is that relationship, and what should the business do about it?

## Approach

1. **Descriptive statistics** and **IQR outlier screening**. No outliers were found in either metric.
2. **Assumption checks.** Pearson's χ² goodness-of-fit test for normality and an F-test on the variances.
3. **Pearson correlation.** Both variables are continuous and ratio-scaled, and the scatter plot shows a clear linear trend.
4. **Visualisation.** A scatter plot with a fitted trend line, plus histograms and Q-Q plots.

## Key results

| Metric | Value |
|---|---|
| Months of data | 24 |
| Engagement: mean ± SD | 3,042 ± 1,179 interactions |
| Sales: mean ± SD | £30,054 ± £12,185 |
| **Pearson r** | **0.989** (p = 1.2 × 10⁻¹⁹) |
| R² | 0.978: engagement accounts for about 98% of the month-to-month variation in sales |
| Spearman ρ (robustness check) | 0.977 (p = 3.7 × 10⁻¹⁶) |
| Trend-line slope | about **£10.2 of extra monthly revenue per extra interaction** |

![Engagement vs sales](figures/engagement_vs_sales.png)

## Recommendation

**Engagement and revenue move almost in lockstep.** Social engagement is the strongest single indicator of sales in this dataset.

1. **Scale up targeted social campaigns.** Creator partnerships and community activity track directly with revenue, so this is the area to invest in and measure.
2. **Use engagement as a leading indicator.** Monitor interactions in real time to anticipate sales swings and adjust inventory and fulfilment ahead of demand.
3. **Run a controlled test before treating this as cause and effect.** For example, an A/B test of extra ad spend in some regions would show whether boosting engagement *causes* more sales, or whether both are driven by a common factor such as seasonality or promotions.

## Limitations

- **Correlation is not causation.** Seasonal peaks or promotions could lift both metrics at once.
- **The χ² normality test rejected normality** for both metrics (p = 0.002 and p = 0.007). Pearson's r still describes the linear association, but its p-value relies on normality. The **Spearman rank correlation (ρ = 0.977)** needs no such assumption and confirms the result.
- **The F-test compares variances of variables in different units** (interactions vs GBP), so its result does not inform this analysis.
- With 24 monthly points, any lag effects or trends over time are not modelled.

![Normality diagnostics](figures/normality_diagnostics.png)

## How to run

```matlab
cd case-studies/05-social-engagement-revenue-link
engagement_sales_correlation
```

This needs MATLAB with the **Statistics and Machine Learning Toolbox**.
