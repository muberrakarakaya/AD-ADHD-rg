# ============================================================
# Splicing TWAS — Yayın kalitesinde figürler
# 1) Venn (gen + cluster)
# 2) Scatter (AD vs ADHD Z-score, cluster bazlı)
# ============================================================

library(data.table)
library(ggplot2)
library(ggrepel)
library(VennDiagram)
library(grid)
library(scales)
library(patchwork)

setwd("~/Desktop/alz-adhd-rg")

res_dir  <- "02_twas/splicing/results"
fig_dir  <- "02_twas/splicing/figures/main"
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)

# ------------------------------------------------------------
# 1. Veri yükle
# ------------------------------------------------------------
ad_files   <- list.files(res_dir, "^ad_splicing_chr[0-9]+\\.dat$",   full.names = TRUE)
adhd_files <- list.files(res_dir, "^adhd_splicing_chr[0-9]+\\.dat$", full.names = TRUE)

ad   <- rbindlist(lapply(ad_files,   fread), fill = TRUE)
adhd <- rbindlist(lapply(adhd_files, fread), fill = TRUE)

# FDR (tüm genomda tek seferde)
ad[,  FDR := p.adjust(TWAS.P, method = "fdr")]
adhd[, FDR := p.adjust(TWAS.P, method = "fdr")]

cat("AD satır:", nrow(ad), "| ADHD satır:", nrow(adhd), "\n")

# ------------------------------------------------------------
# 2. VENN — cluster bazlı ve gen bazlı
# ------------------------------------------------------------
make_venn <- function(setA, setB, labelA, labelB, title, file_base, colors = c("#3B6FB6","#D7263D")) {
  v <- venn.diagram(
    x = list(A = setA, B = setB),
    filename = NULL,
    fill = colors,
    alpha = 0.55,
    col = "white",
    lwd = 2,
    cex = 1.8,
    fontfamily = "sans",
    cat.cex = 1.8,
    cat.fontfamily = "sans",
    cat.col = colors,
    cat.default.pos = "outer",
    cat.pos = c(-25, 25),
    cat.dist = c(0.06, 0.06),
    main = title,
    main.cex = 1.6,
    main.fontfamily = "sans",
    main.pos = c(0.5, 1.02)
  )
  # PDF
  pdf(paste0(file_base, ".pdf"), width = 7, height = 7)
  grid.newpage(); grid.draw(v); dev.off()
  # PNG 300 dpi
  png(paste0(file_base, ".png"), width = 7, height = 7, units = "in", res = 300)
  grid.newpage(); grid.draw(v); dev.off()
  cat("Kaydedildi:", file_base, "\n")
}

# --- 2a. Cluster bazlı Venn ---
ad_clu   <- unique(ad[FDR < 0.05, FILE])
adhd_clu <- unique(adhd[FDR < 0.05, FILE])
make_venn(
  ad_clu, adhd_clu, "AD", "ADHD",
  "Splicing TWAS — significant clusters (FDR < 0.05)",
  file.path(fig_dir, "venn_AD_ADHD_splicing_clusters")
)

# --- 2b. Gen bazlı Venn ---
ad_g   <- unique(ad[FDR < 0.05, ID])
adhd_g <- unique(adhd[FDR < 0.05, ID])
make_venn(
  ad_g, adhd_g, "AD", "ADHD",
  "Splicing TWAS — significant genes (FDR < 0.05)",
  file.path(fig_dir, "venn_AD_ADHD_splicing_genes")
)

# ------------------------------------------------------------
# 3. SCATTER — cluster bazlı Z-skorları
# ------------------------------------------------------------
# Her cluster için en iyi (min P) satırı al
ad_best   <- ad[  , .SD[which.min(TWAS.P)], by = FILE]
adhd_best <- adhd[, .SD[which.min(TWAS.P)], by = FILE]

# Cluster'ın gen sembolünü de al
ad_best[,   gene := ID]
adhd_best[, gene := ID]

# Birleştir (inner join: her iki hastalıkta da test edilmiş cluster'lar)
merged <- merge(
  ad_best[,   .(FILE, gene_AD = gene,   Z_AD = TWAS.Z,   P_AD = TWAS.P,   FDR_AD = FDR)],
  adhd_best[, .(FILE, gene_ADHD = gene, Z_ADHD = TWAS.Z, P_ADHD = TWAS.P, FDR_ADHD = FDR)],
  by = "FILE"
)

# Anlamlılık kategorisi
merged[, sig := fifelse(
  FDR_AD < 0.05 & FDR_ADHD < 0.05, "Both",
  fifelse(FDR_AD < 0.05, "AD only",
  fifelse(FDR_ADHD < 0.05, "ADHD only", "NS"))
)]
merged[, sig := factor(sig, levels = c("Both","AD only","ADHD only","NS"))]

# Etiket: sadece "Both" + top |Z| olanlar
label_dt <- merged[sig == "Both"]
if (nrow(label_dt) > 0) {
  label_dt[, absZ := abs(Z_AD) + abs(Z_ADHD)]
  label_dt <- label_dt[order(-absZ)][1:min(15, .N)]
}

# Korelasyon
r_val <- cor(merged$Z_AD, merged$Z_ADHD, method = "pearson", use = "complete.obs")
r_txt <- sprintf("Pearson r = %.3f", r_val)

# Renkler
cols <- c("Both" = "#7B2CBF", "AD only" = "#3B6FB6", "ADHD only" = "#D7263D", "NS" = "grey80")
sizes <- c("Both" = 2.2, "AD only" = 1.6, "ADHD only" = 1.6, "NS" = 1.0)
alphas <- c("Both" = 0.95, "AD only" = 0.75, "ADHD only" = 0.75, "NS" = 0.35)

p_scatter <- ggplot(merged, aes(x = Z_AD, y = Z_ADHD)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey55", linewidth = 0.3) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey55", linewidth = 0.3) +
  geom_point(aes(color = sig, size = sig, alpha = sig)) +
  scale_color_manual(values = cols, name = NULL) +
  scale_size_manual(values = sizes, name = NULL) +
  scale_alpha_manual(values = alphas, name = NULL, guide = "none") +
  geom_text_repel(
    data = label_dt,
    aes(label = gene_AD),
    size = 3.3, family = "sans",
    box.padding = 0.4, point.padding = 0.3,
    max.overlaps = 30, min.segment.length = 0,
    segment.color = "grey40", segment.size = 0.3,
    color = "black"
  ) +
  annotate("text", x = min(merged$Z_AD, na.rm = TRUE), y = max(merged$Z_ADHD, na.rm = TRUE),
           label = r_txt, hjust = 0, vjust = 1, size = 4.5, family = "sans") +
  labs(
    x = expression(italic(Z)[AD]~"(splicing TWAS)"),
    y = expression(italic(Z)[ADHD]~"(splicing TWAS)"),
    title = "Splicing TWAS Z-scores: AD vs ADHD",
    subtitle = sprintf("n = %d clusters | Significant: AD = %d, ADHD = %d, Both = %d",
                       nrow(merged),
                       sum(merged$sig == "AD only"),
                       sum(merged$sig == "ADHD only"),
                       sum(merged$sig == "Both"))
  ) +
  theme_classic(base_size = 13) +
  theme(
    plot.title    = element_text(face = "bold", size = 15, hjust = 0),
    plot.subtitle = element_text(size = 11, color = "grey30", hjust = 0),
    legend.position = c(0.02, 0.02),
    legend.justification = c(0, 0),
    legend.background = element_rect(fill = alpha("white", 0.8), color = NA),
    legend.key = element_blank(),
    axis.title = element_text(size = 12),
    panel.grid.minor = element_blank()
  ) +
  guides(color = guide_legend(override.aes = list(size = c(3, 2.5, 2.5, 1.5))))

ggsave(file.path(fig_dir, "scatter_Z_AD_vs_ADHD_splicing.pdf"), p_scatter,
       width = 7.5, height = 7, dpi = 300)
ggsave(file.path(fig_dir, "scatter_Z_AD_vs_ADHD_splicing.png"), p_scatter,
       width = 7.5, height = 7, dpi = 300)

cat("Kaydedildi: scatter_Z_AD_vs_ADHD_splicing.pdf/png\n")

# ------------------------------------------------------------
# 4. Özet CSV
# ------------------------------------------------------------
fwrite(merged[, .(FILE, gene_AD, gene_ADHD, Z_AD, Z_ADHD, P_AD, P_ADHD, FDR_AD, FDR_ADHD, sig)],
       file.path(fig_dir, "scatter_data_AD_vs_ADHD_splicing.csv"))

cat("\n=== ÖZET ===\n")
cat("Toplam ortak cluster:", nrow(merged), "\n")
cat("Her iki hastalıkta anlamlı (Both):", sum(merged$sig == "Both"), "\n")
cat("Sadece AD:", sum(merged$sig == "AD only"), "\n")
cat("Sadece ADHD:", sum(merged$sig == "ADHD only"), "\n")
cat("Korelasyon r:", round(r_val, 4), "\n")
