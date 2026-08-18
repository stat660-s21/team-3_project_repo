/*
Adapted from STAT660-01_s21-team-3_data_analysis_by_CK.sas (stat660-s21/team-3_project_repo),
Research Question 1: "Do the Investor Owned long term care facilities on
average make more net income than the Not for Profit long term care
facilities?"

The original %includes the team's data-prep script, which pulls three CHHS
open datasets over the wire. That fetch is replaced here with a small mock
ltcf_analytic_file (same NET_INCOME / TYPE_CNTRL columns the analysis reads)
so the PROC MEANS -> PROC SORT -> PROC PRINT -> PROC SGPLOT pipeline below
runs exactly as the team wrote it.
*/

data ltcf_analytic_file;
    infile datalines dsd dlm='|';
    length TYPE_CNTRL $20;
    input TYPE_CNTRL $ NET_INCOME;
    datalines;
Investor Owned|942568
Investor Owned|846000
Non Profit|-49547
Non Profit|297800
County|-101500
County|-20000
District|55000
Kaiser Foundation|120000
;
run;

/* Calculate total net income by group */
ods exclude all;
proc means data=ltcf_analytic_file
        Sum
        STACKODSOUTPUT;
    var NET_INCOME;
    class TYPE_CNTRL;
ods output Summary=SummedSummary;
run;
ods exclude none;

/* Sort type of ownership control by net income */
proc sort data=SummedSummary out=SummedSummarySort;
    by descending NET_INCOME_Sum;
run;


title1 justify=left
"Question 1 of 3: Do the Investor Owned long term care facilities on average
 make more net income than the Not for Profit long term care facilities?"
;

title2 justify=left
"Rationale: This should help identify if the type of ownership control impacts
 how profitable the long term care facility will be."
;

/* Print formatted table */
proc print
        data=SummedSummarySort(obs=5)
        label
    ;
    id TYPE_CNTRL;
    var NET_INCOME_Sum;
    label
        TYPE_CNTRL="Type of Ownership Control"
        NET_INCOME_Sum="Net Income"
     ;
     format
         NET_INCOME_Sum dollar20.2
     ;
run;

/* clear titles/footnotes */
title;
footnote;

title1 "Net Income by Type of Ownership Control";

/* Bar Chart */
proc sgplot data=SummedSummarySort(obs=5);
    vbar TYPE_CNTRL / response=NET_INCOME_Sum;
    yaxis label="Net Income";
    xaxis label="Type of Ownership Control";
    format NET_INCOME_Sum dollar20.;
run;

title;
footnote;
