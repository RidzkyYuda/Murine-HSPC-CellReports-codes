# Bulk RNA-seq of human bone-marrow CD34+ cells (genes and transposable elements)

Analysis code for the bulk RNA-seq experiment of the manuscript (Fig 7C): human bone-marrow CD34+ cells cultured with
0 mM (control, n = 3) or 50 mM alcohol (n = 3) for 48 h; polyA-enriched RNA, paired-end 150 bp sequencing (Novogene).
Gene and transposable-element (TE) counts were obtained with TEtranscripts and analysed with DESeq2.

## Contents of this folder

* `scripts/` - SLURM shell scripts for the preprocessing steps, listed in run order below (account names, partitions and
  paths belong to the original HPC and must be adapted).
* `R/` - R Markdown notebooks for the differential analysis of TEs and of genes.
* `archive/` - variants of the scripts above and earlier versions of the notebooks.

## Preprocessing (scripts/)

| Step | Script | What it does |
|---|---|---|
| 1 | `prefastqc.sh` | FastQC of the raw paired-end FASTQ files |
| 2 | `clipping.sh` | Cutadapt: quality trimming (`-q 20`), removal of the Illumina adapter (`AGATCGGAAGAGC`) at the 3' end of both reads, minimum length 25 bp |
| 3 | `posttrimmingQC.sh` | FastQC of the trimmed reads |
| 4 | `genomebuild.sh` | STAR v2.7.10a genome index, human genome GRCh38.p14 |
| 5 | `mapping.sh` | STAR alignment with GENCODE v44 annotation (`--sjdbOverhang 100`) and expanded multimapping settings (`--winAnchorMultimapNmax 200`, `--outFilterMultimapNmax 100`); unsorted BAM output |
| 6 | `sortbam.sh` | `samtools sort -n` of the BAM files |
| 7 | `TEtranscript.sh` | TEtranscripts (multi-mapper mode) with the GENCODE v44 gene GTF and the GRCh38 GENCODE RepeatMasker TE GTF (`GRCh38_GENCODE_rmsk_TE.gtf`, Hammell lab); treatment = HSC_4 to HSC_6 (50 mM), control = HSC_1 to HSC_3 (0 mM) |

## Differential analysis (R/)

| Notebook | Content |
|---|---|
| `TEanalysis.Rmd` | TE counts (`TEreads.txt`): CPM filter (CPM > 3 in at least two samples), DESeq2 likelihood ratio test (design `~ Group`, reference `Control`), lists of up- and downregulated TEs (p < 0.05 and \|log2FC\| > 0.3), volcano plot, heatmaps, total reads per TE class (satellite, SINE, LINE, LTR, ...) |
| `GeneTranscriptAnalysis.Rmd` | Gene counts (TEtranscripts count table restricted to genes): CPM filter, DESeq2 likelihood ratio test (design `~ Group`, reference `Control`), volcano plot, heatmap of significant genes, normalised counts for GSEA input |

Input tables read by the notebooks: the TE and gene rows of the TEtranscripts count table (`TEreads.txt`,
`2023-12-21_countmatrix_sorted_exonWithoutBiotype.txt`) and a sample table (`Sample_metadata_v7.txt`, `Sample_metadata_v8.txt`)
with the columns `Sample_name` and `Group` (`Control` / `Alcohol`).

## Software

Cutadapt v3.2, STAR v2.7.10a, samtools, FastQC, TEtranscripts (Hammell lab), R with DESeq2, edgeR, EnhancedVolcano,
pheatmap and annotables.
