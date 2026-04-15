* ==============================================================================
* 02_aggregate_nri_to_puma.do
*
* Aggregates FEMA National Risk Index (NRI) county-level risk scores up to
* the PUMA level using population-weighted means over the county-to-PUMA
* crosswalk. Produces both composite risk (RISK_SCORE) and hurricane-
* specific risk (HRCN_RISKS).
*
* Input:   data/raw/NRI_Table_Counties.csv
*          data/processed/county_puma_crosswalk_2010.csv
* Output:  data/processed/puma_risk_scores_2010.csv
*
* Expected output: ~2,351 PUMAs with composite risk; ~1,808 with hurricane.
* ==============================================================================

capture log close
log using "output/logs/02_nri_puma.log", replace

* -------- Load NRI county file and keep only what we need ---------------------
import delimited using "data/raw/NRI_Table_Counties.csv", varnames(1) case(lower) clear

count
display as result "Loaded " r(N) " NRI county rows; expected 3,231."

* Quick look at the column names to confirm expected fields are there
describe stcofips risk_score hrcn_risks population, varlist

* Some NRI releases ship without leading zeros on stcofips; pad defensively
capture confirm string variable stcofips
if _rc {
    tostring stcofips, replace format(%05.0f)
}

* NRI codes NA as missing strings or -999 in some fields; normalize
destring risk_score hrcn_risks population, force replace
replace risk_score = . if risk_score < 0
replace hrcn_risks = . if hrcn_risks < 0

summarize risk_score hrcn_risks population, detail

keep stcofips risk_score hrcn_risks population
tempfile nri
save `nri'

* -------- Merge with the crosswalk and aggregate to PUMA ----------------------
import delimited using "data/processed/county_puma_crosswalk_2010.csv", case(lower) clear
tostring stcofips stpuma, replace format(%s)
* Pad if they came in as numeric
replace stcofips = substr("00000" + stcofips, -5, 5) if length(stcofips) < 5
replace stpuma   = substr("0000000" + stpuma,  -7, 7) if length(stpuma)   < 7

merge m:1 stcofips using `nri'

* Diagnostics: how many crosswalk pairs found an NRI match
tab _merge
* A handful of unmatched counties (territories, boundary changes) is expected
drop if _merge == 2
drop _merge

* Population weight combines county population with the allocation factor
gen weight = population * afact
assert !missing(weight) | missing(risk_score)

* Composite risk at PUMA level: population-weighted mean
preserve
drop if missing(risk_score)
collapse (mean) risk_score [aw=weight] (sum) total_pop = weight (count) n_counties = stcofips, by(stpuma state puma)
count
display as result "PUMAs with composite risk: " r(N)
tempfile puma_composite
save `puma_composite'
restore

* Hurricane-specific risk: same procedure but restricted to counties with it
preserve
drop if missing(hrcn_risks)
collapse (mean) hrcn_risks [aw=weight] (count) n_counties_hrcn = stcofips, by(stpuma)
count
display as result "PUMAs with hurricane risk: " r(N)
tempfile puma_hurr
save `puma_hurr'
restore

* Join the two and export
use `puma_composite', clear
merge 1:1 stpuma using `puma_hurr'
tab _merge
drop _merge

* Preview
summarize risk_score hrcn_risks
list stpuma state puma risk_score hrcn_risks total_pop n_counties in 1/10, clean

export delimited using "data/processed/puma_risk_scores_2010.csv", replace

log close
