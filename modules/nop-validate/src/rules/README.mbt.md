# rules — 内置规则库 + 组合子 + 条件触发（INV-V3）

`entropy-cloud/nop-validate/rules` 是对 nop-core Value 字段的内置规则库（xmeta validate
字段/字典/范围/必填职责的最小通用面）+ 规则组合（and/or/not）+ 条件 when 触发
（record-mapping `field.when + mandatory` 语义的通用化——条件数据化）。组合
`nop-core/value` + `nop-validate/error`。

## 职责

- **规则面**（`Rule` enum，bounds 用 nop-core Value 承载跨型数值比较）：
  - `Required`：None/VNull 判缺失（长度规则不承担必填语义，`MaxLen` 对缺值满足）。
  - `Min`/`Max`/`MinMax`：`value_compare` 跨型（VInt/VDec）数值边界；不可比（None 比较
    结果）= 不满足，显式拒绝不静默放行。
  - `MinLen`/`MaxLen`/`MinMaxLen`：VStr 长度；非字符串长度面为 0。
  - pattern 子集：`PatternLiteral`（全等）/`PatternPrefix`（`^x`）/`PatternSuffix`
    （`x$`）/`PatternFull`（`^x$`）/`PatternContains`；**完整 regex 降级声明**——元字符
    按字面匹配、不构造正则引擎（nop-jpath 同款先例），`pattern_has_regex_meta` 显式
    判定面。
  - `EnumOf`：dict→enum 最小映射（值 ∈ 允许集，`value_eq` 跨型判等）。
  - `Custom(name, pred)`：谓词注入，错误码 `custom.<name>`。
- **组合子**：`AllOf`=and（逐子规则执行，collect-all 一次收集全部失败）、`AnyOf`=or
  （有满足即过，全不满足单条 `any` 错）、`NotOf`=not（内层满足即违规）。
- **条件 when 触发**：`When(cond, rule)`——`cond(字段值, record context)` 成立才执行
  内层规则（条件读兄弟字段，如 `type == "refund"` 才必填 `refundAccount`）；条件不成立
  跳过（不触发不校验）。`satisfied` 纯函数面（无 collector）供组合判定复用。
- **执行**：`check_rule(rule, value, context~, path~, collector~)` 显式收集器参数；
  fail_fast collector 下首错经 nop-validate/error 桥接 raise。错误码族：required/range/
  length/pattern/enum/custom.*/not/any。

## 保真 / 降级

| 面 | 上游职责 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| xmeta 字段/必填/范围/字典 | xmeta validate 全量 | required/range/enum 最小通用面 | ✅ 最小通用面；本体 → nop-xlang/nop-xdefs（Deferred） |
| record-mapping 条件校验 | `field.when + mandatory` 表达式 DSL | `When` 条件 fn + record context | ✅ 语义通用化；表达式 DSL 本体 Deferred |
| 完整 regex | Java `Pattern` | 子集 + 元字符字面匹配 | ⬇ 降级声明（`pattern_has_regex_meta`） |
