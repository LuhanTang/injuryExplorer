# utils_data.R

load_injuries_data <- function() {
  data_path <- system.file("extdata", "injuries.tsv.gz", package = "injuryExplorer")
  if (!nzchar(data_path)) {
    stop("Cannot find inst/extdata/injuries.tsv.gz in package.")
  }
  readr::read_tsv(data_path, show_col_types = FALSE)
}
