args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L) stop("Give one state housing ZIP file.")

archive <- args[1]
members <- unzip(archive, list = TRUE)$Name
member <- grep("^psam_h[0-9]{2}\\.csv$", members, value = TRUE)
if (length(member) != 1L) stop("Expected one state housing CSV inside the ZIP.")

# Read only the six columns we need.
columns <- c("STATE", "HINCP", "ADJINC", "ACCESSINET", "WIF", "WGTP")
header <- names(read.csv(unz(archive, member), nrows = 0))
types <- ifelse(header %in% columns, "numeric", "NULL")
housing <- read.csv(unz(archive, member), colClasses = types)
# Keep eligible family households and calculate the weighted access rate.
wi <- subset(housing, WGTP > 0 & WIF %in% 0:3 &
             ACCESSINET %in% 1:3 & !is.na(HINCP) & ADJINC > 0)
has_internet <- wi$ACCESSINET %in% c(1, 2)
rate <- sum(wi$WGTP[has_internet]) / sum(wi$WGTP)

cat("Households in sample:", nrow(wi), "\n")
cat("Weighted internet access:", round(100 * rate, 2), "%\n")

# Convert household income to 2024 dollars and create income bands.
wi$income_2024 <- wi$HINCP * wi$ADJINC / 1000000

wi$income_band <- cut(
  wi$income_2024,
  breaks = c(-Inf, 25000, 50000, 100000, 150000, Inf),
  labels = c("Under $25,000", "$25,000–49,999", "$50,000–99,999",
             "$100,000–149,999", "$150,000 or more"),
  right = FALSE
)

# Keep the numerator and denominator so we can combine states later.
wi$internet_weight <- wi$WGTP * has_internet

by_income <- aggregate(
  cbind(internet_weight, WGTP) ~ income_band,
  data = wi, FUN = sum
)
by_income$access_pct <- round(100 * by_income$internet_weight / by_income$WGTP, 2)

wi$sample_n <- 1L

by_workers <- aggregate(
  cbind(sample_n, internet_weight, WGTP) ~ STATE + income_band + WIF,
  data = wi, FUN = sum
)
by_workers$access_pct <- round(100 * by_workers$internet_weight / by_workers$WGTP, 2)

print(by_income[c("income_band", "access_pct")], row.names = FALSE)
print(head(by_workers[c("income_band", "WIF", "access_pct")]), row.names = FALSE)

output <- sub("\\.zip$", "_cells.csv", basename(archive))
write.csv(
  by_workers[c("STATE", "income_band", "WIF", "sample_n", "internet_weight", "WGTP")],
  output,
  row.names = FALSE
)
