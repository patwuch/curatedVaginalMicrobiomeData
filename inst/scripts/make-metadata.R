## make-metadata.R -- ExperimentHub metadata (not used yet).
##
## The package currently downloads files from the URLs in its catalogue
## (inst/extdata/catalogue.tsv). If the data move to Bioconductor's
## ExperimentHub, the Hub's metadata.csv (one row per resource, columns as
## ExperimentHubData::makeExperimentHubMetadata() expects) will be generated
## from that catalogue here, so that the catalogue stays the single list of
## published files.
