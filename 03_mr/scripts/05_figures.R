# 05_figures.R
# MR plots: scatter, forest, funnel, leave-one-out

suppressPackageStartupMessages({
  library(data.table)
  library(TwoSampleMR)
  library(ggplot2)
})

REPO <- path.expand("~/Desktop/alz-adhd-rg/03_mr")
setwd(REPO)
dir.create("results/figures", showWarnings = FALSE, recursive = TRUE)

# --- Load data ---
dat1 <- fread("results/tables/MR_AD_to_ADHD_harmonized.csv")
dat2 <- fread("results/tables/MR_ADHD_to_AD_harmonized.csv")

res1 <- fread("results/tables/MR_AD_to_ADHD.csv")
res2 <- fread("results/tables/MR_ADHD_to_AD.csv")

singles1 <- fread("results/tables/AD_to_ADHD_single_snp.csv")
singles2 <- fread("results/tables/ADHD_to_AD_single_snp.csv")

loo1 <- fread("results/tables/AD_to_ADHD_leaveoneout.csv")
loo2 <- fread("results/tables/ADHD_to_AD_leaveoneout.csv")

make_plots <- function(dat, singles, res, loo, label) {
  # Scatter plot
  p1 <- mr_scatter_plot(res, dat)[[1]] +
    ggtitle(paste0("MR Scatter — ", label)) +
    theme_minimal(base_size = 12)
  ggsave(sprintf("results/figures/%s_scatter.png", label),
         p1, width = 7, height = 6, dpi = 300)

  # Forest plot (single SNP + combined)
  p2 <- mr_forest_plot(singles)[[1]] +
    ggtitle(paste0("Forest — ", label))
  ggsave(sprintf("results/figures/%s_forest.png", label),
         p2, width = 8, height = 10, dpi = 300)

  # Funnel plot
  p3 <- mr_funnel_plot(singles)[[1]] +
    ggtitle(paste0("Funnel — ", label))
  ggsave(sprintf("results/figures/%s_funnel.png", label),
         p3, width = 7, height = 6, dpi = 300)

  # Leave-one-out plot
  p4 <- mr_leaveoneout_plot(loo)[[1]] +
    ggtitle(paste0("Leave-one-out — ", label))
  ggsave(sprintf("results/figures/%s_leaveoneout.png", label),
         p4, width = 8, height = 10, dpi = 300)

  cat(sprintf("✅ %s: 4 figures saved\n", label))
}

make_plots(dat1, singles1, res1, loo1, "AD_to_ADHD")
make_plots(dat2, singles2, res2, loo2, "ADHD_to_AD")

cat("\n✅ Figures complete\n")
