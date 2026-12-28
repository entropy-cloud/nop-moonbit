# dual-scheduler 上游统一跟踪记录（WI19）

> Date: 2026-12-28
> Source: `docs/roadmaps/nop-data-service-roadmap.md` WI19; Owner:
> `docs/moonbit-guide/08-web-frameworks/08-fullstack-notes.md` §3（裁决权威原文）+
> `docs/moonbit-guide/08-web-frameworks/11-closeout.md` §4 表第 1 行
> Related: `examples/prototypes/dual-scheduler-bridge/`（进程隔离原型交付物，README §4 逐字承袭本表）
> 方法纪律：本记录为跟踪台账，不重做裁决取证；上游状态仅限 **本地只读探针**（本工作项约束），凡 offline 不可验证项显式标注 **[U] tracked-open**，不得以推测替代实跑。

## 1. 裁决基线（承袭，不重开）

W8 §3 Decision（权威原文）：moonback 绑 core/async，postgres.mbt 绑 standalone async——同进程装配不可行（双向嵌套对称 SIGABRT 实测 + 两套调度器/事件循环源码级根因）。closeout §4 表第 1 行维持显式否决：「本轮复核无新证据，不重开」。WI19 在互斥期间交付进程隔离原型（HTTP 进程 + DB 进程经 IPC/HTTP 桥接），并跟踪三条重开/关闭条件的上游统一进展。

## 2. 上游当前状态（本地只读探针，2026-12-28）

| 探针对象 | 位置（本仓只读快照） | 观测 | 结论 |
| --- | --- | --- | --- |
| moonbit-community/postgres | `.mooncakes/moonbit-community/postgres/`（经 examples/nop-service vendored，0.1.4） | `moon.mod` 依赖 `moonbitlang/async@0.22.5`；`client/`、`pgpool/` 源码 grep `core/async` **0 命中**；`TODO.md` 无 scheduler/core 迁移条目 | 快照仍 **standalone-async 绑定**，未见迁移迹象 |
| moonbitlang/async | `.mooncakes/moonbitlang/async/`（0.22.5 standalone） | 独立 module（`moonbitlang/async@0.22.5`），非 core 内嵌包 | standalone async 面仍在，两调度器并存形态未变 |
| moonbitlang/moonback | `.mooncakes/moonbitlang/moonback/`（0.10.0） | 独立 module，无 core/async 化迁移痕迹（vendored 快照） | web 侧仍 core/async 面（closeout §1 表） |
| postgres 独立 checkout | `~/app`、`/Volumes/data2/app`（find maxdepth 2，含 `*postgres*`/`*moonback*`） | **0 命中**（无 moonbit-community 独立克隆） | 无上游仓头指针可核 → 上游 GitHub 实时状态 **[U] tracked-open**（offline 不可验证） |

可复核命令（下一次跟踪直接重跑）：

```bash
grep -n "async" examples/nop-service/.mooncakes/moonbit-community/postgres/moon.mod
grep -rn "core/async" examples/nop-service/.mooncakes/moonbit-community/postgres/client \
  examples/nop-service/.mooncakes/moonbit-community/postgres/pgpool --include='*.mbt'
find ~/app /Volumes/data2/app -maxdepth 2 \( -iname '*postgres*' -o -iname '*moonback*' \)
```

## 3. 三条重开条件状态（承袭 closeout §4 第 1 行，逐字 + 当前状态）

| # | 重开条件（逐字） | 当前状态（2026-12-28） |
| --- | --- | --- |
| ① | postgres.mbt/pgpool 迁 core/async（上游单调度器化） | **未触发**。本地 vendored 快照仍 standalone（§2 行 1）；上游实时状态 [U] tracked-open |
| ② | 上游提供官方跨调度器桥正式 API | **未触发**。快照与仓内语料均无此类 API 痕迹；上游实时状态 [U] tracked-open |
| ③ | MoonBit 提供可用 OS 线程隔离 + 显式通道移交且 postgres 官方认可该宿主形态（[U]，未实测） | **未触发**（承袭原 [U] 标记；本工作项 offline 约束下不实测） |

三条均未满足 → 互斥维持，WI19 按 (b) 进程外隔离交付原型；「moonback HTTP 绑定与 pool-TypedKey pool 实例接入」仍 deferred（closeout §4 第 1 行）。

## 4. 本原型覆盖面与 tracked-open 残留

已交付（`examples/prototypes/dual-scheduler-bridge/`，四后端 offline 全绿）：桥协议 JSON 面、双 worker 仿真（往返 + 错误透传 + fail-closed）、NOP_DUAL_LIVE=1 门的注册面骨架。

tracked-open（host 侧，重开/落地条件不变）：

1. 真实进程 spawn + HTTP IPC harness（NOP_DUAL_LIVE=1 门内的 host-driven 两进程实跑）；
2. db 进程内 postgres.mbt/pgpool handler 挂接（W7 §9 pool-TypedKey 装配机制面就绪，待单调度器化或隔离形态定稿后复用）；
3. 上游实时状态核验（任一具备网络的环境重跑 §2 可复核命令 + 上游 GitHub 头指针比对）。

## 5. 复查指针

- 重开判定一律回 `docs/moonbit-guide/08-web-frameworks/08-fullstack-notes.md` §3（权威原文）与 `11-closeout.md` §4 表第 1 行，不在本记录另立标准。
- 下次跟踪：重跑 §2 命令；若 ①②③ 任一转正，按 roadmap 流程重开（roadmap 勾选属 lead）。
