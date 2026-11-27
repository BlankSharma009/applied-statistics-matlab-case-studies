# Applied Statistics Case Studies in MATLAB

Five real-world decision problems, each solved with statistical analysis in MATLAB, from supplier selection and manufacturing quality to public-health risk, IT procurement and marketing ROI.

Each case study is set out the way a business stakeholder would read it: **the problem → the data → the approach → the results → the recommendation → the limitations**.

> Built during my MSc in Applied Artificial Intelligence at WMG, University of Warwick (Applied Statistics for AI module).

---

## Case studies

| # | Business question | Methods | Headline finding |
|---|---|---|---|
| 01 | [**Should we switch component suppliers?**](case-studies/01-supplier-component-reliability): a new supplier claims its resistor lasts longer at the same price *(team project)* | EDA, χ² goodness-of-fit, F-test, two-sample t-test, effect size, Weibull | +21% mean life (d = 0.57), but p = 0.077: **pilot it and gather more data before switching** |
| 02 | [**How strongly is radiation exposure linked to cancer mortality?**](case-studies/02-environmental-exposure-health-risk) | Linear regression, confidence and prediction intervals, residual diagnostics | R² = 0.84, about **+9 deaths per 100k for each unit of exposure**, with a baseline of about 118 |
| 03 | [**What is our defect risk, and is the paint line on target?**](case-studies/03-manufacturing-quality-control) | Poisson modelling, one-sample t-test, process capability | Paint runs **0.35 s too thin**, so about **7% of batches fall out of spec** |
| 04 | [**Is one OS really faster at disk access?**](case-studies/04-os-storage-performance-benchmark) | Bootstrap χ², F-test, pooled and Welch t-tests | **No significant difference** (p = 0.094): decide on cost and security instead |
| 05 | [**Does social engagement drive online sales?**](case-studies/05-social-engagement-revenue-link) | Pearson and Spearman correlation, assumption testing | **r = 0.989**: engagement is a strong leading indicator of revenue |

---

## Skills demonstrated

- **Exploratory data analysis.** Descriptive statistics, IQR outlier screening, boxplots, histograms and Q-Q plots.
- **Assumption testing.** Pearson's χ² goodness-of-fit (Sturges binning, bootstrap p-values), Lilliefors and F-tests for variance.
- **Hypothesis testing.** One-sample, pooled and Welch t-tests, with non-parametric checks (Mann-Whitney, Spearman).
- **Modelling.** Linear regression with confidence and prediction intervals, Poisson defect models, normal process-capability models and Weibull reliability.
- **Decision-making.** Turning p-values and effect sizes into practical recommendations, and stating the limitations plainly.

## Repository structure

```
case-studies/
├── 01-supplier-component-reliability/    # team project: resistor accelerated life test
├── 02-environmental-exposure-health-risk/
├── 03-manufacturing-quality-control/
├── 04-os-storage-performance-benchmark/
└── 05-social-engagement-revenue-link/
    ├── README.md        # business write-up and results
    ├── *.m              # MATLAB analysis script
    └── figures/         # plots exported from the analysis
```

## Running the code

The scripts require **MATLAB R2021a or later** with the **Statistics and Machine Learning Toolbox**.

```matlab
cd case-studies/02-environmental-exposure-health-risk
exposure_mortality_regression
```

Each script is self-contained. All data is defined in the script itself, except case study 01, which reads `data/resistor_lifetimes.csv`.

## Author

**Dhruv Sharma** · MSc Applied AI, University of Warwick · formerly IBM Data & AI
