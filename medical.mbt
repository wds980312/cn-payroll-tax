///|
/// 大病医疗专项附加扣除：七项专项附加扣除中唯一按年度
/// 在汇算清缴时扣除的一项，不参与月度累计预扣。
///
/// 政策依据：《个人所得税专项附加扣除暂行办法》
/// （国发〔2018〕41 号）第十一条——一个纳税年度内，
/// 与基本医保相关的医药费用支出，扣除医保报销后个人
/// 负担（医保目录范围内自付部分）累计超过 15000 元的
/// 部分，在 80000 元限额内据实扣除。
///
/// 注意：纳税人本人、配偶、未成年子女的医药费用支出
/// 须按人分别计算各自的扣除额，再合计申报，不能先把
/// 全家自付合并后只减一次 15000 元。

///|
/// 大病医疗扣除的起付门槛（元/年/人）。
pub let medical_deduction_threshold : Double = 15000.0

///|
/// 大病医疗扣除的年度限额（元/年/人）。
pub let medical_deduction_cap : Double = 80000.0

///|
/// 单人一年的大病医疗可扣除金额。
pub fn medical_deduction(self_paid : Double) -> Double {
  let excess = max0(self_paid) - medical_deduction_threshold
  if excess <= 0.0 {
    0.0
  } else if excess > medical_deduction_cap {
    medical_deduction_cap
  } else {
    round2(excess)
  }
}

///|
/// 一家人合计申报时的大病医疗扣除总额：按人分别计算后求和。
pub fn medical_deduction_family(self_paid_list : Array[Double]) -> Double {
  let mut total = 0.0
  for amount in self_paid_list {
    total = total + medical_deduction(amount)
  }
  round2(total)
}
