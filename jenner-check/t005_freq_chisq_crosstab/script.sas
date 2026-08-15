/* Adapted from BI_LUXURY/prog (1).sas, lines 224-242: the author's
   cluster-profiling pattern -- describe every cluster against a
   demographic (here d7, gender) with a plain crosstab, then binarize
   cluster 1 vs. the rest and re-run the crosstab with expected counts
   and a chi-square test. Only the libname-qualified dataset references
   were swapped for the bundled lux_adj_2 built in autoexec.sas; the
   TABLE statements and options are exactly as the author wrote them. */

*descrizione di tutti i cluster using cat-variable gendre;
proc freq data=lux_adj_2;
table d7*cluster;
run;

proc freq data=lux_adj_2;
table d7*cluster / expected chisq;
run;

*test GENERE-D7 cluster1;
data lux_adj_3; set lux_adj_2;
cluster1=.;
if cluster=1 then cluster1=1;
else cluster1=2;
run;

proc freq data=lux_adj_3;
table cluster1*d7 / expected chisq;
run;
