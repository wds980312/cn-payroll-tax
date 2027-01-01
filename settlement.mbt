///|
/// 年度汇算清缴：综合所得全年应纳税额与已预缴税额的差额。
/// 正数表示应补税，负数表示应退税。

///|
/// 汇算结果：应纳税额、已预缴、应补（退）税额。
pub struct Settlement {
  tax_payable : Double
  prepaid : Double
  balance : Double
}

///|
/// 计算年度汇算：全年收入额减基本减除费用、专项扣除、
/// 专项附加扣除与其他扣除后按年度税率表计税，
/// 再与全年已预扣预缴税额比较。
pub fn annual_settlement(
  annual_income : Double,
  special_deductions : Double,
  additional_deductions : Double,
  other_deductions : Double,
  prepaid_tax : Double,
) -> Settlement {
  let taxable = annual_income - basic_deduction_annual - special_deductions -
    additional_deductions - other_deductions
  let tax = annual_tax(taxable)
  let prepaid = if prepaid_tax > 0.0 { prepaid_tax } else { 0.0 }
  { tax_payable: tax, prepaid, balance: round2(tax - prepaid) }
}

///|
/// 是否应退税（预缴多于应纳税额）。
pub fn is_refund(s : Settlement) -> Bool {
  s.balance < 0.0
}
