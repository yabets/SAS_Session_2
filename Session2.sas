/* restore link to library */
libname datasets '$HOME/SAS_session_2';

options validvarname=v7;

PROC IMPORT DATAFILE= '$HOME/SAS_session_2/GaltonSons.tab' 
            OUT= datasets.Galton
            DBMS=DLM REPLACE;
     DELIMITER='09'x;
     GETNAMES=YES;
     DATAROW=2; 
RUN;


/* the regression analysis */
/* first without any plots */
/* add 95% confidence limits for parameter estimates */
proc reg data=datasets.Galton plots=none;
 	model son_cm=father_cm / clb alpha=0.05; 
run;

/* next with default plots */
/* plots=diagnostics is default, can be left out */
proc reg data=datasets.Galton plots=diagnostics;
 	model son_cm=father_cm; 
run;

/* next with custom plot */
/* regression line with confidence intervals and prediction intervals */
proc reg data=datasets.Galton plots=none;
 	model son_cm=father_cm; 
	plot son_cm*father_cm / pred conf; 
run;




/* alternative way to plot linear model using PROC SGPLOT */
proc sgplot data=datasets.galton;
	reg x=son_cm y=father_cm;
run;

/* add confidence intervals (clm) and prediction intervals (cli) */
proc sgplot data=datasets.galton;
	reg x=son_cm y=father_cm / clm cli;
run;

/* change pattern, color and thickness of dots and lines */
/* nofill is default */
proc sgplot data=datasets.galton;
	reg x=son_cm y=father_cm / markerattrs=(color=blue size=6 symbol=trianglefilled)
		lineattrs=(color=black thickness=2)
		clm clmattrs=(clmlineattrs=(pattern=Dash color=red thickness=1) nofill)
		cli cliattrs=(clilineattrs=(pattern=Dot color=green thickness=3))
		alpha=0.1;
run;




/* print values of predictions (p), confidence and prediction intervals */
proc reg data=datasets.Galton plots=none;
 	model son_cm=father_cm / p clm cli;
run;

proc reg data=datasets.Galton plots=none;
 	model son_cm=father_cm ;
run;

proc reg data=datasets.Galton plots=none;
 	model son_cm=father_cm / noprint;
run;

/* save predicted values in work.Galton_predictions */
proc reg data=datasets.Galton plots=none;
 	model son_cm=father_cm / noprint; 
	output out=Galton_predictions predicted=predict;
run;




/* DIAGNOSTICS */
/* residual plots */
/* save residuals in work.Galton_residuals */
proc reg data=datasets.Galton plots=none;
	model son_cm = father_cm / noprint;
	output out=Galton_residuals residual=resid;
run;

/* plot of raw residuals with smoother */
proc sgplot data=Galton_residuals;
	loess x=father_cm y=resid / smooth=0.75;
	refline 0 / axis = y;
run;

/* add absolute residuals to Galton_residuals data */
data Galton_residuals;
	set Galton_residuals;
	absResid=abs(resid);
run;

/* assess constancy of residual variance */
/* plot of absolute residuals with smoother */
proc sgplot data=Galton_residuals;
	loess x=father_cm y=absResid / smooth=0.75;
run;

/* check for normality */




/* prediction of length of son with a father of length 170 cm */
/* to calculate prediction we first make a new dataset with father_cm=170 and 
   with a missing value for son_cm. This dataset is next merged with the 
   original dataset into work.Galton2 */
data newobs;
	input father_cm son_cm;
	datalines;
	170 .
run;

data Galton2;
	set datasets.Galton newobs;
run;

proc reg data=Galton2 plots=none;
	model son_cm = father_cm /p clm cli alpha=0.01;
run;

/* sort the data */
proc sort data=Galton2;
	by father_cm;
run;

proc print data=Galton2;
run;

/* only keep relevant results of new observation by filtering the output dataset */
proc reg data=Galton2 plots=none;
	model son_cm = father_cm /p clm cli alpha=0.01;
	output out=newobspred(where=(son_cm=.)) ucl=upper lcl=lower predicted=pred;
run;
