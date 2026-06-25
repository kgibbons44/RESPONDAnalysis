/**** RESPOND OUTCOMES ****/
/**** Prepared by: Kristen Gibbons & Renate Le Marsney ****/
/**** Date initialised: 04/09/2025 ****/
/**** Purpose: Generation of Outcomes for RESPOND ****/

use "RESPOND.dta", replace

**SCREENING

// Reasons for non-eligibility - inclusion criteria
gen inc_cri_met = 1
foreach v of varlist scn_inc_cri* {
	replace inc_cri_met = 0 if `v'==0
}

// Reasons for non-eligibility - exclusion criteria
gen exc_cri_not_met = 1
foreach v of varlist scn_exc_cri* {
	replace exc_cri_not_met = 0 if `v'==1
}

**BASELINE CHARACTERISTICS

// Age at randomisation in months which combined calculated and estimated age in months
gen scn_rand_age_mths = scn_rand_age_months if scn_rand_age_months~=.
replace scn_rand_age_mths = scn_rand_age_months_est if scn_rand_age_months_est~=.
label variable scn_rand_age_mths "Age at randomisation in months" 

// Age at randomisation in years 
gen scn_rand_age_yrs = scn_rand_age_months/12
label variable scn_rand_age_yrs "Age at randomisation in years" 

// Set values of 555555, 999999 to missing for relevant variables 
mvdecode *_hr *_rr *_sbp  *_mbp  *_dbp *_temp *_temp_f bl_ph *_base *_base_in *_lactate *_lactate_br  *_na out_na_* bl_cl *_alat *_alat_op out_alat_* out_alat_op_* bl_hb bl_hb_in *_crp ///
*_creatinine *_creatinine_in *_pao2 *_paco2 *_bga_fio2  *_gcs *_platelets *_platelets_in *_bilirubin* *_bilirubin_in* *_spo2 *_fio2 *_glucose* *_glucose_in* *_neutrophil *_neutrophil_in *_inr *_wcc *_wcc_in ///
bl_fb_total dem_weight , mv(999999=.\ 555555=.)

// Country of recruitment 
// Note: redacted for uploaded code to preserve blinding of site

// Site of recruitment with Brazil sites collapsed
// Note: redacted for uploaded code to preserve blinding of site

/// Convert laboratory results to units used in ANZ for Indian and Brazilian sites
// Creatinine (mg/dL to umol, x 88.4)
// Bilirubin (mg/dL to umol, x 17.04)
// Lactate (mg/dL to mmol, x 0.111) 
// Base excess (mEq/L to mmol, x1) 
// Platelets & wcc (1000/uL to 10^9/L, x 1) 
// PaO2 and PaCO2 (kPa to mmHg, x 7.50062) [only relevant for one site]
foreach i in bl t24 t48 t72 {
	replace `i'_creatinine = `i'_creatinine_in*88.4 if country == 3 | country == 4
	replace `i'_creatinine_op = `i'_creatinine_op_in if country == 3 | country == 4
	replace `i'_bilirubin = `i'_bilirubin_in*17.04 if country == 3 | country == 4
	replace `i'_bilirubin_op = `i'_bilirubin_op_in if country == 3 | country == 4
	replace `i'_lactate = `i'_lactate_br*0.111 if country == 4
	replace `i'_base = `i'_base_in if country == 3
	replace `i'_platelets = `i'_platelets_in if country == 3
	replace `i'_wcc = `i'_wcc_in if country == 3
	replace `i'_paco2 = `i'_paco2*7.50062 if country == 2
	replace `i'_pao2 = `i'_pao2*7.50062 if country == 2
}

// Bilirubin on outcomes form
foreach i in 04 05 06 07 {
	replace out_bilirubin_`i' = out_bilirubin_in_`i'*17.04 if country == 3 | country == 4
	replace out_bilirubin_op_`i' = out_bilirubin_op_in_`i' if country == 3 | country == 4
}

// Baseline glucose (mg/dL to mmol, x 0.0555) to ANZ units for Indian and Brazilian sites
replace bl_glucose = bl_glucose_in*0.0555 if country == 3 | country == 4

// Glucose (mg/dL to mmol, x 0.0555) on outcomes form to ANZ units for Indian and Brazilian sites
foreach i in 01 02 03 04 05 06 07 {
	replace out_glucose_`i' = out_glucose_in_`i'*0.0555 if country == 3 | country == 4
}

// Baseline hb (g/dL to g/L, x 10) to ANZ units for Indian and Brazilian sites
replace bl_hb = bl_hb_in*10 if country == 3 | country == 4

// Baseline neutrophils (1000/uL to 10^9/L, x 1) to ANZ units for Indian sites 
replace bl_neutrophil = bl_neutrophil_in if country == 3 

// Temperature (F to C, (F-32)*5/9) to ANZ units for Indian sites 
foreach i in bl t24 t48 t72 {
	replace `i'_temp = (`i'_temp_f-32)*5/9 if country == 3
}

// Any comordidity variable
gen cc_any = 0 if dem_cc_neuro==0 &  dem_cc_resp==0 & dem_cc_gastro==0 & dem_cc_metabol==0 & dem_cc_malig==0 & dem_cc_techdep==0 & dem_cc_cardio==0 & dem_cc_renal==0 & dem_cc_haem==0 & dem_cc_congen==0 & dem_cc_prem==0 & dem_cc_transpl==0 & dem_cc_mentalh==0 & dem_cc_onc==0 & dem_cc_other==0 
replace cc_any = 1 if dem_cc_neuro==1 |  dem_cc_resp==1 | dem_cc_gastro==1 | dem_cc_metabol==1 | dem_cc_malig==1 | dem_cc_techdep==1 | dem_cc_cardio==1 | dem_cc_renal==1 | dem_cc_haem==1 | dem_cc_congen==1 | dem_cc_prem==1 | dem_cc_transpl==1 | dem_cc_mentalh==1 | dem_cc_onc==1 | dem_cc_other==1
label define yn 1 "Yes" 0 "No"
label values cc_any yn
label variable cc_any "Any comorbidity"
tab cc_any, m

// Combine oncology and malignancy comorbidity 
gen dem_onc_malig = 0 if  dem_cc_malig==0 &  dem_cc_onc==0
replace dem_onc_malig = 1 if  dem_cc_malig==1 |  dem_cc_onc==1
label values dem_onc_malig yn
label variable dem_onc_malig "Oncology cc or malignancy cc"
tab dem_onc_malig, m

// Baseline PaO2/FiO2
gen bl_pao2_fio2 = (bl_pao2/bl_bga_fio2) if bl_pao2~=. & bl_bga_fio2~=.

// ECMO at baseline - 1 = Commenced prior to admission, 2 = Commenced during this admission if ECMO start<=randomisation time
gen bl_ecls_grp = 0 if bl_ecls==0
replace bl_ecls_grp = 1 if bl_ecls==1 | (bl_ecls==2 & (out_ecls_dt_start_01<= scn_rand_dt | out_ecls_dt_start_01==.))
replace bl_ecls_grp = 0 if bl_ecls==2 & (out_ecls_dt_start_01> scn_rand_dt & out_ecls_dt_start_01~=. )
label values bl_ecls_grp yn
label variable bl_ecls_grp "Baseline ECMO"
tab bl_ecls_grp bl_ecls, m

// Total amount of IV fluid boluses administered the last 4 hours prior to randomisation in kg in those with total >0
gen bl_fb_total_kg = bl_fb_total/dem_weight if bl_fb_total>0 & bl_fb_total~=. & dem_weight~=.
label variable bl_fb_total_kg "Baseline IV fluid (ml/kg)"

**STUDY TREATMENTS

// Define the 72 hours post-randomisation date and time
gen double post3dayrand_dt = scn_rand_dt+3*24*60*60*1000
format post3dayrand_dt %tc

// Hydrocortisone given in the study treatment timeframe
// Must be given within 72 hours post-randomisation
gen trt_hydro_yn_st = 0 if trt_hydro_yn==0
replace trt_hydro_yn_st = 1 if trt_hydro_yn==1 & trt_hydro_dt_first<post3dayrand_dt & trt_hydro_dt_last>=scn_rand_dt & trt_hydro_dt_first~=. & trt_hydro_dt_last~=.
replace trt_hydro_yn_st = 0 if trt_hydro_yn==1 & (trt_hydro_dt_first>=post3dayrand_dt | trt_hydro_dt_last<scn_rand_dt) & trt_hydro_dt_first~=. & trt_hydro_dt_last~=.
replace trt_hydro_yn_st = 0 if trt_hydro_dt_first==. & trt_hydro_dt_last==.
tab trt_hydro_yn_st trt_hydro_yn, m
label values trt_hydro_yn_st yn
label variable trt_hydro_yn_st "Hydrocortisone within 72 hours"
tab trt_hydro_yn_st, m

// Vitamin C given in the study treatment timeframe
// Must be given within 72 hours post-randomisation
gen trt_vitc_yn_st = 0 if trt_vitc_yn==0
replace trt_vitc_yn_st = 1 if trt_vitc_yn==1 & trt_vitc_dt_first<post3dayrand_dt & trt_vitc_dt_last>=scn_rand_dt & trt_vitc_dt_first~=. & trt_vitc_dt_last~=.
replace trt_vitc_yn_st = 0 if trt_vitc_yn==1 & (trt_vitc_dt_first>=post3dayrand_dt | trt_vitc_dt_last<scn_rand_dt) & trt_vitc_dt_first~=. & trt_vitc_dt_last~=.
replace trt_vitc_yn_st = 0 if trt_vitc_dt_first==. & trt_vitc_dt_last==.
tab trt_vitc_yn_st trt_vitc_yn, m
label values trt_vitc_yn_st yn
label variable trt_vitc_yn_st "Vitamin c within 72 hours"
tab trt_vitc_yn_st, m

// Time to commencement of hydrocortisone after randomisation in minutes
gen t_rand_trt_hydro_hrs = hours(trt_hydro_dt_first-scn_rand_dt) if trt_hydro_yn_st==1
gen t_rand_trt_hydro_mins = t_rand_trt_hydro_hrs*60
label variable t_rand_trt_hydro_mins "Time to hydrocortisone commencement"

// Time to commencement of vitamin c after randomisation in minutes
gen t_rand_trt_vitc_hrs = hours(trt_vitc_dt_first-scn_rand_dt) if trt_vitc_yn==1
gen t_rand_trt_vitc_mins = t_rand_trt_vitc_hrs*60
label variable t_rand_trt_vitc_mins "Time to vitamin c commencement"

// Cumulative hydrocortisone dose post-randomisation
// Cumulative for the duration of treatment i.e study protocol dose 
gen trt_hydro_total_kg = trt_hydro_total/dem_weight if trt_hydro_yn_st==1
label variable trt_hydro_total_kg "Cumulative hydrocortisone dose"

// Cumulative vitamin C dose post-randomisation
// Cumulative for the duration of treatment i.e study protocol dose 
gen trt_vitc_total_kg = trt_vitc_total/dem_weight if trt_vitc_yn_st==1
label variable trt_vitc_total_kg "Cumulative vitamin c dose"

// Duration of study protocol dose of hydrocortisone
gen trt_hydro_dur_hr = hours(trt_hydro_dt_last-trt_hydro_dt_first) if trt_hydro_yn_st==1
label variable trt_hydro_dur_hr "Duration of hydrocortisone"

// Duration of study protocol dose of vitamin C
gen trt_vitc_dur_hr = hours(trt_vitc_dt_last-trt_vitc_dt_first) if trt_vitc_yn_st==1
label variable trt_vitc_dur_hr "Duration of vitamin c"

**PRIMARY AND SECONDARY OUTCOMES**

// Time alive and free of vasopressors, censored at 7 days (168 hours) post-randomisation
// Patients dying within 7 days post-randomisation will be set to zero days
tab out_vaso, m
tab out_vaso_num, m

* Define the 7 days post-randomisation date and time
gen double post7dayrand_dt = scn_rand_dt+7*24*60*60*1000
format post7dayrand_dt %tc

* Initial vasopressor episode duration - first start time to first stop time where start > randomisation; randomisation to first stop where start < randomisation
gen vaso_dur_initial = hours(out_vaso_dt_stop_01-out_vaso_dt_start_01)/24 if out_vaso==1 & out_vaso_dt_start_01>=scn_rand_dt & ~missing(scn_rand_dt) & ~missing(out_vaso_dt_start_01) & ~missing(out_vaso_dt_stop_01)
replace vaso_dur_initial = hours(out_vaso_dt_stop_01-scn_rand_dt)/24 if out_vaso==1 & out_vaso_dt_start_01<scn_rand_dt & ~missing(scn_rand_dt) & ~missing(out_vaso_dt_start_01) & ~missing(out_vaso_dt_stop_01)

* If initial vasopressor episode lasts longer than 7 days post-randomisation then set to 7 days
replace vaso_dur_initial = 7 if out_vaso_dt_stop_01>post7dayrand_dt & ~missing(out_vaso_dt_stop_01)

* Set vasopressor duration as the initial value
gen vaso_dur = vaso_dur_initial if ~missing(vaso_dur_initial)

* Add on each of the subsequent vasopressor episodes
foreach i in 02 03 04 05 06 07 08 09 10 {
	
	* Calculate difference between start and stop times of ventilator episode
	gen vaso_dur`i' = hours(out_vaso_dt_stop_`i'-out_vaso_dt_start_`i')/24 if ~missing(out_vaso_dt_stop_`i') & ~missing(out_vaso_dt_start_`i')
	
	* Calculate the duration of vasopressor episode if less than 7 days post-randomisation and add to current total
	replace vaso_dur`i' = 0 if out_vaso_dt_start_`i'>post7dayrand_dt & ~missing(out_vaso_dt_start_`i') & ~missing(post7dayrand_dt)
	replace vaso_dur`i' = hours(post7dayrand_dt-out_vaso_dt_start_`i')/24 if out_vaso_dt_start_`i'<post7dayrand_dt & out_vaso_dt_stop_`i'>=post7dayrand_dt & ~missing(post7dayrand_dt) & ~missing(out_vaso_dt_stop_`i') & ~missing(out_vaso_dt_start_`i')
	replace vaso_dur = vaso_dur+vaso_dur`i' if ~missing(vaso_dur`i')
	
}

* If no vasopressor episodes after randomisation then set the duration of vasopressor to maximum of 0
replace vaso_dur = 0 if out_vaso==0

* Translate to vasopressor free days
gen vasopressor_survival = 7-vaso_dur if ~missing(vaso_dur)
label variable vasopressor_survival "Vasopressor-free survival"

* If the patient dies within the 7 days post-randomisation set the vasopressor free days to 0
gen death_7day = 1 if out_death_dt<post7dayrand_dt & ~missing(out_death_dt) & ~missing(post7dayrand_dt)
replace death_7day = 0 if ( out_death_dt>=post7dayrand_dt & ~missing(out_death_dt) & ~missing(post7dayrand_dt) ) | out_28d_status==1
replace vasopressor_survival = 0 if death_7day==1 // should set to missing if survival unknown

// Alive and free of multi-organ dysfunction
// Multi-organ dysfunction measured by a pSOFA (Pediatric Sequential Organ Assessment) score, increase in organ-specific subscore of >0 in at least 2 organs from baseline to  72 post-randomisation
* Run pSOFA do file to generate pSOFA scores and subscores at each timepoint
do "RESPOND pSOFA & Phoenix"

* Variable for increase > 0 for each subscore from baseline to 72 hours post-randomisation
foreach i in gcs map creatinine resp plat bili {
	gen `i'_od_new = 0
	replace `i'_od_new = 1 if t72_`i'_ps_pts> bl_`i'_ps_pts & ~missing(t72_`i'_ps_pts) & ~missing(t72_`i'_ps_pts)
}

* Number of subscores with increase >0 from baseline to 72 hours post-randomisation
egen od_new_num = rowtotal(gcs_od_new map_od_new creatinine_od_new resp_od_new plat_od_new bili_od_new)

* Generate multi-organ dysfunction if increase >0 in 2 or more organs (subscores)
gen mod = 0
replace mod = 1 if od_new_num>=2 & ~missing(od_new_num)
label values mod yn
label variable mod "Multi-organ dysfunction"

* Death within 3 days post-randomisation
gen death_3day = 1 if out_death_dt<post3dayrand_dt & ~missing(out_death_dt) & ~missing(post3dayrand_dt)
replace death_3day = 0 if ( out_death_dt>=post3dayrand_dt & ~missing(out_death_dt) & ~missing(post3dayrand_dt) ) | out_28d_status==1

* Generate composite of alive and free from multi-organ dysfunction at 72 hours post-randomisation
gen alive_nomod = 0
replace alive_nomod = 1 if (od_new_num<2 & death_3day==0) & ~missing(od_new_num) & ~missing(death_3day)
label values alive_nomod yn
label variable alive_nomod "Alive and free from multi-organ dysfunction"
tab alive_nomod, m

// PICU-free survival
// Patients dying within 28 days post-randomisation will be set to zero days
* Define the 28 days post-randomisation date and time
gen double post28dayrand_dt = scn_rand_dt+28*24*60*60*1000
format post28dayrand_dt %tc

* Initial PICU admission - randomisation to first PICU discharge
gen picu_dur_initial = hours(out_picu_dc_dt - scn_rand_dt)/24 if ~missing(scn_rand_dt) & ~missing(out_picu_dc_dt) 

* If initial PICU admission lasts longer than 28 days post-randomisation then set to 28 days
replace picu_dur_initial = 28 if out_picu_dc_dt>post28dayrand_dt & ~missing(out_picu_dc_dt)

* Set PICU duration as the initial value
gen picu_dur = picu_dur_initial if ~missing(picu_dur_initial)

* Add on each of the subsequent PICU admissions
foreach i in 01 02 03 {
	
	* Calculate difference between start and stop times of PICU admission
	gen picu_dur`i' = hours(out_28d_picu_dc_dt_`i'-out_28d_picu_adm_dt_`i')/24 if ~missing(out_28d_picu_dc_dt_`i') & ~missing(out_28d_picu_adm_dt_`i')
	
	* Calculate the duration of PICU admission if less than 28 days post-randomisation and add to current total
	replace picu_dur`i' = 0 if out_28d_picu_adm_dt_`i'>post28dayrand_dt & ~missing(out_28d_picu_adm_dt_`i') & ~missing(post28dayrand_dt)
	replace picu_dur`i' = hours(post28dayrand_dt-out_28d_picu_adm_dt_`i')/24 if out_28d_picu_adm_dt_`i'<post28dayrand_dt & out_28d_picu_dc_dt_`i'>=post28dayrand_dt & ~missing(post28dayrand_dt) & ~missing(out_28d_picu_dc_dt_`i') & ~missing(						out_28d_picu_adm_dt_`i')
	replace picu_dur = picu_dur+picu_dur`i' if ~missing(picu_dur`i')
	
}

* Set PICU length of stay to PICU duration, for PICU length of stay outcome, censored at 28 days post-randomisation
gen picu_los = picu_dur
label variable picu_los "PICU LOS"

* Translate to PICU-free days
gen picu_survival = 28-picu_dur if ~missing(picu_dur)
label variable picu_survival "PICU free survival"

* If the patient dies within the 28 days post-randomisation set the PICU-free days to 0
gen death_28day = 1 if out_death_dt<post28dayrand_dt & ~missing(out_death_dt) & ~missing(post28dayrand_dt)
replace death_28day = 0 if (out_death_dt>=post28dayrand_dt & ~missing(out_death_dt) & ~missing(post28dayrand_dt) ) | out_28d_status==1
replace picu_survival = 0 if death_28day==1

// Survival free of organ support within 28 days post-randomisation
// Defined as free of ventilation, inotropes/vasopressors, extracorporeal membrane oxygenation (ECMO) and renal replacement therapy
// Patients dying within 28 days post-randomisation will be set to zero days
* Create long datasets for each type of organ support
preserve
keep record_id out_vaso_dt_* 
reshape long out_vaso_dt_start_ out_vaso_dt_stop_ , i(record_id) j(episode) string
format out_vaso_dt_*  %tc
rename out_vaso_dt_start_ out_epi_dt_start_
rename out_vaso_dt_stop_ out_epi_dt_stop_
save "RESPOND_vaso_episodes.dta", replace
restore

preserve
keep record_id out_inv_dt_* 
reshape long out_inv_dt_start_ out_inv_dt_stop_ , i(record_id) j(episode) string
format out_inv_dt_*  %tc
rename out_inv_dt_start_ out_epi_dt_start_
rename out_inv_dt_stop_ out_epi_dt_stop_
save "RESPOND_inv_episodes.dta", replace
restore

preserve
keep record_id out_ecls_dt_* 
reshape long out_ecls_dt_start_ out_ecls_dt_stop_ , i(record_id) j(episode) string
format out_ecls_dt_*  %tc
rename out_ecls_dt_start_ out_epi_dt_start_
rename out_ecls_dt_stop_ out_epi_dt_stop_
save "RESPOND_ecmo_episodes.dta", replace
restore

preserve
keep record_id out_rrt_dt_* 
reshape long out_rrt_dt_start_ out_rrt_dt_stop_ , i(record_id) j(episode) string
format out_rrt_dt_*  %tc
rename out_rrt_dt_start_ out_epi_dt_start_
rename out_rrt_dt_stop_ out_epi_dt_stop_
save "RESPOND_rrt_episodes.dta", replace

* Append all files for organ support episodes and create episodes for organ support that combine overlapping episodes
append using "RESPOND_vaso_episodes.dta" "RESPOND_inv_episodes.dta" "RESPOND_ecmo_episodes.dta"
save "RESPOND_os_episodes.dta", replace
drop if out_epi_dt_start_==.
sort record_id out_epi_dt_start_ out_epi_dt_stop_

* If multiple procedures start on the same day, use the latest end date
bysort record_id out_epi_dt_start_ (out_epi_dt_stop_): gen double maxpend = out_epi_dt_stop_[_N]
format maxpend %tc

* Ensure max end date is non-decreasing over time
by record_id: replace maxpend = max(maxpend, maxpend[_n-1]) if _n > 1

* A non-overlapping interval starts after max end date of the previous observation
by record_id: gen a_gap = out_epi_dt_start_ > maxpend[_n-1]

* Group observations without a gap using a running sum
by record_id: gen group_id = sum(a_gap)

collapse (min) out_epi_dt_start_ (max) out_epi_dt_stop_, by(record_id group_id)
rename out_epi_dt_start_ out_os_epi_dt_start_
rename out_epi_dt_stop_ out_os_epi_dt_stop_
gen episode = group_id +1

* Tranform back into wide form to merge with primary dataset
drop group_id
reshape wide out_os_epi_dt_start_ out_os_epi_dt_stop_, i(record_id) j(episode)
save "RESPOND_os_episodes.dta", replace
restore

* Merge organ support episodes onto primary dataset
merge 1:1 record_id using "RESPOND_os_episodes.dta"
drop _merge

* Initial organ support episode duration - first start time to first stop time where start > randomisation; randomisation to first stop where start < randomisation
gen os_dur_initial = hours(out_os_epi_dt_stop_1-out_os_epi_dt_start_1)/24 if out_os_epi_dt_start_1>=scn_rand_dt & ~missing(scn_rand_dt) & ~missing(out_os_epi_dt_start_1) & ~missing(out_os_epi_dt_stop_1)
replace os_dur_initial = hours(out_os_epi_dt_stop_1-scn_rand_dt)/24 if out_os_epi_dt_start_1<scn_rand_dt & ~missing(scn_rand_dt) & ~missing(out_os_epi_dt_start_1) & ~missing(out_os_epi_dt_stop_1)

* If initial organ support episode lasts longer than 28 days post-randomisation then set to 28 days
replace os_dur_initial = 28 if out_os_epi_dt_stop_1>post28dayrand_dt & ~missing(out_os_epi_dt_stop_1)

* Set organ support duration as the initial value
gen os_dur = os_dur_initial if ~missing(os_dur_initial)

* Add on each of the subsequent organ support episodes
foreach i in 2 3 4 {
	
	* Calculate difference between start and stop times of organ support episode
	gen os_dur`i' = hours(out_os_epi_dt_stop_`i'-out_os_epi_dt_start_`i')/24 if ~missing(out_os_epi_dt_stop_`i') & ~missing(out_os_epi_dt_start_`i')
	
	* Calculate the duration of organ support episode if less than 28 days post-randomisation and add to current total
	replace os_dur`i' = 0 if out_os_epi_dt_start_`i'>post28dayrand_dt & ~missing(out_os_epi_dt_start_`i') & ~missing(post28dayrand_dt)
	replace os_dur`i' = hours(post28dayrand_dt-out_os_epi_dt_start_`i')/24 if out_os_epi_dt_start_`i'<post28dayrand_dt & out_os_epi_dt_stop_`i'>=post28dayrand_dt & ~missing(post28dayrand_dt) & ~missing(out_os_epi_dt_stop_`i') & ~missing(			out_os_epi_dt_start_`i')
	replace os_dur = os_dur+os_dur`i' if ~missing(os_dur`i')
	
}

* If no organ support episodes post-randomisation then set the duration of organ support to maximum of 0
replace os_dur = 0 if out_vaso==0 & out_inv==0 & out_ecls==0 & out_rrt==0

* Translate to organ support free days
gen os_survival = 28-os_dur if ~missing(os_dur)
label variable os_survival "Organ support free survival"

* If the patient dies within the 28 days of randomisation set the organ support free days to 0
replace os_survival = 0 if death_28day==1

// Survival free of cardiovascular (CVS) support within 28 days post-randomisation
// Defined as free of inotropes/vasopressors and ECMO
// Patients dying within 28 days post-randomisation will be set to zero days
* Append all inotrope episode and ECMO episode files for CVS support episodes and create episodes for CVS support that combine overlapping episodes
preserve
clear
use "RESPOND_vaso_episodes.dta"
append using "RESPOND_ecmo_episodes.dta"
save "RESPOND_cvs_episodes.dta", replace
drop if out_epi_dt_start_==.
sort record_id out_epi_dt_start_ out_epi_dt_stop_

* If multiple procedures start on the same day, use the latest end date
bysort record_id out_epi_dt_start_ (out_epi_dt_stop_): gen double maxpend = out_epi_dt_stop_[_N]
format maxpend %tc

* Ensure max end date is non-decreasing over time
by record_id: replace maxpend = max(maxpend, maxpend[_n-1]) if _n > 1

* A non-overlapping interval starts after max end date of the previous observation
by record_id: gen a_gap = out_epi_dt_start_ > maxpend[_n-1]

* Group obs without a gap using a running sum
by record_id: gen group_id = sum(a_gap)

collapse (min) out_epi_dt_start_ (max) out_epi_dt_stop_, by(record_id group_id)
rename out_epi_dt_start_ out_cvs_epi_dt_start_
rename out_epi_dt_stop_ out_cvs_epi_dt_stop_
gen episode = group_id +1

* Tranform back into wide form to merge with primary dataset
drop group_id
reshape wide out_cvs_epi_dt_start_ out_cvs_epi_dt_stop_, i(record_id) j(episode)
save "RESPOND_cvs_episodes.dta", replace
restore

* Merge CVS episodes onto primary dataset
merge 1:1 record_id using "RESPOND_cvs_episodes.dta"
drop _merge

* Initial CVS episode duration - first start time to first stop time where start > randomisation; randomisation to first stop where start < randomisation
gen cvs_dur_initial = hours(out_cvs_epi_dt_stop_1-out_cvs_epi_dt_start_1)/24 if out_cvs_epi_dt_start_1>=scn_rand_dt & ~missing(scn_rand_dt) & ~missing(out_cvs_epi_dt_start_1) & ~missing(out_cvs_epi_dt_stop_1)
replace cvs_dur_initial = hours(out_cvs_epi_dt_stop_1-scn_rand_dt)/24 if out_cvs_epi_dt_start_1<scn_rand_dt & ~missing(scn_rand_dt) & ~missing(out_cvs_epi_dt_start_1) & ~missing(out_cvs_epi_dt_stop_1)

* If initial CVS episode lasts longer than 28 days post-randomisation then set to 28 days
replace cvs_dur_initial = 28 if out_cvs_epi_dt_stop_1>post28dayrand_dt & ~missing(out_cvs_epi_dt_stop_1)

* Set CVS duration as the initial value
gen cvs_dur = cvs_dur_initial if ~missing(cvs_dur_initial)

* Add on each of the subsequent CVS episodes
foreach i in 2 3 4 {
	
	* Calculate difference between start and stop times of CVS episode
	gen cvs_dur`i' = hours(out_cvs_epi_dt_stop_`i'-out_cvs_epi_dt_start_`i')/24 if ~missing(out_cvs_epi_dt_stop_`i') & ~missing(out_cvs_epi_dt_start_`i')
	
	* Calculate the duration of CVS episode if less than 28 days post-randomisation and add to current total
	replace cvs_dur`i' = 0 if out_cvs_epi_dt_start_`i'>post28dayrand_dt & ~missing(out_cvs_epi_dt_start_`i') & ~missing(post28dayrand_dt)
	replace cvs_dur`i' = hours(post28dayrand_dt-out_cvs_epi_dt_start_`i')/24 if out_cvs_epi_dt_start_`i'<post28dayrand_dt & out_cvs_epi_dt_stop_`i'>=post28dayrand_dt & ~missing(post28dayrand_dt) & ~missing(out_cvs_epi_dt_stop_`i') & ~missing(			out_cvs_epi_dt_start_`i')
	replace cvs_dur = cvs_dur+cvs_dur`i' if ~missing(cvs_dur`i')
	
}

* If no cvs episodes after randomisation then set the duration of CVS to maximum of 0
replace cvs_dur = 0 if out_vaso==0 & out_ecls==0

* Translate to CVS free days
gen cvs_survival = 28-cvs_dur if ~missing(cvs_dur)
label variable cvs_survival "CVS support free survival"

* If the patient dies within the 28 days of randomisation set the CVS free days to 0
replace cvs_survival = 0 if death_28day==1


// Survival free of ventilation within 28 days of randomisation
// Defined as free of invasive ventilation
// Patients dying within 28 days of randomisation will be censored as zero days  
* Initial ventilation episode duration - first start time to first stop time where start > randomisation; randomisation to first stop where start < randomisation
gen inv_dur_initial = hours(out_inv_dt_stop_01-out_inv_dt_start_01)/24 if out_inv==1 & out_inv_dt_start_01>=scn_rand_dt & ~missing(scn_rand_dt) & ~missing(out_inv_dt_start_01) & ~missing(out_inv_dt_stop_01)
replace inv_dur_initial = hours(out_inv_dt_stop_01-scn_rand_dt)/24 if out_inv==1 & out_inv_dt_start_01<scn_rand_dt & ~missing(scn_rand_dt) & ~missing(out_inv_dt_start_01) & ~missing(out_inv_dt_stop_01)

* If initial ventilation episode lasts longer than 28 days post-randomisation then set to 28 days
replace inv_dur_initial = 28 if out_inv_dt_stop_01>post28dayrand_dt & ~missing(out_inv_dt_stop_01)

* Set invasive ventilation duration as the initial value
gen inv_dur = inv_dur_initial if ~missing(inv_dur_initial)

* Add on each of the subsequent invasive ventilation episodes
foreach i in 02 03 04 05 {
	
	* Calculate difference between start and stop times of invasive ventilation episode
	gen inv_dur`i' = hours(out_inv_dt_stop_`i'-out_inv_dt_start_`i')/24 if ~missing(out_inv_dt_stop_`i') & ~missing(out_inv_dt_start_`i')
	
	* Calculate the duration of invasive ventilation episode if less than 28 days post-randomisation and add to current total
	replace inv_dur`i' = 0 if out_inv_dt_start_`i'>post28dayrand_dt & ~missing(out_inv_dt_start_`i') & ~missing(post28dayrand_dt)
	replace inv_dur`i' = hours(post28dayrand_dt-out_inv_dt_start_`i')/24 if out_inv_dt_start_`i'<post28dayrand_dt & out_inv_dt_stop_`i'>=post28dayrand_dt & ~missing(post28dayrand_dt) & ~missing(out_inv_dt_stop_`i') & ~missing(out_inv_dt_start_`i')
	replace inv_dur = inv_dur+inv_dur`i' if ~missing(inv_dur`i')
	
}

* If no invasive ventilation episodes after randomisation then set the duration of ventilation to maximum of 0
replace inv_dur = 0 if out_inv==0

* Translate to invasive ventilation free days
gen inv_survival = 28-inv_dur if ~missing(inv_dur)

* If the patient dies within the 28 days of randomisation set the ventilation free days to 0
replace inv_survival = 0 if death_28day==1
label variable inv_survival "Ventilation free survival"

// Length of stay in hospital, censored at 28 days post-randomisation
* Calculate hospital LOS - randomisation to hospital discharge
gen hosp_los = hours(out_hosp_dc_dt - scn_rand_dt)/24 if ~missing(scn_rand_dt) & ~missing(out_hosp_dc_dt) 

* If hospital LOS lasts longer than 28 days post-randomisation then set to 28 days
replace hosp_los = 28 if out_hosp_dc_dt>post28dayrand_dt & ~missing(out_hosp_dc_dt)
label variable hosp_los "Hospital LOS"

// Last PICU discharge date
egen out_picu_dc_dt_max = rowmax(out_picu_dc_dt out_28d_picu_dc_dt_01 out_28d_picu_dc_dt_02 out_28d_picu_dc_dt_03)
format out_picu_dc_dt_max %tc

** ADVERSE EVENTS

// Exclude those that have been deemed not AEs in main data file
gen ae_analysis_exc=1 if ae_yn1==1 & ae_analysis_exc1==1 & ae_yn2==. & ae_yn3==. & ae_yn4==.
replace ae_analysis_exc=1 if ae_yn1==1 & ae_analysis_exc1==1 & ae_analysis_exc2==1 & ae_yn3==. & ae_yn4==.
replace ae_analysis_exc=1 if ae_yn1==1 & ae_analysis_exc1==1 & ae_analysis_exc2==1 & ae_analysis_exc3==1 & ae_yn4==.
replace ae_analysis_exc=1 if ae_yn1==1 & ae_analysis_exc1==1 & ae_analysis_exc2==1 & ae_analysis_exc3==1 & ae_analysis_exc4==1
tab ae_analysis_exc

// AE yes/no: at least one AE recorded that is deemed AE
gen ae_yn=0
replace ae_yn=1 if (ae_yn1==1 & ae_analysis_exc1~=1) | (ae_yn2==1 & ae_analysis_exc2~=1) | (ae_yn3==1 & ae_analysis_exc3~=1) | (ae_yn4==1 & ae_analysis_exc4~=1)
label values ae_yn yn
label variable ae_yn "At least one AE"

// AE count per patient
gen ae_count = ///
    (ae_yn1==1 & ae_analysis_exc1~=1) + ///
    (ae_yn2==1 & ae_analysis_exc2~=1) + ///
    (ae_yn3==1 & ae_analysis_exc3~=1) + ///
    (ae_yn4==1 & ae_analysis_exc4~=1)

// Hyperglycaemia 
gen ae_hyperglycaemia = 0
replace ae_hyperglycaemia = 1 if (ae_type1==2 & ae_analysis_exc1~=1) | (ae_type2==2 & ae_analysis_exc2~=1) | (ae_type3==2 & ae_analysis_exc3~=1) | (ae_type4==2 & ae_analysis_exc4~=1)
label values ae_hyperglycaemia yn
label variable ae_hyperglycaemia "Hyperglycaemia"

// Hypoglycaemia 
gen ae_hypoglycaemia = 0
replace ae_hypoglycaemia = 1 if (ae_type1==3 & ae_analysis_exc1~=1) | (ae_type2==3 & ae_analysis_exc2~=1) | (ae_type3==3 & ae_analysis_exc3~=1) | (ae_type4==3 & ae_analysis_exc4~=1)
label values ae_hypoglycaemia yn
label variable ae_hypoglycaemia "Hypoglycaemia"

// Hypernatremia 
gen ae_hypernatremia = 0
replace ae_hypernatremia = 1 if (ae_type1==7 & ae_analysis_exc1~=1) | (ae_type2==7 & ae_analysis_exc2~=1) | (ae_type3==7 & ae_analysis_exc3~=1) | (ae_type4==7 & ae_analysis_exc4~=1)
label values ae_hypernatremia yn
label variable ae_hypernatremia "Hypernatremia"

// Hospital-acquired microbiologically confirmed infection 
gen ae_infection = 0
replace ae_infection = 1 if (ae_type1==5 & ae_analysis_exc1~=1) | (ae_type2==5 & ae_analysis_exc2~=1) | (ae_type3==5 & ae_analysis_exc3~=1) | (ae_type4==5 & ae_analysis_exc4~=1)
label values ae_infection yn
label variable ae_infection "Hospital-acquired infection"

// Oxalate nephropathy 
gen ae_oxalate = 0
replace ae_oxalate = 1 if (ae_type1==6 & ae_analysis_exc1~=1) | (ae_type2==6 & ae_analysis_exc2~=1) | (ae_type3==6 & ae_analysis_exc3~=1) | (ae_type4==6 & ae_analysis_exc4~=1)
label values ae_oxalate yn
label variable ae_oxalate "Oxalate nephropathy"

// Haemolysis
gen ae_haemolysis = 0
replace ae_haemolysis = 1 if (ae_type1==8 & ae_analysis_exc1~=1) | (ae_type2==8 & ae_analysis_exc2~=1) | (ae_type3==8 & ae_analysis_exc3~=1) | (ae_type4==8 & ae_analysis_exc4~=1)
label values ae_haemolysis yn
label variable ae_haemolysis "Haemolysis"

// Worsening of liver function within 7 days of randomisation
gen ae_liver = 0
replace ae_liver = 1 if (ae_type1==9 & ae_analysis_exc1~=1) | (ae_type2==9 & ae_analysis_exc2~=1) | (ae_type3==9 & ae_analysis_exc3~=1) | (ae_type4==9 & ae_analysis_exc4~=1)
label values ae_liver yn
label variable ae_liver "Wosening liver function"

** SUBGROUPS

// Organ dysfunction at randomisation: psofa at baseline <2, >=2 for OD
gen bl_od = 0
replace bl_od = 1 if bl_psofa>=2 
label values bl_od yn
label variable bl_od "OD at baseline"

// Patient age: <1, 1 - <5, >=5
gen age_grp = 1 if scn_rand_age_mths<12 & ~missing(scn_rand_age_mths)
replace age_grp = 2 if scn_rand_age_mths>=12 & scn_rand_age_mths<60  & ~missing(scn_rand_age_mths)
replace age_grp = 3 if scn_rand_age_mths>=60  & ~missing(scn_rand_age_mths)
label define age_grp 1 "<1 year" 2 "1 to <5 years" 3 ">=5 years"
label values age_grp age_grp
label variable age_grp "Age group"

// Previously healthy children versus children with comorbidities: y, n - relvant comordidities defined in SAP include haem/immuno (dem_cc_haem), malig/oncology (dem_cc_malig, dem_cc_onc)
gen cc_grp = 0 if dem_cc_malig==0 & dem_cc_haem==0 &  dem_cc_onc==0 
replace cc_grp = 1 if dem_cc_malig==1 | dem_cc_haem==1 | dem_cc_onc==1 
label values cc_grp yn
label variable cc_grp "Comorbidity subgroup"

// Vitamin C formulation: sodium ascorbate, ascorbic acid; ANZ & Brazil sites using sodium ascorbate, Indian sites using ascorbic acid
gen vitc_formulation = 1 if trt_vitc_yn_st==1
replace vitc_formulation = 2 if country == 3 & trt_vitc_yn_st==1
label define vitc_formulation 1 "Sodium ascorbate" 2 "Ascorbic acid" 
label values vitc_formulation vitc_formulation
label variable vitc_formulation "Vitamin C formulation"
tab vitc_formulation, m

** PER-PROTOCOL
// As per the SAP: For the per-protocol analysis population, where a study therapy (hydrocortisone and/or vitamin C) was commenced (regardless of whether it was the therapy that was randomised), the patient will be allocated to the treatment group aligned with the treatment actually received. If no study therapy (hydrocortisone and/or vitamin C) was received, an enrolled patient will be allocated to the standard care group.  
* Vitamin C and hydrocort must of been commenced within 72 hours of randomisation
* Standard care patients receiving hydrocort will go into hydrocort arm
gen per_protocol_alloc = 1 if trt_hydro_yn_st==0 & trt_vitc_yn_st==0 
replace per_protocol_alloc = 2 if trt_hydro_yn_st==1 & trt_vitc_yn_st==0 
replace per_protocol_alloc = 3 if (trt_hydro_yn_st==1 & trt_vitc_yn_st==1) | (trt_hydro_yn_st==0 & trt_vitc_yn_st==1)
label define per_protocol_alloc 1 "Standard Care" 2 "Hydrocortisone" 3 "Vitamin C & hydrocortisone"
label values per_protocol_alloc per_protocol_alloc

** PROTOCOL DEVIATIONS
// Exclude those that have been deemed not PD in primary dataset
gen pd_analysis_exc=1 if pd_yn1==1 & pd_analysis_exc1==1 & pd_yn2==. & pd_yn3==. & pd_yn4==.
replace pd_analysis_exc=1 if pd_yn1==1 & pd_analysis_exc1==1 & pd_analysis_exc2==1 & pd_yn3==. & pd_yn4==.
replace pd_analysis_exc=1 if pd_yn1==1 & pd_analysis_exc1==1 & pd_analysis_exc2==1 & pd_analysis_exc3==1 & pd_yn4==.
replace pd_analysis_exc=1 if pd_yn1==1 & pd_analysis_exc1==1 & pd_analysis_exc2==1 & pd_analysis_exc3==1 & pd_analysis_exc4==1

// PD yes/no: at least one PD that is deemed a PD
gen pd_yn=0
replace pd_yn=1 if (pd_yn1==1 & pd_analysis_exc1~=1) | (pd_yn2==1 & pd_analysis_exc2~=1) | (pd_yn3==1 & pd_analysis_exc3~=1) | (pd_yn4==1 & pd_analysis_exc4~=1)
label values pd_yn yn
label variable pd_yn "At least one PD"

// PD count per patient
gen pd_count = ///
    (pd_yn1==1 & pd_analysis_exc1~=1) + ///
    (pd_yn2==1 & pd_analysis_exc2~=1) + ///
    (pd_yn3==1 & pd_analysis_exc3~=1) + ///
    (pd_yn4==1 & pd_analysis_exc4~=1)

** SENSITIVITY ANALYSIS
// Meets criteria for Phoenix septic shock (>= 2 points overall and >=1 point on cardio scale)
gen phoenix4_ss = 0 if (phoenix4_bl<2 | (phoenix4_bl>=2 & cardio_ph_pts_bl==0 )) & phoenix4_bl~=. & cardio_ph_pts_bl~=.
replace phoenix4_ss = 1 if phoenix4_bl>=2 & cardio_ph_pts_bl>=1 & phoenix4_bl~=. & cardio_ph_pts_bl~=.
label values phoenix4_ss yn
label variable phoenix4_ss "Phoenix shock"

** ADDITIONAL ANALYSIS
// As per SAP: In addition to the primary comparisons (i.e., each intervention group versus standard care), three further exploratory analyses will be undertaken for the primary outcome measure:
// The two intervention groups combined (hydrocortisone and vitamin C, hydrocortisone alone) compared to standard care 
gen rand_grp2_3 = 1 if scn_rand_alloc_calc==1
replace rand_grp2_3 = 2 if scn_rand_alloc_calc==2 | scn_rand_alloc_calc==3
label define rand_grp2_3 1 "Standard care" 2 "Intervention groups combined"
label values rand_grp2_3 rand_grp2_3
label variable rand_grp2_3 "Intervention groups combined"
tab rand_grp2_3, m
tab rand_grp2_3 scn_rand_alloc_calc, m

// Hydrocortisone and vitamin C group compared to the hydrocortisone and standard care groups combined
gen rand_grp1_2 = 1 if scn_rand_alloc_calc==1 | scn_rand_alloc_calc==2
replace rand_grp1_2 = 2 if scn_rand_alloc_calc==3
label define rand_grp1_2 1 "Standard care & hydro alone" 2 "Hydro & vit c"
label values rand_grp1_2 rand_grp1_2
label variable rand_grp1_2 "Hydro & standard group combined"
tab rand_grp1_2, m
tab rand_grp1_2 scn_rand_alloc_calc, m

** FOLLOW-UP
// 6 months post randomisation
gen post_rand_month=datediff(dofc(scn_rand_dt), today(), "month")
gen post_rand_6m=1 if post_rand_month>=6 & ~missing(post_rand_month)
replace post_rand_6m=0 if post_rand_month<6 & ~missing(post_rand_month)
tab post_rand_6m, m

save "RESPOND.dta", replace