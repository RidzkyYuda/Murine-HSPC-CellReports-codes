#!/bin/bash -l
#SBATCH --job-name="MappingRefGenome"
#SBATCH --output="StarMapping"
#SBATCH --partition=defq
#SBATCH --time 00-03:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=3
#SBATCH --account=mjung9
#SBATCH --cpus-per-task=15
#SBATCH --export=ALL
ml restore
module load STAR/2.7.10a
module load samtools
#do STAR mapping for each pair one-by-one by doing looping

for i in *_1.trimmed.fq.gz
do
  SAMPLE=$(echo ${i} | sed "s/_1.trimmed\.fq\.gz//") 
  echo ${SAMPLE}_1.trimmed.fq.gz ${SAMPLE}_2.trimmed.fq.gz
STAR --runThreadN 15 --genomeDir STAR_index/ --sjdbGTFfile gencode.v44.chr_patch_hapl_scaff.annotation.gtf --sjdbOverhang 100 --readFilesIn ${SAMPLE}_R1.trimmed.fq.gz ${SAMPLE}_R2.trimmed.fq.gz --readFilesCommand zcat --outSAMtype BAM Unsorted --winAnchorMultimapNmax 200 --outFilterMultimapNmax 100 --outFileNamePrefix mapped/${SAMPLE}. 
done
