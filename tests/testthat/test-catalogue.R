test_that("the bundled catalogue loads and lists the synthetic studies", {
    cat <- catalogue()
    expect_true(all(c("study_id", "prong", "url", "md5") %in% names(cat)))
    expect_false(anyDuplicated(cat$file_name) > 0)
    expect_true(all(cat$prong %in% c("treese", "qiime2", "provenance",
        "catalogue")))
    studies <- listStudies()
    expect_true(all(c("synthetic_example", "synthetic_cross_sectional") %in%
        studies$study_id))
    expect_false(anyDuplicated(studies$study_id) > 0)
})

test_that("the bundled example matches its catalogue MD5", {
    path <- system.file("extdata", "synthetic_example_tse.rds",
        package = "curatedVaginalMicrobiomeData")
    expect_identical(unname(tools::md5sum(path)), example_row()$md5)
})

test_that("another catalogue can be chosen with an option", {
    cat <- catalogue()
    one <- cat[cat$study_id == "synthetic_example", ]
    old <- options(curatedVaginalMicrobiomeData.catalogue =
        write_catalogue(one))
    on.exit(options(old), add = TRUE)
    expect_identical(listStudies()$study_id, "synthetic_example")
})

test_that("a newer catalogue format is refused", {
    cat <- catalogue()
    cat$catalogue_format_version <- "9.0.0"
    old <- options(curatedVaginalMicrobiomeData.catalogue =
        write_catalogue(cat))
    on.exit(options(old), add = TRUE)
    expect_error(catalogue(), "newer than this package understands")
})

test_that("a file that is not a catalogue is refused", {
    old <- options(curatedVaginalMicrobiomeData.catalogue =
        write_catalogue(data.frame(a = 1)))
    on.exit(options(old), add = TRUE)
    expect_error(catalogue(), "not a catalogue")
})

test_that("unknown studies list the alternatives", {
    expect_error(getStudy("nope"), "Available studies: .*synthetic_example")
})
