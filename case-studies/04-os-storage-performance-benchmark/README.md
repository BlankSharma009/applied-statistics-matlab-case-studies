# IT Procurement: Is One Operating System's Disk Access Actually Faster?

> **Individual project** · MATLAB · Two-sample t-test · F-test · Bootstrap χ² normality test

## Business problem

An IT team is choosing between two operating systems for a fleet of servers. A benchmark of **disk access response times** shows OS #2 averaging about 12 units faster than OS #1 (53.3 vs 65.7), and some stakeholders want to treat that as a deciding factor.

The question for the team: **is the speed gap real, or just noise from a small benchmark?** Buying on a difference that isn't there would mean licensing, migration and support decisions based on chance.

## Data

| | n | Mean response time | Std dev |
|---|---|---|---|
| System #1 | 13 | 65.69 | 23.44 |
| System #2 | 15 | 53.33 | 13.47 |

## Approach

1. **Descriptive statistics** and **IQR outlier screening**. The data was clean, with no outliers.
2. **Normality.** A Pearson χ² goodness-of-fit test with a **bootstrap p-value** (9,999 simulations), because the samples are too small for the usual χ² approximation.
3. **Equal variances.** An F-test (`vartest2`).
4. **Mean comparison.** A **pooled two-sample t-test**, chosen based on the F-test result.

![Normality checks](figures/normality_checks.png)

## Key results

| Step | Result |
|---|---|
| Normality, System #1 | χ² = 0.23, bootstrap p = 1.00: normal |
| Normality, System #2 | χ² = 3.40, bootstrap p = 0.16: normal |
| F-test for equal variances | **p = 0.0515**: equal variances assumed, though only just |
| Pooled t-test | t(26) = 1.74, **p = 0.094** |
| Welch t-test (robustness check) | p = 0.111 |

| t-test | Spread and means |
|---|---|
| ![t-test](figures/pooled_t_test.png) | ![Boxplot](figures/boxplot_and_means.png) |

## Recommendation

**There is no statistically significant difference in disk access speed** between the two operating systems at the 5% level. Welch's test, which does not assume equal variances, reaches the same conclusion. System #2 looks faster in this sample, but a gap that size is well within what random variation produces with 13–15 measurements.

So **disk speed should not be the deciding factor.** The choice should rest on things that clearly differ, such as licensing cost, security architecture, support and ecosystem compatibility. If performance really matters, run a larger and more controlled benchmark before deciding.

## Limitations

- The samples are small and unequal in size (13 and 15).
- The F-test p-value is borderline (0.0515), and System #1 is visibly more variable. This is why the Welch result is reported alongside the pooled test.
- The benchmark conditions (workload, hardware, caching) are not documented.

## How to run

```matlab
cd case-studies/04-os-storage-performance-benchmark
disk_access_ttest
```

This needs MATLAB with the **Statistics and Machine Learning Toolbox**. Bootstrap results can vary slightly from run to run.
