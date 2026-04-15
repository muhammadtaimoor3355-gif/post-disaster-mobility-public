# Methodology

This document describes the geographic and risk-infrastructure pipeline implemented in this repository. It is intentionally limited to the steps that operate on publicly redistributable inputs.

## Motivation

Analyses of post-disaster residential mobility on IPUMS ACS microdata can identify the origin of movers only at the **migration-PUMA (MIGPUMA)** level via `MIGPLAC1` and `MIGPUMA1`. Hazard exposure data (FEMA NRI), vulnerability data (CDC SVI), and disaster-treatment data (FEMA IA declarations) are all published at the **county** level. To merge these into any ACS-based mobility analysis, the county-level measures must be rewritten onto PUMA and then MIGPUMA geographies using a defensible weighting scheme.

## Step 1 — County to PUMA crosswalk

Source: `2010_Census_Tract_to_2010_PUMA.txt` (Census Bureau).

Each 2010 census tract is assigned to exactly one 2010 PUMA. We aggregate the tract-level file to county-PUMA pairs and define an **allocation factor**

```
afact = n_tracts(county, puma) / n_tracts(county)
```

which gives the fraction of a county's tracts that fall inside a given PUMA. For every county, the sum of `afact` across its PUMA pairs equals one (verified with a numerical tolerance of 1e-6). Because tracts within a county are roughly comparable in population, `afact` is a reasonable approximation to population share; a more exact alternative using block-level population is possible but not necessary at PUMA granularity.

## Step 2 — NRI county scores to PUMA

Source: `NRI_Table_Counties.csv` (FEMA NRI, March 2023 release).

For each county we take `RISK_SCORE` (composite), `HRCN_RISKS` (hurricane-specific), and `POPULATION`. For each PUMA we compute a population-weighted mean using `weight = population * afact`:

```
risk_puma = sum(risk_county * weight) / sum(weight)
```

calculated separately for composite and hurricane risk, and only over counties that have a non-missing value for the respective score. The population weight combines the county's own population with the share of that county that falls in the PUMA. This produces approximately 2,351 PUMAs with composite risk and approximately 1,808 PUMAs with hurricane risk.

## Step 3 — SVI county themes to PUMA

Source: `SVI_2018_US_county.xlsx` (CDC/ATSDR SVI 2018).

For each county we keep `RPL_THEME1` (socioeconomic status), `RPL_THEME2` (household composition & disability), `RPL_THEME3` (minority status & language), `RPL_THEME4` (housing type & transportation), the composite `RPL_THEMES`, and `E_TOTPOP`. The published missing code (-999) is normalized to Stata missing. We apply the same population-weighted aggregation as in Step 2, now using the SVI-provided county population as the size weight. Output is one row per PUMA with five theme scores and a total-weight diagnostic.

The SVI layer is supplementary infrastructure; the canonical mobility analysis uses NRI only. It is kept here because the mechanics are identical and the resulting PUMA-level SVI is reusable for any downstream vulnerability study.

## Step 4 — PUMA to MIGPUMA

Source: `puma_migpuma1_pwpuma00_2010.xls` (IPUMS USA composition file).

2010 PUMAs are defined to have roughly equal population (approximately 100,000 persons each), so an unweighted mean across the component PUMAs of a MIGPUMA is appropriate. We collapse:

- composite `risk_score` and hurricane `hrcn_risks` separately to MIGPUMA level;
- all five SVI scores to MIGPUMA level;

and record the number of component PUMAs entering each mean as a diagnostic (`n_component_pumas`). Expected output: 982 total MIGPUMAs, of which approximately 794 have hurricane risk.

## Step 5 — FEMA IA county declarations to PUMA/MIGPUMA

Sources: `fema_ia_harvey_counties.csv` and `fema_ia_irma_counties.csv` (compiled from FEMA declaration pages DR-4332-TX and DR-4337-FL).

A county list is transcribed from the FEMA declaration pages. Harvey has 41 IA-declared counties; Irma has 45. Each list is merged with the county-to-PUMA crosswalk, and any PUMA that contains at least one IA county is marked as IA-declared for that event. The PUMA-level IA file is then merged with the PUMA-to-MIGPUMA composition file to produce an IA-declared MIGPUMA list for each event (expected Harvey ≈ 18, Irma ≈ 32).

This is a tighter disaster-treatment definition than a state-level indicator; it lets downstream mobility analyses distinguish residents of IA-declared origin MIGPUMAs from other residents of TX or FL.

## Known limitations

- `afact` uses tract counts rather than tract population. The difference is small at PUMA level but non-zero. A future revision could import the 2010 tract-level `POP10` column from the relationship file and compute a population-exact `afact`.
- The NRI March 2023 release is pinned for reproducibility. FEMA has since released updated versions; users who choose a newer release should expect PUMA-level scores to shift slightly.
- The FEMA IA county lists are compiled manually from the declaration pages and should be spot-checked against the current FEMA record before reuse.
- MIGPUMA aggregation is unweighted; a MIGPUMA with a single high-risk PUMA component will not be pulled down by averaging, which is the intended behavior for a mobility-origin geography but may not suit every application.
