#!/usr/bin/env bash
set -euo pipefail

# ------------------------------------------------------------
# Paths (edit only if your project root changes)
# ------------------------------------------------------------
PROJECT_DIR="/projectnb/bf528/students/edugas/final-project-template-evandugas"
DIFFBIND_DIR="${PROJECT_DIR}/results/diffbind"
BW_DIR="${PROJECT_DIR}/results/deeptools/bigwig"
OUT_DIR="${PROJECT_DIR}/plots"

mkdir -p "${OUT_DIR}"

# ------------------------------------------------------------
# Inputs
# ------------------------------------------------------------
DAR_FLOXED="${DIFFBIND_DIR}/diffbind_DARs_floxed_higher.bed"
DAR_MX1CRE="${DIFFBIND_DIR}/diffbind_DARs_Mx1Cre_higher.bed"

# cDC1 bigwigs
CDC1_BWS=(
  "${BW_DIR}/HDAC1_floxed_CDC1_1.bw"
  "${BW_DIR}/HDAC1_floxed_CDC1_2.bw"
  "${BW_DIR}/HDAC1_Mx1Cre_CDC1_1.bw"
  "${BW_DIR}/HDAC1_Mx1Cre_CDC1_2.bw"
)

# cDC2 bigwigs
CDC2_BWS=(
  "${BW_DIR}/HDAC1_floxed_CDC2_1.bw"
  "${BW_DIR}/HDAC1_floxed_CDC2_2.bw"
  "${BW_DIR}/HDAC1_Mx1Cre_CDC2_1.bw"
  "${BW_DIR}/HDAC1_Mx1Cre_CDC2_2.bw"
)

# ------------------------------------------------------------
# Quick checks
# ------------------------------------------------------------
for f in "${DAR_FLOXED}" "${DAR_MX1CRE}"; do
  [[ -s "$f" ]] || { echo "ERROR: missing/empty $f" >&2; exit 1; }
done
for f in "${CDC1_BWS[@]}" "${CDC2_BWS[@]}"; do
  [[ -s "$f" ]] || { echo "ERROR: missing/empty $f" >&2; exit 1; }
done

# ------------------------------------------------------------
# Parameters (match paper: +/-1.5kb around center)
# ------------------------------------------------------------
B=1500
A=1500
BIN=25

# ------------------------------------------------------------
# Figure 6A: cDC1 heatmap
# ------------------------------------------------------------
echo "[Fig6A] computeMatrix..."
computeMatrix reference-point \
  --referencePoint center \
  -b "${B}" -a "${A}" \
  --binSize "${BIN}" \
  --skipZeros \
  --missingDataAsZero \
  --sortRegions descend \
  --sortUsing mean \
  -R "${DAR_FLOXED}" "${DAR_MX1CRE}" \
  -S "${CDC1_BWS[@]}" \
  -o "${OUT_DIR}/Fig6A_cDC1_matrix.gz"

echo "[Fig6A] plotHeatmap..."
plotHeatmap \
  -m "${OUT_DIR}/Fig6A_cDC1_matrix.gz" \
  -out "${OUT_DIR}/Fig6A_cDC1_ATAC_heatmap.png" \
  --plotTitle "cDC1 ATAC-seq signal at differentially accessible regions" \
  --whatToShow "heatmap and colorbar" \
  --heatmapHeight 10 \
  --heatmapWidth 5 \
  --refPointLabel "Peak center" \
  --xAxisLabel "" \
  --regionsLabel "Gain" "Loss" \
  --samplesLabel "floxed_rep1" "floxed_rep2" "Mx1Cre_rep1" "Mx1Cre_rep2" \
  --boxAroundHeatmaps no \
  --legendLocation upper-right \
  --zMin -2 --zMax 2 \
  --dpi 300




# ------------------------------------------------------------
# Figure 6B: cDC2 heatmap
# ------------------------------------------------------------
echo "[Fig6B] computeMatrix..."
computeMatrix reference-point \
  --referencePoint center \
  -b "${B}" -a "${A}" \
  --binSize "${BIN}" \
  --skipZeros \
  --missingDataAsZero \
  --sortRegions descend \
  --sortUsing mean \
  -R "${DAR_FLOXED}" "${DAR_MX1CRE}" \
  -S "${CDC2_BWS[@]}" \
  -o "${OUT_DIR}/Fig6B_cDC2_matrix.gz"

echo "[Fig6B] plotHeatmap..."
plotHeatmap \
  -m "${OUT_DIR}/Fig6B_cDC2_matrix.gz" \
  -out "${OUT_DIR}/Fig6B_cDC2_ATAC_heatmap.png" \
  --plotTitle "cDC2 ATAC-seq signal at differentially accessible regions" \
  --whatToShow "heatmap and colorbar" \
  --heatmapHeight 10 \
  --heatmapWidth 5 \
  --refPointLabel "Peak center" \
  --xAxisLabel "" \
  --regionsLabel "Gain" "Loss" \
  --samplesLabel "floxed_rep1" "floxed_rep2" "Mx1Cre_rep1" "Mx1Cre_rep2" \
  --boxAroundHeatmaps no \
  --legendLocation upper-right \
  --zMin -2 --zMax 2 \
  --dpi 300


echo "DONE ✅ Outputs in: ${OUT_DIR}"
ls -lh "${OUT_DIR}"


