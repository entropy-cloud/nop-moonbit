---
id: ISS-0054
title: Nop 参考实现通道扩展（xlang 求值通道 / kernel-cli orm·xbiz 模型类型注册）未获人类批准即不可推进
status: open
severity: major
source:
  kind: auto-discovered
  via: audit
  ref: docs/plans/nop-parity-acceptance/2026-12-30-8000-wi4-nop-side-suite-expansion-batch1-plan.md
  captured_at: 2026-12-30T07:30:00+08:00
observed: parity-wi4 Phase 1 通道裁决实测：XLang 求值成功形态在 quarkus `nop-cli run` 无确定性外部产物通道（exit 0、stdout 0 字节、`-o` 不落产物，2026-12-30 复测与 WI10 结论一致）；`nop-kernel-cli validate` 对 `orm.xml`/`xbiz` 输入确定性报 `[FAIL]` + `nop.err.core.component.unknown-model-file-type`（kernel-cli classpath 未注册对应模型类型）。可执行求值 action 词汇与 `[OK]` validate 形态都需要修改 Nop 参考实现代码。
expected: 任何 Nop 参考实现代码变更（quarkus `nop-cli` 输出/产物通道新增、kernel-cli orm/xbiz 模型类型注册）须经人类显式批准（Coordinator scoping ruling 1 与 `docs/context/ai-autonomy-policy.md` ask-first 保护）后才可裁决推进；未批准前这些通道维持 channel-gap 冻结形态。
evidence: |
  2026-12-30 只读探针（oracle jar `nop-kernel-cli-2.0.0-SNAPSHOT.jar`、quarkus `nop-cli-2.0.0-BETA.1.jar`，均位于 nop-entropy-master 现有构建产物，未重建、未改动任何 Nop 源）：
  - `nop-kernel-cli` 无参运行子命令表仅 `gen`/`convert`/`validate`。
  - canonical `.xrun`（`<c:script>` 根，沿上游 demo 形态）`return 2+3` → exit 0、stdout 0 字节；`-o outdir` → outdir 未创建；未定义函数 → `nop.err.xlang.exec.scope-var-is-undefined`。
  - `validate` 最小 `orm.xml` → `[FAIL]` + `unknown-model-file-type`（fileType=orm.xml）；最小 `xbiz` → 同码（fileType=xbiz）；最小 `lib` 根 xlib → `[OK]`。
  - 裁决落盘（Nop 侧契约修订草案，uncommitted，branch `feat/nop-compat-migration`）：`nop-compat/nop-compat-suite/src/main/resources/nop/compat/suite/drivers/dsl/{xlang,orm,api-model,xdsl}.md`、新增 `xt.md`。
links:
  - docs/plans/nop-parity-acceptance/2026-12-30-8000-wi4-nop-side-suite-expansion-batch1-plan.md
  - docs/architecture/nop-compat-suite.md
---

## 裁决请求面

三项人类批准点，任一获批即触发对应通道从 channel-gap 冻结形态升级为可执行/`[OK]` 形态（并触发套件 expected 重审）：

1. quarkus `nop-cli run` 新增确定性求值输出通道（结构化 stdout 信封或 `-o` 产物落盘）→ 解锁 `dsl:xlang` `xlang.evaluate` 可执行 action（契约 §c caliber 已备）。
2. `nop-kernel-cli` pom 注册 orm/xbiz 模型类型（加 nop-orm / nop-biz 依赖）→ 解锁 `dsl:orm`/`dsl:api-model` 的 `[OK]` validate case 形态。
3. （关联，非本 issue 主张）Nop 侧 SemVer 升版/tag 发布批准由 parity-wi4 计划 Phase 1 人类批准占位点（`<approver>` / `<approval-record-path>`）承载，不在此重复登记。

批准人 / 批准方式（2026-12-30 更新）：第 3 关联项（SemVer 升版/tag 发布）已由仓库所有者在协调会话中显式批准——批准 `feat/nop-compat-migration` worktree 内 nop-compat suite 纯加法 minor 升版 `1.0.0 → 1.1.0` 与 tag `nop-compat-v1.1.0` 锚定；批准记录回填于 `docs/plans/nop-parity-acceptance/2026-12-30-8000-wi4-nop-side-suite-expansion-batch1-plan.md` Phase 1 人类批准占位点。第 1、2 项（Nop 参考实现代码变更）**仍未批准**，本 issue 对这两项保持 `open`；对应通道维持 channel-gap 冻结形态。
