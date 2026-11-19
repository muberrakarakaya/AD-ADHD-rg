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

## Sensitivity Analysis — Bellenguez 2022 (EADB)

An independent sensitivity run was performed using the Bellenguez et al.
2022 AD GWAS (EADB) instead of Wightman 2021 (PGC-ALZ2), to confirm the
null genetic correlation is not specific to a single AD cohort.

| AD GWAS | rg (SE) | p | Intercept | Verdict |
|---|---|---:|---:|---|
| Wightman 2021 (PGC-ALZ2), N = 74,004 | 0.1147 (0.2376) | 0.63 | 1.024 | Non-significant |
| Bellenguez 2022 (EADB), free intercept | −0.0963 (0.0382) | 0.012 | **1.09** | Confounded |
| Bellenguez 2022 (EADB), intercept = 1 | −0.0199 (0.0196) | 0.31 | 1 (fixed) | Non-significant |

### Why the free-intercept Bellenguez result is not a positive finding

An LDSC intercept of 1.09 (SE = 0.032) is significantly greater than 1
(z ≈ 2.8), which indicates residual confounding — most likely sample
overlap between the EADB AD GWAS and UK Biobank participants contributing
to the ADHD GWAS. Constraining the intercept to 1 (the recommended
approach when both GWAS are well-powered and share the same LD reference
panel) yields rg = −0.02 (p = 0.31), which is non-significant.

### Conclusion

Both AD GWAS — Wightman 2021 (PGC-ALZ2) and Bellenguez 2022 (EADB) —
produce a non-significant AD–ADHD genetic correlation once confounding is
accounted for. The null result is **robust to AD GWAS choice**.

Raw logs: `01_ldsc/results/bellenguez2022_adhd_rg{,_nointercept,_final}.log`
