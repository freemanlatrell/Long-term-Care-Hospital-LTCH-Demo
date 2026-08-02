       IDENTIFICATION DIVISION.
       PROGRAM-ID. RUNPRICE.
      *AUTHOR. CURSOR DEV-ENV HARNESS.
      *REMARKS.
      *    STANDALONE TEST HARNESS (NOT PART OF THE CMS PRICER).
      *    BUILDS ONE IN-MEMORY LTCH CLAIM AND CALLS THE FY2021
      *    CALCULATOR (LTCAL212) DIRECTLY, THEN DISPLAYS THE
      *    RETURN CODE AND PAYMENT RESULTS.  USED ONLY TO PROVE
      *    THE GNUCOBOL DEV ENVIRONMENT CAN COMPILE AND RUN THE
      *    PRICER MODULES END TO END.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.

       01  LTCAL212                     PIC X(08) VALUE 'LTCAL212'.

       01  ED-AMT                       PIC $$,$$$,$$9.99.
       01  ED-CHG                       PIC $$,$$$,$$9.99.
       01  ED-WI                        PIC Z9.9999.
       01  ED-WT                        PIC 9.9999.
       01  ED-ALOS                      PIC Z9.9.

      *---------------------------------------------------------------
      *    LINKAGE RECORD LAYOUTS (COPIED FROM LTCAL212 SO THE CALL
      *    INTERFACE MATCHES EXACTLY).
      *---------------------------------------------------------------
       01  BILL-NEW-DATA.
           10  B-NPI10.
               15  B-NPI8               PIC X(08).
               15  B-NPI-FILLER         PIC X(02).
           10  B-PROVIDER-NO            PIC X(06).
           10  B-PATIENT-STATUS         PIC X(02).
           10  B-DRG-CODE               PIC 9(03).
           10  B-LOS                    PIC 9(03).
           10  B-COV-DAYS               PIC 9(03).
           10  B-LTR-DAYS               PIC 9(02).
           10  B-CST-RPT-DAYS           PIC 9(03).
           10  B-DISCHARGE-DATE.
               15  B-DISCHG-CC          PIC 9(02).
               15  B-DISCHG-YY          PIC 9(02).
               15  B-DISCHG-MM          PIC 9(02).
               15  B-DISCHG-DD          PIC 9(02).
           10  B-COV-CHARGES            PIC 9(07)V9(02).
           10  B-SPEC-PAY-IND           PIC X(01).
           05  B-REVIEW-CODE            PIC 9(02).
           05  B-DIAGNOSIS-CODE-TABLE.
               10  B-DIAGNOSIS-CODE     PIC X(07) OCCURS 25 TIMES.
           05  B-PROCEDURE-CODE-TABLE.
               10  B-PROCEDURE-CODE     PIC X(07) OCCURS 25 TIMES.
           05  B-LTCH-DPP-INDICATOR-SW  PIC X.
           05  FILLER                   PIC X(19).

       01  PPS-DATA-ALL.
           05  PPS-RTC.
               10  PPS-RTC-1                 PIC X.
               10  PPS-RTC-2                 PIC X.
           05  PPS-CHRG-THRESHOLD            PIC 9(07)V9(02).
           05  PPS-DATA.
               10  PPS-MSA                   PIC X(04).
               10  PPS-WAGE-INDEX            PIC 9(02)V9(04).
               10  PPS-AVG-LOS               PIC 9(02)V9(01).
               10  PPS-RELATIVE-WGT          PIC 9(01)V9(04).
               10  PPS-OUTLIER-PAY-AMT       PIC 9(07)V9(02).
               10  PPS-LOS                   PIC 9(03).
               10  PPS-DRG-ADJ-PAY-AMT       PIC 9(07)V9(02).
               10  PPS-FED-PAY-AMT           PIC 9(07)V9(02).
               10  PPS-FINAL-PAY-AMT         PIC 9(07)V9(02).
               10  PPS-FAC-COSTS             PIC 9(07)V9(02).
               10  PPS-NEW-FAC-SPEC-RATE     PIC 9(07)V9(02).
               10  PPS-OUTLIER-THRESHOLD     PIC 9(07)V9(02).
               10  PPS-SUBM-DRG-CODE         PIC X(03).
               10  PPS-CALC-VERS-CD          PIC X(05).
               10  PPS-REG-DAYS-USED         PIC 9(03).
               10  PPS-LTR-DAYS-USED         PIC 9(03).
               10  PPS-BLEND-YEAR            PIC 9(01).
               10  PPS-COLA                  PIC 9(01)V9(03).
               10  FILLER                    PIC X(04).
           05  PPS-OTHER-DATA.
               10  PPS-NAT-LABOR-PCT         PIC 9(01)V9(05).
               10  PPS-NAT-NONLABOR-PCT      PIC 9(01)V9(05).
               10  PPS-STD-FED-RATE          PIC 9(05)V9(02).
               10  PPS-BDGT-NEUT-RATE        PIC 9(01)V9(03).
               10  PPS-IPTHRESH              PIC 9(03)V9(01).
               10  PPS-LTCH-DPP-ADJ-AMT      PIC S9(09)V99.
               10  FILLER                    PIC X(05).
           05  PPS-PC-DATA.
               10  PPS-COT-IND               PIC X(01).
               10  H-PC-IND                  PIC X(02).
               10  FILLER                    PIC X(18).

       01  PPS-CBSA                          PIC X(05).

       01  PPS-PAYMENT-DATA.
           05  PPS-SITE-NEUTRAL-COST-PMT     PIC  9(07)V99.
           05  PPS-SITE-NEUTRAL-IPPS-PMT     PIC  9(07)V99.
           05  PPS-STANDARD-FULL-PMT         PIC  9(07)V99.
           05  PPS-STANDARD-SSO-PMT          PIC  9(07)V99.

       01  PRICER-OPT-VERS-SW.
           05  PRICER-OPTION-SW          PIC X(01).
           05  PPS-VERSIONS.
               10  PPDRV-VERSION         PIC X(05).

       01  PROV-NEW-HOLD.
           02  PROV-NEWREC-HOLD1.
               05  P-NEW-NPI10.
                   10  P-NEW-NPI8             PIC X(08).
                   10  P-NEW-NPI-FILLER       PIC X(02).
               05  P-NEW-PROVIDER-NO.
                   10  P-NEW-STATE            PIC 9(02).
                   10  FILLER                 PIC X(04).
               05  P-NEW-DATE-DATA.
                   10  P-NEW-EFF-DATE         PIC 9(08).
                   10  P-NEW-FY-BEGIN-DATE    PIC 9(08).
                   10  P-NEW-REPORT-DATE      PIC 9(08).
                   10  P-NEW-TERMINATION-DATE PIC 9(08).
               05  P-NEW-WAIVER-CODE          PIC X(01).
               05  P-NEW-INTER-NO             PIC 9(05).
               05  P-NEW-PROVIDER-TYPE        PIC X(02).
               05  P-NEW-CURRENT-CENSUS-DIV   PIC 9(01).
               05  P-NEW-MSA-DATA.
                   10  P-NEW-CHG-CODE-INDEX       PIC X.
                   10  P-NEW-GEO-LOC-MSAX         PIC X(04).
                   10  P-NEW-WAGE-INDEX-LOC-MSA   PIC X(04).
                   10  P-NEW-STAND-AMT-LOC-MSA    PIC X(04).
               05  P-NEW-SOL-COM-DEP-HOSP-YR PIC XX.
               05  P-NEW-LUGAR                    PIC X.
               05  P-NEW-TEMP-RELIEF-IND          PIC X.
               05  P-NEW-FED-PPS-BLEND-IND        PIC X.
               05  P-NEW-STATE-CODE               PIC 9(02).
               05  FILLER                         PIC X(03).
           02  PROV-NEWREC-HOLD2.
               05  P-NEW-VARIABLES.
                   10  P-NEW-FAC-SPEC-RATE     PIC  9(05)V9(02).
                   10  P-NEW-COLA              PIC  9(01)V9(03).
                   10  P-NEW-INTERN-RATIO      PIC  9(01)V9(04).
                   10  P-NEW-BED-SIZE          PIC  9(05).
                   10  P-NEW-OPER-CSTCHG-RATIO PIC  9(01)V9(03).
                   10  P-NEW-CMI               PIC  9(01)V9(04).
                   10  P-NEW-SSI-RATIO         PIC  V9(04).
                   10  P-NEW-MEDICAID-RATIO    PIC  V9(04).
                   10  P-NEW-PPS-BLEND-YR-IND  PIC  9(01).
                   10  P-NEW-PRUF-UPDTE-FACTOR PIC  9(01)V9(05).
                   10  P-NEW-DSH-PERCENT       PIC  V9(04).
                   10  P-NEW-FYE-DATE          PIC  X(08).
               05  P-NEW-SPECIAL-PAY-IND         PIC X(01).
               05  P-NEW-HOSP-QUAL-IND           PIC X(01).
               05  P-NEW-GEO-LOC-CBSAX           PIC X(05).
               05  FILLER                        PIC X(10).
               05  P-NEW-SPECIAL-WAGE-INDEX      PIC 9(02)V9(04).
           02  PROV-NEWREC-HOLD3.
               05  P-NEW-PASS-AMT-DATA.
                   10  P-NEW-PASS-AMT-CAPITAL    PIC 9(04)V99.
                   10  P-NEW-PASS-AMT-DIR-MED-ED PIC 9(04)V99.
                   10  P-NEW-PASS-AMT-ORGAN-ACQ  PIC 9(04)V99.
                   10  P-NEW-PASS-AMT-PLUS-MISC  PIC 9(04)V99.
               05  P-NEW-CAPI-DATA.
                   15  P-NEW-CAPI-PPS-PAY-CODE   PIC X.
                   15  P-NEW-CAPI-HOSP-SPEC-RATE PIC 9(04)V99.
                   15  P-NEW-CAPI-OLD-HARM-RATE  PIC 9(04)V99.
                   15  P-NEW-CAPI-NEW-HARM-RATIO PIC 9(01)V9999.
                   15  P-NEW-CAPI-CSTCHG-RATIO   PIC 9V999.
                   15  P-NEW-CAPI-NEW-HOSP       PIC X.
                   15  P-NEW-CAPI-IME            PIC 9V9999.
                   15  P-NEW-CAPI-EXCEPTIONS     PIC 9(04)V99.
                   15  P-VAL-BASED-PURCH-SCORE   PIC 9V999.
               05  P-SUPP-WI-IND                 PIC X.
               05  P-SUPP-WI                     PIC 9(02)V9(04).
               05  FILLER                        PIC X(11).

       01  WAGE-NEW-INDEX-RECORD.
           05  W-CBSA                        PIC X(5).
           05  W-EFF-DATE                    PIC X(8).
           05  W-WAGE-INDEX1                 PIC S9(02)V9(04).
           05  W-WAGE-INDEX2                 PIC S9(02)V9(04).
           05  W-WAGE-INDEX3                 PIC S9(02)V9(04).

       01  WAGE-NEW-IPPS-INDEX-RECORD.
           05  W-CBSA-IPPS.
               10 CBSA-IPPS-123              PIC X(3).
               10 CBSA-IPPS-45               PIC X(2).
           05  W-CBSA-IPPS-SIZE              PIC X.
           05  W-CBSA-IPPS-EFF-DATE          PIC X(8).
           05  FILLER                        PIC X.
           05  W-IPPS-WAGE-INDEX             PIC S9(02)V9(04).
           05  W-IPPS-PR-WAGE-INDEX          PIC S9(02)V9(04).

       PROCEDURE DIVISION.
       0000-MAIN.
           PERFORM 0100-BUILD-CLAIM.
           DISPLAY '=================================================='.
           DISPLAY ' CMS LTCH PPS PRICER - FY2021 (LTCAL212) TEST RUN'.
           DISPLAY '=================================================='.
           DISPLAY ' INPUT CLAIM:'.
           DISPLAY '   PROVIDER NO   : ' B-PROVIDER-NO.
           DISPLAY '   DRG CODE      : ' B-DRG-CODE.
           DISPLAY '   LENGTH OF STAY: ' B-LOS.
           DISPLAY '   COVERED DAYS  : ' B-COV-DAYS.
           DISPLAY '   DISCHARGE DATE: ' B-DISCHARGE-DATE.
           MOVE B-COV-CHARGES TO ED-CHG.
           DISPLAY '   COVERED CHARGE: ' ED-CHG.
           DISPLAY '--------------------------------------------------'.

           CALL LTCAL212 USING BILL-NEW-DATA
                               PPS-DATA-ALL
                               PPS-CBSA
                               PPS-PAYMENT-DATA
                               PRICER-OPT-VERS-SW
                               PROV-NEW-HOLD
                               WAGE-NEW-INDEX-RECORD
                               WAGE-NEW-IPPS-INDEX-RECORD.

           DISPLAY ' PRICER RESULTS:'.
           DISPLAY '   RETURN CODE (PPS-RTC) : ' PPS-RTC
                   '  (00 = NORMAL DRG PAYMENT, NO OUTLIER)'.
           DISPLAY '   CALC VERSION          : ' PPS-CALC-VERS-CD.
           MOVE PPS-WAGE-INDEX      TO ED-WI.
           DISPLAY '   WAGE INDEX            : ' ED-WI.
           MOVE PPS-RELATIVE-WGT    TO ED-WT.
           DISPLAY '   RELATIVE WEIGHT       : ' ED-WT.
           MOVE PPS-AVG-LOS         TO ED-ALOS.
           DISPLAY '   AVG LOS (DRG)         : ' ED-ALOS.
           MOVE PPS-FED-PAY-AMT     TO ED-AMT.
           DISPLAY '   FEDERAL PAY AMOUNT    : ' ED-AMT.
           MOVE PPS-DRG-ADJ-PAY-AMT TO ED-AMT.
           DISPLAY '   DRG ADJUSTED PAY AMT  : ' ED-AMT.
           MOVE PPS-OUTLIER-PAY-AMT TO ED-AMT.
           DISPLAY '   OUTLIER PAY AMOUNT    : ' ED-AMT.
           MOVE PPS-FAC-COSTS       TO ED-AMT.
           DISPLAY '   FACILITY COSTS        : ' ED-AMT.
           MOVE PPS-OUTLIER-THRESHOLD TO ED-AMT.
           DISPLAY '   OUTLIER THRESHOLD     : ' ED-AMT.
           MOVE PPS-FINAL-PAY-AMT   TO ED-AMT.
           DISPLAY '   FINAL PAYMENT AMOUNT  : ' ED-AMT.
           DISPLAY '=================================================='.
           STOP RUN.

       0100-BUILD-CLAIM.
           INITIALIZE BILL-NEW-DATA.
           INITIALIZE PPS-DATA-ALL.
           INITIALIZE PPS-CBSA.
           INITIALIZE PPS-PAYMENT-DATA.
           INITIALIZE PRICER-OPT-VERS-SW.
           INITIALIZE PROV-NEW-HOLD.
           INITIALIZE WAGE-NEW-INDEX-RECORD.
           INITIALIZE WAGE-NEW-IPPS-INDEX-RECORD.

      *    ---- BILL / CLAIM ----
           MOVE '12345678'      TO B-NPI8.
           MOVE '012345'        TO B-PROVIDER-NO.
           MOVE '01'            TO B-PATIENT-STATUS.
           MOVE 004             TO B-DRG-CODE.
           MOVE 045             TO B-LOS.
           MOVE 045             TO B-COV-DAYS.
           MOVE 00              TO B-LTR-DAYS.
           MOVE 045             TO B-CST-RPT-DAYS.
           MOVE 20201115        TO B-DISCHARGE-DATE.
           MOVE 200000.00       TO B-COV-CHARGES.
           MOVE ' '             TO B-SPEC-PAY-IND.
           MOVE 00              TO B-REVIEW-CODE.
           MOVE 'N'             TO B-LTCH-DPP-INDICATOR-SW.

      *    ---- PROVIDER SPECIFIC FILE (PSF) ----
           MOVE 10              TO P-NEW-STATE.
           MOVE 10              TO P-NEW-STATE-CODE.
           MOVE 20180101        TO P-NEW-EFF-DATE.
           MOVE 20201001        TO P-NEW-FY-BEGIN-DATE.
           MOVE 20180101        TO P-NEW-REPORT-DATE.
           MOVE 00000000        TO P-NEW-TERMINATION-DATE.
           MOVE 'N'             TO P-NEW-WAIVER-CODE.
           MOVE 1.000           TO P-NEW-COLA.
           MOVE 0.500           TO P-NEW-OPER-CSTCHG-RATIO.
           MOVE 00000.00        TO P-NEW-FAC-SPEC-RATE.
           MOVE '1'             TO P-NEW-HOSP-QUAL-IND.
           MOVE '5'             TO P-NEW-FED-PPS-BLEND-IND.
           MOVE '99999'         TO P-NEW-GEO-LOC-CBSAX.

      *    ---- LTCH WAGE INDEX RECORD ----
           MOVE '99999'         TO W-CBSA.
           MOVE '20201001'      TO W-EFF-DATE.
           MOVE 1.0000          TO W-WAGE-INDEX1.
           MOVE 1.0000          TO W-WAGE-INDEX2.
           MOVE 1.0000          TO W-WAGE-INDEX3.

      *    ---- IPPS WAGE INDEX RECORD ----
           MOVE '99999'         TO W-CBSA-IPPS.
           MOVE 'O'             TO W-CBSA-IPPS-SIZE.
           MOVE '20201001'      TO W-CBSA-IPPS-EFF-DATE.
           MOVE 1.0000          TO W-IPPS-WAGE-INDEX.
           MOVE 1.0000          TO W-IPPS-PR-WAGE-INDEX.

           MOVE ' '             TO PRICER-OPTION-SW.
