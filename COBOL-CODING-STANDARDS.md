# COBOL Coding Standards
## Long-Term Care Hospital (LTCH) Medicare Payment System

**Version:** 1.0  
**Last Updated:** 2026-04-17  
**Applicable To:** LTCH PPS Pricer Programs

---

## Table of Contents

1. [Introduction](#introduction)
2. [Program Structure](#program-structure)
3. [Naming Conventions](#naming-conventions)
4. [Data Division Standards](#data-division-standards)
5. [Procedure Division Standards](#procedure-division-standards)
6. [Documentation Standards](#documentation-standards)
7. [Version Control](#version-control)
8. [Error Handling](#error-handling)
9. [Performance Guidelines](#performance-guidelines)
10. [Code Examples](#code-examples)

---

## 1. Introduction

### 1.1 Purpose
This document establishes coding standards for COBOL programs in the Long-Term Care Hospital (LTCH) Prospective Payment System (PPS). These standards ensure consistency, maintainability, and compliance with Medicare payment calculation requirements.

### 1.2 Scope
These standards apply to all COBOL programs, copybooks, and related files in the LTCH PPS pricer system, including:
- Driver programs (LTDRV***, LTMGR***)
- Calculator programs (LTCAL***)
- Open/Interface programs (LTOPN***)
- Copybooks (*.cpy)

### 1.3 Compliance
All new code MUST follow these standards. Existing code SHOULD be updated to comply during maintenance activities.

---

## 2. Program Structure

### 2.1 Standard Program Organization

All COBOL programs MUST follow this structure:

```cobol
IDENTIFICATION DIVISION.
PROGRAM-ID.         [PROGRAM-NAME].
*AUTHOR.            CMS
*REMARKS.           [Brief description]
DATE-COMPILED.

ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER.    IBM-370.
OBJECT-COMPUTER.    IBM-370.
INPUT-OUTPUT SECTION.
FILE-CONTROL.

DATA DIVISION.
FILE SECTION.
WORKING-STORAGE SECTION.
LINKAGE SECTION.

PROCEDURE DIVISION [USING clause if applicable].
```

### 2.2 Program Types

#### 2.2.1 Driver Programs (LTDRV***, LTMGR***)
- **Purpose:** Main control programs that read input files and call calculation modules
- **Naming:** LT[DRV|MGR][version]
- **Structure:** 
  - File I/O operations
  - Main processing loop
  - Call to LTOPN*** programs
  - Report generation

#### 2.2.2 Calculator Programs (LTCAL***)
- **Purpose:** Perform payment calculations based on fiscal year rules
- **Naming:** LTCAL[version]
- **Structure:**
  - Initialization routines
  - Edit/validation routines
  - Payment calculation routines
  - Outlier calculation routines
  - Blend calculation routines

#### 2.2.3 Interface Programs (LTOPN***)
- **Purpose:** Interface layer between driver and calculator programs
- **Naming:** LTOPN[version]
- **Structure:**
  - Parameter validation
  - Table loading (DRG, wage index)
  - Call to LTCAL*** programs
  - Result formatting

### 2.3 Section Naming Standards

Sections MUST be numbered in increments of 100:

```cobol
0000-MAINLINE-CONTROL.
0100-INITIAL-ROUTINE.
1000-EDIT-THE-BILL-INFO.
2000-ASSEMBLE-PPS-VARIABLES.
3000-CALC-PAYMENT.
7000-CALC-OUTLIER.
8000-BLEND.
9000-MOVE-RESULTS.
```

Each section MUST have a corresponding EXIT paragraph:

```cobol
1000-EDIT-THE-BILL-INFO.
    [processing logic]
1000-EXIT.
    EXIT.
```

---

## 3. Naming Conventions

### 3.1 Variable Prefix Standards

All variables MUST use standardized prefixes to indicate their purpose and scope:

| Prefix | Full Name | Usage | Example |
|--------|-----------|-------|---------|
| `H-` | Hold/Working Storage | Temporary calculation variables | `H-LOS`, `H-SSOT`, `H-BLEND-FAC` |
| `B-` | Bill Data | Input bill record fields | `B-PROVIDER-NO`, `B-DISCHARGE-DATE` |
| `P-NEW-` | Provider Specific File | Provider record fields | `P-NEW-FAC-SPEC-RATE`, `P-NEW-COLA` |
| `W-` | Wage Index | Wage index record fields | `W-MSA`, `W-WAGE-INDEX1` |
| `PPS-` | Prospective Payment System | Output/result fields | `PPS-RTC`, `PPS-FINAL-PAY-AMT` |
| `WS-` | Working Storage Flag | Control flags and switches | `WS-PRIMARY-PMT-TYPE` |
| `WWM-` | Working Wage/MSA | Table entry fields | `WWM-DRG`, `WWM-RELWT`, `WWM-ALOS` |

### 3.2 Program Naming Convention

Programs MUST follow this naming pattern:

```
LT[TYPE][VERSION]
```

Where:
- `LT` = Long-Term Care Hospital prefix
- `TYPE` = Program type (DRV, MGR, CAL, OPN)
- `VERSION` = Version number (032, 212, etc.)

Examples:
- `LTCAL032` - Calculator version 03.2
- `LTDRV212` - Driver version 21.2
- `LTOPN212` - Open/Interface version 21.2

### 3.3 Copybook Naming Convention

Copybooks MUST follow this naming pattern:

```
[PREFIX][TYPE][VERSION].cpy
```

Examples:
- `LTDRG210.cpy` - LTCH DRG table version 210
- `IPDRG080.cpy` - IPPS DRG table version 080
- `IRFBN091.cpy` - IPPS Rural Floor Budget Neutrality table

### 3.4 Field Naming Standards

#### 3.4.1 Date Fields
Date fields MUST use this structure:
```cobol
05  B-DISCHARGE-DATE.
    10  B-DISCHG-CC    PIC 9(02).  *> Century
    10  B-DISCHG-YY    PIC 9(02).  *> Year
    10  B-DISCHG-MM    PIC 9(02).  *> Month
    10  B-DISCHG-DD    PIC 9(02).  *> Day
```

#### 3.4.2 Amount Fields
Monetary amounts MUST use `PIC 9(07)V9(02)` format:
```cobol
05  PPS-FINAL-PAY-AMT       PIC 9(07)V9(02).
05  PPS-OUTLIER-PAY-AMT     PIC 9(07)V9(02).
```

#### 3.4.3 Rate/Ratio Fields
Rates and ratios MUST use appropriate decimal precision:
```cobol
05  PPS-WAGE-INDEX          PIC 9(02)V9(04).
05  PPS-RELATIVE-WGT        PIC 9(01)V9(04).
05  PPS-NAT-LABOR-PCT       PIC 9(01)V9(05).
```

### 3.5 Acronym Standards

Common acronyms MUST be used consistently (see naming-conventions.json for complete list):

| Acronym | Full Name | Usage |
|---------|-----------|-------|
| RTC | Return Code | Payment status indicator |
| LOS | Length of Stay | Patient stay duration |
| DRG | Diagnosis Related Group | Patient classification |
| SSOT | Short Stay Outlier Threshold | Short stay calculation threshold |
| COLA | Cost of Living Adjustment | Geographic adjustment |
| IME | Indirect Medical Education | Teaching hospital adjustment |
| DSH | Disproportionate Share Hospital | Low-income patient adjustment |

---

## 4. Data Division Standards

### 4.1 WORKING-STORAGE SECTION

#### 4.1.1 Storage Reference
Every program MUST include a storage reference identifier:
```cobol
WORKING-STORAGE SECTION.
77  W-STORAGE-REF    PIC X(46)  VALUE
    'LTCAL032      - W O R K I N G   S T O R A G E'.
```

#### 4.1.2 Version Identifier
Every program MUST include a version identifier:
```cobol
01  CAL-VERSION      PIC X(05)  VALUE 'C03.2'.
01  PPMGR-VERSION    PIC X(05)  VALUE 'M21.2'.
```

#### 4.1.3 Program Constants
Constants MUST be defined in a dedicated section:
```cobol
01  PROGRAM-CONSTANTS.
    05  FED-FY-BEGIN-03    PIC 9(08) VALUE 20021001.
    05  FED-FY-BEGIN-04    PIC 9(08) VALUE 20031001.
    05  FED-FY-BEGIN-05    PIC 9(08) VALUE 20041001.
```

#### 4.1.4 Hold Variables
Calculation hold variables MUST be grouped:
```cobol
01  HOLD-PPS-COMPONENTS.
    05  H-LOS                   PIC 9(03).
    05  H-REG-DAYS              PIC 9(03).
    05  H-TOTAL-DAYS            PIC 9(05).
    05  H-SSOT                  PIC 9(02).
    05  H-BLEND-RTC             PIC 9(02).
    05  H-BLEND-FAC             PIC 9(01)V9(01).
    05  H-BLEND-PPS             PIC 9(01)V9(01).
    05  H-SS-PAY-AMT            PIC 9(07)V9(02).
    05  H-LABOR-PORTION         PIC 9(07)V9(06).
    05  H-NONLABOR-PORTION      PIC 9(07)V9(06).
    05  H-FIXED-LOSS-AMT        PIC 9(07)V9(02).
```

### 4.2 LINKAGE SECTION

#### 4.2.1 Parameter Order
LINKAGE SECTION parameters MUST be ordered as:
1. Bill data record
2. PPS output data
3. Optional parameters (CBSA, payment data, etc.)
4. Control switches
5. Provider record (if applicable)
6. Table data (if applicable)

```cobol
PROCEDURE DIVISION USING BILL-NEW-DATA
                         PPS-DATA-ALL
                         PPS-CBSA
                         PPS-PAYMENT-DATA
                         PRICER-OPT-VERS-SW
                         PROV-NEW-HOLD
                         WAGE-NEW-INDEX-RECORD.
```

#### 4.2.2 Return Code Documentation
Return codes MUST be fully documented in comments:
```cobol
*     ****   PPS-RTC 00-49 = HOW THE BILL WAS PAID
*             00 = NORMAL DRG PAYMENT WITHOUT OUTLIER
*             01 = NORMAL DRG PAYMENT WITH OUTLIER
*             02 = SHORT STAY PAYMENT WITHOUT OUTLIER
*             03 = SHORT STAY PAYMENT WITH OUTLIER
*     ****  PPS-RTC 50-99 = WHY THE BILL WAS NOT PAID
*             50 = PROVIDER SPECIFIC RATE NOT NUMERIC
*             51 = PROVIDER RECORD TERMINATED
*             52 = INVALID WAGE INDEX
```

### 4.3 Copybook Usage

#### 4.3.1 COPY Statement Format
COPY statements MUST be indented and documented:
```cobol
***************************************************************
*    LAYUP TABLE AREA FOR FY2003 LTC-DRG
*    EFFECTIVE DATE OF JANUARY 1, 2003
***************************************************************
COPY LTDRG031.
```

#### 4.3.2 Table Definitions
Tables MUST use OCCURS with INDEXED BY:
```cobol
01  W-DRG-TABLE REDEFINES W-DRG-FILLS.
    03  WWM-ENTRY OCCURS 754 TIMES
            ASCENDING KEY IS WWM-DRG
            INDEXED BY WWM-INDX.
        05  WWM-DRG         PIC X(3).
        05  WWM-RELWT       PIC 9(1)V9(4).
        05  WWM-ALOS        PIC 9(2)V9(1).
```

---

## 5. Procedure Division Standards

### 5.1 Main Control Flow

#### 5.1.1 Standard Mainline Pattern
```cobol
0000-MAINLINE-CONTROL.
    PERFORM 0100-INITIAL-ROUTINE
        THRU 0100-EXIT.
    PERFORM 1000-EDIT-THE-BILL-INFO
        THRU 1000-EXIT.
    IF PPS-RTC = 00
        PERFORM 1700-EDIT-DRG-CODE
            THRU 1700-EXIT.
    IF PPS-RTC = 00
        PERFORM 2000-ASSEMBLE-PPS-VARIABLES
            THRU 2000-EXIT.
    IF PPS-RTC = 00
        PERFORM 3000-CALC-PAYMENT
            THRU 3000-EXIT
        PERFORM 7000-CALC-OUTLIER
            THRU 7000-EXIT.
    IF PPS-RTC < 50
        PERFORM 8000-BLEND
            THRU 8000-EXIT.
    PERFORM 9000-MOVE-RESULTS
        THRU 9000-EXIT.
    GOBACK.
```

### 5.2 Initialization Standards

#### 5.2.1 Required Initialization
All programs MUST initialize:
- Return codes to zero
- Output data structures
- Hold variables
- Constants

```cobol
0100-INITIAL-ROUTINE.
    MOVE ZEROS TO PPS-RTC.
    INITIALIZE PPS-DATA.
    INITIALIZE PPS-OTHER-DATA.
    INITIALIZE HOLD-PPS-COMPONENTS.
    
    MOVE .72885 TO PPS-NAT-LABOR-PCT.
    MOVE .27115 TO PPS-NAT-NONLABOR-PCT.
    MOVE 34956.15 TO PPS-STD-FED-RATE.
    MOVE 24450 TO H-FIXED-LOSS-AMT.
    MOVE 0.934 TO PPS-BDGT-NEUT-RATE.

0100-EXIT.
    EXIT.
```

### 5.3 Validation Standards

#### 5.3.1 Edit Sequence
Edits MUST be performed in this order:
1. Numeric field validation
2. Date validation
3. Provider status validation
4. Charge validation
5. Days validation

```cobol
1000-EDIT-THE-BILL-INFO.
    IF (B-LOS NUMERIC) AND (B-LOS > 0)
        MOVE B-LOS TO H-LOS
    ELSE
        MOVE 56 TO PPS-RTC.
    
    IF PPS-RTC = 00
        IF P-NEW-WAIVER-STATE
            MOVE 53 TO PPS-RTC.
    
    IF PPS-RTC = 00
        IF ((B-DISCHARGE-DATE < P-NEW-EFF-DATE) OR
            (B-DISCHARGE-DATE < W-EFF-DATE))
            MOVE 55 TO PPS-RTC.
```

#### 5.3.2 Early Exit Pattern
Use early exit on error conditions:
```cobol
IF PPS-RTC = 00
    [next validation]
ELSE
    GO TO [section]-EXIT.
```

### 5.4 Calculation Standards

#### 5.4.1 COMPUTE Statement Usage
Use COMPUTE with ROUNDED for monetary calculations:
```cobol
COMPUTE PPS-FAC-COSTS ROUNDED =
    P-NEW-OPER-CSTCHG-RATIO * B-COV-CHARGES.

COMPUTE H-LABOR-PORTION ROUNDED =
    (PPS-STD-FED-RATE * PPS-NAT-LABOR-PCT) * PPS-WAGE-INDEX.

COMPUTE PPS-DRG-ADJ-PAY-AMT ROUNDED =
    (PPS-FED-PAY-AMT * PPS-RELATIVE-WGT).
```

#### 5.4.2 Calculation Sequence
Payment calculations MUST follow this sequence:
1. Calculate labor and non-labor portions
2. Calculate federal payment amount
3. Calculate DRG-adjusted payment
4. Check for short stay
5. Calculate outlier payment
6. Apply blend factors
7. Calculate final payment

### 5.5 Table Search Standards

#### 5.5.1 SEARCH ALL Usage
Use SEARCH ALL for sorted tables:
```cobol
SEARCH ALL WWM-ENTRY
    AT END
        MOVE 54 TO PPS-RTC
    WHEN WWM-DRG (WWM-INDX) = PPS-SUBM-DRG-CODE
        PERFORM 1750-FIND-VALUE
            THRU 1750-EXIT
END-SEARCH.
```

#### 5.5.2 Index Management
Always use INDEXED BY, never subscripts:
```cobol
MOVE WWM-RELWT (WWM-INDX) TO PPS-RELATIVE-WGT.
MOVE WWM-ALOS (WWM-INDX) TO PPS-AVG-LOS.
```

### 5.6 Conditional Logic Standards

#### 5.6.1 Nested IF Statements
Limit nesting to 3 levels maximum. Use EVALUATE for complex conditions:
```cobol
EVALUATE TRUE
    WHEN PPS-BLEND-YEAR = 1
        MOVE .8 TO H-BLEND-FAC
        MOVE .2 TO H-BLEND-PPS
        MOVE 4 TO H-BLEND-RTC
    WHEN PPS-BLEND-YEAR = 2
        MOVE .6 TO H-BLEND-FAC
        MOVE .4 TO H-BLEND-PPS
        MOVE 8 TO H-BLEND-RTC
    WHEN PPS-BLEND-YEAR = 3
        MOVE .4 TO H-BLEND-FAC
        MOVE .6 TO H-BLEND-PPS
        MOVE 12 TO H-BLEND-RTC
    WHEN OTHER
        MOVE 72 TO PPS-RTC
END-EVALUATE.
```

#### 5.6.2 Comparison Standards
Use explicit comparisons:
```cobol
*> GOOD
IF PPS-RTC = 00
IF B-LOS > H-SSOT
IF PPS-OUTLIER-PAY-AMT > 0

*> AVOID
IF PPS-RTC
IF B-LOS GREATER THAN H-SSOT
```

---

## 6. Documentation Standards

### 6.1 Program Header

Every program MUST include a comprehensive header:
```cobol
IDENTIFICATION DIVISION.
PROGRAM-ID.         LTCAL032.
*AUTHOR.            CMS
*REMARKS.           LONG-TERM CARE HOSPITAL PPS CALCULATOR
*                   EFFECTIVE JAN 1 2003
DATE-COMPILED.
```

### 6.2 Change Log

Every program MUST maintain a change log:
```cobol
*----------------------------------------------------
* CHANGE LOG
*----------------------------------------------------
*
* 04/22/2005 - PPS-CBSA ADDED TO ACCOMODATE THE
*              JULY 1, 2005 CHANGE FROM MSA TO CBSA
*              BASED WAGE INDICES
*
*----------------------------------------------------
*
* 05/02/2005 - ADDED PSF FIELDS - SPECIAL PAY IND &
*              SPECIAL WAGE INDEX
*
*----------------------------------------------------
```

### 6.3 Section Documentation

Each major section MUST be documented:
```cobol
***************************************************************
*    BILL DATA EDITS IF ANY FAIL SET PPS-RTC
*    AND DO NOT ATTEMPT TO PRICE.
***************************************************************
1000-EDIT-THE-BILL-INFO.
```

### 6.4 Complex Logic Documentation

Complex calculations MUST be documented:
```cobol
***************************************************************
*    IF THE LENGTH OF STAY IS LESS THAN OR EQUAL TO 5/6
*      OF THE AVG. LENGTH OF STAY THEN:
*      - CALCULATE THE SHORT-STAY COST.
*      - CALCULATE THE SHORT-STAY PAYMENT AMOUNT.
*      - PAY THE LEAST OF:
*          - SHORT STAY COST
*          - SHORT STAY PAYMENT AMOUNT
*          - DRG ADJUSTED PAYMENT AMOUNT
*      - SET RETURN CODE TO INDICATE SHORT STAY PAYMENT
***************************************************************
3400-SHORT-STAY.
```

### 6.5 Inline Comments

Use inline comments for clarification:
```cobol
COMPUTE H-SSOT = (PPS-AVG-LOS / 6) * 5.  *> 5/6 of ALOS
IF H-LOS <= H-SSOT                        *> Short stay check
    PERFORM 3400-SHORT-STAY
        THRU 3400-SHORT-STAY-EXIT.
```

---

## 7. Version Control

### 7.1 Version Numbering

Programs use a two-part version number:
- Major version: Fiscal year or significant change
- Minor version: Incremental updates

Format: `[Major].[Minor]`

Examples:
- `C03.2` = Calculator version 3.2
- `M21.2` = Manager version 21.2
- `V05.8` = Version 5.8

### 7.2 Version Identification

Every program MUST store its version:
```cobol
01  CAL-VERSION    PIC X(05)  VALUE 'C03.2'.
```

And return it in output:
```cobol
MOVE 'V03.2' TO PPS-CALC-VERS-CD.
```

### 7.3 Effective Dates

Programs MUST document their effective date:
```cobol
*REMARKS.           CMS.
*       EFFECTIVE JULY 1 2003.
```

### 7.4 Fiscal Year Constants

Define fiscal year begin dates:
```cobol
01  PROGRAM-CONSTANTS.
    05  FED-FY-BEGIN-03    PIC 9(08) VALUE 20021001.
    05  FED-FY-BEGIN-04    PIC 9(08) VALUE 20031001.
    05  FED-FY-BEGIN-05    PIC 9(08) VALUE 20041001.
```

---

## 8. Error Handling

### 8.1 Return Code Standards

#### 8.1.1 Return Code Ranges
- `00-49`: Successful payment (indicates HOW paid)
- `50-99`: Payment failure (indicates WHY not paid)

#### 8.1.2 Common Return Codes
```cobol
*> Success codes (00-49)
00 = NORMAL DRG PAYMENT WITHOUT OUTLIER
01 = NORMAL DRG PAYMENT WITH OUTLIER
02 = SHORT STAY PAYMENT WITHOUT OUTLIER
03 = SHORT STAY PAYMENT WITH OUTLIER
04-19 = BLEND YEAR PAYMENTS (various combinations)

*> Error codes (50-99)
50 = PROVIDER SPECIFIC RATE NOT NUMERIC
51 = PROVIDER RECORD TERMINATED
52 = INVALID WAGE INDEX
53 = WAIVER STATE - NOT CALCULATED BY PPS
54 = DRG ON CLAIM NOT FOUND IN TABLE
55 = DISCHARGE DATE < PROVIDER EFF START DATE
56 = INVALID LENGTH OF STAY
58 = TOTAL COVERED CHARGES NOT NUMERIC
59 = PROVIDER SPECIFIC RECORD NOT FOUND
60 = MSA/CBSA WAGE INDEX RECORD NOT FOUND
61 = LIFETIME RESERVE DAYS NOT NUMERIC
62 = INVALID NUMBER OF COVERED DAYS
65 = OPERATING COST-TO-CHARGE RATIO NOT NUMERIC
67 = COST OUTLIER WITH LOS > COVERED DAYS
72 = INVALID BLEND INDICATOR
73 = DISCHARGED BEFORE PROVIDER FY BEGIN
74 = PROVIDER FY BEGIN DATE INVALID
98 = BILL DISCHARGE DATE BEFORE EFFECTIVE DATE
```

### 8.2 Error Detection Pattern

```cobol
IF [error condition]
    MOVE [error-code] TO PPS-RTC
    GO TO [section]-EXIT.
```

### 8.3 File Status Checking

Always check file status after I/O operations:
```cobol
READ BILLFILE INTO BILL-WORK
    AT END
        MOVE 1 TO EOF-SW.

WRITE PRTOPER-LINE FROM PPS-DETAIL-LINE-OPER
    AFTER ADVANCING 1.
IF OPR-STAT1 > 0
    DISPLAY ' BAD4 WRITE ON PRTOPER FILE'.
```

### 8.4 Validation Result Handling

```cobol
IF PPS-RTC < 50
    MOVE H-LOS TO PPS-LOS
    MOVE 'V03.2' TO PPS-CALC-VERS-CD
ELSE
    INITIALIZE PPS-DATA
    INITIALIZE PPS-OTHER-DATA
    MOVE 'V03.2' TO PPS-CALC-VERS-CD.
```

---

## 9. Performance Guidelines

### 9.1 Table Access

#### 9.1.1 Use Binary Search
Always use SEARCH ALL for sorted tables:
```cobol
SEARCH ALL WWM-ENTRY
    AT END
        MOVE 54 TO PPS-RTC
    WHEN WWM-DRG (WWM-INDX) = PPS-SUBM-DRG-CODE
        PERFORM 1750-FIND-VALUE
            THRU 1750-EXIT
END-SEARCH.
```

#### 9.1.2 Index vs Subscript
Always use indexes, never subscripts:
```cobol
*> GOOD - Uses index
MOVE WWM-RELWT (WWM-INDX) TO PPS-RELATIVE-WGT.

*> AVOID - Uses subscript
MOVE WWM-RELWT (I) TO PPS-RELATIVE-WGT.
```

### 9.2 Calculation Optimization

#### 9.2.1 Minimize Calculations
Store intermediate results:
```cobol
COMPUTE H-LABOR-PORTION ROUNDED =
    (PPS-STD-FED-RATE * PPS-NAT-LABOR-PCT) * PPS-WAGE-INDEX.

COMPUTE H-NONLABOR-PORTION ROUNDED =
    (PPS-STD-FED-RATE * PPS-NAT-NONLABOR-PCT) * PPS-COLA.

COMPUTE PPS-FED-PAY-AMT ROUNDED =
    (H-LABOR-PORTION + H-NONLABOR-PORTION).
```

#### 9.2.2 Use ROUNDED Appropriately
Apply ROUNDED to final monetary results:
```cobol
COMPUTE PPS-FINAL-PAY-AMT ROUNDED =
    PPS-DRG-ADJ-PAY-AMT + PPS-OUTLIER-PAY-AMT
        + PPS-NEW-FAC-SPEC-RATE.
```

### 9.3 I/O Optimization

#### 9.3.1 Block Size
Use appropriate block sizes:
```cobol
FD  BILLFILE
    LABEL RECORDS ARE STANDARD
    RECORDING MODE IS F
    BLOCK CONTAINS 0 RECORDS.  *> System-determined blocking
```

#### 9.3.2 Minimize I/O Operations
Read once, process multiple times when possible.

---

## 10. Code Examples

### 10.1 Complete Section Example

```cobol
***************************************************************
*    CALCULATE THE STANDARD PAYMENT AMOUNT
*    CALCULATE THE SHORT-STAY OUTLIER AMOUNT
***************************************************************
3000-CALC-PAYMENT.

    MOVE P-NEW-COLA TO PPS-COLA.

    COMPUTE PPS-FAC-COSTS ROUNDED =
        P-NEW-OPER-CSTCHG-RATIO * B-COV-CHARGES.

    COMPUTE H-LABOR-PORTION ROUNDED =
        (PPS-STD-FED-RATE * PPS-NAT-LABOR-PCT)
            * PPS-WAGE-INDEX.

    COMPUTE H-NONLABOR-PORTION ROUNDED =
        (PPS-STD-FED-RATE * PPS-NAT-NONLABOR-PCT)
            * PPS-COLA.

    COMPUTE PPS-FED-PAY-AMT ROUNDED =
        (H-LABOR-PORTION + H-NONLABOR-PORTION).

    COMPUTE PPS-DRG-ADJ-PAY-AMT ROUNDED =
        (PPS-FED-PAY-AMT * PPS-RELATIVE-WGT).

    COMPUTE H-SSOT = (PPS-AVG-LOS / 6) * 5.
    IF H-LOS <= H-SSOT
        PERFORM 3400-SHORT-STAY
            THRU 3400-SHORT-STAY-EXIT.

3000-EXIT.
    EXIT.
```

### 10.2 Validation Example

```cobol
***************************************************************
*    BILL DATA EDITS IF ANY FAIL SET PPS-RTC
*    AND DO NOT ATTEMPT TO PRICE
***************************************************************
1000-EDIT-THE-BILL-INFO.

    IF (B-LOS NUMERIC) AND (B-LOS > 0)
        MOVE B-LOS TO H-LOS
    ELSE
        MOVE 56 TO PPS-RTC.

    IF PPS-RTC = 00
        IF P-NEW-WAIVER-STATE
            MOVE 53 TO PPS-RTC.

    IF PPS-RTC = 00
        IF ((B-DISCHARGE-DATE < P-NEW-EFF-DATE) OR
            (B-DISCHARGE-DATE < W-EFF-DATE))
            MOVE 55 TO PPS-RTC.

    IF PPS-RTC = 00
        IF P-NEW-TERMINATION-DATE > 00000000
            IF B-DISCHARGE-DATE >= P-NEW-TERMINATION-DATE
                MOVE 51 TO PPS-RTC.

    IF PPS-RTC = 00
        IF B-COV-CHARGES NOT NUMERIC
            MOVE 58 TO PPS-RTC.

    IF PPS-RTC = 00
        IF B-LTR-DAYS NOT NUMERIC OR B-LTR-DAYS > 60
            MOVE 61 TO PPS-RTC.

    IF PPS-RTC = 00
        IF (B-COV-DAYS NOT NUMERIC) OR
            (B-COV-DAYS = 0 AND H-LOS > 0)
            MOVE 62 TO PPS-RTC.

    IF PPS-RTC = 00
        IF B-LTR-DAYS > B-COV-DAYS
            MOVE 62 TO PPS-RTC.

    IF PPS-RTC = 00
        COMPUTE H-REG-DAYS = B-COV-DAYS - B-LTR-DAYS
        COMPUTE H-TOTAL-DAYS = H-REG-DAYS + B-LTR-DAYS.

    IF PPS-RTC = 00
        PERFORM 1200-DAYS-USED
            THRU 1200-DAYS-USED-EXIT.

1000-EXIT.
    EXIT.
```

### 10.3 Table Search Example

```cobol
***************************************************************
*    FINDS THE DRG CODE IN THE TABLE
***************************************************************
1700-EDIT-DRG-CODE.

    MOVE B-DRG-CODE TO PPS-SUBM-DRG-CODE.
    IF PPS-RTC = 00
        SEARCH ALL WWM-ENTRY
            AT END
                MOVE 54 TO PPS-RTC
            WHEN WWM-DRG (WWM-INDX) = PPS-SUBM-DRG-CODE
                PERFORM 1750-FIND-VALUE
                    THRU 1750-EXIT
        END-SEARCH.

1700-EXIT.
    EXIT.

***************************************************************
*    FINDS THE VALUE IN THE DRG CODE TABLE
***************************************************************
1750-FIND-VALUE.

    MOVE WWM-RELWT (WWM-INDX) TO PPS-RELATIVE-WGT.
    MOVE WWM-ALOS (WWM-INDX) TO PPS-AVG-LOS.

1750-EXIT.
    EXIT.
```

### 10.4 Outlier Calculation Example

```cobol
***************************************************************
*   CALCULATE THE OUTLIER THRESHOLD
*   CALCULATE THE OUTLIER PAYMENT AMOUNT IF THE FACILITY COST
*     IS GREATER THAN THE OUTLIER THRESHOLD
*   SET RETURN CODE TO INDICATE OUTLIER PAYMENT METHOD
***************************************************************
7000-CALC-OUTLIER.

    COMPUTE PPS-OUTLIER-THRESHOLD ROUNDED =
        PPS-DRG-ADJ-PAY-AMT + H-FIXED-LOSS-AMT.

    IF PPS-FAC-COSTS > PPS-OUTLIER-THRESHOLD
        COMPUTE PPS-OUTLIER-PAY-AMT ROUNDED =
            ((PPS-FAC-COSTS - PPS-OUTLIER-THRESHOLD) * .8)
                * PPS-BDGT-NEUT-RATE * H-BLEND-PPS.

    IF B-SPEC-PAY-IND = '1'
        MOVE 0 TO PPS-OUTLIER-PAY-AMT.

    IF PPS-OUTLIER-PAY-AMT > 0 AND PPS-RTC = 02
        MOVE 03 TO PPS-RTC.

    IF PPS-OUTLIER-PAY-AMT > 0 AND PPS-RTC = 00
        MOVE 01 TO PPS-RTC.

    IF PPS-RTC = 00 OR 02
        IF PPS-REG-DAYS-USED > H-SSOT
            MOVE 0 TO PPS-LTR-DAYS-USED
        ELSE
            NEXT SENTENCE.

    IF PPS-RTC = 01 OR 03
        IF (B-COV-DAYS < H-LOS) OR PPS-COT-IND = 'Y'
            COMPUTE PPS-CHRG-THRESHOLD ROUNDED =
                PPS-OUTLIER-THRESHOLD / P-NEW-OPER-CSTCHG-RATIO
            MOVE 67 TO PPS-RTC
        ELSE
            NEXT SENTENCE
    ELSE
        NEXT SENTENCE.

7000-EXIT.
    EXIT.
```

---

## Appendix A: Quick Reference

### Common Patterns

#### Initialize and Validate
```cobol
MOVE ZEROS TO PPS-RTC.
INITIALIZE PPS-DATA.
IF [validation-fails]
    MOVE [error-code] TO PPS-RTC
    GO TO [section]-EXIT.
```

#### Calculate with Rounding
```cobol
COMPUTE [result] ROUNDED =
    [expression].
```

#### Table Search
```cobol
SEARCH ALL [table-entry]
    AT END
        MOVE [error-code] TO PPS-RTC
    WHEN [key-field] = [search-value]
        PERFORM [process-section]
            THRU [process-section]-EXIT
END-SEARCH.
```

#### Conditional Processing
```cobol
IF PPS-RTC = 00
    PERFORM [next-section]
        THRU [next-section]-EXIT.
```

---

## Appendix B: Glossary

See `naming-conventions.json` for complete acronym definitions.

---

## Document Control

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2026-04-17 | System Analysis | Initial version based on workspace analysis |

---

**END OF DOCUMENT**