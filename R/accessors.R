#' Load one study
#'
#' Returns one study as a `TreeSummarizedExperiment`: ASV counts in the
#' `counts` assay, taxonomy and per-ASV annotations in `rowData()`, harmonised
#' sample metadata in `colData()`, and the study's registry entry, schema
#' version and provenance in `metadata()$curatedVaginalMicrobiomeData`.
#'
#' The file is downloaded on first use and cached afterwards; its MD5 is
#' checked against the [catalogue()] every time. See [dataBackend()] for
#' where files come from.
#'
#' @param study A study ID from [listStudies()].
#' @return A `TreeSummarizedExperiment`.
#' @export
#' @examples
#' ## Offline: serve the bundled example from a local folder.
#' ## With network access, just call getStudy("synthetic_example").
#' files <- catalogue()
#' row <- files[files$study_id == "synthetic_example" &
#'     files$prong == "treese", ]
#' dir <- tempfile()
#' dir.create(dir)
#' file.copy(system.file("extdata", "synthetic_example_tse.rds",
#'     package = "curatedVaginalMicrobiomeData"), file.path(dir, row$file_name))
#' old <- options(curatedVaginalMicrobiomeData.data_dir = dir)
#' tse <- getStudy("synthetic_example")
#' tse
#' options(old)
getStudy <- function(study) {
    path <- .fetch_file(.catalogue_row(study, "treese", "tse"))
    .read_tse(path)
}

#' Small example study (no download)
#'
#' The synthetic test study `synthetic_example` (30 ASVs, 12 samples), shipped
#' inside the package for examples, tests and offline exploration. It is made
#' up and has the same structure as real studies returned by [getStudy()].
#'
#' @return A `TreeSummarizedExperiment`.
#' @export
#' @examples
#' tse <- exampleStudy()
#' tse
#' table(SummarizedExperiment::rowData(tse)$deepest_rank)
exampleStudy <- function() {
    .read_tse(system.file("extdata", "synthetic_example_tse.rds",
        package = "curatedVaginalMicrobiomeData", mustWork = TRUE))
}

.read_tse <- function(path) {
    x <- readRDS(path)
    if (!methods::is(x, "TreeSummarizedExperiment"))
        stop("'", basename(path), "' is not a TreeSummarizedExperiment",
            call. = FALSE)
    x
}
