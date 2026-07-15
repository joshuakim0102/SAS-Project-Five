/* cap input rows for the captured run */
options obs=100;

/* Mock NIS-shaped inpatient table for the ICD-10 era (YEAR >= 2016), standing in
   for the external data warehouse the original %DA10 reads (libname data
   "H:\...\NIS"). Diagnoses are held in I10_DX1-I10_DX15 as the macro expects;
   rows include ICD-10 housing/mistreatment/mood/anxiety/opioid codes so the
   flags fire. */
data nis;
  length I10_DX1-I10_DX15 $7;
  input KEY_NIS Age Amonth FEMALE YEAR RACE LOS
        I10_DX1 $ I10_DX2 $ I10_DX3 $ I10_DX4 $ I10_DX5 $ I10_DX6 $ I10_DX7 $ I10_DX8 $
        I10_DX9 $ I10_DX10 $ I10_DX11 $ I10_DX12 $ I10_DX13 $ I10_DX14 $ I10_DX15 $;
  datalines;
2001 51 3 0 2018 1 4 Z590 I10 E119 F320 . . . . . . . . . . .
2002 44 7 1 2019 2 2 I10 T7401 F419 . . . . . . . . . . . .
2003 67 1 0 2016 1 9 E785 Z0471 I10 F1120 . . . . . . . . . .
2004 39 5 1 2020 3 3 F312 I10 Z590 . . . . . . . . . . . .
2005 28 9 0 2017 2 1 F419 I10 . . . . . . . . . . . . .
2006 73 11 1 2021 1 6 F1110 F330 I10 . . . . . . . . . . .
2007 46 4 0 2022 4 5 T7411 F438 E119 . . . . . . . . . . .
2008 35 8 1 2016 1 2 I10 F321 Z590 . . . . . . . . . . . .
2009 60 2 0 2018 2 7 F39 I10 . . . . . . . . . . . . .
2010 42 6 1 2019 1 3 I10 E785 . . . . . . . . . . . . .
;
run;
