The RESPOND clinical trial dataset contains records on all screened patients (data fields include date of screening, inclusion criteria, exclusion criteria, eligibility status, informed consent process, withdrawal of consent), and all consented patients (randomisation details, demographics, clinical history, baseline assessment, treatments and management, outcomes, biobanking, 6-month follow up, adverse events and protocol deviations). The database also contains additional forms to undertake and record details of data monitoring processes.

The RESPOND dataset will be exported from REDCap using the in-built functionality into Stata format; a Stata compatible dataset in comma-separated value (CSV) format (.csv) and Stata do-file (.do) is generated. The do-file is used to undertake preliminary data transformations; this file imports the data from the CSV file, labels the variables and assigns value labels to categorical variables. This do-file is not provided in this repository as it was not constructed by the authors.

The study dataset contains one row per screened patient per repeating event. This is not the optimal format for analysis, and as such, significant data transformation occurs prior to analysis to result in a dataset that contains one row per patient.

The code is broken into the three sections:
Part A: Transformation of primary study dataset (“RESPOND Data Transformation.do”)
Part B: Calculation of variables required for analysis and outcomes ("RESPOND Data Transformation.do"), which includes a call to "RESPOND pSOFA & Phoenix.do" for additional calculations relating to the pSOFA and Phoenix Sepsis Scores
Part C: Analysis according to the statistical analysis plan ("RESPOND nalysis.do")

The do files should be executed in the order contained in "RESPOND Run File.do".
