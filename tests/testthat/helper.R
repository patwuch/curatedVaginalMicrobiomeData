## Fresh temporary directory for one test (no withr dependency needed).
new_tempdir <- function() {
    d <- tempfile("curatedVaginalMicrobiomeData-test-")
    dir.create(d)
    d
}

## Catalogue row of the bundled example's TreeSE.
example_row <- function() {
    cat <- catalogue()
    cat[cat$study_id == "synthetic_example" & cat$prong == "treese", ]
}

## A local data folder holding the bundled example under its catalogue name.
example_data_dir <- function() {
    dir <- new_tempdir()
    file.copy(system.file("extdata", "synthetic_example_tse.rds",
        package = "curatedVaginalMicrobiomeData"),
        file.path(dir, example_row()$file_name))
    dir
}

## Write a catalogue data.frame as TSV and return its path.
write_catalogue <- function(cat) {
    path <- file.path(new_tempdir(), "catalogue.tsv")
    utils::write.table(cat, path, sep = "\t", quote = FALSE, row.names = FALSE)
    path
}
