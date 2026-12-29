# nop-biz-model

`*.xbiz` BizModel 模型结构与语义兼容投影（entropy-cloud/nop-biz-model，镜像上游
Maven artifact `nop-service-framework/nop-biz` 的模型面 `io/nop/biz/model/`；
运行时面由既有 `modules/nop-biz` 承载，零触碰）。

## Derivation（上游锚）

- pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（执行期 HEAD `7ade1ff65c`
  `git merge-base --is-ancestor` 祖先亲验；nopDir=../nop-entropy-wt/nop-entropy-master，
  READ-ONLY）。
- schema：`nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/biz/xbiz.xdef`
  （116 行，`xdef:name="BizModel"`、`xdef:bean-package="io.nop.biz.model"`、
  根 L9-13 `xdef:check-ns="graphql,task,bo"` + `graphql:base="csv-set"` +
  `xdef:default-extends="/nop/core/defaults/default.xbiz"`）。
- 模型类：`nop-service-framework/nop-biz/src/main/java/io/nop/biz/model/`
  （BizModel/BizActionModel/BizLoaderModel/BizActionArgModel/BizReturnModel/
  BizTxnModel/BizTccModel/BizMakerCheckerModel/BizCacheModel/BizCacheEvictModel/
  BizInterceptorModel/BizObserveModel/BizSubscribeModel + `_gen/_*` 族）。
- auth 实锚：`_vfs/nop/schema/schema/auth.xdef`
  （`roles="csv-set" permissions="multi-csv-set" publicAccess="!boolean=false"
  skipWhenNoAuth="boolean"`）。
- default-extends 缺资源 ignore 语义：
  `nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xdef/impl/XDefinition.java:70-75`
  （`nop.xdef.ignore-unknown-default-extends`；该资源全仓不存在——钉为可观察
  事实，不发明文件）。

## 契约面

| 面 | 内容 | 锚 |
| --- | --- | --- |
| 结构投影 | BizModel/BizActionModel/BizLoaderModel/BizActionArgModel/BizReturnModel/BizTxnModel/BizTccModel/BizMakerCheckerModel/BizCacheModel/BizCacheEvictModel/BizInterceptorModel/BizObserveModel | xbiz.xdef `xdef:name` 全族 + `_gen/_*.java` 属性面 |
| 必需面 | action（query/mutation/subscription/action 四形 xdef:ref 共享 BizActionModel）`name`、loader `name`、arg `name`、tcc `cancelMethod`、observe `id/from/eventPattern` | xbiz.xdef `!` 前缀（parse 期 fail-closed） |
| 缺省面 | `disabled/idempotent/safe/async/bizSequential/mandatory/autoCreateField/publicAccess/skipWhenNoAuth/bo:triggerStateChange` 均 `!boolean=false` 族，类型面收 true/false；interceptor `order="!int=100"` 缺省 100 | xbiz.xdef |
| 唯一面 | arg.name 逐 action/loader（xdef:unique-attr）；actions/loaders/interceptors/observes key-attr（action 合并键=kind+name——跨 kind 同名合法，语料 39 例实证不收紧） | xdef:unique-attr/key-attr |
| schema 挂载 | 根 `x:schema="/nop/schema/biz/xbiz.xdef"`（语料 456/456 verbatim） | xdef-validate |
| auth 声明面 | roles csv-set / permissions multi-csv-set / publicAccess / skipWhenNoAuth（auth.xdef xdef:ref 面）；强制语义=service-runtime WI4 | auth.xdef |
| bo: 内置动作面 | mutation `bo:triggerStateChange`（语料 1 模型 2 mutation ="true"：NopWfDefinition publish/unpublish）+ gen/post 面内 `bo:` 声明元素 4（bo:DoFindPage 族）；状态机执行=engine carrier | xbiz.xdef L72 + check-ns=bo |
| GraphQL 操作投影 | query/mutation/subscription → 操作面投影；内部 `action`（L79 注记 verbatim「内部函数，不对外暴露为graphql操作」）注册不投影 | xbiz.xdef L22-80 |
| Delta/继承 | 根 `x:extends` 逗号多目标 wire-only 解析（相对 sibling `_X.xbiz` 碎片/绝对路径/`super`→delta 剥离 base）；`x:gen-extends`/`x:post-extends` 在场声明面（224/225）；合并器已交付 `modules/nop-delta`（消费不重写） | xdsl 语义 + 语料 230 项 |
| default-extends | `/nop/core/defaults/default.xbiz` 缺资源 ignore face（XDefinition.java:70-75 可观察事实） | 同上 |

## 语料证据（912/912 全量，零抽样）

inventory `nop-compat/suite/inventories/nop-builtin-models.json` `xbiz` family 全部
912 items = 456 唯一 relPath（445 src/main + 11 src/test）× src/target 双路径 1:1
成对（20 上游 module）。src-456 五道面：sha256 守卫 → 结构解析 → 校验错误集空 →
schema 挂载 + x:extends wire-only 链解析（fail-closed）→ GraphQL 操作投影断言；
build-456 配对背书（per-path 1:1 + 同 sha 判等，live-disk 三方判等由
`nop-compat/tools/check-xbiz-closure.mjs` 承载）。语料实测锚：root `x:extends`
230、`_` 前缀碎片 220、`_delta` src 5（family 10）、query 15/mutation 62/
subscription 0/internal action 1/loader 2/auth 66（roles 20/permissions 8）、
x:gen-extends 224/x:post-extends 225、state-machine 2。MoonBit 测试面无文件系统：
live-load 由执行者从 nopDir 读取后 verbatim 嵌入（`corpus.mbt`），哈希守卫承载保真。

投影级边界（Closed Adjudication ⑤）：运行时执行（invoke/装饰器链/事务包裹/auth
强制/CrudBiz 语义）= nop-service-runtime-compat WI2 与 `modules/nop-biz` 运行时面；
GraphQL schema 生成=api WI1；codegen generate 半边=WI5。

## 宿主面（不移植）

XML 引擎本体（已交付 `modules/nop-serialization/xml` 解析底座复用）、xdef 校验引擎
本体（结构面投影）、状态机执行（`modules/nop-state-machine` carrier）、NopException
错误码体系（投影为 fail-closed 变体集）。

## 验证

```
export PATH="$HOME/.moon/bin:$PATH"
moon check --deny-warn && moon fmt --check && moon test --target all
node nop-compat/tools/check-xbiz-closure.mjs   # live-disk 912/912 闭包守卫
```
