# cn-payroll-tax

中国个人所得税与工资计算库，用 [MoonBit](https://www.moonbitlang.com) 实现。
为 MoonBit 线上开源黑客松参赛项目，解决 HR / 薪资系统开发中反复重写计税逻辑的问题。
金额单位均为人民币元（`Double`），公开函数返回值四舍五入到分。

## 功能

- **综合所得年度计税**：七级累进税率表，含边际税率查询
- **工资薪金累计预扣法**：按月累计收入与扣除，计算本期应预扣税额
- **专项附加扣除**：子女教育、婴幼儿照护、继续教育、住房贷款利息、住房租金、赡养老人
- **全年一次性奖金**：单独计税、并入综合所得增量税额、两种方式对比与推荐
- **税后反算税前**：年度与月度（二分求解，精确到分）
- **社保公积金估算**：个人缴费比例可配、基数上下限截断、分项明细
- **劳务报酬预扣**：费用减除与三级超额累进预扣率
- **稿酬 / 特许权使用费预扣**：稿酬减按 70%、20% 预扣率
- **经营所得计税**：五级超额累进税率表
- **离职一次性补偿计税**：3 倍社平免税、超出部分单独计税
- **年度汇算清缴**：全年应纳税额与已预缴税额比较，算出应补或应退税额

全部公式的政策依据与推导见 [docs/公式说明.md](docs/公式说明.md)。

## 公式来源

- 税率表：《中华人民共和国个人所得税法》所附综合所得个人所得税税率表
  （36000 / 144000 / 300000 / 420000 / 660000 / 960000 六个档位界限，
  税率 3%–45%，速算扣除数 0 / 2520 / 16920 / 31920 / 52920 / 85920 / 181920）
- 累计预扣法：国家税务总局公告 2018 年第 61 号
  《个人所得税扣缴申报管理办法（试行）》
- 全年一次性奖金单独计税：财税〔2018〕164 号、财政部 税务总局公告 2023 年第 30 号
  （优惠政策延续至 2027 年 12 月 31 日）
- 专项附加扣除标准：国发〔2023〕13 号（2023 年 1 月 1 日起，
  子女教育与婴幼儿照护 2000 元/月/人，赡养老人 3000 元/月）

## API

| 函数 | 说明 |
| --- | --- |
| `annual_tax(taxable)` | 全年应纳税所得额 → 应纳税额 |
| `marginal_rate(taxable)` | 边际税率（0.03–0.45） |
| `special_deductions_monthly_total(d)` | 专项附加扣除月度合计 |
| `special_deductions_annual_total(d)` | 专项附加扣除年度合计 |
| `cumulative_withholding(month, cum_income, cum_social, cum_special, cum_other, paid)` | 累计预扣法本期应扣税额 |
| `bonus_tax_separate(bonus)` | 年终奖单独计税 |
| `bonus_tax_combined(taxable_without_bonus, bonus)` | 年终奖并入综合所得的增量税额 |
| `compare_bonus(taxable_without_bonus, bonus)` | 两种方式对比，返回 `BonusComparison` |
| `gross_from_net_annual(net, annual_deductions)` | 年度税后反算税前 |
| `gross_from_net_monthly(net, social, special)` | 月度到手工资反算税前月薪 |
| `net_annual_income(gross, annual_deductions)` | 税前年薪 → 扣个税后收入 |
| `social_insurance_estimate(base, min, max, rates)` | 社保公积金个人部分估算明细 |
| `labor_withholding_tax(income)` | 单次劳务报酬预扣税额 |
| `royalty_withholding_tax(income)` | 单次稿酬预扣税额 |
| `franchise_withholding_tax(income)` | 单次特许权使用费预扣税额 |
| `business_tax(taxable)` | 经营所得应纳税额 |
| `severance_tax(compensation, avg_wage)` | 离职一次性补偿应纳税额 |
| `medical_deduction(self_paid)` | 单人全年大病医疗可扣除金额（超 15000 元部分，限额 80000 元） |
| `medical_deduction_family(self_paid_list)` | 全家大病医疗扣除合计（按人分别计算后求和） |
| `annual_settlement(annual_income, special, additional, other, prepaid)` | 年度汇算清缴，返回 `Settlement`（应纳税额/已预缴/应补退） |
| `is_refund(s)` | 汇算结果是否为应退税 |

## 运行示例

```bash
moon test        # 运行全部单元测试
moon run cmd/main  # 运行示例程序
```

示例场景：月薪 20000 元，社保公积金个人部分 2000 元/月，
住房贷款利息专项附加扣除 1000 元/月。

```
第 1 月预扣个税：360 元，到手 17640 元
第 2 月预扣个税：360 元，到手 17640 元
第 3 月预扣个税：360 元，到手 17640 元
第 4 月预扣个税：1200 元，到手 16800 元
...
全年个税合计：11880 元
年终奖 60000：单独计税 5790 元，并入综合所得 12000 元，推荐单独计税=true，可省 6210 元
到手月薪 17010 元反算税前月薪：20000 元
```

第 4 个月起预扣税额跳升，是因为累计应纳税所得额跨过 36000 元档位，
边际税率由 3% 变为 10%，这正是累计预扣法的典型特征。

## 在自己的项目中使用

```moonbit
let special : @lib.SpecialDeductions = {
  children_education: 2000.0,
  infant_care: 0.0,
  continuing_education: 0.0,
  housing_loan_interest: 1000.0,
  housing_rent: 0.0,
  elderly_support: 3000.0,
}
let tax = @lib.cumulative_withholding(1, 20000.0, 2000.0,
  @lib.special_deductions_monthly_total(special), 0.0, 0.0)
```

## 测试

各模块配套 `*_test.mbt`，共 32 个测试，覆盖：各税率档位边界与
跨档连续性、累计预扣逐月与跨档、年终奖 36000 元临界点、两种计税
方式对比、税后反算往返一致性、社保基数截断、劳务/稿酬/特许权
预扣、经营所得与离职补偿计税、年度汇算应补/应退、负数与月份越界等健壮性边界。

## 许可证

Apache-2.0
