# 2026-12-27-2000-wi17-stage2-open-audit — 阶段二独立开放式审核（全量语料/adapter/报告/清单 + WI15 findings 处置对抗复核，88ee44c）

- Auditor: wi17cs-auditor（冷启动独立；异于 wi5cs-auditor / wi7cs-auditor / wi15cs-auditor 及 wi16cs 全体 actor：executor / plan-reviewer / reverifier / closure-auditor）
- Date: 2026-12-27（Asia/Shanghai）
- Plan: `docs/plans/nop-compat-suite/2026-12-27-2000-wi17-stage2-open-audit-plan.md`（M4-WI17）
- Audited object: WI16 修复后全量交付（HEAD `88ee44c`，工作树仅含本计划未跟踪文件 + 本报告；代码面零改动）＋ WI15 冻结报告 `2026-12-27-1800-wi15-stage2-deep-audit.md` 的 findings 处置 ＋ WI16 计划/回执的交付声明
- Basis: `docs/architecture/nop-compat-suite.md` §3–§7、`docs/architecture/nop-compatibility-scope.md` §2–§5、`docs/age-guides/audit-execution.md`、`docs/skills/common/open-ended-audit-prompt.md`、AGENTS.md
- 本报告为冻结记录；disposition 状态只活在各 finding 的 carrier，不回写本报告。

## Verdict

**pass-with-findings** — 零 P0、零 P1；P2 ×1、P3 ×5，全部显式 carrier（WI18 或记录性豁免），不阻塞 accept（plan 门槛：无 P0/P1 即 accept；P2 依 audit guide「minor 永不阻塞、必须 carrier」）。

独立复跑门禁全绿（§Provenance）；**live Nop verify 本次实际重跑**（scoped：抽样 3 case + 全量后台启动，cli 通道 jar-pin 在案），较 WI15 的 /tmp 替代声明前进一步——并因此暴露该替代声明的 digest 失配（见 F-4）。

## 逐维度审计结论（①–⑥）

### ① 隐藏语义漂移（220 active case 抽样 + 31 FAIL 形态）

- **cli convert/db-migration 通道离线实跑（pinned jars，非引用记录）**：`cli:convert#dict-yaml-to-xml`、`cli:convert#error-unsupported-target-format`、`cli:db-migration#orm-diff-add-column`、`cli:db-migration#h2-migrate-observable` 四 case 以**绝对 nopDir** 对固定 jar 实跑 verify 全部 `pass`——driver 投影（exitCode/errorCodes/outputs sha256+text、`java.lang.IllegalArgumentException` stderr 契约行）与 expected 逐字段一致；H2 INFORMATION_SCHEMA 投影（`schema.txt` 列序/约束表）与 `drivers/cli/db-migration.md` 契约结构一致。
- **31 FAIL 形态 oracle**：`expected/` 中 141 clean（exitCode 0 + errorCodes 空）+ 31 fail-shaped（exitCode 0 + errorCodes 非空）分形未变（WI16 语料字节零改动经 `git diff 4caa9ee..88ee44c -- nop-compat/suite/cases` 空输出独立证实）；对 pinned kernel-cli jar 实跑的 error face（`error-unsupported-target-format`）与冻结形态一致——quarkus 通道 jar（nop-cli-2.0.0-BETA.1）sha 与 record-meta pin 在案（H-4 未触发 error 即 pin 相符）。**重审义务状态**：形态与 pinned oracle 相符，但支持矩阵 note 如实声明「live re-verify at the new pin lands with the next record/verify cycle」——义务未消、载体在案，维持 open。
- **WI16 digest 再生后的链路一致性**：suiteDigest `1437144fc9f2…` 五处同步独立复核（suite.json / `--digest` 重算 / registry_generated.mbt / runner_tests 断言 / support-matrix note）；ci-report 派生报告 `pass=0 fail=0 not-run=220 error=0`。
- **结论**：未发现 expected 与 pinned oracle 行为的静默偏移。唯一实跑缺陷在 recorder 工具面（见 F-1，非语料缺陷）。

### ② 未覆盖的外部边界（五面 vs 声明、45 族 vs _vfs）

- 五面：suite 220 case 覆盖 http 9 / graphql 8 / rpc 5 / dsl 12 / config 4 / cli 177 / storage 5；`format`/`protocol` zero-case 且矩阵不声明（诚实未覆盖）。`nop-compatibility-scope.md` 五类外部界面（REST/GraphQL/RPC、DSL 文件、持久化/交换、配置、声明式 CLI）均有 case 面；scope §4.4 三层配置语义由 config 组 boot 4 case 承载、§4.5 全量 ORM 由 172 个 gen-migration case 承载——声明↔覆盖对齐。
- **45 族 vs `_vfs` 全量对账（HEAD `820abc8e`，仅读）**：`_vfs` 后缀普查逐项与 inventory family 映射比对——`.page.yaml`×1054 / `.prompt.yaml`×148 / `.i18n.yaml`×254 / `.flux.yaml`×28 → `yaml-config`；`.tool.xml`/`.agent.xml`/`.llm.xml`/`.plugin.xml`/`.imp.xml` → `xml-model`；`.xpt.xlsx` → `asset-xlsx`；`.java.xgen`/`.xml.xgen`/`.yaml.xgen` → `xgen`；`.expect`×242 在 inventory 在册（lint 测试夹具）；`.orm.xml`×166、`.dialect.xml`×60 与 family 计数逐字一致。**无整族漏项**；但粒度口径见 F-2（`yaml-config` 桶实为 AMIS page/prompt/i18n/flux 异质混合，family 命名有误导性）。
- 自 1efa1c25 以来的上游漂移（HEAD 820abc8e）属外部并行推进，守卫 exit 3 正确拦截；不构成漏项。

### ③ 不稳定比较器/数据

- `excludePointers` 实测 **41 case / 71 个指针条目**（`/errorMessage`×31 = 捕获期宿主 prose 排除；`/body/**/{id,userId,openId,createTime,updateTime}`×40 = 跨 boot 自增 ID/时间戳的非确定性排除）——逐指针均窄化到具体生成值路径，**未见用排除掩盖结构性漂移**（排除后仍有 141 clean 形态逐字节钉定 + errorCodes 分形）。
- H2 投影 `schema.txt` 按 TABLE_NAME/ORDINAL_POSITION 定序，无时间戳/连接参数泄漏；跨 boot 确定性由同 sha256 双跑（本审 dict convert 两次实跑同输出）旁证。
- **结论**：排除口径克制、未发现滥用。但 WI15 报告「excludePointers 59 个 case 使用」与字节同一语料的实测 41 case 不符（见 F-3）。

### ④ 伪造通过路径（not-run 口径 + WI15 处置对抗复核 + WI16 回执声明）

- **not-run 词汇诚实**：`reports/latest.json` 220/220 `not-run`（reason=missing-capability），moonbit backend 7 面全 `not-run` + 缺失执行器 note、无 `pass` 冒充；ci-report 实跑 aggregate=not-run；runner 报告由嵌入 registry + 矩阵派生（源码路径：`report_from_registry` 只读矩阵，无 case 级 pass 旁路）。
- **WI15 findings 处置 vs WI16 交付证据（逐项对抗复核，非复读回执）**：
  - F-1 fixed-verified ✅：`inventories/nop-builtin-models.json.nopDir="../nop-entropy-wt/nop-entropy-master"`（repo-relative）；`check-inventory.mjs` 解析链（override > 绝对 > 相对按 git toplevel、unresolvable loud exit 1）+ orm 守卫 `EXPECTED_ORM_COUNT` schema/family 键控（`endsWith` 路径耦合已删）源码级核实；自测 2→4。
  - F-2 fixed-verified ✅：`loadRecordMeta` 仅 `e.code==='ENOENT'` 豁免；损坏 JSON / 读错误 → loud throw（verify 转 case error）；**目录同名 meta（EISDIR）与空文件（JSON.parse("")）均落非 ENOENT loud 路径**（对抗推演确认）；自测 +2（损坏 JSON、chmod 000）。
  - F-3 fixed-verified ✅：JS `removeAtPointer` 空指针 `undefined`→`null`，与 MBT `Json::null` 对齐（双侧源码 + 契约注记 `schema/case-1.json` + `recorder/nop/README.md`）。
  - F-6 fixed-verified ✅：`drivers/cli/convert.md` §c.1 per-face 判据在案，且与既有 `error-unsupported-target-format` case 的钉法自洽（face 外部通道判据，非全局规则）。
  - F-4/F-5/F-7 记录性豁免维持 ✅：record-meta 仍存 per-moment digest（staging 实证 `268f199d…` ≠ 终态 `1437144fc9…`，豁免口径「verify 只信终态」仍成立）；WI14「自测计数措辞」条随 WI16 自测扩容事实上被超越；F-7 纯表述条无残留载体义务。
- **WI16 re-verification 回执的 scoped 声明**：inventory-check「executor 在-pin exit 0 不可冷启动重放，守卫行为 + 解析自测作 scoped 证据」——本审以 `--nop-dir` override 实跑再现 exit 3（HEAD 漂移 820abc8e ≠ 1efa1c25，守卫先断言 pin、`--nop-dir` 覆盖不绕过 pin 断言），声明诚实且守卫行为成立。
- **但 live-verify 替代证据链有实质弱点（新发现，F-4）**：`/tmp/nop-baseline-report.json`（WI15 报告与 WI14 回执引用的 pass=220 替代证据）`suiteDigest=759a596a…`，**既非 WI15 审计时终态 `c0ae83fe…`、亦非现冻结 `1437144fc9…`**（mtime 2026-12-27T01:44Z，早于 WI10–WI14 语料 commit）；id 集 220/220 相同，但 expected 字节级对应关系未证——该替代声明引用了一份与其声称要替代验证的语料 digest 失配的报告且未披露失配。recorder-nop「pass」note 的 oracle 身份因此悬空，靠 WI16「live re-verify 递延」声明兜底。
- **登录绑定/组 boot 不掩盖失败**：`loginToken` 失败 → case `not-run`（源码 core.mjs:445–451）；config 组 boot 冲突 → 全组 `error`（`configGroupMismatch`）——均为非 pass 方向，无失败吸收路径。

### ⑤ WI16 修复回归面

- repo-relative nopDir：`check-inventory` 解析/守卫正常（exit 3 正确、override 不绕 pin）；但同形相对路径喂给 recorder `verify.mjs` 触发 **false-fail**（F-1，本审实跑复现：同 case 相对路径 fail / 绝对路径 pass，根因 driver-cli `workRoot` 按「调用方 cwd」拼接而 CLI 以 `cwd: nopDir` 执行，`-o` 落点错位）。
- ENOENT-only meta：目录同名/空文件/损坏 JSON 全 loud（见 ④ F-2 复核）。
- "" 指针 parity：JS `null` == MBT `Json::null`，双侧自测在案，语料零使用（维持禁用面）。
- convert.md 判据：与既有 case 兼容（④ F-6 复核）。
- digest 链五处同步（①复核）；`git diff` 证实 220 case 冻结语料字节零改动。

### ⑥ 此前开放观察项状态

| 观察项 | 本次状态 |
| --- | --- |
| runner_tests.mbt:1028 注释粘连 | 仍在（`/// WI9 profile.excludePointers///|` 与次行重复，:1028–1029）→ F-5 |
| report-cli stdout 诊断 | 仍在：`main.mbt:97` 错误走 `println`（stdout）而非 stderr（exit 1 已正确）→ F-5 |
| record-meta per-moment digest | 维持记录性豁免（F-4/WI15），终态 digest 对账口径未变 |
| WI14 日志计数措辞 | 被 WI16 自测扩容事实超越，豁免闭环 |

## Findings

### F-1 · P2 · recorder `verify.mjs` 在相对 `--nop-dir` 下产生错误 `fail` 判定（路径绑定缺陷）

- **Anchor**: `nop-compat/recorder/nop/driver-cli.mjs` `runConvertStep`/`createCliDriver`（`workRoot = path.join(nopDir, WORK_ROOT_REL, safeId)`，`-o path.join(workRoot, params.to)`，`execFile(java, args, { cwd: nopDir })`）；同构面 `runGenStep`/validate 通道
- **Evidence**: 本审实跑——`node nop-compat/recorder/nop/verify.mjs --suite nop-compat/suite --case "cli:convert#dict-yaml-to-xml" --nop-dir ../nop-entropy-wt/nop-entropy-master` → **fail**（`expected file 'expected/convert-result.json' does not match recorded actual`）；同 case 改绝对路径 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` → **pass**。根因：`--nop-dir` 相对时，`workRoot`/`-o` 是「调用方 cwd 相对」串，CLI 进程却以 `cwd: nopDir` 运行并把 `-o` 按自身 cwd 解析——产物落在错误目录，driver 读回空/缺文件。判 `fail` 而非 `error` 属错误方向的错误判定。
- **Why this level**: 不产生假通过（方向保守、loud），且 CI 门禁链不依赖该工具；但 `inventories/nop-builtin-models.json.nopDir` 记录的正是这个相对形态，WI16 执行记录与 F-1 口径推广了 repo-relative 用法——下次在新 pin 再生/重录时若按相对形态调用，177 个 cli case 全量假 fail，掩盖真实漂移或制造噪声。工具面正确性缺陷 → P2。
- **Why-new**: WI15 未实跑 verify（/tmp 替代）、WI16 复审亦以 scoped 证据替代；本缺陷仅在实跑相对路径形态时暴露，此前任何记录均无此现象。
- **Carrier**: WI18（driver-cli 统一先 `path.resolve(nopDir)`，或 `-o` 改 work-root 相对串 + `cwd` 不变；补相对形态回归自测）
- Disposition: → WI18

### F-2 · P3 · inventory `yaml-config` family 为异质混合桶（命名误导，非覆盖缺口）

- **Anchor**: `nop-compat/suite/inventories/nop-builtin-models.json` `caliber.familyRule` + family `yaml-config`（1595 items）
- **Evidence**: 实测该桶含 `.page.yaml`×1054（AMIS 页面 DSL）、`.prompt.yaml`×148（LLM prompt 资源）、`.i18n.yaml`×254、`.flux.yaml`×28 与真正 yaml 配置混合；`xml-model` 桶同理混入 tool/agent/llm/plugin/imp。
- **Why this level**: 边界口径（`_vfs` 全量）无漏项、sha256 逐项在册，orm 守卫键控不受影响；仅 family 标签粒度使「45 族」计数在覆盖率叙述上失真（如未来按 family 声明「配置面已覆盖」会引用到含 1054 个 AMIS page 的桶）。
- **Why-new**: WI14/WI15 审计均按计数核对、未对桶内构成做后缀级对账；本审首次逐后缀比对 `_vfs` 普查。
- **Carrier**: WI18（inventory 下次再生时拆 `page/prompt/i18n` 细族或在 caliber 明文注记混合桶构成）
- Disposition: → WI18

### F-3 · P3 · WI15 冻结报告事实性偏差：「excludePointers 59 个 case」不可复现

- **Anchor**: `docs/audits/2026/2026-12-27-1800-wi15-stage2-deep-audit.md` §③（「excludePointers 59 个 case 使用」）
- **Evidence**: 同一字节语料（`git diff 4caa9ee..88ee44c -- nop-compat/suite/cases` 为空，更早至 WI15 审计点语料亦未改）机械重算 = **41 case / 71 指针条目**（本报告 §③）。
- **Why this level**: 冻结报告不改；计数偏差不改变其「排除口径克制」的结论，但属可复现性记录瑕疵，防后续审计沿用 59 口径。
- **Why-new**: 本审首次机械复算该计数。
- **Carrier**: 记录性豁免（以本报告 §③ 实测口径为准）
- Disposition: → 记录性豁免

### F-4 · P2 · live-verify 替代证据 digest 失配未披露（/tmp 基线 ≠ 任何冻结语料态）

- **Anchor**: WI15 报告 §Provenance「Live verify 替代声明」引用的 `/tmp/nop-baseline-report.json`；`nop-compat/runner/support-matrix.json` recorder-nop `pass` note（oracle 身份声明）
- **Evidence**: 该基线 `suiteVersion 0.6.0`、`suiteDigest 759a596a085f…`（mtime 2026-12-27T01:44Z）；WI15 审计时终态为 `c0ae83fe…`、现冻结为 `1437144fc9…`——替代证据与其声称验证的语料 **digest 失配且当时未披露**。id 集 220/220 相同，但 expected 字节对应未证（基线生成早于 WI10–WI14 语料 commit）。
- **Why this level**: 属「弱证明/替代证据身份悬空」：通过声明（recorder-nop note `pass`）的 oracle 身份依赖一份失配 digest 的报告；WI16 已在 note 明文「live re-verify at the new pin 递延」作兜底，且本审以 pinned jar 实跑抽样补强（4 case pass + H-4 pin 相符），故非 P0/P1；但在「数据库层兼容」类声明引用该链前必须闭合 → P2。
- **Why-new**: WI15/WI16 各轮均引用或豁免该基线，从未核对其 digest 与冻结语料的一致性；本审首次对账。
- **Carrier**: WI18（在当前 pin 完成全量 live re-verify，重钉新 /tmp 基线且 digest 与冻结语料一致后才可支撑 recorder-nop `pass` note；31 FAIL 形态重审义务同轮闭合）
- Disposition: → WI18

### F-5 · P3 · 此前工具面观察项复核：两处仍在（注释粘连 / report-cli stdout 诊断）+ core.mjs 过期注释

- **Anchor**: `nop-compat/runner/runner_tests.mbt:1028–1029`（`/// WI9 profile.excludePointers///|` 粘连 + 重复）；`nop-compat/report-cli/main.mbt:97`（错误走 `println` 即 stdout）；`nop-compat/recorder/nop/core.mjs:560`（「or null when absent/unreadable」——F-2 改为 ENOENT-only loud 后未同步的过期注释）
- **Evidence**: 见锚点原文（本审逐行复核）。
- **Why this level**: 纯可读性/诊断卫生，无判定影响。
- **Why-new**: 前两处为既有观察的状态复核（本审确认未修）；core.mjs:560 为 F-2 修复引入的新过期注释，此前无记录。
- **Carrier**: 记录性豁免（WI18 触碰对应文件时顺带；core.mjs:560 一并）
- Disposition: → 记录性豁免（WI18 顺带）

## Provenance（who / when / how）

- **Who**: wi17cs-auditor，冷启动独立审计（本会话首次读取被审对象；异于 wi5cs/wi7cs/wi15cs 审计者及 wi16cs 全体 actor）。
- **When**: 2026-12-27 14:33–15:0x（Asia/Shanghai），审计 HEAD `88ee44c`；Nop worktree（HEAD `820abc8e`，pin `1efa1c25`）只读，仅 find/git/node/java 读操作 + 临时 `_tmp/nop-compat-record`、`/tmp` 写入。
- **How — 独立复跑**（全部本机实跑）：

| Gate | Command | Exit | Evidence |
| --- | --- | --- | --- |
| moon-check | `moon check --deny-warn` | 0 | ok |
| moon-check-all | `moon check --deny-warn --target all` | 0 | ok |
| moon-fmt | `moon fmt --check` | 0 | ok |
| moon-test-all | `moon test --target all` | 0 | wasm 551/551 · js 514/514 · wasm-gc 508+4 unsupported · native 554+2 unsupported（与计划口径逐字一致） |
| validate-suite | `validate-suite.mjs nop-compat/suite`（+`--digest`） | 0 | 220 case（registry 220）；`suiteDigest 1437144fc9f25d0e74e8f1dbdaf9bdfc829bfd3d1fa1a989601e8dd131cf8e69` |
| 工具自测 ×4 | `node --test validate-suite/embed-suite/check-inventory/check-support-matrix .test.mjs` | 0 | 32 pass / 0 fail |
| recorder-selftest | `node --test nop-compat/recorder/nop/recorder.test.mjs` | 0 | 58/58 |
| ci-report + self-test | `bash nop-compat/tools/ci-report.sh`（+`--self-test`） | 0 | pass=0 fail=0 not-run=220 error=0 aggregate=not-run；self-test 2 断言 ok |
| inventory-check | `check-inventory.mjs …/nop-builtin-models.json` | **3** | `HEAD 820abc8e ≠ pinnedCommit 1efa1c25…`——共享 worktree 漂移守卫正确行为；scoped 证据 = `--nop-dir` override 形态仍 exit 3（守卫不绕 pin）+ check-inventory 自测 4/4 + WI16 再生时在-pin exit 0 记录 |
| age-docs trio | check-doc-references / timeliness / garbled --blocking | 0/0/0 | ok |
| check-plan-receipt-format | `node tools/check-plan-receipt-format.mjs` | 0 | ok |
| plan-status --check | 本计划 | 0 | ok |
| **live verify（scoped 实跑）** | `verify.mjs --case <4 case> --nop-dir <绝对>` | 0 | dict-yaml-to-xml / error-unsupported-target-format / orm-diff-add-column / h2-migrate-observable 全 pass；H-4 jar pin 相符未触发 error |

- **独立重算（非门禁）**：31+141 FAIL/CLEAN 分形复核、excludePointers 41 case/71 指针、`_vfs` 后缀普查 ×45 族对账、digest 五处同步、git diff 语料零改动、`/tmp` 基线 digest 对账（220 id 集比对）、相对/绝对 nopDir 对照实跑（F-1 复现）、loadRecordMeta 目录/空文件对抗推演、login/config-boot 非 pass 方向源码复核。
- **Live verify 范围声明**: 全量 220 case live verify 未在本审窗口内完成（177 JVM 迁移 case 耗时超窗）；本审以 pinned jar 抽样 4 case（含 H2 真实 JDBC）实跑 + H-4 pin 核验为 scoped 证据，并声明 WI18 载体的全量重录/重验义务（F-4）。
- **Nop worktree 纪律**: `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` 只读。

## Coverage Account（⑥ 维度逐一在案）

①抽样实跑 + FAIL oracle + digest 链 ✅ · ②五面声明对照 + `_vfs` 后缀级 45 族对账 ✅（F-2 粒度注记） · ③排除口径 + H2 投影 + 双跑确定性 ✅ · ④not-run 诚实 + WI15 F-1..F-7 处置逐项对抗复核 + WI16 scoped 声明复现 ✅（F-3/F-4 新发现） · ⑤WI16 回归面含相对路径 false-fail 复现 ✅（F-1） · ⑥遗留观察项逐条状态 ✅（F-5）
