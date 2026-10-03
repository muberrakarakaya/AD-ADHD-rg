# 01_prepare_data.R
# Load portal GWAS, extract genome-wide significant SNPs as MR instruments

suppressPackageStartupMessages({
  library(data.table)
  library(dplyr)
})

REPO <- path.expand("~/Desktop/alz-adhd-rg/03_mr")
setwd(REPO)

# --- Load GWAS ---
cat("Loading AD GWAS...\n")
ad <- fread("data/gwas/AD_portal_r.txt")
cat(sprintf("AD SNPs: %d\n", nrow(ad)))

cat("\nLoading ADHD GWAS...\n")
adhd <- fread("data/gwas/ADHD_portal_r.txt")
cat(sprintf("ADHD SNPs: %d\n", nrow(adhd)))

# Standardize column names (in case)
setnames(ad, c("SNP","A1","A2","freq","b","se","P","N","pos","chr"),
              skip_absent = TRUE)
setnames(adhd, c("SNP","A1","A2","freq","b","se","P","N","pos","chr"),
                skip_absent = TRUE)

# --- Instrument selection: AD → ADHD direction ---
cat("\n--- AD as exposure ---\n")
ad_sig <- ad[P < 5e-8 & !is.na(b) & !is.na(se) & se > 0]
cat(sprintf("AD genome-wide significant (p<5e-8): %d SNPs\n", nrow(ad_sig)))

# Keep only needed columns
ad_inst <- ad_sig[, .(SNP, A1, A2, freq, b, se, P, N)]
fwrite(ad_inst, "data/AD_instruments_preclump.tsv", sep = "\t")
cat(sprintf("Saved: data/AD_instruments_preclump.tsv (%d SNPs)\n", nrow(ad_inst)))

# --- Instrument selection: ADHD → AD direction ---
cat("\n--- ADHD as exposure ---\n")
adhd_sig <- adhd[P < 5e-8 & !is.na(b) & !is.na(se) & se > 0]
cat(sprintf("ADHD genome-wide significant (p<5e-8): %d SNPs\n", nrow(adhd_sig)))

adhd_inst <- adhd_sig[, .(SNP, A1, A2, freq, b, se, P, N)]
fwrite(adhd_inst, "data/ADHD_instruments_preclump.tsv", sep = "\t")
cat(sprintf("Saved: data/ADHD_instruments_preclump.tsv (%d SNPs)\n", nrow(adhd_inst)))

# --- Also save outcome-extraction candidates: same SNPs from opposite GWAS ---
cat("\n--- Saving outcome-side extraction sets ---\n")

# AD SNPs in ADHD (for AD → ADHD MR)
ad_in_adhd <- adhd[SNP %in% ad_sig$SNP]
fwrite(ad_in_adhd, "data/AD_instruments_in_ADHD.tsv", sep = "\t")
cat(sprintf("AD instruments found in ADHD: %d / %d\n",
            nrow(ad_in_adhd), nrow(ad_sig)))

# ADHD SNPs in AD (for ADHD → AD MR)
adhd_in_ad <- ad[SNP %in% adhd_sig$SNP]
fwrite(adhd_in_ad, "data/ADHD_instruments_in_AD.tsv", sep = "\t")
cat(sprintf("ADHD instruments found in AD: %d / %d\n",
            nrow(adhd_in_ad), nrow(adhd_sig)))

cat("\n✅ Preparation complete\n")
