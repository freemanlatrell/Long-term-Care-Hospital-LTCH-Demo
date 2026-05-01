      ****************************************************
      * LTCH PPS VALIDATION ERROR DETAIL COPYBOOK        *
      * LTVLERR.CPY                                      *
      *                                                  *
      * PURPOSE: Provides detailed validation error     *
      *          information for LTCH PPS payment       *
      *          calculation failures                   *
      *                                                  *
      * USAGE: Include in Working Storage Section of    *
      *        LTCAL programs and LTDRV212              *
      *        Add to Linkage Section for parameter     *
      *        passing between programs                 *
      *                                                  *
      * CREATED: 2026-05-01                             *
      * JIRA: WCA4Z-35843                               *
      * AUTHOR: IBM Bob Premium Package for Z           *
      *                                                  *
      * REVISION HISTORY:                               *
      * 2026-05-01 - Initial creation                   *
      *                                                  *
      ****************************************************
      *
      * VALIDATION ERROR DETAIL STRUCTURE
      * Captures detailed information about validation failures
      * Supports up to 10 error entries per program execution
      *
       01  VALIDATION-ERROR-DETAIL.
           05  VLD-ERROR-COUNT           PIC 9(03) VALUE 0.
           05  VLD-ERROR-ENTRY OCCURS 10 TIMES.
               10  VLD-ERROR-CODE        PIC 9(02).
               10  VLD-ERROR-FIELD       PIC X(30).
               10  VLD-ERROR-EXPECTED    PIC X(50).
               10  VLD-ERROR-ACTUAL      PIC X(50).
               10  VLD-ERROR-LOCATION    PIC X(30).
      *
      ****************************************************
      * FIELD NAME CONSTANTS                             *
      * Standard field names for common validation points*
      ****************************************************
      *
       01  VLD-FIELD-NAMES.
      *    PROVIDER-RELATED FIELDS
           05  VLD-FLD-PROV-RATE         PIC X(30) VALUE
               'PROVIDER-SPECIFIC-RATE'.
           05  VLD-FLD-PROV-TERM         PIC X(30) VALUE
               'PROVIDER-TERMINATION-FLAG'.
           05  VLD-FLD-PROV-FY-BEGIN     PIC X(30) VALUE
               'PROVIDER-FY-BEGIN-DATE'.
      *    WAGE INDEX FIELDS
           05  VLD-FLD-WAGE-INDEX        PIC X(30) VALUE
               'WAGE-INDEX'.
           05  VLD-FLD-MSA               PIC X(30) VALUE
               'MSA-CODE'.
           05  VLD-FLD-WAIVER-STATE      PIC X(30) VALUE
               'WAIVER-STATE-INDICATOR'.
      *    DRG-RELATED FIELDS
           05  VLD-FLD-DRG-CODE          PIC X(30) VALUE
               'DRG-CODE'.
           05  VLD-FLD-DRG-WEIGHT        PIC X(30) VALUE
               'DRG-RELATIVE-WEIGHT'.
           05  VLD-FLD-DRG-ALOS          PIC X(30) VALUE
               'DRG-AVERAGE-LOS'.
      *    DATE FIELDS
           05  VLD-FLD-DISCHARGE-DATE    PIC X(30) VALUE
               'DISCHARGE-DATE'.
           05  VLD-FLD-EFFECTIVE-DATE    PIC X(30) VALUE
               'EFFECTIVE-DATE'.
           05  VLD-FLD-PPS-EFF-DATE      PIC X(30) VALUE
               'PPS-EFFECTIVE-DATE'.
      *    LENGTH OF STAY FIELDS
           05  VLD-FLD-LOS               PIC X(30) VALUE
               'LENGTH-OF-STAY'.
           05  VLD-FLD-COVERED-DAYS      PIC X(30) VALUE
               'COVERED-DAYS'.
           05  VLD-FLD-LIFETIME-DAYS     PIC X(30) VALUE
               'LIFETIME-RESERVE-DAYS'.
      *    CHARGE FIELDS
           05  VLD-FLD-TOTAL-CHARGES     PIC X(30) VALUE
               'TOTAL-COVERED-CHARGES'.
           05  VLD-FLD-CCR               PIC X(30) VALUE
               'COST-TO-CHARGE-RATIO'.
           05  VLD-FLD-OPERATING-CCR     PIC X(30) VALUE
               'OPERATING-CCR'.
      *    BLEND INDICATOR
           05  VLD-FLD-BLEND-IND         PIC X(30) VALUE
               'BLEND-INDICATOR'.
      *    OUTLIER FIELDS
           05  VLD-FLD-OUTLIER-CALC      PIC X(30) VALUE
               'OUTLIER-CALCULATION'.
      *
      ****************************************************
      * EXPECTED VALUE CONSTANTS                         *
      * Standard expected value descriptions             *
      ****************************************************
      *
       01  VLD-EXPECTED-VALUES.
           05  VLD-EXP-NUMERIC           PIC X(50) VALUE
               'NUMERIC VALUE'.
           05  VLD-EXP-POSITIVE          PIC X(50) VALUE
               'POSITIVE NUMERIC VALUE'.
           05  VLD-EXP-VALID-DATE        PIC X(50) VALUE
               'VALID DATE (YYYYMMDD)'.
           05  VLD-EXP-FOUND-IN-TABLE    PIC X(50) VALUE
               'FOUND IN REFERENCE TABLE'.
           05  VLD-EXP-NOT-TERMINATED    PIC X(50) VALUE
               'PROVIDER NOT TERMINATED'.
           05  VLD-EXP-NOT-WAIVER        PIC X(50) VALUE
               'NOT A WAIVER STATE'.
           05  VLD-EXP-AFTER-EFFECTIVE   PIC X(50) VALUE
               'ON OR AFTER EFFECTIVE DATE'.
           05  VLD-EXP-VALID-RANGE       PIC X(50) VALUE
               'WITHIN VALID RANGE'.
           05  VLD-EXP-BLEND-Y-OR-N      PIC X(50) VALUE
               'Y OR N'.
           05  VLD-EXP-GREATER-ZERO      PIC X(50) VALUE
               'GREATER THAN ZERO'.
      *
      ****************************************************
      * ERROR CODE DESCRIPTIONS                          *
      * Reference for all validation error codes         *
      ****************************************************
      *
       01  VLD-ERROR-DESCRIPTIONS.
           05  VLD-ERR-50-DESC           PIC X(50) VALUE
               'PROVIDER SPECIFIC RATE NOT NUMERIC'.
           05  VLD-ERR-51-DESC           PIC X(50) VALUE
               'PROVIDER RECORD TERMINATED'.
           05  VLD-ERR-52-DESC           PIC X(50) VALUE
               'INVALID WAGE INDEX'.
           05  VLD-ERR-53-DESC           PIC X(50) VALUE
               'WAIVER STATE'.
           05  VLD-ERR-54-DESC           PIC X(50) VALUE
               'DRG NOT FOUND IN TABLE'.
           05  VLD-ERR-55-DESC           PIC X(50) VALUE
               'DISCHARGE DATE BEFORE EFFECTIVE DATE'.
           05  VLD-ERR-56-DESC           PIC X(50) VALUE
               'INVALID LENGTH OF STAY'.
           05  VLD-ERR-58-DESC           PIC X(50) VALUE
               'TOTAL COVERED CHARGES NOT NUMERIC'.
           05  VLD-ERR-61-DESC           PIC X(50) VALUE
               'LIFETIME RESERVE DAYS NOT NUMERIC'.
           05  VLD-ERR-62-DESC           PIC X(50) VALUE
               'INVALID NUMBER OF COVERED DAYS'.
           05  VLD-ERR-65-DESC           PIC X(50) VALUE
               'OPERATING CCR NOT NUMERIC'.
           05  VLD-ERR-67-DESC           PIC X(50) VALUE
               'COST OUTLIER CALCULATION ERROR'.
           05  VLD-ERR-72-DESC           PIC X(50) VALUE
               'INVALID BLEND INDICATOR'.
           05  VLD-ERR-74-DESC           PIC X(50) VALUE
               'PROVIDER FY BEGIN DATE INVALID'.
           05  VLD-ERR-98-DESC           PIC X(50) VALUE
               'DISCHARGE DATE BEFORE PPS EFFECTIVE'.
      *
      ****************************************************
      * USAGE INSTRUCTIONS                               *
      ****************************************************
      *
      * 1. INITIALIZATION
      *    In calling program (LTDRV212):
      *    PERFORM INIT-VALIDATION-ERRORS
      *
      * 2. PARAMETER PASSING
      *    Add VALIDATION-ERROR-DETAIL to CALL statements:
      *    CALL 'LTCAL032' USING PPS-DATA-ALL
      *                          VALIDATION-ERROR-DETAIL
      *
      * 3. LOGGING ERRORS (in LTCAL programs)
      *    When validation fails:
      *    PERFORM LOG-VALIDATION-ERROR
      *        USING error-code
      *              field-name
      *              expected-value
      *              actual-value
      *              paragraph-name
      *
      * 4. CHECKING FOR ERRORS
      *    After CALL returns:
      *    IF VLD-ERROR-COUNT > 0
      *        PERFORM PROCESS-VALIDATION-ERRORS
      *    END-IF
      *
      * 5. OVERFLOW PROTECTION
      *    LOG-VALIDATION-ERROR paragraph should check:
      *    IF VLD-ERROR-COUNT < 10
      *        [log the error]
      *    END-IF
      *
      ****************************************************
      * MEMORY FOOTPRINT                                 *
      ****************************************************
      *
      * VLD-ERROR-COUNT:        3 bytes
      * VLD-ERROR-ENTRY (10):   1,640 bytes
      *   - VLD-ERROR-CODE:     2 bytes x 10 = 20 bytes
      *   - VLD-ERROR-FIELD:    30 bytes x 10 = 300 bytes
      *   - VLD-ERROR-EXPECTED: 50 bytes x 10 = 500 bytes
      *   - VLD-ERROR-ACTUAL:   50 bytes x 10 = 500 bytes
      *   - VLD-ERROR-LOCATION: 30 bytes x 10 = 300 bytes
      *
      * TOTAL STRUCTURE SIZE:   1,643 bytes
      *
      * FIELD NAME CONSTANTS:   ~450 bytes
      * EXPECTED VALUES:        ~500 bytes
      * ERROR DESCRIPTIONS:     ~750 bytes
      *
      * TOTAL COPYBOOK MEMORY:  ~3,343 bytes
      *
      ****************************************************
      * END OF LTVLERR.CPY                               *
      ****************************************************

