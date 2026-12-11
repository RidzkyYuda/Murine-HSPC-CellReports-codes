#!/bin/bash -l
#SBATCH --job-name="Step1.4-Mapping_batch5"
#SBATCH --output="Step1.4.log5"
#SBATCH --partition=parallel
#SBATCH --time=00-06:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=15
#SBATCH --mem-per-cpu=4GB
#SBATCH --account=mjung9
#SBATCH --export=ALL

ml purge
ml samtools/1.15.1
ml STAR/2.7.10a

mkdir -p Step1.4Output/batch5  # ensure output dir exists

# Uncomment to generate STAR genome index (only once)
# STAR \
#   --runThreadN 15 \
#   --runMode genomeGenerate \
#   --genomeDir genome/reference/STAR_index \
#   --genomeFastaFiles genome/reference/mm10.fa \
#   --sjdbGTFfile genome/reference/mm10.refGene.gtf \
#   --sjdbOverhang 99

# Loop through all R1 files
for R1 in Step1.3Output/batch5/*_umi_extracted_trimmed_R1.fastq; do
    SAMPLE=$(basename "$R1" _umi_extracted_trimmed_R1.fastq)
    R2="Step1.3Output/batch5/${SAMPLE}_umi_extracted_trimmed_R2.fastq"

    echo "Processing $SAMPLE..."

    OUT_PREFIX="Step1.4Output/batch5/${SAMPLE}_"

    STAR \
      --genomeDir genome/reference/STAR_index \
      --readFilesIn "$R1" "$R2" \
      --runThreadN 15 \
      --outFileNamePrefix "$OUT_PREFIX" \
      --outSAMtype BAM SortedByCoordinate \
      --outSAMattributes NH HI AS nM XS \
      --outSAMstrandField None \
      --twopassMode Basic \
      --outSAMmultNmax -1 \
      --outFilterMultimapNmax 100 \
      --winAnchorMultimapNmax 200

    # Optional: Check if STAR succeeded
    if [[ ! -f "${OUT_PREFIX}Aligned.sortedByCoord.out.bam" ]]; then
        echo "❌ ERROR: STAR failed for $SAMPLE"
    else
        echo "✅ Finished STAR for $SAMPLE."
    fi
done
