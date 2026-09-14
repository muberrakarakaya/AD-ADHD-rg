#!/usr/bin/env Rscript
# ============================================================
# 06_comparison.R
# Purpose: AD vs ADHD splicing comparison (gene + cluster level)
# ============================================================

library(data.table)
library(ggplot2)
library(ggrepel)
library(ggVennDiagram)

TWAS_DIR <- "~/Desktop/alz-adhd-rg/02_twas/splicing"
fig_dir  <- file.path(TWAS_DIR, "figures/main")

ad_twas   <- fread(file.path(TWAS_DIR, "results/ad_splicing_all_combined.txt"))[!is.na(TWAS.P)]
adhd_twas <- fread(file.path(TWAS_DIR, "results/adhd_splicing_all_combined.txt"))[!is.na(TWAS.P)]

# ============================================================
# GENE-LEVEL comparison
# ============================================================
ad_sig   <- unique(ad_twas[FDR < 0.05, ID])
adhd_sig <- unique(adhd_twas[FDR < 0.05, ID])

cat("===== Splicing Comparison (gene-level) =====\n")
cat("AD significant genes:   ", length(ad_sig), "\n")
cat("ADHD significant genes: ", length(adhd_sig), "\n")
cat("Overlap:                ", length(intersect(ad_sig, adhd_sig)), "\n")
cat("AD only:                ", length(setdiff(ad_sig, adhd_sig)), "\n")
cat("ADHD only:              ", length(setdiff(adhd_sig, ad_sig)), "\n")

common_sig <- intersect(ad_sig, adhd_sig)
if (length(common_sig) > 0) {
  cat("\nCommon genes:", paste(common_sig, collapse = ", "), "\n")
}

# --- Venn ---
venn_list <- list("AD" = ad_sig, "ADHD" = adhd_sig)

p_venn <- ggVennDiagram(venn_list, label_alpha = 0, label = "count",
                        label_size = 7, set_size = 6,
                        set_color = c("#4A7C9E", "#B85C38")) +
  scale_fill_gradient(low = "white", high = "#C7524B") +
  scale_x_continuous(expand = expansion(mult = 0.2)) +
  labs(title = "TWAS Splicing Significant Genes (FDR < 0.05)") +
  theme(plot.title = element_text(face = "bold", size = 15, hjust = 0.5))

ggsave(file.path(fig_dir, "venn_AD_ADHD_splicing.png"),
       p_venn, width = 8, height = 6, dpi = 300)
ggsave(file.path(fig_dir, "venn_AD_ADHD_splicing.pdf"),
       p_venn, width = 8, height = 6)
cat("Venn saved\n")

# ============================================================
# CLUSTER-LEVEL scatter (unique key = cluster ID)
# ============================================================
ad_twas[, cluster_id := basename(FILE)]
adhd_twas[, cluster_id := basename(FILE)]

# Aynı cluster iki dosyada varsa unique yap
ad_twas_u   <- ad_twas[!duplicated(cluster_id)]
adhd_twas_u <- adhd_twas[!duplicated(cluster_id)]

common_clusters <- intersect(ad_twas_u$cluster_id, adhd_twas_u$cluster_id)
cat("\nCommon clusters:", length(common_clusters), "\n")

merged <- merge(
  ad_twas_u[cluster_id %in% common_clusters, .(cluster_id, ID, Z_AD = TWAS.Z, P_AD = TWAS.P)],
  adhd_twas_u[cluster_id %in% common_clusters, .(cluster_id, ID, Z_ADHD = TWAS.Z, P_ADHD = TWAS.P)],
  by = "cluster_id"
)

cat("Merged rows:", nrow(merged), "\n")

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
  geom_point(data = merged_sig, aes(color = category),
             size = 2.5, alpha = 0.9) +
  geom_text_repel(data = merged_sig[order(pmin(P_AD, P_ADHD))][1:10],
                  aes(label = ID.x), size = 2.5, fontface = "bold",
                  box.padding = 0.3, max.overlaps = 15) +
  scale_color_manual(values = c("Both" = "#7B4B94",
                                "AD only" = "#4A7C9E",
                                "ADHD only" = "#B85C38"), name = NULL) +
  labs(title = "Splicing TWAS Z-score: AD vs ADHD",
       subtitle = paste0(nrow(merged), " common clusters | Pearson r = ",
                         round(cor_test$estimate, 3),
                         " (p = ", format(cor_test$p.value, digits = 3), ")"),
       x = "AD Splicing Z-score", y = "ADHD Splicing Z-score") +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "bottom")

ggsave(file.path(fig_dir, "scatter_Z_AD_vs_ADHD_splicing.png"),
       p_scatter, width = 9, height = 8, dpi = 300)
ggsave(file.path(fig_dir, "scatter_Z_AD_vs_ADHD_splicing.pdf"),
       p_scatter, width = 9, height = 8)
cat("Scatter saved\n")

cat("\nSplicing comparison complete\n")
