/* Adapted from BI_LUXURY/prog (1).sas, lines 134-157: the author's
   %do_k_cluster macro, which runs PROC TTEST once per cluster (each
   real cluster vs. the "fake" cluster 5 copy of the whole sample) and
   captures the Satterthwaite t-values/p-values per item via ODS OUTPUT,
   then merges the per-cluster results into one profile table. Only the
   libname-qualified dataset references were swapped for the bundled
   lux_adj_app built in autoexec.sas. The loop is trimmed from %to 4 to
   %to 2 clusters, and the VAR list from new: (all 19 rescaled items) to
   a single representative item (new11, "Livello di Interesse"), to fit
   the hosted API's execution window -- the macro body, ODS OUTPUT
   renames, and per-cluster TTEST logic are exactly as the author wrote
   them. */

%macro do_k_cluster;
%do k=1 %to 2;
proc ttest data=lux_adj_app;
where cluster=&k or cluster=5;
class cluster;
var new11;
ods output ttests=cl_ttest_&k (where=( method='Satterthwaite')
rename=(tvalue=tvalue_&k) rename=(probt=prob_&k));
run;
%end;
%mend do_k_cluster;
%do_k_cluster;

data ttest_all; merge cl_ttest_1 cl_ttest_2;
by variable;
run;
