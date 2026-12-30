///|
test "经营所得五级税率边界" {
  assert_close(business_tax(0.0), 0.0)
  assert_close(business_tax(-1000.0), 0.0)
  // 5% 档上限
  assert_close(business_tax(30000.0), 1500.0)
  // 10% 档上限
  assert_close(business_tax(90000.0), 7500.0)
  // 20% 档上限
  assert_close(business_tax(300000.0), 49500.0)
  // 30% 档上限
  assert_close(business_tax(500000.0), 109500.0)
  // 35% 档
  assert_close(business_tax(1000000.0), 284500.0)
  // 跨档连续
  assert_close(business_tax(30001.0), 1500.10)
}

///|
test "经营所得边际税率与扣除" {
  assert_close(business_marginal_rate(30000.0), 0.05)
  assert_close(business_marginal_rate(90001.0), 0.20)
  assert_close(business_marginal_rate(500001.0), 0.35)
  // 利润 200000，减基本减除 60000，应纳税所得额 140000
  // 税额 = 140000*20% - 10500 = 17500
  assert_close(business_tax_with_deductions(200000.0, 60000.0), 17500.0)
  // 利润低于扣除额，不缴税
  assert_close(business_tax_with_deductions(50000.0, 60000.0), 0.0)
}
