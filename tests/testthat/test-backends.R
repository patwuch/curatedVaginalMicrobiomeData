test_that("the example study loads without network", {
    tse <- exampleStudy()
    expect_s4_class(tse, "TreeSummarizedExperiment")
    expect_equal(dim(tse), c(30L, 12L))
    expect_true(all(c("genus", "species", "deepest_rank") %in%
        colnames(SummarizedExperiment::rowData(tse))))
    expect_identical(S4Vectors::metadata(tse)$curatedVaginalMicrobiomeData$
        study_id, "synthetic_example")
})

test_that("the local backend reads catalogue file names from the folder", {
    old <- options(curatedVaginalMicrobiomeData.data_dir = example_data_dir())
    on.exit(options(old), add = TRUE)
    expect_equal(dataBackend(), "local")
    expect_equal(dim(getStudy("synthetic_example")), c(30L, 12L))
})

test_that("a missing local file gives an actionable error", {
    old <- options(curatedVaginalMicrobiomeData.data_dir = new_tempdir())
    on.exit(options(old), add = TRUE)
    expect_error(getStudy("synthetic_example"),
        "not found in local data folder")
})

test_that("a local file with the wrong MD5 is refused", {
    dir <- new_tempdir()
    writeLines("not the study", file.path(dir, example_row()$file_name))
    old <- options(curatedVaginalMicrobiomeData.data_dir = dir)
    on.exit(options(old), add = TRUE)
    expect_error(getStudy("synthetic_example"), "checksum mismatch")
})

test_that("restricted files are not downloaded", {
    cat <- catalogue()
    cat$access[cat$study_id == "synthetic_example"] <- "restricted"
    cat$url[cat$study_id == "synthetic_example"] <- ""
    cat$request_url <- "https://example.org/request"
    old <- options(curatedVaginalMicrobiomeData.catalogue =
        write_catalogue(cat), curatedVaginalMicrobiomeData.data_dir = "",
        curatedVaginalMicrobiomeData.backend = "url")
    on.exit(options(old), add = TRUE)
    expect_error(getStudy("synthetic_example"),
        "restricted access.*example.org/request")
})

test_that("the hub backend says it is not available yet", {
    old <- options(curatedVaginalMicrobiomeData.data_dir = "",
        curatedVaginalMicrobiomeData.backend = "hub")
    on.exit(options(old), add = TRUE)
    expect_error(getStudy("synthetic_example"), "not available yet")
})
