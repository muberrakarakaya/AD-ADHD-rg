# ============================================================
# TWAS Splicing Doğrulama — alz-adhd-rg (DÜZELTİLMİŞ)
# ============================================================

library(data.table)

setwd("~/Desktop/alz-adhd-rg")

res_dir <- "02_twas/splicing/results"

# ------------------------------------------------------------
# 1. Dosyaları bul
# ------------------------------------------------------------
ad_files   <- list.files(res_dir, pattern = "^ad_splicing_chr[0-9]+\\.dat$",   full.names = TRUE)
adhd_files <- list.files(res_dir, pattern = "^adhd_splicing_chr[0-9]+\\.dat$", full.names = TRUE)

cat("Alzheimer splicing dosya sayısı:", length(ad_files), "\n")
cat("ADHD splicing dosya sayısı:", length(adhd_files), "\n\n")
cat("AD dosyaları:\n"); print(basename(ad_files))
cat("\nADHD dosyaları:\n"); print(basename(adhd_files))
cat("\n")

# ------------------------------------------------------------
# 2. Fonksiyon: oku, ID'den gen çıkar, FDR (tüm genomda)
# ------------------------------------------------------------
read_twas <- function(files, label) {
  if (length(files) == 0) { cat("--- ", label, ": DOSYA YOK ---\n"); return(NULL) }
  dt <- rbindlist(lapply(files, fread), fill = TRUE)
  cat("\n---", label, "---\n")
  cat("Satır:", nrow(dt), "\n")
  cat("Sütunlar:", paste(names(dt), collapse = ", "), "\n")

  pcol <- intersect(c("TWAS.P","TWAS.P.1","P","p"), names(dt))
  pcol <- if (length(pcol) > 0) pcol[1] else grep("TWAS.*P|^P$", names(dt), ignore.case=TRUE, value=TRUE)[1]
  if (is.na(pcol)) stop("P sütunu yok: ", label)
  setnames(dt, pcol, "TWAS.P", skip_absent = TRUE)

  if (!"ID" %in% names(dt)) stop("ID sütunu yok: ", label)

  # ID formatını gör
  cat("İlk 3 ID:", paste(head(dt$ID, 3), collapse = " | "), "\n")

  # Gen sembolünü ID'den çıkar (ilk : veya ; öncesi)
  dt[, gene := sub("[:;].*$", "", ID)]

  # FDR: tüm genomda TEK SEFERDE
  dt[, FDR   := p.adjust(TWAS.P, method = "fdr")]
  dt[, sig   := FDR < 0.05]

  cat("FDR<0.05 satır:", sum(dt$sig), "\n")
  cat("Benzersiz gen (FDR<0.05):", uniqueN(dt[sig == TRUE, gene]), "\n")
  dt
}

ad_spl   <- read_twas(ad_files,   "Alzheimer Splicing")
adhd_spl <- read_twas(adhd_files, "ADHD Splicing")

# ------------------------------------------------------------
# 3. Ortak genler
# ------------------------------------------------------------
if (!is.null(ad_spl) && !is.null(adhd_spl)) {
  ad_sig   <- unique(ad_spl[sig == TRUE, gene])
  adhd_sig <- unique(adhd_spl[sig == TRUE, gene])

  common <- intersect(ad_sig, adhd_sig)

  cat("\n=============== SPLICING ÖZET ===============\n")
  cat("Alzheimer anlamlı gen:", length(ad_sig), "\n")
  cat("ADHD anlamlı gen:", length(adhd_sig), "\n")
  cat("Ortak gen:", length(common), "\n")
  if (length(common) > 0) cat("Ortak:", paste(common, collapse = ", "), "\n")

  # CSV olarak kaydet
  fwrite(data.table(
    Set     = c("Alzheimer","ADHD","Ortak"),
    N_genes = c(length(ad_sig), length(adhd_sig), length(common))
  ), "TWAS_splicing_summary_FIXED.csv")

  # Venn
  if (requireNamespace("VennDiagram", quietly = TRUE)) {
    library(VennDiagram)
    v <- venn.diagram(
      x = list(Alzheimer = ad_sig, ADHD = adhd_sig),
      filename = NULL,
      fill = c("#4A6FE3","#E63946"), alpha = 0.5,
      cex = 1.5, cat.cex = 1.5, cat.col = c("#4A6FE3","#E63946"),
      main = "TWAS Splicing: FDR<0.05"
    )
    pdf("TWAS_splicing_venn_FIXED.pdf", width = 8, height = 8)
    grid::grid.draw(v); dev.off()
    png("TWAS_splicing_venn_FIXED.png", width = 800, height = 800, res = 100)
    grid::grid.draw(v); dev.off()
    cat("Venn kaydedildi: TWAS_splicing_venn_FIXED.png\n")
  }
}
