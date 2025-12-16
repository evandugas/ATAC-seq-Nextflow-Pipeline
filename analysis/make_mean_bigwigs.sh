#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# Paths
# ============================================================
PROJECT_DIR="/projectnb/bf528/students/edugas/final-project-template-evandugas"

IN_BW_DIR="${PROJECT_DIR}/results/deeptools/bigwig"
OUT_DIR="${PROJECT_DIR}/plots"

mkdir -p "${OUT_DIR}"

echo "Input bigWigs:  ${IN_BW_DIR}"
echo "Output bigWigs: ${OUT_DIR}"
echo

# ============================================================
# cDC1
# ============================================================

echo "Averaging cDC1 replicates..."

bigwigCompare \
  -b1 "${IN_BW_DIR}/HDAC1_Mx1Cre_CDC1_1.bw" \
  -b2 "${IN_BW_DIR}/HDAC1_Mx1Cre_CDC1_2.bw" \
  --operation mean \
  -o "${OUT_DIR}/cDC1_Mx1Cre.mean.bw"

bigwigCompare \
  -b1 "${IN_BW_DIR}/HDAC1_floxed_CDC1_1.bw" \
  -b2 "${IN_BW_DIR}/HDAC1_floxed_CDC1_2.bw" \
  --operation mean \
  -o "${OUT_DIR}/cDC1_floxed.mean.bw"

# ============================================================
# cDC2
# ============================================================

echo "Averaging cDC2 replicates..."

bigwigCompare \
  -b1 "${IN_BW_DIR}/HDAC1_Mx1Cre_CDC2_1.bw" \
  -b2 "${IN_BW_DIR}/HDAC1_Mx1Cre_CDC2_2.bw" \
  --operation mean \
  -o "${OUT_DIR}/cDC2_Mx1Cre.mean.bw"

bigwigCompare \
  -b1 "${IN_BW_DIR}/HDAC1_floxed_CDC2_1.bw" \
  -b2 "${IN_BW_DIR}/HDAC1_floxed_CDC2_2.bw" \
  --operation mean \
  -o "${OUT_DIR}/cDC2_floxed.mean.bw"

echo
echo "DONE ✅ Mean bigWigs written to ${OUT_DIR}"
ls -lh "${OUT_DIR}"/*.mean.bw
