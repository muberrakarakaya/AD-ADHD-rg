# TWAS Splicing

## Overview

Alternatif splicing TWAS analizi, CMC.BRAIN.RNASEQ_SPLICING referans ağırlıkları kullanılarak FUSION ile yapıldı. Her gen için birden fazla splice cluster'ı test edildi.

## Pipeline

1. GWAS -> FUSION formatı (HM3 filtreli; expression ile aynı)
2. FUSION çalıştırma (22 kromozom x 7,782 cluster)
3. Sonuçları birleştir + FDR
4. Figürler: volcano, Manhattan, Venn, scatter

## Key Results

### AD Splicing

| Kriter | Sayı |
|---|---|
| Test edilen cluster | 7,685 |
| FDR < 0.05 | 32 cluster (18 benzersiz gen) |
| Bonferroni < 0.05 | 15 |

Top cluster'lar:
- CLU (chr8): p = 3.8e-20 - clusterin, bilinen AD risk geni
- MTCH2 (chr11): 3 cluster - mitokondriyal
- MAPT (chr17): tau
- TREM2 (chr6): immün reseptör

### ADHD Splicing

| Kriter | Sayı |
|---|---|
| Test edilen cluster | 7,549 |
| FDR < 0.05 | 121 cluster (73 benzersiz gen) |
| Bonferroni < 0.05 | 12 |

Top cluster'lar: CYHR1, LSM6 (3 cluster), RPLP2, XRN2, ICA1L

### AD vs ADHD Comparison

| Metrik | Değer |
|---|---|
| Ortak gen (FDR<0.05) | 1 (ARL6IP4) |
| Pearson r (Z-scores) | 0.00 (p = 0.97) |

Yorum: Anlamlı genetik paylaşım yok - expression TWAS ve LDSC ile tutarlı.

## Cross-Analysis Consistency

LSM6 ve RPLP2 hem expression hem splicing'de anlamlı - bu, pipeline'ın tutarlılığını gösterir.

## Files

- scripts/ - 6 modüler script
- results/ - Combined results
- figures/main/ - 12 publication-ready figür (PNG + PDF)
