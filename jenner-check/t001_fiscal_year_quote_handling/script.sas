/*macro variables available during the execution of entire SAS session*/
%macro fiscal_year(fiscal_year);

%global start_date end_date;

/*
Input parameters are only compatible with macro if not in quotes.
Account for single & double quotations.
*/
/*Remove double quotes*/
%let fiscal_year = %sysfunc(compress(&fiscal_year., '"'));
/*Remove single quotes*/
%let fiscal_year = %sysfunc(compress(&fiscal_year., "'"));

/*Define current & previous year*/
%let year_b = %sysevalf(&fiscal_year.-1);
%let year_e = &fiscal_year.;

/*Define the start & end dates of the fiscal year*/
%let start_date ="01OCT&year_b."d;
%let end_date   ="30SEP&year_e."d;
/*Write the start & end dates to the SAS log*/
%put &start_date. &end_date.;

%mend;

/*Unquoted input*/
%fiscal_year(2024);
%put UNQUOTED: &start_date. to &end_date.;

/*Double-quoted input*/
%fiscal_year("2022");
%put DOUBLE_QUOTED: &start_date. to &end_date.;

/*Single-quoted input*/
%fiscal_year('2020');
%put SINGLE_QUOTED: &start_date. to &end_date.;

data fiscal_year_check;
	length label $20;
	label = "FY2024"; start_date = "01OCT2023"d; end_date = "30SEP2024"d; output;
run;

proc print data=fiscal_year_check;
	format start_date end_date date9.;
run;
