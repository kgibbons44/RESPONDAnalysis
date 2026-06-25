/**** RESPOND FINAL REPORT ****/
/**** Prepared by: Kristen Gibbons & Renate Le Marsney ****/
/**** Date initialised: 04/09/2025 ****/
/**** Purpose: Preparation of RESPOND Final report ****/

/** CONSORT Flow Chart **/

// Number assessed for eligibility
keep if inc_cri_met==1
count

tab inc_cri_met, m // did not meet inclusion criteria (=0)

// Number for each inclusion criteria
foreach v of varlist scn_inc_cri* {
	tab `v' 
}

tab exc_cri_not_met, m // met one of more exclusion criteria (=0)

// Number for each exclusion criteria
foreach v of varlist scn_exc_cri* {
	tab `v' 
}

// Number eligible for inclusion
tab scn_pt_eligibility_calc, m // (=1)

// Consent not attempted (=0)
tab scn_consent_type if scn_pt_eligibility_calc==1, m  
tab scn_consent_type if scn_pt_eligibility_calc==1 & missing(scn_rand_alloc_calc), m // consort no. not approached for consent (=0) pre-randomisation. 
tab scn_consent_type scn_rand_alloc_calc, m

// Non-consent reason where consent not attempted
preserve
keep if scn_pt_eligibility_calc==1 & scn_consent_type==0
foreach v of varlist scn_non_consent_reason* {
    tab `v', m
}

// Expanded non-consent reason where consent not attempted for readibility
* Reason unknown
tab scn_non_consent_reason___3, m
* Dies before written consent obtained
tab scn_non_consent_reason___4, m
* Oncology tam not happy for child to be enrolled
tab scn_non_consent_reason___5, m
* Issues with guardianship
tab scn_non_consent_reason___6, m
* Complex social issues
tab scn_non_consent_reason___7, m
* In care of department
tab scn_non_consent_reason___8, m
* Palliative care
tab scn_non_consent_reason___9, m
* Parents distressed
tab scn_non_consent_reason___10, m
* Parent indecision
tab scn_non_consent_reason___11, m
* Parents lack of understanding
tab scn_non_consent_reason___12, m
* Parents not wanting to participate in research
tab scn_non_consent_reason___13, m
* Involved in other studies
tab scn_non_consent_reason___14, m
* Cultural reasons
tab scn_non_consent_reason___15, m
* Parets not wanting sampling
tab scn_non_consent_reason___16, m
* Non-English speaking
tab scn_non_consent_reason___17, m
* Parents not available
tab scn_non_consent_reason___18, m
* Medical decision
tab scn_non_consent_reason___19, m
* Unexpected deteriortation
tab scn_non_consent_reason___20, m
* Condition improved
tab scn_non_consent_reason___21, m
* Investigator decision
tab scn_non_consent_reason___22, m
* Research staff not avaialble
tab scn_non_consent_reason___23, m
* Lack of staffing
tab scn_non_consent_reason___24, m
* Equipment not available
tab scn_non_consent_reason___25, m
* Confusion regarding protocol
tab scn_non_consent_reason___26, m
* Randomisation failed
tab scn_non_consent_reason___27, m
* Randomised but no intention to treat
tab scn_non_consent_reason___28, m
* Randomised but eligibility not met
tab scn_non_consent_reason___29, m
* Suspected COVID
tab scn_non_consent_reason___30, m
* Confirmed COVID
tab scn_non_consent_reason___31, m
* RC not available due to COVID
tab scn_non_consent_reason___32, m
* Sampling not performed
tab scn_non_consent_reason___33, m
* Unable to obtain sufficient sample
tab scn_non_consent_reason___34, m
* Study on pause
tab scn_non_consent_reason___35, m
* Other
tab scn_non_consent_reason___88, m

* Other reasons
list record_id scn_non_consent_other if scn_non_consent_reason___88==1 
restore

// Number of reasons for not approached
egen notapproach_num=rowtotal(scn_non_consent_reason___1-scn_non_consent_reason___0)

// Number where consent was attempted 
tab scn_consent_type if scn_consent_type==1 | scn_consent_type==2 | scn_consent_type==3, m 

// Number who declined prospective consent pre-randomisation
tab scn_declined_yn if scn_consent_type==1 

// Number where consent was not finalised
count if (scn_consent_type==1 | scn_consent_type==2 | scn_consent_type==3) & scn_declined_yn~=1 & scn_consent_yn~=1 // all consent types
count if scn_consent_type==1 & scn_declined_yn~=1 & scn_consent_yn~=1 // prospective consent. consort no. prospective consent not finalised

// Number randomised
count if ~missing(scn_rand_alloc_calc) 

// Number randomised by consent type attempted
tab scn_rand_alloc_calc scn_consent_type if ~missing(scn_rand_alloc_calc), m 

// Number consented
tab scn_consent_type scn_rand_alloc_calc if (scn_consent_type==1 | scn_consent_type==2 | scn_consent_type==3) & scn_consent_yn==1, m 

// Number declined consent-to-continue, or consent-to-continue not finalised, post-randomisation
tab scn_declined_yn scn_rand_alloc_calc if scn_consent_type==2 | scn_consent_type==3, m // declined consent to continue post randomisation (=1) or consent to continue not finalised (=0)
count if scn_consent_type==2 & scn_declined_yn~=1 & scn_consent_yn~=1 // CTC not finalised

// Number excluded post consent
count if scn_consent_exc==1 

// Number randomised and consented
count if ~missing(scn_rand_alloc_calc) & scn_consent_yn==1

// PDs are assessed within the screened cohort 
* Patients with at least one protocol deviation 
tab pd_yn scn_rand_alloc_calc, col m 

* Number of protocol deviations per patient
tab pd_count scn_rand_alloc_calc, col m 

// Number withdrawn and permission withdrawn for use of data
tab woc_yn scn_rand_alloc_calc if (woc_withdraw_data_use==0), m

// Number randomised, consented, and permission for data use not withdrawn and not excluded post-randomisation
count if ~missing(scn_rand_alloc_calc) & scn_consent_yn==1 & (woc_withdraw_data_use~=0) & scn_consent_exc==0
keep if ~missing(scn_rand_alloc_calc) & scn_consent_yn==1 & (woc_withdraw_data_use~=0) & scn_consent_exc==0
tab scn_rand_alloc_calc if ~missing(scn_rand_alloc_calc) & scn_consent_yn==1 & (woc_withdraw_data_use~=0) & scn_consent_exc==0, m 
count

sort scn_dt

// Recruitment rate over time
gen int week_num = floor(scn_dt-d(01dec2021))/7
gen week_date=d(01dec2021)
replace week_date=week_date+(7*week_num)
format week_date %tdd-m-y
preserve
gen count_month=1
collapse (count) count_month, by(week_date)
gen id=1
bysort id (week_date) : gen cum_date=sum(count_month)
graph set window fontface "Arial"
twoway (line cum_date week_date, sort scheme(s1mono) xtitle("Date of Randomisation", size(small)) ytitle("Number of Enrolled Patients", size(small)) ytick(0(50)400, grid labsize(vsmall)) ylabel(0(50)400, labsize(vsmall)) yscale(r(0 400)) xlabel(, labsize(small)) tlabel(01dec2021 01jun2022 01dec2022 01jun2023 01dec2023 01jun2024 01dec2024 01jun2025 01dec2025 01jun2026, labsize(vsmall)) ///
ttext(-2 08dec2021 "Site 1 & 2", place(e) size(vsmall)) ttext(9 08dec2021 ".", size(vlarge)) ///
ttext(2 05jan2022 "Site 3", place(e) size(vsmall)) ttext(11 05jan2022 ".", size(vlarge)) ///
ttext(12 09may2022 "Site 4", place(e) size(vsmall)) ttext(24 09may2022 ".", size(vlarge)) ///
ttext(21 18may2022 "Site 5", place(w) size(vsmall)) ttext(25 18may2022 ".", size(vlarge)) ///
ttext(27 19jun2022 "Site 6", place(w) size(vsmall)) ttext(31 19jun2022 ".", size(vlarge)) ///
ttext(36 17oct2022 "Site 7", place(w) size(vsmall)) ttext(40 17oct2022 ".", size(vlarge)) ///
ttext(82 11apr2023 "Site 8", place(w) size(vsmall)) ttext(86 11apr2023 ".", size(vlarge)) ///
ttext(94 24may2023 "Site 9", place(w) size(vsmall)) ttext(98 24may2023 ".", size(vlarge)) ///
ttext(237 15jan2025 "Site 10 & 11", place(w) size(vsmall)) ttext(242 15jan2025 ".", size(vlarge)) ///
ttext(280 01jun2025 "Site 12", place(w) size(vsmall)) ttext(288 01jun2025 ".", size(vlarge)) ///
ttext(360 01nov2025 "Site 13", place(w) size(vsmall)) ttext(365 01nov2025 ".", size(vlarge)) ///
ttext(375 17jan2026 "Site 14", place(w) size(vsmall)) ttext(381 17jan2026 ".", size(vlarge)) ///
ttext(380 13feb2026 "Site 15", place(w) size(vsmall)) ttext(386 13feb2026 ".", size(vlarge)))
restore

// Identify if any patients enrolled more than once 
tab scn_prev_enr_yn, m

/*** Table 1: Baseline characteristics ***/

// Age at randomisation
hist scn_rand_age_yrs
tabstat scn_rand_age_yrs, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// Weight
hist dem_weight
tabstat dem_weight, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// Sex
tab dem_sex scn_rand_alloc_calc, m col
tab dem_sex scn_rand_alloc_calc, col

// Ethnicity 
tab dem_ethnicity scn_rand_alloc_calc, m col
tab dem_ethnicity scn_rand_alloc_calc, col

// Primary reason for presentation to hopstial
foreach v of varlist dem_hosp_adm_reason___* {
	tab `v' scn_rand_alloc_calc, m col
}

// Comorbidites
local chronic "cc_any dem_cc_neuro dem_cc_resp dem_cc_gastro dem_cc_metabol dem_onc_malig dem_cc_techdep dem_cc_cardio dem_cc_renal dem_cc_haem dem_cc_congen dem_cc_prem dem_cc_transpl dem_cc_mentalh dem_cc_other"
foreach v of varlist `chronic' {
	tab `v' scn_rand_alloc_calc, m col
}

// ICU admission source
tab dem_picu_adm_source scn_rand_alloc_calc, m col
tab dem_picu_adm_source scn_rand_alloc_calc, col

// Baseline mPOPC
hist bl_fu_popc_score
tabstat bl_fu_popc_score, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// Baseline FSS
foreach i of numlist 1/6 {
	capture noisily tab bl_fu_fss_0`i', m
}
hist bl_fu_fss_score
tabstat bl_fu_fss_score, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// Baseline physiological observations
local icu_baseline_phys_cont "bl_hr bl_rr bl_sbp bl_mbp bl_dbp bl_temp bl_spo2 bl_fio2 bl_pao2_fio2"
foreach v of varlist `icu_baseline_phys_cont' {
	hist `v', saving(Figures\hist_`v', replace)
	tabstat `v', by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)
}

// CRT
tab bl_crt scn_rand_alloc_calc, m col
tab bl_crt scn_rand_alloc_calc, col

// GCS
hist bl_gcs, saving(Figures\hist_bl_gcs, replace)
tabstat bl_gcs, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// Pupils 
tab bl_pupils scn_rand_alloc_calc, m col
tab bl_pupils scn_rand_alloc_calc, col
tab bl_pupils scn_rand_alloc_calc if bl_pupils~=-1, col

// Laboratory parameters
local baseline_labs "bl_ph bl_base bl_pao2 bl_paco2 bl_lactate bl_glucose bl_na bl_cl bl_creatinine bl_bilirubin bl_alat bl_inr bl_platelets bl_wcc bl_neutrophil bl_hb bl_crp"
foreach v of varlist `baseline_labs' {
	hist `v', saving(Figures\hist_`v', replace)
	tabstat `v', by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)
}

// Baseline pSOFA
hist bl_psofa
tabstat bl_psofa, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// Baseline Phoenix 4
hist phoenix4_bl
tabstat phoenix4_bl, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// Steroids prior to randomisation
tab scn_rand_strata_01 scn_rand_alloc_calc, m col
tab scn_rand_strata_01 scn_rand_alloc_calc, col

// Vasoactive inotrope score
hist bl_vis_score
tabstat bl_vis_score, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// Baseline respiratory support
*None
tab bl_resp_sup___0 scn_rand_alloc_calc, m col
*Standard Oxygen Therapy
tab bl_resp_sup___4 scn_rand_alloc_calc, m col
*High Flow Oxygen Therapy
tab bl_resp_sup___3 scn_rand_alloc_calc, m col
*Non-Invasive Ventilation
tab bl_resp_sup___2 scn_rand_alloc_calc, m col
*Invasive Ventilation
tab bl_resp_sup___1 scn_rand_alloc_calc, m col

// ECMO
tab bl_ecls_grp scn_rand_alloc_calc, m col
tab bl_ecls_grp scn_rand_alloc_calc, col

// Renal replacement therapy
tab bl_rrt scn_rand_alloc_calc, m col
tab bl_rrt scn_rand_alloc_calc, col

// Total amount of fluid bolus received within the four hours pre-randomisation
hist bl_fb_total_kg
tabstat bl_fb_total_kg, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// 24-72 hour observations for psofa score
local icu_psofa_cont "t24_gcs t48_gcs t72_gcs t24_mbp t48_mbp t72_mbp t24_creatinine t48_creatinine t72_creatinine t24_pao2 t48_pao2 t72_pao2 t24_fio2 t24_bga_fio2 t48_fio2 t48_bga_fio2 t72_fio2 t72_bga_fio2 t24_spo2 t48_spo2 t72_spo2 t24_platelets t48_platelets t72_platelets t24_bilirubin t48_bilirubin t72_bilirubin"
foreach v of varlist `icu_psofa_cont' {
	hist `v', saving(Figures\hist_`v', replace)
}

// Summary table
preserve
table1_mc, by(scn_rand_alloc_calc) ///
		   vars(scn_rand_age_yrs conts %4.1f \ ///
			    dem_weight conts %4.1f \ ///
				dem_sex cat \ ///
				dem_ethnicity cat \ ///
				dem_hosp_adm_reason___1 bine \ ///
				dem_hosp_adm_reason___2 bine \ ///
				dem_hosp_adm_reason___3 bine \ ///
				dem_hosp_adm_reason___4 bine \ ///
				dem_hosp_adm_reason___5 bine \ ///
				dem_hosp_adm_reason___6 bine \ ///
				dem_hosp_adm_reason___7 bine \ ///
				dem_hosp_adm_reason___8 bine \ ///
				dem_hosp_adm_reason___9 bine \ ///
				dem_hosp_adm_reason___10 bine \ ///
				dem_hosp_adm_reason___11 bine \ ///
				dem_hosp_adm_reason___12 bine \ ///
				dem_hosp_adm_reason___13 bine \ ///
				dem_hosp_adm_reason___88 bine \ ///
				cc_any bine \ ///
				dem_cc_congen bine \ ///
				dem_cc_resp bine \ /// 
				dem_cc_neuro bine \ ///
				dem_cc_prem bine \ /// 
				dem_onc_malig bine \ /// 
				dem_cc_gastro bine \ /// 
				dem_cc_metabol bine \ /// 
				dem_cc_techdep bine \ /// 
				dem_cc_cardio bine \ ///
				dem_cc_renal bine \ ///
				dem_cc_haem bine \ ///
				dem_cc_mentalh bine \ ///
				dem_cc_other bine \ ///
				bl_fu_popc_score conts %4.1f \ ///
				bl_fu_fss_score conts %4.1f \ ///
				bl_hr conts %4.0f \ ///
				bl_rr conts %4.0f \ ///
				bl_sbp conts %4.0f \ ///
				bl_mbp conts %4.0f \ ///
				bl_dbp conts %4.0f \ ///
				bl_temp conts %4.1f \ ///
				bl_spo2 conts %4.0f \ ///
				bl_fio2 conts %4.2f \ ///
				bl_pao2_fio2 conts %4.0f \ ///
				bl_crt cat \ ///
				bl_gcs conts %4.1f \ ///
				bl_pupils cat \ ///
				bl_ph conts %4.2f \ ///
				bl_base conts %4.1f \ ///
				bl_pao2 conts %4.1f \ ///
				bl_paco2 conts %4.1f \ ///
				bl_lactate conts %4.1f \ ///
				bl_glucose conts %4.1f \ ///
				bl_na conts %4.0f \ ///
				bl_cl conts %4.0f \ ///
				bl_creatinine conts %4.0f \ ///
				bl_bilirubin conts %4.1f \ ///
				bl_alat conts %4.0f \ ///
				bl_inr conts %4.1f \ ///
				bl_platelets conts %4.0f \ ///
				bl_wcc conts %4.1f \ ///
				bl_neutrophil conts %4.1f \ ///
				bl_hb conts %4.0f \ ///
				bl_crp conts %4.0f \ ///
				bl_psofa conts %4.1f \ ///
				phoenix4_bl conts %4.1f \ ///
				scn_rand_strata_01 bine \ ///
				bl_vis_score conts %4.1f \ ///
				bl_resp_sup___0 bine  \ ///
				bl_resp_sup___4 bine  \ ///
				bl_resp_sup___3 bine  \ ///
				bl_resp_sup___2 bine  \ ///
				bl_resp_sup___1 bine  \ ///
				bl_ecls_grp bine  \ ///
				bl_rrt bine \ ///
				bl_fb_total_kg conts %4.1f ) ///
				saving("RESPOND Table 1.xlsx", replace) clear
restore

/*** Supplement Table 1: Intervention ***/

// Hydrocortisone post-randomisation
tab trt_hydro_yn_st scn_rand_alloc_calc, m col
tab trt_hydro_yn_st scn_rand_alloc_calc, col

// Time from randomisation to commencement of hydrocortisone
hist t_rand_trt_hydro_mins
tabstat t_rand_trt_hydro_mins, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// Cumulative hydrocortisone dose post-randomisation
hist trt_hydro_total_kg 
tabstat trt_hydro_total_kg, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// Duration of hydrocortisone post-randomisation
hist trt_hydro_dur_hr 
tabstat trt_hydro_dur_hr, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// Vitamin C post-randomisation
tab trt_vitc_yn_st scn_rand_alloc_calc, m col
tab trt_vitc_yn_st scn_rand_alloc_calc, col

// Time from randomisation to commencement of vitamin C
hist t_rand_trt_vitc_mins
tabstat t_rand_trt_vitc_mins, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// Cumulative vitamin C dose post-randomisation
hist trt_vitc_total_kg
tabstat trt_vitc_total_kg, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// Duration of vitamin C post-randomisation
hist trt_vitc_dur_hr 
tabstat trt_vitc_dur_hr, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)

// Summary table
preserve
table1_mc, by(scn_rand_alloc_calc) ///
		   vars(trt_hydro_yn bine \ ///
				t_rand_trt_hydro_mins conts %4.0f \ ///
				trt_hydro_total_kg conts %4.1f \ ///
				trt_hydro_dur_hr conts %4.1f \ ///
				trt_vitc_yn bine \ ///
				t_rand_trt_vitc_mins conts %4.0f \ /// 
				trt_vitc_total_kg conts %4.1f \ /// 
				trt_vitc_dur_hr conts %4.1f ) ///
			saving("RESPOND Table S1.xlsx", replace) clear
restore

/*** Table 2: Primary outcomes in the total trial cohort and subgroups as per intention-to-treat analysis ***/

// Time alive and free of vasopressors, censored at 7 days
hist vasopressor_survival
tabstat vasopressor_survival, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc
* Save estimates to export to R for finalisation of analysis
matrix b = e(b)
matrix V = e(V)
matrix list b
matrix list V
mat2txt, matrix(b) saving(beta_unadj_itt.csv) replace
mat2txt, matrix(V) saving(cov_unadj_itt.csv) replace
matrix drop _all
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp
matrix b = e(b)
matrix V = e(V)
matrix list b
matrix list V
mat2txt, matrix(b) saving(beta_adj_itt.csv) replace
mat2txt, matrix(V) saving(cov_adj_itt.csv) replace
matrix drop _all

* Assess model adequacy
predict xb, xb
predict resid, resid
histogram resid, percent
kdensity resid
scatter resid xb, yline(0) xtitle("Predicted median") ytitle("Residual")
gen record_num=_n
scatter resid record_num, yline(0) xtitle("Observation number") ytitle("Residual")
sort resid
list vasopressor_survival scn_rand_alloc_calc site_grp resid in -10/l
xi: sqreg vasopressor_survival b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp, nolog quantile(.25 .50 .75) reps(1000)
estimates store SQREG
test [q25]2.scn_rand_alloc_calc = [q75]2.scn_rand_alloc_calc // assess whether treatment effects differ across quantiles
test [q25]3.scn_rand_alloc_calc = [q75]3.scn_rand_alloc_calc

* Generate the graph - scaling etc to be updated once results known
gen days=vaso_dur
replace days=hours(out_death_dt-scn_rand_dt)/24 if ~missing(out_death_dt) & ~missing(scn_rand_dt) & out_death_dt<=post7dayrand_dt
gen outcome_cc=0 if vaso_dur==7 & death_7day==0 // vasopressors not ceased and didn't die
replace outcome_cc=1 if vaso_dur<7 & death_7day==0 // vasopressors ceased and didn't die
replace outcome_cc=2 if death_7day==1 // died within 7 days
stset days, failure(outcome_cc=1) exit(time 7)
xi: stcrreg b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp, compete(outcome_cc=2) level(95)
matrix coeff=e(b)
mata : st_matrix("coeff_shr", exp(st_matrix("coeff")))
stcurve, cif at1(scn_rand_alloc_calc=1) at2(scn_rand_alloc_calc=2) lcolor(maroon) at3(scn_rand_alloc_calc=3) title("") scheme(s1mono) ///
		 lcolor(blue red forest_green) ///
		 legend(label(1 "Standard Care") label(2 "Hydrocortisone") label(3 "Vitamin C and Hydrocortisone")) xtitle("Days since randomisation") ///
		 ytitle("Cumulative incidence of alive and free of vasopressors") xtick(0(1)7) xlabel(0(1)7) xscale(range (0 7)) ylabel(, grid format(%4.1f))
		 
// Subgroup analysis

* Organ dysfunction at randomisation 
tabstat vasopressor_survival if bl_od == 0, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr) 
tabstat vasopressor_survival if bl_od == 1, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr) 

preserve
keep if bl_od == 0
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc, nolog
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp
restore

preserve
keep if bl_od == 1
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc, nolog
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp
restore

* Organ dysfunction - interaction term
xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc##b(0).bl_od b(0).scn_rand_strata_01 b(1).site_grp

* Patient age: 1 = <1 year, 2 = 1 - <5 years, 3 = >=5 years
tabstat vasopressor_survival if age_grp == 1, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr) 
tabstat vasopressor_survival if age_grp == 2, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr) 
tabstat vasopressor_survival if age_grp == 3, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr) 

preserve
keep if age_grp == 1
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp
restore

preserve
keep if age_grp == 2
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp
restore

preserve
keep if age_grp == 3
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp
restore

* Age group - interaction term
xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc##b(2).age_grp b(0).scn_rand_strata_01 b(1).site_grp

* Comorbidity: Previously healthy children versus children with comorbidities
tabstat vasopressor_survival if cc_grp == 0, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr) 
tabstat vasopressor_survival if cc_grp == 1, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr) 

preserve
keep if cc_grp == 0
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc, nolog
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp
restore

preserve
keep if cc_grp == 1
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp
restore

* Comorbidity - interaction term
xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc##b(0).cc_grp b(0).scn_rand_strata_01 b(1).site_grp

* Origin of infection
tabstat vasopressor_survival if bl_inf_origin == 1, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr) 
tabstat vasopressor_survival if bl_inf_origin == 2, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr) 

preserve
keep if bl_inf_origin == 1
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc, nolog
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp
restore

preserve
keep if bl_inf_origin == 2
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp
restore

* Origin of infection - interaction term
xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc##b(0).bl_inf_origin b(0).scn_rand_strata_01 b(1).site_grp

// Generate forest plot - scaling etc to be updated once results known
preserve
use "RESPOND_Forest Plot Data", clear
metan es lci uci if outcome_type==1, nobox label(namevar=label) nooverall nosubgroup by(group) forestplot(xtitle("Coefficient", size(small)) xtick(-10(2)10) xlabel(-10(2)10) text(-2 -8 "Favors Intervention", size(vsmall)) text(-2 8 "Favors Standard Care", size(vsmall)))
restore


/*** Table 3: Secondary short-term outcomes in the intention-to-treat trial cohort ***/

//Alive and free of multi-organ dysfunction
//PICU-free survival 
//Survival free of organ support 
//Survival free of cardiovascular support 
//Survival free of ventilation 
//28-day mortality 
//Length of stay in PICU 
//Length of stay in hospital 
/*
//Adverse events
Hyperglycaemia 
Hypoglycaemia 
Hypernatremia 
Hospital-acquired microbiologically confirmed 	infection 
Oxalate nephropathy 
Haemolysis 
Worsening of liver function 
*/

// Analyse continuous outcomes
local outcomes_cont "picu_survival os_survival cvs_survival inv_survival"
foreach v of varlist `outcomes_cont' {

	* Descriptive statistics
	hist `v'
	tabstat `v', by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)
	
	* Primary analysis 
	capture noisily xi: qreg `v' b(1).scn_rand_alloc_calc
	capture noisily xi: qreg `v' b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp
		
}

// Analyse binary outcomes
local outcomes_binary "alive_nomod out_28d_status ae_hyperglycaemia ae_hypoglycaemia ae_hypernatremia ae_infection ae_oxalate ae_haemolysis ae_liver"
foreach v of varlist `outcomes_binary' {

	* Descriptive statistics
	tab `v' scn_rand_alloc_calc, m col
	tab `v' scn_rand_alloc_calc, col
	
	* Primary analysis 
	capture noisily xi: melogit `v' b(1).scn_rand_alloc_calc, or
	capture noisily xi: melogit `v' b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 || site_grp:, or
	
	* Test assumptions
	capture noisily linktest, nolog
	capture noisily estat icc
	capture noisily predict u_site_grp, reffects
	capture noisily histogram u_site_grp
	capture noisily drop u_site_grp

}

// Analyse survival outcomes
// PICU LOS
hist picu_los
tabstat picu_los, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)	
stset picu_los, failure(out_picu_dc_status==1) exit(time 28)
stcox b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01, shared(site_grp)
* Scaling etc to be updated once results known
sts graph, by(scn_rand_alloc_calc) xtick(0(1)28) xlabel(0(7)28) xscale(range (0 28)) ///
    xtitle("Days since randomisation") ///
    ytitle("Proportion of remaining in PICU") ///
    legend(order(1 "Standard Care" 2 "Hydrocortisone" 3 "Vitamin C and Hydrocortisone"))
* Test assumptions
estat phtest, detail
stphplot, by(scn_rand_alloc_calc)

// Hospital LOS
hist hosp_los
tabstat hosp_los, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)
stset hosp_los, failure(out_hosp_dc_status==1) exit(time 28)
stcox b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01, shared(site_grp)
* Scaling etc to be updated once results known
sts graph, by(scn_rand_alloc_calc) xtick(0(1)28) xlabel(0(7)28) xscale(range (0 28)) ///
    xtitle("Days since randomisation") ///
    ytitle("Probability of remaining in hospital") ///
    legend(order(1 "Standard Care" 2 "Hydrocortisone" 3 "Vitamin C and Hydrocortisone"))
* Test assumptions
estat phtest, detail
stphplot, by(scn_rand_alloc_calc)

// Summary table
preserve
table1_mc, by(scn_rand_alloc_calc) ///
		   vars(alive_nomod bine \ ///
				picu_survival conts %4.1f \ ///
				os_survival conts %4.1f \ ///
				cvs_survival conts %4.1f \ ///
				inv_survival conts %4.1f \ ///
				out_28d_status bine \ ///
				picu_los conts %4.1f \ ///
				hosp_los conts %4.0f \ /// 
				ae_hyperglycaemia bine \ /// 
				ae_hypoglycaemia bine \ /// 
				ae_hypernatremia bine \ /// 
				ae_infection bine \ /// 
				ae_oxalate bine \ /// 
				ae_haemolysis bine \ /// 
				ae_liver bine ) ///
			saving("RESPOND Table 3.xlsx", replace) clear
restore

* Vitamin C formulation - primary and secondary outcomes

preserve
keep if vitc_formulation==1 | vitc_formulation==2 // keep only those who received vitamin C

// Primary outcome: time alive and free of vasopressors, censored at 7 days
hist vasopressor_survival
tabstat vasopressor_survival, by(vitc_formulation) stats(n mean sd min max q iqr)
capture noisily xi: qreg vasopressor_survival b(1).vitc_formulation
capture noisily xi: qreg vasopressor_survival b(1).vitc_formulation b(0).scn_rand_strata_01

* Assess model adequacy
predict xb, xb
predict resid, resid
histogram resid, percent
kdensity resid
scatter resid xb, yline(0) xtitle("Predicted median") ytitle("Residual")
gen record_num=_n
scatter resid record_num, yline(0) xtitle("Observation number") ytitle("Residual")
sort resid
list vasopressor_survival vitc_formulation site_grp resid in -10/l
xi: sqreg vasopressor_survival b(1).vitc_formulation b(0).scn_rand_strata_01, nolog quantile(.25 .50 .75) reps(1000)
estimates store SQREG
test [q25]2.vitc_formulation = [q75]2.vitc_formulation // assess whether treatment effects differ across quantiles
test [q25]3.vitc_formulation = [q75]3.vitc_formulation

// Analyse continuous outcomes
local outcomes_cont "picu_survival os_survival cvs_survival inv_survival"
foreach v of varlist `outcomes_cont' {

	* Descriptive statistics
	hist `v'
	tabstat `v', by(vitc_formulation) stats(n mean sd min max q iqr)
	
	* Primary analysis and sensitivity analyses
	capture noisily xi: qreg `v' b(1).vitc_formulation
	capture noisily xi: qreg `v' b(1).vitc_formulation b(0).scn_rand_strata_01
		
}

// Analyse binary outcomes
local outcomes_binary "alive_nomod out_28d_status ae_hyperglycaemia ae_hypoglycaemia ae_hypernatremia ae_infection ae_oxalate ae_haemolysis ae_liver"
foreach v of varlist `outcomes_binary' {

	* Descriptive statistics
	tab `v' vitc_formulation, m col
	tab `v' vitc_formulation, col
	
	* Primary analysis and sensitivity analyses
	capture noisily xi: melogit `v' b(1).vitc_formulation, or
	capture noisily xi: melogit `v' b(1).vitc_formulation b(0).scn_rand_strata_01, or
	
	* Test assumptions
	capture noisily linktest, nolog
	capture noisily estat icc

}

// Analyse survival outcomes
// PICU LOS
hist picu_los
tabstat picu_los, by(vitc_formulation) stats(n mean sd min max q iqr)	
stset picu_los, failure(out_picu_dc_status==1) exit(time 28)
stcox b(1).vitc_formulation b(0).scn_rand_strata_01
* Scaling etc to be updated once results known
sts graph, by(vitc_formulation) xtick(0(1)28) xlabel(0(7)28) xscale(range (0 28)) ///
    xtitle("Days since randomisation") ///
    ytitle("Proportion of remaining in PICU") ///
    legend(order(1 "Sodium ascorbate" 2 "Ascorbic acid"))
* Test assumptions
estat phtest, detail
stphplot, by(vitc_formulation)

// Hospital LOS
hist hosp_los
tabstat hosp_los, by(vitc_formulation) stats(n mean sd min max q iqr)
stset hosp_los, failure(out_hosp_dc_status==1) exit(time 28)
stcox b(1).vitc_formulation b(0).scn_rand_strata_01
* Scaling etc to be updated once results known
sts graph, by(vitc_formulation) xtick(0(1)28) xlabel(0(7)28) xscale(range (0 28)) ///
    xtitle("Days since randomisation") ///
    ytitle("Probability of remaining in hospital") ///
    legend(order(1 "Sodium ascorbate" 2 "Ascorbic acid"))
* Test assumptions
estat phtest, detail
stphplot, by(vitc_formulation)

// Summary table
table1_mc, by(vitc_formulation) ///
		   vars(vasopressor_survival conts %4.1f \ ///
				alive_nomod bine \ ///
				picu_survival conts %4.1f \ ///
				os_survival conts %4.1f \ ///
				cvs_survival conts %4.1f \ ///
				inv_survival conts %4.1f \ ///
				out_28d_status bine \ ///
				picu_los conts %4.1f \ ///
				hosp_los conts %4.0f \ /// 
				ae_hyperglycaemia bine \ /// 
				ae_hypoglycaemia bine \ /// 
				ae_hypernatremia bine \ /// 
				ae_infection bine \ /// 
				ae_oxalate bine \ /// 
				ae_haemolysis bine \ /// 
				ae_liver bine ) ///
			saving("RESPOND Supp Table_Vitamin C Formulation.xlsx", replace) clear
restore

/*** Table 4: Protocol deviations and adverse events **/

// PDs 
preserve
use "OutputData\pd_long0.dta", clear
tab pd_yn scn_rand_alloc_calc, m col
tab pd_details scn_rand_alloc_calc, m col
tab pd_details scn_rand_alloc_calc, col
restore

// Adverse events
* Patients with at least one adverse event
tab ae_yn scn_rand_alloc_calc, col

* Number of adverse events per patient
tab ae_count scn_rand_alloc_calc, col
 
preserve
use "OutputData\ae_long0.dta", clear
tab ae_yn scn_rand_alloc_calc, m col
tab ae_type scn_rand_alloc_calc, m col
tab ae_type scn_rand_alloc_calc, col
tab ae_grade scn_rand_alloc_calc, m col
tab ae_grade scn_rand_alloc_calc, col
tab ae_relationship scn_rand_alloc_calc, m col
tab ae_relationship scn_rand_alloc_calc, col
tab ae_expectedness scn_rand_alloc_calc, m col
tab ae_expectedness scn_rand_alloc_calc, col
restore

/*** Per-protocol Analysis ***/

// Time alive and free of vasopressors, censored at 7 days
hist vasopressor_survival
tabstat vasopressor_survival, by(per_protocol_alloc) stats(n mean sd min max q iqr)
capture noisily xi: qreg vasopressor_survival b(1).per_protocol_alloc
* Save estimates to export to R for finalisation of analysis
matrix b = e(b)
matrix V = e(V)
matrix list b
matrix list V
mat2txt, matrix(b) saving(beta_unadj_pp.csv) replace
mat2txt, matrix(V) saving(cov_unadj_pp.csv) replace
matrix drop _all
capture noisily xi: qreg vasopressor_survival b(1).per_protocol_alloc b(0).scn_rand_strata_01 b(1).site_grp
matrix b = e(b)
matrix V = e(V)
matrix list b
matrix list V
mat2txt, matrix(b) saving(beta_adj_pp.csv) replace
mat2txt, matrix(V) saving(cov_adj_pp.csv) replace
matrix drop _all

* Assess model adequacy
predict xb, xb
predict resid, resid
histogram resid, percent
kdensity resid
scatter resid xb, yline(0) xtitle("Predicted median") ytitle("Residual")
gen record_num=_n
scatter resid record_num, yline(0) xtitle("Observation number") ytitle("Residual")
sort resid
list vasopressor_survival per_protocol_alloc site_grp resid in -10/l
xi: sqreg vasopressor_survival b(1).per_protocol_alloc b(0).scn_rand_strata_01 b(1).site_grp, nolog quantile(.25 .50 .75) reps(1000)
estimates store SQREG
test [q25]2.per_protocol_alloc = [q75]2.per_protocol_alloc // assess whether treatment effects differ across quantiles
test [q25]3.per_protocol_alloc = [q75]3.per_protocol_alloc

/*** Sensitivity Analysis: Children meeting Phoenix Sepsis Criteria for septic shock at enrolment ***/

preserve
keep if phoenix4_ss==1

// Time alive and free of vasopressors, censored at 7 days
hist vasopressor_survival
tabstat vasopressor_survival, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc
* Save estimates to export to R for finalisation of analysis
matrix b = e(b)
matrix V = e(V)
matrix list b
matrix list V
mat2txt, matrix(b) saving(beta_unadj_itt.csv) replace
mat2txt, matrix(V) saving(cov_unadj_itt.csv) replace
matrix drop _all
capture noisily xi: qreg vasopressor_survival b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp
matrix b = e(b)
matrix V = e(V)
matrix list b
matrix list V
mat2txt, matrix(b) saving(beta_adj_itt.csv) replace
mat2txt, matrix(V) saving(cov_adj_itt.csv) replace
matrix drop _all

* Assess model adequacy
predict xb, xb
predict resid, resid
histogram resid, percent
kdensity resid
scatter resid xb, yline(0) xtitle("Predicted median") ytitle("Residual")
gen record_num=_n
scatter resid record_num, yline(0) xtitle("Observation number") ytitle("Residual")
sort resid
list vasopressor_survival scn_rand_alloc_calc site_grp resid in -10/l
xi: sqreg vasopressor_survival b(1).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp, nolog quantile(.25 .50 .75) reps(1000)
estimates store SQREG
test [q25]2.scn_rand_alloc_calc = [q75]2.scn_rand_alloc_calc // assess whether treatment effects differ across quantiles
test [q25]3.scn_rand_alloc_calc = [q75]3.scn_rand_alloc_calc

restore

/*** Additional Analyses ***/
// 1: Two intervention groups combined (hydrocortisone and vitamin C, hydrocortisone alone) compared to standard care
// 2: Hydrocortisone and vitamin C group compared to the hydrocortisone and standard care groups combined
// 3: Hydrocortisone and vitamin C compared to hydrocortisone alone

// Analysis 1
// Time alive and free of vasopressors, censored at 7 days
hist vasopressor_survival
tabstat vasopressor_survival, by(rand_grp2_3) stats(n mean sd min max q iqr)
capture noisily xi: qreg vasopressor_survival b(1).rand_grp2_3
capture noisily xi: qreg vasopressor_survival b(1).rand_grp2_3 b(0).scn_rand_strata_01 b(1).site_grp

* Assess model adequacy
predict xb, xb
predict resid, resid
histogram resid, percent
kdensity resid
scatter resid xb, yline(0) xtitle("Predicted median") ytitle("Residual")
gen record_num=_n
scatter resid record_num, yline(0) xtitle("Observation number") ytitle("Residual")
sort resid
list vasopressor_survival rand_grp2_3 site_grp resid in -10/l
xi: sqreg vasopressor_survival b(1).rand_grp2_3 b(0).scn_rand_strata_01 b(1).site_grp, nolog quantile(.25 .50 .75) reps(1000)
estimates store SQREG
test [q25]2.rand_grp2_3 = [q75]2.rand_grp2_3 // assess whether treatment effects differ across quantiles

// Analysis 2
// Time alive and free of vasopressors, censored at 7 days
hist vasopressor_survival
tabstat vasopressor_survival, by(rand_grp1_2) stats(n mean sd min max q iqr)
capture noisily xi: qreg vasopressor_survival b(1).rand_grp1_2
capture noisily xi: qreg vasopressor_survival b(1).rand_grp1_2 b(0).scn_rand_strata_01 b(1).site_grp

* Assess model adequacy
predict xb, xb
predict resid, resid
histogram resid, percent
kdensity resid
scatter resid xb, yline(0) xtitle("Predicted median") ytitle("Residual")
gen record_num=_n
scatter resid record_num, yline(0) xtitle("Observation number") ytitle("Residual")
sort resid
list vasopressor_survival rand_grp1_2 site_grp resid in -10/l
xi: sqreg vasopressor_survival b(1).rand_grp1_2 b(0).scn_rand_strata_01 b(1).site_grp, nolog quantile(.25 .50 .75) reps(1000)
estimates store SQREG
test [q25]2.rand_grp1_2 = [q75]2.rand_grp1_2 // assess whether treatment effects differ across quantiles

// Analysis 3
preserve
keep if scn_rand_alloc_calc==2 | scn_rand_alloc_calc==3

// Time alive and free of vasopressors, censored at 7 days
hist vasopressor_survival
tabstat vasopressor_survival, by(scn_rand_alloc_calc) stats(n mean sd min max q iqr)
capture noisily xi: qreg vasopressor_survival b(2).scn_rand_alloc_calc
capture noisily xi: qreg vasopressor_survival b(2).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp

* Assess model adequacy
predict xb, xb
predict resid, resid
histogram resid, percent
kdensity resid
scatter resid xb, yline(0) xtitle("Predicted median") ytitle("Residual")
gen record_num=_n
scatter resid record_num, yline(0) xtitle("Observation number") ytitle("Residual")
sort resid
list vasopressor_survival scn_rand_alloc_calc site_grp resid in -10/l
xi: sqreg vasopressor_survival b(2).scn_rand_alloc_calc b(0).scn_rand_strata_01 b(1).site_grp, nolog quantile(.25 .50 .75) reps(1000)
estimates store SQREG
test [q25]2.scn_rand_alloc_calc = [q75]2.scn_rand_alloc_calc // assess whether treatment effects differ across quantiles

restore