# 01 — LD Score Regression (Genetic Correlation)

## Amaç
Analysis of the genetic correlation between Alzheimer's disease (AD) and ADHD using LDSC.

## İçerik
- analysis_ldsc.Rmd — Ana pipeline
- scripts/ — Çalıştırılabilir scriptler
- results/ — LDSC çıktı logları
- figures/ — Manhattan, QQ, forest plotlar

## Ana Sonuç
- AD h²: 0.067 (0.015)
- ADHD h²: 0.093 (0.004)
- AD-ADHD rg: 0.11 (0.24), p = 0.63 (anlamlı değil)

## Bağımlılıklar
- LDSC (CBIIT/ldsc fork)
- Python 3.9+
- 1000 Genomes EUR (eur_w_ld_chr)
- Conda ortam: ldsc39

## Çalıştırma
bash scripts/01_data_prep.sh
Rscript scripts/02_ad_prepare.R
Rscript scripts/03_adhd_prepare.R
bash scripts/04_ldsc.sh
