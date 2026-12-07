test_that("example data load without network", {
    se <- exampleCounts()
    expect_s4_class(se, "SummarizedExperiment")
    expect_equal(dim(se), c(20L, 6L))
})

test_that("local backend reads from the data folder", {
    dir <- new_tempdir()
    saveRDS(exampleCounts(), file.path(dir, "sampleCounts_v1.rds"))
    writeLines("sample\tcondition", file.path(dir, "sampleAnnotation_v1.tsv"))
    old <- options(curatedVaginal16SMicrobiomeData.data_dir = dir)
    on.exit(options(old), add = TRUE)

    expect_equal(dataBackend(), "local")
    expect_s4_class(sampleCounts(), "SummarizedExperiment")
    expect_true(file.exists(getResource("sampleAnnotation_v1")))
})

test_that("missing local file gives an actionable error", {
    old <- options(curatedVaginal16SMicrobiomeData.data_dir = new_tempdir())
    on.exit(options(old), add = TRUE)
    expect_error(sampleCounts(), "not found in local data folder")
})

test_that("unpublished resources fail clearly on the url backend", {
    old <- options(curatedVaginal16SMicrobiomeData.data_dir = "", curatedVaginal16SMicrobiomeData.backend = "url")
    on.exit(options(old), add = TRUE)
    old_env <- Sys.getenv("CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR")
    Sys.setenv(CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR = "")
    on.exit(Sys.setenv(CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR = old_env), add = TRUE)
    skip_if_not(grepl("XXXXXXX", .record("sampleCounts_v1")$RDataPath))
    expect_error(sampleCounts(), "not published yet")
})

test_that("unknown titles list the alternatives", {
    expect_error(getResource("nope"), "Available: sampleCounts_v1")
})
