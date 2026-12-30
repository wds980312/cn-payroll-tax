///|
/// 劳务报酬所得预扣预缴计算。
///
/// 依据《个人所得税法》及国家税务总局公告 2018 年第 61 号：
/// 劳务报酬以收入减除费用后的余额为收入额——每次收入
/// 不超过 4000 元的，减除费用 800 元；4000 元以上的，
/// 减除 20% 的费用。预扣预缴适用三级超额累进预扣率：
/// 预扣预缴应纳税所得额不超过 20000 元的，预扣率 20%；
/// 20000–50000 元的部分，预扣率 30%、速算扣除数 2000；
/// 超过 50000 元的部分，预扣率 40%、速算扣除数 7000。
/// 年度汇算时劳务报酬收入额并入综合所得，多退少补。

///|
/// 劳务报酬收入额（减除费用后的余额，不小于 0）。
pub fn labor_income_amount(income : Double) -> Double {
  let i = max0(income)
  if i <= 4000.0 {
    round2(max0(i - 800.0))
  } else {
    round2(i * 0.80)
  }
}

///|
/// 劳务报酬预扣预缴应纳税所得额对应的预扣率（0.20/0.30/0.40）。
pub fn labor_withholding_rate(taxable : Double) -> Double {
  let t = max0(taxable)
  if t <= 20000.0 {
    0.20
  } else if t <= 50000.0 {
    0.30
  } else {
    0.40
  }
}

///|
/// 单次劳务报酬应预扣预缴税额。
///
/// income 为本次劳务报酬收入（税前）。例如收入 10000 元：
/// 收入额 8000 元，预扣 8000 × 20% = 1600 元。
/// 收入 100000 元：收入额 80000 元，
/// 预扣 80000 × 40% − 7000 = 25000 元。
pub fn labor_withholding_tax(income : Double) -> Double {
  let taxable = labor_income_amount(income)
  let tax = if taxable <= 20000.0 {
    taxable * 0.20
  } else if taxable <= 50000.0 {
    taxable * 0.30 - 2000.0
  } else {
    taxable * 0.40 - 7000.0
  }
  round2(max0(tax))
}

///|
/// 单次劳务报酬税后到手金额（收入 − 预扣税额）。
pub fn labor_net_income(income : Double) -> Double {
  round2(max0(income) - labor_withholding_tax(income))
}
