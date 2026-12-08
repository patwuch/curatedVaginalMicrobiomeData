## The ONLY place in the package that knows where the data lives.
##
## Phase 1 (now):   "local" - a folder on disk, e.g. your OneDrive-synced folder
## Phase 2 (later): "url"   - files on Zenodo, downloaded once and cached
## Phase 3 (final): "hub"   - Bioconductor ExperimentHub
##
## Moving between phases changes configuration (or one default below),
## never the user-facing functions in accessors.R.

#' Where does curatedVaginal16SMicrobiomeData get its data from?
#'
#' The data source is chosen in this order:
#' 1. If a local data folder is set, files are read from there. Set it with
#'    `options(curatedVaginal16SMicrobiomeData.data_dir = ...)` or the
#'    `CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR` environment variable.
#' 2. Otherwise the option `curatedVaginal16SMicrobiomeData.backend`
#'    (default `"url"`) decides between
#'    `"url"` (download from the location in `metadata.csv`, e.g. Zenodo, and
#'    cache with BiocFileCache) and `"hub"` (Bioconductor ExperimentHub).
#'
#' @return One of `"local"`, `"url"` or `"hub"`.
#' @export
#' @examples
#' dataBackend()
dataBackend <- function() {
    if (nzchar(.local_dir()))
        return("local")
    backend <- getOption("curatedVaginal16SMicrobiomeData.backend", "url")
    match.arg(backend, c("url", "hub"))
}

.local_dir <- function() {
    getOption(
        "curatedVaginal16SMicrobiomeData.data_dir",
        Sys.getenv("CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR", "")
    )
}

## Fetch one resource (a one-row metadata data.frame) and return the R object.
.fetch <- function(record) {
    switch(dataBackend(),
        local = .load_file(.local_path(record), record),
        url   = .load_file(.cached_download(record), record),
        hub   = .from_hub(record)
    )
}

.local_path <- function(record) {
    path <- file.path(.local_dir(), basename(record$RDataPath))
    if (!file.exists(path))
        stop("'", basename(path), "' not found in local data folder '",
            .local_dir(), "'. Run inst/scripts/make-data.R, or unset ",
            "CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR to download instead.",
            call. = FALSE)
    path
}

.cached_download <- function(record) {
    url <- paste0(record$Location_Prefix, record$RDataPath)
    if (grepl("XXXXXXX", url, fixed = TRUE))
        stop("resource '", record$Title, "' is not published yet ",
            "(placeholder URL in metadata.csv). Set ",
            "CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR ",
            "to a local copy of the data.", call. = FALSE)
    bfc <- BiocFileCache::BiocFileCache(
        cache = tools::R_user_dir("curatedVaginal16SMicrobiomeData",
            which = "cache"),
        ask = FALSE)
    path <- BiocFileCache::bfcrpath(bfc, url)
    .check_md5(path, record)
    path
}

.check_md5 <- function(path, record) {
    expected <- record$md5
    if (is.null(expected) || is.na(expected) || !nzchar(expected))
        return(invisible(TRUE))
    if (!identical(unname(tools::md5sum(path)), expected))
        stop("checksum mismatch for '", record$Title, "'; the cached file ",
            "may be corrupt. Remove it with BiocFileCache::bfcremove().",
            call. = FALSE)
    invisible(TRUE)
}

## Mirrors ExperimentHub's DispatchClass so behaviour is identical across
## phases: "Rds" -> readRDS(), "FilePath" -> return the local path.
.load_file <- function(path, record) {
    switch(record$DispatchClass,
        Rds      = readRDS(path),
        FilePath = path,
        stop("unsupported DispatchClass '", record$DispatchClass, "'",
            call. = FALSE)
    )
}

.from_hub <- function(record) {
    if (!requireNamespace("ExperimentHub", quietly = TRUE) ||
        !requireNamespace("AnnotationHub", quietly = TRUE))
        stop("install ExperimentHub to use the 'hub' backend", call. = FALSE)
    eh <- ExperimentHub::ExperimentHub()
    hits <- AnnotationHub::query(eh,
        c("curatedVaginal16SMicrobiomeData", record$Title))
    hits <- hits[hits$title == record$Title]
    if (length(hits) != 1L)
        stop("resource '", record$Title, "' not found in ExperimentHub",
            call. = FALSE)
    hits[[1]]
}
