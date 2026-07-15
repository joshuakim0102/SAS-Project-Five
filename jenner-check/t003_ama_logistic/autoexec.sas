/* cap input rows for the captured run */
options obs=100;

/* Mock AMA_ALL table standing in for the combined per-year flag tables the
   original reads from an external libname (dir.dx1_2003-dir.dx1_2022). It
   carries the flag columns the cleaning/regroup step consumes: the diagnosis
   flags (HIT, MIS, PPT, mood/schizophrenia/anxiety SMD/SSC/SAS, substance
   SSM/SOP/SCA/SAC/SCC/SSO) plus demographics (age, female, race, pay1),
   DISPUNIFORM (7 = against medical advice) and amonth. Rows all have HIT='1'
   so they survive the WHERE, with a spread of mistreatment / substance /
   demographic combinations for the model. */
data AMA_ALL;
  length HIT MIS PPT SMD SSC SAS SSM SOP SCA SAC SCC SSO $8;
  input KEY_NIS age amonth female pay1 race DISPUNIFORM
        HIT $ MIS $ PPT $ SMD $ SSC $ SAS $ SSM $ SOP $ SCA $ SAC $ SCC $ SSO $;
  datalines;
1 24 3 0 1 1 7 1 1 0 0 0 0 0 0 0 0 0 0
2 55 7 1 2 2 0 1 0 0 1 0 0 0 0 0 0 0 0
3 61 1 0 3 1 7 1 0 0 0 0 0 1 0 0 0 0 0
4 33 5 1 1 2 0 1 1 0 0 0 1 0 0 0 0 0 0
5 47 9 0 1 3 7 1 0 1 0 0 0 0 1 0 0 0 0
6 29 11 1 3 1 0 1 0 0 1 0 0 0 0 0 0 0 0
7 72 4 0 2 4 7 1 0 0 0 0 0 0 0 0 1 0 0
8 38 8 1 1 1 0 1 1 0 0 0 0 0 0 1 0 0 0
9 52 2 0 1 2 7 1 0 0 1 0 0 0 0 0 0 0 0
10 44 6 1 3 1 0 1 0 0 0 0 1 0 0 0 0 0 0
11 26 10 0 1 3 7 1 1 0 0 0 0 0 0 0 0 0 1
12 63 12 1 2 1 0 1 0 0 0 0 0 0 1 0 0 0 0
13 35 3 0 1 2 7 1 0 1 1 0 0 0 0 0 0 0 0
14 58 7 1 1 4 0 1 0 0 0 0 1 0 0 0 0 0 0
15 41 5 0 3 1 7 1 1 0 0 0 0 0 0 1 0 0 0
16 49 9 1 1 2 0 1 0 0 1 0 0 0 0 0 0 0 0
17 31 1 0 2 1 7 1 0 0 0 0 0 0 0 0 0 1 0
18 67 11 1 1 3 0 1 1 0 0 0 0 0 0 0 0 0 0
19 45 4 0 1 1 7 1 0 0 1 0 1 0 0 0 0 0 0
20 28 8 1 3 2 0 1 0 0 0 0 0 0 0 0 0 0 1
;
run;
