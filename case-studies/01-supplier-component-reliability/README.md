# Supplier Evaluation: Does the New Heating Resistor Really Last Longer?

> **Team project** · MATLAB · Hypothesis testing · Reliability analysis

## Business problem

A kitchen-appliance manufacturer buys heating resistors as a core raw material. A competing supplier says its resistor is identical to the current part but **lasts longer**, and it offers the part **at the same price** to win the contract. The supplier backs the claim with its own accelerated life test data.

Switching suppliers on a critical component is a risky decision. If the claim is real, the manufacturer gets more durable products and fewer warranty returns at no extra cost. If it is not, the switch adds supply-chain risk and gains nothing. Management asked four questions:

1. What does the test data actually show?
2. Is there a real difference between the old and new resistors?
3. Should we switch suppliers?
4. What are the limitations of the evidence we were given?

## Data

The supplier ran an accelerated life test: **20 current (old) resistors and 20 new resistors**, each run under stress until it failed. The data is in [`data/resistor_lifetimes.csv`](data/resistor_lifetimes.csv).

| | Old | New |
|---|---|---|
| N | 20 | 20 |
| Mean (h) | 33.45 | **40.50** |
| Median (h) | 34 | **42** |
| Std dev (h) | 12.42 | 12.12 |
| Min / Max (h) | 11 / 64 | 16 / 61 |
| IQR (h) | 15 | 16.5 |
| Units lasting ≥ 40 h | 5 | **12** |

## Approach

1. **Exploratory analysis.** Descriptive statistics, boxplots and overlaid histograms, plus Tukey IQR fences to check for outliers.
2. **Standardisation.** Z-score and robust (median/IQR) scaling to compare the shapes of the two distributions.
3. **Normality checks.** Q-Q plots and Pearson's χ² goodness-of-fit test, with bins chosen by Sturges' rule.
4. **Equal-variance check.** A two-sided F-test (`vartest2`), which decides which form of t-test is appropriate.
5. **Mean comparison.** A two-sample independent t-test.
6. **Robustness checks.** Welch's t-test, the non-parametric Mann-Whitney test, effect size (Cohen's d), a power analysis and a Weibull reliability fit.

| Distribution of lifetimes | Old vs new overlaid |
|---|---|
| ![Boxplot](figures/boxplot_old_vs_new.png) | ![Histogram](figures/combined_histogram.png) |

## Key results

| Test | Result | What it means |
|---|---|---|
| χ² normality (old) | χ²(2) = 0.185, p = 0.911 | Consistent with a normal distribution |
| χ² normality (new) | χ²(2) = 0.429, p = 0.807 | Consistent with a normal distribution |
| F-test, equal variances | F(19,19) = 1.050, p = 0.916 | The two spreads are statistically the same |
| Pooled two-sample t-test | t(38) = −1.82, **p = 0.077** | Not significant at the 5% level |
| 95% CI for the difference (old − new) | [−14.9, +0.8] h | The interval only just includes zero |
| Mann-Whitney U | p = 0.062 | The non-parametric test agrees |
| Effect size (Cohen's d) | **0.57** | A medium-sized effect |
| Weibull characteristic life | 37.5 h (old) vs **44.8 h (new)** | Shape 3.0 → 4.0: the new part also fails more predictably |

| Normality checks | |
|---|---|
| ![QQ old](figures/qq_old.png) | ![QQ new](figures/qq_new.png) |

## Recommendation

**The new resistor looks better, but the evidence is promising rather than proven.**

- Average life rises by about **7 hours (+21%)**, the median rises by 8 hours, and the shortest-lived new unit outlasts the shortest-lived old unit (16 h vs 11 h).
- With p = 0.077 we cannot claim the improvement at the conventional 95% confidence level. The medium effect size suggests this is mainly because **20 units per design is too small a sample**.

**What we advised the manufacturer to do:**

1. **Run a confirmation test before committing.** About **48–49 units per design** would give 80% power to detect an effect of this size.
2. **Run a pilot or dual-source the part** rather than switching outright. The price is the same, so a trial costs little.
3. **Ask for an independent test.** The supplier collected this data itself, which is a conflict of interest.

## Difficulties with the data

- **Small sample.** With 20 units per group, a real 21% improvement can still fall short of significance.
- **Supplier-generated data.** The test conditions, stress level and unit selection were not independently verified.
- **Accelerated testing.** Stress-test hours do not translate directly into real-world service life.
- **Pairing.** The data arrives side by side, but the rows are not matched units, so the samples must be analysed as independent groups.
- **Lifetime data is usually skewed.** Weibull reliability models are more natural here than a normal distribution.

## How to run

```matlab
cd case-studies/01-supplier-component-reliability
resistor_lifetime_analysis
```

This needs MATLAB with the **Statistics and Machine Learning Toolbox**. The script reads `data/resistor_lifetimes.csv`.

## Files

| File | Purpose |
|---|---|
| `resistor_lifetime_analysis.m` | Full analysis pipeline |
| `data/resistor_lifetimes.csv` | Accelerated life test data (hours to failure) |
| `figures/` | Plots exported from the analysis |
