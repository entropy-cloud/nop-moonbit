# nop-serialization

`entropy-cloud/nop-serialization` 是 nop 平台 MoonBit 移植的序列化底座 module：以 `entropy-cloud/nop-core` 的 `Value` enum 为唯一动态值出口，提供 JSON / XML / YAML / 记录（record）四类编解码与 Jackson 多态类型标签的编译期注册表面。

## 包布局（`source = "src"`）

- `json`（`entropy-cloud/nop-serialization/json`）：`Value⇄Json` codec——包装复用 nop-core 的 `Value::to_json`/`value_from_json`（不重定义谱系），扩展文本入口 `value_from_json_text`（INV-S3 显式宽松/严格开关、重复键裁决）、`JsonCodecError` 域 suberror、整值 `VInt` 回退与非整数 `VDec` repr 承载语义的陷阱向量测试。
- `poly`（`entropy-cloud/nop-serialization/poly`）：INV-S2 多态类型标签编译期注册表——每 family 显式注册 tag→构造器，分派走运行期查找 + 注册表完备性测试（漏 variant 的 tag arm 由示例 family 的穷尽 `match` 在编译期拦截）；`shape`（circle/square）示例 family 对齐 Jackson `@JsonTypeInfo`+`@JsonTypeName` 语义，保真/降级表见包 README。
- `xml`（`entropy-cloud/nop-serialization/xml`）：最小 `XNode` enum 树（tag/attrs/children）+ 手写事件流解析器（良构 XML、looseMode 容错、`xml:space` 空白语义、`x:` 前缀字符串约定——非 W3C namespace 机制，INV-S4）+ `XNode⇄Value` 双向转换。
- `yaml`（`entropy-cloud/nop-serialization/yaml`）：声明 YAML 子集（block map/sequence/scalar、引号标量、注释跳过）→ `Value` 出口（INV-Y）；锚点/别名/多文档/flow 风格/块标量显式报 `YamlUnsupported` 降级。
- `record`（`entropy-cloud/nop-serialization/record`）：最小记录编解码——有序字段名/值行 ↔ 定界符行式编码，值经 json codec 标量出口转义。

依赖方向：五个包均依赖 `entropy-cloud/nop-core/value`（`json` 另依赖 stdlib `moonbitlang/core/json`）；无外部 I/O 依赖，四后端可用。

## 契约来源

- Evidence 裁决与不变量（INV-S1–S5、INV-Y、`x:` 前缀约定、YAML 子集 Y1）：`docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md`。
- codec 谱系裁决 (b) 包装扩展（`src/json` 不重定义 `Value::to_json`，复用 nop-core codec）与 VDec repr 往返语义：本计划 Draft Review Record。
- 包命名与发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §3/§4/§6；module 拆分与依赖边：`docs/architecture/nop-moonbit-module-map.md` §6.1 行 `nop-serialization`。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                 # workspace 全树四后端
cd modules/nop-serialization && moon test --target all   # 成员级四后端
```
