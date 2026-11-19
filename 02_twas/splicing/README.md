# TWAS Splicing

## Overview

Alternative splicing TWAS analysis performed with FUSION using
CMC.BRAIN.RNASEQ_SPLICING reference weights. Multiple splice clusters
were tested per gene.

## Pipeline

1. GWAS → FUSION format (HapMap3-filtered; same as expression)
2. FUSION run (22 chromosomes × 7,782 clusters)
3. Combine results + FDR
4. Figures: volcano, Manhattan, Venn, scatter

## Key Results

### AD Splicing

| Criterion | Count |
|---|---|
| Clusters tested | 7,685 |
| FDR < 0.05 | 32 clusters (18 unique genes) |
| Bonferroni < 0.05 | 15 |

Top clusters:
- CLU (chr8): p = 3.8e-20 — clusterin, known AD risk gene
- MTCH2 (chr11): 3 clusters — mitochondrial
- MAPT (chr17): tau
- TREM2 (chr6): immune receptor

### ADHD Splicing

| Criterion | Count |
|---|---|
| Clusters tested | 7,549 |
| FDR < 0.05 | 121 clusters (73 unique genes) |
| Bonferroni < 0.05 | 12 |

Top clusters: CYHR1, LSM6 (3 clusters), RPLP2, XRN2, ICA1L

### AD vs ADHD Comparison

| Metric | Value |
|---|---|
| Shared genes (FDR < 0.05) | 1 (ARL6IP4) |
| Pearson r (Z-scores) | 0.00 (p = 0.97) |

Interpretation: no significant genetic sharing — consistent with
expression TWAS and LDSC.

## Cross-Analysis Consistency

LSM6 and RPLP2 are significant in both expression and splicing — this
demonstrates the pipeline's internal consistency.

## Files

- `scripts/` — 6 modular scripts
- `results/` — combined results
- `figures/main/` — 12 publication-ready figures (PNG + PDF)