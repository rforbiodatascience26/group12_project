# Project Contributors

| Name                    | Student ID | GitHub username |
|-------------------------|------------|-----------------|
| Ricsi (Member 1)        | s263490    | s263490         |
| Daniel (Member 2)       | s263515    | s263515dtu      |
| Konstantinos (Member 3) | s263498    | DizzyForest     |
| Sasa (Member 4)         | s263479    | b-sasa          |
| Marie (Member 5)        | s260367    | mariekvl        |

## Presentation

[Direct link to the presentation](https://raw.githack.com/rforbiodatascience26/group12_project/main/doc/presentation.html)

## Project Overview

**Group 12: Gene expression differences between healthy and cancerous breast tissue (GSE7904)**

Research question: which expression probes differ between breast tumour samples and normal breast tissue in GSE7904, and do overall expression profiles separate the two groups?

## Data Retrieval

Data are **not** stored on GitHub. To reproduce the project:

1.  Dataset: GEO accession [GSE7904](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE7904) (Affymetrix Human Genome U133 Plus 2.0 Array, platform GPL570; 62 samples and 54,675 probe sets).
2.  Running `R/01_load.qmd` automatically creates `data/_raw/` and downloads `GSE7904_series_matrix.txt.gz` from NCBI GEO if it is not already present.
3.  The original downloaded file is preserved unchanged, and an MD5 checksum is recorded for provenance.

## Data Loading (`01_load.qmd`)

The first step of the analysis workflow is implemented in `R/01_load.qmd`. It retrieves the GSE7904 dataset from NCBI GEO, extracts the expression measurements and sample metadata, performs initial validation, and exports structured tables for downstream analysis.

### Data extraction and processing

1.  Reads the compressed Series Matrix file line by line (`gzfile()` and `readLines()`).
2.  Extracts sample identifiers, titles, source descriptions, and repeated sample-characteristics records via a reusable helper function and `purrr::map()`, assembling the metadata tibble with `dplyr::bind_cols()`.
3.  Locates the expression table using the Series Matrix boundary markers and imports the tab-delimited dChip signal matrix with `readr::read_tsv()`.
4.  Assigns biological tissue groups using `dplyr::mutate()` and `dplyr::case_when()`.
5.  Validates dimensions, sample ordering, missing values, and duplicate identifiers (`stopifnot()`), and writes `data/01_dat_load.tsv` and `data/01_sample_metadata.tsv`.

### Biological sample groups

| Original GEO category | Assigned group   | Number of samples |
|-----------------------|------------------|------------------:|
| Basal                 | Tumour           |                18 |
| non-BLC               | Tumour           |                21 |
| BRCA1                 | Tumour           |                 4 |
| NB                    | Normal breast    |                 7 |
| NO                    | Normal organelle |                12 |
| **Total**             |                  |            **62** |

The three tumour-related categories are combined into one `Tumour` group (`n = 43`). `Normal breast` (`n = 7`) and `Normal organelle` (`n = 12`) remain separate in `01_load.qmd`, and downstream cleaning (`02_clean.qmd`) filters to `Tumour` and `Normal breast` (`n = 50`) for the primary comparison.

## How to Run the Project

1.  Clone the repository and open `group12_project.Rproj` in RStudio.

2.  Install the required CRAN and Bioconductor packages:

    ``` r
    install.packages(c(
      "tidyverse", "here", "broom", "quarto", "ragg",
      "ggrepel", "gridExtra", "cowplot", "pheatmap", "BiocManager"
    ))

    BiocManager::install(c("vsn", "GEOquery"))
    ```

3.  Render the full workflow by rendering `R/00_all.qmd` (or in the R console: `quarto::quarto_render("R/00_all.qmd")`). Required `data/` and `results/` subdirectories are created automatically, and the raw GEO Series Matrix file is downloaded if missing.

4.  Output HTML reports appear in `results/R/`, figures in `results/figures/`, and summary tables in `results/tables/`.

Each `.qmd` file in `R/` can also be rendered independently from a fresh R session.

## Repository Structure

``` text
data/
  _raw/                          raw data (never edited, ignored by Git)
  01_dat_load.tsv                loaded expression matrix
  01_sample_metadata.tsv         loaded sample metadata
  02_dat_clean.tsv               cleaned expression matrix with Entrez gene IDs
  02_sample_metadata_clean.tsv   cleaned sample metadata (Tumour & Normal breast)
  03_sample_metadata_aug.rds     augmented metadata with factored tissue_group
R/
  00_all.qmd                     master document, runs the whole workflow
  01_load.qmd                    load data from NCBI GEO
  02_clean.qmd                   clean data and annotate probes (GPL570)
  03_augment.qmd                 create analysis-ready metadata factors
  04_describe.qmd                descriptive statistics and exploratory plots
  05_analysis_1.qmd              VSN normalization and differential expression
  06_analysis_2.qmd              PCA and hierarchical clustering
  99_proj_func.R                 shared helper functions
results/
  R/                             rendered HTML reports
  figures/                       generated PNG figures
  tables/                        generated TSV summary tables
doc/
  presentation.qmd               Quarto RevealJS presentation source
  presentation.html              rendered presentation
```

## Who Did What

| File                                                | Lead         |
|-----------------------------------------------------|--------------|
| `01_load.qmd`                                       | Ricsi        |
| `02_clean.qmd`                                      | Daniel       |
| `03_augment.qmd`, `04_describe.qmd`                 | Konstantinos |
| `05_analysis_1.qmd`                                 | Sasa         |
| `06_analysis_2.qmd`, `00_all.qmd`, `99_proj_func.R` | Marie        |

All members are responsible for all parts of the project.

## Collaboration Conventions

-   Work on branches and merge through pull requests with at least one reviewer.
-   Make small commits with descriptive messages, e.g., `"Add GSE7904 sample metadata import"`.
-   Use relative paths via `here::here()` only; do not use personal absolute paths.
-   Every `.qmd` must run from a fresh R session, reading its inputs from saved files rather than objects created in other documents.
-   Naming conventions: `tissue_group` factor levels are `"Normal breast"` and `"Tumour"`; sample IDs use GEO accessions (`sample_id`, e.g., `GSM194397`) and probe IDs use GPL570 probe-set identifiers (`probe_id`).
-   Do not re-clean or redefine sample groups downstream of `02_clean.qmd`.

## Declaration of Generative AI Use

Generative AI tools were used as supporting tools during the development of this project. In particular, ChatGPT (OpenAI), Claude (Anthropic) and Gemini (Google) were used to:

-   Explain R programming concepts, functions, and methods relevant to the data-processing and analysis workflow.
-   Support code review, debugging, and troubleshooting of R and Quarto scripts.
-   Assist with understanding bioinformatics concepts and the methodological choices made during the analysis.
-   Support the preparation and editing of project documentation, including README sections and presentation materials.

AI-generated suggestions and explanations were critically reviewed by the project members. Code was checked and tested within the project workflow, and scientific and methodological decisions were made and evaluated by the students.

The project members take full responsibility for the final code, analyses, interpretations, documentation, and conclusions. Generative AI was used as an assistance tool and not as a substitute for understanding or validating the work.

**AI tool references:** - OpenAI. ChatGPT. https://chatgpt.com/ (accessed during project preparation, November 2026). - Google. Gemini. https://gemini.google.com/ (accessed during project preparation, November 2026). - Anthropic. Claude. https://claude.ai/ (accessed during project preparation, November 2026).
