///|
/// 解除劳动关系取得的一次性补偿收入计税。
///
/// 依据财税〔2018〕164 号：个人与用人单位解除劳动关系
/// 取得的一次性补偿收入（包括经济补偿金、生活补助费和
/// 其他补助费用），在当地上年职工平均工资 3 倍数额以内的
/// 部分免征个人所得税；超过 3 倍数额的部分，不并入当年
/// 综合所得，单独适用综合所得税率表计算纳税。

///|
/// 一次性补偿收入中的免税额度：当地上年职工年平均工资 × 3。
pub fn severance_exempt_amount(local_avg_annual_wage : Double) -> Double {
  round2(max0(local_avg_annual_wage) * 3.0)
}

///|
/// 一次性补偿收入应纳税额。
///
/// compensation 为补偿收入总额，local_avg_annual_wage 为
/// 当地上年职工年平均工资。例如补偿 500000 元、当地年
/// 平均工资 100000 元：免税 300000 元，超出 200000 元
/// 单独计税 = 200000 × 20% − 16920 = 23080 元。
pub fn severance_tax(
  compensation : Double,
  local_avg_annual_wage : Double,
) -> Double {
  annual_tax(max0(compensation) - severance_exempt_amount(local_avg_annual_wage))
}

///|
/// 一次性补偿收入税后到手金额。
pub fn severance_net(
  compensation : Double,
  local_avg_annual_wage : Double,
) -> Double {
  round2(max0(compensation) - severance_tax(compensation, local_avg_annual_wage))
}
