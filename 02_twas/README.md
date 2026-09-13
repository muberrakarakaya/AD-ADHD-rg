# 02 — TWAS (Transcriptome-Wide Association Study)

## Durum
Planlanıyor

## Yapı
Bu analiz iki alt bölümden oluşur:

### expression/
Beyin dokusu expression TWAS
- FUSION ile gen ifade ağırlıkları
- CMC.BRAIN.RNASEQ veya GTEx referansları
- AD ve ADHD için ayrı analiz
- Anlamlı genler: FDR < 0.05

### splicing/
Alternatif splicing TWAS
- FUSION ile splicing ağırlıkları
- CMC.BRAIN.RNASEQ splicing referansları
- AD ve ADHD için ayrı analiz
- Anlamlı genler: FDR < 0.05

## Ortak Bağımlılıklar
- FUSION (Gusev et al. 2016)
- PLINK 1.9
- Referans panel: 1000 Genomes EUR
- HapMap3 SNP listesi
