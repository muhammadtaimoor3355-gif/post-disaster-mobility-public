* ==============================================================================
* 03_aggregate_svi_to_puma.do
*
* Aggregates CDC/ATSDR Social Vulnerability Index (SVI) 2018 county-level
* theme percentile ranks to PUMA level using the same population-weighted
* procedure as the NRI aggregation.
*
* Supplementary infrastructure: the canonical Fayola analysis uses FEMA NRI
* only. SVI is aggregated here to demonstrate that the pipeline generalizes
* to vulnerability data on the same geography.
*
* SVI theme percentile ranks (RPL_THEME*):
*   1 = Socioeconomic Status
*   2 = Household Composition & Disability
*   3 = Minority Status & Language
*   4 = Housing Type & Transportation
*   THEMES = composite across all four
*
* Input:   data/raw/SVI_2018_US_county.xlsx
*          data/processed/county_puma_crosswalk_2010.csv
* Output:  data/processed/puma_svi_2018.csv
* ==============================================================================

capture log close
log using "output/logs/03_svi_puma.log", replace

* -------- Load SVI 2018, clean -999 missing codes -----------------------------
import excel using "data/raw/SVI_2018_US_county.xlsx", firstrow sheet("SVI_2018") clear

count
display as result "Loaded " r(N) " SVI rows; expected 3,142."

keep FIPS ST_ABBR COUNTY E_TOTPOP RPL_THEME1 RPL_THEME2 RPL_THEME3 RPL_THEME4 RPL_THEMES
rename FIPS stcofips
rename ST_ABBR state_abbr
rename COUNTY county_name
rename E_TOTPOP svi_pop

* SVI uses -999 for suppressed / missing. Normalize to Stata missing.
foreach v of varlist RPL_THEME1 RPL_THEME2 RPL_THEME3 RPL_THEME4 RPL_THEMES {
    replace `v' = . if `v' <= -999
}

* Pad stcofips to 5 characters
capture confirm string variable stcofips
if _rc {
    tostring stcofips, replace format(%05.0f)
}
else {
    replace stcofips = substr("00000" + stcofips, -5, 5) if length(stcofips) < 5
}

summarize RPL_THEME1 RPL_THEME2 RPL_THEME3 RPL_THEME4 RPL_THEMES

tempfile svi
save `svi'

* -------- Merge with crosswalk and aggregate to PUMA --------------------------
import delimited using "data/processed/county_puma_crosswalk_2010.csv", case(lower) clear
tostring stcofips stpuma, replace format(%s)
replace stcofips = substr("00000" + stcofips, -5, 5) if length(stcofips) < 5
replace stpuma   = substr("0000000" + stpuma,  -7, 7) if length(stpuma)   < 7

merge m:1 stcofips using `svi'
tab _merge
drop if _merge == 2
drop _merge

gen weight = svi_pop * afact

* Population-weighted PUMA means for each theme
collapse ///
    (mean) svi_theme1 = RPL_THEME1 ///
           svi_theme2 = RPL_THEME2 ///
           svi_theme3 = RPL_THEME3 ///
           svi_theme4 = RPL_THEME4 ///
           svi_overall = RPL_THEMES ///
    (sum)  total_svi_pop = weight ///
    [aw=weight], by(stpuma state puma)

count
display as result "PUMAs with SVI scores: " r(N)

summarize svi_theme1 svi_theme2 svi_theme3 svi_theme4 svi_overall
list stpuma state puma svi_overall svi_theme1 svi_theme4 in 1/10, clean

export delimited using "data/processed/puma_svi_2018.csv", replace

log close
