---
status: active
mission: nop-kernel-runtime
work-item: M1-WI1
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-28-0200-wi1-nop-serialization-plan nop-serialization module（Value↔JSON/XML/YAML 编解码 + Jackson 多态语义保真/降级）

> Source: `docs/roadmaps/nop-kernel-runtime-roadmap.md` M1-WI1；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1 表行 `nop-serialization`；Evidence: `docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md`（方案裁决 A3+A2/INV-S2/INV-S3、JSON 陷阱表、scratch 原型 9-10 test 四后端绿）
> Related: deps nop-first-batch WI4（`modules/nop-core` value 包 = `Value`/`Dec` 已交付）；`examples/prototypes/porting_verify/serialization/serialization.mbt`（367 行：Value⇄Json codec + 内存 VFS 雏形——VFS 归 WI2，本期不提升）

## Current Baseline

- `modules/nop-core/src/value/`（Value enum/Dec/双轨 equals/JSON repr，10 test 四后端绿）；`modules/nop-core/src/error/`（ErrCtx/suberror/ErrorCodeRegistry）。
- 原型 `serialization.mbt`：`Value::to_json`/`value_from_json`/`value_from_json_text`/`json_round_trip`（整值 Double→VInt 回退、非整值 VStr 文本承载）+ `JsonCodecError`；VFS 部分（normalize_path/InMemoryVfs/tenant_path）为 WI2 范围。
- Evidence 裁决：JSON 主路径 A3（`Value⇄Json` 通用 codec）+ 热路径 A2 手写映射表补充 + INV-S2 多态类型标签编译期注册表（`type` 字段显式匹配，漏 variant 编译期报错）+ INV-S3 显式宽松绑定开关；YAML 子集 → 同一 Json/Value 出口（Y1）；XML → 事件流 → `XNode` enum 树（B2，x: 前缀字符串约定非 namespace 机制）；命名策略语料无自定义实现（字段名 1:1）。derive(ToJson/FromJson) 不用于协议。
- workspace `moon.work` members 含 `modules/*`；全树四后端基线绿（wasm 551/js 514/wasm-gc 508+4/native 554+2）。

## Goals

- 新 module `modules/nop-serialization/`（moon.mod §4.4 元数据、`source = "src"`），子包划分（初版）：
  - `src/json/`：`Value⇄Json` codec 提升 + 完善（整值回退/非整值 VStr、INV-S3 宽松绑定开关参数化、`JsonCodecError` 走 nop-core error 域 suberror 规范）。
  - `src/poly/`：INV-S2 多态类型标签编译期注册表——`type` 标签→构造器分派表 API（每 family 显式注册，漏 variant 编译期/测试期报错；对齐 Jackson `@JsonTypeInfo`+`@JsonTypeName` 语义的保真/降级说明落到包 README）。
  - `src/xml/`：最小 `XNode` enum 树（tagName/属性/children + `x:` 前缀约定辅助）+ 手写事件流解析器（looseMode 容错 + `xml:space` 空白语义对齐证据行号口径，范围限本 WI：良构 XML 解析 + `Value` 互转，xdef/xmeta 声明式绑定留后续 WI）。
  - `src/yaml/`：声明式 YAML 子集（map/seq/scalar/引用转义）→ `Value` 出口（Y1；注释/锚点/多文档等超子集特性显式降级并在 README 声明）。
  - `src/record/`：记录编解码骨架（record 字段序 + 值 ↔ 上述 codec 的行式/定界编解码 API，供后端持久化/交换面后续复用——最小 API + 测试）。
- 每包发布要件：INV 注释头（承接 Evidence 裁决不变量，不新造）、README.mbt.md（职责/包布局/契约来源/保真-降级表）、`moon info` 重生成 `pkg.generated.mbti`。
- module README.mbt.md 正式化（从脚手架占位）。
- 四后端全绿 + workspace 全树门禁不回退（基线计数 + 新增测试）；原 `examples/` 原型不动（WI 系列完结后统一切换 import）。

## Non-Goals

- xdef/xmeta 声明式绑定、BeanModelBuilder 对应面（后续 WI）；Excel/OOXML（独立 module 族）；VFS（WI2）；proto 等其他格式；derive(ToJson/FromJson) 协议化；A2 手写映射表热路径（本期仅落 poly 注册表 API 与一个示例 family，ORM 元模型热路径留后续）。

## Task Route

- Type: `implementation`（新 module：原型提升 + Evidence 方案落地）
- Owner Docs: `docs/architecture/nop-moonbit-module-map.md` §6.1（状态列如需同步「已提升」口径按 §6 检查清单）；`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-serialization && moon test --target all` |
| `moon-info` | `cd modules/nop-serialization && moon info`（重生成 pkg.generated.mbti） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-kernel-runtime/2026-12-28-0200-wi1-nop-serialization-plan.md` |

## Phase 1 — module 脚手架 + json/poly 包

Targets: `modules/nop-serialization/{moon.mod, README.mbt.md, src/json/*, src/poly/*}`, `moon.work`（如需 members 增补——已含 modules/* 则不动）, 本计划

- [x] Add: module 脚手架 + `src/json/` 提升（Value⇄Json + 陷阱语义 + INV-S3 开关 + error 域规范）+ 原型测试向量随迁扩充。
- [x] Add: `src/poly/` INV-S2 注册表 API + 示例 family + 穷尽性测试。
- [x] Proof: 成员级四后端绿；`moon info` 重生成。

Exit Criteria:

- [x] json/poly 包四后端绿；INV 注释/README/mbti 就位。

## Phase 2 — xml/yaml/record 包 + 全树验证

Targets: `src/xml/*, src/yaml/*, src/record/*`, owner doc 状态同步, 本计划

- [x] Add: xml（XNode 树 + 事件流解析 + Value 互转）、yaml（声明子集 → Value）、record（最小行式编解码）三包 + 测试。
- [x] Proof: 全树 `moon test --target all` 计数不回退且新增全绿；`moon-check/age-docs/plan-check` exit 0；原 `examples/` 原型未动。

Exit Criteria:

- [x] 五包就位、全树四后端绿、发布要件齐。

## Phase 3 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照 Evidence 裁决逐项 + 门禁复跑 + 原型不动核验）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-wi1kr-1-1 exit=0 payload=dca9026759edd28506a6c1b836f53f834a761e63340f5159b79bf078c2974a65
- pass moon-check-all exec-wi1kr-1-2 exit=0 payload=dca9026759edd28506a6c1b836f53f834a761e63340f5159b79bf078c2974a65
- pass moon-fmt exec-wi1kr-1-3 exit=0 payload=dca9026759edd28506a6c1b836f53f834a761e63340f5159b79bf078c2974a65
- pass moon-test-all exec-wi1kr-1-4 exit=0 payload=dca9026759edd28506a6c1b836f53f834a761e63340f5159b79bf078c2974a65
- pass moon-test-member exec-wi1kr-1-5 exit=0 payload=dca9026759edd28506a6c1b836f53f834a761e63340f5159b79bf078c2974a65
- pass moon-info exec-wi1kr-1-6 exit=0 payload=dca9026759edd28506a6c1b836f53f834a761e63340f5159b79bf078c2974a65
- pass age-docs exec-wi1kr-1-7 exit=0 payload=dca9026759edd28506a6c1b836f53f834a761e63340f5159b79bf078c2974a65
- pass plan-check exec-wi1kr-1-8 exit=0 payload=dca9026759edd28506a6c1b836f53f834a761e63340f5159b79bf078c2974a65
- payload dca9026759edd28506a6c1b836f53f834a761e63340f5159b79bf078c2974a65 base=187da230e8b08388a3d3d7b007a0690cd1cae7f8 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-kernel-runtime/2026-12-28-0200-wi1-nop-serialization-plan.md","modules/nop-serialization/moon.mod","modules/nop-serialization/README.mbt.md","modules/nop-serialization/src/json/json.mbt","modules/nop-serialization/src/json/moon.pkg","modules/nop-serialization/src/json/README.mbt.md","modules/nop-serialization/src/poly/moon.pkg","modules/nop-serialization/src/poly/poly.mbt","modules/nop-serialization/src/poly/README.mbt.md","modules/nop-serialization/src/record/moon.pkg","modules/nop-serialization/src/record/README.mbt.md","modules/nop-serialization/src/record/record.mbt","modules/nop-serialization/src/xml/convert.mbt","modules/nop-serialization/src/xml/moon.pkg","modules/nop-serialization/src/xml/README.mbt.md","modules/nop-serialization/src/xml/xml.mbt","modules/nop-serialization/src/yaml/moon.pkg","modules/nop-serialization/src/yaml/README.mbt.md","modules/nop-serialization/src/yaml/yaml.mbt","moon.work"]

## Independence Record

- Plan author: lead · Plan review: wi1kr-plan-reviewer · Executor: wi1kr-executor · 复审: wi1kr-reverifier · Closure audit: wi1kr-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-2026-12-28-0200-wi1-nop-serialization-plan-1-c3d5b9e1 to wi1kr-plan-reviewer
- 2026-12-28：iteration 1，共识 pass #review-20261228-2026-12-28-0200-wi1-nop-serialization-plan-1-c3d5b9e1
  （2 项必需修正后通过：①BLOCKING——moon.work 为显式 10 members 列表不含新 module，基线句纠正 + Phase 1 显式增补 checkbox（否则 test-all 静默不覆盖）；②BLOCKING——nop-core value.mbt:319-385 已有 Value::to_json/value_from_json（含 VDec repr），codec 谱系裁决取 (b) 包装扩展：src/json 不重定义 to_json（避免外来类型方法冲突/双谱系），包装复用 + INV-S3 开关/文本入口/error 域/poly 协作扩展，VDec repr 往返语义沿用并留 Deferred。裁决确认：单 WI 五包划分与 Evidence 裁裁逐项对齐（yaml=Y1 声明子集、xml=良构+事件流、xdef 绑定留 WI13 下游、record=最小 API、A2 热路径延后）；「引用转义」措辞改「引号标量」；依赖/包装要件/verify 键与 WI4 先例一致。）

## Execution

- Executor: wi1kr-executor
- Executed: 2026-12-28（冷启动独立执行）

- **Phase 1 脚手架 + json/poly**：新 module `modules/nop-serialization/`（moon.mod §4.4 元数据齐备，`source = "src"`、`repository = ""` 沿用 nop-core 先例、`license = "MIT"`、`preferred_target = "wasm"`、`import { "entropy-cloud/nop-core@0.1.0" }`）+ module README.mbt.md；`moon.work` members 显式增补 `modules/nop-serialization`（裁决①：显式 11 行成员表，未列成员将被 test-all 静默跳过，增补在表尾与既有交付顺序一致）。`src/json/`（裁决② wrap-and-extend）：`to_json`/`from_json`/`round_trip` 均为对 `entropy-cloud/nop-core/value` codec 的显式转发包装（不重定义 `Value::to_json`，VDec repr 往返语义沿用）；扩展 `value_from_json_text(text~, options~)`（INV-S3 显式开关：`JsonCodecOptions { lenient }` 默认 strict；重复键裁决因标准库 `@json.parse` 以 Map 承载、解析期即去重而必须在**文本级**前置扫描——`check_duplicate_keys_text` 引号/转义感知扫描原文键位，strict 报 `JsonDuplicateKey("$.a")` 定位路径、lenient 放行 last-wins；语法错误两模式均显式报 `JsonDecodeFailed`）；`JsonCodecError` 域 suberror（nop-core error 域规范）；原型 9-10 test 陷阱向量随迁改造（2^53+1 精度、非整数 → VDec 精确承载而非 VStr——nop-core 实际 Value 带 VDec，prototype 的 VStr 承载已按现值谱系升级，"非整数文本承载"语义由 VDec repr 继承），9 test。`src/poly/`（INV-S2）：`PolyFamily` tag→ctor 注册表（重复 tag/kind 反查冲突 fail-fast）、`decode`/`encode` `type` 字段语义、`PolyError` 五变体显式分类；示例 family `shape`（circle/side-square）：`shape_tag` 穷尽 match（漏 variant 编译期报错）+ 注册表完备性测试（漏注册运行期失败）；包 README 附 Jackson `@JsonTypeInfo` 保真/降级表；6 test。工具链事实增补：顶层 `pub typealias` 解析非法（函数类型改内联拼写）；enum/suberror 带 label 字段仅 suberror 支持 label 传参，enum 构造器按位置。
- **Phase 2 xml/yaml/record + 全树验证**：`src/xml/`（B2）：`XNode` enum（`Elem(XElem{tag,attrs,children})`/`Text`）+ 手写事件流解析（注释/PI 跳过、CDATA、具名+数字实体、行列定位、`xml:space="preserve"` 祖先继承 vs 纯空白丢弃、`XmlOptions.loose` 容错：EOF 未闭合自动闭合/裸 `&` 字面/未引号属性值；错配闭合/多根两模式均报错）+ `x:` 前缀约定辅助（`prefix_of` 恰一冒号、`x_attr(local_name~)`）+ `xnode_to_value`/`value_to_xnode` 双向转换 + 序列化转义往返；9 test（含 degradation：DOCTYPE/多根/未知实体 strict 拒绝面）。`src/yaml/`（Y1）：声明子集 block map/seq（`- ` 内联 map 首键经虚拟行重写）/plain scalar 自动定型（bool/null/VInt/VDec/VStr）/引号标量（双引号转义 + 单引号 `''`）/注释跳过（引号内 `#` 不误删）→ `Value` 单出口；超范围（锚点/别名/tag/多文档/flow/块标量，含行内形态）引号外全行扫描显式报 `YamlUnsupported(feature, line)`（INV-Y）；与 JSON 出口对拍恒等测试；7 test。`src/record/`：`RecordRow` 有序字段行 + `RecordCodec` 定界行编码（值经 json 标量出口转义 + 引号感知切分，VInt/VDec repr 保真）；错误面 arity/非标量/坏值显式分类；4 test。
- **owner doc 同步**：`docs/architecture/nop-moonbit-module-map.md` §6.1 `nop-serialization` 行状态「方案+scratch」→「已提升为正式 module」（五包 35 测试四后端绿、codec 谱系=包装扩展、原型保留不动），与首批 10 module 行口径一致。
- **验证记录（实跑，2026-12-28）**：`moon check --deny-warn` exit 0、`--target all` exit 0、`moon fmt --check` exit 0、`moon test --target all` exit 0——全树 wasm **586** / wasm-gc **543+4 unsupported** / js **549** / native **589+2 unsupported**（基线 551/508+4/514/554+2 各 +35，零回退）；成员级 `cd modules/nop-serialization && moon test --target all` 四后端全绿，包级计数 json 9 / poly 6 / xml 9 / yaml 7 / record 4 = **35 新增测试**，四后端一致；`moon info` 重生成五包 `pkg.generated.mbti`（`.gitignore` 惯例不入库）；age-docs 三检查 exit 0；`check-plan-receipt-format` exit 0（0 malformed）；`plan-status --check` exit 0（pending-reverify 符合预期）；`git diff examples/` 为空、`git status examples/` 无条目——原型未动；Nop 侧零触碰。
- **偏差注记**：①非整数数值语义按裁决②升级为 VDec repr 精确承载（nop-core 实际 Value 含 VDec），prototype 的 VStr 降级仅存于原型文件不动；②INV-S3「未知属性容忍」在动态 Value 层投影为重复键裁决（Value 对键天然全量吸收、无拒绝面），已在 json 包 README 声明与 `CFG_JSON_PARSE_IGNORE_UNKNOWN_PROP` 的形态对应；③`moon.work` 增补位置在表尾（成员表非字典序，按交付顺序追加），与裁决①的显式增补要求一致。


- 2026-12-28：复审 pass #reverify-wi1kr-reverifier-1-6077d524（wi1kr-reverifier 冷启动独立：谱系②包装扩展核验通过——src/json 无 Value::to_json 重定义、显式转发 nop-core codec + INV-S3/文本入口/error 域扩展；五包 35 测试四后端实跑全绿 586/543+4/549/589+2 零回退；五包实质对照 Evidence 裁决无漂移；发布要件齐（INV/README×5/module README/mbti 重生成无 diff）；moon.work 仅一行增补；原型未动；门禁全复跑 exit 0。2 项非阻塞 flag：payload 需收口时重快照（执行后计划文档编辑致漂移，收口定点为准）；模块目录待交付 commit）
## Closure
- dispatch audit #audit-20261228-2026-12-28-0200-wi1-nop-serialization-plan-1-9e4f1a77 to wi1kr-closure-auditor
- accepted #audit-20261228-2026-12-28-0200-wi1-nop-serialization-plan-1-9e4f1a77: 2026-12-28 closure audit pass（wi1kr-closure-auditor 冷启动独立，异于 plan author/reviewer/executor/reverifier）：快照复现 base=187da230 一致（payload=dca9026759edd28506a6c1b836f53f834a761e63340f5159b79bf078c2974a65 22 paths 逐项恒等）、谱系②核验（src/json 无 Value::to_json 重定义，free-function 包装转发）、五包 35 测试四后端全绿（586/543+4/549/589+2 零回退）、抽样测试/门禁复跑 exit 0（moon check/fmt/age-docs 三检）；moon.work 显式增补、发布要件齐（INV×5/README×5/mbti）；复审回执 #reverify-wi1kr-reverifier-1-6077d524 在 Execution；F-1 proof 行规范化修正（空 base/重复 paths 为 coordinator 编辑事故，已修并定点复现）。payload=dca9026759edd28506a6c1b836f53f834a761e63340f5159b79bf078c2974a65 ownership=whole-files



## Deferred But Adjudicated

（xdef/xmeta 声明式绑定 → 后续 meta-model WI；A2 ORM 热路径映射表 → 消费方 WI；Excel/OOXML → 独立 module 族；VFS → WI2）
