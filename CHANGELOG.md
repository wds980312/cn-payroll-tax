# Changelog

本项目遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)
的记录格式，版本号遵循语义化版本。

## [Unreleased]

### 新增

- 社保与住房公积金个人部分估算：缴费比例可配、基数上下限
  截断、返回分项明细（`social_insurance_estimate`）
- 劳务报酬所得预扣预缴：费用减除与三级超额累进预扣率
  （`labor_withholding_tax`）
- 稿酬所得与特许权使用费所得预扣预缴
  （`royalty_withholding_tax` / `franchise_withholding_tax`）
- 经营所得五级超额累进计税（`business_tax`）
- 解除劳动关系一次性补偿收入计税：3 倍社平免税、超出
  部分单独适用综合所得税率表（`severance_tax`）
- `docs/公式说明.md`：全部公式的政策依据与推导
- GitHub Actions CI：push / PR 时自动运行测试与示例
- 年度汇算清缴：全年应纳税额与已预缴税额比较，算出应补或应退税额
  （`annual_settlement` / `is_refund`）

### 测试

- 新增边界健壮性测试：负数输入、月份越界截断、税后反算
  极值、专项附加扣除上限场景；测试总数增至 27 个
- 新增年度汇算清缴测试：应补、应退与低于起征点场景；测试总数增至 30 个

## [0.1.0] - 2026-12-29

### 新增

- 综合所得年度计税（七级累进）与边际税率查询
- 工资薪金累计预扣法
- 专项附加扣除结构与月度/年度合计
- 全年一次性奖金单独计税、并入对比与推荐
- 税后收入反算税前（年度与月度）
- 可运行示例程序与中文 README
