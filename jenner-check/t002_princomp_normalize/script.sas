/* Adapted from BI_LUXURY/prog (1).sas, lines 34-43 and 50-89: the
   min-max normalization of the d11-d29 Likert items (avgi/mini/maxi +
   the array-driven new11-new29 rescale) followed by PROC PRINCOMP run
   twice -- once on the raw items, once on the normalized ones -- exactly
   as the author staged it before clustering. Only the libname-qualified
   dataset references were swapped for the bundled "lux" sample; the
   DATA step logic, array bounds, and labels are unchanged. */

data lux_adj; set lux;
avgi=mean(of d11-d29);
mini=min(of d11-d29);
maxi=max(of d11-d29);
run;

proc princomp data=lux_adj out=coord;
var d11-d29;
run;

proc corr data=coord;
var prin1 avgi;
run;

data lux_adj_1; set lux_adj;
array x d11-d29;
array x_new new11-new29;
do over x_new;
x_new=.;
if x>avgi then x_new=(x-avgi)/(maxi-avgi);
if x<avgi then x_new=(x-avgi)/(avgi-mini);
if x=avgi then x_new=0;
if x=. then x_new=0;
end;
label new11='Livello di Interesse';
label new12='Negozio';
label new13='Negozio2';
label new14='Negozio3';
label new15='Negozio4';
label new16='%acquisti';
label new17='%acquisiti2';
label new18='Quanto Daccordo';
label new19='Negozio5';
label new20='Quanto Daccordo2';
label new21='Quanto Daccordo 3';
label new22='Quanto Daccordo 4';
label new23='Quanto Daccordo 5';
label new24='Quanto Daccordo 6';
label new25='Quanto Daccordo 7';
label new26='Quanto Daccordo 8';
label new27='Quanto Daccordo 9';
label new28='Quanto Daccordo 10';
label new29='Quanto Daccordo 11';
run;

proc means data=lux_adj_1;
var new:;
run;

proc princomp data=lux_adj_1 out=coord_adj;
var new:;
run;
