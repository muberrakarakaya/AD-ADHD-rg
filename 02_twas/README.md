# 02 — TWAS (Transcriptome-Wide Association Study)

## Overview

Beyin dokusu referans ağırlıkları kullanılarak FUSION (Gusev et al. 2016) ile iki fenotip (AD, ADHD) için transcriptome-wide association analizi.

İki paralel alt analiz:

| Alt analiz | Ağırlık türü | Test edilen birim |
|---|---|---|
| expression/ | Gen ifade düzeyi | ~5,400 gen |
| splicing/ | Alternatif splicing | ~7,700 cluster |

## Key Results

| Analiz | AD significant (FDR<0.05) | ADHD significant (FDR<0.05) | Overlap |
|---|---|---|---|
| Expression | 29 | 85 | 1 (MPHOSPH9) |
| Splicing | 32 cluster (18 gen) | 121 cluster (73 gen) | 1 gen (ARL6IP4) |

**Ana bulgu:** Hem expression hem splicing düzeyinde AD ve ADHD arasında anlamlı genetik paylaşım bulunamadı. Bu bulgu LDSC (rg=0.11, p=0.63) ile tutarlıdır.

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
- R >= 4.0 with data.table, ggplot2, ggrepel, ggVennDiagram, UpSetR
- PLINK 1.9 (for LD reference)
- 1000 Genomes EUR LD reference

## Reproducibility

Her alt analiz kendi pipeline'ına sahiptir.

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
# Aynı pipeline, splicing weights ile
```

## Critical Notes

- Turkish locale: Tüm awk komutları LC_ALL=C kullanır
- FDR calculation: n = sum(!is.na(TWAS.P)) (NA hariç)
- MHC region: Kompleks LD nedeniyle ayrı analiz edildi (her iki fenotipte 0 anlamlı)
