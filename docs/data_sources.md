# Data sources

All inputs to this pipeline are publicly available. None are redistributed in this repository; users must download them from the original providers.

## 1. Census tract to 2010 PUMA relationship file

- **Provider:** U.S. Census Bureau, Geography Division.
- **File:** `2010_Census_Tract_to_2010_PUMA.txt`
- **URL:** https://www2.census.gov/geo/docs/maps-data/data/rel/2010_Census_Tract_to_2010_PUMA.txt
- **Citation:** U.S. Census Bureau. *2010 Census Tract to 2010 PUMA Relationship File.* Washington, DC.
- **Terms of use:** public domain.

## 2. FEMA National Risk Index (county table)

- **Provider:** Federal Emergency Management Agency.
- **File:** `NRI_Table_Counties.csv`
- **Release pinned:** March 2023.
- **URL:** https://hazards.fema.gov/nri/data-resources
- **Citation:** Federal Emergency Management Agency. *National Risk Index, County Table, March 2023 release.* https://hazards.fema.gov/nri/
- **Terms of use:** public domain (U.S. federal government work).

## 3. CDC/ATSDR Social Vulnerability Index 2018

- **Provider:** Centers for Disease Control and Prevention / Agency for Toxic Substances and Disease Registry, Geospatial Research, Analysis, and Services Program.
- **File:** `SVI_2018_US_county.xlsx`
- **URL:** https://www.atsdr.cdc.gov/placeandhealth/svi/data_documentation_download.html
- **Citation:** Centers for Disease Control and Prevention / ATSDR. *Social Vulnerability Index 2018 Database US.* https://www.atsdr.cdc.gov/placeandhealth/svi/
- **Terms of use:** public domain (U.S. federal government work).

## 4. IPUMS USA PUMA-to-MIGPUMA composition file

- **Provider:** IPUMS USA, Minnesota Population Center.
- **File:** `puma_migpuma1_pwpuma00_2010.xls`
- **URL:** https://usa.ipums.org/usa/volii/10migpuma.shtml
- **Citation:** Steven Ruggles, Sarah Flood, Matthew Sobek, et al. *IPUMS USA: Version 15.0.* Minneapolis, MN: IPUMS, 2024. https://doi.org/10.18128/D010.V15.0
- **Terms of use:** this composition file is redistributable; IPUMS ACS microdata are **not**. See IPUMS USA terms at https://usa.ipums.org/usa/citation.shtml.

## 5. FEMA Individual Assistance county declarations

- **Provider:** Federal Emergency Management Agency, disaster declaration records.
- **Disasters used:**
  - **DR-4332-TX** — Hurricane Harvey, Texas. https://www.fema.gov/disaster/4332
  - **DR-4337-FL** — Hurricane Irma, Florida. https://www.fema.gov/disaster/4337
- **Files:** `fema_ia_harvey_counties.csv`, `fema_ia_irma_counties.csv` (compiled manually from the FEMA declaration pages; two-column format documented in `data/raw/README.md`).
- **Terms of use:** public domain.

## Non-redistributable inputs used downstream (not in this repository)

- **IPUMS ACS microdata** (samples 2017 and 2018). Obtainable by registering at https://usa.ipums.org and selecting the required variables, including `MIGPLAC1` and `MIGPUMA1`. Terms: IPUMS citation required; redistribution prohibited.
- **IRS Statistics of Income county-to-county migration data.** Obtainable at https://www.irs.gov/statistics/soi-tax-stats-migration-data. Terms: free public use; citation requested.
