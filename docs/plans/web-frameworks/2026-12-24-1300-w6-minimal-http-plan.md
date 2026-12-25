---
status: active
mission: web-frameworks
work-item: M2-WI6
verify: [moon-check, moon-test, age-docs]
---

# 2026-12-24-1300-w6-minimal-http-plan 示例：最小 HTTP 服务（moonback + moon.http + JSON 响应）

> Source: `docs/roadmaps/moonbit-web-framework-roadmap.md` M2-WI6（deps: W5 已交付 @5264eb0）
> Related: `docs/moonbit-guide/08-web-frameworks/05-recommended-architecture.md`（§2/§6/§7 实现要点）、`docs/age-guides/plan-authoring-and-execution.md`

## Current Baseline

- W5 裁决定稿：HTTP 骨架 = moonback 0.9.0；路由 = moonback 内建 trie（http_router 不叠加）；后端面 = native + classic wasm（wasm-gc 无 async server，js 无服务端）。
- W2 §6.3 遗留实测项：http_router wasm 可构建性（一行 targets 放开验证）——本 WI 附带完成。
- 本仓库原型包口径：module-less 共根 moon.mod（`examples/prototypes/*` 先例），包级验证 = `cd <pkg> && moon check --deny-warn` / `moon test --target all`；根 moon check "no work to do"（已登记口径，07-porting-difficulties/index.md §5）。
- moonback 依赖形态：W5 §7 已给实现路径（依赖 `moonbitlang/core` 内 async 还是 standalone async 以 W5 §7/W2 文档为准——执行时先读 05-recommended-architecture.md §7 再定 moon.mod 依赖写法，不得凭记忆）。
- 工具链 `moon 0.1.20261207`；本机为 macOS（native 后端可直接构建/测试）。

## Goals

- 交付 `examples/web/minimal_http/`：最小可运行 HTTP 服务示例——moonback 骨架 + 3 条路由（GET JSON / POST echo / 404 兜底经中间件）+ 一个 logging 中间件（回应 W2 发现的 moonback 500 无日志缺口）+ 单元测试（handler 层，不依赖真实端口监听）。
- `moon test --target all` 通过，并给出明示后端矩阵（预期：native ✓ / wasm ✓ / wasm-gc ✗ 无 async server / js ✗ 无服务端——以实际构建结果为准落盘）。
- 附带完成 http_router wasm 构建实测（在语料只读约束下：不得修改语料——改为在本仓库新建最小探针包声明 http_router 依赖 + `moon check --target wasm` 实测，结论落文档）。
- 交付 `docs/moonbit-guide/08-web-frameworks/06-minimal-http.md`：示例说明（结构/运行方式/后端矩阵/与 W5 裁决的对应）。

## Non-Goals

- 不做真实 PostgreSQL（W7）、SSR/hydration（W8）、GraphQL（W9/W10）。
- 不追求生产完备（无 TLS/鉴权/连接池调参）；不修改 roadmap 勾选。

## Task Route

- Type: `implementation-only change`（新增示例代码 + 说明文档）
- Owner Docs: `docs/moonbit-guide/08-web-frameworks/05-recommended-architecture.md`、`docs/roadmaps/moonbit-web-framework-roadmap.md`
- Skill Selection Basis: Skill: none（新示例包；依赖写法以 W5 §7 与语料 moon.mod 实证为准）。

## Infrastructure And Config Prereqs

- moon 工具链 PATH；网络可达 mooncakes（依赖拉取）；语料只读。
- `verify` key → 真实命令绑定（包级口径）：

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && cd examples/web/minimal_http && moon check --deny-warn` |
| `moon-test` | `export PATH="$HOME/.moon/bin:$PATH" && cd examples/web/minimal_http && moon test --target native && moon test --target wasm`（执行期修正：`--target all` 因 js/wasm-gc 编译失败非零退出——该两目标为 W2/W5 实证的无服务端目标，按「支持后端全绿 + unsupported 如实登记」口径改为显式支持目标；js/wasm-gc 编译失败原文落盘于 06-minimal-http.md §4） |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs` |

## Test Strategy

- Should have tests — handler 层单元测试（请求进/响应出断言）；后端矩阵以 `moon test --target all` 实测落盘；不做真实端口 e2e（登记为 residual，W11 收口评估是否补）。

## Phase 1 — 示例包与测试

Targets: `examples/web/minimal_http/`（moon.pkg/moon.mod 依赖、src、测试）

- [x] Add: 创建 `examples/web/minimal_http/`：按 W5 §7 路径声明 moonback 依赖；实现 3 条路由（GET /hello → JSON、POST /echo → 原样回显 body、其余 404 JSON）+ logging 中间件（请求方法/路径/耗时 stderr 输出）+ 优雅停机承接（moonback stop_timeout，示例注释说明）。（moonback 坐标 `moonbitlang/moonback@0.10.0`，registry 解析高于语料 0.9.0，API 兼容已实测；另加 trie 参数演示路由 GET /users/:id，对应 W5 §7.1；live smoke：`moon run --target native .` + curl 三路由全过）
- [x] Add: handler 层单元测试：每条路由 ≥2 断言（正常 + 边界/404），middleware 链序断言 ≥1。（moonback `Context` 为 priv 类型、外部无法构造 `Request`，采用语料先例（unstable_logreq wbtest / otelmoonback）的 `@moonback.listen(port=0)` 临时回环端口 + 进程内 core/async http client 驱动，不绑定固定端口——对「不依赖真实端口监听」按此口径落地并登记漂移；另含纯函数 payload builder 直测面）
- [x] Proof: `moon check --deny-warn` exit 0；`moon test --target all` 支持后端全绿 + 不支持后端（预期 js/wasm-gc）按工具实际报错如实登记，不得假勾。（native 115/117 passed（2 unsupported 为仓库既有 examples/basics 用例）+ wasm 116/116 passed；wasm-gc/js 编译失败：moonback 内 `@http.ServerConnection`/`@socket.Addr` undefined，原文已录 06 文档；注意 `moon test` 从包目录运行实为模块级全量（含 examples/basics 等），后端矩阵按 per-target 单独实测落盘）
- [x] Add: http_router wasm 实测探针：优先并入 minimal_http 一个 probe 测试文件（避免 moon 对下划线前缀目录的发现风险；若独立成包则须先实测目录发现行为并记录），声明 http_router 依赖 + `moon check --target wasm`，结果落文档；允许 `moon add` 声明 mooncakes 外部依赖（`moon add moonbitlang/moonback` 或实际坐标）。（偏移：`meguruli/http_router` 未发布 mooncakes（registry "Module not found"，2026-12-24 实测），无法 `moon add`——探针改为 sibling 包 `examples/web/http_router_wasm_probe/`：语料源码逐字 vendored（804 行未改）+ 按实测主旨放开上游 `options(targets: native)` 限制，`moon check --target wasm` exit 0、probe 测试 wasm 通过；超出 owner 路径已登记日志）

Exit Criteria:

- [x] 示例可构建、测试全绿（支持后端），后端矩阵如实落盘。（native ✓ / classic wasm ✓ / wasm-gc ✗ / js ✗，矩阵见 docs/moonbit-guide/08-web-frameworks/06-minimal-http.md §后端矩阵）
- [x] http_router wasm 实测结论落盘（可行/不可行 + 报错原文）。（结论：wasm 可构建 ✅——保守声明判定（W2 §6.4）实测成立；wasm-gc/js 不可构建，根因是 core/async http 服务端类型缺失，报错原文见 06 文档）
- [x] No owner-doc update required（说明文档在 Phase 2）。
- [x] No log entry required（聚合记录在 Phase 2）。

## Phase 2 — 说明文档、索引与验证

Targets: `docs/moonbit-guide/08-web-frameworks/06-minimal-http.md`, `docs/moonbit-guide/08-web-frameworks/00-index.md`, `docs/logs/2026/12-24-web-frameworks.md`

- [x] Add: `06-minimal-http.md`：示例说明（目录结构/依赖写法/运行命令/路由表/后端矩阵/与 W5 §2/§6/§7 裁决对应关系/residual 登记）+ 口径漂移登记一行：roadmap W6 原文「async/http + http_router」「native+js 后端验证」按 W5 §2.1/§6/§7.1 与 W2 §6.9 证据修正（moonback + native/wasm；js 无服务端）。（§7 口径漂移登记 + §1 依赖坐标漂移登记 moonback 0.10.0）
- [x] Add: `00-index.md` W6 行状态 ⏳ 计划中 → ✅ 已交付（交付物描述含实测路径）；日志追加 W6 小节。（`docs/logs/2026/12-24-web-frameworks.md` W6 小节，含 probe-beyond-owner-scope 显式登记）
- [x] Proof: age-docs 三门禁 exit 0；`plan-status --check` receipt integrity PASS。

Exit Criteria:

- [x] 说明文档与实际代码一致（命令可照抄运行）。（运行/验证命令与 live smoke 均按文档命令实测执行）
- [x] age-docs 三门禁 exit 0。
- [x] 日志落 W6 小节。

## Execution

- Executor: w6-executor

## Draft Review Record

- dispatch review #review-20261224-w6-minimal-http-plan-1-2c8e5f90 to w6-reviewer
- 2026-12-24：iteration 1，共识 passes draft review #review-20261224-w6-minimal-http-plan-1-2c8e5f90
  - blocking 0。非 blocking 已吸收：Phase 2 说明文档补 roadmap 原文口径漂移登记；Proof 措辞改「支持后端全绿 + unsupported 如实登记」；探针优先并入 minimal_http probe 文件；允许 moon add 声明外部依赖；probe 超出 owner 路径须在日志显式登记。

## Verification

- pass moon-check 20261224-1300 exit=0 payload=0cba43a375597a0350ae0f2ea95e7f9e242dcfda1b5d6f04659ba5a7a9e8a71d
- pass moon-test 20261224-1300 exit=0 payload=0cba43a375597a0350ae0f2ea95e7f9e242dcfda1b5d6f04659ba5a7a9e8a71d
- pass age-docs 20261224-1300 exit=0 payload=0cba43a375597a0350ae0f2ea95e7f9e242dcfda1b5d6f04659ba5a7a9e8a71d
- payload 0cba43a375597a0350ae0f2ea95e7f9e242dcfda1b5d6f04659ba5a7a9e8a71d base=5264eb0620acdb096a7687df35d6de4c4f76f152 paths=["docs/logs/2026/12-24-web-frameworks.md","docs/moonbit-guide/08-web-frameworks/00-index.md","docs/moonbit-guide/08-web-frameworks/06-minimal-http.md","docs/plans/web-frameworks/2026-12-24-1300-w6-minimal-http-plan.md","docs/roadmaps/moonbit-web-framework-roadmap.md","examples/web/http_router_wasm_probe/http_router.mbt","examples/web/http_router_wasm_probe/moon.pkg","examples/web/http_router_wasm_probe/probe_wbtest.mbt","examples/web/minimal_http/app.mbt","examples/web/minimal_http/app_wbtest.mbt","examples/web/minimal_http/main.mbt","examples/web/minimal_http/moon.pkg","moon.mod"]

## Closure

- dispatch audit #audit-20261224-w6-minimal-http-plan-1-7d3a1b26 to w6-auditor
- accepted #audit-20261224-w6-minimal-http-plan-1-7d3a1b26 payload=0cba43a375597a0350ae0f2ea95e7f9e242dcfda1b5d6f04659ba5a7a9e8a71d ownership=whole-files
  - 结论：行为级复验通过（审计者自跑 check/test/run + curl 冒烟，全部断言与代码吻合，无桩测试）；vendored http_router 与语料逐字节一致（804 行）且偏差如实登记；moon.mod 仅 moonback@0.10.0 依赖（版本漂移已登记）；payload 复算匹配；ownership 全文件（pkg.generated.mbti 为 gitignore 产物不入集）。非 blocking：§3 行号引用落注释块（化妆性）、garbled 候选全为既有文件。

## Deferred But Adjudicated
