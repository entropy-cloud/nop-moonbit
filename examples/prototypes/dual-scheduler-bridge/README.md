# dual-scheduler-bridge — WI19 进程隔离原型

> Source: `docs/roadmaps/nop-data-service-roadmap.md` WI19; Owner:
> `docs/moonbit-guide/08-web-frameworks/11-closeout.md` §2/§4
> Related: [../../../docs/analysis/2026-12-28-dual-scheduler-upstream-tracking.md](../../../docs/analysis/2026-12-28-dual-scheduler-upstream-tracking.md)（上游调度器统一跟踪记录）
> Status: ✅ 已交付（offline face 四后端全绿；live skeleton NOP_DUAL_LIVE=1 门，缺省 skip）

## 1. 定位与 W5 修订裁决

W5 §6 的「整栈 native/classic wasm」矩阵中 **moonback + postgres 同进程组合不成立**（W8 §3 双向嵌套对称 SIGABRT 实测；closeout §4 表第 1 行维持显式否决）。二选一：

- (a) 等 postgres.mbt 迁 core/async（上游单调度器化）；
- (b) **进程外隔离**（standalone async 侧独立进程，经 IPC/HTTP 桥接）——本原型即 (b) 的 offline 骨架。

本模块为 **standalone 嵌套 moon module**（`examples/nop-service` 先例），不在根 `moon.work` member 表内；根树级验证命令不感知本模块，tree 测试计数不变。

## 2. 两进程拓扑（目标形态 vs 本原型覆盖面）

```
┌─ web 进程（core/async 侧）────────────────┐      ┌─ db 进程（standalone async 侧）───────────┐
│ moonback HTTP face（对外路由/中间件）      │      │ postgres.mbt 0.1.4 + pgpool（真库）       │
│ WebBridge：op allowlist 注册表            │      │ DbBridge：op → handler 派发注册表          │
│ build_request：{"v":1,"id","op","payload"}│ ───► │ serve：decode → dispatch → encode          │
│ consume_response：ok / error 透传解帧      │ ◄─── │ Success(result) / Failure({code,message})  │
└───────────────────────────────────────────┘ HTTP └───────────────────────────────────────────┘
   bridge 协议面 = src/protocol/（两侧共用，纯 JSON 编解码，零 I/O）
   sim = src/sim/（同进程双 worker 仿真：wire 即帧文本，证明协议往返与错误透传）
   live = src/live/（NOP_DUAL_LIVE=1 门的注册面骨架；进程 spawn + HTTP IPC = host 职责，tracked-open）
```

覆盖边界：**本原型交付协议面 + 仿真 + 注册骨架**。真实进程 spawn、HTTP listener/client、DB 进程内 postgres handler 挂接均为 host 侧后续工作（见跟踪记录 §4）。

## 3. 布局与验证命令

| 包 | 内容 | 四后端 |
| --- | --- | --- |
| `src/protocol/` | 纯桥协议面：`BridgeRequest`/`BridgeResponse`/`BridgeError` JSON 编解码 + fail-closed 错误构造子 | ✅ js/wasm/wasm-gc/native |
| `src/sim/` | 双 worker 仿真：`DbWorker`（op 注册表）+ `WebStub`（encode→wire→decode），往返/错误透传/未注册 op/handler raise/坏帧全部有测试 | ✅ 同上 |
| `src/live/` | 骨架：`NOP_DUAL_LIVE` 门 + `WebBridge`（allowlist）/`DbBridge`（派发表）注册面 | native+wasm |

```bash
cd examples/prototypes/dual-scheduler-bridge
moon check --deny-warn
moon check --deny-warn --target all
moon fmt --check
moon test --target all        # offline face uniform green; live gated 测试缺省 skip（门关时零 socket）
moon info                     # 无 diff
```

## 4. 三条重开/关闭条件（承袭 closeout §4 表第 1 行，逐字）

| # | 残留 | 处置裁决 | 重开条件 |
| --- | --- | --- | --- |
| 1 | **W8 dual-scheduler 互斥**：moonback（core/async）+ postgres.mbt（standalone async）同进程不可行；moonback HTTP 绑定与 pool-TypedKey pool 实例接入 deferred | 维持 W8 §3 显式否决（本轮复核无新证据，不重开） | 满足其一：① postgres.mbt/pgpool 迁 core/async（上游单调度器化）；② 上游提供官方跨调度器桥正式 API；③ MoonBit 提供可用 OS 线程隔离 + 显式通道移交且 postgres 官方认可该宿主形态（[U]，未实测） |

当前状态逐条核对见跟踪记录 §3。

## 5. 上游调度器统一跟踪（要点，全文见跟踪记录）

- 本地只读探针（2026-12-28）：本仓 vendored 快照 `.mooncakes/moonbitlang/async`（0.22.5 standalone）与 `.mooncakes/moonbit-community/postgres`（0.1.4，依赖 `moonbitlang/async@0.22.5`，`client/`/`pgpool/` 零 `core/async` import）→ **快照仍为 standalone-async 绑定**。
- `~/app`、`/Volumes/data2/app` 下无 moonbit-community/postgres 独立 checkout；上游 GitHub 仓实时状态 offline 不可验证 → **tracked-open**。
