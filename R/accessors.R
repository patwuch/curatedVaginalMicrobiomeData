#' Load a data resource
#'
#' Returns the R object for one resource listed in [listResources()]. Where
#' the file comes from (local folder, Zenodo download, or ExperimentHub) is
#' decided by [dataBackend()]; the result is the same object in every case.
#'
#' @param title Exact resource title, see [listResources()].
#' @return The stored object, e.g. a `SummarizedExperiment`, or a file path
#'   for resources with `DispatchClass` `"FilePath"`.
#' @export
#' @examples
#' ## Offline demo: serve the bundled example from a temporary local folder.
#' ## With real data, just call getResource("sampleCounts_v1").
#' dir <- tempfile()
#' dir.create(dir)
#' saveRDS(exampleCounts(), file.path(dir, "sampleCounts_v1.rds"))
#' old <- options(curatedVaginal16SMicrobiomeData.data_dir = dir)
#' se <- getResource("sampleCounts_v1")
#' se
#' options(old)
getResource <- function(title) {
    .fetch(.record(title))
}

#' Simulated counts (full resource)
#'
#' Convenience accessor for the counts resource. Downloads on first use
#' (unless a local data folder is set) and is cached afterwards.
#'
#' @param version Resource version, e.g. `"v1"`. Old versions stay available
#'   so analyses remain reproducible.
#' @return A `SummarizedExperiment` with a `counts` assay and sample
#'   annotation in `colData()`.
#' @export
#' @examples
#' ## Offline demo using a temporary local folder; see getResource().
#' dir <- tempfile()
#' dir.create(dir)
#' saveRDS(exampleCounts(), file.path(dir, "sampleCounts_v1.rds"))
#' old <- options(curatedVaginal16SMicrobiomeData.data_dir = dir)
#' se <- sampleCounts()
#' dim(se)
#' options(old)
sampleCounts <- function(version = "v1") {
    getResource(paste0("sampleCounts_", version))
}

#' Tiny example dataset (no download)
#'
#' A 20-gene by 6-sample subset of [sampleCounts()], shipped inside the
#' package for examples, tests and quick exploration offline.
#'
#' @return A `SummarizedExperiment`.
#' @export
#' @examples
#' se <- exampleCounts()
#' se
#' table(se$condition)
exampleCounts <- function() {
    readRDS(system.file("extdata", "example_small.rds",
                        package = "curatedVaginal16SMicrobiomeData", mustWork = TRUE))
}
