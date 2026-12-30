///|
/// 稿酬所得与特许权使用费所得预扣预缴计算。
///
/// 依据《个人所得税法》及国家税务总局公告 2018 年第 61 号：
/// - 稿酬所得：以收入减除费用后的余额为收入额，
///   收入额减按 70% 计算；预扣率 20%。
/// - 特许权使用费所得：以收入减除费用后的余额为收入额；
///   预扣率 20%。
/// 费用减除规则与劳务报酬相同：每次收入不超过 4000 元的
/// 减除 800 元，4000 元以上的减除 20%。
/// 年度汇算时两类收入额均并入综合所得，多退少补。

///|
/// 稿酬收入额：减除费用后再减按 70%。
pub fn royalty_income_amount(income : Double) -> Double {
  round2(labor_income_amount(income) * 0.70)
}

///|
/// 单次稿酬应预扣预缴税额（收入额 × 20%）。
///
/// 例如稿费 10000 元：收入额 = 10000 × 80% × 70% = 5600 元，
/// 预扣 1120 元，实际税负率 11.2%。
pub fn royalty_withholding_tax(income : Double) -> Double {
  round2(royalty_income_amount(income) * 0.20)
}

///|
/// 特许权使用费收入额：减除费用后的余额。
pub fn franchise_income_amount(income : Double) -> Double {
  labor_income_amount(income)
}

///|
/// 单次特许权使用费应预扣预缴税额（收入额 × 20%）。
///
/// 例如使用费 10000 元：收入额 8000 元，预扣 1600 元。
pub fn franchise_withholding_tax(income : Double) -> Double {
  round2(franchise_income_amount(income) * 0.20)
}
