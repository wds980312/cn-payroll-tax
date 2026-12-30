///|
fn assert_close(actual : Double, expected : Double) -> Unit raise {
  let diff = actual - expected
  assert_true(diff < 0.011 && diff > -0.011)
}

///|
test "annual_tax 零与负数" {
  assert_close(annual_tax(0.0), 0.0)
  assert_close(annual_tax(-5000.0), 0.0)
}

///|
test "annual_tax 各档位边界" {
  // 3% 档上限
  assert_close(annual_tax(36000.0), 1080.0)
  // 刚跨入 10% 档，税额连续
  assert_close(annual_tax(36001.0), 1080.10)
  // 10% 档上限
  assert_close(annual_tax(144000.0), 11880.0)
  assert_close(annual_tax(144001.0), 11880.20)
  // 20% 档上限
  assert_close(annual_tax(300000.0), 43080.0)
  // 25% 档上限
  assert_close(annual_tax(420000.0), 73080.0)
  // 30% 档上限
  assert_close(annual_tax(660000.0), 145080.0)
  // 35% 档上限
  assert_close(annual_tax(960000.0), 250080.0)
  // 45% 档
  assert_close(annual_tax(1000000.0), 268080.0)
}

///|
test "marginal_rate 档位" {
  assert_close(marginal_rate(0.0), 0.03)
  assert_close(marginal_rate(36000.0), 0.03)
  assert_close(marginal_rate(36001.0), 0.10)
  assert_close(marginal_rate(300000.0), 0.20)
  assert_close(marginal_rate(960001.0), 0.45)
}

///|
test "专项附加扣除合计" {
  let d : SpecialDeductions = {
    children_education: 2000.0,
    infant_care: 0.0,
    continuing_education: 400.0,
    housing_loan_interest: 1000.0,
    housing_rent: 0.0,
    elderly_support: 3000.0,
  }
  assert_close(special_deductions_monthly_total(d), 6400.0)
  assert_close(special_deductions_annual_total(d), 76800.0)
  assert_close(
    special_deductions_monthly_total(no_special_deductions()),
    0.0,
  )
}

///|
test "累计预扣法逐月" {
  // 月薪 20000，社保 2000，专项附加 1000
  // 1 月：应纳税所得额 12000，税 360
  assert_close(
    cumulative_withholding(1, 20000.0, 2000.0, 1000.0, 0.0, 0.0),
    360.0,
  )
  // 2 月：累计应纳税所得额 24000，累计税 720，本期 360
  assert_close(
    cumulative_withholding(2, 40000.0, 4000.0, 2000.0, 0.0, 360.0),
    360.0,
  )
  // 全年：累计应纳税所得额 144000，累计税 11880
  assert_close(
    cumulative_withholding(12, 240000.0, 24000.0, 12000.0, 0.0, 0.0),
    11880.0,
  )
}

///|
test "累计预扣法跨档与不退税" {
  // 月薪 30000 无扣除，3 月累计应纳税所得额 75000
  // 累计税 = 75000*10% - 2520 = 4980
  assert_close(
    cumulative_withholding(3, 90000.0, 0.0, 0.0, 0.0, 0.0),
    4980.0,
  )
  // 已预扣超过应扣时返回 0
  assert_close(
    cumulative_withholding(1, 6000.0, 0.0, 0.0, 0.0, 9999.0),
    0.0,
  )
  // 收入低于减除费用
  assert_close(
    cumulative_withholding(1, 4000.0, 0.0, 0.0, 0.0, 0.0),
    0.0,
  )
}

///|
test "年终奖单独计税与临界点" {
  assert_close(bonus_tax_separate(0.0), 0.0)
  // 36000 恰在 3% 档上限
  assert_close(bonus_tax_separate(36000.0), 1080.0)
  // 多 1 元跨入 10% 档，税额跳升（已知临界点现象）
  assert_close(bonus_tax_separate(36001.0), 3390.10)
  // 144000：月均 12000，10% 档上限
  assert_close(bonus_tax_separate(144000.0), 14190.0)
  // 300000：月均 25000，20% 档上限
  assert_close(bonus_tax_separate(300000.0), 58590.0)
}

///|
test "年终奖并入对比" {
  // 无其他应纳税所得额时，36000 奖金两种方式相同
  let c1 = compare_bonus(0.0, 36000.0)
  assert_close(c1.separate_tax, 1080.0)
  assert_close(c1.combined_tax, 1080.0)
  // 高收入：应纳税所得额 300000，奖金 100000，单独计税明显更省
  let c2 = compare_bonus(300000.0, 100000.0)
  assert_close(c2.separate_tax, 9790.0)
  assert_close(c2.combined_tax, 25000.0)
  assert_close(c2.saving, 15210.0)
  assert_true(c2.recommend_separate)
  // 低收入且有未用完扣除额度时并入更省：
  // 应纳税所得额为负（扣除未用完），奖金 50000
  let c3 = compare_bonus(-40000.0, 50000.0)
  assert_close(c3.combined_tax, 300.0)
  assert_true(!c3.recommend_separate)
}

///|
test "税后反算税前（年度）" {
  // 税前 300000、无其他扣除：应纳税所得额 240000，税 31080，
  // 税后 268920，反算应回到 300000
  assert_close(gross_from_net_annual(268920.0, 0.0), 300000.0)
  // 税后低于免税额：税前等于税后
  assert_close(gross_from_net_annual(50000.0, 0.0), 50000.0)
  assert_close(gross_from_net_annual(0.0, 0.0), 0.0)
  // 往返一致性
  let gross = gross_from_net_annual(200000.0, 36000.0)
  assert_close(net_annual_income(gross, 36000.0), 200000.0)
}

///|
test "税后反算税前（月度）" {
  // 月薪 20000、社保 2000、专项附加 1000：
  // 全年税 11880，到手月均 = (240000-24000-11880)/12 = 17010
  let special : SpecialDeductions = {
    children_education: 0.0,
    infant_care: 0.0,
    continuing_education: 0.0,
    housing_loan_interest: 1000.0,
    housing_rent: 0.0,
    elderly_support: 0.0,
  }
  assert_close(gross_from_net_monthly(17010.0, 2000.0, special), 20000.0)
}
