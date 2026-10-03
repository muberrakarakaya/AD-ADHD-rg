# 03_run_mr.R
# Main MR analysis: AD ↔ ADHD (two-sample, bidirectional)

suppressPackageStartupMessages({
  library(data.table)
  library(TwoSampleMR)
})

REPO <- path.expand("~/Desktop/alz-adhd-rg/03_mr")
setwd(REPO)

# --- Load clumped instruments ---
cat("Loading clumped instruments...\n")
ad_cl   <- fread("data/AD_instruments_clumped.tsv")
adhd_cl <- fread("data/ADHD_instruments_clumped.tsv")

cat(sprintf("AD:   %d SNPs\n", nrow(ad_cl)))
cat(sprintf("ADHD: %d SNPs\n", nrow(adhd_cl)))

# --- Load full GWAS for outcome extraction ---
cat("\nLoading outcome GWAS (large files)...\n")
ad_full   <- fread("data/gwas/AD_portal_r.txt")
adhd_full <- fread("data/gwas/ADHD_portal_r.txt")

# Standardize columns (portal format)
std_cols <- c("SNP","A1","A2","freq","b","se","P","N","pos","chr")
setnames(ad_full,   std_cols[1:ncol(ad_full)], skip_absent = TRUE)
setnames(adhd_full, std_cols[1:ncol(adhd_full)], skip_absent = TRUE)

# --- Format exposure ---
fmt_exp <- function(dt, name) {
  data.frame(
    SNP = dt$SNP,
    beta.exposure = dt$b,
    se.exposure = dt$se,
    pval.exposure = dt$P,
    effect_allele.exposure = dt$A1,
    other_allele.exposure = dt$A2,
    eaf.exposure = dt$freq,
    samplesize.exposure = dt$N,
    exposure = name, id.exposure = name,
    stringsAsFactors = FALSE
  )
}

# --- Format outcome (extract same SNPs) ---
fmt_out <- function(dt_full, snps, name) {
  dt <- dt_full[SNP %in% snps]
  data.frame(
    SNP = dt$SNP,
    beta.outcome = dt$b,
    se.outcome = dt$se,
    pval.outcome = dt$P,
    effect_allele.outcome = dt$A1,
    other_allele.outcome = dt$A2,
    eaf.outcome = dt$freq,
    samplesize.outcome = dt$N,
    outcome = name, id.outcome = name,
    stringsAsFactors = FALSE
  )
}

# ============================================================
# Direction 1: AD → ADHD
# ============================================================
cat("\n==========================================\n")
cat("  Direction 1: AD (exposure) → ADHD (outcome)\n")
cat("==========================================\n")

exp1 <- fmt_exp(ad_cl, "AD")
out1 <- fmt_out(adhd_full, ad_cl$SNP, "ADHD")

dat1 <- harmonise_data(exp1, out1, action = 2)
cat(sprintf("Harmonized SNPs: %d\n", nrow(dat1)))

res1 <- mr(dat1, method_list = c(
  "mr_ivw", "mr_egger_regression", "mr_weighted_median",
  "mr_weighted_mode", "mr_simple_mode"
))
print(res1[, c("method","nsnp","b","se","pval")])

fwrite(res1, "results/tables/MR_AD_to_ADHD.csv")
fwrite(dat1, "results/tables/MR_AD_to_ADHD_harmonized.csv")

# ============================================================
# Direction 2: ADHD → AD
# ============================================================
cat("\n==========================================\n")
cat("  Direction 2: ADHD (exposure) → AD (outcome)\n")
cat("==========================================\n")

exp2 <- fmt_exp(adhd_cl, "ADHD")
out2 <- fmt_out(ad_full, adhd_cl$SNP, "AD")

dat2 <- harmonise_data(exp2, out2, action = 2)
cat(sprintf("Harmonized SNPs: %d\n", nrow(dat2)))

res2 <- mr(dat2, method_list = c(
  "mr_ivw", "mr_egger_regression", "mr_weighted_median",
  "mr_weighted_mode", "mr_simple_mode"
))
print(res2[, c("method","nsnp","b","se","pval")])

fwrite(res2, "results/tables/MR_ADHD_to_AD.csv")
fwrite(dat2, "results/tables/MR_ADHD_to_AD_harmonized.csv")

cat("\n✅ MR analysis complete\n")
