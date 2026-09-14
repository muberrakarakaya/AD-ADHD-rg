# TWAS Expression

## Overview

Beyin dokusu expression TWAS analizi, CMC.BRAIN.RNASEQ referans ağırlıkları kullanılarak FUSION ile yapıldı.

## Pipeline

1. GWAS özet istatistikleri -> FUSION formatı (HM3 filtreli)
2. FUSION çalıştırma (22 kromozom, AD + ADHD)
3. Sonuçları birleştir + FDR düzeltmesi
4. Figürler: volcano, Manhattan, Venn, scatter, bar, UpSet

## Key Results

### AD Expression

| Kriter | Sayı |
|---|---|
| Test edilen gen | 5,382 |
| FDR < 0.05 | 29 |
| Bonferroni < 0.05 | 11 |

Top genler: PVRL2 (3.6e-51), CR1 (2.1e-23), CLPTM1, PVR, MAPT, SNCA

Doğrulama: Bulunan genler bilinen AD risk lokuslarıyla uyumlu (APOE bölgesi, immün, tau).

### ADHD Expression

| Kriter | Sayı |
|---|---|
| Test edilen gen | 5,382 |
| FDR < 0.05 | 85 |
| Bonferroni < 0.05 | 19 |

Top genler: MED8 (3.8e-9), RIT2, LSM6, KIFC2, ELOVL1

### AD vs ADHD Comparison

| Metrik | Değer |
|---|---|
| Ortak gen (FDR<0.05) | 1 (MPHOSPH9) |
| Pearson r (Z-scores) | -0.005 (p = 0.71) |

Yorum: Anlamlı genetik paylaşım yok - LDSC ile tutarlı.

## Files

- scripts/ - 6 modüler R/bash script
- results/ - Combined results + per-chromosome .dat (gitignored)
- figures/main/ - 15 publication-ready figür (PNG + PDF)
