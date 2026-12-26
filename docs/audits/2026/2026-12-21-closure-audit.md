# 2026-12-21 Closure Audit（独立审计记录）

> Auditor: `closure-auditor`（独立子代理，非计划作者、非执行者）
> Plans under audit: `docs/plans/moonbit-foundation/2026-12-21-2310-moonbit-foundation-bootstrap-plan.md`、`docs/plans/moonbit-foundation/2026-12-21-2350-template-baseline-closeout-plan.md`
> Verdict: **reject（needs revision）**。六条必跑命令全部 exit 0，但指南含事实错误、计划机械闭包门未通过。
> Audit id: `#audit-2026-12-21-moonbit-foundation-1-3f9c2a7e`

## Findings 与处置

| ID | 严重度 | 问题 | 处置 |
| --- | --- | --- | --- |
| F1 | blocking | 两份 plan 不是 delivery-ready，却已有 Verification pass 行；没有闭包接受 | **deferred**：plan 保持 `draft`/open；review 与 audit 的 reject 已如实记入 receipt，不伪造接受 |
| F2 | blocking | 指南 §5 错误处理示例不可编译（Map 用 catch、`@strconv`、构造器参数） | **fixed**：改用 `match map.get(...)`、`@string.parse_int`、位置参数 `InvalidValue(key~, raw)`；与 `examples/errors` 一致 |
| F3 | blocking | G14“修改结构体字段不需要 mut”与编译器相反 | **fixed**：改为“数组/Map 元素无需 mut；结构体字段必须在声明处 `mut`”，并加样例 |
| F4 | blocking | 泛型函数写成 `fn max_of[T]` | **fixed**：改为 `fn[T : Compare] max_of(...)`，并加 G27 |
| F5 | major | 验证记录与 live repo 不一致、规则编号错位 | **fixed**：以最终树重写验证记录；统一为 G1–G30；计数以验证记录为唯一来源 |
| F6 | major | 基线文档的计数/规则编号互相矛盾 | **fixed**：全仓一致性替换；其他文档只引用验证记录 |
| F7 | major | Plan B 收口产物未落地（日志路径、审计记录、roadmap 勾选、`## Fill In` 残留、通用骨架文件） | **fixed（除 roadmap 勾选）**：补齐 architecture/design/requirements 基线；删除不适用的两个骨架文件；roadmap 不勾选（审计未接受） |
| F8 | major | plan 执行流程与 receipt 不成立（status draft 却执行、executor 非独立、`## Deferred` 结构损坏） | **partially fixed**：修复 markdown 结构与 receipt 语法；status 保持 draft；独立 executor 无法满足（用户要求本会话执行），已裁定记录 |
| F9 | minor | `#external type X` 单行是解析错误 | **fixed**：指南改两行写法，并加 G28 与 js_interop 样例 |
| F10 | minor | 空 trait“自动实现”与实测相反 | **fixed**：改为“官方文档声称 / RC2 实测需要显式 impl”，并加 G29 与样例 |
| F11 | minor | “四种后端全过”掩盖 unsupported | **fixed**：指南与日志改为“exit 0 ≠ 全部执行”，列出 unsupported |
| F12 | minor | 覆盖缺口（wbtest、mut 字段、空 Map、后端限制、本地 import、#external） | **mostly fixed**：新增 G23、G26–G30 与对应样例；`foreign_library`/`native-stub` 仍 `[U]` |
| F13 | minor | 指南引用仓库外语料路径 | **fixed**：指南头部声明这些路径仅为本机出处，cold-start 以官方文档为准 |
| F14 | minor | Plan A 的 `work-item` 复合串不合规 | **deferred**：工具接受；拆分 roadmap WI 成本高于收益，记录在 plan 的 `Deferred But Adjudicated` |
| F15 | minor | 残留模板句、optional layer 勾选不实 | **fixed**：删除残留句；只勾实际维护的层；requirements 三份文档已填 |
| F16 | minor | `.mbti` 被 ignore 与“审 diff”冲突 | **fixed**：指南给出手动对比方法 |
| F17 | minor | 可压缩段落 | **adjudicated**：保留安装块（cold start 有用）与 `moon ide` 命令参考；规则表是验证锚点，保留 |

## Cold-start 结论

审计认为：定位 module/package、建包、运行 check/test/fmt、用 `moon ide`/`explain` 修错的路径可用；但“写代码”会被指南自身的错误示例卡住。F2/F3/F4/F9 修复后，需要一次复审计确认。

## 审计实跑命令（摘要）

| 命令 | Exit |
| --- | --- |
| `moon check --deny-warn` | 0 |
| `moon build` | 0 |
| `moon test --target all` | 0 |
| `moon fmt --check` | 0 |
| `node tools/check-doc-references.mjs` | 0 |
| `node tools/check-doc-timeliness.mjs` | 0 |
| `node tools/plan-status.mjs --check <Plan A/B>` | 1 |
| 指南片段探针（§5 错误示例、测试配方、`fn max_of[T]`、单行 `#external`、struct 字段赋值、空 trait、Map 缺 key） | 多个非 0 |

（完整报告由审计子代理在 2026-12-21 的会话消息中给出；本文件是摘要与处置记录。）

---

# 第二轮审计（2026-12-22）

> Auditor: `closure-auditor-2`（独立子代理）
> Audit ids: `#audit-2026-12-21-2026-12-21-2310-moonbit-foundation-bootstrap-plan-2-5b2e8c41`、`#audit-2026-12-21-2026-12-21-2350-template-baseline-closeout-plan-2-a91d3f07`
> Verdict: **reject**（唯一 blocking：B-1）

关键确认：审计者用编译器逐条重测 G1–G30 的规范性断言，**没有发现新的与编译器相反的断言**。

| ID | 严重度 | 问题 | 处置 |
| --- | --- | --- | --- |
| B-1 | blocking | §5“预期失败测试配方”的 `catch` 未覆盖 `MissingKey` → `partial_match` | **fixed**：补 `_ => fail("unexpected error")`，与 `examples/errors` 对齐 |
| M-1 | major | 计划状态面未收口（draft、无 accepted、Phase 全空） | **open / deferred**：需要 draft review 接受后才能激活；不伪造接受 |
| M-2 | major | Plan B 的 `## Deferred But Adjudicated` 仍嵌在 Phase 3 Exit Criteria | **fixed**：删除嵌入块，保留顶层 section |
| M-3 | major | `G18b` 不在规则总表/验证表里，编号口径不一致 | **fixed**：并入 G18，全仓不再出现 G18b |
| m-1 | minor | Plan A 基线的包数与 `[U]` 数过期 | **fixed**：改为 8 个包、仅 G21 `[U]`，并指向验证记录 |
| m-2 | minor | 样例清单漏 `concurrency`/`js_interop` | **fixed**：codebase-map、feature-inventory 统一为 8 个包 |
| m-3 | minor | G25 反例错误信息不准确 | **adjudicated**：本仓库同包上下文实测确为 unbound identifier；文档已注明诊断随上下文可能不同 |
| m-4 | minor | “唯一计数来源”声明与实际复制数字矛盾 | **fixed**：改为“以本文件为准”的表述 |
| m-5 | minor | `moon install` 被当成装依赖 | **fixed**：project-context 改为工具链安装脚本 + `moon add` |
| m-6 | minor | Plan B 的 Verification runId 早于计划创建时间 | **fixed**：全部 pass 行用 2026-12-22-0007 的新实跑结果 |
| m-7 | minor | `foreign_library` / `native-stub` / C FFI 未验证且无 `[U]` | **fixed**：指南标注 `[U]` |
| m-8 | minor | 空 Map 样例没有真正演示歧义 | **fixed**：测试改名为“empty Map is written Map([])”，歧义证据留在验证记录 |

## 冷启动结论（第二轮）

修掉 §5 配方后基本可闭环；剩余风险：C FFI/注册表依赖无样例、部分断言只有陈述没有样例、`~/ai/moonbit` 路径在 cold-start 环境不可用（已声明）。
