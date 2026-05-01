# LTCH COBOL Acronyms and Terminology

This reference document provides definitions for acronyms and terminology used in LTCH PPS COBOL programs.

## Variable Prefix Conventions

### H- (Hold/Working Storage Variable)
Temporary holding variables used for intermediate calculations in WORKING-STORAGE SECTION. These variables store computed values during payment processing.

**Examples:**
- `H-LOS` - Hold Length of Stay
- `H-SSOT` - Hold Short Stay Outlier Threshold
- `H-BLEND-FAC` - Hold Blend Factor
- `H-LABOR-PORTION` - Hold Labor Portion
- `H-NONLABOR-PORTION` - Hold Non-Labor Portion

### B- (Bill Data Variable)
Variables from the bill record passed from the calling program in LINKAGE SECTION. Contains patient and claim information.

**Examples:**
- `B-PROVIDER-NO` - Bill Provider Number
- `B-DISCHARGE-DATE` - Bill Discharge Date
- `B-DRG-CODE` - Bill DRG Code
- `B-LOS` - Bill Length of Stay
- `B-COV-CHARGES` - Bill Covered Charges

### P-NEW- (Provider Specific File Variable)
Variables from the Provider Specific File (PSF) record in LINKAGE SECTION. Contains provider-specific data like rates, ratios, and facility information.

**Examples:**
- `P-NEW-FAC-SPEC-RATE` - Provider Facility Specific Rate
- `P-NEW-PROVIDER-NO` - Provider Number
- `P-NEW-COLA` - Provider Cost of Living Adjustment
- `P-NEW-OPER-CSTCHG-RATIO` - Provider Operating Cost-to-Charge Ratio

### W- (Wage Index Variable)
Variables from the wage index record in LINKAGE SECTION. Contains geographic wage adjustment data.

**Examples:**
- `W-MSA` - Wage Index MSA Code
- `W-WAGE-INDEX1` - Wage Index Value 1
- `W-EFF-DATE` - Wage Index Effective Date

### PPS- (Prospective Payment System Variable)
Variables related to the Prospective Payment System calculations and results. These are output variables passed back to the calling program.

**Examples:**
- `PPS-RTC` - PPS Return Code
- `PPS-FINAL-PAY-AMT` - PPS Final Payment Amount
- `PPS-WAGE-INDEX` - PPS Wage Index
- `PPS-RELATIVE-WGT` - PPS Relative Weight
- `PPS-OUTLIER-PAY-AMT` - PPS Outlier Payment Amount

### WS- (Working Storage Flag)
Working storage flag variables used for program control flow and decision logic.

**Examples:**
- `WS-PRIMARY-PMT-TYPE` - Working Storage Primary Payment Type

### WWM- (Working Wage/MSA)
Table entry fields for wage index and DRG tables.

**Examples:**
- `WWM-DRG` - Working Wage MSA DRG Code
- `WWM-RELWT` - Working Wage MSA Relative Weight
- `WWM-ALOS` - Working Wage MSA Average Length of Stay

## Payment System Acronyms

### SSOT (Short Stay Outlier Threshold)
The threshold value used to determine if a claim qualifies as a short stay outlier. Calculated as (Average LOS / 6) * 5.

### RTC (Return Code)
Return code indicating how the bill was paid (00-49) or why it was not paid (50-99). Values 00-19 indicate various payment scenarios including normal DRG, short stay, and blended payments with/without outliers.

**Return Code Ranges:**
- `00-49`: Successful payment (indicates HOW paid)
- `50-99`: Payment failure (indicates WHY not paid)

### LOS (Length of Stay)
The number of days a patient stayed in the hospital. Used in payment calculations and short stay determinations.

### DRG (Diagnosis Related Group)
A patient classification system that categorizes hospital cases into groups for payment purposes.
- **LTC-DRG**: Long-Term Care Hospital DRG
- **MS-DRG**: Medicare Severity DRG

### MSA (Metropolitan Statistical Area)
Geographic area code used for wage index adjustments. Replaced by CBSA (Core Based Statistical Area) in later versions.

### CBSA (Core Based Statistical Area)
Geographic area code used for wage index adjustments. Replaced MSA starting in later fiscal years.

### COLA (Cost of Living Adjustment)
Geographic adjustment factor for cost of living differences. Applies to Alaska and Hawaii (state codes 02 and 12), set to 1.000 for all other states.

### IME (Indirect Medical Education)
Adjustment factor for teaching hospitals based on intern-to-bed ratio. Compensates for higher costs associated with medical education programs.

### DSH (Disproportionate Share Hospital)
Additional payment for hospitals serving a disproportionate share of low-income patients. Based on SSI ratio and Medicaid ratio.

### GAF (Geographic Adjustment Factor)
Factor used to adjust capital payments based on geographic location. Calculated as wage index * 0.6848 (or similar factor depending on fiscal year).

### SSI (Supplemental Security Income)
Ratio of Medicare patient days for patients receiving Supplemental Security Income to total Medicare patient days. Used in DSH calculations.

### COT (Cost Outlier Threshold)
Indicator or threshold for high-cost outlier cases. When 'Y', indicates the claim qualifies for additional outlier payments.

### BDGT-NEUT (Budget Neutrality)
Adjustment factor to ensure payment changes are budget neutral. Applied to maintain overall program spending levels.

### FAC-SPEC-RATE (Facility Specific Rate)
Provider-specific payment rate used during transition/blend years. Represents the hospital's historical cost-based rate.

### STD-FED-RATE (Standard Federal Rate)
The base federal payment rate for LTCH PPS. Varies by fiscal year and quality reporting status (full update vs. reduced update).

### BLEND (Blend Factor/Year)
Transition period factor blending facility-specific rates with federal rates. Blend years 1-5 represent different percentage mixes.

**Blend Year Percentages:**
- Year 1: 80% facility / 20% federal
- Year 2: 60% facility / 40% federal
- Year 3: 40% facility / 60% federal
- Year 4: 20% facility / 80% federal
- Year 5: 0% facility / 100% federal

## Hospital Types and Payment Systems

### IPPS (Inpatient Prospective Payment System)
The standard Medicare payment system for acute care hospitals. Used for site-neutral payment calculations and short-stay outlier provisions.

### LTCH (Long-Term Care Hospital)
Hospitals that specialize in treating patients with serious medical conditions requiring longer hospital stays (average 25+ days).

### SNT (Site Neutral)
Payment methodology where certain LTCH cases are paid at IPPS-comparable rates rather than LTCH PPS rates. Applies to cases not meeting discharge criteria.

### STD (Standard)
Standard LTCH PPS payment rate (as opposed to site-neutral rates). Used for cases meeting LTCH discharge criteria.

## Outlier Payment Types

### HCO (High Cost Outlier)
Additional payment for extraordinarily high-cost cases. Triggered when costs exceed the outlier threshold (fixed-loss amount plus payment).

### SSO (Short Stay Outlier)
Special payment provision for cases with length of stay less than 5/6 of the average LOS. Multiple calculation methods determine the lowest payment.

## Cost Categories

### OPER (Operating)
Operating costs/payments (as opposed to capital costs). Includes routine care, ancillary services, and other operating expenses.

### CAPI (Capital)
Capital costs/payments related to buildings, equipment, and other capital assets. Calculated separately from operating payments.

## Geographic Designations

### NAT (National)
National-level rates or percentages (as opposed to Puerto Rico-specific rates). Applies to the 50 states, DC, and territories except Puerto Rico.

### PR (Puerto Rico)
Puerto Rico-specific rates, percentages, or calculations. Puerto Rico has separate payment formulas that blend federal and territory-specific rates.

### LUGAR (Lugar Amendment)
Indicator for hospitals qualifying for special wage index treatment under the Lugar Amendment. Allows rural hospitals to use urban wage index.

## Identifiers and Dates

### NPI (National Provider Identifier)
Unique 10-digit identification number for healthcare providers. Used to identify the billing provider.

### FY-BEGIN (Fiscal Year Begin Date)
The start date of the provider's fiscal year. Used to determine which blend percentage applies during transition periods.

### DISCHG (Discharge)
The date the patient was discharged from the hospital. Used to determine which fiscal year rates and rules apply.

## Coverage and Benefits

### COV (Covered)
Medicare-covered days, charges, or other covered amounts. Excludes non-covered services and lifetime reserve days.

### LTR (Lifetime Reserve)
Lifetime reserve days - a one-time benefit of 60 additional hospital days that Medicare beneficiaries can use when hospitalization exceeds 90 days.

### REG (Regular)
Regular benefit days (as opposed to lifetime reserve days). The standard Medicare hospital benefit covers up to 90 days per benefit period.

## Special Adjustments

### SUPP-WI (Supplemental Wage Index)
Supplemental wage index field used for special wage index adjustments. Used to implement wage index caps or floors as specified by policy.

### VENT (Ventilator)
Indicator for mechanical ventilation services. ICD-10 code 5A1955Z indicates ventilator use, which affects site-neutral payment determinations.

## Usage in Code

When writing or reviewing LTCH COBOL code, ensure:

1. **Consistent Prefix Usage**: Always use the correct prefix for variable scope and purpose
2. **Meaningful Names**: Combine prefixes with descriptive acronyms (e.g., `H-SSOT` not `H-THRESHOLD`)
3. **Standard Acronyms**: Use established acronyms from this list rather than creating new ones
4. **Documentation**: Reference these acronyms in comments when their meaning may not be immediately clear

## Reference

For the complete JSON definition of these acronyms with pattern matching rules, see:
`bobz/naming-conventions.json`

For detailed coding standards and usage examples, see:
`COBOL-CODING-STANDARDS.md`