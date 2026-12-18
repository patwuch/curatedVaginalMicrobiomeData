# curatedVaginalMicrobiomeData

Template for a Bioconductor data package whose data live outside git:
developed against a local (OneDrive-synced) folder, published on Zenodo,
and finally served through ExperimentHub, **without changing the functions
users call**.

> Still to fill in: `DataProvider` ("YOUR LAB") in
> `inst/scripts/make-metadata.R`, and the Zenodo record id once published.

## Project structure: three repositories

<!-- Keep this section identical in curatedVaginalMicrobiomeData-data, curatedVaginalMicrobiomeData and q2-curated-vaginal-microbiome-data. -->

curatedVaginalMicrobiomeData is split across three repositories. Data are built in one place and
published once. Both clients download the same release, so R and QIIME 2
users get the same studies, IDs and columns.

| repo | role | contains | released to |
|---|---|---|---|
| `curatedVaginalMicrobiomeData-data` (private for now) | **Build**: the only place data are made | registry (`studies.tsv`) and schema (dictionaries, `schema_version`); ingest and validation of study deliveries; TreeSE and `.qza` builds; TreeSE ↔ QIIME 2 consistency test; Zenodo upload; catalogue | Zenodo (data records + catalogue) |
| `curatedVaginalMicrobiomeData` (public) | **R client**: Bioconductor package | find, download, cache and checksum published TreeSEs; filter and merge studies; vignettes | Bioconductor (later ExperimentHub) |
| `q2-curated-vaginal-microbiome-data` (private for now) | **QIIME 2 client**: plugin | the same, as QIIME 2 actions returning artifacts | GitHub + QIIME 2 Library |

```
study deliveries (reads bundle + metadata TSV)
        │
        ▼
curatedVaginalMicrobiomeData-data
  validate → normalise (schema) → build TreeSE + .qza → consistency test
        │
        ▼
Zenodo: TreeSE .rds, .qza + metadata TSV, sidecar YAML, catalogue
        │
        ├──▶ curatedVaginalMicrobiomeData  (R): reads catalogue, downloads
        └──▶ q2-curated-vaginal-microbiome-data  (QIIME 2): reads catalogue, downloads
```

Rules:

- **The schema lives only in `curatedVaginalMicrobiomeData-data`** (`registry/schema/`). Column
  names, types, missing values and feature IDs are fixed at build time. The
  clients never rename, recompute or convert; they read what was published.
- **The clients build nothing.** They depend on the published catalogue and
  Zenodo records, not on `curatedVaginalMicrobiomeData-data` code. No repo imports another.
- **The link between repos is the catalogue**, which names each published file
  with its DOI, URL, MD5, `data_release` and `schema_version`. A client works
  with any catalogue whose `catalogue_format_version` it supports.
- **Versions are independent**: data release, schema, catalogue format, R
  package and plugin (see `curatedVaginalMicrobiomeData-data/docs/conventions.md` §2).
- **No data in git**: no study data or raw reads are committed to any of the
  three repos, apart from tiny synthetic test fixtures.

## Layout

```
R/
  catalogue.R       # the ONLY code that reads the catalogue: catalogue(), listStudies()
  data_location.R   # the ONLY code that knows where files live (local / url / hub)
  accessors.R       # user-facing: getStudy(), exampleStudy()
  merge.R           # mergeStudies(): name-level merge by full lineage
inst/
  extdata/catalogue.tsv              # catalogue of the release this version points to
  extdata/synthetic_example_tse.rds  # synthetic study for examples/tests (9 KB)
  scripts/make-data.R                # where the resources come from (build repository)
  scripts/make-metadata.R            # ExperimentHub metadata, later
vignettes/  tests/  .github/workflows/
```

Data files are not committed, apart from the synthetic example.

## Where files come from

The catalogue (one row per published file: study, prong, URL, MD5, access) is
written by the build repository at each data release. The package looks every
file up there.

| Source | When | How |
|---|---|---|
| Zenodo download, MD5-checked, cached with BiocFileCache | default | nothing to set |
| Local folder holding the files under their catalogue names | before a release is published | `options(curatedVaginalMicrobiomeData.data_dir = ...)` or `CURATEDVAGINALMICROBIOMEDATA_DATA_DIR` |
| Another catalogue (newer release, sandbox test release) | testing a release | `options(curatedVaginalMicrobiomeData.catalogue = <path or URL>)` or `CURATEDVAGINALMICROBIOMEDATA_CATALOGUE` |
| ExperimentHub | after Bioconductor acceptance, if the data move there | not available yet |

The bundled catalogue currently points to the synthetic test release
`0.0.3-test` on the Zenodo sandbox. Replace it with the first real release's
catalogue (see `inst/scripts/make-data.R`).

## Tests

```sh
Rscript -e 'testthat::test_local()'          # offline
CURATEDVAGINALMICROBIOMEDATA_TEST_ZENODO=true \
  Rscript -e 'testthat::test_local()'        # + download and merge from Zenodo
```

The Zenodo tests fetch both synthetic studies through the bundled catalogue
and check the merge against the numbers in the build repository's
`fixtures/synthetic_cross_sectional/README.md`. They are skipped unless the variable
is set, so CRAN and Bioconductor builders never run them.

## Install (development)

```r
BiocManager::install("patwuch/curatedVaginalMicrobiomeData")
```
