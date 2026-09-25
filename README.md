# AD-ADHD-rg

## Overview

Comprehensive genetic analysis pipeline investigating the relationship between **Alzheimer's disease (AD)** and **Attention-Deficit/Hyperactivity Disorder (ADHD)** through:

- **Genetic correlation** (LD Score Regression) — ✅ Completed
- **Transcriptome-Wide Association Study** (expression + splicing) — ✅ Completed
- *Mendelian Randomization (planned)*
- *Polygenic Risk Scores (planned)*
- *Proteome-Wide Association Study (planned)*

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
├── 04_prs/                      Polygenic Risk Scores (📝 Planned)
└── 05_pwas/                     Proteome-Wide Association Study (📝 Planned)
```

## Main Results

### 01 — LDSC

| Analysis | AD | ADHD |
|---|---|---|
| SNP-h² (SE) | 0.067 (0.015) | 0.093 (0.004) |
| Intercept | 1.024 | 1.038 |
| **Genetic correlation** | **rg = 0.11 (0.24), p = 0.63** | |

### 02 — TWAS Expression

| Analysis | Significant genes (FDR < 0.05) |
|---|---|
| AD | 29 (top: PVRL2, CR1, CLPTM1, MAPT, SNCA) |
| ADHD | 85 (top: MED8, RIT2, LSM6, KIFC2) |
| Overlap | 1 (MPHOSPH9) |

### 02 — TWAS Splicing

| Trait | Significant splicing clusters | Unique genes |
|---|---:|---:|
| AD | 32 (top: CLU, MTCH2, MAPT, TREM2) | 18 |
| ADHD | 121 | 73 |
| Overlap | 2 clusters | 1 gene (ARL6IP4) |

## Data Sources

| Dataset | Source | N | Build |
|---------|--------|---|-------|
| AD GWAS | PGC-ALZ2 (Wightman et al., 2021) | 74,004 | GRCh37 |
| ADHD GWAS | Demontis et al., 2023 | 225,534 | GRCh37 |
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

# 02 - TWAS Splicing
cd 02_twas/splicing/scripts/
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
- **AD h² in rg context:** 0.0072 (vs 0.0672 standalone) — interpret rg with caution.
- **MHC region:** Analyzed separately due to complex LD structure (0 significant in both traits).
- **Data availability:** Raw GWAS files, reference panels, and third-party software are not tracked in this repository due to size and license restrictions. See `## References` for download sources.

## License

MIT License — see [LICENSE](LICENSE) file for details.

## References

### GWAS Datasets

- **Wightman, D. P., Jansen, I. E., Savage, J. E., Shadrin, A. A., Bahrami, S., Holland, D., Rongve, A., Børte, S., Winsvold, B. S., Drange, O. K., Martinsen, A. E., Skogholt, A. H., Willer, C., Bråten, L., Bosnes, I., Nielsen, J. B., Fritsche, L. G., Thomas, L. F., Pedersen, L. M., ... Posthuma, D.** (2021). A genome-wide association study with 1,126,563 individuals identifies new risk loci for Alzheimer's disease. *Nature Genetics*, 53(9), 1276–1282. https://doi.org/10.1038/s41588-021-00921-z
  *(PGC-ALZ2 — AD GWAS)*

- **Demontis, D., Walters, G. B., Athanasiadis, G., Grassmann, V., Grove, J., Voloudakis, G., ... Børglum, A. D.** (2023). Genome-wide analyses of ADHD identify 27 risk loci, refine the genetic architecture and implicate several cognitive domains. *Nature Genetics*, 55(2), 198–208. https://doi.org/10.1038/s41588-022-01285-8
  *(ADHD GWAS)*

### Software & Methods

- **Bulik-Sullivan, B. K., Loh, P.-R., Finucane, H. K., Ripke, S., Yang, J., Patterson, N., Daly, M. J., Price, A. L., & Neale, B. M.** (2015). LD Score regression distinguishes confounding from polygenicity in genome-wide association studies. *Nature Genetics*, 47(3), 291–295. https://doi.org/10.1038/ng.3211
  *(LDSC — used in `01_ldsc`)*

- **Gusev, A., Ko, A., Shi, H., Bhatia, G., Chung, W., Penninx, B. W. J. H., Jansen, R., de Geus, E. J. C., Boomsma, D. I., Wright, F. A., Sullivan, P. F., Nikkola, E., Alvarez, M., Civelek, M., Lusis, A. J., Lehtimäki, T., Raitoharju, E., Kähönen, M., ... Pasaniuc, B.** (2016). Integrative approaches for large-scale transcriptome-wide association studies. *Nature Genetics*, 48(3), 245–252. https://doi.org/10.1038/ng.3506
  *(FUSION — used in `02_twas`; CMC.BRAIN.RNASEQ and CMC.BRAIN.RNASEQ_SPLICING reference weights)*

- **Chang, C. C., Chow, C. C., Tellier, L. C., Vattikuti, S., Purcell, S. M., & Lee, J. J.** (2015). Second-generation PLINK: rising to the challenge of larger and richer datasets. *GigaScience*, 4(1), 7. https://doi.org/10.1186/s13742-015-0047-8
  *(PLINK 1.9 — LD reference handling)*

### Reference Panels & Databases

- **1000 Genomes Project Consortium, Auton, A., Brooks, L. D., Durbin, R. M., Garrison, E. P., Kang, H. M., Korbel, J. O., Marchini, J. L., McCarthy, S., McVean, G. A., & Abecasis, G. R.** (2015). A global reference for human genetic variation. *Nature*, 526(7571), 68–74. https://doi.org/10.1038/nature15393
  *(EUR reference panel — LDSC & FUSION)*

- **Pain, O.** (2023). *European LD scores from 1000 Genomes* [Data set]. Zenodo. https://doi.org/10.5281/zenodo.8182036
  *(LD scores — used in `01_ldsc`)*

- **Sherry, S. T., Ward, M. H., Kholodov, M., Baker, J., Phan, L., Smigielski, E. M., & Sirotkin, K.** (2001). dbSNP: the NCBI database of genetic variation. *Nucleic Acids Research*, 29(1), 308–311. https://doi.org/10.1093/nar/29.1.308
  *(dbSNP Build 151 — rsID mapping)*

### Planned / Future References

- **Privé, F., Arbel, J., & Vilhjálmsson, B. J.** (2020). LDpred2: better, faster, stronger. *Bioinformatics*, 36(22-23), 5424–5431. https://doi.org/10.1093/bioinformatics/btaa1029
  *(LDpred2 — planned for `04_prs`)*

## Contact

- **Müberra Karakaya** — muberrakarakaya0@gmail.com
- **GitHub Issues** — for bug reports and feature requests

---

*Last updated: 2026-09-26*
