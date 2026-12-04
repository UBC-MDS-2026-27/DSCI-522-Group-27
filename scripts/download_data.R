library(docopt)
# Downloading raw data
# The download is skipped if the file is already present, so re-knitting doesn't
# hit the server each time.
usage <- "Download and extract the UCI Bank Marketing dataset.

Usage:
  download_data.R --url=<url> --output-dir=<dir>
  download_data.R (-h | --help)

Options:
  --url=<url>         URL of the Bank Marketing ZIP archive.
  --output-dir=<dir>  Directory for the downloaded and extracted files.
  -h --help           Show this help message.
"

args <- docopt::docopt(usage)
data_url <- args[["url"]]
raw_dir <- args[["output_dir"]]
dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)

zip_path <- file.path(raw_dir, "bank+marketing.zip")

if (!file.exists(zip_path)) {
  options(timeout = max(300, getOption("timeout")))   # slow connections
  download.file(data_url, destfile = zip_path, mode = "wb")
}

# Unzip the outer archive, then the inner bank.zip (skipped if already extracted)
if (!file.exists(file.path(raw_dir, "bank-full.csv"))) {
  unzip(zip_path, exdir = raw_dir)
  inner_zip <- file.path(raw_dir, "bank.zip")
  if (file.exists(inner_zip)) unzip(inner_zip, exdir = raw_dir)
}

raw_csv <- list.files(raw_dir, pattern = "^bank-full\\.csv$",
                      recursive = TRUE, full.names = TRUE)[1]
stopifnot("bank-full.csv not found after unzipping" = !is.na(raw_csv))