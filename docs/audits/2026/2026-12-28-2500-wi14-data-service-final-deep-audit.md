# WI14 独立深度审核报告（最终） — nop-data-service（冷启动独立，7 module + 服务集成示例全量复核）

- 日期：2026-12-28（Asia/Shanghai，2500 档）
- 审计者：wi14ds-deep-auditor（冷启动独立；非本 roadmap 任一 WI 执行者/复审者/closure 审计者（wi1ds/wi2ds/wi4ds/wi9ds/wi10ds/wi11ds/wi12ds-executor 及各 reverifier），非 wi5ds-deep-auditor/wi7ds-open-auditor/wi13ds-reconciler，非前 roadmap 任一审计者（wi9/wi11/wi17/wi19/wi26/wi27/wi29/wi8-at/wi9-at/wi11-at），非 lead）
- HEAD：`27e5f6f`（工作树 clean，仅本报告新增）
- 工具链：`export PATH="$HOME/.moon/bin:$PATH"`；`NOP_PG_LIVE_TESTS` 全程 unset；全部门禁与计数为本次实跑（非引用回执）
- 范围：本 roadmap 交付的 7 个 module（`modules/nop-{dao,query,orm-model,dbtool,biz,auth,rpc}`）+ 服务集成示例（`examples/nop-service`）+ 测试与文档（plans/logs/module map/roadmap/issues）
- Dedup 基线：docs/audits/2026/ 全部 30 份（尤其 2026-12-28-2200-wi5 阶段 1 深审、2026-12-28-2300-wi7 阶段 1 开审、2026-12-28-2400-wi13 对账及全部更早报告）、docs/issues/ ISS-0001..0049（含 ISS-0044 追记 1/2/5、ISS-0045 追记 2、ISS-0048 三实例追记）、docs/lessons/ 01–10、各 roadmap Deep Audit Record（含 WI6/WI8 修复记录）

## Verdict

**pass-with-findings**（P0 = 0，P1 = 0，P2 = 1，P3 = 0；唯一 finding 为 WI13 对账环节缺日志节——规则 7 家族复发，非行为缺陷，不阻塞）。全量门禁独立实跑逐位合委托基线（全树 1326/1287=1283+4/1289/1331=1329+2；示例 150/135/135/150）；事务/驱动契约（with_tx 单点所有权 + store 适配零自管事务）、无反射装配、值/错误单一谱系、后端矩阵 bitwise、WI13 修复落地（module map nop-biz/nop-rpc 两 deps 单元）、ISS-0045 探针钉定、8 plans delivery-ready 配对全部成立。

---

## Findings

### F-1（P2）WI13 跨层依赖对账环节无日志节——规则 7 家族第 3 例（WI28 F-2 / WI7 F-2 家族复发）

- **Anchor**：`docs/logs/2026/12-28.md` 全文 grep `wi13ds|依赖/契约一致性检查|2026-12-28-2400-wi13` **零命中**；docs/logs/ 全目录与 docs/plans/nop-data-service/ 同样零命中。
- **Evidence**：WI13（本 roadmap）已 `[x]`，其交付 = module map §6.3–§6.4 两处 deps 单元编辑（nop-biz `nop-ioc`、nop-rpc serialization/biz 措辞改写）+ 对账报告 `docs/audits/2026/2026-12-28-2400-wi13-data-service-deps-reconciliation.md` + 11 目录独立 moon check——为主干显著变更（触碰 owner-doc 权威面），roadmap Work Item Status M4 叙事行与报告均在案，唯日志面断链。先例对照：kernel WI28 F-2（WI26 落地缺日志节 → 补节）与 WI7 F-2（WI5/WI6 环节缺日志节 → WI8 补节）同族；WI13 对账报告自陈「未提交、不触碰 roadmap」，日志责任无人承接。
- **Severity**：P2 —— 日志纪律缺口（规则 7）：对账的实测口径（声明边 × 包级边 × 消费计数）目前只活在报告与 roadmap 叙事行，日志面无法检索 `wi13ds` actor；非行为缺陷。
- **Why-new**：WI28 F-2 为 kernel 面、WI7 F-2 为本 roadmap WI5/WI6 环节；WI13 对账环节为第 3 例，此前无任何审核覆盖该环节的日志完备性（WI13 报告自身不属审核报告）。
- **Carrier**：WI15（补日志节：wi13ds-reconciler actor/日期/HEAD/报告路径/两处 deps 单元修复摘要——kernel WI26 补节先例形；与 WI15 消费本报告其它动作同批落地）。
- Disposition: → WI15

### 观察项（非 findings，登记以免重复发现）

- **探针钉定口径实数订正（委托口径「8 README pins」的分解）**：6/7 新 module README 载全形 pin `…@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（query/orm-model/dbtool/biz/auth/rpc，含包级 README 与源码头注同值）；`nop-dao` 上游直挂包不存在（README L7 自陈），契约锚为 05-persistence-boundary.md 文档锚、pin 落 plan Current Baseline（L16）——ISS-0045 追记 2 的「登记形态」（历史 module 触及时补钉），**conformant**；第 8 个 README（`nop-postgres`）无上游 worktree 探针（推导面 = 本仓 W3/W7/W10 guide 文档），ISS-0045 不适用、无 pin 需求。**零违例**；后续委托/回执表述建议用「6 README pins + 1 plan 登记 + 1 无上游探针」精确口径。
- **ISS-0044/0049 跟踪一致性**：本审全部计数取 `moon test` tail 原始行机械复数（成员级 grep `^test` 逐位），零转写、零静默 no-op；`tools/check-test-counts.mjs` 仍无 CI 接线、无参默认基线仍过时——ISS-0049（open）在案证据的持续，不另立载体。ISS-0048 第三实例（examples/nop-service）已如实在案（issue 追记 + 示例 README 双披露）。
- **ISS-0046/0047 不触及**：本 roadmap 7 module 无 eval 接缝字符串化承载（错误全部 typed suberror）；error 域规范 owner 缺口（ISS-0047）仍 open、既有载体，本审不新增。
- **`## Deep Audit Record` 现态**：WI5/WI7/WI13 三行索引+叙事在案，非空置；WI14 回执行由 lead 落入（本报告尾注 paste-ready 行）。
- **WI7 F-5 修复在位**：WI1 日志节（2026-12-29）已归位至 12-29 组末位（WI12→WI11→WI10→WI9→WI1），逆向时序恢复；WI8 F-4 修复在位（Current Baseline 五条全部带立项时点限定+现时态括注；全仓无 stale「Driver 在 nop-eql」残留——本审 grep 复证零命中）。
- **age-drift 先存漂移**：WI13 记录在案的安装元数据漂移（age-drift exit 1）非本 roadmap 引入，本审未复跑该非门禁脚本。

---

## WI18 预扫候选（非 finding，carrier = WI18 自然承接）

- **既有候选复证（全部仍准确）**：wbtest fixture 重复 `chk`×4（orm-model model/ddl、dbtool meta/sync 四 wbtest——本审 grep 复证 4 文件）；`g`×2 + `default_query`×2（nop-query model/exec，exec 侧 `@mdl.` 限定变体）；`probe_fixed` stub 仍在 `modules/nop-dbtool/src/meta/probe.mbt:37`（pub 面，WI4 偏差①登记）；lesson 候选 4 条（方案 b 抽取裁决 / 上游面误记订正 / isUselessDiff 证据简化 / WI2 基线误跑对账）在 roadmap WI8/WI6 记录与 plan 内完整在案，提炼时按 lesson-writing 去重路由。
- **新候选（本审新增）**：①lesson 候选——deps 单元措辞须以 moon.mod 实测为先：「声明未消费」vs「预留边未声明」混用已三例复发（WI5 F-3 两行 → WI13 F-1 nop-biz + F-2 nop-rpc；WI26 口径规则行在案仍复发），符合「重复失败模式 → lesson」晋级条件；②lesson 候选——同步 trait vs async 宿主 I/O 的桥函数承载形（nop-query QueryRunner × nop-postgres async client，WI12 工具链事实；biz/rpc typed-raise 收窄两例可并入同节「跨包 typed-raise 与异步边界」主题）；③命名/死代码：TODO/FIXME/XXX/unimplemented 全 7 module + 示例 src **零命中**；生产 `fn` 跨包同签名重复零命中（WI5/WI7 扫描口径复证）；`excluded_capture_headers`/`propagate_headers` 零参函数承载数组常量集为 `pub const` 工具链限制的登记形（非死代码，README/日志在案）——无新增清理项超出既有清单。

---

## 复核证据（独立实跑，HEAD 27e5f6f）

### 1. 全量门禁（NOP_PG_LIVE_TESTS unset，实跑 exit 0）

| 门禁 | 结果 |
| --- | --- |
| `moon check --deny-warn` | exit 0（359 tasks） |
| `moon check --deny-warn --target all` | exit 0 |
| `moon fmt --check` | exit 0 |
| `moon test --target all` | exit 0；**wasm 1326 / wasm-gc 1287（1283+4 unsupported）/ js 1289 / native 1331（1329+2 unsupported）**——与委托基线逐位一致 |
| `node tools/check-test-counts.mjs 1326,1287,1289,1331` | exit 0，四行逐位一致 |
| age-docs 三检（check-doc-references / check-doc-timeliness / check-docs-garbled --blocking） | 三者 exit 0（references 167 active docs；timeliness 64 docs 0 findings） |
| `check-plan-receipt-format`（docs/plans/nop-data-service） | 8 plans / 8 Draft Review Record / 0 malformed |
| `plan-status --check` ×8 | 全部 **delivery-ready**（Git payload check still required）——8 plans 与 8 个已勾 WI 配对完整 |
| `examples/nop-service && moon test --target all` | exit 0；**wasm 150 / wasm-gc 135 / js 135 / native 150**——逐位合委托基线 |
| 成员级（grep `^test` 机械计数） | dao driver 4 + session 8 = 12；query model 12 + exec 16 = 28；orm-model model 10 + ddl 10 = 20；dbtool meta 4 + sync 8 = 12；**biz core 15；auth pathauth 12 + acauth 14 = 26；rpc core 16**（后三者为 M2 交付，WI5 未覆盖，本审首次实数）与日志/module map 行三方一致 |

### 2. 事务/驱动契约

- **with_tx 单点所有权**：`Driver::with_tx`（`modules/nop-dao/src/driver/driver.mbt:83`，begin→body→commit/失败 rollback + 顺序测试）为本 roadmap 唯一事务原语；`nop-biz` CrudBiz mutation 三方法经 `@drv.with_tx` 包裹（`crud.mbt:74`，INV-C5；闭包交界 `raise Error` 投影登记在案），`BizStore` 为 `pub(open)` 注入 trait；示例 `PgStore` 零 begin/commit/rollback 调用（WI12 直调反证测试在位，本审无 store 自管事务代码）；`SessionError`（dao session，INV-SE4 有限枚举）/`TxAbort` 测试面分离形态维持。
- **nop-eql face-shrink 端态维持**：nop-dao driver mbti 承载 Driver/DriverEvent/MockDriver/with_tx 五面；nop-eql 零残留（WI13 复核 + 本审无回迁迹象）。

### 3. 无反射装配

7 module + 示例 src 全量 grep `reflect|dynamic_call|method_missing|invoke_dynamic`：**零命中**。BizModel 注册/action 解析（method_invoke 显式序）、auth 判定（ResourceRoles/RoleDataAuth 显式登记表）、rpc 路由（RpcInvoker 显式注册表）、query 执行（QueryRunner/ModelResolver 注入）、示例组装（assemble_* 显式装配函数）全部显式表/注册表，无运行期类型名推断。

### 4. 值/错误单一谱系

- **Value**：值域唯一来源 `entropy-cloud/nop-core/value`（`@vae` 别名；dao 27/query 79/orm-model 3/dbtool 15/biz 75/auth 27 消费计数——WI13 对账数字本审抽查一致）；rpc 包级零 import（纯 Bytes 逻辑自足，声明边仅 nop-core 如实保留）；全树零影子 `Value` 定义。
- **错误谱系**：各 module 对外错误单一 suberror + typed raise——`SessionError`（dao）、`QueryModelError`（query，pub(all)）、`OrmModelError`（orm-model，含 EUnsupportedOp 单谱系）、`DbToolError`（dbtool，pub(all)）、`BizError`（biz 五变体，mbti 实核）、`AuthError`（auth；测试面 `raise_unknown`/`EUnknown` 兜底登记形）、`RpcError`（rpc）、示例本地 `SliceError`（BizError 构造子跨包只读的登记形）——零字符串化承载、零跨 module 第二错误模型。

### 5. 后端矩阵（bitwise）

全树四后端逐位合基线（§1）；示例 150/135/135/150——`src/pg` 包 `supported_targets = "native+wasm"` 使 wasm-gc/js 少 15（pg 包），slice 包四后端 uniform，与 README 口径一致；live 冒烟 `NOP_PG_LIVE_TESTS` 门控缺省 skip（本审 unset，skip 路径绿）；本审 unset 与交付口径一致，无 live-DB 声明。

### 6. 证据口径

- **ISS-0045 探针钉定**：6 README pins 全形 + dao plan 登记 + postgres 不适用（见观察项精确口径）；query/orm-model/dbtool 包级 README 与源码头注同值互证。
- **Plan 回执**：8 plans 全 delivery-ready、8 DRR / 0 malformed、`status: active` 为项目先例形态；WI1–WI4/WI9–WI12 执行-复审-closure 三 actor 独立性记录在案（WI5 报告抽样直读 + 各 plan receipt 面）。
- **WI13 修复落地复证**：module map §6.4 nop-biz 行「`nop-ioc` 预留边未声明——WI13 对账实测：moon.mod 未声明、包级零消费…」与 §6.4 nop-rpc 行「moon.mod 声明边仅 `nop-core`，包级实际零 import 声明未消费…；`nop-serialization`/`nop-biz` 未声明未消费（裁决④…）」均已在 HEAD；`modules/nop-biz/moon.mod`（core/dao/orm-model 三边）与 `modules/nop-rpc/moon.mod`（仅 core）实测一致；WI5 F-3 orm-model/dbtool「预留边未声明」措辞维持。
- **Roadmap/日志一致性**：勾选面 WI1–WI13 `[x]`、WI14–WI18 `[ ]`（WI19 M3 遗留未勾，其 deps 语义不阻 WI14）、WI13 无日志节 = 唯一缺口（F-1）；`## Deep Audit Record` 三行索引在案。

## 结论

7 个 module、服务集成示例、测试与文档的门禁、事务/驱动契约、无反射装配、值/错误谱系、后端矩阵、plan/回执/探针证据面全部成立；唯一 P2（WI13 对账缺日志节）随 WI15 消费修复。报告冻结。

*(paste-ready Deep Audit Record 行见审计者交付 lead 的回执)*
