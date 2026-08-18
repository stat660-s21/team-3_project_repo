/*
Adapted from STAT660-01_s21-team-3_data_preparation.sas (stat660-s21/team-3_project_repo).

The original script pulls three California Long Term Care Facility datasets
(staffing, profitability, utilization) over the wire with PROC HTTP + PROC
IMPORT from https://data.chhs.ca.gov (public, facility-level, aggregate open
data -- no patient-level records). That network fetch is replaced here with
small inline DATALINES matching the real column layout, so the exact
dedup + match-merge logic below -- unmodified from the source file -- can be
exercised standalone.
*/

/* Mock stand-in for ltcfstaffing15 (FAC_NO is the primary key) */
data ltcfstaffing15;
    infile datalines dsd dlm='|';
    length FAC_NAME $40 COUNTY_NAME $20 TYPE_CNTRL $20;
    input YEAR FAC_NO FAC_NAME $ COUNTY_NAME $ TYPE_CNTRL $ PATIENT_DAYS
          PRDHR_MGT PRDHR_RN PRDHR_LVN PRDHR_NA PRDHR_TSP PRDHR_PSY PRDHR_OTH;
    datalines;
2015|100001|SUNNY OAKS CARE CENTER|Alameda|Investor Owned|44998|1470|22807|17457|91467|2827|0|1530
2015|100002|BAYSIDE REHAB|Alameda|Non Profit|10922|2080|3782|6433|24877|0|0|0
2015|100003|VALLEY VIEW NURSING|Orange|Investor Owned|30500|1900|15200|12000|60000|1200|0|800
2015|100004|HARBOR POINT LTC|Orange|County|18000|1000|8000|5000|20000|500|0|300
2015|100005|GOLDEN GATE MANOR|San Francisco|Non Profit|25000|1600|11000|9000|40000|900|0|500
2015|100005|GOLDEN GATE MANOR|San Francisco|Non Profit|25000|1600|11000|9000|40000|900|0|500
2015|.|MISSING KEY FACILITY|Alameda|Investor Owned|5000|100|900|800|3000|100|0|50
;
run;

/* Mock stand-in for ltcfprofitability15 (FAC_NO is the primary key) */
data ltcfprofitability15;
    infile datalines dsd dlm='|';
    length FAC_NAME $40 COUNTY_NAME $20 TYPE_CNTRL $20;
    input YEAR FAC_NO FAC_NAME $ COUNTY_NAME $ TYPE_CNTRL $ PATIENT_DAYS
          TOT_HC_REV TOT_HC_EXP NONHC_NET INC_TAX EXT_ITEM NET_INCOME;
    datalines;
2015|100001|SUNNY OAKS CARE CENTER|Alameda|Investor Owned|44998|14373456|13418298|0|12590|0|942568
2015|100002|BAYSIDE REHAB|Alameda|Non Profit|10922|1760375|1809100|0|822|0|-49547
2015|100003|VALLEY VIEW NURSING|Orange|Investor Owned|30500|9800000|8950000|0|4000|0|846000
2015|100004|HARBOR POINT LTC|Orange|County|18000|5200000|5300000|0|1500|0|-101500
2015|100005|GOLDEN GATE MANOR|San Francisco|Non Profit|25000|7100000|6800000|0|2200|0|297800
;
run;

/* Mock stand-in for ltcfutil15 (OSHPD_ID is the primary key) */
data ltcfutil15;
    infile datalines dsd dlm='|';
    length FAC_NAME $40 TYPE_CNTRL $20;
    input OSHPD_ID FAC_NAME $ TYPE_CNTRL $ DIS_LTC_PATIENT_HOSP;
    datalines;
100001|SUNNY OAKS CARE CENTER|Investor Owned|180
100002|BAYSIDE REHAB|Non Profit|95
100003|VALLEY VIEW NURSING|Investor Owned|211
100004|HARBOR POINT LTC|County|60
100005|GOLDEN GATE MANOR|Non Profit|140
;
run;


/*
For ltcfstaffing15, the column FAC_NO is a primary key.
Rows should be removed if they are missing values for the primary key.
After running the proc sort step below, the new dataset ltcfstaffing15_deduped
will have no duplicate/repeated unique id values, and all unique id values will
correspond to our experimental units of interest, which are operating
California Long Term Care Facilities in 2015. This means the column FAC_NO in
ltcfstaffing15_deduped is guaranteed to be a primary key.
*/
proc sort
        nodupkey
        data=ltcfstaffing15
        dupout=ltcfstaffing15_dups
        out=ltcfstaffing15_deduped
    ;
    where
        /* remove rows with missing primary key */
        not(missing(FAC_NO))
    ;
    by
        FAC_NO
    ;
run;


/*
For ltcfprofitability15, the column FAC_NO is a primary key.
Rows should be removed if they are missing values for any of the primary key.
After running the proc sort step below, the new dataset
ltcfprofitability15_deduped will have no duplicate/repeated unique id values,
and all unique id values will correspond to our experimental units of interest,
which are operating California Long Term Care Facilities in 2015. This means
the column FAC_NO in ltcfprofitability15_deduped is guaranteed to be a
primary key.
*/
proc sort
        nodupkey
        data=ltcfprofitability15
        dupout=ltcfprofitability15_dups
        out=ltcfprofitability15_deduped
    ;
    where
        /* remove rows with missing primary key */
        not(missing(FAC_NO))
    ;
    by
        FAC_NO
    ;
run;


/*
For ltcfutil15, the column OSHPD_ID is a primary key.
Rows should be removed if they are missing values for any of the primary key.
After running the proc sort step below, the new dataset ltcfutil15_deduped
will have no duplicate/repeated unique id values, and all unique id values will
correspond to our experimental units of interest, which are operating
California Long Term Care Facilities in 2015. This means the column OSHPD_ID
in ltcfutil15_deduped is guaranteed to be a primary key.
*/
proc sort
        nodupkey
        data=ltcfutil15
        dupout=ltcfutil15_dups
        out=ltcfutil15_deduped
    ;
    where
        /* remove rows with missing primary key */
        not(missing(OSHPD_ID))
    ;
    by
        OSHPD_ID
    ;
run;


/*
Merge-match ltcf data by FAC_NO and remove unnecessary variables.
*/
data ltcf_analytic_file_v1;
    merge ltcfstaffing15_deduped(drop=YEAR)
        ltcfprofitability15_deduped(drop=YEAR);
    by FAC_NO;
run;


/*
Merge v1 analytic file to ltcfutils15 to create the final analytic file.
*/
data ltcf_analytic_file;
    merge ltcf_analytic_file_v1(rename=(FAC_NO=ID))
        ltcfutil15_deduped(rename=(OSHPD_ID=ID TYPE_CNTRL=TYPE_CNTRL_UTILS));
    by ID;
run;


/*
Check ltcf_analytic_file for rows whose unique id values are repeated, missing,
or correspond to not a long term care facility.

After executing the data step below, the resulting dataset should be empty,
meaning the match-merge above did not introduce any duplicates or malformed
unique ids.
*/
data ltcf_analytic_file_raw_bad_ids;
    set ltcf_analytic_file;
    by ID;

    if
        first.ID*last.ID = 0
        or
        missing(ID)
    then
        do;
            output;
        end;
run;

proc print data=ltcf_analytic_file label;
run;
