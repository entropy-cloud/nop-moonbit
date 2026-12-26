# WI10 Stage-1 Deep Audit — M1 workspace/CI baseline + M2 six offline-core modules

- Auditor: `audit-wi10-1`（冷启动独立审计者，非本 roadmap 执行者）
- Date: 2026-12-26 22:00 (+08:00)
- Repo: `/Volumes/data2/app/nop-moonbit`, branch `main`, HEAD `9f5b171`
- Method: `docs/age-guides/audit-execution.md`（finding 格式 = anchor + evidence + severity + why-new + suggested carrier；verdict 规则 = 0 P0 且 0 未裁决 P1；本报告冻结，disposition 只在 carrier）
- Status: **frozen**（写入即冻结；后续状态只在 carrier）

## 1. Scope

Stage 1（WI10 行定义）：

- workspace/CI 基线（WI1/WI2/WI3）：`moon.work`、根 `moon.mod`、`LICENSE`、`.github/workflows/check.yml`、`.github/workflows/publish.yml`
- 六个离线核心 module（WI4–WI9）：`modules/nop-core`、`modules/nop-eql`、`modules/nop-delta`、`modules/nop-state-machine`、`modules/nop-mqtt-codec`、`modules/nop-graphql-schema`
- owner docs of record：`docs/architecture/nop-moonbit-module-map.md` §2/§3/§5、`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§5/§6、`docs/context/project-context.md`
- out of scope：`examples/`（示例级 live 测试、web 包的 js/native unsupported 项属 WI18/WI19 口径）、未提升的 4 个 module（WI11+）

## 2. Commands run（本机实测，moon 0.1.20261207，`moon clean` 后冷跑；`NOP_PG_LIVE_TESTS` 未设）

| Command | Exit | Result |
| --- | --- | --- |
| `moon check --deny-warn` | 0 | 221 tasks |
| `moon check --deny-warn --target all` | 0 | 394 tasks |
| `moon fmt --check` | 0 | clean |
| `moon test --target all` | 0 | wasm 431/431；js 411/411；wasm-gc 405 passed + 4 unsupported；native 434 passed + 2 unsupported |
| `moon test -p entropy-cloud/nop-core/value --target {wasm,js,wasm-gc,native}` | 0×4 | 各 10/10 |
| `moon test -p entropy-cloud/nop-core/error --target {wasm,js,wasm-gc,native}` | 0×4 | 各 7/7 |
| `moon test -p entropy-cloud/nop-eql --target {…}` | 0×4 | 各 13/13 |
| `moon test -p entropy-cloud/nop-delta --target {…}` | 0×4 | 各 8/8 |
| `moon test -p entropy-cloud/nop-state-machine --target {…}` | 0×4 | 各 11/11 |
| `moon test -p entropy-cloud/nop-mqtt-codec --target {…}` | 0×4 | 各 10/10 |
| `moon test -p entropy-cloud/nop-graphql-schema --target {…}` | 0×4 | 各 20/20 |
| `node tools/check-doc-references.mjs` / `check-doc-timeliness.mjs` / `check-docs-garbled.mjs --blocking` | 0/0/0 | 165 docs / 64 docs / 307 files, 0 garbled |
| YAML parse of `check.yml` + `publish.yml`（PyYAML `safe_load`） | 0 | both parse |

**Evidence integrity**: 实测计数与 module map §2 行与各 plan receipt 声明逐项一致（core value 10 + error 7、eql 13、delta 8、state-machine 11、mqtt 10、graphql-schema 20，均四后端绿）；workspace 级 wasm 431 / js 411 / wasm-gc 405+4 / native 434+2 与 WI5 receipt 记载的基线增量口径自洽（module 贡献 79 = 62 单包 + 17 core 两包；其余为根参考 module）。unsupported 项全部来自 `examples/web/fullstack_notes` 的 js/native 标注，不在 stage-1 六 module 内。

## 3. Check results（WI10 清单逐项）

1. **owner-doc 契约保真** — 6 个 `moon.mod` 均齐 §4.4 元数据（name/version/readme/repository/license=MIT/keywords/description/preferred_target=wasm + `source = "src"`），无 `homepage` 键，无 `supported_targets`（纯算法省略口径一致）。职责与 module map §2 行一致；§2 注明的示例切换（WI18）与 `Driver` 迁出等 deferred 项未被静默夹带。§2 行 5 的 `@vae.Dec 13 处`/`dec_compare 1 处` 实测精确吻合（`grep -o` 计 13 / 1）。
2. **Value/error 单一谱系** — `modules/` 内 `Value`/`Dec` 定义仅在 `modules/nop-core/src/value/value.mbt`（`pub(all) enum Value` L208、`pub(all) struct Dec` L6）；`nop-eql` 与 `nop-state-machine` 的 `moon.pkg` 均 import `entropy-cloud/nop-core/value`（别名 `@vae`），`nop-core/error` 反向依赖 `value`（方向 value ← error 正确）；`modules/` 下无第二套值表示。`enum_vm` 的 JS 投影 `Value` 在 `examples/prototypes/`（module map §4 已登记裁决推迟），不在发布面。
3. **依赖图** — §3 边清单成立：`nop-eql`/`nop-state-machine` 的 `moon.mod` 手写 `import { "entropy-cloud/nop-core@0.1.0" }`（§4.3 口径）；`nop-delta`/`nop-mqtt-codec`/`nop-graphql-schema` 零 nop import（`moon.pkg` 为空/仅注释，`moon.mod` 无 import 块）；无环、无外部 I/O 依赖混入纯算法 module（§4.1 红线）。
4. **跨模块一致性** — 包名 `value`/`error`/`src/` 根包均 lower_snake_case；license 六 module + 根统一 `MIT`；`repository` 六 module 全 `""`（见 F-2）；四后端声明与实测一致。
5. **测试真实性** — 抽样 3+ 块/module：core（定点四则、HALF_UP/HALF_EVEN 差分）、eql（W-4 五类 Value 绑定逐值断言、三类解析错误可区分）、delta（三层优先级冲突 + report 对账 + 幂等/纯度）、state-machine（fail-closed、SoD、A-4 求值顺序计数）、mqtt（varint 溢出拒绝、round-trip、ACL）、graphql-schema（白名单拒绝面、round-trip 恒等）——均为具体输入/期望断言，非 tautology；无 `#warnings` 抑制属性残留在 `modules/`（WI4 receipt 登记的两处已不在树内）。
6. **CI 基线** — `check.yml`：check/fmt（`moon fmt && git diff --exit-code` 语义等价 `--check`）/test --target all/package --list + age-docs 三门（garbled 带 `--blocking`）。`publish.yml`：仅 `nop-*-v*` tag 触发；tag 解析、无成员目录显式 fail（含根 `nop-moonbit` 拒绝）、tag 版本 == `moon.mod` version、凭据 secret → `~/.moon/credentials.json`（chmod 600）、`--dry-run` → `publish` 同 job；PR 门禁不含 publish。与 naming §4.5 逐条吻合；两文件 YAML 解析通过。publish/dry-run 因无 remote/凭据本机不可真跑（诚实不可验证项，非缺陷）。

## 4. Findings

### F-1 — `moon test -p entropy-cloud/nop-core`（module 前缀形态）不可用作 nop-core 的逐 module 验证口径

- **Anchor**: `modules/nop-core/moon.mod`（两子包布局）× `docs/architecture/nop-moonbit-naming-and-packaging.md` §4.5（「用 `-p <pkg>` 圈定包级验证范围，并在验证记录中登记 unsupported 计数」）与 roadmap WI19（「核对支持后端矩阵与测试可迁移性口径」）
- **Evidence**: `moon test -p entropy-cloud/nop-core --target wasm` → `Error: failed to run test for target Wasm — Selected package(s) do not support target backend 'wasm': entropy-cloud/nop-moonbit/examples/web/fullstack_notes/server ([native]), …/browser ([js])`（filter 未命中包 id，退化为全 workspace 选择）。`source = "src"` + 多子包 module 的包 id 为 `entropy-cloud/nop-core/value`、`entropy-cloud/nop-core/error`（`src/` 不出现在包 id）；单包 module（eql 等）用 `entropy-cloud/nop-<mod>` 恰好命中 `entropy-cloud/nop-<mod>/src`，因此逐 module 命令形态对 5 个单包 module 有效、对 nop-core 失效。nop-core 需按包级 `-p entropy-cloud/nop-core/value|error` 验证（本审计已按此跑齐四后端 10+10+7+7）。
- **Severity**: P2（minor）— 不影响已交付事实（计数实测全绿），但 WI19 若沿用「module 前缀 `-p`」口径会得到假失败或误把 workspace unsupported 计入 nop-core。
- **Why-new**: WI4/WI5 receipt 均以包级 `-p` 记录，未登记该 CLI 口径差异；prior findings（porting-difficulties 深审计 M-2 口径问题、ISS-0027）不覆盖此项。
- **Suggested carrier**: 既有 WI19（跨模块一致性与发布就绪复核）——复核记录中钉死 nop-core 的包级验证命令形态与 unsupported 计数归属。
- **Disposition: → WI19**

### F-2 — 六个发布 module `repository = ""` 与 naming §4.4 模板/§6 清单的「填仓库 URL」口径不一致（已裁决的延迟项，未在 owner doc 注记）

- **Anchor**: `modules/*/moon.mod`（`repository = ""`）× `docs/architecture/nop-moonbit-naming-and-packaging.md` §4.4 模板（`repository = "https://github.com/entropy-cloud/nop-moonbit"`）与 §6 清单（「元数据齐全」）
- **Evidence**: WI2 plan Decision（`docs/plans/nop-first-batch/2026-12-26-1920-wi2-workspace-layout-plan.md`）：`repository` 暂写 `""`，回填 carrier = CI/首个发布 WI；WI3 plan（`…2110-wi3-ci-and-publish-gates-plan.md`）明确「不建 remote、不回填（回填等 remote 落地，随首个 release 执行）」。仓库当前无 git remote。裁决链完整，但 §4.4/§6 正文未同步该口径（naming §4.5 的 CI 现状句已由 WI3 同步）。
- **Severity**: P3（nit）— 有显式 Decision + carrier 的已裁决延迟，非缺口；仅 owner doc 未注记，读者按 §4.4 模板会误判为违规。
- **Why-new**: WI4/WI5 计划评审已两次登记该口径差（均按 Decision 接受）；本条只补「owner doc 未注记」这半点，不重复登记 deviation 本身。
- **Suggested carrier**: 无需新 carrier（P3）；顺手项可归 WI19 发布就绪复核（回填发生在首个 release，与 WI19 复核相邻）。
- **Disposition: → WI19（顺手注记，非义务）**

### F-3 — 根 `moon.mod` 无 `source = "src"`（workspace 布局下根参考 module 与发布 module 的 source 口径不同）

- **Anchor**: `moon.mod`（根）× `docs/architecture/nop-moonbit-naming-and-packaging.md` §5.4 目标布局（发布 module `source = "src"`；根参考 module 未要求）
- **Evidence**: 根 `moon.mod` 无 `source` 键；六个发布 module 均有 `source = "src"`。§5.4 布局图对根 module 只要求 `moon.mod/moon.pkg/src` 现状保留，未要求 `source` 键——现状与 owner doc 一致，登记为口径澄清而非缺陷。
- **Severity**: P3（nit，纯记录；实测与 owner doc 一致，无处置动作）
- **Why-new**: 未见 prior 记录明示「根 module 无 source 键属预期」；登记以防 WI19 一致性复核误报。
- **Suggested carrier**: 无需 carrier（P3，非缺陷，纯口径记录）。
- **Disposition: none（记录性）**

**合计**: P0 0 · P1 0 · P2 1（F-1）· P3 2（F-2、F-3）。无新增 WI / 无新增 `docs/issues/` 记录的必要：F-1 由既有 WI19 承接，其余为 nit。

## 5. Verdict

**pass**（0 P0，0 P1；P2 F-1 已落 carrier WI19，非阻断级）。

Stage-1 交付（M1 workspace/CI 基线 + M2 六个离线核心 module）与 owner doc 契约、值谱系红线、依赖图、后端矩阵与验证真实性全部实测吻合；证据链（plan receipts、module map §2 行、CI 语义）与本审计独立测量一致。

复核请求方：WI11（按报告自动修复）——本报告 findings=1 P2 + 2 P3，均无代码/测试修改需求；WI11 消费时预期产出为零代码 diff（或仅 owner doc 注记 + WI19 复核口径落盘）。
