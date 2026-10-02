# 03_pwas_postprocessing.R — PWAS results analysis (sex-stratified)
# Compares AD vs ADHD at protein level, contrasts with old TWAS

suppressPackageStartupMessages({
  library(data.table)
  library(dplyr)
  library(ggplot2)
})

REPO <- path.expand("~/Desktop/alz-adhd-rg")
PWAS <- file.path(REPO, "05_pwas")

out_dir <- file.path(PWAS, "results", "pwas_output")
tab_dir <- file.path(PWAS, "results", "tables")
fig_dir <- file.path(PWAS, "results", "figures")
old_dir <- file.path(PWAS, "results", "old_twas_reference")

dir.create(tab_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)

# Helper: extract gene symbol from Ensembl ID
sym <- function(x) sub("^ENSG[0-9]+[.]", "", x)

# ============================================================
# Load all 4 cohorts
# ============================================================
cohorts <- c("AD_female", "ADHD_female", "AD_male", "ADHD_male")
results <- list()

for (nm in cohorts) {
  f <- file.path(out_dir, paste0(nm, "_all.dat"))
  dt <- fread(f)
  dt <- dt[!is.na(TWAS.P)]
  dt[, FDR := p.adjust(TWAS.P, "BH")]
  dt[, SYMBOL := sym(ID)]

  bonf <- 0.05 / nrow(dt)
  sig_bonf <- dt[TWAS.P < bonf]
  sig_fdr  <- dt[FDR < 0.05]

  cat(sprintf("\n=== %s ===\n", nm))
  cat(sprintf("Tested     : %d\n", nrow(dt)))
  cat(sprintf("Bonf thresh: %.2e\n", bonf))
  cat(sprintf("Bonf hits  : %d\n", nrow(sig_bonf)))
  cat(sprintf("FDR hits   : %d\n", nrow(sig_fdr)))

  results[[nm]] <- list(all = dt, bonf = sig_bonf, fdr = sig_fdr)

  fwrite(sig_bonf, file.path(tab_dir, paste0(nm, "_bonf.csv")))
  fwrite(sig_fdr,  file.path(tab_dir, paste0(nm, "_FDR.csv")))
}

# ============================================================
# Overlap analysis (by gene symbol)
# ============================================================
cat("\n=== OVERLAP ANALYSIS (FDR<0.05, by gene symbol) ===\n")

f_ov <- intersect(results$AD_female$fdr$SYMBOL, results$ADHD_female$fdr$SYMBOL)
cat(sprintf("Female  AD & ADHD: %d\n", length(f_ov)))
if (length(f_ov) > 0) print(f_ov)

m_ov <- intersect(results$AD_male$fdr$SYMBOL, results$ADHD_male$fdr$SYMBOL)
cat(sprintf("Male    AD & ADHD: %d\n", length(m_ov)))
if (length(m_ov) > 0) print(m_ov)

ad_all   <- unique(c(results$AD_female$fdr$SYMBOL, results$AD_male$fdr$SYMBOL))
adhd_all <- unique(c(results$ADHD_female$fdr$SYMBOL, results$ADHD_male$fdr$SYMBOL))
comb_ov  <- intersect(ad_all, adhd_all)

cat(sprintf("Combined AD:   %d unique proteins\n", length(ad_all)))
cat(sprintf("Combined ADHD: %d unique proteins\n", length(adhd_all)))
cat(sprintf("Combined AD & ADHD: %d\n", length(comb_ov)))
if (length(comb_ov) > 0) print(comb_ov)

# ============================================================
# TWAS vs PWAS comparison
# ============================================================
cat("\n=== TWAS vs PWAS (by gene symbol) ===\n")

old_ad   <- fread(file.path(old_dir, "alz_twas_significant_genes.txt"))
old_adhd <- fread(file.path(old_dir, "adhd_twas_significant_genes.txt"))

ov_ad   <- intersect(old_ad$ID, ad_all)
ov_adhd <- intersect(old_adhd$ID, adhd_all)

cat(sprintf("AD   TWAS(%d) vs PWAS(%d): %d overlap\n",
            nrow(old_ad), length(ad_all), length(ov_ad)))
if (length(ov_ad) > 0) print(ov_ad)

cat(sprintf("\nADHD TWAS(%d) vs PWAS(%d): %d overlap\n",
            nrow(old_adhd), length(adhd_all), length(ov_adhd)))
if (length(ov_adhd) > 0) print(ov_adhd)

# ============================================================
# Manhattan plots
# ============================================================
plot_manhattan <- function(dt, title) {
  dt <- copy(dt)
  dt <- dt[!is.na(CHR) & !is.na(TWAS.P) & TWAS.P > 0]
  dt[, CHR := as.numeric(CHR)]
  dt <- dt[!is.na(CHR)]
  setorder(dt, CHR, TWAS.P)
  dt[, cum := seq_len(.N)]

  ggplot(dt, aes(x = cum, y = -log10(TWAS.P), color = factor(CHR %% 2))) +
    geom_point(size = 0.6, alpha = 0.7) +
    geom_hline(yintercept = -log10(0.05 / nrow(dt)),
               color = "red", linetype = "dashed") +
    scale_color_manual(values = c("gray40", "steelblue")) +
    labs(title = title, x = "Chromosome", y = "-log10(P)") +
    theme_minimal() + theme(legend.position = "none")
}

for (nm in cohorts) {
  p <- plot_manhattan(results[[nm]]$all, paste0(nm, " — PWAS"))
  ggsave(file.path(fig_dir, paste0(nm, "_manhattan.png")),
         p, width = 14, height = 5, dpi = 300)
  cat(sprintf("Saved: %s_manhattan.png\n", nm))
}

cat("\n✅ Postprocessing complete\n")
cat("Tables: ", tab_dir, "\n")
cat("Figures:", fig_dir, "\n")
