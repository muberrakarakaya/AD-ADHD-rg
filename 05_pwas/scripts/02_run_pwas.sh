#!/bin/bash
# ============================================================
# 02_run_pwas.sh
# Purpose: FUSION PWAS for AD + ADHD using brain pQTL weights
#          Sex-stratified: female + male
# ============================================================

set -e

TOOLS="$HOME/Desktop/01_Projeler/TWAS_Analizi/TWAS_ONLY"
FUSION_DIR="$TOOLS/fusion_twas"
LDREF_DIR="$TOOLS/LDREF/"

PWAS="$HOME/Desktop/alz-adhd-rg/05_pwas"
PQTL_ROOT="$PWAS/data/pQTL_weights"

GWAS_AD="$HOME/Desktop/01_Projeler/GWAS_Alzheimer/files/alz_fusion_hm3.txt"
GWAS_ADHD="$HOME/Desktop/01_Projeler/GWAS_Alzheimer/files/adhd_fusion_hm3.txt"

OUT_DIR="$PWAS/results/pwas_output"
LOG_DIR="$PWAS/logs"
mkdir -p "$OUT_DIR" "$LOG_DIR"

# ============================================================
# Helper: run one cohort (sex × disease)
# ============================================================
run_pwas() {
  local SEX="$1"        # female | male
  local DISEASE="$2"    # AD | ADHD
  local GWAS="$3"

  local POS="$PQTL_ROOT/${SEX}_weights.pos"
  local DIR="$PQTL_ROOT/${SEX}_wgt_RDat/"

  echo ""
  echo "=========================================="
  echo "  ${SEX} × ${DISEASE}"
  echo "=========================================="

  for chr in $(seq 1 22); do
    echo ">> ${SEX} ${DISEASE} chr${chr}"
    Rscript "$FUSION_DIR/FUSION.assoc_test.R" \
      --sumstats  "$GWAS" \
      --weights   "$POS" \
      --weights_dir "$DIR" \
      --ref_ld_chr "$LDREF_DIR" \
      --chr $chr \
      --out "$OUT_DIR/${DISEASE}_${SEX}_chr${chr}.dat" \
      > "$LOG_DIR/${DISEASE}_${SEX}_chr${chr}.log" 2>&1
  done
}

# ============================================================
# Helper: merge per-chromosome .dat files
# ============================================================
merge_pwas() {
  local SEX="$1"
  local DISEASE="$2"
  local OUT="$OUT_DIR/${DISEASE}_${SEX}_all.dat"

  head -1 "$OUT_DIR/${DISEASE}_${SEX}_chr1.dat" > "$OUT"
  for chr in $(seq 1 22); do
    tail -n +2 "$OUT_DIR/${DISEASE}_${SEX}_chr${chr}.dat" >> "$OUT"
  done
  echo "✅ Merged: $OUT ($(wc -l < "$OUT") lines)"
}

# ============================================================
# MAIN
# ============================================================
cd "$FUSION_DIR"

# --- Female ---
run_pwas "female" "AD"   "$GWAS_AD"
run_pwas "female" "ADHD" "$GWAS_ADHD"

# --- Male ---
run_pwas "male"   "AD"   "$GWAS_AD"
run_pwas "male"   "ADHD" "$GWAS_ADHD"

# --- Merge ---
echo ""
echo "=========================================="
echo "  MERGING"
echo "=========================================="
merge_pwas "female" "AD"
merge_pwas "female" "ADHD"
merge_pwas "male"   "AD"
merge_pwas "male"   "ADHD"

echo ""
echo "✅ PWAS COMPLETE"
ls -lh "$OUT_DIR"/*_all.dat
