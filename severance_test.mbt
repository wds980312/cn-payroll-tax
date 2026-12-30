///|
test "离职补偿金：3 倍社平以内免税" {
  assert_close(severance_exempt_amount(100000.0), 300000.0)
  // 补偿 250000 < 免税额 300000，全额免税
  assert_close(severance_tax(250000.0, 100000.0), 0.0)
  assert_close(severance_net(250000.0, 100000.0), 250000.0)
  // 恰等于 3 倍
  assert_close(severance_tax(300000.0, 100000.0), 0.0)
}

///|
test "离职补偿金：超出部分单独计税" {
  // 补偿 500000，超出 200000，税 = 200000*20% - 16920 = 23080
  assert_close(severance_tax(500000.0, 100000.0), 23080.0)
  assert_close(severance_net(500000.0, 100000.0), 476920.0)
  // 超出 36000，恰在 3% 档上限，税 1080
  assert_close(severance_tax(336000.0, 100000.0), 1080.0)
  assert_close(severance_tax(0.0, 100000.0), 0.0)
}
