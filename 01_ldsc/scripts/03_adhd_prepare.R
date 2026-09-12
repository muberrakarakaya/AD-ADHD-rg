#!/usr/bin/env Rscript
# ADHD GWAS -> LDSC format
library(data.table)
setwd("~/Desktop/mr_project")

adhd <- fread("data/adhd_gwas.meta")
adhd$BETA <- log(adhd$OR)
adhd$Z    <- adhd$BETA / adhd$SE
adhd$N    <- adhd$Nca + adhd$Nco

adhd <- adhd[!is.na(adhd$INFO) & adhd$INFO > 0.9, ]
adhd <- adhd[!is.na(adhd$FRQ_A_38691) & 
             adhd$FRQ_A_38691 > 0.01 & 
             adhd$FRQ_A_38691 < 0.99, ]
adhd <- adhd[is.finite(adhd$Z) & !is.na(adhd$SE) & adhd$SE > 0, ]
adhd <- adhd[
  !is.na(adhd$A1) & !is.na(adhd$A2) &
  nchar(adhd$A1) == 1 & nchar(adhd$A2) == 1 &
  toupper(adhd$A1) %in% c("A","C","G","T") &
  toupper(adhd$A2) %in% c("A","C","G","T") &
  toupper(adhd$A1) != toupper(adhd$A2)
]
adhd$A1 <- toupper(adhd$A1)
adhd$A2 <- toupper(adhd$A2)
adhd <- adhd[!duplicated(adhd$SNP), ]

ldsc_adhd <- data.table(
  SNP = adhd$SNP, A1 = adhd$A1, A2 = adhd$A2,
  N = adhd$N, Z = adhd$Z, P = adhd$P
)

is_ambig <- function(a1, a2) {
  (a1=="A" & a2=="T") | (a1=="T" & a2=="A") |
  (a1=="C" & a2=="G") | (a1=="G" & a2=="C")
}
ldsc_adhd$ambig <- is_ambig(ldsc_adhd$A1, ldsc_adhd$A2)
ldsc_adhd <- ldsc_adhd[ldsc_adhd$ambig == FALSE]
ldsc_adhd$ambig <- NULL

fwrite(ldsc_adhd, "ldsc/adhd_ldsc_rs.txt", sep = " ", quote = FALSE, na = "NA")
cat("Final SNPs:", nrow(ldsc_adhd), "\n")
