# 04_overlap_analysis.R — AD ∩ ADHD SMR overlap

suppressPackageStartupMessages(library(data.table))

REPO <- path.expand("~/Desktop/alz-adhd-rg/06_smr")
tab_dir <- file.path(REPO, "results/tables")

# Load
ad   <- fread(file.path(tab_dir, "AD_SMR_HEIDI_final.csv"))
adhd <- fread(file.path(tab_dir, "ADHD_SMR_HEIDI_final.csv"))

cat("==========================================\n")
cat("  AD ∩ ADHD SMR OVERLAP ANALYSIS\n")
cat("==========================================\n\n")

cat(sprintf("AD SMR+HEIDI:   %d genes\n", nrow(ad)))
cat(sprintf("ADHD SMR+HEIDI: %d genes\n", nrow(adhd)))
cat("\n")

# Overlap by Gene symbol
shared <- intersect(ad$Gene, adhd$Gene)
cat(sprintf("Shared genes:   %d\n\n", length(shared)))

if (length(shared) > 0) {
  cat("=== SHARED GENES ===\n")
  cat(sprintf("%-15s %-12s %-12s %-12s %-12s\n",
              "Gene", "AD_pSMR", "AD_pHEIDI", "ADHD_pSMR", "ADHD_pHEIDI"))
  cat(strrep("-", 70), "\n")

  for (g in shared) {
    a <- ad[Gene == g][1]
    h <- adhd[Gene == g][1]
    cat(sprintf("%-15s %-12.2e %-12.3f %-12.2e %-12.3f\n",
                g, a$p_SMR, a$p_HEIDI, h$p_SMR, h$p_HEIDI))
  }
} else {
  cat("(no shared genes)\n")
}

# Save shared genes
writeLines(shared, file.path(tab_dir, "shared_SMR_HEIDI_genes.txt"))

# Summary
summary_dt <- data.table(
  Metric = c("AD_SMR_HEIDI", "ADHD_SMR_HEIDI", "Shared", "Shared_pct"),
  Value  = c(nrow(ad), nrow(adhd), length(shared),
             round(100 * length(shared) / min(nrow(ad), nrow(adhd)), 2))
)
fwrite(summary_dt, file.path(tab_dir, "SMR_overlap_summary.csv"))

cat("\n✅ Overlap analysis complete\n")
