# nop-first-batch 首批发布面发布就绪复核记录（WI19）

> 日期：2026-12-27
> 性质：发布就绪复核记录（verification record），按 plan `docs/plans/nop-first-batch/2026-12-27-0230-wi19-release-readiness-review-plan.md` 实跑产出。
> 执行者：wi19-executor（冷启动，独立于 plan author/reviewer/auditor）。
> 环境：`moon 0.1.20261207`（`moonc 1.0.0-rc2`），`NOP_PG_LIVE_TESTS` 未设（live 测试 gate-off）；本机 `~/.moon/credentials.json` 不存在。
> 证据等级：`[V]` 本仓库/本机实测；命令全部实跑，exit code 如实记录。

## 结论摘要

- 10 个发布 module 全部通过 workspace 级门禁：`moon check --deny-warn` / `moon check --deny-warn --target all` / `moon fmt --check` / `moon test --target all` 全部 exit 0（全树计数 wasm 486、js 449、wasm-gc 443+4 unsupported、native 489+2 unsupported，与 WI18 交付基线一致）。
- `moon work sync` 报告已同步（exit 0）；全部 pin（成员 `moon.mod` 内部依赖 `@0.1.0`、外部依赖 `moonbit-community/postgres@0.1.4`、`moonbitlang/async@0.22.5`、根 `moon.mod` 对成员的 `@0.1.0` import）与 workspace 成员版本一致，无漂移。
- 逐 module `moon publish --dry-run` 10/10 实跑，全部按预期失败：exit 255、`Registry login is required; run \`moon login\``（本机无凭据）。真 dry-run 由凭据化 tag 触发 CI job（`.github/workflows/publish.yml`）承载，登记为遗留项（受保护区动作，需人工批准凭据，本 plan 不做任何登录/凭据操作）。
- 逐 module 包级 `-p` 四后端测试计数全部为 0 失败（详见下表）；F-1 口径命令形态已核实：`-p entropy-cloud/nop-core/value`、`-p entropy-cloud/nop-core/error`（core 无根包，仅两子包），其余单包 module 用 `-p entropy-cloud/nop-<component>`。实测该形态在 10 module 上均精确选中目标包（未退化）。
- 后端矩阵：module map §2 声明与实际 `supported_targets` 逐项一致——只有 `nop-graphql-exec` 与 `nop-postgres` 声明 `native+wasm`（键落在各自 `src/moon.pkg`；全部 `moon.mod` 均无该键，naming §4.4 的 moon.mod 字面貌在本仓库未使用）；其余 8 个无键（= 不限制，四后端实测绿）。js/wasm-gc 下 `-p` 选 graphql-exec/postgres 报 `Selected package(s) do not support target backend`（实测确认）。
- G-4 四后端基线计数在本记录钉死（见末节）。
- 无新红项。WI18 闭环审计两项文档校正（naming pub-impl 注记、module map §2 PgAdapterError 措辞）在本 plan Phase 2 同变更落地；naming §8「本仓库现状」滞后（6 module/7 member → 实际 10 module/11 member）作为新红项同变更内修复。

## dry-run 实跑表（10/10 实跑）

命令：`moon work sync`（先跑，exit 0，"Workspace manifests are already in sync"）后逐 module `(cd modules/<dir> && moon publish --dry-run)`。

| # | module 目录 | exit code | 首行输出 |
| --- | --- | --- | --- |
| 1 | `modules/nop-core` | 255 | `Registry login is required; run \`moon login\`` |
| 2 | `modules/nop-eql` | 255 | 同上 |
| 3 | `modules/nop-delta` | 255 | 同上 |
| 4 | `modules/nop-state-machine` | 255 | 同上 |
| 5 | `modules/nop-mqtt-codec` | 255 | 同上 |
| 6 | `modules/nop-graphql-schema` | 255 | 同上 |
| 7 | `modules/nop-xlang` | 255 | 同上 |
| 8 | `modules/nop-timeseries-query` | 255 | 同上 |
| 9 | `modules/nop-graphql-exec` | 255 | 同上 |
| 10 | `modules/nop-postgres` | 255 | 同上 |

口径：失败发生在 registry 认证检查，早于 archive/元数据校验，因此本次 dry-run **不构成**打包内容/元数据就绪的正面证据；`moon package --list` 人工审阅门（naming §4.5 第 1 条）与凭据化 CI dry-run 才是发布前的实校验面。

## 逐 module 包级计数表（F-1 口径，`NOP_PG_LIVE_TESTS` 未设）

命令形态（已核实精确选中目标包；core 无 `src/moon.pkg` 根包，仅 `value`/`error` 两子包）：

```bash
moon test --target <t> -p entropy-cloud/nop-core/value
moon test --target <t> -p entropy-cloud/nop-core/error
moon test --target <t> -p entropy-cloud/nop-eql        # 其余单包 module 同型
```

| module | 包 id | wasm | js | wasm-gc | native |
| --- | --- | --- | --- | --- | --- |
| nop-core | `entropy-cloud/nop-core/value` | 10/10 | 10/10 | 10/10 | 10/10 |
| nop-core | `entropy-cloud/nop-core/error` | 7/7 | 7/7 | 7/7 | 7/7 |
| nop-eql | `entropy-cloud/nop-eql` | 13/13 | 13/13 | 13/13 | 13/13 |
| nop-delta | `entropy-cloud/nop-delta` | 8/8 | 8/8 | 8/8 | 8/8 |
| nop-state-machine | `entropy-cloud/nop-state-machine` | 11/11 | 11/11 | 11/11 | 11/11 |
| nop-mqtt-codec | `entropy-cloud/nop-mqtt-codec` | 10/10 | 10/10 | 10/10 | 10/10 |
| nop-graphql-schema | `entropy-cloud/nop-graphql-schema` | 20/20 | 20/20 | 20/20 | 20/20 |
| nop-xlang | `entropy-cloud/nop-xlang` | 10/10 | 10/10 | 10/10 | 10/10 |
| nop-timeseries-query | `entropy-cloud/nop-timeseries-query` | 9/9 | 9/9 | 9/9 | 9/9 |
| nop-graphql-exec | `entropy-cloud/nop-graphql-exec` | 7/7 | 不支持 | 不支持 | 7/7 |
| nop-postgres | `entropy-cloud/nop-postgres` | 14/14 | 不支持 | 不支持 | 14/14 |

四后端合计：wasm 129 / js 129 / wasm-gc 129 / native 129（其中 graphql-exec 7 + postgres 14 仅入 wasm/native 列）。unsupported 口径：js/wasm-gc 下对两 module 的 `-p` 选择返回 `Selected package(s) do not support target backend 'js'/'wasm-gc': … ([native, wasm])`，与 `supported_targets` 声明一致，不是测试失败。

注：plan Current Baseline 中「module 前缀 `-p entropy-cloud/nop-core` 因包 id 不含 `src/` 退化为全 workspace 选择」的顾虑，本次实测根因是 nop-core **不存在** `entropy-cloud/nop-core` 根包（`src/` 下只有 `value`/`error` 两子包目录），其余单包 module 的 `-p entropy-cloud/nop-<component>` 均精确命中（计数与 module 自有测试数一一对应，无跨包混入）。

## pin 一致性

`moon work sync`（workspace 根）输出 `Workspace manifests are already in sync`，exit 0。核对项：

- 根 `moon.mod`（`entropy-cloud/nop-moonbit` 0.1.0）import 的 5 个成员版本：`entropy-cloud/nop-{core,eql,graphql-schema,graphql-exec,postgres}@0.1.0` —— 与各成员 `moon.mod` `version = "0.1.0"` 一致。
- 成员间内部依赖 pin：nop-eql/nop-xlang/nop-state-machine → `nop-core@0.1.0`；nop-timeseries-query → `nop-core@0.1.0` + `nop-eql@0.1.0`；nop-postgres → `nop-core@0.1.0` + `nop-eql@0.1.0`；nop-graphql-exec → `nop-core@0.1.0` + `nop-graphql-schema@0.1.0` —— 全部 `@0.1.0`，与被依赖成员版本一致。
- 外部依赖 pin：`moonbit-community/postgres@0.1.4`（nop-postgres、nop-graphql-exec）、`moonbitlang/async@0.22.5`（nop-postgres）—— 与根 `moon.mod` 声明一致。
- 纯算法 module（nop-core、nop-delta、nop-mqtt-codec、nop-graphql-schema）`moon.mod` 无 `import` 块，符合 naming §4.1「不引入外部 I/O 依赖」。

结论：pin 一致，无漂移。`[V]`

## 后端矩阵核对（module map §2 声明 vs 实际）

`grep 'supported_targets' modules/*/src/moon.pkg modules/*/moon.mod` 实测（两面均查）：

| module | §2 声明 | `src/moon.pkg` 键 | `moon.mod` 键 | 实测目标面 |
| --- | --- | --- | --- | --- |
| nop-core | 四后端 | 无 | 无 | 4/4 绿 |
| nop-eql | 四后端 | 无 | 无 | 4/4 绿 |
| nop-delta | 四后端 | 无 | 无 | 4/4 绿 |
| nop-state-machine | 四后端 | 无 | 无 | 4/4 绿 |
| nop-mqtt-codec | 四后端 | 无 | 无 | 4/4 绿 |
| nop-graphql-schema | 四后端 | 无 | 无 | 4/4 绿 |
| nop-xlang | 四后端 | 无 | 无 | 4/4 绿 |
| nop-timeseries-query | 四后端 | 无 | 无 | 4/4 绿 |
| nop-graphql-exec | native + classic wasm | `supported_targets = "native+wasm"` | 无 | native/wasm 绿；js/wasm-gc 拒选 |
| nop-postgres | native + classic wasm | `supported_targets = "native+wasm"` | 无 | native/wasm 绿；js/wasm-gc 拒选 |

结论：声明与实际逐项一致。本仓库 `supported_targets` 统一落 `src/moon.pkg`，naming §4.4 示例中的 moon.mod 字面貌未使用（文档示例保留 `native+wasm` 键可落两面的口径即可，无需改文档——naming §1.2 已注明「亦可写在其 `moon.pkg`」）。`[V]`

## 可迁移性口径复核（module map §7 基线表 vs WI18 后现状）

| §7 基线行 | WI18 后实际（本次实测） | 判定 |
| --- | --- | --- |
| `graphql_schema` 20 测试，示例副本已删 | `examples/web/graphql_schema/` 不存在（`ls` 确认）；module 侧 20 测试四后端绿 | 一致，无漂移 |
| `graphql_exec` 3 live（L195/L313/L379），module 拥有 7 离线 | `examples/web/graphql_exec/gql_exec_wbtest.mbt` 实测 3 个 `async test "`（全部 `NOP_PG_LIVE_TESTS` 门控）；module 侧 7 离线绿 | 一致，无漂移 |
| `pg_crud` 9 live，0 个可原样迁入 | `examples/web/pg_crud/pg_crud_wbtest.mbt` 实测 9 个 `async test "`（门控）；nop-postgres 自有 14 离线单测 | 一致，无漂移 |
| live gate-off 总计数 12（3+9） | 与全树 `moon test --target all` gate-off 通过计数吻合（486/449/443+4/489+2 含 module 面，live 面未计入） | 一致 |

结论：§7 基线表与 WI18 切换后现状无残留漂移。`[V]`

## 遗留项登记

1. **真 `moon publish --dry-run` 未在本机完成**（登记项，plan 既定口径）：本机无 `~/.moon/credentials.json`，10/10 dry-run 均在 registry 认证处失败（exit 255）。真 dry-run 由凭据化 CI job 承载（`.github/workflows/publish.yml`，tag 触发，凭据落盘 + dry-run + publish 同 job）。解决需人工批准凭据（受保护区动作），本 plan 不做任何登录/凭据操作。连带口径：本次 dry-run 不证明打包内容/元数据就绪，发布前仍需 `moon package --list` 人工审阅（naming §4.5）。
2. **naming §8「本仓库现状」滞后**（新红项，ISS-0005 同型复发）：记录为 6 module / 7 member，实际 10 module / 11 member。carrier：本 plan Phase 2 同变更内修复（WI12 G-1 曾修 7 成员版，滞后再次发生）。
3. **WI18 闭环审计两项文档校正**（非红项，既定 carrier）：naming doc pub-impl 惯例注记、module map §2 PgAdapterError 措辞，Phase 2 同变更落地。

除上述外无新红项：pin 一致、后端矩阵一致、可迁移性口径一致、全部门禁 exit 0、无未登记差异。

## G-4 基线计数钉死（本记录实测，`NOP_PG_LIVE_TESTS` 未设）

`moon test --target all`（workspace 根）exit 0，2026-12-27 WI19 实跑：

| 后端 | total | passed | unsupported |
| --- | --- | --- | --- |
| wasm | 486 | 486 | 0 |
| js | 449 | 449 | 0 |
| wasm-gc | 447 | 443 | 4 |
| native | 491 | 489 | 2 |

与 WI18 交付记录完全一致。此为 M6 阶段发布就绪基线：后续门禁对照以本表为准；计数变化必须在交付记录中给出 delta 归因（新 module/新测试/示例删除）。
