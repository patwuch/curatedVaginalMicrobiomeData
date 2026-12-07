## make-metadata.R -- write inst/extdata/metadata.csv
##
## One row per resource file. Column names follow what
## ExperimentHubData::makeExperimentHubMetadata() expects; the extra `md5`
## column is used by this package to verify downloads (the Hub ignores it).
##
## Run after make-data.R, from the package root:
##   CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR=~/OneDrive/myproject/processed \
##   Rscript inst/scripts/make-metadata.R
##
## Before submitting to Bioconductor, validate with:
##   ExperimentHubData::makeExperimentHubMetadata(".", "metadata.csv")

data_dir <- Sys.getenv("CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR", "")
if (!nzchar(data_dir)) stop("set CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR")

## Replace XXXXXXX with your Zenodo record id once it is published.
## (Rehearse on https://sandbox.zenodo.org first.)
zenodo_record <- "XXXXXXX"

files <- c(sampleCounts_v1     = "sampleCounts_v1.rds",
           sampleAnnotation_v1 = "sampleAnnotation_v1.tsv")

md5 <- unname(tools::md5sum(file.path(data_dir, files)))

meta <- data.frame(
    Title = names(files),
    Description = c(
        "Simulated RNA-seq counts, 2000 genes x 24 samples, as a SummarizedExperiment (version 1)",
        "Sample annotation table for sampleCounts_v1, tab-separated (version 1)"),
    BiocVersion = "3.25",
    Genome = NA_character_,
    SourceType = c("CSV", "CSV"),
    SourceUrl = "https://github.com/patwuch/curatedVaginal16SMicrobiomeData",
    SourceVersion = "v1",
    Species = "Homo sapiens",
    TaxonomyId = 9606,
    Coordinate_1_based = NA,
    DataProvider = "YOUR LAB",
    Maintainer = "patwuch <pwalfa1208@gmail.com>",
    RDataClass = c("SummarizedExperiment", "character"),
    DispatchClass = c("Rds", "FilePath"),
    Location_Prefix = "https://zenodo.org/",
    RDataPath = paste0("records/", zenodo_record, "/files/", files),
    Tags = "curatedVaginal16SMicrobiomeData:simulated:template",
    md5 = md5,
    stringsAsFactors = FALSE
)

write.csv(meta, file.path("inst", "extdata", "metadata.csv"),
          row.names = FALSE)
message("wrote inst/extdata/metadata.csv (", nrow(meta), " resources)")
