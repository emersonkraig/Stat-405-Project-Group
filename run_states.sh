#!/bin/bash
set -euo pipefail

states=(
  ak al ar az ca co ct dc de fl ga hi ia id il in ks ky la
  ma md me mi mn mo ms mt nc nd ne nh nj nm nv ny oh ok or
  pa ri sc sd tn tx ut va vt wa wi wv wy
)

state=${states[$((SLURM_ARRAY_TASK_ID - 1))]}
archive="csv_h${state}.zip"
url="https://www2.census.gov/programs-surveys/acs/data/pums/2024/5-Year"

if [ ! -s "$archive" ]; then
  wget -nv --tries=3 --timeout=60 -O "${archive}.part" "$url/$archive"
  mv "${archive}.part" "$archive"
fi

Rscript analysis_part1.R "$archive"


