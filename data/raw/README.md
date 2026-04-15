# `data/raw/` — raw public inputs

This directory is intentionally empty in the repository. Run the pipeline on your own machine by downloading the following public files and placing them here with the exact filenames shown.

## Required files

| Filename | Source | Direct link |
|---|---|---|
| `2010_Census_Tract_to_2010_PUMA.txt` | U.S. Census Bureau, 2010 Census Tract to 2010 PUMA Relationship File | https://www2.census.gov/geo/docs/maps-data/data/rel/2010_Census_Tract_to_2010_PUMA.txt |
| `NRI_Table_Counties.csv` | FEMA National Risk Index, County-level table, March 2023 release | https://hazards.fema.gov/nri/data-resources |
| `SVI_2018_US_county.xlsx` | CDC/ATSDR Social Vulnerability Index, 2018 county dataset | https://www.atsdr.cdc.gov/placeandhealth/svi/data_documentation_download.html |
| `puma_migpuma1_pwpuma00_2010.xls` | IPUMS USA, 2010 PUMA-to-MIGPUMA/POWPUMA Composition File | https://usa.ipums.org/usa/volii/10migpuma.shtml |
| `fema_ia_harvey_counties.csv` | FEMA, DR-4332-TX Individual Assistance county list | Compiled manually from https://www.fema.gov/disaster/4332 (see format below) |
| `fema_ia_irma_counties.csv` | FEMA, DR-4337-FL Individual Assistance county list | Compiled manually from https://www.fema.gov/disaster/4337 (see format below) |

## Format for the FEMA IA county CSVs

Two columns, header row, one county per row:

```
stcofips,county_name
48015,Austin County
48039,Brazoria County
48071,Chambers County
...
```

Harvey: 41 rows. Irma: 45 rows. A starting list of IA-declared counties is embedded in the project methodology note and can be transcribed from the FEMA declaration pages linked above.

## NRI release note

The March 2023 release of the NRI was used when this pipeline was first developed. FEMA has since updated the NRI. For exact reproducibility, pin to the March 2023 release. If a newer release is used, expect PUMA-level risk scores to shift slightly because the underlying county-level hazard component scores have been revised.
