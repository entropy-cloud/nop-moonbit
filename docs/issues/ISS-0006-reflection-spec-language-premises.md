---
id: ISS-0006
title: "反射元数据规范 §4「独立生成包 impl BeanOps for T」编译不过，pub(all)/pub(open)/derive 前提未实测"
status: exited
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/analysis/2026-12-26-1400-docs-design-deep-audit.md
  captured_at: 2026-12-26T14:07:00+08:00
observed: "PB1：第三方包 impl 外部 trait for 外部类型报 [4061] Cannot implement foreign trait … for foreign type；PB2a：pub trait 是只读 sealed，其他包无法实现（[4145]）；PB4d：constructor 的 struct 字面量构造要求类型为 pub(all)（仅 pub 报 [4036]），INV-R4 未写这条校验；PB5b：自定义 trait 不可 #derive（[4077]）；PB8：moonbit-community/yaml 存在，R-3 的前提过期。规范头部状态为「方案」却以现在时写入 architecture。"
expected: "设计所依赖的每条语言语义都有入库的编译证据；不可行的形状在规范里标 [U] 或改写。"
evidence: "报告 §2 PB1–PB8、§4.3 A-01/A-02；examples/audit_probes 的 pb1_*、pb2a_*、pb4*、pb5_*、scripts/pb8_yaml_library.sh。PB1b 给出可行形状：生成包内用本地 newtype 包装并 pub impl，再以 &BeanOps 注册，四后端通过；发现编号 A-01 A-02。"
links: ["docs/roadmaps/porting-difficulties-roadmap.md WI37", "docs/audits/2026/2026-12-26-reflection-metadata-design-review.md"]
---

终局处置：fixed（fixing plan `docs/plans/standalone/2026-12-26-1530-reflection-naming-spec-revision-plan.md`，work-item `local:audit-fix-04`）。`docs/architecture/reflection-metadata-codegen.md` 已按实测修订：§4 生成形状改为生成包内本地 newtype 包装 + `pub impl` + `&BeanOps` 注册（PB1 `[4061]` / PB1b 四后端 / PB2a `[4145]`，`BeanOps` 为 `pub(open)`）；INV-R4 增补 `constructor` 要求 `pub(all)`（PB4d `[4036]`）；§1.1 S4 改「否决」（PB5b `[4077]`）；R-1 宏替代路线关闭、R-2 改记 `&BeanOps` 形状已实测可行（WI37 保留分派性能验证）、R-3 改记 `moonbit-community/yaml@0.0.10` 存在且规范文件维持 YAML 形态（PB8）。验证：`examples/audit_probes/run-all.sh` 复跑本范围 B 区探针全部 `[matches]`；单点复核 `moon check --deny-warn pb1_gen`（[4061]）、`moon test --target all pb1b_gen_wrapper`、`pb2a_readonly_trait_plugin`（[4145]）、`pb4c_readonly_construct`（[4036]）、`pb4d_immutable_field_write`（[4087]）、`pb5_derive_custom`（[4077]）、`scripts/pb8_yaml_library.sh` 与预期一致。记录冻结，observed/evidence 不再改。
