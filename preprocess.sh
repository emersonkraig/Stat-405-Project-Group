#!/bin/bash

# clean each csv in each folder

for year in 2009 2014 2019 2024
do

    if [[ $year == 2009 ]]; then
	cut -d ',' -f 1,6,8,47,73 $year/housing.csv > $year/processed_housing.csv
	cut -d ',' -f 1,52 $year/person.csv > $year/processed_person.csv
    elif [[ $year == 2014 ]]; then
	cut -d ',' -f 1,8,10,55,82 $year/housing.csv > $year/processed_housing.csv
	cut -d ',' -f 1,74 $year/person.csv > $year/processed_person.csv
    elif [[ $year == 2019 ]]; then
	cut -d ',' -f 2,6,8,12,19,22,31,40,47,71,99 $year/housing.csv > $year/processed_housing.csv
	cut -d ',' -f 2,73 $year/person.csv > $year/processed_person.csv
    else
	cut -d ',' -f 2,6,8,12,18,21,30,39,46,74,102 $year/housing.csv > $year/processed_housing.csv
	cut -d ',' -f 2,71 $year/person.csv > $year/processed_person.csv
    fi

    echo "Processed the housing and person csv files for $year"
done
    
# for the housing data, add a column with adjusted income
