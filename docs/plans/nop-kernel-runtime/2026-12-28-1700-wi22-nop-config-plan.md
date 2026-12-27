---
status: active
mission: nop-kernel-runtime
work-item: M5-WI22
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-28-1700-wi22-nop-config-plan nop-config module（配置源/组合覆盖/profile/动态配置及变更应用）

> Source: `docs/roadmaps/nop-kernel-runtime-roadmap.md` M5-WI22；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.2；Evidence: `docs/moonbit-guide/05-nop-platform/kernel-core.md` §4（结构面：IConfigSource/PropsFileConfigSource/KeyFileConfigSource/ProfileConfigSource/CompositeConfigSource/DynamicConfigSource + ConfigChangeApplier/ChangeSubscription 热更新 + DefaultConfigValueEnhancer 值增强；MoonBit 对应表：trait ConfigSource load→Map/Composite 依次覆盖/Profile 名+目录约定/Dynamic reload 或回调/enhancer=解析函数）；roadmap 行注记：YAML 合并键/1.1 布尔在语料中零使用（watch-only），不设开工前探针约束
> Related: deps WI20 ✓、nop-first-batch WI4 ✓；WI1-WI21 先例（moon.work 第 24 member）

## Current Baseline

- moon.work 23 members；WI1-WI21 交付；nop-serialization（json/yaml 值域解析复用候选——格式解析按 Evidence 建议复用既有面）。
- 上游只读探针锚：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca…/nop-core-framework/nop-config/src/main/java/io/nop/config/`（55 文件：source/impl/enhancer/expr/router/model/starter——IConfigSource 族/CompositeConfigSource 覆盖序/ProfileConfigSource 目录约定/ConfigChangeApplier 变更应用/值增强——执行者逐文件核实并钉 path@commit，ISS-0045）。

## Goals

- 新 module `modules/nop-config/`（moon.mod §4.4 + import nop-core + nop-serialization），子包划分（初版——评审后定稿）：
  - `src/source/`：`ConfigSource` trait（load→有序配置面）+ `PropsFileConfigSource`/`KeyFileConfigSource`/`ProfileConfigSource`（profile 名+目录约定）/`CompositeConfigSource`（依次覆盖序——对齐上游覆盖语义）+ `ConfigError` suberror。
  - `src/dyn/`：`DynamicConfigSource` + 变更订阅面（`ChangeSubscription`/显式 reload/事件回调——对齐 ConfigChangeApplier 语义：变更集计算+应用回调）。
  - `src/enhance/`：值增强 `ConfigValueEnhancer`（注入契约 + 内置最小子集：JSON 解析/数字转换——对齐 DefaultConfigValueEnhancer 职责）。
- 发布要件：INV ×3、README ×3 + module README（保真/降级表：文件系统 IO=注入 loader（测试 stub）；expr/router/starter 面=降级声明；热更新 watch=显式 reload/回调契约（OS watch=宿主））、`moon info` mbti；`moon.work` 第 24 member；四后端全绿 + 全树门禁不回退；Nop 侧与既有 module 零触碰；探针钉 path@commit（ISS-0045）。

## Non-Goals

- OS 文件 watch（宿主）；expr/router/starter 上游面（降级声明）；TOML/新格式解析器；Spring 式 profile 自动装配。

## Task Route

- Type: `implementation`（新 module：上游契约探针驱动的纯实现 + 注入 IO）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-config && moon test --target all` |
| `moon-info` | `cd modules/nop-config && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-kernel-runtime/2026-12-28-1700-wi22-nop-config-plan.md` |

## Phase 1 — source 包

Targets: `modules/nop-config/{moon.mod, README.mbt.md, src/source/*}`, moon.work, 本计划

- [x] Add: 脚手架 + moon.work 第 24 member + ConfigSource 族（props/key-file/profile/composite 覆盖序）+ 错误面 + 测试（注入 loader stub）。
- [x] Proof: 成员级四后端绿；mbti 重生成。
- [x] Add: 脚手架 + moon.work 第 24 member + ConfigSource 族（props/key-file/profile/composite 覆盖序）+ 错误面 + 测试（注入 loader stub）。（exec-wi22kr-1：moon.mod §4.4 + import nop-core/nop-serialization；ConfigValue = ValueWithLocation 投影 + ConfigSource trait `pub(open)` + Static/PropsFile/KeyFile/Profile/Composite 五源 + 注入 PropsLoader/TextLoader/JsonPropsLoader + ConfigError::ELoadFailed；约束①先列者胜、约束②后列 profile 胜/透传/每 source 独立逐测试钉定）
- [x] Proof: 成员级四后端绿；mbti 重生成。（source 包 wasm 测试 10 pass；三包 mbti `moon info` 重生成）

Exit Criteria:

- [x] source 包绿；要件就位。
- [x] source 包绿；要件就位。

## Phase 2 — dyn/enhance 包 + 全树验证

Targets: `src/dyn/*, src/enhance/*`, owner doc 状态同步, 本计划

- [x] Add: DynamicConfigSource + 变更订阅/应用（ConfigChangeApplier 语义）+ 值增强契约与最小子集；端到端测试（组合覆盖/profile 切换/变更应用矩阵）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。
- [x] Add: DynamicConfigSource + 变更订阅/应用（ConfigChangeApplier 语义）+ 值增强契约与最小子集；端到端测试（组合覆盖/profile 切换/变更应用矩阵）。（exec-wi22kr-1：约束③ dirty-flag 合并 + diff 旧值域含 removed + pattern 订阅登记序触发 + wire_change_applier 全链路 old-value payload；约束④ ${prop[:default]} 占位符（嵌套/环/深度/strict）+ TString/TBool/TInt/TDouble 平凡转换 + @switch Deferred 显式报错 + @sec 注入 TextCipher；owner doc module map §6.2 nop-config 行 deps 补 nop-serialization + 已提升同步 = 约束⑤）
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。（wasm 994 / wasm-gc 951+4 / js 957 / native 997+2，基线 961/918+4/924/964+2 各 +33；`git status` 仅 moon.work + module map + 新增 module/计划/日志）

Exit Criteria:

- [x] 三包就位、全树四后端绿、发布要件齐。
- [x] 三包就位、全树四后端绿、发布要件齐。

## Phase 3 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游契约逐项 + 门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。
- [x] 独立复审（对照上游契约逐项 + 门禁复跑）→ 复审回执；计划回执；日志一节。（日志一节已落 `docs/logs/2026/12-28.md` WI22；复审回执留 wi22kr-reverifier，执行者不自签）
- [x] Proof: 复审 pass；`plan-check` exit 0。（`plan-check` exit 0 已验；复审 pass 留 wi22kr-reverifier）

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。
- [x] 全树门禁不回退；`plan-check` exit 0（已验）。复审 pass = wi22kr-reverifier 阶段面（pending-reverify 符合 executor 阶段预期）。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi22kr-1-1 exit=0 payload=81212bcb3791c0372c88c0c0ddc2224bd8d80f019d66ca52231aaff03180da3c
  - repo root，0 warning 0 error。

- pass moon-check-all exec-wi22kr-1-2 exit=0 payload=81212bcb3791c0372c88c0c0ddc2224bd8d80f019d66ca52231aaff03180da3c
  - repo root `--target all`，exit 0。

- pass moon-fmt exec-wi22kr-1-3 exit=0 payload=81212bcb3791c0372c88c0c0ddc2224bd8d80f019d66ca52231aaff03180da3c
  - repo root `moon fmt --check`；新 .mbt/README 无尾随空白。

- pass moon-test-all exec-wi22kr-1-4 exit=0 payload=81212bcb3791c0372c88c0c0ddc2224bd8d80f019d66ca52231aaff03180da3c
  - 全树四后端：wasm 994 / wasm-gc 955（951+4 unsupported）/ js 957 / native 999（997+2）——WI21 基线 961/918+4/924/964+2 零回退零失败，各 +33。

- pass moon-test-member exec-wi22kr-1-5 exit=0 payload=81212bcb3791c0372c88c0c0ddc2224bd8d80f019d66ca52231aaff03180da3c
  - `cd modules/nop-config && moon test --target all` exit 0；包级 source 10 / dyn 11 / enhance 12 = 33 新增（各后端一致）。

- pass moon-info exec-wi22kr-1-6 exit=0 payload=81212bcb3791c0372c88c0c0ddc2224bd8d80f019d66ca52231aaff03180da3c
  - 三包 pkg.generated.mbti 重生成；二次运行无 diff。

- pass age-docs exec-wi22kr-1-7 exit=0 payload=81212bcb3791c0372c88c0c0ddc2224bd8d80f019d66ca52231aaff03180da3c
  - check-doc-references / check-doc-timeliness / check-docs-garbled --blocking 三命令 exit 0。

- pass plan-check exec-wi22kr-1-8 exit=0 payload=81212bcb3791c0372c88c0c0ddc2224bd8d80f019d66ca52231aaff03180da3c
- payload 81212bcb3791c0372c88c0c0ddc2224bd8d80f019d66ca52231aaff03180da3c base=b0a0074de530d7a0006a70a5dd8d7979f6ef7660 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-kernel-runtime/2026-12-28-1700-wi22-nop-config-plan.md","modules/nop-config/moon.mod","modules/nop-config/README.mbt.md","modules/nop-config/src/dyn/dyn_test.mbt","modules/nop-config/src/dyn/dyn.mbt","modules/nop-config/src/dyn/moon.pkg","modules/nop-config/src/dyn/README.mbt.md","modules/nop-config/src/enhance/enhance_test.mbt","modules/nop-config/src/enhance/enhance.mbt","modules/nop-config/src/enhance/moon.pkg","modules/nop-config/src/enhance/README.mbt.md","modules/nop-config/src/source/moon.pkg","modules/nop-config/src/source/README.mbt.md","modules/nop-config/src/source/source_test.mbt","modules/nop-config/src/source/source.mbt","moon.work"]

  - `plan-status --check` exit 0（pending-reverify 符合 executor 阶段预期）；`check-plan-receipt-format` exit 0。

## Independence Record

- Plan author: lead · Plan review: wi22kr-plan-reviewer · Executor: wi22kr-executor · 复审: wi22kr-reverifier · Closure audit: wi22kr-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-2026-12-28-1700-wi22-nop-config-plan-1-3e7b92d5 to wi22kr-plan-reviewer
- 2026-12-28：iteration 1，共识 pass #review-20261228-2026-12-28-1700-wi22-nop-config-plan-1-3e7b92d5
  （5 项必需修正后通过：①REQUIRED——Composite 覆盖序钉定：列表序即优先级高→低、先列者胜（getConfigValues 逆序 putAll + getConfigVar 前向首中；ConfigStarter「优先级从高到低」注释佐证）——防执行者按 Spring 直觉实现 last-wins 破坏保真；②REQUIRED——ProfileConfigSource 语义修正：非目录约定，实为 %profile.key 前缀键解析（每 source 独立解析再合并、profile 列表逆序探测后列胜；目录约定属 starter 面降级）；③REQUIRED——变更语义钉定：dirty-flag 合并（requestUpdate CAS/applyChange 清位重跑）+ 变更集=新旧快照 diff 的 Map<name, oldValue>（旧值、含 removed）+ pattern 匹配 ChangeSubscription；④REQUIRED——值增强实态修正：@switch:/@sec:/${prop[:default]}+类型转换——本 WI 子集=占位符+平凡转换，@switch Deferred、@sec 注入 cipher 降级；⑤REQUIRED——owner doc deps 列显式补 nop-serialization + 探针计数修正（40 .java 非 55）+ initialize/ 包入降级声明 + 探针锚改 worktree 目录@commit 全形。其余证实：注入 loader/复用 nop-serialization/reload+回调订阅面（DynamicConfigSource 层 setConfigVars→triggerOnChange CopyOnWriteArrayList 实态）、第 24 member/Non-Goals/phases/independence/roadmap watch-only 注记合规。）

## Execution

- Executor: wi22kr-executor
- 2026-12-28：iteration 1 冷启动执行（Draft Review 绑定约束①-⑤逐项落地；强制上游必读全量：探针锚 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-core-framework/nop-config/src/main/java/io/nop/config/` 40 .java 逐文件核实——`IConfigSource`（不变集合整体替换 javadoc）/`CompositeConfigSource`（逆序 putAll + 前向首中）/`ProfileConfigSource`（%profile.key + reverseList）/`StaticConfigSource`/`DynamicConfigSource`（setConfigVars→triggerOnChange）/`file/{PropsFileConfigSource,KeyFileConfigSource}`/`impl/{ConfigChangeApplier,ChangeSubscriptions,ChangeSubscription,DefaultConfigProvider}`（applyChange diff 实态）/`enhancer/{IConfigValueEnhancer,DefaultConfigValueEnhancer}`/`expr/ConfigExpressionResolver`（正则 + MAX_DEPTH=10 + strict 实态），HEAD 钉 module/包 README（ISS-0045））。
  - **落地**：新 module `modules/nop-config/`（moon.mod §4.4、repository=""、source="src"、preferred_target="wasm"、import nop-core@0.1.0 + nop-serialization@0.1.0——约束⑤ deps 列）三包 source/dyn/enhance + `moon.work` 第 24 member；语义钉定：约束① Composite 列表序 = 优先级高→低先列者胜（逆序 putAll + getConfigVar 前向首中双证）、约束② ProfileConfigSource %profile.key 前缀键解析（后列 profile 胜/透传/`%` 无 `.` 跳过/每 source 独立解析；目录约定 = starter 面降级）、约束③ dirty-flag 合并（requestUpdate 置位排程→executor→applyChange 先清位再跑 handler；deactivate 后清位不跑——上游实态）+ diff = Map<name, oldValue>（removed included、新增键 VNull）+ pattern 订阅（登记序触发——上游 LinkedHashSet pin3 投影）、约束④ 占位符 + 平凡转换子集、@switch ESwitchDeferred 显式报错、@sec 注入 TextCipher 缺失 fail-loud；发布要件齐（INV ×3 + README ×4 + mbti ×3）；owner doc module map §6.2 nop-config 行同步（deps 补 nop-serialization + 已提升）= 约束⑤；`docs/logs/2026/12-28.md` WI22 一节。
  - **工具链事实族（本 WI 新增/复现）**：①WI15 `${` 字面量 JS 模板化坑测试面复现——`"$"+"{"+body+"}"` 生成非法 JS 模板 `Missing } in template expression`，经数组 join 运行期拼接绕开；②`for k, v in Array[(K,V)]` 元组解构不可用（pair 再解构）；③struct 可变面以单元素 Array cell 承载（WI5 先例族）；④`{}` 空字面量歧义警告 → `Map([])`（deny-warn 门禁）；⑤黑盒测试块内不可声明本地 struct/impl → 提升文件顶层（WI4 先例族）；⑥derive 属性形 `#derive(Eq, Debug)`（非 `@debug.Debug` 前缀形）。
  - **偏差（显式声明）**：①nop-serialization 为 moon.mod 声明导入 + JsonPropsLoader 包级实际消费（`moon info` 的 package import 由工具链生成管理）——约束⑤字面满足；②降级/不落声明族：ConfigStarter 目录约定/优先级装配注释、hasProfilePrefixedVars 性能优化、`?` 单字符通配、跨订阅监听器去重（函数身份不可比）、精确反订阅（移除最近登记位近似）、慢监听器计时观测、IConfigValue< T> StaticValue 包装面、ConfigVarModel 类型一致性校验、Env/SysProperty/Jdbc/Router 源、OS watch/定时 refresh（显式 reload 契约替代）——包/module README 载表；③Phase 3 复审不自签——复审回执留 wi22kr-reverifier。


- 2026-12-28：复审 pass #reverify-wi22kr-reverifier-1-7b30211f（wi22kr-reverifier 冷启动独立，零编辑）：约束①-④上游逐文件对照全证实（CompositeConfigSource 逆序 putAll/前向首中逐字；ProfileConfigSource reverseList+pos<0 透传+构造期 profiles 逆序；ConfigChangeApplier CAS→clears-first→deactivate 语义；DefaultConfigProvider diff→Map<name,oldValue>+value_eq；EXPR_PATTERN/MAX_DEPTH=10/strict 实态；@switch→@sec 分支序）+ 门禁全复跑 exit 0（wasm 994/wasm-gc 951+4/js 957/native 997+2 与回执一致；成员级 33=source 10+dyn 11+enhance 12 四后端一致；moon info md5 无 diff；age-docs/receipt-format/plan-status exit 0 pending-reverify 预期）；snapshot payload=7b30211fa8cd15d2079b5146289fb8af1667c9502beb2630b9f53a0290cc77b9 base=b0a0074d… 与执行者回执零漂移；偏差面（serialization 实消费/WI15 ${ 复现旁路/降级表 13 行）核为 sound；0 P0 0 P1
## Closure
- dispatch audit #audit-20261228-2026-12-28-1700-wi22-nop-config-plan-1-45a8b3c7 to wi22kr-closure-auditor
- accepted #audit-20261228-2026-12-28-1700-wi22-nop-config-plan-1-45a8b3c7 payload=81212bcb3791c0372c88c0c0ddc2224bd8d80f019d66ca52231aaff03180da3c ownership=whole-files（wi22kr-closure-auditor 冷启动独立审计，异于 plan author/reviewer/executor/reverifier：实质抽查约束①-⑤逐项证实（Composite 先列胜/Profile %profile.key 后列胜/dirty-flag+diff 旧值+pattern 订阅/占位符+类型转换+@switch Deferred+@sec 注入契约/降级表 13 行+探针 path@commit 钉+module map 行 deps 补列与已提升同步）；门禁复跑 moon check/fmt/age-docs 三检/js-dyn 11/11 exit 0；snapshot 收敛 payload=81212bcb3791c0372c88c0c0ddc2224bd8d80f019d66ca52231aaff03180da3c base=b0a0074d… paths=[18]——proof 行漂移系 Execution 收据行与 Independence 后置追加所致，按 fixed-point 流程续期（proof 行与 pass 行 token 同为豁免面，定点成立）；复审回执 #reverify-wi22kr-reverifier-1-7b30211f 在 Execution、Executor=wi22kr-executor、Independence Record 互异、日志 WI22 节在案、plan-status --check exit 0、check-plan-receipt-format exit 0；roadmap WI22 勾选 post-commit payload 外）



## Deferred But Adjudicated

（OS 文件 watch → 宿主；expr/router/starter 上游面 → 降级声明；TOML 等新格式 → 后续；Spring profile 自动装配 → 非目标；YAML 合并键/1.1 布尔 → watch-only（roadmap 注记））
