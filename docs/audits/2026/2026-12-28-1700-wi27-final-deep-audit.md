# WI27 最终深度审核报告 — nop-kernel-runtime（冷启动独立，全量复核）

- 日期：2026-12-28
- 审计者：wi27-deep-auditor（冷启动独立；非本 roadmap 执行者/lead，非 wi9/wi11/wi17/wi19/wi26 审计者，非 wi*kr 执行/复审 actor）
- HEAD：`fddc83bbfc31cb1bb93e2bd3fd966ca9d13f9ef0`
- 工具链：moon 0.1.20261207 (454d7df 2026-12-07)；`NOP_PG_LIVE_TESTS` 未设
- 范围：本 roadmap 交付的 16 个 module（M1 八：serialization/vfs/cache/dataset/graph/jpath/validate/security；M3 四：xdefs/codegen/xpl/xpath；M5 四：ioc/config/plugin/boot）+ 内核集成样例 `examples/nop-kernel` + 测试与文档
- Dedup 基线：docs/audits/2026/{wi9、wi11、wi17、wi19、wi26 五报告}、docs/issues/ ISS-0044..0047、docs/lessons/ 01–09

## Verdict

**pass**（P0 = 0，P1 = 0；P2 1 + P3 3，均有 carrier 或登记指针）。全量门禁独立实跑逐位合基线；Nop 语义保真七项强声明抽查全部在案；无反射/显式注册表、Value 单一谱系、后端矩阵、证据口径成立，仅一处计数转写复发（F-1，ISS-0044 族）。

---

## Findings

### F-1（P2）module map nop-ioc 行测试计数 24 ≠ 实际 20 —— ISS-0044 转写复发

- **Anchor**：`docs/architecture/nop-moonbit-module-map.md` §6.2 `nop-ioc` 行（「meta/registry/dyn 三包 24 测试，四后端绿」）。
- **Evidence**：HEAD 实测 `modules/nop-ioc` 测试声明 meta 6 / registry 10 / dyn 4 = **20**（`grep -c '^test '`）；WI21 executor 回执（plan L97「包级 meta 6 / registry 10 / dyn 4 = 20 新增」）、reverifier 回执、closure-auditor 回执（「INV-1..7 标注测试 20 条」）三面一致记 20。module map 行独记 24。
- **Severity**：P2 —— 状态/证据面与实态漂移，正是 lesson 09（`docs/lessons/09-test-counts-and-receipt-hygiene.md`）钉定的手工转写失败族在 WI20 修复之后的第 5 次复发；非行为缺陷。
- **Why-new**：WI17 成员级计数覆盖止于 M3 十二 module（35/24/26/41/24/36/27/19/36/39/45/38，本审逐位复证一致）；M5 四 module 计数无前审覆盖面，WI26 对账只对边不对计数。ISS-0044 为同族登记，本条为其在新交付面的新实例（非重复登记）。
- **Carrier**：WI28（改 module map L149 「24 测试」→「20 测试」，按 lesson 09 规则取实跑原始行）。
- Disposition: → WI28

### F-2（P3）WI26 对账落地无 docs/logs 记录

- **Anchor**：commit `fddc83b`（仅 module map + WI26 报告 + ISS-0047 + roadmap 四文件）；`docs/logs/2026/12-28.md` 无 WI26 节（grep「WI26|wi26|对账」零命中）。
- **Evidence**：AGENTS 规则 7「Log after significant changes」——WI26 落了 module map 权威面裁决（5 行 deps 编辑 + §6 规则行）+ ISS-0047 登记，属显著文档变更；同文件同类先例（WI17/WI18、WI19/WI20 修复）均有日志节。
- **Severity**：P3 —— 流程卫生，非正确性。
- **Why-new**：ISS-0036（log discipline）为同族登记；本条为其在 WI26 的具体新实例，前五审均未覆盖（WI26 报告自身冻结于落地后）。
- **Carrier**：WI28（补 `docs/logs/2026/12-28.md` WI26 节，注明追溯补记）。
- Disposition: → WI28

### F-3（P3）roadmap「Current Baseline」节陈述与已交付态矛盾

- **Anchor**：`docs/roadmaps/nop-kernel-runtime-roadmap.md` §Current Baseline（L85、L89）。
- **Evidence**：「全部尚无正式 module 实现」「根 module 当前无 `moon.work`/`modules/` 布局」——HEAD 实态为 16 module 全部已提升、根 `moon.work` 26 member 在案。节头为「Current Baseline」现时态表述，与同文件 checkbox 权威面矛盾（规则 6 单一事实面）。
- **Severity**：P3 —— 叙述面陈旧，状态权威（checkbox）未漂移。
- **Why-new**：WI9/WI11 审计时该段尚属真值；WI17/WI19 未覆盖 roadmap 该节。作为最终深度审核的全量文档复核面为本审首次发现。
- **Carrier**：WI28（改为完成时基线描述或删除现时态断言；不新增状态账本）。
- Disposition: → WI28

### F-4（P3，口径澄清）「16 README 全部 path@commit 探针钉」前提不成立——M1 八 module 未钉，属 ISS-0045 已登记豁免形态

- **Anchor**：`modules/nop-{serialization,vfs,cache,dataset,graph,jpath,validate,security}/README.mbt.md` 探针引用（绝对 worktree 路径、零 commit 钉）；对照 M3/M5 八 module 全部 `…@5b0e96ca2489…` 锚形（ISS-0045 形）。
- **Evidence**：本审 grep 实测：M3/M5 每行 1–3 处 pin；M1 八行 0 处。
- **Severity**：P3 —— 非新违规：ISS-0045 建议条款 1 明文「后续 WI 的探针引用补 `path@commit`；历史 module 在触及同文件时补钉」；M1 未触即未钉为登记形态。审核委托口径中「all 16 module READMEs have path@commit probe pins」表述过强，特此澄清以防 WI28/WI29 误判为缺陷或误豁免。
- **Why-new**：dedup ISS-0045（open，载体在案）；本条仅登记口径事实，不另立载体。
- **Carrier**：ISS-0045（既有，open）。
- Disposition: → ISS-0045

### WI31 预扫候选（非 finding，carrier = WI31 自然承接）

- `fn substring_from` 跨包私有重复定义 5 处：`nop-config/src/source/source.mbt:231`、`nop-config/src/enhance/enhance.mbt:438`、`nop-xdefs/src/parse/parse.mbt:314`、`nop-xdefs/src/model/model.mbt:486`、`nop-xdefs/src/check/check.mbt:817`；`fn char_at` 2 处：`nop-config/src/dyn/dyn.mbt:203`、`nop-config/src/enhance/enhance.mbt:501`。行为保持清理时评估收敛为共享 util 包或维持包私有（包边界权衡由 WI31 裁决）。
- TODO/FIXME/死代码 grep：零命中（唯一 `XXX` 命中为 nop-core 注释内 `ERR_XXX` 占位词，非标记）。
- 命名：16 module 名实相符（`-codec`/`-schema` 收敛先例延续），未发现明显命名漂移。

---

## 复核证据（全量）

### 1. 门禁独立实跑（HEAD fddc83b，NOP_PG_LIVE_TESTS 未设）

| 门禁 | 结果 |
| --- | --- |
| `moon check --deny-warn` | exit 0 |
| `moon check --deny-warn --target all` | exit 0 |
| `moon fmt --check` | exit 0 |
| `moon test --target all` | exit 0；**wasm 1031 / wasm-gc 992（988+4 unsupported）/ js 994 / native 1036（1034+2 unsupported）**——与委托基线逐位一致 |
| age-docs 三检（check-doc-references / check-doc-timeliness / check-docs-garbled --blocking） | 三者 exit 0 |
| `check-plan-receipt-format` | 125 plans，123 Draft Review Record，0 malformed |
| `plan-status --roadmap nop-kernel-runtime` | 26/31 done；WI27–31 未勾，无 receipt 异常 |
| `examples/nop-kernel` 成员级（check/fmt/test --target all） | 全 exit 0；**四后端各 224/224**——与声明逐位一致 |

### 2. 成员级计数对账（16 module 逐位实测 vs module map 声明）

serialization 35 / vfs 24 / cache 26 / dataset 41 / graph 24 / jpath 36 / validate 27 / security 19 / xdefs 36 / codegen 39 / xpl 45 / xpath 38 / config 33 / plugin 20 / boot 17 —— **15/16 逐位一致；唯一例外 = nop-ioc（map 记 24，实测 20）→ F-1**。

### 3. Post-WI26 状态一致性

- 5 个「声明未消费」行内标注逐一核实：module map L135（vfs→core）、L140（jpath→serialization）、L153（security→core）、L149（ioc→xdefs）、L151（plugin→state-machine）——与 moon.mod 声明边、包级 import 实测三方一致（vfs/security 全五包/三包零 `entropy-cloud` 外部 import；jpath api/exec 只消费 `nop-core/value` 非 serialization；ioc 三包零 xdefs import）。
- plugin→serialization 实边已入 moon.mod（defn 包 `nop-serialization/xml`）+ 规划行已补记（L151）。
- §6 导语 deps 口径规则行 L126 **唯一实例**确认；README×5 披露句已收敛单点引用（nop-plugin README L21 等）。
- ISS-0047 在案（open，owner 落点裁决 = module boundaries 错误契约节，挂后续 WI）——与裁决文本一致。
- `examples/nop-kernel` 独立嵌套 module 形（不入根 moon.work、up-tree 十 member、224×4）与 WI26 报告 17 面表、WI25 日志记录一致。

### 4. Nop 语义保真抽查（七项强声明全部在案）

1. **nop-xdefs xdef-meta 自举**：`src/parse/parse.mbt:4-5`（绝不硬编码 `"xdef:"` 字面——XDefinitionParser.java:720 自举命名空间警告逐字投影）、`:33/:392`（`<xdef-meta:unknown-tag>` 自描述根形态，绑定④）。
2. **nop-xpl c:for / xpl:is**：`src/exec/exec.mbt:288`（c:for items VList 逐元素 / VNull 零迭代宽松缺省 + README L80 WI19 F-5 补披露在案）；`src/parse/parse.mbt:97` 元素派发序 slot 声明 → xpl:is 动态（TDynamic 重入，exec 按名重派发）→ xpl:ignoreTag → 内置，parse_test.mbt:236 ATTR_XPL_IS 测试在案。
3. **nop-xpath STag root-self**：`src/path/path.mbt:145-158`——STag 标签检查作用于当前节点自身（含谓词过滤后 push base），`/root` 首步命中根元素语义直证。
4. **nop-ioc INV face**：INV-1..7 全落（UnknownBean 显式 / findAutowireCandidate 两向消歧 / assemble 依赖序 + MissingDependency/CycleDetected / 非泛型 `pub(open) trait BeanOps` + `fn[T : BeanOps]` / 注解结构体字段 + AnnotationKind 闭合枚举 / meta 表扫描查询 / DynBean Value 解释 e2e）——源注记与测试标注逐条对应。
5. **nop-plugin 六态**：`src/sm/plugin_sm.mbt` PluginState 六枚举 + 穷尽矩阵（48 对 state×event：合法 18 + 类型化拒绝 + InvalidTransition 24，DeactivateFailed→FAILED）+ 暂停 = FLAG 非第七态（阈值 5、仅显式成功 activate 清除）——与 module map 行、WI23 偏差④口径一致。
6. **nop-config first-wins**：`src/source/source.mbt:6`（Composite 列表序 = 优先级高→低先列者胜）+ `:307-314`（profile 构造期逆序 → 前向遍历后列 profile 胜，`%profile.key` 前缀键首中覆盖透传）——上游 CollectionHelper.reverseList 投影在案。
7. **nop-boot ①-⑧**：README L12 上游启动序列①-⑧逐项（logStarting→command-args→shutdown-hook→CoreInitialization→banner→logStarted→nop-exec→destroy）+「插件激活非 CoreInitialization 阶段」换范式声明 + L30 保真行；lifecycle 四阶段 + LIFO shutdown 实现在案。

### 5. 无反射 / 显式注册表 / Value·错误单一谱系

- 全 16 module `src` grep：零 `Reflect`/`invoke_dynamic`/`dynamic_call`/method_missing 面；唯一 "reflect" 命中为 nop-ioc meta.mbt:8 设计来源注释（原型路径引用）。IoC/插件/元数据均显式注册表 + 编译期装配（BeanMeta/BeanRegistry/Initializer 显式列表）。
- **Value 单一谱系**：16 module 中消费 Value 的 13 个全部 import `entropy-cloud/nop-core/value`（vfs/graph/security 零 Value 面 = module map 行声明一致）；全树零影子 `Value` 类型定义（唯一命中 jpath `ValueAccessor` 为访问器枚举，非值类型）。
- **错误谱系**：对外错误 = 各 module `pub(all) suberror` + 受检 `raise`（如 `XmlError` xml.mbt:12），与 nop-core error 域形态一致；域规范 owner 缺口 = ISS-0047 已登记（裁决挂后续 WI，非本审新增）；eval 接缝字符串化 = ISS-0046 已登记（open，watch 形）。

### 6. 后端矩阵

四后端全绿且逐位合基线（见 §1）；`examples/nop-kernel` 独立形不入根 workspace、根计数零变化直证（WI25 日志口径复证）。nop-postgres 等 host-IO 面不在本 roadmap 16 module 范围。

### 7. 证据口径

- M3/M5 八 README 探针钉 `path@commit` 锚形（上游 HEAD `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，与 WI19 报告核验值逐位一致）；M1 八未钉 = ISS-0045 登记形态（F-4 澄清）。
- 17 plans（nop-kernel-runtime/）receipt 面完整：check-plan-receipt-format 0 malformed；WI21 执行/复审/收口三 actor 独立性记录在案（抽样直读）。
- roadmap 勾选面 26/31 与 plan receipt、日志链一致；`## Deep Audit Record` 空待本审回执（由 coordinator 落行）。
- 唯一计数漂移 = F-1（ioc 24≠20）。

## 结论

16 module + examples/nop-kernel 的交付在门禁、语义保真、约束面、证据面上成立；F-1 为唯一 P2（文档计数漂移，ISS-0044 族复发），随 F-2/F-3 一并由 WI28 消费修复。报告冻结。

*(paste-ready Deep Audit Record 行由审计者另行交付 lead)*
