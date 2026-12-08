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
	cut -d ',' -f 2,6,8,9,12,19,22,31,40,47,71,99 $year/housing.csv > $year/processed_housing.csv
	cut -d ',' -f 2,73 $year/person.csv > $year/processed_person.csv
    else
	cut -d ',' -f 2,6,8,9,12,18,21,30,39,46,74,102 $year/housing.csv > $year/processed_housing.csv
	cut -d ',' -f 2,71 $year/person.csv > $year/processed_person.csv
    fi

    # for 2019 and 2024, append the adjusted income (since we will only be able to compare 2019 and 2024 for internet access)
    if [[ $year == 2019 || $year == 2024 ]]; then
	awk -F, -v OFS=, '
          { sub(/\r$/, "") }
          NR == 1 { print $0, "income_adj"; next }
          {
            if ($11 ~ /^-?[0-9]+$/ && $3 ~ /^[0-9]+$/ && $3 > 0)
              print $0, sprintf("%.2f", $11 * $3 / 1000000)
            else
              print $0, ""
          }' $year/processed_housing.csv > $year/tmp.csv
        mv $year/tmp.csv $year/processed_housing.csv
    fi
    
    echo "Processed the housing and person csv files for $year"
done

# combine the 2019 and 2024 household files
echo "period,STATE,income_adj,WIF,has_internet,WGTP" > combined_housing.csv

for year in 2019 2024
do
    awk -F, -v OFS=, -v p=$year '
      NR > 1 && $13 != "" && $5 ~ /^[1-3]$/ && $4 ~ /^[0-9]+$/ && $4 > 0 {
        print p, $2, $13, $12, ($5 <= 2 ? 1 : 0), $4
      }' $year/processed_housing.csv >> combined_housing.csv
done
echo "combined_housing.csv: $(($(wc -l < combined_housing.csv) - 1)) households"


    
# for the housing data, add a column with adjusted income
