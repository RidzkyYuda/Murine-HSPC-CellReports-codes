# Murine bone marrow dsRIP-seq (J2-RIP) pipeline

Code for the murine BM dsRIP-seq analysis (Yuda et al., Cell Reports revision). Libraries: 20 paired-end
libraries, 10 mice (RY71-RY75 Control, RY76-RY80 Alcohol), each with a J2 dsRIP ("dsRNA") and an INPUT library.

All preprocessing scripts are SLURM jobs written for a cluster with `module`-managed tools; there is one script
per batch (batch1-batch5) that differs only in the batch folder name.

## Pipeline overview

| Step | Folder / script | Tool (version) | What it does |
|---|---|---|---|
| 1.1 | `Step1.1/FASTQtoUnmappedBAM-step1.1_batch*.sh` | GATK `FastqToSam` (Picard) | R1/R2 FASTQ pair -> unmapped BAM |
| 1.2 | `Step1.2/ExtractUMIsFromBam-step1.2.sh` | fgbio `ExtractUmisFromBam` | Read structure `3M3S+T` on both reads (3-nt UMI, 3 nt skipped, rest = template); UMI stored in `RX` tag, appended to read name (`-a true`) |
| 1.3 | `Step1.3/BamToFastq_step1-3new_batch*.sh` | GATK `SamToFastq`; fastp 0.23.2 | uBAM -> FASTQ; then fastp: `-g -W 5 -q 20 -u 40 -x -3 -l 75 -c` (poly-G/poly-X trimming, 3' window quality trimming, min length 75, overlap correction) |
| 1.4 | `Step1.4/STARStep1.4_batch*.sh` | STAR 2.7.10a, samtools 1.15.1 | Alignment to mm10, 2-pass (`--twopassMode Basic`), `--outFilterMultimapNmax 100`, `--winAnchorMultimapNmax 200`, `--outSAMmultNmax -1`, index built with `mm10.refGene.gtf`, `--sjdbOverhang 99` |
| 1.5 | `Step1.5/merged.bam.step1-5_copy*.sh` | GATK `MergeBamAlignment` | Re-attaches the UMI (`RX`) tag from the uBAM to the STAR BAM (`--ALIGNED_READS_ONLY true`, `--PRIMARY_ALIGNMENT_STRATEGY MostDistant`) |
| 2 | `UmiDedup/UmiDeduplications.batch*.sh` | samtools 1.15.1; UMI-tools | Coordinate sort, index, then `umi_tools dedup --umi-tag=RX --extract-umi-method=tag --method=directional` (run without `--paired`) |
| 3 | `UmiDedup/featureCounts_final.sh` | samtools; Subread featureCounts v2.0.1 | Sorts deduplicated BAMs, then counts genes and TEs (see below) |

Notes on the preprocessing scripts:

- `Step1.2/ExtractUMIsFromBam-step1.2.sh` is a single template (lane L008 only). Edit its input and output folders per batch;
  later steps expect `Step1.2Output/batchN/`.
- File names carry the lane tag `_L008_` from Step 1.2 onward.

## Read counting (`UmiDedup/featureCounts_final.sh`)

A featureCounts runs on the same deduplicated BAMs, with `-p -s 2 -M -O` (paired-end fragments, reverse-stranded,
multimapping reads counted, overlapping features counted; no `--fraction`):

- Genes: GENCODE vM25 (`-t gene -g gene_name`)
- TEs: Hammell lab `GRCm38_GENCODE_rmsk_TE.gtf` (`-t exon -g gene_id`, i.e. TE subfamilies; `family_id` and `class_id` kept as extra attributes)

Outputs: `2025-09-11_raw_counts_genes_mouseBM.txt` and `2025-09-11_raw_counts_te_mouseBM.txt`. The R analyses read
these raw files and merge genes and TEs in R. The combined/"cleaned"/"fixed" matrices found in older folders were not
used for any figure and are not part of the pipeline.

## Downstream R analyses

1. **DESeq2 analysis** (`2026-04-21_dsRIP-seq_DESEq2_Analysis`): combined gene + TE matrix, CPM > 1 in at least 4 libraries,
   `design = ~condition` (four groups: dsRIP/INPUT x Control/Alcohol), `DESeq(test = "LRT", reduced = ~1)`, log2 fold change taken
   from the dsRIP Alcohol vs Control coefficient. Note that the adjusted p-value of this test is the LRT p-value over all four groups.
   `S6C_reproducible.Rmd` regenerates Figure S6C (TE subfamilies per class, up/down, padj <= 0.01 and |log2 fold change| > 0.02) from the raw
   featureCounts tables; its validation chunk reproduces all eight bars of the submitted figure. An optional section (off by default)
   compares the submitted analysis with a pairwise Wald contrast and a dsRIP-only model. The exploratory chunks of the original
   `2026-04-21_dsRIP-seq_DESEq2_Analysis.script.rmd` (volcano, heatmaps) are retained as run; its TE class barplot chunk is superseded by `S6C_reproducible.Rmd`.
   
3. **edgeR analysis following the Tebaldi protocol** (`2025-09-12_Mouse_BM_dsRIP_Analysis_Tebaldi_Protocol`):
   `filterByExpr`, TMM, quasi-likelihood fit (`glmQLFit(robust = TRUE)`). Selection 1 = dsRIP over INPUT (p < 0.05);
   Selection 2 = interaction, (dsRIP OA - dsRIP OC) - (INPUT OA - INPUT OC) (p < 0.05); both require average CPM >= 0.5 and a positive
   log2 fold change; p-values are unadjusted. Table S5 = Selection 1 AND Selection 2 (660 features: 586 genes, 74 TE subfamilies).
   Used for Figure S6D, S6E and Table S5. `S6DE_reproducible.Rmd` regenerates these from the raw count tables.
   `Fig5C_reproducible.Rmd` draws the composition of the dsRNA-enriched features (biotype and TE class) from the same selection tables, using the
   660 features of Table S5. The panel printed in the paper was made from an earlier, unsaved version of this list; the regenerated panel is very
   similar (TEs 11.2% and the second-largest category) but differs in minor categories (Table S5 has no SINE and no misc_RNA).

## Reproducibility notes

- The submitted results were produced with R 4.2.1 and edgeR 3.40.2. 
- Tool versions: STAR 2.7.10a, samtools 1.15.1, fastp 0.23.2, featureCounts 2.0.1. GATK/Picard, fgbio and UMI-tools were loaded as
  cluster modules without a pinned version; record the versions from `module list` on the cluster you use.
- Reference files (mm10 FASTA, `mm10.refGene.gtf`, `gencode.vM25.annotation.gtf`, `GRCm38_GENCODE_rmsk_TE.gtf`) are not included.
  The TE annotation is from the Hammell lab (https://hammelllab.labsites.cshl.edu/software/).

