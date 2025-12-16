#!/usr/bin/env bash
set -euo pipefail

# -----------------------------
# Input annotation files
# -----------------------------
MX_ANNOT="/projectnb/bf528/students/edugas/final-project-template-evandugas/results/annotation/diffbind_DARs_Mx1Cre_higher_annotation.txt"
FL_ANNOT="/projectnb/bf528/students/edugas/final-project-template-evandugas/results/annotation/diffbind_DARs_floxed_higher_annotation.txt"

# -----------------------------
# Output directory
# -----------------------------
OUTDIR="plots"
mkdir -p "$OUTDIR"

# -----------------------------
# Output gene lists
# -----------------------------
MX_OUT="${OUTDIR}/Mx1Cre_higher_genes.txt"
FL_OUT="${OUTDIR}/floxed_higher_genes.txt"

# -----------------------------
# Extract gene names
# Gene Name is column 16 in your file
# Also filter out "-" placeholders if present
# -----------------------------
cut -f16 "$MX_ANNOT" | tail -n +2 | grep -vE '^-?$' | sort -u > "$MX_OUT"
cut -f16 "$FL_ANNOT" | tail -n +2 | grep -vE '^-?$' | sort -u > "$FL_OUT"

# -----------------------------
# Summary
# -----------------------------
echo "Gene lists created in ${OUTDIR}:"
echo "  - $(basename "$MX_OUT") ($(wc -l < "$MX_OUT") genes)"
echo "  - $(basename "$FL_OUT") ($(wc -l < "$FL_OUT") genes)"
