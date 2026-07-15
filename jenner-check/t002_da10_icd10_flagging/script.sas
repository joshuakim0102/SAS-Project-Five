/* Derived from AMA_Hyunjoong_Kim.sas — the %DA10 macro's ICD-10-era
   diagnosis-flagging logic. Unlike the ICD-9 path, this reads I10_DX* diagnosis
   columns and drops the year/AMONTH ICD transition test, then renames the I10_DX
   columns back to Dx* in a second DATA step. The logic is kept as written; only
   the external NIS libname is replaced with a small mock table below. */

/* --- ICD-10 code lists, verbatim from the original static-parameters block --- */
%let dxI10 = 'Z590';                                                          /* Housing      - ICD-10 */
%let dxM10 = 'T7401' 'T7411' 'T7421' 'T7431' 'T7451' 'Z0471';                 /* Mistreatment - ICD-10 */
%let SMD103 = 'F39';                                                          /* Mood         - ICD-10 */
%let SMD104 = 'F312' 'F320' 'F321' 'F322' 'F329' 'F330' 'F331' 'F339';        /* Mood         - ICD-10 */
%let SAS104 = 'F408' 'F409' 'F419' 'F430' 'F438' 'F439' 'F441' 'F449';        /* Anxiety      - ICD-10 */
%let SOP105 = 'F1110' 'F1120' 'F1190' 'F1199';                                /* Opioid       - ICD-10 */

%macro DA10;

data DX1
(keep=KEY_NIS Age Amonth FEMALE I10_DX1-I10_DX15 LOS RACE YEAR HIT MIS SMD SAS SOP);
set nis;

/* Housing instability */
array DXH (1:15) I10_DX1-I10_DX15;
length HIT $8; HIT='0';
do i=1 to 15;
if (substr(DXH{i}, 1,4) in (&dxI10)) then HIT='1';
end;

/* Mistreatment */
array DXA (1:15) I10_DX1-I10_DX15;
length MIS $8; MIS='0';
do i=1 to 15;
if (substr(DXA{i}, 1,5) in (&dxM10)) then MIS='1';
end;

/* Mood disorders */
array DHA (1:15) I10_DX1-I10_DX15;
length SMD $8; SMD='0';
do i=1 to 15;
if (substr(DHA{i}, 1,3) in (&SMD103)) or
   (substr(DHA{i}, 1,4) in (&SMD104))
   then SMD='1';
end;

/* Anxiety */
array DHC (1:15) I10_DX1-I10_DX15;
length SAS $8; SAS='0';
do i=1 to 15;
if (substr(DHC{i}, 1,4) in (&SAS104)) then SAS='1';
end;

/* Opioid */
array DHD (1:15) I10_DX1-I10_DX15;
length SOP $8; SOP='0';
do i=1 to 15;
if (substr(DHD{i}, 1,5) in (&SOP105)) then SOP='1';
end;

run;

data DX1; set DX1;
rename I10_DX1-I10_DX15=Dx1-Dx15;
run;

%mend DA10;
%DA10;

proc freq data=DX1; tables HIT MIS SMD SAS SOP; run;
