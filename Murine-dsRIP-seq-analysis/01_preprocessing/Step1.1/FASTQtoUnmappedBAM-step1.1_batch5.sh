#!/bin/bash -l
#SBATCH --job-name="Step1.1"
#SBATCH --output="Step1.log5"
#SBATCH --partition=shared
#SBATCH --time 00-07:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=15
#SBATCH --mem-per-cpu=4GB
#SBATCH --account=mjung9
#SBATCH --export=ALL
ml purge
gcc/9.3.0
module load picard
module load gatk

for i in fastq_files_mouse_bm/batch5/*_R1_001.fastq.gz
do
	SAMPLE=$(echo ${i} | sed "s/_R1\_001.fastq.gz//") 
  echo ${SAMPLE}_R1_001.fastq.gz ${SAMPLE}_R2_001.fastq.gz

gatk FastqToSam \
 -F1 ${SAMPLE}_R1_001.fastq.gz \
 -F2 ${SAMPLE}_R2_001.fastq.gz \
 -O ${SAMPLE}_unmapped.bam -SM ${SAMPLE}_
mv ${SAMPLE}_unmapped.bam Step1.1Output/
done

