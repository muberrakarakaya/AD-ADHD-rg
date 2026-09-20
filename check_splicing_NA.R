# ============================================================
# Splicing NA / FDR / Threshold Tanı
# ============================================================

library(data.table)
setwd("~/Desktop/alz-adhd-rg")
res_dir <- "02_twas/splicing/results"

ad_files   <- list.files(res_dir, pattern="^ad_splicing_chr[0-9]+\\.dat$",   full.names=TRUE)
adhd_files <- list.files(res_dir, pattern="^adhd_splicing_chr[0-9]+\\.dat$", full.names=TRUE)

read_twas <- function(files, label) {
  dt <- rbindlist(lapply(files, fread), fill=TRUE)
  cat("\n==========", label, "==========\n")
  cat("Toplam satır:", nrow(dt), "\n")

  # Sütunları normalize et
  if ("TWAS.P" %in% names(dt)) setnames(dt, "TWAS.P", "P", skip_absent=TRUE)

  # NA kontrolü
  cat("P sütunu NA sayısı:", sum(is.na(dt$P)), "\n")
  cat("P sütunu 0 sayısı:", sum(dt$P == 0, na.rm=TRUE), "\n")
  cat("P min (NA hariç):", min(dt$P, na.rm=TRUE), "\n")
  cat("P max (NA hariç):", max(dt$P, na.rm=TRUE), "\n")

  # Hazır FDR sütunu var mı?
  has_fdr_col <- "FDR" %in% names(dt)
  cat("Hazır FDR sütunu var mı?:", has_fdr_col, "\n")
  if (has_fdr_col) {
    cat("  Hazır FDR NA sayısı:", sum(is.na(dt$FDR)), "\n")
    cat("  Hazır FDR < 0.05 sayısı:", sum(dt$FDR < 0.05, na.rm=TRUE), "\n")
  }

  # Kendi FDR (NA'lı)
  dt[, FDR_self := p.adjust(P, method="fdr")]

  # NA'sız FDR: NA'ları çıkar, FDR hesapla, sonra geri birleştir
  dt[, FDR_self_nona := NA_real_]
  ok <- !is.na(dt$P)
  dt$FDR_self_nona[ok] <- p.adjust(dt$P[ok], method="fdr")

  # Karşılaştırma
  cat("\n--- FDR karşılaştırma (FDR<0.05 benzersiz gen) ---\n")
  cat("Kendi FDR (NA dahil)     :", uniqueN(dt[!is.na(FDR_self) & FDR_self<0.05, ID]), "\n")
  cat("Kendi FDR (NA hariç)     :", uniqueN(dt[!is.na(FDR_self_nona) & FDR_self_nona<0.05, ID]), "\n")
  if (has_fdr_col) {
    cat("Hazır FDR (dosyadan)     :", uniqueN(dt[!is.na(FDR) & FDR<0.05, ID]), "\n")
  }

  # Farklı eşikler
  cat("\n--- Farklı eşikler (ID bazında) ---\n")
  for (thr in c(0.05, 0.1, 0.2, 0.25, 0.3)) {
    cat(sprintf("P < %.2f : %d gen\n",
        thr, uniqueN(dt[!is.na(P) & P < thr, ID])))
  }

  dt
}

ad_spl   <- read_twas(ad_files,   "Alzheimer Splicing")
adhd_spl <- read_twas(adhd_files, "ADHD Splicing")

# Ortak gen (kendi FDR NA hariç ile)
cat("\n========== ORTAK GEN (NA hariç FDR<0.05) ==========\n")
a <- unique(ad_spl[!is.na(FDR_self_nona) & FDR_self_nona<0.05, ID])
b <- unique(adhd_spl[!is.na(FDR_self_nona) & FDR_self_nona<0.05, ID])
cat("AD:", length(a), "| ADHD:", length(b), "| Ortak:", length(intersect(a,b)), "\n")
cat("Ortak genler:", paste(intersect(a,b), collapse=", "), "\n")

# Ortak gen (hazır FDR ile, varsa)
if ("FDR" %in% names(ad_spl) & "FDR" %in% names(adhd_spl)) {
  cat("\n========== ORTAK GEN (HAZIR FDR<0.05) ==========\n")
  a2 <- unique(ad_spl[!is.na(FDR) & FDR<0.05, ID])
  b2 <- unique(adhd_spl[!is.na(FDR) & FDR<0.05, ID])
  cat("AD:", length(a2), "| ADHD:", length(b2), "| Ortak:", length(intersect(a2,b2)), "\n")
  cat("Ortak genler:", paste(intersect(a2,b2), collapse=", "), "\n")
}
