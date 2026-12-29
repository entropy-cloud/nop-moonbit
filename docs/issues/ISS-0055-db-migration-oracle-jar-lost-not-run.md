id: ISS-0055
title: 173 个 cli:db-migration case 的 record-time oracle jar（nop-cli BETA.1 sha256 2629d163…）字节已丢失，新 pin 重验只能 not-run(host-unavailable)
status: open
severity: major
source:
  kind: auto-discovered
  via: execution
  ref: docs/plans/nop-parity-acceptance/2026-12-30-8000-wi4-nop-side-suite-expansion-batch1-plan.md
  captured_at: 2026-12-30T07:58:00+08:00
observed: parity-wi4 Phase 3 全量重验（Nop worktree @814066199f，suite 1.1.0 digest 9d7f2fe7…）：pass=59 fail=0 error=0 not-run=173。173 个 not-run 全部为 cli:db-migration 面——其 staging record-meta 按 H-4 教义钉定 quarkus `nop-runner/nop-cli/target/nop-cli-2.0.0-BETA.1.jar` oracle sha256=2629d163…（旧 pin 5b0e96ca 时代录制）。该字节序列在磁盘上已无副本（master target 现 49d1b5f7…、r01-check worktree ac7e0116…、nop-data-bundle、~/.m2 994a267d… 均不同——master 的 nop-cli 重建发生在 WI18 基线 220/220 pass 之后，钉定字节即此丢失）。放入任何不同 jar 会按 oracle 不信任翻为 ERROR，更劣；重建 jar 无法复现原 sha（构建时间戳非确定性）；重录制属冻结语料的 sanctioned re-record，执行者无权进行。
expected: 固定 pin 的全部适用 active cases 重验应为 pass，或带合法 reason 与唯一 carrier 的 not-run；oracle jar 丢失使 db-migration 面在恢复「字节恒等的 record oracle」或走 sanctioned re-record 流程之前无法真实 pass。
evidence: |
  2026-12-30 parity-wi4-phase3-executor 实测（只读，worktree @814066199f）：
  - verify.mjs 全量：pass=59 fail=0 error=0 not-run=173（exit 1，not-run 即非零）。
  - 非 db-migration 面全绿：4 组 config boot/stop（含 boot-fail 签名 case）、graphql/http/rpc/storage 对 worktree 内构建的 dev server 全 pass、cli validate/convert 对 worktree kernel-cli jar 全 pass（Phase 2 H-4 pins 成立）。
  - oracle jar 字节搜寻：master target、r01-check worktree、nop-data-bundle、~/.m2 四处 sha256 均非 2629d163…。
  - WI18 基线（220/220 pass 含这 173）早于 master nop-cli 重建。
links:
  - docs/plans/nop-parity-acceptance/2026-12-30-8000-wi4-nop-side-suite-expansion-batch1-plan.md
  - nop-compat/nop-compat-nop/src/test/resources/baseline-wi18.json（Nop 侧）
---

## 裁决与处置（2026-12-30，lead）

- **本期处置 = (c) 诚实 not-run**：173 个 case 在 baseline-wi4.json 中以 `not-run(host-unavailable)` 落盘，唯一 carrier = 本 issue（ISS-0055）；按家族规则「not-run 必须带合法 reason 与唯一 carrier」成立，不得冒充 pass，也不得以 ERROR 形态出现。
- **tag 锚定不受阻**：Phase 3 exit criteria 的硬门槛是 check-inventory exit 0 与 fail/error 项 carrier 闭合；not-run 带合法 reason+carrier 属合法终态。baseline/inventory 落盘并绿后即可锚定 `nop-compat-v1.1.0`。最终「全部适用 active cases pass」的家族级验收门槛归 `nop-parity-acceptance` WI13——届时本 issue 必须已 exited。
- **重开条件（恢复 pass 的两条路径，任一）**：
  1. 恢复字节恒等的 record oracle（找到/重建可复现 2629d163… 的 jar——按当前证据不可行，保留记录性条目）；
  2. **sanctioned re-record**：对重建后的新 oracle jar（钉新 sha256）走完整 record → 独立语义审核 → 冻结 → SemVer 影响评估（既有 173 case 的 expected 若字节级重录则涉 major/minor 判定）→ 重验。这是 Nop 侧语料变更，须按家族流程另立计划（归 nop-parity-acceptance 后续 WI 或本 WI 的 follow-up），并重审 baseline。
- **根因教训方向**（供 lessons 评估）：record-meta 钉 oracle jar sha256 的 H-4 教义正确地阻止了假 pass——但 oracle jar 本身无留存副本时，面级验证能力随构建产物清理而丢失。候选缓解：record 时将 oracle jar 归档到受保护位置（或至少记录可复现构建的精确 commit+profile），使「钉定字节可重建」成为 record 流程的一部分。
