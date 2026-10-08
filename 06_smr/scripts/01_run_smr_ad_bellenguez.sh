#!/bin/bash
# SMR for AD using Bellenguez 2022 GWAS (N=487K)
set -e

cd ~/Desktop/alz-adhd-rg/06_smr

SMR_BIN=~/Desktop/01_Projeler/SMR_software/SMR/build/smr
LDREF=~/Desktop/alz-adhd-rg/00_common/references/LDREF/
GWAS=data/gwas/alz_bellenguez_h.ma
EQTL=data/eqtl/PsychENCODE_cis_eqtl_PEER50_summary/DER-08a_hg19_eQTL.significant
OUT_DIR=results/smr_ad_bellenguez
LOG_DIR=logs

mkdir -p "$OUT_DIR" "$LOG_DIR"

START=$(date +%s)

for chr in $(seq 1 22); do
  echo ">> Chr $chr  ($(date +%H:%M:%S))"

  "$SMR_BIN" \
    --bfile ${LDREF}${chr} \
    --gwas-summary "$GWAS" \
    --beqtl-summary "$EQTL" \
    --chr $chr \
    --out "${OUT_DIR}/smr_ad_chr${chr}" \
    --thread-num 2 \
    > "${LOG_DIR}/smr_ad_bellenguez_chr${chr}.log" 2>&1

  n=$(wc -l < "${OUT_DIR}/smr_ad_chr${chr}.smr" 2>/dev/null || echo 0)
  echo "   → $n probes tested"
done

END=$(date +%s)
echo ""
echo "✅ AD SMR (Bellenguez) TAMAMLANDI — Süre: $((END-START)) saniye"

head -1 "${OUT_DIR}/smr_ad_chr1.smr" > "${OUT_DIR}/smr_ad_bellenguez_all.smr"
for chr in $(seq 1 22); do
  tail -n +2 "${OUT_DIR}/smr_ad_chr${chr}.smr" >> "${OUT_DIR}/smr_ad_bellenguez_all.smr"
done

wc -l "${OUT_DIR}/smr_ad_bellenguez_all.smr"
