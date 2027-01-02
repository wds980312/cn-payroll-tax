///|
test "medical_deduction threshold and cap" {
  assert_eq(medical_deduction(0.0), 0.0)
  assert_eq(medical_deduction(15000.0), 0.0)
  assert_eq(medical_deduction(60000.0), 45000.0)
  assert_eq(medical_deduction(95000.0), 80000.0)
  assert_eq(medical_deduction(200000.0), 80000.0)
  assert_eq(medical_deduction(-5000.0), 0.0)
}

///|
test "medical_deduction_family per person" {
  assert_eq(medical_deduction_family([45000.0, 30000.0]), 45000.0)
  assert_eq(medical_deduction_family([45000.0, 10000.0]), 30000.0)
  assert_eq(medical_deduction_family([]), 0.0)
}
