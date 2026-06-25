/**** RESPOND PSOFA Outcome & Phoenix at baseline ****/
/**** Prepared by: Kristen Gibbons ****/
/**** Date initialised: 04/09/2025 ****/
/**** Purpose: Generation of pSOFA Outcomes & Phoenix at baseline for RESPOND****/


/**** pSOFA Syntax ****/
 

/** PSOFA at baseline, 24 hours, 48 hours and 72 hours**/

* Assignment of points for each component of PSOFA for baseline , 24 hours, 48 hours, 72 hours*/
foreach i in bl t24 t48 t72 {

	// Generate points for glasgow coma scale - Assign a value of 0 where no value
	gen `i'_gcs_ps_pts=0
	replace `i'_gcs_ps_pts=1 if `i'_gcs>=13 & `i'_gcs<15 & `i'_gcs~=.
	replace `i'_gcs_ps_pts=2 if `i'_gcs>=10 & `i'_gcs<13 & `i'_gcs~=.
	replace `i'_gcs_ps_pts=3 if `i'_gcs>=6 & `i'_gcs<10 & `i'_gcs~=.
	replace `i'_gcs_ps_pts=4 if `i'_gcs<6 & `i'_gcs~=.

	// Generate points for mean arterial pressure - Assign a value of 0 where no value
	gen `i'_map_ps_pts=0
	replace `i'_map_ps_pts=1 if `i'_mbp<46 & `i'_mbp~=. & scn_rand_age_mths<1 & scn_rand_age_mths~=.
	replace `i'_map_ps_pts=1 if `i'_mbp<55 & `i'_mbp~=. & scn_rand_age_mths>=1 & scn_rand_age_mths<12 & scn_rand_age_mths~=.
	replace `i'_map_ps_pts=1 if `i'_mbp<60 & `i'_mbp~=. & scn_rand_age_mths>=12 & scn_rand_age_mths<24 & scn_rand_age_mths~=.
	replace `i'_map_ps_pts=1 if `i'_mbp<62 & `i'_mbp~=. & scn_rand_age_mths>=24 & scn_rand_age_mths<60 & scn_rand_age_mths~=.
	replace `i'_map_ps_pts=1 if `i'_mbp<65 & `i'_mbp~=. & scn_rand_age_mths>=60 & scn_rand_age_mths<144 & scn_rand_age_mths~=.
	replace `i'_map_ps_pts=1 if `i'_mbp<67 & `i'_mbp~=. & scn_rand_age_mths>=144 & scn_rand_age_mths<=216 & scn_rand_age_mths~=.
	replace `i'_map_ps_pts=1 if `i'_mbp<70 & `i'_mbp~=. & scn_rand_age_mths>216 & scn_rand_age_mths~=.

	replace `i'_map_ps_pts=2 if (`i'_dopa>0 & `i'_dopa<=5 & `i'_dopa~=.) | (`i'_dobu>0 & `i'_dobu~=.)
	replace `i'_map_ps_pts=3 if (`i'_dopa>5 & `i'_dopa~=.) | (`i'_adren>0 & `i'_adren<=0.1 & `i'_adren~=.) | (`i'_norad>0 & `i'_norad<=0.1 & `i'_norad~=.)
	replace `i'_map_ps_pts=4 if (`i'_dopa>15 & `i'_dopa~=.) | (`i'_adren>0.1 & `i'_adren~=.) | (`i'_norad>0.1 & `i'_norad~=.)

	// Generate points for creatinine - creatinine evaluated in mg/dL (divide by 88.4 to convert from micromol/L). Assign a value of 0 where no value. in 1-11 month age group assign value of 0 for creatinine recorded as '<30'
	gen `i'_creatinine_ps_pts=0
	replace `i'_creatinine_ps_pts=1 if (`i'_creatinine/88.4)>=0.8 & (`i'_creatinine/88.4)<1.0 & `i'_creatinine~=. & scn_rand_age_mths<1 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=1 if (`i'_creatinine/88.4)>=0.3 & (`i'_creatinine/88.4)<0.5 & `i'_creatinine~=. & scn_rand_age_mths>=1 & scn_rand_age_mths<12 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts =0 if (`i'_creatinine ==30 & `i'_creatinine_op ==-1) & `i'_creatinine ~=. & scn_rand_age_mths>=1 & scn_rand_age_mths<12 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=1 if (`i'_creatinine/88.4)>=0.4 & (`i'_creatinine/88.4)<0.6 & `i'_creatinine~=. & scn_rand_age_mths>=12 & scn_rand_age_mths<24 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=1 if (`i'_creatinine/88.4)>=0.6 & (`i'_creatinine/88.4)<0.9 & `i'_creatinine~=. & scn_rand_age_mths>=24 & scn_rand_age_mths<60 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=1 if (`i'_creatinine/88.4)>=0.7 & (`i'_creatinine/88.4)<1.1 & `i'_creatinine~=. & scn_rand_age_mths>=60 & scn_rand_age_mths<144 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=1 if (`i'_creatinine/88.4)>=1.0 & (`i'_creatinine/88.4)<1.7 & `i'_creatinine~=. & scn_rand_age_mths>=144 & scn_rand_age_mths<=216 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=1 if (`i'_creatinine/88.4)>=1.2 & (`i'_creatinine/88.4)<2.0 & `i'_creatinine~=. & scn_rand_age_mths>216 & scn_rand_age_mths~=.

	replace `i'_creatinine_ps_pts=2 if (`i'_creatinine/88.4)>=1.0 & (`i'_creatinine/88.4)<1.2 & `i'_creatinine~=. & scn_rand_age_mths<1 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=2 if (`i'_creatinine/88.4)>=0.5 & (`i'_creatinine/88.4)<0.8 & `i'_creatinine~=. & scn_rand_age_mths>=1 & scn_rand_age_mths<12 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=2 if (`i'_creatinine/88.4)>=0.6 & (`i'_creatinine/88.4)<1.1 & `i'_creatinine~=. & scn_rand_age_mths>=12 & scn_rand_age_mths<24 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=2 if (`i'_creatinine/88.4)>=0.9 & (`i'_creatinine/88.4)<1.6 & `i'_creatinine~=. & scn_rand_age_mths>=24 & scn_rand_age_mths<60 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=2 if (`i'_creatinine/88.4)>=1.1 & (`i'_creatinine/88.4)<1.8 & `i'_creatinine~=. & scn_rand_age_mths>=60 & scn_rand_age_mths<144 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=2 if (`i'_creatinine/88.4)>=1.7 & (`i'_creatinine/88.4)<2.9 & `i'_creatinine~=. & scn_rand_age_mths>=144 & scn_rand_age_mths<=216 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=2 if (`i'_creatinine/88.4)>=2.0 & (`i'_creatinine/88.4)<3.5 & `i'_creatinine~=. & scn_rand_age_mths>216 & scn_rand_age_mths~=.

	replace `i'_creatinine_ps_pts=3 if (`i'_creatinine/88.4)>=1.2 & (`i'_creatinine/88.4)<1.6 & `i'_creatinine~=. & scn_rand_age_mths<1 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=3 if (`i'_creatinine/88.4)>=0.8 & (`i'_creatinine/88.4)<1.2 & `i'_creatinine~=. & scn_rand_age_mths>=1 & scn_rand_age_mths<12 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=3 if (`i'_creatinine/88.4)>=1.1 & (`i'_creatinine/88.4)<1.5 & `i'_creatinine~=. & scn_rand_age_mths>=12 & scn_rand_age_mths<24 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=3 if (`i'_creatinine/88.4)>=1.6 & (`i'_creatinine/88.4)<2.3 & `i'_creatinine~=. & scn_rand_age_mths>=24 & scn_rand_age_mths<60 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=3 if (`i'_creatinine/88.4)>=1.8 & (`i'_creatinine/88.4)<2.6 & `i'_creatinine~=. & scn_rand_age_mths>=60 & scn_rand_age_mths<144 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=3 if (`i'_creatinine/88.4)>=2.9 & (`i'_creatinine/88.4)<4.2 & `i'_creatinine~=. & scn_rand_age_mths>=144 & scn_rand_age_mths<=216 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=3 if (`i'_creatinine/88.4)>=3.5 & (`i'_creatinine/88.4)<5 & `i'_creatinine~=. & scn_rand_age_mths>216 & scn_rand_age_mths~=.

	replace `i'_creatinine_ps_pts=4 if (`i'_creatinine/88.4)>=1.6 & `i'_creatinine~=. & scn_rand_age_mths<1 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=4 if (`i'_creatinine/88.4)>=1.2 & `i'_creatinine~=. & scn_rand_age_mths>=1 & scn_rand_age_mths<12 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=4 if (`i'_creatinine/88.4)>=1.5 & `i'_creatinine~=. & scn_rand_age_mths>=12 & scn_rand_age_mths<24 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=4 if (`i'_creatinine/88.4)>=2.3 & `i'_creatinine~=. & scn_rand_age_mths>=24 & scn_rand_age_mths<60 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=4 if (`i'_creatinine/88.4)>=2.6 & `i'_creatinine~=. & scn_rand_age_mths>=60 & scn_rand_age_mths<144 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=4 if (`i'_creatinine/88.4)>=4.2 & `i'_creatinine~=. & scn_rand_age_mths>=144 & scn_rand_age_mths<=216 & scn_rand_age_mths~=.
	replace `i'_creatinine_ps_pts=4 if (`i'_creatinine/88.4)>=5 & `i'_creatinine~=. & scn_rand_age_mths>216 & scn_rand_age_mths~=.

	// Generate points for pao2/fio2 ratio - Assign a value of 0 where no value. Conversion from kpa to mmhg for STAR has been commented out as have made this adjustment in transformation of all units 
	gen `i'_pao2_fio2_ps_pts=0
	replace `i'_pao2_fio2_ps_pts=1 if (`i'_pao2/`i'_bga_fio2)>=300  & (`i'_pao2/`i'_bga_fio2)<400 & `i'_pao2~=. & `i'_bga_fio2~=.
	replace `i'_pao2_fio2_ps_pts=2 if (`i'_pao2/`i'_bga_fio2)>=200  & (`i'_pao2/`i'_bga_fio2)<300 & `i'_pao2~=. & `i'_bga_fio2~=.
	replace `i'_pao2_fio2_ps_pts=3 if (`i'_pao2/`i'_bga_fio2)>=100  & (`i'_pao2/`i'_bga_fio2)<200 & `i'_pao2~=. & `i'_bga_fio2~=. & (`i'_resp_sup___1==1 | `i'_resp_sup___2==1) // do not include hfnc
	replace `i'_pao2_fio2_ps_pts=4 if (`i'_pao2/`i'_bga_fio2)<100  & `i'_pao2~=. & `i'_bga_fio2~=. & (`i'_resp_sup___1==1 | `i'_resp_sup___2==1)
	/*replace `i'_pao2_fio2_ps_pts=0 if site ==7
	replace `i'_pao2_fio2_ps_pts=1 if ((`i'_pao2*7.50062)/`i'_bga_fio2)>=300  & (`i'_pao2/`i'_bga_fio2)<400 & `i'_pao2~=. & `i'_bga_fio2~=. & site ==7
	replace `i'_pao2_fio2_ps_pts=2 if ((`i'_pao2*7.50062)/`i'_bga_fio2)>=200  & (`i'_pao2/`i'_bga_fio2)<300 & `i'_pao2~=. & `i'_bga_fio2~=. & site ==7
	replace `i'_pao2_fio2_ps_pts=3 if ((`i'_pao2*7.50062)/`i'_bga_fio2)>=100  & (`i'_pao2/`i'_bga_fio2)<200 & `i'_pao2~=. & `i'_bga_fio2~=. & (`i'_resp_sup___1==1 | `i'_resp_sup___2==1) & site ==7 // do not include hfnc
	replace `i'_pao2_fio2_ps_pts=4 if ((`i'_pao2*7.50062)/`i'_bga_fio2)<100  & `i'_pao2~=. & `i'_bga_fio2~=. & (`i'_resp_sup___1==1 | `i'_resp_sup___2==1) & site ==7 */

	// Generate points for spo2/fio2 ratio - Only values of 97% were used in the calculation. Assign a value of 0 where no value
	gen `i'_spo2_fio2_ps_pts=0
	replace `i'_spo2_fio2_ps_pts=1 if (`i'_spo2/`i'_fio2)>=265  & (`i'_spo2/`i'_fio2)<292 & `i'_spo2~=. & `i'_spo2<=97 & `i'_fio2~=. 
	replace `i'_spo2_fio2_ps_pts=2 if (`i'_spo2/`i'_fio2)>=221  & (`i'_spo2/`i'_fio2)<265 & `i'_spo2~=. & `i'_spo2<=97 & `i'_fio2~=. // appears to be a double up for the value of 264. score as 2 
	replace `i'_spo2_fio2_ps_pts=3 if (`i'_spo2/`i'_fio2)>=148  & (`i'_spo2/`i'_fio2)<221 & `i'_spo2~=. & `i'_spo2<=97 & `i'_fio2~=. & (`i'_resp_sup___1==1 | `i'_resp_sup___2==1) // do not include hfnc
	replace `i'_spo2_fio2_ps_pts=4 if (`i'_spo2/`i'_fio2)<148  & `i'_spo2~=. & `i'_spo2<=97 & `i'_fio2~=. & (`i'_resp_sup___1==1 | `i'_resp_sup___2==1) // do not include hfnc
	
	// Generate points for resp - use points from pao2/fio2 ratio where available, other from spo2/fio2 ratio
	gen `i'_resp_ps_pts=`i'_pao2_fio2_ps_pts if `i'_pao2~=. & `i'_bga_fio2~=.
	replace `i'_resp_ps_pts=`i'_spo2_fio2_ps_pts if `i'_pao2==. | `i'_bga_fio2==.

	// Generate points for platelets - Assign a value of 0 where no value
	gen `i'_plat_ps_pts=0
	replace `i'_plat_ps_pts=1 if `i'_platelets>=100 & `i'_platelets<150 & `i'_platelets~=.
	replace `i'_plat_ps_pts=2 if `i'_platelets>=50 & `i'_platelets<100 & `i'_platelets~=.
	replace `i'_plat_ps_pts=3 if `i'_platelets>=20 & `i'_platelets<50 & `i'_platelets~=.
	replace `i'_plat_ps_pts=4 if `i'_platelets<20 & `i'_platelets~=.

	// Generate points for bilirubin - Bilirubin evaluated in mg/dL (divide by 17.104 to convert from micromol/L). Assign a value of 0 where no value
	gen `i'_bili_ps_pts=0
	replace `i'_bili_ps_pts=1 if (`i'_bilirubin/17.104)>=1.2 & (`i'_bilirubin/17.104)<2.0 & `i'_bilirubin~=.
	replace `i'_bili_ps_pts=2 if (`i'_bilirubin/17.104)>=2.0 & (`i'_bilirubin/17.104)<6.0 & `i'_bilirubin~=.
	replace `i'_bili_ps_pts=3 if (`i'_bilirubin/17.104)>=6.0 & (`i'_bilirubin/17.104)<12.0 & `i'_bilirubin~=.
	replace `i'_bili_ps_pts=4 if (`i'_bilirubin/17.104)>=12.0 & (`i'_bilirubin/17.104)~=. // appears to be no score for bilirubin of 12. score as 4 

	/* Generate by summing points for all components */
	egen `i'_psofa= rowtotal(`i'_gcs_ps_pts `i'_map_ps_pts `i'_creatinine_ps_pts `i'_resp_ps_pts `i'_plat_ps_pts `i'_bili_ps_pts) 


}


/**** Baseline Phoenix Syntax ****/

// Phoenix score-4 and 8
// Not collected for Respond - D-Dimer, fibrinogen, lymphocyte

* Assignment of points for each component of Phoenix-4 at baseline */
foreach i in bl  {
	
	* Generate points for resp ratio - Assign a value of 0 where no value. only include spo2 values that are <=97 as per reference paper
	gen  resp_ph_pts_`i' =0
	replace  resp_ph_pts_`i' =1 if (((`i'_spo2/ `i'_fio2)<292 & `i'_spo2 ~=. & `i'_spo2 <=97 & `i'_fio2 ~=. ) | ((`i'_pao2/ `i'_bga_fio2)<400 & `i'_pao2 ~=. & `i'_bga_fio2 ~=. )) & (`i'_resp_sup___2==1 |  `i'_resp_sup___3==1 | `i'_resp_sup___1==1)
	replace  resp_ph_pts_`i' =2 if (((`i'_spo2/ `i'_fio2)>=148 & (`i'_spo2/ `i'_fio2)<=220 & `i'_spo2 ~=. & `i'_spo2 <=97 & `i'_fio2 ~=. ) | ((`i'_pao2/ `i'_bga_fio2)>=100 & (`i'_pao2/ `i'_bga_fio2)<=200 & `i'_pao2 ~=. & `i'_bga_fio2 ~=. )) & `i'_resp_sup___1==1
	replace  resp_ph_pts_`i' =3 if (((`i'_spo2/ `i'_fio2)<148 & `i'_spo2 ~=. & `i'_spo2 <=97 & `i'_fio2 ~=. ) | ((`i'_pao2/ `i'_bga_fio2)<100 & `i'_pao2 ~=. & `i'_bga_fio2 ~=. )) &  `i'_resp_sup___1==1


	*Generate point for vasoactive drugs - points are assigned based on number of vasoactive drugs. Assign a value of 0 where no value
	gen vaso_num_`i' = 0
	quietly foreach v in `i'_dopa `i'_dobu `i'_adren `i'_norad `i'_milri `i'_vasopr {
		  replace vaso_num_`i' = vaso_num_`i' + 1 if `v' > 0  & `v' ~= .
	}

	gen  vaso_ph_pts_`i' =0
	replace vaso_ph_pts_`i' =1 if vaso_num_`i'==1
	replace vaso_ph_pts_`i' =2 if vaso_num_`i'>=2 & vaso_num_`i'~=.

	* Generate points for lactate - Assign a value of 0 where no value
	gen  lactate_ph_pts_`i' =0
	replace  lactate_ph_pts_`i' =1 if  `i'_lactate >=5 & `i'_lactate <11 & `i'_lactate ~=.
	replace  lactate_ph_pts_`i' =2 if  `i'_lactate >=11 & `i'_lactate ~=.

	* Generate points for mean arterial pressure - Assign a value of 0 where no value
	gen  map_ph_pts_`i' =0
	replace  map_ph_pts_`i' =1 if  `i'_mbp >=17 & `i'_mbp <=30 & `i'_mbp ~=. & scn_rand_age_mths<1 & scn_rand_age_mths ~=.
	replace  map_ph_pts_`i' =1 if  `i'_mbp >=25 & `i'_mbp <=38 & `i'_mbp ~=. & scn_rand_age_mths>=1 & scn_rand_age_mths/12<1 & scn_rand_age_mths ~=.
	replace  map_ph_pts_`i' =1 if  `i'_mbp >=31 & `i'_mbp <=43 & `i'_mbp ~=. & scn_rand_age_mths/12>=1 & scn_rand_age_mths/12<2 & scn_rand_age_mths ~=.
	replace  map_ph_pts_`i' =1 if  `i'_mbp >=32 & `i'_mbp <=44 & `i'_mbp ~=. & scn_rand_age_mths/12>=2 & scn_rand_age_mths/12<5 & scn_rand_age_mths ~=.
	replace  map_ph_pts_`i' =1 if  `i'_mbp >=36 & `i'_mbp <=48 & `i'_mbp ~=. & scn_rand_age_mths/12>=5 & scn_rand_age_mths/12<12 & scn_rand_age_mths ~=.
	replace  map_ph_pts_`i' =1 if  `i'_mbp >=38 & `i'_mbp <=51 & `i'_mbp ~=. & scn_rand_age_mths/12>=12 & scn_rand_age_mths/12<18 & scn_rand_age_mths ~=.

	replace  map_ph_pts_`i' =2 if  `i'_mbp <17 & `i'_mbp ~=. & scn_rand_age_mths/(365.25/12)<1 & scn_rand_age_mths ~=.
	replace  map_ph_pts_`i' =2 if  `i'_mbp <25 & `i'_mbp ~=. & scn_rand_age_mths/(365.25/12)>=1 & scn_rand_age_mths/12<1 & scn_rand_age_mths ~=.
	replace  map_ph_pts_`i' =2 if  `i'_mbp <31 & `i'_mbp ~=. & scn_rand_age_mths/12>=1 & scn_rand_age_mths/12<2 & scn_rand_age_mths ~=.
	replace  map_ph_pts_`i' =2 if  `i'_mbp <32 & `i'_mbp ~=. & scn_rand_age_mths/12>=2 & scn_rand_age_mths/12<5 & scn_rand_age_mths ~=.
	replace  map_ph_pts_`i' =2 if  `i'_mbp <36 & `i'_mbp ~=. & scn_rand_age_mths/12>=5 & scn_rand_age_mths/12<12 & scn_rand_age_mths ~=.
	replace  map_ph_pts_`i' =2 if  `i'_mbp <38 & `i'_mbp ~=. & scn_rand_age_mths/12>=12 & scn_rand_age_mths/12<18 & scn_rand_age_mths ~=.

	* Generate points for cadriovascular - addition of vaso, lactate, map points. 
	egen cardio_ph_pts_`i' = rowtotal(vaso_ph_pts_`i' lactate_ph_pts_`i' map_ph_pts_`i' )

	* Generate points for platelets - Assign a value of 0 where no value
	gen  plat_ph_pts_`i' =0
	replace  plat_ph_pts_`i' =1 if  `i'_platelets <100 & `i'_platelets ~=.

	* Generate points for inr - Assign a value of 0 where no value
	gen  inr_ph_pts_`i' =0
	replace  inr_ph_pts_`i' =1 if  `i'_inr >1.3 & `i'_inr ~=.

	* Generate points for fibrinogen - *100 to convert to mg/DL Assign a value of 0 where no value // not collected for respond full
	gen  fib_ph_pts_`i' =0

	* Generate Coagulation points - 1 point each plat, inr, fib (max. 2 pts)
	egen coag_ph_pts_`i' = rowtotal(plat_ph_pts_`i' inr_ph_pts_`i' fib_ph_pts_`i' )
	replace coag_ph_pts_`i'=2 if coag_ph_pts_`i'>=2 & coag_ph_pts_`i'~=.

	* Generate points for glasgow coma scale - Assign a value of 0 where no value
	gen neuro_ph_pts_`i'=0
	replace neuro_ph_pts_`i'=1 if `i'_gcs<=10 & `i'_gcs~=.
	replace neuro_ph_pts_`i'=2 if `i'_pupils ==1

	* Generate points for Endrocrine - Assign a value of 0 where no value. *18 to convert mmol to mg/dL
	gen endo_ph_pts_`i'=0
	replace endo_ph_pts_`i'=1 if (`i'_glucose*18<50 | `i'_glucose*18>150) & `i'_glucose~=.

	* Generate points for Immunology - Assign a value of 0 where no value. ALC & ANC *1000 to convert 10^9/L to cells/mm3. LS confirmed that <= should be used // lymphocyte not collected
	gen immuno_ph_pts_`i'=0
	replace immuno_ph_pts_`i'=1  if (`i'_neutrophil*1000<=500 & `i'_neutrophil~=.)

	* Generate points for creatinine - creatinine evaluated in mg/dL (divide by 88.4 to convert from micromol/L). Assign a value of 0 where no value. in 1-11 month age group assign value of 0 for creatinine recorded as '<30'
	gen  renal_ph_pts_`i' =0
	replace  renal_ph_pts_`i' =1 if (`i'_creatinine/88.4)>=0.8  & `i'_creatinine ~=. & scn_rand_age_mths<1 & scn_rand_age_mths ~=.
	replace  renal_ph_pts_`i' =1 if (`i'_creatinine/88.4)>=0.3  & `i'_creatinine ~=. & scn_rand_age_mths>=1 & scn_rand_age_mths/12<1 & scn_rand_age_mths ~=.
	replace  renal_ph_pts_`i' =0 if (`i'_creatinine ==30 & `i'_creatinine_op ==-1) & `i'_creatinine ~=. & scn_rand_age_mths>=1 & scn_rand_age_mths/12<1 & scn_rand_age_mths ~=.
	replace  renal_ph_pts_`i' =1 if (`i'_creatinine/88.4)>=0.4  & `i'_creatinine ~=. & scn_rand_age_mths/12>=1 & scn_rand_age_mths/12<2 & scn_rand_age_mths ~=.
	replace  renal_ph_pts_`i' =1 if (`i'_creatinine/88.4)>=0.6  & `i'_creatinine ~=. & scn_rand_age_mths/12>=2 & scn_rand_age_mths/12<5 & scn_rand_age_mths ~=.
	replace  renal_ph_pts_`i' =1 if (`i'_creatinine/88.4)>=0.7  & `i'_creatinine ~=. & scn_rand_age_mths/12>=5 & scn_rand_age_mths/12<12 & scn_rand_age_mths ~=.
	replace  renal_ph_pts_`i' =1 if (`i'_creatinine/88.4)>=1.0  & `i'_creatinine ~=. & scn_rand_age_mths/12>=12 & scn_rand_age_mths/12<18 & scn_rand_age_mths ~=.

	* Generate points for bilirubin - Bilirubin evaluated in mg/dL (divide by 17.104 to convert from micromol/L). Assign a value of 0 where no value
	gen  hepa_ph_pts_`i' =0
	replace  hepa_ph_pts_`i' =1 if ((`i'_bilirubin/17.104)>=4 &  `i'_bilirubin ~=.) | (`i'_alat>102 &  `i'_alat ~=.)

	* Generate the Pheonix 4 score by summing points for resp, cardio, coag and neuro */
	egen  phoenix4_`i' = rowtotal(resp_ph_pts_`i'   cardio_ph_pts_`i'   coag_ph_pts_`i'   neuro_ph_pts_`i')

	* Generate the Pheonix 4 score by summing points for resp, cardio, coag and neuro */
	egen  phoenix8_`i' = rowtotal(resp_ph_pts_`i'   cardio_ph_pts_`i'   coag_ph_pts_`i'   neuro_ph_pts_`i' endo_ph_pts_`i' immuno_ph_pts_`i' renal_ph_pts_`i' hepa_ph_pts_`i')


	}


