#!/bin/bash
# test_pwas_pqtl.sh — PWAS test with real pQTL weights (female, chr1 only)

set -e

TOOLS="$HOME/Desktop/01_Projeler/TWAS_Analizi/TWAS_ONLY"
FUSION_DIR="$TOOLS/fusion_twas"
LDREF_DIR="$TOOLS/LDREF/"

PWAS="$HOME/Desktop/alz-adhd-rg/05_pwas"
PQTL_POS="$PWAS/data/pQTL_weights/female_weights.pos"
PQTL_DIR="$PWAS/data/pQTL_weights/female_wgt_RDat/"

GWAS_AD="$HOME/Desktop/01_Projeler/GWAS_Alzheimer/files/alz_fusion_hm3.txt"

TEST_OUT="$PWAS/results/pwas_test_pqtl"
TEST_LOG="$PWAS/logs/test_pqtl"
mkdir -p "$TEST_OUT" "$TEST_LOG"

echo "=========================================="
echo "  PWAS TEST — Female + Chr1 + AD"
echo "=========================================="
echo "pQTL .pos : $PQTL_POS"
echo "pQTL dir  : $PQTL_DIR"
echo ""

cd "$FUSION_DIR"

Rscript FUSION.assoc_test.R \
  --sumstats  "$GWAS_AD" \
  --weights   "$PQTL_POS" \
  --weights_dir "$PQTL_DIR" \
  --ref_ld_chr "$LDREF_DIR" \
  --chr 1 \
  --out "$TEST_OUT/AD_pwas_female_chr1.dat" \
  > "$TEST_LOG/AD_female_chr1.log" 2>&1

echo "=== Result ==="
if [ -f "$TEST_OUT/AD_pwas_female_chr1.dat" ]; then
  echo "✅ SUCCESS"
  wc -l "$TEST_OUT/AD_pwas_female_chr1.dat"
  echo ""
  head -3 "$TEST_OUT/AD_pwas_female_chr1.dat"
else
  echo "❌ FAILED — last 30 lines of log:"
  tail -30 "$TEST_LOG/AD_female_chr1.log"
fi
