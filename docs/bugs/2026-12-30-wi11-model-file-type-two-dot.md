# Bug: validate 通道 `model_file_type` 单 dot 解析 ≠ 上游两段 dot 语义（WI11 F-1）

- 日期：2026-12-30 · 状态：已修复（WI11 计划 carrier，冷启动复审待派）
- 发现源：WI10 深度审核 finding F-1（P2，`docs/audits/2026/2026-12-30-1658-wi10-dsl-compat-deep-audit.md`，冻结）

## 模式

`modules/nop-xdefs/src/check/validate_channel.mbt` 的 `model_file_type` 取全 path 最后一个 '.' 后的段，doc 注释却自称「上游 StringHelper.fileType 面」——doc-vs-code 误归属掩盖语义分歧：oracle `StringHelper.fileType`（nop-kernel/nop-commons，声明行 :2811）为 basename 内**最后两个 dot** 的两段算法（`a.orm.xml` → `orm.xml`）。多段模型名的 validate 拒绝面 `UnknownModelFileType(file, file_type)` 第二元因此与 oracle 分歧；另隐藏一目录段 dot 缺陷（`d.x/f` → `x/f`）。同仓 `nop-record/src/convert` 的 `convert_file_type` 为首 dot 语义（自称同源），≥3 dot 基名（`x.a.b.xml`）与 oracle 分歧——WI10 报告对其「正确两段 dot」标签经评审 round-1 证伪。

## 未暴露的原因

WI3 起的全部冻结 case 与测试向量均为单后缀名（`.xwf`/`.xdef` 等，两算法同值）；多段名 validate case 属 ISS-0054 第 2 项待批通道，不落位。

## 修复

`model_file_type` 本地重写为 oracle body 三点算法逐字镜像（`lastIndexOf('/')`/`lastIndexOf('.')`/`lastIndexOf('.', pos2-1)`），doc 注释如实化；13 条回归向量含 ≥3 dot 判别行（`x.a.b.xml` → `b.xml`）与 validate face 未注册多段名拒绝第二元断言（`check_wi3_test.mbt`）。convert 面零改动（WI9 冻结，ruling 3；Decision 与 residual risk 记 WI11 计划 `## Execution`）。

## 防线

新向量集把两段/判别/边界形态钉进成员级测试；教训归 lesson 09 族（「同源」标签须逐句对读 oracle body 算法而非 javadoc prose——评审 minor-b 实证 prose 不足以暴露 ≥3 dot 分歧）。
