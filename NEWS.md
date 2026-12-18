# curatedVaginalMicrobiomeData 0.99.0

* Files are looked up in the release catalogue written by the build
  repository: `catalogue()`, `listStudies()`, `getStudy()`; another catalogue
  can be set with `options(curatedVaginalMicrobiomeData.catalogue = ...)`.
* `mergeStudies()` merges studies by full lineage at a chosen rank.
* `exampleStudy()` ships the synthetic study `synthetic_example`.
* The bundled catalogue and example point to the sandbox test release
  `0.0.3-test`: the synthetic studies now carry the 99 delivered metadata
  columns (106 `colData` columns after the build).
* The template resources (`sampleCounts()`, `exampleCounts()`,
  `getResource()`, `listResources()`, `resourceMetadata()`,
  `metadata.csv`) are removed.
* Initial template: local / Zenodo / ExperimentHub backends, versioned
  resources (`sampleCounts_v1`, `sampleAnnotation_v1`), in-package example.
