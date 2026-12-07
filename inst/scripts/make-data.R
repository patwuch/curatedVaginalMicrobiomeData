## make-data.R -- turn raw data into the processed resources users load.
##
## Bioconductor requires this script so the resources are reproducible.
## Run from the package root:
##
##   CURATEDVAGINAL16SMICROBIOMEDATA_RAW_DIR=~/OneDrive/myproject/raw \
##   CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR=~/OneDrive/myproject/processed \
##   Rscript inst/scripts/make-data.R
##
## Inputs : raw files in CURATEDVAGINAL16SMICROBIOMEDATA_RAW_DIR (never committed to git).
##          If unset, toy raw data are simulated so the template runs.
## Outputs: versioned resource files in CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR -- these are what
##          you upload to Zenodo -- plus a tiny subset in inst/extdata/.
##
## Resource files are frozen once published on Zenodo. To change one, bump
## the version suffix (_v2), add new rows to metadata.csv, and keep _v1.

suppressPackageStartupMessages(library(SummarizedExperiment))

raw_dir <- Sys.getenv("CURATEDVAGINAL16SMICROBIOMEDATA_RAW_DIR", "")
out_dir <- Sys.getenv("CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR", "")
if (!nzchar(out_dir))
    stop("set CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR to the folder for processed resources")
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

## ---- 1. read raw data ------------------------------------------------------
if (nzchar(raw_dir)) {
    counts  <- as.matrix(read.csv(file.path(raw_dir, "counts.csv"),
                                  row.names = 1, check.names = FALSE))
    samples <- read.csv(file.path(raw_dir, "samples.csv"), row.names = 1)
} else {
    message("CURATEDVAGINAL16SMICROBIOMEDATA_RAW_DIR not set: simulating toy raw data")
    set.seed(20261126)
    n_genes <- 2000; n_samples <- 24
    samples <- data.frame(
        condition = rep(c("control", "treated"), each = n_samples / 2),
        batch     = rep(paste0("b", 1:3), times = n_samples / 3),
        row.names = sprintf("S%02d", seq_len(n_samples)))
    mu <- rgamma(n_genes, shape = 0.8, rate = 0.01)
    counts <- matrix(rnbinom(n_genes * n_samples, mu = mu, size = 5),
                     nrow = n_genes,
                     dimnames = list(sprintf("gene%04d", seq_len(n_genes)),
                                     rownames(samples)))
}
stopifnot(identical(colnames(counts), rownames(samples)))

## ---- 2. build standard Bioconductor objects -------------------------------
se <- SummarizedExperiment(assays = list(counts = counts),
                           colData = S4Vectors::DataFrame(samples))
metadata(se) <- list(source = "curatedVaginal16SMicrobiomeData make-data.R", version = "v1",
                     created = format(Sys.Date()))

## ---- 3. write versioned resources (upload these to Zenodo) ----------------
saveRDS(se, file.path(out_dir, "sampleCounts_v1.rds"))
write.table(cbind(sample = rownames(samples), samples),
            file.path(out_dir, "sampleAnnotation_v1.tsv"),
            sep = "\t", quote = FALSE, row.names = FALSE)

## ---- 4. tiny in-package example (keep well under 1 MB) --------------------
keep <- c(which(se$condition == "control")[1:3],
          which(se$condition == "treated")[1:3])
small <- se[1:20, keep]
metadata(small)$note <- "subset of sampleCounts_v1 for examples and tests"
saveRDS(small, file.path("inst", "extdata", "example_small.rds"))

message("wrote resources to ", out_dir)
