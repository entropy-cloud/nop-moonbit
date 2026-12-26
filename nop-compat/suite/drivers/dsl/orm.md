# drivers/dsl/orm.md — ORM 模型 DSL 契约（validate 通道 + server 投影降级口径）

## §a 职责与外部边界

本 driver 覆盖 Nop ORM 模型文件（`*.orm.xml`，聚合形态：`app.orm.xml` 经 `x:extends="_app.orm.xml"` 继承同目录 delta 基文件；`<model>.orm.xml` 汇总实体域定义）的外部可见行为。两个断言口径分开：

1. **DSL 加载/校验口径（surface=dsl，cli 通道）**：把 ORM 模型文件交给固定 Nop 参考实现的模型加载链实际解析，钉住接受/拒绝结果。**WI11 实测：本通道对 ORM 模型不可达** —— `nop-kernel-cli` 的 pom 无 nop-orm 依赖，`validate` 命令对 `orm.xml` 文件类型报 `nop.err.core.component.unknown-model-file-type`（实测 Nop commit `fbfa9a25aa06`，三文件一次 validate 全 `[FAIL]`：app.orm.xml / nop-auth.orm.xml fileType=orm.xml；xbiz 同理 fileType=xbiz）。**显式降级分支（WI10 先例）**：ORM 模型的 DSL 校验类 case 在 cli 通道不落语料；ORM 模型语义经第 2 口径的 server 投影 case 覆盖，不做静默宣称。
2. **模型驱动投影口径（http 通道 + dev/H2 boot）**：ORM 模型经运行中的 Nop server 驱动 GraphQL 操作面（ORM 实体 → GraphQL 类型 + `__findPage`/`__get` 等标准查询）。投影 case 按其真实外部界面注册在 **graphql surface**（feature `Query`，契约 drivers/graphql/Query.md 的请求信封/断言词汇），以 ORM 聚合模型驱动的可观察面为断言对象（实体类型在 schema 中的存在性、实体驱动查询的字段/过滤行为），不触及 XNode/AST/内部 Java API。

不做的事：不比较解析后的内部 ORM 模型结构；不生成 DDL/代码（存储面归 WI12/WI14）；不定义 ORM 语义本身（Nop 参考实现是唯一 oracle，owner §6）。

## §b action 词汇与 step input/expected 形态

- `orm.validate`（cli 通道，**当前不可达**）：形态沿 `xdef.validate`（drivers/dsl/xdef.md §b：工作区复制 + `validate <work-rel-paths>` + 结构化 `{exitCode, files, summary}`）。保留词汇位以备 kernel-cli 注册 orm 模型类型后落 case；当前对 `orm.xml` 输入的确定性输出为 `[FAIL]` + `unknown-model-file-type`（WI10 先例的 channel-gap 冻结形态，如需冻结此边界事实可按 xdsl#wf-conditional-branch-cli-gap 先例落 case）。
- **投影 case（graphql surface，http 通道）**：`graphql.request`，§4 通用请求信封，expected = 响应信封 `{status, headers:{content-type}, body}`，comparator `json-normalized`。WI11 落地两例：`graphql:Query#orm-user-findpage`（实体驱动查询：`NopAuthUser__findPage(query:{limit:1}){total items{userName}}` → total=1、userName=nop）、`graphql:Query#orm-user-type-introspection`（ORM 实体类型存在性：`__type(name:"NopAuthUser"){name}`）。两例均认证态（profile.login）+ dev/H2 boot。

## §c 断言/codeChecks 适用面

- `orm.validate` 通道：同 xdef.md §c（结构型断言对 validate 结构化结果求值）。
- 投影 case：沿 drivers/graphql/Query.md §c（http-status、json-pointer-equals、exists、absent 等）。WI11 投影 case 只断言稳定字段（total、userName、类型名），不冻结 per-boot 易变值（id/userId/createTime 等不入断言）。

## §d requires/not-run 口径

- `orm.validate`：前提同 xdef.md §d（checkout + cli jar + java）；**orm/xbiz 模型类型未注册时输出 `[FAIL]` 是正常快照对照**（非 not-run）。投影 case 前提：dev/H2 boot server（profile.login 凭据 %dev 种子）+ java/nop-ib launcher；server 不可达 → `not-run(host-unavailable)`；MoonBit 端尚无 ORM 模型加载器与 Nop 平台层 → `not-run(missing-capability)`。
