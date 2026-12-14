#!/bin/bash -l
#SBATCH --job-name="Clipping"
#SBATCH --output="Clippinglogfile"
#SBATCH --partition=defq
#SBATCH --time 00-01:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=5
#SBATCH --account=mjung9
#SBATCH --cpus-per-task=7
#SBATCH --export=ALL
ml restore
module load cutadapt
#####do quality modification by removing low quality bases with threshold 20, and then pipe into adapter trimming step at 3'-end of both paired-end reads, then filter out any reads having sequence length the same or less than 25


for i in /scratch4/mjung9/ryuda1/YejiBulkRNAseqPreprocessingforTEsandGenes/RawFastqFiles/*_1.fq.gz
do
  SAMPLE=$(echo ${i} | sed "s/_1\.fq\.gz//") 
  echo ${SAMPLE}_1.fq.gz ${SAMPLE}_2.fq.gz
cutadapt -q 20 --cores=7 -a AGATCGGAAGAGC -A  AGATCGGAAGAGC --action=trim -m 25 -o ${SAMPLE}_1.trimmed.fq.gz -p ${SAMPLE}_2.trimmed.fq.gz ${SAMPLE}_1.fq.gz ${SAMPLE}_2.fq.gz
done


