# 01_prepare_gene_lists.R
# Extract significant gene lists from PWAS, SMR, TWAS modules

suppressPackageStartupMessages(library(data.table))

REPO <- path.expand("~/Desktop/alz-adhd-rg")
GO_DIR <- file.path(REPO, "07_go_kegg")
setwd(GO_DIR)

sym <- function(x) sub("^ENSG[0-9]+[.]", "", x)

# PWAS
load_pwas_fdr <- function(cohort) {
  f <- file.path(REPO, "05_pwas/results/tables", paste0(cohort, "_FDR.csv"))
  dt <- fread(f)
  unique(sym(dt$ID))
}

ad_pwas   <- unique(c(load_pwas_fdr("AD_female"), load_pwas_fdr("AD_male")))
adhd_pwas <- unique(c(load_pwas_fdr("ADHD_female"), load_pwas_fdr("ADHD_male")))

cat(sprintf("PWAS AD:   %d genes\n", length(ad_pwas)))
cat(sprintf("PWAS ADHD: %d genes\n", length(adhd_pwas)))

# SMR
ad_smr   <- fread(file.path(REPO, "06_smr/results/tables/AD_SMR_bonferroni.csv"))$Gene
adhd_smr <- fread(file.path(REPO, "06_smr/results/tables/ADHD_SMR_bonferroni.csv"))$Gene

cat(sprintf("SMR AD:   %d genes\n", length(ad_smr)))
cat(sprintf("SMR ADHD: %d genes\n", length(adhd_smr)))

# TWAS
ad_twas   <- fread(file.path(REPO, "05_pwas/results/old_twas_reference/alz_twas_significant_genes.txt"))$ID
adhd_twas <- fread(file.path(REPO, "05_pwas/results/old_twas_reference/adhd_twas_significant_genes.txt"))$ID

cat(sprintf("TWAS AD:   %d genes\n", length(ad_twas)))
cat(sprintf("TWAS ADHD: %d genes\n", length(adhd_twas)))

# Union
ad_union   <- unique(c(ad_pwas, ad_smr, ad_twas))
adhd_union <- unique(c(adhd_pwas, adhd_smr, adhd_twas))

cat(sprintf("\nAD union:   %d genes\n", length(ad_union)))
cat(sprintf("ADHD union: %d genes\n", length(adhd_union)))

# Save
writeLines(ad_union,   "data/AD_genes.txt")
writeLines(adhd_union, "data/ADHD_genes.txt")
writeLines(ad_pwas,    "data/AD_PWAS.txt")
writeLines(ad_smr,     "data/AD_SMR.txt")
writeLines(ad_twas,    "data/AD_TWAS.txt")
writeLines(adhd_pwas,  "data/ADHD_PWAS.txt")
writeLines(adhd_smr,   "data/ADHD_SMR.txt")
writeLines(adhd_twas,  "data/ADHD_TWAS.txt")

cat("\nOK: Gene lists saved to 07_go_kegg/data/\n")
