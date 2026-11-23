files <- Sys.glob("csv_h??_cells.csv")
if (length(files) != 51L) {
  stop("Expected 51 state files, found ", length(files), ".")
}

cells <- do.call(rbind, lapply(files, read.csv))
stopifnot(length(unique(cells$STATE)) == 51L)

bands <- c("Under $25,000", "$25,000–49,999", "$50,000–99,999",
           "$100,000–149,999", "$150,000 or more")
cells$income_band <- factor(cells$income_band, levels = bands)
stopifnot(!anyNA(cells$income_band))

overall <- aggregate(
  cbind(sample_n, internet_weight, WGTP) ~ income_band,
  data = cells, FUN = sum
)
overall$worker_group <- "All"

by_worker <- aggregate(
  cbind(sample_n, internet_weight, WGTP) ~ income_band + WIF,
  data = cells, FUN = sum
)
by_worker$worker_group <- ifelse(by_worker$WIF == 3, "3+", as.character(by_worker$WIF))

columns <- c("income_band", "worker_group", "sample_n", "internet_weight", "WGTP")
national <- rbind(overall[columns], by_worker[columns])
national$access_pct <- round(100 * national$internet_weight / national$WGTP, 2)

write.csv(national, "national_access_by_income.csv", row.names = FALSE)
write.csv(cells, "state_income_worker_totals.csv", row.names = FALSE)
print(head(national, 5), row.names = FALSE)
