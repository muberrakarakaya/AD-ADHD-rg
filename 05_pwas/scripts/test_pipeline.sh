#!/bin/bash
# test_pipeline.sh — FUSION pipeline testi (02_run_fusion_ad.sh pattern)
set -e

# --- Yollar (mevcut doğrulanmış konumlar) ---
TOOLS="$HOME/Desktop/01_Projeler/TWAS_Analizi/TWAS_ONLY"
FUSION_DIR="$TOOLS/fusion_twas"

# Test için mevcut eQTL
EQTL_POS="$TOOLS/CMC.BRAIN.RNASEQ/CMC.BRAIN.RNASEQ.pos"
EQTL_DIR="$TOOLS/CMC.BRAIN.RNASEQ/"

# AD GWAS
GWAS_AD="$HOME/Desktop/01_Projeler/GWAS_Alzheimer/files/alz_fusion_hm3.txt"

# Çıktı
PWAS="$HOME/Desktop/alz-adhd-rg/05_pwas"
TEST_OUT="$PWAS/results/pwas_output_test"
TEST_LOG="$PWAS/logs/test"
mkdir -p "$TEST_OUT" "$TEST_LOG"

# --- FUSION'un kendi dizininden çalıştır ---
cd "$FUSION_DIR"

echo "=========================================="
echo "  TEST — Sadece Chr 1 (eQTL ile)"
echo "=========================================="
echo "FUSION dir : $(pwd)"
echo "eqTL .pos  : $EQTL_POS"
echo "eqTL dir   : $EQTL_DIR"
echo ""

chr=1
Rscript FUSION.assoc_test.R \
  --sumstats  "$GWAS_AD" \
  --weights   "$EQTL_POS" \
  --weights_dir "$EQTL_DIR" \
  --ref_ld_chr "$TOOLS/LDREF/" \
  --chr $chr \
  --out "$TEST_OUT/AD_test_chr${chr}.dat" \
  > "$TEST_LOG/AD_test_chr${chr}.log" 2>&1

echo "=== Test Sonucu ==="
if [ -f "$TEST_OUT/AD_test_chr${chr}.dat" ]; then
  echo "✅ ÇALIŞTI"
  wc -l "$TEST_OUT/AD_test_chr${chr}.dat"
  echo ""
  head -3 "$TEST_OUT/AD_test_chr${chr}.dat"
else
  echo "❌ Hata — log:"
  tail -30 "$TEST_LOG/AD_test_chr${chr}.log"
fi
