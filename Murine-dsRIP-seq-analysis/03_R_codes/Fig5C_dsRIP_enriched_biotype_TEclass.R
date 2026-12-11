# Fig 5C - biotype composition of dsRIP Alcohol-enriched genes (All genes) and TE-class composition (TE only)
# Input : Table S5 (660 genes/TEs = Selection 1 & 2 overlap from DESeq2 pipeline; sheet "Sheet1")
# Output: Fig5C_stacked_bars.pdf, Fig5C_counts.csv
# Logic : TE rows have biotype = NA and TE_class != "nonTE" -> labelled "Transposable elements" in left bar;
#         right bar = TE_class composition of those same TE rows.

suppressPackageStartupMessages({ library(readxl); library(dplyr); library(ggplot2); library(patchwork) })

## ---- CONFIG ----
infile <- "Table_S5_dsRNA_gene_lists_murine_BM.xlsx"
## ------------------

d <- read_excel(infile)

d <- d %>% mutate(
  Category = ifelse(TE_class != "nonTE", "Transposable elements", biotype)
)

# Left bar: all 660
all_tab <- d %>% count(Category) %>% mutate(pct = 100 * n / sum(n))

# Right bar: TE only
te_tab <- d %>% filter(TE_class != "nonTE") %>%
  mutate(TE_class = recode(TE_class, DNA = "DNA transposon", Satellite = "Satellite DNA")) %>%
  count(TE_class) %>% mutate(pct = 100 * n / sum(n))

write.csv(bind_rows(mutate(all_tab, bar = "All genes", group = Category),
                    mutate(te_tab,  bar = "TE only",   group = TE_class)) %>%
            select(bar, group, n, pct),
          "Fig5C_counts.csv", row.names = FALSE)
print(all_tab); print(te_tab)

cat_cols <- c(antisense = "#B8860B", bidirectional_promoter_lncRNA = "#666666", lincRNA = "#1F77B4",
  miRNA = "#98DF8A", misc_RNA = "#F4A6A6", processed_pseudogene = "#C5B0D5", processed_transcript = "#FFFF99",
  protein_coding = "#FDBF6F", sense_intronic = "#A0522D", sense_overlapping = "#8DD3C7", snoRNA = "#7FB2D6",
  TEC = "#E6A817", transcribed_processed_pseudogene = "#F4A261", transcribed_unprocessed_pseudogene = "#CD6155",
  `Transposable elements` = "#E31A1C", unprocessed_pseudogene = "#66C2A5")
te_cols <- c(`DNA transposon` = "#1B9E77", LINE = "#D95F02", LTR = "#7570B3", `Satellite DNA` = "#66A61E", SINE = "#E7298A")

p1 <- ggplot(all_tab, aes(x = "All Genes", y = pct, fill = Category)) +
  geom_col(width = 0.6) + scale_fill_manual(values = cat_cols) +
  labs(x = NULL, y = "% dsRIP Alcohol enriched genes") + theme_classic(base_size = 12)
p2 <- ggplot(te_tab, aes(x = "TE Only", y = pct, fill = TE_class)) +
  geom_col(width = 0.6) + scale_fill_manual(values = te_cols) +
  labs(x = NULL, y = NULL, fill = "TE Category") + theme_classic(base_size = 12) +
  theme(axis.line.y = element_blank(), axis.text.y = element_blank(), axis.ticks.y = element_blank())

ggsave("Fig5C_stacked_bars.pdf", p1 + p2 + plot_layout(widths = c(1, 1)), width = 9, height = 5)
writeLines(capture.output(sessionInfo()), "sessionInfo_Fig5C.txt")
