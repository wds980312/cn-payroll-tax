///|
/// 边界与健壮性补充测试：负数输入、月份截断、反算极值、
/// 专项附加扣除上限场景、round2 舍入。

///|
test "round2 四舍五入到分" {
  assert_close(round2(1.004), 1.00)
  assert_close(round2(1.005), 1.01)
  assert_close(round2(1.015), 1.02)
  assert_close(round2(-1.005), -1.01)
  assert_close(round2(0.0), 0.0)
}

///|
test "专项附加扣除：负数按 0、上限场景" {
  // 负数分项不应冲减其他扣除
  let d : SpecialDeductions = {
    children_education: -2000.0,
    infant_care: 0.0,
    continuing_education: 0.0,
    housing_loan_interest: 1000.0,
    housing_rent: 0.0,
    elderly_support: 0.0,
  }
  assert_close(special_deductions_monthly_total(d), 1000.0)
  // 典型上限组合：2 子女 4000 + 婴幼儿 2000 + 继续教育 400
  // + 房贷 1000 + 赡养老人（独生）3000 = 10400/月
  let maxed : SpecialDeductions = {
    children_education: 4000.0,
    infant_care: 2000.0,
    continuing_education: 400.0,
    housing_loan_interest: 1000.0,
    housing_rent: 0.0,
    elderly_support: 3000.0,
  }
  assert_close(special_deductions_monthly_total(maxed), 10400.0)
  assert_close(special_deductions_annual_total(maxed), 124800.0)
}

///|
test "累计预扣：月份越界截断" {
  // month 传 0 按 1 月、传 13 按 12 月，结果与合法值一致
  assert_close(
    cumulative_withholding(0, 20000.0, 2000.0, 1000.0, 0.0, 0.0),
    cumulative_withholding(1, 20000.0, 2000.0, 1000.0, 0.0, 0.0),
  )
  assert_close(
    cumulative_withholding(13, 240000.0, 24000.0, 12000.0, 0.0, 0.0),
    cumulative_withholding(12, 240000.0, 24000.0, 12000.0, 0.0, 0.0),
  )
}

///|
test "税后反算：高收入与负数边界" {
  // 高收入往返：税前 2000000、无扣除
  let net = net_annual_income(2000000.0, 0.0)
  assert_close(gross_from_net_annual(net, 0.0), 2000000.0)
  // 负税后目标返回 0
  assert_close(gross_from_net_annual(-1000.0, 0.0), 0.0)
  // 月度反算：到手 0 时税前只覆盖社保
  assert_close(
    gross_from_net_monthly(0.0, 2000.0, no_special_deductions()),
    2000.0,
  )
}

///|
test "年终奖：零与负数" {
  assert_close(bonus_tax_separate(-50000.0), 0.0)
  let c = compare_bonus(100000.0, 0.0)
  assert_close(c.separate_tax, 0.0)
  assert_close(c.combined_tax, 0.0)
  assert_close(c.saving, 0.0)
}
