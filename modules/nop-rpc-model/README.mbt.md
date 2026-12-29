# nop-rpc-model

`*.api.xml` API 模型结构与语义兼容投影（entropy-cloud/nop-rpc-model，镜像上游 Maven
artifact `nop-network/nop-rpc/nop-rpc-model`）。

## Derivation（上游锚）

- pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（执行期 HEAD `7ade1ff65c`
  `git merge-base --is-ancestor` 祖先亲验；nopDir=../nop-entropy-wt/nop-entropy-master，
  READ-ONLY）。
- schema：`nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/api.xdef`
  （`xdef:bean-package="io.nop.rpc.model"`；上游无 `nop-api` 目录——计划评审修正已复核）。
- 模型类：`nop-network/nop-rpc/nop-rpc-model/src/main/java/io/nop/rpc/model/`
  （`ApiModel.java`、`_gen/_Api*` 族、`RpcModelConstants` EXT_PROTO_VERSION、
  `RpcModelErrors`）。

## 契约面

| 面 | 内容 | 锚 |
| --- | --- | --- |
| 结构投影 | ApiModel/ApiServiceModel/ApiMethodModel/ApiMessageModel/ApiMessageFieldModel + import/option/domain/dict | api.xdef `xdef:name` 全族 + `_gen/_Api*.java` 属性面 |
| 必需面 | service `name`/`className`、method `responseMessage`（!generic-type）、field `propId`（!int）、message/field/option `name` | api.xdef `!` 前缀 |
| 缺省面 | `mandatory`/`mutation`/`streamRequest`/`streamResponse` 均 `!boolean=false` 缺省 false | api.xdef |
| 唯一面 | import.from、option.name（每层）、service.name、method.name（逐 service）、message.name（全局）、field.name（逐 message） | api.xdef `xdef:unique-attr`/`xdef:key-attr` |
| ext 面 | 8 必需 `ext:*` 属性存在性（appName/serviceModuleName/servicePackageName/apiModuleName/mavenGroupId/mavenArtifactId/mavenVersion/platformVersion）；api.xdef 不声明，由 codegen 模板 `templates/api/@init.xrun` 等消费 | 模板 + 双语料实证 |
| API vs SPI | 服务接口 + 消息 bean（`beans/`+`beans/_gen/_`）生成落 `ext:apiModuleName`（*-api）；`ext:serviceModuleName`（*-core）=实现 module；共享 SPI=`io.nop.api.core` | `templates/api/*.java.xgen` 路径模板投影 `ApiSpiFace` |
| Delta/继承 | `x:extends`/`_vfs/_delta` 合并走已交付 `modules/nop-delta`（消费不重写）；`__XGEN_FORCE_OVERRIDE__` 语料头标记投影 `ApiDeltaFace` | xdsl 语义 + 双语料实证 |
| 操作契约 | method→operation（name/requestMessage/responseMessage/mutation/stream*）投影 `ApiOperationFace`；typed RPC 运行时调用=nop-api-compat WI8 | `ApiModelToJava.java`/`GraphQLToApiModel.java` 下游消费实证 |

## 语料证据（4/4 全量，零抽样）

inventory `nop-compat/suite/inventories/nop-builtin-models.json` `api` family 全部
4 items（2 唯一 relPath × src/target/classes 双路径）逐项五道面：sha256 守卫 →
结构解析 → 唯一性/缺省校验 → ext 8/8 → 操作投影；任一不符即失败（fail-closed）。
MoonBit 测试面无文件系统，live-load 由执行者从 nopDir 读取后 verbatim 嵌入
（`corpus.mbt`），哈希守卫承载保真。语料怪癖登记：wf `WfChangeActorRequestBean`
的 actorId/actorDeptId 同 propId=6（上游 propId 无 unique-attr，宽容实态，非错误）。

## 宿主面（不移植）

XML 引擎本体（已交付 `modules/nop-xdefs`/`modules/nop-serialization/xml` 解析底座复用）、
Java 代码生成执行、NopException 错误码体系（投影为 fail-closed 变体集）、typed RPC
运行时（WI8）、dict/schema.xdef 递归校验（schema 子元素只取 type 属性投影）。

## 验证

```
export PATH="$HOME/.moon/bin:$PATH"
moon check --deny-warn && moon fmt --check && moon test --target all
```
