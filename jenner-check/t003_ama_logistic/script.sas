/* Derived from AMA_Hyunjoong_Kim.sas — the analysis stage that combines the
   per-year flag tables into the modeling dataset, then fits the adjusted
   logistic model (%AMAA). The original combines dir.dx1_2003-dir.dx1_2022 from
   an external libname; here a small mock AMA_ALL table carries the same flag
   columns (HIT/MIS/PPT/mental-health/substance) so the cleaning, regrouping and
   PROC LOGISTIC run standalone. The derivation and model are kept as written. */

/* COMBINE DATA + DATA CLEANING + SEVERITY + PAYER REGROUP + AGE CATEGORY */
data AMA ; set AMA_ALL;

/* Mistreatment */
if MIS in ('1') or PPT in ('1') then MIT ='1'; else MIT ='0';

/* Mental health + Substance */
if SMD in ('1') or SSC in ('1') or SAS in ('1') then MH2 ='1'; else MH2 ='0';
if SSM in ('1') or SOP in ('1') or SCA in ('1') or SAC in ('1') or SCC in ('1') or SSO in ('1') then SUB ='1'; else SUB ='0';

if female not in (0, 1) then delete;

if pay1 in (1)   then gov4='1'; else if pay1 in (2) then gov4='2'; else if pay1 in (3) then gov4='3'; else gov4='9';

     if race in (1) then race2='1';
else if race in (2) then race2='2';
else if race in (3) then race2='3';
else if race in (4) then race2='4';
else if race in (5) then race2='9';
else if race in (6) then race2='9';
else delete;

if      age <18 then agegrp='0';
else if age <30 then agegrp='1';
else if age <45 then agegrp='2';
else if age <65 then agegrp='3';
else if age >64 then agegrp='4';
else delete;

if race=. then delete;

if DISPUNIFORM in (7) then disp='1';
else if DISPUNIFORM not in (7) then disp='0';

where (0< amonth<13) and (age >=18) and (HIT='1') and (DISPUNIFORM is not null);

run;

data AMA ; set AMA;
if MIT ='0'and SUB ='0' then MS='0';
if MIT ='1'and SUB ='0' then MS='1';
if MIT ='0'and SUB ='1' then MS='2';
if MIT ='1'and SUB ='1' then MS='3';
run;

proc freq data=AMA; tables ms; run;

/* Adjusted */
%MACRO AMAA(DEP);
proc logistic data=AMA descending;
class MS (ref='0') agegrp (ref='1') female (ref='0') race2 (ref='2') MH2 (ref='0') SUB (ref='0') gov4 (ref='1') / param=ref;
model &DEP= MS female agegrp race2 MH2 gov4;
run;
%MEND AMAA;
%AMAA (disp);
