* Importing data from a CSV file;
proc import datafile='../data/processed/Super_Stores_Sales.csv'
    out=furniture /* Name */
    dbms=csv replace;
run;

/* Display the dataset */
proc print data=furniture(obs=10);
run;

proc sgplot data=furniture;
series x=Order_Date y=Average_Sales / name='Sales'; 
title "Time Plot for Furniture Sales";
xaxis label="Order_Date";
yaxis label="Sales"; 
run;

proc arima data=furniture plots(unpack)=series(all);
identify var=Average_Sales nlag=50;
run;

data fd;
set furniture;
diff1=dif(Average_Sales);
run;

proc print data=fd(obs=10);
run;

proc sgplot data=fd;
series x=Order_Date y=diff1;
xaxis label="Order_Date";
yaxis label="Sales DF!";
run;


proc arima data=fd plots(unpack)=series(all);
identify var=diff1 nlag=50;
run;

data fd1;
set fd;
diff12=dif12(diff1);
run;

proc print data=fd1(obs=10);
run;

proc arima data=fd1 plots(unpack)=series(all);
identify var=diff12 nlag=48;
run;

PROC ARIMA data=furniture;
identify var=Average_Sales(1,12);
estimate p=(1)(0) q=(1)(0) method=ml   noconstant ;  /*  ML Estimate */
forecast printall lead=0 id=date  out=forecast; /* Getting the residuals */
run;   quit;

* Durrbin-Watsot Test ;

proc autoreg data=forecast ;
model residual= /  DW=3 DWprob  ; run;

* Test Of Normality;

proc univariate data=forecast;
var residual;
histogram /cfill=blue normal(color=red );  run;




PROC ARIMA DATA=furniture;
identify var=Average_Sales(1,12) ;
estimate p=(1)(0) q=(1)(0)  method=ml   noconstant ; 
forecast printall lead=12 id=Order_Date interval=month  out=forecast;
run;   quit;




goptions reset=all;
title " SARIMA forecasting for Average Sales ";
AXIS1 LABEL=(ANGLE=90 r=0);
symbol1 i=j l=1 w=1 v=none; /* for _type_=ACTUAL */
symbol2 i=j l=1 w=1 v=none h=.2; /* for _type_=FORECAST */
symbol3 i=j l=1 w=1 v=none h=.2; /* for _type_=L95 */
symbol4 i=j l=1 w=1 v=none h=.2; /* for _type_=U95 */
symbol5 i=j l=1 w=1 v=none h=.2; /* for _type_=residual */
Legend1 LABEL=NONE FRAME VALUE=( 'Forecast' 'Original' 'Lower bound forecast' 'Upper bound forecast') shape=symbol(5, .25);
proc gplot data=forecast;
plot (forecast Average_Sales L95 U95) * date / overlay vminor=0 hminor=0 legend=Legend1 VAXIS=AXIS1 href='01DEC1960'd;
run; quit;

