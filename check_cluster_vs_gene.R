library(data.table)
setwd("~/Desktop/alz-adhd-rg")
res <- "02_twas/splicing/results"

ad  <- rbindlist(lapply(list.files(res, "^ad_splicing_chr[0-9]+\\.dat$",  full.names=TRUE), fread))
adhd<- rbindlist(lapply(list.files(res, "^adhd_splicing_chr[0-9]+\\.dat$", full.names=TRUE), fread))

ad[,FDR  := p.adjust(TWAS.P, "fdr")]
adhd[,FDR:= p.adjust(TWAS.P, "fdr")]

ad_s   <- ad[FDR<0.05]
adhd_s <- adhd[FDR<0.05]

cat("=== AD (FDR<0.05) ===\n")
cat("Satır (feature):", nrow(ad_s), "\n")
cat("Benzersiz cluster (FILE):", uniqueN(ad_s$FILE), "\n")
cat("Benzersiz ID (gen):", uniqueN(ad_s$ID), "\n\n")

cat("=== ADHD (FDR<0.05) ===\n")
cat("Satır:", nrow(adhd_s), "\n")
cat("Benzersiz cluster (FILE):", uniqueN(adhd_s$FILE), "\n")
cat("Benzersiz ID (gen):", uniqueN(adhd_s$ID), "\n\n")

ad_clu   <- unique(ad_s$FILE)
adhd_clu <- unique(adhd_s$FILE)
cat("=== Cluster ortak ===\n")
cat("AD cluster:", length(ad_clu), "| ADHD cluster:", length(adhd_clu),
    "| Ortak cluster:", length(intersect(ad_clu, adhd_clu)), "\n\n")

ad_g   <- unique(ad_s$ID)
adhd_g <- unique(adhd_s$ID)
cat("=== Gen ortak ===\n")
cat("AD gen:", length(ad_g), "| ADHD gen:", length(adhd_g),
    "| Ortak gen:", length(intersect(ad_g, adhd_g)), "\n")
cat("Ortak genler:", paste(intersect(ad_g, adhd_g), collapse=", "), "\n")
