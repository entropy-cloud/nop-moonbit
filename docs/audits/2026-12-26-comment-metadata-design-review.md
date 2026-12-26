# Review Record — 注释元数据提取标准设计评审（M9/WI39）

> 评审对象：`docs/architecture/comment-metadata-extraction.md`（设计基线）+ roadmap M9 增补 + 路由/日志改动 · 评审人：docmeta-reviewer（独立子代理，冷启动，只读）· 记录人：lead

## Round 1 — needs-changes（blocking 1 / major 3 / minor 5 / nit 2）

F-1（blocking）DeclAst 声明面事实性错误/遗漏：缺 `error`/`suberror` 变体、`typealias` 非现行关键字（type 三形态：alias/newtype/abstract）、顶层 `let`/`const` 未区分；F-2（major）TagCodec/MetadataValue 在 MoonBit 类型系统下不成立（trait object 形态、值模型无定义、FeatureMeta/ReflectHint struct 与 trait 签名矛盾）；F-3（major）`@reflect` 物化缺漂移/优先级裁决（双书写路径、生成物地位、schema 子集未写死）；F-4（major）附着规则两处未钉死（属性行集合、`///|` 分隔行、空行后声明头判定依赖）；F-5（minor）`ns:tag` 分隔符 `:`/`.` 自相矛盾；F-6（minor）`ESkipRegion` 未定义；F-7（minor）tag 续行/终止规则歧义；F-8（minor）CLI 壳位置不一致（tools/ vs cmd/main）；F-9（nit）garbled 门禁需 `--blocking`；F-10（nit）TraitDecl.methods 形状未定义。

## 修订

全部采纳：Decl 扩为八类（+ErrorDecl/ValueDecl/TypeDecl 三形态合一，FnDecl 增 raises 原文、TraitDecl.methods = Array[FnDecl]）+ §3 排除清单显式化；注册表 `Map[String, &TagCodec]` + 具体值模型 `MetadataValue { MStr/MList/MMap }`（`pub(all) trait` 可行性归 WI40 首项实测）；物化规则裁决——`@reflect` 只写专用生成文件 `<module>.docmeta.delta.reflect.yaml`（生成物、入 INV-R3 清单、禁手改、键冲突 fail-fast、占首 delta 位且与手写首 delta 冲突同 fail），schema 受限子集写死（props|full + access: read）；INV-D1 重写（`///` 连续累积 → 空行续段附着不变 → `#` 属性行/`///|` 中性行 → 空行后非注释 token 判一次声明头，否则 EOrphanDoc）；`:` 统一；ESkipRegion 补变体；tag 行判定/body 终止写死；CLI 统一 cmd/main 子命令；A-8 与反射规范 A-9 改 `--blocking`。

## Round 2 — needs-changes（major 1 / minor 2 / nit 2）→ 修订收口

F-1..F-3、F-5..F-10 核验实质修复。残留：INV-D1 空行规则与 §4.1 续段矛盾（major，已修——空行后仍 `///` 行即续段，声明头判定只残留于最终非注释分支）；§1 边界1 `typealias` 旧文（已改顶层声明全集口径）；排除清单 `pub(test)` 无旁证（已删，改 `test` 块）；首 delta 位冲突面未点名（已补：与手写省略 `after:` 的首 delta 冲突 → 物化失败）；TagRegistry 类型未定义（nit，样例代码性质，留 WI40）。

## 裁决

accepted（round 2 收尾清单全部清零后，按评审人「其余可直接进 WI40」结论收口）。WI39 按 accept-then-tick 于本记录落盘后勾选。WI40 前置实测项：`pub(all) trait` trait-object 注册表四后端可用性。
