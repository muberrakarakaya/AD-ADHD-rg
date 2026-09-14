#!/usr/bin/env Rscript
# ============================================================
# 04_combine_results.R
# Purpose: Combine splicing chromosome results + FDR correction
# ============================================================

library(data.table)

TWAS_DIR <- "~/Desktop/alz-adhd-rg/02_twas/splicing"

combine_twas <- function(prefix, trait_name) {
  files <- list.files(
    file.path(TWAS_DIR, "results"),
    pattern = paste0("^", prefix, "_splicing_chr[0-9]+\\.dat$"),
    full.names = TRUE
  )
  cat(trait_name, "- found", length(files), "chromosome files\n")
  
  twas <- rbindlist(lapply(files, fread), fill = TRUE)
  twas <- twas[!is.na(TWAS.P)]
  cat(trait_name, "- total valid genes:", nrow(twas), "\n")
  
  twas[, FDR := p.adjust(TWAS.P, method = "fdr")]
  setorder(twas, CHR, TWAS.P)
  
  cat("  FDR < 0.05:        ", nrow(twas[FDR < 0.05]), "\n")
  cat("  Bonferroni < 0.05: ", 
      nrow(twas[TWAS.P < 0.05 / nrow(twas)]), "\n\n")
  
  fwrite(twas,
         file.path(TWAS_DIR, paste0("results/", prefix, "_splicing_all_combined.txt")),
         sep = "\t", quote = FALSE)
  
  return(twas)
}

ad_twas <- combine_twas("ad", "AD")
cat("===== Top 10 AD Splicing =====\n")
print(ad_twas[order(TWAS.P), .(ID, CHR, TWAS.Z, TWAS.P, FDR)][1:10])

cat("\n")
adhd_twas <- combine_twas("adhd", "ADHD")
cat("===== Top 10 ADHD Splicing =====\n")
print(adhd_twas[order(TWAS.P), .(ID, CHR, TWAS.Z, TWAS.P, FDR)][1:10])

cat("\n✓ Splicing combine complete\n")
