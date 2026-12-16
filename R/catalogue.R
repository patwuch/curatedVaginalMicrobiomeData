## The catalogue: one row per published file (URL, MD5, study, prong, access).
## Written by the build repository at each data release; its format is defined
## there in registry/schema/catalogue.dictionary.tsv. This file is the only
## place that reads it.

## catalogue_format_version majors this code understands
.CATALOGUE_MAJOR <- "0"
.CATALOGUE_COLUMNS <- c("catalogue_format_version", "data_release",
    "schema_version", "study_id", "prong", "content", "file_name", "url",
    "md5", "size_bytes", "record_doi", "access", "licence")

#' The catalogue of published files
#'
#' Every data release comes with a catalogue: one row per published file,
#' with its study, format (`prong`), download URL and MD5 checksum. All
#' download functions look files up here.
#'
#' By default the catalogue shipped with the package is used. To use another
#' one, for example a newer release or a test release on the Zenodo sandbox,
#' set `options(curatedVaginalMicrobiomeData.catalogue = ...)` or the
#' `CURATEDVAGINALMICROBIOMEDATA_CATALOGUE` environment variable to the path
#' or URL of its `catalogue.tsv`.
#'
#' @return A `data.frame` with one row per file. Its `source` attribute says
#'   where the catalogue was read from.
#' @export
#' @examples
#' tab <- catalogue()
#' unique(tab$data_release)
#' tab[tab$prong == "treese", c("study_id", "file_name", "access")]
catalogue <- function() {
    src <- .catalogue_source()
    path <- if (grepl("^https?://", src)) .cached_download(src) else src
    if (!file.exists(path))
        stop("catalogue not found: '", src, "'", call. = FALSE)
    tab <- utils::read.delim(path, colClasses = "character",
        na.strings = character(0), quote = "")
    missing <- setdiff(.CATALOGUE_COLUMNS, names(tab))
    if (length(missing))
        stop("not a catalogue (missing columns: ",
            paste(missing, collapse = ", "), "): '", src, "'", call. = FALSE)
    major <- unique(sub("\\..*$", "", tab$catalogue_format_version))
    if (!all(major %in% .CATALOGUE_MAJOR))
        stop("catalogue format version ",
            paste(unique(tab$catalogue_format_version), collapse = ", "),
            " is newer than this package understands; update ",
            "curatedVaginalMicrobiomeData", call. = FALSE)
    attr(tab, "source") <- src
    tab
}

#' List the studies in the catalogue
#'
#' @return A `data.frame` with one row per study: its ID (use it with
#'   [getStudy()] and [mergeStudies()]), data release, and whether its files
#'   can be downloaded without a request (`access`).
#' @export
#' @examples
#' listStudies()
listStudies <- function() {
    tab <- catalogue()
    tse <- tab[tab$prong == "treese" & tab$content == "tse", , drop = FALSE]
    out <- unique(tse[, c("study_id", "data_release", "access")])
    out <- out[order(out$study_id), , drop = FALSE]
    rownames(out) <- NULL
    out
}

.catalogue_source <- function() {
    src <- getOption("curatedVaginalMicrobiomeData.catalogue",
        Sys.getenv("CURATEDVAGINALMICROBIOMEDATA_CATALOGUE", ""))
    if (nzchar(src))
        return(src)
    system.file("extdata", "catalogue.tsv",
        package = "curatedVaginalMicrobiomeData", mustWork = TRUE)
}

## One catalogue row: the file of `content` in `prong` for one study.
.catalogue_row <- function(study, prong = "treese", content = "tse") {
    stopifnot(is.character(study), length(study) == 1L)
    tab <- catalogue()
    hit <- tab[tab$study_id == study & tab$prong == prong &
        tab$content == content, , drop = FALSE]
    if (nrow(hit) == 0L)
        stop("study '", study, "' has no ", prong, " ", content,
            " file in the catalogue. Available studies: ",
            paste(sort(unique(tab$study_id)), collapse = ", "), call. = FALSE)
    if (nrow(hit) > 1L)
        stop("the catalogue lists ", nrow(hit), " ", prong, " ", content,
            " files for study '", study, "'", call. = FALSE)
    hit
}
