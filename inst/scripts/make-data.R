## make-data.R -- how the data resources of this package are made.
##
## The resources are not made here. Each study is built from the
## collaborators' deliveries in the build repository of the project (registry,
## schema, build scripts), which also publishes the files on Zenodo and writes
## the catalogue this package reads (inst/extdata/catalogue.tsv). Every
## published TreeSummarizedExperiment records its provenance, including the
## build commit, in metadata(x)$curatedVaginalMicrobiomeData.
##
## Files shipped in inst/extdata/:
##   catalogue.tsv              the catalogue of the release this package
##                              version points to (copied from the build
##                              repository: registry/catalogue/<target>/<release>/)
##   synthetic_example_tse.rds  the synthetic test study's TreeSE, copied from
##                              the build output work/synthetic_example/<release>/treese/
##                              (made-up data; its MD5 is in catalogue.tsv)
##
## To update both after a new release, from the package root:
##   BUILD=~/path/to/build-repository RELEASE=<release> TARGET=<sandbox|production>
##   cp "$BUILD/registry/catalogue/$TARGET/$RELEASE/catalogue.tsv" inst/extdata/
##   cp "$BUILD/work/synthetic_example/$RELEASE/treese/synthetic_example_${RELEASE}_tse.rds" \
##      inst/extdata/synthetic_example_tse.rds
## then run the tests: the example must match its catalogue MD5.
