#!/usr/bin/env Rscript
# AD GWAS -> LDSC format
library(data.table)
setwd("~/Desktop/mr_project")

dbsnp <- fread("data/dbsnp_for_ad.tsv", header = FALSE,
               col.names = c("CHROM", "POS", "rsID"))
dbsnp$key <- paste(dbsnp$CHROM, dbsnp$POS, sep = ":")
dbsnp <- dbsnp[!duplicated(dbsnp$key), c("key", "rsID")]

alz <- fread("data/ad_gwas.txt.gz")
alz$chromosome         <- as.character(alz$chromosome)
alz$base_pair_location <- as.integer(alz$base_pair_location)
alz$beta               <- as.numeric(as.character(alz$beta))
alz$standard_error     <- as.numeric(as.character(alz$standard_error))
alz$effect_allele      <- toupper(alz$effect_allele)
alz$other_allele       <- toupper(alz$other_allele)

alz$key <- paste(alz$chromosome, alz$base_pair_location, sep = ":")
alz <- merge(alz, dbsnp, by = "key", all.x = FALSE, sort = FALSE)
alz <- alz[!duplicated(alz$rsID), ]

alz$zscore <- alz$beta / alz$standard_error
alz <- alz[is.finite(alz$zscore), ]

ldsc_alz <- data.table(
  SNP = alz$rsID, A1 = alz$effect_allele, A2 = alz$other_allele,
  N = alz$Neffective, Z = alz$zscore, P = alz$p_value
)

is_ambig <- function(a1, a2) {
  (a1=="A" & a2=="T") | (a1=="T" & a2=="A") |
  (a1=="C" & a2=="G") | (a1=="G" & a2=="C")
}
ldsc_alz$ambig <- is_ambig(ldsc_alz$A1, ldsc_alz$A2)
ldsc_alz <- ldsc_alz[ldsc_alz$ambig == FALSE]
ldsc_alz$ambig <- NULL

fwrite(ldsc_alz, "ldsc/alz_ldsc_rs.txt", sep = " ", quote = FALSE, na = "NA")
cat("Final SNPs:", nrow(ldsc_alz), "\n")
