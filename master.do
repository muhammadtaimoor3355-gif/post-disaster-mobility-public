* ==============================================================================
* master.do
*
* Orchestrator for post-disaster-mobility-public.
* Runs the five infrastructure scripts in order. Each script reads from
* data/raw/ and/or data/public_inputs/ and writes to data/processed/.
*
* Author:  Muhammad Taimoor Hayat (ORCID 0009-0001-7373-8749)
* Stata:   18 (compatible with 17)
*
* Before running:
*   1. Download the raw public inputs listed in data/raw/README.md and place
*      them in data/raw/.
*   2. Set the global macro `proj` below to this repository's absolute path.
*   3. Run:  do master.do
* ==============================================================================

clear all
set more off

* Set the project root here. Everything else resolves relative to it.
global proj "/replace/with/absolute/path/to/post-disaster-mobility-public"

cd "$proj"
capture mkdir output/logs
capture log close
log using "output/logs/master.log", replace

display as result _n "Running master.do from: $proj"
display "Stata version: " c(stata_version)

* Step 1: Build county-to-PUMA crosswalk from Census tract relationship file
do code/01_build_county_puma_crosswalk.do

* Step 2: Aggregate FEMA NRI county-level risk to PUMA level
do code/02_aggregate_nri_to_puma.do

* Step 3: Aggregate CDC SVI 2018 county-level themes to PUMA level
do code/03_aggregate_svi_to_puma.do

* Step 4: Aggregate PUMA-level risk and SVI up to migration-PUMA level
do code/04_aggregate_puma_to_migpuma.do

* Step 5: Map FEMA IA disaster declarations to PUMA and MIGPUMA geographies
do code/05_build_fema_ia_mapping.do

display as result _n "master.do complete. Outputs in data/processed/."

log close
