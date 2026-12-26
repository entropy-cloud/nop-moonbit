---
id: ISS-0006
title: "反射元数据规范 §4「独立生成包 impl BeanOps for T」编译不过，pub(all)/pub(open)/derive 前提未实测"
status: open
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "PB1：第三方包 impl 外部 trait for 外部类型报 [4061] Cannot implement foreign trait … for foreign type；PB2a：pub trait 是只读 sealed，其他包无法实现（[4145]）；PB4d：constructor 的 struct 字面量构造要求类型为 pub(all)（仅 pub 报 [4036]），INV-R4 未写这条校验；PB5b：自定义 trait 不可 #derive（[4077]）；PB8：moonbit-community/yaml 存在，R-3 的前提过期。规范头部状态为「方案」却以现在时写入 architecture。"
expected: "设计所依赖的每条语言语义都有入库的编译证据；不可行的形状在规范里标 [U] 或改写。"
evidence: "报告 §2 PB1–PB8、§4.3 A-01/A-02；examples/audit_probes 的 pb1_*、pb2a_*、pb4*、pb5_*、scripts/pb8_yaml_library.sh。PB1b 给出可行形状：生成包内用本地 newtype 包装并 pub impl，再以 &BeanOps 注册，四后端通过；发现编号 A-01 A-02。"
links: ["docs/roadmaps/porting-difficulties-roadmap.md WI37", "docs/audits/2026-12-26-reflection-metadata-design-review.md"]
---
Next action: WI37 开工前修订规范：§4 改为 newtype 包装形状或把 impl 生成回 owner 包；INV-R4 增加 constructor 要求 pub(all)、BeanOps 必须 pub(open)；S4 由「挂起」改「否决」；R-3 记录 PB8 结果；把 R-1/R-2 的验证任务写进 WI37 的 roadmap 行。

状态 `open`：等人工 triage。进度只在本 issue 的 carrier（roadmap 复选框或 fixing plan）上体现。
