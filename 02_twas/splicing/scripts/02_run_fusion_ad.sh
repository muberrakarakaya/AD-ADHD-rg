#!/bin/bash
# ============================================================
# 02_run_fusion_ad.sh
# Purpose: Run FUSION splicing for AD across 22 chromosomes
# ============================================================

set -e
cd ~/Desktop/TWAS_ONLY/fusion_twas

TWAS_DIR="/Users/zehrakarakaya/Desktop/alz-adhd-rg/02_twas/splicing"
TOOLS="/Users/zehrakarakaya/Desktop/TWAS_ONLY"

for chr in $(seq 1 22); do 
  echo "========== Chr $chr =========="
  Rscript FUSION.assoc_test.R \
    --sumstats $TWAS_DIR/data/alz_fusion_hm3.txt \
    --weights $TOOLS/CMC.BRAIN.RNASEQ_SPLICING/CMC.BRAIN.RNASEQ_SPLICING.pos \
    --weights_dir $TOOLS/CMC.BRAIN.RNASEQ_SPLICING/ \
    --ref_ld_chr $TOOLS/LDREF/ \
    --chr $chr \
    --out $TWAS_DIR/results/ad_splicing_chr${chr}.dat
done

echo ""
echo "✓ AD Splicing FUSION complete"
