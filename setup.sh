#!/bin/bash
# ============================================================
# setup.sh - Initial setup for alz-adhd-rg project
# ============================================================

set -e

echo "=== Setting up alz-adhd-rg ==="

# 1. Check R
if ! command -v Rscript &> /dev/null; then
    echo "ERROR: R not found. Install R first."
    exit 1
fi

# 2. Install R packages
echo "Installing R packages..."
Rscript -e 'install.packages(c("data.table", "ggplot2", "qqman", "dplyr",
                                "ggrepel", "ggVennDiagram", "UpSetR"),
                              repos="https://cran.r-project.org")'

# 3. Create output directories
mkdir -p 01_ldsc/figures/main 01_ldsc/results
mkdir -p 02_twas/expression/figures/main 02_twas/expression/results
mkdir -p 02_twas/splicing/figures/main 02_twas/splicing/results

# 4. Check conda (for LDSC)
if ! command -v conda &> /dev/null; then
    echo "WARNING: conda not found. LDSC requires Python 3.9+."
fi

echo "=== Setup complete ==="
