# 03_pwas_postprocessing.R — PWAS sonuç analizi + eski TWAS karşılaştırması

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

# PWAS sonuçları
ad_pwas   <- fread(file.path(out_dir, "AD_pwas_all.dat"))
adhd_pwas <- fread(file.path(out_dir, "ADHD_pwas_all.dat"))

cat("==========================================\n")
cat("PWAS SONUÇ ANALİZİ\n")
cat("==========================================\n")
cat("AD protein  :", nrow(ad_pwas), "\n")
cat("ADHD protein:", nrow(adhd_pwas), "\n\n")

# Bonferroni
bonf_ad   <- 0.05 / nrow(ad_pwas)
bonf_adhd <- 0.05 / nrow(adhd_pwas)

ad_sig   <- ad_pwas   %>% filter(!is.na(TWAS.P), TWAS.P < bonf_ad)
adhd_sig <- adhd_pwas %>% filter(!is.na(TWAS.P), TWAS.P < bonf_adhd)

cat("=== BONFERRONI ===\n")
cat("AD  :", nrow(ad_sig), "protein (eşik:", signif(bonf_ad, 3), ")\n")
cat("ADHD:", nrow(adhd_sig), "protein (eşik:", signif(bonf_adhd, 3), ")\n\n")

# FDR
ad_fdr <- ad_pwas %>%
  filter(!is.na(TWAS.P)) %>%
  mutate(FDR = p.adjust(TWAS.P, "BH")) %>%
  filter(FDR < 0.05)

adhd_fdr <- adhd_pwas %>%
  filter(!is.na(TWAS.P)) %>%
  mutate(FDR = p.adjust(TWAS.P, "BH")) %>%
  filter(FDR < 0.05)

cat("=== FDR < 0.05 ===\n")
cat("AD  :", nrow(ad_fdr), "protein\n")
cat("ADHD:", nrow(adhd_fdr), "protein\n\n")

# Ortak
common_bonf <- intersect(ad_sig$ID, adhd_sig$ID)
common_fdr  <- intersect(ad_fdr$ID, adhd_fdr$ID)

cat("=== ORTAK PROTEİNLER ===\n")
cat("Bonferroni bazlı:", length(common_bonf), "\n")
if (length(common_bonf) > 0) print(common_bonf)
cat("FDR bazlı       :", length(common_fdr), "\n")
if (length(common_fdr) > 0) print(common_fdr)
cat("\n")

# Eski TWAS karşılaştırması
ad_twas_file   <- file.path(old_dir, "alz_twas_significant_genes.txt")
adhd_twas_file <- file.path(old_dir, "adhd_twas_significant_genes.txt")

if (file.exists(ad_twas_file)) {
  old_ad <- fread(ad_twas_file)
  cat("=== ESKİ TWAS (AD) vs YENİ PWAS ===\n")
  cat("Eski TWAS anlamlı:", nrow(old_ad), "gen\n")
  cat("Her ikisinde var  :", length(intersect(old_ad$ID, ad_fdr$ID)), "\n")
  cat("Sadece PWAS'ta    :", length(setdiff(ad_fdr$ID, old_ad$ID)), "\n\n")
}

if (file.exists(adhd_twas_file)) {
  old_adhd <- fread(adhd_twas_file)
  cat("=== ESKİ TWAS (ADHD) vs YENİ PWAS ===\n")
  cat("Eski TWAS anlamlı:", nrow(old_adhd), "gen\n")
  cat("Her ikisinde var  :", length(intersect(old_adhd$ID, adhd_fdr$ID)), "\n")
  cat("Sadece PWAS'ta    :", length(setdiff(adhd_fdr$ID, old_adhd$ID)), "\n\n")
}

# Kaydet
fwrite(ad_sig,    file.path(tab_dir, "AD_PWAS_bonferroni.csv"))
fwrite(adhd_sig,  file.path(tab_dir, "ADHD_PWAS_bonferroni.csv"))
fwrite(ad_fdr,    file.path(tab_dir, "AD_PWAS_FDR.csv"))
fwrite(adhd_fdr,  file.path(tab_dir, "ADHD_PWAS_FDR.csv"))

# Manhattan plot
plot_manhattan <- function(dt, title) {
  dt <- dt %>%
    filter(!is.na(CHR), !is.na(TWAS.P), TWAS.P > 0) %>%
    mutate(CHR = as.numeric(CHR)) %>%
    filter(!is.na(CHR)) %>%
    arrange(CHR, TWAS.P) %>%
    mutate(cum = seq_len(n()))

  ggplot(dt, aes(x = cum, y = -log10(TWAS.P), color = factor(CHR %% 2))) +
    geom_point(size = 0.6, alpha = 0.7) +
    geom_hline(yintercept = -log10(0.05 / nrow(dt)),
               color = "red", linetype = "dashed") +
    scale_color_manual(values = c("gray40", "steelblue")) +
    labs(title = title, x = "Kromozom", y = "-log10(P)") +
    theme_minimal() + theme(legend.position = "none")
}

ggsave(file.path(fig_dir, "AD_PWAS_manhattan.png"),
       plot_manhattan(ad_pwas, "AD PWAS"),
       width = 14, height = 5, dpi = 300)
ggsave(file.path(fig_dir, "ADHD_PWAS_manhattan.png"),
       plot_manhattan(adhd_pwas, "ADHD PWAS"),
       width = 14, height = 5, dpi = 300)

cat("✅ Postprocessing tamamlandı\n")
cat("Tablolar:", tab_dir, "\n")
cat("Figürler:", fig_dir, "\n")
