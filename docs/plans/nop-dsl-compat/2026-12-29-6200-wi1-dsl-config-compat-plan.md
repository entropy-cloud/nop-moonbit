---
status: active
mission: nop-dsl-compat
work-item: WI1
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-29-6200-wi1-dsl-config-compat-plan nop-config 外部契约扩展（配置格式/来源优先级/环境变量映射兼容）

> Source: `docs/roadmaps/nop-dsl-compat-roadmap.md` WI1；Owner: `docs/architecture/nop-compatibility-scope.md` §4.4（第 2 层配置键）
> Related: deps nop-kernel-runtime WI22 ✓ + parity-acceptance WI1 ✓（adapter 执行循环在位）；Deliverable：**扩展已交付 `modules/nop-config/`** 外部契约 + `config` surface 兼容证据（runner adapter driver 落位）。**评审须以真实边界为锚（单下划线形式不生效），严格有界。**

## Current Baseline

- moon.work 62 members；runner adapter 执行循环 WI1 ✓（Driver trait/registry/执行循环/15 测试）。
- 契约锚（探针 path@commit 存在且为 HEAD 祖先，ISS-0045 形；40 字符 pin）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/` @ `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（IoC/config 相关源——评审者探明 config 装配/来源优先级/env 键映射逐文件引用）。
- 已交付 `modules/nop-config/` 面（首次批次 WI）：评审者核对既有导出与扩展点。

### 评审者钉定的上游逐文件契约锚（@ `5b0e96ca24`，merge-base --is-ancestor = true）

- 来源优先级 `env > sysprops > bootstrap.yaml`：`nop-core-framework/nop-config/src/main/java/io/nop/config/starter/ConfigStarter.java:108-114`（三个 loader 装配 + `:112` 注释原文"优先级从高到低 System.env --> System.properties --> bootstrap.yaml, 与spring保持一致"）→ `CompositeConfigSource`（`source/CompositeConfigSource.java`）。
- env 键映射：`nop-core-framework/nop-config/src/main/java/io/nop/config/source/EnvConfigSourceLoader.java:26-34`（遍历 `System.getenv()`，`StringHelper.envToConfigVar`，`isValidConfigVar` 不过滤丢弃）→ `nop-kernel/nop-commons/src/main/java/io/nop/commons/util/StringHelper.java:3695-3719`（单 `_`→`.`、双 `__`→`-`、三 `___`→`_`，全小写）与 `:3727-3728` 逆向 `configVarToEnvVar` 约定注释（`.`→`_`、`-`→`__`、`_`→`___`，双向可逆）。
- **单下划线形式不生效的真实边界（已源级验证 + 实测冻结）**：`NOP_GRAPHQL_SCHEMA_INTROSPECTION_ENABLED`（单 `_`）映射为 `nop.graphql.schema.introspection.enabled`——不等于目标键 `nop.graphql.schema-introspection.enabled`，永不匹配故不生效（`StringHelper.java:3702-3713` 逐字符推导）；冻结于 `nop-compat/suite/drivers/config/bootstrap.md:10`（"不生效——配置面的真实行为边界，如实冻结"）与 `:62`（env-introspection-disabled 例注"单下划线形式无效已实测"）。MoonBit 侧必须以负例/显式声明承载，不得补齐该"缺口"。
- 文件命名：`bootstrap.yaml` = `ConfigConstants.java:87`（`classpath:bootstrap.yaml`）+ `ConfigStarter.java:243-247`（缺失时 warn + 空 source，非 fail）；`application.yaml`/`.yml` = `ConfigStarter.java:424-433`（`CFG_CONFIG_LOCATION` 覆盖 + yml 回退）；`application-{profile}.yaml`/`.yml` = `ConfigStarter.java:434-441`；profile 解析与 per-source 包裹 = `ConfigStarter.java:191-208`（`nop.profiles.active` / `nop.profile.parent`，`ProfileConfigSource`）。
- 占位符/类型转换/拒绝：`${name:default}` 正则与递归解析 = `expr/ConfigExpressionResolver.java:46-52,78-137`；类型转换 = `enhancer/DefaultConfigValueEnhancer.java:79`（`ConvertHelper.convertTo`）；错误码面 = `ConfigErrors.java:23-48`（`var-convert-to-type-fail` 等）；惰性读取 vs boot 失败运行时拒绝形态 = `nop-compat/suite/drivers/config/bootstrap.md:57-65`（`error-invalid-boolean-boot-fail` boot-fail 签名 `nop.err.api.config.var-convert-to-type-fail`（Boolean）vs `error-invalid-integer-runtime` boot 成功后探针运行时拒绝（Integer））。
- 排除面（scope §4.4 尾段）：`java.*`/`quarkus.*` 宿主专有键、配置类/注解/DI API 形态不兼容；真实 FS/env 读取 = 宿主注入闭包。

## Goals

- 扩展 `modules/nop-config/`（不新建 module）：
  - 格式面：YAML/JSON/properties 解析投影（既有 xlang/json 面复用）；`bootstrap.yaml`/`application.yaml`/`application-{profile}.yaml` 文件名约定。
  - 来源优先级：`env > sysprops > bootstrap.yaml` 投影；`-D`/`NOP_*` 环境变量键映射（单下划线→`.`、双下划线→`-`、三下划线→`_`）与**单下划线形式不生效的真实边界**（fail 语义保留）。
  - 占位符/类型转换/公开键默认值与非法值拒绝；惰性读取 vs boot 失败的运行时拒绝面。
  - config surface adapter driver（接 runner Driver trait）+ 兼容证据 case 供 WI2 报告链。
- 发布要件：INV、README 更新（保真/降级表：真实 FS/环境=宿主注入；sysprops/env=注入闭包）、`moon info` mbti；四后端全绿 + 全树门禁不回退；Nop 侧零触碰。

### 已交付 vs 增量（评审者对账，避免重复交付）

- 已交付（不重做）：占位符 `${name:default}` 解析（`modules/nop-config/src/enhance/enhance.mbt:117-213`）、类型转换 `convert_value`（`enhance/pkg.generated.mbti:9-27`）、`CompositeConfigSource`/`ProfileConfigSource`/`StaticConfigSource`/`PropsFileConfigSource`/`JsonPropsLoader`/`KeyFileConfigSource`（`source/pkg.generated.mbti:17-69`）、变更订阅/热更新面（`dyn/`）。
- 增量（本 WI）：① env 键映射（`env_to_config_var` 三下划线规则 + 单下划线负例边界）；② env/sysprops 注入式 source loader（`NOP_*` 与 `-D` 键值经闭包注入，不读宿主）；③ `bootstrap.yaml`/`application.yaml`/`application-{profile}.yaml` 命名装配与 profile 包裹顺序（对齐 `ConfigStarter.java:184-208`）；④ boot-fail vs 惰性读取运行时拒绝契约投影；⑤ `config:bootstrap` adapter driver 注册 + 兼容证据。

## Non-Goals

- 真实 FS/进程环境读取（宿主）；Spring 兼容注解面（out-of-scope per scope doc）；其它 surface driver。

## Task Route

- Type: `implementation`（扩展既有 module：config 外部契约 + adapter driver）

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
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-dsl-compat/2026-12-29-6200-wi1-dsl-config-compat-plan.md` |

## Phase 1 — 契约扩展 + driver + 全树验证

Targets: `modules/nop-config/**`, `nop-compat/runner/**`（config driver 注册）, owner doc 状态同步, 本计划

- [x] Add: 格式/优先级/env 映射/占位符/拒绝面扩展 + adapter driver 注册 + 测试 + README/INV 更新。
- [x] Driver 注册形态（钉定）：实现 runner `pub trait Driver`（`nop-compat/runner/adapter_spi.mbt:33-40`：`supports(surface, feature, action)` + `execute(DriverRequest) -> Result[DriverOutput, String]`）；注册走 `adapter_registry.mbt` 闭包捕获 `DriverSlot`（INV-WI1-R1：仅限 suite manifest 已声明契约 `config:bootstrap`，`registry_generated.mbt:23-25` 已含 4 case；INV-WI1-R2 一契约一 driver）。**driver 测试落在 `nop-compat/runner`**（trait/registry/既有 15 测试所在），`modules/nop-config/` 只保留纯契约导出（`moon info` mbti 面），不 import nop-compat。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 契约面就位、driver 注册、全树四后端绿。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-29.md`, 本计划

- [x] 独立复审（对照上游语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- payload d3d17331871f4fa611e7a1f04563e2bc22e7ce6107ec0b4001e25bc4959b3705 base=de884b0a770455118c6b679d63b2925cc49bceec paths=["docs/logs/2026/12-29.md","docs/plans/nop-dsl-compat/2026-12-29-6200-wi1-dsl-config-compat-plan.md","modules/nop-config/README.mbt.md","modules/nop-config/src/source/env_map.mbt","modules/nop-config/src/source/loader_env.mbt","modules/nop-config/src/source/rejection.mbt","modules/nop-config/src/source/starter_test.mbt","modules/nop-config/src/source/starter.mbt","moon.mod","nop-compat/runner/driver_config_tests.mbt","nop-compat/runner/driver_config.mbt","nop-compat/runner/moon.pkg"]
- pass moon-check exec-ndsl1-1-1 exit=0 payload=d3d17331871f4fa611e7a1f04563e2bc22e7ce6107ec0b4001e25bc4959b3705
- pass moon-check-all exec-ndsl1-1-2 exit=0 payload=d3d17331871f4fa611e7a1f04563e2bc22e7ce6107ec0b4001e25bc4959b3705
- pass moon-fmt exec-ndsl1-1-3 exit=0 payload=d3d17331871f4fa611e7a1f04563e2bc22e7ce6107ec0b4001e25bc4959b3705
- pass moon-test-all exec-ndsl1-1-4 exit=0 payload=d3d17331871f4fa611e7a1f04563e2bc22e7ce6107ec0b4001e25bc4959b3705
- pass moon-test-member exec-ndsl1-1-5 exit=0 payload=d3d17331871f4fa611e7a1f04563e2bc22e7ce6107ec0b4001e25bc4959b3705
- pass moon-info exec-ndsl1-1-6 exit=0 payload=d3d17331871f4fa611e7a1f04563e2bc22e7ce6107ec0b4001e25bc4959b3705
- pass age-docs exec-ndsl1-1-7 exit=0 payload=d3d17331871f4fa611e7a1f04563e2bc22e7ce6107ec0b4001e25bc4959b3705
- pass plan-check exec-ndsl1-1-8 exit=0 payload=d3d17331871f4fa611e7a1f04563e2bc22e7ce6107ec0b4001e25bc4959b3705
- pass check-log-order exec-ndsl1-1-9 exit=0 payload=d3d17331871f4fa611e7a1f04563e2bc22e7ce6107ec0b4001e25bc4959b3705
- pass check-test-counts exec-ndsl1-1-10 exit=0 payload=d3d17331871f4fa611e7a1f04563e2bc22e7ce6107ec0b4001e25bc4959b3705

（RAW 尾行：wasm 1872 passed 1872 failed 0 · wasm-gc 1833 passed 1829 failed 0 unsupported 4 · js 1835 passed 1835 failed 0 · native 1877 passed 1875 failed 0 unsupported 2——对 npar2-executor 在途基线 1852/1813=1809+4/1815/1857=1855+2 均匀 +20，零回退）

## Independence Record

- Plan author: lead · Plan review: ndsl1-plan-reviewer · Executor: ndsl1-executor · 复审: ndsl1-reverifier · Closure audit: ndsl1-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261229-6200-wi1-dsl-config-compat-plan-1-a63d10e2 to ndsl1-plan-reviewer
- 2026-12-29：iteration 1，共识 pass #review-20261229-6200-wi1-dsl-config-compat-plan-1-a63d10e2
  （冷启动独立评审者亲写封闭裁决 ①-⑥ 入计划并就地修正：①上游逐文件锚钉定于 Current Baseline 新节（ConfigStarter.java:108-114/184-208/243-247/424-441、ConfigConstants.java:87、EnvConfigSourceLoader.java:26-34、StringHelper.java:3695-3719/3727-3728、ConfigExpressionResolver.java:46-52/78-137、DefaultConfigValueEnhancer.java:79、ConfigErrors.java:23-48，bootstrap.md:5/9/10/57-65）；②单下划线不生效边界源级验证成立（逐字符映射推导 `nop.graphql.schema.introspection.enabled` ≠ 目标键）+ bootstrap.md:10/62 实测冻结，须以负例承载；③已交付 vs 增量对账钉定——占位符/类型转换/四类 source/dyn 热更新不重做，增量=env 键映射+注入式 env/sysprops loader+文件命名装配+拒绝契约投影+driver；④driver 形态=runner `pub trait Driver`（adapter_spi.mbt:33-40）闭包槽注册，仅限已声明 `config:bootstrap` 契约（INV-WI1-R1/R2），driver 测试落 `nop-compat/runner`，nop-config 保持纯契约 mbti 面不 import nop-compat；⑤排除面确认：真实 FS/env=宿主注入闭包、Spring 注解面/DI API=scope §4.4 尾段 out-of-scope；⑥工作量裁决=单一 work item 不拆分：增量集中于 nop-config 一模块 + runner driver 注册两包，远低于拆分阈值，phases 1-2 两相就序。keys/Non-Goals/Independence（ndsl1-* 五方互异）/probe pin（祖先已验 `merge-base --is-ancestor`=true）/Verification placement note 均就序。）

## Execution

- Executor: ndsl1-executor

- 2026-12-29：冷启动独立执行（DELTA ONLY，已交付面零重做）。增量①-④落 `modules/nop-config/src/source/`（env_map/loader_env/starter/rejection + starter_test 11 例）；增量⑤ `ConfigBootstrapDriver` 落 `nop-compat/runner/driver_config.mbt`（Driver trait supports/execute，INV-WI1-R1 仅限已声明 `config:bootstrap` / R2 一契约一 driver 注册面）+ `driver_config_tests.mbt` 9 例（真 case.json ×4 经 run_case 全 pass、单下划线负例边界、优先级、SPI 类型化 Err）；runner 经 root moon.mod 反向 import nop-config 契约面，nop-config 保持纯 mbti 面不 import nop-compat。门禁全绿：moon-check/check-all/fmt --check exit 0；moon-test-all wasm 1872/wasm-gc 1833=1829+4/js 1835/native 1877=1875+2（对 npar2 在途基线均匀 +20 零回退）+ check-test-counts exit 0；成员级全绿；moon info（两包）零 diff；age-docs 三检/receipt/plan-status（pending-reverify 预期）/log-order exit 0。偏差：root moon.mod 加一行 import（additive-only）；latest.json 测试机械刷新已还原；nop-compat 共享文件零触碰。复审（Phase 2）留 ndsl1-reverifier。


- 2026-12-29：复审 pass #reverify-ndsl1-reverifier-1-7beda206（ndsl1-reverifier 冷启动独立，零编辑）：逐文件对照上游锚 @5b0e96ca24 全等（env 映射三规+逆向可逆+状态机 5 态逐步等价/loader 双通道（sysprops 无 env 映射）/starter 装配六面（优先级列表序/bootstrap 缺失空 source 非 fail/location 覆盖+yml 回退/profile 文件/app-first resolve/%% 前缀包裹）/拒绝五码+ApiErrors:104 消息模板逐字）；**单下划线边界独立源推导成立**（NOP_GRAPHQL_SCHEMA_INTROSPECTION_ENABLED 逐字符→nop.graphql.schema.introspection.enabled ≠ 目标键第 3 段连字符永不命中）+负例双侧（member 映射不等+driver 放行信封逐字段）；零触碰（git diff 恰声明集；nop-config 无 nop-compat import）；偏差①成立（root moon.mod +1 additive，方向 runner→nop-config）；实质抽查 pass（优先级三段/真 case run_case×4 全 pass/信封逐字段）；门禁全复跑 exit 0（1872/1833=1829+4/1835/1877=1875+2、member/runner 级、moon info 零 diff、counts/log-order）；snapshot 零漂移 payload=7beda206a639e73af817c8b94d192e5ce05203fbf7dda39f69e1c9539efc7a64 base=de884b0a770455118c6b679d63b2925cc49bceec；3 条 P3 非阻塞（fixture title 注释非逐字/sysprops 取值路径微差归一键下等价/normalize 首大写键 Guava 差异双侧均拒净行为等价）——随收口记录
## Closure
- dispatch audit #audit-ndsl1-closure-auditor-1-d3d17331 to ndsl1-closure-auditor
- accepted #audit-ndsl1-closure-auditor-1-d3d17331: 2026-12-29 WI1 nop-config 外部契约扩展+config adapter driver 冷启动独立收口审计 pass（ndsl1-closure-auditor 零编辑，HEAD de884b0）：snapshot 12 声明路径逐位复现 payload=d3d17331871f4fa611e7a1f04563e2bc22e7ce6107ec0b4001e25bc4959b3705 base=de884b0（复审回执后 coordinator 勾 Phase-2 框+回执散文 lesson-10 renewal，7beda206 为执行/复审时点历史值）；实质抽检全 pass（env_map 三规+逆向+状态机 0-4 态+normalize；单下划线负例双侧（starter_test.mbt:58+driver_config_tests.mbt:203）；starter 优先级序断言 starter_test.mbt:144；ConfigBootstrapDriver trait/registry 注册；nop-config 零 nop-compat import（仅 rejection.mbt 文档注释非 import）；suite.json 4 config:bootstrap cases 与 registry_generated.mbt 吻合）；回执面 pass（10 pass 行语法/落位、复审回执 #reverify-ndsl1-reverifier-1-7beda206、Draft Review canonical、Executor/Independence 五方互异、log WI1 节、plan-status exit 0、receipt-format 0 malformed）；复跑 moon check --deny-warn/moon fmt --check/age-docs 三检 exit 0、runner js 1835/1835（+20 与 npar2 基线相符）；P3 非阻塞已订正：例数拆分笔误 11/9→**12/8**（starter_test/driver_config_tests 实际块数，合计 +20 与 js 1835 实测一致）。roadmap WI1 勾选 post-commit（payload 外）。 payload=d3d17331871f4fa611e7a1f04563e2bc22e7ce6107ec0b4001e25bc4959b3705 ownership=whole-files



## Deferred But Adjudicated

（真实 FS/环境读取 → 宿主；Spring 注解面 → out-of-scope；其它 surface driver → 各自 WI）
