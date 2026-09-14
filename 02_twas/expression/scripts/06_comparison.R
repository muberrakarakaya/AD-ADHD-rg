#!/usr/bin/env Rscript
# ============================================================
# 06_comparison.R
# Purpose: AD vs ADHD comparison (Venn, scatter, bar, UpSet)
# ============================================================

library(data.table)
library(ggplot2)
library(ggrepel)
library(ggVennDiagram)

TWAS_DIR <- "~/Desktop/alz-adhd-rg/02_twas/expression"
fig_dir  <- file.path(TWAS_DIR, "figures/main")

# --- Load ---
ad_twas   <- fread(file.path(TWAS_DIR, "results/ad_twas_all_combined.txt"))[!is.na(TWAS.P)]
adhd_twas <- fread(file.path(TWAS_DIR, "results/adhd_twas_all_combined.txt"))[!is.na(TWAS.P)]

ad_sig   <- ad_twas[FDR < 0.05, ID]
adhd_sig <- adhd_twas[FDR < 0.05, ID]

# --- Summary ---
cat("===== Comparison =====\n")
cat("AD significant:  ", length(ad_sig), "\n")
cat("ADHD significant:", length(adhd_sig), "\n")
cat("Overlap:         ", length(intersect(ad_sig, adhd_sig)), "\n")
cat("AD only:         ", length(setdiff(ad_sig, adhd_sig)), "\n")
cat("ADHD only:       ", length(setdiff(adhd_sig, ad_sig)), "\n")

common_sig <- intersect(ad_sig, adhd_sig)
if (length(common_sig) > 0) {
  cat("\nCommon genes:", paste(common_sig, collapse = ", "), "\n")
}

# ============================================================
# Venn
# ============================================================
venn_list <- list("AD" = ad_sig, "ADHD" = adhd_sig)

p_venn <- ggVennDiagram(venn_list, label_alpha = 0, label = "count",
                        label_size = 7, set_size = 6,
                        set_color = c("#4A7C9E", "#B85C38")) +
  scale_fill_gradient(low = "white", high = "#C7524B") +
  scale_x_continuous(expand = expansion(mult = 0.2)) +
  labs(title = "TWAS Significant Genes (FDR < 0.05)") +
  theme(plot.title = element_text(face = "bold", size = 16, hjust = 0.5))

ggsave(file.path(fig_dir, "venn_AD_ADHD.png"), p_venn, width = 8, height = 6, dpi = 300)
ggsave(file.path(fig_dir, "venn_AD_ADHD.pdf"), p_venn, width = 8, height = 6)
cat("✓ Venn saved\n")

# ============================================================
# Scatter
# ============================================================
common_genes <- intersect(ad_twas$ID, adhd_twas$ID)
merged <- merge(
  ad_twas[ID %in% common_genes, .(ID, Z_AD = TWAS.Z, P_AD = TWAS.P)],
  adhd_twas[ID %in% common_genes, .(ID, Z_ADHD = TWAS.Z, P_ADHD = TWAS.P)],
  by = "ID")

cor_test <- cor.test(merged$Z_AD, merged$Z_ADHD)
cat("Pearson r:", round(cor_test$estimate, 3),
    "(p =", format(cor_test$p.value, digits = 3), ")\n")

merged_sig <- merged[P_AD < 0.05 | P_ADHD < 0.05]
merged_sig[, category := ifelse(P_AD < 0.05 & P_ADHD < 0.05, "Both",
                          ifelse(P_AD < 0.05, "AD only", "ADHD only"))]

p_scatter <- ggplot(merged, aes(x = Z_AD, y = Z_ADHD)) +
  geom_point(alpha = 0.15, size = 0.8, color = "gray60") +
  geom_hline(yintercept = 0, linetype = "dotted", color = "gray40") +
  geom_vline(xintercept = 0, linetype = "dotted", color = "gray40") +
  geom_smooth(method = "lm", se = TRUE, color = "#C7524B",
              fill = "#C7524B", alpha = 0.15, linewidth = 0.8) +
  geom_point(data = merged_sig, aes(color = category), size = 2.5, alpha = 0.9) +
  geom_text_repel(data = merged_sig[order(pmin(P_AD, P_ADHD))][1:10],
                  aes(label = ID), size = 2.8, fontface = "bold",
                  box.padding = 0.3, max.overlaps = 15) +
  scale_color_manual(values = c("Both" = "#7B4B94",
                                "AD only" = "#4A7C9E",
                                "ADHD only" = "#B85C38"), name = NULL) +
  labs(title = "TWAS Z-score Comparison: AD vs ADHD",
       subtitle = paste0(nrow(merged), " common genes | Pearson r = ",
                         round(cor_test$estimate, 3),
                         " (p = ", format(cor_test$p.value, digits = 3), ")"),
       x = "AD TWAS Z-score", y = "ADHD TWAS Z-score") +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "bottom")

ggsave(file.path(fig_dir, "scatter_Z_AD_vs_ADHD.png"), p_scatter, width = 9, height = 8, dpi = 300)
ggsave(file.path(fig_dir, "scatter_Z_AD_vs_ADHD.pdf"), p_scatter, width = 9, height = 8)
cat("✓ Scatter saved\n")

# ============================================================
# Bar chart
# ============================================================
bar_data <- data.frame(
  Category = factor(c("AD only", "ADHD only", "Both"),
                    levels = c("AD only", "ADHD only", "Both")),
  Count = c(length(setdiff(ad_sig, adhd_sig)),
            length(setdiff(adhd_sig, ad_sig)),
            length(intersect(ad_sig, adhd_sig))))

p_bar <- ggplot(bar_data, aes(x = Category, y = Count, fill = Category)) +
  geom_bar(stat = "identity", width = 0.6, color = "gray30", linewidth = 0.3) +
  geom_text(aes(label = Count), vjust = -0.5, size = 6, fontface = "bold") +
  scale_fill_manual(values = c("AD only" = "#4A7C9E",
                               "ADHD only" = "#B85C38",
                               "Both" = "#7B4B94")) +
  labs(title = "TWAS Significant Genes (FDR < 0.05)",
       subtitle = "AD vs ADHD — overlap",
       x = NULL, y = "Number of genes") +
  ylim(0, max(bar_data$Count) * 1.15) +
  theme_minimal(base_size = 14) +
  theme(plot.title = element_text(face = "bold", hjust = 0.5),
        legend.position = "none")

ggsave(file.path(fig_dir, "bar_overlap_AD_ADHD.png"), p_bar, width = 8, height = 6, dpi = 300)
ggsave(file.path(fig_dir, "bar_overlap_AD_ADHD.pdf"), p_bar, width = 8, height = 6)
cat("✓ Bar chart saved\n")

cat("\n✓ Comparison complete\n")
