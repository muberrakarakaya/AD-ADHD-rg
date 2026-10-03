# 02_run_enrichment.R (v2)
# GO + KEGG enrichment — save both FDR and nominal results

suppressPackageStartupMessages({
  library(clusterProfiler)
  library(org.Hs.eg.db)
  library(data.table)
})

REPO <- path.expand("~/Desktop/alz-adhd-rg")
GO_DIR <- file.path(REPO, "07_go_kegg")
setwd(GO_DIR)

load_entrez <- function(file) {
  genes <- readLines(file)
  genes <- genes[genes != "" & !is.na(genes)]
  ids <- suppressWarnings(
    bitr(genes, fromType = "SYMBOL", toType = "ENTREZID",
         OrgDb = org.Hs.eg.db, drop = TRUE)
  )
  cat(sprintf("  %d symbols -> %d Entrez IDs\n", length(genes), nrow(ids)))
  unique(ids$ENTREZID)
}

cat("=== AD genes ===\n")
ad_entrez <- load_entrez("data/AD_genes.txt")
cat("\n=== ADHD genes ===\n")
adhd_entrez <- load_entrez("data/ADHD_genes.txt")

# Relaxed thresholds — capture BOTH FDR and nominal
run_go <- function(entrez, name) {
  cat(sprintf("\n=== GO enrichment: %s ===\n", name))
  for (ont in c("BP", "MF", "CC")) {
    ego <- tryCatch(
      enrichGO(gene = entrez, OrgDb = org.Hs.eg.db,
               keyType = "ENTREZID", ont = ont,
               pAdjustMethod = "BH",
               pvalueCutoff = 0.10,      # relaxed
               qvalueCutoff = 1.0,       # capture all, filter later
               readable = TRUE),
      error = function(e) { cat("  ERROR:", e$message, "\n"); NULL }
    )
    if (!is.null(ego) && nrow(ego@result) > 0) {
      out <- as.data.table(ego@result)
      fdr_sig     <- sum(out$p.adjust < 0.05)
      nominal_sig <- sum(out$pvalue   < 0.05)
      cat(sprintf("  GO-%s: %d total | %d nominal | %d FDR<0.05\n",
                  ont, nrow(out), nominal_sig, fdr_sig))
      fwrite(out, sprintf("results/tables/%s_GO_%s.csv", name, ont))
    } else {
      cat(sprintf("  GO-%s: no terms at all\n", ont))
    }
  }
}

run_go(ad_entrez, "AD")
run_go(adhd_entrez, "ADHD")

run_kegg <- function(entrez, name) {
  cat(sprintf("\n=== KEGG enrichment: %s ===\n", name))
  kk <- tryCatch(
    enrichKEGG(gene = entrez, organism = "hsa",
               pvalueCutoff = 0.10, pAdjustMethod = "BH"),
    error = function(e) { cat("  ERROR:", e$message, "\n"); NULL }
  )
  if (!is.null(kk) && nrow(kk@result) > 0) {
    kk <- setReadable(kk, OrgDb = org.Hs.eg.db, keyType = "ENTREZID")
    out <- as.data.table(kk@result)
    fdr_sig     <- sum(out$p.adjust < 0.05)
    nominal_sig <- sum(out$pvalue   < 0.05)
    cat(sprintf("  KEGG: %d total | %d nominal | %d FDR<0.05\n",
                nrow(out), nominal_sig, fdr_sig))
    fwrite(out, sprintf("results/tables/%s_KEGG.csv", name))
  } else {
    cat("  KEGG: no pathways at all\n")
  }
}

run_kegg(ad_entrez, "AD")
run_kegg(adhd_entrez, "ADHD")

cat("\nOK: Enrichment complete (relaxed thresholds)\n")
