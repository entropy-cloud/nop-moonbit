/// inventory `xrun` family 全量语料（63 items = src 32 +
/// 构建副本 31（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-xml-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；逐 item 从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_xml_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// MoonBit 测试面无文件系统：live-load 由生成器读取并 verbatim 嵌入
/// （本工具链无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct XrunCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 xrun_text_0
let xrun_text_0 : String = "<gen:DefineLoop xpl:lib=\"/nop/codegen/xlib/gen.xlib\">\n" +
  "    <c:script><![CDATA[\n" +
  "        builder.defineGlobalVar(\"appName\",appName);\n" +
  "        builder.defineGlobalVar(\"moduleName\", appName);\n" +
  "        builder.defineGlobalVar(\"moduleId\",appName.replace('-','/'));\n" +
  "    ]]></c:script>\n" +
  "</gen:DefineLoop>"

///|
///文本常量 xrun_text_1
let xrun_text_1 : String = "<!--\n" +
  "根据antlr描述文件生成Parser以及将ParseTree转换成AST语法节点数的转换器\n" +
  "-->\n" +
  "<c:script>\n" +
  "    import io.nop.codegen.antlr.AntlrParserConfig;\n" +
  "    import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "    import io.nop.antlr4.tool.loader.GrammarLoader;\n" +
  "    import io.nop.core.model.loop.impl.NestedLoopBuilder;\n" +
  "\n" +
  "    let parserConfig = AntlrParserConfig.loadFromPath(codeGenModelPath);\n" +
  "    parserConfig.resolveAbsolutePath(codeGenModelPath);\n" +
  "\n" +
  "    let ast = SchemaLoader.loadXMeta(parserConfig.astModelPath);\n" +
  "\n" +
  "    let loader = new GrammarLoader();\n" +
  "    if(parserConfig.antlrGenCode)\n" +
  "    loader.setOutputPath(codeGenerator.getTargetPath('src/main/java/'+parserConfig.antlrPackage.replace('.','/')));\n" +
  "    loader.setLibDirPath(parserConfig.antlrLibDirPath);\n" +
  "    loader.setVerbose(true);\n" +
  "    loader.setPackageName(parserConfig.antlrPackage);\n" +
  "    let grammar = loader.loadAstGrammar(parserConfig.antlrModelPath);\n" +
  "\n" +
  "    grammar.validateAstNodeName(astNodeName => ast.getDefine(astNodeName) != null);\n" +
  "    grammar.initRuleReturnType(ast.packageName, ast.name + 'Node', (astNodeName,propName)=>\n" +
  "    ast.getDefine(astNodeName).getProp(propName).type.toString());\n" +
  "\n" +
  "    let builder = new NestedLoopBuilder();\n" +
  "    builder.defineGlobalVar(\"ast\",ast);\n" +
  "    builder.defineGlobalVar(\"parser\", {name: grammar.baseName, parserGrammar: grammar.parserGrammar,\n" +
  "    mainRule: parserConfig.mainRule,\n" +
  "    antlrPackage: parserConfig.antlrPackage,\n" +
  "    packageName: parserConfig.packageName, packagePath: parserConfig.packagePath,\n" +
  "    primaryExpectedTokens: parserConfig.primaryExpectedTokens});\n" +
  "    builder.defineGlobalVar(\"grammar\",grammar);\n" +
  "\n" +
  "    // 导出codeGenLoop变量到scope中\n" +
  "    assign(\"codeGenLoop\", builder.build());\n" +
  "</c:script>"

///|
///文本常量 xrun_text_2
let xrun_text_2 : String = "<gen:DefineLoop xpl:lib=\"/nop/codegen/xlib/gen.xlib\">\n" +
  "    <c:script><![CDATA[\n" +
  "        let apiModel = codeGenModel;\n" +
  "        let appName = apiModel['ext:appName'];\n" +
  "        let apiModuleName = apiModel['ext:apiModuleName'];\n" +
  "        let apiPackageName = apiModel['apiPackageName'];\n" +
  "        let serviceModuleName = apiModel['ext:serviceModuleName'];\n" +
  "        let servicePackageName = apiModel['ext:servicePackageName'];\n" +
  "\n" +
  "        let moduleId = apiModel['ext:moduleId'] || appName.replace('-','/');\n" +
  "\n" +
  "        let apiModelName = appName;\n" +
  "\n" +
  "        builder.defineGlobalVar(\"apiModel\",apiModel);\n" +
  "        builder.defineGlobalVar(\"apiModelName\",apiModelName);\n" +
  "        builder.defineGlobalVar(\"apiModuleName\", apiModuleName);\n" +
  "        builder.defineGlobalVar(\"apiPackageName\",apiPackageName);\n" +
  "        builder.defineGlobalVar(\"serviceModuleName\", serviceModuleName);\n" +
  "        builder.defineGlobalVar(\"servicePackageName\",servicePackageName);\n" +
  "        builder.defineGlobalVar(\"appName\",appName);\n" +
  "        builder.defineGlobalVar(\"moduleId\",moduleId);\n" +
  "\n" +
  "        builder.defineGlobalVar(\"servicePackagePath\",servicePackageName.replace('.','/'));\n" +
  "        builder.defineGlobalVar(\"apiPackagePath\",apiPackageName.replace('.','/'));\n" +
  "\n" +
  "        builder.defineLoopVar(\"serviceModel\",\"apiModel\", model => model.services);\n" +
  "        builder.defineLoopVar(\"serviceMethod\",\"serviceModel\",model=> model.methods);\n" +
  "        builder.defineLoopVar(\"messageModel\",\"apiModel\", model => model.messages);\n" +
  "\n" +
  "    ]]></c:script>\n" +
  "</gen:DefineLoop>"

///|
///文本常量 xrun_text_3
let xrun_text_3 : String = "<gen:DefineLoop xpl:lib=\"/nop/codegen/xlib/gen.xlib\">\n" +
  "    <c:script><![CDATA[\n" +
  "        let apiModel = codeGenModel;\n" +
  "        let appName = apiModel['ext:appName'];\n" +
  "        let apiModuleName = apiModel['ext:apiModuleName'];\n" +
  "        let apiPackageName = apiModel['apiPackageName'];\n" +
  "        let serviceModuleName = apiModel['ext:serviceModuleName'];\n" +
  "        let servicePackageName = apiModel['ext:servicePackageName'];\n" +
  "        let metaModuleName = apiModel['ext:metaModuleName'];\n" +
  "        if(!metaModuleName){\n" +
  "           const pos = serviceModuleName.lastIndexOf('-');\n" +
  "           if(pos < 0){\n" +
  "               metaModuleName = serviceModuleName + '-meta';\n" +
  "           }else{\n" +
  "               metaModuleName = serviceModuleName.substring(0,pos) + '-meta';\n" +
  "           }\n" +
  "        }\n" +
  "        \u{24}.notEmpty(apiPackageName,\"apiPackageName\");\n" +
  "\n" +
  "        let moduleId = apiModel['ext:moduleId'] || appName.replace('-','/');\n" +
  "\n" +
  "        builder.defineGlobalVar(\"apiModel\",apiModel);\n" +
  "        builder.defineGlobalVar(\"apiModuleName\", apiModuleName);\n" +
  "        builder.defineGlobalVar(\"apiPackageName\",apiPackageName);\n" +
  "        builder.defineGlobalVar(\"serviceModuleName\", serviceModuleName);\n" +
  "        builder.defineGlobalVar(\"servicePackageName\",servicePackageName);\n" +
  "        builder.defineGlobalVar(\"metaModuleName\",metaModuleName);\n" +
  "        builder.defineGlobalVar(\"appName\",appName);\n" +
  "        builder.defineGlobalVar(\"moduleId\",moduleId);\n" +
  "\n" +
  "        builder.defineGlobalVar(\"servicePackagePath\",servicePackageName.replace('.','/'));\n" +
  "        builder.defineGlobalVar(\"apiPackagePath\",apiPackageName.replace('.','/'));\n" +
  "\n" +
  "        builder.defineLoopVar(\"serviceModel\",\"apiModel\", model => model.services);\n" +
  "        builder.defineLoopVar(\"messageModel\",\"apiModel\", model => model.messages);\n" +
  "\n" +
  "    ]]></c:script>\n" +
  "</gen:DefineLoop>"

///|
///文本常量 xrun_text_4
let xrun_text_4 : String = "<!--\n" +
  "根据AST模型定义生成AST节点类\n" +
  "-->\n" +
  "<c:script>\n" +
  "    import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "    import io.nop.core.model.loop.impl.NestedLoopBuilder;\n" +
  "\n" +
  "    // codeGenModelPath为传入的模型文件路径，例如XLangAST.xjava\n" +
  "    let ast = SchemaLoader.loadXMeta(codeGenModelPath);\n" +
  "\n" +
  "    let builder = new NestedLoopBuilder();\n" +
  "    builder.defineGlobalVar(\"ast\",ast);\n" +
  "    // 去除XLangASTNode这种基类节点\n" +
  "    builder.defineLoopVar(\"astNode\", \"ast\", ast=> ast.defines\n" +
  "    .stream().filter(v=> v.name != ast.name + 'Node'));\n" +
  "\n" +
  "    // 导出codeGenLoop变量到scope中\n" +
  "    assign(\"codeGenLoop\", builder.build());\n" +
  "</c:script>"

///|
///文本常量 xrun_text_5
let xrun_text_5 : String = "<gen:DefineLoopForOrm xpl:lib=\"/nop/codegen/xlib/gen.xlib\"/>"

///|
///文本常量 xrun_text_6
let xrun_text_6 : String = "<c:unit>\n" +
  "\n" +
  "    <gen:Render template=\"/nop/templates/orm/deploy\"\n" +
  "                targetDir=\"\u{24}{targetResource.path.\u{24}filePath() + '/deploy'}\"\n" +
  "      xpl:lib=\"/nop/codegen/xlib/gen.xlib\" inheritCodeGenLoop=\"true\"/>\n" +
  "\n" +
  "    <gen:Render template=\"/nop/templates/orm/{appName}-api\"\n" +
  "                targetDir=\"\u{24}{targetResource.path.\u{24}filePath() + '/' + moduleName + '-api'}\"\n" +
  "      xpl:lib=\"/nop/codegen/xlib/gen.xlib\" inheritCodeGenLoop=\"true\" />\n" +
  "\n" +
  "    <gen:Render template=\"/nop/templates/orm/{!!useCoreModule}{appName}-core\"\n" +
  "                targetDir=\"\u{24}{targetResource.path.\u{24}filePath() + '/' + moduleName + '-core'}\"\n" +
  "      xpl:lib=\"/nop/codegen/xlib/gen.xlib\" inheritCodeGenLoop=\"true\" xpl:if=\"useCoreModule\"/>\n" +
  "\n" +
  "    <gen:Render template=\"/nop/templates/orm/{appName}-dao\"\n" +
  "                targetDir=\"\u{24}{targetResource.path.\u{24}filePath() + '/' + moduleName + '-dao'}\"\n" +
  "      xpl:lib=\"/nop/codegen/xlib/gen.xlib\" inheritCodeGenLoop=\"true\" />\n" +
  "\n" +
  "    <gen:Render template=\"/nop/templates/orm/{appName}-meta\"\n" +
  "                targetDir=\"\u{24}{targetResource.path.\u{24}filePath() + '/' + moduleName + '-meta'}\"\n" +
  "                xpl:lib=\"/nop/codegen/xlib/gen.xlib\" inheritCodeGenLoop=\"true\" />\n" +
  "\n" +
  "    <gen:Render template=\"/nop/templates/orm/{appName}-service\"\n" +
  "                targetDir=\"\u{24}{targetResource.path.\u{24}filePath() + '/' + moduleName + '-service'}\"\n" +
  "                xpl:lib=\"/nop/codegen/xlib/gen.xlib\" inheritCodeGenLoop=\"true\" />\n" +
  "\n" +
  "</c:unit>"

///|
///文本常量 xrun_text_7
let xrun_text_7 : String = "<gen:DefineLoop xpl:lib=\"/nop/codegen/xlib/gen.xlib\">\n" +
  "    <c:script><![CDATA[\n" +
  "        import io.nop.core.resource.VirtualFileSystem;\n" +
  "        import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "\n" +
  "        let metaResources = VirtualFileSystem.instance().getAllResources(\"/\" + moduleId + \"/model\", \".xmeta\");\n" +
  "        \u{24}.notEmpty(metaResources, \"metaResources\");\n" +
  "        metaResources = metaResources.filter(r => !r.name.startsWith('_'));\n" +
  "\n" +
  "        let apiPkgName = apiPackageName || ('io.' + moduleId.replace('/', '.') + '.api');\n" +
  "        let apiPkgPath = apiPkgName.replace('.', '/');\n" +
  "\n" +
  "        assign(\"metaResources\", metaResources);\n" +
  "\n" +
  "        metaResources = metaResources.filter(resource => {\n" +
  "            let objMeta = SchemaLoader.loadXMeta(resource.path);\n" +
  "            return !!objMeta.entityName && !objMeta.containsAnyTag(['no-api']);\n" +
  "        });\n" +
  "\n" +
  "        builder.defineGlobalVar(\"moduleId\", moduleId);\n" +
  "        builder.defineGlobalVar(\"apiPackageName\", apiPkgName);\n" +
  "        builder.defineGlobalVar(\"apiPackagePath\", apiPkgPath);\n" +
  "        builder.defineGlobalVar(\"metaResource\", metaResources);\n" +
  "        builder.defineLoopVar(\"entityModel\", \"metaResource\", resource => ({\n" +
  "            shortName: resource.path.\u{24}fileNameNoExt(),\n" +
  "            objMeta: SchemaLoader.loadXMeta(resource.path)\n" +
  "        }));\n" +
  "    ]]></c:script>\n" +
  "</gen:DefineLoop>\n" +
  ""

///|
///文本常量 xrun_text_8
let xrun_text_8 : String = "<gen:DefineLoop xpl:lib=\"/nop/codegen/xlib/gen.xlib\">\n" +
  "    <c:script><![CDATA[\n" +
  "       import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "\n" +
  "       const metaInfos = metaResources.map(resource=>{\n" +
  "            const objMeta = SchemaLoader.parseXMetaFromResource(resource)\n" +
  "            return {\n" +
  "                forEntity: objMeta['ext:model'] != 'api',\n" +
  "                forApi: objMeta['ext:model'] == 'api',\n" +
  "                baseObjName: resource.path.\u{24}fileNameNoExt().\u{24}firstPart('_'),\n" +
  "                objName: resource.path.\u{24}fileNameNoExt(),\n" +
  "                objMeta: objMeta\n" +
  "           }\n" +
  "        })\n" +
  "\n" +
  "        builder.defineGlobalVar(\"metaInfos\",metaInfos);\n" +
  "        builder.defineGlobalVar(\"moduleName\",moduleId.replace('/','-'));\n" +
  "        builder.defineLoopVar(\"metaInfo\", \"metaInfos\");\n" +
  "        builder.defineGlobalVar(\"moduleId\",moduleId);\n" +
  "    ]]></c:script>\n" +
  "</gen:DefineLoop>"

///|
///文本常量 xrun_text_9
let xrun_text_9 : String = "<c:unit>\n" +
  "    <gen:Render template=\"/nop/templates/orm-web/src/main/resources/_vfs/{moduleId}\" targetDir=\"\u{24}{targetResource.path.\u{24}filePath()}\"\n" +
  "                xpl:lib=\"/nop/codegen/xlib/gen.xlib\" inheritCodeGenLoop=\"true\"/>\n" +
  "\n" +
  "</c:unit>"

///|
///文本常量 xrun_text_10
let xrun_text_10 : String = "<gen:DefineLoop xpl:lib=\"/nop/codegen/xlib/gen.xlib\">\n" +
  "    <c:script>\n" +
  "        const moduleId = dynModule.moduleName.replace('-','/');\n" +
  "        builder.defineGlobalVar(\"dynModule\",dynModule);\n" +
  "        builder.defineGlobalVar(\"moduleId\",moduleId);\n" +
  "        builder.defineLoopVar(\"entityMeta\", \"dynModule\", module=> module.entityMetas);\n" +
  "        builder.defineLoopVar(\"entityModel\", \"entityMeta\", model=> model.entityModel);\n" +
  "    </c:script>\n" +
  "</gen:DefineLoop>"

///|
///文本常量 xrun_text_11
let xrun_text_11 : String = "<gen:DefineLoop xpl:lib=\"/nop/codegen/xlib/gen.xlib\">\n" +
  "    <c:script>\n" +
  "        import io.nop.core.resource.VirtualFileSystem;\n" +
  "        import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "\n" +
  "        let metaResources = VirtualFileSystem.instance().getAllResources(\"/\"+moduleId+\"/model\",\".xmeta\");\n" +
  "        \u{24}.notEmpty(metaResources,\"metaResources\");\n" +
  "        metaResources = metaResources.filter(r=>!r.name.startsWith('_'));\n" +
  "\n" +
  "        assign(\"metaResources\",metaResources);\n" +
  "\n" +
  "        builder.defineGlobalVar(\"metaResource\",metaResources);\n" +
  "        builder.defineLoopVar(\"metaInfo\", \"metaResource\",\n" +
  "        resource => {\n" +
  "        objName: resource.path.\u{24}fileNameNoExt(),\n" +
  "        objMeta: SchemaLoader.loadXMeta(resource.path)\n" +
  "        });\n" +
  "        builder.defineGlobalVar(\"moduleId\",moduleId);\n" +
  "        builder.defineGlobalVar(\"moduleName\",moduleId.replace('/','-'));\n" +
  "        builder.defineGlobalVar(\"defaultLocale\",g_default_locale());\n" +
  "        builder.defineGlobalVar(\"enableEn\", g_default_locale() != 'en');\n" +
  "    </c:script>\n" +
  "</gen:DefineLoop>"

///|
///文本常量 xrun_text_12
let xrun_text_12 : String = "<gen:DefineLoopForOrm xpl:lib=\"/nop/codegen/xlib/gen.xlib\"/>"

///|
///文本常量 xrun_text_13
let xrun_text_13 : String = "<gen:RenderWithLoop template=\"/nop/templates/meta/src/main/resources/_vfs\" targetDir=\"\u{24}{targetResource.path.\u{24}filePath()}\"\n" +
  "                    xpl:lib=\"/nop/codegen/xlib/gen.xlib\"/>"

///|
///文本常量 xrun_text_14
let xrun_text_14 : String = "<gen:DefineLoopForOrm xpl:lib=\"/nop/codegen/xlib/gen.xlib\"/>"

///|
///文本常量 xrun_text_15
let xrun_text_15 : String = "<gen:DefineLoopForOrm xpl:lib=\"/nop/codegen/xlib/gen.xlib\"/>"

///|
///文本常量 xrun_text_16
let xrun_text_16 : String = "<c:unit>\n" +
  "    <gen:Render template=\"/nop/templates/orm/{appName}-dao\" targetDir=\"\u{24}{targetResource.path.\u{24}filePath()}\"\n" +
  "                xpl:lib=\"/nop/codegen/xlib/gen.xlib\" inheritCodeGenLoop=\"true\"/>\n" +
  "<!--    <c:script>-->\n" +
  "<!--        import io.nop.core.resource.ResourceHelper;-->\n" +
  "\n" +
  "<!--        ResourceHelper.resolveSibling(targetResource,\"pom.xml\").delete();-->\n" +
  "<!--    </c:script>-->\n" +
  "</c:unit>"

///|
///文本常量 xrun_text_17
let xrun_text_17 : String = "<gen:DefineLoopForOrm xpl:lib=\"/nop/codegen/xlib/gen.xlib\"/>"

///|
///文本常量 xrun_text_18
let xrun_text_18 : String = "<gen:RenderWithLoop template=\"/nop/templates/orm/{appName}-dao/src/main/java\" targetDir=\"\u{24}{targetResource.path.\u{24}filePath()}\"\n" +
  "            xpl:lib=\"/nop/codegen/xlib/gen.xlib\"/>"

///|
///文本常量 xrun_text_19
let xrun_text_19 : String = "<gen:RenderWithLoop template=\"/nop/templates/orm/{appName}-dao/src/main/resources/_vfs\" targetDir=\"\u{24}{targetResource.path.\u{24}filePath()}\"\n" +
  "            xpl:lib=\"/nop/codegen/xlib/gen.xlib\"/>"

///|
///文本常量 xrun_text_20
let xrun_text_20 : String = "<!--\n" +
  "生成ORM实体类\n" +
  "-->\n" +
  "<gen:DefineLoop xpl:lib=\"/nop/codegen/xlib/gen.xlib\" xpl:slotScope=\"builder\">\n" +
  "    <c:script>\n" +
  "        builder.defineGlobalVar(\"ormModel\",codeGenModel);\n" +
  "        builder.defineLoopVar(\"entityModel\",\"ormModel\", model => model.entityModelsInTopoOrder);\n" +
  "    </c:script>\n" +
  "</gen:DefineLoop>"

///|
///文本常量 xrun_text_21
let xrun_text_21 : String = "<gen:DefineLoopForOrm xpl:lib=\"/nop/codegen/xlib/gen.xlib\"/>"

///|
///文本常量 xrun_text_22
let xrun_text_22 : String = "<gen:DefineLoop xpl:lib=\"/nop/codegen/xlib/gen.xlib\">\n" +
  "    <c:script><![CDATA[\n" +
  "        import io.nop.core.resource.VirtualFileSystem;\n" +
  "        import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "\n" +
  "        let moduleMetaPath = \"/\"+moduleId+\"/model/module-meta.json\";\n" +
  "        let moduleMeta = loadDeltaJson(moduleMetaPath);\n" +
  "        let metaResources = VirtualFileSystem.instance().getAllResources(\"/\"+moduleId+\"/model\",\".xmeta\");\n" +
  "        // 本模板目录只负责 orm 模型对象（api 模型对象由 api-web 模板处理）：\n" +
  "        // 页面/视图目录用 \u{24}{metaInfo.objName}，与生成的菜单 url /{moduleId}/pages/\u{24}{objName}/main.page.yaml 对齐。\n" +
  "        // 派生对象（如 NopAuthUser_tenant）的 objName 与 baseObjName 不同，必须各自独立目录，\n" +
  "        // 否则 main.page.yaml 与基础对象同名而互相覆盖（具体见 orm-web/pages/{metaInfo.objName}/）。\n" +
  "        metaResources = metaResources.filter(r=>!r.name.startsWith('_')\n" +
  "            and !SchemaLoader.loadXMeta(r.path).containsAnyTag(['no-web','not-pub'])\n" +
  "            and SchemaLoader.loadXMeta(r.path)['ext:model'] == 'orm');\n" +
  "\n" +
  "        assign(\"metaResources\",metaResources);\n" +
  "\n" +
  "        const metaInfos = metaResources.map(resource=>{\n" +
  "            const objMeta = SchemaLoader.loadXMeta(resource.path)\n" +
  "            return {\n" +
  "                forEntity: objMeta['ext:model'] == 'orm',\n" +
  "                forApi: objMeta['ext:model'] == 'api',\n" +
  "                baseObjName: resource.path.\u{24}fileNameNoExt().\u{24}firstPart('_'),\n" +
  "                objName: resource.path.\u{24}fileNameNoExt(),\n" +
  "                objMeta: objMeta\n" +
  "           }\n" +
  "        })\n" +
  "        assign(\"metaInfos\", metaInfos);\n" +
  "        builder.defineGlobalVar(\"metaInfos\", metaInfos);\n" +
  "        builder.defineGlobalVar(\"moduleMeta\", moduleMeta);\n" +
  "        builder.defineGlobalVar(\"metaResource\",metaResources);\n" +
  "        builder.defineGlobalVar(\"moduleName\", moduleMeta.moduleName || moduleId.replace('/','-'));\n" +
  "        builder.defineLoopVar(\"metaInfo\", \"metaInfos\");\n" +
  "        builder.defineGlobalVar(\"moduleId\",moduleId);\n" +
  "    ]]></c:script>\n" +
  "</gen:DefineLoop>\n" +
  ""

///|
///文本常量 xrun_text_23
let xrun_text_23 : String = "<gen:DefineLoopForOrm xpl:lib=\"/nop/codegen/xlib/gen.xlib\"/>"

///|
///文本常量 xrun_text_24
let xrun_text_24 : String = "<gen:Render template=\"/nop/templates/orm-entity\" targetDir=\"\u{24}{targetResource.path.\u{24}filePath()}\"\n" +
  "            xpl:lib=\"/nop/codegen/xlib/gen.xlib\"/>"

///|
///文本常量 xrun_text_25
let xrun_text_25 : String = "<!--<gen:Render template=\"/nop/templates/meta\" targetDir=\"\u{24}{targetResource.path.\u{24}filePath()}\"-->\n" +
  "<!--            xpl:lib=\"/nop/codegen/xlib/gen.xlib\"/>-->\n" +
  "<c:unit/>"

///|
///文本常量 xrun_text_26
let xrun_text_26 : String = "<!--\n" +
  "根据xdef文件定义生成dsl模型对象类\n" +
  "-->\n" +
  "<c:script>\n" +
  "    import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "    import io.nop.core.model.loop.impl.NestedLoopBuilder;\n" +
  "\n" +
  "    // codeGenModelPath为传入的模型文件路径，例如xlib.xdef\n" +
  "    let objMeta = SchemaLoader.loadXMeta(codeGenModelPath);\n" +
  "\n" +
  "    let builder = new NestedLoopBuilder();\n" +
  "    builder.defineGlobalVar(\"objMeta\",objMeta);\n" +
  "    builder.defineLoopVar(\"objSchema\",\"objMeta\", objMeta=> objMeta.definedObjSchemas);\n" +
  "\n" +
  "    // 导出codeGenLoop变量到scope中\n" +
  "    assign(\"codeGenLoop\", builder.build());\n" +
  "</c:script>"

///|
///文本常量 xrun_text_27
let xrun_text_27 : String = "<c:script>\n" +
  "    import io.nop.core.model.loop.impl.NestedLoopBuilder;\n" +
  "\n" +
  "    let builder = new NestedLoopBuilder();\n" +
  "    builder.defineGlobalVar(\"root\",\"root\");\n" +
  "    builder.defineLoopVar(\"child\", \"root\", root=> [\"child1\",\"child2\"]);\n" +
  "    builder.defineLoopVar(\"sub\",\"child\",child=>[child+\"-sub1\",child+\"-sub2\"]);\n" +
  "    builder.defineGlobalVar(\"enabled\",true);\n" +
  "    builder.defineGlobalVar(\"disabled\",false);\n" +
  "    builder.defineGlobalVar(\"deltaDir\",null);\n" +
  "\n" +
  "    assign(\"codeGenLoop\", builder.build());\n" +
  "\n" +
  "</c:script>"

///|
///文本常量 xrun_text_28
let xrun_text_28 : String = "<gen:DefineLoop xpl:lib=\"/nop/codegen/xlib/gen.xlib\" xpl:slotScope=\"builder\">\n" +
  "    <c:script>\n" +
  "        // 原始模型已经被冻结，不能修改。需要复制一份\n" +
  "        let ormModel = codeGenModel.deepClone();\n" +
  "\n" +
  "        let appName = ormModel['ext:appName'] || ormModel['ext:moduleName'];\n" +
  "        let pkgName = ormModel['ext:basePackageName'];\n" +
  "        let entityPkgName = ormModel['ext:entityPackageName'];\n" +
  "\n" +
  "        builder.defineGlobalVar(\"appName\", appName);\n" +
  "        builder.defineGlobalVar(\"moduleId\", appName.replace('-','/'));\n" +
  "        builder.defineGlobalVar(\"ormModel\",ormModel);\n" +
  "        builder.defineLoopVar(\"entityModel\",\"ormModel\", model => model.entities);\n" +
  "\n" +
  "        for(let entity of ormModel.entities){\n" +
  "           entity.shortName = entity.name.\u{24}simpleClassName();\n" +
  "        }\n" +
  "    </c:script>\n" +
  "</gen:DefineLoop>"

///|
///文本常量 xrun_text_29
let xrun_text_29 : String = "<c:script>2 + 2</c:script>\n" + ""

///|
///文本常量 xrun_text_30
let xrun_text_30 : String = "<gen:DefineLoopForOrm xpl:lib=\"/nop/codegen/xlib/gen.xlib\"/>"

///|
///文本常量 xrun_text_31
let xrun_text_31 : String = "<gen:DefineLoop xpl:lib=\"/nop/codegen/xlib/gen.xlib\" xpl:slotScope=\"builder\">\n" +
  "    <c:script><![CDATA[\n" +
  "        import io.nop.core.resource.VirtualFileSystem;\n" +
  "        import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "\n" +
  "        let files = VirtualFileSystem.instance().getAllResources(srcDir,\".xmeta\")\n" +
  "                .filter(res=> !res.getName().startsWith(\"_\"));\n" +
  "\n" +
  "        let metaModels = files.map(file=> SchemaLoader.loadXMeta(file.path));\n" +
  "\n" +
  "        builder.defineGlobalVar(\"metaModels\",metaModels);\n" +
  "        builder.defineLoopVar(\"metaModel\",\"metaModels\");\n" +
  "    ]]></c:script>\n" +
  "</gen:DefineLoop>"

///|
/// `xrun` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn xrun_corpus_items() -> Array[XrunCorpusItem] {
  [
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/templates/ai-project/@init.xrun",
      rel_path: "nop/ai/templates/ai-project/@init.xrun",
      sha256: "38ada0ceb3f8e8315ca74e2a090c76462b37a3529b90d757898b5d82b311f278",
      text: xrun_text_0,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/antlr/@init.xrun",
      rel_path: "nop/templates/antlr/@init.xrun",
      sha256: "5ae94dfdac29e085506672d245c13a4df59a66e10556503e3634731d2bd9c582",
      text: xrun_text_1,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api-web/@init.xrun",
      rel_path: "nop/templates/api-web/@init.xrun",
      sha256: "8aea70d219b1f41c77f6d0ef75412654183d46cc3ffd36f9dcf330d016fa720d",
      text: xrun_text_2,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api/@init.xrun",
      rel_path: "nop/templates/api/@init.xrun",
      sha256: "c143ab09bbf7cc8c062f4b1a4eeddcdfeef453cef55bd9f1863c17baedf331fc",
      text: xrun_text_3,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/ast/@init.xrun",
      rel_path: "nop/templates/ast/@init.xrun",
      sha256: "019c8b51ff04538b16d6c260f118580999f695f5275519a9036386a9b30df708",
      text: xrun_text_4,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/backend/@init.xrun",
      rel_path: "nop/templates/backend/@init.xrun",
      sha256: "a00955a4eacaba4912c9d0bd1eba715b6eb1e011807764778082cef67f23af1e",
      text: xrun_text_5,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/backend/c-impl.xrun",
      rel_path: "nop/templates/backend/c-impl.xrun",
      sha256: "641cb2288849717628ab724112f1fb119d92b36ddeb2e66a738fcfeecaaedddd",
      text: xrun_text_6,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/crud-api/@init.xrun",
      rel_path: "nop/templates/crud-api/@init.xrun",
      sha256: "00b9382dfbcd71f9ab61003427da61ccb47db7cc0f854e8a48612f9fddb2d2c4",
      text: xrun_text_7,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn-web/@init.xrun",
      rel_path: "nop/templates/dyn-web/@init.xrun",
      sha256: "0a6b99e3a4fbcd2b2d89846f8a9f409658f5193b96f5dd08eac1593631d2a405",
      text: xrun_text_8,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn-web/{moduleId}/a-impl.xrun",
      rel_path: "nop/templates/dyn-web/{moduleId}/a-impl.xrun",
      sha256: "5a539c7c8f698d9d314232e5babc1a97ad02e6e22a68092bfa6a89fd6cbea778",
      text: xrun_text_9,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn/@init.xrun",
      rel_path: "nop/templates/dyn/@init.xrun",
      sha256: "6df98894884819a3124eae3ba8a7ddfc4234c2bb33ab8a6cbaef5de2ca931d2c",
      text: xrun_text_10,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/i18n/@init.xrun",
      rel_path: "nop/templates/i18n/@init.xrun",
      sha256: "046018a6971f8df8ce2bd6cc045e6781f263d0f34fe5e4b58ff54cefcffab7b2",
      text: xrun_text_11,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/meta-delta/@init.xrun",
      rel_path: "nop/templates/meta-delta/@init.xrun",
      sha256: "a00955a4eacaba4912c9d0bd1eba715b6eb1e011807764778082cef67f23af1e",
      text: xrun_text_12,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/meta-delta/src/main/resources/_vfs/_delta/{deltaDir}/gen-meta.xrun",
      rel_path: "_delta/{deltaDir}/gen-meta.xrun",
      sha256: "210e20f182f71040e915dae3d24f6c9c10a31ee85d6e73a93484f0a4018fd913",
      text: xrun_text_13,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/meta/@init.xrun",
      rel_path: "nop/templates/meta/@init.xrun",
      sha256: "a00955a4eacaba4912c9d0bd1eba715b6eb1e011807764778082cef67f23af1e",
      text: xrun_text_14,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-dao/@init.xrun",
      rel_path: "nop/templates/orm-dao/@init.xrun",
      sha256: "a00955a4eacaba4912c9d0bd1eba715b6eb1e011807764778082cef67f23af1e",
      text: xrun_text_15,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-dao/x_impl.xrun",
      rel_path: "nop/templates/orm-dao/x_impl.xrun",
      sha256: "847edfee9284c4b463dde1c61c59026f715703e79e5dc23e2ec0ce212ee03ff0",
      text: xrun_text_16,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-delta/@init.xrun",
      rel_path: "nop/templates/orm-delta/@init.xrun",
      sha256: "a00955a4eacaba4912c9d0bd1eba715b6eb1e011807764778082cef67f23af1e",
      text: xrun_text_17,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-delta/src/main/java/impl.xrun",
      rel_path: "nop/templates/orm-delta/src/main/java/impl.xrun",
      sha256: "f515e170f0cdb38936303ddf3e83fe70a41c58cc477a06dfbbaf66e0794ee630",
      text: xrun_text_18,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-delta/src/main/resources/_vfs/_delta/{deltaDir}/impl.xrun",
      rel_path: "_delta/{deltaDir}/impl.xrun",
      sha256: "db7a7ad4936242574139207c073a98ec0acb641f0089a4e1a9748f1248e99086",
      text: xrun_text_19,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-entity/@init.xrun",
      rel_path: "nop/templates/orm-entity/@init.xrun",
      sha256: "e56edb12f2502e0c1d76ec0cad19cc84f9e9bfb83b8a33524e4d53479acda0d2",
      text: xrun_text_20,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-model/@init.xrun",
      rel_path: "nop/templates/orm-model/@init.xrun",
      sha256: "a00955a4eacaba4912c9d0bd1eba715b6eb1e011807764778082cef67f23af1e",
      text: xrun_text_21,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-web/@init.xrun",
      rel_path: "nop/templates/orm-web/@init.xrun",
      sha256: "fa8f1beb5762599ae1742edcd1987b2108145845d5b6fc92e5ea451e52eb3a4f",
      text: xrun_text_22,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/@init.xrun",
      rel_path: "nop/templates/orm/@init.xrun",
      sha256: "a00955a4eacaba4912c9d0bd1eba715b6eb1e011807764778082cef67f23af1e",
      text: xrun_text_23,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-dao/src/main/java/impl.xrun",
      rel_path: "nop/templates/orm/{appName}-dao/src/main/java/impl.xrun",
      sha256: "dfce58e45259d5d1cb7e6d9a069722b71f99648311c4cf86e5942eb3e32ea324",
      text: xrun_text_24,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-service/impl.xrun",
      rel_path: "nop/templates/orm/{appName}-service/impl.xrun",
      sha256: "81caea7ce288482473af6d4ad4138cb8ff2bd0d7ada2d5211deb4a141c095d93",
      text: xrun_text_25,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/xdsl/@init.xrun",
      rel_path: "nop/templates/xdsl/@init.xrun",
      sha256: "4ba0232f9bb289d23e6499f620b8f53112ce34b066c1dc65d5ac67d4eec2ff81",
      text: xrun_text_26,
    },
    {
      path: "nop-kernel/nop-codegen/src/test/resources/_vfs/test/tpls/@init.xrun",
      rel_path: "test/tpls/@init.xrun",
      sha256: "da246991c0ff6015f990f6c0caa35a3f1e1f4302849920667fc74157fc0d2880",
      text: xrun_text_27,
    },
    {
      path: "nop-kernel/nop-kernel-cli/demo/_vfs/demo/templates/boot/@init.xrun",
      rel_path: "demo/templates/boot/@init.xrun",
      sha256: "574c20071cd5cf10165a26a18f1e5f992703be2265af2b949728731e2eda1903",
      text: xrun_text_28,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/negatives/init.xrun",
      rel_path: "test/xlang/e2e/negatives/init.xrun",
      sha256: "b2e9cc9363ee4f280315ad30a492406eb29f889e6b1753f2851b5e25ea5d4b30",
      text: xrun_text_29,
    },
    {
      path: "nop-runner/nop-cli-core/src/test/resources/_vfs/demo/templates/orm/@init.xrun",
      rel_path: "demo/templates/orm/@init.xrun",
      sha256: "a00955a4eacaba4912c9d0bd1eba715b6eb1e011807764778082cef67f23af1e",
      text: xrun_text_30,
    },
    {
      path: "nop-runner/nop-cli-core/src/test/resources/_vfs/nop/test/meta-web/@init.xrun",
      rel_path: "nop/test/meta-web/@init.xrun",
      sha256: "c773f5134ac4596d0fd65ecde04f6990647923dfdc57645dacbd97872ce8213f",
      text: xrun_text_31,
    },
  ]
}

///|
/// inventory `xrun` family 全量 item 数（total = src + build）。
pub const EXPECTED_XRUN_COUNT : Int32 = 63

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_XRUN_SRC_COUNT : Int32 = 32

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_XRUN_BUILD_COUNT : Int32 = 31
