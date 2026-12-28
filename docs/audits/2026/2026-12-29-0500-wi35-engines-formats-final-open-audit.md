# WI35 独立开放式审核 — nop-engines-formats 最终阶段（cold-start adversarial）

- 日期：2026-12-29 · 审计者：nef35-open-auditor（冷启动独立；非 nef33-deep-auditor / nef34-fixer / nef1–nef32 任一角色 / 其它 roadmap 审计者 / lead）
- 方法：`docs/skills/common/open-ended-audit-prompt.md`（verbatim）
- HEAD 审计起点：`0940e7c`（WI34 修复 + nef33 re-review pass #nef33-rr-4d81c2e7）；工作树审计期零编辑（探针文件即建即删，收口 `git status` clean）
- Scope：22 module + `examples/nop-report` 竖切片 + 审计链 WI19/20/21/22/31/32/33/34 + WI35–37 治理面

## 门禁（独立实跑，非转抄）

| 门禁 | 结果 |
| --- | --- |
| `moon check --deny-warn`（root）/ `moon fmt --check` | exit 0 / exit 0 |
| `moon test --target all`（root） | wasm 1829 · wasm-gc 1790=1786+4 · js 1792 · native 1834=1832+2，全 pass 零回退（=WI34 DAR 基线逐位吻合） |
| nested `examples/nop-report` test ×4 target | **143×4 全 pass**（143/143/143/143，零失败） |
| `check-test-counts.mjs 1829,1790,1792,1834` | exit 0（注意：脚本默认基线参数仍是 nop-kernel 时代 1031,992,994,1036，无参运行 exit 1 —— 参见 F-3 观察） |
| `check-log-order` / `check-doc-references` / `check-docs-garbled` / `check-doc-timeliness` | 全 exit 0 |
| `check-plan-receipt-format` | 165 plans，0 malformed |
| `plan-status --roadmap docs/roadmaps/nop-engines-formats-roadmap.md` | 结构正常；WI35/36/37 未勾（预期） |

## Findings（按严重度）

### F-1 · P2 — datav 指数 Int32 回绕到 `Int32::MIN` 时产出静默错值；README 分歧行②「以上均为接受面放宽」整体断言再次被证伪（WI33 F-1 同族第四振）

- **证据（HEAD 0940e7c 实码 /tmp-外探针实测，探针文件已删、树 clean）**：
  - `json_num(parse_json("1e2147483648"))` → `Some(1.0)`（真值 ≈ +Infinity）。数字累加 `exponent*10+d` 溢出回绕到 `-2147483648`；`abs_int(Int32::MIN)` 保持负 → `0..<负` 空循环 → `exp10=1.0` → 返回尾数 1.0。
  - `json_num(parse_json("1e-2147483648"))` → `Some(1.0)`（真值 ≈ 0.0）。**WI34 新增的 esign 取反把该面扩大**：数字累加先回绕到 `Int32::MIN`，`exponent = -exponent` 对 `Int32::MIN` 溢出回绕仍为负 → 同样短路成 1.0。
  - 对照（行为正确面）：`1e-310`→0.0、`1e309`→Infinity、`1e-2`→0.01（WI34 修复本身成立）。
- **证伪点**：`modules/nop-datav/README.mbt.md:85` 分歧行②现文「……——以上均为接受面放宽（WI21 F-3……）」把 ①②③ 概括为纯接受面放宽；但 ② 在回绕命中 `Int32::MIN` 时不是「放宽接受」而是 **fail-silent 值错误**（1.0 代替 ∞/0），与行④对 fail-silent 的定性口径矛盾。这是 README 断言被实码证伪的家族第 4 次复发（WI20 F-1、WI21 F-1、WI33 F-1、本 F-1）——见 lesson-candidates 节。
- **测试缺口（并入本 finding）**：WI34 新测试 12 断言全部在常规指数域；`grep 1e99999999999|2147483648` 测试文件零命中，WI21 F-3 明文「负例测试留 datav 后续 WI 扩展」仍未兑付。
- **代码事实登记口径辨析**：WI21/WI22 已把「指数累加 Int32 回绕」登记为分歧（②行），代码行为本身不是未登记新缺陷；**新**的是（a）回绕到 `MIN` 的具体错值面（既有登记只写「理论挂起面」定性，未写错值定性）、（b）WI34 esign 取反对负指数巨值引入的第二次溢出回绕、（c）README 概括断言失实。
- **why-new**：WI33 F-1 只覆盖 esign 符号丢弃；WI21 F-3 只登记回绕为「接受面放宽/理论挂起面」；本 finding 的错值实测、esign 二次回绕、README 概括句证伪均为新面。
- **Carrier**：`WI36`（fix WI）——README 行②改写为 ②拆分定性（接受面放宽 + 回绕-MIN 静默错值面，注明 WI35 F-1 实测）+ 补负例/边界测试（`1e2147483648`、`1e-2147483648` 断言现值或修码断言真值，一并进行 WI21 F-3 欠账的负例测试）+ 是否给指数累加/取反加饱和或显式 fail-loud 由 WI36 修复者按登记-不静默降级规则裁决。

### F-2 · P3 — `examples/nop-report` 是 ISS-0048 嵌套示例零 CI 覆盖的第 4 实例，issue 载体缺追记

- 实测：`examples/nop-report` 有自有 `moon.mod` + 嵌套 `moon.work`（7 member，up-tree `../../modules/` 形），不入根 `moon.work`（62 行=61 module+root，实测）；根门禁计数不含 143×4，只有交付/审计 WI 手动成员级跑。README L13 有「验证走成员级门禁，在本目录执行」披露。
- `docs/issues/ISS-0048-example-slice-ci-coverage.md` 追记链只有 3 实例（nop-kernel / nop-ai-toolchain / nop-service），`grep nop-report` 零命中——第 4 实例（本 roadmap 交付面唯一嵌套示例）未按 recurrence-registration 规则追记。
- **why-new**：ISS-0048 现文无此实例；WI32 只对账「闭包完备」，WI33 只复跑计数，均未触 issue 面。
- **Carrier**：`docs/issues/ISS-0048` 追记（第 4 实例，含 README 披露在案说明）——可由 WI36 顺手落地或 lead 直接收口。

### F-3 · P3 — 脆性路径：member module 变更后嵌套 143×4 无强制复跑面 + check-test-counts 默认基线为死参数

- WI36/WI37 若改动 `nop-rule`/`nop-record`/`nop-report`/`nop-excel`/`nop-pdf`（嵌套示例 5 个 up-tree 依赖），roadmap 条目文面只写「复跑验证/复跑全量验证」，未显式钉定「须含 nested examples/nop-report 成员级 143×4」；WI34 改 `nop-datav`（非示例依赖）因此未触发是巧合而非防线。
- `tools/check-test-counts.mjs` 无参默认期望 `1031,992,994,1036`（nop-kernel 时代），照默认跑必 exit 1——每次都靠人工传参兜住，属「脚本常在、防线在人」形态（ISS-0049 已登记零 CI 覆盖，本条补「默认基线僵死」具体面）。
- **why-new**：ISS-0049 登记的是 gate 无 CI 覆盖；默认参数过期未登记。
- **Carrier**：`WI37`（清理 WI：默认基线改为随 roadmap 声明面或 fail-loud 提示传参 + 完成总结时把 nested gate 写进 WI36/37 执行的验证口径）。观察级，不阻断。

## 对抗面逐项核查结果（无 finding 项）

- **WI34 修复本体**：esign 修复在 `1e-2/1E-3/-2e-2` 等常规域正确（探针复绿）；首轮「取反置前」被自家新测试抓获的自纠闭环在案（log WI34 节）。残余面即 F-1。
- **Falsified-claim 抽样（3 plans Verification vs 现实）**：WI16（datav，1638/1599/1601/1643 时点值+snapshot 双方在案）、WI30（nop-report，1828/1789/1791/1833+33、moon.work 第 62 member、narrowing deps 声明——与本 WI 实测 62 member/计数演进一致）、WI31（竖切片，根计数 UNCHANGED 基线、嵌套 143×4、checklist ①–④ 对账表落 Execution 节）——三 plan 声明与当前树逐项吻合，无 WI20/WI21 形 falsified claim 复发。
- **examples/nop-report rot 面**：闭包完备（WI32 复核+本 WI 复跑 143×4 绿）；up-tree `../../modules/` 相对路径脆性已在示例 README 声明且 ISS-0048 载体覆盖该形态；残差即 F-2/F-3。
- **治理残留（37 items）**：WI31 checklist 硬行④ 三 carry-over（WI9 F-2 / WI19 F-2 / WI21 F-4）合并裁决表在 plan Execution 节逐条落位、无新遗留（WI11「git log -S」候选保留原 carrier，对账表已注明）；WI33 F-3（README 钉节两形）→ WI37、F-2 指针行 → WI34 已落地（rule-engine.md/workflow-engine.md 各 +1 行实测在位）——无悬空 carrier。
- **跨会话污染**：近 12 commit 触碰面全为 engines-formats 自身（modules/、roadmap、logs、audits）；compat/parity 面文件零触碰。
- **WI37 lesson 候选完整性**：WI33 preview 六候选 + WI34 F-3 disposition 均登记在 DAR（冻结报告面），carrier=WI37 成立。**补充候选（本审计新增）**：README 断言-实码证伪家族 4 振（WI20/WI21/WI33/WI35 各 F-1）——「降级表概括句（『均为/无/全部』形）必须逐分支实证后才可写」应与 lesson-10 晋级裁决一并上 WI37 评审台；ISS-0053 家族、declared-unconsumed、sibling-parity 三候选 WI33 已登记，不重复立。

## Verdict

**passes open-ended audit**（P0 0 / P1 0 / P2 1 / P3 2；accept-then-tick，findings 按 carrier 落位：F-1→WI36、F-2→ISS-0048 追记、F-3→WI37）。

### Residual unknowns（保持watchfulness）

1. `1e99999999999` 形正指数回绕到 ~1.2e9 的近挂起循环（exp10 逐乘）：WI21 已登记理论挂起面，本审计未实测时长；WI36 若修 F-1 应一并定饱和/拒绝策略。
2. `num_from_token` 为私有 fn，直接面不可达异常 token（tokenizer 保证 ≥1 指数位），OOB 恐慌面不可达——但私有性是唯一防线，WI37 重构若改可见性须连带审。
3. 上游 BigDecimal→Double 投影 >2^53 有损（已登记降级）在 compat roadmap 换钉后是否有对照面，留 nop-engine-compat WI8 消费。
4. 嵌套示例 CI 化（ISS-0048 四实例合一）仍是跨 roadmap 载体，最终 parity 验收前不关。

## DAR 回执（paste-ready）

```
| 2026-12-29 | WI35 | nef35-open-auditor（冷启动独立；非 nef33/nef34/nef1-nef32 任一角色/其它 roadmap 审计者/lead） | 0940e7c | passes open-ended audit — P2 ×1（F-1 datav 指数 Int32 回绕命中 Int32::MIN 静默错值 1e2147483648→1.0/1e-2147483648→1.0 探针实测，WI34 esign 取反引入二次溢出回绕，README 行②「以上均为接受面放宽」概括断言证伪（WI20/WI21/WI33 同族第四振）+WI21 F-3 负例测试欠账仍未兑付，carrier WI36）、P3 ×2（F-2 examples/nop-report=ISS-0048 第 4 嵌套示例实例缺追记，carrier ISS-0048；F-3 member 变更后嵌套 143×4 无强制复跑面+check-test-counts 默认基线 1031,992,994,1036 僵死，carrier WI37）；对抗面全过：3 plans（WI16/WI30/WI31）Verification 抽样与现树逐项吻合、WI31 硬行④ carry-over 三候选裁决表落位无悬空、近 12 commit 零 compat 面触碰、lesson 候选 WI33 六项+本审计新增「降级表概括句逐分支实证」第 5 候选均归 WI37；门禁独立实跑全绿：check/fmt exit 0，test --target all wasm 1829·wasm-gc 1790=1786+4·js 1792·native 1834=1832+2（=WI34 DAR 逐位），nested examples/nop-report 143×4 全 pass，check-test-counts 1829,1790,1792,1834 exit 0，log-order/doc-references/garbled/timeliness/receipt-format（165 plans 0 malformed）/plan-status exit 0 · docs/audits/2026/2026-12-29-0500-wi35-engines-formats-final-open-audit.md |
```
