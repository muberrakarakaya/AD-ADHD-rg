# 01 — LD Score Regression (Genetic Correlation)

## Purpose

Analysis of the genetic correlation between Alzheimer's disease (AD) and
ADHD using LDSC.

## Contents

- `analysis_ldsc.Rmd` — main pipeline
- `scripts/` — executable scripts
- `results/` — LDSC output logs
- `figures/` — Manhattan, QQ, forest plots

## Key Results

- AD h²: 0.067 (0.015)
- ADHD h²: 0.093 (0.004)
- AD–ADHD rg: 0.11 (0.24), p = 0.63 (not significant)

## Dependencies

- LDSC (CBIIT/ldsc fork)
- Python 3.9+
- 1000 Genomes EUR (`eur_w_ld_chr`)
- Conda environment: `ldsc39`

## Run

```bash
bash scripts/01_data_prep.sh
Rscript scripts/02_ad_prepare.R
Rscript scripts/03_adhd_prepare.R
bash scripts/04_ldsc.sh
```
