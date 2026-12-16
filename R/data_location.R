## The ONLY place in the package that knows where files live.
##
## "local": a folder holding the published files under their catalogue names
## "url":   download from the catalogue URL (Zenodo), verify the MD5, cache
## "hub":   Bioconductor ExperimentHub (not available yet)
##
## Switching between them is configuration, never a change to the user-facing
## functions.

#' Where does curatedVaginalMicrobiomeData get its files from?
#'
#' The source is chosen in this order:
#' 1. If a local data folder is set, files are read from there, under the
#'    names in the catalogue's `file_name` column. Set it with
#'    `options(curatedVaginalMicrobiomeData.data_dir = ...)` or the
#'    `CURATEDVAGINALMICROBIOMEDATA_DATA_DIR` environment variable.
#' 2. Otherwise the option `curatedVaginalMicrobiomeData.backend` decides
#'    between `"url"` (the default: download from the URL in the
#'    [catalogue()], check its MD5 and cache it with BiocFileCache) and
#'    `"hub"` (Bioconductor ExperimentHub, once the data are there).
#'
#' Downloads are cached in `tools::R_user_dir("curatedVaginalMicrobiomeData",
#' "cache")`, or in `options(curatedVaginalMicrobiomeData.cache_dir = ...)`.
#'
#' @return One of `"local"`, `"url"` or `"hub"`.
#' @export
#' @examples
#' dataBackend()
dataBackend <- function() {
    if (nzchar(.local_dir()))
        return("local")
    backend <- getOption("curatedVaginalMicrobiomeData.backend", "url")
    match.arg(backend, c("url", "hub"))
}

.local_dir <- function() {
    getOption("curatedVaginalMicrobiomeData.data_dir",
        Sys.getenv("CURATEDVAGINALMICROBIOMEDATA_DATA_DIR", ""))
}

.cache_dir <- function() {
    getOption("curatedVaginalMicrobiomeData.cache_dir",
        tools::R_user_dir("curatedVaginalMicrobiomeData", which = "cache"))
}

## Local path of the file in one catalogue row, fetching it if needed.
.fetch_file <- function(row) {
    switch(dataBackend(),
        local = .local_path(row),
        url   = .download_row(row),
        hub   = stop("the 'hub' backend is not available yet; use ",
            "options(curatedVaginalMicrobiomeData.backend = \"url\")",
            call. = FALSE)
    )
}

.local_path <- function(row) {
    path <- file.path(.local_dir(), row$file_name)
    if (!file.exists(path))
        stop("'", row$file_name, "' not found in local data folder '",
            .local_dir(), "'. Unset CURATEDVAGINALMICROBIOMEDATA_DATA_DIR ",
            "to download it instead.", call. = FALSE)
    .check_md5(path, row)
    path
}

.download_row <- function(row) {
    if (!identical(row$access, "open") || !nzchar(row$url)) {
        req <- if (!is.null(row$request_url) && nzchar(row$request_url))
            paste0(" Request access at ", row$request_url, ".") else ""
        stop("'", row$file_name, "' has ", row$access, " access and cannot ",
            "be downloaded directly.", req, call. = FALSE)
    }
    path <- .cached_download(row$url)
    .check_md5(path, row)
    path
}

.cached_download <- function(url) {
    bfc <- BiocFileCache::BiocFileCache(cache = .cache_dir(), ask = FALSE)
    unname(BiocFileCache::bfcrpath(bfc, url))
}

.check_md5 <- function(path, row) {
    if (!nzchar(row$md5))
        return(invisible(TRUE))
    if (!identical(unname(tools::md5sum(path)), row$md5))
        stop("checksum mismatch for '", row$file_name, "' (", path, "). ",
            "If it was downloaded, remove it from the cache with ",
            "BiocFileCache::bfcremove() and try again.", call. = FALSE)
    invisible(TRUE)
}
