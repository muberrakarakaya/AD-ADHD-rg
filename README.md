# AD-ADHD-rg

## Overview

Comprehensive genetic analysis pipeline investigating the relationship between
**Alzheimer's disease (AD)** and **Attention-Deficit/Hyperactivity Disorder
(ADHD)** across six independent evidence layers:

- **Genetic correlation** (LD Score Regression) →  Completed
- **Transcriptome-Wide Association Study** (expression + splicing) →  Completed
- **Mendelian Randomization** (bidirectional) →  Planned
- **Polygenic Risk Scores** →  Planned
- **Proteome-Wide Association Study** (brain pQTL) →  Completed
- **Summary-based Mendelian Randomization** (brain eQTL) →  Completed

## Key Finding

**No significant genetic sharing between AD and ADHD.** Five independent
methods converge on this conclusion, with the sixth (SMR) adding the
strongest evidence at the Bonferroni level:

| Method | Result |
|---|---|
| LDSC genetic correlation | rg = 0.11 (SE = 0.24), p = 0.63 |
| MR (IVW) | OR → 1.0 |
| TWAS expression overlap | 1 gene shared (MPHOSPH9) |
| TWAS splicing overlap | 1 gene shared (ARL6IP4) |
| PWAS protein overlap | **0 shared proteins** |
| SMR + HEIDI (Bonferroni) | **0 shared genes** |

**Cross-layer validation (within-disease):**

| Gene | Disease | Expression TWAS | PWAS | SMR |
|---|---|---|---|---|
| **CR1** | AD | → | → | → (3.9e-13) |
| **LSM6** | ADHD | → | → | → (2.4e-07) |
| MTCH2 | AD | → | → | → (2.7e-07) |
| RIT2 | ADHD | → | → | → |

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
├── 00_common/                   Shared references (LDREF, eur_w_ld_chr, dbsnp)
├── 01_ldsc/                     LD Score Regression [Completed]
├── 02_twas/                     TWAS [Completed]
│   ├── expression/              Expression TWAS (FUSION, CMC brain eQTL)
│   └── splicing/                Splicing TWAS (FUSION, CMC brain splicing)
├── 03_mr/                       Mendelian Randomization [Planned]
├── 04_prs/                      Polygenic Risk Scores [Planned]
├── 05_pwas/                     PWAS [Completed, Wingo 2022 brain pQTL]
└── 06_smr/                      SMR + HEIDI [Completed, PsychENCODE eQTL]
```

## Main Results

### 00 → Common References

Shared reference files (LDREF, eur_w_ld_chr, ldsc, dbsnp_slim.rds, w_hm3.snplist)
organized as symlinks. See `00_common/README.md`.

### 01 → LDSC

| Analysis | AD | ADHD |
|---|---|---|
| SNP-h (SE) | 0.067 (0.015) | 0.093 (0.004) |
| Intercept | 1.024 | 1.038 |
| **Genetic correlation** | **rg = 0.11 (0.24), p = 0.63** | |

### 02 → TWAS Expression

| Analysis | Significant genes (FDR < 0.05) |
|---|---|
| AD | 29 (top: PVRL2, CR1, CLPTM1, MAPT, SNCA) |
| ADHD | 85 (top: MED8, RIT2, LSM6, KIFC2) |
| **Overlap** | **1 (MPHOSPH9)** |

### 02 → TWAS Splicing

| Trait | Significant clusters | Unique genes |
|---|---:|---:|
| AD | 32 (top: CLU, MTCH2, MAPT, TREM2) | 18 |
| ADHD | 121 | 73 |
| **Overlap** | 2 clusters | **1 gene (ARL6IP4)** |

### 05 → PWAS (Wingo 2022 brain pQTL)

| Cohort | Tested | Bonferroni | FDR |
|---|---:|---:|---:|
| AD female | 2,441 | 9 | 20 |
| ADHD female | 2,398 | 15 | 44 |
| AD male | 1,777 | 7 | 20 |
| ADHD male | 1,744 | 7 | 19 |

**AD → ADHD:** 0 shared proteins (FDR < 0.05)

**Cross-layer validation (TWAS → PWAS):**
- AD: 5 genes (CLPTM1, PVR, MAPT, ACE, ACADVL)
- ADHD: 11 genes (RIT2, LSM6, CISD2, NAT6, ICA1L, PDDC1, BLOC1S2, PEAK1, GMPPB, EPS8L2, GNAZ)

### 06 → SMR + HEIDI (PsychENCODE brain eQTL)

**Bonferroni-significant genes (p_SMR < 0.05/N):**

| Cohort | Probes tested | Bonferroni hits |
|---|---:|---:|
| AD | 5,500 | **5** |
| ADHD | 5,411 | **6** |
| **Shared** | → | **0** |

**AD top genes:**

| Gene | p_SMR | FDR | Role |
|---|---:|---:|---|
| CR1 | 3.9e-13 | 1.1e-10 | Complement receptor (known AD) |
| MTCH2 | 2.7e-07 | 3.8e-05 | Mitochondrial carrier (known AD) |
| KNOP1 | 2.4e-05 | 2.3e-03 | Novel candidate |
| HAVCR1 | 4.2e-05 | 3.0e-03 | Immune receptor |
| USP6NL | 8.7e-05 | 4.9e-03 | Rab GTPase activator |

**ADHD top genes:**

| Gene | p_SMR | FDR | Role |
|---|---:|---:|---|
| LSM6 | 2.4e-07 | 7.9e-05 | RNA splicing (matches TWAS/PWAS) |
| ZNF593 | 1.4e-05 | 2.3e-03 | Zinc finger |
| AMT | 3.3e-05 | 3.7e-03 | Glycine metabolism |
| RP11-307C19.1 | 6.9e-05 | 5.4e-03 | lncRNA |
| VIM | 8.1e-05 | 5.4e-03 | Cytoskeleton |
| RNF123 | 1.2e-04 | 6.6e-03 | E3 ubiquitin ligase |

**Critical note:** At the FDR/nominal level, 37 genes appear to be
"shared" → but this set is dominated by long non-coding RNAs (9) and
pseudogenes (14), and 27/74 observations have fewer than 5 SNPs in HEIDI
(weak evidence). At the Bonferroni level, **zero genes are shared**.

## Data Sources

| Dataset | Source | N | Build |
|---|---|---|---|
| AD GWAS | PGC-ALZ2 (Wightman et al., 2021) | 74,004 | GRCh37 |
| ADHD GWAS | Demontis et al., 2023 | 225,534 | GRCh37 |
| dbSNP | NCBI common_all b151 | → | GRCh37 |
| LD scores | 1000 Genomes EUR | → | → |
| FUSION weights | CMC.BRAIN.RNASEQ | ~5,400 genes | → |
| Splicing weights | CMC.BRAIN.RNASEQ_SPLICING | 7,782 clusters | → |
| pQTL weights | Wingo et al., 2022 (ROSMAP+Banner) | 2,462 F + 1,799 M | → |
| SMR eQTL | PsychENCODE (prefrontal cortex) | 32,944 genes | hg19 |

## Requirements

- **R** >= 4.0 (`data.table`, `ggplot2`, `qqman`, `ggrepel`, `ggVennDiagram`)
- **Python** 3.9+ (`numpy`, `scipy`, `pandas`, `bitarray`)
- **LDSC** (CBIIT/ldsc fork, Python 3 compatible)
- **FUSION** (gusevlab/fusion_twas)
- **SMR** v1.4.3 (compiled from source; mimalloc OFF required on macOS ARM64)
- **PLINK** 1.9 (LD reference)
- 8+ GB RAM (16 GB recommended for large BESD files)

## Quick Start

```bash
# 00 - Common references (symlinks)
bash 00_common/scripts/setup_references.sh

# 01 - LDSC
cd 01_ldsc/scripts/
bash 01_data_prep.sh
Rscript 02_ad_prepare.R
Rscript 03_adhd_prepare.R
bash 04_ldsc.sh

# 02 - TWAS (expression + splicing)
cd 02_twas/expression/scripts/
Rscript 01_prepare_gwas.R
bash 02_run_fusion_ad.sh
bash 03_run_fusion_adhd.sh
Rscript 04_combine_results.R

# 05 - PWAS
cd 05_pwas/scripts/
bash 01_pwas_setup.sh
bash 02_run_pwas.sh
Rscript 03_pwas_postprocessing.R

# 06 - SMR
cd 06_smr/scripts/
bash 01_run_smr_ad.sh
bash 02_run_smr_adhd.sh
Rscript 03_postprocess_smr.R
Rscript 04_overlap_analysis.R
```

## Critical Notes

- **Turkish locale:** All `awk` commands use `LC_ALL=C` to handle decimal separators correctly.
- **FDR calculation:** Uses `n = sum(!is.na(TWAS.P))` to exclude NA values.
- **Multi-allelic SNPs:** 1,662 incompatible rsIDs removed before LDSC `--rg`.
- **AD h² in rg context:** 0.0072 (vs 0.0672 standalone) — interpret rg with caution.
- **MHC region:** Analyzed separately due to complex LD structure (0 significant in both traits).
- **Data availability:** Raw GWAS files, reference panels, and third-party software are not tracked in this repository due to size and license restrictions. See `## References` for download sources.
- **SMR on macOS ARM64: -DBUILD_WITH_MIMALLOC=OFF is required; otherwise SIGABRT due to malloc zone/interpose conflicts with OpenMP.
- **PsychENCODE eQTL: Used instead of Brain-eMeta (2.2 GB) due to 8 GB RAM constraint; prefrontal cortex matches CMC.BRAIN.RNASEQ tissue.
- **Data availability: Raw GWAS files, reference panels, and third-party software are not tracked in this repository due to size and license restrictions. See ## References for download sources.

## License

MIT License — see [LICENSE](LICENSE) file for details.

## References

### GWAS Datasets

- **Wightman, D. P., Jansen, I. E., Savage, J. E., Shadrin, A. A., Bahrami, S., Holland, D., Rongve, A., Børte, S., Winsvold, B. S., Drange, O. K., Martinsen, A. E., Skogholt, A. H., Willer, C., Bråten, L., Bosnes, I., Nielsen, J. B., Fritsche, L. G., Thomas, L. F., Pedersen, L. M., ... Posthuma, D.** (2021). A genome-wide association study with 1,126,563 individuals identifies new risk loci for Alzheimer's disease. *Nature Genetics*, 53(9), 1276—1282. https://doi.org/10.1038/s41588-021-00921-z
 → *(PGC-ALZ2 — AD GWAS)*

- **Demontis, D., Walters, G. B., Athanasiadis, G., Grassmann, V., Grove, J., Voloudakis, G., ... Børglum, A. D.** (2023). Genome-wide analyses of ADHD identify 27 risk loci, refine the genetic architecture and implicate several cognitive domains. *Nature Genetics*, 55(2), 198—208. https://doi.org/10.1038/s41588-022-01285-8
 → *(ADHD GWAS)*

### Software & Methods

- **Bulik-Sullivan, B. K., Loh, P.-R., Finucane, H. K., Ripke, S., Yang, J., Patterson, N., Daly, M. J., Price, A. L., & Neale, B. M.** (2015). LD Score regression distinguishes confounding from polygenicity in genome-wide association studies. *Nature Genetics*, 47(3), 291—295. https://doi.org/10.1038/ng.3211
 → *(LDSC — used in `01_ldsc`)*

- **Gusev, A., Ko, A., Shi, H., Bhatia, G., Chung, W., Penninx, B. W. J. H., Jansen, R., de Geus, E. J. C., Boomsma, D. I., Wright, F. A., Sullivan, P. F., Nikkola, E., Alvarez, M., Civelek, M., Lusis, A. J., Lehtimäki, T., Raitoharju, E., Kähönen, M., ... Pasaniuc, B.** (2016). Integrative approaches for large-scale transcriptome-wide association studies. *Nature Genetics*, 48(3), 245—252. https://doi.org/10.1038/ng.3506
 → *(FUSION — used in `02_twas`; CMC.BRAIN.RNASEQ and CMC.BRAIN.RNASEQ_SPLICING reference weights)*

- **Zhu, Z., Zhang, F., Hu, H., et al. (2016). Integration of summary data from GWAS and eQTL studies predicts complex trait gene targets. Nature Genetics, 48(5), 481487. https://doi.org/10.1038/ng.3538
(SMR + HEIDI → used in 06_smr)

- **Chang, C. C., Chow, C. C., Tellier, L. C., Vattikuti, S., Purcell, S. M., & Lee, J. J.** (2015). Second-generation PLINK: rising to the challenge of larger and richer datasets. *GigaScience*, 4(1), 7. https://doi.org/10.1186/s13742-015-0047-8
 → *(PLINK 1.9 — LD reference handling)*

### Reference Panels & Databases

- **1000 Genomes Project Consortium, Auton, A., Brooks, L. D., Durbin, R. M., Garrison, E. P., Kang, H. M., Korbel, J. O., Marchini, J. L., McCarthy, S., McVean, G. A., & Abecasis, G. R.** (2015). A global reference for human genetic variation. *Nature*, 526(7571), 68—74. https://doi.org/10.1038/nature15393
 → *(EUR reference panel — LDSC & FUSION)*

- **Pain, O.** (2023). *European LD scores from 1000 Genomes* [Data set]. Zenodo. https://doi.org/10.5281/zenodo.8182036
 → *(LD scores — used in `01_ldsc`)*

- **Sherry, S. T., Ward, M. H., Kholodov, M., Baker, J., Phan, L., Smigielski, E. M., & Sirotkin, K.** (2001). dbSNP: the NCBI database of genetic variation. *Nucleic Acids Research*, 29(1), 308—311. https://doi.org/10.1093/nar/29.1.308
 → *(dbSNP Build 151 — rsID mapping)*

### eQTL & pQTL Reference Data

- **Fromer, M., Roussos, P., Sieberts, S. K., et al. (2016). Gene expression elucidates functional impact of polygenic risk for schizophrenia. Nature Neuroscience, 19(11), 14421453. https://doi.org/10.1038/nn.4399
(CMC.BRAIN.RNASEQ → used in 02_twas)
- **Wang, D., Liu, S., Warrell, J., et al. (2018). Comprehensive functional genomic resource and integrative model for the human brain. Science, 362(6420), eaat8464. https://doi.org/10.1126/science.aat8464
(PsychENCODE prefrontal cortex eQTL → used in 06_smr)
- **Wingo, A. P., Liu, Y., Gerasimov, E. S., et al. (2021). Integrating human brain proteomes with genome-wide association data implicates new proteins in Alzheimer's disease pathogenesis. Nature Genetics, 53(2), 143146. https://doi.org/10.1038/s41588-020-00773-z
(Brain pQTL → used in 05_pwas)
- **Wingo, A. P., Liu, Y., Gerasimov, E. S., et al. (2023). Sex differences in brain protein expression and disease. Nature Medicine, 29(9), 22242232. https://doi.org/10.1038/s41591-023-02509-y
(Sex-stratified pQTL weights → used in 05_pwas)

## Contact

- **Müberra Karakaya** — muberrakarakaya0@gmail.com
- **GitHub Issues** — for bug reports and feature requests

---

*Last updated: 2026-10-03*
