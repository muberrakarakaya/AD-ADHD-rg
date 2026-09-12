# Alzheimer's Disease and ADHD: Genetic Correlation Analysis

## Overview
LDSC-based genetic correlation analysis between Alzheimer's disease (AD) 
and Attention-Deficit/Hyperactivity Disorder (ADHD).

**Main result:** No significant genetic correlation (rg = 0.11, SE = 0.24, p = 0.63).

## Authors
| Name | Role | Affiliation |
|------|------|-------------|
| Müberra Karakaya | Project lead, bioinformatics | [University] |
| [Co-author 1] | Biostatistics | [University] |
| [Co-author 2] | Data curation | [University] |

## Repository Structure
alz-adhd-rg/
├── README.md              This file
├── CONTRIBUTING.md        Contribution guidelines
├── analysis.Rmd           Main pipeline (narrative + code)
├── scripts/               Executable scripts
│   ├── 01_data_prep.sh
│   ├── 02_ad_prepare.R
│   ├── 03_adhd_prepare.R
│   └── 04_ldsc.sh
├── results/               LDSC output logs
└── figures/               Generated figures

## Data Sources
| Dataset | Source | N | Build |
|---------|--------|---|-------|
| AD GWAS | PGC-ALZ2 (Wightman 2021) | 74,004 | GRCh37 |
| ADHD GWAS | Demontis 2023 | 225,534 | GRCh37 |
| dbSNP | NCBI common_all b151 | - | GRCh37 |
| LD scores | 1000 Genomes EUR | - | - |

## Requirements
- R >= 4.0 (data.table, ggplot2, qqman)
- Python 3.9+ (numpy, scipy, pandas, bitarray)
- LDSC (CBIIT/ldsc fork)
- Conda environment ldsc39

## Reproducing
bash scripts/01_data_prep.sh
Rscript scripts/02_ad_prepare.R
Rscript scripts/03_adhd_prepare.R
bash scripts/04_ldsc.sh

## Main Results
| Analysis | Result |
|----------|--------|
| AD SNP-h2 | 0.067 (0.015) |
| ADHD SNP-h2 | 0.093 (0.004) |
| AD-ADHD rg | 0.11 (0.24), p = 0.63 |

## Critical Notes
- Turkish locale: All awk commands use LC_ALL=C to handle decimal separators.
- Multi-allelic SNPs: 1,662 incompatible rsIDs removed before LDSC --rg.
- AD h2 in rg context: 0.0072 (vs 0.0672 standalone) - interpret rg with caution.

## Contact
- Müberra Karakaya - [muberrakarakaya0@gmail.com]
- GitHub Issues for bug reports


