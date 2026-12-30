///|
/// cn-payroll-tax：中国个人所得税与工资计算库
///
/// 金额单位均为人民币元，使用 Double 表示，公开函数返回值保留到分
/// （四舍五入）。税率表依据《中华人民共和国个人所得税法》所附
/// 综合所得个人所得税税率表，以及财税〔2018〕164 号关于全年
/// 一次性奖金计税方法的规定。

///|
/// 基本减除费用：每月 5000 元。
pub let basic_deduction_monthly : Double = 5000.0

///|
/// 基本减除费用：每年 60000 元。
pub let basic_deduction_annual : Double = 60000.0

///|
/// 四舍五入到分。
pub fn round2(x : Double) -> Double {
  if x >= 0.0 {
    ((x * 100.0 + 0.5).floor()) / 100.0
  } else {
    -(((-x) * 100.0 + 0.5).floor()) / 100.0
  }
}

fn max0(x : Double) -> Double {
  if x > 0.0 { x } else { 0.0 }
}

///|
/// 综合所得年度税率表：给定全年应纳税所得额，返回应纳税额。
///
/// 税率档位（全年应纳税所得额）：
/// - 不超过 36000：3%，速算扣除数 0
/// - 36000–144000：10%，2520
/// - 144000–300000：20%，16920
/// - 300000–420000：25%，31920
/// - 420000–660000：30%，52920
/// - 660000–960000：35%，85920
/// - 超过 960000：45%，181920
pub fn annual_tax(taxable_income : Double) -> Double {
  let t = max0(taxable_income)
  let tax = if t <= 36000.0 {
    t * 0.03
  } else if t <= 144000.0 {
    t * 0.10 - 2520.0
  } else if t <= 300000.0 {
    t * 0.20 - 16920.0
  } else if t <= 420000.0 {
    t * 0.25 - 31920.0
  } else if t <= 660000.0 {
    t * 0.30 - 52920.0
  } else if t <= 960000.0 {
    t * 0.35 - 85920.0
  } else {
    t * 0.45 - 181920.0
  }
  round2(max0(tax))
}

///|
/// 全年应纳税所得额对应的边际税率（0.03–0.45）。
pub fn marginal_rate(taxable_income : Double) -> Double {
  let t = max0(taxable_income)
  if t <= 36000.0 {
    0.03
  } else if t <= 144000.0 {
    0.10
  } else if t <= 300000.0 {
    0.20
  } else if t <= 420000.0 {
    0.25
  } else if t <= 660000.0 {
    0.30
  } else if t <= 960000.0 {
    0.35
  } else {
    0.45
  }
}

///|
/// 专项附加扣除（月度金额，单位：元/月）。
///
/// 各项标准（2023 年 1 月 1 日起执行的新标准）：
/// - 子女教育：每个子女 2000 元/月
/// - 3 岁以下婴幼儿照护：每个婴幼儿 2000 元/月
/// - 继续教育：学历（学位）400 元/月，职业资格当年 3600 元
/// - 住房贷款利息：1000 元/月
/// - 住房租金：1500 / 1100 / 800 元/月（按城市分档）
/// - 赡养老人：独生子女 3000 元/月，非独生分摊每人不超过 1500 元/月
///
/// 调用方按自身情况填入实际可扣除金额；大病医疗为年度扣除，
/// 不在此结构内，可通过累计预扣函数的 other_deductions 传入。
#derive(Debug)
pub(all) struct SpecialDeductions {
  children_education : Double
  infant_care : Double
  continuing_education : Double
  housing_loan_interest : Double
  housing_rent : Double
  elderly_support : Double
}

///|
/// 全部为 0 的专项附加扣除。
pub fn no_special_deductions() -> SpecialDeductions {
  {
    children_education: 0.0,
    infant_care: 0.0,
    continuing_education: 0.0,
    housing_loan_interest: 0.0,
    housing_rent: 0.0,
    elderly_support: 0.0,
  }
}

///|
/// 专项附加扣除月度合计。
pub fn special_deductions_monthly_total(d : SpecialDeductions) -> Double {
  round2(
    max0(d.children_education) +
    max0(d.infant_care) +
    max0(d.continuing_education) +
    max0(d.housing_loan_interest) +
    max0(d.housing_rent) +
    max0(d.elderly_support),
  )
}

///|
/// 专项附加扣除年度合计（月度合计 × 12）。
pub fn special_deductions_annual_total(d : SpecialDeductions) -> Double {
  round2(special_deductions_monthly_total(d) * 12.0)
}

///|
/// 工资薪金累计预扣法：计算本期应预扣预缴税额。
///
/// 公式（国家税务总局公告 2018 年第 61 号）：
/// 本期应预扣预缴税额 =
///   （累计收入 − 累计免税收入 − 累计减除费用 − 累计专项扣除
///     − 累计专项附加扣除 − 累计依法确定的其他扣除）
///   × 预扣率 − 速算扣除数 − 累计减免税额 − 累计已预扣预缴税额
///
/// 参数：
/// - month：本年已累计的月份数（1–12），累计减除费用 = 5000 × month
/// - cumulative_income：累计工资薪金收入
/// - cumulative_social_insurance：累计专项扣除（社保、公积金个人部分）
/// - cumulative_special：累计专项附加扣除
/// - cumulative_other：累计其他扣除与免税收入之和
/// - tax_already_withheld：累计已预扣预缴税额
///
/// 结果小于 0 时返回 0（不退税，年终汇算清缴处理）。
pub fn cumulative_withholding(
  month : Int,
  cumulative_income : Double,
  cumulative_social_insurance : Double,
  cumulative_special : Double,
  cumulative_other : Double,
  tax_already_withheld : Double,
) -> Double {
  let m = if month < 1 {
    1
  } else if month > 12 {
    12
  } else {
    month
  }
  let taxable = cumulative_income -
    basic_deduction_monthly * m.to_double() -
    cumulative_social_insurance -
    cumulative_special -
    cumulative_other
  round2(max0(annual_tax(taxable) - tax_already_withheld))
}

///|
/// 全年一次性奖金单独计税。
///
/// 以奖金除以 12 个月得到的数额，按月度税率表确定税率与
/// 速算扣除数：应纳税额 = 奖金 × 税率 − 速算扣除数。
/// 月度档位：3000/12000/25000/35000/55000/80000，
/// 税率 3%/10%/20%/25%/30%/35%/45%，
/// 速算扣除数 0/210/1410/2660/4410/7160/15160。
pub fn bonus_tax_separate(bonus : Double) -> Double {
  let b = max0(bonus)
  let monthly = b / 12.0
  let tax = if monthly <= 3000.0 {
    b * 0.03
  } else if monthly <= 12000.0 {
    b * 0.10 - 210.0
  } else if monthly <= 25000.0 {
    b * 0.20 - 1410.0
  } else if monthly <= 35000.0 {
    b * 0.25 - 2660.0
  } else if monthly <= 55000.0 {
    b * 0.30 - 4410.0
  } else if monthly <= 80000.0 {
    b * 0.35 - 7160.0
  } else {
    b * 0.45 - 15160.0
  }
  round2(max0(tax))
}

///|
/// 全年一次性奖金并入综合所得计税时，奖金带来的增量税额。
///
/// annual_taxable_without_bonus 为不含奖金的全年应纳税所得额
/// （已扣基本减除费用与各项扣除）。
pub fn bonus_tax_combined(
  annual_taxable_without_bonus : Double,
  bonus : Double,
) -> Double {
  round2(
    annual_tax(annual_taxable_without_bonus + max0(bonus)) -
    annual_tax(annual_taxable_without_bonus),
  )
}

///|
/// 年终奖两种计税方式对比结果。
#derive(Debug)
pub(all) struct BonusComparison {
  /// 单独计税税额
  separate_tax : Double
  /// 并入综合所得的增量税额
  combined_tax : Double
  /// 推荐方式可节省的税额（两种方式之差的绝对值）
  saving : Double
  /// true 表示推荐单独计税
  recommend_separate : Bool
}

///|
/// 对比年终奖单独计税与并入综合所得，给出推荐。
pub fn compare_bonus(
  annual_taxable_without_bonus : Double,
  bonus : Double,
) -> BonusComparison {
  let separate = bonus_tax_separate(bonus)
  let combined = bonus_tax_combined(annual_taxable_without_bonus, bonus)
  {
    separate_tax: separate,
    combined_tax: combined,
    saving: round2(if separate <= combined {
      combined - separate
    } else {
      separate - combined
    }),
    recommend_separate: separate <= combined,
  }
}

///|
/// 全年税后收入反算税前收入（二分求解，精确到分）。
///
/// annual_deductions 为除基本减除费用（60000）之外的全部年度扣除
/// （社保公积金、专项附加扣除、其他扣除之和）。
/// 求 gross 使 gross − annual_tax(gross − 60000 − annual_deductions)
/// = net_annual。
pub fn gross_from_net_annual(
  net_annual : Double,
  annual_deductions : Double,
) -> Double {
  if net_annual <= 0.0 {
    return 0.0
  }
  let deductions = max0(annual_deductions)
  // 下界：税额为 0 时 gross = net；上界：按最高边际税率粗放大
  let mut lo = net_annual
  let mut hi = net_annual * 2.0 + basic_deduction_annual + deductions + 1.0
  for _ in 0..<100 {
    let mid = (lo + hi) / 2.0
    let net = mid -
      annual_tax(mid - basic_deduction_annual - deductions)
    if net < net_annual {
      lo = mid
    } else {
      hi = mid
    }
  }
  round2((lo + hi) / 2.0)
}

///|
/// 月度税后工资反算税前工资。
///
/// 假设全年每月收入与扣除相同，按全年口径反算后除以 12。
/// monthly_social_insurance 为每月社保公积金个人部分，
/// special 为专项附加扣除（月度）。
pub fn gross_from_net_monthly(
  net_monthly : Double,
  monthly_social_insurance : Double,
  special : SpecialDeductions,
) -> Double {
  let annual_deductions = (max0(monthly_social_insurance) +
    special_deductions_monthly_total(special)) *
    12.0
  // 到手工资 = 税前 − 个税 − 社保公积金，故反算目标需加回社保
  let target_annual = (net_monthly + max0(monthly_social_insurance)) * 12.0
  round2(gross_from_net_annual(target_annual, annual_deductions) / 12.0)
}

///|
/// 估算全年到手收入：税前年薪 − 全年个税 − 年度扣除中的
/// 社保公积金等实际支出部分由调用方自行处理，本函数只扣个税。
pub fn net_annual_income(
  gross_annual : Double,
  annual_deductions : Double,
) -> Double {
  round2(
    gross_annual -
    annual_tax(
      gross_annual - basic_deduction_annual - max0(annual_deductions),
    ),
  )
}
