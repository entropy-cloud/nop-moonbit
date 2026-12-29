# nop-task

`entropy-cloud/nop-task` 是 nop 平台 MoonBit 移植的任务编排纯逻辑 core
module（图模式步骤 DAG + 状态机 + 条件路由投影）：图模式 DAG 闭面
（enter/exit/steps + 每步骤 wait 三通道边 + next/next_on_error 无条件名称
引用）、fail-fast 构建期校验（重复名/缺 enter-exit/未知引用/环检测
`_start` 虚源/enter∩wait 双调度）、确定性拓扑序（声明优先）、三通道就绪
集推进（success/error/complete 分别计）、路由步骤投影（choose decider→
String 键→case 表 + default；if 条件；selector 顺序尝试异常忽略前进）、
任务态 8 值 + 步骤态 9 值（含 EXECUTED=35）enum + 迁移守卫（终态不可回迁
skipTerminalOverwrite）、注入 TaskRunner 执行驱动（enterSteps 初始就绪、
exitSteps 全完成即图完成）。零持久化、零调度线程、零分布式队列、零
XML/xdef 解析。

## 契约来源（上游只读探针锚，path@commit 钉定，ISS-0045）

- 锚：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
  下 `nop-task/`（9 Maven 子模块、312 java 文件；评审实测清点：
  nop-task-core 226 / ext 41 / dao 17 / api 12 / service 9 / app 3 /
  web 2 / codegen 1 / queue 1）。pin `5b0e96c` 为上游 HEAD `2d1848fd`
  祖先（`git merge-base --is-ancestor` OK，ISS-0045 形）。
- 逐文件核实（plan Closed Adjudication (a)–(f) 逐文件引用）：
  - `nop-task-core/.../model/_gen/_GraphTaskStepModel.java`——图模式闭面
    字段 `enterSteps`/`exitSteps`/`type` + 继承 TaskStepsModel 的 `steps`。
  - `model/_gen/_TaskStepModel.java`——每步骤 `waitSteps`/`waitErrorSteps`/
    `next`/`nextOnError`；`step/GraphTaskStep.java:54-70` 运行时增
    `waitCompleteSteps`——**边是无条件名称引用，无 edge-condition 字段**。
  - `builder/GraphStepAnalyzer.java`——重复名（ERR_TASK_DUPLICATE_STEP_IN_
    GRAPH）/缺 enter/exit/未知引用/**环检测** `dag.containsLoop()`
    （ERR_TASK_GRAPH_STEP_CONTAINS_LOOP，复用 nop-core-framework `Dag`，
    START_NAME=`_start` 虚源）/enter∩wait（ERR_TASK_GRAPH_ENTER_WAIT_
    OVERLAP）全部构建期硬失败。
  - `step/GraphTaskStep.java`——运行期就绪推进：initFutures/stepFutures
    map，wait 集全部到达（成功/错误/完成三通道分别计）后并发启动；
    enterSteps 即初始就绪集，exitSteps 全部完成即图完成。
  - `step/ChooseTaskStep.java`——`decider : IEvalAction` 求值经
    `ConvertHelper` 转 String 键入 `caseSteps Map<String, ...>`（case 模型
    `model/TaskChooseCaseModel.java`：`match`/`to`），未命中走
    `defaultStep`；`step/IfTaskStep.java` 条件为 IEvalAction；
    `step/SelectorTaskStep.java` 顺序尝试、异常忽略前进。
  - `core/_NopTaskCoreConstants.java:54-89`——任务态 8 int 常量
    CREATED=0/SUSPENDED=10/WAITING=20/ACTIVATED=30/COMPLETED=40/EXPIRED=50/
    FAILED=60/KILLED=70；:9-49 步骤态 9 值含 EXECUTED=35。
  - `TaskConstants.java:111`——`TASK_STATUS_TIMEOUT = TASK_STATUS_EXPIRED`：
    **TIMEOUT 不是独立状态，是 EXPIRED 的别名**。
  - `impl/TaskImpl.java:304-338`——终态覆写跳过 `skipTerminalOverwrite`：
    终态不可回迁守卫。
  - xdef：`nop-kernel/nop-xdefs/.../task/task.xdef`（解析面=宿主，本
    module 不消费）。

## 包布局（`source = "src"`）

- `src/dag/`（包 id `entropy-cloud/nop-task/dag`）：GraphTaskStepModel/
  GraphStepDef 最小结构面、validate_graph fail-fast 五守卫、detect_loop
  （`_start` 虚源 Kahn）、topo_order（确定性声明优先）、ready_set（三通道
  wait 到达判定）、choose/if/selector 路由投影（INV-D1）。
- `src/exec/`（包 id `entropy-cloud/nop-task/exec`）：TaskStatus 8 值 +
  StepStatus 9 值 enum（TIMEOUT=EXPIRED 别名注释钉定）、transition 纯函数
  双守卫（终态不可回迁 + 非法动作拒绝）、TaskRunner 注入驱动（enterSteps
  初始就绪、三通道推进、next/next_on_error 无条件传播、exitSteps 完成即
  图完成；choose/if/selector 条件经 nop-xlang eval 求值）（INV-E1）。

依赖（闭裁决 (e)）：`entropy-cloud/nop-core`（`value` 包 Value 域——
workspace 前置）+ `entropy-cloud/nop-xlang`（choose decider / if 条件
IEvalAction 经 `eval(Expr, Env)` 求值，真实消费）。**nop-state-machine
不复用**——已交付面为 fin-voucher 专用 StateTable/PermissionTable/
PredicateRegistry（`modules/nop-state-machine/src/pkg.generated.mbti`），
与 task 的 int 常量态 + wait 满足推进无同构；上游 pom 实证 nop-task-core
仅依赖 nop-xlang + nop-ioc，不依赖 nop-state-machine；task 自建状态
enum + transition 守卫。

## 关键纠正（相对 Evidence 草图，以源码为准）

- **图边无条件**：上游图边是 wait/next 名称引用，**无 edge-condition
  字段**——条件路由不在图边上而在分支步骤（choose/if/selector），见闭裁决
  (c)；本 module 据此落路由步骤投影，不做「图边条件谓词」。
- **TIMEOUT=EXPIRED 别名**：`TaskConstants.java:111`——8 值 enum 折叠
  TIMEOUT 进 EXPIRED，别名以 `task_timeout_alias()` + 测试钉定。
- **调度器线程/持久化/分布式队列/REST/xdef 解析/retry-throttle 装饰器
  运行时 = 宿主**（闭裁决 (f)，与 Non-Goals 一致）。

## 降级表（相对上游的投影边界）

| 上游能力 | 落地面 | 归属 |
| --- | --- | --- |
| 调度器后台线程/线程池（CompletableFuture 并发） | `ready_set` 纯判定 + 注入驱动顺序驱动 | 宿主 |
| 任务持久化账本（nop-task-dao/orm） | 无状态内存驱动 | 宿主 |
| 分布式协调/队列（nop-task-queue） | 不投影 | 宿主 |
| REST/治理界面（nop-task-web/service/app） | 不投影 | 宿主 |
| XML/xdef 解析与 codegen（task.xdef） | 直接构造模型 struct | 宿主或后续 WI |
| retry/throttle/rateLimit 装饰器运行时（RetryTaskStepWrapper） | 不投影（纯策略面可后续 WI 携带） | 宿主 |

## WI3 增补面（fork/fork-n/parallel + 步骤包装，2026-12-29）

- `src/exec/fork.mbt`（INV-F1~F7，上游锚 `step/{AbstractForkTaskStep,ForkTaskStep,ForkNTaskStep,ParallelTaskStep,TimeoutTaskStepWrapper,RateLimitTaskStepWrapper,ThrottleTaskStepWrapper,TryTaskStepWrapper}.java` + `AsyncJoinType.java`）：fork/parallel 聚合核心（join 四值闭集 anySuccess/anyFailure/allComplete/allSuccess；挂起传播；提前返回未完成分支补取消占位；fork 键 1..n、parallel 键 stepName）、forkN count 运行期上界守卫（CFG_TASK_STEP_MAX_FORK_COUNT 默认 1000，count<=0 空 fork no-op）、超时/限流/节流/try 四包装投影（真实调度/时钟/限流器/信号量 = 注入闭包，并发属宿主）。
- 测试：`src/exec/fork_wbtest.mbt`（12 块）。
