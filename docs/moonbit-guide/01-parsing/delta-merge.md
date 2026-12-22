# Delta 结构合并（XML / JSON）

> 何时读我：移植 nop 的 `x:extends` / delta 合并、需要“原型 + 覆盖”的分层配置模型、或要在 MoonBit 里实现结构 diff/merge 时。
> 证据：`nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/delta/`、`nop-kernel/nop-core/src/main/java/io/nop/core/lang/json/delta/`（源码实测）。`[S]` 源码。

## 1. 要解决的问题

Nop 的 DSL 文件可以继承另一个文件，并在其上“覆盖/合并”：

```xml
<app x:extends="base.app.xml">
  <title x:override="replace">My App</title>
  <menu x:override="append"> ... </menu>
</app>
```

合并不是简单深合并：每个节点怎么合并由 **schema（XDef）** 和节点上的 **override 指令** 共同决定。同一套思想也用于 JSON（`JsonMerger` / `JsonDiffer` / `JsonExtender`）。

## 2. XML 侧的核心构件

位置：`~/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/delta/`

| 构件 | 作用 |
| --- | --- |
| `XNode` | XML 节点树（属性 + 子节点，带 SourceLocation） |
| `IXDefNode` | schema 节点（定义 body 类型、允许的属性、子节点等） |
| `XDefOverride` | 合并策略 enum：`REMOVE` `REPLACE` `PREPEND` `APPEND` `MERGE` `MERGE_REPLACE` `BOUNDED_MERGE` `MERGE_SUPER` |
| `XDslKeys` | 识别 DSL 保留属性（如 `x:override`、`x:extends`）的名字集合 |
| `OverrideHelper` | 计算某个节点实际生效的 override：节点显式值 > schema 默认 > 全局默认 |
| `DeltaMerger` | `merge(XNode a, XNode b, IXDefNode def, boolean forPrototype)` |
| `DeltaDiffer` | 反向：算出把 `a` 变成 `b` 需要的最小 delta（`diff`） |
| `IDeltaAssembler` / `IObjMerger` | 抽象接口 |

关键机制：**override 的组合是一个二维表**。`OverrideHelper` 里用 `XDefOverride[][] s_mapping` 表示“a 的策略 × b 的策略 → 结果策略”，例如：

- `REMOVE` 与 `APPEND` 组合 → `REPLACE`（不能对已删除节点追加）
- 表项为 `null` 表示这种组合不被允许（抛错）

这保证了合并的确定性，也解释了为什么不能简单写 `if b != null then b else a`。

## 3. 算法形状（高层）

```
merge(a, b, def):
  oa = effectiveOverride(a, def)
  ob = effectiveOverride(b, def)
  rule = combine(oa, ob)

  match rule:
    REPLACE        => 用 b 替换 a
    REMOVE         => 标记 a 删除
    PREPEND        => b 的子节点排在 a 前面
    APPEND         => b 的子节点排在 a 后面
    MERGE          => 属性逐个合并；子节点按 key 匹配后递归 merge，b 新增的追加
    MERGE_REPLACE  => 先合并属性，再替换 body
    BOUNDED_MERGE  => 只合并 schema 允许的部分
    MERGE_SUPER    => 与 super（原型链上一层）合并
```

列表合并的顺序规则（`DeltaMergeHelper` 注释里写明）`[S]`：

1. 保持 b 中元素的顺序；
2. 尽量保持 a 中元素的顺序；
3. b 中新增的元素排在 a 的元素之后。

## 4. JSON 侧

位置：`~/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/lang/json/delta/`

- `JsonMerger` / `JsonDiffer` / `JsonExtender`：对 `Map` / `Array` 做同样的 delta 处理。
- `DeltaMergeHelper`：列表匹配（`MatchData { aIndex, bIndex, diffValue, same }`）。
- `JsonCleaner` / `DeltaJsonNormalizer` / `DeltaJsonSaver`：在合并前后规范化/清理。
- `IDeltaExtendsGenerator`：处理 `x:extends` 的递归展开。
- `JsonFeatureSwitch`：按特性开关裁剪节点。
- `DeltaJsonOptions`：表达式解析器、资源加载器、i18n key 规范化等注入点。

## 5. 为什么适合移植到 MoonBit

- **纯树算法**：输入是树 + schema，输出是树，没有 JVM/IO/DOM 依赖。
- **ADT 天然**：`XDefOverride` → enum；节点 → struct/enum；匹配 → `match`。
- **确定性**：二维组合表可以写成 `fn combine(a : Override, b : Override) -> Override raise MergeError`。
- **规模可控**：XML delta 1,192 行 + JSON delta 若干千行，适合 2–4 个 phase。
- **测试可移植**：nop 里有大量 `(a, b, def) → expected` 的用例，可做 golden 对照。

## 6. MoonBit 设计草图

```moonbit
///|
pub(all) enum Override {
  Remove
  Replace
  Prepend
  Append
  Merge
  MergeReplace
  BoundedMerge
  MergeSuper
}

///|
pub(all) enum XNode {
  Element(tag~ : String, attrs~ : Map[String, String], children~ : Array[XNode])
  Text(String)
}

///|
pub fn combine(a : Override, b : Override) -> Override raise MergeError {
  match (a, b) {
    (Remove, _) => Replace
    (_, Remove) => Remove
    (Replace, _) | (_, Replace) => Replace
    (Append, Append) => Append
    (Merge, Merge) => Merge
    _ => raise MergeError::Unsupported(first=a, second=b)
  }
}
```

（上表只是示意；真实组合必须逐条对齐 `OverrideHelper` 的表。）

## 7. 移植步骤

1. 定义 `XNode`、`XDefNode`（最小集）、`Override`、`XDslKeys`。
2. 移植 `OverrideHelper` 的组合表（逐项 + 错误分支）。
3. 移植 `DeltaMerger.merge` 的 MERGE/REPLACE/APPEND/PREPEND/REMOVE 分支。
4. 移植列表匹配与顺序规则。
5. 移植 `DeltaDiffer`（反向），用“merge(diff(a,b), a) == b”做性质测试。
6. 加 JSON 版本（Map/Array）。

## 8. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 用通用深合并代替 schema 感知合并 | 按 override 策略与组合表 |
| 忽略列表顺序规则 | 按 b 顺序、保 a 顺序、新元素在后 |
| 把 `null` 当“删除” | 用显式 `REMOVE` / override |
| 合并与 diff 不一致 | 用 round-trip 性质测试 |
| 忘记 schema 默认 override | `effectiveOverride = 节点值 > schema > 全局` |
| 在合并里做 I/O | 纯函数，资源加载在外部 |

## 9. 证据

- `~/app/nop-entropy/nop-kernel/nop-xlang/src/main/java/io/nop/xlang/delta/{DeltaMerger,DeltaDiffer,OverrideHelper}.java`
- `~/app/nop-entropy/nop-kernel/nop-core/src/main/java/io/nop/core/lang/json/delta/{JsonMerger,JsonDiffer,DeltaMergeHelper}.java`
- 相关 XDef 元模型：`nop-xlang/src/main/java/io/nop/xlang/xdef/`
