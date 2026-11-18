#!/bin/bash

rm -rf slurm_out

mkdir slurm_out

# download data
jobId1=$(sbatch --partition short \
                --array=0,5,10,15 \
                --output="slurm_out/slurm-%A_%a.out" \
                --error="slurm_out/slurm-%A_%a.err" \
                download_files.sh)

jobId1=$(echo $jobId1 | sed 's/Submitted batch job //')

# filter for the columns we want to use
jobId2=$(sbatch --partition short \
		--output="slurm_out/slurm-%j.out" \
		--error="slurm_out/slurm-%j.err" \
		--dependency=afterok:$jobId1 \
		preprocess.sh)

jobId2=$(echo $jobId2 | sed 's/Submitted batch job //')
