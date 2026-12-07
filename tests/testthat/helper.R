## Fresh temporary directory for one test (no withr dependency needed).
new_tempdir <- function() {
    d <- tempfile("curatedVaginal16SMicrobiomeData-test-")
    dir.create(d)
    d
}
