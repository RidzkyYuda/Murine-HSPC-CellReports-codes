#!/bin/bash -l
#SBATCH --job-name="Step1.5MergeBAM_batch3"
#SBATCH --output="Step1.5_batch3.log"
#SBATCH --partition=shared
#SBATCH --time=00-04:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --mem=16GB
#SBATCH --account=mjung9
#SBATCH --export=ALL

# Load required modules
ml purge
ml gcc/9.3.0
ml picard
ml gatk

# Set reference paths
REFERENCE_FA="genome/reference/mm10.fa"
REFERENCE_DICT="genome/reference/mm10.dict"

# Create reference sequence dictionary if missing
if [[ ! -f "$REFERENCE_DICT" ]]; then
  echo "📘 Creating sequence dictionary for reference genome..."
  picard CreateSequenceDictionary \
    R="$REFERENCE_FA" \
    O="$REFERENCE_DICT"
fi

# Create output directory
mkdir -p Step1.5Output/batch3

# Loop through aligned BAMs for batch3
for ALIGNED in Step1.4Output/batch3/*_Aligned.sortedByCoord.out.bam; do
    SAMPLE=$(basename "$ALIGNED" _Aligned.sortedByCoord.out.bam)

    UNMAPPED="Step1.2Output/batch3/${SAMPLE}_unmapped_umi_extracted.bam"
    MERGED="Step1.5Output/batch3/${SAMPLE}_umi_extracted_aligned_merged.bam"

    echo "🔄 Merging sample: $SAMPLE"
    echo "  ➤ Aligned:   $ALIGNED"
    echo "  ➤ Unmapped:  $UNMAPPED"
    echo "  ➤ Output:    $MERGED"

    # Check that unmapped BAM exists
    if [[ ! -f "$UNMAPPED" ]]; then
        echo "❌ ERROR: Unmapped BAM not found for $SAMPLE. Skipping."
        continue
    fi

    # Run GATK MergeBamAlignment
    gatk MergeBamAlignment \
      --UNMAPPED_BAM "$UNMAPPED" \
      --ALIGNED_BAM "$ALIGNED" \
      --OUTPUT "$MERGED" \
      --REFERENCE_SEQUENCE "$REFERENCE_FA" \
      --SORT_ORDER "queryname" \
      --ATTRIBUTES_TO_RETAIN X0 \
      --ATTRIBUTES_TO_REMOVE NM \
      --ATTRIBUTES_TO_REMOVE MD \
      --ALIGNED_READS_ONLY true \
      --MAX_INSERTIONS_OR_DELETIONS -1 \
      --PRIMARY_ALIGNMENT_STRATEGY MostDistant \
      --ALIGNER_PROPER_PAIR_FLAGS true \
      --CLIP_OVERLAPPING_READS false

    # Check if output was successfully created
    if [[ $? -eq 0 && -s "$MERGED" ]]; then
        echo "✅ Successfully merged: $SAMPLE"
    else
        echo "❌ Failed to create merged BAM for $SAMPLE"
        rm -f "$MERGED"
    fi

    echo "---------------------------------------------"
done

echo "🎉 All merging complete for batch3."
