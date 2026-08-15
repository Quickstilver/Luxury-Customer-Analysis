/* cap input rows for the captured run */
options obs=100;

/* The original prog (1).sas reads survey responses from a local libname
   (libname c 'C:\Users\stefano.balla\Desktop\clamda2021';) that points at
   the author's Desktop. This autoexec substitutes a small inline sample
   drawn from the repo's own BI_LUXURY/lux (1).sas7bdat (the cleaned survey
   extract) so the same PROC FREQ / PROC MEANS / PROC CORR steps run
   unmodified against real response rows: d1 is the respondent id, d7-d10
   are gender/age/profession/region, d11-d29 are the Likert-scale luxury
   shopping items. */
data lux;
  infile datalines dsd dlm=' ' truncover;
  input d1 d7 :$20. d8 :$20. d9 :$20. d10 :$20.
        d11-d29;
  datalines;
1 Maschio 18-25_anni Studente Centro_Italia 4 1 4 4 4 1 1 7 7 1 1 1 6 7 4 7 1 7 1
2 Femmina 18-25_anni Studente Nord_italia 5 1 4 2 2 5 5 6 4 2 5 6 6 7 7 7 7 6 2
3 Femmina 18-25_anni Studente Centro_Italia 4 4 4 4 4 4 1 4 4 1 4 7 6 7 7 7 7 4 4
4 Maschio 18-25_anni Studente Nord_italia 5 3 6 4 4 5 2 5 6 2 3 6 4 5 7 5 4 6 5
5 Femmina 18-25_anni Studente Nord_italia 4 2 4 5 2 2 2 6 7 1 3 5 5 6 5 6 6 7 4
7 Femmina 18-25_anni Studente Nord_italia 7 3 4 3 3 3 2 5 5 2 4 4 6 5 6 5 6 6 4
8 Maschio piu_di_55_anni Lavoratore Nord_italia 4 1 4 1 1 3 1 4 7 1 4 6 3 4 7 7 4 7 7
9 Femmina 18-25_anni Studente Nord_italia 7 1 4 4 1 6 2 6 6 1 1 1 6 7 7 4 7 6 7
10 Femmina 18-25_anni Studente Nord_italia 5 2 2 2 2 3 2 2 2 1 4 6 6 6 5 7 2 6 2
12 Maschio 18-25_anni Studente Estero 4 1 4 4 4 4 1 7 4 1 4 4 6 1 7 7 4 7 4
13 Maschio 26-40_anni Lavoratore Nord_italia 7 4 4 1 1 4 2 1 4 1 2 7 1 4 7 7 4 4 7
14 Femmina 18-25_anni Studente Centro_Italia 4 1 2 3 2 1 1 1 5 1 4 1 6 4 7 7 7 7 3
15 Maschio 26-40_anni Lavoratore Nord_italia 7 5 3 7 3 4 4 7 7 4 3 7 6 6 5 6 4 7 4
16 Maschio 18-25_anni Studente Nord_italia 4 4 4 1 1 4 4 4 4 4 7 4 3 4 4 4 4 7 4
17 Femmina 18-25_anni Studente Nord_italia 4 2 2 2 2 1 1 5 3 1 4 2 4 5 7 7 5 6 5
18 Femmina 18-25_anni Disoccupato Nord_italia 7 7 4 7 7 1 7 7 7 7 1 7 1 7 4 5 1 4 1
21 Maschio 18-25_anni Lavoratore Centro_Italia 4 4 4 4 4 4 4 7 7 1 4 4 6 7 7 7 1 4 1
22 Maschio 26-40_anni Lavoratore Centro_Italia 7 1 2 1 1 7 1 4 7 1 4 4 3 7 7 7 7 7 7
23 Femmina 26-40_anni Lavoratore Sud_Italia 4 4 4 4 4 4 1 7 7 4 4 7 6 7 7 7 4 7 1
24 Maschio 26-40_anni Lavoratore Centro_Italia 4 1 4 2 2 3 3 6 6 2 7 4 3 7 7 7 4 7 4
25 Maschio 18-25_anni Studente Centro_Italia 4 4 1 5 1 4 4 4 7 1 4 4 6 4 7 4 1 4 4
27 Femmina 41-55_anni Lavoratore Centro_Italia 4 1 4 1 4 4 4 4 4 1 4 7 6 7 7 4 7 7 4
28 Femmina 26-40_anni Lavoratore Nord_italia 3 4 3 3 2 3 4 4 5 3 6 5 4 5 7 5 2 7 1
29 Maschio 18-25_anni Studente Centro_Italia 4 3 3 3 2 7 5 5 3 2 5 4 3 4 7 4 5 7 4
;
run;

/* Reconstruct the normalized new11-new29 items and the PROC PRINCOMP
   coordinates the way lines 34-89 of prog (1).sas do, so PROC CLUSTER
   below has the same coord_adj shape (prin1-prin10, id d1) the author
   fed it. */
data lux_adj; set lux;
avgi=mean(of d11-d29);
mini=min(of d11-d29);
maxi=max(of d11-d29);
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
run;

proc princomp data=lux_adj_1 out=coord_adj noprint;
var new:;
run;

/* Reproduce lines 93-129 of prog (1).sas: cluster the PCA coordinates
   with Ward's method, cut to 4 clusters, merge the cluster id back onto
   the normalized items, then build the "fake cluster 5" comparison copy
   the author's %do_k_cluster macro needs (each real cluster vs. the
   full sample tagged cluster=5). */
proc cluster data=coord_adj method=ward outtree=tree_adj noprint;
var prin1-prin10;
id d1;
run;

proc tree data=tree_adj out=cluster_adj noprint nclusters=4;
id d1;
run;

proc sort data=lux_adj_1; by d1; run;
proc sort data=cluster_adj; by d1; run;

data lux_adj_2; merge lux_adj_1 cluster_adj;
by d1;
run;

*aggiungo il cluster fake 5;
data lux_adj_fake; set lux_adj_2;
cluster=5;
run;

*data preparation of final dset for proc ttest, faccio join doppiando il dataset aggiungendo la copia con tag cluster=5;
data lux_adj_app;
set lux_adj_2 lux_adj_fake;
run;
