#!/bin/bash
set -e
REPO="$HOME/Desktop/alz-adhd-rg"
REF_DIR="$REPO/00_common/references"
SRC_BASE="$HOME/Desktop/01_Projeler"
mkdir -p "$REF_DIR"
link() {
  local name="$1"
  local target="$2"
  if [ -e "$target" ]; then
    ln -sfn "$target" "$REF_DIR/$name"
    echo "OK   $name -> $target"
  else
    echo "MISS $name -> $target"
  fi
}
link "LDREF" "$SRC_BASE/LDSC/LDREF"
link "eur_w_ld_chr" "$SRC_BASE/LDSC/eur_w_ld_chr"
link "ldsc" "$SRC_BASE/LDSC/ldsc"
link "dbsnp_slim.rds" "$SRC_BASE/GWAS_Alzheimer/dbsnp_slim.rds"
link "w_hm3.snplist" "$SRC_BASE/LDSC/eur_w_ld_chr/w_hm3.snplist"
echo ""
echo "Setup complete"
ls -la "$REF_DIR"
