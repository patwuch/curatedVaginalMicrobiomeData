# curatedVaginal16SMicrobiomeData

Template for a Bioconductor data package whose data live outside git:
developed against a local (OneDrive-synced) folder, published on Zenodo,
and finally served through ExperimentHub, **without changing the functions
users call**.

> Still to fill in: `DataProvider` ("YOUR LAB") in
> `inst/scripts/make-metadata.R`, and the Zenodo record id once published.

## Project structure: three repositories

<!-- Keep this section identical in curatedVaginal16SMicrobiomeData-data, curatedVaginal16SMicrobiomeData and q2-curated-vaginal-16s-microbiome-data. -->

curatedVaginal16SMicrobiomeData is split across three repositories. Data are built in one place and
published once. Both clients download the same release, so R and QIIME 2
users get the same cohorts, IDs and columns.

| repo | role | contains | released to |
|---|---|---|---|
| `curatedVaginal16SMicrobiomeData-data` (private for now) | **Build**: the only place data are made | registry (`studies.tsv`) and schema (dictionaries, `schema_version`); ingest and validation of cohort deliveries; TreeSE and `.qza` builds; TreeSE ↔ QIIME 2 consistency test; Zenodo upload; catalogue | Zenodo (data records + catalogue) |
| `curatedVaginal16SMicrobiomeData` (public) | **R client**: Bioconductor package | find, download, cache and checksum published TreeSEs; filter and merge cohorts; vignettes | Bioconductor (later ExperimentHub) |
| `q2-curated-vaginal-16s-microbiome-data` (private for now) | **QIIME 2 client**: plugin | the same, as QIIME 2 actions returning artifacts | GitHub + QIIME 2 Library |

```
cohort deliveries (reads bundle + metadata TSV)
        │
        ▼
curatedVaginal16SMicrobiomeData-data
  validate → normalise (schema) → build TreeSE + .qza → consistency test
        │
        ▼
Zenodo: TreeSE .rds, .qza + metadata TSV, sidecar YAML, catalogue
        │
        ├──▶ curatedVaginal16SMicrobiomeData  (R): reads catalogue, downloads
        └──▶ q2-curated-vaginal-16s-microbiome-data  (QIIME 2): reads catalogue, downloads
```

Rules:

- **The schema lives only in `curatedVaginal16SMicrobiomeData-data`** (`registry/schema/`). Column
  names, types, missing values and feature IDs are fixed at build time. The
  clients never rename, recompute or convert; they read what was published.
- **The clients build nothing.** They depend on the published catalogue and
  Zenodo records, not on `curatedVaginal16SMicrobiomeData-data` code. No repo imports another.
- **The link between repos is the catalogue**, which names each published file
  with its DOI, URL, MD5, `data_release` and `schema_version`. A client works
  with any catalogue whose `catalogue_format_version` it supports.
- **Versions are independent**: data release, schema, catalogue format, R
  package and plugin (see `curatedVaginal16SMicrobiomeData-data/docs/conventions.md` §2).
- **No data in git**: no cohort data or raw reads are committed to any of the
  three repos, apart from tiny synthetic test fixtures.

## Layout

```
R/
  data_location.R   # the ONLY code that knows where data live (local / url / hub)
  accessors.R       # user-facing: getResource(), sampleCounts(), exampleCounts()
  metadata.R        # reads the manifest
inst/
  extdata/metadata.csv      # Hub-style manifest, one row per resource (+ md5)
  extdata/example_small.rds # tiny subset for examples/tests (< 1 MB)
  scripts/make-data.R       # raw -> processed resources (reproducibility)
  scripts/make-metadata.R   # writes metadata.csv with checksums
vignettes/  tests/  .github/workflows/
```

Data files (`*.rds`, `*.h5`, `data-raw/`, ...) are git-ignored, except the
tiny example.

## The three phases

| Phase | Data source | How to switch |
|---|---|---|
| 1. Develop | local folder, e.g. OneDrive | `export CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR=~/OneDrive/myproject/processed` |
| 2. Zenodo | download + cache (BiocFileCache), md5-checked | set the record id in `make-metadata.R`, re-run it; unset `CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR` |
| 3. ExperimentHub | Bioconductor Hub | after acceptance: `options(curatedVaginal16SMicrobiomeData.backend = "hub")`, then make `"hub"` the default in `dataBackend()` and move ExperimentHub to Imports |

## Workflow

```sh
# 1. build resources from raw data (both folders stay out of git)
CURATEDVAGINAL16SMICROBIOMEDATA_RAW_DIR=~/OneDrive/myproject/raw \
CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR=~/OneDrive/myproject/processed \
Rscript inst/scripts/make-data.R

# 2. write the manifest with checksums
CURATEDVAGINAL16SMICROBIOMEDATA_DATA_DIR=~/OneDrive/myproject/processed \
Rscript inst/scripts/make-metadata.R

# 3. check the package
R CMD build . && R CMD check curatedVaginal16SMicrobiomeData_*.tar.gz
```

Then:

1. Rehearse the upload on <https://sandbox.zenodo.org>.
2. Publish the files in `processed/` on Zenodo (license, e.g. CC-BY 4.0).
   Files are frozen after publication; changes mean a new version (`_v2`).
3. Put the record id in `make-metadata.R`, re-run it, commit.
4. Validate: `ExperimentHubData::makeExperimentHubMetadata(".", "metadata.csv")`
   and run `BiocCheck::BiocCheck()`.
5. Email hubs@bioconductor.org with the Zenodo location, then submit at
   <https://github.com/Bioconductor/Contributions>.

## Install (development)

```r
BiocManager::install("patwuch/curatedVaginal16SMicrobiomeData")
```
