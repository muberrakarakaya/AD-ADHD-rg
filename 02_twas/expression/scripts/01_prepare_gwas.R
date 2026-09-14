#!/usr/bin/env Rscript
# ============================================================
# 01_prepare_gwas.R
# Purpose: Convert AD/ADHD GWAS to FUSION format with HM3 filter
# ============================================================

library(data.table)

# --- Setup ---
TWAS_DIR   <- "~/Desktop/alz-adhd-rg/02_twas/expression"
LDSC_LOCAL <- "~/Desktop/mr_project/ldsc"
TOOLS_DIR  <- "~/Desktop/TWAS_ONLY"
HM3_LIST   <- file.path(TOOLS_DIR, "w_hm3.snplist")

# --- HapMap3 SNPs ---
hm3 <- fread(HM3_LIST, header = TRUE)
cat("HM3 SNPs:", nrow(hm3), "\n\n")

# --- Alzheimer ---
cat("Loading AD GWAS...\n")
ad <- fread(file.path(LDSC_LOCAL, "alz_ldsc_rs.txt"))
cat("AD SNPs (raw):", nrow(ad), "\n")

ad_fusion <- ad[, .(SNP, A1, A2, Z, N)]
ad_fusion <- ad_fusion[!is.na(Z) & is.finite(Z)]
ad_fusion <- ad_fusion[SNP %in% hm3$SNP]
cat("AD SNPs after HM3 filter:", nrow(ad_fusion), "\n")

fwrite(ad_fusion,
       file.path(TWAS_DIR, "data/alz_fusion_hm3.txt"),
       sep = "\t", quote = FALSE)

# --- ADHD ---
cat("\nLoading ADHD GWAS...\n")
adhd <- fread(file.path(LDSC_LOCAL, "adhd_ldsc_rs.txt"))
cat("ADHD SNPs (raw):", nrow(adhd), "\n")

adhd_fusion <- adhd[, .(SNP, A1, A2, Z, N)]
adhd_fusion <- adhd_fusion[!is.na(Z) & is.finite(Z)]
adhd_fusion <- adhd_fusion[SNP %in% hm3$SNP]
cat("ADHD SNPs after HM3 filter:", nrow(adhd_fusion), "\n")

fwrite(adhd_fusion,
       file.path(TWAS_DIR, "data/adhd_fusion_hm3.txt"),
       sep = "\t", quote = FALSE)

cat("\n✓ GWAS preparation complete\n")
