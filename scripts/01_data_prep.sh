#!/bin/bash
# ============================================================
# 01_data_prep.sh
# Purpose: dbSNP rsID table + AD positions + AD dbSNP filter
# ============================================================

set -e
cd ~/Desktop/mr_project/data

# ---- 1. dbSNP rsID table ----
echo "=== Step 1: dbSNP rsID table ==="
awk 'BEGIN{OFS="\t"} 
     /^##/ {next} 
     /^#CHROM/ {next}
     $3 != "." {print $1, $2, $3}' \
     00-common_all.vcf > dbsnp_rsid.tsv

wc -l dbsnp_rsid.tsv

# ---- 2. AD positions ----
echo ""
echo "=== Step 2: AD positions ==="
gzcat ad_gwas.txt.gz | tail -n +2 | \
  LC_ALL=C awk '$1+0 >= 1 && $1+0 <= 22 && 
                $7+0 > 0.01 && $7+0 < 0.99 && 
                $6+0 > 0 && 
                length($3)==1 && length($4)==1 && 
                toupper($3) ~ /^[ACGT]$/ && 
                toupper($4) ~ /^[ACGT]$/ && 
                toupper($3) != toupper($4) 
                {print $1":"$2}' | \
  sort -u > ad_positions.txt

wc -l ad_positions.txt

# ---- 3. AD dbSNP filter ----
echo ""
echo "=== Step 3: AD dbSNP filter ==="
time awk -F'\t' 'NR==FNR {wanted[$1]; next}
                 ($1":"$2) in wanted {print $0}' \
    ad_positions.txt dbsnp_rsid.tsv > dbsnp_for_ad.tsv

wc -l dbsnp_for_ad.tsv

echo ""
echo "=== DONE ==="
