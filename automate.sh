#!/bin/bash
set -euo pipefail

rm -rf slurm_out
mkdir -p slurm_out


# download data
jobId1=$(sbatch --partition=short \
		--array=0,5,10,15 \
		--output="slurm_out/slurm-%A_%a.out" \
		--error="slurm_out/slurm-%A_%a.err" \
		download_files.sh)

jobId1=$(echo $jobId1 | sed 's/Submitted batch job //')

# filter for the columns we want to use
jobId2=$(sbatch --partition=short \
                --output="slurm_out/slurm-%j.out" \
                --error="slurm_out/slurm-%j.err" \
		--dependency=afterok:$jobId1 \
		preprocess.sh)

jobId2=$(echo $jobId2 | sed 's/Submitted batch job //')

# add run states and merge states workflows
jobId3=$(sbatch --partition=short \
		--array=1-51 \
		--output="slurm_out/state-%j.out" \
		--error="slurm_out/state-%j.err" \
		--dependency=afterok:$jobId2 \
		run_states.sh)

jobId3=$(echo $jobId3 | sed 's/Submitted batch job //')

jobId4=$(sbatch --partition=short \
                --output="slurm_out/merge-%j.out" \
                --error="slurm_out/merge-%j.err" \
                --dependency=afterok:$jobId3 \
                --wrap="Rscript merge_states.R")
