* ==============================================================================
* 05_build_fema_ia_mapping.do
*
* Maps FEMA Individual Assistance (IA) disaster county declarations to PUMA
* and MIGPUMA geographies. Covers the two 2017 hurricane events:
*
*   DR-4332-TX (Hurricane Harvey):  41 IA-declared counties
*   DR-4337-FL (Hurricane Irma):    45 IA-declared counties
*
* The FEMA IA-declared county list is a precise disaster treatment, tighter
* than a full-state indicator (all TX or all FL residents). Any downstream
* ACS-based analysis benefits from being able to flag origin MIGPUMAs as
* IA-treated or not.
*
* Input:   data/raw/fema_ia_harvey_counties.csv   (cols: stcofips, county_name)
*          data/raw/fema_ia_irma_counties.csv     (cols: stcofips, county_name)
*          data/processed/county_puma_crosswalk_2010.csv
*          data/raw/puma_migpuma1_pwpuma00_2010.xls
* Output:  data/processed/fema_ia_puma_2017.csv
*          data/processed/fema_ia_migpuma_2017.csv
* ==============================================================================

capture log close
log using "output/logs/05_fema_ia.log", replace

* -------- Load and stack the two IA county lists ------------------------------
import delimited using "data/raw/fema_ia_harvey_counties.csv", varnames(1) case(lower) clear
gen event = "Harvey"
gen disaster_num = "DR-4332-TX"
tempfile harvey
save `harvey'

import delimited using "data/raw/fema_ia_irma_counties.csv", varnames(1) case(lower) clear
gen event = "Irma"
gen disaster_num = "DR-4337-FL"

append using `harvey'

tostring stcofips, replace format(%s)
replace stcofips = substr("00000" + stcofips, -5, 5) if length(stcofips) < 5

count
display as result "Total IA-declared counties (Harvey + Irma): " r(N) "  (expected ~86)"
tab event

tempfile ia
save `ia'

* -------- Map counties to PUMAs via crosswalk ---------------------------------
import delimited using "data/processed/county_puma_crosswalk_2010.csv", case(lower) clear
tostring stcofips stpuma, replace format(%s)
replace stcofips = substr("00000" + stcofips, -5, 5) if length(stcofips) < 5
replace stpuma   = substr("0000000" + stpuma,  -7, 7) if length(stpuma)   < 7

merge m:1 stcofips using `ia', keep(match) nogen

* A PUMA that contains any IA county is an IA PUMA.
* Keep the event tag; if a PUMA touches both events (unlikely), both tags persist.
duplicates drop stpuma event, force

count
display as result "IA-declared PUMAs: " r(N)
tab event

keep stpuma state puma event disaster_num
export delimited using "data/processed/fema_ia_puma_2017.csv", replace

* -------- Roll PUMAs up to MIGPUMAs -------------------------------------------
tempfile ia_pumas
save `ia_pumas'

import excel using "data/raw/puma_migpuma1_pwpuma00_2010.xls", firstrow clear
rename State     state
rename PUMA      puma
rename MIGPUMA1  migpuma

tostring state puma migpuma, replace format(%s)
replace state    = substr("00" + state,      -2, 2) if length(state)    < 2
replace puma     = substr("00000" + puma,    -5, 5) if length(puma)     < 5
replace migpuma  = substr("00000" + migpuma, -5, 5) if length(migpuma)  < 5
gen stpuma    = state + puma
gen stmigpuma = state + migpuma

merge 1:m stpuma using `ia_pumas', keep(match) nogen

duplicates drop stmigpuma event, force

count
display as result "IA-declared MIGPUMAs: " r(N)  "  (expected Harvey ~18, Irma ~32)"
tab event

keep stmigpuma state migpuma event disaster_num
export delimited using "data/processed/fema_ia_migpuma_2017.csv", replace

log close
