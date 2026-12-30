/// nop-compat runner — WI15 template/gen/script eight-family 全量逐文件
/// 加载/校验证据（plan
/// docs/plans/nop-model-compat/2026-12-31-12500-wi15-model-template-gen-script-families-plan.md；
/// 处置表 pin 8d1d72abfe…，v1.1.0 镜像 10925 items / 49 families，八族
/// 1351 items = src 679 + build 672）。（O-1）Baseline main HEAD 为叙述面
/// 快照，Verification 以收口期 main 实跑值为准。
///
/// 形态沿 WI14 model_config_corpus_wbtest.mbt 先例：全量遍历嵌入 src 项（零
/// 抽样）+ inventory sha256 逐位守卫 + 底座复用不重写的加载面 + EXPECTED_*
/// fail-closed 三方恒等守卫（inventory 声明 ↔ runner 处置表行 ↔ 语料实测）
/// + 篡改/畸形负例探针。逐族加载口径（计划 Decision + OQ1–OQ3 执行期定案）：
/// - xpl / xtask：既有真实加载器 entropy-cloud/nop-xpl/parse parse_model_text
///   （XplError fail-closed；OQ2 采样钉定：xtask src 均为 `<c:unit>` /
///   `<c:script>` 形 XPL 文档，同面消费）。
/// - xlib：既有真实加载器 entropy-cloud/nop-xpl/parse parse_xlib_text
///   （XplError fail-closed；声明面 only）。
/// - xgen / xrun：既有模板目录渲染面 entropy-cloud/nop-xpl/gen render_gen_dir
///   （OQ1 预裁 render 产物对账形态：模板 sha256 由生成器钉定 + 产物
///   count/shape 守卫 + 错误归类分布锚；单文件目录 + 根作用域最小真实面；
///   `.xrun` 非空产物 = not-allow-output 显式拒绝 [V] → gxrun-output）。
/// - flux / prompt：entropy-cloud/nop-serialization/yaml yaml_to_value 声明
///   子集良构解析（YamlError fail-closed）。OQ3：yaml 方言负锚 = 唯一 carrier
///   子集（WI14 OQ5 先例）——prompt 全族 74 件 block/folded 标量子集外。
/// - xjs：端口内零 JS 解析底座（无专用加载器）→ 外部可观察文本面 = verbatim
///   嵌入 + sha256 保真 + 良构形状分布锚（OQ2 采样钉定：全 231 src 件
///   `.lib.xjs` 非空，225 件含 `@x:gen-extends` 生成标记）。
///
/// OUT 边界（Phase 1/2 Decision 钉死）：xpl 模板/表达式求值面 = 内核/dsl 既有
/// 承载；xjs/xrun `eval` 语义归 nop-dsl-compat WI8（处置表行附注逐行一致，
/// 见 aggregate owner 对账）——零求值运行时消费，不回吞。
///
/// 语料实测锚（执行期 live 亲测，pin 8d1d72abfe…；nopDir HEAD cc59fa9a 漂移
/// 对账归属 parity-wi4，八族 src 字节零漂移）：xpl src 95 = parse 绿 4 + 91
/// 内置 c: 面外 unsupported-tag 负锚；xlib src 88 = 声明面绿 1 + 87 声明子集
/// 外 syntax 负锚（真实 xlib 含 `<tags>` 包裹 + 标签实现体）；xgen src 142 =
/// render 绿 7（out0/copied0 ×3 + out1/copied0 ×4）+ 135 分类负锚（eval 60 /
/// unsupported-tag 43 / syntax 26 / include 6）；xrun src 32 = render 绿 1 +
/// 31 负锚（unsupported-tag 19 / gxrun-output 8 [V] not-allow-output 拒绝 /
/// syntax 4）；xtask src 3 = 绿 1 + 2 c:script 面外负锚；flux src 14 = map 绿
/// 10 + 4 yaml 方言负锚；prompt src 74 = 0 绿 + 74 block/folded 标量方言负锚；
/// xjs src 231 = 文本面全过（@x:gen-extends 225 + plain 6）。全部不可加载/
/// 不支持项逐件唯一 carrier（负锚表 path→class 逐件冻结，carrier id =
/// `<family>:<relPath>:<class>`；WI16 forward-booking 升旗：face 完整化归
/// WI16 模型面扩容），0 未裁定项。

///|
fn template_negative(rows : Array[(String, String)], path : String) -> String? {
  let mut hit : String? = None
  for r in rows {
    if r.0 == path {
      hit = Some(r.1)
    }
  }
  hit
}

///|
/// `xpl` 族 src 负锚冻结表（relPath → 负例类别；逐件 unique carrier =
/// `xpl:<relPath>:<class>`，WI16 forward-booking 升旗）。
fn xpl_negative_classes() -> Array[(String, String)] {
  [
    ("nop/web/xlib/ofd-gen/impl_GenerateCss.xpl", "unsupported-tag"),
    ("nop/web/xlib/ofd-gen/impl_GenerateJs.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/container_crud.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/container_group.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/container_simple.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/container_tabs.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/container_wizard.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/grid_crud.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/impl_GenForm.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/impl_GenGrid.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/impl_GenPage.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/init_grid_gen_scope.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/page_complex.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/page_crud.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/page_embed.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/page_group.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/page_picker.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/page_simple.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/page_tabs.xpl", "unsupported-tag"),
    ("nop/web/xlib/flux-web/page_wizard.xpl", "unsupported-tag"),
    ("nop/web/xlib/std/impl_GenValidator.xpl", "unsupported-tag"),
    ("nop/web/xlib/view-gen/impl_GenFromMeta.xpl", "unsupported-tag"),
    ("nop/web/xlib/web/grid_crud.xpl", "unsupported-tag"),
    ("nop/web/xlib/web/impl_GenForm.xpl", "unsupported-tag"),
    ("nop/web/xlib/web/impl_GenGrid.xpl", "unsupported-tag"),
    ("nop/web/xlib/web/impl_GenPage.xpl", "unsupported-tag"),
    ("nop/web/xlib/web/impl_flux_mode.xpl", "unsupported-tag"),
    ("nop/web/xlib/web/init_grid_gen_scope.xpl", "unsupported-tag"),
    ("nop/web/xlib/web/page_crud.xpl", "unsupported-tag"),
    ("nop/web/xlib/web/page_picker.xpl", "unsupported-tag"),
    ("nop/web/xlib/web/page_simple.xpl", "unsupported-tag"),
    ("nop/web/xlib/web/page_tabs.xpl", "unsupported-tag"),
    ("nop/web/xlib/web/page_wizard.xpl", "unsupported-tag"),
    ("nop/test/pages/gen-page.xpl", "unsupported-tag"),
    (
      "nop/templates/xdsl/@lib/GenSchemaClass/impl_GenSchemaClass.xpl", "unsupported-tag",
    ),
    ("test/xlang/e2e/control.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/binding-array.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/binding-object.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/debug-call.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/exception-convert.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/exception-prop.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/global-var.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/list-spread.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/map-access.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/map-write.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/null-checks.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/obj-new.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/prop-in.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/residual-ops.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/scope-assign.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/scope-chain.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/scope-self-assign.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/slot-write.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/type-convert.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/type-instanceof.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-a/typeof.xpl", "unsupported-tag"),
    (
      "test/xlang/e2e/corpus/static-b/ctrl-for-break-continue.xpl", "unsupported-tag",
    ),
    ("test/xlang/e2e/corpus/static-b/ctrl-forin.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-b/ctrl-loops.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-b/ctrl-switch.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-b/exception-fn-throw.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-b/exception-throw.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-b/fn-arrow-call.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-b/fn-closure-cell.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-b/fn-local-call.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-b/tpl-collect-node.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-b/tpl-collect-sql.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-b/tpl-collect-text.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-b/tpl-node-simple.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-b/tpl-node.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-b/tpl-xml-extattrs.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static-b/tpl-xml.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static/arith-plus.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static/arith-string-concat.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static/combo.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static/compare-lt.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static/exception-method.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static/literal-int.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static/literal-string.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static/logic-and-or.xpl", "unsupported-tag"),
    ("test/xlang/e2e/corpus/static/method-instance.xpl", "unsupported-tag"),
    (
      "test/xlang/e2e/corpus/static/method-static-side-effect.xpl", "unsupported-tag",
    ),
    ("test/xlang/e2e/corpus/static/slot-identifier.xpl", "unsupported-tag"),
    ("test/xlang/e2e/exception.xpl", "unsupported-tag"),
    ("test/xlang/e2e/expr.xpl", "unsupported-tag"),
    ("test/xlang/e2e/template.xpl", "unsupported-tag"),
    ("test/script.xpl", "unsupported-tag"),
    ("test/test.xpl", "unsupported-tag"),
    ("nop/wf/xlib/dingflow-tran/impl_GenWorkflow.xpl", "unsupported-tag"),
    ("nop/wf/xlib/dingflow-gen/impl_GenComponents.xpl", "unsupported-tag"),
    ("nop/wf/xlib/dingflow-gen/impl_GenFlowEditorPage.xpl", "unsupported-tag"),
  ]
}

///|
/// `xgen` 族 src 负锚冻结表（relPath → 负例类别；逐件 unique carrier =
/// `xgen:<relPath>:<class>`，WI16 forward-booking 升旗）。
fn xgen_negative_classes() -> Array[(String, String)] {
  [
    ("nop/ai/templates/ai-project/pom.xml.xgen", "eval"),
    ("nop/ai/templates/ai-project/{appName}-codegen/pom.xml.xgen", "eval"),
    (
      "nop/ai/templates/ai-project/{appName}-codegen/postcompile/gen-orm.xgen.xgen",
      "eval",
    ),
    ("_delta/default/nop/templates/orm/pom.xml.xgen", "syntax"),
    (
      "_delta/default/nop/templates/dyn/{moduleId}/model/{entityMeta.bizObjName}/{!!entityModel}{entityModel.shortName}_one.xmeta.xgen",
      "unsupported-tag",
    ),
    (
      "nop/templates/antlr/src/main/java/{parser.packagePath}/_{parser.name}ASTBuildVisitor.java.xgen",
      "unsupported-tag",
    ),
    (
      "nop/templates/antlr/src/main/java/{parser.packagePath}/{parser.name}ASTBuildVisitor.java.xgen",
      "unsupported-tag",
    ),
    (
      "nop/templates/antlr/src/main/java/{parser.packagePath}/{parser.name}ASTParser.java.xgen",
      "syntax",
    ),
    (
      "nop/templates/antlr/src/main/java/{parser.packagePath}/{parser.name}ParseTreeParser.java.xgen",
      "eval",
    ),
    (
      "{moduleId}/auth/_{apiModelName}-api.action-auth.xml.xgen", "unsupported-tag",
    ),
    (
      "{moduleId}/pages/{serviceModel.name}/_{serviceModel.name}.view.xml.xgen",
      "unsupported-tag",
    ),
    ("{moduleId}/pages/{serviceModel.name}/main.page.yaml.xgen", "eval"),
    (
      "{moduleId}/pages/{serviceModel.name}/{serviceMethod.name}.page.yaml.xgen",
      "eval",
    ),
    (
      "{moduleId}/pages/{serviceModel.name}/{serviceModel.name}.view.xml.xgen", "eval",
    ),
    (
      "nop/templates/api/{apiModuleName}/src/main/java/{apiPackagePath}/beans/_gen/_{messageModel.name}.java.xgen",
      "syntax",
    ),
    (
      "nop/templates/api/{apiModuleName}/src/main/java/{apiPackagePath}/beans/{messageModel.name}.java.xgen",
      "eval",
    ),
    (
      "nop/templates/api/{apiModuleName}/src/main/java/{apiPackagePath}/{serviceModel.name}.java.xgen",
      "unsupported-tag",
    ),
    ("{moduleId}/model/{appName}.api.xml.xgen", "unsupported-tag"),
    (
      "{moduleId}/model/{serviceModel.name}/_{messageModel.name}.xmeta.xgen", "syntax",
    ),
    (
      "{moduleId}/model/{serviceModel.name}/{messageModel.name}.xmeta.xgen", "eval",
    ),
    (
      "nop/templates/api/{serviceModuleName}/src/main/java/{servicePackagePath}/impl/{serviceModel.name}Impl.java.xgen",
      "unsupported-tag",
    ),
    (
      "nop/templates/api/{serviceModuleName}/src/main/java/{servicePackagePath}/{serviceModel.name}Spi.java.xgen",
      "unsupported-tag",
    ),
    ("{moduleId}/beans/_api-impl.beans.xml.xgen", "unsupported-tag"),
    (
      "{moduleId}/model/{!!serviceModel.tagSet.@biz}{serviceModel.bizObjName}/_{serviceModel.name}.xbiz.xgen",
      "unsupported-tag",
    ),
    (
      "{moduleId}/model/{!!serviceModel.tagSet.@biz}{serviceModel.bizObjName}/{serviceModel.bizObjName}.xbiz.xgen",
      "eval",
    ),
    (
      "nop/templates/ast/src/main/java/{ast.packagePath}/_gen/_{astNode.name}.java.xgen",
      "syntax",
    ),
    (
      "nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Kind.java.xgen",
      "unsupported-tag",
    ),
    (
      "nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Node.java.xgen",
      "eval",
    ),
    (
      "nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Optimizer.java.xgen",
      "syntax",
    ),
    (
      "nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Processor.java.xgen",
      "eval",
    ),
    (
      "nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Visitor.java.xgen",
      "syntax",
    ),
    (
      "nop/templates/ast/src/main/java/{ast.packagePath}/{astNode.name}.java.xgen",
      "eval",
    ),
    ("nop/templates/backend/pom.xml.xgen", "syntax"),
    ("nop/templates/backend/{appName}-codegen/pom.xml.xgen", "syntax"),
    (
      "nop/templates/backend/{appName}-codegen/postcompile/gen-orm.xgen.xgen", "eval",
    ),
    (
      "nop/templates/backend/{appName}-codegen/src/test/java/{basePackagePath}/codegen/{moduleClassPrefix}CodeGen.java.xgen",
      "eval",
    ),
    ("nop/templates/cli/app.orm.xml.xgen", "include"),
    (
      "nop/templates/crud-api/{apiPackagePath}/beans/{!entityModel.notGenCode}{entityModel.shortName}InputBean.java.xgen",
      "unsupported-tag",
    ),
    (
      "nop/templates/crud-api/{apiPackagePath}/beans/{!entityModel.notGenCode}{entityModel.shortName}OutputBean.java.xgen",
      "unsupported-tag",
    ),
    (
      "nop/templates/crud-api/{apiPackagePath}/crud/{!entityModel.notGenCode}{entityModel.shortName}Api.java.xgen",
      "unsupported-tag",
    ),
    (
      "nop/templates/dyn-gen/{enableModuleCore}/{moduleId}/on-load.xpl.xgen", "unsupported-tag",
    ),
    (
      "nop/templates/dyn-gen/{enableModuleCore}/{moduleId}/on-unload.xpl.xgen", "unsupported-tag",
    ),
    (
      "nop/templates/dyn-gen/{moduleId}/model/{bizObjName}/{!!entityModel}{entityModel.shortName}.xmeta.xgen",
      "include",
    ),
    (
      "nop/templates/dyn-gen/{moduleId}/model/{bizObjName}/{entityMeta.bizObjName}.xbiz.xgen",
      "include",
    ),
    ("nop/templates/dyn-gen/{moduleId}/orm/app.orm.xml.xgen", "include"),
    (
      "nop/templates/dyn-gen/{moduleId}/pages/{bizObjName}/{bizObjName}.view.xml.xgen",
      "unsupported-tag",
    ),
    (
      "nop/templates/dyn-gen/{moduleId}/pages/{bizObjName}/{pageName}.page.yaml.xgen",
      "eval",
    ),
    (
      "nop/templates/dyn/{moduleId}/model/{entityMeta.bizObjName}/{!!entityModel}{entityModel.shortName}.xmeta.xgen",
      "include",
    ),
    (
      "nop/templates/dyn/{moduleId}/model/{entityMeta.bizObjName}/{entityMeta.bizObjName}.xbiz.xgen",
      "unsupported-tag",
    ),
    ("nop/templates/dyn/{moduleId}/orm/app.orm.xml.xgen", "include"),
    ("nop/templates/i18n/_templates/_{metaInfo.objName}.json.xgen", "syntax"),
    ("i18n/{defaultLocale}/_{moduleName}.i18n.yaml.xgen", "unsupported-tag"),
    ("i18n/{defaultLocale}/{moduleName}.i18n.yaml.xgen", "eval"),
    ("i18n/{enableEn}en/_{moduleName}.i18n.yaml.xgen", "unsupported-tag"),
    ("i18n/{enableEn}en/{moduleName}.i18n.yaml.xgen", "eval"),
    ("{moduleId}/model/_module-meta.json.xgen", "unsupported-tag"),
    (
      "{moduleId}/model/{!entityModel.notGenCode}{entityModel.shortName}/{deltaDir}/_{entityModel.shortName}.xmeta.xgen",
      "syntax",
    ),
    (
      "{moduleId}/model/{!entityModel.notGenCode}{entityModel.shortName}/{entityModel.shortName}.xmeta.xgen",
      "eval",
    ),
    ("nop/templates/orm-dao/pom.xml.xgen", "syntax"),
    (
      "nop/templates/orm-entity/{!entityModel.notGenCode}{entityModel.classPackagePath}/_gen/_{entityModel.simpleClassName}.java.xgen",
      "syntax",
    ),
    (
      "nop/templates/orm-entity/{!entityModel.notGenCode}{entityModel.classPackagePath}/_gen/{entityModel.compositePk}{entityModel.simpleClassName}PkBuilder.java.xgen",
      "syntax",
    ),
    (
      "nop/templates/orm-entity/{!entityModel.notGenCode}{entityModel.classPackagePath}/{entityModel.simpleClassName}.java.xgen",
      "eval",
    ),
    ("nop/templates/orm-model/model/{appName}.orm.java.xgen", "syntax"),
    ("i18n/en/_{moduleName}-web.i18n.yaml.xgen", "unsupported-tag"),
    ("i18n/en/{moduleName}-web.i18n.yaml.xgen", "eval"),
    ("{moduleId}/auth/_{moduleName}.action-auth.xml.xgen", "unsupported-tag"),
    ("{moduleId}/auth/{moduleName}.action-auth.xml.xgen", "eval"),
    (
      "{moduleId}/pages/{metaInfo.forEntity}{metaInfo.baseObjName}/_gen/_{metaInfo.objName}.view.xml.xgen",
      "unsupported-tag",
    ),
    (
      "{moduleId}/pages/{metaInfo.forEntity}{metaInfo.baseObjName}/main.page.yaml.xgen",
      "unsupported-tag",
    ),
    (
      "{moduleId}/pages/{metaInfo.forEntity}{metaInfo.baseObjName}/picker.page.yaml.xgen",
      "unsupported-tag",
    ),
    (
      "{moduleId}/pages/{metaInfo.forEntity}{metaInfo.baseObjName}/{metaInfo.objName}.view.xml.xgen",
      "unsupported-tag",
    ),
    (
      "{moduleId}/pages/{metaInfo.objName}/_gen/_{metaInfo.objName}.view.xml.xgen",
      "unsupported-tag",
    ),
    (
      "{moduleId}/pages/{metaInfo.objName}/main.page.yaml.xgen", "unsupported-tag",
    ),
    (
      "{moduleId}/pages/{metaInfo.objName}/picker.page.yaml.xgen", "unsupported-tag",
    ),
    (
      "{moduleId}/pages/{metaInfo.objName}/{metaInfo.objName}.view.xml.xgen", "unsupported-tag",
    ),
    (
      "nop/templates/orm/deploy/sql/{dialect}/_add_tenant_{appName}.sql.xgen", "unsupported-tag",
    ),
    (
      "nop/templates/orm/deploy/sql/{dialect}/_create_{appName}.sql.xgen", "unsupported-tag",
    ),
    (
      "nop/templates/orm/deploy/sql/{dialect}/_drop_{appName}.sql.xgen", "unsupported-tag",
    ),
    ("nop/templates/orm/pom.xml.xgen", "syntax"),
    (
      "nop/templates/orm/{!!useCoreModule}{appName}-core/src/main/java/{basePackagePath}/core/_{moduleClassPrefix}CoreConstants.java.xgen",
      "unsupported-tag",
    ),
    (
      "nop/templates/orm/{!!useCoreModule}{appName}-core/src/main/java/{basePackagePath}/core/{moduleClassPrefix}CoreConstants.java.xgen",
      "eval",
    ),
    (
      "nop/templates/orm/{!disableWebModule}{appName}-web/pom.xml.xgen", "syntax",
    ),
    (
      "nop/templates/orm/{!disableWebModule}{appName}-web/precompile/gen-page.xgen.xgen",
      "eval",
    ),
    (
      "nop/templates/orm/{!disableWebModule}{appName}-web/precompile2/gen-i18n.xgen.xgen",
      "eval",
    ),
    (
      "nop/templates/orm/{!disableWebModule}{appName}-web/src/test/java/{basePackagePath}/web/{moduleClassPrefix}WebCodeGen.java.xgen",
      "eval",
    ),
    (
      "nop/templates/orm/{!disableWebModule}{appName}-web/src/test/java/{basePackagePath}/web/{moduleClassPrefix}WebPagesTest.java.xgen",
      "eval",
    ),
    ("nop/templates/orm/{appName}-api/pom.xml.xgen", "syntax"),
    ("nop/templates/orm/{appName}-app/pom.xml.xgen", "syntax"),
    (
      "nop/templates/orm/{appName}-app/src/main/docker/Dockerfile.jvm.xgen", "eval",
    ),
    (
      "nop/templates/orm/{appName}-app/src/main/docker/Dockerfile.legacy-jar.xgen",
      "eval",
    ),
    (
      "nop/templates/orm/{appName}-app/src/main/docker/Dockerfile.native-micro.xgen",
      "eval",
    ),
    (
      "nop/templates/orm/{appName}-app/src/main/docker/Dockerfile.native.xgen", "eval",
    ),
    (
      "nop/templates/orm/{appName}-app/src/main/java/{basePackagePath}/app/{moduleClassPrefix}Application.java.xgen",
      "eval",
    ),
    ("{moduleId}/auth/app.action-auth.xml.xgen", "eval"),
    ("{moduleId}/auth/app.data-auth.xml.xgen", "unsupported-tag"),
    (
      "nop/templates/orm/{appName}-app/src/main/resources/application.yaml.xgen",
      "syntax",
    ),
    ("nop/templates/orm/{appName}-codegen/pom.xml.xgen", "syntax"),
    (
      "nop/templates/orm/{appName}-codegen/postcompile/gen-orm.xgen.xgen", "eval",
    ),
    (
      "nop/templates/orm/{appName}-codegen/src/test/java/{basePackagePath}/codegen/{moduleClassPrefix}CodeGen.java.xgen",
      "eval",
    ),
    ("nop/templates/orm/{appName}-dao/pom.xml.xgen", "syntax"),
    (
      "nop/templates/orm/{appName}-dao/src/main/java/{basePackagePath}/biz/{!entityModel.notGenCode}I{entityModel.shortName}Biz.java.xgen",
      "eval",
    ),
    (
      "nop/templates/orm/{appName}-dao/src/main/java/{basePackagePath}/dao/_{moduleClassPrefix}DaoConstants.java.xgen",
      "unsupported-tag",
    ),
    (
      "nop/templates/orm/{appName}-dao/src/main/java/{basePackagePath}/dao/mapper/{!!entityModel.tagSet.@mapper}{entityModel.shortName}Mapper.java.xgen",
      "eval",
    ),
    (
      "nop/templates/orm/{appName}-dao/src/main/java/{basePackagePath}/dao/{moduleClassPrefix}DaoConstants.java.xgen",
      "eval",
    ),
    ("{moduleId}/beans/_dao.beans.xml.xgen", "syntax"),
    ("{moduleId}/orm/app.orm.xml.xgen", "eval"),
    ("{moduleId}/orm/{deltaDir}/_app.orm.xml.xgen", "unsupported-tag"),
    (
      "{moduleId}/sql/{!!entityModel.tagSet.@mapper}{entityModel.shortName}.sql-lib.xml.xgen",
      "eval",
    ),
    ("nop/templates/orm/{appName}-meta/pom.xml.xgen", "syntax"),
    (
      "nop/templates/orm/{appName}-meta/postcompile/gen-crud-api.xgen.xgen", "eval",
    ),
    ("nop/templates/orm/{appName}-meta/postcompile/gen-i18n.xgen.xgen", "eval"),
    ("nop/templates/orm/{appName}-meta/precompile/gen-meta.xgen.xgen", "eval"),
    ("dict/{dict.name}.dict.yaml.xgen", "syntax"),
    ("nop/templates/orm/{appName}-service/pom.xml.xgen", "syntax"),
    (
      "nop/templates/orm/{appName}-service/src/main/java/{basePackagePath}/service/entity/{!entityModel.notGenCode}{entityModel.shortName}BizModel.java.xgen",
      "eval",
    ),
    (
      "nop/templates/orm/{appName}-service/src/main/java/{basePackagePath}/service/{moduleClassPrefix}Configs.java.xgen",
      "eval",
    ),
    (
      "nop/templates/orm/{appName}-service/src/main/java/{basePackagePath}/service/{moduleClassPrefix}Constants.java.xgen",
      "eval",
    ),
    (
      "nop/templates/orm/{appName}-service/src/main/java/{basePackagePath}/service/{moduleClassPrefix}Errors.java.xgen",
      "eval",
    ),
    ("{moduleId}/beans/_service.beans.xml.xgen", "unsupported-tag"),
    (
      "{moduleId}/model/{!entityModel.notGenCode}{entityModel.shortName}/_{entityModel.shortName}.xbiz.xgen",
      "eval",
    ),
    (
      "{moduleId}/model/{!entityModel.notGenCode}{entityModel.shortName}/{entityModel.shortName}.xbiz.xgen",
      "eval",
    ),
    (
      "nop/templates/xdsl/src/main/java/{objMeta.packagePath}/_gen/_{objSchema.simpleClassName}.java.xgen",
      "unsupported-tag",
    ),
    (
      "nop/templates/xdsl/src/main/java/{objMeta.packagePath}/{objSchema.simpleClassName}.java.xgen",
      "eval",
    ),
    ("test/gen/web.i18n.yaml.xgen", "eval"),
    ("test/tpls/{child}/_child.txt.xgen", "eval"),
    ("test/tpls/{child}/{deltaDir}/{sub}.txt.xgen", "eval"),
    ("test/tpls/{child}/{disabled}/disabled.txt.xgen", "eval"),
    ("test/tpls/{child}/{disabled}date2.txt.xgen", "eval"),
    ("test/tpls/{child}/{enabled}/_gen/date.txt.xgen", "eval"),
    ("test/tpls/{child}/{enabled}/enabled.txt.xgen", "eval"),
    ("test/tpls/{child}/{enabled}date1.txt.xgen", "eval"),
    (
      "{moduleId}/mapper/_gen/_{entityModel.shortName}.mapper.xml.xgen", "unsupported-tag",
    ),
    ("{moduleId}/mapper/{entityModel.shortName}.mapper.xml.xgen", "eval"),
    ("test/xlang/e2e/negatives/build-time.xgen", "unsupported-tag"),
    ("{metaModel.name}/_main.page.json5.xgen", "eval"),
  ]
}

///|
/// `xlib` 族 src 负锚冻结表（relPath → 负例类别；逐件 unique carrier =
/// `xlib:<relPath>:<class>`，WI16 forward-booking 升旗）。
fn xlib_negative_classes() -> Array[(String, String)] {
  [
    ("nop/ai/xlib/ai-coder.xlib", "syntax"),
    ("nop/ai/xlib/ai.xlib", "syntax"),
    ("nop/batch/xlib/batch-gen.xlib", "syntax"),
    ("nop/batch/xlib/batch-record.xlib", "syntax"),
    ("nop/batch/xlib/batch.xlib", "syntax"),
    ("nop/rpc/xlib/rpc.xlib", "syntax"),
    ("nop/wf/xlib/dingflow-gen.xlib", "syntax"),
    ("nop/plugin/xlib/plugin.xlib", "syntax"),
    ("_delta/default/nop/core/xlib/meta-gen.xlib", "syntax"),
    ("test/reference/a.xlib", "syntax"),
    ("nop/auth/xlib/test.xlib", "syntax"),
    ("_delta/default/nop/core/xlib/meta-reload.xlib", "syntax"),
    ("nop/excel/xlib/imp-gen.xlib", "syntax"),
    ("nop/ooxml/xlib/docx-gen.xlib", "syntax"),
    ("nop/test/orm-docx.xlib", "syntax"),
    ("nop/web/xlib/ofd-gen.xlib", "syntax"),
    ("nop/web/xlib/api-web.xlib", "syntax"),
    ("nop/web/xlib/control.xlib", "syntax"),
    ("nop/web/xlib/flux-control.xlib", "syntax"),
    ("nop/web/xlib/flux-web.xlib", "syntax"),
    ("nop/web/xlib/std.xlib", "syntax"),
    ("nop/web/xlib/view-gen.xlib", "syntax"),
    ("nop/web/xlib/web.xlib", "syntax"),
    ("nop/test/xlib/my.xlib", "syntax"),
    ("nop/codegen/xlib/gen.xlib", "syntax"),
    ("nop/codegen/xlib/meta-gen.xlib", "syntax"),
    ("nop/codegen/xlib/run.xlib", "syntax"),
    ("nop/codegen/xlib/web-gen.xlib", "syntax"),
    ("nop/templates/xdsl/@lib/gen-xdsl.xlib", "syntax"),
    ("nop/core/xlib/file.xlib", "syntax"),
    ("xlib/mapper-gen.xlib", "syntax"),
    ("xlib/orm-gen.xlib", "syntax"),
    ("nop/record/xlib/record-mapping-gen.xlib", "syntax"),
    ("test/xlang/e2e/e2e.xlib", "syntax"),
    ("test/xlang-java-gen/tags.xlib", "syntax"),
    ("nop/core/xlib/bean-gen.xlib", "syntax"),
    ("nop/core/xlib/biz!check.xlib", "syntax"),
    ("nop/core/xlib/biz!filter.xlib", "syntax"),
    ("nop/core/xlib/biz!value.xlib", "syntax"),
    ("nop/core/xlib/biz!when.xlib", "syntax"),
    ("nop/core/xlib/biz-gen.xlib", "syntax"),
    ("nop/core/xlib/biz.xlib", "syntax"),
    ("nop/core/xlib/dsl-gen.xlib", "syntax"),
    ("nop/core/xlib/filter.xlib", "syntax"),
    ("nop/core/xlib/meta-gen.xlib", "syntax"),
    ("nop/core/xlib/meta-prop.xlib", "syntax"),
    ("test/cond.xlib", "syntax"),
    ("test/my-ext.xlib", "syntax"),
    ("test/my.xlib", "syntax"),
    ("nop/db-migration/xlib/lock.xlib", "syntax"),
    ("nop/db-migration/xlib/lock_es.xlib", "syntax"),
    ("nop/orm/xlib/dao.xlib", "syntax"),
    ("nop/orm/xlib/ddl/ddl.xlib", "syntax"),
    ("nop/orm/xlib/ddl/ddl_duckdb.xlib", "syntax"),
    ("nop/orm/xlib/ddl/ddl_h2.xlib", "syntax"),
    ("nop/orm/xlib/ddl/ddl_mariadb.xlib", "syntax"),
    ("nop/orm/xlib/ddl/ddl_mssql.xlib", "syntax"),
    ("nop/orm/xlib/ddl/ddl_mysql.xlib", "syntax"),
    ("nop/orm/xlib/ddl/ddl_mysql5.7.xlib", "syntax"),
    ("nop/orm/xlib/ddl/ddl_oracle.xlib", "syntax"),
    ("nop/orm/xlib/ddl/ddl_postgresql.xlib", "syntax"),
    ("nop/orm/xlib/orm-docx.xlib", "syntax"),
    ("nop/orm/xlib/orm-gen.xlib", "syntax"),
    ("nop/orm/xlib/pdman.xlib", "syntax"),
    ("nop/orm/xlib/sql.xlib", "syntax"),
    ("nop/report/xlib/xpt-rt.xlib", "syntax"),
    ("nop/report/xlib/xpt.xlib", "syntax"),
    ("report/report.xlib", "syntax"),
    ("nop/report/xlib/docx-gen.xlib", "syntax"),
    ("nop/rule/xlib/rule.xlib", "syntax"),
    ("nop/auth/xlib/auth-gen.xlib", "syntax"),
    ("nop/biz/xlib/bo-gen.xlib", "syntax"),
    ("nop/biz/xlib/bo.xlib", "syntax"),
    ("nop/task/xlib/file-utils.xlib", "syntax"),
    ("nop/task/xlib/task-gen.xlib", "syntax"),
    ("nop/task/xlib/task.xlib", "syntax"),
    ("nop/test/test.xlib", "syntax"),
    ("nop/shell/xlib/shell.xlib", "syntax"),
    ("nop/wf/ai/xlib/wf-ai.xlib", "syntax"),
    ("nop/wf/xlib/dingflow-tran.xlib", "syntax"),
    ("nop/wf/xlib/oa.xlib", "syntax"),
    ("nop/wf/xlib/wf-actor.xlib", "syntax"),
    ("nop/wf/xlib/wf-approval.xlib", "syntax"),
    ("nop/wf/xlib/wf-gen.xlib", "syntax"),
    ("nop/wf/xlib/wf-vote.xlib", "syntax"),
    ("nop/wf/xlib/beeflow.xlib", "syntax"),
    ("nop/wf/xlib/dingflow-gen.xlib", "syntax"),
  ]
}

///|
/// `xrun` 族 src 负锚冻结表（relPath → 负例类别；逐件 unique carrier =
/// `xrun:<relPath>:<class>`，WI16 forward-booking 升旗）。
fn xrun_negative_classes() -> Array[(String, String)] {
  [
    ("nop/ai/templates/ai-project/@init.xrun", "unsupported-tag"),
    ("nop/templates/antlr/@init.xrun", "unsupported-tag"),
    ("nop/templates/api-web/@init.xrun", "unsupported-tag"),
    ("nop/templates/api/@init.xrun", "unsupported-tag"),
    ("nop/templates/ast/@init.xrun", "unsupported-tag"),
    ("nop/templates/backend/@init.xrun", "gxrun-output"),
    ("nop/templates/backend/c-impl.xrun", "unsupported-tag"),
    ("nop/templates/crud-api/@init.xrun", "unsupported-tag"),
    ("nop/templates/dyn-web/@init.xrun", "unsupported-tag"),
    ("nop/templates/dyn-web/{moduleId}/a-impl.xrun", "unsupported-tag"),
    ("nop/templates/dyn/@init.xrun", "unsupported-tag"),
    ("nop/templates/i18n/@init.xrun", "unsupported-tag"),
    ("nop/templates/meta-delta/@init.xrun", "gxrun-output"),
    ("_delta/{deltaDir}/gen-meta.xrun", "syntax"),
    ("nop/templates/meta/@init.xrun", "gxrun-output"),
    ("nop/templates/orm-dao/@init.xrun", "gxrun-output"),
    ("nop/templates/orm-dao/x_impl.xrun", "unsupported-tag"),
    ("nop/templates/orm-delta/@init.xrun", "gxrun-output"),
    ("nop/templates/orm-delta/src/main/java/impl.xrun", "syntax"),
    ("_delta/{deltaDir}/impl.xrun", "syntax"),
    ("nop/templates/orm-entity/@init.xrun", "unsupported-tag"),
    ("nop/templates/orm-model/@init.xrun", "gxrun-output"),
    ("nop/templates/orm-web/@init.xrun", "unsupported-tag"),
    ("nop/templates/orm/@init.xrun", "gxrun-output"),
    ("nop/templates/orm/{appName}-dao/src/main/java/impl.xrun", "syntax"),
    ("nop/templates/xdsl/@init.xrun", "unsupported-tag"),
    ("test/tpls/@init.xrun", "unsupported-tag"),
    ("demo/templates/boot/@init.xrun", "unsupported-tag"),
    ("test/xlang/e2e/negatives/init.xrun", "unsupported-tag"),
    ("demo/templates/orm/@init.xrun", "gxrun-output"),
    ("nop/test/meta-web/@init.xrun", "unsupported-tag"),
  ]
}

///|
/// `xtask` 族 src 负锚冻结表（relPath → 负例类别；逐件 unique carrier =
/// `xtask:<relPath>:<class>`，WI16 forward-booking 升旗）。
fn xtask_negative_classes() -> Array[(String, String)] {
  [
    ("test/xlang/e2e/negatives/task.xtask", "unsupported-tag"),
    ("test/tasks/a.xtask", "unsupported-tag"),
  ]
}

///|
/// `flux` 族 src 负锚冻结表（relPath → 负例类别；逐件 unique carrier =
/// `flux:<relPath>:<class>`，WI16 forward-booking 升旗）。
fn flux_negative_classes() -> Array[(String, String)] {
  [
    ("nop/auth/pages/NopAuthUser/demo.flux.yaml", "yaml-dialect"),
    ("nop/demo/pages/Demo/edit-validator.flux.yaml", "yaml-dialect"),
    ("nop/demo/pages/Demo/test-validator.flux.yaml", "yaml-dialect"),
    ("nop/search/pages/SearchEngine/api-demo.flux.yaml", "yaml-dialect"),
  ]
}

///|
/// `prompt` 族 src 负锚冻结表（relPath → 负例类别；逐件 unique carrier =
/// `prompt:<relPath>:<class>`，WI16 forward-booking 升旗）。
fn prompt_negative_classes() -> Array[(String, String)] {
  [
    (
      "nop/ai/prompts/coder/analyze-code.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/analyze-image.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    ("nop/ai/prompts/coder/api-design.prompt.yaml", "yaml-block-scalar-dialect"),
    (
      "nop/ai/prompts/coder/check-api-model.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/check-dsl-return.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/check-markdown.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    ("nop/ai/prompts/coder/check-menu.prompt.yaml", "yaml-block-scalar-dialect"),
    ("nop/ai/prompts/coder/check-orm.prompt.yaml", "yaml-block-scalar-dialect"),
    (
      "nop/ai/prompts/coder/check-simple-api-model.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    ("nop/ai/prompts/coder/check-task.prompt.yaml", "yaml-block-scalar-dialect"),
    (
      "nop/ai/prompts/coder/data-falsification.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/db-design-prompts.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/db-detail-design.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/ddd-aggregate-root.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    ("nop/ai/prompts/coder/eql-query.prompt.yaml", "yaml-block-scalar-dialect"),
    (
      "nop/ai/prompts/coder/expand-module-requirements.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/extract-report-tpl.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/extract-xdef.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/form-design.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    ("nop/ai/prompts/coder/gen-antlr4.prompt.yaml", "yaml-block-scalar-dialect"),
    ("nop/ai/prompts/coder/gen-ast.prompt.yaml", "yaml-block-scalar-dialect"),
    (
      "nop/ai/prompts/coder/gen-test-data-for-record-mapping.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/grid-design.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/menu-design.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    ("nop/ai/prompts/coder/orm-design.prompt.yaml", "yaml-block-scalar-dialect"),
    (
      "nop/ai/prompts/coder/refactor-requirements.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/refine-orm-design.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/service-method-dsl.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/service-method-java.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/service-method-python.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/service-method-task.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/coder/translate-i18n.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    ("nop/ai/prompts/coder/unit-test.prompt.yaml", "yaml-block-scalar-dialect"),
    (
      "nop/ai/prompts/coder/validate-site-resource.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/sql/data-summarization.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/sql/followup-questions.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/sql/question-from-sql.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/sql/question-rewriting.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/sql/sql-assistant.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/sql/sql-generation.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/summary/code-summary.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/summary/dir-chunk-summary.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/summary/dir-final-summary.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/summary/file-chunk-summary.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/summary/file-final-summary.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/summary/file-simple-summary.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/summary/file-summary.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    ("test/ai/execute-wiring.prompt.yaml", "yaml-block-scalar-dialect"),
    ("test/invalid.prompt.yaml", "yaml-block-scalar-dialect"),
    (
      "nop/ai/prompts/advisor/long-term-memory.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    ("nop/ai/prompts/advisor/memory.prompt.yaml", "yaml-block-scalar-dialect"),
    (
      "nop/ai/prompts/advisor/question-answer.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/deepwiki/generate-mindmap.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/deepwiki/generate-readme.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/deepwiki/repository-classification.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/deepwiki/simiplify-file-tree.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    ("nop/ai/prompts/format/json.prompt.yaml", "yaml-block-scalar-dialect"),
    ("nop/ai/prompts/format/list.prompt.yaml", "yaml-block-scalar-dialect"),
    ("nop/ai/prompts/i18n-translate.prompt.yaml", "yaml-block-scalar-dialect"),
    (
      "nop/ai/prompts/rag/empty-context.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/rag/query-compress.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    ("nop/ai/prompts/rag/query-expand.prompt.yaml", "yaml-block-scalar-dialect"),
    (
      "nop/ai/prompts/rag/query-rewrite.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/rag/query-translate.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    ("nop/ai/prompts/rag/query.prompt.yaml", "yaml-block-scalar-dialect"),
    (
      "nop/ai/prompts/system/gen-for-mode.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/translate/improve.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/translate/improve0.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/translate/reflection.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/translate/translate-chunk.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    (
      "nop/ai/prompts/translate/translate0.prompt.yaml", "yaml-block-scalar-dialect",
    ),
    ("nop/ai/prompts/translate2.prompt.yaml", "yaml-block-scalar-dialect"),
    ("nop/ai/prompts/translate3.prompt.yaml", "yaml-block-scalar-dialect"),
    ("nop/ai/prompts/translate4.prompt.yaml", "yaml-block-scalar-dialect"),
  ]
}

///|
test "xpl corpus closure 190: src 95 embedded full, build 95 registered carrier (count-only), three-way count identity" {
  let items = xpl_corpus_items()
  assert_eq(items.length(), EXPECTED_XPL_SRC_COUNT)
  assert_eq(items.length(), 95)
  assert_eq(EXPECTED_XPL_COUNT, 190)
  assert_eq(EXPECTED_XPL_BUILD_COUNT, 95)
  assert_eq(
    EXPECTED_XPL_SRC_COUNT + EXPECTED_XPL_BUILD_COUNT,
    EXPECTED_XPL_COUNT,
  )
  let row = match classify_family("xpl") {
    Ok(r) => r
    Err(_) => fail("classify_family(xpl) failed")
  }
  assert_eq(row.total, EXPECTED_XPL_COUNT)
  assert_eq(row.src, EXPECTED_XPL_SRC_COUNT)
  assert_eq(row.build, EXPECTED_XPL_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(
    row.owner,
    "nop-model-compat WI15（模板/表达式求值面=内核/dsl 既有承载）",
  )
}

///|
test "xgen corpus closure 282: src 142 embedded full, build 140 registered carrier (count-only), three-way count identity" {
  let items = xgen_corpus_items()
  assert_eq(items.length(), EXPECTED_XGEN_SRC_COUNT)
  assert_eq(items.length(), 142)
  assert_eq(EXPECTED_XGEN_COUNT, 282)
  assert_eq(EXPECTED_XGEN_BUILD_COUNT, 140)
  assert_eq(
    EXPECTED_XGEN_SRC_COUNT + EXPECTED_XGEN_BUILD_COUNT,
    EXPECTED_XGEN_COUNT,
  )
  let row = match classify_family("xgen") {
    Ok(r) => r
    Err(_) => fail("classify_family(xgen) failed")
  }
  assert_eq(row.total, EXPECTED_XGEN_COUNT)
  assert_eq(row.src, EXPECTED_XGEN_SRC_COUNT)
  assert_eq(row.build, EXPECTED_XGEN_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.owner, "nop-model-compat WI15（同 xpl）")
}

///|
test "xlib corpus closure 173: src 88 embedded full, build 85 registered carrier (count-only), three-way count identity" {
  let items = xlib_corpus_items()
  assert_eq(items.length(), EXPECTED_XLIB_SRC_COUNT)
  assert_eq(items.length(), 88)
  assert_eq(EXPECTED_XLIB_COUNT, 173)
  assert_eq(EXPECTED_XLIB_BUILD_COUNT, 85)
  assert_eq(
    EXPECTED_XLIB_SRC_COUNT + EXPECTED_XLIB_BUILD_COUNT,
    EXPECTED_XLIB_COUNT,
  )
  let row = match classify_family("xlib") {
    Ok(r) => r
    Err(_) => fail("classify_family(xlib) failed")
  }
  assert_eq(row.total, EXPECTED_XLIB_COUNT)
  assert_eq(row.src, EXPECTED_XLIB_SRC_COUNT)
  assert_eq(row.build, EXPECTED_XLIB_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.owner, "nop-model-compat WI15")
}

///|
test "xjs corpus closure 461: src 231 embedded full, build 230 registered carrier (count-only), three-way count identity" {
  let items = xjs_corpus_items()
  assert_eq(items.length(), EXPECTED_XJS_SRC_COUNT)
  assert_eq(items.length(), 231)
  assert_eq(EXPECTED_XJS_COUNT, 461)
  assert_eq(EXPECTED_XJS_BUILD_COUNT, 230)
  assert_eq(
    EXPECTED_XJS_SRC_COUNT + EXPECTED_XJS_BUILD_COUNT,
    EXPECTED_XJS_COUNT,
  )
  let row = match classify_family("xjs") {
    Ok(r) => r
    Err(_) => fail("classify_family(xjs) failed")
  }
  assert_eq(row.total, EXPECTED_XJS_COUNT)
  assert_eq(row.src, EXPECTED_XJS_SRC_COUNT)
  assert_eq(row.build, EXPECTED_XJS_BUILD_COUNT)
  assert_eq(row.classes, ["full-load", "eval"])
  assert_eq(row.owner, "nop-model-compat WI15；eval → nop-dsl-compat WI8")
}

///|
test "xrun corpus closure 63: src 32 embedded full, build 31 registered carrier (count-only), three-way count identity" {
  let items = xrun_corpus_items()
  assert_eq(items.length(), EXPECTED_XRUN_SRC_COUNT)
  assert_eq(items.length(), 32)
  assert_eq(EXPECTED_XRUN_COUNT, 63)
  assert_eq(EXPECTED_XRUN_BUILD_COUNT, 31)
  assert_eq(
    EXPECTED_XRUN_SRC_COUNT + EXPECTED_XRUN_BUILD_COUNT,
    EXPECTED_XRUN_COUNT,
  )
  let row = match classify_family("xrun") {
    Ok(r) => r
    Err(_) => fail("classify_family(xrun) failed")
  }
  assert_eq(row.total, EXPECTED_XRUN_COUNT)
  assert_eq(row.src, EXPECTED_XRUN_SRC_COUNT)
  assert_eq(row.build, EXPECTED_XRUN_BUILD_COUNT)
  assert_eq(row.classes, ["full-load", "eval"])
  assert_eq(row.owner, "nop-model-compat WI15；eval → nop-dsl-compat WI8")
}

///|
test "xtask corpus closure 6: src 3 embedded full, build 3 registered carrier (count-only), three-way count identity" {
  let items = xtask_corpus_items()
  assert_eq(items.length(), EXPECTED_XTASK_SRC_COUNT)
  assert_eq(items.length(), 3)
  assert_eq(EXPECTED_XTASK_COUNT, 6)
  assert_eq(EXPECTED_XTASK_BUILD_COUNT, 3)
  assert_eq(
    EXPECTED_XTASK_SRC_COUNT + EXPECTED_XTASK_BUILD_COUNT,
    EXPECTED_XTASK_COUNT,
  )
  let row = match classify_family("xtask") {
    Ok(r) => r
    Err(_) => fail("classify_family(xtask) failed")
  }
  assert_eq(row.total, EXPECTED_XTASK_COUNT)
  assert_eq(row.src, EXPECTED_XTASK_SRC_COUNT)
  assert_eq(row.build, EXPECTED_XTASK_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.owner, "nop-model-compat WI15（同 xpl）")
}

///|
test "flux corpus closure 28: src 14 embedded full, build 14 registered carrier (count-only), three-way count identity" {
  let items = flux_corpus_items()
  assert_eq(items.length(), EXPECTED_FLUX_SRC_COUNT)
  assert_eq(items.length(), 14)
  assert_eq(EXPECTED_FLUX_COUNT, 28)
  assert_eq(EXPECTED_FLUX_BUILD_COUNT, 14)
  assert_eq(
    EXPECTED_FLUX_SRC_COUNT + EXPECTED_FLUX_BUILD_COUNT,
    EXPECTED_FLUX_COUNT,
  )
  let row = match classify_family("flux") {
    Ok(r) => r
    Err(_) => fail("classify_family(flux) failed")
  }
  assert_eq(row.total, EXPECTED_FLUX_COUNT)
  assert_eq(row.src, EXPECTED_FLUX_SRC_COUNT)
  assert_eq(row.build, EXPECTED_FLUX_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.owner, "nop-model-compat WI15（同 xpl）")
}

///|
test "prompt corpus closure 148: src 74 embedded full, build 74 registered carrier (count-only), three-way count identity" {
  let items = prompt_corpus_items()
  assert_eq(items.length(), EXPECTED_PROMPT_SRC_COUNT)
  assert_eq(items.length(), 74)
  assert_eq(EXPECTED_PROMPT_COUNT, 148)
  assert_eq(EXPECTED_PROMPT_BUILD_COUNT, 74)
  assert_eq(
    EXPECTED_PROMPT_SRC_COUNT + EXPECTED_PROMPT_BUILD_COUNT,
    EXPECTED_PROMPT_COUNT,
  )
  let row = match classify_family("prompt") {
    Ok(r) => r
    Err(_) => fail("classify_family(prompt) failed")
  }
  assert_eq(row.total, EXPECTED_PROMPT_COUNT)
  assert_eq(row.src, EXPECTED_PROMPT_SRC_COUNT)
  assert_eq(row.build, EXPECTED_PROMPT_BUILD_COUNT)
  assert_eq(row.classes, ["full-load"])
  assert_eq(row.owner, "nop-model-compat WI15（同 xpl）")
}

///|
test "xpl src 95 full load via parse_model_text: 4 green + 91 builtin-face negatives (zero sampling)" {
  let negs = xpl_negative_classes()
  let mut green = 0
  for it in xpl_corpus_items() {
    assert_eq(sha256_hex(it.text), it.sha256)
    match template_negative(negs, it.rel_path) {
      Some(kind) => {
        assert_false(xpl_corpus_model(it.text) is Some(_))
        assert_eq(kind, "unsupported-tag")
      }
      None =>
        match xpl_corpus_model(it.text) {
          Some(_) => green = green + 1
          None => fail("xpl item not loadable: " + it.rel_path)
        }
    }
  }
  assert_eq(green, 4)
  assert_eq(negs.length(), 91)
}

///|
test "xlib src 88 full load via parse_xlib_text: 1 declaration-face green + 87 syntax negatives (zero sampling)" {
  let negs = xlib_negative_classes()
  let mut green = 0
  for it in xlib_corpus_items() {
    assert_eq(sha256_hex(it.text), it.sha256)
    match template_negative(negs, it.rel_path) {
      Some(kind) => {
        assert_false(xlib_corpus_lib(it.text) is Some(_))
        assert_eq(kind, "syntax")
      }
      None =>
        match xlib_corpus_lib(it.text) {
          Some(_) => green = green + 1
          None => fail("xlib item not loadable: " + it.rel_path)
        }
    }
  }
  assert_eq(green, 1)
  assert_eq(negs.length(), 87)
}

///|
test "xgen src 142 full render via render_gen_dir: 7 green with shape anchors + 135 classified negatives (OQ1 render-product reconciliation, zero sampling)" {
  let negs = xgen_negative_classes()
  let mut green = 0
  let shapes : Map[String, Int32] = Map([])
  for it in xgen_corpus_items() {
    assert_eq(sha256_hex(it.text), it.sha256)
    match template_negative(negs, it.rel_path) {
      Some(kind) => {
        let r = xgen_corpus_render(it.text)
        assert_false(r.ok)
        assert_eq(r.err_kind, kind)
      }
      None => {
        let r = xgen_corpus_render(it.text)
        assert_true(r.ok)
        assert_eq(r.file, "tpl.xgen")
        let shape = "out" +
          r.output_count.to_string() +
          ":copied" +
          r.copied_count.to_string()
        shapes[shape] = shapes.get(shape).unwrap_or(0) + 1
        green = green + 1
      }
    }
  }
  assert_eq(green, 7)
  assert_eq(negs.length(), 135)
  assert_eq(shapes.get("out0:copied0").unwrap_or(0), 3)
  assert_eq(shapes.get("out1:copied0").unwrap_or(0), 4)
}

///|
test "xrun src 32 full render via render_gen_dir: 1 green + 31 negatives incl. 8 not-allow-output rejects [V] (zero sampling)" {
  let negs = xrun_negative_classes()
  let mut green = 0
  let mut gxrun = 0
  for it in xrun_corpus_items() {
    assert_eq(sha256_hex(it.text), it.sha256)
    match template_negative(negs, it.rel_path) {
      Some(kind) => {
        let r = xrun_corpus_render(it.text)
        assert_false(r.ok)
        assert_eq(r.err_kind, kind)
        if kind == "gxrun-output" {
          gxrun = gxrun + 1
        }
      }
      None => {
        let r = xrun_corpus_render(it.text)
        assert_true(r.ok)
        green = green + 1
      }
    }
  }
  assert_eq(green, 1)
  assert_eq(negs.length(), 31)
  assert_eq(gxrun, 8)
}

///|
test "xtask src 3 full load via parse_model_text: 1 green + 2 builtin-face negatives (zero sampling)" {
  let negs = xtask_negative_classes()
  let mut green = 0
  for it in xtask_corpus_items() {
    assert_eq(sha256_hex(it.text), it.sha256)
    match template_negative(negs, it.rel_path) {
      Some(kind) => {
        assert_false(xpl_corpus_model(it.text) is Some(_))
        assert_eq(kind, "unsupported-tag")
      }
      None =>
        match xpl_corpus_model(it.text) {
          Some(_) => green = green + 1
          None => fail("xtask item not loadable: " + it.rel_path)
        }
    }
  }
  assert_eq(green, 1)
  assert_eq(negs.length(), 2)
}

///|
test "flux src 14 full load via yaml subset: 10 map green + 4 dialect negatives (zero sampling)" {
  let negs = flux_negative_classes()
  let mut green = 0
  for it in flux_corpus_items() {
    assert_eq(sha256_hex(it.text), it.sha256)
    match template_negative(negs, it.rel_path) {
      Some(kind) => {
        assert_false(yaml_corpus_value(it.text) is Some(_))
        assert_eq(kind, "yaml-dialect")
      }
      None =>
        match yaml_corpus_value(it.text) {
          Some(v) => {
            assert_eq(
              match v {
                @vae.VMap(_) => "map"
                _ => "other"
              },
              "map",
            )
            green = green + 1
          }
          None => fail("flux item not parseable: " + it.rel_path)
        }
    }
  }
  assert_eq(green, 10)
  assert_eq(negs.length(), 4)
}

///|
test "prompt src 74 full load via yaml subset: 0 green + 74 block/folded-scalar dialect negatives (OQ3 unique-carrier subset, zero sampling)" {
  let negs = prompt_negative_classes()
  let mut red = 0
  for it in prompt_corpus_items() {
    assert_eq(sha256_hex(it.text), it.sha256)
    match template_negative(negs, it.rel_path) {
      Some(kind) => {
        assert_false(yaml_corpus_value(it.text) is Some(_))
        assert_eq(kind, "yaml-block-scalar-dialect")
        red = red + 1
      }
      None => fail("prompt item lacks frozen dialect carrier: " + it.rel_path)
    }
  }
  assert_eq(red, 74)
  assert_eq(negs.length(), 74)
}

///|
test "xjs src 231 text observable face: 231 nonempty .lib.xjs, gen-extends 225 + plain 6 anchors (OQ2 sampled caliber, zero sampling)" {
  let mut nonempty = 0
  let mut gen_ext = 0
  let plain : Array[String] = []
  for it in xjs_corpus_items() {
    assert_eq(sha256_hex(it.text), it.sha256)
    assert_true(it.rel_path.has_suffix(".lib.xjs"))
    if it.text.length() > 0 {
      nonempty = nonempty + 1
    }
    if it.text.contains("@x:gen-extends") {
      gen_ext = gen_ext + 1
    } else {
      plain.push(it.rel_path)
    }
  }
  assert_eq(nonempty, 231)
  assert_eq(gen_ext, 225)
  assert_eq(plain.length(), 6)
  assert_true(plain.contains("nop/auth/pages/DemoPage/demo.lib.xjs"))
  assert_true(plain.contains("nop/auth/pages/DemoPage/sub.lib.xjs"))
  assert_true(plain.contains("nop/js/test-demo.lib.xjs"))
  assert_true(plain.contains("nop/wf/designer/dingflow.lib.xjs"))
  assert_true(plain.contains("nop/wf/pages/NopWfDefinition/ofd-models.lib.xjs"))
  assert_true(plain.contains("nop/wf/test/gen-error.lib.xjs"))
}

///|
test "eight-family aggregate closure 1351 (src 679 + build 672) + owner-label row identity (fail-closed)" {
  assert_eq(
    EXPECTED_XPL_COUNT +
    EXPECTED_XGEN_COUNT +
    EXPECTED_XLIB_COUNT +
    EXPECTED_XJS_COUNT +
    EXPECTED_XRUN_COUNT +
    EXPECTED_XTASK_COUNT +
    EXPECTED_FLUX_COUNT +
    EXPECTED_PROMPT_COUNT,
    1351,
  )
  assert_eq(
    EXPECTED_XPL_SRC_COUNT +
    EXPECTED_XGEN_SRC_COUNT +
    EXPECTED_XLIB_SRC_COUNT +
    EXPECTED_XJS_SRC_COUNT +
    EXPECTED_XRUN_SRC_COUNT +
    EXPECTED_XTASK_SRC_COUNT +
    EXPECTED_FLUX_SRC_COUNT +
    EXPECTED_PROMPT_SRC_COUNT,
    679,
  )
  assert_eq(
    EXPECTED_XPL_BUILD_COUNT +
    EXPECTED_XGEN_BUILD_COUNT +
    EXPECTED_XLIB_BUILD_COUNT +
    EXPECTED_XJS_BUILD_COUNT +
    EXPECTED_XRUN_BUILD_COUNT +
    EXPECTED_XTASK_BUILD_COUNT +
    EXPECTED_FLUX_BUILD_COUNT +
    EXPECTED_PROMPT_BUILD_COUNT,
    672,
  )
  let rows = [
    (
      "xpl",
      ["full-load"],
      "nop-model-compat WI15（模板/表达式求值面=内核/dsl 既有承载）",
    ),
    ("xgen", ["full-load"], "nop-model-compat WI15（同 xpl）"),
    ("xlib", ["full-load"], "nop-model-compat WI15"),
    (
      "xjs",
      ["full-load", "eval"],
      "nop-model-compat WI15；eval → nop-dsl-compat WI8",
    ),
    (
      "xrun",
      ["full-load", "eval"],
      "nop-model-compat WI15；eval → nop-dsl-compat WI8",
    ),
    ("xtask", ["full-load"], "nop-model-compat WI15（同 xpl）"),
    ("flux", ["full-load"], "nop-model-compat WI15（同 xpl）"),
    ("prompt", ["full-load"], "nop-model-compat WI15（同 xpl）"),
  ]
  for r in rows {
    let row = match classify_family(r.0) {
      Ok(row) => row
      Err(e) => fail("classify_family(" + r.0 + ") failed: " + e)
    }
    assert_eq(row.classes, r.1)
    assert_eq(row.owner, r.2)
    assert_eq(row.carrier, "")
  }
  // eval OUT 边界与处置表行附注逐行一致（xjs/xrun eval → nop-dsl-compat WI8）
  for f in ["xjs", "xrun"] {
    let row = match classify_family(f) {
      Ok(row) => row
      Err(_) => fail("classify_family(" + f + ") failed")
    }
    assert_true(row.owner.contains("eval → nop-dsl-compat WI8"))
  }
}

///|
test "eight-family tamper-red: tampering any family total rejects (closure enforced)" {
  let bad_xpl = model_inventory_text().replace(
    old="\"family\":\"xpl\",\"total\":190",
    new="\"family\":\"xpl\",\"total\":189",
  )
  match parse_model_inventory(bad_xpl) {
    Ok(_) => fail("tampered xpl total accepted")
    Err(e) => assert_true(e.contains("must equal src"))
  }
  let bad_xgen = model_inventory_text().replace(
    old="\"family\":\"xgen\",\"total\":282",
    new="\"family\":\"xgen\",\"total\":281",
  )
  match parse_model_inventory(bad_xgen) {
    Ok(_) => fail("tampered xgen total accepted")
    Err(e) => assert_true(e.contains("must equal src"))
  }
  let bad_xlib = model_inventory_text().replace(
    old="\"family\":\"xlib\",\"total\":173",
    new="\"family\":\"xlib\",\"total\":172",
  )
  match parse_model_inventory(bad_xlib) {
    Ok(_) => fail("tampered xlib total accepted")
    Err(e) => assert_true(e.contains("must equal src"))
  }
  let bad_xjs = model_inventory_text().replace(
    old="\"family\":\"xjs\",\"total\":461",
    new="\"family\":\"xjs\",\"total\":460",
  )
  match parse_model_inventory(bad_xjs) {
    Ok(_) => fail("tampered xjs total accepted")
    Err(e) => assert_true(e.contains("must equal src"))
  }
  let bad_xrun = model_inventory_text().replace(
    old="\"family\":\"xrun\",\"total\":63",
    new="\"family\":\"xrun\",\"total\":62",
  )
  match parse_model_inventory(bad_xrun) {
    Ok(_) => fail("tampered xrun total accepted")
    Err(e) => assert_true(e.contains("must equal src"))
  }
  let bad_xtask = model_inventory_text().replace(
    old="\"family\":\"xtask\",\"total\":6",
    new="\"family\":\"xtask\",\"total\":5",
  )
  match parse_model_inventory(bad_xtask) {
    Ok(_) => fail("tampered xtask total accepted")
    Err(e) => assert_true(e.contains("must equal src"))
  }
  let bad_flux = model_inventory_text().replace(
    old="\"family\":\"flux\",\"total\":28",
    new="\"family\":\"flux\",\"total\":27",
  )
  match parse_model_inventory(bad_flux) {
    Ok(_) => fail("tampered flux total accepted")
    Err(e) => assert_true(e.contains("must equal src"))
  }
  let bad_prompt = model_inventory_text().replace(
    old="\"family\":\"prompt\",\"total\":148",
    new="\"family\":\"prompt\",\"total\":147",
  )
  match parse_model_inventory(bad_prompt) {
    Ok(_) => fail("tampered prompt total accepted")
    Err(e) => assert_true(e.contains("must equal src"))
  }
}

///|
test "eight-family channel: ghost family values fail closed (typed Err, bidirectional with tools-side reconciliation)" {
  for
    f in [
      "xpl-ghost", "xgen-ghost", "xlib-ghost", "xjs-ghost", "xrun-ghost", "xtask-ghost",
      "flux-ghost", "prompt-ghost", "Xpl", "",
    ] {
    match classify_family(f) {
      Ok(_) => fail("unknown family accepted: '" + f + "'")
      Err(e) => assert_true(e.contains("unknown family"))
    }
  }
  match model_inventory_check() {
    Ok(_) => ()
    Err(e) => fail("model_inventory_check failed: " + e)
  }
}

///|
test "eight-family parse/render faces are live: malformed text fails closed (negative red paths)" {
  let xpl0 = xpl_corpus_items()[0]
  assert_false(xpl_corpus_model(xpl0.text + "<broken") is Some(_))
  let xlib0 = xlib_corpus_items()[0]
  assert_false(
    xlib_corpus_lib(xlib0.text.replace(old="</lib>", new="")) is Some(_),
  )
  let bad_tag = xgen_corpus_render("<c:this-tag-does-not-exist/>")
  assert_false(bad_tag.ok)
  assert_eq(bad_tag.err_kind, "unsupported-tag")
  let bad_inc = xgen_corpus_render("<c:include src=\"missing.xpl\"/>")
  assert_false(bad_inc.ok)
  assert_eq(bad_inc.err_kind, "include")
  let bad_out = xrun_corpus_render("<div>hello</div>")
  assert_false(bad_out.ok)
  assert_eq(bad_out.err_kind, "gxrun-output")
  let xtask0 = xtask_corpus_items()[0]
  assert_false(xpl_corpus_model(xtask0.text + "broken") is Some(_))
  let flux0 = flux_corpus_items()[0]
  assert_false(
    yaml_corpus_value(flux0.text + "broken: \"unclosed\n") is Some(_),
  )
  let prompt0 = prompt_corpus_items()[0]
  assert_false(
    yaml_corpus_value(prompt0.text + "broken: \"unclosed\n") is Some(_),
  )
}

///|
test "eight-family sha256 guards are live (tampered corpus text breaks the guard)" {
  let xpl0 = xpl_corpus_items()[0]
  assert_false(sha256_hex(xpl0.text + " ") == xpl0.sha256)
  let xgen0 = xgen_corpus_items()[0]
  assert_false(sha256_hex(xgen0.text + " ") == xgen0.sha256)
  let xlib0 = xlib_corpus_items()[0]
  assert_false(sha256_hex(xlib0.text + " ") == xlib0.sha256)
  let xjs0 = xjs_corpus_items()[0]
  assert_false(sha256_hex(xjs0.text + " ") == xjs0.sha256)
  let xrun0 = xrun_corpus_items()[0]
  assert_false(sha256_hex(xrun0.text + " ") == xrun0.sha256)
  let xtask0 = xtask_corpus_items()[0]
  assert_false(sha256_hex(xtask0.text + " ") == xtask0.sha256)
  let flux0 = flux_corpus_items()[0]
  assert_false(sha256_hex(flux0.text + " ") == flux0.sha256)
  let prompt0 = prompt_corpus_items()[0]
  assert_false(sha256_hex(prompt0.text + " ") == prompt0.sha256)
}
