# ============================================================
# Main Figures for LDSC Analysis (01_ldsc)
# Output: 01_ldsc/figures/main/
# ============================================================

library(ggplot2)
library(data.table)

# --- Klasör yapısı ---
fig_dir <- "01_ldsc/figures/main"
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)

# --- Renk paleti (tutarlı görünüm) ---
col_ad   <- "#2E86AB"   # Mavi (Alzheimer)
col_adhd <- "#E63946"   # Kırmızı (ADHD)
col_sig  <- "#F77F00"   # Turuncu (vurgu)

# ============================================================
# FIGURE 1: Forest Plot — Genetic Correlation (rg)
# ============================================================
fig1_data <- data.frame(
  Comparison = factor("AD ↔ ADHD", levels = "AD ↔ ADHD"),
  rg    = 0.1147,
  lower = 0.1147 - 1.96 * 0.2376,
  upper = 0.1147 + 1.96 * 0.2376,
  p     = 0.6292
)

fig1 <- ggplot(fig1_data, aes(x = rg, y = Comparison)) +
  geom_vline(xintercept = 0, linetype = "dashed", 
             color = "#4A7C9E", linewidth = 0.6) +
  geom_errorbarh(aes(xmin = lower, xmax = upper), 
                 height = 0.15, color = col_ad, linewidth = 1.2) +
  geom_point(size = 5, color = col_ad) +
  annotate("text", x = 0.5, y = 0.6, 
           label = paste0("rg = ", fig1_data$rg, 
                          "\n(95% CI: ", round(fig1_data$lower, 2), 
                          " to ", round(fig1_data$upper, 2), ")",
                          "\np = ", fig1_data$p),
           hjust = 0, size = 4) +
  labs(
    title    = "Genetic Correlation Between Alzheimer's Disease and ADHD",
    subtitle = "LDSC analysis — No significant correlation detected",
    x        = expression(r[g]~"(95% CI)"),
    y        = NULL
  ) +
  xlim(-0.6, 0.8) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title    = element_text(face = "bold", size = 14),
    plot.subtitle = element_text(color = "#CC79A7", size = 11),
    panel.grid.minor = element_blank(),
    axis.text.y   = element_text(size = 12, face = "bold")
  )

ggsave(file.path(fig_dir, "Figure1_forest_rg.png"),
       fig1, width = 8, height = 4, dpi = 300)

ggsave(file.path(fig_dir, "Figure1_forest_rg.pdf"),
       fig1, width = 8, height = 4)

cat("✓ Figure 1 saved: Figure1_forest_rg.png/pdf\n")

# ============================================================
# FIGURE 2: Bar Plot — SNP-Heritability (h²)
# ============================================================
fig2_data <- data.frame(
  Trait = factor(c("Alzheimer", "ADHD"),
                 levels = c("Alzheimer", "ADHD")),
  h2    = c(0.0672, 0.0926),
  se    = c(0.0149, 0.0042),
  color = c(col_ad, col_adhd)
)

fig2 <- ggplot(fig2_data, aes(x = Trait, y = h2, fill = Trait)) +
  geom_bar(stat = "identity", width = 0.55, 
           color = "#3D5A80", linewidth = 0.4) +
  geom_errorbar(aes(ymin = h2 - se, ymax = h2 + se),
                width = 0.15, linewidth = 0.8) +
  geom_text(aes(label = sprintf("%.3f\n(%.3f)", h2, se)),
            vjust = -1.5, size = 3.5, color = "#EE6C4D") +
  scale_fill_manual(values = c(col_ad, col_adhd)) +
  labs(
    title    = "SNP-Heritability of Alzheimer's Disease and ADHD",
    subtitle = "Observed scale (LDSC, 1000 Genomes EUR reference)",
    x        = NULL,
    y        = expression(h^2~"(observed scale)")
  ) +
  ylim(0, 0.13) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title       = element_text(face = "bold", size = 14),
    plot.subtitle    = element_text(color = "#F4A261", size = 11),
    legend.position  = "none",
    panel.grid.minor = element_blank()
  )

ggsave(file.path(fig_dir, "Figure2_h2_barplot.png"),
       fig2, width = 6, height = 5, dpi = 300)

ggsave(file.path(fig_dir, "Figure2_h2_barplot.pdf"),
       fig2, width = 6, height = 5)

cat("✓ Figure 2 saved: Figure2_h2_barplot.png/pdf\n")

# ============================================================
# FIGURE 3: LDSC Intercept QC
# ============================================================
fig3_data <- data.frame(
  Analysis  = factor(
    c("AD h²", "ADHD h²", "AD (in rg)", "ADHD (in rg)"),
    levels = c("AD h²", "ADHD h²", "AD (in rg)", "ADHD (in rg)")
  ),
  Intercept = c(1.0241, 1.0380, 1.1525, 1.0331),
  SE        = c(0.0111, 0.0088, 0.1426, 0.0092),
  Ratio     = c(0.1435, 0.0846, 0.8851, 0.0737),
  Status    = c("Good", "Good", "Flagged", "Good")
)

fig3 <- ggplot(fig3_data, aes(x = Analysis, y = Intercept)) +
  geom_hline(yintercept = 1.0, linetype = "dashed",
             color = "#2C5F7C", linewidth = 0.5) +
  geom_errorbar(aes(ymin = Intercept - SE, ymax = Intercept + SE),
                width = 0.2, color = "#A23B72", linewidth = 0.6) +
  geom_point(aes(color = Status), size = 5) +
  geom_text(aes(label = sprintf("%.3f", Intercept)),
            vjust = -1.8, size = 3.5, color = "#F18F01") +
  scale_color_manual(values = c("Good" = col_ad, "Flagged" = col_sig)) +
  labs(
    title    = "LDSC Intercept Quality Control",
    subtitle = "Values close to 1.0 indicate minimal confounding",
    x        = NULL,
    y        = "Intercept (SE)"
  ) +
  ylim(0.9, 1.25) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title       = element_text(face = "bold", size = 14),
    plot.subtitle    = element_text(color = "#21918C", size = 11),
    axis.text.x      = element_text(angle = 30, hjust = 1, size = 11),
    legend.position  = "bottom",
    legend.title     = element_blank(),
    panel.grid.minor = element_blank()
  )

ggsave(file.path(fig_dir, "Figure3_intercept_qc.png"),
       fig3, width = 7, height = 5, dpi = 300)

ggsave(file.path(fig_dir, "Figure3_intercept_qc.pdf"),
       fig3, width = 7, height = 5)

cat("✓ Figure 3 saved: Figure3_intercept_qc.png/pdf\n")

# ============================================================
# ÖZET
# ============================================================
cat("\n========================================\n")
cat("  Main Figures Generated\n")
cat("========================================\n")
cat("Output directory:", fig_dir, "\n\n")
cat("Files:\n")
print(list.files(fig_dir, full.names = FALSE))
cat("========================================\n")