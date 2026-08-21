/* Adapted from PrabhaGMU/SAS-code-sample_Hedis-measure, MeasureCode.sas
   (Age block, lines 61-65; Step 1-1 "Inpatient Stay Visits" join, lines 144-155).

   This is the HEDIS IPU (Inpatient Utilization) measure's Step 1 logic described in the
   repo's README: "Identify all acute inpatient discharges ... Identify all acute and
   nonacute inpatient stays (Inpatient Stay Value Set)." The original file could not be
   run byte-for-byte -- it carries systematic copy/paste corruption throughout (curly
   quotes, dropped underscores, l/1/I confusion: e.g. "&iib." for "&lib.", "Memld" for
   "Memid", a missing "=" before a literal). Those are repaired here; every table name,
   column name, join condition and filter predicate below is the author's own, unchanged
   in substance. member_gm/visit/my_vsd are mock data shaped to the columns the original
   query reads. */

libname lib "%sysfunc(pathname(work))";

/* member_gm: source of memid/gender/dob (line 64 of MeasureCode.sas) */
data lib.member_gm;
  length memid $10 gender $1;
  input memid $ gender $ dob :date9.;
  format dob date9.;
  datalines;
M0001 F 15MAR1985
M0002 M 02JUL1990
M0003 F 21NOV1978
M0004 M 09JAN2001
M0005 F 30AUG1965
;
run;

/* visit: claim-line level inpatient visit records (line 150) */
data lib.visit;
  length memid $10 rev $4 hcfapos $2 suppdata $1 claimstatus $1 billtype $4 diag_i_1 $7;
  input memid $ record_id rev $ hcfapos $ suppdata $ claimstatus $ date_disch :date9. billtype $ diag_i_1 $;
  format date_disch date9.;
  datalines;
M0001 1 0120 11 N 1 15JUN2019 111 Z380
M0002 2 0120 11 N 1 22JUL2019 111 F320
M0003 3 0120 81 N 1 03AUG2019 111 J189
M0004 4 0120 11 Y 1 11SEP2019 111 M545
M0005 5 0450 11 N 1 19OCT2019 851 R101
M0001 6 0120 11 N 0 02DEC2019 111 K358
M0002 7 0120 11 N 1 14FEB2018 111 J449
;
run;

/* my_vsd: HEDIS value-set crosswalk (rev/billtype code -> value set name), see line 56-58 */
data lib.my_vsd;
  length value_set_name $30 code_system $10 code $4;
  input value_set_name $ code_system $ code $;
  datalines;
INPATIENT_STAY UBREV 0120
INPATIENT_STAY UBTOB 111
NONACUTE_INPATIENT_STAY UBTOB 851
;
value_set_name = translate(value_set_name, ' ', '_');
run;

/**Age**/
/* &iib. -> &lib. corrected (original repo has "&iib..member_gm", a typo for &lib.) */
proc sql;
create table lib.memage as select memid, gender, dob from lib.member_gm;
quit;

/*Step 1-1*/
/*Inpatient Stay Visits*/

proc sql;
create table lib.Step11 as
SELECT v.*, c.VALUE_SET_NAME AS visit_type
FROM lib.visit v
INNER JOIN lib.my_vsd c
ON (v.rev = c.code AND c.code_system = 'UBREV') AND c.VALUE_SET_NAME = 'INPATIENT STAY'
WHERE hcfapos NOT IN ('81') AND suppdata = 'N' AND claimstatus='1' AND year(v.date_disch) =2019;
QUIT;

proc print data=lib.memage; run;
proc print data=lib.Step11; run;
