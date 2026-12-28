# serial 包

编码规则模式模板渲染 + 序列段推进纯投影包。契约来源：
`nop-sys-dao/src/main/java/io/nop/sys/dao/coderule/DefaultCodeRule.java` 与
`.../seq/SysSequenceGenerator.java`
（探针 `.../nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）。

- 模板 token：`Lit`/`Var`（INV-S2，`parse_pattern`——结构切分，未闭合
  `{@` 字面量透传；变量名闭集校验在 render 逐变量处发生，上游 resolve 时点）。
- 九变量闭集（INV-S1）：year(4)/month/dayOfMonth/hour/minute/second(2) +
  randNumber:N + seq:N + prop:path[,len]；`MAX_COUNT=20`。
- `render`（INV-S6）：日期源注入（`DateTimeParts`）、seq/rand 值注入
  （`RuleVars`）；未知变量 → `EUnknownVariable`；seq 超宽 →
  `ESeqValueExceed`（不静默回绕）；`EBadOption`/`EValueMissing` 错误面。
- `SeqItem`（INV-S7~S10）：`take` 段内窗口推进、`sync_from_db` DB 段装载
  纯投影、`copy_config_from` SEQ_DEFAULT 回退项（cacheSize 强制 0）。
- 无重置周期实现：maxValue/resetType 为上游 schema-only 未实现列，不移植。
- DB 原子分配/随机源 = 宿主（Non-Goals）。
