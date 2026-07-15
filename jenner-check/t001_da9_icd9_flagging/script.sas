/* Derived from AMA_Hyunjoong_Kim.sas — the %DA9 macro's ICD-9-era
   diagnosis-flagging logic (housing instability, mistreatment, mood, anxiety,
   substance use). The original reads year-by-year NIS extracts from an external
   libname; here the same flagging runs against a small mock NIS-shaped table so
   the logic is exercised without the proprietary data warehouse.
   The macro-variable code lists and the array/substr/IN flagging are unchanged. */

/* Mock NIS-shaped inpatient table standing in for the external data warehouse
   the original reads (libname data "H:\...\NIS"). Column names/types match what
   the %DA9 macro references; rows fire several ICD-9 flags. */
data nis;
  length Dx1-Dx15 $7;
  input KEY_NIS Age Amonth FEMALE YEAR RACE LOS
        Dx1 $ Dx2 $ Dx3 $ Dx4 $ Dx5 $ Dx6 $ Dx7 $ Dx8 $
        Dx9 $ Dx10 $ Dx11 $ Dx12 $ Dx13 $ Dx14 $ Dx15 $;
  datalines;
1001 54 3 0 2010 1 4 V600 4019 25000 2967 . . . . . . . . . . .
1002 38 7 1 2012 2 2 4019 99580 30000 . . . . . . . . . . . .
1003 61 1 0 2008 1 9 25000 V7181 4019 30301 . . . . . . . . . .
1004 47 5 1 2011 3 3 3003 4019 V600 . . . . . . . . . . . .
1005 29 9 0 2009 2 1 30000 4019 . . . . . . . . . . . . .
1006 72 11 1 2013 1 6 9800 2967 4019 . . . . . . . . . . . .
1007 45 4 0 2014 4 5 99581 3080 25000 . . . . . . . . . . . .
1008 33 8 1 2007 1 2 4019 30500 V600 . . . . . . . . . . . .
1009 58 2 0 2010 2 7 29600 4019 . . . . . . . . . . . . .
1010 41 6 1 2012 1 3 4019 25000 . . . . . . . . . . . . .
;
run;

/* --- code lists, verbatim from the original static-parameters block --- */
%let dxI9  = 'V600';                                                          /* Housing      - ICD-9  */
%let dxI10 = 'Z590';                                                          /* Housing      - ICD-10 */
%let dxM9  = '99580' '99581' '99582' '99583' '99584' '99585' 'V7181';        /* Mistreatment - ICD-9  */
%let dxM10 = 'T7401' 'T7411' 'T7421' 'T7431' 'T7451' 'T7461' 'T7491'
             'T7601' 'T7611' 'T7621' 'Z0471';                                /* Mistreatment - ICD-10 */
%let SMD94 = '2967';                                                          /* Mood         - ICD-9  */
%let SMD95 = '29600' '29601' '29602' '29630' '29631' '29632' '29689' '29690';/* Mood         - ICD-9  */
%let SAS94 = '3003' '3004' '3005' '3080' '3081' '3091' '3098' '3099';        /* Anxiety      - ICD-9  */
%let SAC94 = '7903' '9800' '9801' '9802';                                    /* Alcohol      - ICD-9  */
%let SAC95 = '30300' '30301' '30500' '30501' '30502';                        /* Alcohol      - ICD-9  */

/* STEP 1.1 - IDENTIFY DIAGNOSES IN IP (ICD-9 era, %DA9) */
%macro DA9;

data DX1
(keep= KEY_NIS Age Amonth FEMALE Dx1-Dx15 LOS RACE YEAR HIT MIS SMD SAS SAC);
set nis;

/* Housing instability */
array DXH (1:15) Dx1-Dx15;
length HIT $8; HIT='0';
do i=1 to 15;
if (YEAR <  2015 and                (substr(DXH{i}, 1,4) in (&dxI9) )) or
   (YEAR =  2015 and AMONTH <10 and (substr(DXH{i}, 1,4) in (&dxI9) )) or
   (YEAR =  2015 and AMONTH >9  and (substr(DXH{i}, 1,4) in (&dxI10)))
    then HIT='1';
end;

/* Mistreatment */
array DXA (1:15) Dx1-Dx15;
length MIS $8; MIS='0';
do i=1 to 15;
if (YEAR <  2015 and                (substr(DXA{i}, 1,5) in (&dxM9) )) or
   (YEAR =  2015 and AMONTH <10 and (substr(DXA{i}, 1,5) in (&dxM9) )) or
   (YEAR =  2015 and AMONTH >9  and (substr(DXA{i}, 1,5) in (&dxM10)))
    then MIS='1';
end;

/* Mood disorders */
array DHA (1:15) Dx1-Dx15;
length SMD $8; SMD='0';
do i=1 to 15;
if (YEAR <  2015 and                (substr(DHA{i}, 1,4) in (&SMD94) )) or
   (YEAR <  2015 and                (substr(DHA{i}, 1,5) in (&SMD95) ))
    then SMD='1';
end;

/* Anxiety */
array DHC (1:15) Dx1-Dx15;
length SAS $8; SAS='0';
do i=1 to 15;
if (YEAR <  2015 and (substr(DHC{i}, 1,4) in (&SAS94))) then SAS='1';
end;

/* Alcohol */
array DHF (1:15) Dx1-Dx15;
length SAC $8; SAC='0';
do i=1 to 15;
if (YEAR <  2015 and                (substr(DHF{i}, 1,4) in (&SAC94) )) or
   (YEAR <  2015 and                (substr(DHF{i}, 1,5) in (&SAC95) ))
    then SAC='1';
end;

run;

%mend DA9;
%DA9;

proc freq data=DX1; tables HIT MIS SMD SAS SAC; run;
