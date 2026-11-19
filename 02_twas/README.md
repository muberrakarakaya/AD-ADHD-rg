# 02 — TWAS (Transcriptome-Wide Association Study)

## Overview

Transcriptome-wide association analysis for two phenotypes (AD, ADHD)
using FUSION (Gusev et al. 2016) with brain-tissue reference weights.

Two parallel sub-analyses:

| Sub-analysis | Weight type | Unit tested |
|---|---|---|
| `expression/` | Gene expression level | ~5,400 genes |
| `splicing/` | Alternative splicing | ~7,700 clusters |

## Key Results

| Analysis | AD significant (FDR < 0.05) | ADHD significant (FDR < 0.05) | Overlap |
|---|---|---|---|
| Expression | 29 | 85 | 1 (MPHOSPH9) |
| Splicing | 32 clusters (18 genes) | 121 clusters (73 genes) | 1 gene (ARL6IP4) |

**Key finding:** No significant genetic sharing between AD and ADHD was
detected at either the expression or the splicing level. This is
consistent with LDSC (rg = 0.11, p = 0.63).

## Directory Structure

```
02_twas/
├── README.md
├── expression/
│   ├── README.md
│   ├── scripts/
│   ├── results/
│   └── figures/
└── splicing/
    ├── README.md
    ├── scripts/
    ├── results/
    └── figures/
```

## Data Sources

| Dataset | Source | N |
|---|---|---|
| AD GWAS | PGC-ALZ2 (Wightman 2021) | 74,004 |
| ADHD GWAS | Demontis 2023 | 225,534 |
| FUSION weights | CMC.BRAIN.RNASEQ | ~5,400 genes |
| Splicing weights | CMC.BRAIN.RNASEQ_SPLICING | 7,782 clusters |
| LD reference | 1000 Genomes EUR (PLINK) | — |
| HapMap3 SNPs | FUSION bundle | 1.2M |

## Requirements

- FUSION (gusevlab/fusion_twas)
- R ≥ 4.0 with `data.table`, `ggplot2`, `ggrepel`, `ggVennDiagram`, `UpSetR`
- PLINK 1.9 (for LD reference)
- 1000 Genomes EUR LD reference

## Reproducibility

Each sub-analysis has its own pipeline.

### Expression

```bash
cd expression/scripts/
Rscript 01_prepare_gwas.R
bash 02_run_fusion_ad.sh
bash 03_run_fusion_adhd.sh
Rscript 04_combine_results.R
Rscript 05_figures.R
Rscript 06_comparison.R
```

### Splicing

```bash
cd splicing/scripts/
# Same pipeline, using splicing weights
```

## Critical Notes

- **Turkish locale:** all `awk` commands use `LC_ALL=C` to handle decimal
  separators correctly.
- **FDR calculation:** `n = sum(!is.na(TWAS.P))` to exclude NA values.
- **MHC region:** analyzed separately due to complex LD structure
  (0 significant in both phenotypes).


