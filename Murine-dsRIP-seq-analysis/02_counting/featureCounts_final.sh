#!/bin/bash -l
#SBATCH --job-name="featureCounts_final"
#SBATCH --output="featureCounts_final.log"
#SBATCH --partition=shared
#SBATCH --time=00-15:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=15
#SBATCH --mem-per-cpu=4GB
#SBATCH --account=mjung9
#SBATCH --export=ALL

# ---------------------------------------------------------------------------------
# Murine BM dsRIP-seq: gene and TE read counting (final, as used for the manuscript)
#
# Cleaned version of counting.sh. The two featureCounts commands are IDENTICAL to the
# ones that produced:
#   count_tables/2025-09-11_raw_counts_genes_mouseBM.txt
#   count_tables/2025-09-11_raw_counts_te_mouseBM.txt
# (featureCounts v2.0.1; confirmed by the "# Program:" line in each output file).
#
# Removed from counting.sh: the cut/awk reformatting and merging of gene+TE tables.
# That step was NOT used downstream. Both R analyses (DESeq2 and edgeR/Tebaldi protocol)
# read the two raw featureCounts files above and merge them in R.
#
# Added: the BAM sorting step (originally run inside tetranscripts.sh) that creates
# UmiDedupOutput/sorted/*_deduped_sorted.bam, the input to featureCounts.
#
# Input : UmiDedupOutput/batch{1..5}/*_deduped.bam   (umi_tools dedup output)
# Annotation (Hammell lab TE GTF; GENCODE vM25 for genes):
#   genome/reference/used_for_featurecount/gencode.vM25.annotation.gtf
#   genome/reference/used_for_featurecount/GRCm38_GENCODE_rmsk_TE.gtf
# Options: -p paired-end (fragments, v2.0.1), -s 2 reverse-stranded,
#          -M count multimapping reads (no --fraction), -O count overlapping features
# ---------------------------------------------------------------------------------

ml purge
ml own/0.1
ml samtools/1.15.1
ml featurecounts

mkdir -p count_tables

#########################################
### Step A. Sort and index deduplicated BAMs
#########################################
mkdir -p UmiDedupOutput/sorted

for BAM in UmiDedupOutput/batch{1..5}/*_deduped.bam; do
  SAMPLE=$(basename "$BAM" .bam)
  SORTED_BAM="UmiDedupOutput/sorted/${SAMPLE}_sorted.bam"
  echo "Sorting: $SAMPLE"
  samtools sort -o "$SORTED_BAM" "$BAM"
  samtools index "$SORTED_BAM"
done

#########################################
### Step B. Gene read counting
#########################################
echo "### Counting gene reads..."

featureCounts -T 15 -p -s 2 -M -O \
 -F GTF \
 -t gene -g gene_name \
 -a genome/reference/used_for_featurecount/gencode.vM25.annotation.gtf \
 -o count_tables/2025-09-11_raw_counts_genes_mouseBM.txt \
 --extraAttributes gene_id,gene_type \
 UmiDedupOutput/sorted/*.bam

#########################################
### Step C. TE read counting (subfamily level)
#########################################
echo "### Counting TE reads..."

featureCounts -T 15 -p -s 2 -M -O \
 -F GTF \
 -t exon -g gene_id \
 -a genome/reference/used_for_featurecount/GRCm38_GENCODE_rmsk_TE.gtf \
 -o count_tables/2025-09-11_raw_counts_te_mouseBM.txt \
 --extraAttributes family_id,class_id \
 UmiDedupOutput/sorted/*.bam

echo "Done. Raw count tables are in count_tables/ (merge gene + TE tables in R)."
