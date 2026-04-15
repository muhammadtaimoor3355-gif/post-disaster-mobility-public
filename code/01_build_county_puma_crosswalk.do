* ==============================================================================
* 01_build_county_puma_crosswalk.do
*
* Builds a county-to-PUMA crosswalk from the Census Bureau's 2010 Census
* Tract to 2010 PUMA Relationship File. Output has one row per county-PUMA
* pair with an allocation factor equal to the share of the county's tracts
* that fall inside that PUMA.
*
* Input:   data/raw/2010_Census_Tract_to_2010_PUMA.txt
* Output:  data/processed/county_puma_crosswalk_2010.csv
*
* Expected output: ~4,632 county-PUMA pairs covering ~3,225 counties.
* ==============================================================================

capture log close
log using "output/logs/01_crosswalk.log", replace

* Expected columns in the Census file:
*   STATEFP, COUNTYFP, TRACTCE, STATEFP10, PUMA5CE
* Column names vary slightly by vintage; rename defensively below.
import delimited using "data/raw/2010_Census_Tract_to_2010_PUMA.txt", varnames(1) case(lower) clear

count
display as result "Loaded " r(N) " tract-PUMA rows; expected ~74,091."

* Defensive renames: column names vary slightly across Census releases
capture confirm variable statefp
if !_rc {
    rename statefp state
}
capture confirm variable countyfp
if !_rc {
    rename countyfp county
}
capture confirm variable puma5ce
if !_rc {
    rename puma5ce puma
}

* Build a padded county FIPS (state + county, 5 digits) and padded PUMA
tostring state,  replace format(%02.0f)
tostring county, replace format(%03.0f)
tostring puma,   replace format(%05.0f)

gen stcofips = state + county
gen stpuma   = state + puma

* Spot-check
list state county puma stcofips stpuma in 1/5, clean

* Count tracts per (county, PUMA) pair
collapse (count) n_tracts = tractce, by(stcofips state county stpuma puma)

* Allocation factor = share of the county's tracts that fall in this PUMA
bysort stcofips: egen tract_total = total(n_tracts)
gen afact = n_tracts / tract_total

* Sanity: afact should sum to 1 within each county
bysort stcofips: egen afact_total = total(afact)
summarize afact_total
assert abs(afact_total - 1) < 1e-6
drop afact_total

count
display as result "Built " r(N) " county-PUMA pairs."

distinct stcofips
display as result "Unique counties: " r(ndistinct)

* Preview
list stcofips state county stpuma puma n_tracts afact in 1/10, clean

export delimited using "data/processed/county_puma_crosswalk_2010.csv", replace

log close
