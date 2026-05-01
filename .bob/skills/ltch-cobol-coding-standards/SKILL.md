---
name: ltch-cobol-coding-standards
description: Enforces COBOL coding standards for Long-Term Care Hospital (LTCH) Medicare Payment System. Use when generating COBOL code, reviewing code, refactoring, or when user mentions "LTCH standards", "coding standards", "check standards", "enforce conventions", or "style guide".
metadata:
  author: CMS Development Team
  version: 1.0.0
  enforcement-level: strict
  target-languages: COBOL
  project: LTCH PPS Pricer System
---

# LTCH COBOL Coding Standards

Enforces coding standards and best practices for the Long-Term Care Hospital (LTCH) Prospective Payment System (PPS) pricer programs.

## Instructions

### When to Apply This Skill

Use this skill when:

- Generating new COBOL code for LTCH programs
- Reviewing existing LTCH COBOL code
- Refactoring LTCH calculator, driver, or interface programs
- Conducting code reviews for LTCH PPS system
- User explicitly requests LTCH standards enforcement
- Working with programs matching patterns: LTCAL***, LTDRV***, LTMGR***, LTOPN***

### Step 1: Identify Program Type and Context

Determine:

1. **Program Type:**
   - Driver programs (LTDRV***, LTMGR***): Main control programs with file I/O
   - Calculator programs (LTCAL***): Payment calculation logic
   - Interface programs (LTOPN***): Interface layer between driver and calculator

2. **Context:**
   - New code generation vs. legacy code review
   - Fiscal year version (affects constants and rules)
   - Whether copybooks are involved

### Step 2: Apply LTCH COBOL Standards

#### 2.1 Program Structure Standards

**MANDATORY Program Organization:**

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

**Section Naming - MUST use 100-increment numbering:**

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

**Each section MUST have EXIT paragraph:**

```cobol
1000-EDIT-THE-BILL-INFO.
    [processing logic]
1000-EXIT.
    EXIT.
```

#### 2.2 Naming Conventions (CRITICAL)

**Variable Prefixes - MUST be used consistently:**

| Prefix | Purpose | Example |
|--------|---------|---------|
| `H-` | Hold/Working Storage temporary variables | `H-LOS`, `H-SSOT`, `H-BLEND-FAC` |
| `B-` | Bill Data input fields | `B-PROVIDER-NO`, `B-DISCHARGE-DATE` |
| `P-NEW-` | Provider Specific File fields | `P-NEW-FAC-SPEC-RATE`, `P-NEW-COLA` |
| `W-` | Wage Index fields | `W-MSA`, `W-WAGE-INDEX1` |
| `PPS-` | Prospective Payment System output | `PPS-RTC`, `PPS-FINAL-PAY-AMT` |
| `WS-` | Working Storage flags/switches | `WS-PRIMARY-PMT-TYPE` |
| `WWM-` | Working Wage/MSA table entries | `WWM-DRG`, `WWM-RELWT`, `WWM-ALOS` |

**Program Naming - MUST follow pattern:**

```
LT[TYPE][VERSION]
```

Examples:
- `LTCAL032` - Calculator version 03.2
- `LTDRV212` - Driver version 21.2
- `LTOPN212` - Open/Interface version 21.2

**Date Fields - MUST use this structure:**

```cobol
05  B-DISCHARGE-DATE.
    10  B-DISCHG-CC    PIC 9(02).  *> Century
    10  B-DISCHG-YY    PIC 9(02).  *> Year
    10  B-DISCHG-MM    PIC 9(02).  *> Month
    10  B-DISCHG-DD    PIC 9(02).  *> Day
```

**Amount Fields - MUST use `PIC 9(07)V9(02)`:**

```cobol
05  PPS-FINAL-PAY-AMT       PIC 9(07)V9(02).
05  PPS-OUTLIER-PAY-AMT     PIC 9(07)V9(02).
```

**Rate/Ratio Fields - MUST use appropriate precision:**

```cobol
05  PPS-WAGE-INDEX          PIC 9(02)V9(04).
05  PPS-RELATIVE-WGT        PIC 9(01)V9(04).
05  PPS-NAT-LABOR-PCT       PIC 9(01)V9(05).
```

#### 2.3 WORKING-STORAGE Section Standards

**MANDATORY Elements:**

1. **Storage Reference Identifier:**

```cobol
WORKING-STORAGE SECTION.
77  W-STORAGE-REF    PIC X(46)  VALUE
    'LTCAL032      - W O R K I N G   S T O R A G E'.
```

2. **Version Identifier:**

```cobol
01  CAL-VERSION      PIC X(05)  VALUE 'C03.2'.
```

3. **Program Constants Section:**

```cobol
01  PROGRAM-CONSTANTS.
    05  FED-FY-BEGIN-03    PIC 9(08) VALUE 20021001.
    05  FED-FY-BEGIN-04    PIC 9(08) VALUE 20031001.
    05  FED-FY-BEGIN-05    PIC 9(08) VALUE 20041001.
```

4. **Hold Variables - MUST be grouped:**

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

#### 2.4 LINKAGE Section Standards

**Parameter Order - MUST follow this sequence:**

1. Bill data record
2. PPS output data
3. Optional parameters (CBSA, payment data)
4. Control switches
5. Provider record
6. Table data

```cobol
PROCEDURE DIVISION USING BILL-NEW-DATA
                         PPS-DATA-ALL
                         PPS-CBSA
                         PPS-PAYMENT-DATA
                         PRICER-OPT-VERS-SW
                         PROV-NEW-HOLD
                         WAGE-NEW-INDEX-RECORD.
```

**Return Codes - MUST be documented:**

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

#### 2.5 Procedure Division Standards

**Mainline Control Pattern - MUST follow:**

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

**Initialization - MUST initialize all critical fields:**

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

**Validation Sequence - MUST follow this order:**

1. Numeric field validation
2. Date validation
3. Provider status validation
4. Charge validation
5. Days validation

**Early Exit Pattern - MUST use:**

```cobol
IF PPS-RTC = 00
    [next validation]
ELSE
    GO TO [section]-EXIT.
```

**Calculation Standards - MUST use COMPUTE with ROUNDED:**

```cobol
COMPUTE PPS-FAC-COSTS ROUNDED =
    P-NEW-OPER-CSTCHG-RATIO * B-COV-CHARGES.

COMPUTE H-LABOR-PORTION ROUNDED =
    (PPS-STD-FED-RATE * PPS-NAT-LABOR-PCT) * PPS-WAGE-INDEX.

COMPUTE PPS-DRG-ADJ-PAY-AMT ROUNDED =
    (PPS-FED-PAY-AMT * PPS-RELATIVE-WGT).
```

**Table Search - MUST use SEARCH ALL with INDEXED BY:**

```cobol
01  W-DRG-TABLE REDEFINES W-DRG-FILLS.
    03  WWM-ENTRY OCCURS 754 TIMES
            ASCENDING KEY IS WWM-DRG
            INDEXED BY WWM-INDX.
        05  WWM-DRG         PIC X(3).
        05  WWM-RELWT       PIC 9(1)V9(4).
        05  WWM-ALOS        PIC 9(2)V9(1).

SEARCH ALL WWM-ENTRY
    AT END
        MOVE 54 TO PPS-RTC
    WHEN WWM-DRG (WWM-INDX) = PPS-SUBM-DRG-CODE
        PERFORM 1750-FIND-VALUE
            THRU 1750-EXIT
END-SEARCH.
```

**Conditional Logic - Limit nesting to 3 levels, use EVALUATE for complex conditions:**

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

#### 2.6 Documentation Standards

**Program Header - MANDATORY:**

```cobol
IDENTIFICATION DIVISION.
PROGRAM-ID.         LTCAL032.
*AUTHOR.            CMS
*REMARKS.           LONG-TERM CARE HOSPITAL PPS CALCULATOR
*                   EFFECTIVE JAN 1 2003
DATE-COMPILED.
```

**Change Log - MUST be maintained:**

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
```

**Section Documentation - MUST document each major section:**

```cobol
***************************************************************
*    BILL DATA EDITS IF ANY FAIL SET PPS-RTC
*    AND DO NOT ATTEMPT TO PRICE.
***************************************************************
1000-EDIT-THE-BILL-INFO.
```

**Complex Logic - MUST be documented:**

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

**Inline Comments - Use for clarification:**

```cobol
COMPUTE H-SSOT = (PPS-AVG-LOS / 6) * 5.  *> 5/6 of ALOS
IF H-LOS <= H-SSOT                        *> Short stay check
    PERFORM 3400-SHORT-STAY
        THRU 3400-SHORT-STAY-EXIT.
```

#### 2.7 Error Handling Standards

**Return Code Ranges:**

- `00-49`: Successful payment (indicates HOW paid)
- `50-99`: Payment failure (indicates WHY not paid)

**Common Return Codes:**

```cobol
*> Success codes (00-49)
00 = NORMAL DRG PAYMENT WITHOUT OUTLIER
01 = NORMAL DRG PAYMENT WITH OUTLIER
02 = SHORT STAY PAYMENT WITHOUT OUTLIER
03 = SHORT STAY PAYMENT WITH OUTLIER
04-19 = BLEND YEAR PAYMENTS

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
```

**Error Detection Pattern:**

```cobol
IF [error condition]
    MOVE [error-code] TO PPS-RTC
    GO TO [section]-EXIT.
```

**Validation Result Handling:**

```cobol
IF PPS-RTC < 50
    MOVE H-LOS TO PPS-LOS
    MOVE 'V03.2' TO PPS-CALC-VERS-CD
ELSE
    INITIALIZE PPS-DATA
    INITIALIZE PPS-OTHER-DATA
    MOVE 'V03.2' TO PPS-CALC-VERS-CD.
```

#### 2.8 Performance Guidelines

**Table Access - MUST use binary search:**

```cobol
SEARCH ALL WWM-ENTRY
    AT END
        MOVE 54 TO PPS-RTC
    WHEN WWM-DRG (WWM-INDX) = PPS-SUBM-DRG-CODE
        PERFORM 1750-FIND-VALUE
            THRU 1750-EXIT
END-SEARCH.
```

**Index vs Subscript - ALWAYS use indexes:**

```cobol
*> GOOD - Uses index
MOVE WWM-RELWT (WWM-INDX) TO PPS-RELATIVE-WGT.

*> AVOID - Uses subscript
MOVE WWM-RELWT (I) TO PPS-RELATIVE-WGT.
```

**Minimize Calculations - Store intermediate results:**

```cobol
COMPUTE H-LABOR-PORTION ROUNDED =
    (PPS-STD-FED-RATE * PPS-NAT-LABOR-PCT) * PPS-WAGE-INDEX.

COMPUTE H-NONLABOR-PORTION ROUNDED =
    (PPS-STD-FED-RATE * PPS-NAT-NONLABOR-PCT) * PPS-COLA.

COMPUTE PPS-FED-PAY-AMT ROUNDED =
    (H-LABOR-PORTION + H-NONLABOR-PORTION).
```

### Step 3: Review and Report Findings

When reviewing code, structure your response as:

```
## LTCH COBOL Standards Review Results

**Program:** [PROGRAM-NAME]
**Program Type:** [Driver/Calculator/Interface]
**Overall Compliance:** [Excellent|Good|Needs Improvement|Poor]

### Critical Issues (Must Fix)

1. **[Issue Category]** (Line [X]): [Description]
   - **Current:** [problematic code]
   - **Required:** [corrected code]
   - **Reason:** [why this matters]

### Recommendations (Should Fix)

1. **[Issue Category]**: [Description]
   - **Suggestion:** [improvement]

### Positive Observations

- [What's done well]
- [Good practices observed]

### LTCH-Specific Compliance

- [ ] Program naming follows LT[TYPE][VERSION] pattern
- [ ] Variable prefixes used correctly (H-, B-, P-NEW-, W-, PPS-, etc.)
- [ ] Section numbering in 100-increments
- [ ] Return codes properly documented and used
- [ ] Initialization routine complete
- [ ] Error handling follows early-exit pattern
- [ ] Calculations use COMPUTE with ROUNDED
- [ ] Table searches use SEARCH ALL with indexes
```

### Step 4: Provide Corrected Code (if requested)

When user asks for corrections:

1. Show the problematic section with line numbers
2. Explain what violates LTCH standards
3. Provide corrected version following LTCH patterns
4. Explain why the correction aligns with LTCH requirements

## Enforcement Level: STRICT

All LTCH standards violations MUST be corrected:

- **Naming conventions** are non-negotiable
- **Program structure** must follow established patterns
- **Documentation** is mandatory for all sections
- **Error handling** must use standard return codes
- **Performance patterns** (SEARCH ALL, indexes) are required

## LTCH-Specific Review Checklist

Use this checklist when reviewing LTCH COBOL code:

- [ ] Program ID follows LT[TYPE][VERSION] pattern
- [ ] Storage reference identifier present
- [ ] Version identifier present and correct
- [ ] Variable prefixes correct (H-, B-, P-NEW-, W-, PPS-, WS-, WWM-)
- [ ] Section numbering in 100-increments
- [ ] Each section has EXIT paragraph
- [ ] Mainline control follows standard pattern
- [ ] Initialization routine initializes all critical fields
- [ ] Return codes in correct ranges (00-49 success, 50-99 error)
- [ ] Return codes fully documented
- [ ] Early exit pattern used for error handling
- [ ] COMPUTE with ROUNDED used for monetary calculations
- [ ] Table searches use SEARCH ALL with INDEXED BY
- [ ] Date fields use standard structure (CC/YY/MM/DD)
- [ ] Amount fields use PIC 9(07)V9(02)
- [ ] Rate fields use appropriate precision
- [ ] Program header complete with author, remarks, date
- [ ] Change log maintained
- [ ] Major sections documented
- [ ] Complex logic documented
- [ ] Copybook usage documented

## Common LTCH Anti-Patterns to Avoid

### ❌ Incorrect Variable Naming

```cobol
*> BAD - No prefix
01  LOS                 PIC 9(03).
01  DISCHARGE-DATE      PIC 9(08).

*> GOOD - Proper prefix
01  H-LOS               PIC 9(03).
01  B-DISCHARGE-DATE    PIC 9(08).
```

### ❌ Incorrect Section Numbering

```cobol
*> BAD - Random numbering
1000-EDIT-BILL.
1050-VALIDATE-DRG.
1200-CALC-PAYMENT.

*> GOOD - 100-increment numbering
1000-EDIT-THE-BILL-INFO.
1700-EDIT-DRG-CODE.
2000-ASSEMBLE-PPS-VARIABLES.
```

### ❌ Missing EXIT Paragraphs

```cobol
*> BAD - No EXIT
1000-EDIT-THE-BILL-INFO.
    [processing logic]

*> GOOD - Has EXIT
1000-EDIT-THE-BILL-INFO.
    [processing logic]
1000-EXIT.
    EXIT.
```

### ❌ Incorrect Error Handling

```cobol
*> BAD - No early exit
IF B-LOS NOT NUMERIC
    MOVE 56 TO PPS-RTC.
IF B-COV-CHARGES NOT NUMERIC
    MOVE 58 TO PPS-RTC.

*> GOOD - Early exit pattern
IF B-LOS NOT NUMERIC
    MOVE 56 TO PPS-RTC
    GO TO 1000-EXIT.
IF PPS-RTC = 00
    IF B-COV-CHARGES NOT NUMERIC
        MOVE 58 TO PPS-RTC
        GO TO 1000-EXIT.
```

### ❌ Using Subscripts Instead of Indexes

```cobol
*> BAD - Subscript
MOVE WWM-RELWT (I) TO PPS-RELATIVE-WGT.

*> GOOD - Index
MOVE WWM-RELWT (WWM-INDX) TO PPS-RELATIVE-WGT.
```

### ❌ Missing ROUNDED on Monetary Calculations

```cobol
*> BAD - No ROUNDED
COMPUTE PPS-FINAL-PAY-AMT =
    PPS-DRG-ADJ-PAY-AMT + PPS-OUTLIER-PAY-AMT.

*> GOOD - With ROUNDED
COMPUTE PPS-FINAL-PAY-AMT ROUNDED =
    PPS-DRG-ADJ-PAY-AMT + PPS-OUTLIER-PAY-AMT.
```

## References

For detailed information, see:

- `references/original-standards.md` - Complete LTCH coding standards document
- `references/ltch-acronyms.md` - LTCH-specific acronyms and terminology
- `bobz/naming-conventions.json` - Variable naming reference

## Notes

- These standards apply to all LTCH PPS pricer programs
- Standards are based on CMS Medicare payment system requirements
- Fiscal year-specific constants must be updated annually
- Return codes are standardized across all LTCH programs
- Provider-specific and wage index data structures are consistent across versions

---

**Usage:** Reference this skill by saying "Apply LTCH coding standards", "Review this LTCH code", or "Check LTCH COBOL standards".

**Maintenance:** Update this skill when LTCH standards evolve. Version control changes and communicate updates to the development team.