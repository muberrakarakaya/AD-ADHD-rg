# 02_clump_local.R
# LD clumping using local PLINK + LDREF

suppressPackageStartupMessages({
  library(data.table)
})

REPO <- path.expand("~/Desktop/alz-adhd-rg/03_mr")
LDREF <- path.expand("~/Desktop/alz-adhd-rg/00_common/references/LDREF")
PLINK <- "/usr/local/bin/plink"
setwd(REPO)

dir.create("data/plink", showWarnings = FALSE)

# --- Function: local LD clumping ---
run_clump <- function(inst_dt, trait_name) {
  cat(sprintf("\n=== Clumping %s ===\n", trait_name))

  # PLINK assoc format
  assoc <- inst_dt[, .(SNP, P)]
  assoc_file <- sprintf("data/plink/%s_assoc.txt", trait_name)
  fwrite(assoc, assoc_file, sep = "\t", col.names = TRUE)

  # Output prefix
  out_prefix <- sprintf("data/plink/%s_clump", trait_name)

  # Loop over chromosomes (LDREF is per-chromosome)
  clumped_all <- list()

  for (chr in 1:22) {
    bfile <- file.path(LDREF, as.character(chr))
    if (!file.exists(paste0(bfile, ".bed"))) next

    out_chr <- sprintf("%s_chr%d", out_prefix, chr)

    cmd <- sprintf(
      "%s --bfile %s --clump %s --clump-p1 5e-8 --clump-r2 0.001 --clump-kb 10000 --out %s --silent",
      PLINK, bfile, assoc_file, out_chr
    )
    system(cmd, ignore.stdout = TRUE, ignore.stderr = TRUE)

    clump_file <- paste0(out_chr, ".clumped")
    if (file.exists(clump_file)) {
      cl <- tryCatch(fread(clump_file, header = TRUE), error = function(e) NULL)
      if (!is.null(cl) && nrow(cl) > 0 && "SNP" %in% colnames(cl)) {
        clumped_all[[chr]] <- cl[, .(SNP)]
      }
    }
  }

  if (length(clumped_all) == 0) {
    cat("No clumped SNPs found\n")
    return(inst_dt[0])
  }

  clumped_snps <- unique(rbindlist(clumped_all)$SNP)
  cat(sprintf("%s after clumping: %d SNPs (from %d)\n",
              trait_name, length(clumped_snps), nrow(inst_dt)))

  inst_dt[SNP %in% clumped_snps]
}

# --- Load pre-clump instruments ---
ad_inst   <- fread("data/AD_instruments_preclump.tsv")
adhd_inst <- fread("data/ADHD_instruments_preclump.tsv")

cat(sprintf("AD pre-clump:   %d SNPs\n", nrow(ad_inst)))
cat(sprintf("ADHD pre-clump: %d SNPs\n", nrow(adhd_inst)))

# --- Clump ---
ad_clumped   <- run_clump(ad_inst,   "AD")
adhd_clumped <- run_clump(adhd_inst, "ADHD")

# --- Save ---
fwrite(ad_clumped,   "data/AD_instruments_clumped.tsv",   sep = "\t")
fwrite(adhd_clumped, "data/ADHD_instruments_clumped.tsv", sep = "\t")

cat("\n✅ Local PLINK clumping complete\n")
