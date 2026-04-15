* ==============================================================================
* 04_aggregate_puma_to_migpuma.do
*
* Aggregates PUMA-level risk and SVI scores up to migration-PUMA (MIGPUMA)
* level using the IPUMS 2010 PUMA-to-MIGPUMA/POWPUMA composition file.
*
* Migration-PUMA is the only origin geography identified in the IPUMS ACS
* MIGPLAC1 / MIGPUMA1 variables, so any analysis of origin-to-destination
* mobility on ACS microdata requires risk and vulnerability measured at
* this geography.
*
* Because 2010 PUMAs are defined to have roughly equal population (~100K),
* an unweighted mean across the component PUMAs is appropriate.
*
* Input:   data/raw/puma_migpuma1_pwpuma00_2010.xls
*          data/processed/puma_risk_scores_2010.csv
*          data/processed/puma_svi_2018.csv
* Output:  data/processed/migpuma_risk_scores_2010.csv
*          data/processed/migpuma_svi_2018.csv
*
* Expected: 982 MIGPUMAs total; ~794 with hurricane risk.
* ==============================================================================

capture log close
log using "output/logs/04_migpuma.log", replace

* -------- Load IPUMS PUMA-to-MIGPUMA composition file -------------------------
import excel using "data/raw/puma_migpuma1_pwpuma00_2010.xls", firstrow clear

count
display as result "Loaded " r(N) " PUMA-MIGPUMA rows; expected 2,378."

* Expected columns: State, PUMA, MIGPUMA1. Rename if variant.
rename State      state
rename PUMA       puma
rename MIGPUMA1   migpuma

tostring state puma migpuma, replace format(%s)
replace state    = substr("00" + state,      -2, 2) if length(state)    < 2
replace puma     = substr("00000" + puma,    -5, 5) if length(puma)     < 5
replace migpuma  = substr("00000" + migpuma, -5, 5) if length(migpuma)  < 5

gen stpuma    = state + puma
gen stmigpuma = state + migpuma

keep state puma migpuma stpuma stmigpuma
tempfile xwalk
save `xwalk'

distinct stpuma
display as result "Unique PUMAs in composition file: " r(ndistinct)
distinct stmigpuma
display as result "Unique MIGPUMAs: " r(ndistinct)

* -------- Aggregate NRI risk to MIGPUMA ---------------------------------------
import delimited using "data/processed/puma_risk_scores_2010.csv", case(lower) clear
tostring stpuma, replace format(%s)
replace stpuma = substr("0000000" + stpuma, -7, 7) if length(stpuma) < 7

merge 1:1 stpuma using `xwalk', keep(match) nogen

* Unweighted mean across component PUMAs
preserve
drop if missing(risk_score)
collapse (mean) risk_score (count) n_component_pumas = stpuma, by(stmigpuma state migpuma)
count
display as result "MIGPUMAs with composite risk: " r(N)
tempfile migpuma_composite
save `migpuma_composite'
restore

preserve
drop if missing(hrcn_risks)
collapse (mean) hrcn_risks (count) n_component_pumas_hrcn = stpuma, by(stmigpuma)
count
display as result "MIGPUMAs with hurricane risk: " r(N)
tempfile migpuma_hurr
save `migpuma_hurr'
restore

use `migpuma_composite', clear
merge 1:1 stmigpuma using `migpuma_hurr', nogen

export delimited using "data/processed/migpuma_risk_scores_2010.csv", replace

* -------- Aggregate SVI to MIGPUMA --------------------------------------------
import delimited using "data/processed/puma_svi_2018.csv", case(lower) clear
tostring stpuma, replace format(%s)
replace stpuma = substr("0000000" + stpuma, -7, 7) if length(stpuma) < 7

merge 1:1 stpuma using `xwalk', keep(match) nogen

collapse (mean) svi_theme1 svi_theme2 svi_theme3 svi_theme4 svi_overall ///
    (count) n_component_pumas = stpuma, ///
    by(stmigpuma state migpuma)

count
display as result "MIGPUMAs with SVI: " r(N)

summarize svi_overall svi_theme1 svi_theme4

export delimited using "data/processed/migpuma_svi_2018.csv", replace

log close
