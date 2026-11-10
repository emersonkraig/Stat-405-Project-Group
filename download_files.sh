#!/bin/bash

# specific array task IDs: 0, 5, 10, 15
year=$(($SLURM_ARRAY_TASK_ID+2009))
mkdir $year
cd "$year"

wget "https://www2.census.gov/programs-surveys/acs/data/pums/${year}/5-Year/csv_hus.zip"
wget "https://www2.census.gov/programs-surveys/acs/data/pums/${year}/5-Year/csv_pus.zip"

unzip csv_hus.zip
unzip csv_pus.zip

# combine all the psam csv files into one
housing_file=$(ls *hus*.csv | head -n 1)
(head -n 1 "$housing_file" && tail -n +2 -q *hus*.csv) > housing.csv

person_file=$(ls *pus*.csv | head -n 1)
(head -n 1 "$person_file" && tail -n +2 -q *pus*.csv) > person.csv





