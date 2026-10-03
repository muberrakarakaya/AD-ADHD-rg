# 03_postprocess_smr.R — SMR results analysis (AD + ADHD)

suppressPackageStartupMessages(library(data.table))

REPO <- path.expand("~/Desktop/alz-adhd-rg/06_smr")
res_dir <- file.path(REPO, "results")
tab_dir <- file.path(res_dir, "tables")
dir.create(tab_dir, showWarnings = FALSE, recursive = TRUE)

# Load
ad   <- fread(file.path(res_dir, "smr_ad/smr_ad_all.smr"))
adhd <- fread(file.path(res_dir, "smr_adhd/smr_adhd_all.smr"))

cat("=== LOADED ===\n")
cat(sprintf("AD:   %d probes\n", nrow(ad)))
cat(sprintf("ADHD: %d probes\n\n", nrow(adhd)))

# Filters
filter_smr <- function(dt) {
  dt <- dt[!is.na(p_SMR) & !is.na(p_HEIDI)]
  dt[p_SMR < 0.05 & p_HEIDI > 0.05]
}

ad_sig   <- filter_smr(ad)
adhd_sig <- filter_smr(adhd)

cat("=== SIGNIFICANT (p_SMR<0.05, p_HEIDI>0.05) ===\n")
cat(sprintf("AD:   %d\n", nrow(ad_sig)))
cat(sprintf("ADHD: %d\n\n", nrow(adhd_sig)))

# Overlap
shared <- intersect(ad_sig$probeID, adhd_sig$probeID)
cat(sprintf("Shared (AD ∩ ADHD): %d\n", length(shared)))
if (length(shared) > 0) {
  cat("\nShared genes:\n")
  shared_genes <- ad_sig[probeID %in% shared, .(probeID, Gene, p_SMR)]
  print(shared_genes)
}

# Top 20 each
cat("\n=== TOP 20 AD ===\n")
print(head(ad_sig[order(p_SMR), .(Gene, p_SMR, p_HEIDI, b_SMR)], 20))

cat("\n=== TOP 20 ADHD ===\n")
print(head(adhd_sig[order(p_SMR), .(Gene, p_SMR, p_HEIDI, b_SMR)], 20))

# Save
fwrite(ad_sig,   file.path(tab_dir, "AD_SMR_HEIDI.csv"))
fwrite(adhd_sig, file.path(tab_dir, "ADHD_SMR_HEIDI.csv"))
writeLines(shared, file.path(tab_dir, "shared_SMR_HEIDI.txt"))

cat("\n✅ Done\n")
