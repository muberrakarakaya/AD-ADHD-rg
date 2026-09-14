#!/usr/bin/env Rscript
# ============================================================
# 04_combine_results.R
# Purpose: Combine chromosome results + FDR correction
# ============================================================

library(data.table)

TWAS_DIR <- "~/Desktop/alz-adhd-rg/02_twas/expression"

combine_twas <- function(prefix, trait_name) {
  files <- list.files(
    file.path(TWAS_DIR, "results"),
    pattern = paste0("^", prefix, "_twas_chr[0-9]+\\.dat$"),
    full.names = TRUE
  )
  cat(trait_name, "- found", length(files), "chromosome files\n")
  
  twas <- rbindlist(lapply(files, fread), fill = TRUE)
  cat(trait_name, "- total genes:", nrow(twas), "\n")
  
  twas[, FDR := p.adjust(TWAS.P, method = "fdr")]
  
  cat("  FDR < 0.05:        ", nrow(twas[FDR < 0.05]), "\n")
  cat("  Bonferroni < 0.05: ", 
      nrow(twas[TWAS.P < 0.05 / nrow(twas)]), "\n\n")
  
  fwrite(twas,
         file.path(TWAS_DIR, paste0("results/", prefix, "_twas_all_combined.txt")),
         sep = "\t", quote = FALSE)
  
  return(twas)
}

# --- AD ---
ad_twas <- combine_twas("ad", "AD")
cat("===== Top 10 AD Genes =====\n")
print(ad_twas[order(TWAS.P), .(ID, CHR, TWAS.Z, TWAS.P, FDR)][1:10])

# --- ADHD ---
cat("\n")
adhd_twas <- combine_twas("adhd", "ADHD")
cat("===== Top 10 ADHD Genes =====\n")
print(adhd_twas[order(TWAS.P), .(ID, CHR, TWAS.Z, TWAS.P, FDR)][1:10])

# --- MHC özetleri ---
for (tr in c("ad", "adhd")) {
  mhc_file <- file.path(TWAS_DIR, paste0("results/", tr, "_twas_chr6_MHC.txt"))
  if (file.exists(mhc_file)) {
    mhc <- fread(mhc_file)
    mhc[, FDR := p.adjust(TWAS.P, method = "fdr")]
    cat("\n===== MHC Summary (", toupper(tr), ") =====\n", sep = "")
    cat("MHC genes:", nrow(mhc), " | FDR<0.05:", nrow(mhc[FDR < 0.05]), "\n")
  }
}

cat("\n✓ Combine complete\n")
