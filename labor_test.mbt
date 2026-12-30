///|
test "劳务报酬收入额：800 元与 20% 费用分界" {
  assert_close(labor_income_amount(0.0), 0.0)
  assert_close(labor_income_amount(800.0), 0.0)
  assert_close(labor_income_amount(3000.0), 2200.0)
  // 4000 恰在分界：减 800
  assert_close(labor_income_amount(4000.0), 3200.0)
  // 4001 起减 20%
  assert_close(labor_income_amount(4001.0), 3200.80)
  assert_close(labor_income_amount(10000.0), 8000.0)
}

///|
test "劳务报酬预扣：三级预扣率" {
  // 收入 10000，收入额 8000，20%
  assert_close(labor_withholding_tax(10000.0), 1600.0)
  // 收入额恰 20000（收入 25000），20% 档上限
  assert_close(labor_withholding_tax(25000.0), 4000.0)
  // 收入 50000，收入额 40000，30% − 2000
  assert_close(labor_withholding_tax(50000.0), 10000.0)
  // 收入额恰 50000（收入 62500），30% 档上限
  assert_close(labor_withholding_tax(62500.0), 13000.0)
  // 收入 100000，收入额 80000，40% − 7000
  assert_close(labor_withholding_tax(100000.0), 25000.0)
  assert_close(labor_withholding_rate(20000.0), 0.20)
  assert_close(labor_withholding_rate(20001.0), 0.30)
  assert_close(labor_withholding_rate(50001.0), 0.40)
}

///|
test "劳务报酬税后到手" {
  assert_close(labor_net_income(10000.0), 8400.0)
  assert_close(labor_net_income(500.0), 500.0)
  assert_close(labor_net_income(0.0), 0.0)
}
