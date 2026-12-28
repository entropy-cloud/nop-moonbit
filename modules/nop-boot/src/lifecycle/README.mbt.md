# nop-boot/lifecycle

启动/停机阶段化编排（startup：config init → registry assemble → plugins activate →
app ready；shutdown：真逆序 LIFO disposer 栈）+ 启动信息面文本投影（对齐上游
StartupInfoLogger 职责：Starting/Started + elapsed）。

- 上游探针（path@commit，ISS-0045）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
  - `nop-core-framework/nop-boot/src/main/java/io/nop/boot/StartupInfoLogger.java`（getStartingMessage / getStartedMessage=(end-begin)/1000.0 秒 文本逐字前缀）
  - `nop-core-framework/nop-boot/src/main/java/io/nop/boot/NopApplication.java`（序列①-⑧）
  - `nop-kernel/nop-core/src/main/java/io/nop/core/initialize/CoreInitialization.java`（destroy = reverseList 逐 initializer；destroy 失败仅记日志继续；initialize 失败 → destroy() → rethrow）
- INV-L1~L5 见 `lifecycle.mbt` 头注；测试矩阵：启动阶段严格顺序、shutdown 真逆序 LIFO、
  启动中途失败部分回退 + initialize-fail 投影 + rethrow、disposer 抛错不阻断后续回退、
  starting/started 文本 + elapsed 毫秒/秒、failed_at/disposer 栈面。
- 投影声明：时钟（CoreMetrics.currentTimeMillis）→ begin/end Int 毫秒注入；JVM
  runtime/pid/uptime/classpath/env 信息面 = 宿主环境（降级，module README 表）；
  disposer 栈为单线程顺序投影（原子性 = 宿主并发面）。
