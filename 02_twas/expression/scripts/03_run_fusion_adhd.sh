#!/bin/bash
# ============================================================
# 03_run_fusion_adhd.sh
# Purpose: Run FUSION for ADHD across 22 chromosomes
# ============================================================

set -e
cd ~/Desktop/TWAS_ONLY/fusion_twas

TWAS_DIR="/Users/zehrakarakaya/Desktop/alz-adhd-rg/02_twas/expression"
TOOLS="/Users/zehrakarakaya/Desktop/TWAS_ONLY"

for chr in $(seq 1 22); do 
  echo "========== Chr $chr =========="
  Rscript FUSION.assoc_test.R \
    --sumstats $TWAS_DIR/data/adhd_fusion_hm3.txt \
    --weights $TOOLS/CMC.BRAIN.RNASEQ/CMC.BRAIN.RNASEQ.pos \
    --weights_dir $TOOLS/CMC.BRAIN.RNASEQ/ \
    --ref_ld_chr $TOOLS/LDREF/ \
    --chr $chr \
    --out $TWAS_DIR/results/adhd_twas_chr${chr}.dat
done

echo ""
echo "✓ ADHD FUSION complete"
