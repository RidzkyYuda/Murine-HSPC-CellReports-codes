#!/bin/bash -l
#SBATCH --job-name="UmiDedup_batch2"
#SBATCH --output="UmiDedup_batch2.log"
#SBATCH --partition=shared
#SBATCH --time=00-08:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=5
#SBATCH --mem=8GB
#SBATCH --account=mjung9
#SBATCH --export=ALL

# Load environment with umi_tools and samtools
ml purge
ml samtools/1.15.1
module load own umi_env  # Assumes this loads the conda environment with umi_tools

# Output directory
mkdir -p UmiDedupOutput/batch2

for INPUT in Step1.5Output/batch2/*_umi_extracted_aligned_merged.bam; do
  SAMPLE=$(basename "$INPUT" _umi_extracted_aligned_merged.bam)
  SORTED_INPUT="UmiDedupOutput/batch2/${SAMPLE}_sorted.bam"
  OUTPUT="UmiDedupOutput/batch2/${SAMPLE}_deduped.bam"

  echo "🔄 Processing sample: $SAMPLE"
  echo "  ➤ Input:    $INPUT"
  echo "  ➤ Output:   $OUTPUT"

  # Step 1: Sort BAM by coordinate
  samtools sort -o "$SORTED_INPUT" "$INPUT"

  # Step 2: Index the sorted BAM file
  samtools index "$SORTED_INPUT"

  # Step 3: Deduplicate using UMI-tools
  umi_tools dedup \
    -I "$SORTED_INPUT" \
    -S "$OUTPUT" \
    --umi-tag=RX \
    --method=directional \
    --extract-umi-method=tag

  # Step 4: Check if deduplication succeeded
  if [[ $? -eq 0 && -s "$OUTPUT" ]]; then
    echo "✅ Successfully deduplicated: $SAMPLE"
    rm "$SORTED_INPUT" "${SORTED_INPUT}.bai"
  else
    echo "❌ Deduplication failed: $SAMPLE"
    rm -f "$OUTPUT" "$SORTED_INPUT" "${SORTED_INPUT}.bai"
  fi

  echo "--------------------------------------"
done

echo "🎉 UMI deduplication completed for batch2."
