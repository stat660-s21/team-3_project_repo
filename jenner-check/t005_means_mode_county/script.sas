/*
Adapted from STAT660-01_s21-team-3_data_analysis_by_SL.sas (stat660-s21/team-3_project_repo),
Research Question 3: "What is the most common length of stay before discharge
in each county?"

The original %includes the team's data-prep script, which pulls three CHHS
open datasets over the wire. That fetch is replaced here with a small mock
ltcf_analytic_file (same DIS_LTC_PATIENT_HOSP / COUNTY_NAME columns the
analysis reads) so the PROC MEANS(mode) -> PROC SORT -> PROC PRINT pipeline
below runs exactly as the team wrote it.
*/

data ltcf_analytic_file;
    infile datalines dsd dlm='|';
    length COUNTY_NAME $20;
    input COUNTY_NAME $ DIS_LTC_PATIENT_HOSP;
    datalines;
Orange|211
Orange|211
Orange|180
Los Angeles|150
Los Angeles|150
Los Angeles|95
San Diego|130
San Diego|130
San Diego|140
Alameda|75
Alameda|60
;
run;

/* Sort counties by common length of stay before discharge. */
ods exclude all;
proc means data=ltcf_analytic_file
        mode
        STACKODSOUTPUT;
    var DIS_LTC_PATIENT_HOSP;
    class COUNTY_NAME;
ods output Summary=SummedSummary3;
run;
ods exclude none;


/* Sort counties by length of stay. */
proc sort data=SummedSummary3 out=SummedSummarySort3;
    by descending DIS_LTC_PATIENT_HOSP_Mode;
run;


title1 justify=left
'Question 3 of 3: What is the most common length of stay before discharge in
 each county?'
;

title2 justify=left
'Rationale: This would help identify whether long stays could be attributed to
 more profitable facilities.'
;

/* Print formatted table */
proc print
        data=SummedSummarySort3
        label
    ;
    id COUNTY_NAME;
    var DIS_LTC_PATIENT_HOSP_Mode;
    label
        COUNTY_NAME="County"
        DIS_LTC_PATIENT_HOSP_Mode="Most Common Length of Stay"
     ;
     format
        DIS_LTC_PATIENT_HOSP_Mode best12.;
run;

title;
footnote;
