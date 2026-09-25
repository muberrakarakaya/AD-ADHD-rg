#!/bin/bash
# ============================================================
# 02_run_pwas.sh
# Purpose: Run FUSION PWAS for AD + ADHD across 22 chromosomes
#          (02_run_fusion_ad.sh pattern, pQTL weights)
# ============================================================

set -e

# --- Yollar ---
TOOLS="$HOME/Desktop/01_Projeler/TWAS_Analizi/TWAS_ONLY"
FUSION_DIR="$TOOLS/fusion_twas"
LDREF_DIR="$TOOLS/LDREF/"

PWAS="$HOME/Desktop/alz-adhd-rg/05_pwas"
PQTL_DIR="$PWAS/data/pQTL_weights"
PQTL_POS="$PQTL_DIR/pQTL_weights.pos"

GWAS_AD="$HOME/Desktop/01_Projeler/GWAS_Alzheimer/files/alz_fusion_hm3.txt"
GWAS_ADHD="$HOME/Desktop/01_Projeler/GWAS_Alzheimer/files/adhd_fusion_hm3.txt"

OUT_DIR="$PWAS/results/pwas_output"
LOG_DIR="$PWAS/logs"
mkdir -p "$OUT_DIR" "$LOG_DIR"

# --- pQTL kontrolü ---
if [ ! -f "$PQTL_POS" ]; then
  echo "❌ .pos dosyası bulunamadı: $PQTL_POS"
  echo "   pQTL indirdikten sonra .pos dosyası da olmalı"
  exit 1
fi

GENE_N=$(grep -c "wgt.RDat" "$PQTL_POS" || echo 0)
echo "✅ pQTL .pos dosyası: $GENE_N protein"
echo ""

# --- FUSION kendi dizininden ---
cd "$FUSION_DIR"

# ============================================
# AD PWAS
# ============================================
echo "===== AD PWAS ====="
for chr in $(seq 1 22); do
  echo "========== AD Chr $chr =========="
  Rscript FUSION.assoc_test.R \
    --sumstats  "$GWAS_AD" \
    --weights   "$PQTL_POS" \
    --weights_dir "$PQTL_DIR/" \
    --ref_ld_chr "$LDREF_DIR" \
    --chr $chr \
    --out "$OUT_DIR/AD_pwas_chr${chr}.dat"
done

# ============================================
# ADHD PWAS
# ============================================
echo ""
echo "===== ADHD PWAS ====="
for chr in $(seq 1 22); do
  echo "========== ADHD Chr $chr =========="
  Rscript FUSION.assoc_test.R \
    --sumstats  "$GWAS_ADHD" \
    --weights   "$PQTL_POS" \
    --weights_dir "$PQTL_DIR/" \
    --ref_ld_chr "$LDREF_DIR" \
    --chr $chr \
    --out "$OUT_DIR/ADHD_pwas_chr${chr}.dat"
done

# ============================================
# Birleştirme
# ============================================
echo ""
echo ">> Birleştiriliyor..."

head -1 "$OUT_DIR/AD_pwas_chr1.dat" > "$OUT_DIR/AD_pwas_all.dat"
for chr in $(seq 1 22); do
  tail -n +2 "$OUT_DIR/AD_pwas_chr${chr}.dat" >> "$OUT_DIR/AD_pwas_all.dat"
done

head -1 "$OUT_DIR/ADHD_pwas_chr1.dat" > "$OUT_DIR/ADHD_pwas_all.dat"
for chr in $(seq 1 22); do
  tail -n +2 "$OUT_DIR/ADHD_pwas_chr${chr}.dat" >> "$OUT_DIR/ADHD_pwas_all.dat"
done

echo ""
echo "✅ PWAS TAMAMLANDI"
wc -l "$OUT_DIR/AD_pwas_all.dat" "$OUT_DIR/ADHD_pwas_all.dat"
