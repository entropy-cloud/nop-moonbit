# 反射元数据规范与预处理代码生成（reflect-metadata spec + codegen）

> 影响面：表达式引擎动态绑定、IoC bean registry、xmeta 静态投影、序列化属性面 · 状态：方案（设计基线，独立评审收敛 + pub-only 裁决）
> 上位依据：`docs/moonbit-guide/07-porting-difficulties/nop-platform/02-no-reflection.md`（WI7，候选 C 的落地规范）；语言构造依据：`docs/architecture/moonbit-dev-guide.md`、`docs/moonbit-guide/02-language/generics-traits-visibility.md`、`docs/moonbit-guide/03-engineering/packages-and-build.md`（`.mbti` 能力边界）
> 消费方：WI8 `Value` 值模型、WI11/WI16 表达式前端、`examples/prototypes/enum_vm/`、IoC 装配（WI7 推荐方案的 registry 面）

## 1. 目标与定位

MoonBit 无运行时反射（WI7 结论），动态面只能走「显式登记」。本规范把「显式登记」本身标准化为一个**声明式元数据文件 + 构建前代码生成**的两段式管线，回答三类需求：

1. **import 类调用**：表达式引擎要调用的宿主函数/内置函数，由元数据文件登记，生成函数注册表装配代码。
2. **scope 对象方法调用**：外部 scope 传入对象的属性/方法访问，由元数据文件声明「暴露面」，生成 `BeanOps` trait impl + 方法闭包注册项（路 B「类型标签 + 方法注册表」的机械化）。
3. **一次生成、多用途复用**：同一份元数据驱动四类产物——(a) `BeanOps` impl（生成包内本地 newtype 包装 + `pub impl` + `&BeanOps` 注册，属性按名读写，INV-4）；(b) meta 表（`PropMeta`/方法/注解元数据，INV-5/6）；(c) 表达式引擎绑定（`Value` 包装 + `VFun` 方法闭包 + 成员访问注册项）；(d) IoC `BeanRegistry` 装配函数（INV-1/2/3）。

GraalVM 对应关系：GraalVM native-image 用 `reflect-config.json` 登记运行期可达的反射类（closed-world opt-in）；本规范是它的**编译期对偶且同为 opt-in**——登记的不是「允许反射的类」，而是「允许被动态访问的成员面」，登记即生成，登记面之外的成员在表达式引擎里**编译期/装载期双重不可见**（安全边界由构造保证）。

### 1.1 候选方案与取舍（含否决理由）

| 候选 | 思路 | 否决理由 |
| --- | --- | --- |
| S1 源码扫描生成（扫 `.mbt` struct 定义自动全量产出） | 生成器解析源码、默认暴露全部成员 | **否决**：登记面退化为「实现即暴露」，丧失 delta/粒度控制这一核心需求；扫源码复制编译器前端的职责，类型/泛型/可见性解析的维护成本不可控；且无法表达「故意不暴露」的成员（closed-world 语义消失）。本规范改为**声明式登记 + 声明校验**：登记是契约，源码解析只用于**校验**登记条目真实存在（§5），不是暴露面来源。 |
| S2 opt-out 默认面（全暴露 + delta 关闭） | bean/序列化面业界常见 opt-out | **否决**：与 GraalVM closed-world 对偶定位冲突——默认暴露把「动态可达面」变成「全部实现面」，安全边界（§1）失去构造保证；opt-out 清单会随实现增长而漂移，与 INV-R2「规范是唯一事实源」相悖。 |
| S3 以 xmeta 数据驱动解释为主 | 一切动态访问走 `Value`/`IObjMeta` 解释路线 | **否决（静态类型面）**：违反 WI7 INV-4——热路径（ORM 实体、序列化循环）退化为字符串查 Map + 装箱解释。xmeta 数据驱动保留给用户自定义运行期模型（INV-7），与本规范**分工不重叠**（WI7 §4 两路线分界线），非候选而是并行路线。 |
| S4 derive 宏（`#derive(Reflect)` 编译期产出） | 产物形状同本规范，产出手段换成宏 | **否决**：自定义 trait 不可 `#derive`——实测报 `[4077] Don't know how to derive trait BeanOps for type S`（PB5b）。产出手段锁定为外部生成器（INV-R6）。 |
| S5 trait object 开放扩展（`&BeanOps`） | 第三方类型不经生成直接注册 | **保留为扩展模式（非本规范范围）**：登记面内的类型走生成路线；插件式扩展走 trait object（WI7 R-2）——`&BeanOps` 形状已实测可行（PB2b/PB1b 四后端通过），性能验证与边界划定归 WI37。 |

**结论**：声明式 opt-in 登记面（S1/S2 否决）+ 外部生成器（S4 否决后唯一产出手段）+ 与 xmeta 解释路线分工（S3 并行）+ trait object 作开放扩展口（S5 范围外），即本规范。

## 2. 约束与不变量

1. **INV-R1 承接 WI7 全部不变量**：INV-1（缺名报错）、INV-2（按类型查找消歧）、INV-3（装配序=依赖序）、INV-4（热路径直取字段）、INV-5（注解信息保留）、INV-6（注解按类型可判定）、INV-7（用户自定义模型走数据驱动解释路线，本规范只服务静态已知类型）、INV-8（AOP=显式包装）。
2. **INV-R2 规范是唯一事实源**：成员暴露面只在元数据文件声明一次；生成代码不得手改（文件头带 `// generated from <spec path> -- do not edit`）；手改需求一律回写元数据文件。
3. **INV-R3 生成物可复验**：CI 用生成器输出的**文件清单**做双向漂移校验——清单中每个文件存在且 `git diff --exit-code -- <paths>` 为空，且仓库中不存在清单外的 `gen_reflect.mbt`（防「生成文件被删」「规范在、生成文件从未入库」「残留旧生成文件」三类漂移；`git pathspec` 用显式 `--` 传路径列表，不用 shell glob）。
4. **INV-R4 登记面 pub-only（单一校验通道）**：反射登记面**只允许 `pub` 成员**——动态访问语义上等价跨包调用，priv 成员本就不应对外暴露（pub-only 裁决，见审计记录）。校验统一用 `moon info` 产出的 `.mbti`（pub 接口摘要，含字段 `mut` 与否、`pub fn T::name` 签名与 `raise`、可见性 `pub`/`pub(all)` 之分）：登记条目引用 priv/不存在成员、签名/arity 不符、`access: write` 落在非 `mut` 字段上，一律生成失败并报出条目路径（fail-fast）。两条生成期校验同通道执行：`constructor` 登记要求目标类型为 `pub(all)`——跨包 struct 字面量构造只读 `pub` 类型报 `[4036] Cannot create values of the read-only type`（PB4d 实测，`.mbti` 可区分 `pub`/`pub(all)` 故可静态校验）；`BeanOps` trait 定义为 `pub(open)`——`pub trait` 是只读 sealed，其他包无法实现（PB2a 实测 `[4145] … because it is readonly`）。A-1 负例必须含 priv 成员条目（验证 pub-only 拒绝路径）。
5. **INV-R5 delta 可叠加且可追溯**：delta 只含增量条目，按**显式 `after:` 链**定序（唯一排序机制；`after` 引用不存在文件或成环 → 生成失败）；合并代数为**键路径级整体替换**——delta 中某 `type.member` 条目整体替换基线同键条目（不继承未提及键），`type.reflect` 与成员条目是不同键、互不影响；`access: none` 在生成期生效，被关闭成员不生成任何代码。
6. **INV-R6 生成器为外部程序**：自定义 derive 宏已实测不可行（§1.1 S4 否决，PB5b `[4077]`），生成器是构建期独立的外部程序，规范与产物形状不变。
7. **INV-R7 粒度优先级唯一**：成员级 `access` > 类型级 `reflect` > `depth` 投影——`depth` 超层的嵌套成员一律降为 `read`（即使其类型声明了 `write`）；嵌套类型自身 `reflect: none` 时该嵌套不展开（`none` 不可被 `depth` 穿透）；类型环一律生成失败（不做隐式截断），环内类型必须由登记者显式选边（登记到某层为止）。

## 3. 元数据规范

### 3.1 文件布局与叠加

```
reflect/
  <module>.reflect.yaml          # 基线：该模块的完整暴露面
  <module>.delta.reflect.yaml    # delta：只含增量/覆盖条目（多个 delta 按 after: 链定序）
```

叠加规则（INV-R5）：基线 → delta 依次合并；键路径 `type.member` 级整体替换；`access: none` = 关闭成员（含关闭基线已开放成员），生成物中不出现。定序只用显式 `after:`；恰有一个省略 `after:` 的首 delta，多个 delta 同时省略 `after:` → 生成失败（与 after 链负例同组校验），字典序不参与。docmeta 物化产物（`<module>.docmeta.delta.reflect.yaml`，comment-metadata §4.2）经 `--delta` 参数格式适配后并入该首 delta 位，与手写省略 `after:` 的 delta 并存同样生成失败。

### 3.2 条目模式

形态统一为按名 map（types 与 functions 同构，降低生成器分支）：

```yaml
# reflect/iot-device.reflect.yaml
module: iot.device            # MoonBit 包路径（生成文件归属 + `.mbti` 校验定位）
types:
  DeviceShadow:
    reflect: full             # none | props | full —— 类型级粒度闸门
    depth: 1                  # 嵌套展开层数上限（省略 = 不展开嵌套 struct）
    props:
      reported: { access: read }            # props 的 access ∈ none|read|write|read_write
      desired:  { access: read_write }
      version:  { access: read, doc: "乐观锁版本" }
    methods:                                # methods/functions 的 access ∈ none|call
      merge_from: { access: call, arity: 1, raises: true }
    annotations:                            # INV-5/6：显式结构体字段，非运行期扫描
      - { name: Audited, args: { level: "strict" } }
    constructor:
      fields: [reported, desired]           # struct 字面量构造：字段集即构造面
      inject: [bean:config, VNull]          # 与 fields 等长、按位置映射：bean:<name> 或 YAML 字面标量
functions:
  eval_threshold:
    as: THRESHOLD             # 表达式引擎内的调用名（注册表 functions 层）
    namespace: math           # 可选：注册到命名空间层（$math），缺省为函数层
    arity: 2
    raises: true
```

**成员匹配语义（INV-R4 pub-only 的判定规则）**：

- `props` 键 = 该 struct 的 **pub** 字段名（`.mbti` 可见面）；`access: write|read_write` 仅当字段带 `mut` 合法；priv 字段不可登记（INV-R4）。
- `methods` 键 = 函数名；仅 `pub fn T::name(self : T, ...)` 形态可登记，登记键写 `name`，生成器按 `T::name` 查找；pub trait impl 方法按同规则查找。**`arity` 不含 receiver**（`merge_from(a)` 的 arity=1）。
- `constructor` 语义 = **struct 字面量构造**：`fields` 是字段集（顺序 = 生成装配代码中的实参顺序），不是具名 `new` 函数；需要复杂构造的类型不写 `constructor`，由 IoC 装配清单手工提供工厂函数。
- `inject` 与 `fields` **必须等长**、按位置一一对应：`bean:<name>` 引用 registry 内 bean（引用不存在的 bean 名 → 生成失败，INV-3 的依赖序由此声明图拓扑排序得出），非注入位置写 YAML 字面标量；长度不等 → 生成失败。

### 3.3 粒度与深度控制

| 维度 | 取值 | 效果 |
| --- | --- | --- |
| 类型级 `reflect` | `none` | 不生成任何反射产物；不可被 delta 以外方式穿透，`depth` 不展开 |
| | `props` | 只生成属性读写 + meta 表（序列化/ORM 面） |
| | `full` | 属性 + 方法闭包 + 构造器 + 表达式引擎绑定 |
| 成员级 `access` | props: `none/read/write/read_write`；methods/functions: `none/call` | 精确到单成员的闸门 |
| 深度 `depth: N` | 嵌套 struct 展开 | 超层成员按 `read` 只读投影（INV-R7）；遇 `reflect: none` 嵌套即停 |

## 4. 生成产物（一次生成，四类用途）与解析次序映射

生成器输入 = `reflect/*.reflect.yaml`（基线 + delta）+ `moon info` 产出的 `.mbti`（唯一校验通道，INV-R4）；输出 = 每个被描述包一个**独立生成包** `src/<pkg>_reflect/gen_reflect.mbt`（包名 `<module>/<pkg>_reflect`，目录命名符合 `lower_snake_case` 包名规范）+ 全局清单文件。生成包单向依赖 owner 包（`import` 其 pub 类型与函数）；owner 包不 import 生成包——registry/bindings 的消费方（表达式引擎、IoC 装配）自行 import 生成包。owner 包对生成物零编译依赖，漂移影响面隔离在 `<pkg>_reflect` 内；pub-only（INV-R4）保证生成包只触达 owner 包的 pub 面。

**impl 形状 = 生成包内本地 newtype 包装**：MoonBit 孤儿规则禁止第三方包写 `impl BeanOps for T`（`T` 与 `BeanOps` 均为外部类型时报 `[4061] Cannot implement foreign trait … for foreign type`，PB1 实测），生成包为每个登记类型定义**本地 newtype**（如 `pub(all) struct DeviceOps(@owner.Device)`），对 newtype 写 `pub impl BeanOps`，注册面走 `&BeanOps` trait object 动态分派（`DeviceOps(d) as &BeanOps`，PB1b 四后端实测通过；`BeanOps` 必须是 `pub(open)` trait，见 INV-R4）。备选「owner 包内 impl 生成」被否决：它让 owner 包承载生成物，破坏「owner 包不 import 生成包 / 漂移影响面隔离在 `<pkg>_reflect` 内」的零编译依赖设计。Tradeoff：`T` 本身不再「是」 `BeanOps`——注册面是 `&BeanOps` 指向的包装值；INV-4 的直取字段路径在包装 impl 内经 `self.0.<field>` 解包，增加一层 newtype 解包跳（分派开销的量化验证归 WI37，见 R-2）。

| 产物 | 代码形状 | 表达式引擎解析次序归属（INV-F6，定义见 [04-expression-and-compiler.md](../moonbit-guide/07-porting-difficulties/nop-chaos-flux/04-expression-and-compiler.md)：frame → namespaces → functions → `context.resolve`） |
| --- | --- | --- |
| (a) BeanOps impl | 生成包内本地 newtype 包装 + `pub impl BeanOps for <Wrapper> with fn get_prop/set_prop`（逐属性 match 分派后经 `self.0` 直取 owner 字段，INV-4；注册走 `&BeanOps`，INV-R4） | 不进表达式解析——服务 ORM/序列化/IoC 面 |
| (b) meta 表 | `fn t_meta() -> Array[PropMeta]`（含注解结构体字段，INV-5/6） | 不进表达式解析——`IClassModel` 等价物、ToJson 投影字段清单 |
| (c) 表达式绑定 | `fn t_bindings() -> Array[(String, (Value) -> Value raise EvalError)]`（`VFun` 方法闭包，self 显式作首参） | scope 对象成员：`EMember`/`ECall` 查 bindings 表；表外成员 `raise EUndefinedMember` |
| (d) IoC 装配 | `fn build_<m>_registry() -> BeanRegistry`（按 `inject` 依赖图拓扑序 new + register，INV-1/2/3） | 不进表达式解析 |
| functions 登记项（独立产物，非 (d)） | 表达式引擎注册面装配：`as` 名 → functions 层；`namespace` 有值 → namespaces 层 | `ECall` 的标识符按 INV-F6 次序命中：frame 变量 → `$ns` 命名空间 → 函数注册表；全部未命中且 scope 无此名 → `onUndefinedVariable`/`EUndefinedFn` |

即：**scope 变量本体走 `context.resolve`（宿主 `vars` 注入），其成员/方法走 bindings 表（c），裸函数名走 functions/namespaces 登记（独立登记产物）**——三者在次序中各占一层，互不重叠。

## 5. 管线与工具形态

```
.mbti（唯一校验通道）──────┐
reflect/*.yaml ────────────┴─→ tools/reflect_gen（外部生成器，cmd/main 子命令；
                                     --delta 接入 docmeta 物化产物，格式适配后按首 delta 位合并）
                                     ├─→ src/<pkg>_reflect/gen_reflect.mbt（独立生成包：newtype 包装 + `pub impl BeanOps` + `&BeanOps` 注册项，提交入库）
                                     ├─→ _tmp/reflect_gen.manifest     （生成文件清单，不入库）
                                     └─→ 失败即非零退出（INV-R4/R5/R7 全部负例）
CI drift check（INV-R3）：清单 vs 仓库文件集合双向比对 + git status --porcelain -- <清单路径>（覆盖手改与未提交/未入库生成面；清单同时含 gen_reflect.mbt 与 docmeta 物化产物）
```

- 生成器首选 MoonBit 实现（`moon run cmd/main -- reflect-gen`）；成员校验只读 `.mbti` 摘要，无源码解析负担；YAML 解析库已实测可用（`moonbit-community/yaml@0.0.10`，PB8），规范文件维持 YAML 形态（R-3）。跨后端 argv 偏移事实（PB6，ISS-0023）：js 后端 `@env.args()` 用户参数从下标 2 开始（前两项为 node 与脚本路径），wasm/wasm-gc/native 从下标 1 开始；`reflect-gen` 取参按"过滤 argv 前导脚本路径项"的统一入口描述实现（文字注记，不改代码契约）。
- 生成文件提交入库：`moon check`/`moon test` 不依赖生成步骤（四后端测试零前置）；漂移由 CI 清单比对兜住。生成器自身单测覆盖模式校验、delta 合并代数、after 链校验、`.mbti` 对齐。
- 执行序：CI 在 `moon check --deny-warn` 之前跑生成 + drift check。

## 6. 验收标准

| # | 验收标准 | 判定方式 |
| --- | --- | --- |
| A-1 | 模式校验负例：引用不存在成员/**priv 成员条目（pub-only 拒绝）**/签名或 arity 不符/不可变字段声明 write/after 引用缺失或成环/类型环 → 生成器非零退出且报出条目路径 | `reflect_gen` 单测（负例 ≥6 类，含 pub-only 拒绝与 after 链） |
| A-2 | delta 叠加语义：键路径级整体替换（不继承未提及键）、后写覆盖、`access: none` 关闭后产物无该成员 | delta 合并单测 + **生成物结构断言**（解析产物 AST/表内容断言，不用文本 grep） |
| A-3 | 四类产物编译通过且语义正确 | `examples/prototypes/bean_registry/`（WI37 原型交付时判定）：`moon check --deny-warn` 0 告警 + `moon test --target all` 四后端通过 |
| A-4 | 表达式引擎接缝与解析次序：scope 成员走 bindings（表外 `EUndefinedMember`）、`as` 名走 functions 层、`namespace` 名走 namespaces 层、全未命中报未定义 | 原型内对拍 `enum_vm` 求值器（正例 + 负例向量各 ≥3） |
| A-5 | 热路径不退化（INV-4）：`get_prop` 分派后是直取字段 | 原型测试：写入后直接字段可见（同 WI7 A-5 断言法） |
| A-6 | 注解进 meta 表（INV-5/6）：`annotations` 条目出现在 `t_meta()` 返回值且可按名查询 | 原型测试：结构断言注解名/参数 |
| A-7 | 序列化投影：`access: read` 子集 = ToJson 投影字段清单，含被 delta 关闭字段的排除 | 原型测试：投影输出 golden 断言 |
| A-8 | drift check 闭环（INV-R3）：清单比对 + diff 双向为空；删除/残留/未生成三类漂移各一条负例 | CI 步骤 + 本地脚本复跑 |
| A-9 | 文档门禁 | `check-doc-references`、`check-doc-timeliness` exit 0 + `check-docs-garbled --blocking` exit 0 |

A-3/A-4..A-8 的原型部分在 WI37 判定；A-1/A-2 随生成器实现判定。

## 7. 风险与未决点

- **R-1 derive 宏替代**（§1.1 S4）：已实测否决——自定义 trait `#derive` 报 `[4077] Don't know how to derive trait BeanOps for type S`（PB5b，`[V]`），宏替代路线关闭；WI37 不再承载该项验证任务。
- **R-2 开放扩展**：登记面内类型走生成路线；第三方扩展走 trait object（§1.1 S5）——`&BeanOps` 开放扩展形状已实测可行（PB2b/PB1b 四后端通过，`[V]`）；WI37 仍保留其性能验证（`&BeanOps` 分派开销、热路径影响）与边界划定职责。
- **R-3 yaml 依赖**：`moonbit-community/yaml@0.0.10` 已实测存在且规范 §3.2 样例四后端无损解析（PB8，`../../examples/audit_probes/scripts/pb8_yaml_library.sh`，`[V]`），规范文件维持 YAML 形态（原「无生态库时改用 JSON」兜底条款取消）。已测兼容性差异：合并键 `<<: *defaults` 不处理（落成普通键 `"<<"`）；`yes`/`on` 按 YAML 1.2 核心模式解析为字符串（Java 侧 snakeyaml 按 YAML 1.1 解析为布尔）。详细兼容性评估与选型归 ISS-0021 carrier。
- **R-4 pub-only 的覆盖边界**：确需动态访问的内部成员必须先显式 `pub`（或提供 pub 包装函数）再登记——这是登记面的契约成本，不是缺陷；若后续出现大批量「仅内部使用但需反射」的成员需求，再评估受控的白名单通道（当前不设）。
- **R-5 注解语义深水面**：`annotations` 条目的默认值/嵌套表达随 WI7 R-3 校准；本规范只锁「显式结构体字段」承载方式，不锁字段全集。
