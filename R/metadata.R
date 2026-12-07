#' Resource metadata shipped with the package
#'
#' Reads `inst/extdata/metadata.csv`, the Hub-style manifest with one row per
#' data resource. The same file is what you will later hand to the
#' Bioconductor Hubs team, so it is the single source of truth for titles,
#' file names, classes and checksums.
#'
#' @return A `data.frame` with one row per resource.
#' @export
#' @examples
#' md <- resourceMetadata()
#' md[, c("Title", "RDataClass", "RDataPath")]
resourceMetadata <- function() {
    fl <- system.file("extdata", "metadata.csv", package = "curatedVaginal16SMicrobiomeData",
                      mustWork = TRUE)
    utils::read.csv(fl, stringsAsFactors = FALSE)
}

#' List available resources
#'
#' @return A character vector of resource titles, usable with [getResource()].
#' @export
#' @examples
#' listResources()
listResources <- function() {
    resourceMetadata()$Title
}

## Internal: one metadata row by exact title, with a helpful error.
.record <- function(title) {
    md <- resourceMetadata()
    hit <- md[md$Title == title, , drop = FALSE]
    if (nrow(hit) != 1L)
        stop("unknown resource '", title, "'. Available: ",
             paste(md$Title, collapse = ", "), call. = FALSE)
    hit
}
