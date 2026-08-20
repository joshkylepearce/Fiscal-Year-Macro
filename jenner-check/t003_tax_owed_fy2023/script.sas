%macro fiscal_year(fiscal_year);
%global start_date end_date;
%let fiscal_year = %sysfunc(compress(&fiscal_year., '"'));
%let fiscal_year = %sysfunc(compress(&fiscal_year., "'"));
%let year_b = %sysevalf(&fiscal_year.-1);
%let year_e = &fiscal_year.;
%let start_date ="01OCT&year_b."d;
%let end_date   ="30SEP&year_e."d;
%put &start_date. &end_date.;
%mend;

/*Fictious dataset representing a taxable income per month*/
%macro monthly_increment(iterations);
data taxable_income_data;
call streaminit(20240101);
%do i = 0 %to &iterations.;
	month=intnx('month',"31DEC2024"d,-&i.,'s');
	taxable_income=round(rand("normal",1000,100),0.01);
	output;
%end;
format month date9.;
run;
%mend;
%monthly_increment(36);

/*Call macro to define the start & end of U.S. 2023 fiscal year*/
%fiscal_year(2023);

/*Filter on output parameters to extract U.S. 2023 fiscal year*/
data annual_income_2023;
	set taxable_income_data;
	where month between &start_date. and &end_date.;
run;

/*Calculate annual tax owed (37%) for U.S. 2023 fiscal year*/
proc sql;
select
	sum(taxable_income) as total_income_2023
	,sum(taxable_income)*0.37 as tax_owed_37_percent
from
	annual_income_2023
;
quit;
