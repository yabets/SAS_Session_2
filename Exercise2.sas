/* Question 1: Import dataset School.csv into SAS work library */
proc import DATAFILE= '$HOME/SAS_session_2/School.csv' 
            OUT= school
            DBMS=csv replace;
     GETNAMES=YES;
     DATAROW=2; 
RUN;



/* Question 2: Explore dataset: variables, summary statistics, relevant scatterplots,… */
proc summary data=school print;
	var study_time school_result;
run;

proc freq data=school;
	table mother;
run;

proc sgplot data=school;
	scatter y=school_result x=study_time;
run;

proc sgplot data=school;
	vbox school_result / category=mother; 
run;

proc sgplot data=school;
	vbox study_time / category=mother; 
run;

data school_transformed;
	 set school;
	 scaled_study_time = study_time * 6;
	 Metric = "School result"; Value=school_result; output;
	 Metric = "Study time scaled"; Value=scaled_study_time; output;
	 keep mother Metric Value;
run;

proc sgplot data=school_transformed;
	vbox Value / category=mother group=Metric; 
run;



/* Question 3: Fit a regression model for school_result by study_time
Show 99% confidence limits for the parameter estimates, and basic residual plots */
proc reg data=school plots=residuals;
	model school_result = study_time / clb alpha=0.01;
run;



/* Question 4: Plot regression line with 90% prediction limits, 
using the following colors and symbols:
o blue dots (size=1) for the individual points
o red full line (size=3) for the regression line
o green dashed lines (size=2) for the prediction lim */
proc sgplot data=school;
	reg x=study_time y=school_result / alpha=0.1 
		markerattrs=(color=blue size=5 symbol=dots)
		lineattrs=(color=red thickness=3)
		cli cliattrs=(clilineattrs=(color=green pattern=dash thickness=2))
		clm clmattrs=(clmlineattrs=(thickness=1) nofill);
run;



/* Question 5: Check all model diagnostics */
proc reg data=school;
 	model school_result = study_time / noprint;
	output out=residuals r=resid student=stdresid;
run;

data residuals;
	set residuals;
	absresid=abs(resid);
run;

/* linearity */
proc sgplot data=residuals;
	loess x=study_time y=resid;
	refline 0 / axis = y;
run;

/* homoscedasticity */
proc sgplot data=residuals;
	loess x=study_time y=absresid / legendlabel="Absolute residuals";
run;

/* normality */
proc univariate data=residuals normal;
	qqplot resid / normal(mu=est sigma=est);
run;



/* Question 6: Predict school_result for a student who studies 13 hours with 95% prediction limits */
data newobs;
	input study_time school_result;
	datalines;
	13 . 
	8 .
run;

data school2;
	set school newobs;
run;

proc reg data=school2 plots=none;
	model school_result = study_time/ noprint;
	output out=newobspred(where=(school_result=.)) ucl=upper lcl=lower predicted=pred;
run;

/* 90% predication limits */
proc reg data=school2;
	model school_result = study_time / alpha=0.1;
	output out=newobspred(where=(school_result=.)) ucl=upper lcl=lower predicted=pred ;
run;
