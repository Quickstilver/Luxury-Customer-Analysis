/* Adapted from BI_LUXURY/prog (1).sas, lines 93-112: PROC CLUSTER with
   Ward's method on the PCA coordinates, PROC TREE (twice -- once to
   print the dendrogram, once to cut it into the author's chosen 4
   clusters), and the PROC FREQ that reports cluster sizes. Only the
   libname-qualified dataset references were swapped for the bundled
   sample built up in autoexec.sas; the clustering method, variable
   list, and nclusters=4 choice are exactly as the author wrote them. */

proc cluster data=coord_adj method=ward outtree=tree_adj;
var prin1-prin10;
id d1;
run;

proc tree data=tree_adj;
id d1;
run;

proc tree data=tree_adj out=cluster_adj noprint nclusters=4; /* selezioniamo 4 cluster */
id d1;
run;

proc freq data=cluster_adj;
table cluster;
run;
