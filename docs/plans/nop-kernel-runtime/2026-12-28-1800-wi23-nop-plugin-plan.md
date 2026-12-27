---
status: active
mission: nop-kernel-runtime
work-item: M5-WI23
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-28-1800-wi23-nop-plugin-plan nop-plugin module（插件定义、六态状态机、coeffect 与热更新边界）

> Source: `docs/roadmaps/nop-kernel-runtime-roadmap.md` M5-WI23；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.2；Evidence: `docs/moonbit-guide/05-nop-platform/kernel-core.md` §5（六态状态机图 + MoonBit 纯函数映射草图：`PluginState` 六枚举 + `transition(state,event)` raise InvalidTransition；activate 同步 Bool 门控/幂等、deactivate LIFO effect 回退资源栈；FAILED 可重试、连续自动激活失败 5 次暂停；双轨来源 *.plugin.xml/uber jar + SHA256 校验；HMR/文件监听=宿主 FFI）；deps WI21 ✓ WI20 ✓、nop-first-batch WI7 ✓
> Related: WI1-WI22 先例（moon.work 第 25 member）；SHA256 校验面——**教义红线**（kernel-core §7 密钥/证书/密码学只接成熟库或宿主 FFI）：哈希摘要属校验用途非加密原语——评审后定（nop-security 先例：base64url 编码非密码原语；SHA256 纯摘要是否落地由评审裁决）

## Current Baseline

- moon.work 24 members；WI1-WI22 交付；nop-ioc（插件激活可挂 bean 装配——评审后定耦合面）。
- 上游只读探针锚：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-core-framework/nop-plugin/`（78 文件：六态状态机/Plugin_ACTIVATED 门控/coeffect/热更新边界——执行者逐文件核实，ISS-0045 path@commit）。

## Goals

- 新 module `modules/nop-plugin/`（moon.mod §4.4 + import nop-core），子包划分（初版——评审后定稿）：
  - `src/sm/`：六态状态机纯函数——`PluginState` 六枚举 + `transition(state, event)`（穷尽 match，非法迁移 raise `PluginError::InvalidTransition`）+ 门控 activate（不满足 no-op/已激活幂等，同步 Bool）+ FAILED 重试与连续 5 次自动激活失败暂停计数（对齐 Evidence 图与草图）。
  - `src/eff/`：effect 资源栈（LIFO 回退 `Array[() -> Unit]`）+ deactivate 序（对齐 LIFO 语义）+ coeffect 面（评审钉定上游 coeffect 实态后定最小落地）。
  - `src/defn/`：插件定义面——`*.plugin.xml` 声明解析（XNode）+ artifact SHA256 校验契约（注入 hasher，若评审裁决落地摘要则内置）+ 双轨来源声明。
- 发布要件：INV ×3、README ×3 + module README（保真/降级表：HMR/文件监听=宿主 FFI；uber jar 下载/解压=宿主；状态机/effect 栈/coeffect=本期落地面）、`moon info` mbti；`moon.work` 第 25 member；四后端全绿 + 全树门禁不回退；Nop 侧与既有 module 零触碰；探针钉 path@commit（ISS-0045）。

## Non-Goals

- HMR/文件监听（宿主 FFI）；uber jar 下载解压（宿主）；AOP 织入；分布式插件仓库。

## Task Route

- Type: `implementation`（新 module：Evidence 草图落地的纯实现）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-plugin && moon test --target all` |
| `moon-info` | `cd modules/nop-plugin && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-kernel-runtime/2026-12-28-1800-wi23-nop-plugin-plan.md` |

## Phase 1 — sm 包（六态状态机）

Targets: `modules/nop-plugin/{moon.mod, README.mbt.md, src/sm/*}`, moon.work, 本计划

- [x] Add: 脚手架 + moon.work 第 25 member + PluginState/transition/门控 activate/FAILED 重试+暂停计数 + 全迁移矩阵测试（合法/非法穷尽）。
- [x] Proof: 成员级四后端绿；mbti 重生成。

Exit Criteria:

- [x] sm 包绿；要件就位。

## Phase 2 — eff/defn 包 + 全树验证

Targets: `src/eff/*, src/defn/*`, owner doc 状态同步, 本计划

- [x] Add: effect 资源栈 LIFO + coeffect 最小面 + 插件声明解析 + SHA256 校验契约（按评审裁决：注入 Hasher 唯一落地、零内置摘要）+ 端到端测试（load→activate→deactivate→unload 全生命周期 + 回退序）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 三包就位、全树四后端绿、发布要件齐。

## Phase 3 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照 Evidence/上游契约逐项 + 门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi23kr-1-1 exit=0 payload=7f887bb7b75a6f847cf23c3bd1f85dac354efee14883dc432d3663e544a32e20
- pass moon-check-all exec-wi23kr-1-2 exit=0 payload=7f887bb7b75a6f847cf23c3bd1f85dac354efee14883dc432d3663e544a32e20
- pass moon-fmt exec-wi23kr-1-3 exit=0 payload=7f887bb7b75a6f847cf23c3bd1f85dac354efee14883dc432d3663e544a32e20
- pass moon-test-all exec-wi23kr-1-4 exit=0 payload=7f887bb7b75a6f847cf23c3bd1f85dac354efee14883dc432d3663e544a32e20
- pass moon-test-member exec-wi23kr-1-5 exit=0 payload=7f887bb7b75a6f847cf23c3bd1f85dac354efee14883dc432d3663e544a32e20
- pass moon-info exec-wi23kr-1-6 exit=0 payload=7f887bb7b75a6f847cf23c3bd1f85dac354efee14883dc432d3663e544a32e20
- pass age-docs exec-wi23kr-1-7 exit=0 payload=7f887bb7b75a6f847cf23c3bd1f85dac354efee14883dc432d3663e544a32e20
- pass plan-check exec-wi23kr-1-8 exit=0 payload=7f887bb7b75a6f847cf23c3bd1f85dac354efee14883dc432d3663e544a32e20
- payload 7f887bb7b75a6f847cf23c3bd1f85dac354efee14883dc432d3663e544a32e20 base=4a9c0faff647a3f066c5377e88c0b6c8ed515bcb paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-kernel-runtime/2026-12-28-1800-wi23-nop-plugin-plan.md","modules/nop-plugin/moon.mod","modules/nop-plugin/README.mbt.md","modules/nop-plugin/src/defn/defn_test.mbt","modules/nop-plugin/src/defn/defn.mbt","modules/nop-plugin/src/defn/moon.pkg","modules/nop-plugin/src/defn/README.mbt.md","modules/nop-plugin/src/eff/eff_test.mbt","modules/nop-plugin/src/eff/eff.mbt","modules/nop-plugin/src/eff/moon.pkg","modules/nop-plugin/src/eff/README.mbt.md","modules/nop-plugin/src/sm/moon.pkg","modules/nop-plugin/src/sm/plugin_sm.mbt","modules/nop-plugin/src/sm/README.mbt.md","modules/nop-plugin/src/sm/sm_test.mbt","moon.work"]


## Independence Record

- Plan author: lead · Plan review: wi23kr-plan-reviewer · Executor: wi23kr-executor · 复审: wi23kr-reverifier · Closure audit: wi23kr-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-2026-12-28-1800-wi23-nop-plugin-plan-1-d1c46b29 to wi23kr-plan-reviewer
- 2026-12-28：iteration 1，共识 pass #review-20261228-2026-12-28-1800-wi23-nop-plugin-plan-1-d1c46b29
  （3 项必需修正后通过：①REQUIRED——coeffect 面移出 eff/ 归 sm/ 门控输入契约并钉实态（ICoeffectEvaluator=isRequiresSatisfied+isGlobalConfigMatched，requires/if-property 声明，供门控与 reconcile 级联）+ SHA256 实态钉定（仅 uber-jar 轨 HttpPluginResourceResolver，VFS 轨零哈希——jar 轨已在 Non-Goals 故 defn 仅落注入契约）；②REQUIRED——教义裁决：注入 Hasher trait 唯一落地、禁内置摘要（WI8 先例哈希=密码原语=宿主 FFI；moonbitlang/core/crypto 建议未验证不采纳）；③REQUIRED——owner deps 对齐：import nop-state-machine+nop-ioc（§6.2 原列）。评审供钉三条直接采纳：暂停=标志位非第七态（THRESHOLD=5/isAutoActivationPaused）、DeactivateFailed→FAILED + unload 守卫拒绝入穷尽矩阵、disposer 带 raise 失败聚合保留 refs。其余证实：六态与 Evidence 图逐字、门控四分支上游实态、transition 纯函数=合法再模型化投影（上游守卫式无事件枚举）、sync-activate/async-deactivate 不对称保留、第 25 member/keys/phases/Non-Goals/independence/ISS-0045 path@commit 合规。）

## Execution

- Executor: wi23kr-executor
- 2026-12-28：iteration 1 冷启动执行（Draft Review 绑定约束①-⑦逐项落地；强制上游必读全量：探针锚 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-core-framework/nop-plugin/` 78 文件子树逐文件核实——`PluginState.java`（六态逐字）/`VfsPluginDefinition.java`（门控四分支·暂停阈值 5·unload 守卫·deactivate 失败聚合·activator 查守·parseRequires/parseIfProperty 实态）/`ICoeffectEvaluator.java`（回引契约）/`plugin.xdef`（声明 schema 面）/`HttpPluginResourceResolver.java` + `PluginManagerErrors.java`（SHA256 = uber-jar 轨实态 ERR_PLUGIN_SHA256_MISMATCH，VFS 轨零哈希）/`PluginScopeImpl.java`（effect LIFO），HEAD 钉 module/包 README + INV 注释（ISS-0045）；旁证 `modules/nop-state-machine`（generic SM face 对照）/`modules/nop-ioc`（BeanRegistry 查守耦合面）/WI8 教义先例（哈希 = 密码学原语 = 宿主 FFI））。
  - **落地**：新 module `modules/nop-plugin/`（moon.mod §4.4、repository=""、source="src"、preferred_target="wasm"、import nop-core@0.1.0 + nop-state-machine@0.1.0 + nop-ioc@0.1.0 + nop-serialization@0.1.0【实现依赖 labeled 增列：XNode 解析】）三包 sm/eff/defn + `moon.work` 第 25 member；语义钉定：约束① coeffect 归 sm/ 门控输入契约（CoeffectEvaluator 双方法回引 + defn 声明解析注入面 + reconcile_should_auto_activate 级联最小面 + 评估器缺省保守放行）+ SHA256 仅 jar 轨契约（VFS 轨零哈希）、约束② Hasher trait 唯一哈希落地零内置摘要（stub 直返钉定 hex）、约束③ deps 列落地（state-machine 声明导入注记）、约束④ 暂停 FLAG（THRESHOLD=5/is_auto_activation_paused/显式成功清除/计数仅激活失败驱动——上游 doDeactivate 无计数调用实态）、约束⑤ 48 对穷尽矩阵（含 DeactivateFailed→FAILED + unload/activate 类型化守卫拒绝 NotDeactivated/NotLoaded）、约束⑥ disposer raise + 逐段尽力 + 聚合 refs 保留 → FAILED、约束⑦ 门控四分支逐字；发布要件齐（INV ×3 + 包 README ×3 + module README 保真/降级 14 行表含 HMR=宿主 FFI 注「上游 HMR=reconcile/配置订阅驱动非文件监听本体」+ uber-jar/SHA256 = 宿主 Deferred（Hasher 契约 only）+ transition = 再模型化投影声明 + `moon info` mbti ×3）；owner doc module map §6.2 nop-plugin 行同步（deps 补 nop-core + 已提升）；`docs/logs/2026/12-28.md` WI23 一节。
  - **工具链事实族**：①`pub trait` readonly 不可外部 impl → `pub(open) trait`；②`Result[T, suberror]` 出口触发 result_error_return lint → transition/gate 落 `T raise E` 风格（Evidence 草图原形），黑盒测试以 TrOutcome/GateOutcome 普通 enum 承载判定；③String 无 indexOf/substring → char 扫描手写投影（substring_from 同款）；④trim 返回 StringView → to_owned；split 返回视图流 → collect；⑤suberror raise 闭包需显式错误类型标注；⑥unused_mut/unused_constructor deny-warn 面。
  - **偏差（显式声明）**：①nop-serialization 实现依赖增列；②nop-state-machine 声明导入（包级未消费）；③容器 stop 段/updateConfig 配置域/命令路由/ServiceProxy = 对接 WI/Deferred；④Phase 3 复审不自签——复审回执留 wi23kr-reverifier。
  - **门禁复跑**：`check-plan-receipt-format` exit 0（0 malformed）；`plan-status --check` exit 0（not delivery-ready + pending-reverify 符合执行期预期）；`git status` 仅 moon.work +1 行 + module map 1 行 + 新增 module/计划/日志——原型/Nop 侧/既有 module 零触碰。


- 2026-12-28：复审 pass #reverify-wi23kr-reverifier-1-37bf29f7（wi23kr-reverifier 冷启动独立，零编辑）：绑定①-⑦源检+测试逐项证实（48 对穷尽矩阵/暂停 FLAG 阈值 5/门控四分支/coeffect sm 契约/disposer 聚合→FAILED 保 refs/Hasher 唯一零内置摘要 repo-wide grep）；上游保真抽查全符（六态逐字/THRESHOLD=5 :126/门控四分支 :208-225/doDeactivate 聚合→FAILED :457-493/ICoeffectEvaluator 双方法/SHA256=jar 轨实态 VFS 零哈希——pin 5b0e96ca 存在且为 HEAD 祖先、git diff 5b0e96ca HEAD -- nop-plugin 为空即抽查有效）；偏差①-③裁定 sound（state-machine 声明导入未消费=字面对齐 §6.2 deps，建议后续 WI 消费或移除注记在案）；门禁复跑全 exit 0（wasm 1014/wasm-gc 971+4/js 977/native 1017+2 与回执一致；sm 8/eff 6/defn 6；age-docs/receipt-format/plan-status exit 0 pending-reverify 预期）；snapshot payload=37bf29f7c90aa36cb3871aa0b75658e80e2a2feb4c1afda6c7627541687343fa base=4a9c0fa…（与执行者 589d689d 分歧=复审回执散文后编辑预期，收口重钉）
## Closure
- dispatch audit #audit-20261228-2026-12-28-1800-wi23-nop-plugin-plan-1-a6b0d8f2 to wi23kr-closure-auditor
- accepted #audit-20261228-2026-12-28-1800-wi23-nop-plugin-plan-1-a6b0d8f2: 2026-12-28 收口验收 pass（wi23kr-closure-auditor 冷启动独立收口审计，零编辑，异于 plan author/reviewer/executor/reverifier）：实质抽查全符（六态穷尽矩阵 48 对/暂停 FLAG 阈值 5/门控四分支逐字/coeffect sm 契约双方法+保守放行/disposer raise+逐段尽力+聚合 refs 保留→FAILED/Hasher 唯一哈希落地零内置摘要/探针 pin 5b0e96ca 存在且为 HEAD 祖先/module map §6.2 行同步）；回执 grammar+payload 全 conformant、reverifier 回执 #reverify-wi23kr-reverifier-1-37bf29f7 在案、Independence Record 五 actor 互异、日志 WI23 一节在案、plan-status --check exit 0、check-plan-receipt-format exit 0；snapshot 复算 payload=7f887bb7b75a6f847cf23c3bd1f85dac354efee14883dc432d3663e544a32e20 base=4a9c0faf… paths=[18] 与 proof line 逐项吻合；复跑采样全 exit 0（moon check --deny-warn/moon fmt --check/age-docs 三检查/moon test --target js sm 8/8）；roadmap WI23 勾选 = post-commit coordinator 面（payload-excluded）。payload=7f887bb7b75a6f847cf23c3bd1f85dac354efee14883dc432d3663e544a32e20 ownership=whole-files



## Deferred But Adjudicated

（HMR/文件监听 → 宿主 FFI；uber jar 下载解压 → 宿主；AOP 织入 → 非目标；分布式插件仓库 → 后续）
