package gov.cms.fiss.pricers.ltch.core;

import gov.cms.fiss.pricers.common.api.annotations.FixedValue;
import gov.cms.fiss.pricers.ltch.api.v2.LtchClaimPricingRequest;
import gov.cms.fiss.pricers.ltch.api.v2.LtchClaimPricingResponse;
import gov.cms.fiss.pricers.ltch.core.tables.DataTables;
import java.math.BigDecimal;
import java.math.RoundingMode;

public class Ltch2026PricerContext extends LtchPricerContext {

  public static final String CALCULATION_VERSION_2026 = "2026.0";
  private static final BigDecimal STANDARD_QUALITY_FED_RATE_2026 = new BigDecimal("50824.51");
  private static final BigDecimal STANDARD_FED_RATE_2026 = new BigDecimal("49834.74");
  private static final BigDecimal NATIONAL_LABOR_PERCENT_2026 = new BigDecimal(".72900");
  private static final BigDecimal NATIONAL_NON_LABOR_PERCENT_2026 = new BigDecimal(".27100");
  private static final BigDecimal HIGH_IPPS_NATIONAL_LABOR_SHARE_2026 = new BigDecimal("4456.72");
  private static final BigDecimal LOW_IPPS_NATIONAL_LABOR_SHARE_2026 = new BigDecimal("4186.62");
  private static final BigDecimal HIGH_IPPS_NATIONAL_NON_LABOR_SHARE_2026 =
      new BigDecimal("2295.89");
  private static final BigDecimal LOW_IPPS_NATIONAL_NON_LABOR_SHARE_2026 =
      new BigDecimal("2565.99");
  private static final BigDecimal FIXED_LOSS_AMOUNT_STANDARD_2026 =
      new BigDecimal("78936.00").setScale(2, RoundingMode.HALF_UP); // H-FIXED-LOSS-AMT-STD
  private static final BigDecimal FIXED_LOSS_AMOUNT_SITE_NEUTRAL_2026 =
      new BigDecimal("40397.00").setScale(2, RoundingMode.HALF_UP); // H-FIXED-LOSS-AMT-SNT
  private static final BigDecimal OPERATING_DSH_REDUCTION_FACTOR_2026 =
      new BigDecimal("0.7161").setScale(4, RoundingMode.HALF_UP); // H-OPER-DSH-REDUCTION-FACTOR
  private static final BigDecimal IPPS_CAPITAL_STANDARD_FED_RATE_2026 =
      new BigDecimal("524.15").setScale(2, RoundingMode.HALF_UP); // H-IPPS-CAPI-STD-FED-RATE

  public Ltch2026PricerContext(
      LtchClaimPricingRequest input, LtchClaimPricingResponse output, DataTables dataTables) {
    super(input, output, dataTables);
    this.calculationVersion = CALCULATION_VERSION_2026;
    getPaymentData().setBudgetNeutralityRate(BigDecimal.ONE.setScale(3, RoundingMode.HALF_UP));
  }

  /** Getters for annual constants, often called 'rates,' that may change each year */
  @Override
  public BigDecimal getStandardQualityFedRate() {
    return STANDARD_QUALITY_FED_RATE_2026;
  }

  @Override
  public BigDecimal getStandardFedRate() {
    return STANDARD_FED_RATE_2026;
  }

  @Override
  public BigDecimal getNationalLaborPercent() {
    return NATIONAL_LABOR_PERCENT_2026;
  }

  @Override
  public BigDecimal getNationalNonLaborPercent() {
    return NATIONAL_NON_LABOR_PERCENT_2026;
  }

  @Override
  public BigDecimal getHighIppsNationalLaborShare() {
    return HIGH_IPPS_NATIONAL_LABOR_SHARE_2026;
  }

  @Override
  public BigDecimal getLowIppsNationalLaborShare() {
    return LOW_IPPS_NATIONAL_LABOR_SHARE_2026;
  }

  @Override
  public BigDecimal getHighIppsNationalNonLaborShare() {
    return HIGH_IPPS_NATIONAL_NON_LABOR_SHARE_2026;
  }

  @Override
  public BigDecimal getLowIppsNationalNonLaborShare() {
    return LOW_IPPS_NATIONAL_NON_LABOR_SHARE_2026;
  }

  @Override
  public @FixedValue BigDecimal getFixedLossAmountStandard() {
    return FIXED_LOSS_AMOUNT_STANDARD_2026;
  }

  @Override
  public @FixedValue BigDecimal getFixedLossAmountSiteNeutral() {
    return FIXED_LOSS_AMOUNT_SITE_NEUTRAL_2026;
  }

  @Override
  public @FixedValue BigDecimal getOperatingDshReductionFactor() {
    return OPERATING_DSH_REDUCTION_FACTOR_2026;
  }

  @Override
  public @FixedValue BigDecimal getIppsCapitalStandardFedRate() {
    return IPPS_CAPITAL_STANDARD_FED_RATE_2026;
  }
}
