## End-to-end: download the published synthetic studies from Zenodo (the
## sandbox, through the bundled catalogue) and merge them. Opt-in, because it
## needs network and the sandbox can be wiped; skipped unless this is set:
##
##   CURATEDVAGINALMICROBIOMEDATA_TEST_ZENODO=true \
##       Rscript -e 'testthat::test_local()'

skip_unless_zenodo <- function() {
    skip_if_not(identical(tolower(Sys.getenv(
        "CURATEDVAGINALMICROBIOMEDATA_TEST_ZENODO")), "true"),
        "set CURATEDVAGINALMICROBIOMEDATA_TEST_ZENODO=true to run")
}

with_fresh_cache <- function(code) {
    old <- options(curatedVaginalMicrobiomeData.cache_dir = new_tempdir(),
        curatedVaginalMicrobiomeData.data_dir = "",
        curatedVaginalMicrobiomeData.backend = "url")
    on.exit(options(old), add = TRUE)
    force(code)
}

test_that("studies download from Zenodo and match the catalogue", {
    skip_unless_zenodo()
    with_fresh_cache({
        ex <- getStudy("synthetic_example")
        cs <- getStudy("synthetic_cross_sectional")
        expect_equal(dim(ex), c(30L, 12L))
        expect_equal(dim(cs), c(90L, 60L))
        ## the download is the bundled example, byte for byte
        expect_equal(SummarizedExperiment::assay(ex),
            SummarizedExperiment::assay(exampleStudy()))
        ## second call is served from the cache
        expect_equal(dim(getStudy("synthetic_example")), c(30L, 12L))
    })
})

test_that("two published studies merge as documented", {
    skip_unless_zenodo()
    with_fresh_cache({
        ids <- c("synthetic_example", "synthetic_cross_sectional")
        tses <- stats::setNames(lapply(ids, getStudy), ids)
        m <- mergeStudies(ids, rank = "genus")
        rd <- SummarizedExperiment::rowData(m)
        expect_equal(ncol(m), 72L)
        ## every sample keeps its reads
        totals <- unlist(lapply(tses, function(t)
            colSums(SummarizedExperiment::assay(t))), use.names = FALSE)
        expect_equal(unname(colSums(SummarizedExperiment::assay(m))),
            unname(totals))
        ## fixture README: 23 genus-level rows, 13 in both studies
        expect_equal(nrow(m), 23L)
        expect_equal(sum(rd$in_synthetic_example &
            rd$in_synthetic_cross_sectional), 13L)
        ## Megasphaera under two families stays as two rows
        expect_equal(sum(rd$genus %in% "Megasphaera"), 2L)
        ## both studies deliver the same columns; values a study did not
        ## collect are NA (synthetic_cross_sectional: no Nugent score)
        expect_identical(sort(names(SummarizedExperiment::colData(tses[[1]]))),
            sort(names(SummarizedExperiment::colData(tses[[2]]))))
        expect_false(anyNA(m$site))
        expect_true(all(is.na(
            m$nugent_score[m$study_id == "synthetic_cross_sectional"])))
    })
})
