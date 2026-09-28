# 00 - Common References

Shared references used across all modules (01_ldsc ... 05_pwas).

## Contents

| File | Usage |
|---|---|
| LDREF/ | FUSION (TWAS/PWAS) |
| eur_w_ld_chr/ | LDSC |
| ldsc/ | LDSC software |
| dbsnp_slim.rds | rsID to position map |
| w_hm3.snplist | HapMap3 SNP filter |

Files are gitignored. Symlinks point to ~/Desktop/01_Projeler/.

## Setup (fresh clone)

    bash 00_common/scripts/setup_references.sh

## Source Notes

- LDREF: ships with FUSION
- eur_w_ld_chr, w_hm3.snplist: manually downloaded via Zenodo
- ldsc: https://github.com/bulik/ldsc
- dbsnp_slim.rds: local dbSNP build

## Usage

    REPO="$HOME/Desktop/alz-adhd-rg"
    LDREF="$REPO/00_common/references/LDREF/"
