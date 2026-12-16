relabelled_copy <- function(tse, suffix = "_copy") {
    colnames(tse) <- paste0(colnames(tse), suffix)
    tse
}

test_that("merging keeps every sample's read total", {
    a <- exampleStudy()
    b <- relabelled_copy(a)
    for (rank in c("phylum", "genus", "species")) {
        m <- mergeStudies(list(a = a, b = b), rank = rank)
        expect_equal(ncol(m), 24L)
        expect_equal(unname(colSums(SummarizedExperiment::assay(m)))[1:12],
            unname(colSums(SummarizedExperiment::assay(a))))
        expect_identical(colnames(SummarizedExperiment::rowData(m))[
            seq_len(match(rank, .RANKS))], .RANKS[seq_len(match(rank, .RANKS))])
    }
})

test_that("rows are lineages and record which study has them", {
    a <- exampleStudy()
    b <- relabelled_copy(a)
    b <- b[SummarizedExperiment::rowData(b)$genus %in% "Lactobacillus", ]
    m <- mergeStudies(list(a = a, b = b), rank = "genus")
    rd <- SummarizedExperiment::rowData(m)
    expect_true(all(rd$in_a))
    expect_identical(rd$lineage[rd$in_b], grep("g__Lactobacillus$",
        rd$lineage, value = TRUE))
    expect_true("Unassigned" %in% rd$lineage)
    expect_true(any(grepl("; g__$", rd$lineage)))
    expect_equal(sum(SummarizedExperiment::assay(m)[!rd$in_b, 13:24]), 0)
})

test_that("sample metadata columns are combined", {
    a <- exampleStudy()
    b <- relabelled_copy(a)
    b$nugent_score <- NULL
    m <- mergeStudies(list(a = a, b = b))
    expect_true("nugent_score" %in% names(SummarizedExperiment::colData(m)))
    expect_true(all(is.na(m$nugent_score[13:24])))
    expect_identical(m$nugent_score[1:12], a$nugent_score)
})

test_that("merge metadata records method, rank and sources", {
    a <- exampleStudy()
    m <- mergeStudies(list(a = a, b = relabelled_copy(a)), rank = "species")
    md <- S4Vectors::metadata(m)$curatedVaginalMicrobiomeData
    expect_identical(md$merge$rank, "species")
    expect_identical(md$merge$studies, c("a", "b"))
    expect_identical(md$sources$a$study_id, "synthetic_example")
})

test_that("bad input is refused clearly", {
    a <- exampleStudy()
    expect_error(mergeStudies(list(a = a, b = a)), "sample IDs occur in more")
    expect_error(mergeStudies(list(a)), "named list")
    expect_error(mergeStudies(list(a = a, b = 1)), "not a TreeSummarized")
    expect_error(mergeStudies(c("x", "x")), "unique")
    expect_error(mergeStudies(list(a = a, b = relabelled_copy(a)),
        rank = "strain"))
})
