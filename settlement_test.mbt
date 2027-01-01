///|
test "annual_settlement refund" {
  let s = annual_settlement(240000.0, 36000.0, 24000.0, 0.0, 10000.0)
  assert_eq(s.tax_payable, 9480.0)
  assert_eq(s.balance, -520.0)
  assert_eq(is_refund(s), true)
}

///|
test "annual_settlement payable" {
  let s = annual_settlement(240000.0, 36000.0, 24000.0, 0.0, 9000.0)
  assert_eq(s.balance, 480.0)
  assert_eq(is_refund(s), false)
}

///|
test "annual_settlement below threshold" {
  let s = annual_settlement(50000.0, 0.0, 0.0, 0.0, 300.0)
  assert_eq(s.tax_payable, 0.0)
  assert_eq(s.balance, -300.0)
}
