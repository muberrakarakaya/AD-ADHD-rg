# 05_heidi_filter.R — Bellenguez SMR + HEIDI filtering

suppressPackageStartupMessages(library(data.table))

REPO <- path.expand("~/Desktop/alz-adhd-rg/06_smr")
setwd(REPO)

res_dir <- "results/smr_ad_bellenguez"
tab_dir <- "results/tables"
dir.create(tab_dir, showWarnings = FALSE)

cat("Loading SMR results...\n")
smr <- fread(file.path(res_dir, "smr_ad_bellenguez_all.smr"))
cat(sprintf("Toplam probe: %d\n\n", nrow(smr)))

cat("==========================================\n")
cat("  HEIDI FILTERING LEVELS\n")
cat("==========================================\n\n")

smr_sig <- smr[!is.na(p_SMR) & p_SMR < 0.05]
cat(sprintf("1. SMR (p_SMR < 0.05):              %d\n", nrow(smr_sig)))

smr_heidi <- smr[
  !is.na(p_SMR) & !is.na(p_HEIDI) &
  p_SMR < 0.05 & p_HEIDI > 0.05
]
cat(sprintf("2. SMR + HEIDI (p_HEIDI > 0.05):    %d\n", nrow(smr_heidi)))

smr_heidi_strict <- smr_heidi[!is.na(nsnp_HEIDI) & nsnp_HEIDI >= 3]
cat(sprintf("3. SMR + HEIDI + nsnp >= 3:         %d\n", nrow(smr_heidi_strict)))

bonf_thresh <- 0.05 / nrow(smr)
smr_bonf <- smr[
  !is.na(p_SMR) & !is.na(p_HEIDI) &
  p_SMR < bonf_thresh & p_HEIDI > 0.05 &
  !is.na(nsnp_HEIDI) & nsnp_HEIDI >= 3
]
cat(sprintf("4. Bonferroni + HEIDI + nsnp >= 3:  %d (eşik: %.2e)\n\n",
            nrow(smr_bonf), bonf_thresh))

cat("==========================================\n")
cat("  TOP 20 GENES (SMR + HEIDI + nsnp >= 3)\n")
cat("==========================================\n\n")
top20 <- smr_heidi_strict[order(p_SMR)][1:min(20, nrow(smr_heidi_strict))]
print(top20[, .(Gene, ProbeChr, p_SMR, p_HEIDI, nsnp_HEIDI)])

fwrite(smr_sig,          file.path(tab_dir, "AD_SMR_bellenguez_nominal.csv"))
fwrite(smr_heidi,        file.path(tab_dir, "AD_SMR_HEIDI_bellenguez.csv"))
fwrite(smr_heidi_strict, file.path(tab_dir, "AD_SMR_HEIDI_strict_bellenguez.csv"))
fwrite(smr_bonf,         file.path(tab_dir, "AD_SMR_bonferroni_bellenguez.csv"))

cat("\n✅ Tamamlandı\n")
