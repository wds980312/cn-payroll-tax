///|
test "稿酬预扣：减按 70% 与 20% 预扣率" {
  // 稿费 10000：收入额 5600，预扣 1120
  assert_close(royalty_income_amount(10000.0), 5600.0)
  assert_close(royalty_withholding_tax(10000.0), 1120.0)
  // 稿费 3000（≤4000）：收入额 (3000-800)*70% = 1540，预扣 308
  assert_close(royalty_income_amount(3000.0), 1540.0)
  assert_close(royalty_withholding_tax(3000.0), 308.0)
  assert_close(royalty_withholding_tax(0.0), 0.0)
  assert_close(royalty_withholding_tax(800.0), 0.0)
}

///|
test "特许权使用费预扣" {
  // 使用费 10000：收入额 8000，预扣 1600
  assert_close(franchise_income_amount(10000.0), 8000.0)
  assert_close(franchise_withholding_tax(10000.0), 1600.0)
  // 使用费 4000：收入额 3200，预扣 640
  assert_close(franchise_withholding_tax(4000.0), 640.0)
  assert_close(franchise_withholding_tax(0.0), 0.0)
}
