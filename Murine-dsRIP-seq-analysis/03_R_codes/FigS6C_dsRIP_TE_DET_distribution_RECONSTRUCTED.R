# Fig S6C - reconstruction (NOT the original script; original was never saved)
# Reproduces results/dsRIP_DET_distribution.pdf: up/down TE subfamilies per TE class
# Target bars (up/down): DNA 25/30, LINE 48/35, LTR 190/95, SINE 2/2
# Thresholds that matched: padj <= 0.01 & |log2FC| > 0.02  (legend says 0.1 -> must be fixed)
#
# >>> EDIT the CONFIG block; verify the output against the target bars above. <<<

suppressPackageStartupMessages({
  library(DESeq2); library(dplyr); library(tidyr); library(ggplot2)
})

## ---- CONFIG -------------------------------------------------------------
count_file <- "featureCounts_TE_raw.txt"   # raw featureCounts output (TEs, -g gene_id = subfamily)
te_gtf     <- "GRCm38_GENCODE_rmsk_TE.gtf" # Hammell TE annotation (has class_id attribute)
sample_cols <- 9:28                        # cut -f1,9-28 as in original analysis
padj_cut   <- 0.01
lfc_cut    <- 0.02
out_pdf    <- "dsRIP_DET_distribution.pdf"
## ---------------------------------------------------------------------------

# 1. Count matrix from RAW featureCounts output
fc <- read.delim(count_file, comment.char = "#", check.names = FALSE)
cts <- as.matrix(fc[, sample_cols]); rownames(cts) <- fc$Geneid
# Clean column names to RY71..RY80 etc. (adjust to your BAM naming)
colnames(cts) <- sub(".*(RY[0-9]+).*", "\\1", colnames(cts))

# 2. Sample table: 20 libs; RY71-75 Control, RY76-80 Alcohol; dsRIP vs Input
#    ADJUST the dsRIP/Input assignment to your real sample sheet
meta <- data.frame(sample = colnames(cts))
meta$fraction  <- ifelse(grepl("dsRIP", meta$sample), "dsRIP", "Input")   # <- EDIT
meta$treatment <- ifelse(meta$sample %in% paste0("RY", 76:80), "Alcohol", "Control")  # <- EDIT
meta$condition <- factor(paste(meta$fraction, meta$treatment, sep = "_"))
rownames(meta) <- meta$sample

# 3. Filter CPM > 1 in >= 4 samples
cpm <- t(t(cts) / colSums(cts)) * 1e6
cts <- cts[rowSums(cpm > 1) >= 4, ]

# 4. DESeq2: 4-group design, LRT vs ~1 (as in original: padj = omnibus LRT)
dds <- DESeqDataSetFromMatrix(cts, meta, design = ~ condition)
dds <- DESeq(dds, test = "LRT", reduced = ~ 1)
res <- results(dds, name = "condition_dsRIP_Alcohol_vs_dsRIP_Control") |>
  as.data.frame() |> tibble::rownames_to_column("subfamily")
# NOTE: padj = 4-group LRT; log2FC = pairwise Wald coefficient (state this in Methods/legend)
# Confirm the coefficient name exists: resultsNames(dds)

# 5. TE class per subfamily from the Hammell GTF
gtf <- read.delim(te_gtf, header = FALSE, comment.char = "#", stringsAsFactors = FALSE)
attr <- gtf$V9
cls <- data.frame(
  subfamily = sub('.*gene_id "([^"]+)".*',  "\\1", attr),
  class     = sub('.*class_id "([^"]+)".*', "\\1", attr)
) |> distinct()

det <- res |> inner_join(cls, by = "subfamily") |>
  filter(!is.na(padj), padj <= padj_cut, abs(log2FoldChange) > lfc_cut) |>
  mutate(direction = ifelse(log2FoldChange > 0, "Up", "Down")) |>
  filter(class %in% c("DNA", "LINE", "LTR", "SINE"))

tab <- det |> count(class, direction) |> pivot_wider(names_from = direction, values_from = n, values_fill = 0)
print(tab)  # compare with: DNA 25/30, LINE 48/35, LTR 190/95, SINE 2/2 (Up/Down)

# 6. Plot
p <- det |> count(class, direction) |>
  ggplot(aes(class, n, fill = direction)) +
  geom_col(position = position_dodge(width = 0.8), width = 0.7) +
  geom_text(aes(label = n), position = position_dodge(width = 0.8), vjust = -0.3, size = 3) +
  scale_fill_manual(values = c(Up = "#D55E00", Down = "#0072B2")) +
  labs(x = NULL, y = "Number of differentially enriched TE subfamilies", fill = NULL) +
  theme_classic(base_size = 12)
ggsave(out_pdf, p, width = 4, height = 3.5)

writeLines(capture.output(sessionInfo()), "sessionInfo_FigS6C.txt")
