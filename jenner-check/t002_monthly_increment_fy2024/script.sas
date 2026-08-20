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

/*Call macro to define the start & end of U.S. 2024 fiscal year*/
%fiscal_year(2024);

/*Filter on output parameter to extract U.S. 2024 fiscal year*/
data annual_income_2024;
	set taxable_income_data;
	where month between &start_date. and &end_date.;
run;

proc print data=annual_income_2024;
run;

proc means data=annual_income_2024 n mean min max;
	var taxable_income;
run;
