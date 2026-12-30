///|
/// 经营所得个人所得税计算（个体工商户、个人独资企业投资人、
/// 合伙企业个人合伙人等）。
///
/// 依据《个人所得税法》所附经营所得个人所得税税率表，
/// 五级超额累进（全年应纳税所得额）：
/// - 不超过 30000：5%，速算扣除数 0
/// - 30000–90000：10%，1500
/// - 90000–300000：20%，10500
/// - 300000–500000：30%，40500
/// - 超过 500000：35%，65500
/// 应纳税所得额 = 全年收入总额 − 成本、费用及损失；
/// 无综合所得的，计算时还可减除基本减除费用 60000 元、
/// 专项扣除、专项附加扣除等（由调用方先行扣减后传入，
/// 或使用 business_tax_with_deductions）。

///|
/// 经营所得全年应纳税所得额 → 应纳税额。
pub fn business_tax(taxable_income : Double) -> Double {
  let t = max0(taxable_income)
  let tax = if t <= 30000.0 {
    t * 0.05
  } else if t <= 90000.0 {
    t * 0.10 - 1500.0
  } else if t <= 300000.0 {
    t * 0.20 - 10500.0
  } else if t <= 500000.0 {
    t * 0.30 - 40500.0
  } else {
    t * 0.35 - 65500.0
  }
  round2(max0(tax))
}

///|
/// 经营所得边际税率（0.05–0.35）。
pub fn business_marginal_rate(taxable_income : Double) -> Double {
  let t = max0(taxable_income)
  if t <= 30000.0 {
    0.05
  } else if t <= 90000.0 {
    0.10
  } else if t <= 300000.0 {
    0.20
  } else if t <= 500000.0 {
    0.30
  } else {
    0.35
  }
}

///|
/// 由全年利润（收入 − 成本费用）计算经营所得应纳税额。
///
/// annual_deductions 为可减除的基本减除费用、专项扣除、
/// 专项附加扣除等合计（无综合所得时通常含 60000 元
/// 基本减除费用）；已有综合所得并已扣除的，传 0 避免重复。
pub fn business_tax_with_deductions(
  annual_profit : Double,
  annual_deductions : Double,
) -> Double {
  business_tax(annual_profit - max0(annual_deductions))
}
