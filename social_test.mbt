///|
test "社保公积金估算：默认比例" {
  // 基数 20000：养老 1600、医疗 400、失业 100、公积金 2400
  let r = social_insurance_estimate(20000.0, 0.0, 0.0, default_social_rates())
  assert_close(r.base, 20000.0)
  assert_close(r.pension, 1600.0)
  assert_close(r.medical, 400.0)
  assert_close(r.unemployment, 100.0)
  assert_close(r.housing_fund, 2400.0)
  assert_close(r.total, 4500.0)
  assert_close(
    social_insurance_monthly_total(20000.0, 0.0, 0.0, default_social_rates()),
    4500.0,
  )
}

///|
test "社保公积金估算：基数上下限截断" {
  // 工资 3000 低于下限 5000，按 5000 缴
  let low = social_insurance_estimate(3000.0, 5000.0, 30000.0, default_social_rates())
  assert_close(low.base, 5000.0)
  assert_close(low.total, 1125.0)
  // 工资 100000 高于上限 30000，按 30000 缴
  let high = social_insurance_estimate(100000.0, 5000.0, 30000.0, default_social_rates())
  assert_close(high.base, 30000.0)
  assert_close(high.total, 6750.0)
}

///|
test "社保公积金估算：自定义比例与零基数" {
  let rates : SocialRates = {
    pension: 0.08,
    medical: 0.02,
    unemployment: 0.002,
    housing_fund: 0.05,
  }
  // 基数 10000：800 + 200 + 20 + 500 = 1520
  assert_close(social_insurance_monthly_total(10000.0, 0.0, 0.0, rates), 1520.0)
  assert_close(
    social_insurance_monthly_total(0.0, 0.0, 0.0, default_social_rates()),
    0.0,
  )
}
