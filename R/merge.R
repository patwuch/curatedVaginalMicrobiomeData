.RANKS <- c("domain", "phylum", "class", "order", "family", "genus", "species")
.QIIME_PREFIX <- c("d__", "p__", "c__", "o__", "f__", "g__", "s__")

#' Merge studies by taxon name
#'
#' ASVs cannot be matched across studies whose amplicon windows differ, so
#' each study is first collapsed to one taxonomic rank, keyed by its full
#' lineage down to that rank (the QIIME 2 `taxa collapse` convention:
#' unresolved ranks stay as empty prefixes, e.g. `"...; f__Atopobiaceae; g__"`).
#' The studies are then joined on that key; a taxon absent from a study has 0
#' reads there.
#'
#' The same name under two different lineages (for example a genus placed in
#' different families by two taxonomy versions) stays as two rows. Sample
#' metadata columns are combined; a column a study lacks is `NA` for its
#' samples.
#'
#' Identical names do not guarantee identical organisms: classification
#' depends on read length and amplicon window. This caveat is stored in
#' `metadata(x)$curatedVaginalMicrobiomeData$merge`.
#'
#' @param x Either a character vector of at least two study IDs from
#'   [listStudies()], which are fetched with [getStudy()], or a named list
#'   of `TreeSummarizedExperiment` objects returned by [getStudy()].
#' @param rank Rank to collapse to, one of `"domain"`, `"phylum"`, `"class"`,
#'   `"order"`, `"family"`, `"genus"` (default) or `"species"`.
#' @return A `TreeSummarizedExperiment` with one row per lineage and one
#'   column per sample. `rowData()` holds the ranks, the `lineage` key and one
#'   logical `in_<study>` column per study; `metadata()` records the method,
#'   rank and each source study's release and provenance.
#' @export
#' @examples
#' ## Offline: merge the example study with a relabelled copy of itself.
#' a <- exampleStudy()
#' b <- a
#' colnames(b) <- paste0(colnames(b), "_copy")
#' merged <- mergeStudies(list(example = a, copy = b), rank = "genus")
#' dim(merged)
#' head(SummarizedExperiment::rowData(merged)$lineage)
mergeStudies <- function(x, rank = "genus") {
    rank <- match.arg(rank, .RANKS)
    if (is.character(x)) {
        if (anyDuplicated(x))
            stop("study IDs must be unique", call. = FALSE)
        x <- stats::setNames(lapply(x, getStudy), x)
    }
    if (!is.list(x) || length(x) < 2L || is.null(names(x)) ||
        any(!nzchar(names(x))) || anyDuplicated(names(x)))
        stop("'x' must be at least two study IDs, or a named list of at ",
            "least two TreeSummarizedExperiment objects", call. = FALSE)
    ok <- vapply(x, methods::is, logical(1), "TreeSummarizedExperiment")
    if (!all(ok))
        stop("not a TreeSummarizedExperiment: ",
            paste(names(x)[!ok], collapse = ", "), call. = FALSE)

    agg <- lapply(x, .collapse_to_rank, rank = rank)
    keys <- sort(unique(unlist(lapply(agg, rownames))))
    blocks <- lapply(agg, function(a) {
        full <- matrix(0L, nrow = length(keys), ncol = ncol(a),
            dimnames = list(keys, colnames(a)))
        full[rownames(a), ] <- a
        full
    })
    counts <- do.call(cbind, unname(blocks))
    if (anyDuplicated(colnames(counts)))
        stop("sample IDs occur in more than one study: ",
            paste(utils::head(unique(colnames(counts)[
                duplicated(colnames(counts))]), 5), collapse = ", "),
            call. = FALSE)

    rowdata <- .merged_rowdata(keys, agg, rank)
    cd <- .bind_coldata(lapply(x, function(t)
        as.data.frame(SummarizedExperiment::colData(t), optional = TRUE)))
    cd <- cd[colnames(counts), , drop = FALSE]

    out <- TreeSummarizedExperiment::TreeSummarizedExperiment(
        assays = list(counts = counts), rowData = rowdata,
        colData = S4Vectors::DataFrame(cd, check.names = FALSE))
    S4Vectors::metadata(out)$curatedVaginalMicrobiomeData <-
        .merge_metadata(x, rank)
    out
}

## rowData of the merged object: ranks parsed back from the lineage keys, the
## key itself, and one presence column per study.
.merged_rowdata <- function(keys, agg, rank) {
    k <- match(rank, .RANKS)
    parts <- strsplit(sub("^Unassigned$", "", keys), "; ", fixed = TRUE)
    rd <- matrix(vapply(parts, function(p) {
        v <- sub("^[a-z]__", "", p)
        v <- c(v, rep("", k - length(v)))
        v[v == ""] <- NA_character_
        v
    }, character(k)), ncol = k, byrow = TRUE,
        dimnames = list(keys, .RANKS[seq_len(k)]))
    presence <- vapply(agg, function(a) keys %in% rownames(a),
        logical(length(keys)))
    presence <- matrix(presence, ncol = length(agg),
        dimnames = list(keys, paste0("in_", names(agg))))
    S4Vectors::DataFrame(rd, lineage = keys, presence,
        check.names = FALSE, row.names = keys)
}

## metadata() of the merged object: method, caveat and source studies.
.merge_metadata <- function(x, rank) {
    list(
        merge = list(method = "name-level (lineage key)", rank = rank,
            studies = names(x),
            caveat = paste("Studies differ in amplicon window and",
                "classification resolution; identical names do not",
                "guarantee identical organisms, and unresolved reads sit in",
                "rows ending in an empty rank (e.g. 'g__').")),
        sources = lapply(x, function(t) {
            m <- S4Vectors::metadata(t)$curatedVaginalMicrobiomeData
            m[intersect(c("study_id", "data_release", "schema_version",
                "provenance"), names(m))]
        }))
}

## Lineage key of every row, down to `rank`.
.lineage_key <- function(rd, rank) {
    k <- match(rank, .RANKS)
    missing <- setdiff(.RANKS[seq_len(k)], colnames(rd))
    if (length(missing))
        stop("rowData lacks rank column(s): ", paste(missing, collapse = ", "),
            call. = FALSE)
    m <- as.matrix(rd[, .RANKS[seq_len(k)], drop = FALSE])
    m[is.na(m)] <- ""
    key <- apply(m, 1, function(v)
        paste0(.QIIME_PREFIX[seq_len(k)], v, collapse = "; "))
    key[m[, 1] == ""] <- "Unassigned"
    key
}

## Counts summed over rows sharing a lineage key.
.collapse_to_rank <- function(tse, rank) {
    key <- .lineage_key(SummarizedExperiment::rowData(tse), rank)
    cm <- as.matrix(SummarizedExperiment::assay(tse, "counts"))
    agg <- rowsum(cm, key, reorder = TRUE)
    storage.mode(agg) <- "integer"
    agg
}

## rbind sample metadata with different column sets; missing columns become
## NA of the class the column has in the other studies.
.bind_coldata <- function(cds) {
    cols <- unique(unlist(lapply(cds, names)))
    filled <- lapply(cds, function(d) {
        for (col in setdiff(cols, names(d))) {
            proto <- NULL
            for (o in cds) if (col %in% names(o)) {
                proto <- o[[col]]
                break
            }
            d[[col]] <- proto[rep(NA_integer_, nrow(d))]
        }
        d[, cols, drop = FALSE]
    })
    classes <- vapply(filled, function(d)
        vapply(d, function(v) class(v)[1], ""), character(length(cols)))
    classes <- matrix(classes, nrow = length(cols), dimnames = list(cols, NULL))
    clash <- rownames(classes)[apply(classes, 1,
        function(v) length(unique(v)) > 1L)]
    if (length(clash))
        stop("column classes differ between studies: ",
            paste(clash, collapse = ", "), call. = FALSE)
    do.call(rbind, unname(filled))
}
