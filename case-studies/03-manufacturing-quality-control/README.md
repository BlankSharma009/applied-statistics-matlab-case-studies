# Manufacturing Quality Control: Conductor Defects and Paint Viscosity

> **Individual project** · MATLAB · Poisson modelling · One-sample t-test · Process capability

This case study covers two quality problems from industrial production lines.

---

## Part A: Defect risk in electrical conductor wire

### Business problem

A cable manufacturer sees an average of **2.6 manufacturing defects per metre** of conductor. Customers buy wire in 1 m, 5 m and 10 m lengths, and the quality team needs to estimate the defect risk for each so it can set inspection thresholds, warranty terms and scrap budgets.

### Approach

Defects are rare, independent events spread over a continuous length, so they follow a **Poisson distribution** with λ = 2.6 × length. The model assumes four things:
- The interval is fixed (the length of wire).
- Defects occur independently of one another.
- The defect rate is constant along the wire.
- Two defects cannot occur at exactly the same point.

### Results

| Scenario | λ | Probability |
|---|---|---|
| Exactly 2 defects in **1 m** | 2.6 | **25.1%** |
| More than 8 defects in **5 m** | 13 | **90.0%** |
| Fewer than 20 defects in **10 m** | 26 | **9.7%** |

### What it means for the business

- About **1 in 4** single-metre lengths has exactly two defects, so this baseline rate needs active monitoring.
- Defect counts grow quickly with length. **9 in 10** five-metre spools carry more than 8 defects, so any tolerance written for long spools has to be set per metre, not per spool.
- Keeping a 10 m length under 20 defects happens less than 10% of the time. Any contract that promises low defect counts on long runs would be breached routinely.

---

## Part B: Is the paint line hitting its viscosity target?

### Business problem

An industrial paint line targets a viscosity of **34 seconds** (Ford Cup method), with a specification of **34 ± 1 s**. The plant tested 15 batches and wants to know:

1. Is the process mean on target?
2. What is the plausible range for the true process mean?
3. What fraction of batches will fall **outside specification** in the long run?

### Data

The 15 batch readings (seconds) were 33.75, 33.05, 34.00, 33.81, 33.46, 34.02, 33.58, 33.27, 33.49, 33.20, 34.62, 33.00, 33.54, 34.12 and 33.84.

### Approach

1. **Descriptive statistics** and an **IQR outlier screen**. No outliers were found.
2. **Normality checks.** Pearson's χ² test returns NaN with only 15 points because the expected counts per bin are too small, so the script falls back to a **Lilliefors test**, which gives p = 0.50 (normal).
3. A **one-sample t-test** against the 34 s target.
4. A **95% confidence interval** for the mean.
5. **Process capability.** The probability of falling outside the 33–35 s limits under a fitted normal model.

![Descriptives](figures/viscosity_descriptives.png)

### Results

| Question | Result |
|---|---|
| Sample mean / std dev | 33.65 s / 0.439 s |
| t-test vs 34 s | t(14) = −3.086, **p = 0.008**: **off target** |
| 95% CI for the mean | **[33.41, 33.89] s**: excludes 34 |
| Below LSL (33 s) | 6.95% |
| Above USL (35 s) | 0.11% |
| **Total out of spec** | **≈ 7.05% of batches** |

| t-test rejection region | Out-of-spec area |
|---|---|
| ![t-test](figures/t_test_rejection_region.png) | ![Capability](figures/process_capability.png) |

### Recommendation

The process runs **consistently too thin**: the mean sits about 0.35 s below target. Almost all of the out-of-spec risk is on the **low side**. Moving the process mean back up to 34 s would cut rejects sharply, with no need to reduce variation first. After that, keep an X-bar control chart running to catch drift early.

---

## How to run

```matlab
cd case-studies/03-manufacturing-quality-control
defects_and_viscosity_qc
```

This needs MATLAB with the **Statistics and Machine Learning Toolbox**.
