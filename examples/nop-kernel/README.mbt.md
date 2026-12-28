# nop-kernel-example — 内核竖切片样例（M5-WI25）

内核运行时家族的单样例集成：**nop-boot 自身 `startup_sequence`**（不另造平行
boot）驱动 config → ioc registry → plugins → app 全链，附 nop-serialization
（json 值域）与 nop-xdefs（schema 校验）两路冒烟——全链在单一样例内可运行可断言。

## 模块形态（standalone）

本目录是**独立嵌套 moon module**（`entropy-cloud/nop-kernel-example`），
**不入根 moon.work**——根 `moon` 命令跳过它（与 examples/registry、
examples/audit_probes 同形隔离），全树四后端测试计数零变化；验证走成员级门禁，
在本目录执行：

```bash
export PATH="$HOME/.moon/bin:$PATH"
cd examples/nop-kernel
moon check --deny-warn && moon test --target all
```

依赖解析：entropy-cloud 各 module 尚未发布到 mooncakes registry，故本模块自带
嵌套 `moon.work`，以 up-tree 相对路径把兄弟 module（core/config/ioc/plugin/
serialization/state-machine/validate/xdefs/boot）列为本地 member——工作区构建
忽略 `@version` 用本地源码（§4.3 先例）；根 moon.work 零触碰。

## 组装叙事（config → registry → plugins → app）

- **① config**：serialization 冒烟——JSON 文本（`demo_json_text`）经
  nop-serialization json 面解析为 `@value.Value`，逐字段抽取为 nop-config
  `ConfigValue`，喂入 nop-boot `AppConfig.config_vars`；AppConfig 再经
  nop-config source 面组 **composite（先 profile 源、后 boot 静态源——先列者胜）**，
  profile 源承载 `%prod.` 前缀键（ProfileConfigSource 解析）。
- **② registry**：静态 `BeanMeta` 集（userService 无依赖；orderService 依赖
  userService）经 nop-ioc `BeanRegistry::assemble` 拓扑装配；显式 `Initializer`
  列表按 nop-boot 优先级常量序 CONFIG(2840) < VFS(2850) < IOC(4900) 执行
  （声明序故意乱序，`sort_initializers` 纠正——执行序可观测断言）。
- **③ plugins**：两个 `PluginActivation`——greeter 门控满足（六态机
  `run_lifecycle` 全生命周期，终态 UNLOADED）；auditor 门控不满足（no-op
  停留 LOADED，非 FAILED）。
- **④ app**：`App` 组装 struct 落定；`BootPhase` 严格偏序
  `[PhaseConfig, PhaseRegistry, PhasePlugins, PhaseApp]` 即 app-ready 断言面。

测试断言族（`src/kernel/kernel_test.mbt`，8 测）：启动序列偏序、initializer
执行序、bean 按名 lookup + 属性读回、**未知 bean 失败路径**（UnknownBean 显式
冒出）、插件终态两向、composite/profile/config_vars 配置链、banner gate、
serialization 与 xdefs 冒烟直断言。

## 换范式声明

- ServiceLoader 发现 → **显式 initializer 列表**（范式换形，沿 nop-boot 钉值）。
- 注解扫描/类路径发现 → **显式 BeanMeta 构造**（范式消灭）。
- 插件激活 → **六态机 `run_lifecycle` 驱动**，非上游 CoreInitialization 阶段
  模型（不暗示上游 plugins 为 registry 后兄弟阶段）。
- xdefs 冒烟 check setup faces（RefSchemaRegistry/RefIndex/condition_eval/
  StdDomainRegistry）= **注入契约 stub**——外部 schema 装载与引用索引归宿主。

## 冒烟

- **serialization**：JSON 文本 → Value → 字段抽取 → AppConfig（+ 直断言测试）。
- **xdefs**：最小业务 schema（parse_definition）→ compile（注入
  RefSchemaRegistry stub）→ validate_instance（注入 string/int/bool 三域
  StdDomainRegistry + RefIndex stub + condition_eval）——合法实例 0 违例、
  非法实例 1 违例（点分路径 `order.amount`）。

- **脆性声明（WI29 审核 F-5）**：嵌套 moon.work 以 `../../modules/` up-tree 路径列成员——modules/ 目录改名/移动会静默破坏解析；CI 当前仅跑根 workspace，本样例成员级门禁由交付 WI 手动跑覆盖（224×4）。后续自动化覆盖候选见 ISS-0048。
