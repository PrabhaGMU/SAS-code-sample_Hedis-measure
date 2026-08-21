/* Adapted from PrabhaGMU/SAS-code-sample_Hedis-measure, MeasureCode.sas
   ("Creat final result table", lines 311-352).

   This is the HEDIS IPU measure's final rollup described in the repo's README:
   "Total inpatient (the sum of Maternity, Surgery and Medicine)." The four-way UNION
   below is the author's own SELECT list, aliases (IPUT/IPUMAT/IPUS/IPUM) and column
   order, unchanged in substance -- the only repair is "Memld" -> "Memid" (an l/I
   character-confusion typo present throughout the original file). FINAL_IPUT_1,
   Maternity, Surgery and Medicine are mock data shaped to the columns this query reads
   (memid, payer, los, age, gender), standing in for the intermediate tables the full
   pipeline upstream of this step would have produced. */

libname lib "%sysfunc(pathname(work))";

data lib.FINAL_IPUT_1;
  length memid $10 payer $3 gender $1;
  input memid $ payer $ los age gender $;
  datalines;
M0001 MCD 3 41 F
M0002 MCR 1 36 M
M0003 MD 5 48 F
;
run;

data lib.Maternity;
  length memid $10 payer $3 gender $1;
  input memid $ payer $ los age gender $;
  datalines;
M0001 MCD 3 41 F
;
run;

data lib.Surgery;
  length memid $10 payer $3 gender $1;
  input memid $ payer $ los age gender $;
  datalines;
M0002 MCR 1 36 M
;
run;

data lib.Medicine;
  length memid $10 payer $3 gender $1;
  input memid $ payer $ los age gender $;
  datalines;
M0003 MD 5 48 F
;
run;

/*Creat final result table*/

proc sql;
create table lib.result as
select Memid
, 'IPUT' AS Meas
,Payer
,1 as Proc
,LOS
,0 as MM
,Age
,Gender
from lib.FINAL_IPUT_1
union
select Memid
,'IPUMAT' AS Meas
,Payer
,1 as Proc
,LOS
,0 as MM
,Age
,Gender
from lib.Maternity
union
select Memid
, 'IPUS' AS Meas
,Payer
,1 as Proc
,LOS
,0 as MM
,Age
,Gender
from lib.Surgery
union
select Memid
,'IPUM' AS Meas
,Payer
,1 as Proc
,LOS
,0 as MM
,Age
,Gender
from lib.Medicine;
quit;

/* sorted only for a deterministic listing; lib.result itself matches the
   author's UNION exactly, with no ORDER BY added to the query */
proc sort data=lib.result out=lib.result_sorted; by memid meas; run;
proc print data=lib.result_sorted; run;
