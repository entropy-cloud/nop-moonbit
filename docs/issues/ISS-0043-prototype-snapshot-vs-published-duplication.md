---
id: ISS-0043
title: 原型/示例证据快照与发布 module 的残留重复，归档待人类裁决
status: open
severity: low
source:
  kind: auto-discovered
  via: audit
  ref: docs/plans/nop-first-batch/2026-12-27-0215-wi18-example-import-switch-plan.md
  captured_at: 2026-12-27T01:41:06+08:00
observed: WI18 将 `examples/web/graphql_exec`、`examples/web/pg_crud`、`examples/prototypes/{eql_subset,state_machine}` 的调用点切换到发布 module 并删除了逐字节重复的实现，但 `examples/prototypes/`（7 个验证原型，含不再被任何包 import 的 `value_and_errors`）与 `examples/web/{graphql_exec,pg_crud}` 的示例面仍与 `modules/nop-*` 保持大段同源内容；两套文本会随时间漂移。
expected: 每一份同源实现/测试只在一个 surface 演进；证据快照的保留与归档由人类按 AGENTS 规则 10 裁决，不留无主重复。
evidence: "WI18 后 `git grep -l 'entropy-cloud/nop-moonbit/examples/prototypes' examples/` 为空（零包再 import 原型）；`examples/prototypes/value_and_errors` 仍含与 `modules/nop-core/src/{value,error}` 同源的 17 测试；`docs/` 下 104 份文档按文件+行号引用 `examples/prototypes`（169 份含 `examples/` 引用），删除会破坏大量证据锚点，故 WI18 只立记录不删包。对照处置：`examples/web/graphql_schema` 在 WI18 按「逐字节同、零独立内容、module 已携带同源 20 测试」整包删除，指南引用就地改指 `modules/nop-graphql-schema`（`docs/moonbit-guide/08-web-frameworks/09-graphql-schema.md` 的可运行命令已改写为 `cd modules/nop-graphql-schema && moon test --target all`）。"
links: [M6-WI18, ISS-0001]
---

残留重复清单（WI18 实测）：

- `examples/prototypes/value_and_errors` ↔ `modules/nop-core/src/{value,error}`（同源 17 测试 vs 17 测试；WI18 后不再被任何包 import，纯证据快照）。
- `examples/prototypes/{eql_subset,state_machine,delta_merge,ts_query,mqtt_codec,enum_vm}` ↔ 对应 `modules/nop-*`（同源实现/测试；`eql_subset`/`state_machine` 自 WI18 起 import 发布面 `entropy-cloud/nop-core/value`）。
- `examples/web/{graphql_exec,pg_crud}` 的 `users.mbt`/demo 面（有意保留的示例级内容，非逐字节重复；其通用部分已在 WI17/WI18 切至 `nop-postgres`/`nop-graphql-exec`）。

处置边界：归档与否 = 人类决定（AGENTS 规则 10；删除原型会破坏 104 份 docs 的按行号引用）。carrier：尚无 roadmap work item；建议在人类裁决前保持只读不动。
