#!/bin/bash -l
#SBATCH --job-name="TEtranscript"
#SBATCH --output="TEtranscriptLog"
#SBATCH --partition=defq
#SBATCH --time 00-05:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --account=mjung9
#SBATCH --cpus-per-task=40
#SBATCH --export=ALL
ml restore
module load tetranscripts

TEtranscripts -t HSC_4_50mM.Aligned.out.bam HSC_5_50mM.Aligned.out.bam HSC_6_50mM.Aligned.out.bam -c HSC_1_0mM.Aligned.out.bam HSC_2_0mMAligned.out.bam HSC_3_0mM.Aligned.out.bam --GTF gencode.v44.chr_patch_hapl_scaff.annotation.gtf --TE GRCh38_GENCODE_rmsk_TE.gtf 
