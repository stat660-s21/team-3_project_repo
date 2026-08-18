/*
Adapted from STAT660-01_s21-team-3_data_analysis_by_CK.sas (stat660-s21/team-3_project_repo),
Research Question 2: "Are the total hours worked by registered nurses
dependent on the total patient census days?"

The original %includes the team's data-prep script, which pulls three CHHS
open datasets over the wire. That fetch is replaced here with a small mock
ltcf_analytic_file (same PRDHR_RN / PATIENT_DAYS columns the analysis reads)
so the PROC CORR / PROC GPLOT pair below runs exactly as the team wrote it.
*/

data ltcf_analytic_file;
    input FAC_NO PRDHR_RN PATIENT_DAYS;
    datalines;
100001 22807 44998
100002 3782 10922
100003 15200 30500
100004 8000 18000
100005 11000 25000
100006 9600 21000
100007 4200 9800
100008 17600 39000
;
run;

title1 justify=left
"Question 2 of 3: Are the total hours worked by registered nurses dependent
 on the total patient census days? Does more patient days mean more hours have
 to be worked by the registered nurses?"
;

title2 justify=left
"Rationale: This should help identify if the total patient census days are a
 significant factor in how many hours are worked by the registered nurses."
;

proc corr data=ltcf_analytic_file;
    var PRDHR_RN;
    with PATIENT_DAYS;
run;

title;
footnote;

title1 justify=left
"Scatterplot of Hours worked by RN vs Total Patient Days"
;

proc gplot data=ltcf_analytic_file;
    plot PRDHR_RN*PATIENT_DAYS;
run;

title;
footnote;
