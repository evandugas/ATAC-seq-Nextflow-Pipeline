#!/usr/bin/env Rscript

suppressPackageStartupMessages({
  library(DiffBind)
  library(rtracklayer)
  library(GenomicRanges)
})

# ---------------------------
# Argument parsing
# ---------------------------
args <- commandArgs(trailingOnly = TRUE)

get_arg <- function(flag, default = NULL) {
  i <- match(flag, args)
  if (!is.na(i) && i < length(args)) args[i + 1] else default
}

samplesheet <- get_arg("--samplesheet")
outdir      <- get_arg("--outdir")

if (is.null(samplesheet) || is.null(outdir)) {
  stop("Usage: run_diffbind.R --samplesheet <samplesheet.csv> --outdir <results_dir>")
}

# ---------------------------
# Setup output directory
# ---------------------------
out_diffbind <- file.path(outdir, "diffbind")
dir.create(out_diffbind, showWarnings = FALSE, recursive = TRUE)

cat("=== DiffBind START ===\n")
cat("Samplesheet:", samplesheet, "\n")
cat("Results dir:", outdir, "\n\n")

# ---------------------------
# Load metadata
# ---------------------------
meta <- read.csv(samplesheet, stringsAsFactors = FALSE)
stopifnot(all(c("sample","condition","replicate") %in% colnames(meta)))

# ---------------------------
# Resolve BAM + peak paths
# ---------------------------
bam_paths <- normalizePath(
  file.path(outdir, "bam/indexed", paste0(meta$sample, ".dedup.bam"))
)

np_paths <- normalizePath(
  file.path(outdir, "peaks", paste0(meta$sample, "_peaks.narrowPeak"))
)

stopifnot(all(file.exists(bam_paths)))
stopifnot(all(file.exists(np_paths)))

# ---------------------------
# Build DiffBind samplesheet
# ---------------------------
samples <- data.frame(
  SampleID   = meta$sample,
  Condition  = meta$condition,
  Replicate  = meta$replicate,
  bamReads   = bam_paths,
  Peaks      = np_paths,
  PeakCaller = "narrow",
  stringsAsFactors = FALSE
)

cat("Creating DBA...\n")
dba_obj <- dba(sampleSheet = samples, score = DBA_SCORE_READS)

# ---------------------------
# Build UNION peakset
# ---------------------------
cat("\nBuilding union peakset...\n")

gr_list <- lapply(np_paths, function(p) {
  gr <- import(p)
  start(gr)[start(gr) < 1] <- 1
  gr[width(gr) > 0]
})

union_gr <- reduce(do.call(c, gr_list))
stopifnot(length(union_gr) > 0)

export(union_gr, file.path(out_diffbind, "diffbind_union_peaks.bed"))

# ---------------------------
# Count reads
# ---------------------------
dba_obj <- dba.count(
  dba_obj,
  peaks     = union_gr,
  summits   = FALSE,
  bParallel = FALSE
)

# ---------------------------
# Differential analysis
# ---------------------------
dba_obj <- dba.contrast(dba_obj, categories = DBA_CONDITION, minMembers = 2)
dba_obj <- dba.analyze(dba_obj, method = DBA_DESEQ2)

# ---------------------------
# Results (p-value based, paper style)
# ---------------------------
res <- dba.report(
  dba_obj,
  th       = 0.01,
  bUsePval = TRUE
)

res_df <- as.data.frame(res)
write.table(
  res_df,
  file = file.path(out_diffbind, "diffbind_results_p0.01.tsv"),
  sep = "\t",
  quote = FALSE,
  row.names = FALSE
)

cat("Total DARs (p < 0.01):", nrow(res_df), "\n")

# ---------------------------
# Split by condition (direction)
# ---------------------------
mx1cre_higher <- res_df[res_df$Fold < 0, ]
floxed_higher <- res_df[res_df$Fold > 0, ]

cat("Mx1Cre-higher DARs:", nrow(mx1cre_higher), "\n")
cat("Floxed-higher DARs:", nrow(floxed_higher), "\n")

# ---------------------------
# Write TSVs
# ---------------------------
write.table(
  mx1cre_higher,
  file = file.path(out_diffbind, "diffbind_DARs_Mx1Cre_higher.tsv"),
  sep = "\t",
  quote = FALSE,
  row.names = FALSE
)

write.table(
  floxed_higher,
  file = file.path(out_diffbind, "diffbind_DARs_floxed_higher.tsv"),
  sep = "\t",
  quote = FALSE,
  row.names = FALSE
)

# ---------------------------
# Write BEDs
# ---------------------------
make_bed <- function(df, outfile) {
  if (nrow(df) == 0) return()
  bed <- data.frame(
    chr   = df$seqnames,
    start = df$start - 1,
    end   = df$end
  )
  write.table(bed, outfile, sep = "\t", quote = FALSE,
              row.names = FALSE, col.names = FALSE)
}

make_bed(mx1cre_higher,
         file.path(out_diffbind, "diffbind_DARs_Mx1Cre_higher.bed"))

make_bed(floxed_higher,
         file.path(out_diffbind, "diffbind_DARs_floxed_higher.bed"))

cat("\n=== DiffBind COMPLETE ===\n")
