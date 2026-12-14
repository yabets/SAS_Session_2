/* Question 1 */
proc import DATAFILE= '/home/u370684/School.csv' 
            OUT= school
            DBMS=csv replace;
     GETNAMES=YES;
     DATAROW=2; 
RUN;



/* Question 2 */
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



/* Question 3 */
proc reg data=school plots=residuals;
	model school_result = study_time / clb alpha=0.01;
run;



/* Question 4 */
proc sgplot data=school;
	reg x=study_time y=school_result / alpha=0.1 
		markerattrs=(color=blue size=5 symbol=dots)
		lineattrs=(color=red thickness=3)
		cli cliattrs=(clilineattrs=(color=green pattern=dash thickness=2));
run;



/* Question 5 */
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



/* Question 6 */
data newobs;
	input study_time school_result;
	datalines;
	13 . 
run;
data school2;
	set school newobs;
run;
proc reg data=school2 plots=none;
	model school_result = study_time/ noprint;
	output out=newobspred(where=(school_result=.)) ucl=upper lcl=lower predicted=pred;
run;


