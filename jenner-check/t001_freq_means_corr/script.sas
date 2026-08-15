/* Adapted from BI_LUXURY/prog (1).sas, lines 20-31 (the distribution
   check, PROC MEANS, and PROC CORR that open the author's clustering
   pipeline). Only the libname-qualified dataset references were swapped
   for the bundled "lux" sample built in autoexec.sas -- the PROCs and
   options are unchanged. */

proc freq data=lux; /* distribuzione delle risposte prima e dopo il cleaning*/
run;

proc means data=lux;
run;

proc corr data=lux;  /* correlazione fra variabili*/
var d11-d29;
run;
