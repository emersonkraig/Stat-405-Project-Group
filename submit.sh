#!/bin/bash

rm -rf slurm_out

mkdir slurm_out

# download data
jobId1=$(sbatch --partition short \
                --array=0,5,10,15 \
                --output="slurm_out/slurm-%A_%a.out" \
                --error="slurm_out/slurm-%A_%a.err" \
                download_files.sh)
