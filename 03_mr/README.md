# 03 — Mendelian Randomization (MR)

## Overview

Bidirectional two-sample MR analysis testing whether genetic liability
to AD causally affects ADHD risk (and vice versa).

## Method

| Component | Detail |
|---|---|
| Tool | TwoSampleMR (Hemani et al. 2018) |
| AD GWAS | Bellenguez 2022 (PGC-ALZ2) |
| ADHD GWAS | Demontis 2023 |
| LD clumping | PLINK 1.9, r² < 0.001, 10 Mb window |
| Instruments | 22 (AD), 21 (ADHD) after clumping |
| F-statistic | AD: mean 305, min 30 | ADHD: mean 39, min 30 |
| Methods | IVW, MR-Egger, weighted median, weighted mode, simple mode |
| Sensitivity | MR-Egger intercept, Cochran's Q, MR-PRESSO, leave-one-out |

## Results

### AD → ADHD

| Method | b | SE | p | OR (95% CI) |
|---|---:|---:|---:|---|
| IVW | -0.010 | 0.013 | 0.42 | 0.99 (0.96–1.02) |
| MR-Egger | -0.021 | 0.016 | 0.22 | 0.98 (0.95–1.01) |
| Weighted median | -0.020 | 0.015 | 0.18 | 0.98 (0.95–1.01) |
| Weighted mode | -0.020 | 0.015 | 0.18 | 0.98 (0.95–1.01) |

**No causal effect** (all p > 0.05).

### ADHD → AD

| Method | b | SE | p | OR (95% CI) |
|---|---:|---:|---:|---|
| IVW | 0.066 | 0.036 | 0.069 | 1.07 (0.99–1.15) |
| MR-Egger | -0.020 | 0.197 | 0.92 | 0.98 (0.66–1.44) |
| Weighted median | 0.039 | 0.052 | 0.45 | 1.04 (0.94–1.15) |
| Weighted mode | 0.009 | 0.088 | 0.92 | 1.01 (0.85–1.20) |

**Borderline IVW** (p=0.069) but MR-Egger shows **opposite direction**
(b = -0.020) — consistent with **low power, not causality**.

### Sensitivity — all tests PASS

| Direction | Egger intercept | Cochran's Q | MR-PRESSO | F-stat |
|---|---:|---:|---:|---:|
| AD → ADHD | p=0.32 ✅ | p=0.75 ✅ | p=0.59 ✅ | 305 ✅ |
| ADHD → AD | p=0.66 ✅ | p=0.54 ✅ | p=0.55 ✅ | 39 ✅ |

No directional pleiotropy, no heterogeneity, no outliers detected.

## Interpretation

**No causal relationship** between AD and ADHD genetic liability
in either direction. The borderline ADHD → AD IVW signal (p=0.069) is
not supported by MR-Egger (opposite direction), weighted median (p=0.45),
or weighted mode (p=0.92).

## Cross-layer context

| Layer | AD ∩ ADHD |
|---|---|
| LDSC | rg = 0.11 (p = 0.63) |
| **MR (this module)** | **OR ≈ 1.0, no causality** |
| TWAS (expression) | 1 gene (MPHOSPH9) |
| TWAS (splicing) | 1 gene (ARL6IP4) |
| PWAS | 0 shared proteins |
| SMR | 0 shared genes (Bonferroni) |

## Scripts

| Script | Purpose |
|---|---|
| `01_prepare_data.R` | Load portal GWAS, extract genome-wide significant SNPs |
| `02_clump_local.R` | PLINK local LD clumping |
| `03_run_mr.R` | Bidirectional MR (IVW, Egger, median, mode) |
| `04_sensitivity.R` | Pleiotropy, heterogeneity, MR-PRESSO, LOO |
| `05_figures.R` | Scatter, forest, funnel, leave-one-out plots |

## Results files

- `results/tables/MR_AD_to_ADHD.csv` — Direction 1 main results
- `results/tables/MR_ADHD_to_AD.csv` — Direction 2 main results
- `results/tables/*_egger_intercept.csv` — Pleiotropy test
- `results/tables/*_heterogeneity.csv` — Cochran's Q
- `results/tables/*_leaveoneout.csv` — LOO analysis
- `results/figures/*.png` — 8 plots (4 per direction)

## References

- Hemani G, Zheng J, Elsworth B, et al. (2018). The MR-Base platform supports systematic causal inference across the human phenome. *eLife* 7:e34408.
- Bellenguez C, et al. (2022). *Nature Genetics* 54:412–436.
- Demontis D, et al. (2023). *Nature Genetics* 55:198–208.
- Verbanck M, et al. (2018). *Nature Genetics* 50:693–698. (MR-PRESSO)
- Burgess S, Thompson SG. (2017). *Eur J Epidemiol* 32:377–389. (MR-Egger)
