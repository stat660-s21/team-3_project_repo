/*
Adapted from STAT660-01_s21-team-3_data_analysis_by_SL.sas (stat660-s21/team-3_project_repo),
Research Question 1: "What are the top five counties where long-term care
facilities have the highest net profit margin?"

The original %includes the team's data-prep script, which pulls three CHHS
open datasets over the wire. That fetch is replaced here with a small mock
ltcf_analytic_file (same NET_INCOME / COUNTY_NAME columns the analysis reads)
so the PROC MEANS -> PROC SORT -> PROC PRINT -> PROC SGPLOT pipeline below
runs exactly as the team wrote it.
*/

data ltcf_analytic_file;
    infile datalines dsd dlm='|';
    length COUNTY_NAME $20;
    input COUNTY_NAME $ NET_INCOME;
    datalines;
Los Angeles|942568
Los Angeles|610450
Santa Clara|846000
Alameda|-49547
Alameda|297800
Orange|388200
San Diego|205600
San Francisco|-101500
;
run;

/* Calculate total net income by group */
ods exclude all;
proc means data=ltcf_analytic_file
        Sum
        STACKODSOUTPUT;
    var NET_INCOME;
    class COUNTY_NAME;
ods output Summary=SummedSummary;
run;
ods exclude none;

/* Sort counties by net income */
proc sort data=SummedSummary out=SummedSummarySort;
    by descending NET_INCOME_Sum;
run;


title1 justify=left
'Question 1 of 3: What are the top five counties where long-term care facilities
 have the highest net profit margin?'
;

title2 justify=left
'Rationale: This should help identify whether densely population locations in
 California may have more expensive long-term care facilities.'
;

/* Print formatted table */
proc print
        data=SummedSummarySort(obs=5)
        label
    ;
    id COUNTY_NAME;
    var NET_INCOME_Sum;
    label
        COUNTY_NAME="County"
        NET_INCOME_Sum="Net Income"
     ;
     format
         NET_INCOME_Sum dollar20.2
     ;
run;

title;
footnote;

title1 'Net Income by County';

/* Bar Chart */
proc sgplot data=SummedSummarySort(obs=5);
    vbar COUNTY_NAME / response=NET_INCOME_Sum;
    yaxis label="Net Income";
    xaxis label="County";
    format NET_INCOME_Sum dollar20.;
run;

title;
footnote;
