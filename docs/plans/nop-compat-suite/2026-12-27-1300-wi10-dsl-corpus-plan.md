---
status: active
mission: nop-compat-suite
work-item: M3-WI10
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, validate-suite, recorder-selftest, nop-record-verify, age-docs, plan-check]
---

# 2026-12-27-1300-wi10-dsl-corpus-plan DSL 语法/求值面语料与 driver 契约（XDef/XDSL/XMeta/XLang/XPL）

> Source: `docs/roadmaps/nop-compat-suite-roadmap.md` M3-WI10；Owner: `docs/architecture/nop-compat-suite.md` §1、§3–§5；record 通道 = WI4/WI9 已固化的 cli 驱动（nop-kernel-cli `validate`）与 dev/H2 boot 通道
> Related: WI9（登录绑定/排除机制已交付）；WI11（模型与配置面，下一项）；MoonBit 侧对 XDef/XDSL/XLang 等无能力实现 → 本批 case 在 MoonBit adapter 全部 `not-run(missing-capability)`（cross-cutting 口径；价值=Nop 参考语料 + driver 契约）

## Current Baseline

- suite v0.2.0（19 case、digest cad010e9…）；recorder cli 驱动（`java -jar nop-kernel-cli-*.jar validate <files>`，词面保留、meta 三 pin）与 http 驱动（登录绑定 + excludePointers）已交付；`dsl:xdef#extends-basic` 已存在（classpath VFS 解析口径）。
- Nop 参考环境同前（HEAD `7154bbd951…`，dev/H2 boot @8080，只读纪律）。XLang 求值通道待实测：nop-kernel-cli 是否有表达式求值命令；否则经 server 面（`/r/` 或 graphql 的表达式类端点）或如实降级（求值形态标 not-run 落报告，语法/校验形态优先落 case）。
- 真实语料源：Nop 上游 `_vfs` 内置大量 xdef/xmeta/xdsl/xpl 文件（WI10 行点名 XDef/XDSL/XMeta、XLang 表达式/求值、XPL/XLib/XGen 模板）。

## Goals

- **drivers 契约**：`drivers/dsl/xdef.md` 扩充（load/validate 全口径）+ 新 `drivers/dsl/{xdsl,xmeta,xlang,xpl}.md`（action 词汇 `dsl.load`/`dsl.validate`/`dsl.evaluate`/`dsl.render` 按实际可达面定义；不可达 action 不定义）。
- **语料 ≥10 case**（全部从 Nop 上游原生文件复制 input + Nop record 外部语义输出/错误，不含 XNode/AST 内部方法）：
  - xdef：load/validate ×2+（不同继承深度/错误形态——如缺 base、格式错）；
  - xdsl：load/validate ×2+（真实业务 xdsl 如 workflow/rules 文件）；
  - xmeta：load/validate ×2（含扩展继承）；
  - xlang 表达式：求值 ×2（若求值通道可达；语法校验形态备选）；
  - xpl 模板：render ×2（真实模板 + vars 输入；若 render 通道不可达则以 validate 形态落）。
  - 每个 case 的 input 保留原格式原字节；expected 为外部语义结果（validate 的结构化输出/错误码，非 AST dump）。
- suite.json cases 清单/摘要更新 + version bump（0.2.0→0.3.0 minor：新增 dsl 语料族）。
- recorder verify 全部新 case pass（Nop 基线）；MoonBit adapter not-run(missing-capability) 清单固化（runner 测试更新）。
- Nop 仓只读；boot/清理沿 WI4/WI9 记录。

## Non-Goals

- MoonBit DSL 能力实现（后续 roadmap）；config/storage/format/protocol 语料（WI11/WI12）；XNode/AST 断言；CI 接入（WI13）。

## Task Route

- Type: `implementation + cross-repo read-only record`（drivers 契约 + dsl 语料 + 版本化）
- Owner Docs: `docs/architecture/nop-compat-suite.md` §1/§3–§5

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `validate-suite` | `node nop-compat/tools/validate-suite.mjs nop-compat/suite && node --test nop-compat/tools/validate-suite.test.mjs && node --test nop-compat/tools/embed-suite.test.mjs` |
| `recorder-selftest` | `node --test nop-compat/recorder/nop/recorder.test.mjs` |
| `nop-record-verify` | `node nop-compat/recorder/nop/verify.mjs --suite nop-compat/suite --report /tmp/nop-baseline-report.json`（boot dev/H2 沿 WI4/WI9） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-compat-suite/2026-12-27-1300-wi10-dsl-corpus-plan.md` |

## Phase 1 — 求值/渲染通道实测 + drivers 契约

Targets: `nop-compat/suite/drivers/dsl/`, 本计划

- [x] 显式 boot 步 + 通道实测（cli validate 面已有；表达式求值/模板渲染通道实测：CLI 命令或 server 端点）→ drivers 契约五份落位（不可达 action 如实登记）。（实测：kernel-cli 仅 gen/convert/validate；nop-cli `run` 存在但求值输出不可观测 → xlang 无通道如实声明；gen 渲染通道经 `-Dnop.core.resource.dir-override-vfs=<workRoot>` + 模板目录 `.xgen` 形态打通；xwf/dingflow XLib impl 渲染因模型类型未注册不可达。）
- [x] Proof: 契约与实测一致；不可达面登记。（五契约 `drivers/dsl/{xdef,xdsl,xmeta,xlang,xpl}.md` 各节附实测证据；无 http 通道 case → server 未 boot，server 面无求值端点按 WI9 勘察 + 契约口径登记。）

Exit Criteria:

- [x] 五契约落位；每节有实测证据。

## Phase 2 — 语料 record/审核/落位 + 版本化

Targets: `nop-compat/suite/cases/dsl/...`, `nop-compat/suite/suite.json`, `docs/logs/2026/12-27.md`, 本计划

- [x] 显式 boot 步（http 通道 case 需要）+ record ≥10 case → 语义审核（确定性字段/排除口径）→ expected 落位；suite.json 清单/摘要/version 0.3.0。（boot `e2e-server.sh auth start`（WI4/WI9 通道，nop-auth-app @8080，用后 stop）；record 11 新 case → staging 语义审核 → expected 落位；suiteVersion 0.3.0、digest `52fc2ccf466a900a932e91e1e786b1fda1d0e3af451b71363d2def7d42669032`。偏差：WI9 6 个 find-page case 实测 `%dev` 种子行 `items/0/id`/`items/0/userId` 跨 boot 不稳定 → excludePointers 扩展（expected 同步剔除、README 记实证理由）。）
- [x] Proof: `nop-record-verify` 全 case pass；validate-suite corpus/清单/摘要 exit 0；MoonBit not-run 清单固化；四门禁 + age-docs exit 0；计划回执；日志一节。（verify 30/30 pass exit 0；not-run 测试固化 30 ID 清单 + "0.3.0"；见 Verification。）

Exit Criteria:

- [x] 全部新 case Nop verify pass；`plan-check` exit 0；全树门禁不回退。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行）

- pass moon-check exec-wi10cs-1-1 exit=0 payload=80bd6877ab9ba6d65456c76c602e73195e137373608197871368ab26f3640237
- pass moon-check-all exec-wi10cs-1-2 exit=0 payload=80bd6877ab9ba6d65456c76c602e73195e137373608197871368ab26f3640237
- pass moon-fmt exec-wi10cs-1-3 exit=0 payload=80bd6877ab9ba6d65456c76c602e73195e137373608197871368ab26f3640237
- pass moon-test-all exec-wi10cs-1-4 exit=0 payload=80bd6877ab9ba6d65456c76c602e73195e137373608197871368ab26f3640237
- pass validate-suite exec-wi10cs-1-5 exit=0 payload=80bd6877ab9ba6d65456c76c602e73195e137373608197871368ab26f3640237
- pass recorder-selftest exec-wi10cs-1-6 exit=0 payload=80bd6877ab9ba6d65456c76c602e73195e137373608197871368ab26f3640237
- pass nop-record-verify exec-wi10cs-1-7 exit=0 payload=80bd6877ab9ba6d65456c76c602e73195e137373608197871368ab26f3640237
- pass age-docs exec-wi10cs-1-8 exit=0 payload=80bd6877ab9ba6d65456c76c602e73195e137373608197871368ab26f3640237
- pass plan-check exec-wi10cs-1-9 exit=0 payload=80bd6877ab9ba6d65456c76c602e73195e137373608197871368ab26f3640237
- payload 80bd6877ab9ba6d65456c76c602e73195e137373608197871368ab26f3640237 base=bc7588502c882b965cbcaf137c60d82dfec1749d paths=["docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-1300-wi10-dsl-corpus-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/recorder/nop/driver-cli.mjs","nop-compat/runner/runner_tests.mbt","nop-compat/suite/cases/dsl/xdef/coder-prompts/case.json","nop-compat/suite/cases/dsl/xdef/coder-prompts/checks/README.md","nop-compat/suite/cases/dsl/xdef/coder-prompts/expected/validate-result.json","nop-compat/suite/cases/dsl/xdef/coder-prompts/input/_vfs/nop/ai/schema/coder/prompts.xdef","nop-compat/suite/cases/dsl/xdef/coder-record-file/case.json","nop-compat/suite/cases/dsl/xdef/coder-record-file/checks/README.md","nop-compat/suite/cases/dsl/xdef/coder-record-file/expected/validate-result.json","nop-compat/suite/cases/dsl/xdef/coder-record-file/input/_vfs/nop/ai/schema/coder/record-file.xdef","nop-compat/suite/cases/dsl/xdef/error-malformed-xml/case.json","nop-compat/suite/cases/dsl/xdef/error-malformed-xml/checks/README.md","nop-compat/suite/cases/dsl/xdef/error-malformed-xml/expected/validate-result.json","nop-compat/suite/cases/dsl/xdef/error-malformed-xml/input/_vfs/test/broken-format.xdef","nop-compat/suite/cases/dsl/xdef/error-unknown-schema/case.json","nop-compat/suite/cases/dsl/xdef/error-unknown-schema/checks/README.md","nop-compat/suite/cases/dsl/xdef/error-unknown-schema/expected/validate-result.json","nop-compat/suite/cases/dsl/xdef/error-unknown-schema/input/_vfs/test/unknown-base.xdef","nop-compat/suite/cases/dsl/xdsl/wf-conditional-branch-cli-gap/case.json","nop-compat/suite/cases/dsl/xdsl/wf-conditional-branch-cli-gap/checks/README.md","nop-compat/suite/cases/dsl/xdsl/wf-conditional-branch-cli-gap/expected/validate-result.json","nop-compat/suite/cases/dsl/xdsl/wf-conditional-branch-cli-gap/input/_vfs/nop/wf/examples/conditional-branch/v1.xwf","nop-compat/suite/cases/dsl/xdsl/wf-dingflow-xlib-load/case.json","nop-compat/suite/cases/dsl/xdsl/wf-dingflow-xlib-load/checks/README.md","nop-compat/suite/cases/dsl/xdsl/wf-dingflow-xlib-load/expected/validate-result.json","nop-compat/suite/cases/dsl/xdsl/wf-dingflow-xlib-load/input/_vfs/nop/wf/xlib/dingflow-gen.xlib","nop-compat/suite/cases/dsl/xmeta/file-record-delta/case.json","nop-compat/suite/cases/dsl/xmeta/file-record-delta/checks/README.md","nop-compat/suite/cases/dsl/xmeta/file-record-delta/expected/validate-result.json","nop-compat/suite/cases/dsl/xmeta/file-record-delta/input/_vfs/nop/file/model/NopFileRecord/_NopFileRecord.xmeta","nop-compat/suite/cases/dsl/xmeta/file-record-extends/case.json","nop-compat/suite/cases/dsl/xmeta/file-record-extends/checks/README.md","nop-compat/suite/cases/dsl/xmeta/file-record-extends/expected/validate-result.json","nop-compat/suite/cases/dsl/xmeta/file-record-extends/input/_vfs/nop/file/model/NopFileRecord/NopFileRecord.xmeta","nop-compat/suite/cases/dsl/xmeta/file-record-extends/input/_vfs/nop/file/model/NopFileRecord/_NopFileRecord.xmeta","nop-compat/suite/cases/dsl/xpl/render-error-bad-template/case.json","nop-compat/suite/cases/dsl/xpl/render-error-bad-template/checks/README.md","nop-compat/suite/cases/dsl/xpl/render-error-bad-template/expected/render-result.json","nop-compat/suite/cases/dsl/xpl/render-error-bad-template/input/model/prompts.xdef","nop-compat/suite/cases/dsl/xpl/render-error-bad-template/input/tpl/render.xgen","nop-compat/suite/cases/dsl/xpl/render-text-loop/case.json","nop-compat/suite/cases/dsl/xpl/render-text-loop/checks/README.md","nop-compat/suite/cases/dsl/xpl/render-text-loop/expected/render-result.json","nop-compat/suite/cases/dsl/xpl/render-text-loop/input/model/prompts.xdef","nop-compat/suite/cases/dsl/xpl/render-text-loop/input/tpl/render.xgen","nop-compat/suite/cases/dsl/xpl/render-text-loop/input/tpl/tpl-text.xpl","nop-compat/suite/cases/dsl/xpl/render-xml-interp/case.json","nop-compat/suite/cases/dsl/xpl/render-xml-interp/checks/README.md","nop-compat/suite/cases/dsl/xpl/render-xml-interp/expected/render-result.json","nop-compat/suite/cases/dsl/xpl/render-xml-interp/input/model/prompts.xdef","nop-compat/suite/cases/dsl/xpl/render-xml-interp/input/tpl/render.xgen","nop-compat/suite/cases/dsl/xpl/render-xml-interp/input/tpl/tpl-xml.xpl","nop-compat/suite/cases/http/REST/find-page-default/case.json","nop-compat/suite/cases/http/REST/find-page-default/checks/README.md","nop-compat/suite/cases/http/REST/find-page-default/expected/response.json","nop-compat/suite/cases/http/REST/find-page-limit-1/case.json","nop-compat/suite/cases/http/REST/find-page-limit-1/checks/README.md","nop-compat/suite/cases/http/REST/find-page-limit-1/expected/response.json","nop-compat/suite/cases/http/REST/find-page-p-face/case.json","nop-compat/suite/cases/http/REST/find-page-p-face/checks/README.md","nop-compat/suite/cases/http/REST/find-page-p-face/expected/response.json","nop-compat/suite/cases/http/REST/find-page-post-filter/case.json","nop-compat/suite/cases/http/REST/find-page-post-filter/checks/README.md","nop-compat/suite/cases/http/REST/find-page-post-filter/expected/response.json","nop-compat/suite/cases/rpc/jsonrpc/find-page-limit/case.json","nop-compat/suite/cases/rpc/jsonrpc/find-page-limit/checks/README.md","nop-compat/suite/cases/rpc/jsonrpc/find-page-limit/expected/response.json","nop-compat/suite/cases/rpc/jsonrpc/find-page/case.json","nop-compat/suite/cases/rpc/jsonrpc/find-page/checks/README.md","nop-compat/suite/cases/rpc/jsonrpc/find-page/expected/response.json","nop-compat/suite/drivers/dsl/xdef.md","nop-compat/suite/drivers/dsl/xdsl.md","nop-compat/suite/drivers/dsl/xlang.md","nop-compat/suite/drivers/dsl/xmeta.md","nop-compat/suite/drivers/dsl/xpl.md","nop-compat/suite/suite.json"]

## Independence Record

- Plan author: lead · Plan review: wi10cs-plan-reviewer · Executor: wi10cs-executor · Closure audit: wi10cs-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261227-2026-12-27-1300-wi10-dsl-corpus-plan-1-4f7c92ab to wi10cs-plan-reviewer
- 2026-12-27：iteration 1，共识 pass #review-20261227-2026-12-27-1300-wi10-dsl-corpus-plan-1-4f7c92ab
  （零必需修正；2 条 P2 注记纳入执行指引：①xlang 表达式「语法校验形态备选」可能亦无可达通道——CLI 仅 gen/convert/validate 三命令、服务端无求值端点，Phase 1 契约预声明该面、不造假 case；②XLib/XGen 覆盖显式化——至少一个 case 用 xlib 模板走 `gen` 渲染通道（KernelCliGenCommand renderTemplate，`gen <model> -t name=tpl [-i JSON]`）。评审者探针证实：cli 无求值命令；具体输入候选（coder prompts/resource/record-file.xdef、NopFileRecord.xmeta + _delta 扩展、wf examples v1.xwf ×3、dingflow-gen impl_Gen*.xpl）；版本 bump/keys/阶段/Non-Goals/独立性合规。）

## Execution

- Executor: wi10cs-executor
- 2026-12-27（wi10cs-executor，冷启动，独立执行；Nop 参考仓 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` HEAD `7154bbd9516a` 只读，输出只落 gitignored `_tmp`/`/tmp`）：Phase 1——通道实测（详见日志节）：kernel-cli 三命令确认（`KernelMainCommand.java`）；nop-cli `run` 探针（`xpl:outputMode="text"` 脚本 exit 0 而 stdout 无求值结果、缺变量 `nop.err.xlang.exec.scope-var-undefined` 可观测）→ xlang 无可用求值通道如实声明于 `drivers/dsl/xlang.md`（含未来 caliber），不落假 case；gen 渲染通道实证约束（模板须目录 + `/`-根 VFS 路径、`_` 前缀内部路径拒绝、`.xgen` 执行/`.xpl` 复制/空产物删/`@` 忽略/未注册模型 warn）→ `xpl.render` driver 落 `driver-cli.mjs`（`-D` VFS 覆盖挂载 + 产物 sha256/text 捕获 + `errorCode` 确定性提取；执行中修正 `readdir` 未导入致 walkFiles 吞错的实现缺陷）；validate 注册面实测（xdef/xmeta/xlib OK；xwf 双 jar 均报 `unknown-model-file-type`）。Phase 2——11 新 case（xdef 4 / xdsl 2 / xmeta 2 / xpl 3；xlang 0，以 xpl 第三 case 补足 ≥10）record → staging 语义审核（结构化输出零时间戳；xpl 上游 `.xpl` 原字节原名 + case 自有 XGen harness `<c:include>`；合成错误输入显式标注）→ expected 落位 + checks/README；suiteVersion 0.3.0、digest `52fc2ccf…`；runner not-run 测试固化 30 ID 全量清单（suite_version "0.3.0"）。偏差：①WI9 6 个 find-page case fresh-boot 复测发现 `items/0/id`/`userId`（%dev 随机 UUID 主键）跨 boot 不稳（H2 `jdbc:h2:mem:test` 每 boot 重播种，与 WI9 README『按 boot 稳定』观察不符）→ 按 WI9 既定 excludePointers 机制扩展剔除 + expected 同步 + README 实证理由（verify 30/30 pass 后回退复测：仅剔除域外稳定）；②xlang 口径修正为『通道存在但求值输出不可观测』；③xwf/XLib-impl 渲染不可达 → xdsl channel-gap case 冻结边界事实。server 用后 stop 干净关闭；全程未写 Nop 仓受控路径。

## Closure

- dispatch audit #audit-20261227-2026-12-27-1300-wi10-dsl-corpus-plan-1-bc63ae10 to wi10cs-closure-auditor
- accepted #audit-20261227-2026-12-27-1300-wi10-dsl-corpus-plan-1-bc63ae10: 2026-12-27 closure audit PASS by wi10cs-closure-auditor（冷启动独立，异于 wi10cs-executor/wi10cs-plan-reviewer；HEAD bc75885，79 路径）。P0 0 / P1 0 / P2 2（Verification payload 快照行未录 + pass 行 payload 为 suite digest 而非快照哈希——coordinator 随本 Closure 终结，替换 digest 稳定）/ P3 2（owner doc 语料状态行后续 WI 顺手刷新；xlang error-code 计划/日志缩写 vs driver 精确名）。独立复核：11 新 dsl case 全实证（input 7/7 与 Nop 上游逐字节一致；xlang 0 case 诚实声明「通道存在但输出不可观测」；xdsl channel-gap FAIL case 冻结真实行为；xpl 经 case 自有 render.xgen include 走 gen 渲染通道）；WI9 回归修复实证（6 find-page case id/userId 进 excludePointers、expected 剥离、README 记 H2 每 boot 重播种证据且非全局容差）；suite.json v0.3.0 30 case registry + digest 独立重算 52fc2ccf… 一致；runner not-run 测试冻结 30 ID（61/61）。门禁独立重跑全 exit 0：moon check ×2 / fmt / moon test --target all（wasm 547 / js 510 / wasm-gc 504+4 / native 550+2）/ validate-suite + 18/18 + 7/7 / recorder-selftest 43/43 / age-docs trio / receipt-guard / plan-status --check。live verify 复跑跳过（/tmp 报告 pass=30 替代，注记）。payload=80bd6877ab9ba6d65456c76c602e73195e137373608197871368ab26f3640237 base=bc7588502c882b965cbcaf137c60d82dfec1749d paths=["docs/logs/2026/12-27.md","docs/plans/nop-compat-suite/2026-12-27-1300-wi10-dsl-corpus-plan.md","docs/roadmaps/nop-compat-suite-roadmap.md","nop-compat/recorder/nop/driver-cli.mjs","nop-compat/runner/runner_tests.mbt","nop-compat/suite/cases/dsl/xdef/coder-prompts/case.json","nop-compat/suite/cases/dsl/xdef/coder-prompts/checks/README.md","nop-compat/suite/cases/dsl/xdef/coder-prompts/expected/validate-result.json","nop-compat/suite/cases/dsl/xdef/coder-prompts/input/_vfs/nop/ai/schema/coder/prompts.xdef","nop-compat/suite/cases/dsl/xdef/coder-record-file/case.json","nop-compat/suite/cases/dsl/xdef/coder-record-file/checks/README.md","nop-compat/suite/cases/dsl/xdef/coder-record-file/expected/validate-result.json","nop-compat/suite/cases/dsl/xdef/coder-record-file/input/_vfs/nop/ai/schema/coder/record-file.xdef","nop-compat/suite/cases/dsl/xdef/error-malformed-xml/case.json","nop-compat/suite/cases/dsl/xdef/error-malformed-xml/checks/README.md","nop-compat/suite/cases/dsl/xdef/error-malformed-xml/expected/validate-result.json","nop-compat/suite/cases/dsl/xdef/error-malformed-xml/input/_vfs/test/broken-format.xdef","nop-compat/suite/cases/dsl/xdef/error-unknown-schema/case.json","nop-compat/suite/cases/dsl/xdef/error-unknown-schema/checks/README.md","nop-compat/suite/cases/dsl/xdef/error-unknown-schema/expected/validate-result.json","nop-compat/suite/cases/dsl/xdef/error-unknown-schema/input/_vfs/test/unknown-base.xdef","nop-compat/suite/cases/dsl/xdsl/wf-conditional-branch-cli-gap/case.json","nop-compat/suite/cases/dsl/xdsl/wf-conditional-branch-cli-gap/checks/README.md","nop-compat/suite/cases/dsl/xdsl/wf-conditional-branch-cli-gap/expected/validate-result.json","nop-compat/suite/cases/dsl/xdsl/wf-conditional-branch-cli-gap/input/_vfs/nop/wf/examples/conditional-branch/v1.xwf","nop-compat/suite/cases/dsl/xdsl/wf-dingflow-xlib-load/case.json","nop-compat/suite/cases/dsl/xdsl/wf-dingflow-xlib-load/checks/README.md","nop-compat/suite/cases/dsl/xdsl/wf-dingflow-xlib-load/expected/validate-result.json","nop-compat/suite/cases/dsl/xdsl/wf-dingflow-xlib-load/input/_vfs/nop/wf/xlib/dingflow-gen.xlib","nop-compat/suite/cases/dsl/xmeta/file-record-delta/case.json","nop-compat/suite/cases/dsl/xmeta/file-record-delta/checks/README.md","nop-compat/suite/cases/dsl/xmeta/file-record-delta/expected/validate-result.json","nop-compat/suite/cases/dsl/xmeta/file-record-delta/input/_vfs/nop/file/model/NopFileRecord/_NopFileRecord.xmeta","nop-compat/suite/cases/dsl/xmeta/file-record-extends/case.json","nop-compat/suite/cases/dsl/xmeta/file-record-extends/checks/README.md","nop-compat/suite/cases/dsl/xmeta/file-record-extends/expected/validate-result.json","nop-compat/suite/cases/dsl/xmeta/file-record-extends/input/_vfs/nop/file/model/NopFileRecord/NopFileRecord.xmeta","nop-compat/suite/cases/dsl/xmeta/file-record-extends/input/_vfs/nop/file/model/NopFileRecord/_NopFileRecord.xmeta","nop-compat/suite/cases/dsl/xpl/render-error-bad-template/case.json","nop-compat/suite/cases/dsl/xpl/render-error-bad-template/checks/README.md","nop-compat/suite/cases/dsl/xpl/render-error-bad-template/expected/render-result.json","nop-compat/suite/cases/dsl/xpl/render-error-bad-template/input/model/prompts.xdef","nop-compat/suite/cases/dsl/xpl/render-error-bad-template/input/tpl/render.xgen","nop-compat/suite/cases/dsl/xpl/render-text-loop/case.json","nop-compat/suite/cases/dsl/xpl/render-text-loop/checks/README.md","nop-compat/suite/cases/dsl/xpl/render-text-loop/expected/render-result.json","nop-compat/suite/cases/dsl/xpl/render-text-loop/input/model/prompts.xdef","nop-compat/suite/cases/dsl/xpl/render-text-loop/input/tpl/render.xgen","nop-compat/suite/cases/dsl/xpl/render-text-loop/input/tpl/tpl-text.xpl","nop-compat/suite/cases/dsl/xpl/render-xml-interp/case.json","nop-compat/suite/cases/dsl/xpl/render-xml-interp/checks/README.md","nop-compat/suite/cases/dsl/xpl/render-xml-interp/expected/render-result.json","nop-compat/suite/cases/dsl/xpl/render-xml-interp/input/model/prompts.xdef","nop-compat/suite/cases/dsl/xpl/render-xml-interp/input/tpl/render.xgen","nop-compat/suite/cases/dsl/xpl/render-xml-interp/input/tpl/tpl-xml.xpl","nop-compat/suite/cases/http/REST/find-page-default/case.json","nop-compat/suite/cases/http/REST/find-page-default/checks/README.md","nop-compat/suite/cases/http/REST/find-page-default/expected/response.json","nop-compat/suite/cases/http/REST/find-page-limit-1/case.json","nop-compat/suite/cases/http/REST/find-page-limit-1/checks/README.md","nop-compat/suite/cases/http/REST/find-page-limit-1/expected/response.json","nop-compat/suite/cases/http/REST/find-page-p-face/case.json","nop-compat/suite/cases/http/REST/find-page-p-face/checks/README.md","nop-compat/suite/cases/http/REST/find-page-p-face/expected/response.json","nop-compat/suite/cases/http/REST/find-page-post-filter/case.json","nop-compat/suite/cases/http/REST/find-page-post-filter/checks/README.md","nop-compat/suite/cases/http/REST/find-page-post-filter/expected/response.json","nop-compat/suite/cases/rpc/jsonrpc/find-page-limit/case.json","nop-compat/suite/cases/rpc/jsonrpc/find-page-limit/checks/README.md","nop-compat/suite/cases/rpc/jsonrpc/find-page-limit/expected/response.json","nop-compat/suite/cases/rpc/jsonrpc/find-page/case.json","nop-compat/suite/cases/rpc/jsonrpc/find-page/checks/README.md","nop-compat/suite/cases/rpc/jsonrpc/find-page/expected/response.json","nop-compat/suite/drivers/dsl/xdef.md","nop-compat/suite/drivers/dsl/xdsl.md","nop-compat/suite/drivers/dsl/xlang.md","nop-compat/suite/drivers/dsl/xmeta.md","nop-compat/suite/drivers/dsl/xpl.md","nop-compat/suite/suite.json"] ownership=whole-files

（审计 provenance：auditor wi10cs-closure-auditor 冷启动实跑，2026-12-27，branch main 未提交工作树；与 wi10cs-executor、wi10cs-plan-reviewer 互异。）

## Deferred But Adjudicated

（MoonBit DSL 能力 → 后续 roadmap；求值/渲染通道不可达时的降级口径见 Goals；config/storage/format/protocol → WI11/WI12）
