# 04_sensitivity.R
# Sensitivity analyses: pleiotropy, heterogeneity, MR-PRESSO, leave-one-out

suppressPackageStartupMessages({
  library(data.table)
  library(TwoSampleMR)
  library(MRPRESSO)
})

REPO <- path.expand("~/Desktop/alz-adhd-rg/03_mr")
setwd(REPO)

# --- Load harmonized data ---
dat1 <- fread("results/tables/MR_AD_to_ADHD_harmonized.csv")  # AD → ADHD
dat2 <- fread("results/tables/MR_ADHD_to_AD_harmonized.csv")  # ADHD → AD

run_sensitivity <- function(dat, label) {
  cat("\n==========================================\n")
  cat(sprintf("  %s\n", label))
  cat("==========================================\n")

  # --- 1. MR-Egger intercept (directional pleiotropy) ---
  cat("\n=== MR-Egger intercept ===\n")
  egger_int <- mr_pleiotropy_test(dat)
  print(egger_int)
  fwrite(egger_int, sprintf("results/tables/%s_egger_intercept.csv", label))

  # --- 2. Cochran's Q (heterogeneity) ---
  cat("\n=== Cochran's Q (heterogeneity) ===\n")
  het <- mr_heterogeneity(dat)
  print(het[, c("method","Q","Q_df","Q_pval")])
  fwrite(het, sprintf("results/tables/%s_heterogeneity.csv", label))

  # --- 3. Leave-one-out ---
  cat("\n=== Leave-one-out ===\n")
  loo <- mr_leaveoneout(dat)
  print(head(loo[, c("SNP","b","se","p")], 5))
  fwrite(loo, sprintf("results/tables/%s_leaveoneout.csv", label))

  # --- 4. Single-SNP analysis ---
  cat("\n=== Single-SNP MR ===\n")
  singles <- mr_singlesnp(dat)
  fwrite(singles, sprintf("results/tables/%s_single_snp.csv", label))

  # --- 5. MR-PRESSO ---
  cat("\n=== MR-PRESSO ===\n")
  presso <- tryCatch({
    mr_presso(
      BetaOutcome = "beta.outcome",
      BetaExposure = "beta.exposure",
      SdOutcome = "se.outcome",
      SdExposure = "se.exposure",
      OUTLIERtest = TRUE,
      DISTORTIONtest = TRUE,
      data = as.data.frame(dat),
      NbDistribution = 1000,
      SignifThreshold = 0.05
    )
  }, error = function(e) { cat("MR-PRESSO error:", e$message, "\n"); NULL })

  if (!is.null(presso)) {
    cat("\nMR-PRESSO Global Test:\n")
    print(presso$`MR-PRESSO results`$`Global Test`)

    cat("\nMR-PRESSO Distortion Test:\n")
    print(presso$`MR-PRESSO results`$`Distortion Test`)
  }

  # --- 6. F-statistic (instrument strength) ---
  cat("\n=== F-statistic ===\n")
  dat$F_stat <- (dat$beta.exposure / dat$se.exposure)^2
  cat(sprintf("Mean F: %.1f\n", mean(dat$F_stat, na.rm=TRUE)))
  cat(sprintf("Min F:  %.1f\n", min(dat$F_stat, na.rm=TRUE)))
  cat(sprintf("SNPs with F < 10 (weak): %d / %d\n",
              sum(dat$F_stat < 10, na.rm=TRUE),
              nrow(dat)))
}

# Run for both directions
run_sensitivity(dat1, "AD_to_ADHD")
run_sensitivity(dat2, "ADHD_to_AD")

cat("\n✅ Sensitivity analysis complete\n")
