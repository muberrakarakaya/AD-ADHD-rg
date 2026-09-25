#!/bin/zsh
# 01_pwas_setup.sh — PWAS ortamı kontrolü
# Hiçbir dosyayı taşımaz, sadece mevcut dosyaları doğrular

PROJ="$HOME/Desktop/01_Projeler"
REPO="$HOME/Desktop/alz-adhd-rg"

# Bağımlılıklar (repo dışı, orijinal konumlarda)
LDREF_DIR="$PROJ/LDSC/LDREF"
FUSION_DIR="$PROJ/TWAS_Analizi/TWAS_ONLY/fusion_twas"
GWAS_AD="$PROJ/GWAS_Alzheimer/files/alz_fusion_hm3.txt"
GWAS_ADHD="$PROJ/GWAS_Alzheimer/files/adhd_fusion_hm3.txt"

# pQTL (repo içi)
PQTL_DIR="$REPO/05_pwas/data/pQTL_weights"

echo "=========================================="
echo "  PWAS ORTAM KONTROLÜ"
echo "=========================================="
echo ""

check() {
  local name=$1
  local path=$2
  if [ -e "$path" ]; then
    echo "✅ $name"
  else
    echo "❌ $name — BULUNAMADI: $path"
  fi
}

check "FUSION yazılımı"           "$FUSION_DIR"
check "FUSION.assoc_test.R"       "$FUSION_DIR/FUSION.assoc_test.R"
check "LDREF"                     "$LDREF_DIR"
check "AD GWAS"                   "$GWAS_AD"
check "ADHD GWAS"                 "$GWAS_ADHD"
check "pQTL ağırlık dizini"       "$PQTL_DIR"

PQTL_N=$(ls "$PQTL_DIR"/*.wgt.RDat 2>/dev/null | wc -l | tr -d ' ')
echo ""
echo "📊 pQTL ağırlık dosyası: $PQTL_N"

if [ "$PQTL_N" -eq "0" ]; then
  echo ""
  echo "⚠️  pQTL HENÜZ İNDİRİLMEDİ"
  echo "   Adres : https://www.synapse.org/#!Synapse:syn51150434"
  echo "   Dosya : ROSMAP_brain_pQTL_FUSION_weights.tar.gz"
  echo "   Hedef : $PQTL_DIR/"
fi
echo ""
