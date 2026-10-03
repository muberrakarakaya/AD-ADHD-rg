# AD-ADHD-rg

## Overview

Comprehensive multi-omics genetic analysis investigating the relationship
between **Alzheimer's disease (AD)** and **Attention-Deficit/Hyperactivity
Disorder (ADHD)** across six independent evidence layers:

- **Genetic correlation** (LD Score Regression) → Completed
- **Transcriptome-Wide Association Study** (expression + splicing) → Completed
- **Mendelian Randomization** (bidirectional) → Completed
- **Polygenic Risk Scores** → Planned
- **Proteome-Wide Association Study** (brain pQTL) → Completed
- **Summary-based Mendelian Randomization** (brain eQTL) → Completed

## Key Finding

**No significant genetic sharing between AD and ADHD.** Six independent
methods converge on this conclusion:

| Method | Result |
|---|---|
| LDSC genetic correlation | rg = 0.11 (SE = 0.24), p = 0.63 |
| MR (IVW, bidirectional) | OR ~ 1.0 (all p > 0.05) |
| TWAS expression overlap | 1 gene shared (MPHOSPH9) |
| TWAS splicing overlap | 1 gene shared (ARL6IP4) |
| PWAS protein overlap | **0 shared proteins** |
| SMR + HEIDI (Bonferroni) | **0 shared genes** |

**Cross-layer validation (within-disease):**

| Gene | Disease | Expression TWAS | PWAS | SMR |
|---|---|---|---|---|
| **CR1** | AD | Yes | Yes | Yes (3.9e-13) |
| **LSM6** | ADHD | Yes | Yes | Yes (2.4e-07) |
| MTCH2 | AD | Yes | — | Yes (2.7e-07) |
| RIT2 | ADHD | Yes | Yes | — |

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
├── LICENSE                       MIT License
├── 00_common/                    Shared references (LDREF, eur_w_ld_chr, dbsnp)
├── 01_ldsc/                      LD Score Regression [Completed]
├── 02_twas/                      TWAS [Completed]
│   ├── expression/             Expression TWAS (FUSION, CMC brain eQTL)
│   └── splicing/               Splicing TWAS (FUSION, CMC brain splicing)
├── 03_mr/                        Mendelian Randomization [Completed]
├── 04_prs/                       Polygenic Risk Scores [Planned]
├── 05_pwas/                      PWAS [Completed, Wingo 2022 brain pQTL]
└── 06_smr/                       SMR + HEIDI [Completed, PsychENCODE eQTL]
```

## Main Results

### 01 → LDSC

| Analysis | AD | ADHD |
|---|---|---|
| SNP-h² (SE) | 0.067 (0.015) | 0.093 (0.004) |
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

### 03 → Mendelian Randomization

**Bidirectional two-sample MR** (TwoSampleMR + MR-PRESSO):

| Direction | Method | ~ | SE | p | OR |
|---|---|---:|---:|---:|---:|
| AD → ADHD | IVW | -0.010 | 0.013 | 0.42 | 0.99 |
| ADHD → AD | IVW | 0.066 | 0.036 | 0.069 | 1.07 |
| ADHD → AD | MR-Egger | -0.020 | 0.197 | 0.92 | 0.98 |

**Sensitivity (all pass):**

| Test | AD → ADHD | ADHD → AD |
|---|---|---|
| MR-Egger intercept | p = 0.32 | p = 0.66 |
| Cochran's Q | p = 0.75 | p = 0.54 |
| MR-PRESSO Global | p = 0.59 | p = 0.55 |
| F-statistic (mean) | 305 | 39 |

**Conclusion:** No causal relationship (all IVW p > 0.05).

### 05 → PWAS (Wingo 2022 brain pQTL)

| Cohort | Tested | Bonferroni | FDR |
|---|---:|---:|---:|
| AD female | 2,441 | 9 | 20 |
| ADHD female | 2,398 | 15 | 44 |
| AD male | 1,777 | 7 | 20 |
| ADHD male | 1,744 | 7 | 19 |

**AD ∩ ADHD:** 0 shared proteins (FDR < 0.05)

**Cross-layer validation (TWAS ∩ PWAS):**

- **AD:** 5 genes (CLPTM1, PVR, MAPT, ACE, ACADVL)
- **ADHD:** 11 genes (RIT2, LSM6, CISD2, NAT6, ICA1L, PDDC1, BLOC1S2, PEAK1, GMPPB, EPS8L2, GNAZ)

### 06 → SMR + HEIDI (PsychENCODE brain eQTL)

**Bonferroni-significant genes (p_SMR < 0.05/N):**

| Cohort | Probes tested | Bonferroni hits |
|---|---:|---:|
| AD | 5,500 | **5** |
| ADHD | 5,411 | **6** |
| **Shared** | — | **0** |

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
"shared" — but this set is dominated by long non-coding RNAs (9) and
pseudogenes (14), and 27/74 observations have fewer than 5 SNPs in HEIDI
(weak evidence). At the Bonferroni level, **zero genes are shared**.

## Data Sources

| Dataset | Source | N | Build |
|---|---|---|---|
| AD GWAS | PGC-ALZ2 (Wightman et al., 2021) | 74,004 | GRCh37 |
| ADHD GWAS | Demontis et al., 2023 | 225,534 | GRCh37 |
| dbSNP | NCBI common_all b151 | — | GRCh37 |
| LD scores | 1000 Genomes EUR | — | — |
| FUSION weights | CMC.BRAIN.RNASEQ | ~5,400 genes | — |
| Splicing weights | CMC.BRAIN.RNASEQ_SPLICING | 7,782 clusters | — |
| pQTL weights | Wingo et al., 2022 (ROSMAP+Banner) | 2,462 F + 1,799 M | — |
| SMR eQTL | PsychENCODE (prefrontal cortex) | 32,944 genes | hg19 |

## Requirements

- **R** ≥ 4.0 (`data.table`, `ggplot2`, `qqman`, `ggrepel`, `ggVennDiagram`, `TwoSampleMR`, `MRPRESSO`)
- **Python** 3.9+ (`numpy`, `scipy`, `pandas`, `bitarray`)
- **LDSC** (CBIIT/ldsc fork, Python 3 compatible)
- **FUSION** (gusevlab/fusion_twas)
- **SMR** v1.4.3 (compiled from source; mimalloc OFF required on macOS ARM64)
- **PLINK** 1.9 (LD clumping for MR)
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

# 03 - MR
cd 03_mr/scripts/
Rscript 01_prepare_data.R
Rscript 02_clump_local.R
Rscript 03_run_mr.R
Rscript 04_sensitivity.R
Rscript 05_figures.R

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
- **MR sample overlap:** AD (n=1.1M) and ADHD (n=225K) GWAS may share UK Biobank participants; interpret MR with caution.
- **SMR on macOS ARM64:** `-DBUILD_WITH_MIMALLOC=OFF` is required; otherwise SIGABRT due to malloc zone/interpose conflicts with OpenMP.
- **PsychENCODE eQTL:** Used instead of Brain-eMeta (2.2 GB) due to 8 GB RAM constraint; prefrontal cortex matches CMC.BRAIN.RNASEQ tissue.
- **Data availability:** Raw GWAS files, reference panels, and third-party software are not tracked in this repository due to size and license restrictions.

## License

MIT License — see [LICENSE](LICENSE) file for details.

## References

### GWAS Datasets

- **Wightman, D. P., et al.** (2021). A genome-wide association study with 1,126,563 individuals identifies new risk loci for Alzheimer's disease. *Nature Genetics*, 53(9), 1276–1282. https://doi.org/10.1038/s41588-021-00921-z
  *(PGC-ALZ2 — AD GWAS)*

- **Demontis, D., et al.** (2023). Genome-wide analyses of ADHD identify 27 risk loci, refine the genetic architecture and implicate several cognitive domains. *Nature Genetics*, 55(2), 198–208. https://doi.org/10.1038/s41588-022-01285-8
  *(ADHD GWAS)*

### Software & Methods

- **Bulik-Sullivan, B. K., et al.** (2015). LD Score regression distinguishes confounding from polygenicity in genome-wide association studies. *Nature Genetics*, 47(3), 291–295. https://doi.org/10.1038/ng.3211
  *(LDSC — used in 01_ldsc)*

- **Gusev, A., et al.** (2016). Integrative approaches for large-scale transcriptome-wide association studies. *Nature Genetics*, 48(3), 245–252. https://doi.org/10.1038/ng.3506
  *(FUSION — used in 02_twas and 05_pwas)*

- **Hemani, G., et al.** (2018). The MR-Base platform supports systematic causal inference across the human phenome. *eLife*, 7, e34408. https://doi.org/10.7554/eLife.34408
  *(TwoSampleMR — used in 03_mr)*

- **Verbanck, M., et al.** (2018). Detection of widespread horizontal pleiotropy in causal relationships inferred from Mendelian randomization between complex traits and diseases. *Nature Genetics*, 50(5), 693–698. https://doi.org/10.1038/s41588-018-0099-7
  *(MR-PRESSO — used in 03_mr)*

- **Zhu, Z., et al.** (2016). Integration of summary data from GWAS and eQTL studies predicts complex trait gene targets. *Nature Genetics*, 48(5), 481–487. https://doi.org/10.1038/ng.3538
  *(SMR + HEIDI — used in 06_smr)*

- **Chang, C. C., et al.** (2015). Second-generation PLINK: rising to the challenge of larger and richer datasets. *GigaScience*, 4(1), 7. https://doi.org/10.1186/s13742-015-0047-8
  *(PLINK 1.9 — LD reference handling + MR clumping)*

### Reference Panels & Databases

- **1000 Genomes Project Consortium, et al.** (2015). A global reference for human genetic variation. *Nature*, 526(7571), 68–74. https://doi.org/10.1038/nature15393
  *(EUR reference panel — LDSC, FUSION, SMR)*

- **Pain, O.** (2023). *European LD scores from 1000 Genomes* [Data set]. Zenodo. https://doi.org/10.5281/zenodo.8182036
  *(LD scores — used in 01_ldsc)*

- **Sherry, S. T., et al.** (2001). dbSNP: the NCBI database of genetic variation. *Nucleic Acids Research*, 29(1), 308–311. https://doi.org/10.1093/nar/29.1.308
  *(dbSNP Build 151 — rsID mapping)*

### eQTL & pQTL Reference Data

- **Fromer, M., et al.** (2016). Gene expression elucidates functional impact of polygenic risk for schizophrenia. *Nature Neuroscience*, 19(11), 1442–1453. https://doi.org/10.1038/nn.4399
  *(CMC.BRAIN.RNASEQ — used in 02_twas)*

- **Wang, D., et al.** (2018). Comprehensive functional genomic resource and integrative model for the human brain. *Science*, 362(6420), eaat8464. https://doi.org/10.1126/science.aat8464
  *(PsychENCODE prefrontal cortex eQTL — used in 06_smr)*

- **Wingo, A. P., et al.** (2021). Integrating human brain proteomes with genome-wide association data implicates new proteins in Alzheimer's disease pathogenesis. *Nature Genetics*, 53(2), 143–146. https://doi.org/10.1038/s41588-020-00773-z
  *(Brain pQTL — used in 05_pwas)*

- **Wingo, A. P., et al.** (2023). Sex differences in brain protein expression and disease. *Nature Medicine*, 29(9), 2224–2232. https://doi.org/10.1038/s41591-023-02509-y
  *(Sex-stratified pQTL weights — used in 05_pwas)*

### Planned / Future References

- **Privé, F., Arbel, J., & Vilhjálmsson, B. J.** (2020). LDpred2: better, faster, stronger. *Bioinformatics*, 36(22-23), 5424–5431. https://doi.org/10.1093/bioinformatics/btaa1029
  *(LDpred2 — planned for 04_prs)*

## Contact

- **Müberra Karakaya** — muberrakarakaya0@gmail.com
- **GitHub Issues** — for bug reports and feature requests

---

*Last updated: 2026-10-03*
