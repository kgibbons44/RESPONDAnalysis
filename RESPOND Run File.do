/**** RESPOND RUN FILE ****/
/**** Prepared by: Kristen Gibbons & Renate Le Marsney ****/
/**** Date initialised: 04/09/2025 ****/
/**** Purpose: Run File for RESPOND Analysis****/

log using "xxxxxx_RESPOND Analysis.txt", text replace

/* Run the do file from REDCap */
do "RESPONDFullTrial_STATA_xxx"

/* Run the data transformation file */
do "RESPOND Data Transformation.do"

/* Run the data outcomes file */
do "RESPOND Outcomes.do"

/* Run the analysis file */
do "RESPOND Analysis.do"

log close


