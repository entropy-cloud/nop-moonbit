# nop-biz/bizsem

BizModel 执行语义契约投影包（WI2 nop-service-runtime-compat）：注解分族 face、
operationName/`@query:` 取数前缀、参数/返回形 face、loader/`bo:` 声明面、
CrudBizModel 标准方法重名守卫、BizObject 三态注册解析序与统一后处理、
xmeta selection 裁剪与 dict `_label` face、`bizObjCache` 注册缓存 face。

## Derivation（上游探针）

- 上游 pin：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` @
  `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（已验为 HEAD `7ade1ff` 祖先，ISS-0045 形）。
- 注解面：`nop-api-core .../annotations/biz/{BizQuery,BizMutation,BizAction,BizLoader,RequestBean}.java`
  + `annotations/core/LazyLoad.java` + `annotations/data/DataBean.java`
  + `annotations/biz/BizActionArgKind.java`（六种注入 kind）。
- `I*Biz` 同步接口：`io/nop/biz/api/IBizModel.java` L17-20
  （getActions/getAction/getMetaDir 声明面）。
- 标准方法集：`io/nop/biz/crud/CrudBizModel.java` @BizQuery/@BizMutation
  公开方法名族（`do*` 内部 @BizAction 族除外）；重名约束为上游 xmeta/codegen
  约定 → 本侧注册期 fail-fast（投影偏离，同 core INV-B2 形）。
- 注册与解析序：`io/nop/biz/impl/BizObjectManager.java` L56（bizObjCache）；
  `io/nop/biz/impl/BizObjectBuilder.java` L64-65 三态解析
  （`{name}_{op}.xbiz` ∨ `{name}.xbiz`+`{name}_{op}.xmeta` ∨ DataLoader）、
  L175 统一后处理（not-pub 清空 → null fields → initializers → Map arg →
  `{Obj}Input`）、L239-264 xmeta 路径解析序。
- `@query:`/`@mutation:`：页面取数 URL 前缀机制（`docs-for-ai/00-start-here/
  application-project-pitfalls-frontend.md` L8；`03-runbooks/
  add-runtime-or-related-page.md` L20,29）→ 投影为 `@query:{BizObj__method}`
  前缀 face，页面模板层不做。

## 边界（wire-not-rebuild / enforcement-out）

- 依赖 `entropy-cloud/nop-biz-model/bizmodel`（WI4 结构投影）wire 而不重建；
  WI9 运行时面（`core/` interceptors/ops/crud）零触碰。
- auth 只投影 loader/action 声明 face；数据权限 enforcement = WI4（Non-Goal）。
- 传输层（GraphQL/REST 通道、真实网络）= api WI1；页面模板层不投影。

## INV 面

INV-S1~S11 见 `bizsem.mbt` 头注：注解分族（S1）、operationName/取数前缀（S2）、
参数 arity+RequestBean+注入 kind（S3）、返回形 Entity/Dto/DataBean（S4）、
loader autoCreateField/forType/@LazyLoad/auth 声明（S5）、`bo:` 绑定（S6）、
标准方法重名 fail-fast（S7）、三态解析序与错误路径（S8）、统一后处理序（S9）、
selection 裁剪 + dict `_label`（S10）、注册缓存（S11）。

## 测试

`bizsem_wbtest.mbt` 14 test 块，四后端绿；MockEnv 显式 `impl SemEnv`
（注入闭包面）记录探测事件序，供三态解析 event-order 断言；统一后处理
以注入 initializer 闭包断言执行序（L175）。
