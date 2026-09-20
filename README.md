
## Overview

Comprehensive genetic analysis pipeline investigating the relationship between **Alzheimer's disease (AD)** and **Attention-Deficit/Hyperactivity Disorder (ADHD)** through:

- **Genetic correlation** (LD Score Regression)
- **Transcriptome-Wide Association Study** (expression + splicing)
- *Mendelian Randomization (planned)*
- *Polygenic Risk Scores (planned)*

## Key Finding

**No significant genetic sharing between AD and ADHD.** Three independent methods converge:

| Method | Result |
|---|---|
| LDSC genetic correlation | rg = 0.11 (SE = 0.24), p = 0.63 |
| TWAS expression overlap | 1/114 genes shared (MPHOSPH9) |
| TWAS splicing overlap | 2/153 clusters (1 gene: ARL6IP4) |

## Authors

- Müberra Karakaya
- Ebrar Kocaman
- Yaren Berin Dinç

*Full author information will be added upon publication.*

## Repository Structure

```
alz-adhd-rg/
├── README.md
├── CONTRIBUTING.md
├── LICENSE                      MIT License
├── analysis_master.Rmd          Main pipeline (narrative + code)
├── 01_ldsc/                     LD Score Regression (✅ Completed)
├── 02_twas/                     TWAS (✅ Completed)
│   ├── expression/              Expression TWAS (FUSION)
│   └── splicing/                Splicing TWAS (FUSION)
├── 03_mr/                       Mendelian Randomization (📝 Planned)
└── 04_prs/                      Polygenic Risk Scores (📝 Planned)
```

## Main Results

### 01 — LDSC

| Analysis | AD | ADHD |
|---|---|---|
| SNP-h² (SE) | 0.067 (0.015) | 0.093 (0.004) |
| Intercept | 1.024 | 1.038 |
| **Genetic correlation** | **rg = 0.11 (0.24), p = 0.63** | |

### 02 — TWAS Expression

| Analysis | Significant genes (FDR<0.05) |
|---|---|
| AD | 29 (top: PVRL2, CR1, CLPTM1, MAPT, SNCA) |
| ADHD | 85 (top: MED8, RIT2, LSM6, KIFC2) |
| Overlap | 1 (MPHOSPH9) |

### 02 — TWAS Splicing

| Hastalık | Anlamlı splicing cluster | Benzersiz gen |
|---|---:|---:|
| AD | 32 (top: CLU, MTCH2, MAPT, TREM2) | 18 |
| ADHD | 121 | 73 |
| Overlap | 2 cluster | 1 gen (ARL6IP4) |

## Data Sources

| Dataset | Source | N | Build |
|---------|--------|---|-------|
| AD GWAS | PGC-ALZ2 (Wightman et al. 2021) | 74,004 | GRCh37 |
| ADHD GWAS | Demontis et al. 2023 | 225,534 | GRCh37 |
| dbSNP | NCBI common_all b151 | — | GRCh37 |
| LD scores | 1000 Genomes EUR | — | — |
| FUSION weights | CMC.BRAIN.RNASEQ | ~5,400 genes | — |
| Splicing weights | CMC.BRAIN.RNASEQ_SPLICING | 7,782 clusters | — |

## Requirements

- **R** >= 4.0 (`data.table`, `ggplot2`, `qqman`, `ggrepel`, `ggVennDiagram`)
- **Python** 3.9+ (`numpy`, `scipy`, `pandas`, `bitarray`)
- **LDSC** (CBIIT/ldsc fork, Python 3 compatible)
- **FUSION** (gusevlab/fusion_twas)
- **PLINK** 1.9 (for LD reference)
- Conda environment `ldsc39`

## Quick Start

```bash
# 01 - LDSC
cd 01_ldsc/scripts/
bash 01_data_prep.sh
Rscript 02_ad_prepare.R
Rscript 03_adhd_prepare.R
bash 04_ldsc.sh

# 02 - TWAS Expression
cd 02_twas/expression/scripts/
Rscript 01_prepare_gwas.R
bash 02_run_fusion_ad.sh
bash 03_run_fusion_adhd.sh
Rscript 04_combine_results.R
Rscript 05_figures.R
Rscript 06_comparison.R
```

## Critical Notes

- **Turkish locale:** All `awk` commands use `LC_ALL=C` to handle decimal separators correctly.
- **FDR calculation:** Uses `n = sum(!is.na(TWAS.P))` to exclude NA values.
- **Multi-allelic SNPs:** 1,662 incompatible rsIDs removed before LDSC `--rg`.
- **AD h2 in rg context:** 0.0072 (vs 0.0672 standalone) - interpret rg with caution.
- **MHC region:** Analyzed separately due to complex LD structure (0 significant in both traits).

## License

MIT License - see [LICENSE](LICENSE) file for details.

## Contact

- **Müberra Karakaya** - muberrakarakaya0@gmail.com
- **GitHub Issues** - for bug reports and feature requests

---

*Last updated: 2026-09-14*

