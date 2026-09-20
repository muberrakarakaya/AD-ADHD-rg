# ============================================================
# Expression TWAS — Yayın kalitesinde figürler
# ============================================================

library(data.table)
library(ggplot2)
library(ggrepel)
library(VennDiagram)
library(grid)

setwd("~/Desktop/alz-adhd-rg")

res_dir <- "02_twas/expression/results"
fig_dir <- "02_twas/expression/figures/main"
dir.create(fig_dir, showWarnings = FALSE, recursive = TRUE)

# ------------------------------------------------------------
# 1. Veri yükle
# ------------------------------------------------------------
ad_files   <- list.files(res_dir, "^ad_twas_chr[0-9]+\\.dat$",   full.names = TRUE)
adhd_files <- list.files(res_dir, "^adhd_twas_chr[0-9]+\\.dat$", full.names = TRUE)

if (length(ad_files) == 0)   ad_files   <- list.files(res_dir, "^ad_",   full.names = TRUE, pattern = "\\.dat$")
if (length(adhd_files) == 0) adhd_files <- list.files(res_dir, "^adhd_", full.names = TRUE, pattern = "\\.dat$")

cat("AD dosya:", length(ad_files), "| ADHD dosya:", length(adhd_files), "\n")

ad   <- rbindlist(lapply(ad_files,   fread), fill = TRUE)
adhd <- rbindlist(lapply(adhd_files, fread), fill = TRUE)

cat("AD satır:", nrow(ad), "| ADHD satır:", nrow(adhd), "\n")

# FDR
ad[,  FDR := p.adjust(TWAS.P, method = "fdr")]
adhd[, FDR := p.adjust(TWAS.P, method = "fdr")]

# Gen sembolü
ad[,   gene := sub("[:;].*$", "", ID)]
adhd[, gene := sub("[:;].*$", "", ID)]

# ------------------------------------------------------------
# 2. VENN
# ------------------------------------------------------------
make_venn <- function(setA, setB, title, file_base, colors = c("#3B6FB6","#D7263D")) {
  v <- venn.diagram(
    x = list(AD = setA, ADHD = setB),
    filename = NULL,
    fill = colors, alpha = 0.55, col = "white", lwd = 2,
    cex = 1.8, fontfamily = "sans",
    cat.cex = 1.8, cat.fontfamily = "sans", cat.col = colors,
    cat.default.pos = "outer", cat.pos = c(-25, 25), cat.dist = c(0.06, 0.06),
    main = title, main.cex = 1.6, main.fontfamily = "sans",
    main.pos = c(0.5, 1.02)
  )
  pdf(paste0(file_base, ".pdf"), width = 7, height = 7)
  grid.newpage(); grid.draw(v); dev.off()
  png(paste0(file_base, ".png"), width = 7, height = 7, units = "in", res = 300)
  grid.newpage(); grid.draw(v); dev.off()
  cat("Kaydedildi:", file_base, "\n")
}

ad_g   <- unique(ad[FDR < 0.05, gene])
adhd_g <- unique(adhd[FDR < 0.05, gene])

make_venn(
  ad_g, adhd_g,
  "Expression TWAS — significant genes (FDR < 0.05)",
  file.path(fig_dir, "venn_AD_ADHD_expression")
)

# ------------------------------------------------------------
# 3. SCATTER (gen bazlı)
# ------------------------------------------------------------
ad_best   <- ad[  , .SD[which.min(TWAS.P)], by = gene]
adhd_best <- adhd[, .SD[which.min(TWAS.P)], by = gene]

merged <- merge(
  ad_best[,   .(gene, Z_AD = TWAS.Z,   P_AD = TWAS.P,   FDR_AD = FDR)],
  adhd_best[, .(gene, Z_ADHD = TWAS.Z, P_ADHD = TWAS.P, FDR_ADHD = FDR)],
  by = "gene"
)

merged[, sig := fifelse(
  FDR_AD < 0.05 & FDR_ADHD < 0.05, "Both",
  fifelse(FDR_AD < 0.05, "AD only",
  fifelse(FDR_ADHD < 0.05, "ADHD only", "NS"))
)]
merged[, sig := factor(sig, levels = c("Both","AD only","ADHD only","NS"))]

label_dt <- merged[sig == "Both"]
if (nrow(label_dt) > 0) {
  label_dt[, absZ := abs(Z_AD) + abs(Z_ADHD)]
  label_dt <- label_dt[order(-absZ)][1:min(15, .N)]
} else {
  # Both yoksa top |Z| olanları etiketle
  label_dt <- merged[order(-(abs(Z_AD) + abs(Z_ADHD)))][1:min(15, .N)]
}

r_val <- cor(merged$Z_AD, merged$Z_ADHD, method = "pearson", use = "complete.obs")
r_txt <- sprintf("Pearson r = %.3f", r_val)

cols  <- c("Both"="#7B2CBF","AD only"="#3B6FB6","ADHD only"="#D7263D","NS"="grey80")
sizes <- c("Both"=2.2,"AD only"=1.6,"ADHD only"=1.6,"NS"=1.0)
alphas<- c("Both"=0.95,"AD only"=0.75,"ADHD only"=0.75,"NS"=0.35)

p_scatter <- ggplot(merged, aes(x = Z_AD, y = Z_ADHD)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey55", linewidth = 0.3) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey55", linewidth = 0.3) +
  geom_point(aes(color = sig, size = sig, alpha = sig)) +
  scale_color_manual(values = cols, name = NULL) +
  scale_size_manual(values = sizes, name = NULL) +
  scale_alpha_manual(values = alphas, name = NULL, guide = "none") +
  geom_text_repel(
    data = label_dt,
    aes(label = gene),
    size = 3.3, family = "sans",
    box.padding = 0.4, point.padding = 0.3,
    max.overlaps = 30, min.segment.length = 0,
    segment.color = "grey40", segment.size = 0.3,
    color = "black"
  ) +
  annotate("text",
           x = min(merged$Z_AD, na.rm = TRUE), y = max(merged$Z_ADHD, na.rm = TRUE),
           label = r_txt, hjust = 0, vjust = 1, size = 4.5, family = "sans") +
  labs(
    x = expression(italic(Z)[AD]~"(expression TWAS)"),
    y = expression(italic(Z)[ADHD]~"(expression TWAS)"),
    title = "Expression TWAS Z-scores: AD vs ADHD",
    subtitle = sprintf("n = %d genes | Significant: AD = %d, ADHD = %d, Both = %d",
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

ggsave(file.path(fig_dir, "scatter_Z_AD_vs_ADHD_expression.pdf"), p_scatter,
       width = 7.5, height = 7, dpi = 300)
ggsave(file.path(fig_dir, "scatter_Z_AD_vs_ADHD_expression.png"), p_scatter,
       width = 7.5, height = 7, dpi = 300)

cat("Kaydedildi: scatter_Z_AD_vs_ADHD_expression.pdf/png\n")

# ------------------------------------------------------------
# 4. Özet
# ------------------------------------------------------------
cat("\n=== ÖZET ===\n")
cat("AD anlamlı gen:", length(ad_g), "\n")
cat("ADHD anlamlı gen:", length(adhd_g), "\n")
cat("Ortak gen:", length(intersect(ad_g, adhd_g)), "\n")
if (length(intersect(ad_g, adhd_g)) > 0) {
  cat("Ortak genler:", paste(intersect(ad_g, adhd_g), collapse = ", "), "\n")
}
cat("Ortak test edilen gen:", nrow(merged), "\n")
cat("Korelasyon r:", round(r_val, 4), "\n")

fwrite(merged[, .(gene, Z_AD, Z_ADHD, P_AD, P_ADHD, FDR_AD, FDR_ADHD, sig)],
       file.path(fig_dir, "scatter_data_AD_vs_ADHD_expression.csv"))
