# post-disaster-mobility-public

Public-data infrastructure for studying post-disaster residential mobility in the United States. This repository builds a reusable pipeline that:

1. Crosswalks U.S. counties to 2010 Public Use Microdata Areas (PUMAs) using the Census tract-to-PUMA relationship file.
2. Aggregates FEMA National Risk Index (NRI) county-level hazard scores to PUMAs via population-weighted means, producing both composite risk and hurricane-specific risk.
3. Aggregates CDC/ATSDR Social Vulnerability Index (SVI) 2018 theme percentile ranks to PUMAs on the same geography (supplementary infrastructure).
4. Rolls PUMA-level risk and SVI up to IPUMS migration-PUMAs (MIGPUMAs) — the only origin geography identified in IPUMS ACS migration variables.
5. Maps FEMA Individual Assistance (IA) county declarations for Hurricane Harvey (DR-4332-TX) and Hurricane Irma (DR-4337-FL) to PUMA and MIGPUMA geographies.

The pipeline is designed so that downstream analysis of household mobility on IPUMS ACS microdata can merge in origin-MIGPUMA risk, vulnerability, and disaster-treatment flags with no further geocoding work.

## Repository layout

```
post-disaster-mobility-public/
├── master.do                        # Orchestrator
├── code/
│   ├── 01_build_county_puma_crosswalk.do
│   ├── 02_aggregate_nri_to_puma.do
│   ├── 03_aggregate_svi_to_puma.do
│   ├── 04_aggregate_puma_to_migpuma.do
│   └── 05_build_fema_ia_mapping.do
├── python/
│   └── parse_ipums_ddi.py           # Utility: IPUMS DDI XML -> variable dictionary
├── data/
│   ├── raw/                         # Empty; see data/raw/README.md for downloads
│   ├── processed/                   # Generated outputs (gitignored)
│   └── public_inputs/               # Small, publishable derived inputs
├── docs/
│   ├── methodology.md
│   └── data_sources.md
├── output/
│   ├── tables/
│   └── logs/
├── CITATION.cff
├── LICENSE                          # MIT (code)
└── docs/LICENSE-docs                # CC BY 4.0 (documentation)
```

## Requirements

- Stata 18 (earlier 17.x should also work; no version-specific syntax is used).
- Python 3.10+ with `lxml` and `pandas` for the IPUMS DDI parser.

## How to run

1. Clone the repository and `cd` into it.
2. Download the six raw files listed in `data/raw/README.md` and place them in `data/raw/` with the exact filenames shown.
3. From the repo root, open Stata and run:

```
do master.do
```

The master script sets a `proj` global to the current working directory and then runs the five code scripts in order. Logs are written to `output/logs/`. Processed outputs are written to `data/processed/`.

## What this repository does and does not do

This repository contains only the geographic and risk-infrastructure stage of a larger project. It does not include:

- IPUMS ACS microdata (not redistributable under the IPUMS terms of use).
- IRS county-to-county migration flow data.
- Any household-level regression output.

Those downstream pieces are held privately and can be reproduced by researchers who independently obtain the restricted inputs and point the pipeline at them. The public repository is the reproducible shared foundation.

## Citation

If you use this code, please cite:

> Muhammad Taimoor Hayat (2026). *post-disaster-mobility-public: A public-data pipeline for linking FEMA risk, CDC vulnerability, and disaster declarations to IPUMS migration geographies.* GitHub repository. https://github.com/muhammadtaimoor3355-gif/post-disaster-mobility-public

A machine-readable citation is provided in `CITATION.cff`.
ORCID: 0009-0001-7373-8749

## License

Code is released under the MIT License (see `LICENSE`). Documentation under `docs/` is released under Creative Commons Attribution 4.0 International (see `docs/LICENSE-docs`).
