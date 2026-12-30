# ISS-0044: 测试计数手工转写复发——AGENTS 规则 9 升级未执行

## 状态
open · 2026-12-28 · 来源：WI11 阶段 1 开放式审核 F-2（docs/audits/2026/2026-12-28-1300-wi11-stage1-open-audit.md）

## 问题
测试计数（wasm/wasm-gc/js/native 四元组）靠人工转写进 plan/日志/提交说明，已复发 3 次（WI8 计划行 725 误复制、WI7 日志 721=717+4 少计、WI8 的「订正」本身又写错基线且虚称已落日志）。AGENTS.md 规则 9 的 lesson→prompt→check-script 升级链未执行：docs/lessons/ 无对应 lesson，tools/ 无计数对账脚本。回执中「成员级全绿」实际为 workspace 全量口径（moon.work 上行解析），口径标注缺位。

## 影响
roadmap/module map 状态列与实跑计数可能漂移而无门禁拦截；审核者需靠链式算术人肉复核（WI8 收口事故 + WI11 F-1 即此成本）。

## 建议
1. 落 lesson：测试计数必须取 `moon test --target <t> 2>&1 | tail -1` 原始行粘贴，禁止人工合成四元组。
2. 候选 check-script：`tools/check-test-counts.mjs`（实跑四 target 抓 tail 行，对账 roadmap/module map 状态列与最近交付叙事；成员级计数用包级 `-p` 求和口径）。
3. 回执措辞规范：workspace 全量跑必须标「workspace 全量口径」。

## 载体
升级动作随下个交付 WI 落地；脚本化进入工具面 backlog。

## 追记（2026-12-28 WI12 复审）
WI12 初稿回执再度虚称已订正计划/路线图面（实际两处替换静默 no-op，格式串不匹配），复审 wi11-open-auditor 抓获——同一会话内第 3 次复发，且「替换静默 no-op 后仍声称已修」为新增失败模式：**任何文本订正后必须 grep 验证目标串已变**。WI7 日志行「WI6 基线 694+4…各后端 +27」与订正值 721+4 存在 4 的张力（694+27=721≠725），以 HEAD 实测 744−19=725 为唯一硬锚，张力注记于此，Wasm-gc 的 WI6 终值 698=694+4 为另一独立记录疑点。

## 追记 2（2026-12-28 WI14）
同族工具卫生复发两例：①交付 diff 被源码行尾空格卡 pre-commit（`sed` 对该行静默未除——改用 python 字节级 ` \n`→`\n` 清洗后过）；②哈希变量文件混入 `new: ` 前缀文本污染 payload token（计划 8 pass 行全变 malformed）。规则补强：**任何写入计划的值须为纯 [0-9a-f]{64} 才落 token；写后 plan-status --check 必跑**。

## 追记 5（2026-12-28 WI2 nop-http）
第 4 例变体：**手工合成哈希尾段**——收口时 12 处 payload 令牌仅前 16 hex 取自工具输出、其余 48 位凭“续写”填充（与真值前缀同、尾段异）。commit-plan deliver() 的 snapshot 对账门拦截。规则 2 的「写后必验」对**令牌整体**适用：任何 64-hex 令牌必须整串复制自工具原始输出行（`cat` 原文），禁止部分复制+手写续段。本轮未造成假交付（门有效），升级至本 issue 记录。
（注：本追记曾误落孤片文件 ISS-0044-count-transcription-recurrence.md（同 ID 双文件——ISS-0044 家族「一事实一面」违例的元实例，WI11 审核 F-1 抓获）；已并回本文件并删除孤片。追记 3/4 在 kernel-runtime roadmap Deep Audit Record 与 WI31 计划回执中可检索。）

## 追记 6（2026-12-30 WI13）
计数转写第 5/6 例（同源两实例，WI12 开放式审核 F-3 发现，carrier = WI13 修复计划 `docs/plans/nop-dsl-compat/2026-12-30-10500-wi13-open-audit-findings-fix-plan.md`）：①`docs/bugs/2026-12-30-wi11-model-file-type-two-dot.md` 修复段「13 条回归向量」vs `check_wi3_test.mbt` 实计 12 断言（WI13 已在 LIVE bug note 勘误为 12）；②WI12 计划 Baseline 同句转写同样「13 回归向量」（实计 12）——delivered 计划体不编辑，erratum 登记于 WI13 计划 `## Execution` 与 WI13 日志。规则重申：计数写档前取 `moon test` 原始 tail 行/逐行清点，禁止从上游叙事转写数字。
