#!/usr/bin/env Rscript
# ============================================================
# 05_figures.R
# Purpose: Generate volcano + Manhattan plots for AD and ADHD
# ============================================================

library(data.table)
library(ggplot2)
library(ggrepel)

TWAS_DIR <- "~/Desktop/alz-adhd-rg/02_twas/expression"
fig_dir  <- file.path(TWAS_DIR, "figures/main")
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)

# ============================================================
# Helper functions
# ============================================================

make_volcano <- function(twas, title, color_fdr) {
  twas <- twas[!is.na(TWAS.P) & !is.na(TWAS.Z)]
  twas[, log10P := -log10(TWAS.P)]
  twas[, category := ifelse(FDR < 0.05, "FDR < 0.05",
                     ifelse(TWAS.P < 0.05, "p < 0.05", "Not significant"))]
  twas[, category := factor(category,
                            levels = c("FDR < 0.05", "p < 0.05", "Not significant"))]
  
  top <- twas[order(TWAS.P)][1:15]
  bonf_thresh <- -log10(0.05 / nrow(twas))
  
  ggplot(twas, aes(x = TWAS.Z, y = log10P)) +
    geom_point(aes(color = category, size = category), alpha = 0.6) +
    geom_hline(yintercept = bonf_thresh, linetype = "dashed",
               color = "#C7524B", linewidth = 0.6) +
    geom_hline(yintercept = -log10(0.05), linetype = "dotted",
               color = "gray40", linewidth = 0.5) +
    geom_vline(xintercept = 0, linetype = "dotted",
               color = "gray50", linewidth = 0.4) +
    geom_text_repel(data = top, aes(label = ID),
                    size = 3.2, fontface = "bold",
                    box.padding = 0.4, max.overlaps = 20) +
    scale_color_manual(values = c(
      "FDR < 0.05" = color_fdr,
      "p < 0.05" = "#E8A33D",
      "Not significant" = "gray75")) +
    scale_size_manual(values = c(
      "FDR < 0.05" = 2.2, "p < 0.05" = 1.6, "Not significant" = 1.0)) +
    labs(title = title,
         subtitle = paste0(nrow(twas), " genes | ",
                           nrow(twas[FDR < 0.05]), " FDR<0.05 | ",
                           nrow(twas[TWAS.P < 0.05]), " p<0.05"),
         x = "TWAS Z-score", y = expression(-log[10](italic(p))),
         color = NULL, size = NULL) +
    theme_minimal(base_size = 14) +
    theme(plot.title = element_text(face = "bold", size = 16),
          legend.position = "bottom",
          panel.grid.minor = element_blank())
}

make_manhattan <- function(twas, title, col_odd, col_even) {
  twas <- twas[!is.na(TWAS.P) & !is.na(TWAS.Z)]
  twas[, log10P := -log10(TWAS.P)]
  bonf_thresh <- -log10(0.05 / nrow(twas))
  
  chr_max <- twas[, .(max_p1 = max(P1, na.rm = TRUE)), by = CHR]
  setorder(chr_max, CHR)
  chr_max[, cum_start := cumsum(c(0, max_p1[-.N]))]
  chr_max[, center := cum_start + max_p1/2]
  
  setkey(chr_max, CHR); setkey(twas, CHR)
  twas <- merge(twas, chr_max[, .(CHR, cum_start, center)], by = "CHR")
  twas[, pos_cum := P1 + cum_start]
  twas[, chr_color := ifelse(CHR %% 2 == 0, "even", "odd")]
  
  ggplot(twas, aes(x = pos_cum/1e6, y = log10P, color = chr_color)) +
    geom_point(size = 0.8, alpha = 0.7) +
    scale_color_manual(values = c("odd" = col_odd, "even" = col_even)) +
    geom_hline(yintercept = bonf_thresh, linetype = "dashed",
               color = "#C7524B", linewidth = 0.6) +
    geom_text(data = chr_max,
              aes(x = center/1e6, y = -1.5, label = CHR),
              inherit.aes = FALSE,
              size = 3.2, color = "gray30", vjust = 1) +
    geom_text_repel(data = twas[order(TWAS.P)][1:10],
                    aes(label = ID), size = 2.8, fontface = "bold",
                    box.padding = 0.3, max.overlaps = 20) +
    scale_x_continuous(expand = c(0.01, 0)) +
    scale_y_continuous(expand = expansion(mult = c(0.05, 0.12))) +
    labs(title = title,
         subtitle = paste0(nrow(twas), " genes | ",
                           nrow(twas[FDR < 0.05]), " FDR<0.05"),
         x = "Chromosome", y = expression(-log[10](italic(p)))) +
    theme_minimal(base_size = 13) +
    theme(plot.title = element_text(face = "bold", size = 15),
          legend.position = "none",
          panel.grid.minor = element_blank(),
          axis.text.x = element_blank(),
          axis.ticks.x = element_blank())
}

# ============================================================
# Load data
# ============================================================
ad_twas   <- fread(file.path(TWAS_DIR, "results/ad_twas_all_combined.txt"))
adhd_twas <- fread(file.path(TWAS_DIR, "results/adhd_twas_all_combined.txt"))

# ============================================================
# Volcano plots
# ============================================================
p_vol_ad   <- make_volcano(ad_twas,   "TWAS Volcano Plot — Alzheimer's Disease", "#C7524B")
p_vol_adhd <- make_volcano(adhd_twas, "TWAS Volcano Plot — ADHD", "#4A7C9E")

ggsave(file.path(fig_dir, "volcano_AD.png"),   p_vol_ad,   width = 11, height = 8, dpi = 300)
ggsave(file.path(fig_dir, "volcano_AD.pdf"),   p_vol_ad,   width = 11, height = 8)
ggsave(file.path(fig_dir, "volcano_ADHD.png"), p_vol_adhd, width = 11, height = 8, dpi = 300)
ggsave(file.path(fig_dir, "volcano_ADHD.pdf"), p_vol_adhd, width = 11, height = 8)
cat("✓ Volcano plots saved\n")

# ============================================================
# Manhattan plots
# ============================================================
p_man_ad   <- make_manhattan(ad_twas,   "TWAS Manhattan Plot — Alzheimer's Disease", "#2E5A88", "#7BA7D9")
p_man_adhd <- make_manhattan(adhd_twas, "TWAS Manhattan Plot — ADHD", "#B85C38", "#E0A87A")

ggsave(file.path(fig_dir, "manhattan_AD.png"),   p_man_ad,   width = 16, height = 7, dpi = 300)
ggsave(file.path(fig_dir, "manhattan_AD.pdf"),   p_man_ad,   width = 16, height = 7)
ggsave(file.path(fig_dir, "manhattan_ADHD.png"), p_man_adhd, width = 16, height = 7, dpi = 300)
ggsave(file.path(fig_dir, "manhattan_ADHD.pdf"), p_man_adhd, width = 16, height = 7)
cat("✓ Manhattan plots saved\n")

cat("\n✓ All figures complete\n")
