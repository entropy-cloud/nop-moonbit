# WI5 阶段 1 深度审核报告 — nop-data-service（冷启动独立，M1 四数据访问 module 全量复核）

- 日期：2026-12-28（Asia/Shanghai）
- 审计者：wi5ds-deep-auditor（冷启动独立；非本 roadmap 任一 WI 执行者/复审者/closure 审计者，非 lead，非 wi9/wi11/wi17/wi19/wi26/wi27/wi29/wi8-at/wi9-at/wi11-at 任一前审者，非任何 wi*ds 执行/复审 actor）
- HEAD：`afc1c37`（工作树 clean，仅本报告新增）
- 工具链：`export PATH="$HOME/.moon/bin:$PATH"`；`NOP_PG_LIVE_TESTS` 全程 unset；全部门禁与计数为本次实跑（非引用回执）
- 范围：M1 交付的 4 个数据访问 module（`modules/nop-dao`、`modules/nop-query`、`modules/nop-orm-model`、`modules/nop-dbtool`）+ `nop-eql` 驱动面迁出后的 face-shrink 状态 + 测试与文档（plans/logs/module map/roadmap）
- Dedup 基线：docs/audits/2026/（wi26/wi27/wi29 final 链 + wi8/wi9/wi11-ai-toolchain 三报告 + 全部更早报告）、docs/issues/ ISS-0044..0049（含各追记）、docs/lessons/ 01–10、各 roadmap Deep Audit Record

## Verdict

**pass-with-findings**（P0 = 0，P1 = 0；P2 2 + P3 1，carrier 全部 = 本 roadmap WI6，不阻塞）。全量门禁独立实跑逐位合委托基线；事务/驱动契约（INV-S2、with_tx、DbTool probe/sync 档序 vs OrmDbDiffer）、无反射装配、值/错误单一谱系、后端矩阵、plan/回执卫生全部成立；唯一实质缺陷集中在 **module map 权威状态面两处漂移**（nop-dbtool 行截断 + nop-query 行缺计数，ISS-0044/状态面漂移家族）。WI2 基线误跑已按规范订正在案（plan 复审回执 grep-verified + closure acceptance）。

---

## Findings

### F-1（P2）module map §6.3 `nop-dbtool` 行状态段句子截断——权威面以断句收尾

- **Anchor**：`docs/architecture/nop-moonbit-module-map.md` §6.3 `nop-dbtool` 行（L163）状态列结尾：`**已提升为正式 module** \`modules/nop-dbtool\`（meta/sync 两包 12`——**句在此中断**（无「测试，四后端绿；…」段、无「M1-WI4」落款，无表格换行结构意外：下一行即表后引注 L165）。
- **Evidence**：HEAD 实测 `modules/nop-dbtool` 包级 `grep -c '^test'` meta 4 + sync 8 = **12**，四后端成员级绿（本审复跑），WI4 日志与 plan 回执三面一致记 12；同表 `nop-dao` 行（「driver/session 两包 12 测试，四后端绿；…；WI10 候选 C + M1-WI1」）与 `nop-orm-model` 行（「model/ddl 两包 20 测试，四后端绿；…；M1-WI3」）均为完整句。`nop-dbtool` 行为表格单元格编辑中途截断（非跨行拆分——L164 为空行）。
- **Severity**：P2 —— owner-doc 权威状态面残缺：读者无法从行内得知测试数/后端状态/交付 WI 落款；与 wi9at F-1（codec 行整段缺失）、wi27 F-1（ioc 计数错写）同属「§6 状态面 ≠ 实态」族的新形态（**截断**）。非行为缺陷。
- **Why-new**：wi26 对账只覆盖 deps 列；wi27/wi29 覆盖 kernel 面 §6.1–6.2 行；wi8/wi9/wi11-at 覆盖 §6.7 行。**§6.3/§6.4 行的状态列完整性此前无任何审核覆盖**（本 roadmap 首次阶段深审即本审）。
- **Carrier**：WI6（补全该行状态段：「meta/sync 两包 12 测试，四后端绿；DataBaseMeta 封闭 wrapper + OrmDbDiffer 档序 sync SQL、JDBC 发现=宿主；M1-WI4 nop-data-service」——计数以实跑原始行为准，lesson 09；修后 grep 验证目标串已变，ISS-0044 追记 1 规则）。
- Disposition: → WI6

### F-2（P2）module map §6.4 `nop-query` 行缺测试计数与四后端状态段——wi9at F-1 家族新实例

- **Anchor**：`docs/architecture/nop-moonbit-module-map.md` §6.4 `nop-query` 行（L164 邻近）依据/状态列：`…query-rpc-dto.md；已提升为正式 module（M1-WI2，\`modules/nop-query/\`）`——有提升标记与落款，但**无包数/测试数/四后端状态**。
- **Evidence**：HEAD 实测 `modules/nop-query` 包级 model 12 + exec 16 = **28** 测试，四后端成员级绿（本审复跑）；WI2 plan 复审/closure 回执与日志三面一致记 28。同 roadmap `nop-dao`/`nop-orm-model`/`nop-dbtool` 三行均有计数段（dbtool 行见 F-1 截断）。
- **Severity**：P2 —— 状态/证据面与实态漂移，且与本表其余行的格式契约不一致；ISS-0044 族（状态列计数缺失/错写）在新交付面的新实例。
- **Why-new**：dedup wi9at F-1（§6.7 codec 行缺状态段，不同 roadmap 面）——本行为 §6.4 面首次发现；wi26/27/29 未覆盖本表。
- **Carrier**：WI6（补「（model/exec 两包 28 测试，四后端绿；QueryBean 逐字投影 + split/merge 内存合并、QueryRunner/ModelResolver 注入、SQL 执行=宿主）」形态计数段，同 F-1 一并落地）。
- Disposition: → WI6

### F-3（P3）§6.3 两行 `nop-dao`「声明未消费」标注与 WI26 deps 口径规则矛盾——该边既未声明也未消费

- **Anchor**：`docs/architecture/nop-moonbit-module-map.md` §6.3 `nop-orm-model` 行 deps 列「`nop-dao（声明未消费——预留边，WI8 先例；WI3 裁决⑤不 import）`」+ `nop-dbtool` 行 deps 列「`nop-dao 声明未消费——…零消费不 import`」。
- **Evidence**：WI26 §导语规则行（kernel 面 L126 先例）钉定口径：**deps 列 = `moon.mod` 声明边；「声明未消费」= 已声明但包级零消费**。HEAD 实测两 module `moon.mod` **均未 import nop-dao**（orm-model 只 core+eql；dbtool 只 core+eql+orm-model）——即该边「未声明且未消费」，「声明未消费」一词按 WI26 定义为假；行内括注自陈「不 import」恰证明边不存在。两个 module 的实际消费对账（moon.mod × moon.pkg × `@alias.` 计数）本审逐包复测：dao driver@eql=17/@vae=1、session @driver trait 字段+@vae=4、query exec@vae=34/@eql=58/@mdl=3、orm-model ddl@eql=8/@mdl=22、dbtool sync@vae=12/@eql=10/@mdl=23——**全部声明边实消费，零名义边**；唯一口径问题即上述两处预留边标注用语。
- **Severity**：P3 —— 术语口径漂移（「预留边未声明」被写成「声明未消费」），非边表事实错误；同一文件内规则行与行内标注自相矛盾（one-fact-one-surface 张力）。
- **Why-new**：wi26 裁决只落地于 kernel 面 §6.1–6.2 行；本表两行的预留边标注为 WI3/WI4 交付时新写，未经口径复核。
- **Carrier**：WI6（两处改写为「（预留边，未声明——WI3 裁决⑤不 import，WI13 对账实测登记）」形，或按 WI8 先例真正声明 import 并标「声明未消费」二选一；与 F-1/F-2 同批）。
- Disposition: → WI6

### 观察项（非 findings，登记以免重复发现）

- **探针钉定**：4 个新 module 全部满足 ISS-0045（open）——orm-model/dbtool 以 `…@5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 全形钉于 module+包 README；dao/query 钉于 plan Current Baseline、README 指回 plan（nop-dao 上游直挂包不存在，契约锚=05-persistence-boundary.md 文档锚）。钉面落点两形并存（README vs plan）均含可复现锚值，不立 finding；后续交付建议收敛 README 形。
- **ISS-0044/0048/0049 跟踪一致性**：ISS-0044 主文件含追记 1/2/5 + 孤片并回注记（wi11at F-1 修复在位）；ISS-0048 两实例（nop-kernel/nop-ai-toolchain）已载、本 roadmap 暂无示例面（WI12 未来）；ISS-0049 陈述的默认基线 `(1031,992,994,1036)` 实测仍过时（现真值 1269,1230,1232,1274，且其追记真值 1200,1161,1163,1205 亦已两轮过时）——**该事实本身即 ISS-0049（open）的持续在案证据，不另立载体**；WI6 若触及可顺手在 issue 追记新真值，CI 接线归既有载体。
- **`## Deep Audit Record` 为 `(empty)`**：本 roadmap 审核链首环，预期态；本审 paste-ready 回执行由 lead 落入（wi29 F-2/wi11at F-2 先例：勿重演 Record 空置到链尾）。
- **WI2 基线误跑订正在案**：执行者曾主张基线 1197/1158/1160/1202（复测跑丢 nop-dao 12 测），wi2ds-reverifier 复审裁决 dispatch 基线 1209/1170=1166+4/1172/1214=1212+2 正确（WI1 三方回执互证 + 1237=基线+28 逐位吻合 + delta 自相矛盾），P2 基线句已闭口前订正且 grep-verified、closure acceptance 在案——记录完整，非 ISS-0044 家族（裁决原文自记「非 ISS-0044 家族」）。

---

## WI18 预扫候选（非 finding，carrier = WI18 自然承接）

- **跨包测试 fixture 重复**（全为 `*_wbtest.mbt` 包级私有，非生产代码重复）：`fn chk(cond : Bool)` ×4（orm-model model/ddl、dbtool meta/sync 四个 wbtest 同形）；`fn g(name : String)` ×2 + `fn default_query()` ×2（nop-query model/exec 两 wbtest 同形，exec 侧 `@mdl.` 限定变体）。生产 `fn` 名去重扫描（`^(pub )?fn`，去 `_test`）除上述外**零跨包同签名重复**——4 module 无 WI29 F-3 / wi11at F-3 族的私有 util 膨胀。
- TODO/FIXME/XXX/unimplemented grep：零命中（ERR_XXX 占位词不在 4 module 范围）。
- 命名：4 module 名实相符；`alias` 保留字改名（alias_name/join_alias/owner_alias）、`method`→http 无关面均已在 README 保真表登记，无未登记命名漂移。
- 死代码：`probe.mbt` 的 priv trait stub 入口 `probe_fixed` 落主文件（WI4 偏差①已自登记为工具链死代码分析面）——WI18 清理时复评，不新增载体。

---

## 复核证据（独立实跑，HEAD afc1c37）

### 1. 全量门禁（NOP_PG_LIVE_TESTS unset，实跑 exit 0）

| 门禁 | 结果 |
| --- | --- |
| `moon check --deny-warn` | exit 0 |
| `moon check --deny-warn --target all` | exit 0 |
| `moon fmt --check` | exit 0 |
| `moon test --target all` | exit 0；**wasm 1269 / wasm-gc 1230（1226+4 unsupported）/ js 1232 / native 1274（1272+2 unsupported）**——与委托基线逐位一致；unsupported 6 处全在 examples async 面，4 module 内零 unsupported |
| `node tools/check-test-counts.mjs 1269,1230,1232,1274` | exit 0，四行逐位一致 |
| age-docs 三检（check-doc-references / check-doc-timeliness / check-docs-garbled --blocking） | 三者 exit 0 |
| `check-plan-receipt-format`（docs/plans/nop-data-service） | 4 plans / 4 Draft Review Record / 0 malformed |
| `plan-status --check` ×4 | 全 delivery-ready（Git payload check still required） |
| 成员级 | `modules/nop-dao`（driver 4 + session 8 = 12）、`nop-query`（model 12 + exec 16 = 28）、`nop-orm-model`（model 10 + ddl 10 = 20）、`nop-dbtool`（meta 4 + sync 8 = 12）包级 grep `^test` 机械计数，四 module 计数与 WI1–WI4 三方回执互证一致 |

### 2. 事务/驱动契约

- **nop-dao INV-S2**：`Session` 显式脏跟踪在案——`session.mbt:55` `driver : &@driver.Driver` trait 字段（live probe 结论「trait 可作字段/参数」钉入 plan，Evidence 过时结论已订正）；attach/set/flush 参数化 SqlDesc 仅 INSERT/UPDATE、成功清脏/失败保脏/窗口内新脏不丢弃、回滚快照与 DELETE-marker flush 双排除钉定（README/INV 注 + 测试）；`with_tx` 组合事务边界 + `TxAbort` 测试错误面分离于 `pub suberror SessionError`（INV-SE4 错误面有限枚举；driver 失败信号=行数，降级登记）。
- **nop-eql face-shrink**：五面迁出（`Driver`/`DriverEvent` 四变体/`MockDriver`/`MockDriver::new`/`with_tx`）——module map §2 行 2 + §2 注 L40 裁决登记行（方案 b 所有权移转、委托 shim 不可行论证、文档化破坏性变更声明）、nop-eql README L19/L34（13→10 测试口径）、moon.mod description 同步（「driver contract migrated to nop-dao」）四面对账一致；nop-eql 10 测试随全树绿。
- **nop-dbtool 档序 vs OrmDbDiffer**：`sync_ddl` 档序覆写镜像上游（表 add→update→remove；表内 addCol→dropIdx→dropUK→dropCol→modify 响亮→addUK→addIdx；索引删除忽略；UK/索引 update=drop+add），语句发射复用 WI3 `apply_diff` 单操作面 + 唯一私有 DROP CONSTRAINT 发射；列类型/modify 响亮 `EUnsupportedOp` 不扩 orm-model pub face——WI4 plan Closed Adjudication ①–⑦ 与测试（档序精确序列/无用差矩阵/响亮位/UK·索引 drop+add/删除忽略/defaultValue 归一/双方言引用）逐项在案。

### 3. 无反射装配

4 module 全 src grep `reflect|dynamic_call|method_missing|invoke_dynamic`：**零命中**。关联解析/行集/探测入口全显式注入（`ModelResolver`/`QueryRunner`/`DbProbe` pub(open)/priv trait + 测试 stub），无运行期类型名推断。

### 4. 值/错误单一谱系

- **Value**：4 module 值域唯一来源 `entropy-cloud/nop-core/value`（`@vae` 别名，逐包 moon.pkg + 使用计数实测）；全树零影子 `Value` 定义；SQL 承载唯一 `@eql.SqlDesc`（AST `Lit/In/SqlDesc.values` = nop-core Value，§3 边表在案）。
- **错误谱系**：对外错误各 module 单一 `suberror` + 受检 raise——`SessionError`（dao/session）、`QueryModelError`（query/model，`pub(all)`）、`OrmModelError`（orm-model/model，含 `EUnsupportedOp` 单谱系构造位）、`DbToolError`（dbtool/meta，`pub(all)`）——与 nop-core error 域形态一致；域规范 owner 缺口 = ISS-0047（open）既有登记，非本审新增。测试内部 `TxTestError`/`TxAbort` 为 priv 测试错误面，不外泄。

### 5. 后端矩阵

四后端全绿逐位合基线（§1）；4 module 均纯模型/计算面（JDBC/连接=宿主降级，README 保真/降级表登记），四后端验证口径成立，无 live-DB 依赖。

### 6. 证据口径

- 4 plans（nop-data-service）receipt 面完整：0 malformed；执行/复审/closure 三 actor 独立性记录在案（WI2 plan 抽样直读：executor wi2ds-executor / reverifier `#reverify-wi2ds-reverifier-1-eb43316a` / closure `#audit-20261229-0700-…-1-7f2c8b19`，五方互异）。
- 探针钉定：4/4 满足 ISS-0045（见观察项）。
- roadmap 勾选面：WI1–WI4 `[x]`、WI5–WI17 `[ ]`，与 4 plan receipt、`docs/logs/2026/12-28.md` WI1–WI4 节一致；`## Deep Audit Record` `(empty)` 预期态。
- module map §6.3/§6.4 行同步面：nop-dao/nop-orm-model 两行完整一致；nop-dbtool 行截断（F-1）、nop-query 行缺计数（F-2）、两处预留边标注口径（F-3）为全部漂移——**§6 两节其余列（职责/依赖/依据）逐行实态对账无其它矛盾**。
- WI2 基线误跑订正记录完整（见观察项）。

## 结论

M1 四 module 的交付在门禁、事务/驱动契约、无反射、值/错误谱系、后端矩阵、plan/回执面上成立；P2 两条（F-1 dbtool 行截断、F-2 query 行缺计数）+ P3 一条（F-3 预留边标注口径）均为 module map 权威面文档缺陷，随 WI6 一并消费修复。报告冻结。

*(paste-ready Deep Audit Record 行见审计者交付 lead 的回执)*
