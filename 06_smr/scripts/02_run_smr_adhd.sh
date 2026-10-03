#!/bin/bash
set -e

cd ~/Desktop/alz-adhd-rg/06_smr

SMR_BIN=~/Desktop/01_Projeler/SMR_software/SMR/build/smr
GWAS=data/gwas/adhd_gwas_h.ma
EQTL=data/eqtl/PsychENCODE_cis_eqtl_PEER50_summary/DER-08a_hg19_eQTL.significant
OUT_DIR=results/smr_adhd
LOG_DIR=logs

mkdir -p "$OUT_DIR" "$LOG_DIR"

echo "=========================================="
echo "  ADHD SMR — 22 chromosomes"
echo "=========================================="
START=$(date +%s)

for chr in $(seq 1 22); do
  echo ">> Chr $chr  ($(date +%H:%M:%S))"

  "$SMR_BIN" \
    --bfile data/ldref/LDREF/$chr \
    --gwas-summary "$GWAS" \
    --beqtl-summary "$EQTL" \
    --chr $chr \
    --out "$OUT_DIR/smr_adhd_chr${chr}" \
    --thread-num 4 \
    > "$LOG_DIR/smr_adhd_chr${chr}.log" 2>&1

  n=$(wc -l < "$OUT_DIR/smr_adhd_chr${chr}.smr" 2>/dev/null || echo 0)
  echo "   → $n probes tested"
done

END=$(date +%s)
echo ""
echo "✅ ADHD SMR TAMAMLANDI — Süre: $((END-START)) saniye"

head -1 "$OUT_DIR/smr_adhd_chr1.smr" > "$OUT_DIR/smr_adhd_all.smr"
for chr in $(seq 1 22); do
  tail -n +2 "$OUT_DIR/smr_adhd_chr${chr}.smr" >> "$OUT_DIR/smr_adhd_all.smr"
done

wc -l "$OUT_DIR/smr_adhd_all.smr"
