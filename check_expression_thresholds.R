library(data.table)
setwd("~/Desktop/alz-adhd-rg")
res <- "02_twas/expression/results"

ad  <- rbindlist(lapply(list.files(res, "^ad_twas_chr[0-9]+\\.dat$",  full.names=TRUE), fread), fill=TRUE)
adhd<- rbindlist(lapply(list.files(res, "^adhd_twas_chr[0-9]+\\.dat$", full.names=TRUE), fread), fill=TRUE)

cat("Sütunlar (AD):", paste(names(ad), collapse=", "), "\n")
cat("Toplam satır: AD =", nrow(ad), "| ADHD =", nrow(adhd), "\n\n")

# FUSION'ın kendi FDR sütunu var mı?
cat("FDR sütunu var mı? (AD):", "FDR" %in% names(ad), "\n")
cat("FDR sütunu var mı? (ADHD):", "FDR" %in% names(adhd), "\n\n")

ad[,  gene := sub("[:;].*$", "", ID)]
adhd[, gene := sub("[:;].*$", "", ID)]

# 1) p.adjust FDR
ad[,  FDR_self := p.adjust(TWAS.P, "fdr")]
adhd[, FDR_self := p.adjust(TWAS.P, "fdr")]
a <- unique(ad[FDR_self<0.05, gene]); b <- unique(adhd[FDR_self<0.05, gene])
cat("=== p.adjust FDR < 0.05 ===\n")
cat("AD:", length(a), "| ADHD:", length(b), "| Ortak:", length(intersect(a,b)), "\n")
cat("İlk 5 ortak:", paste(head(intersect(a,b),5), collapse=", "), "\n\n")

# 2) Bonferroni
a <- unique(ad[TWAS.P < 0.05/nrow(ad), gene])
b <- unique(adhd[TWAS.P < 0.05/nrow(adhd), gene])
cat("=== Bonferroni ===\n")
cat("AD:", length(a), "| ADHD:", length(b), "| Ortak:", length(intersect(a,b)), "\n\n")

# 3) P < 0.05
a <- unique(ad[TWAS.P < 0.05, gene]); b <- unique(adhd[TWAS.P < 0.05, gene])
cat("=== P < 0.05 ===\n")
cat("AD:", length(a), "| ADHD:", length(b), "| Ortak:", length(intersect(a,b)), "\n\n")

# 4) FUSION'ın kendi FDR'ı (varsa)
if ("FDR" %in% names(ad) && "FDR" %in% names(adhd)) {
  a <- unique(ad[FDR<0.05, gene]); b <- unique(adhd[FDR<0.05, gene])
  cat("=== FUSION kendi FDR < 0.05 ===\n")
  cat("AD:", length(a), "| ADHD:", length(b), "| Ortak:", length(intersect(a,b)), "\n\n")
}

# 5) TWAS.P sütununda NA var mı?
cat("NA (AD):", sum(is.na(ad$TWAS.P)), "| NA (ADHD):", sum(is.na(adhd$TWAS.P)), "\n")
