# poly — INV-S2 多态类型标签编译期注册表

`entropy-cloud/nop-serialization/poly` 承载 Jackson `@JsonTypeInfo` + `@JsonTypeName`「类型标签 → 具体实现」绑定语义的 MoonBit 对应物（nop 证据：`BeanModelBuilder.java:225/:240`）。

## 职责与语义

- **显式 `type` 字段**：`PolyFamily::new(family~, tag_field~)`（默认字段名 `"type"`，对齐 nop 语料固定用法）。
- **编译期注册表**：每 family 显式 `register(tag~, ctor~, kind_key~)`；tag 由宿主模块经**穷尽 `match`** 从 family enum 产出（见 `shape_tag`）——新增 variant 漏写 tag arm 即编译期报错（match 穷尽性），漏写注册则 `registered_tags` 完备性测试失败。重复 tag / kind 反查冲突 fail-fast（`Err`）。
- **分派**：`decode` 读 `type` → 查注册表 → 构造器消费**剥离标签字段后**的载荷；未注册标签显式 `PolyUnknownTag`（携带已注册清单，INV-S2 不静默丢分支）；缺标签/坏标签值/载荷校验失败各自独立变体（`PolyMissingTag`/`PolyBadTagValue`/`PolyPayloadRejected`）。`encode` 为 family 值注入 `type` 字段，非 family 值显式 `PolyNotInFamily`。
- **错误域**：`PolyError` 域 suberror（nop-core error 域规范：显式分类、可 `match` 判别）。

## 示例 family：shape（circle / side-square）

`Shape` enum + `shape_tag`（穷尽 match）+ `shape_family()`（逐 variant 注册）即完整参照实现；`type` 字段为标签，载荷为剩余键。

## 保真 / 降级表（vs Jackson）

| Jackson 面 | 本包语义 | 保真/降级 |
| --- | --- | --- |
| `@JsonTypeInfo(use=Id.NAME, property="type")` | `PolyFamily` 的 `type` 字段匹配 | 保真（标签字段名/值语义一致） |
| `@JsonTypeName("...")` | `shape_tag` 穷尽 match 常量 | 保真（编译期产出）；反射扫描 → 显式注册表（**降级**：无自动发现） |
| 注解驱动的 subtype 自动发现 | 每 family 手工注册 + 完备性测试 | 降级：新增 variant 需同步两处，漏注册由测试拦截而非编译器 |
| 反序列化构造（反射 setter/constructor） | 显式 `ctor` 闭包（Map 载荷 → 值） | 降级：无反射，字段映射手写 |
| 未知 subtype 处理（默认异常） | `PolyUnknownTag` 列出已注册标签 | 保真（显式报错，不静默丢分支） |
| 标签字段去重/保留 | decode 剥离、encode 覆盖标签字段 | 显式化（Jackson 行为近似） |

## 契约来源

- INV-S2：`docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md` §2/§4。
