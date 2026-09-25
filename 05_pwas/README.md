# 05 — PWAS (Protein-Wide Association Study)

## Genel Bakış

Alzheimer (AD) ve ADHD arasında **protein düzeyinde** paylaşılan sinyalleri
araştırmak için PWAS analizi. `02_twas/expression` modülünün (mRNA/eQTL)
tamamlayıcısıdır; post-transkripsiyonel düzenlemeleri yakalayabilir.

## Amaç

- AD ve ADHD GWAS özet istatistiklerini **beyin pQTL** ağırlıklarıyla entegre etmek
- Protein düzeyinde anlamlı genleri belirlemek (Bonferroni + FDR)
- İki hastalık arasındaki **ortak protein sinyallerini** tespit etmek
- TWAS (eQTL) sonuçlarıyla karşılaştırmak

## Yöntem

| Bileşen | Detay |
|---|---|
| Araç | FUSION (`FUSION.assoc_test.R`) |
| pQTL referansı | Wingo et al. (2022) — ROSMAP + Banner beyin proteom |
| LD referansı | 1000 Genomes EUR (LDSC/LDREF) |
| AD GWAS | `alz_fusion_hm3.txt` (HM3 filtreli, FUSION formatı) |
| ADHD GWAS | `adhd_fusion_hm3.txt` (HM3 filtreli, FUSION formatı) |

## Pipeline

1. **pQTL ağırlıkları indir** → `data/pQTL_weights/`
2. **Ortam kontrolü** → `scripts/01_pwas_setup.sh`
3. **FUSION PWAS** → `scripts/02_run_pwas.sh` (22 kromozom × 2 hastalık)
4. **Sonuç analizi** → `scripts/03_pwas_postprocessing.R`

## Scriptler

| Script | Görev |
|---|---|
| `scripts/01_pwas_setup.sh` | Ortam ve dosya kontrolü |
| `scripts/02_run_pwas.sh` | FUSION ile AD + ADHD PWAS (22 chr) |
| `scripts/03_pwas_postprocessing.R` | Bonferroni/FDR filtreleme, ortak protein, figürler |
| `scripts/test_pipeline.sh` | eQTL ile pipeline testi (eQTL kullanır, PWAS değil) |

## Bağımlılıklar (repo dışı)

- FUSION: `~/Desktop/01_Projeler/TWAS_Analizi/TWAS_ONLY/fusion_twas/`
- LDREF: `~/Desktop/01_Projeler/TWAS_Analizi/TWAS_ONLY/LDREF/`
- AD GWAS: `~/Desktop/01_Projeler/GWAS_Alzheimer/files/alz_fusion_hm3.txt`
- ADHD GWAS: `~/Desktop/01_Projeler/GWAS_Alzheimer/files/adhd_fusion_hm3.txt`

## Klasör Yapısı

05_pwas/
├── README.md
├── scripts/
│ ├── 01_pwas_setup.sh
│ ├── 02_run_pwas.sh
│ ├── 03_pwas_postprocessing.R
│ └── test_pipeline.sh
├── data/
│ └── pQTL_weights/ (gitignored — büyük dosyalar)
├── results/
│ ├── tables/ (CSV — push edilir)
│ ├── figures/ (PNG — push edilir)
│ └── old_twas_reference/ (karşılaştırma için eski TWAS çıktıları)
└── logs/ (gitignored)

## Durum

- [x] Pipeline iskeleti kuruldu
- [x] eQTL ile test başarılı (chr1, 562 satır çıktı)
- [ ] pQTL ağırlıkları indirildi
- [ ] AD + ADHD PWAS çalıştırıldı (22 chr)
- [ ] Postprocessing tamamlandı
- [ ] Sonuçlar yorumlandı

## Sonuçlar

> Analiz tamamlandığında doldurulacak.

## Referanslar

- Wingo et al. (2022) — *Nature Genetics* — Beyin pQTL veri seti (Synapse: `syn51150434`)
- Gusev et al. (2016) — *Nature Genetics* — FUSION yazılımı
