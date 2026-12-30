///|
/// 社保与住房公积金个人部分估算。
///
/// 个人缴费比例全国大体一致：养老保险 8%、医疗保险 2%、
/// 失业保险 0.5%（各地 0.2%–0.5% 不等）；住房公积金比例
/// 由单位在 5%–12% 区间内选定。缴费基数通常为上年度
/// 月平均工资，并受当地基数上下限（社平工资的 60%–300%）约束。
/// 本模块只做估算，各地口径与封顶规则以当地社保经办机构为准。

///|
/// 个人缴费比例（小数形式，如 8% 记 0.08）。
#derive(Debug)
pub(all) struct SocialRates {
  pension : Double
  medical : Double
  unemployment : Double
  housing_fund : Double
}

///|
/// 常用默认比例：养老 8%、医疗 2%、失业 0.5%、公积金 12%。
pub fn default_social_rates() -> SocialRates {
  { pension: 0.08, medical: 0.02, unemployment: 0.005, housing_fund: 0.12 }
}

///|
/// 个人缴费分项明细（月度金额，元）。
#derive(Debug)
pub(all) struct SocialBreakdown {
  /// 实际使用的缴费基数（已按上下限截断）
  base : Double
  pension : Double
  medical : Double
  unemployment : Double
  housing_fund : Double
  total : Double
}

///|
/// 按缴费基数与比例估算个人月缴费明细。
///
/// base_min / base_max 为当地缴费基数下限与上限，传 0 表示
/// 该侧不设限。基数先截断到 [base_min, base_max] 再乘比例，
/// 各分项四舍五入到分，total 为分项之和。
pub fn social_insurance_estimate(
  salary_base : Double,
  base_min : Double,
  base_max : Double,
  rates : SocialRates,
) -> SocialBreakdown {
  let mut base = max0(salary_base)
  if base_min > 0.0 && base < base_min {
    base = base_min
  }
  if base_max > 0.0 && base > base_max {
    base = base_max
  }
  let pension = round2(base * max0(rates.pension))
  let medical = round2(base * max0(rates.medical))
  let unemployment = round2(base * max0(rates.unemployment))
  let housing_fund = round2(base * max0(rates.housing_fund))
  {
    base,
    pension,
    medical,
    unemployment,
    housing_fund,
    total: round2(pension + medical + unemployment + housing_fund),
  }
}

///|
/// 仅返回个人月缴费合计，可直接作为累计预扣法中的
/// 「专项扣除」月度金额使用。
pub fn social_insurance_monthly_total(
  salary_base : Double,
  base_min : Double,
  base_max : Double,
  rates : SocialRates,
) -> Double {
  social_insurance_estimate(salary_base, base_min, base_max, rates).total
}
