# json — `Value⇄Json` codec（包装扩展）

`entropy-cloud/nop-serialization/json` 是 `Value` 与 JSON 的编解码入口。

## 职责

- **谱系唯一**：序列化/反序列化边界只走 `entropy-cloud/nop-core/value` 的 `Value::to_json`/`value_from_json`（本包 `to_json`/`from_json`/`round_trip` 为显式转发包装，不重定义、不另起谱系）。VInt 以 repr 输出精确整数文本；非整数数值以 repr 经 `VDec` 精确承载（INV-S1，VDec repr 往返语义沿用 nop-core）。
- **文本入口**：`value_from_json_text(text~, options~)`——`@json.parse(preserve_number_repr=true)` + 重复键裁决 + 委托 nop-core 解码。
- **INV-S3 显式宽松绑定开关**：`JsonCodecOptions { lenient : Bool }`，默认 strict（写死，不隐式）。strict：任何对象（含嵌套）出现重复键 → `JsonDuplicateKey`（携带 `$.a.b` 形式定位路径）；lenient：重复键放行，last-wins。语法错误两种模式都显式报错。动态 `Value` 对未知键天然全量吸收（无"未知属性"拒绝面），故键面宽容语义落在重复键裁决——与 Evidence `CFG_JSON_PARSE_IGNORE_UNKNOWN_PROP` 的"报错 vs 忽略"二选一同一形态。
- **错误域**：`JsonCodecError` 域 suberror（`JsonDecodeFailed(String)` / `JsonDuplicateKey(String)`），nop-core error 域规范（显式分类、`raise` 受检传播、可 `match` 判别，INV-S5）。

## 契约来源

- INV-S1/S3/S5：`docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md` §2/§5。
- codec 谱系裁决 (b) 包装扩展：本计划 Draft Review Record 裁决②。

## 保真 / 降级

| 面 | 语义 | 与 Java/Jackson 对齐 |
| --- | --- | --- |
| 整数值 | `VInt` 精确（repr 文本，>2^53 不丢精度） | 整数字面量读成 Long |
| 非整数数值 | `VDec` 精确承载（repr 经 `dec_parse`） | BigDecimal 语义；flow 层 Double repr 不可依赖的妥协由 VDec 收口 |
| 重复键 | strict 拒绝 / lenient last-wins | Jackson `STRICT_DUPLICATE_DETECTION` 开关的显式化 |
| 流式解析 | 一次性物化（Jackson `IJsonHandler` 事件面折叠） | 配置文件冷数据，可接受 |
