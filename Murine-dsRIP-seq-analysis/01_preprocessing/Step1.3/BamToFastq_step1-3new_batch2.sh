#!/bin/bash -l
#SBATCH --job-name="Step1.3"
#SBATCH --output="Step1.3.log2"
#SBATCH --partition=parallel
#SBATCH --time=00-05:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=15
#SBATCH --mem-per-cpu=4GB
#SBATCH --account=mjung9
#SBATCH --export=ALL

# Load modules for Step 1
ml purge
ml gcc/9.3.0
module load picard
module load gatk

# Create output directory if it doesn't exist
mkdir -p Step1.3Output/batch2

# Step 1: Convert BAM to FASTQ
for i in Step1.2Output/batch2/*_L008_unmapped_umi_extracted.bam
do
    SAMPLE=$(echo "${i}" | sed "s/_L008_unmapped_umi_extracted.bam//")
    echo "${SAMPLE}_L008_unmapped_umi_extracted.bam"

    gatk SamToFastq \
        --INPUT "${SAMPLE}_L008_unmapped_umi_extracted.bam" \
        -F "${SAMPLE}_L008_umi_extracted_R1.fastq" \
        -F2 "${SAMPLE}_L008_umi_extracted_R2.fastq" \
        --CLIPPING_ATTRIBUTE XT --CLIPPING_ACTION 2

    mv "${SAMPLE}_L008_umi_extracted_R1.fastq" Step1.3Output/batch2/
    mv "${SAMPLE}_L008_umi_extracted_R2.fastq" Step1.3Output/batch2/
done

# Load all required modules for fastp
ml GCC/11.3.0
ml GCC/12.2.0
ml GCC/12.3.0
ml GCC/13.2.0
ml foss/2022a
ml foss/2022b
ml foss/2023a
ml gfbf/2022b
ml gfbf/2023a
ml gfbf/2023b
ml intel/2019a
ml intel/2020a
ml intel/2023a
ml intel/2023b
ml zstd/fastp/0.23.2-GCC-11.3.0

# Step 2: Run fastp for trimming
for i in Step1.3Output/batch2/*_L008_umi_extracted_R1.fastq
do
    SAMPLE=$(echo "${i}" | sed "s/_L008_umi_extracted_R1.fastq//")
    echo "${SAMPLE}_L008_umi_extracted_R1.fastq ${SAMPLE}_L008_umi_extracted_R2.fastq"

    fastp \
        -i "${SAMPLE}_L008_umi_extracted_R1.fastq" \
        -o "${SAMPLE}_L008_umi_extracted_trimmed_R1.fastq" \
        -I "${SAMPLE}_L008_umi_extracted_R2.fastq" \
        -O "${SAMPLE}_L008_umi_extracted_trimmed_R2.fastq" \
        -g -W 5 -q 20 -u 40 -x -3 -l 75 -c \
        -j "${SAMPLE}_fastp.json" \
        -h "${SAMPLE}_fastp.html" \
        -w 12

    rm "${SAMPLE}_L008_umi_extracted_R1.fastq"
    rm "${SAMPLE}_L008_umi_extracted_R2.fastq"
done
