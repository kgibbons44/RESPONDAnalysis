/**** RESPOND DATA TRANSFORMATION ****/
/**** Prepared by: Kristen Gibbons ****/
/**** Date initialised: 04/09/2025 ****/
/**** Purpose: Transformation of the RESPOND data ****/

/** Transform the data to one row per patient per admission (i.e. wide format, rather than long format) **/
describe, fullnames
sort record_id redcap_event_name
/// drop test DAG
drop if redcap_data_access_group=="xtest" | redcap_data_access_group =="xtest_india" | redcap_data_access_group =="xtest_brazil"
save "OutputData\respond0.dta", replace
/// Keep event: screening_arm_1 - initial observations
use "OutputData\respond0.dta", clear
tab redcap_event_name scn_pt_eligibility_calc, m
tab redcap_event_name scn_pt_eligibility_calc
keep if ( redcap_event_name == "screening_arm_1" & redcap_repeat_instrument=="" )
keep if ( scn_dt~=. )
tab redcap_event_name scn_pt_eligibility_calc, m
tab redcap_event_name scn_pt_eligibility_calc
// Keep variables
describe record_id redcap_event_name redcap_data_access_group scn_dt-withdrawal_of_consen_v_0, full
keep record_id redcap_event_name redcap_data_access_group scn_dt-withdrawal_of_consen_v_0
gen scn_indata=1
sort record_id
save "OutputData\scn0.dta", replace
/// Keep event: study_crfs_arm_1 - initial observations
use "OutputData\respond0.dta", clear
tab redcap_event_name dem_hosp_adm_reason___1, m
tab redcap_event_name dem_hosp_adm_reason___1
keep if ( redcap_event_name == "study_crfs_arm_1" & redcap_repeat_instrument=="")
keep if ( demographics_complete~=. )
tab redcap_event_name demographics_complete, m
tab redcap_event_name demographics_complete
// Keep variables
describe record_id redcap_event_name redcap_data_access_group dem_vaccination-outcomes_complete, full
keep record_id redcap_event_name redcap_data_access_group dem_vaccination-outcomes_complete
gen crfs_indata=1
sort record_id
save "OutputData\crfs0.dta", replace
/// Keep event: reporting_aes_arm_1 - adverse events
use "OutputData\respond0.dta", clear
tab redcap_event_name ae_yn, m
keep if ( redcap_event_name == "reporting_aes_arm_1" & redcap_repeat_instrument=="" )
keep if ( ae_yn~=. )
tab redcap_event_name ae_yn, m
// Keep variables
describe record_id redcap_event_name redcap_data_access_group ae_yn-adverse_events_form_complete, full
keep record_id redcap_repeat_instance redcap_data_access_group redcap_event_name ae_yn-adverse_events_form_complete
// Save a version in long format
preserve
sort record_id
merge m:1 record_id using "OutputData\scn0.dta", keepusing(scn_dt scn_consent_dt scn_consent_yn scn_rand_dt scn_rand_alloc_calc scn_pt_status_calc woc_yn woc_withdraw_data_use)
keep if _merge==3
drop _merge
save "OutputData\ae_long0.dta", replace
restore
// Reshape the data
reshape wide ae_yn-adverse_events_form_complete, i(record_id) j(redcap_repeat_instance)
gen ae_indata=1
sort record_id	
save "OutputData\ae0.dta", replace
/// Keep event: reporting_pds_arm_1 - protocol deviations
use "OutputData\respond0.dta", clear
tab redcap_event_name pd_yn, m
keep if ( redcap_event_name == "reporting_pds_arm_1" & redcap_repeat_instrument=="" )
keep if ( pd_yn~=. )
tab redcap_event_name pd_yn, m
// Keep variables
describe record_id redcap_event_name redcap_repeat_instance redcap_data_access_group pd_yn-protocol_deviations__v_10, full
keep record_id redcap_event_name redcap_repeat_instance redcap_data_access_group pd_yn-protocol_deviations__v_10
// Save a version in long format
preserve
sort record_id
merge m:1 record_id using "OutputData\scn0.dta", keepusing(scn_dt scn_consent_dt scn_consent_yn scn_rand_dt scn_rand_alloc_calc scn_pt_status_calc woc_yn woc_withdraw_data_use)
keep if _merge==3
drop _merge
save "OutputData\pd_long0.dta", replace
restore
// Reshape the data
reshape wide pd_yn-protocol_deviations__v_10, i(record_id) j(redcap_repeat_instance)
gen pd_indata=1
sort record_id
save "OutputData\pd0.dta", replace
/// Keep event: follow_up_arm_1 - 6 month follow-up
use "OutputData\respond0.dta", clear
tab redcap_event_name fu_completed, m
tab redcap_event_name fu_completed
keep if ( redcap_event_name == "6_month_arm_1" & redcap_repeat_instrument=="" )
keep if ( fu_completed~=. )
tab redcap_event_name fu_completed, m
tab redcap_event_name fu_completed
// Keep variables
describe record_id redcap_event_name fu_completed-parent_feedback_complete, full
keep record_id redcap_event_name fu_completed-parent_feedback_complete
gen fup_6m_indata=1
sort record_id
save "OutputData\fu_6m0.dta", replace
/// Keep event: baseline - QoL survey and baseline assessment
tab  redcap_event_name
use "OutputData\respond0.dta", clear
tab redcap_event_name fu_completed, m
tab redcap_event_name fu_completed
keep if ( redcap_event_name == "baseline_arm_1" & redcap_repeat_instrument=="" )
keep if ( fu_completed~=. )
tab redcap_event_name fu_completed, m
tab redcap_event_name fu_completed
// Keep variables
describe record_id redcap_event_name fu_completed-quality_of_life_complete, full
keep record_id redcap_event_name fu_completed-quality_of_life_complete
rename * bl_* // give eveything a prefix of bl_ as intruments are also in 6 month follow-up
rename bl_record_id record_id 
rename bl_redcap_event_name redcap_event_name
sort record_id
gen bl_indata=1
save "OutputData\bl0.dta", replace
/// Keep event: sdv_arm_1 - source data verification
use "OutputData\respond0.dta", clear
keep if ( redcap_event_name == "record_tracking_arm_1" & redcap_repeat_instrument=="" )
// Keep variables
describe record_id redcap_event_name sdv_scn_completed-source_data_verifica_v_12, full
keep record_id redcap_event_name sdv_scn_completed-source_data_verifica_v_12
gen sdv_indata=1
sort record_id
save "OutputData\sdv0.dta", replace
/// Merge all the files together
use "OutputData\scn0.dta", clear
merge 1:1 record_id using "OutputData\crfs0.dta"
drop _merge
merge 1:1 record_id using "OutputData\bl0.dta"
drop _merge
merge 1:1 record_id using "OutputData\ae0.dta"
drop _merge
merge 1:1 record_id using "OutputData\pd0.dta"
drop _merge
merge 1:1 record_id using "OutputData\fu_6m0.dta"
drop _merge
merge 1:1 record_id using "OutputData\sdv0.dta"
drop _merge
save "RESPOND.dta", replace


**RANDOMISED ALLOCATION AND SITE FOR EACH DATA FILE
// Main data file
// Label randomisation variable and order as standard care = 1, hydrocort = 2, vit c and hydrocort = 3
// NB: numbering for electronic and manual randomisation in REDCap is 1: Vit C and Hydro, 2: Hydrocort, 3: Standard care
replace scn_rand_alloc_calc="1" if scn_rand_alloc_calc=="Standard Care"
replace scn_rand_alloc_calc="2" if scn_rand_alloc_calc=="Hydrocortisone Only"
replace scn_rand_alloc_calc="3" if scn_rand_alloc_calc=="Vitamin C and Hydrocortisone"
destring scn_rand_alloc_calc, replace
label define scn_rand_alloc_calc_ 1 "Standard Care" 2 "Hydrocort" 3 "Vit C & Hydrocort"
label values scn_rand_alloc_calc scn_rand_alloc_calc_
tab scn_rand_alloc_calc

// Recode data access group to site 
// Note: redacted for uploaded code to preserve blinding of site

save "RESPOND.dta", replace

// Prepare the PD long file
clear
use "OutputData\pd_long0.dta", replace
// Label randomisation variable and order as standard care = 1, hydrocort = 2, vit c and hydrocort = 3
replace scn_rand_alloc_calc="1" if scn_rand_alloc_calc=="Standard Care"
replace scn_rand_alloc_calc="2" if scn_rand_alloc_calc=="Hydrocortisone Only"
replace scn_rand_alloc_calc="3" if scn_rand_alloc_calc=="Vitamin C and Hydrocortisone"
destring scn_rand_alloc_calc, replace
label define scn_rand_alloc_calc_ 1 "Standard Care" 2 "Hydrocort" 3 "Vit C & Hydrocort"
label values scn_rand_alloc_calc scn_rand_alloc_calc_
tab scn_rand_alloc_calc
tab woc_yn, m 

// Recode data access group to site
// Note: redacted for uploaded code to preserve blinding of site

// Drop PDs entered into REDCap but deemed not PDs
drop if pd_analysis_exc==1

save "OutputData\pd_long0.dta", replace

// Prepare the AE long file
clear
use "OutputData\ae_long0.dta", replace
// Label randomisation variable and order as standard care = 1, hydrocort = 2, vit c and hydrocort = 3
// NB: numbering for electronic and manual randomisation in REDCap is 1: Vit C and Hydrocort, 2: Hydrocort, 3: Standard care
replace scn_rand_alloc_calc="1" if scn_rand_alloc_calc=="Standard Care"
replace scn_rand_alloc_calc="2" if scn_rand_alloc_calc=="Hydrocortisone Only"
replace scn_rand_alloc_calc="3" if scn_rand_alloc_calc=="Vitamin C and Hydrocortisone"
destring scn_rand_alloc_calc, replace
label define scn_rand_alloc_calc_ 1 "Standard Care" 2 "Hydrocort" 3 "Vit C & Hydrocort"
label values scn_rand_alloc_calc scn_rand_alloc_calc_
tab scn_rand_alloc_calc
tab scn_pt_status_calc, m
tab woc_yn, m 

// Recode data access group to site
// Note: redacted for uploaded code to preserve blinding of site

// Drop AEs entered into REDCap but deemed not AEs
drop if ae_analysis_exc==1

save "OutputData\ae_long0.dta", replace



