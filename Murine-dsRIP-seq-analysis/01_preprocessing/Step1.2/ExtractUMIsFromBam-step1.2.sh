#!/bin/bash -l
#SBATCH --job-name="Step1.2-ExtractUMI"
#SBATCH --output="Step1.2.log"
#SBATCH --partition=shared
#SBATCH --time 00-03:30:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=15
#SBATCH --mem-per-cpu=4GB
#SBATCH --account=mjung9
#SBATCH --export=ALL
ml purge
ml own/0.1
module load fgbio

for i in Step1.1.1Output/*_L008_unmapped.bam
do
  	SAMPLE=$(echo ${i} | sed "s/_L008\_unmapped.bam//") 
  echo ${SAMPLE}_L008_unmapped.bam

fgbio ExtractUmisFromBam \
 --input=${SAMPLE}_L008_unmapped.bam \
 --output=${SAMPLE}_L008_unmapped_umi_extracted.bam \
-r 3M3S+T 3M3S+T \
-t RX \
-a true
mv ${SAMPLE}_L008_unmapped_umi_extracted.bam Step1.2Output/
done
