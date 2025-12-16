#!/usr/bin/env Rscript

suppressPackageStartupMessages({
  library(tidyverse)
  library(ggrepel)
})

# ============================================================
# Paths
# ============================================================
PROJECT_DIR <- "/projectnb/bf528/students/edugas/final-project-template-evandugas"

ATAC_FILES <- c(
  "results/diffbind/diffbind_DARs_Mx1Cre_higher.tsv",
  "results/diffbind/diffbind_DARs_floxed_higher.tsv"
) %>% file.path(PROJECT_DIR, .)

HOMER_FILES <- c(
  "results/annotation/diffbind_DARs_Mx1Cre_higher_annotation.txt",
  "results/annotation/diffbind_DARs_floxed_higher_annotation.txt"
) %>% file.path(PROJECT_DIR, .)

RNA_CDC1_FILE <- file.path(
  PROJECT_DIR,
  "results/rnaseq/cDC1_deseq2_results.tsv"
)

RNA_CDC2_FILE <- file.path(
  PROJECT_DIR,
  "results/rnaseq/cDC2_deseq2_results.tsv"
)

OUT_DIR <- file.path(PROJECT_DIR, "plots")
dir.create(OUT_DIR, recursive = TRUE, showWarnings = FALSE)

# ============================================================
# Load data
# ============================================================
atac_raw <- ATAC_FILES %>%
  purrr::map(~ read_tsv(.x, show_col_types = FALSE)) %>%
  bind_rows()

homer <- HOMER_FILES %>%
  purrr::map(~ read_tsv(.x, comment = "#", show_col_types = FALSE)) %>%
  bind_rows()

rna_cdc1 <- read_tsv(RNA_CDC1_FILE, show_col_types = FALSE)
rna_cdc2 <- read_tsv(RNA_CDC2_FILE, show_col_types = FALSE)

# ============================================================
# Prepare ATAC peak table
# ============================================================
# Fold is already signed: + = Mx1Cre higher, - = floxed higher

atac_peaks <- atac_raw %>%
  transmute(
    Chr = seqnames,
    Start = start,
    End = end,
    atac_fc = Fold
  )

# ============================================================
# Join ATAC ↔ HOMER → gene-level ATAC
# ============================================================
atac_gene <- atac_peaks %>%
  inner_join(
    homer %>% select(Chr, Start, End, `Gene Name`),
    by = c("Chr", "Start", "End")
  ) %>%
  filter(`Gene Name` != "") %>%
  rename(gene = `Gene Name`) %>%
  group_by(gene) %>%
  summarise(
    atac_fc = mean(atac_fc, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  mutate(
    atac_z = as.numeric(scale(atac_fc))
  )

message("Genes with ATAC signal: ", nrow(atac_gene))

# ============================================================
# Plotting function
# ============================================================
make_panel <- function(rna_df, title, outfile, label_genes = NULL) {

  df <- atac_gene %>%
    inner_join(
      rna_df %>%
        select(gene, log2FoldChange),
      by = "gene"
    ) %>%
    mutate(
      quadrant = case_when(
        log2FoldChange > 0 & atac_z > 0 ~ "up_up",
        log2FoldChange < 0 & atac_z < 0 ~ "down_down",
        TRUE ~ "discordant"
      )
    )

  message(title, " genes plotted: ", nrow(df))

  p <- ggplot(df, aes(log2FoldChange, atac_z)) +

    geom_point(
      data = df %>% filter(quadrant == "discordant"),
      color = "grey80",
      size = 1
    ) +
    geom_point(
      data = df %>% filter(quadrant == "up_up"),
      color = "red",
      size = 2
    ) +
    geom_point(
      data = df %>% filter(quadrant == "down_down"),
      color = "blue",
      size = 2
    ) +

    geom_vline(xintercept = 0, linewidth = 1) +
    geom_hline(yintercept = 0, linewidth = 1) +

    geom_text_repel(
      data = df %>% filter(gene %in% label_genes),
      aes(label = gene),
      fontface = "bold",
      size = 4,
      max.overlaps = Inf
    ) +

    labs(
      title = title,
      x = "log2FoldChange RNA",
      y = "log2FoldChange ATAC"
    ) +

    theme_classic(base_size = 14) +
    theme(
      legend.position = "none",
      plot.title = element_text(face = "bold", size = 22, hjust = 0),
      axis.title = element_text(size = 16),
      axis.text = element_text(size = 12)
    )

  ggsave(outfile, p, width = 5, height = 5, dpi = 300)
}

# ============================================================
# Panel 6C — cDC1
# ============================================================
make_panel(
  rna_df = rna_cdc1,
  title = "cDC1",
  outfile = file.path(OUT_DIR, "Fig6C_cDC1_RNA_ATAC.png")
)

# ============================================================
# Panel 6E — cDC2
# ============================================================
make_panel(
  rna_df = rna_cdc2,
  title = "cDC2",
  outfile = file.path(OUT_DIR, "Fig6E_cDC2_RNA_ATAC.png")
)

message("DONE ✅ Figures 6C and 6E generated using Option B")
