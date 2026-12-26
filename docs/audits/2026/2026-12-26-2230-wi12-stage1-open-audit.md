# WI12 Stage-1 Open-Ended Audit — M1 baseline + M2 six offline-core modules（对抗式）

- Auditor: `audit-wi12-1`（冷启动独立开放式审计者，≠ audit-wi10-1、非本 roadmap 执行者）
- Date: 2026-12-26 22:30 (+08:00)
- Repo: `/Volumes/data2/app/nop-moonbit`, branch `main`, HEAD `93ff53f`
- Method: `docs/skills/common/open-ended-audit-prompt.md` + `docs/age-guides/audit-execution.md`（finding = anchor + evidence + severity + why-new + suggested carrier；verdict = 0 P0 且 0 未裁决 P1；本报告冻结，disposition 只在 carrier）
- Dedup baseline: `docs/audits/2026/2026-12-26-2200-wi10-stage1-deep-audit.md`（F-1/F-2/F-3 不重复）、`docs/issues/ISS-0001`–`ISS-0040`、`docs/bugs/`、roadmap WIs。

## 1. Scope

与 WI10 相同的 stage-1 对象：workspace/CI 基线（`moon.work`、根 `moon.mod`、`.github/workflows/check.yml`、`publish.yml`）+ 六个离线核心 module（`modules/nop-core|nop-eql|nop-delta|nop-state-machine|nop-mqtt-codec|nop-graphql-schema`）+ 相关 owner docs（module-map §2/§3/§5/§7、naming §4/§5/§7/§8、project-context）、六份 delivery plans、`docs/logs/2026/12-26.md`。Out of scope：WI18 未切换的 `examples/` 行为本身、WI14+ 未提升 module。

## 2. Adversarial search directions actually pursued

1. **未登记假设 / 版本耦合**：workspace 内部 `@0.1.0` 手写 pin 在 nop-core 版本 bump 后的行为 — /tmp 副本实测（见 §3 P-2/P-3）；`moon work sync` 的对齐角色与 `naming §4.3/§5.4/§7` 口径对照。
2. **owner-doc 缺口**：naming §8「本仓库现状」、§4.5/§5/§7 各现状句 vs live tree 逐句核对；module-map §2 行、§7 表 vs `moon.pkg`/`moon.mod` 实测（G-1）。
3. **fake closure / 弱证明**：plans `status: active` = 派生完成（plan guide L147：无 `completed` 字段，`plan-status --check` exit 0 × 8）→ 非缺陷；receipts 声称的「行为零差异」用 `diff -r` 原型 vs module 复测（六个来源全部逐文件一致，仅 `moon.pkg` import 差异，与 receipt 声明一致）→ 证实非语法绿灯；receipts 声称「`pkg.generated.mbti` 重生成」但 `*.mbti` 在 `.gitignore`（G-5，P3 弱证明面）。
4. **脆性路径**：`moon.work` 成员排序（/tmp 副本乱序 → check exit 0，非脆性）；`moon fmt --check` vs CI 的 `moon fmt && git diff --exit-code`（checkout 后无非跟踪文件，语义等价成立，WI10 已登记，不重复）；`moon info`/mbti 漂移门在 CI 缺席 → 因 mbti 不入库而无漂移面（非缺口）；`moon clean` 依赖（本审计未 clean 直跑与 WI10 冷跑计数一致）。
5. **重复失败模式 → 可复用检查**：owner-doc 现状句滞后第二次复发（ISS-0005 已 exited，G-1 复发于另一文件）→ watch-list 登记 promotion 候选，暂不新立 lesson；receipt-grammar 复发已有 `plan-status --check` 机制护栏（8/8 exit 0）→ 已有 guard，无需新检查。
6. **CI fresh-runner 现实性**：remote 为空 → 两 workflow 从未真跑（G-3）；`NOP_PG_LIVE_TESTS` 门可达性（examples/web/db.mbt 实现于 `@env.get_env_var`，默认关、gate-on 路径无 CI 覆盖 — stage-1 范围外，watch-list）；unsupported 计数无基线断言（G-4）。
7. **mooncakes 命名空间/发布前口径**：`repository=""` 延迟项（WI10 F-2 已裁决，不重复）；publish glob 拒根 module、tag↔目录映射复测 OK；发布时依赖版本解析的未决项见 G-2。

## 3. Commands run（本机实测，moon 0.1.20261207；`NOP_PG_LIVE_TESTS` 未设；未 clean 直跑）

| Command | Exit | Result |
| --- | --- | --- |
| `moon check --deny-warn` | 0 | green |
| `moon fmt --check` | 0 | clean |
| `moon test --target all` | 0 | wasm 431/431；js 411/411；wasm-gc 405+4 unsupported；native 434+2 unsupported — 与 WI10 记录及 receipts 计数一致 |
| `node tools/check-doc-references.mjs` | 0 | 165 docs |
| `node tools/check-doc-timeliness.mjs` | 0 | 64 docs |
| `node tools/check-docs-garbled.mjs --blocking` | 0 | 308 files, 0 likely-garbled（allowlist 6） |
| `node tools/plan-status.mjs --check docs/plans/nop-first-batch/*.md` | 0 | receipt integrity PASS × 8 |
| `node tools/plan-status.mjs --roadmap docs/roadmaps/nop-first-batch-roadmap.md` | 0 | 11/24 done |
| `git remote -v` | 0 | 空（无 remote） |
| /tmp 探针：nop-core version 0.1.0→0.2.0 后 `moon check --deny-warn` | 0 | **green（stale pin 静默容忍）**（G-2） |
| /tmp 探针：`moon work sync` | 0 | 自动改写 `nop-eql`/`nop-state-machine` 两处 pin → `@0.2.0`（对齐机制存在，但无任何 gate 触发它） |
| /tmp 探针：`moon.work` members 乱序（根移至末位）后 `moon check --deny-warn` | 0 | 排序无影响（非脆性） |
| /tmp 探针：`moon -C modules/nop-eql publish --dry-run` | — | `Registry login is required; run moon login` — 凭据前置失败，版本解析行为不可本机实测（沿 naming §7 首次 dry-run 实测裁决） |

## 4. Findings（severity 降序）

### G-1 — naming §8「本仓库现状」行滞后于 WI4–WI9 六次提升（ISS-0005 同型复发）

- **Anchor**: `docs/architecture/nop-moonbit-naming-and-packaging.md` §8 末条「本仓库现状」× live `moon.work`（7 members）× `modules/`（6 个已提升 module）
- **Evidence**: 现状行仍写「根 `moon.work`（members `[".", "modules/nop-core"]`）已建立；…`modules/nop-core/` 为已建 workspace 成员脚手架（…`src/value`、`src/error` 空包，**待 WI4 提升**）」。live tree：7 成员、六 module 全部提升、nop-core 两子包 10+7 测试四后端绿。WI2 曾同步过该行（log 12-26 WI2 条目），WI4–WI9 六次交付均未回写。
- **Severity**: P2 — 不影响交付事实，但 owner doc 是发布/一致性复核（WI19）的路由入口；读者按 §8 会误判 workspace 形态。rating rationale：clarity/consistency 缺陷，无行为风险。
- **Why-new**: ISS-0005（exited/fixed）覆盖的是 system-baseline/module-boundaries/project-context/codebase-map/feature-inventory 五面，未含 naming §8；WI10 审计核对的是 §2/§4.5/§6 现状句（含 §4.5 两句已由 WI3 同步），未核对 §8。同型模式第二次复发 → 复发登记。
- **Suggested carrier**: **ISS-0041**（`docs/issues/ISS-0041-naming-current-state-stale.md`，open）。
- **Disposition: → ISS-0041**

### G-2 — publish workflow 缺 owner doc 自述的 `moon work sync` 先行步；workspace 内部 `@version` pin 漂移被全部门禁静默容忍

- **Anchor**: `.github/workflows/publish.yml`（tag 校验后直接 dry-run/publish，无 sync/pin 一致性步骤）× `docs/architecture/nop-moonbit-naming-and-packaging.md` §7 表行（「workspace 忽略 `@version`…首次 dry-run 时实测：依赖方与本地成员版本一致性要求（**`moon work sync` 先行**）」）× `modules/nop-eql|nop-state-machine/moon.mod`（手写 `entropy-cloud/nop-core@0.1.0`）
- **Evidence**: /tmp 副本把 nop-core bump 到 0.2.0 后：`moon check --deny-warn` **exit 0**（workspace 忽略 pin，stale `@0.1.0` 不报错）；`moon work sync` 一跑即改写两处 pin 为 `@0.2.0`。即：所有现有 gate（check/fmt/test/CI）对 pin 漂移零感知，唯一对齐机制是无人触发的手动命令。发布时 `moon -C modules/<dir> publish` 对 workspace/registry 版本解析行为不可本机实测（dry-run 先卡登录）。
- **Severity**: P2 — 不会立刻出错（首个发布时全部 0.1.0 一致），但任何一次单独 bump nop-core 之后，发布依赖方 module 时 pin 与本地已测源码可能分叉，且无 gate 拦截；owner doc 自己写了「sync 先行」而 workflow 未实现。
- **Why-new**: WI10 检查了 §3 依赖边与 §4.5 publish 语义（§4.5 无 sync 要求），未覆盖 §7 裁决表的「sync 先行」半句；ISS-0027 是元数据卫生，不同面。
- **Suggested carrier**: **roadmap WI19**（未勾选；复核时在逐 module dry-run 前加入 `moon work sync` + pin==成员 version 核对步骤，并把「workspace 发布解析行为」实测结果回写 naming §7 表行——该表行本身即指向首次 dry-run 实测）。
- **Disposition: → WI19**

### G-3 — CI 从未在真实 runner 执行，首个真实 CI run 的冒烟验证无 carrier

- **Anchor**: `.github/workflows/check.yml`、`.github/workflows/publish.yml` × 空 `git remote -v` × roadmap WI3（已勾选，验证口径=落盘+YAML 解析+本机步骤实跑）与 WI19（只含 publish dry-run）
- **Evidence**: 两 workflow 自创建起未在任何 GitHub runner 执行过；fresh-runner 差异（toolchain 安装步骤在 runner 上的行为、`moon test --target all` 在 `macos-latest` 的四后端与时长、无缓存）零实测。ISS-0024 已裁决「CI 激活=人工决策」，但裁决只覆盖建 remote，不覆盖 remote 落地后首个 run 的验证归属。
- **Severity**: P2 — 弱证明面（静态审查 + 本机等价命令 ≠ CI 真跑）；首次 push 到真实 remote 若 CI 红（环境差异/时长/macos 差异），没有已登记的 WI/issue 负责发现与修复。
- **Why-new**: ISS-0024 exited 于「版本已钉 + 激活 deferred」；WI10 记录「publish/dry-run 本机不可真跑（诚实不可验证项）」，未给首个真实 CI run 指派验证 carrier。
- **Suggested carrier**: **ISS-0042**（`docs/issues/ISS-0042-first-ci-run-never-verified.md`，open；reopen trigger=remote 建立，不阻塞当前交付）。
- **Disposition: → ISS-0042**

### G-4 — `unsupported` 测试计数无基线断言，被测面静默缩小时全部门禁仍绿

- **Anchor**: `.github/workflows/check.yml`（`moon test --target all` 单命令，不校验输出）× naming §4.5（「unsupported 计数口径登记」由 WI3 裁决为「保持一条命令即可」）× 当前基线（wasm-gc 4 unsupported、native 2，全部来自 `examples/web/fullstack_notes`）
- **Evidence**: unsupported 在 `moon test` 中计为通过；任何提交若把某 backend 的测试标为 unsupported（如加 per-backend 属性/`supported_targets` 收窄），wasm/js 计数下降、unsupported 计数上升，check/fmt/test/CI 全绿，仅 prose（log/audit）可能记到。无脚本或 CI 步骤对比基线计数。
- **Severity**: P2 — robustness：后端矩阵口径（roadmap Cross-Cutting「后端矩阵要显式」）缺机械护栏；当前无实际回归发生。
- **Why-new**: WI10 只登记了「unsupported 全部来自 examples/web、不在六 module 内」的事实口径；WI3 裁决的是「不展开矩阵」，未裁决「计数不设基线断言」这一残留面。
- **Suggested carrier**: **roadmap WI19**（未勾选；复核记录中钉死四后端基线计数（wasm 431 / js 411 / wasm-gc 405+4 / native 434+2）作为后续对照口径；是否升格为 check script 由 lesson promotion ladder 在复发时裁决）。
- **Disposition: → WI19**

### G-5 — plan receipts 的「`pkg.generated.mbti` 重生成」在本仓无任何可复核痕迹（弱证明面，记录性）

- **Anchor**: `.gitignore`（`*.mbti`）× naming §4.2「`*.mbti` …不手改、不入库」× WI4–WI9 receipts/log 各一条「`moon info` 重生成 `pkg.generated.mbti`」
- **Evidence**: `git ls-files | grep mbti` 仅命中 `examples/audit_probes/pb4_mbti_surface/` 的探针文件；六 module 的 mbti 均不入库。receipts 声明真实可执行（本审计本机 `moon info` 可复现生成），但从仓库本身无法复核该 receipt 子句——属 owner doc 正确口径下的固有弱证明，非缺陷。
- **Severity**: P3（nit）— 口径一致（mbti 不入库是 §4.2 明文）；仅登记「receipt 含不可从 repo 复核的子句」这一观察，供 WI19 复核时知悉。
- **Why-new**: WI10 未覆盖 mbti 追踪口径；ISS-0027 已 exited。
- **Suggested carrier**: 无需 carrier（P3 纯记录；naming §4.2 已是权威口径）。
- **Disposition: none（记录性）**

**合计**: P0 0 · P1 0 · P2 4（G-1→ISS-0041、G-2→WI19、G-3→ISS-0042、G-4→WI19）· P3 1（G-5，无 carrier）。每个 P0–P2 恰一个 carrier；无新增 roadmap WI 项的必要（两个 P2 落既有未勾选 WI19，两个落新 issue 记录，均在记录本 receipt 的同一编辑内落位）。

## 5. Verdict

**pass**（0 P0，0 P1；P2×4 均非阻断级且全部已落 carrier）。

复核性结论（超出 WI10 清单的实测）：六份 promotion 的「行为零差异」receipt 经 `diff -r` 原型 vs module 独立证实；全量门禁计数与 receipts/WI10 记录逐项一致；`moon.work` 成员排序非脆性（探针 exit 0）；plan `status: active` 为派生完成的合法语法（8/8 `--check` exit 0），非假 closure。

## 6. Residual watch-list

- **owner-doc 现状句滞后**已第二次复发（ISS-0005 → G-1）：若第三次复发，按 promotion ladder 升格 lesson → check script（现状句 grep 式 guard 或 doc-maintenance hook 候选）。
- **pin 漂移**（G-2）：WI19 首个 `moon publish --dry-run` 是唯一能实测「workspace 成员发布解析」的时点，naming §7 表行要求实测结果回写。
- **`NOP_PG_LIVE_TESTS` gate-on 路径**（stage-1 范围外）：仅手工可达，无 CI 覆盖；项目现状句已如实登记，保持 watch。
- **unsupported 计数漂移**（G-4）：基线计数已在本报告 §3 冻结，供 WI19 对照。
- **examples/prototypes 双份维护**：本审计实测当前零 drift；WI18 切换前的任何 modules/ 或 prototypes/ 单侧修改都会破坏「行为零差异」前提——WI18 复核时应重跑 diff。
- **CI 首run**（G-3）：remote 落地（人工决策）后触发 ISS-0042 的 reopen 条件。
