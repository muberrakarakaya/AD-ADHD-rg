# 03_figures.R (v2)
# Dot plots using nominal p<0.05 (more informative than FDR-only)

suppressPackageStartupMessages({
  library(clusterProfiler)
  library(org.Hs.eg.db)
  library(enrichplot)
  library(ggplot2)
  library(data.table)
})

REPO <- path.expand("~/Desktop/alz-adhd-rg")
GO_DIR <- file.path(REPO, "07_go_kegg")
setwd(GO_DIR)
dir.create("results/figures", showWarnings = FALSE, recursive = TRUE)

load_entrez <- function(file) {
  genes <- readLines(file)
  genes <- genes[genes != "" & !is.na(genes)]
  ids <- suppressWarnings(
    bitr(genes, fromType = "SYMBOL", toType = "ENTREZID",
         OrgDb = org.Hs.eg.db, drop = TRUE)
  )
  unique(ids$ENTREZID)
}

# --- GO dotplot (relaxed, nominal p < 0.05) ---
plot_go <- function(entrez, name, ont) {
  ego <- tryCatch(
    enrichGO(gene = entrez, OrgDb = org.Hs.eg.db,
             keyType = "ENTREZID", ont = ont,
             pAdjustMethod = "BH",
             pvalueCutoff = 0.10, qvalueCutoff = 1.0,
             readable = TRUE),
    error = function(e) NULL
  )
  if (is.null(ego) || nrow(ego@result) == 0) {
    cat(sprintf("  [SKIP] %s GO-%s: no terms\n", name, ont))
    return(invisible(NULL))
  }

  # Filter for plotting: nominal p < 0.05
  df <- as.data.table(ego@result)
  df_sig <- df[pvalue < 0.05]
  if (nrow(df_sig) == 0) {
    cat(sprintf("  [SKIP] %s GO-%s: no nominal p<0.05\n", name, ont))
    return(invisible(NULL))
  }

  # Use top 15 by p-value (only)
  df_top <- head(df_sig[order(pvalue)], 15)

  # Build plot manually for robustness
  df_top$Description <- factor(df_top$Description,
                                levels = rev(df_top$Description))
  df_top$Fold <- df_top$FoldEnrichment
  df_top$Count <- as.numeric(df_top$Count)

  p <- ggplot(df_top, aes(x = Fold, y = Description,
                           size = Count, color = pvalue)) +
    geom_point() +
    scale_color_gradient(low = "red", high = "blue") +
    labs(title = sprintf("%s — GO %s (nominal p<0.05, top 15)", name, ont),
         x = "Fold enrichment", y = NULL,
         color = "p-value", size = "Gene count") +
    theme_minimal(base_size = 11) +
    theme(axis.text.y = element_text(size = 9))

  fname <- sprintf("results/figures/%s_GO_%s_dotplot.png", name, ont)
  ggsave(fname, p, width = 10, height = 7, dpi = 300)
  cat(sprintf("  Saved: %s (%d terms)\n", basename(fname), nrow(df_top)))
}

# --- KEGG dotplot ---
plot_kegg <- function(entrez, name) {
  kk <- tryCatch(
    enrichKEGG(gene = entrez, organism = "hsa",
               pvalueCutoff = 0.10, pAdjustMethod = "BH"),
    error = function(e) NULL
  )
  if (is.null(kk) || nrow(kk@result) == 0) {
    cat(sprintf("  [SKIP] %s KEGG: no pathways\n", name))
    return(invisible(NULL))
  }

  kk <- setReadable(kk, OrgDb = org.Hs.eg.db, keyType = "ENTREZID")
  df <- as.data.table(kk@result)
  df_sig <- df[pvalue < 0.05]
  if (nrow(df_sig) == 0) {
    cat(sprintf("  [SKIP] %s KEGG: no nominal p<0.05\n", name))
    return(invisible(NULL))
  }

  df_top <- head(df_sig[order(pvalue)], 15)
  df_top$Description <- factor(df_top$Description,
                                levels = rev(df_top$Description))
  df_top$Count <- as.numeric(df_top$Count)

  p <- ggplot(df_top, aes(x = FoldEnrichment, y = Description,
                           size = Count, color = pvalue)) +
    geom_point() +
    scale_color_gradient(low = "red", high = "blue") +
    labs(title = sprintf("%s — KEGG (nominal p<0.05, top 15)", name),
         x = "Fold enrichment", y = NULL,
         color = "p-value", size = "Gene count") +
    theme_minimal(base_size = 11) +
    theme(axis.text.y = element_text(size = 9))

  fname <- sprintf("results/figures/%s_KEGG_dotplot.png", name)
  ggsave(fname, p, width = 10, height = 7, dpi = 300)
  cat(sprintf("  Saved: %s (%d pathways)\n", basename(fname), nrow(df_top)))
}

ad_entrez   <- load_entrez("data/AD_genes.txt")
adhd_entrez <- load_entrez("data/ADHD_genes.txt")

cat("\n=== AD figures ===\n")
plot_go(ad_entrez, "AD", "BP")
plot_go(ad_entrez, "AD", "MF")
plot_go(ad_entrez, "AD", "CC")
plot_kegg(ad_entrez, "AD")

cat("\n=== ADHD figures ===\n")
plot_go(adhd_entrez, "ADHD", "BP")
plot_go(adhd_entrez, "ADHD", "MF")
plot_go(adhd_entrez, "ADHD", "CC")
plot_kegg(adhd_entrez, "ADHD")

cat("\nOK: Figures complete (relaxed)\n")
