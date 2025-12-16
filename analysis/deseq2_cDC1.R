#!/usr/bin/env Rscript

suppressPackageStartupMessages({
  library(DESeq2)
})

# ---------------------------
# Input / output paths
# ---------------------------
counts_file <- "/projectnb/bf528/students/edugas/final-project-template-evandugas/refs/GSE266583_cDC1_Raw_counts.tsv.gz"
out_file    <- "/projectnb/bf528/students/edugas/final-project-template-evandugas/results/rnaseq/cDC1_deseq2_results.tsv"

dir.create("/projectnb/bf528/students/edugas/final-project-template-evandugas/results/rnaseq", recursive = TRUE, showWarnings = FALSE)

# ---------------------------
# Load counts
# ---------------------------
counts <- read.table(
  counts_file,
  header = TRUE,
  row.names = 1,
  check.names = FALSE
)

# ---------------------------
# Define sample metadata
# ---------------------------
# IMPORTANT: order must match columns
coldata <- data.frame(
  row.names = colnames(counts),
  condition = c(
    "floxed", "floxed", "floxed",
    "Mx1Cre", "Mx1Cre", "Mx1Cre"
  )
)

# ---------------------------
# Build DESeq2 object
# ---------------------------
dds <- DESeqDataSetFromMatrix(
  countData = counts,
  colData   = coldata,
  design    = ~ condition
)

# Filter low-count genes
dds <- dds[rowSums(counts(dds)) >= 10, ]

# ---------------------------
# Run DESeq2
# ---------------------------
dds <- DESeq(dds)

res <- results(
  dds,
  contrast = c("condition", "Mx1Cre", "floxed")
)

# ---------------------------
# Save results
# ---------------------------
res_df <- as.data.frame(res)
res_df$gene <- rownames(res_df)

res_df <- res_df[
  , c("gene", "log2FoldChange", "pvalue", "padj")
]

write.table(
  res_df,
  out_file,
  sep = "\t",
  quote = FALSE,
  row.names = FALSE
)

cat("cDC1 DESeq2 complete\n")
cat("Genes tested:", nrow(res_df), "\n")
