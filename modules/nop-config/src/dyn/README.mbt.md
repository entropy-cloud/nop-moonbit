# dyn — `DynamicConfigSource` + 变更订阅/应用（ConfigChangeApplier 语义）

`entropy-cloud/nop-config/dyn` 是 nop 平台 MoonBit 移植的动态配置与热更新变更面。

## 上游契约来源（path@commit 钉定，ISS-0045）

- 探针锚：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-core-framework/nop-config/src/main/java/io/nop/config/` 逐文件：
- `source/DynamicConfigSource.java`（setConfigVars → triggerOnChange + CopyOnWriteArrayList 监听者表 + setOnClose）
- `impl/ConfigChangeApplier.java`（shouldUpdate/active AtomicBoolean + requestUpdate CAS 置位 → executor.execute(applyChange) + applyChange 先清位再跑 handler + activate 置位即 requestUpdate）
- `impl/ChangeSubscription.java` / `impl/ChangeSubscriptions.java`（simple/pattern 分流 `isSimple = indexOf('*') < 0` + trigger LinkedHashSet 注册序契约 + matchSimplePattern）
- `impl/DefaultConfigProvider.java`（applyChange：新旧快照 diff → Map<name, oldValue>，新增键旧值 null、删除键旧值入集，removed included → subscriptions.trigger）

## 职责（Draft Review 绑定约束③落点）

- **DynamicConfigSource**：`set_config_vars` 整体替换快照 → `trigger_on_change` 顺序触发（不变集合只整体替换）。
- **dirty-flag 合并（约束③①）**：`ConfigChangeApplier`——request_update 在 active 且置位成功（false→true）时经注入 `ChangeExecutor` 排程 apply_change；apply_change **先清位再跑 handler**（清位后新 request_update 可再排程 = 合并窗口）；activate 置 active 并立即 request_update（上游实态）；deactivate 后已排程的 apply_change 清位但不跑 handler（上游实态）。多次 requestUpdate → executor 单次排程。
- **变更集（约束③②）**：`diff_config_values` = 新旧快照 diff 的 `Map<name, oldValue>`——更新键放旧值、删除键放旧值（removed included）、新增键旧值 = VNull（上游 Java null 投影）、值相等判定走 `value_eq`。
- **pattern 订阅（约束③③）**：`ChangeSubscriptions`——无 `'*'` = simple 精确名直查；含 `'*'` = pattern 订阅（变更键集任一命中即触发；matchSimplePattern 首段锚开头/末段锚结尾/中段按序投影）；触发顺序 = 订阅登记序（上游 LinkedHashSet 注册序契约 pin3 投影）。
- **ConfigProvider**：上游 DefaultConfigProvider 变更面投影——持源快照 + 订阅表，apply_change = diff → 快照整体替换 → trigger；`wire_change_applier` = applier + provider 全链路接线。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| setConfigVars→triggerOnChange | CopyOnWriteArrayList 顺序 run | 顺序 Array 回调 | 单线程面保真；并发容器 = 宿主面 |
| requestUpdate CAS | AtomicBoolean compareAndSet | 布尔 cell 置位 | 单线程语义保真；原子性 = 宿主并发面 |
| executor 排程 | IConfigExecutor 线程池 | 注入 ChangeExecutor + InlineExecutor 缺省 | 契约保真；线程池 = 宿主面 |
| 变更集 payload | Map<name, oldValue> 含 removed | 同语义（新增键 VNull） | 保真（约束③②） |
| pattern 匹配 | StringHelper.matchSimplePattern | '*' 分段投影（开头/结尾锚定 + 中段按序） | 保真（`?` 单字符通配未落 = 不在语料） |
| 跨订阅监听器去重 | LinkedHashSet（函数身份） | 每登记位各触发一次（MoonBit 函数值无身份比较） | 降级声明 |
| 反订阅移除 | removeListener(listener) 精确移除 | 移除该订阅最近登记位（函数身份不可比近似） | 降级声明 |
| 单监听器异常隔离/慢监听器计时 | try/catch + nanoTime WARN | 回调不 raise，观测 = 宿主日志面 | 降级声明 |
| 源 close | AutoCloseable | 显式 close 契约 | 保真（最小面） |
