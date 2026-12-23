# 2026-12-24 porting-difficulties 深度审计记录（M7-WI34）

> 对象：`docs/moonbit-guide/07-porting-difficulties/`（index + template + 4 盘点 + 20 方案 = 24 份文档）+ `examples/prototypes/` 7 包
> 审计者：独立冷启动子代理 `wi34-deep-auditor`。**审计者未参与 porting-difficulties roadmap 任何 WI 的起草、执行或闭环审计。**
> 结论：**需修复后接受**（blocking 0 / major 3 / minor 6；修复归 WI35）

## 1. 范围

- **盘点（4）**：`nop-platform/00-inventory.md`、`nop-chaos-flux/00-inventory.md`、`nop-app-erp/00-inventory.md`、`nop-app-iot/00-inventory.md`。
- **方案（20）**：nop-platform 01–07、nop-chaos-flux 01–05、nop-app-erp 01–04、nop-app-iot 01–04。
- **原型（7 包）**：`examples/prototypes/` 下 value_and_errors、eql_subset、enum_vm、delta_merge、state_machine、mqtt_codec、ts_query。
- **路由/模板核对（不计发现统计）**：`index.md`、`template.md`。
- 语料（只读取证复核）：`/Users/abc/app/nop-entropy`、`/Volumes/data2/app/nop-chaos-flux-wt/nop-chaos-flux-master`、`/Users/abc/app/nop-app-erp`、`/Users/abc/app/nop-app-iot`。

## 2. 方法

1. **横向对比**：20 份方案间接口/术语/承诺冲突（错误分类族、Value 表示、SqlDesc 绑定值面、状态措辞口径）。
2. **语料抽查**：每份方案 ≥1 个带行号/带计数的语料锚点逐条实测复核（`sed -n`/`grep -n`/`wc -l`/`find | wc -l`）；盘点计数口径抽验（xbiz/xmeta 736×2、IoT 122×2、flux-core index.ts 239 行、flux-formula 测试文件数、e2e spec 259、ERP 顶层 fsm 4+103 等）。
3. **原型逐包测试复现**：`cd examples/prototypes/<pkg> && moon test --target all` 全部 7 包实跑（四后端）；逐包 API 签名对照对应方案 §5/§6 契约（每包 ≥3 个签名）；测试体逐条读验（断言内容 vs 测试名声称）。
4. **机械门复跑**：`check-doc-references` / `check-doc-timeliness` / `check-docs-garbled` 全部 exit 0。
5. **精读深度声明**：4 份盘点 + index/template + 方案 01/02/03（platform）全文精读；其余 17 份方案做八节结构全查（grep 标题）+ 头部/候选否决节/§5 契约表/语料锚点定向抽读——非逐字全文精读，已作为审计深度边界登记（§6 偏差 2）。

## 3. 发现分级表

### Blocking（0 条）

无。未发现语义契约违约、证据捏造风险或原型测试失败；抽查的全部语料锚点与引用一致。

### Major（3 条）

| # | 位置 | 描述 | 建议（WI35） |
| --- | --- | --- | --- |
| M-1 | `docs/moonbit-guide/07-porting-difficulties/index.md:44`（§3 前导）、`index.md:80`（WI33 行） | index §3 前导写「roadmap 勾选 32 项……WI33 执行中」，WI33 行状态 `⏳ 计划中`；实测 `docs/roadmaps/porting-difficulties-roadmap.md:65` 已勾 `[x] WI33`、全 roadmap `[x]` 计 33，且 `docs/logs/2026/12-23-porting-difficulties.md` 已记录 WI33 验收闭环。index 与 roadmap/logs 状态冲突（WI33 自身的 §3 前导更新在 WI33 闭环前落笔，闭环后未回刷）。 | WI35 同步 index §3：前导改为「33 项已勾选、WI34/WI35 进行中」，WI33 行状态改「🚧 验收中」或按 roadmap 实态。 |
| M-2 | worktree 根 `moon.mod`；plan verify 表 `docs/plans/porting-difficulties/2026-12-24-0430-wi34-deep-audit-plan.md:48-49` | 原型「逐包」四后端验证口径不成立：7 个原型包均非独立 module（单一 `moon.mod` 位于 worktree 根），`cd <pkg> && moon test --target all` 实际解析到模块根并运行**全模块** 115 个测试——7 个包目录的输出完全相同（115/114+1 unsupported/117/114+2 unsupported）；`moon check --deny-warn` 在各包目录输出 `no work to do`。plan B2 修复声称「逐包真实编译」，实测为「逐包触发全模块编译/测试」，包级隔离不存在。原型测试内容本身全通过（78 个原型内联测试在各后端 ok，见 §4），故不升级 blocking；但「7 包 × 四后端」若按包级计数理解会误导后续验收。 | WI35 二选一并登记：(a) 为每包建独立 `moon.mod` 实现真隔离；(b) 在 plan/index 明示现行口径为「单模块全量运行、包级计数以 `grep -c '^test'` 为准」，并修正 verify 绑定注释。 |
| M-3 | `examples/prototypes/ts_query/model.mbt:53-57`（`SqlValue { SVStr, SVInt }` + 注释「SqlDesc（INV-T5，WI10 契约同型）」）；对照 `docs/moonbit-guide/07-porting-difficulties/nop-platform/05-persistence-boundary.md:83,114`（SqlDesc 绑定值 = WI8 `Value` 最小投影）与 `examples/prototypes/eql_subset/contract.mbt:134`（W-4 五类绑定值 VInt/VDec/VStr/VNull/VBool 实测） | ts_query 声称 SqlDesc 与 WI10「契约同型」，但其绑定值 `SqlValue` 仅 2 变体（字符串/Int64），而 WI10 契约面与 eql_subset 原型均为 WI8 `Value` 族（含 VDec/VBool/VNull）。数值绑定值（如聚合窗口 interval_ms 走 Int64 尚可，但金额/比率类绑定在 2 变体面下无处安放）与「同型」声明构成 spec-vs-code 漂移；WI32 日志登记了 SqlValue 本包新定义，但未登记与 WI10 Value 面的缩水差异。 | WI35 在 `nop-app-iot/02-time-series.md` 或 index §5 登记口径：「SqlValue 为 WI8 Value 的 2 变体投影，同型指 SqlDesc{sql,values} 结构形状而非绑定值全域」，或扩 SqlValue 变体补齐。 |

### Minor（6 条）

| # | 位置 | 描述 |
| --- | --- | --- |
| m-1 | `docs/moonbit-guide/07-porting-difficulties/nop-chaos-flux/00-inventory.md:20,97`（「全仓 982 个 test 文件」） | 实测 `find packages -name "*.test.ts"` = 986（只读语料持续演进）。该漂移**未**在 index §5 已知口径漂移登记（WI33 只登记了 flux-formula 16 vs 18 与行号漂移两项），属未登记计数漂移。 |
| m-2 | `examples/prototypes/enum_vm/expr.mbt:26-35` vs `examples/prototypes/value_and_errors/value_numeric.mbt:218` | 仓库现存两条 `Value` 谱系：enum_vm 的 JS 语义域（VNull/VUndef/VBool/VNum(Double)/VStr/VList/VObj）与 value_and_errors 的 Java/BigDecimal 语义域（VNull/VBool/VInt/VDec/VStr/VList/VMap）。各自文档已声明承袭来源（enum_vm 承袭 WI16 flux/JS scratch；value_and_errors 承袭 WI8），语义分叉有据，但无任何一篇文档显式说明两谱系最终是并存（各自服务 nop/flux 两 corpus）还是终态统一——跨移植项目的建模决策缺口，建议 WI35 加一句口径说明。 |
| m-3 | `examples/prototypes/value_and_errors/error_model.mbt:86-93`（`ErrorKind { Dao, Eql, Other }`）与 `mqtt_codec/errors.mbt:14`（MqttError 9 变体）、`enum_vm/expr.mbt:39`（EvalError）、`delta_merge/model.mbt:33,52`（MergeError/WriteError） | 错误分类族按包分立，与 WI6「按域拆 suberror」范式一致、WI31 日志已登记 MqttError 本包新定义理由——非缺陷；但 value_and_errors 的跨包分类收敛面 `ErrorKind::Other` 会吞掉后续新增域错误，且该收敛点的扩展责任未在任何文档登记。 |
| m-4 | `docs/moonbit-guide/07-porting-difficulties/template.md:4`（状态枚举「调研 / 方案 / 原型已验证」） vs 20 份方案头部实际写法「方案（样例已验证）」 | 模板状态枚举与实际头部措辞不完全一致（样例已验证 ≠ 原型已验证：scratch 样例与 M6 原型是两个验证层级，各方案 §6 已区分，但模板未体现）。cosmetic。 |
| m-5 | `docs/moonbit-guide/07-porting-difficulties/index.md:16-23`（§1 状态图例） | §1 图例只定义 ⏳ 计划中 / 🚧 调研 / 📐 方案 / ✅ 原型已验证；§3 表大量使用「🚧 验收中」复合措辞，图例未列该用法（README 的口径说明行有解释，index 图例本身缺项）。 |
| m-6 | `_tmp/docs-garbled-check/`（`node tools/check-docs-garbled.mjs` 报告） | heuristic 报 docs/logs/2026/12-23-porting-difficulties.md 两处 `Σ`（U+03A3）unexpected-letter；实为数学语义正当使用（Σdebit/Σcredit），非乱码。备案防误判，非缺陷。 |

### 已登记漂移复核确认（不计新发现）

- ERP「5 个顶层 FSM」vs 实测 4 顶层 + generated/ 103 生成：实测确认（`ls state-machines/*.fsm.xml` = 4；`generated/` = 103），index §5 条目 1 登记有效，正文不回写的处置维持。
- flux-formula 测试文件 16 vs 18：实测 `src/*.test.ts` = 16、`compile/` 下 = 2，合计 18；index §5 条目 2 登记有效。
- ERP approveStatus 锚点 `_ErpSalOrder.xmeta:108`、语料行号漂移登记（index §5 条目 4）：复核一致。

## 4. 原型复现表（7 包 × 四后端，2026-12-24 实跑）

命令：`export PATH="$HOME/.moon/bin:$PATH" && cd examples/prototypes/<pkg> && moon test --target all`。**注意（M-2）**：各包非独立 module，`Total tests` 为全模块计数（7 包输出相同）；包级测试计数以包内 `^test` 块实数为准，全部在对应后端 ok（verbose 输出逐条核对）。unsupported 均为既有登记基线（wasm-gc 1、native 2，panic 类测试），非本审计新增失败。

| 包 | 包内测试数 | wasm | wasm-gc | js | native | 模块级 Total（四后端同值） |
| --- | --- | --- | --- | --- | --- | --- |
| value_and_errors | 17（7+10） | 17/17 | 17/17 | 17/17 | 17/17 | 115 pass / 114+1 unsup / 117 pass / 114+2 unsup |
| eql_subset | 13（9+3+1） | 13/13 | 13/13 | 13/13 | 13/13 | 同上 |
| enum_vm | 10 | 10/10 | 10/10 | 10/10 | 10/10 | 同上 |
| delta_merge | 8 | 8/8 | 8/8 | 8/8 | 8/8 | 同上 |
| state_machine | 11 | 11/11 | 11/11 | 11/11 | 11/11 | 同上 |
| mqtt_codec | 10 | 10/10 | 10/10 | 10/10 | 10/10 | 同上 |
| ts_query | 9（8+1） | 9/9 | 9/9 | 9/9 | 9/9 | 同上 |

**契约保真抽查**（每包 ≥3 签名对照方案 §5/§6）：value_and_errors（`ErrCtx.params: Map[String, Value]` 已按 WI6 R-3 承诺升为 Value；`classify`/`should_rollback`/`FailureBean` 与 WI6 §5 一致；`dec_div(a,b,scale~)` 与 WI8 §5 一致）；eql_subset（`lex(src, errs)`/`parse(src)->ParseOutcome`/`gen_sql(sel, Dialect)->SqlDesc`/`with_tx` 对齐 WI10 W-1～W-4 契约）；enum_vm（`compile/eval/exec` 双形态 + 30 条对拍向量 + 错误类对齐 W-2/W-4）；delta_merge（`merge_delta`/`make_layer`/`check_write`/`table_field_eq` 对齐 WI18 A-3～A-6）；state_machine（`transition`/`check_permission`/`PredicateRegistry`/`fin_voucher_table` 对齐 WI20 A-2～A-7，sal_approval 6 边表 Non-Goals 排除与登记一致）；mqtt_codec（`encode_frame`/`decode_frame`/`validate_payload`/`topic_matches`/`acl_subscribe` 对齐 WI22 §4 切分线 + INV-5；value 以 @json 承载不做 WI22 Value 投影的差异已在 WI31 日志登记）；ts_query（`bucket_index`/`downsample`/`query_latest_batch` rn=1/`aggregate_desc`/`BoundedWriteQueue` 对齐 WI23 §4 语义规格）。

**测试真实性**：抽读全部 7 包 contract 测试体（78 个测试名逐条列出比对），断言与测试名声称一致，未发现「测试名覆盖 X 实际只断言 Y」的空转测试；正反例成对、计数器断言（如 state_machine A-4 `predicate_evals==0`）、逐位向量（ts_query ⑥ 9 行向量人工核算值）均真实落码。

## 5. 结论

**需修复后接受**。24 份文档的语料锚点、计数口径、八节结构、候选否决质量总体扎实（抽查的全部行级引用实测命中，含 `MathHelper.java:114/126/1104`、`DialectImpl.java:636`、`OrmErrors.java:410`、`IotMqttHandler.java:250/357`、`FifoCostingStrategy.java:97/180/193`、`fin-voucher.fsm.xml:11` 等）；7 原型四后端全绿、测试真实。存在 3 条 major（index 状态过期、原型验证口径、SqlValue 契约同型漂移）须 WI35 修复后由 coordinator 复核接受；6 条 minor 随 WI35 顺带处置或登记。

机械门（本轮实跑）：`check-doc-references` exit 0（116 docs / 733 local 引用零悬空）、`check-doc-timeliness` exit 0、`check-docs-garbled` exit 0（2 处 Σ heuristic，见 m-6）。

## 6. 审计轮次记录

- `#audit-2026-12-24-porting-difficulties-deep-1-wi34-deep-auditor`（本轮，round 1）
  - 冷启动独立审计；范围 24 文档 + 7 原型包 + index/template 路由核对。
  - 发现：blocking 0 / major 3 / minor 6（另有 3 项已登记漂移复核确认，不计新发现）。
  - Verdict: **需修复后接受**；修复归 WI35，本轮只审计不修复（未改任何既有文档/代码；本文件为唯一新增交付物；未执行 git commit）。
  - 审计深度偏差备案：① 方案层 17/20 篇为「结构全查 + 锚点/§5 抽读」而非逐字精读（§2.5）；② `moon test` 复现发现包级隔离不存在（M-2），复现表按「模块级 Total + 包内测试计数」双口径如实记录；③ plan Phase 2（roadmap 回执登记/日志）归 dispatcher，不在本审计执行范围。
