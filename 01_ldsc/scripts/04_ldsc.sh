#!/bin/bash
# LDSC heritability and genetic correlation
set -e
conda activate ldsc39
cd ~/Desktop

echo "=== AD heritability ==="
python3 ldsc/ldsc.py \
  --h2 mr_project/ldsc/alz_ldsc_rs.txt \
  --ref-ld-chr eur_w_ld_chr/ \
  --w-ld-chr eur_w_ld_chr/ \
  --out mr_project/results/alz_h2

echo ""
echo "=== ADHD heritability ==="
python3 ldsc/ldsc.py \
  --h2 mr_project/ldsc/adhd_ldsc_rs.txt \
  --ref-ld-chr eur_w_ld_chr/ \
  --w-ld-chr eur_w_ld_chr/ \
  --out mr_project/results/adhd_h2

echo ""
echo "=== Genetic correlation ==="
python3 ldsc/ldsc.py \
  --rg mr_project/ldsc/alz_ldsc_rs.txt,mr_project/ldsc/adhd_ldsc_rs.txt \
  --ref-ld-chr eur_w_ld_chr/ \
  --w-ld-chr eur_w_ld_chr/ \
  --out mr_project/results/alz_adhd_rg

echo ""
echo "=== DONE ==="
