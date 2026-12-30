///|
fn main {
  // 示例：月薪 20000，社保公积金个人部分 2000，房贷利息扣除 1000
  let special : @lib.SpecialDeductions = {
    children_education: 0.0,
    infant_care: 0.0,
    continuing_education: 0.0,
    housing_loan_interest: 1000.0,
    housing_rent: 0.0,
    elderly_support: 0.0,
  }
  let monthly_special = @lib.special_deductions_monthly_total(special)
  let mut paid = 0.0
  for month in 1..=12 {
    let m = month.to_double()
    let tax = @lib.cumulative_withholding(
      month,
      20000.0 * m,
      2000.0 * m,
      monthly_special * m,
      0.0,
      paid,
    )
    paid = paid + tax
    println("第 \{month} 月预扣个税：\{tax} 元，到手 \{20000.0 - 2000.0 - tax} 元")
  }
  println("全年个税合计：\{paid} 元")
  let bonus = @lib.compare_bonus(144000.0, 60000.0)
  println(
    "年终奖 60000：单独计税 \{bonus.separate_tax} 元，并入综合所得 \{bonus.combined_tax} 元，推荐单独计税=\{bonus.recommend_separate}，可省 \{bonus.saving} 元",
  )
  println(
    "到手月薪 17010 元反算税前月薪：\{@lib.gross_from_net_monthly(17010.0, 2000.0, special)} 元",
  )
}
