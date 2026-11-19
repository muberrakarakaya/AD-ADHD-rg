# TWAS Expression

## Overview

Brain-tissue expression TWAS analysis performed with FUSION using
CMC.BRAIN.RNASEQ reference weights.

## Pipeline

1. GWAS summary statistics → FUSION format (HapMap3-filtered)
2. FUSION run (22 chromosomes, AD + ADHD)
3. Combine results + FDR correction
4. Figures: volcano, Manhattan, Venn, scatter, bar, UpSet

## Key Results

### AD Expression

| Criterion | Count |
|---|---|
| Genes tested | 5,382 |
| FDR < 0.05 | 29 |
| Bonferroni < 0.05 | 11 |

Top genes: PVRL2 (3.6e-51), CR1 (2.1e-23), CLPTM1, PVR, MAPT, SNCA

Validation: identified genes align with known AD risk loci
(APOE region, immune, tau).

### ADHD Expression

| Criterion | Count |
|---|---|
| Genes tested | 5,382 |
| FDR < 0.05 | 85 |
| Bonferroni < 0.05 | 19 |

Top genes: MED8 (3.8e-9), RIT2, LSM6, KIFC2, ELOVL1

### AD vs ADHD Comparison

| Metric | Value |
|---|---|
| Shared genes (FDR < 0.05) | 1 (MPHOSPH9) |
| Pearson r (Z-scores) | -0.005 (p = 0.71) |

Interpretation: no significant genetic sharing — consistent with LDSC.

## Files

- `scripts/` — 6 modular R/bash scripts
- `results/` — combined results + per-chromosome `.dat` (gitignored)
- `figures/main/` — 15 publication-ready figures (PNG + PDF)