/// inventory `asset-other` family 全量语料（633 items = src 322 +
/// 构建副本 311（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-asset-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；src 文本项从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_asset_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// 二进制项（NUL 字节在位：xlsx 全族 src；other 族 ttf/png/docx 项）不经
/// 字符串字面量承载（无法无损 round-trip）→ 登记向量面 sha256 + byte_len
/// + magic4（前 4 字节 hex 锚），字节保真由 sha256 向量 + live-disk 守卫
/// 双闸承载（WI17 OQ3/OQ4 执行期裁定）。MoonBit 测试面无文件系统：
/// live-load 由生成器读取（本工具链无块字符串语法，逐行转义拼接承载）。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim；
/// 文本项 text=verbatim 嵌入）。
#derive(Eq, Debug)
pub(all) struct OtherCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
/// 二进制项登记向量（sha256 + byte_len + magic4；登记不加载，live-disk
/// 守卫承载字节保真——WI17 OQ4 二进制面裁定）。
#derive(Eq, Debug)
pub(all) struct OtherBinaryCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  byte_len : Int32
  magic4 : String
}

///|
///文本常量 other_text_0
let other_text_0 : String = "/nop/ai/beans/ai-agent-tools.beans.xml\n" + ""

///|
///文本常量 other_text_1
let other_text_1 : String = "<task x:schema=\"/nop/schema/task/task.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:task=\"task\"\n" +
  "      xmlns:ai=\"/nop/ai/xlib/ai.xlib\" xmlns:ai-coder=\"/nop/ai/xlib/ai-coder.xlib\" x:dump=\"true\"\n" +
  "      xmlns:file-utils=\"/nop/task/xlib/file-utils.xlib\" defaultUseParentScope=\"true\"\n" +
  "      x:extends=\"/nop/task/lib/common.task.xml\">\n" +
  "\n" +
  "    <!-- 1. 全局AI配置，从输入参数中获取 -->\n" +
  "    <ai:chatOptions provider=\"\u{24}{aiProvider}\" model=\"\u{24}{aiModel}\" maxTokens=\"\u{24}{aiMaxTokens}\"\n" +
  "                    temperature=\"\u{24}{aiTemperature}\" enableThinking=\"true\"/>\n" +
  "\n" +
  "    <!-- 2. 启用ai-coder和file-utils的自定义任务步骤 -->\n" +
  "    <task:namespace ai-coder:enabled=\"true\" file-utils:enabled=\"true\"/>\n" +
  "\n" +
  "    <!-- 3. 定义任务的输入参数 -->\n" +
  "    <input name=\"projectDir\" type=\"String\" mandatory=\"true\"\n" +
  "           displayName=\"需要生成README的项目目录\"/>\n" +
  "    <input name=\"gitRepository\" type=\"String\" mandatory=\"true\"\n" +
  "           displayName=\"项目的Git仓库路径，例如 my-group/my-project\"/>\n" +
  "    <input name=\"outputFile\" type=\"String\" optional=\"true\" defaultValue=\"README.md\"\n" +
  "           displayName=\"输出的README文件名\"/>\n" +
  "\n" +
  "    <input name=\"aiProvider\" type=\"String\" mandatory=\"true\" displayName=\"AI服务提供商，例如 azure\"/>\n" +
  "    <input name=\"aiModel\" type=\"String\" mandatory=\"true\" displayName=\"具体的AI模型，例如 gpt-4\"/>\n" +
  "    <input name=\"aiMaxTokens\" type=\"Integer\" optional=\"true\"/>\n" +
  "    <input name=\"aiTemperature\" type=\"Float\" optional=\"true\"/>\n" +
  "\n" +
  "    <steps>\n" +
  "        <!-- 步骤1: 解析项目目录的路径 -->\n" +
  "        <step name=\"resolveDir\">\n" +
  "            <output name=\"dir\">\n" +
  "                <source>\n" +
  "                    return io.nop.core.resource.ResourceHelper.resolveRelativePathResource(projectDir);\n" +
  "                </source>\n" +
  "            </output>\n" +
  "        </step>\n" +
  "\n" +
  "        <!-- 步骤2: 遍历项目目录，生成文件树列表 -->\n" +
  "        <step name=\"findFiles\">\n" +
  "            <output name=\"fileTree\">\n" +
  "                <source><![CDATA[\n" +
  "                    const visitor = io.nop.core.resource.VirtualFileSystem.instance().depthVisitor(dir.stdPath);\n" +
  "\n" +
  "                    // 模拟FileOperatorHelper::filterNopProjectFiles的过滤逻辑\n" +
  "                    // 排除常见的版本控制、构建产物、IDE配置等目录和文件\n" +
  "                    const excludeDirs = ['.git', '.idea', 'build', 'target', '.settings', 'node_modules', '.gradle', 'dist'];\n" +
  "                    const excludeExtensions = ['.class', '.jar', '.zip', '.exe', '.dll', '.so', '.DS_Store', '.log'];\n" +
  "\n" +
  "                    const paths = visitor.filter(res -> {\n" +
  "                        if (res.isDir()) return false;\n" +
  "                        if (res.name.startsWith('.')) return false;\n" +
  "\n" +
  "                        const path = res.path;\n" +
  "                        if (excludeExtensions.any(ext -> path.endsWith(ext))) return false;\n" +
  "                        if (excludeDirs.any(d -> path.contains('/' + d + '/'))) return false;\n" +
  "\n" +
  "                        return true;\n" +
  "                    })\n" +
  "                    // 获取相对于项目根目录的路径\n" +
  "                    .map(res -> res.path.substring(dir.path.length()))\n" +
  "                    .toList();\n" +
  "\n" +
  "                    return paths.join(\"\\n\");\n" +
  "                ]]></source>\n" +
  "            </output>\n" +
  "        </step>\n" +
  "\n" +
  "        <!-- 步骤3 (可选但推荐): 为AI工具设置项目上下文 -->\n" +
  "        <step name=\"setProjectContext\" customType=\"ai-coder:SetProject\">\n" +
  "            <input name=\"projectDir\" value=\"\u{24}{dir.path}\"/>\n" +
  "        </step>\n" +
  "\n" +
  "        <!-- 步骤4: 调用AI prompt生成README -->\n" +
  "        <step name=\"generateReadme\" customType=\"ai:TaskStep\"\n" +
  "              ai:promptName=\"deepwiki/generate-readme\">\n" +
  "            <!-- 向prompt传入所需变量 -->\n" +
  "            <input name=\"fileTree\" value=\"\u{24}{fileTree}\"/>\n" +
  "            <input name=\"gitRepository\" value=\"\u{24}{gitRepository}\"/>\n" +
  "            <!-- 将AI的最终返回结果导出为变量readmeContent -->\n" +
  "            <output name=\"RESULT\" exportAs=\"readmeContent\"/>\n" +
  "        </step>\n" +
  "\n" +
  "        <!-- 步骤5: 将生成的README内容写入文件 -->\n" +
  "        <step name=\"saveReadmeFile\" customType=\"file-utils:WriteText\">\n" +
  "            <input name=\"outputDir\" value=\"\u{24}{projectDir}\"/>\n" +
  "            <input name=\"fileName\" value=\"\u{24}{outputFile}\"/>\n" +
  "            <input name=\"text\" value=\"\u{24}{readmeContent}\"/>\n" +
  "        </step>\n" +
  "    </steps>\n" +
  "</task>"

///|
///文本常量 other_text_2
let other_text_2 : String = "/nop/ai/beans/ai-defaults.beans.xml"

///|
///文本常量 other_text_3
let other_text_3 : String = ""

///|
///文本常量 other_text_4
let other_text_4 : String = "/nop/ai/gateway/beans/ai-gateway-defaults.beans.xml"

///|
///文本常量 other_text_5
let other_text_5 : String = ""

///|
///文本常量 other_text_6
let other_text_6 : String = "/nop/ai/rag/beans/rag-defaults.beans.xml\n" + ""

///|
///文本常量 other_text_7
let other_text_7 : String = "/nop/ai/rag/beans/rag-test-mock.beans.xml\n" + ""

///|
///文本常量 other_text_8
let other_text_8 : String = ""

///|
///文本常量 other_text_9
let other_text_9 : String = "/nop/ai/beans/ai-toolkit-defaults.beans.xml"

///|
///文本常量 other_text_10
let other_text_10 : String = "/nop/ai/beans/ai-mcp-server-defaults.beans.xml"

///|
///文本常量 other_text_11
let other_text_11 : String = "/nop/ai/beans/ai-tools-defaults.beans.xml"

///|
///文本常量 other_text_12
let other_text_12 : String = ""

///|
///文本常量 other_text_13
let other_text_13 : String = ""

///|
///文本常量 other_text_14
let other_text_14 : String = ""

///|
///文本常量 other_text_15
let other_text_15 : String = ""

///|
///文本常量 other_text_16
let other_text_16 : String = "/nop/auth/beans/sso-defaults.beans.xml"

///|
///文本常量 other_text_17
let other_text_17 : String = ""

///|
///文本常量 other_text_18
let other_text_18 : String = ""

///|
///文本常量 other_text_19
let other_text_19 : String = ""

///|
///文本常量 other_text_20
let other_text_20 : String = ""

///|
///文本常量 other_text_21
let other_text_21 : String = ""

///|
///文本常量 other_text_22
let other_text_22 : String = ""

///|
///文本常量 other_text_23
let other_text_23 : String = "/nop/biz/beans/biz-report-defaults.beans.xml"

///|
///文本常量 other_text_24
let other_text_24 : String = ""

///|
///文本常量 other_text_25
let other_text_25 : String = "/nop/batch/beans/batch-dsl.beans.xml"

///|
///文本常量 other_text_26
let other_text_26 : String = ""

///|
///文本常量 other_text_27
let other_text_27 : String = ""

///|
///文本常量 other_text_28
let other_text_28 : String = ""

///|
///文本常量 other_text_29
let other_text_29 : String = "/nop/cluster/beans/nacos-defaults.beans.xml"

///|
///文本常量 other_text_30
let other_text_30 : String = "/nop/cluster/beans/sentinel-defaults.beans.xml"

///|
///文本常量 other_text_31
let other_text_31 : String = "/nop/hazelcast/beans/hazelcast-core.beans.xml"

///|
///文本常量 other_text_32
let other_text_32 : String = "/nop/rpc/beans/rpc-cluster-defaults.beans.xml"

///|
///文本常量 other_text_33
let other_text_33 : String = ""

///|
///文本常量 other_text_34
let other_text_34 : String = ""

///|
///文本常量 other_text_35
let other_text_35 : String = ""

///|
///文本常量 other_text_36
let other_text_36 : String = ""

///|
///文本常量 other_text_37
let other_text_37 : String = ""

///|
///文本常量 other_text_38
let other_text_38 : String = ""

///|
///文本常量 other_text_39
let other_text_39 : String = ""

///|
///文本常量 other_text_40
let other_text_40 : String = ""

///|
///文本常量 other_text_41
let other_text_41 : String = ""

///|
///文本常量 other_text_42
let other_text_42 : String = ""

///|
///文本常量 other_text_43
let other_text_43 : String = "/nop/test/beans/test-text-embedding.beans.xml\n" +
  ""

///|
///文本常量 other_text_44
let other_text_44 : String = ""

///|
///文本常量 other_text_45
let other_text_45 : String = ""

///|
///文本常量 other_text_46
let other_text_46 : String = ""

///|
///文本常量 other_text_47
let other_text_47 : String = ""

///|
///文本常量 other_text_48
let other_text_48 : String = ""

///|
///文本常量 other_text_49
let other_text_49 : String = ""

///|
///文本常量 other_text_50
let other_text_50 : String = ""

///|
///文本常量 other_text_51
let other_text_51 : String = ""

///|
///文本常量 other_text_52
let other_text_52 : String = ""

///|
///文本常量 other_text_53
let other_text_53 : String = ""

///|
///文本常量 other_text_54
let other_text_54 : String = ""

///|
///文本常量 other_text_55
let other_text_55 : String = ""

///|
///文本常量 other_text_56
let other_text_56 : String = ""

///|
///文本常量 other_text_57
let other_text_57 : String = ""

///|
///文本常量 other_text_58
let other_text_58 : String = ""

///|
///文本常量 other_text_59
let other_text_59 : String = "io.nop.demo.annotations.SendEmail"

///|
///文本常量 other_text_60
let other_text_60 : String = ""

///|
///文本常量 other_text_61
let other_text_61 : String = ""

///|
///文本常量 other_text_62
let other_text_62 : String = ""

///|
///文本常量 other_text_63
let other_text_63 : String = ""

///|
///文本常量 other_text_64
let other_text_64 : String = ""

///|
///文本常量 other_text_65
let other_text_65 : String = ""

///|
///文本常量 other_text_66
let other_text_66 : String = ""

///|
///文本常量 other_text_67
let other_text_67 : String = ""

///|
///文本常量 other_text_68
let other_text_68 : String = ""

///|
///文本常量 other_text_69
let other_text_69 : String = "/nop/api-workbench/beans/app-api-workbench.beans.xml\n" +
  ""

///|
///文本常量 other_text_70
let other_text_70 : String = "/nop/devtools/recorder/beans/recorder-defaults.beans.xml\n" +
  ""

///|
///文本常量 other_text_71
let other_text_71 : String = "/nop/e2e/beans/test-rpc-invoker.beans.xml\n" + ""

///|
///文本常量 other_text_72
let other_text_72 : String = ""

///|
///文本常量 other_text_73
let other_text_73 : String = "XLangDocument\n" +
  "  PsiElement(XML_PROLOG)\n" +
  "    <empty list>\n" +
  "  XLangTag:XML_TAG('example')\n" +
  "    XmlToken:XML_START_TAG_START('<')\n" +
  "    XmlToken:XML_NAME('example')\n" +
  "    PsiWhiteSpace(' ')\n" +
  "    XLangAttribute:XML_ATTRIBUTE('xmlns:x')\n" +
  "      XmlToken:XML_NAME('xmlns:x')\n" +
  "      XmlToken:XML_EQ('=')\n" +
  "      XLangAttributeValue\n" +
  "        XmlToken:XML_ATTRIBUTE_VALUE_START_DELIMITER('\"')\n" +
  "        XLangValueToken:XML_ATTRIBUTE_VALUE_TOKEN('/nop/schema/xdsl.xdef')\n" +
  "        XmlToken:XML_ATTRIBUTE_VALUE_END_DELIMITER('\"')\n" +
  "    PsiWhiteSpace('\\n         ')\n" +
  "    XLangAttribute:XML_ATTRIBUTE('x:schema')\n" +
  "      XmlToken:XML_NAME('x:schema')\n" +
  "      XmlToken:XML_EQ('=')\n" +
  "      XLangAttributeValue\n" +
  "        XmlToken:XML_ATTRIBUTE_VALUE_START_DELIMITER('\"')\n" +
  "        XLangValueToken:XML_ATTRIBUTE_VALUE_TOKEN('/path/to/example.xdef')\n" +
  "        XmlToken:XML_ATTRIBUTE_VALUE_END_DELIMITER('\"')\n" +
  "    PsiWhiteSpace('\\n')\n" +
  "    XmlToken:XML_TAG_END('>')\n" +
  "    XLangText:XML_TEXT\n" +
  "      PsiWhiteSpace('\\n    ')\n" +
  "    XLangTag:XML_TAG('tag')\n" +
  "      XmlToken:XML_START_TAG_START('<')\n" +
  "      XmlToken:XML_NAME('tag')\n" +
  "      PsiWhiteSpace(' ')\n" +
  "      XLangAttribute:XML_ATTRIBUTE('name')\n" +
  "        XmlToken:XML_NAME('name')\n" +
  "        XmlToken:XML_EQ('=')\n" +
  "        XLangAttributeValue\n" +
  "          XmlToken:XML_ATTRIBUTE_VALUE_START_DELIMITER('\"')\n" +
  "          XLangValueToken:XML_ATTRIBUTE_VALUE_TOKEN('Child ')\n" +
  "          XmlToken:XML_CHAR_ENTITY_REF('&amp;')\n" +
  "          XLangValueToken:XML_ATTRIBUTE_VALUE_TOKEN(' Tag')\n" +
  "          XmlToken:XML_ATTRIBUTE_VALUE_END_DELIMITER('\"')\n" +
  "      XmlToken:XML_EMPTY_ELEMENT_END('/>')\n" +
  "    XLangText:XML_TEXT\n" +
  "      PsiWhiteSpace('\\n    ')\n" +
  "    XLangTag:XML_TAG('refs')\n" +
  "      XmlToken:XML_START_TAG_START('<')\n" +
  "      XmlToken:XML_NAME('refs')\n" +
  "      XmlToken:XML_TAG_END('>')\n" +
  "      XLangText:XML_TEXT\n" +
  "        XLangTextToken:XML_DATA_CHARACTERS('/nop/schema/xdef.xdef,/nop/schema/xdsl.xdef')\n" +
  "      XmlToken:XML_END_TAG_START('</')\n" +
  "      XmlToken:XML_NAME('refs')\n" +
  "      XmlToken:XML_TAG_END('>')\n" +
  "    XLangText:XML_TEXT\n" +
  "      PsiWhiteSpace('\\n    ')\n" +
  "    XLangTag:XML_TAG('refs')\n" +
  "      XmlToken:XML_START_TAG_START('<')\n" +
  "      XmlToken:XML_NAME('refs')\n" +
  "      XmlToken:XML_TAG_END('>')\n" +
  "      XLangText:XML_TEXT\n" +
  "        PsiWhiteSpace('\\n        ')\n" +
  "        XLangTextToken:XML_DATA_CHARACTERS('/nop/schema/xdef.xdef,')\n" +
  "        PsiWhiteSpace('\\n        ')\n" +
  "        XLangTextToken:XML_DATA_CHARACTERS('/nop/schema/xdsl.xdef')\n" +
  "        PsiWhiteSpace('\\n    ')\n" +
  "      XmlToken:XML_END_TAG_START('</')\n" +
  "      XmlToken:XML_NAME('refs')\n" +
  "      XmlToken:XML_TAG_END('>')\n" +
  "    XLangText:XML_TEXT\n" +
  "      PsiWhiteSpace('\\n    ')\n" +
  "    XLangTag:XML_TAG('text')\n" +
  "      XmlToken:XML_START_TAG_START('<')\n" +
  "      XmlToken:XML_NAME('text')\n" +
  "      XmlToken:XML_TAG_END('>')\n" +
  "      XLangText:XML_TEXT\n" +
  "        PsiElement(XML_CDATA)\n" +
  "          XmlToken:XML_CDATA_START('<![CDATA[')\n" +
  "          XLangTextToken:XML_DATA_CHARACTERS('\\n        This is CDATA text.\\n    ')\n" +
  "          XmlToken:XML_CDATA_END(']]>')\n" +
  "      XmlToken:XML_END_TAG_START('</')\n" +
  "      XmlToken:XML_NAME('text')\n" +
  "      XmlToken:XML_TAG_END('>')\n" +
  "    XLangText:XML_TEXT\n" +
  "      PsiWhiteSpace('\\n    ')\n" +
  "    XLangTag:XML_TAG('mix')\n" +
  "      XmlToken:XML_START_TAG_START('<')\n" +
  "      XmlToken:XML_NAME('mix')\n" +
  "      XmlToken:XML_TAG_END('>')\n" +
  "      XLangText:XML_TEXT\n" +
  "        PsiWhiteSpace('\\n        ')\n" +
  "        XLangTextToken:XML_DATA_CHARACTERS('This')\n" +
  "        PsiWhiteSpace(' ')\n" +
  "        XLangTextToken:XML_DATA_CHARACTERS('is')\n" +
  "        PsiWhiteSpace(' ')\n" +
  "        XLangTextToken:XML_DATA_CHARACTERS('a')\n" +
  "        PsiWhiteSpace(' ')\n" +
  "        XmlToken:XML_CHAR_ENTITY_REF('&lt;')\n" +
  "        XLangTextToken:XML_DATA_CHARACTERS('text/')\n" +
  "        XmlToken:XML_CHAR_ENTITY_REF('&gt;')\n" +
  "        PsiWhiteSpace(' ')\n" +
  "        XLangTextToken:XML_DATA_CHARACTERS('node.')\n" +
  "        PsiWhiteSpace('\\n        ')\n" +
  "      XLangTag:XML_TAG('tag')\n" +
  "        XmlToken:XML_START_TAG_START('<')\n" +
  "        XmlToken:XML_NAME('tag')\n" +
  "        XmlToken:XML_TAG_END('>')\n" +
  "        XLangText:XML_TEXT\n" +
  "          PsiWhiteSpace('\\n            ')\n" +
  "          XLangTextToken:XML_DATA_CHARACTERS('This')\n" +
  "          PsiWhiteSpace(' ')\n" +
  "          XLangTextToken:XML_DATA_CHARACTERS('is')\n" +
  "          PsiWhiteSpace(' ')\n" +
  "          XLangTextToken:XML_DATA_CHARACTERS('a')\n" +
  "          PsiWhiteSpace(' ')\n" +
  "          XLangTextToken:XML_DATA_CHARACTERS('child')\n" +
  "          PsiWhiteSpace(' ')\n" +
  "          XLangTextToken:XML_DATA_CHARACTERS('tag.')\n" +
  "          PsiWhiteSpace('\\n        ')\n" +
  "        XmlToken:XML_END_TAG_START('</')\n" +
  "        XmlToken:XML_NAME('tag')\n" +
  "        XmlToken:XML_TAG_END('>')\n" +
  "      XLangText:XML_TEXT\n" +
  "        PsiWhiteSpace('\\n        ')\n" +
  "      XLangTag:XML_TAG('tag')\n" +
  "        XmlToken:XML_START_TAG_START('<')\n" +
  "        XmlToken:XML_NAME('tag')\n" +
  "        XmlToken:XML_TAG_END('>')\n" +
  "        XLangText:XML_TEXT\n" +
  "          PsiElement(XML_CDATA)\n" +
  "            XmlToken:XML_CDATA_START('<![CDATA[')\n" +
  "            XLangTextToken:XML_DATA_CHARACTERS('\\n            This is a CDATA tag.\\n        ')\n" +
  "            XmlToken:XML_CDATA_END(']]>')\n" +
  "        XmlToken:XML_END_TAG_START('</')\n" +
  "        XmlToken:XML_NAME('tag')\n" +
  "        XmlToken:XML_TAG_END('>')\n" +
  "      XLangText:XML_TEXT\n" +
  "        PsiWhiteSpace('\\n    ')\n" +
  "      XmlToken:XML_END_TAG_START('</')\n" +
  "      XmlToken:XML_NAME('mix')\n" +
  "      XmlToken:XML_TAG_END('>')\n" +
  "    XLangText:XML_TEXT\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "    XmlToken:XML_END_TAG_START('</')\n" +
  "    XmlToken:XML_NAME('example')\n" +
  "    XmlToken:XML_TAG_END('>')\n" +
  "  PsiWhiteSpace('\\n')\n" +
  ""

///|
///文本常量 other_text_74
let other_text_74 : String = "FILE\n" +
  "  ProgramNode(program)\n" +
  "    RuleSpecNode(topLevelStatements_)\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        RuleSpecNode(moduleDeclaration_import)\n" +
  "          ImportDeclarationNode(importAsDeclaration)\n" +
  "            PsiElement('import')('import')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            ImportSourceNode(ast_importSource)\n" +
  "              QualifiedNameNode(qualifiedName)\n" +
  "                RuleSpecNode(qualifiedName_name_)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('java')\n" +
  "                PsiElement('.')('.')\n" +
  "                QualifiedNameNode(qualifiedName)\n" +
  "                  RuleSpecNode(qualifiedName_name_)\n" +
  "                    IdentifierNode(identifier)\n" +
  "                      PsiElement(Identifier)('lang')\n" +
  "                  PsiElement('.')('.')\n" +
  "                  QualifiedNameNode(qualifiedName)\n" +
  "                    RuleSpecNode(qualifiedName_name_)\n" +
  "                      IdentifierNode(identifier)\n" +
  "                        PsiElement(Identifier)('String')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        RuleSpecNode(moduleDeclaration_import)\n" +
  "          ImportDeclarationNode(importAsDeclaration)\n" +
  "            PsiElement('import')('import')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            ImportSourceNode(ast_importSource)\n" +
  "              QualifiedNameNode(qualifiedName)\n" +
  "                RuleSpecNode(qualifiedName_name_)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('java')\n" +
  "                PsiElement('.')('.')\n" +
  "                QualifiedNameNode(qualifiedName)\n" +
  "                  RuleSpecNode(qualifiedName_name_)\n" +
  "                    IdentifierNode(identifier)\n" +
  "                      PsiElement(Identifier)('lang')\n" +
  "                  PsiElement('.')('.')\n" +
  "                  QualifiedNameNode(qualifiedName)\n" +
  "                    RuleSpecNode(qualifiedName_name_)\n" +
  "                      IdentifierNode(identifier)\n" +
  "                        PsiElement(Identifier)('Number')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        RuleSpecNode(moduleDeclaration_import)\n" +
  "          ImportDeclarationNode(importAsDeclaration)\n" +
  "            PsiElement('import')('import')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            ImportSourceNode(ast_importSource)\n" +
  "              QualifiedNameNode(qualifiedName)\n" +
  "                RuleSpecNode(qualifiedName_name_)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('io')\n" +
  "                PsiElement('.')('.')\n" +
  "                QualifiedNameNode(qualifiedName)\n" +
  "                  RuleSpecNode(qualifiedName_name_)\n" +
  "                    IdentifierNode(identifier)\n" +
  "                      PsiElement(Identifier)('nop')\n" +
  "                  PsiElement('.')('.')\n" +
  "                  QualifiedNameNode(qualifiedName)\n" +
  "                    RuleSpecNode(qualifiedName_name_)\n" +
  "                      IdentifierNode(identifier)\n" +
  "                        PsiElement(Identifier)('xlang')\n" +
  "                    PsiElement('.')('.')\n" +
  "                    QualifiedNameNode(qualifiedName)\n" +
  "                      RuleSpecNode(qualifiedName_name_)\n" +
  "                        IdentifierNode(identifier)\n" +
  "                          PsiElement(Identifier)('xdef')\n" +
  "                      PsiElement('.')('.')\n" +
  "                      QualifiedNameNode(qualifiedName)\n" +
  "                        RuleSpecNode(qualifiedName_name_)\n" +
  "                          IdentifierNode(identifier)\n" +
  "                            PsiElement(Identifier)('domain')\n" +
  "                        PsiElement('.')('.')\n" +
  "                        QualifiedNameNode(qualifiedName)\n" +
  "                          RuleSpecNode(qualifiedName_name_)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('XJsonDomainHandler')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      PsiElement(SingleLineComment)('//')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('const')('const')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('abc')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    ExpressionNode(expression_single)\n" +
  "                      ExpressionNode(expression_single)\n" +
  "                        IdentifierNode(identifier)\n" +
  "                          PsiElement(Identifier)('ormTemplate')\n" +
  "                      PsiElement('.')('.')\n" +
  "                      ObjectMemberNode(identifier_ex)\n" +
  "                        RuleSpecNode(identifierOrKeyword_)\n" +
  "                          IdentifierNode(identifier)\n" +
  "                            PsiElement(Identifier)('findListByQuery')\n" +
  "                    CalleeArgumentsNode(arguments_)\n" +
  "                      PsiElement('(')('(')\n" +
  "                      ExpressionNode(expression_single)\n" +
  "                        IdentifierNode(identifier)\n" +
  "                          PsiElement(Identifier)('query')\n" +
  "                      PsiElement(',')(',')\n" +
  "                      PsiWhiteSpace(' ')\n" +
  "                      ExpressionNode(expression_single)\n" +
  "                        IdentifierNode(identifier)\n" +
  "                          PsiElement(Identifier)('mapper')\n" +
  "                      PsiElement(')')(')')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      PsiElement(SingleLineComment)('//')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          RuleSpecNode(expressionStatement)\n" +
  "            ExpressionNode(expression_single)\n" +
  "              ExpressionNode(expression_single)\n" +
  "                IdentifierNode(identifier)\n" +
  "                  PsiElement(Identifier)('a')\n" +
  "              CalleeArgumentsNode(arguments_)\n" +
  "                PsiElement('(')('(')\n" +
  "                ExpressionNode(expression_single)\n" +
  "                  LiteralNode(literal)\n" +
  "                    RuleSpecNode(literal_numeric)\n" +
  "                      PsiElement(DecimalIntegerLiteral)('1')\n" +
  "                PsiElement(',')(',')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                ExpressionNode(expression_single)\n" +
  "                  LiteralNode(literal)\n" +
  "                    RuleSpecNode(literal_numeric)\n" +
  "                      PsiElement(DecimalIntegerLiteral)('2')\n" +
  "                PsiElement(')')(')')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          RuleSpecNode(expressionStatement)\n" +
  "            ExpressionNode(expression_single)\n" +
  "              ExpressionNode(expression_single)\n" +
  "                ExpressionNode(expression_single)\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    IdentifierNode(identifier)\n" +
  "                      PsiElement(Identifier)('a')\n" +
  "                  PsiElement('.')('.')\n" +
  "                  ObjectMemberNode(identifier_ex)\n" +
  "                    RuleSpecNode(identifierOrKeyword_)\n" +
  "                      IdentifierNode(identifier)\n" +
  "                        PsiElement(Identifier)('b')\n" +
  "                PsiElement('.')('.')\n" +
  "                ObjectMemberNode(identifier_ex)\n" +
  "                  RuleSpecNode(identifierOrKeyword_)\n" +
  "                    IdentifierNode(identifier)\n" +
  "                      PsiElement(Identifier)('c')\n" +
  "              CalleeArgumentsNode(arguments_)\n" +
  "                PsiElement('(')('(')\n" +
  "                ExpressionNode(expression_single)\n" +
  "                  LiteralNode(literal)\n" +
  "                    RuleSpecNode(literal_numeric)\n" +
  "                      PsiElement(DecimalIntegerLiteral)('1')\n" +
  "                PsiElement(',')(',')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                ExpressionNode(expression_single)\n" +
  "                  LiteralNode(literal)\n" +
  "                    RuleSpecNode(literal_numeric)\n" +
  "                      PsiElement(DecimalIntegerLiteral)('2')\n" +
  "                PsiElement(')')(')')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      PsiElement(SingleLineComment)('//')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('let')('let')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('abc')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    PsiElement('new')('new')\n" +
  "                    PsiWhiteSpace(' ')\n" +
  "                    RuleSpecNode(parameterizedTypeNode)\n" +
  "                      QualifiedNameRootNode(qualifiedName_)\n" +
  "                        QualifiedNameNode(qualifiedName)\n" +
  "                          RuleSpecNode(qualifiedName_name_)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('String')\n" +
  "                    CalleeArgumentsNode(arguments_)\n" +
  "                      PsiElement('(')('(')\n" +
  "                      ExpressionNode(expression_single)\n" +
  "                        LiteralNode(literal)\n" +
  "                          RuleSpecNode(literal_string)\n" +
  "                            PsiElement(StringLiteral)('\"abc\"')\n" +
  "                      PsiElement(')')(')')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('let')('let')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('abc')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    PsiElement('new')('new')\n" +
  "                    PsiWhiteSpace(' ')\n" +
  "                    RuleSpecNode(parameterizedTypeNode)\n" +
  "                      QualifiedNameRootNode(qualifiedName_)\n" +
  "                        QualifiedNameNode(qualifiedName)\n" +
  "                          RuleSpecNode(qualifiedName_name_)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('Abc')\n" +
  "                          PsiElement('.')('.')\n" +
  "                          QualifiedNameNode(qualifiedName)\n" +
  "                            RuleSpecNode(qualifiedName_name_)\n" +
  "                              IdentifierNode(identifier)\n" +
  "                                PsiElement(Identifier)('Def')\n" +
  "                    CalleeArgumentsNode(arguments_)\n" +
  "                      PsiElement('(')('(')\n" +
  "                      ExpressionNode(expression_single)\n" +
  "                        LiteralNode(literal)\n" +
  "                          RuleSpecNode(literal_string)\n" +
  "                            PsiElement(StringLiteral)('\"abc\"')\n" +
  "                      PsiElement(')')(')')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('let')('let')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('abc')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    PsiElement('new')('new')\n" +
  "                    PsiWhiteSpace(' ')\n" +
  "                    RuleSpecNode(parameterizedTypeNode)\n" +
  "                      QualifiedNameRootNode(qualifiedName_)\n" +
  "                        QualifiedNameNode(qualifiedName)\n" +
  "                          RuleSpecNode(qualifiedName_name_)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('java')\n" +
  "                          PsiElement('.')('.')\n" +
  "                          QualifiedNameNode(qualifiedName)\n" +
  "                            RuleSpecNode(qualifiedName_name_)\n" +
  "                              IdentifierNode(identifier)\n" +
  "                                PsiElement(Identifier)('lang')\n" +
  "                            PsiElement('.')('.')\n" +
  "                            QualifiedNameNode(qualifiedName)\n" +
  "                              RuleSpecNode(qualifiedName_name_)\n" +
  "                                IdentifierNode(identifier)\n" +
  "                                  PsiElement(Identifier)('String')\n" +
  "                    CalleeArgumentsNode(arguments_)\n" +
  "                      PsiElement('(')('(')\n" +
  "                      ExpressionNode(expression_single)\n" +
  "                        LiteralNode(literal)\n" +
  "                          RuleSpecNode(literal_string)\n" +
  "                            PsiElement(StringLiteral)('\"abc\"')\n" +
  "                      PsiElement(')')(')')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('const')('const')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('map')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    PsiElement('new')('new')\n" +
  "                    PsiWhiteSpace(' ')\n" +
  "                    RuleSpecNode(parameterizedTypeNode)\n" +
  "                      QualifiedNameRootNode(qualifiedName_)\n" +
  "                        QualifiedNameNode(qualifiedName)\n" +
  "                          RuleSpecNode(qualifiedName_name_)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('HashMap')\n" +
  "                      RuleSpecNode(typeArguments_)\n" +
  "                        PsiElement('<')('<')\n" +
  "                        RuleSpecNode(namedTypeNode)\n" +
  "                          QualifiedNameRootNode(qualifiedName_)\n" +
  "                            QualifiedNameNode(qualifiedName)\n" +
  "                              RuleSpecNode(qualifiedName_name_)\n" +
  "                                IdentifierNode(identifier)\n" +
  "                                  PsiElement(Identifier)('String')\n" +
  "                        PsiElement(',')(',')\n" +
  "                        PsiWhiteSpace(' ')\n" +
  "                        RuleSpecNode(namedTypeNode)\n" +
  "                          QualifiedNameRootNode(qualifiedName_)\n" +
  "                            QualifiedNameNode(qualifiedName)\n" +
  "                              RuleSpecNode(qualifiedName_name_)\n" +
  "                                IdentifierNode(identifier)\n" +
  "                                  PsiElement(Identifier)('List')\n" +
  "                        PsiElement('>')('>')\n" +
  "                    CalleeArgumentsNode(arguments_)\n" +
  "                      PsiElement('(')('(')\n" +
  "                      PsiElement(')')(')')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      PsiElement(SingleLineComment)('//')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('let')('let')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('def')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    ExpressionNode(expression_single)\n" +
  "                      ExpressionNode(expression_single)\n" +
  "                        PsiElement('new')('new')\n" +
  "                        PsiWhiteSpace(' ')\n" +
  "                        RuleSpecNode(parameterizedTypeNode)\n" +
  "                          QualifiedNameRootNode(qualifiedName_)\n" +
  "                            QualifiedNameNode(qualifiedName)\n" +
  "                              RuleSpecNode(qualifiedName_name_)\n" +
  "                                IdentifierNode(identifier)\n" +
  "                                  PsiElement(Identifier)('String')\n" +
  "                        CalleeArgumentsNode(arguments_)\n" +
  "                          PsiElement('(')('(')\n" +
  "                          ExpressionNode(expression_single)\n" +
  "                            LiteralNode(literal)\n" +
  "                              RuleSpecNode(literal_string)\n" +
  "                                PsiElement(StringLiteral)('\"def\"')\n" +
  "                          PsiElement(')')(')')\n" +
  "                      PsiElement('.')('.')\n" +
  "                      ObjectMemberNode(identifier_ex)\n" +
  "                        RuleSpecNode(identifierOrKeyword_)\n" +
  "                          IdentifierNode(identifier)\n" +
  "                            PsiElement(Identifier)('trim')\n" +
  "                    CalleeArgumentsNode(arguments_)\n" +
  "                      PsiElement('(')('(')\n" +
  "                      PsiElement(')')(')')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('let')('let')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('def')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    LiteralNode(literal)\n" +
  "                      RuleSpecNode(literal_numeric)\n" +
  "                        PsiElement(DecimalIntegerLiteral)('123')\n" +
  "              PsiElement(',')(',')\n" +
  "              PsiWhiteSpace(' ')\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('lmn')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    ExpressionNode(expression_single)\n" +
  "                      LiteralNode(literal)\n" +
  "                        RuleSpecNode(literal_numeric)\n" +
  "                          PsiElement(DecimalIntegerLiteral)('456')\n" +
  "                    PsiWhiteSpace(' ')\n" +
  "                    PsiElement('+')('+')\n" +
  "                    PsiWhiteSpace(' ')\n" +
  "                    ExpressionNode(expression_single)\n" +
  "                      IdentifierNode(identifier)\n" +
  "                        PsiElement(Identifier)('abc')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('const')('const')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('c')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    ExpressionNode(expression_single)\n" +
  "                      ExpressionNode(expression_single)\n" +
  "                        IdentifierNode(identifier)\n" +
  "                          PsiElement(Identifier)('a')\n" +
  "                      PsiElement('.')('.')\n" +
  "                      ObjectMemberNode(identifier_ex)\n" +
  "                        RuleSpecNode(identifierOrKeyword_)\n" +
  "                          IdentifierNode(identifier)\n" +
  "                            PsiElement(Identifier)('b')\n" +
  "                    PsiElement('.')('.')\n" +
  "                    ObjectMemberNode(identifier_ex)\n" +
  "                      RuleSpecNode(identifierOrKeyword_)\n" +
  "                        IdentifierNode(identifier)\n" +
  "                          PsiElement(Identifier)('c')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('const')('const')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('def')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    ObjectDeclarationNode(objectExpression)\n" +
  "                      PsiElement('{')('{')\n" +
  "                      RuleSpecNode(objectProperties_)\n" +
  "                        ObjectPropertyDeclarationNode(ast_objectProperty)\n" +
  "                          ObjectPropertyAssignmentNode(propertyAssignment)\n" +
  "                            ObjectMemberNode(identifier_ex)\n" +
  "                              RuleSpecNode(identifierOrKeyword_)\n" +
  "                                IdentifierNode(identifier)\n" +
  "                                  PsiElement(Identifier)('a')\n" +
  "                        PsiElement(',')(',')\n" +
  "                        PsiWhiteSpace(' ')\n" +
  "                        ObjectPropertyDeclarationNode(ast_objectProperty)\n" +
  "                          ObjectPropertyAssignmentNode(propertyAssignment)\n" +
  "                            RuleSpecNode(expression_propName)\n" +
  "                              ObjectMemberNode(identifier_ex)\n" +
  "                                RuleSpecNode(identifierOrKeyword_)\n" +
  "                                  IdentifierNode(identifier)\n" +
  "                                    PsiElement(Identifier)('b')\n" +
  "                            PsiElement(':')(':')\n" +
  "                            PsiWhiteSpace(' ')\n" +
  "                            ExpressionNode(expression_single)\n" +
  "                              LiteralNode(literal)\n" +
  "                                RuleSpecNode(literal_numeric)\n" +
  "                                  PsiElement(DecimalIntegerLiteral)('1')\n" +
  "                      PsiElement('}')('}')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('const')('const')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('arr')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    ArrayExpressionNode(arrayExpression)\n" +
  "                      PsiElement('[')('[')\n" +
  "                      RuleSpecNode(elementList_)\n" +
  "                        RuleSpecNode(ast_arrayElement)\n" +
  "                          ExpressionNode(expression_single)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('a')\n" +
  "                        PsiElement(',')(',')\n" +
  "                        PsiWhiteSpace(' ')\n" +
  "                        RuleSpecNode(ast_arrayElement)\n" +
  "                          ExpressionNode(expression_single)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('b')\n" +
  "                        PsiElement(',')(',')\n" +
  "                        PsiWhiteSpace(' ')\n" +
  "                        RuleSpecNode(ast_arrayElement)\n" +
  "                          ExpressionNode(expression_single)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('c')\n" +
  "                      PsiElement(']')(']')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          AssignmentExpressionNode(assignmentExpression)\n" +
  "            RuleSpecNode(expression_leftHandSide)\n" +
  "              RuleSpecNode(memberExpression)\n" +
  "                ExpressionNode(expression_single)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('arr')\n" +
  "                PsiElement('[')('[')\n" +
  "                ExpressionNode(expression_single)\n" +
  "                  LiteralNode(literal)\n" +
  "                    RuleSpecNode(literal_numeric)\n" +
  "                      PsiElement(DecimalIntegerLiteral)('0')\n" +
  "                PsiElement(']')(']')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            RuleSpecNode(assignmentOperator_)\n" +
  "              PsiElement('=')('=')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            ExpressionNode(expression_single)\n" +
  "              LiteralNode(literal)\n" +
  "                RuleSpecNode(literal_string)\n" +
  "                  PsiElement(StringLiteral)(''a'')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      PsiElement(SingleLineComment)('//')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('let')('let')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('xyz')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          AssignmentExpressionNode(assignmentExpression)\n" +
  "            RuleSpecNode(expression_leftHandSide)\n" +
  "              IdentifierNode(identifier)\n" +
  "                PsiElement(Identifier)('xyz')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            RuleSpecNode(assignmentOperator_)\n" +
  "              PsiElement('=')('=')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            ExpressionNode(expression_single)\n" +
  "              LiteralNode(literal)\n" +
  "                RuleSpecNode(literal_string)\n" +
  "                  PsiElement(StringLiteral)('\"234\"')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      PsiElement(SingleLineComment)('//')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('const')('const')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('b')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    ExpressionNode(expression_single)\n" +
  "                      IdentifierNode(identifier)\n" +
  "                        PsiElement(Identifier)('s')\n" +
  "                    PsiWhiteSpace(' ')\n" +
  "                    PsiElement('instanceof')('instanceof')\n" +
  "                    PsiWhiteSpace(' ')\n" +
  "                    RuleSpecNode(namedTypeNode)\n" +
  "                      TypeNameNodePredefinedNode(typeNameNode_predefined)\n" +
  "                        PsiElement('string')('string')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      PsiElement(SingleLineComment)('//')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('const')('const')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('fn1')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    ArrowFunctionNode(arrowFunctionExpression)\n" +
  "                      PsiElement('(')('(')\n" +
  "                      FunctionParameterListNode(parameterList_)\n" +
  "                        FunctionParameterDeclarationNode(parameterDeclaration)\n" +
  "                          RuleSpecNode(ast_identifierOrPattern)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('a')\n" +
  "                        PsiElement(',')(',')\n" +
  "                        PsiWhiteSpace(' ')\n" +
  "                        FunctionParameterDeclarationNode(parameterDeclaration)\n" +
  "                          RuleSpecNode(ast_identifierOrPattern)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('b')\n" +
  "                      PsiElement(')')(')')\n" +
  "                      PsiWhiteSpace(' ')\n" +
  "                      PsiElement('=>')('=>')\n" +
  "                      PsiWhiteSpace(' ')\n" +
  "                      ArrowFunctionBodyNode(expression_functionBody)\n" +
  "                        ExpressionNode(expression_single)\n" +
  "                          ExpressionNode(expression_single)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('a')\n" +
  "                          PsiWhiteSpace(' ')\n" +
  "                          PsiElement('+')('+')\n" +
  "                          PsiWhiteSpace(' ')\n" +
  "                          ExpressionNode(expression_single)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('b')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          FunctionDeclarationNode(functionDeclaration)\n" +
  "            PsiElement('function')('function')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            IdentifierNode(identifier)\n" +
  "              PsiElement(Identifier)('fn2')\n" +
  "            PsiElement('(')('(')\n" +
  "            FunctionParameterListNode(parameterList_)\n" +
  "              FunctionParameterDeclarationNode(parameterDeclaration)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('a')\n" +
  "              PsiElement(',')(',')\n" +
  "              PsiWhiteSpace(' ')\n" +
  "              FunctionParameterDeclarationNode(parameterDeclaration)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('b')\n" +
  "            PsiElement(')')(')')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            BlockStatementNode(blockStatement)\n" +
  "              PsiElement('{')('{')\n" +
  "              PsiWhiteSpace('\\n')\n" +
  "              PsiWhiteSpace('    ')\n" +
  "              RuleSpecNode(statements_)\n" +
  "                StatementNode(statement)\n" +
  "                  VariableDeclarationNode(variableDeclaration)\n" +
  "                    RuleSpecNode(varModifier_)\n" +
  "                      PsiElement('const')('const')\n" +
  "                    PsiWhiteSpace(' ')\n" +
  "                    VariableDeclaratorsNode(variableDeclarators_)\n" +
  "                      VariableDeclaratorNode(variableDeclarator)\n" +
  "                        RuleSpecNode(ast_identifierOrPattern)\n" +
  "                          IdentifierNode(identifier)\n" +
  "                            PsiElement(Identifier)('c')\n" +
  "                        PsiWhiteSpace(' ')\n" +
  "                        RuleSpecNode(expression_initializer)\n" +
  "                          PsiElement('=')('=')\n" +
  "                          PsiWhiteSpace(' ')\n" +
  "                          ExpressionNode(expression_single)\n" +
  "                            LiteralNode(literal)\n" +
  "                              RuleSpecNode(literal_numeric)\n" +
  "                                PsiElement(DecimalIntegerLiteral)('5')\n" +
  "                    RuleSpecNode(eos__)\n" +
  "                      PsiElement(';')(';')\n" +
  "                PsiWhiteSpace('\\n')\n" +
  "                PsiWhiteSpace('    ')\n" +
  "                StatementNode(statement)\n" +
  "                  ReturnStatementNode(returnStatement)\n" +
  "                    PsiElement('return')('return')\n" +
  "                    PsiWhiteSpace(' ')\n" +
  "                    ExpressionNode(expression_single)\n" +
  "                      ExpressionNode(expression_single)\n" +
  "                        ExpressionNode(expression_single)\n" +
  "                          IdentifierNode(identifier)\n" +
  "                            PsiElement(Identifier)('a')\n" +
  "                        PsiWhiteSpace(' ')\n" +
  "                        PsiElement('+')('+')\n" +
  "                        PsiWhiteSpace(' ')\n" +
  "                        ExpressionNode(expression_single)\n" +
  "                          IdentifierNode(identifier)\n" +
  "                            PsiElement(Identifier)('b')\n" +
  "                      PsiWhiteSpace(' ')\n" +
  "                      PsiElement('+')('+')\n" +
  "                      PsiWhiteSpace(' ')\n" +
  "                      ExpressionNode(expression_single)\n" +
  "                        IdentifierNode(identifier)\n" +
  "                          PsiElement(Identifier)('c')\n" +
  "                    RuleSpecNode(eos__)\n" +
  "                      PsiElement(';')(';')\n" +
  "              PsiWhiteSpace('\\n')\n" +
  "              PsiElement('}')('}')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          FunctionDeclarationNode(functionDeclaration)\n" +
  "            PsiElement('function')('function')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            IdentifierNode(identifier)\n" +
  "              PsiElement(Identifier)('fn3')\n" +
  "            PsiElement('(')('(')\n" +
  "            FunctionParameterListNode(parameterList_)\n" +
  "              FunctionParameterDeclarationNode(parameterDeclaration)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('a')\n" +
  "                RuleSpecNode(namedTypeNode_annotation)\n" +
  "                  PsiElement(':')(':')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  RuleSpecNode(namedTypeNode)\n" +
  "                    TypeNameNodePredefinedNode(typeNameNode_predefined)\n" +
  "                      PsiElement('string')('string')\n" +
  "              PsiElement(',')(',')\n" +
  "              PsiWhiteSpace(' ')\n" +
  "              FunctionParameterDeclarationNode(parameterDeclaration)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('b')\n" +
  "                RuleSpecNode(namedTypeNode_annotation)\n" +
  "                  PsiElement(':')(':')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  RuleSpecNode(namedTypeNode)\n" +
  "                    TypeNameNodePredefinedNode(typeNameNode_predefined)\n" +
  "                      PsiElement('number')('number')\n" +
  "              PsiElement(',')(',')\n" +
  "              PsiWhiteSpace(' ')\n" +
  "              FunctionParameterDeclarationNode(parameterDeclaration)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('c')\n" +
  "                RuleSpecNode(namedTypeNode_annotation)\n" +
  "                  PsiElement(':')(':')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  RuleSpecNode(namedTypeNode)\n" +
  "                    QualifiedNameRootNode(qualifiedName_)\n" +
  "                      QualifiedNameNode(qualifiedName)\n" +
  "                        RuleSpecNode(qualifiedName_name_)\n" +
  "                          IdentifierNode(identifier)\n" +
  "                            PsiElement(Identifier)('XJsonDomainHandler')\n" +
  "              PsiElement(',')(',')\n" +
  "              PsiWhiteSpace(' ')\n" +
  "              FunctionParameterDeclarationNode(parameterDeclaration)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('d')\n" +
  "                RuleSpecNode(namedTypeNode_annotation)\n" +
  "                  PsiElement(':')(':')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  RuleSpecNode(namedTypeNode)\n" +
  "                    QualifiedNameRootNode(qualifiedName_)\n" +
  "                      QualifiedNameNode(qualifiedName)\n" +
  "                        RuleSpecNode(qualifiedName_name_)\n" +
  "                          IdentifierNode(identifier)\n" +
  "                            PsiElement(Identifier)('XJsonDomainHandler')\n" +
  "                        PsiElement('.')('.')\n" +
  "                        QualifiedNameNode(qualifiedName)\n" +
  "                          RuleSpecNode(qualifiedName_name_)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('Sub')\n" +
  "            PsiElement(')')(')')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            BlockStatementNode(blockStatement)\n" +
  "              PsiElement('{')('{')\n" +
  "              PsiWhiteSpace('\\n')\n" +
  "              PsiWhiteSpace('    ')\n" +
  "              RuleSpecNode(statements_)\n" +
  "                StatementNode(statement)\n" +
  "                  ReturnStatementNode(returnStatement)\n" +
  "                    PsiElement('return')('return')\n" +
  "                    PsiWhiteSpace(' ')\n" +
  "                    ExpressionNode(expression_single)\n" +
  "                      ExpressionNode(expression_single)\n" +
  "                        ExpressionNode(expression_single)\n" +
  "                          ExpressionNode(expression_single)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('a')\n" +
  "                          PsiWhiteSpace(' ')\n" +
  "                          PsiElement('+')('+')\n" +
  "                          PsiWhiteSpace(' ')\n" +
  "                          ExpressionNode(expression_single)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('b')\n" +
  "                        PsiWhiteSpace(' ')\n" +
  "                        PsiElement('+')('+')\n" +
  "                        PsiWhiteSpace(' ')\n" +
  "                        ExpressionNode(expression_single)\n" +
  "                          ExpressionNode(expression_single)\n" +
  "                            ExpressionNode(expression_single)\n" +
  "                              IdentifierNode(identifier)\n" +
  "                                PsiElement(Identifier)('c')\n" +
  "                            PsiElement('.')('.')\n" +
  "                            ObjectMemberNode(identifier_ex)\n" +
  "                              RuleSpecNode(identifierOrKeyword_)\n" +
  "                                IdentifierNode(identifier)\n" +
  "                                  PsiElement(Identifier)('getName')\n" +
  "                          CalleeArgumentsNode(arguments_)\n" +
  "                            PsiElement('(')('(')\n" +
  "                            PsiElement(')')(')')\n" +
  "                      PsiWhiteSpace(' ')\n" +
  "                      PsiElement('+')('+')\n" +
  "                      PsiWhiteSpace(' ')\n" +
  "                      ExpressionNode(expression_single)\n" +
  "                        ExpressionNode(expression_single)\n" +
  "                          ExpressionNode(expression_single)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('d')\n" +
  "                          PsiElement('.')('.')\n" +
  "                          ObjectMemberNode(identifier_ex)\n" +
  "                            RuleSpecNode(identifierOrKeyword_)\n" +
  "                              IdentifierNode(identifier)\n" +
  "                                PsiElement(Identifier)('getName')\n" +
  "                        CalleeArgumentsNode(arguments_)\n" +
  "                          PsiElement('(')('(')\n" +
  "                          PsiElement(')')(')')\n" +
  "                    RuleSpecNode(eos__)\n" +
  "                      PsiElement(';')(';')\n" +
  "              PsiWhiteSpace('\\n')\n" +
  "              PsiElement('}')('}')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      PsiElement(SingleLineComment)('//')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          RuleSpecNode(ifStatement)\n" +
  "            PsiElement('if')('if')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            PsiElement('(')('(')\n" +
  "            ExpressionNode(expression_single)\n" +
  "              ExpressionNode(expression_single)\n" +
  "                IdentifierNode(identifier)\n" +
  "                  PsiElement(Identifier)('a')\n" +
  "              PsiWhiteSpace(' ')\n" +
  "              PsiElement('>')('>')\n" +
  "              PsiWhiteSpace(' ')\n" +
  "              ExpressionNode(expression_single)\n" +
  "                LiteralNode(literal)\n" +
  "                  RuleSpecNode(literal_numeric)\n" +
  "                    PsiElement(DecimalIntegerLiteral)('2')\n" +
  "            PsiElement(')')(')')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            StatementNode(statement)\n" +
  "              BlockStatementNode(blockStatement)\n" +
  "                PsiElement('{')('{')\n" +
  "                PsiWhiteSpace('\\n')\n" +
  "                PsiWhiteSpace('    ')\n" +
  "                RuleSpecNode(statements_)\n" +
  "                  StatementNode(statement)\n" +
  "                    VariableDeclarationNode(variableDeclaration)\n" +
  "                      RuleSpecNode(varModifier_)\n" +
  "                        PsiElement('let')('let')\n" +
  "                      PsiWhiteSpace(' ')\n" +
  "                      VariableDeclaratorsNode(variableDeclarators_)\n" +
  "                        VariableDeclaratorNode(variableDeclarator)\n" +
  "                          RuleSpecNode(ast_identifierOrPattern)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('b')\n" +
  "                          PsiWhiteSpace(' ')\n" +
  "                          RuleSpecNode(expression_initializer)\n" +
  "                            PsiElement('=')('=')\n" +
  "                            PsiWhiteSpace(' ')\n" +
  "                            ExpressionNode(expression_single)\n" +
  "                              LiteralNode(literal)\n" +
  "                                RuleSpecNode(literal_numeric)\n" +
  "                                  PsiElement(DecimalIntegerLiteral)('3')\n" +
  "                      RuleSpecNode(eos__)\n" +
  "                        PsiElement(';')(';')\n" +
  "                  PsiWhiteSpace('\\n')\n" +
  "                  PsiWhiteSpace('    ')\n" +
  "                  StatementNode(statement)\n" +
  "                    RuleSpecNode(expressionStatement)\n" +
  "                      ExpressionNode(expression_single)\n" +
  "                        ExpressionNode(expression_single)\n" +
  "                          ExpressionNode(expression_single)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('a')\n" +
  "                          PsiElement('.')('.')\n" +
  "                          ObjectMemberNode(identifier_ex)\n" +
  "                            RuleSpecNode(identifierOrKeyword_)\n" +
  "                              IdentifierNode(identifier)\n" +
  "                                PsiElement(Identifier)('b')\n" +
  "                        CalleeArgumentsNode(arguments_)\n" +
  "                          PsiElement('(')('(')\n" +
  "                          ExpressionNode(expression_single)\n" +
  "                            IdentifierNode(identifier)\n" +
  "                              PsiElement(Identifier)('b')\n" +
  "                          PsiElement(',')(',')\n" +
  "                          PsiWhiteSpace(' ')\n" +
  "                          ExpressionNode(expression_single)\n" +
  "                            LiteralNode(literal)\n" +
  "                              RuleSpecNode(literal_numeric)\n" +
  "                                PsiElement(DecimalIntegerLiteral)('1')\n" +
  "                          PsiElement(')')(')')\n" +
  "                      RuleSpecNode(eos__)\n" +
  "                        PsiElement(';')(';')\n" +
  "                PsiWhiteSpace('\\n')\n" +
  "                PsiElement('}')('}')\n" +
  "  PsiWhiteSpace('\\n')\n" +
  ""

///|
///文本常量 other_text_75
let other_text_75 : String = "FILE\n" +
  "  ProgramNode(program)\n" +
  "    RuleSpecNode(topLevelStatements_)\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        RuleSpecNode(moduleDeclaration_import)\n" +
  "          ImportDeclarationNode(importAsDeclaration)\n" +
  "            PsiElement('import')('import')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            ImportSourceNode(ast_importSource)\n" +
  "              QualifiedNameNode(qualifiedName)\n" +
  "                RuleSpecNode(qualifiedName_name_)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('java')\n" +
  "                PsiElement('.')('.')\n" +
  "                QualifiedNameNode(qualifiedName)\n" +
  "                  RuleSpecNode(qualifiedName_name_)\n" +
  "                    IdentifierNode(identifier)\n" +
  "                      PsiElement(Identifier)('lang')\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiErrorElement:rule eos__ failed predicate: {this.lineTerminatorAhead()}?\n" +
  "\n" +
  "                PsiElement('.')('.')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          RuleSpecNode(emptyStatement)\n" +
  "            PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('const')('const')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('abc')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    <empty list>\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "      PsiWhiteSpace('\\n')\n" +
  "      TopLevelStatementNode(ast_topLevelStatement)\n" +
  "        StatementNode(statement)\n" +
  "          VariableDeclarationNode(variableDeclaration)\n" +
  "            RuleSpecNode(varModifier_)\n" +
  "              PsiElement('const')('const')\n" +
  "            PsiWhiteSpace(' ')\n" +
  "            VariableDeclaratorsNode(variableDeclarators_)\n" +
  "              VariableDeclaratorNode(variableDeclarator)\n" +
  "                RuleSpecNode(ast_identifierOrPattern)\n" +
  "                  IdentifierNode(identifier)\n" +
  "                    PsiElement(Identifier)('abc')\n" +
  "                PsiWhiteSpace(' ')\n" +
  "                RuleSpecNode(expression_initializer)\n" +
  "                  PsiElement('=')('=')\n" +
  "                  PsiWhiteSpace(' ')\n" +
  "                  ExpressionNode(expression_single)\n" +
  "                    ArrowFunctionNode(arrowFunctionExpression)\n" +
  "                      PsiElement('(')('(')\n" +
  "                      PsiElement(')')(')')\n" +
  "                      PsiWhiteSpace(' ')\n" +
  "                      PsiElement('=>')('=>')\n" +
  "                      ArrowFunctionBodyNode(expression_functionBody)\n" +
  "                        <empty list>\n" +
  "            RuleSpecNode(eos__)\n" +
  "              PsiElement(';')(';')\n" +
  "  PsiWhiteSpace('\\n')\n" +
  ""

///|
///文本常量 other_text_76
let other_text_76 : String = "<form xmlns:x=\"/nop/schema/xdsl.xdef\" x:schema=\"/nop/schema/xform.xdef\"\n" +
  "/>\n" +
  ""

///|
///文本常量 other_text_77
let other_text_77 : String = ""

///|
///文本常量 other_text_78
let other_text_78 : String = ""

///|
///文本常量 other_text_79
let other_text_79 : String = ""

///|
///文本常量 other_text_80
let other_text_80 : String = ""

///|
///文本常量 other_text_81
let other_text_81 : String = ""

///|
///文本常量 other_text_82
let other_text_82 : String = ""

///|
///文本常量 other_text_83
let other_text_83 : String = ""

///|
///文本常量 other_text_84
let other_text_84 : String = ""

///|
///文本常量 other_text_85
let other_text_85 : String = ""

///|
///文本常量 other_text_86
let other_text_86 : String = ""

///|
///文本常量 other_text_87
let other_text_87 : String = "/nop/converter/beans/converter-defaults.beans.xml"

///|
///文本常量 other_text_88
let other_text_88 : String = "/nop/record/beans/record-defaults.beans.xml"

///|
///文本常量 other_text_89
let other_text_89 : String = "/*\n" +
  "  @license\n" +
  "	Rollup.js v3.29.4\n" +
  "	Thu, 28 Sep 2023 04:54:30 GMT - commit 4e92d60fa90cead39481e3703d26e5d812f43bd1\n" +
  "\n" +
  "	https://github.com/rollup/rollup\n" +
  "\n" +
  "	Released under the MIT License.\n" +
  "*/\n" +
  "var e = \"3.29.4\";\n" +
  "function t(e4) {\n" +
  "  return e4 && e4.__esModule && Object.prototype.hasOwnProperty.call(e4, \"default\") ? e4.default : e4;\n" +
  "}\n" +
  "var s = { exports: {} };\n" +
  "!function(e4) {\n" +
  "  const t2 = \",\".charCodeAt(0), s2 = \";\".charCodeAt(0), i2 = \"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/\", n2 = new Uint8Array(64), r2 = new Uint8Array(128);\n" +
  "  for (let e5 = 0; e5 < i2.length; e5++) {\n" +
  "    const t3 = i2.charCodeAt(e5);\n" +
  "    n2[e5] = t3, r2[t3] = e5;\n" +
  "  }\n" +
  "  const o2 = \"undefined\" != typeof TextDecoder ? new TextDecoder() : \"undefined\" != typeof Buffer ? { decode: (e5) => Buffer.from(e5.buffer, e5.byteOffset, e5.byteLength).toString() } : { decode(e5) {\n" +
  "    let t3 = \"\";\n" +
  "    for (let s3 = 0; s3 < e5.length; s3++)\n" +
  "      t3 += String.fromCharCode(e5[s3]);\n" +
  "    return t3;\n" +
  "  } };\n" +
  "  function a2(e5) {\n" +
  "    const t3 = new Int32Array(5), s3 = [];\n" +
  "    let i3 = 0;\n" +
  "    do {\n" +
  "      const n3 = l2(e5, i3), r3 = [];\n" +
  "      let o3 = true, a3 = 0;\n" +
  "      t3[0] = 0;\n" +
  "      for (let s4 = i3; s4 < n3; s4++) {\n" +
  "        let i4;\n" +
  "        s4 = c2(e5, s4, t3, 0);\n" +
  "        const l3 = t3[0];\n" +
  "        l3 < a3 && (o3 = false), a3 = l3, h2(e5, s4, n3) ? (s4 = c2(e5, s4, t3, 1), s4 = c2(e5, s4, t3, 2), s4 = c2(e5, s4, t3, 3), h2(e5, s4, n3) ? (s4 = c2(e5, s4, t3, 4), i4 = [l3, t3[1], t3[2], t3[3], t3[4]]) : i4 = [l3, t3[1], t3[2], t3[3]]) : i4 = [l3], r3.push(i4);\n" +
  "      }\n" +
  "      o3 || u2(r3), s3.push(r3), i3 = n3 + 1;\n" +
  "    } while (i3 <= e5.length);\n" +
  "    return s3;\n" +
  "  }\n" +
  "  function l2(e5, t3) {\n" +
  "    const s3 = e5.indexOf(\";\", t3);\n" +
  "    return -1 === s3 ? e5.length : s3;\n" +
  "  }\n" +
  "  function c2(e5, t3, s3, i3) {\n" +
  "    let n3 = 0, o3 = 0, a3 = 0;\n" +
  "    do {\n" +
  "      const s4 = e5.charCodeAt(t3++);\n" +
  "      a3 = r2[s4], n3 |= (31 & a3) << o3, o3 += 5;\n" +
  "    } while (32 & a3);\n" +
  "    const l3 = 1 & n3;\n" +
  "    return n3 >>>= 1, l3 && (n3 = -2147483648 | -n3), s3[i3] += n3, t3;\n" +
  "  }\n" +
  "  function h2(e5, s3, i3) {\n" +
  "    return !(s3 >= i3) && e5.charCodeAt(s3) !== t2;\n" +
  "  }\n" +
  "  function u2(e5) {\n" +
  "    e5.sort(d2);\n" +
  "  }\n" +
  "  function d2(e5, t3) {\n" +
  "    return e5[0] - t3[0];\n" +
  "  }\n" +
  "  function p2(e5) {\n" +
  "    const i3 = new Int32Array(5), n3 = 16384, r3 = n3 - 36, a3 = new Uint8Array(n3), l3 = a3.subarray(0, r3);\n" +
  "    let c3 = 0, h3 = \"\";\n" +
  "    for (let u3 = 0; u3 < e5.length; u3++) {\n" +
  "      const d3 = e5[u3];\n" +
  "      if (u3 > 0 && (c3 === n3 && (h3 += o2.decode(a3), c3 = 0), a3[c3++] = s2), 0 !== d3.length) {\n" +
  "        i3[0] = 0;\n" +
  "        for (let e6 = 0; e6 < d3.length; e6++) {\n" +
  "          const s3 = d3[e6];\n" +
  "          c3 > r3 && (h3 += o2.decode(l3), a3.copyWithin(0, r3, c3), c3 -= r3), e6 > 0 && (a3[c3++] = t2), c3 = f2(a3, c3, i3, s3, 0), 1 !== s3.length && (c3 = f2(a3, c3, i3, s3, 1), c3 = f2(a3, c3, i3, s3, 2), c3 = f2(a3, c3, i3, s3, 3), 4 !== s3.length && (c3 = f2(a3, c3, i3, s3, 4)));\n" +
  "        }\n" +
  "      }\n" +
  "    }\n" +
  "    return h3 + o2.decode(a3.subarray(0, c3));\n" +
  "  }\n" +
  "  function f2(e5, t3, s3, i3, r3) {\n" +
  "    const o3 = i3[r3];\n" +
  "    let a3 = o3 - s3[r3];\n" +
  "    s3[r3] = o3, a3 = a3 < 0 ? -a3 << 1 | 1 : a3 << 1;\n" +
  "    do {\n" +
  "      let s4 = 31 & a3;\n" +
  "      a3 >>>= 5, a3 > 0 && (s4 |= 32), e5[t3++] = n2[s4];\n" +
  "    } while (a3 > 0);\n" +
  "    return t3;\n" +
  "  }\n" +
  "  e4.decode = a2, e4.encode = p2, Object.defineProperty(e4, \"__esModule\", { value: true });\n" +
  "}(s.exports);\n" +
  "var i = s.exports;\n" +
  "class n {\n" +
  "  constructor(e4) {\n" +
  "    this.bits = e4 instanceof n ? e4.bits.slice() : [];\n" +
  "  }\n" +
  "  add(e4) {\n" +
  "    this.bits[e4 >> 5] |= 1 << (31 & e4);\n" +
  "  }\n" +
  "  has(e4) {\n" +
  "    return !!(this.bits[e4 >> 5] & 1 << (31 & e4));\n" +
  "  }\n" +
  "}\n" +
  "let r = class e2 {\n" +
  "  constructor(e4, t2, s2) {\n" +
  "    this.start = e4, this.end = t2, this.original = s2, this.intro = \"\", this.outro = \"\", this.content = s2, this.storeName = false, this.edited = false, this.previous = null, this.next = null;\n" +
  "  }\n" +
  "  appendLeft(e4) {\n" +
  "    this.outro += e4;\n" +
  "  }\n" +
  "  appendRight(e4) {\n" +
  "    this.intro = this.intro + e4;\n" +
  "  }\n" +
  "  clone() {\n" +
  "    const t2 = new e2(this.start, this.end, this.original);\n" +
  "    return t2.intro = this.intro, t2.outro = this.outro, t2.content = this.content, t2.storeName = this.storeName, t2.edited = this.edited, t2;\n" +
  "  }\n" +
  "  contains(e4) {\n" +
  "    return this.start < e4 && e4 < this.end;\n" +
  "  }\n" +
  "  eachNext(e4) {\n" +
  "    let t2 = this;\n" +
  "    for (; t2; )\n" +
  "      e4(t2), t2 = t2.next;\n" +
  "  }\n" +
  "  eachPrevious(e4) {\n" +
  "    let t2 = this;\n" +
  "    for (; t2; )\n" +
  "      e4(t2), t2 = t2.previous;\n" +
  "  }\n" +
  "  edit(e4, t2, s2) {\n" +
  "    return this.content = e4, s2 || (this.intro = \"\", this.outro = \"\"), this.storeName = t2, this.edited = true, this;\n" +
  "  }\n" +
  "  prependLeft(e4) {\n" +
  "    this.outro = e4 + this.outro;\n" +
  "  }\n" +
  "  prependRight(e4) {\n" +
  "    this.intro = e4 + this.intro;\n" +
  "  }\n" +
  "  split(t2) {\n" +
  "    const s2 = t2 - this.start, i2 = this.original.slice(0, s2), n2 = this.original.slice(s2);\n" +
  "    this.original = i2;\n" +
  "    const r2 = new e2(t2, this.end, n2);\n" +
  "    return r2.outro = this.outro, this.outro = \"\", this.end = t2, this.edited ? (r2.edit(\"\", false), this.content = \"\") : this.content = i2, r2.next = this.next, r2.next && (r2.next.previous = r2), r2.previous = this, this.next = r2, r2;\n" +
  "  }\n" +
  "  toString() {\n" +
  "    return this.intro + this.content + this.outro;\n" +
  "  }\n" +
  "  trimEnd(e4) {\n" +
  "    if (this.outro = this.outro.replace(e4, \"\"), this.outro.length)\n" +
  "      return true;\n" +
  "    const t2 = this.content.replace(e4, \"\");\n" +
  "    return t2.length ? (t2 !== this.content && (this.split(this.start + t2.length).edit(\"\", void 0, true), this.edited && this.edit(t2, this.storeName, true)), true) : (this.edit(\"\", void 0, true), this.intro = this.intro.replace(e4, \"\"), !!this.intro.length || void 0);\n" +
  "  }\n" +
  "  trimStart(e4) {\n" +
  "    if (this.intro = this.intro.replace(e4, \"\"), this.intro.length)\n" +
  "      return true;\n" +
  "    const t2 = this.content.replace(e4, \"\");\n" +
  "    if (t2.length) {\n" +
  "      if (t2 !== this.content) {\n" +
  "        const e5 = this.split(this.end - t2.length);\n" +
  "        this.edited && e5.edit(t2, this.storeName, true), this.edit(\"\", void 0, true);\n" +
  "      }\n" +
  "      return true;\n" +
  "    }\n" +
  "    return this.edit(\"\", void 0, true), this.outro = this.outro.replace(e4, \"\"), !!this.outro.length || void 0;\n" +
  "  }\n" +
  "};\n" +
  "function o() {\n" +
  "  return \"undefined\" != typeof window && \"function\" == typeof window.btoa ? (e4) => window.btoa(unescape(encodeURIComponent(e4))) : \"function\" == typeof Buffer ? (e4) => Buffer.from(e4, \"utf-8\").toString(\"base64\") : () => {\n" +
  "    throw new Error(\"Unsupported environment: `window.btoa` or `Buffer` should be supported.\");\n" +
  "  };\n" +
  "}\n" +
  "const a = o();\n" +
  "class l {\n" +
  "  constructor(e4) {\n" +
  "    this.version = 3, this.file = e4.file, this.sources = e4.sources, this.sourcesContent = e4.sourcesContent, this.names = e4.names, this.mappings = i.encode(e4.mappings), void 0 !== e4.x_google_ignoreList && (this.x_google_ignoreList = e4.x_google_ignoreList);\n" +
  "  }\n" +
  "  toString() {\n" +
  "    return JSON.stringify(this);\n" +
  "  }\n" +
  "  toUrl() {\n" +
  "    return \"data:application/json;charset=utf-8;base64,\" + a(this.toString());\n" +
  "  }\n" +
  "}\n" +
  "function c(e4, t2) {\n" +
  "  const s2 = e4.split(/[/\\\\]/), i2 = t2.split(/[/\\\\]/);\n" +
  "  for (s2.pop(); s2[0] === i2[0]; )\n" +
  "    s2.shift(), i2.shift();\n" +
  "  if (s2.length) {\n" +
  "    let e5 = s2.length;\n" +
  "    for (; e5--; )\n" +
  "      s2[e5] = \"..\";\n" +
  "  }\n" +
  "  return s2.concat(i2).join(\"/\");\n" +
  "}\n" +
  "const h = Object.prototype.toString;\n" +
  "function u(e4) {\n" +
  "  return \"[object Object]\" === h.call(e4);\n" +
  "}\n" +
  "function d(e4) {\n" +
  "  const t2 = e4.split(\"\\n\"), s2 = [];\n" +
  "  for (let e5 = 0, i2 = 0; e5 < t2.length; e5++)\n" +
  "    s2.push(i2), i2 += t2[e5].length + 1;\n" +
  "  return function(e5) {\n" +
  "    let t3 = 0, i2 = s2.length;\n" +
  "    for (; t3 < i2; ) {\n" +
  "      const n3 = t3 + i2 >> 1;\n" +
  "      e5 < s2[n3] ? i2 = n3 : t3 = n3 + 1;\n" +
  "    }\n" +
  "    const n2 = t3 - 1;\n" +
  "    return { line: n2, column: e5 - s2[n2] };\n" +
  "  };\n" +
  "}\n" +
  "const p = /\\w/;\n" +
  "class f {\n" +
  "  constructor(e4) {\n" +
  "    this.hires = e4, this.generatedCodeLine = 0, this.generatedCodeColumn = 0, this.raw = [], this.rawSegments = this.raw[this.generatedCodeLine] = [], this.pending = null;\n" +
  "  }\n" +
  "  addEdit(e4, t2, s2, i2) {\n" +
  "    if (t2.length) {\n" +
  "      const t3 = [this.generatedCodeColumn, e4, s2.line, s2.column];\n" +
  "      i2 >= 0 && t3.push(i2), this.rawSegments.push(t3);\n" +
  "    } else\n" +
  "      this.pending && this.rawSegments.push(this.pending);\n" +
  "    this.advance(t2), this.pending = null;\n" +
  "  }\n" +
  "  addUneditedChunk(e4, t2, s2, i2, n2) {\n" +
  "    let r2 = t2.start, o2 = true, a2 = false;\n" +
  "    for (; r2 < t2.end; ) {\n" +
  "      if (this.hires || o2 || n2.has(r2)) {\n" +
  "        const t3 = [this.generatedCodeColumn, e4, i2.line, i2.column];\n" +
  "        \"boundary\" === this.hires ? p.test(s2[r2]) ? a2 || (this.rawSegments.push(t3), a2 = true) : (this.rawSegments.push(t3), a2 = false) : this.rawSegments.push(t3);\n" +
  "      }\n" +
  "      \"\\n\" === s2[r2] ? (i2.line += 1, i2.column = 0, this.generatedCodeLine += 1, this.raw[this.generatedCodeLine] = this.rawSegments = [], this.generatedCodeColumn = 0, o2 = true) : (i2.column += 1, this.generatedCodeColumn += 1, o2 = false), r2 += 1;\n" +
  "    }\n" +
  "    this.pending = null;\n" +
  "  }\n" +
  "  advance(e4) {\n" +
  "    if (!e4)\n" +
  "      return;\n" +
  "    const t2 = e4.split(\"\\n\");\n" +
  "    if (t2.length > 1) {\n" +
  "      for (let e5 = 0; e5 < t2.length - 1; e5++)\n" +
  "        this.generatedCodeLine++, this.raw[this.generatedCodeLine] = this.rawSegments = [];\n" +
  "      this.generatedCodeColumn = 0;\n" +
  "    }\n" +
  "    this.generatedCodeColumn += t2[t2.length - 1].length;\n" +
  "  }\n" +
  "}\n" +
  "const m = \"\\n\", g = { insertLeft: false, insertRight: false, storeName: false };\n" +
  "class y {\n" +
  "  constructor(e4, t2 = {}) {\n" +
  "    const s2 = new r(0, e4.length, e4);\n" +
  "    Object.defineProperties(this, { original: { writable: true, value: e4 }, outro: { writable: true, value: \"\" }, intro: { writable: true, value: \"\" }, firstChunk: { writable: true, value: s2 }, lastChunk: { writable: true, value: s2 }, lastSearchedChunk: { writable: true, value: s2 }, byStart: { writable: true, value: {} }, byEnd: { writable: true, value: {} }, filename: { writable: true, value: t2.filename }, indentExclusionRanges: { writable: true, value: t2.indentExclusionRanges }, sourcemapLocations: { writable: true, value: new n() }, storedNames: { writable: true, value: {} }, indentStr: { writable: true, value: void 0 }, ignoreList: { writable: true, value: t2.ignoreList } }), this.byStart[0] = s2, this.byEnd[e4.length] = s2;\n" +
  "  }\n" +
  "  addSourcemapLocation(e4) {\n" +
  "    this.sourcemapLocations.add(e4);\n" +
  "  }\n" +
  "  append(e4) {\n" +
  "    if (\"string\" != typeof e4)\n" +
  "      throw new TypeError(\"outro content must be a string\");\n" +
  "    return this.outro += e4, this;\n" +
  "  }\n" +
  "  appendLeft(e4, t2) {\n" +
  "    if (\"string\" != typeof t2)\n" +
  "      throw new TypeError(\"inserted content must be a string\");\n" +
  "    this._split(e4);\n" +
  "    const s2 = this.byEnd[e4];\n" +
  "    return s2 ? s2.appendLeft(t2) : this.intro += t2, this;\n" +
  "  }\n" +
  "  appendRight(e4, t2) {\n" +
  "    if (\"string\" != typeof t2)\n" +
  "      throw new TypeError(\"inserted content must be a string\");\n" +
  "    this._split(e4);\n" +
  "    const s2 = this.byStart[e4];\n" +
  "    return s2 ? s2.appendRight(t2) : this.outro += t2, this;\n" +
  "  }\n" +
  "  clone() {\n" +
  "    const e4 = new y(this.original, { filename: this.filename });\n" +
  "    let t2 = this.firstChunk, s2 = e4.firstChunk = e4.lastSearchedChunk = t2.clone();\n" +
  "    for (; t2; ) {\n" +
  "      e4.byStart[s2.start] = s2, e4.byEnd[s2.end] = s2;\n" +
  "      const i2 = t2.next, n2 = i2 && i2.clone();\n" +
  "      n2 && (s2.next = n2, n2.previous = s2, s2 = n2), t2 = i2;\n" +
  "    }\n" +
  "    return e4.lastChunk = s2, this.indentExclusionRanges && (e4.indentExclusionRanges = this.indentExclusionRanges.slice()), e4.sourcemapLocations = new n(this.sourcemapLocations), e4.intro = this.intro, e4.outro = this.outro, e4;\n" +
  "  }\n" +
  "  generateDecodedMap(e4) {\n" +
  "    e4 = e4 || {};\n" +
  "    const t2 = Object.keys(this.storedNames), s2 = new f(e4.hires), i2 = d(this.original);\n" +
  "    return this.intro && s2.advance(this.intro), this.firstChunk.eachNext((e5) => {\n" +
  "      const n2 = i2(e5.start);\n" +
  "      e5.intro.length && s2.advance(e5.intro), e5.edited ? s2.addEdit(0, e5.content, n2, e5.storeName ? t2.indexOf(e5.original) : -1) : s2.addUneditedChunk(0, e5, this.original, n2, this.sourcemapLocations), e5.outro.length && s2.advance(e5.outro);\n" +
  "    }), { file: e4.file ? e4.file.split(/[/\\\\]/).pop() : void 0, sources: [e4.source ? c(e4.file || \"\", e4.source) : e4.file || \"\"], sourcesContent: e4.includeContent ? [this.original] : void 0, names: t2, mappings: s2.raw, x_google_ignoreList: this.ignoreList ? [0] : void 0 };\n" +
  "  }\n" +
  "  generateMap(e4) {\n" +
  "    return new l(this.generateDecodedMap(e4));\n" +
  "  }\n" +
  "  _ensureindentStr() {\n" +
  "    void 0 === this.indentStr && (this.indentStr = function(e4) {\n" +
  "      const t2 = e4.split(\"\\n\"), s2 = t2.filter((e5) => /^\\t+/.test(e5)), i2 = t2.filter((e5) => /^ {2,}/.test(e5));\n" +
  "      if (0 === s2.length && 0 === i2.length)\n" +
  "        return null;\n" +
  "      if (s2.length >= i2.length)\n" +
  "        return \"	\";\n" +
  "      const n2 = i2.reduce((e5, t3) => {\n" +
  "        const s3 = /^ +/.exec(t3)[0].length;\n" +
  "        return Math.min(s3, e5);\n" +
  "      }, 1 / 0);\n" +
  "      return new Array(n2 + 1).join(\" \");\n" +
  "    }(this.original));\n" +
  "  }\n" +
  "  _getRawIndentString() {\n" +
  "    return this._ensureindentStr(), this.indentStr;\n" +
  "  }\n" +
  "  getIndentString() {\n" +
  "    return this._ensureindentStr(), null === this.indentStr ? \"	\" : this.indentStr;\n" +
  "  }\n" +
  "  indent(e4, t2) {\n" +
  "    const s2 = /^[^\\r\\n]/gm;\n" +
  "    if (u(e4) && (t2 = e4, e4 = void 0), void 0 === e4 && (this._ensureindentStr(), e4 = this.indentStr || \"	\"), \"\" === e4)\n" +
  "      return this;\n" +
  "    const i2 = {};\n" +
  "    if ((t2 = t2 || {}).exclude) {\n" +
  "      (\"number\" == typeof t2.exclude[0] ? [t2.exclude] : t2.exclude).forEach((e5) => {\n" +
  "        for (let t3 = e5[0]; t3 < e5[1]; t3 += 1)\n" +
  "          i2[t3] = true;\n" +
  "      });\n" +
  "    }\n" +
  "    let n2 = false !== t2.indentStart;\n" +
  "    const r2 = (t3) => n2 ? `\u{24}{e4}\u{24}{t3}` : (n2 = true, t3);\n" +
  "    this.intro = this.intro.replace(s2, r2);\n" +
  "    let o2 = 0, a2 = this.firstChunk;\n" +
  "    for (; a2; ) {\n" +
  "      const t3 = a2.end;\n" +
  "      if (a2.edited)\n" +
  "        i2[o2] || (a2.content = a2.content.replace(s2, r2), a2.content.length && (n2 = \"\\n\" === a2.content[a2.content.length - 1]));\n" +
  "      else\n" +
  "        for (o2 = a2.start; o2 < t3; ) {\n" +
  "          if (!i2[o2]) {\n" +
  "            const t4 = this.original[o2];\n" +
  "            \"\\n\" === t4 ? n2 = true : \"\\r\" !== t4 && n2 && (n2 = false, o2 === a2.start || (this._splitChunk(a2, o2), a2 = a2.next), a2.prependRight(e4));\n" +
  "          }\n" +
  "          o2 += 1;\n" +
  "        }\n" +
  "      o2 = a2.end, a2 = a2.next;\n" +
  "    }\n" +
  "    return this.outro = this.outro.replace(s2, r2), this;\n" +
  "  }\n" +
  "  insert() {\n" +
  "    throw new Error(\"magicString.insert(...) is deprecated. Use prependRight(...) or appendLeft(...)\");\n" +
  "  }\n" +
  "  insertLeft(e4, t2) {\n" +
  "    return g.insertLeft || (console.warn(\"magicString.insertLeft(...) is deprecated. Use magicString.appendLeft(...) instead\"), g.insertLeft = true), this.appendLeft(e4, t2);\n" +
  "  }\n" +
  "  insertRight(e4, t2) {\n" +
  "    return g.insertRight || (console.warn(\"magicString.insertRight(...) is deprecated. Use magicString.prependRight(...) instead\"), g.insertRight = true), this.prependRight(e4, t2);\n" +
  "  }\n" +
  "  move(e4, t2, s2) {\n" +
  "    if (s2 >= e4 && s2 <= t2)\n" +
  "      throw new Error(\"Cannot move a selection inside itself\");\n" +
  "    this._split(e4), this._split(t2), this._split(s2);\n" +
  "    const i2 = this.byStart[e4], n2 = this.byEnd[t2], r2 = i2.previous, o2 = n2.next, a2 = this.byStart[s2];\n" +
  "    if (!a2 && n2 === this.lastChunk)\n" +
  "      return this;\n" +
  "    const l2 = a2 ? a2.previous : this.lastChunk;\n" +
  "    return r2 && (r2.next = o2), o2 && (o2.previous = r2), l2 && (l2.next = i2), a2 && (a2.previous = n2), i2.previous || (this.firstChunk = n2.next), n2.next || (this.lastChunk = i2.previous, this.lastChunk.next = null), i2.previous = l2, n2.next = a2 || null, l2 || (this.firstChunk = i2), a2 || (this.lastChunk = n2), this;\n" +
  "  }\n" +
  "  overwrite(e4, t2, s2, i2) {\n" +
  "    return i2 = i2 || {}, this.update(e4, t2, s2, { ...i2, overwrite: !i2.contentOnly });\n" +
  "  }\n" +
  "  update(e4, t2, s2, i2) {\n" +
  "    if (\"string\" != typeof s2)\n" +
  "      throw new TypeError(\"replacement content must be a string\");\n" +
  "    for (; e4 < 0; )\n" +
  "      e4 += this.original.length;\n" +
  "    for (; t2 < 0; )\n" +
  "      t2 += this.original.length;\n" +
  "    if (t2 > this.original.length)\n" +
  "      throw new Error(\"end is out of bounds\");\n" +
  "    if (e4 === t2)\n" +
  "      throw new Error(\"Cannot overwrite a zero-length range – use appendLeft or prependRight instead\");\n" +
  "    this._split(e4), this._split(t2), true === i2 && (g.storeName || (console.warn(\"The final argument to magicString.overwrite(...) should be an options object. See https://github.com/rich-harris/magic-string\"), g.storeName = true), i2 = { storeName: true });\n" +
  "    const n2 = void 0 !== i2 && i2.storeName, o2 = void 0 !== i2 && i2.overwrite;\n" +
  "    if (n2) {\n" +
  "      const s3 = this.original.slice(e4, t2);\n" +
  "      Object.defineProperty(this.storedNames, s3, { writable: true, value: true, enumerable: true });\n" +
  "    }\n" +
  "    const a2 = this.byStart[e4], l2 = this.byEnd[t2];\n" +
  "    if (a2) {\n" +
  "      let e5 = a2;\n" +
  "      for (; e5 !== l2; ) {\n" +
  "        if (e5.next !== this.byStart[e5.end])\n" +
  "          throw new Error(\"Cannot overwrite across a split point\");\n" +
  "        e5 = e5.next, e5.edit(\"\", false);\n" +
  "      }\n" +
  "      a2.edit(s2, n2, !o2);\n" +
  "    } else {\n" +
  "      const i3 = new r(e4, t2, \"\").edit(s2, n2);\n" +
  "      l2.next = i3, i3.previous = l2;\n" +
  "    }\n" +
  "    return this;\n" +
  "  }\n" +
  "  prepend(e4) {\n" +
  "    if (\"string\" != typeof e4)\n" +
  "      throw new TypeError(\"outro content must be a string\");\n" +
  "    return this.intro = e4 + this.intro, this;\n" +
  "  }\n" +
  "  prependLeft(e4, t2) {\n" +
  "    if (\"string\" != typeof t2)\n" +
  "      throw new TypeError(\"inserted content must be a string\");\n" +
  "    this._split(e4);\n" +
  "    const s2 = this.byEnd[e4];\n" +
  "    return s2 ? s2.prependLeft(t2) : this.intro = t2 + this.intro, this;\n" +
  "  }\n" +
  "  prependRight(e4, t2) {\n" +
  "    if (\"string\" != typeof t2)\n" +
  "      throw new TypeError(\"inserted content must be a string\");\n" +
  "    this._split(e4);\n" +
  "    const s2 = this.byStart[e4];\n" +
  "    return s2 ? s2.prependRight(t2) : this.outro = t2 + this.outro, this;\n" +
  "  }\n" +
  "  remove(e4, t2) {\n" +
  "    for (; e4 < 0; )\n" +
  "      e4 += this.original.length;\n" +
  "    for (; t2 < 0; )\n" +
  "      t2 += this.original.length;\n" +
  "    if (e4 === t2)\n" +
  "      return this;\n" +
  "    if (e4 < 0 || t2 > this.original.length)\n" +
  "      throw new Error(\"Character is out of bounds\");\n" +
  "    if (e4 > t2)\n" +
  "      throw new Error(\"end must be greater than start\");\n" +
  "    this._split(e4), this._split(t2);\n" +
  "    let s2 = this.byStart[e4];\n" +
  "    for (; s2; )\n" +
  "      s2.intro = \"\", s2.outro = \"\", s2.edit(\"\"), s2 = t2 > s2.end ? this.byStart[s2.end] : null;\n" +
  "    return this;\n" +
  "  }\n" +
  "  lastChar() {\n" +
  "    if (this.outro.length)\n" +
  "      return this.outro[this.outro.length - 1];\n" +
  "    let e4 = this.lastChunk;\n" +
  "    do {\n" +
  "      if (e4.outro.length)\n" +
  "        return e4.outro[e4.outro.length - 1];\n" +
  "      if (e4.content.length)\n" +
  "        return e4.content[e4.content.length - 1];\n" +
  "      if (e4.intro.length)\n" +
  "        return e4.intro[e4.intro.length - 1];\n" +
  "    } while (e4 = e4.previous);\n" +
  "    return this.intro.length ? this.intro[this.intro.length - 1] : \"\";\n" +
  "  }\n" +
  "  lastLine() {\n" +
  "    let e4 = this.outro.lastIndexOf(m);\n" +
  "    if (-1 !== e4)\n" +
  "      return this.outro.substr(e4 + 1);\n" +
  "    let t2 = this.outro, s2 = this.lastChunk;\n" +
  "    do {\n" +
  "      if (s2.outro.length > 0) {\n" +
  "        if (e4 = s2.outro.lastIndexOf(m), -1 !== e4)\n" +
  "          return s2.outro.substr(e4 + 1) + t2;\n" +
  "        t2 = s2.outro + t2;\n" +
  "      }\n" +
  "      if (s2.content.length > 0) {\n" +
  "        if (e4 = s2.content.lastIndexOf(m), -1 !== e4)\n" +
  "          return s2.content.substr(e4 + 1) + t2;\n" +
  "        t2 = s2.content + t2;\n" +
  "      }\n" +
  "      if (s2.intro.length > 0) {\n" +
  "        if (e4 = s2.intro.lastIndexOf(m), -1 !== e4)\n" +
  "          return s2.intro.substr(e4 + 1) + t2;\n" +
  "        t2 = s2.intro + t2;\n" +
  "      }\n" +
  "    } while (s2 = s2.previous);\n" +
  "    return e4 = this.intro.lastIndexOf(m), -1 !== e4 ? this.intro.substr(e4 + 1) + t2 : this.intro + t2;\n" +
  "  }\n" +
  "  slice(e4 = 0, t2 = this.original.length) {\n" +
  "    for (; e4 < 0; )\n" +
  "      e4 += this.original.length;\n" +
  "    for (; t2 < 0; )\n" +
  "      t2 += this.original.length;\n" +
  "    let s2 = \"\", i2 = this.firstChunk;\n" +
  "    for (; i2 && (i2.start > e4 || i2.end <= e4); ) {\n" +
  "      if (i2.start < t2 && i2.end >= t2)\n" +
  "        return s2;\n" +
  "      i2 = i2.next;\n" +
  "    }\n" +
  "    if (i2 && i2.edited && i2.start !== e4)\n" +
  "      throw new Error(`Cannot use replaced character \u{24}{e4} as slice start anchor.`);\n" +
  "    const n2 = i2;\n" +
  "    for (; i2; ) {\n" +
  "      !i2.intro || n2 === i2 && i2.start !== e4 || (s2 += i2.intro);\n" +
  "      const r2 = i2.start < t2 && i2.end >= t2;\n" +
  "      if (r2 && i2.edited && i2.end !== t2)\n" +
  "        throw new Error(`Cannot use replaced character \u{24}{t2} as slice end anchor.`);\n" +
  "      const o2 = n2 === i2 ? e4 - i2.start : 0, a2 = r2 ? i2.content.length + t2 - i2.end : i2.content.length;\n" +
  "      if (s2 += i2.content.slice(o2, a2), !i2.outro || r2 && i2.end !== t2 || (s2 += i2.outro), r2)\n" +
  "        break;\n" +
  "      i2 = i2.next;\n" +
  "    }\n" +
  "    return s2;\n" +
  "  }\n" +
  "  snip(e4, t2) {\n" +
  "    const s2 = this.clone();\n" +
  "    return s2.remove(0, e4), s2.remove(t2, s2.original.length), s2;\n" +
  "  }\n" +
  "  _split(e4) {\n" +
  "    if (this.byStart[e4] || this.byEnd[e4])\n" +
  "      return;\n" +
  "    let t2 = this.lastSearchedChunk;\n" +
  "    const s2 = e4 > t2.end;\n" +
  "    for (; t2; ) {\n" +
  "      if (t2.contains(e4))\n" +
  "        return this._splitChunk(t2, e4);\n" +
  "      t2 = s2 ? this.byStart[t2.end] : this.byEnd[t2.start];\n" +
  "    }\n" +
  "  }\n" +
  "  _splitChunk(e4, t2) {\n" +
  "    if (e4.edited && e4.content.length) {\n" +
  "      const s3 = d(this.original)(t2);\n" +
  "      throw new Error(`Cannot split a chunk that has already been edited (\u{24}{s3.line}:\u{24}{s3.column} – \"\u{24}{e4.original}\")`);\n" +
  "    }\n" +
  "    const s2 = e4.split(t2);\n" +
  "    return this.byEnd[t2] = e4, this.byStart[t2] = s2, this.byEnd[s2.end] = s2, e4 === this.lastChunk && (this.lastChunk = s2), this.lastSearchedChunk = e4, true;\n" +
  "  }\n" +
  "  toString() {\n" +
  "    let e4 = this.intro, t2 = this.firstChunk;\n" +
  "    for (; t2; )\n" +
  "      e4 += t2.toString(), t2 = t2.next;\n" +
  "    return e4 + this.outro;\n" +
  "  }\n" +
  "  isEmpty() {\n" +
  "    let e4 = this.firstChunk;\n" +
  "    do {\n" +
  "      if (e4.intro.length && e4.intro.trim() || e4.content.length && e4.content.trim() || e4.outro.length && e4.outro.trim())\n" +
  "        return false;\n" +
  "    } while (e4 = e4.next);\n" +
  "    return true;\n" +
  "  }\n" +
  "  length() {\n" +
  "    let e4 = this.firstChunk, t2 = 0;\n" +
  "    do {\n" +
  "      t2 += e4.intro.length + e4.content.length + e4.outro.length;\n" +
  "    } while (e4 = e4.next);\n" +
  "    return t2;\n" +
  "  }\n" +
  "  trimLines() {\n" +
  "    return this.trim(\"[\\\\r\\\\n]\");\n" +
  "  }\n" +
  "  trim(e4) {\n" +
  "    return this.trimStart(e4).trimEnd(e4);\n" +
  "  }\n" +
  "  trimEndAborted(e4) {\n" +
  "    const t2 = new RegExp((e4 || \"\\\\s\") + \"+\u{24}\");\n" +
  "    if (this.outro = this.outro.replace(t2, \"\"), this.outro.length)\n" +
  "      return true;\n" +
  "    let s2 = this.lastChunk;\n" +
  "    do {\n" +
  "      const e5 = s2.end, i2 = s2.trimEnd(t2);\n" +
  "      if (s2.end !== e5 && (this.lastChunk === s2 && (this.lastChunk = s2.next), this.byEnd[s2.end] = s2, this.byStart[s2.next.start] = s2.next, this.byEnd[s2.next.end] = s2.next), i2)\n" +
  "        return true;\n" +
  "      s2 = s2.previous;\n" +
  "    } while (s2);\n" +
  "    return false;\n" +
  "  }\n" +
  "  trimEnd(e4) {\n" +
  "    return this.trimEndAborted(e4), this;\n" +
  "  }\n" +
  "  trimStartAborted(e4) {\n" +
  "    const t2 = new RegExp(\"^\" + (e4 || \"\\\\s\") + \"+\");\n" +
  "    if (this.intro = this.intro.replace(t2, \"\"), this.intro.length)\n" +
  "      return true;\n" +
  "    let s2 = this.firstChunk;\n" +
  "    do {\n" +
  "      const e5 = s2.end, i2 = s2.trimStart(t2);\n" +
  "      if (s2.end !== e5 && (s2 === this.lastChunk && (this.lastChunk = s2.next), this.byEnd[s2.end] = s2, this.byStart[s2.next.start] = s2.next, this.byEnd[s2.next.end] = s2.next), i2)\n" +
  "        return true;\n" +
  "      s2 = s2.next;\n" +
  "    } while (s2);\n" +
  "    return false;\n" +
  "  }\n" +
  "  trimStart(e4) {\n" +
  "    return this.trimStartAborted(e4), this;\n" +
  "  }\n" +
  "  hasChanged() {\n" +
  "    return this.original !== this.toString();\n" +
  "  }\n" +
  "  _replaceRegexp(e4, t2) {\n" +
  "    function s2(e5, s3) {\n" +
  "      return \"string\" == typeof t2 ? t2.replace(/\\\u{24}(\\\u{24}|&|\\d+)/g, (t3, s4) => {\n" +
  "        if (\"\u{24}\" === s4)\n" +
  "          return \"\u{24}\";\n" +
  "        if (\"&\" === s4)\n" +
  "          return e5[0];\n" +
  "        return +s4 < e5.length ? e5[+s4] : `\u{24}\u{24}{s4}`;\n" +
  "      }) : t2(...e5, e5.index, s3, e5.groups);\n" +
  "    }\n" +
  "    if (e4.global) {\n" +
  "      (function(e5, t3) {\n" +
  "        let s3;\n" +
  "        const i2 = [];\n" +
  "        for (; s3 = e5.exec(t3); )\n" +
  "          i2.push(s3);\n" +
  "        return i2;\n" +
  "      })(e4, this.original).forEach((e5) => {\n" +
  "        null != e5.index && this.overwrite(e5.index, e5.index + e5[0].length, s2(e5, this.original));\n" +
  "      });\n" +
  "    } else {\n" +
  "      const t3 = this.original.match(e4);\n" +
  "      t3 && null != t3.index && this.overwrite(t3.index, t3.index + t3[0].length, s2(t3, this.original));\n" +
  "    }\n" +
  "    return this;\n" +
  "  }\n" +
  "  _replaceString(e4, t2) {\n" +
  "    const { original: s2 } = this, i2 = s2.indexOf(e4);\n" +
  "    return -1 !== i2 && this.overwrite(i2, i2 + e4.length, t2), this;\n" +
  "  }\n" +
  "  replace(e4, t2) {\n" +
  "    return \"string\" == typeof e4 ? this._replaceString(e4, t2) : this._replaceRegexp(e4, t2);\n" +
  "  }\n" +
  "  _replaceAllString(e4, t2) {\n" +
  "    const { original: s2 } = this, i2 = e4.length;\n" +
  "    for (let n2 = s2.indexOf(e4); -1 !== n2; n2 = s2.indexOf(e4, n2 + i2))\n" +
  "      this.overwrite(n2, n2 + i2, t2);\n" +
  "    return this;\n" +
  "  }\n" +
  "  replaceAll(e4, t2) {\n" +
  "    if (\"string\" == typeof e4)\n" +
  "      return this._replaceAllString(e4, t2);\n" +
  "    if (!e4.global)\n" +
  "      throw new TypeError(\"MagicString.prototype.replaceAll called with a non-global RegExp argument\");\n" +
  "    return this._replaceRegexp(e4, t2);\n" +
  "  }\n" +
  "}\n" +
  "const x = Object.prototype.hasOwnProperty;\n" +
  "let E = class e3 {\n" +
  "  constructor(e4 = {}) {\n" +
  "    this.intro = e4.intro || \"\", this.separator = void 0 !== e4.separator ? e4.separator : \"\\n\", this.sources = [], this.uniqueSources = [], this.uniqueSourceIndexByFilename = {};\n" +
  "  }\n" +
  "  addSource(e4) {\n" +
  "    if (e4 instanceof y)\n" +
  "      return this.addSource({ content: e4, filename: e4.filename, separator: this.separator });\n" +
  "    if (!u(e4) || !e4.content)\n" +
  "      throw new Error(\"bundle.addSource() takes an object with a `content` property, which should be an instance of MagicString, and an optional `filename`\");\n" +
  "    if ([\"filename\", \"ignoreList\", \"indentExclusionRanges\", \"separator\"].forEach((t2) => {\n" +
  "      x.call(e4, t2) || (e4[t2] = e4.content[t2]);\n" +
  "    }), void 0 === e4.separator && (e4.separator = this.separator), e4.filename)\n" +
  "      if (x.call(this.uniqueSourceIndexByFilename, e4.filename)) {\n" +
  "        const t2 = this.uniqueSources[this.uniqueSourceIndexByFilename[e4.filename]];\n" +
  "        if (e4.content.original !== t2.content)\n" +
  "          throw new Error(`Illegal source: same filename (\u{24}{e4.filename}), different contents`);\n" +
  "      } else\n" +
  "        this.uniqueSourceIndexByFilename[e4.filename] = this.uniqueSources.length, this.uniqueSources.push({ filename: e4.filename, content: e4.content.original });\n" +
  "    return this.sources.push(e4), this;\n" +
  "  }\n" +
  "  append(e4, t2) {\n" +
  "    return this.addSource({ content: new y(e4), separator: t2 && t2.separator || \"\" }), this;\n" +
  "  }\n" +
  "  clone() {\n" +
  "    const t2 = new e3({ intro: this.intro, separator: this.separator });\n" +
  "    return this.sources.forEach((e4) => {\n" +
  "      t2.addSource({ filename: e4.filename, content: e4.content.clone(), separator: e4.separator });\n" +
  "    }), t2;\n" +
  "  }\n" +
  "  generateDecodedMap(e4 = {}) {\n" +
  "    const t2 = [];\n" +
  "    let s2;\n" +
  "    this.sources.forEach((e5) => {\n" +
  "      Object.keys(e5.content.storedNames).forEach((e6) => {\n" +
  "        ~t2.indexOf(e6) || t2.push(e6);\n" +
  "      });\n" +
  "    });\n" +
  "    const i2 = new f(e4.hires);\n" +
  "    return this.intro && i2.advance(this.intro), this.sources.forEach((e5, n2) => {\n" +
  "      n2 > 0 && i2.advance(this.separator);\n" +
  "      const r2 = e5.filename ? this.uniqueSourceIndexByFilename[e5.filename] : -1, o2 = e5.content, a2 = d(o2.original);\n" +
  "      o2.intro && i2.advance(o2.intro), o2.firstChunk.eachNext((s3) => {\n" +
  "        const n3 = a2(s3.start);\n" +
  "        s3.intro.length && i2.advance(s3.intro), e5.filename ? s3.edited ? i2.addEdit(r2, s3.content, n3, s3.storeName ? t2.indexOf(s3.original) : -1) : i2.addUneditedChunk(r2, s3, o2.original, n3, o2.sourcemapLocations) : i2.advance(s3.content), s3.outro.length && i2.advance(s3.outro);\n" +
  "      }), o2.outro && i2.advance(o2.outro), e5.ignoreList && -1 !== r2 && (void 0 === s2 && (s2 = []), s2.push(r2));\n" +
  "    }), { file: e4.file ? e4.file.split(/[/\\\\]/).pop() : void 0, sources: this.uniqueSources.map((t3) => e4.file ? c(e4.file, t3.filename) : t3.filename), sourcesContent: this.uniqueSources.map((t3) => e4.includeContent ? t3.content : null), names: t2, mappings: i2.raw, x_google_ignoreList: s2 };\n" +
  "  }\n" +
  "  generateMap(e4) {\n" +
  "    return new l(this.generateDecodedMap(e4));\n" +
  "  }\n" +
  "  getIndentString() {\n" +
  "    const e4 = {};\n" +
  "    return this.sources.forEach((t2) => {\n" +
  "      const s2 = t2.content._getRawIndentString();\n" +
  "      null !== s2 && (e4[s2] || (e4[s2] = 0), e4[s2] += 1);\n" +
  "    }), Object.keys(e4).sort((t2, s2) => e4[t2] - e4[s2])[0] || \"	\";\n" +
  "  }\n" +
  "  indent(e4) {\n" +
  "    if (arguments.length || (e4 = this.getIndentString()), \"\" === e4)\n" +
  "      return this;\n" +
  "    let t2 = !this.intro || \"\\n\" === this.intro.slice(-1);\n" +
  "    return this.sources.forEach((s2, i2) => {\n" +
  "      const n2 = void 0 !== s2.separator ? s2.separator : this.separator, r2 = t2 || i2 > 0 && /\\r?\\n\u{24}/.test(n2);\n" +
  "      s2.content.indent(e4, { exclude: s2.indentExclusionRanges, indentStart: r2 }), t2 = \"\\n\" === s2.content.lastChar();\n" +
  "    }), this.intro && (this.intro = e4 + this.intro.replace(/^[^\\n]/gm, (t3, s2) => s2 > 0 ? e4 + t3 : t3)), this;\n" +
  "  }\n" +
  "  prepend(e4) {\n" +
  "    return this.intro = e4 + this.intro, this;\n" +
  "  }\n" +
  "  toString() {\n" +
  "    const e4 = this.sources.map((e5, t2) => {\n" +
  "      const s2 = void 0 !== e5.separator ? e5.separator : this.separator;\n" +
  "      return (t2 > 0 ? s2 : \"\") + e5.content.toString();\n" +
  "    }).join(\"\");\n" +
  "    return this.intro + e4;\n" +
  "  }\n" +
  "  isEmpty() {\n" +
  "    return (!this.intro.length || !this.intro.trim()) && !this.sources.some((e4) => !e4.content.isEmpty());\n" +
  "  }\n" +
  "  length() {\n" +
  "    return this.sources.reduce((e4, t2) => e4 + t2.content.length(), this.intro.length);\n" +
  "  }\n" +
  "  trimLines() {\n" +
  "    return this.trim(\"[\\\\r\\\\n]\");\n" +
  "  }\n" +
  "  trim(e4) {\n" +
  "    return this.trimStart(e4).trimEnd(e4);\n" +
  "  }\n" +
  "  trimStart(e4) {\n" +
  "    const t2 = new RegExp(\"^\" + (e4 || \"\\\\s\") + \"+\");\n" +
  "    if (this.intro = this.intro.replace(t2, \"\"), !this.intro) {\n" +
  "      let t3, s2 = 0;\n" +
  "      do {\n" +
  "        if (t3 = this.sources[s2++], !t3)\n" +
  "          break;\n" +
  "      } while (!t3.content.trimStartAborted(e4));\n" +
  "    }\n" +
  "    return this;\n" +
  "  }\n" +
  "  trimEnd(e4) {\n" +
  "    const t2 = new RegExp((e4 || \"\\\\s\") + \"+\u{24}\");\n" +
  "    let s2, i2 = this.sources.length - 1;\n" +
  "    do {\n" +
  "      if (s2 = this.sources[i2--], !s2) {\n" +
  "        this.intro = this.intro.replace(t2, \"\");\n" +
  "        break;\n" +
  "      }\n" +
  "    } while (!s2.content.trimEndAborted(e4));\n" +
  "    return this;\n" +
  "  }\n" +
  "};\n" +
  "const b = /^(?:\\/|(?:[A-Za-z]:)?[/\\\\|])/, v = /^\\.?\\.\\//, S = /\\\\/g, A = /[/\\\\]/, k = /\\.[^.]+\u{24}/;\n" +
  "function I(e4) {\n" +
  "  return b.test(e4);\n" +
  "}\n" +
  "function w(e4) {\n" +
  "  return v.test(e4);\n" +
  "}\n" +
  "function P(e4) {\n" +
  "  return e4.replace(S, \"/\");\n" +
  "}\n" +
  "function C(e4) {\n" +
  "  return e4.split(A).pop() || \"\";\n" +
  "}\n" +
  "function \u{24}(e4) {\n" +
  "  const t2 = /[/\\\\][^/\\\\]*\u{24}/.exec(e4);\n" +
  "  if (!t2)\n" +
  "    return \".\";\n" +
  "  return e4.slice(0, -t2[0].length) || \"/\";\n" +
  "}\n" +
  "function N(e4) {\n" +
  "  const t2 = k.exec(C(e4));\n" +
  "  return t2 ? t2[0] : \"\";\n" +
  "}\n" +
  "function _(e4, t2) {\n" +
  "  const s2 = e4.split(A).filter(Boolean), i2 = t2.split(A).filter(Boolean);\n" +
  "  for (\".\" === s2[0] && s2.shift(), \".\" === i2[0] && i2.shift(); s2[0] && i2[0] && s2[0] === i2[0]; )\n" +
  "    s2.shift(), i2.shift();\n" +
  "  for (; \"..\" === i2[0] && s2.length > 0; )\n" +
  "    i2.shift(), s2.pop();\n" +
  "  for (; s2.pop(); )\n" +
  "    i2.unshift(\"..\");\n" +
  "  return i2.join(\"/\");\n" +
  "}\n" +
  "function R(...e4) {\n" +
  "  const t2 = e4.shift();\n" +
  "  if (!t2)\n" +
  "    return \"/\";\n" +
  "  let s2 = t2.split(A);\n" +
  "  for (const t3 of e4)\n" +
  "    if (I(t3))\n" +
  "      s2 = t3.split(A);\n" +
  "    else {\n" +
  "      const e5 = t3.split(A);\n" +
  "      for (; \".\" === e5[0] || \"..\" === e5[0]; ) {\n" +
  "        \"..\" === e5.shift() && s2.pop();\n" +
  "      }\n" +
  "      s2.push(...e5);\n" +
  "    }\n" +
  "  return s2.join(\"/\");\n" +
  "}\n" +
  "const M = /[\\n\\r'\\\\\\u2028\\u2029]/, O = /([\\n\\r'\\u2028\\u2029])/g, D = /\\\\/g;\n" +
  "function L(e4) {\n" +
  "  return M.test(e4) ? e4.replace(D, \"\\\\\\\\\").replace(O, \"\\\\\u{24}1\") : e4;\n" +
  "}\n" +
  "function T(e4) {\n" +
  "  const t2 = C(e4);\n" +
  "  return t2.slice(0, Math.max(0, t2.length - N(e4).length));\n" +
  "}\n" +
  "function V(e4) {\n" +
  "  return I(e4) ? _(R(), e4) : e4;\n" +
  "}\n" +
  "function B(e4) {\n" +
  "  return \"/\" === e4[0] || \".\" === e4[0] && (\"/\" === e4[1] || \".\" === e4[1]) || I(e4);\n" +
  "}\n" +
  "const z = /^(\\.\\.\\/)*\\.\\.\u{24}/;\n" +
  "function F(e4, t2, s2, i2) {\n" +
  "  for (; t2.startsWith(\"../\"); )\n" +
  "    t2 = t2.slice(3), e4 = \"_/\" + e4;\n" +
  "  let n2 = P(_(\u{24}(e4), t2));\n" +
  "  if (s2 && n2.endsWith(\".js\") && (n2 = n2.slice(0, -3)), i2) {\n" +
  "    if (\"\" === n2)\n" +
  "      return \"../\" + C(t2);\n" +
  "    if (z.test(n2))\n" +
  "      return [...n2.split(\"/\"), \"..\", C(t2)].join(\"/\");\n" +
  "  }\n" +
  "  return n2 ? n2.startsWith(\"..\") ? n2 : \"./\" + n2 : \".\";\n" +
  "}\n" +
  "class j {\n" +
  "  constructor(e4, t2, s2) {\n" +
  "    this.options = t2, this.inputBase = s2, this.defaultVariableName = \"\", this.namespaceVariableName = \"\", this.variableName = \"\", this.fileName = null, this.importAssertions = null, this.id = e4.id, this.moduleInfo = e4.info, this.renormalizeRenderPath = e4.renormalizeRenderPath, this.suggestedVariableName = e4.suggestedVariableName;\n" +
  "  }\n" +
  "  getFileName() {\n" +
  "    if (this.fileName)\n" +
  "      return this.fileName;\n" +
  "    const { paths: e4 } = this.options;\n" +
  "    return this.fileName = (\"function\" == typeof e4 ? e4(this.id) : e4[this.id]) || (this.renormalizeRenderPath ? P(_(this.inputBase, this.id)) : this.id);\n" +
  "  }\n" +
  "  getImportAssertions(e4) {\n" +
  "    return this.importAssertions || (this.importAssertions = function(e5, { getObject: t2 }) {\n" +
  "      if (!e5)\n" +
  "        return null;\n" +
  "      const s2 = Object.entries(e5).map(([e6, t3]) => [e6, `'\u{24}{t3}'`]);\n" +
  "      if (s2.length > 0)\n" +
  "        return t2(s2, { lineBreakIndent: null });\n" +
  "      return null;\n" +
  "    }(\"es\" === this.options.format && this.options.externalImportAssertions && this.moduleInfo.assertions, e4));\n" +
  "  }\n" +
  "  getImportPath(e4) {\n" +
  "    return L(this.renormalizeRenderPath ? F(e4, this.getFileName(), \"amd\" === this.options.format, false) : this.getFileName());\n" +
  "  }\n" +
  "}\n" +
  "function U(e4, t2, s2) {\n" +
  "  const i2 = e4.get(t2);\n" +
  "  if (void 0 !== i2)\n" +
  "    return i2;\n" +
  "  const n2 = s2();\n" +
  "  return e4.set(t2, n2), n2;\n" +
  "}\n" +
  "function G() {\n" +
  "  return /* @__PURE__ */ new Set();\n" +
  "}\n" +
  "function W() {\n" +
  "  return [];\n" +
  "}\n" +
  "const q = Symbol(\"Unknown Key\"), H = Symbol(\"Unknown Non-Accessor Key\"), K = Symbol(\"Unknown Integer\"), Y = Symbol(\"Symbol.toStringTag\"), X = [], Q = [q], Z = [H], J = [K], ee = Symbol(\"Entities\");\n" +
  "class te {\n" +
  "  constructor() {\n" +
  "    this.entityPaths = Object.create(null, { [ee]: { value: /* @__PURE__ */ new Set() } });\n" +
  "  }\n" +
  "  trackEntityAtPathAndGetIfTracked(e4, t2) {\n" +
  "    const s2 = this.getEntities(e4);\n" +
  "    return !!s2.has(t2) || (s2.add(t2), false);\n" +
  "  }\n" +
  "  withTrackedEntityAtPath(e4, t2, s2, i2) {\n" +
  "    const n2 = this.getEntities(e4);\n" +
  "    if (n2.has(t2))\n" +
  "      return i2;\n" +
  "    n2.add(t2);\n" +
  "    const r2 = s2();\n" +
  "    return n2.delete(t2), r2;\n" +
  "  }\n" +
  "  getEntities(e4) {\n" +
  "    let t2 = this.entityPaths;\n" +
  "    for (const s2 of e4)\n" +
  "      t2 = t2[s2] = t2[s2] || Object.create(null, { [ee]: { value: /* @__PURE__ */ new Set() } });\n" +
  "    return t2[ee];\n" +
  "  }\n" +
  "}\n" +
  "const se = new te();\n" +
  "class ie {\n" +
  "  constructor() {\n" +
  "    this.entityPaths = Object.create(null, { [ee]: { value: /* @__PURE__ */ new Map() } });\n" +
  "  }\n" +
  "  trackEntityAtPathAndGetIfTracked(e4, t2, s2) {\n" +
  "    let i2 = this.entityPaths;\n" +
  "    for (const t3 of e4)\n" +
  "      i2 = i2[t3] = i2[t3] || Object.create(null, { [ee]: { value: /* @__PURE__ */ new Map() } });\n" +
  "    const n2 = U(i2[ee], t2, G);\n" +
  "    return !!n2.has(s2) || (n2.add(s2), false);\n" +
  "  }\n" +
  "}\n" +
  "const ne = Symbol(\"Unknown Value\"), re = Symbol(\"Unknown Truthy Value\");\n" +
  "class oe {\n" +
  "  constructor() {\n" +
  "    this.included = false;\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    ce(e4);\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    return ne;\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    return le;\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return true;\n" +
  "  }\n" +
  "  include(e4, t2, s2) {\n" +
  "    this.included = true;\n" +
  "  }\n" +
  "  includeCallArguments(e4, t2) {\n" +
  "    for (const s2 of t2)\n" +
  "      s2.include(e4, false);\n" +
  "  }\n" +
  "  shouldBeIncluded(e4) {\n" +
  "    return true;\n" +
  "  }\n" +
  "}\n" +
  "const ae = new class extends oe {\n" +
  "}(), le = [ae, false], ce = (e4) => {\n" +
  "  for (const t2 of e4.args)\n" +
  "    t2 == null ? void 0 : t2.deoptimizePath(Q);\n" +
  "}, he = { args: [null], type: 0 }, ue = { args: [null, ae], type: 1 }, de = { args: [null], type: 2, withNew: false };\n" +
  "class pe extends oe {\n" +
  "  constructor(e4) {\n" +
  "    super(), this.name = e4, this.alwaysRendered = false, this.forbiddenNames = null, this.initReached = false, this.isId = false, this.isReassigned = false, this.kind = null, this.renderBaseName = null, this.renderName = null;\n" +
  "  }\n" +
  "  addReference(e4) {\n" +
  "  }\n" +
  "  forbidName(e4) {\n" +
  "    (this.forbiddenNames || (this.forbiddenNames = /* @__PURE__ */ new Set())).add(e4);\n" +
  "  }\n" +
  "  getBaseVariableName() {\n" +
  "    return this.renderBaseName || this.renderName || this.name;\n" +
  "  }\n" +
  "  getName(e4, t2) {\n" +
  "    if (t2 == null ? void 0 : t2(this))\n" +
  "      return this.name;\n" +
  "    const s2 = this.renderName || this.name;\n" +
  "    return this.renderBaseName ? `\u{24}{this.renderBaseName}\u{24}{e4(s2)}` : s2;\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, { type: t2 }, s2) {\n" +
  "    return 0 !== t2 || e4.length > 0;\n" +
  "  }\n" +
  "  include() {\n" +
  "    this.included = true;\n" +
  "  }\n" +
  "  markCalledFromTryStatement() {\n" +
  "  }\n" +
  "  setRenderNames(e4, t2) {\n" +
  "    this.renderBaseName = e4, this.renderName = t2;\n" +
  "  }\n" +
  "}\n" +
  "class fe extends pe {\n" +
  "  constructor(e4, t2) {\n" +
  "    super(t2), this.referenced = false, this.module = e4, this.isNamespace = \"*\" === t2;\n" +
  "  }\n" +
  "  addReference(e4) {\n" +
  "    this.referenced = true, \"default\" !== this.name && \"*\" !== this.name || this.module.suggestName(e4.name);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, { type: t2 }) {\n" +
  "    return 0 !== t2 || e4.length > (this.isNamespace ? 1 : 0);\n" +
  "  }\n" +
  "  include() {\n" +
  "    this.included || (this.included = true, this.module.used = true);\n" +
  "  }\n" +
  "}\n" +
  "const me = Object.freeze(/* @__PURE__ */ Object.create(null)), ge = Object.freeze({}), ye = Object.freeze([]), xe = Object.freeze(new class extends Set {\n" +
  "  add() {\n" +
  "    throw new Error(\"Cannot add to empty set\");\n" +
  "  }\n" +
  "}());\n" +
  "var Ee = /* @__PURE__ */ new Set([\"await\", \"break\", \"case\", \"catch\", \"class\", \"const\", \"continue\", \"debugger\", \"default\", \"delete\", \"do\", \"else\", \"enum\", \"eval\", \"export\", \"extends\", \"false\", \"finally\", \"for\", \"function\", \"if\", \"implements\", \"import\", \"in\", \"instanceof\", \"interface\", \"let\", \"NaN\", \"new\", \"null\", \"package\", \"private\", \"protected\", \"public\", \"return\", \"static\", \"super\", \"switch\", \"this\", \"throw\", \"true\", \"try\", \"typeof\", \"undefined\", \"var\", \"void\", \"while\", \"with\", \"yield\"]);\n" +
  "const be = /[^\\w\u{24}]/g, ve = (e4) => ((e5) => /\\d/.test(e5[0]))(e4) || Ee.has(e4) || \"arguments\" === e4;\n" +
  "function Se(e4) {\n" +
  "  return e4 = e4.replace(/-(\\w)/g, (e5, t2) => t2.toUpperCase()).replace(be, \"_\"), ve(e4) && (e4 = `_\u{24}{e4}`), e4 || \"_\";\n" +
  "}\n" +
  "const Ae = \"warn\", ke = \"info\", Ie = \"debug\", we = { [Ie]: 0, [ke]: 1, silent: 3, [Ae]: 2 };\n" +
  "function Pe(e4, t2) {\n" +
  "  return e4.start <= t2 && t2 < e4.end;\n" +
  "}\n" +
  "function Ce(e4, t2, s2) {\n" +
  "  return function(e5, t3 = {}) {\n" +
  "    const { offsetLine: s3 = 0, offsetColumn: i2 = 0 } = t3;\n" +
  "    let n2 = 0;\n" +
  "    const r2 = e5.split(\"\\n\").map((e6, t4) => {\n" +
  "      const s4 = n2 + e6.length + 1, i3 = { start: n2, end: s4, line: t4 };\n" +
  "      return n2 = s4, i3;\n" +
  "    });\n" +
  "    let o2 = 0;\n" +
  "    return function(t4, n3) {\n" +
  "      if (\"string\" == typeof t4 && (t4 = e5.indexOf(t4, n3 ?? 0)), -1 === t4)\n" +
  "        return;\n" +
  "      let a2 = r2[o2];\n" +
  "      const l2 = t4 >= a2.end ? 1 : -1;\n" +
  "      for (; a2; ) {\n" +
  "        if (Pe(a2, t4))\n" +
  "          return { line: s3 + a2.line, column: i2 + t4 - a2.start, character: t4 };\n" +
  "        o2 += l2, a2 = r2[o2];\n" +
  "      }\n" +
  "    };\n" +
  "  }(e4, s2)(t2, s2 && s2.startIndex);\n" +
  "}\n" +
  "function \u{24}e(e4) {\n" +
  "  return e4.replace(/^\\t+/, (e5) => e5.split(\"	\").join(\"  \"));\n" +
  "}\n" +
  "const Ne = 120, _e = 10, Re = \"...\";\n" +
  "function Me(e4, t2, s2) {\n" +
  "  let i2 = e4.split(\"\\n\");\n" +
  "  if (t2 > i2.length)\n" +
  "    return \"\";\n" +
  "  const n2 = Math.max(\u{24}e(i2[t2 - 1].slice(0, s2)).length + _e + Re.length, Ne), r2 = Math.max(0, t2 - 3);\n" +
  "  let o2 = Math.min(t2 + 2, i2.length);\n" +
  "  for (i2 = i2.slice(r2, o2); !/\\S/.test(i2[i2.length - 1]); )\n" +
  "    i2.pop(), o2 -= 1;\n" +
  "  const a2 = String(o2).length;\n" +
  "  return i2.map((e5, i3) => {\n" +
  "    const o3 = r2 + i3 + 1 === t2;\n" +
  "    let l2 = String(i3 + r2 + 1);\n" +
  "    for (; l2.length < a2; )\n" +
  "      l2 = ` \u{24}{l2}`;\n" +
  "    let c2 = \u{24}e(e5);\n" +
  "    if (c2.length > n2 && (c2 = `\u{24}{c2.slice(0, n2 - Re.length)}\u{24}{Re}`), o3) {\n" +
  "      const t3 = function(e6) {\n" +
  "        let t4 = \"\";\n" +
  "        for (; e6--; )\n" +
  "          t4 += \" \";\n" +
  "        return t4;\n" +
  "      }(a2 + 2 + \u{24}e(e5.slice(0, s2)).length) + \"^\";\n" +
  "      return `\u{24}{l2}: \u{24}{c2}\n" +
  "\u{24}{t3}`;\n" +
  "    }\n" +
  "    return `\u{24}{l2}: \u{24}{c2}`;\n" +
  "  }).join(\"\\n\");\n" +
  "}\n" +
  "function Oe(e4, t2) {\n" +
  "  const s2 = e4.length <= 1, i2 = e4.map((e5) => `\"\u{24}{e5}\"`);\n" +
  "  let n2 = s2 ? i2[0] : `\u{24}{i2.slice(0, -1).join(\", \")} and \u{24}{i2.slice(-1)[0]}`;\n" +
  "  return t2 && (n2 += ` \u{24}{s2 ? t2[0] : t2[1]}`), n2;\n" +
  "}\n" +
  "function De(e4) {\n" +
  "  return `https://rollupjs.org/\u{24}{e4}`;\n" +
  "}\n" +
  "const Le = \"troubleshooting/#error-name-is-not-exported-by-module\", Te = \"troubleshooting/#warning-sourcemap-is-likely-to-be-incorrect\", Ve = \"configuration-options/#output-amd-id\", Be = \"configuration-options/#output-dir\", ze = \"configuration-options/#output-exports\", Fe = \"configuration-options/#output-extend\", je = \"configuration-options/#output-format\", Ue = \"configuration-options/#output-experimentaldeepdynamicchunkoptimization\", Ge = \"configuration-options/#output-globals\", We = \"configuration-options/#output-inlinedynamicimports\", qe = \"configuration-options/#output-interop\", He = \"configuration-options/#output-manualchunks\", Ke = \"configuration-options/#output-name\", Ye = \"configuration-options/#output-sourcemapfile\", Xe = \"plugin-development/#this-getmoduleinfo\";\n" +
  "function Qe(e4) {\n" +
  "  throw e4 instanceof Error || (e4 = Object.assign(new Error(e4.message), e4), Object.defineProperty(e4, \"name\", { value: \"RollupError\" })), e4;\n" +
  "}\n" +
  "function Ze(e4, t2, s2, i2) {\n" +
  "  if (\"object\" == typeof t2) {\n" +
  "    const { line: s3, column: n2 } = t2;\n" +
  "    e4.loc = { column: n2, file: i2, line: s3 };\n" +
  "  } else {\n" +
  "    e4.pos = t2;\n" +
  "    const { line: n2, column: r2 } = Ce(s2, t2, { offsetLine: 1 });\n" +
  "    e4.loc = { column: r2, file: i2, line: n2 };\n" +
  "  }\n" +
  "  if (void 0 === e4.frame) {\n" +
  "    const { line: t3, column: i3 } = e4.loc;\n" +
  "    e4.frame = Me(s2, t3, i3);\n" +
  "  }\n" +
  "}\n" +
  "const Je = \"ADDON_ERROR\", et = \"ALREADY_CLOSED\", tt = \"ANONYMOUS_PLUGIN_CACHE\", st = \"ASSET_NOT_FINALISED\", it = \"CANNOT_EMIT_FROM_OPTIONS_HOOK\", nt = \"CHUNK_NOT_GENERATED\", rt = \"CIRCULAR_REEXPORT\", ot = \"DEPRECATED_FEATURE\", at = \"DUPLICATE_PLUGIN_NAME\", lt = \"FILE_NAME_CONFLICT\", ct = \"ILLEGAL_IDENTIFIER_AS_NAME\", ht = \"INVALID_CHUNK\", ut = \"INVALID_EXPORT_OPTION\", dt = \"INVALID_LOG_POSITION\", pt = \"INVALID_OPTION\", ft = \"INVALID_PLUGIN_HOOK\", mt = \"INVALID_ROLLUP_PHASE\", gt = \"INVALID_SETASSETSOURCE\", yt = \"MISSING_EXPORT\", xt = \"MISSING_GLOBAL_NAME\", Et = \"MISSING_IMPLICIT_DEPENDANT\", bt = \"MISSING_NAME_OPTION_FOR_IIFE_EXPORT\", vt = \"MISSING_NODE_BUILTINS\", St = \"MISSING_OPTION\", At = \"MIXED_EXPORTS\", kt = \"NO_TRANSFORM_MAP_OR_AST_WITHOUT_CODE\", It = \"OPTIMIZE_CHUNK_STATUS\", wt = \"PLUGIN_ERROR\", Pt = \"SOURCEMAP_BROKEN\", Ct = \"UNEXPECTED_NAMED_IMPORT\", \u{24}t = \"UNKNOWN_OPTION\", Nt = \"UNRESOLVED_ENTRY\", _t = \"UNRESOLVED_IMPORT\", Rt = \"VALIDATION_ERROR\";\n" +
  "function Mt() {\n" +
  "  return { code: et, message: 'Bundle is already closed, no more calls to \"generate\" or \"write\" are allowed.' };\n" +
  "}\n" +
  "function Ot(e4) {\n" +
  "  return { code: \"CANNOT_CALL_NAMESPACE\", message: `Cannot call a namespace (\"\u{24}{e4}\").` };\n" +
  "}\n" +
  "function Dt({ fileName: e4, code: t2 }, s2) {\n" +
  "  const i2 = { code: \"CHUNK_INVALID\", message: `Chunk \"\u{24}{e4}\" is not valid JavaScript: \u{24}{s2.message}.` };\n" +
  "  return Ze(i2, s2.loc, t2, e4), i2;\n" +
  "}\n" +
  "function Lt(e4) {\n" +
  "  return { code: \"CIRCULAR_DEPENDENCY\", ids: e4, message: `Circular dependency: \u{24}{e4.map(V).join(\" -> \")}` };\n" +
  "}\n" +
  "function Tt(e4, t2, { line: s2, column: i2 }) {\n" +
  "  return { code: \"FIRST_SIDE_EFFECT\", message: `First side effect in \u{24}{V(t2)} is at (\u{24}{s2}:\u{24}{i2})\n" +
  "\u{24}{Me(e4, s2, i2)}` };\n" +
  "}\n" +
  "function Vt(e4, t2) {\n" +
  "  return { code: \"ILLEGAL_REASSIGNMENT\", message: `Illegal reassignment of import \"\u{24}{e4}\" in \"\u{24}{V(t2)}\".` };\n" +
  "}\n" +
  "function Bt(e4, t2, s2, i2) {\n" +
  "  return { code: \"INCONSISTENT_IMPORT_ASSERTIONS\", message: `Module \"\u{24}{V(i2)}\" tried to import \"\u{24}{V(s2)}\" with \u{24}{zt(t2)} assertions, but it was already imported elsewhere with \u{24}{zt(e4)} assertions. Please ensure that import assertions for the same module are always consistent.` };\n" +
  "}\n" +
  "const zt = (e4) => {\n" +
  "  const t2 = Object.entries(e4);\n" +
  "  return 0 === t2.length ? \"no\" : t2.map(([e5, t3]) => `\"\u{24}{e5}\": \"\u{24}{t3}\"`).join(\", \");\n" +
  "};\n" +
  "function Ft(e4, t2, s2) {\n" +
  "  return { code: ut, message: `\"\u{24}{e4}\" was specified for \"output.exports\", but entry module \"\u{24}{V(s2)}\" has the following exports: \u{24}{Oe(t2)}`, url: De(ze) };\n" +
  "}\n" +
  "function jt(e4, t2, s2, i2) {\n" +
  "  return { code: pt, message: `Invalid value \u{24}{void 0 === i2 ? \"\" : `\u{24}{JSON.stringify(i2)} `}for option \"\u{24}{e4}\" - \u{24}{s2}.`, url: De(t2) };\n" +
  "}\n" +
  "function Ut(e4, t2, s2) {\n" +
  "  const i2 = \".json\" === N(s2);\n" +
  "  return { binding: e4, code: yt, exporter: s2, id: t2, message: `\"\u{24}{e4}\" is not exported by \"\u{24}{V(s2)}\", imported by \"\u{24}{V(t2)}\".\u{24}{i2 ? \" (Note that you need @rollup/plugin-json to import JSON files)\" : \"\"}`, url: De(Le) };\n" +
  "}\n" +
  "function Gt(e4) {\n" +
  "  const t2 = [...e4.implicitlyLoadedBefore].map((e5) => V(e5.id)).sort();\n" +
  "  return { code: Et, message: `Module \"\u{24}{V(e4.id)}\" that should be implicitly loaded before \u{24}{Oe(t2)} is not included in the module graph. Either it was not imported by an included module or only via a tree-shaken dynamic import, or no imported bindings were used and it had otherwise no side-effects.` };\n" +
  "}\n" +
  "function Wt(e4, t2, s2) {\n" +
  "  return { code: It, message: `\u{24}{s2}, there are\n" +
  "\u{24}{e4} chunks, of which\n" +
  "\u{24}{t2} are below minChunkSize.` };\n" +
  "}\n" +
  "function qt(e4, t2, { hook: s2, id: i2 } = {}) {\n" +
  "  const n2 = e4.code;\n" +
  "  return e4.pluginCode || null == n2 || \"string\" == typeof n2 && (\"string\" != typeof n2 || n2.startsWith(\"PLUGIN_\")) || (e4.pluginCode = n2), e4.code = wt, e4.plugin = t2, s2 && (e4.hook = s2), i2 && (e4.id = i2), e4;\n" +
  "}\n" +
  "function Ht(e4) {\n" +
  "  return { code: Pt, message: `Multiple conflicting contents for sourcemap source \u{24}{e4}` };\n" +
  "}\n" +
  "function Kt(e4, t2, s2) {\n" +
  "  const i2 = s2 ? \"reexport\" : \"import\";\n" +
  "  return { code: Ct, exporter: e4, message: `The named export \"\u{24}{t2}\" was \u{24}{i2}ed from the external module \"\u{24}{V(e4)}\" even though its interop type is \"defaultOnly\". Either remove or change this \u{24}{i2} or change the value of the \"output.interop\" option.`, url: De(qe) };\n" +
  "}\n" +
  "function Yt(e4) {\n" +
  "  return { code: Ct, exporter: e4, message: `There was a namespace \"*\" reexport from the external module \"\u{24}{V(e4)}\" even though its interop type is \"defaultOnly\". This will be ignored as namespace reexports only reexport named exports. If this is not intended, either remove or change this reexport or change the value of the \"output.interop\" option.`, url: De(qe) };\n" +
  "}\n" +
  "function Xt(e4) {\n" +
  "  return { code: Rt, message: e4 };\n" +
  "}\n" +
  "function Qt(e4, t2, s2, i2, n2) {\n" +
  "  Zt(e4, t2, s2, i2.onLog, i2.strictDeprecations, n2);\n" +
  "}\n" +
  "function Zt(e4, t2, s2, i2, n2, r2) {\n" +
  "  if (s2 || n2) {\n" +
  "    const s3 = function(e5, t3, s4) {\n" +
  "      return { code: ot, message: e5, url: De(t3), ...s4 ? { plugin: s4 } : {} };\n" +
  "    }(e4, t2, r2);\n" +
  "    if (n2)\n" +
  "      return Qe(s3);\n" +
  "    i2(Ae, s3);\n" +
  "  }\n" +
  "}\n" +
  "class Jt {\n" +
  "  constructor(e4, t2, s2, i2, n2, r2) {\n" +
  "    this.options = e4, this.id = t2, this.renormalizeRenderPath = n2, this.dynamicImporters = [], this.execIndex = 1 / 0, this.exportedVariables = /* @__PURE__ */ new Map(), this.importers = [], this.reexported = false, this.used = false, this.declarations = /* @__PURE__ */ new Map(), this.mostCommonSuggestion = 0, this.nameSuggestions = /* @__PURE__ */ new Map(), this.suggestedVariableName = Se(t2.split(/[/\\\\]/).pop());\n" +
  "    const { importers: o2, dynamicImporters: a2 } = this, l2 = this.info = { assertions: r2, ast: null, code: null, dynamicallyImportedIdResolutions: ye, dynamicallyImportedIds: ye, get dynamicImporters() {\n" +
  "      return a2.sort();\n" +
  "    }, exportedBindings: null, exports: null, hasDefaultExport: null, get hasModuleSideEffects() {\n" +
  "      return Qt(\"Accessing ModuleInfo.hasModuleSideEffects from plugins is deprecated. Please use ModuleInfo.moduleSideEffects instead.\", Xe, true, e4), l2.moduleSideEffects;\n" +
  "    }, id: t2, implicitlyLoadedAfterOneOf: ye, implicitlyLoadedBefore: ye, importedIdResolutions: ye, importedIds: ye, get importers() {\n" +
  "      return o2.sort();\n" +
  "    }, isEntry: false, isExternal: true, isIncluded: null, meta: i2, moduleSideEffects: s2, syntheticNamedExports: false };\n" +
  "    Object.defineProperty(this.info, \"hasModuleSideEffects\", { enumerable: false });\n" +
  "  }\n" +
  "  getVariableForExportName(e4) {\n" +
  "    const t2 = this.declarations.get(e4);\n" +
  "    if (t2)\n" +
  "      return [t2];\n" +
  "    const s2 = new fe(this, e4);\n" +
  "    return this.declarations.set(e4, s2), this.exportedVariables.set(s2, e4), [s2];\n" +
  "  }\n" +
  "  suggestName(e4) {\n" +
  "    const t2 = (this.nameSuggestions.get(e4) ?? 0) + 1;\n" +
  "    this.nameSuggestions.set(e4, t2), t2 > this.mostCommonSuggestion && (this.mostCommonSuggestion = t2, this.suggestedVariableName = e4);\n" +
  "  }\n" +
  "  warnUnusedImports() {\n" +
  "    const e4 = [...this.declarations].filter(([e5, t3]) => \"*\" !== e5 && !t3.included && !this.reexported && !t3.referenced).map(([e5]) => e5);\n" +
  "    if (0 === e4.length)\n" +
  "      return;\n" +
  "    const t2 = /* @__PURE__ */ new Set();\n" +
  "    for (const s3 of e4)\n" +
  "      for (const e5 of this.declarations.get(s3).module.importers)\n" +
  "        t2.add(e5);\n" +
  "    const s2 = [...t2];\n" +
  "    var i2, n2, r2;\n" +
  "    this.options.onLog(Ae, { code: \"UNUSED_EXTERNAL_IMPORT\", exporter: i2 = this.id, ids: r2 = s2, message: `\u{24}{Oe(n2 = e4, [\"is\", \"are\"])} imported from external module \"\u{24}{i2}\" but never used in \u{24}{Oe(r2.map((e5) => V(e5)))}.`, names: n2 });\n" +
  "  }\n" +
  "}\n" +
  "const es = { ArrayPattern(e4, t2) {\n" +
  "  for (const s2 of t2.elements)\n" +
  "    s2 && es[s2.type](e4, s2);\n" +
  "}, AssignmentPattern(e4, t2) {\n" +
  "  es[t2.left.type](e4, t2.left);\n" +
  "}, Identifier(e4, t2) {\n" +
  "  e4.push(t2.name);\n" +
  "}, MemberExpression() {\n" +
  "}, ObjectPattern(e4, t2) {\n" +
  "  for (const s2 of t2.properties)\n" +
  "    \"RestElement\" === s2.type ? es.RestElement(e4, s2) : es[s2.value.type](e4, s2.value);\n" +
  "}, RestElement(e4, t2) {\n" +
  "  es[t2.argument.type](e4, t2.argument);\n" +
  "} }, ts = function(e4) {\n" +
  "  const t2 = [];\n" +
  "  return es[e4.type](t2, e4), t2;\n" +
  "};\n" +
  "function ss() {\n" +
  "  return { brokenFlow: false, hasBreak: false, hasContinue: false, includedCallArguments: /* @__PURE__ */ new Set(), includedLabels: /* @__PURE__ */ new Set() };\n" +
  "}\n" +
  "function is() {\n" +
  "  return { accessed: new te(), assigned: new te(), brokenFlow: false, called: new ie(), hasBreak: false, hasContinue: false, ignore: { breaks: false, continues: false, labels: /* @__PURE__ */ new Set(), returnYield: false, this: false }, includedLabels: /* @__PURE__ */ new Set(), instantiated: new ie(), replacedVariableInits: /* @__PURE__ */ new Map() };\n" +
  "}\n" +
  "function ns(e4, t2 = null) {\n" +
  "  return Object.create(t2, e4);\n" +
  "}\n" +
  "new Set(\"break case class catch const continue debugger default delete do else export extends finally for function if import in instanceof let new return super switch this throw try typeof var void while with yield enum await implements package protected static interface private public arguments Infinity NaN undefined null true false eval uneval isFinite isNaN parseFloat parseInt decodeURI decodeURIComponent encodeURI encodeURIComponent escape unescape Object Function Boolean Symbol Error EvalError InternalError RangeError ReferenceError SyntaxError TypeError URIError Number Math Date String RegExp Array Int8Array Uint8Array Uint8ClampedArray Int16Array Uint16Array Int32Array Uint32Array Float32Array Float64Array Map Set WeakMap WeakSet SIMD ArrayBuffer DataView JSON Promise Generator GeneratorFunction Reflect Proxy Intl\".split(\" \")).add(\"\");\n" +
  "const rs = new class extends oe {\n" +
  "  getLiteralValueAtPath() {\n" +
  "  }\n" +
  "}(), os = { value: { hasEffectsWhenCalled: null, returns: ae } }, as = new class extends oe {\n" +
  "  getReturnExpressionWhenCalledAtPath(e4) {\n" +
  "    return 1 === e4.length ? bs(ms, e4[0]) : le;\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return 0 === t2.type ? e4.length > 1 : 2 !== t2.type || 1 !== e4.length || Es(ms, e4[0], t2, s2);\n" +
  "  }\n" +
  "}(), ls = { value: { hasEffectsWhenCalled: null, returns: as } }, cs = new class extends oe {\n" +
  "  getReturnExpressionWhenCalledAtPath(e4) {\n" +
  "    return 1 === e4.length ? bs(gs, e4[0]) : le;\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return 0 === t2.type ? e4.length > 1 : 2 !== t2.type || 1 !== e4.length || Es(gs, e4[0], t2, s2);\n" +
  "  }\n" +
  "}(), hs = { value: { hasEffectsWhenCalled: null, returns: cs } }, us = new class extends oe {\n" +
  "  getReturnExpressionWhenCalledAtPath(e4) {\n" +
  "    return 1 === e4.length ? bs(xs, e4[0]) : le;\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return 0 === t2.type ? e4.length > 1 : 2 !== t2.type || 1 !== e4.length || Es(xs, e4[0], t2, s2);\n" +
  "  }\n" +
  "}(), ds = { value: { hasEffectsWhenCalled: null, returns: us } }, ps = { value: { hasEffectsWhenCalled({ args: e4 }, t2) {\n" +
  "  const s2 = e4[2];\n" +
  "  return e4.length < 3 || \"symbol\" == typeof s2.getLiteralValueAtPath(X, se, { deoptimizeCache() {\n" +
  "  } }) && s2.hasEffectsOnInteractionAtPath(X, de, t2);\n" +
  "}, returns: us } }, fs = ns({ hasOwnProperty: ls, isPrototypeOf: ls, propertyIsEnumerable: ls, toLocaleString: ds, toString: ds, valueOf: os }), ms = ns({ valueOf: ls }, fs), gs = ns({ toExponential: ds, toFixed: ds, toLocaleString: ds, toPrecision: ds, valueOf: hs }, fs), ys = ns({ exec: os, test: ls }, fs), xs = ns({ anchor: ds, at: os, big: ds, blink: ds, bold: ds, charAt: ds, charCodeAt: hs, codePointAt: os, concat: ds, endsWith: ls, fixed: ds, fontcolor: ds, fontsize: ds, includes: ls, indexOf: hs, italics: ds, lastIndexOf: hs, link: ds, localeCompare: hs, match: os, matchAll: os, normalize: ds, padEnd: ds, padStart: ds, repeat: ds, replace: ps, replaceAll: ps, search: hs, slice: ds, small: ds, split: os, startsWith: ls, strike: ds, sub: ds, substr: ds, substring: ds, sup: ds, toLocaleLowerCase: ds, toLocaleUpperCase: ds, toLowerCase: ds, toString: ds, toUpperCase: ds, trim: ds, trimEnd: ds, trimLeft: ds, trimRight: ds, trimStart: ds, valueOf: ds }, fs);\n" +
  "function Es(e4, t2, s2, i2) {\n" +
  "  var _a2, _b;\n" +
  "  return \"string\" != typeof t2 || !e4[t2] || (((_b = (_a2 = e4[t2]).hasEffectsWhenCalled) == null ? void 0 : _b.call(_a2, s2, i2)) || false);\n" +
  "}\n" +
  "function bs(e4, t2) {\n" +
  "  return \"string\" == typeof t2 && e4[t2] ? [e4[t2].returns, false] : le;\n" +
  "}\n" +
  "function vs(e4, t2, s2) {\n" +
  "  s2(e4, t2);\n" +
  "}\n" +
  "function Ss(e4, t2, s2) {\n" +
  "}\n" +
  "var As = {};\n" +
  "As.Program = As.BlockStatement = As.StaticBlock = function(e4, t2, s2) {\n" +
  "  for (var i2 = 0, n2 = e4.body; i2 < n2.length; i2 += 1) {\n" +
  "    s2(n2[i2], t2, \"Statement\");\n" +
  "  }\n" +
  "}, As.Statement = vs, As.EmptyStatement = Ss, As.ExpressionStatement = As.ParenthesizedExpression = As.ChainExpression = function(e4, t2, s2) {\n" +
  "  return s2(e4.expression, t2, \"Expression\");\n" +
  "}, As.IfStatement = function(e4, t2, s2) {\n" +
  "  s2(e4.test, t2, \"Expression\"), s2(e4.consequent, t2, \"Statement\"), e4.alternate && s2(e4.alternate, t2, \"Statement\");\n" +
  "}, As.LabeledStatement = function(e4, t2, s2) {\n" +
  "  return s2(e4.body, t2, \"Statement\");\n" +
  "}, As.BreakStatement = As.ContinueStatement = Ss, As.WithStatement = function(e4, t2, s2) {\n" +
  "  s2(e4.object, t2, \"Expression\"), s2(e4.body, t2, \"Statement\");\n" +
  "}, As.SwitchStatement = function(e4, t2, s2) {\n" +
  "  s2(e4.discriminant, t2, \"Expression\");\n" +
  "  for (var i2 = 0, n2 = e4.cases; i2 < n2.length; i2 += 1) {\n" +
  "    var r2 = n2[i2];\n" +
  "    r2.test && s2(r2.test, t2, \"Expression\");\n" +
  "    for (var o2 = 0, a2 = r2.consequent; o2 < a2.length; o2 += 1) {\n" +
  "      s2(a2[o2], t2, \"Statement\");\n" +
  "    }\n" +
  "  }\n" +
  "}, As.SwitchCase = function(e4, t2, s2) {\n" +
  "  e4.test && s2(e4.test, t2, \"Expression\");\n" +
  "  for (var i2 = 0, n2 = e4.consequent; i2 < n2.length; i2 += 1) {\n" +
  "    s2(n2[i2], t2, \"Statement\");\n" +
  "  }\n" +
  "}, As.ReturnStatement = As.YieldExpression = As.AwaitExpression = function(e4, t2, s2) {\n" +
  "  e4.argument && s2(e4.argument, t2, \"Expression\");\n" +
  "}, As.ThrowStatement = As.SpreadElement = function(e4, t2, s2) {\n" +
  "  return s2(e4.argument, t2, \"Expression\");\n" +
  "}, As.TryStatement = function(e4, t2, s2) {\n" +
  "  s2(e4.block, t2, \"Statement\"), e4.handler && s2(e4.handler, t2), e4.finalizer && s2(e4.finalizer, t2, \"Statement\");\n" +
  "}, As.CatchClause = function(e4, t2, s2) {\n" +
  "  e4.param && s2(e4.param, t2, \"Pattern\"), s2(e4.body, t2, \"Statement\");\n" +
  "}, As.WhileStatement = As.DoWhileStatement = function(e4, t2, s2) {\n" +
  "  s2(e4.test, t2, \"Expression\"), s2(e4.body, t2, \"Statement\");\n" +
  "}, As.ForStatement = function(e4, t2, s2) {\n" +
  "  e4.init && s2(e4.init, t2, \"ForInit\"), e4.test && s2(e4.test, t2, \"Expression\"), e4.update && s2(e4.update, t2, \"Expression\"), s2(e4.body, t2, \"Statement\");\n" +
  "}, As.ForInStatement = As.ForOfStatement = function(e4, t2, s2) {\n" +
  "  s2(e4.left, t2, \"ForInit\"), s2(e4.right, t2, \"Expression\"), s2(e4.body, t2, \"Statement\");\n" +
  "}, As.ForInit = function(e4, t2, s2) {\n" +
  "  \"VariableDeclaration\" === e4.type ? s2(e4, t2) : s2(e4, t2, \"Expression\");\n" +
  "}, As.DebuggerStatement = Ss, As.FunctionDeclaration = function(e4, t2, s2) {\n" +
  "  return s2(e4, t2, \"Function\");\n" +
  "}, As.VariableDeclaration = function(e4, t2, s2) {\n" +
  "  for (var i2 = 0, n2 = e4.declarations; i2 < n2.length; i2 += 1) {\n" +
  "    s2(n2[i2], t2);\n" +
  "  }\n" +
  "}, As.VariableDeclarator = function(e4, t2, s2) {\n" +
  "  s2(e4.id, t2, \"Pattern\"), e4.init && s2(e4.init, t2, \"Expression\");\n" +
  "}, As.Function = function(e4, t2, s2) {\n" +
  "  e4.id && s2(e4.id, t2, \"Pattern\");\n" +
  "  for (var i2 = 0, n2 = e4.params; i2 < n2.length; i2 += 1) {\n" +
  "    s2(n2[i2], t2, \"Pattern\");\n" +
  "  }\n" +
  "  s2(e4.body, t2, e4.expression ? \"Expression\" : \"Statement\");\n" +
  "}, As.Pattern = function(e4, t2, s2) {\n" +
  "  \"Identifier\" === e4.type ? s2(e4, t2, \"VariablePattern\") : \"MemberExpression\" === e4.type ? s2(e4, t2, \"MemberPattern\") : s2(e4, t2);\n" +
  "}, As.VariablePattern = Ss, As.MemberPattern = vs, As.RestElement = function(e4, t2, s2) {\n" +
  "  return s2(e4.argument, t2, \"Pattern\");\n" +
  "}, As.ArrayPattern = function(e4, t2, s2) {\n" +
  "  for (var i2 = 0, n2 = e4.elements; i2 < n2.length; i2 += 1) {\n" +
  "    var r2 = n2[i2];\n" +
  "    r2 && s2(r2, t2, \"Pattern\");\n" +
  "  }\n" +
  "}, As.ObjectPattern = function(e4, t2, s2) {\n" +
  "  for (var i2 = 0, n2 = e4.properties; i2 < n2.length; i2 += 1) {\n" +
  "    var r2 = n2[i2];\n" +
  "    \"Property\" === r2.type ? (r2.computed && s2(r2.key, t2, \"Expression\"), s2(r2.value, t2, \"Pattern\")) : \"RestElement\" === r2.type && s2(r2.argument, t2, \"Pattern\");\n" +
  "  }\n" +
  "}, As.Expression = vs, As.ThisExpression = As.Super = As.MetaProperty = Ss, As.ArrayExpression = function(e4, t2, s2) {\n" +
  "  for (var i2 = 0, n2 = e4.elements; i2 < n2.length; i2 += 1) {\n" +
  "    var r2 = n2[i2];\n" +
  "    r2 && s2(r2, t2, \"Expression\");\n" +
  "  }\n" +
  "}, As.ObjectExpression = function(e4, t2, s2) {\n" +
  "  for (var i2 = 0, n2 = e4.properties; i2 < n2.length; i2 += 1) {\n" +
  "    s2(n2[i2], t2);\n" +
  "  }\n" +
  "}, As.FunctionExpression = As.ArrowFunctionExpression = As.FunctionDeclaration, As.SequenceExpression = function(e4, t2, s2) {\n" +
  "  for (var i2 = 0, n2 = e4.expressions; i2 < n2.length; i2 += 1) {\n" +
  "    s2(n2[i2], t2, \"Expression\");\n" +
  "  }\n" +
  "}, As.TemplateLiteral = function(e4, t2, s2) {\n" +
  "  for (var i2 = 0, n2 = e4.quasis; i2 < n2.length; i2 += 1) {\n" +
  "    s2(n2[i2], t2);\n" +
  "  }\n" +
  "  for (var r2 = 0, o2 = e4.expressions; r2 < o2.length; r2 += 1) {\n" +
  "    s2(o2[r2], t2, \"Expression\");\n" +
  "  }\n" +
  "}, As.TemplateElement = Ss, As.UnaryExpression = As.UpdateExpression = function(e4, t2, s2) {\n" +
  "  s2(e4.argument, t2, \"Expression\");\n" +
  "}, As.BinaryExpression = As.LogicalExpression = function(e4, t2, s2) {\n" +
  "  s2(e4.left, t2, \"Expression\"), s2(e4.right, t2, \"Expression\");\n" +
  "}, As.AssignmentExpression = As.AssignmentPattern = function(e4, t2, s2) {\n" +
  "  s2(e4.left, t2, \"Pattern\"), s2(e4.right, t2, \"Expression\");\n" +
  "}, As.ConditionalExpression = function(e4, t2, s2) {\n" +
  "  s2(e4.test, t2, \"Expression\"), s2(e4.consequent, t2, \"Expression\"), s2(e4.alternate, t2, \"Expression\");\n" +
  "}, As.NewExpression = As.CallExpression = function(e4, t2, s2) {\n" +
  "  if (s2(e4.callee, t2, \"Expression\"), e4.arguments)\n" +
  "    for (var i2 = 0, n2 = e4.arguments; i2 < n2.length; i2 += 1) {\n" +
  "      s2(n2[i2], t2, \"Expression\");\n" +
  "    }\n" +
  "}, As.MemberExpression = function(e4, t2, s2) {\n" +
  "  s2(e4.object, t2, \"Expression\"), e4.computed && s2(e4.property, t2, \"Expression\");\n" +
  "}, As.ExportNamedDeclaration = As.ExportDefaultDeclaration = function(e4, t2, s2) {\n" +
  "  e4.declaration && s2(e4.declaration, t2, \"ExportNamedDeclaration\" === e4.type || e4.declaration.id ? \"Statement\" : \"Expression\"), e4.source && s2(e4.source, t2, \"Expression\");\n" +
  "}, As.ExportAllDeclaration = function(e4, t2, s2) {\n" +
  "  e4.exported && s2(e4.exported, t2), s2(e4.source, t2, \"Expression\");\n" +
  "}, As.ImportDeclaration = function(e4, t2, s2) {\n" +
  "  for (var i2 = 0, n2 = e4.specifiers; i2 < n2.length; i2 += 1) {\n" +
  "    s2(n2[i2], t2);\n" +
  "  }\n" +
  "  s2(e4.source, t2, \"Expression\");\n" +
  "}, As.ImportExpression = function(e4, t2, s2) {\n" +
  "  s2(e4.source, t2, \"Expression\");\n" +
  "}, As.ImportSpecifier = As.ImportDefaultSpecifier = As.ImportNamespaceSpecifier = As.Identifier = As.PrivateIdentifier = As.Literal = Ss, As.TaggedTemplateExpression = function(e4, t2, s2) {\n" +
  "  s2(e4.tag, t2, \"Expression\"), s2(e4.quasi, t2, \"Expression\");\n" +
  "}, As.ClassDeclaration = As.ClassExpression = function(e4, t2, s2) {\n" +
  "  return s2(e4, t2, \"Class\");\n" +
  "}, As.Class = function(e4, t2, s2) {\n" +
  "  e4.id && s2(e4.id, t2, \"Pattern\"), e4.superClass && s2(e4.superClass, t2, \"Expression\"), s2(e4.body, t2);\n" +
  "}, As.ClassBody = function(e4, t2, s2) {\n" +
  "  for (var i2 = 0, n2 = e4.body; i2 < n2.length; i2 += 1) {\n" +
  "    s2(n2[i2], t2);\n" +
  "  }\n" +
  "}, As.MethodDefinition = As.PropertyDefinition = As.Property = function(e4, t2, s2) {\n" +
  "  e4.computed && s2(e4.key, t2, \"Expression\"), e4.value && s2(e4.value, t2, \"Expression\");\n" +
  "};\n" +
  "const ks = \"ArrowFunctionExpression\", Is = \"BinaryExpression\", ws = \"BlockStatement\", Ps = \"CallExpression\", Cs = \"ChainExpression\", \u{24}s = \"ConditionalExpression\", Ns = \"ExportDefaultDeclaration\", _s = \"ExportNamedDeclaration\", Rs = \"ExpressionStatement\", Ms = \"FunctionDeclaration\", Os = \"Identifier\", Ds = \"LogicalExpression\", Ls = \"NewExpression\", Ts = \"Program\", Vs = \"SequenceExpression\", Bs = \"VariableDeclarator\", zs = \"VariableDeclaration\";\n" +
  "let Fs = \"sourceMa\";\n" +
  "Fs += \"ppingURL\";\n" +
  "const js = new RegExp(`^#[ \\\\f\\\\r\\\\t\\\\v\\\\u00a0\\\\u1680\\\\u2000-\\\\u200a\\\\u2028\\\\u2029\\\\u202f\\\\u205f\\\\u3000\\\\ufeff]+\u{24}{Fs}=.+`), Us = \"_rollupAnnotations\", Gs = \"_rollupRemoved\";\n" +
  "function Ws(e4, t2, s2 = e4.type) {\n" +
  "  const { annotations: i2, code: n2 } = t2;\n" +
  "  let r2 = i2[t2.annotationIndex];\n" +
  "  for (; r2 && e4.start >= r2.end; )\n" +
  "    Ks(e4, r2, n2), r2 = i2[++t2.annotationIndex];\n" +
  "  if (r2 && r2.end <= e4.end)\n" +
  "    for (As[s2](e4, t2, Ws); (r2 = i2[t2.annotationIndex]) && r2.end <= e4.end; )\n" +
  "      ++t2.annotationIndex, Qs(e4, r2, false);\n" +
  "}\n" +
  "const qs = /[^\\s(]/g, Hs = /\\S/g;\n" +
  "function Ks(e4, t2, s2) {\n" +
  "  const i2 = [];\n" +
  "  let n2;\n" +
  "  if (Ys(s2.slice(t2.end, e4.start), qs)) {\n" +
  "    const t3 = e4.start;\n" +
  "    for (; ; ) {\n" +
  "      switch (i2.push(e4), e4.type) {\n" +
  "        case Rs:\n" +
  "        case Cs:\n" +
  "          e4 = e4.expression;\n" +
  "          continue;\n" +
  "        case Vs:\n" +
  "          if (Ys(s2.slice(t3, e4.start), Hs)) {\n" +
  "            e4 = e4.expressions[0];\n" +
  "            continue;\n" +
  "          }\n" +
  "          n2 = true;\n" +
  "          break;\n" +
  "        case \u{24}s:\n" +
  "          if (Ys(s2.slice(t3, e4.start), Hs)) {\n" +
  "            e4 = e4.test;\n" +
  "            continue;\n" +
  "          }\n" +
  "          n2 = true;\n" +
  "          break;\n" +
  "        case Ds:\n" +
  "        case Is:\n" +
  "          if (Ys(s2.slice(t3, e4.start), Hs)) {\n" +
  "            e4 = e4.left;\n" +
  "            continue;\n" +
  "          }\n" +
  "          n2 = true;\n" +
  "          break;\n" +
  "        case _s:\n" +
  "        case Ns:\n" +
  "          e4 = e4.declaration;\n" +
  "          continue;\n" +
  "        case zs: {\n" +
  "          const t4 = e4;\n" +
  "          if (\"const\" === t4.kind) {\n" +
  "            e4 = t4.declarations[0].init;\n" +
  "            continue;\n" +
  "          }\n" +
  "          n2 = true;\n" +
  "          break;\n" +
  "        }\n" +
  "        case Bs:\n" +
  "          e4 = e4.init;\n" +
  "          continue;\n" +
  "        case Ms:\n" +
  "        case ks:\n" +
  "        case Ps:\n" +
  "        case Ls:\n" +
  "          break;\n" +
  "        default:\n" +
  "          n2 = true;\n" +
  "      }\n" +
  "      break;\n" +
  "    }\n" +
  "  } else\n" +
  "    n2 = true;\n" +
  "  if (n2)\n" +
  "    Qs(e4, t2, false);\n" +
  "  else\n" +
  "    for (const e5 of i2)\n" +
  "      Qs(e5, t2, true);\n" +
  "}\n" +
  "function Ys(e4, t2) {\n" +
  "  let s2;\n" +
  "  for (; null !== (s2 = t2.exec(e4)); ) {\n" +
  "    if (\"/\" === s2[0]) {\n" +
  "      const s3 = e4.charCodeAt(t2.lastIndex);\n" +
  "      if (42 === s3) {\n" +
  "        t2.lastIndex = e4.indexOf(\"*/\", t2.lastIndex + 1) + 2;\n" +
  "        continue;\n" +
  "      }\n" +
  "      if (47 === s3) {\n" +
  "        t2.lastIndex = e4.indexOf(\"\\n\", t2.lastIndex + 1) + 1;\n" +
  "        continue;\n" +
  "      }\n" +
  "    }\n" +
  "    return t2.lastIndex = 0, false;\n" +
  "  }\n" +
  "  return true;\n" +
  "}\n" +
  "const Xs = [[\"pure\", /[#@]__PURE__/], [\"noSideEffects\", /[#@]__NO_SIDE_EFFECTS__/]];\n" +
  "function Qs(e4, t2, s2) {\n" +
  "  const i2 = s2 ? Us : Gs, n2 = e4[i2];\n" +
  "  n2 ? n2.push(t2) : e4[i2] = [t2];\n" +
  "}\n" +
  "const Zs = { ImportExpression: [\"arguments\"], Literal: [], Program: [\"body\"] };\n" +
  "const Js = \"variables\";\n" +
  "class ei extends oe {\n" +
  "  constructor(e4, t2, s2, i2 = false) {\n" +
  "    super(), this.deoptimized = false, this.esTreeNode = i2 ? e4 : null, this.keys = Zs[e4.type] || function(e5) {\n" +
  "      return Zs[e5.type] = Object.keys(e5).filter((t3) => \"object\" == typeof e5[t3] && 95 !== t3.charCodeAt(0)), Zs[e5.type];\n" +
  "    }(e4), this.parent = t2, this.context = t2.context, this.createScope(s2), this.parseNode(e4), this.initialise(), this.context.magicString.addSourcemapLocation(this.start), this.context.magicString.addSourcemapLocation(this.end);\n" +
  "  }\n" +
  "  addExportedVariables(e4, t2) {\n" +
  "  }\n" +
  "  bind() {\n" +
  "    for (const e4 of this.keys) {\n" +
  "      const t2 = this[e4];\n" +
  "      if (Array.isArray(t2))\n" +
  "        for (const e5 of t2)\n" +
  "          e5 == null ? void 0 : e5.bind();\n" +
  "      else\n" +
  "        t2 && t2.bind();\n" +
  "    }\n" +
  "  }\n" +
  "  createScope(e4) {\n" +
  "    this.scope = e4;\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    this.deoptimized || this.applyDeoptimizations();\n" +
  "    for (const t2 of this.keys) {\n" +
  "      const s2 = this[t2];\n" +
  "      if (null !== s2) {\n" +
  "        if (Array.isArray(s2)) {\n" +
  "          for (const t3 of s2)\n" +
  "            if (t3 == null ? void 0 : t3.hasEffects(e4))\n" +
  "              return true;\n" +
  "        } else if (s2.hasEffects(e4))\n" +
  "          return true;\n" +
  "      }\n" +
  "    }\n" +
  "    return false;\n" +
  "  }\n" +
  "  hasEffectsAsAssignmentTarget(e4, t2) {\n" +
  "    return this.hasEffects(e4) || this.hasEffectsOnInteractionAtPath(X, this.assignmentInteraction, e4);\n" +
  "  }\n" +
  "  include(e4, t2, s2) {\n" +
  "    this.deoptimized || this.applyDeoptimizations(), this.included = true;\n" +
  "    for (const s3 of this.keys) {\n" +
  "      const i2 = this[s3];\n" +
  "      if (null !== i2)\n" +
  "        if (Array.isArray(i2))\n" +
  "          for (const s4 of i2)\n" +
  "            s4 == null ? void 0 : s4.include(e4, t2);\n" +
  "        else\n" +
  "          i2.include(e4, t2);\n" +
  "    }\n" +
  "  }\n" +
  "  includeAsAssignmentTarget(e4, t2, s2) {\n" +
  "    this.include(e4, t2);\n" +
  "  }\n" +
  "  initialise() {\n" +
  "  }\n" +
  "  insertSemicolon(e4) {\n" +
  "    \";\" !== e4.original[this.end - 1] && e4.appendLeft(this.end, \";\");\n" +
  "  }\n" +
  "  parseNode(e4, t2) {\n" +
  "    for (const [s2, i2] of Object.entries(e4))\n" +
  "      if (!this.hasOwnProperty(s2))\n" +
  "        if (95 === s2.charCodeAt(0)) {\n" +
  "          if (s2 === Us) {\n" +
  "            const e5 = i2;\n" +
  "            this.annotations = e5, this.context.options.treeshake.annotations && (this.annotationNoSideEffects = e5.some((e6) => \"noSideEffects\" === e6.annotationType), this.annotationPure = e5.some((e6) => \"pure\" === e6.annotationType));\n" +
  "          } else if (s2 === Gs)\n" +
  "            for (const { start: e5, end: t3 } of i2)\n" +
  "              this.context.magicString.remove(e5, t3);\n" +
  "        } else if (\"object\" != typeof i2 || null === i2)\n" +
  "          this[s2] = i2;\n" +
  "        else if (Array.isArray(i2)) {\n" +
  "          this[s2] = [];\n" +
  "          for (const e5 of i2)\n" +
  "            this[s2].push(null === e5 ? null : new (this.context.getNodeConstructor(e5.type))(e5, this, this.scope, t2 == null ? void 0 : t2.includes(s2)));\n" +
  "        } else\n" +
  "          this[s2] = new (this.context.getNodeConstructor(i2.type))(i2, this, this.scope, t2 == null ? void 0 : t2.includes(s2));\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    for (const s2 of this.keys) {\n" +
  "      const i2 = this[s2];\n" +
  "      if (null !== i2)\n" +
  "        if (Array.isArray(i2))\n" +
  "          for (const s3 of i2)\n" +
  "            s3 == null ? void 0 : s3.render(e4, t2);\n" +
  "        else\n" +
  "          i2.render(e4, t2);\n" +
  "    }\n" +
  "  }\n" +
  "  setAssignedValue(e4) {\n" +
  "    this.assignmentInteraction = { args: [null, e4], type: 1 };\n" +
  "  }\n" +
  "  shouldBeIncluded(e4) {\n" +
  "    return this.included || !e4.brokenFlow && this.hasEffects(is());\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true;\n" +
  "    for (const e4 of this.keys) {\n" +
  "      const t2 = this[e4];\n" +
  "      if (null !== t2)\n" +
  "        if (Array.isArray(t2))\n" +
  "          for (const e5 of t2)\n" +
  "            e5 == null ? void 0 : e5.deoptimizePath(Q);\n" +
  "        else\n" +
  "          t2.deoptimizePath(Q);\n" +
  "    }\n" +
  "    this.context.requestTreeshakingPass();\n" +
  "  }\n" +
  "}\n" +
  "class ti extends ei {\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    t2.length > 0 && this.argument.deoptimizeArgumentsOnInteractionAtPath(e4, [q, ...t2], s2);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    this.deoptimized || this.applyDeoptimizations();\n" +
  "    const { propertyReadSideEffects: t2 } = this.context.options.treeshake;\n" +
  "    return this.argument.hasEffects(e4) || t2 && (\"always\" === t2 || this.argument.hasEffectsOnInteractionAtPath(Q, he, e4));\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true, this.argument.deoptimizePath([q, q]), this.context.requestTreeshakingPass();\n" +
  "  }\n" +
  "}\n" +
  "class si extends oe {\n" +
  "  constructor(e4) {\n" +
  "    super(), this.description = e4;\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath({ args: e4, type: t2 }, s2) {\n" +
  "    var _a2;\n" +
  "    2 === t2 && 0 === s2.length && this.description.mutatesSelfAsArray && ((_a2 = e4[0]) == null ? void 0 : _a2.deoptimizePath(J));\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, { args: t2 }) {\n" +
  "    return e4.length > 0 ? le : [this.description.returnsPrimitive || (\"self\" === this.description.returns ? t2[0] || ae : this.description.returns()), false];\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    var _a2, _b;\n" +
  "    const { type: i2 } = t2;\n" +
  "    if (e4.length > (0 === i2 ? 1 : 0))\n" +
  "      return true;\n" +
  "    if (2 === i2) {\n" +
  "      const { args: e5 } = t2;\n" +
  "      if (true === this.description.mutatesSelfAsArray && ((_a2 = e5[0]) == null ? void 0 : _a2.hasEffectsOnInteractionAtPath(J, ue, s2)))\n" +
  "        return true;\n" +
  "      if (this.description.callsArgs) {\n" +
  "        for (const t3 of this.description.callsArgs)\n" +
  "          if ((_b = e5[t3 + 1]) == null ? void 0 : _b.hasEffectsOnInteractionAtPath(X, de, s2))\n" +
  "            return true;\n" +
  "      }\n" +
  "    }\n" +
  "    return false;\n" +
  "  }\n" +
  "}\n" +
  "const ii = [new si({ callsArgs: null, mutatesSelfAsArray: false, returns: null, returnsPrimitive: as })], ni = [new si({ callsArgs: null, mutatesSelfAsArray: false, returns: null, returnsPrimitive: us })], ri = [new si({ callsArgs: null, mutatesSelfAsArray: false, returns: null, returnsPrimitive: cs })], oi = [new si({ callsArgs: null, mutatesSelfAsArray: false, returns: null, returnsPrimitive: ae })], ai = /^\\d+\u{24}/;\n" +
  "class li extends oe {\n" +
  "  constructor(e4, t2, s2 = false) {\n" +
  "    if (super(), this.prototypeExpression = t2, this.immutable = s2, this.additionalExpressionsToBeDeoptimized = /* @__PURE__ */ new Set(), this.allProperties = [], this.deoptimizedPaths = /* @__PURE__ */ Object.create(null), this.expressionsToBeDeoptimizedByKey = /* @__PURE__ */ Object.create(null), this.gettersByKey = /* @__PURE__ */ Object.create(null), this.hasLostTrack = false, this.hasUnknownDeoptimizedInteger = false, this.hasUnknownDeoptimizedProperty = false, this.propertiesAndGettersByKey = /* @__PURE__ */ Object.create(null), this.propertiesAndSettersByKey = /* @__PURE__ */ Object.create(null), this.settersByKey = /* @__PURE__ */ Object.create(null), this.unknownIntegerProps = [], this.unmatchableGetters = [], this.unmatchablePropertiesAndGetters = [], this.unmatchableSetters = [], Array.isArray(e4))\n" +
  "      this.buildPropertyMaps(e4);\n" +
  "    else {\n" +
  "      this.propertiesAndGettersByKey = this.propertiesAndSettersByKey = e4;\n" +
  "      for (const t3 of Object.values(e4))\n" +
  "        this.allProperties.push(...t3);\n" +
  "    }\n" +
  "  }\n" +
  "  deoptimizeAllProperties(e4) {\n" +
  "    var _a2;\n" +
  "    const t2 = this.hasLostTrack || this.hasUnknownDeoptimizedProperty;\n" +
  "    if (e4 ? this.hasUnknownDeoptimizedProperty = true : this.hasLostTrack = true, !t2) {\n" +
  "      for (const e5 of [...Object.values(this.propertiesAndGettersByKey), ...Object.values(this.settersByKey)])\n" +
  "        for (const t3 of e5)\n" +
  "          t3.deoptimizePath(Q);\n" +
  "      (_a2 = this.prototypeExpression) == null ? void 0 : _a2.deoptimizePath([q, q]), this.deoptimizeCachedEntities();\n" +
  "    }\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    var _a2;\n" +
  "    const [i2, ...n2] = t2, { args: r2, type: o2 } = e4;\n" +
  "    if (this.hasLostTrack || (2 === o2 || t2.length > 1) && (this.hasUnknownDeoptimizedProperty || \"string\" == typeof i2 && this.deoptimizedPaths[i2]))\n" +
  "      return void ce(e4);\n" +
  "    const [a2, l2, c2] = 2 === o2 || t2.length > 1 ? [this.propertiesAndGettersByKey, this.propertiesAndGettersByKey, this.unmatchablePropertiesAndGetters] : 0 === o2 ? [this.propertiesAndGettersByKey, this.gettersByKey, this.unmatchableGetters] : [this.propertiesAndSettersByKey, this.settersByKey, this.unmatchableSetters];\n" +
  "    if (\"string\" == typeof i2) {\n" +
  "      if (a2[i2]) {\n" +
  "        const t3 = l2[i2];\n" +
  "        if (t3)\n" +
  "          for (const i3 of t3)\n" +
  "            i3.deoptimizeArgumentsOnInteractionAtPath(e4, n2, s2);\n" +
  "        if (!this.immutable)\n" +
  "          for (const e5 of r2)\n" +
  "            e5 && this.additionalExpressionsToBeDeoptimized.add(e5);\n" +
  "        return;\n" +
  "      }\n" +
  "      for (const t3 of c2)\n" +
  "        t3.deoptimizeArgumentsOnInteractionAtPath(e4, n2, s2);\n" +
  "      if (ai.test(i2))\n" +
  "        for (const t3 of this.unknownIntegerProps)\n" +
  "          t3.deoptimizeArgumentsOnInteractionAtPath(e4, n2, s2);\n" +
  "    } else {\n" +
  "      for (const t3 of [...Object.values(l2), c2])\n" +
  "        for (const i3 of t3)\n" +
  "          i3.deoptimizeArgumentsOnInteractionAtPath(e4, n2, s2);\n" +
  "      for (const t3 of this.unknownIntegerProps)\n" +
  "        t3.deoptimizeArgumentsOnInteractionAtPath(e4, n2, s2);\n" +
  "    }\n" +
  "    if (!this.immutable)\n" +
  "      for (const e5 of r2)\n" +
  "        e5 && this.additionalExpressionsToBeDeoptimized.add(e5);\n" +
  "    (_a2 = this.prototypeExpression) == null ? void 0 : _a2.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  deoptimizeIntegerProperties() {\n" +
  "    if (!(this.hasLostTrack || this.hasUnknownDeoptimizedProperty || this.hasUnknownDeoptimizedInteger)) {\n" +
  "      this.hasUnknownDeoptimizedInteger = true;\n" +
  "      for (const [e4, t2] of Object.entries(this.propertiesAndGettersByKey))\n" +
  "        if (ai.test(e4))\n" +
  "          for (const e5 of t2)\n" +
  "            e5.deoptimizePath(Q);\n" +
  "      this.deoptimizeCachedIntegerEntities();\n" +
  "    }\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    var _a2;\n" +
  "    if (this.hasLostTrack || this.immutable)\n" +
  "      return;\n" +
  "    const t2 = e4[0];\n" +
  "    if (1 === e4.length) {\n" +
  "      if (\"string\" != typeof t2)\n" +
  "        return t2 === K ? this.deoptimizeIntegerProperties() : this.deoptimizeAllProperties(t2 === H);\n" +
  "      if (!this.deoptimizedPaths[t2]) {\n" +
  "        this.deoptimizedPaths[t2] = true;\n" +
  "        const e5 = this.expressionsToBeDeoptimizedByKey[t2];\n" +
  "        if (e5)\n" +
  "          for (const t3 of e5)\n" +
  "            t3.deoptimizeCache();\n" +
  "      }\n" +
  "    }\n" +
  "    const s2 = 1 === e4.length ? Q : e4.slice(1);\n" +
  "    for (const e5 of \"string\" == typeof t2 ? [...this.propertiesAndGettersByKey[t2] || this.unmatchablePropertiesAndGetters, ...this.settersByKey[t2] || this.unmatchableSetters] : this.allProperties)\n" +
  "      e5.deoptimizePath(s2);\n" +
  "    (_a2 = this.prototypeExpression) == null ? void 0 : _a2.deoptimizePath(1 === e4.length ? [...e4, q] : e4);\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    if (0 === e4.length)\n" +
  "      return re;\n" +
  "    const i2 = e4[0], n2 = this.getMemberExpressionAndTrackDeopt(i2, s2);\n" +
  "    return n2 ? n2.getLiteralValueAtPath(e4.slice(1), t2, s2) : this.prototypeExpression ? this.prototypeExpression.getLiteralValueAtPath(e4, t2, s2) : 1 !== e4.length ? ne : void 0;\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    if (0 === e4.length)\n" +
  "      return le;\n" +
  "    const [n2, ...r2] = e4, o2 = this.getMemberExpressionAndTrackDeopt(n2, i2);\n" +
  "    return o2 ? o2.getReturnExpressionWhenCalledAtPath(r2, t2, s2, i2) : this.prototypeExpression ? this.prototypeExpression.getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) : le;\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    const [i2, ...n2] = e4;\n" +
  "    if (n2.length > 0 || 2 === t2.type) {\n" +
  "      const r3 = this.getMemberExpression(i2);\n" +
  "      return r3 ? r3.hasEffectsOnInteractionAtPath(n2, t2, s2) : !this.prototypeExpression || this.prototypeExpression.hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "    }\n" +
  "    if (i2 === H)\n" +
  "      return false;\n" +
  "    if (this.hasLostTrack)\n" +
  "      return true;\n" +
  "    const [r2, o2, a2] = 0 === t2.type ? [this.propertiesAndGettersByKey, this.gettersByKey, this.unmatchableGetters] : [this.propertiesAndSettersByKey, this.settersByKey, this.unmatchableSetters];\n" +
  "    if (\"string\" == typeof i2) {\n" +
  "      if (r2[i2]) {\n" +
  "        const e5 = o2[i2];\n" +
  "        if (e5) {\n" +
  "          for (const i3 of e5)\n" +
  "            if (i3.hasEffectsOnInteractionAtPath(n2, t2, s2))\n" +
  "              return true;\n" +
  "        }\n" +
  "        return false;\n" +
  "      }\n" +
  "      for (const e5 of a2)\n" +
  "        if (e5.hasEffectsOnInteractionAtPath(n2, t2, s2))\n" +
  "          return true;\n" +
  "    } else\n" +
  "      for (const e5 of [...Object.values(o2), a2])\n" +
  "        for (const i3 of e5)\n" +
  "          if (i3.hasEffectsOnInteractionAtPath(n2, t2, s2))\n" +
  "            return true;\n" +
  "    return !!this.prototypeExpression && this.prototypeExpression.hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  buildPropertyMaps(e4) {\n" +
  "    const { allProperties: t2, propertiesAndGettersByKey: s2, propertiesAndSettersByKey: i2, settersByKey: n2, gettersByKey: r2, unknownIntegerProps: o2, unmatchablePropertiesAndGetters: a2, unmatchableGetters: l2, unmatchableSetters: c2 } = this, h2 = [];\n" +
  "    for (let u2 = e4.length - 1; u2 >= 0; u2--) {\n" +
  "      const { key: d2, kind: p2, property: f2 } = e4[u2];\n" +
  "      if (t2.push(f2), \"string\" == typeof d2)\n" +
  "        \"set\" === p2 ? i2[d2] || (i2[d2] = [f2, ...h2], n2[d2] = [f2, ...c2]) : \"get\" === p2 ? s2[d2] || (s2[d2] = [f2, ...a2], r2[d2] = [f2, ...l2]) : (i2[d2] || (i2[d2] = [f2, ...h2]), s2[d2] || (s2[d2] = [f2, ...a2]));\n" +
  "      else {\n" +
  "        if (d2 === K) {\n" +
  "          o2.push(f2);\n" +
  "          continue;\n" +
  "        }\n" +
  "        \"set\" === p2 && c2.push(f2), \"get\" === p2 && l2.push(f2), \"get\" !== p2 && h2.push(f2), \"set\" !== p2 && a2.push(f2);\n" +
  "      }\n" +
  "    }\n" +
  "  }\n" +
  "  deoptimizeCachedEntities() {\n" +
  "    for (const e4 of Object.values(this.expressionsToBeDeoptimizedByKey))\n" +
  "      for (const t2 of e4)\n" +
  "        t2.deoptimizeCache();\n" +
  "    for (const e4 of this.additionalExpressionsToBeDeoptimized)\n" +
  "      e4.deoptimizePath(Q);\n" +
  "  }\n" +
  "  deoptimizeCachedIntegerEntities() {\n" +
  "    for (const [e4, t2] of Object.entries(this.expressionsToBeDeoptimizedByKey))\n" +
  "      if (ai.test(e4))\n" +
  "        for (const e5 of t2)\n" +
  "          e5.deoptimizeCache();\n" +
  "    for (const e4 of this.additionalExpressionsToBeDeoptimized)\n" +
  "      e4.deoptimizePath(J);\n" +
  "  }\n" +
  "  getMemberExpression(e4) {\n" +
  "    if (this.hasLostTrack || this.hasUnknownDeoptimizedProperty || \"string\" != typeof e4 || this.hasUnknownDeoptimizedInteger && ai.test(e4) || this.deoptimizedPaths[e4])\n" +
  "      return ae;\n" +
  "    const t2 = this.propertiesAndGettersByKey[e4];\n" +
  "    return 1 === (t2 == null ? void 0 : t2.length) ? t2[0] : t2 || this.unmatchablePropertiesAndGetters.length > 0 || this.unknownIntegerProps.length > 0 && ai.test(e4) ? ae : null;\n" +
  "  }\n" +
  "  getMemberExpressionAndTrackDeopt(e4, t2) {\n" +
  "    if (\"string\" != typeof e4)\n" +
  "      return ae;\n" +
  "    const s2 = this.getMemberExpression(e4);\n" +
  "    if (s2 !== ae && !this.immutable) {\n" +
  "      (this.expressionsToBeDeoptimizedByKey[e4] = this.expressionsToBeDeoptimizedByKey[e4] || []).push(t2);\n" +
  "    }\n" +
  "    return s2;\n" +
  "  }\n" +
  "}\n" +
  "const ci = (e4) => \"string\" == typeof e4 && /^\\d+\u{24}/.test(e4), hi = new class extends oe {\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2) {\n" +
  "    2 !== e4.type || 1 !== t2.length || ci(t2[0]) || ce(e4);\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4) {\n" +
  "    return 1 === e4.length && ci(e4[0]) ? void 0 : ne;\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, { type: t2 }) {\n" +
  "    return e4.length > 1 || 2 === t2;\n" +
  "  }\n" +
  "}(), ui = new li({ __proto__: null, hasOwnProperty: ii, isPrototypeOf: ii, propertyIsEnumerable: ii, toLocaleString: ni, toString: ni, valueOf: oi }, hi, true), di = [{ key: K, kind: \"init\", property: ae }, { key: \"length\", kind: \"init\", property: cs }], pi = [new si({ callsArgs: [0], mutatesSelfAsArray: \"deopt-only\", returns: null, returnsPrimitive: as })], fi = [new si({ callsArgs: [0], mutatesSelfAsArray: \"deopt-only\", returns: null, returnsPrimitive: cs })], mi = [new si({ callsArgs: null, mutatesSelfAsArray: true, returns: () => new li(di, ki), returnsPrimitive: null })], gi = [new si({ callsArgs: null, mutatesSelfAsArray: \"deopt-only\", returns: () => new li(di, ki), returnsPrimitive: null })], yi = [new si({ callsArgs: [0], mutatesSelfAsArray: \"deopt-only\", returns: () => new li(di, ki), returnsPrimitive: null })], xi = [new si({ callsArgs: null, mutatesSelfAsArray: true, returns: null, returnsPrimitive: cs })], Ei = [new si({ callsArgs: null, mutatesSelfAsArray: true, returns: null, returnsPrimitive: ae })], bi = [new si({ callsArgs: null, mutatesSelfAsArray: \"deopt-only\", returns: null, returnsPrimitive: ae })], vi = [new si({ callsArgs: [0], mutatesSelfAsArray: \"deopt-only\", returns: null, returnsPrimitive: ae })], Si = [new si({ callsArgs: null, mutatesSelfAsArray: true, returns: \"self\", returnsPrimitive: null })], Ai = [new si({ callsArgs: [0], mutatesSelfAsArray: true, returns: \"self\", returnsPrimitive: null })], ki = new li({ __proto__: null, at: bi, concat: gi, copyWithin: Si, entries: gi, every: pi, fill: Si, filter: yi, find: vi, findIndex: fi, findLast: vi, findLastIndex: fi, flat: gi, flatMap: yi, forEach: vi, includes: ii, indexOf: ri, join: ni, keys: oi, lastIndexOf: ri, map: yi, pop: Ei, push: xi, reduce: vi, reduceRight: vi, reverse: Si, shift: Ei, slice: gi, some: pi, sort: Ai, splice: mi, toLocaleString: ni, toString: ni, unshift: xi, values: bi }, ui, true);\n" +
  "class Ii extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.objectEntity = null;\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    this.getObjectEntity().deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    this.getObjectEntity().deoptimizePath(e4);\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    return this.getObjectEntity().getLiteralValueAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    return this.getObjectEntity().getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return this.getObjectEntity().hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true;\n" +
  "    let e4 = false;\n" +
  "    for (let t2 = 0; t2 < this.elements.length; t2++) {\n" +
  "      const s2 = this.elements[t2];\n" +
  "      s2 && (e4 || s2 instanceof ti) && (e4 = true, s2.deoptimizePath(Q));\n" +
  "    }\n" +
  "    this.context.requestTreeshakingPass();\n" +
  "  }\n" +
  "  getObjectEntity() {\n" +
  "    if (null !== this.objectEntity)\n" +
  "      return this.objectEntity;\n" +
  "    const e4 = [{ key: \"length\", kind: \"init\", property: cs }];\n" +
  "    let t2 = false;\n" +
  "    for (let s2 = 0; s2 < this.elements.length; s2++) {\n" +
  "      const i2 = this.elements[s2];\n" +
  "      t2 || i2 instanceof ti ? i2 && (t2 = true, e4.unshift({ key: K, kind: \"init\", property: i2 })) : i2 ? e4.push({ key: String(s2), kind: \"init\", property: i2 }) : e4.push({ key: String(s2), kind: \"init\", property: rs });\n" +
  "    }\n" +
  "    return this.objectEntity = new li(e4, ki);\n" +
  "  }\n" +
  "}\n" +
  "class wi extends ei {\n" +
  "  addExportedVariables(e4, t2) {\n" +
  "    for (const s2 of this.elements)\n" +
  "      s2 == null ? void 0 : s2.addExportedVariables(e4, t2);\n" +
  "  }\n" +
  "  declare(e4) {\n" +
  "    const t2 = [];\n" +
  "    for (const s2 of this.elements)\n" +
  "      null !== s2 && t2.push(...s2.declare(e4, ae));\n" +
  "    return t2;\n" +
  "  }\n" +
  "  deoptimizePath() {\n" +
  "    for (const e4 of this.elements)\n" +
  "      e4 == null ? void 0 : e4.deoptimizePath(X);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    for (const e5 of this.elements)\n" +
  "      if (e5 == null ? void 0 : e5.hasEffectsOnInteractionAtPath(X, t2, s2))\n" +
  "        return true;\n" +
  "    return false;\n" +
  "  }\n" +
  "  markDeclarationReached() {\n" +
  "    for (const e4 of this.elements)\n" +
  "      e4 == null ? void 0 : e4.markDeclarationReached();\n" +
  "  }\n" +
  "}\n" +
  "class Pi extends pe {\n" +
  "  constructor(e4, t2, s2, i2) {\n" +
  "    super(e4), this.init = s2, this.calledFromTryStatement = false, this.additionalInitializers = null, this.expressionsToBeDeoptimized = [], this.declarations = t2 ? [t2] : [], this.deoptimizationTracker = i2.deoptimizationTracker, this.module = i2.module;\n" +
  "  }\n" +
  "  addDeclaration(e4, t2) {\n" +
  "    this.declarations.push(e4), this.markInitializersForDeoptimization().push(t2);\n" +
  "  }\n" +
  "  consolidateInitializers() {\n" +
  "    if (this.additionalInitializers) {\n" +
  "      for (const e4 of this.additionalInitializers)\n" +
  "        e4.deoptimizePath(Q);\n" +
  "      this.additionalInitializers = null;\n" +
  "    }\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    this.isReassigned ? ce(e4) : s2.withTrackedEntityAtPath(t2, this.init, () => this.init.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2), void 0);\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    if (!this.isReassigned && !this.deoptimizationTracker.trackEntityAtPathAndGetIfTracked(e4, this))\n" +
  "      if (0 === e4.length) {\n" +
  "        if (!this.isReassigned) {\n" +
  "          this.isReassigned = true;\n" +
  "          const e5 = this.expressionsToBeDeoptimized;\n" +
  "          this.expressionsToBeDeoptimized = ye;\n" +
  "          for (const t2 of e5)\n" +
  "            t2.deoptimizeCache();\n" +
  "          this.init.deoptimizePath(Q);\n" +
  "        }\n" +
  "      } else\n" +
  "        this.init.deoptimizePath(e4);\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    return this.isReassigned ? ne : t2.withTrackedEntityAtPath(e4, this.init, () => (this.expressionsToBeDeoptimized.push(s2), this.init.getLiteralValueAtPath(e4, t2, s2)), ne);\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    return this.isReassigned ? le : s2.withTrackedEntityAtPath(e4, this.init, () => (this.expressionsToBeDeoptimized.push(i2), this.init.getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2)), le);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    switch (t2.type) {\n" +
  "      case 0:\n" +
  "        return !!this.isReassigned || !s2.accessed.trackEntityAtPathAndGetIfTracked(e4, this) && this.init.hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "      case 1:\n" +
  "        return !!this.included || 0 !== e4.length && (!!this.isReassigned || !s2.assigned.trackEntityAtPathAndGetIfTracked(e4, this) && this.init.hasEffectsOnInteractionAtPath(e4, t2, s2));\n" +
  "      case 2:\n" +
  "        return !!this.isReassigned || !(t2.withNew ? s2.instantiated : s2.called).trackEntityAtPathAndGetIfTracked(e4, t2.args, this) && this.init.hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "    }\n" +
  "  }\n" +
  "  include() {\n" +
  "    if (!this.included) {\n" +
  "      this.included = true;\n" +
  "      for (const e4 of this.declarations) {\n" +
  "        e4.included || e4.include(ss(), false);\n" +
  "        let t2 = e4.parent;\n" +
  "        for (; !t2.included && (t2.included = true, t2.type !== Ts); )\n" +
  "          t2 = t2.parent;\n" +
  "      }\n" +
  "    }\n" +
  "  }\n" +
  "  includeCallArguments(e4, t2) {\n" +
  "    if (this.isReassigned || e4.includedCallArguments.has(this.init))\n" +
  "      for (const s2 of t2)\n" +
  "        s2.include(e4, false);\n" +
  "    else\n" +
  "      e4.includedCallArguments.add(this.init), this.init.includeCallArguments(e4, t2), e4.includedCallArguments.delete(this.init);\n" +
  "  }\n" +
  "  markCalledFromTryStatement() {\n" +
  "    this.calledFromTryStatement = true;\n" +
  "  }\n" +
  "  markInitializersForDeoptimization() {\n" +
  "    return null === this.additionalInitializers && (this.additionalInitializers = [this.init], this.init = ae, this.isReassigned = true), this.additionalInitializers;\n" +
  "  }\n" +
  "  mergeDeclarations(e4) {\n" +
  "    const { declarations: t2 } = this;\n" +
  "    for (const s3 of e4.declarations)\n" +
  "      t2.push(s3);\n" +
  "    const s2 = this.markInitializersForDeoptimization();\n" +
  "    if (s2.push(e4.init), e4.additionalInitializers)\n" +
  "      for (const t3 of e4.additionalInitializers)\n" +
  "        s2.push(t3);\n" +
  "  }\n" +
  "}\n" +
  "const Ci = ye, \u{24}i = /* @__PURE__ */ new Set([q]), Ni = new te(), _i = /* @__PURE__ */ new Set([ae]);\n" +
  "class Ri extends Pi {\n" +
  "  constructor(e4, t2, s2) {\n" +
  "    super(e4, t2, ae, s2), this.deoptimizationInteractions = [], this.deoptimizations = new te(), this.deoptimizedFields = /* @__PURE__ */ new Set(), this.entitiesToBeDeoptimized = /* @__PURE__ */ new Set();\n" +
  "  }\n" +
  "  addEntityToBeDeoptimized(e4) {\n" +
  "    if (e4 === ae) {\n" +
  "      if (!this.entitiesToBeDeoptimized.has(ae)) {\n" +
  "        this.entitiesToBeDeoptimized.add(ae);\n" +
  "        for (const { interaction: e5 } of this.deoptimizationInteractions)\n" +
  "          ce(e5);\n" +
  "        this.deoptimizationInteractions = Ci;\n" +
  "      }\n" +
  "    } else if (this.deoptimizedFields.has(q))\n" +
  "      e4.deoptimizePath(Q);\n" +
  "    else if (!this.entitiesToBeDeoptimized.has(e4)) {\n" +
  "      this.entitiesToBeDeoptimized.add(e4);\n" +
  "      for (const t2 of this.deoptimizedFields)\n" +
  "        e4.deoptimizePath([t2]);\n" +
  "      for (const { interaction: t2, path: s2 } of this.deoptimizationInteractions)\n" +
  "        e4.deoptimizeArgumentsOnInteractionAtPath(t2, s2, se);\n" +
  "    }\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2) {\n" +
  "    if (t2.length >= 2 || this.entitiesToBeDeoptimized.has(ae) || this.deoptimizationInteractions.length >= 20 || 1 === t2.length && (this.deoptimizedFields.has(q) || 2 === e4.type && this.deoptimizedFields.has(t2[0])))\n" +
  "      ce(e4);\n" +
  "    else if (!this.deoptimizations.trackEntityAtPathAndGetIfTracked(t2, e4.args)) {\n" +
  "      for (const s2 of this.entitiesToBeDeoptimized)\n" +
  "        s2.deoptimizeArgumentsOnInteractionAtPath(e4, t2, se);\n" +
  "      this.entitiesToBeDeoptimized.has(ae) || this.deoptimizationInteractions.push({ interaction: e4, path: t2 });\n" +
  "    }\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    if (0 === e4.length || this.deoptimizedFields.has(q))\n" +
  "      return;\n" +
  "    const t2 = e4[0];\n" +
  "    if (!this.deoptimizedFields.has(t2)) {\n" +
  "      this.deoptimizedFields.add(t2);\n" +
  "      for (const e5 of this.entitiesToBeDeoptimized)\n" +
  "        e5.deoptimizePath([t2]);\n" +
  "      t2 === q && (this.deoptimizationInteractions = Ci, this.deoptimizations = Ni, this.deoptimizedFields = \u{24}i, this.entitiesToBeDeoptimized = _i);\n" +
  "    }\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4) {\n" +
  "    return 0 === e4.length ? this.deoptimizePath(Q) : this.deoptimizedFields.has(e4[0]) || this.deoptimizePath([e4[0]]), le;\n" +
  "  }\n" +
  "}\n" +
  "const Mi = \"0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_\u{24}\", Oi = 64;\n" +
  "function Di(e4) {\n" +
  "  let t2 = \"\";\n" +
  "  do {\n" +
  "    const s2 = e4 % Oi;\n" +
  "    e4 = e4 / Oi | 0, t2 = Mi[s2] + t2;\n" +
  "  } while (0 !== e4);\n" +
  "  return t2;\n" +
  "}\n" +
  "function Li(e4, t2, s2) {\n" +
  "  let i2 = e4, n2 = 1;\n" +
  "  for (; t2.has(i2) || Ee.has(i2) || (s2 == null ? void 0 : s2.has(i2)); )\n" +
  "    i2 = `\u{24}{e4}\u{24}\u{24}{Di(n2++)}`;\n" +
  "  return t2.add(i2), i2;\n" +
  "}\n" +
  "let Ti = class {\n" +
  "  constructor() {\n" +
  "    this.children = [], this.variables = /* @__PURE__ */ new Map();\n" +
  "  }\n" +
  "  addDeclaration(e4, t2, s2, i2) {\n" +
  "    const n2 = e4.name;\n" +
  "    let r2 = this.variables.get(n2);\n" +
  "    return r2 ? r2.addDeclaration(e4, s2) : (r2 = new Pi(e4.name, e4, s2 || rs, t2), this.variables.set(n2, r2)), r2;\n" +
  "  }\n" +
  "  contains(e4) {\n" +
  "    return this.variables.has(e4);\n" +
  "  }\n" +
  "  findVariable(e4) {\n" +
  "    throw new Error(\"Internal Error: findVariable needs to be implemented by a subclass\");\n" +
  "  }\n" +
  "};\n" +
  "class Vi extends Ti {\n" +
  "  constructor(e4) {\n" +
  "    super(), this.accessedOutsideVariables = /* @__PURE__ */ new Map(), this.parent = e4, e4.children.push(this);\n" +
  "  }\n" +
  "  addAccessedDynamicImport(e4) {\n" +
  "    (this.accessedDynamicImports || (this.accessedDynamicImports = /* @__PURE__ */ new Set())).add(e4), this.parent instanceof Vi && this.parent.addAccessedDynamicImport(e4);\n" +
  "  }\n" +
  "  addAccessedGlobals(e4, t2) {\n" +
  "    const s2 = t2.get(this) || /* @__PURE__ */ new Set();\n" +
  "    for (const t3 of e4)\n" +
  "      s2.add(t3);\n" +
  "    t2.set(this, s2), this.parent instanceof Vi && this.parent.addAccessedGlobals(e4, t2);\n" +
  "  }\n" +
  "  addNamespaceMemberAccess(e4, t2) {\n" +
  "    this.accessedOutsideVariables.set(e4, t2), this.parent.addNamespaceMemberAccess(e4, t2);\n" +
  "  }\n" +
  "  addReturnExpression(e4) {\n" +
  "    this.parent instanceof Vi && this.parent.addReturnExpression(e4);\n" +
  "  }\n" +
  "  addUsedOutsideNames(e4, t2, s2, i2) {\n" +
  "    for (const i3 of this.accessedOutsideVariables.values())\n" +
  "      i3.included && (e4.add(i3.getBaseVariableName()), \"system\" === t2 && s2.has(i3) && e4.add(\"exports\"));\n" +
  "    const n2 = i2.get(this);\n" +
  "    if (n2)\n" +
  "      for (const t3 of n2)\n" +
  "        e4.add(t3);\n" +
  "  }\n" +
  "  contains(e4) {\n" +
  "    return this.variables.has(e4) || this.parent.contains(e4);\n" +
  "  }\n" +
  "  deconflict(e4, t2, s2) {\n" +
  "    const i2 = /* @__PURE__ */ new Set();\n" +
  "    if (this.addUsedOutsideNames(i2, e4, t2, s2), this.accessedDynamicImports)\n" +
  "      for (const e5 of this.accessedDynamicImports)\n" +
  "        e5.inlineNamespace && i2.add(e5.inlineNamespace.getBaseVariableName());\n" +
  "    for (const [e5, t3] of this.variables)\n" +
  "      (t3.included || t3.alwaysRendered) && t3.setRenderNames(null, Li(e5, i2, t3.forbiddenNames));\n" +
  "    for (const i3 of this.children)\n" +
  "      i3.deconflict(e4, t2, s2);\n" +
  "  }\n" +
  "  findLexicalBoundary() {\n" +
  "    return this.parent.findLexicalBoundary();\n" +
  "  }\n" +
  "  findVariable(e4) {\n" +
  "    const t2 = this.variables.get(e4) || this.accessedOutsideVariables.get(e4);\n" +
  "    if (t2)\n" +
  "      return t2;\n" +
  "    const s2 = this.parent.findVariable(e4);\n" +
  "    return this.accessedOutsideVariables.set(e4, s2), s2;\n" +
  "  }\n" +
  "}\n" +
  "class Bi extends Vi {\n" +
  "  constructor(e4, t2) {\n" +
  "    super(e4), this.parameters = [], this.hasRest = false, this.context = t2, this.hoistedBodyVarScope = new Vi(this);\n" +
  "  }\n" +
  "  addParameterDeclaration(e4) {\n" +
  "    const { name: t2 } = e4, s2 = new Ri(t2, e4, this.context), i2 = this.hoistedBodyVarScope.variables.get(t2);\n" +
  "    return i2 && (this.hoistedBodyVarScope.variables.set(t2, s2), s2.mergeDeclarations(i2)), this.variables.set(t2, s2), s2;\n" +
  "  }\n" +
  "  addParameterVariables(e4, t2) {\n" +
  "    this.parameters = e4;\n" +
  "    for (const t3 of e4)\n" +
  "      for (const e5 of t3)\n" +
  "        e5.alwaysRendered = true;\n" +
  "    this.hasRest = t2;\n" +
  "  }\n" +
  "  includeCallArguments(e4, t2) {\n" +
  "    let s2 = false, i2 = false;\n" +
  "    const n2 = this.hasRest && this.parameters[this.parameters.length - 1];\n" +
  "    for (const s3 of t2)\n" +
  "      if (s3 instanceof ti) {\n" +
  "        for (const s4 of t2)\n" +
  "          s4.include(e4, false);\n" +
  "        break;\n" +
  "      }\n" +
  "    for (let r2 = t2.length - 1; r2 >= 0; r2--) {\n" +
  "      const o2 = this.parameters[r2] || n2, a2 = t2[r2];\n" +
  "      if (o2)\n" +
  "        if (s2 = false, 0 === o2.length)\n" +
  "          i2 = true;\n" +
  "        else\n" +
  "          for (const e5 of o2)\n" +
  "            e5.included && (i2 = true), e5.calledFromTryStatement && (s2 = true);\n" +
  "      !i2 && a2.shouldBeIncluded(e4) && (i2 = true), i2 && a2.include(e4, s2);\n" +
  "    }\n" +
  "  }\n" +
  "}\n" +
  "class zi extends Bi {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.returnExpression = null, this.returnExpressions = [];\n" +
  "  }\n" +
  "  addReturnExpression(e4) {\n" +
  "    this.returnExpressions.push(e4);\n" +
  "  }\n" +
  "  getReturnExpression() {\n" +
  "    return null === this.returnExpression && this.updateReturnExpression(), this.returnExpression;\n" +
  "  }\n" +
  "  updateReturnExpression() {\n" +
  "    if (1 === this.returnExpressions.length)\n" +
  "      this.returnExpression = this.returnExpressions[0];\n" +
  "    else {\n" +
  "      this.returnExpression = ae;\n" +
  "      for (const e4 of this.returnExpressions)\n" +
  "        e4.deoptimizePath(Q);\n" +
  "    }\n" +
  "  }\n" +
  "}\n" +
  "function Fi(e4, t2) {\n" +
  "  if (\"MemberExpression\" === e4.type)\n" +
  "    return !e4.computed && Fi(e4.object, e4);\n" +
  "  if (\"Identifier\" === e4.type) {\n" +
  "    if (!t2)\n" +
  "      return true;\n" +
  "    switch (t2.type) {\n" +
  "      case \"MemberExpression\":\n" +
  "        return t2.computed || e4 === t2.object;\n" +
  "      case \"MethodDefinition\":\n" +
  "        return t2.computed;\n" +
  "      case \"PropertyDefinition\":\n" +
  "      case \"Property\":\n" +
  "        return t2.computed || e4 === t2.value;\n" +
  "      case \"ExportSpecifier\":\n" +
  "      case \"ImportSpecifier\":\n" +
  "        return e4 === t2.local;\n" +
  "      case \"LabeledStatement\":\n" +
  "      case \"BreakStatement\":\n" +
  "      case \"ContinueStatement\":\n" +
  "        return false;\n" +
  "      default:\n" +
  "        return true;\n" +
  "    }\n" +
  "  }\n" +
  "  return false;\n" +
  "}\n" +
  "const ji = Symbol(\"PureFunction\"), Ui = () => {\n" +
  "}, Gi = Symbol(\"Value Properties\"), Wi = () => re, qi = () => false, Hi = () => true, Ki = { deoptimizeArgumentsOnCall: Ui, getLiteralValue: Wi, hasEffectsWhenCalled: qi }, Yi = { deoptimizeArgumentsOnCall: Ui, getLiteralValue: Wi, hasEffectsWhenCalled: Hi }, Xi = { __proto__: null, [Gi]: Yi }, Qi = { __proto__: null, [Gi]: Ki }, Zi = { __proto__: null, [Gi]: { deoptimizeArgumentsOnCall: Ui, getLiteralValue: Wi, hasEffectsWhenCalled({ args: e4 }, t2) {\n" +
  "  const [s2, i2] = e4;\n" +
  "  return !(i2 instanceof oe) || i2.hasEffectsOnInteractionAtPath(Q, he, t2);\n" +
  "} } }, Ji = { __proto__: null, [Gi]: { deoptimizeArgumentsOnCall({ args: [, e4] }) {\n" +
  "  e4 == null ? void 0 : e4.deoptimizePath(Q);\n" +
  "}, getLiteralValue: Wi, hasEffectsWhenCalled: ({ args: e4 }, t2) => e4.length <= 1 || e4[1].hasEffectsOnInteractionAtPath(Z, ue, t2) } }, en = { __proto__: null, [Gi]: Yi, prototype: Xi }, tn = { __proto__: null, [Gi]: Ki, prototype: Xi }, sn = { __proto__: null, [Gi]: { deoptimizeArgumentsOnCall: Ui, getLiteralValue: Wi, hasEffectsWhenCalled: ({ args: e4 }) => e4.length > 1 && !(e4[1] instanceof Ii) }, prototype: Xi }, nn = { __proto__: null, [Gi]: Ki, from: Xi, of: Qi, prototype: Xi }, rn = { __proto__: null, [Gi]: Ki, supportedLocalesOf: tn }, on = { global: Xi, globalThis: Xi, self: Xi, window: Xi, __proto__: null, [Gi]: Yi, Array: { __proto__: null, [Gi]: Yi, from: Xi, isArray: Qi, of: Qi, prototype: Xi }, ArrayBuffer: { __proto__: null, [Gi]: Ki, isView: Qi, prototype: Xi }, Atomics: Xi, BigInt: en, BigInt64Array: en, BigUint64Array: en, Boolean: tn, constructor: en, DataView: tn, Date: { __proto__: null, [Gi]: Ki, now: Qi, parse: Qi, prototype: Xi, UTC: Qi }, decodeURI: Qi, decodeURIComponent: Qi, encodeURI: Qi, encodeURIComponent: Qi, Error: tn, escape: Qi, eval: Xi, EvalError: tn, Float32Array: nn, Float64Array: nn, Function: en, hasOwnProperty: Xi, Infinity: Xi, Int16Array: nn, Int32Array: nn, Int8Array: nn, isFinite: Qi, isNaN: Qi, isPrototypeOf: Xi, JSON: Xi, Map: sn, Math: { __proto__: null, [Gi]: Yi, abs: Qi, acos: Qi, acosh: Qi, asin: Qi, asinh: Qi, atan: Qi, atan2: Qi, atanh: Qi, cbrt: Qi, ceil: Qi, clz32: Qi, cos: Qi, cosh: Qi, exp: Qi, expm1: Qi, floor: Qi, fround: Qi, hypot: Qi, imul: Qi, log: Qi, log10: Qi, log1p: Qi, log2: Qi, max: Qi, min: Qi, pow: Qi, random: Qi, round: Qi, sign: Qi, sin: Qi, sinh: Qi, sqrt: Qi, tan: Qi, tanh: Qi, trunc: Qi }, NaN: Xi, Number: { __proto__: null, [Gi]: Ki, isFinite: Qi, isInteger: Qi, isNaN: Qi, isSafeInteger: Qi, parseFloat: Qi, parseInt: Qi, prototype: Xi }, Object: { __proto__: null, [Gi]: Ki, create: Qi, defineProperty: Ji, defineProperties: Ji, freeze: Ji, getOwnPropertyDescriptor: Qi, getOwnPropertyDescriptors: Qi, getOwnPropertyNames: Qi, getOwnPropertySymbols: Qi, getPrototypeOf: Qi, hasOwn: Qi, is: Qi, isExtensible: Qi, isFrozen: Qi, isSealed: Qi, keys: Qi, fromEntries: Xi, entries: Zi, values: Zi, prototype: Xi }, parseFloat: Qi, parseInt: Qi, Promise: { __proto__: null, [Gi]: Yi, all: Xi, allSettled: Xi, any: Xi, prototype: Xi, race: Xi, reject: Xi, resolve: Xi }, propertyIsEnumerable: Xi, Proxy: Xi, RangeError: tn, ReferenceError: tn, Reflect: Xi, RegExp: tn, Set: sn, SharedArrayBuffer: en, String: { __proto__: null, [Gi]: Ki, fromCharCode: Qi, fromCodePoint: Qi, prototype: Xi, raw: Qi }, Symbol: { __proto__: null, [Gi]: Ki, for: Qi, keyFor: Qi, prototype: Xi, toStringTag: { __proto__: null, [Gi]: { deoptimizeArgumentsOnCall: Ui, getLiteralValue: () => Y, hasEffectsWhenCalled: Hi } } }, SyntaxError: tn, toLocaleString: Xi, toString: Xi, TypeError: tn, Uint16Array: nn, Uint32Array: nn, Uint8Array: nn, Uint8ClampedArray: nn, unescape: Qi, URIError: tn, valueOf: Xi, WeakMap: sn, WeakSet: sn, clearInterval: en, clearTimeout: en, console: { __proto__: null, [Gi]: Yi, assert: en, clear: en, count: en, countReset: en, debug: en, dir: en, dirxml: en, error: en, exception: en, group: en, groupCollapsed: en, groupEnd: en, info: en, log: en, table: en, time: en, timeEnd: en, timeLog: en, trace: en, warn: en }, Intl: { __proto__: null, [Gi]: Yi, Collator: rn, DateTimeFormat: rn, DisplayNames: rn, ListFormat: rn, Locale: rn, NumberFormat: rn, PluralRules: rn, RelativeTimeFormat: rn, Segmenter: rn }, setInterval: en, setTimeout: en, TextDecoder: en, TextEncoder: en, URL: { __proto__: null, [Gi]: Yi, prototype: Xi, canParse: Qi }, URLSearchParams: en, AbortController: en, AbortSignal: en, addEventListener: Xi, alert: Xi, AnalyserNode: en, Animation: en, AnimationEvent: en, applicationCache: Xi, ApplicationCache: en, ApplicationCacheErrorEvent: en, atob: Xi, Attr: en, Audio: en, AudioBuffer: en, AudioBufferSourceNode: en, AudioContext: en, AudioDestinationNode: en, AudioListener: en, AudioNode: en, AudioParam: en, AudioProcessingEvent: en, AudioScheduledSourceNode: en, AudioWorkletNode: en, BarProp: en, BaseAudioContext: en, BatteryManager: en, BeforeUnloadEvent: en, BiquadFilterNode: en, Blob: en, BlobEvent: en, blur: Xi, BroadcastChannel: en, btoa: Xi, ByteLengthQueuingStrategy: en, Cache: en, caches: Xi, CacheStorage: en, cancelAnimationFrame: Xi, cancelIdleCallback: Xi, CanvasCaptureMediaStreamTrack: en, CanvasGradient: en, CanvasPattern: en, CanvasRenderingContext2D: en, ChannelMergerNode: en, ChannelSplitterNode: en, CharacterData: en, clientInformation: Xi, ClipboardEvent: en, close: Xi, closed: Xi, CloseEvent: en, Comment: en, CompositionEvent: en, confirm: Xi, ConstantSourceNode: en, ConvolverNode: en, CountQueuingStrategy: en, createImageBitmap: Xi, Credential: en, CredentialsContainer: en, crypto: Xi, Crypto: en, CryptoKey: en, CSS: en, CSSConditionRule: en, CSSFontFaceRule: en, CSSGroupingRule: en, CSSImportRule: en, CSSKeyframeRule: en, CSSKeyframesRule: en, CSSMediaRule: en, CSSNamespaceRule: en, CSSPageRule: en, CSSRule: en, CSSRuleList: en, CSSStyleDeclaration: en, CSSStyleRule: en, CSSStyleSheet: en, CSSSupportsRule: en, CustomElementRegistry: en, customElements: Xi, CustomEvent: { __proto__: null, [Gi]: { deoptimizeArgumentsOnCall({ args: e4 }) {\n" +
  "  var _a2;\n" +
  "  (_a2 = e4[2]) == null ? void 0 : _a2.deoptimizePath([\"detail\"]);\n" +
  "}, getLiteralValue: Wi, hasEffectsWhenCalled: qi }, prototype: Xi }, DataTransfer: en, DataTransferItem: en, DataTransferItemList: en, defaultstatus: Xi, defaultStatus: Xi, DelayNode: en, DeviceMotionEvent: en, DeviceOrientationEvent: en, devicePixelRatio: Xi, dispatchEvent: Xi, document: Xi, Document: en, DocumentFragment: en, DocumentType: en, DOMError: en, DOMException: en, DOMImplementation: en, DOMMatrix: en, DOMMatrixReadOnly: en, DOMParser: en, DOMPoint: en, DOMPointReadOnly: en, DOMQuad: en, DOMRect: en, DOMRectReadOnly: en, DOMStringList: en, DOMStringMap: en, DOMTokenList: en, DragEvent: en, DynamicsCompressorNode: en, Element: en, ErrorEvent: en, Event: en, EventSource: en, EventTarget: en, external: Xi, fetch: Xi, File: en, FileList: en, FileReader: en, find: Xi, focus: Xi, FocusEvent: en, FontFace: en, FontFaceSetLoadEvent: en, FormData: en, frames: Xi, GainNode: en, Gamepad: en, GamepadButton: en, GamepadEvent: en, getComputedStyle: Xi, getSelection: Xi, HashChangeEvent: en, Headers: en, history: Xi, History: en, HTMLAllCollection: en, HTMLAnchorElement: en, HTMLAreaElement: en, HTMLAudioElement: en, HTMLBaseElement: en, HTMLBodyElement: en, HTMLBRElement: en, HTMLButtonElement: en, HTMLCanvasElement: en, HTMLCollection: en, HTMLContentElement: en, HTMLDataElement: en, HTMLDataListElement: en, HTMLDetailsElement: en, HTMLDialogElement: en, HTMLDirectoryElement: en, HTMLDivElement: en, HTMLDListElement: en, HTMLDocument: en, HTMLElement: en, HTMLEmbedElement: en, HTMLFieldSetElement: en, HTMLFontElement: en, HTMLFormControlsCollection: en, HTMLFormElement: en, HTMLFrameElement: en, HTMLFrameSetElement: en, HTMLHeadElement: en, HTMLHeadingElement: en, HTMLHRElement: en, HTMLHtmlElement: en, HTMLIFrameElement: en, HTMLImageElement: en, HTMLInputElement: en, HTMLLabelElement: en, HTMLLegendElement: en, HTMLLIElement: en, HTMLLinkElement: en, HTMLMapElement: en, HTMLMarqueeElement: en, HTMLMediaElement: en, HTMLMenuElement: en, HTMLMetaElement: en, HTMLMeterElement: en, HTMLModElement: en, HTMLObjectElement: en, HTMLOListElement: en, HTMLOptGroupElement: en, HTMLOptionElement: en, HTMLOptionsCollection: en, HTMLOutputElement: en, HTMLParagraphElement: en, HTMLParamElement: en, HTMLPictureElement: en, HTMLPreElement: en, HTMLProgressElement: en, HTMLQuoteElement: en, HTMLScriptElement: en, HTMLSelectElement: en, HTMLShadowElement: en, HTMLSlotElement: en, HTMLSourceElement: en, HTMLSpanElement: en, HTMLStyleElement: en, HTMLTableCaptionElement: en, HTMLTableCellElement: en, HTMLTableColElement: en, HTMLTableElement: en, HTMLTableRowElement: en, HTMLTableSectionElement: en, HTMLTemplateElement: en, HTMLTextAreaElement: en, HTMLTimeElement: en, HTMLTitleElement: en, HTMLTrackElement: en, HTMLUListElement: en, HTMLUnknownElement: en, HTMLVideoElement: en, IDBCursor: en, IDBCursorWithValue: en, IDBDatabase: en, IDBFactory: en, IDBIndex: en, IDBKeyRange: en, IDBObjectStore: en, IDBOpenDBRequest: en, IDBRequest: en, IDBTransaction: en, IDBVersionChangeEvent: en, IdleDeadline: en, IIRFilterNode: en, Image: en, ImageBitmap: en, ImageBitmapRenderingContext: en, ImageCapture: en, ImageData: en, indexedDB: Xi, innerHeight: Xi, innerWidth: Xi, InputEvent: en, IntersectionObserver: en, IntersectionObserverEntry: en, isSecureContext: Xi, KeyboardEvent: en, KeyframeEffect: en, length: Xi, localStorage: Xi, location: Xi, Location: en, locationbar: Xi, matchMedia: Xi, MediaDeviceInfo: en, MediaDevices: en, MediaElementAudioSourceNode: en, MediaEncryptedEvent: en, MediaError: en, MediaKeyMessageEvent: en, MediaKeySession: en, MediaKeyStatusMap: en, MediaKeySystemAccess: en, MediaList: en, MediaQueryList: en, MediaQueryListEvent: en, MediaRecorder: en, MediaSettingsRange: en, MediaSource: en, MediaStream: en, MediaStreamAudioDestinationNode: en, MediaStreamAudioSourceNode: en, MediaStreamEvent: en, MediaStreamTrack: en, MediaStreamTrackEvent: en, menubar: Xi, MessageChannel: en, MessageEvent: en, MessagePort: en, MIDIAccess: en, MIDIConnectionEvent: en, MIDIInput: en, MIDIInputMap: en, MIDIMessageEvent: en, MIDIOutput: en, MIDIOutputMap: en, MIDIPort: en, MimeType: en, MimeTypeArray: en, MouseEvent: en, moveBy: Xi, moveTo: Xi, MutationEvent: en, MutationObserver: en, MutationRecord: en, name: Xi, NamedNodeMap: en, NavigationPreloadManager: en, navigator: Xi, Navigator: en, NetworkInformation: en, Node: en, NodeFilter: Xi, NodeIterator: en, NodeList: en, Notification: en, OfflineAudioCompletionEvent: en, OfflineAudioContext: en, offscreenBuffering: Xi, OffscreenCanvas: en, open: Xi, openDatabase: Xi, Option: en, origin: Xi, OscillatorNode: en, outerHeight: Xi, outerWidth: Xi, PageTransitionEvent: en, pageXOffset: Xi, pageYOffset: Xi, PannerNode: en, parent: Xi, Path2D: en, PaymentAddress: en, PaymentRequest: en, PaymentRequestUpdateEvent: en, PaymentResponse: en, performance: Xi, Performance: en, PerformanceEntry: en, PerformanceLongTaskTiming: en, PerformanceMark: en, PerformanceMeasure: en, PerformanceNavigation: en, PerformanceNavigationTiming: en, PerformanceObserver: en, PerformanceObserverEntryList: en, PerformancePaintTiming: en, PerformanceResourceTiming: en, PerformanceTiming: en, PeriodicWave: en, Permissions: en, PermissionStatus: en, personalbar: Xi, PhotoCapabilities: en, Plugin: en, PluginArray: en, PointerEvent: en, PopStateEvent: en, postMessage: Xi, Presentation: en, PresentationAvailability: en, PresentationConnection: en, PresentationConnectionAvailableEvent: en, PresentationConnectionCloseEvent: en, PresentationConnectionList: en, PresentationReceiver: en, PresentationRequest: en, print: Xi, ProcessingInstruction: en, ProgressEvent: en, PromiseRejectionEvent: en, prompt: Xi, PushManager: en, PushSubscription: en, PushSubscriptionOptions: en, queueMicrotask: Xi, RadioNodeList: en, Range: en, ReadableStream: en, RemotePlayback: en, removeEventListener: Xi, Request: en, requestAnimationFrame: Xi, requestIdleCallback: Xi, resizeBy: Xi, ResizeObserver: en, ResizeObserverEntry: en, resizeTo: Xi, Response: en, RTCCertificate: en, RTCDataChannel: en, RTCDataChannelEvent: en, RTCDtlsTransport: en, RTCIceCandidate: en, RTCIceTransport: en, RTCPeerConnection: en, RTCPeerConnectionIceEvent: en, RTCRtpReceiver: en, RTCRtpSender: en, RTCSctpTransport: en, RTCSessionDescription: en, RTCStatsReport: en, RTCTrackEvent: en, screen: Xi, Screen: en, screenLeft: Xi, ScreenOrientation: en, screenTop: Xi, screenX: Xi, screenY: Xi, ScriptProcessorNode: en, scroll: Xi, scrollbars: Xi, scrollBy: Xi, scrollTo: Xi, scrollX: Xi, scrollY: Xi, SecurityPolicyViolationEvent: en, Selection: en, ServiceWorker: en, ServiceWorkerContainer: en, ServiceWorkerRegistration: en, sessionStorage: Xi, ShadowRoot: en, SharedWorker: en, SourceBuffer: en, SourceBufferList: en, speechSynthesis: Xi, SpeechSynthesisEvent: en, SpeechSynthesisUtterance: en, StaticRange: en, status: Xi, statusbar: Xi, StereoPannerNode: en, stop: Xi, Storage: en, StorageEvent: en, StorageManager: en, styleMedia: Xi, StyleSheet: en, StyleSheetList: en, SubtleCrypto: en, SVGAElement: en, SVGAngle: en, SVGAnimatedAngle: en, SVGAnimatedBoolean: en, SVGAnimatedEnumeration: en, SVGAnimatedInteger: en, SVGAnimatedLength: en, SVGAnimatedLengthList: en, SVGAnimatedNumber: en, SVGAnimatedNumberList: en, SVGAnimatedPreserveAspectRatio: en, SVGAnimatedRect: en, SVGAnimatedString: en, SVGAnimatedTransformList: en, SVGAnimateElement: en, SVGAnimateMotionElement: en, SVGAnimateTransformElement: en, SVGAnimationElement: en, SVGCircleElement: en, SVGClipPathElement: en, SVGComponentTransferFunctionElement: en, SVGDefsElement: en, SVGDescElement: en, SVGDiscardElement: en, SVGElement: en, SVGEllipseElement: en, SVGFEBlendElement: en, SVGFEColorMatrixElement: en, SVGFEComponentTransferElement: en, SVGFECompositeElement: en, SVGFEConvolveMatrixElement: en, SVGFEDiffuseLightingElement: en, SVGFEDisplacementMapElement: en, SVGFEDistantLightElement: en, SVGFEDropShadowElement: en, SVGFEFloodElement: en, SVGFEFuncAElement: en, SVGFEFuncBElement: en, SVGFEFuncGElement: en, SVGFEFuncRElement: en, SVGFEGaussianBlurElement: en, SVGFEImageElement: en, SVGFEMergeElement: en, SVGFEMergeNodeElement: en, SVGFEMorphologyElement: en, SVGFEOffsetElement: en, SVGFEPointLightElement: en, SVGFESpecularLightingElement: en, SVGFESpotLightElement: en, SVGFETileElement: en, SVGFETurbulenceElement: en, SVGFilterElement: en, SVGForeignObjectElement: en, SVGGElement: en, SVGGeometryElement: en, SVGGradientElement: en, SVGGraphicsElement: en, SVGImageElement: en, SVGLength: en, SVGLengthList: en, SVGLinearGradientElement: en, SVGLineElement: en, SVGMarkerElement: en, SVGMaskElement: en, SVGMatrix: en, SVGMetadataElement: en, SVGMPathElement: en, SVGNumber: en, SVGNumberList: en, SVGPathElement: en, SVGPatternElement: en, SVGPoint: en, SVGPointList: en, SVGPolygonElement: en, SVGPolylineElement: en, SVGPreserveAspectRatio: en, SVGRadialGradientElement: en, SVGRect: en, SVGRectElement: en, SVGScriptElement: en, SVGSetElement: en, SVGStopElement: en, SVGStringList: en, SVGStyleElement: en, SVGSVGElement: en, SVGSwitchElement: en, SVGSymbolElement: en, SVGTextContentElement: en, SVGTextElement: en, SVGTextPathElement: en, SVGTextPositioningElement: en, SVGTitleElement: en, SVGTransform: en, SVGTransformList: en, SVGTSpanElement: en, SVGUnitTypes: en, SVGUseElement: en, SVGViewElement: en, TaskAttributionTiming: en, Text: en, TextEvent: en, TextMetrics: en, TextTrack: en, TextTrackCue: en, TextTrackCueList: en, TextTrackList: en, TimeRanges: en, toolbar: Xi, top: Xi, Touch: en, TouchEvent: en, TouchList: en, TrackEvent: en, TransitionEvent: en, TreeWalker: en, UIEvent: en, ValidityState: en, visualViewport: Xi, VisualViewport: en, VTTCue: en, WaveShaperNode: en, WebAssembly: Xi, WebGL2RenderingContext: en, WebGLActiveInfo: en, WebGLBuffer: en, WebGLContextEvent: en, WebGLFramebuffer: en, WebGLProgram: en, WebGLQuery: en, WebGLRenderbuffer: en, WebGLRenderingContext: en, WebGLSampler: en, WebGLShader: en, WebGLShaderPrecisionFormat: en, WebGLSync: en, WebGLTexture: en, WebGLTransformFeedback: en, WebGLUniformLocation: en, WebGLVertexArrayObject: en, WebSocket: en, WheelEvent: en, Window: en, Worker: en, WritableStream: en, XMLDocument: en, XMLHttpRequest: en, XMLHttpRequestEventTarget: en, XMLHttpRequestUpload: en, XMLSerializer: en, XPathEvaluator: en, XPathExpression: en, XPathResult: en, XSLTProcessor: en };\n" +
  "for (const e4 of [\"window\", \"global\", \"self\", \"globalThis\"])\n" +
  "  on[e4] = on;\n" +
  "function an(e4) {\n" +
  "  let t2 = on;\n" +
  "  for (const s2 of e4) {\n" +
  "    if (\"string\" != typeof s2)\n" +
  "      return null;\n" +
  "    if (t2 = t2[s2], !t2)\n" +
  "      return null;\n" +
  "  }\n" +
  "  return t2[Gi];\n" +
  "}\n" +
  "class ln extends pe {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.isReassigned = true;\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    switch (e4.type) {\n" +
  "      case 0:\n" +
  "      case 1:\n" +
  "        return void (an([this.name, ...t2].slice(0, -1)) || super.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2));\n" +
  "      case 2: {\n" +
  "        const i2 = an([this.name, ...t2]);\n" +
  "        return void (i2 ? i2.deoptimizeArgumentsOnCall(e4) : super.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2));\n" +
  "      }\n" +
  "    }\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    const i2 = an([this.name, ...e4]);\n" +
  "    return i2 ? i2.getLiteralValue() : ne;\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    switch (t2.type) {\n" +
  "      case 0:\n" +
  "        return 0 === e4.length ? \"undefined\" !== this.name && !an([this.name]) : !an([this.name, ...e4].slice(0, -1));\n" +
  "      case 1:\n" +
  "        return true;\n" +
  "      case 2: {\n" +
  "        const i2 = an([this.name, ...e4]);\n" +
  "        return !i2 || i2.hasEffectsWhenCalled(t2, s2);\n" +
  "      }\n" +
  "    }\n" +
  "  }\n" +
  "}\n" +
  "const cn = { __proto__: null, class: true, const: true, let: true, var: true };\n" +
  "class hn extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.variable = null, this.isTDZAccess = null;\n" +
  "  }\n" +
  "  addExportedVariables(e4, t2) {\n" +
  "    t2.has(this.variable) && e4.push(this.variable);\n" +
  "  }\n" +
  "  bind() {\n" +
  "    !this.variable && Fi(this, this.parent) && (this.variable = this.scope.findVariable(this.name), this.variable.addReference(this));\n" +
  "  }\n" +
  "  declare(e4, t2) {\n" +
  "    let s2;\n" +
  "    const { treeshake: i2 } = this.context.options;\n" +
  "    switch (e4) {\n" +
  "      case \"var\":\n" +
  "        s2 = this.scope.addDeclaration(this, this.context, t2, true), i2 && i2.correctVarValueBeforeDeclaration && s2.markInitializersForDeoptimization();\n" +
  "        break;\n" +
  "      case \"function\":\n" +
  "      case \"let\":\n" +
  "      case \"const\":\n" +
  "      case \"class\":\n" +
  "        s2 = this.scope.addDeclaration(this, this.context, t2, false);\n" +
  "        break;\n" +
  "      case \"parameter\":\n" +
  "        s2 = this.scope.addParameterDeclaration(this);\n" +
  "        break;\n" +
  "      default:\n" +
  "        throw new Error(`Internal Error: Unexpected identifier kind \u{24}{e4}.`);\n" +
  "    }\n" +
  "    return s2.kind = e4, [this.variable = s2];\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    this.variable.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    var _a2;\n" +
  "    0 !== e4.length || this.scope.contains(this.name) || this.disallowImportReassignment(), (_a2 = this.variable) == null ? void 0 : _a2.deoptimizePath(e4);\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    return this.getVariableRespectingTDZ().getLiteralValueAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    const [n2, r2] = this.getVariableRespectingTDZ().getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2);\n" +
  "    return [n2, r2 || this.isPureFunction(e4)];\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    return this.deoptimized || this.applyDeoptimizations(), !(!this.isPossibleTDZ() || \"var\" === this.variable.kind) || this.context.options.treeshake.unknownGlobalSideEffects && this.variable instanceof ln && !this.isPureFunction(X) && this.variable.hasEffectsOnInteractionAtPath(X, he, e4);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    switch (t2.type) {\n" +
  "      case 0:\n" +
  "        return null !== this.variable && !this.isPureFunction(e4) && this.getVariableRespectingTDZ().hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "      case 1:\n" +
  "        return (e4.length > 0 ? this.getVariableRespectingTDZ() : this.variable).hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "      case 2:\n" +
  "        return !this.isPureFunction(e4) && this.getVariableRespectingTDZ().hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "    }\n" +
  "  }\n" +
  "  include() {\n" +
  "    this.deoptimized || this.applyDeoptimizations(), this.included || (this.included = true, null !== this.variable && this.context.includeVariableInModule(this.variable));\n" +
  "  }\n" +
  "  includeCallArguments(e4, t2) {\n" +
  "    this.variable.includeCallArguments(e4, t2);\n" +
  "  }\n" +
  "  isPossibleTDZ() {\n" +
  "    if (null !== this.isTDZAccess)\n" +
  "      return this.isTDZAccess;\n" +
  "    if (!(this.variable instanceof Pi && this.variable.kind && this.variable.kind in cn && this.variable.module === this.context.module))\n" +
  "      return this.isTDZAccess = false;\n" +
  "    let e4;\n" +
  "    return this.variable.declarations && 1 === this.variable.declarations.length && (e4 = this.variable.declarations[0]) && this.start < e4.start && un(this) === un(e4) ? this.isTDZAccess = true : this.variable.initReached ? this.isTDZAccess = false : this.isTDZAccess = true;\n" +
  "  }\n" +
  "  markDeclarationReached() {\n" +
  "    this.variable.initReached = true;\n" +
  "  }\n" +
  "  render(e4, { snippets: { getPropertyAccess: t2 }, useOriginalName: s2 }, { renderedParentType: i2, isCalleeOfRenderedParent: n2, isShorthandProperty: r2 } = me) {\n" +
  "    if (this.variable) {\n" +
  "      const o2 = this.variable.getName(t2, s2);\n" +
  "      o2 !== this.name && (e4.overwrite(this.start, this.end, o2, { contentOnly: true, storeName: true }), r2 && e4.prependRight(this.start, `\u{24}{this.name}: `)), \"eval\" === o2 && i2 === Ps && n2 && e4.appendRight(this.start, \"0, \");\n" +
  "    }\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true, this.variable instanceof Pi && (this.variable.consolidateInitializers(), this.context.requestTreeshakingPass());\n" +
  "  }\n" +
  "  disallowImportReassignment() {\n" +
  "    return this.context.error(Vt(this.name, this.context.module.id), this.start);\n" +
  "  }\n" +
  "  getVariableRespectingTDZ() {\n" +
  "    return this.isPossibleTDZ() ? ae : this.variable;\n" +
  "  }\n" +
  "  isPureFunction(e4) {\n" +
  "    let t2 = this.context.manualPureFunctions[this.name];\n" +
  "    for (const s2 of e4) {\n" +
  "      if (!t2)\n" +
  "        return false;\n" +
  "      if (t2[ji])\n" +
  "        return true;\n" +
  "      t2 = t2[s2];\n" +
  "    }\n" +
  "    return t2 == null ? void 0 : t2[ji];\n" +
  "  }\n" +
  "}\n" +
  "function un(e4) {\n" +
  "  for (; e4 && !/^Program|Function/.test(e4.type); )\n" +
  "    e4 = e4.parent;\n" +
  "  return e4;\n" +
  "}\n" +
  "function dn(e4, t2, s2, i2) {\n" +
  "  if (t2.remove(s2, i2), e4.annotations)\n" +
  "    for (const i3 of e4.annotations) {\n" +
  "      if (!(i3.start < s2))\n" +
  "        return;\n" +
  "      t2.remove(i3.start, i3.end);\n" +
  "    }\n" +
  "}\n" +
  "function pn(e4, t2) {\n" +
  "  if (e4.annotations || e4.parent.type !== Rs || (e4 = e4.parent), e4.annotations)\n" +
  "    for (const s2 of e4.annotations)\n" +
  "      t2.remove(s2.start, s2.end);\n" +
  "}\n" +
  "const fn = { isNoStatement: true };\n" +
  "function mn(e4, t2, s2 = 0) {\n" +
  "  let i2, n2;\n" +
  "  for (i2 = e4.indexOf(t2, s2); ; ) {\n" +
  "    if (-1 === (s2 = e4.indexOf(\"/\", s2)) || s2 >= i2)\n" +
  "      return i2;\n" +
  "    n2 = e4.charCodeAt(++s2), ++s2, (s2 = 47 === n2 ? e4.indexOf(\"\\n\", s2) + 1 : e4.indexOf(\"*/\", s2) + 2) > i2 && (i2 = e4.indexOf(t2, s2));\n" +
  "  }\n" +
  "}\n" +
  "const gn = /\\S/g;\n" +
  "function yn(e4, t2) {\n" +
  "  gn.lastIndex = t2;\n" +
  "  return gn.exec(e4).index;\n" +
  "}\n" +
  "function xn(e4) {\n" +
  "  let t2, s2, i2 = 0;\n" +
  "  for (t2 = e4.indexOf(\"\\n\", i2); ; ) {\n" +
  "    if (i2 = e4.indexOf(\"/\", i2), -1 === i2 || i2 > t2)\n" +
  "      return [t2, t2 + 1];\n" +
  "    if (s2 = e4.charCodeAt(i2 + 1), 47 === s2)\n" +
  "      return [i2, t2 + 1];\n" +
  "    i2 = e4.indexOf(\"*/\", i2 + 3) + 2, i2 > t2 && (t2 = e4.indexOf(\"\\n\", i2));\n" +
  "  }\n" +
  "}\n" +
  "function En(e4, t2, s2, i2, n2) {\n" +
  "  let r2, o2, a2, l2, c2 = e4[0], h2 = !c2.included || c2.needsBoundaries;\n" +
  "  h2 && (l2 = s2 + xn(t2.original.slice(s2, c2.start))[1]);\n" +
  "  for (let s3 = 1; s3 <= e4.length; s3++)\n" +
  "    r2 = c2, o2 = l2, a2 = h2, c2 = e4[s3], h2 = void 0 !== c2 && (!c2.included || c2.needsBoundaries), a2 || h2 ? (l2 = r2.end + xn(t2.original.slice(r2.end, void 0 === c2 ? i2 : c2.start))[1], r2.included ? a2 ? r2.render(t2, n2, { end: l2, start: o2 }) : r2.render(t2, n2) : dn(r2, t2, o2, l2)) : r2.render(t2, n2);\n" +
  "}\n" +
  "function bn(e4, t2, s2, i2) {\n" +
  "  const n2 = [];\n" +
  "  let r2, o2, a2, l2, c2 = s2 - 1;\n" +
  "  for (const i3 of e4) {\n" +
  "    for (void 0 !== r2 && (c2 = r2.end + mn(t2.original.slice(r2.end, i3.start), \",\")), o2 = a2 = c2 + 1 + xn(t2.original.slice(c2 + 1, i3.start))[1]; l2 = t2.original.charCodeAt(o2), 32 === l2 || 9 === l2 || 10 === l2 || 13 === l2; )\n" +
  "      o2++;\n" +
  "    void 0 !== r2 && n2.push({ contentEnd: a2, end: o2, node: r2, separator: c2, start: s2 }), r2 = i3, s2 = o2;\n" +
  "  }\n" +
  "  return n2.push({ contentEnd: i2, end: i2, node: r2, separator: null, start: s2 }), n2;\n" +
  "}\n" +
  "function vn(e4, t2, s2) {\n" +
  "  for (; ; ) {\n" +
  "    const [i2, n2] = xn(e4.original.slice(t2, s2));\n" +
  "    if (-1 === i2)\n" +
  "      break;\n" +
  "    e4.remove(t2 + i2, t2 += n2);\n" +
  "  }\n" +
  "}\n" +
  "class Sn extends Vi {\n" +
  "  addDeclaration(e4, t2, s2, i2) {\n" +
  "    if (i2) {\n" +
  "      const n2 = this.parent.addDeclaration(e4, t2, s2, i2);\n" +
  "      return n2.markInitializersForDeoptimization(), n2;\n" +
  "    }\n" +
  "    return super.addDeclaration(e4, t2, s2, false);\n" +
  "  }\n" +
  "}\n" +
  "class An extends ei {\n" +
  "  initialise() {\n" +
  "    var e4, t2;\n" +
  "    this.directive && \"use strict\" !== this.directive && this.parent.type === Ts && this.context.log(Ae, (e4 = this.directive, { code: \"MODULE_LEVEL_DIRECTIVE\", id: t2 = this.context.module.id, message: `Module level directives cause errors when bundled, \"\u{24}{e4}\" in \"\u{24}{V(t2)}\" was ignored.` }), this.start);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    super.render(e4, t2), this.included && this.insertSemicolon(e4);\n" +
  "  }\n" +
  "  shouldBeIncluded(e4) {\n" +
  "    return this.directive && \"use strict\" !== this.directive ? this.parent.type !== Ts : super.shouldBeIncluded(e4);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "}\n" +
  "class kn extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.directlyIncluded = false;\n" +
  "  }\n" +
  "  addImplicitReturnExpressionToScope() {\n" +
  "    const e4 = this.body[this.body.length - 1];\n" +
  "    e4 && \"ReturnStatement\" === e4.type || this.scope.addReturnExpression(ae);\n" +
  "  }\n" +
  "  createScope(e4) {\n" +
  "    this.scope = this.parent.preventChildBlockScope ? e4 : new Sn(e4);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    if (this.deoptimizeBody)\n" +
  "      return true;\n" +
  "    for (const t2 of this.body) {\n" +
  "      if (e4.brokenFlow)\n" +
  "        break;\n" +
  "      if (t2.hasEffects(e4))\n" +
  "        return true;\n" +
  "    }\n" +
  "    return false;\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    if (!this.deoptimizeBody || !this.directlyIncluded) {\n" +
  "      this.included = true, this.directlyIncluded = true, this.deoptimizeBody && (t2 = true);\n" +
  "      for (const s2 of this.body)\n" +
  "        (t2 || s2.shouldBeIncluded(e4)) && s2.include(e4, t2);\n" +
  "    }\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    const e4 = this.body[0];\n" +
  "    this.deoptimizeBody = e4 instanceof An && \"use asm\" === e4.directive;\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    this.body.length > 0 ? En(this.body, e4, this.start + 1, this.end - 1, t2) : super.render(e4, t2);\n" +
  "  }\n" +
  "}\n" +
  "class In extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.declarationInit = null;\n" +
  "  }\n" +
  "  addExportedVariables(e4, t2) {\n" +
  "    this.argument.addExportedVariables(e4, t2);\n" +
  "  }\n" +
  "  declare(e4, t2) {\n" +
  "    return this.declarationInit = t2, this.argument.declare(e4, ae);\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    0 === e4.length && this.argument.deoptimizePath(X);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return e4.length > 0 || this.argument.hasEffectsOnInteractionAtPath(X, t2, s2);\n" +
  "  }\n" +
  "  markDeclarationReached() {\n" +
  "    this.argument.markDeclarationReached();\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true, null !== this.declarationInit && (this.declarationInit.deoptimizePath([q, q]), this.context.requestTreeshakingPass());\n" +
  "  }\n" +
  "}\n" +
  "class wn extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.objectEntity = null, this.deoptimizedReturn = false;\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    if (2 === e4.type) {\n" +
  "      const { parameters: t3 } = this.scope, { args: s3 } = e4;\n" +
  "      let i2 = false;\n" +
  "      for (let e5 = 0; e5 < s3.length - 1; e5++) {\n" +
  "        const n2 = this.params[e5], r2 = s3[e5 + 1];\n" +
  "        i2 || n2 instanceof In ? (i2 = true, r2.deoptimizePath(Q)) : n2 instanceof hn ? (t3[e5][0].addEntityToBeDeoptimized(r2), this.addArgumentToBeDeoptimized(r2)) : n2 ? r2.deoptimizePath(Q) : this.addArgumentToBeDeoptimized(r2);\n" +
  "      }\n" +
  "    } else\n" +
  "      this.getObjectEntity().deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    if (this.getObjectEntity().deoptimizePath(e4), 1 === e4.length && e4[0] === q) {\n" +
  "      this.scope.getReturnExpression().deoptimizePath(Q);\n" +
  "      for (const e5 of this.scope.parameters)\n" +
  "        for (const t2 of e5)\n" +
  "          t2.deoptimizePath(Q);\n" +
  "    }\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    return this.getObjectEntity().getLiteralValueAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    return e4.length > 0 ? this.getObjectEntity().getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) : this.async ? (this.deoptimizedReturn || (this.deoptimizedReturn = true, this.scope.getReturnExpression().deoptimizePath(Q), this.context.requestTreeshakingPass()), le) : [this.scope.getReturnExpression(), false];\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    if (e4.length > 0 || 2 !== t2.type)\n" +
  "      return this.getObjectEntity().hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "    if (this.annotationNoSideEffects)\n" +
  "      return false;\n" +
  "    if (this.async) {\n" +
  "      const { propertyReadSideEffects: e5 } = this.context.options.treeshake, t3 = this.scope.getReturnExpression();\n" +
  "      if (t3.hasEffectsOnInteractionAtPath([\"then\"], de, s2) || e5 && (\"always\" === e5 || t3.hasEffectsOnInteractionAtPath([\"then\"], he, s2)))\n" +
  "        return true;\n" +
  "    }\n" +
  "    for (const e5 of this.params)\n" +
  "      if (e5.hasEffects(s2))\n" +
  "        return true;\n" +
  "    return false;\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.deoptimized || this.applyDeoptimizations(), this.included = true;\n" +
  "    const { brokenFlow: s2 } = e4;\n" +
  "    e4.brokenFlow = false, this.body.include(e4, t2), e4.brokenFlow = s2;\n" +
  "  }\n" +
  "  includeCallArguments(e4, t2) {\n" +
  "    this.scope.includeCallArguments(e4, t2);\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.scope.addParameterVariables(this.params.map((e4) => e4.declare(\"parameter\", ae)), this.params[this.params.length - 1] instanceof In), this.body instanceof kn ? this.body.addImplicitReturnExpressionToScope() : this.scope.addReturnExpression(this.body);\n" +
  "  }\n" +
  "  parseNode(e4) {\n" +
  "    e4.body.type === ws && (this.body = new kn(e4.body, this, this.scope.hoistedBodyVarScope)), super.parseNode(e4);\n" +
  "  }\n" +
  "  addArgumentToBeDeoptimized(e4) {\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "}\n" +
  "wn.prototype.preventChildBlockScope = true;\n" +
  "class Pn extends wn {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.objectEntity = null;\n" +
  "  }\n" +
  "  createScope(e4) {\n" +
  "    this.scope = new zi(e4, this.context);\n" +
  "  }\n" +
  "  hasEffects() {\n" +
  "    return this.deoptimized || this.applyDeoptimizations(), false;\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    if (super.hasEffectsOnInteractionAtPath(e4, t2, s2))\n" +
  "      return true;\n" +
  "    if (this.annotationNoSideEffects)\n" +
  "      return false;\n" +
  "    if (2 === t2.type) {\n" +
  "      const { ignore: e5, brokenFlow: t3 } = s2;\n" +
  "      if (s2.ignore = { breaks: false, continues: false, labels: /* @__PURE__ */ new Set(), returnYield: true, this: false }, this.body.hasEffects(s2))\n" +
  "        return true;\n" +
  "      s2.ignore = e5, s2.brokenFlow = t3;\n" +
  "    }\n" +
  "    return false;\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    super.include(e4, t2);\n" +
  "    for (const s2 of this.params)\n" +
  "      s2 instanceof hn || s2.include(e4, t2);\n" +
  "  }\n" +
  "  getObjectEntity() {\n" +
  "    return null !== this.objectEntity ? this.objectEntity : this.objectEntity = new li([], ui);\n" +
  "  }\n" +
  "}\n" +
  "function Cn(e4, { exportNamesByVariable: t2, snippets: { _: s2, getObject: i2, getPropertyAccess: n2 } }, r2 = \"\") {\n" +
  "  if (1 === e4.length && 1 === t2.get(e4[0]).length) {\n" +
  "    const i3 = e4[0];\n" +
  "    return `exports('\u{24}{t2.get(i3)}',\u{24}{s2}\u{24}{i3.getName(n2)}\u{24}{r2})`;\n" +
  "  }\n" +
  "  {\n" +
  "    const s3 = [];\n" +
  "    for (const i3 of e4)\n" +
  "      for (const e5 of t2.get(i3))\n" +
  "        s3.push([e5, i3.getName(n2) + r2]);\n" +
  "    return `exports(\u{24}{i2(s3, { lineBreakIndent: null })})`;\n" +
  "  }\n" +
  "}\n" +
  "function \u{24}n(e4, t2, s2, i2, { exportNamesByVariable: n2, snippets: { _: r2 } }) {\n" +
  "  i2.prependRight(t2, `exports('\u{24}{n2.get(e4)}',\u{24}{r2}`), i2.appendLeft(s2, \")\");\n" +
  "}\n" +
  "function Nn(e4, t2, s2, i2, n2, r2) {\n" +
  "  const { _: o2, getPropertyAccess: a2 } = r2.snippets;\n" +
  "  n2.appendLeft(s2, `,\u{24}{o2}\u{24}{Cn([e4], r2)},\u{24}{o2}\u{24}{e4.getName(a2)}`), i2 && (n2.prependRight(t2, \"(\"), n2.appendLeft(s2, \")\"));\n" +
  "}\n" +
  "class _n extends ei {\n" +
  "  addExportedVariables(e4, t2) {\n" +
  "    for (const s2 of this.properties)\n" +
  "      \"Property\" === s2.type ? s2.value.addExportedVariables(e4, t2) : s2.argument.addExportedVariables(e4, t2);\n" +
  "  }\n" +
  "  declare(e4, t2) {\n" +
  "    const s2 = [];\n" +
  "    for (const i2 of this.properties)\n" +
  "      s2.push(...i2.declare(e4, t2));\n" +
  "    return s2;\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    if (0 === e4.length)\n" +
  "      for (const t2 of this.properties)\n" +
  "        t2.deoptimizePath(e4);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    for (const e5 of this.properties)\n" +
  "      if (e5.hasEffectsOnInteractionAtPath(X, t2, s2))\n" +
  "        return true;\n" +
  "    return false;\n" +
  "  }\n" +
  "  markDeclarationReached() {\n" +
  "    for (const e4 of this.properties)\n" +
  "      e4.markDeclarationReached();\n" +
  "  }\n" +
  "}\n" +
  "class Rn extends Pi {\n" +
  "  constructor(e4) {\n" +
  "    super(\"arguments\", null, ae, e4), this.deoptimizedArguments = [];\n" +
  "  }\n" +
  "  addArgumentToBeDeoptimized(e4) {\n" +
  "    this.included ? e4.deoptimizePath(Q) : this.deoptimizedArguments.push(e4);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, { type: t2 }) {\n" +
  "    return 0 !== t2 || e4.length > 1;\n" +
  "  }\n" +
  "  include() {\n" +
  "    super.include();\n" +
  "    for (const e4 of this.deoptimizedArguments)\n" +
  "      e4.deoptimizePath(Q);\n" +
  "    this.deoptimizedArguments.length = 0;\n" +
  "  }\n" +
  "}\n" +
  "class Mn extends Ri {\n" +
  "  constructor(e4) {\n" +
  "    super(\"this\", null, e4);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return (s2.replacedVariableInits.get(this) || ae).hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "}\n" +
  "class On extends zi {\n" +
  "  constructor(e4, t2) {\n" +
  "    super(e4, t2), this.variables.set(\"arguments\", this.argumentsVariable = new Rn(t2)), this.variables.set(\"this\", this.thisVariable = new Mn(t2));\n" +
  "  }\n" +
  "  findLexicalBoundary() {\n" +
  "    return this;\n" +
  "  }\n" +
  "  includeCallArguments(e4, t2) {\n" +
  "    if (super.includeCallArguments(e4, t2), this.argumentsVariable.included)\n" +
  "      for (const s2 of t2)\n" +
  "        s2.included || s2.include(e4, false);\n" +
  "  }\n" +
  "}\n" +
  "class Dn extends wn {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.objectEntity = null;\n" +
  "  }\n" +
  "  createScope(e4) {\n" +
  "    this.scope = new On(e4, this.context), this.constructedEntity = new li(/* @__PURE__ */ Object.create(null), ui), this.scope.thisVariable.addEntityToBeDeoptimized(this.constructedEntity);\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    super.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2), 2 === e4.type && 0 === t2.length && e4.args[0] && this.scope.thisVariable.addEntityToBeDeoptimized(e4.args[0]);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    var _a2;\n" +
  "    return this.deoptimized || this.applyDeoptimizations(), !this.annotationNoSideEffects && !!((_a2 = this.id) == null ? void 0 : _a2.hasEffects(e4));\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    if (super.hasEffectsOnInteractionAtPath(e4, t2, s2))\n" +
  "      return true;\n" +
  "    if (this.annotationNoSideEffects)\n" +
  "      return false;\n" +
  "    if (2 === t2.type) {\n" +
  "      const e5 = s2.replacedVariableInits.get(this.scope.thisVariable);\n" +
  "      s2.replacedVariableInits.set(this.scope.thisVariable, t2.withNew ? this.constructedEntity : ae);\n" +
  "      const { brokenFlow: i2, ignore: n2, replacedVariableInits: r2 } = s2;\n" +
  "      if (s2.ignore = { breaks: false, continues: false, labels: /* @__PURE__ */ new Set(), returnYield: true, this: t2.withNew }, this.body.hasEffects(s2))\n" +
  "        return true;\n" +
  "      s2.brokenFlow = i2, e5 ? r2.set(this.scope.thisVariable, e5) : r2.delete(this.scope.thisVariable), s2.ignore = n2;\n" +
  "    }\n" +
  "    return false;\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    var _a2;\n" +
  "    super.include(e4, t2), (_a2 = this.id) == null ? void 0 : _a2.include();\n" +
  "    const s2 = this.scope.argumentsVariable.included;\n" +
  "    for (const i2 of this.params)\n" +
  "      i2 instanceof hn && !s2 || i2.include(e4, t2);\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    var _a2;\n" +
  "    super.initialise(), (_a2 = this.id) == null ? void 0 : _a2.declare(\"function\", this);\n" +
  "  }\n" +
  "  addArgumentToBeDeoptimized(e4) {\n" +
  "    this.scope.argumentsVariable.addArgumentToBeDeoptimized(e4);\n" +
  "  }\n" +
  "  getObjectEntity() {\n" +
  "    return null !== this.objectEntity ? this.objectEntity : this.objectEntity = new li([{ key: \"prototype\", kind: \"init\", property: new li([], ui) }], ui);\n" +
  "  }\n" +
  "}\n" +
  "class Ln extends ei {\n" +
  "  hasEffects() {\n" +
  "    return this.deoptimized || this.applyDeoptimizations(), true;\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    if (this.deoptimized || this.applyDeoptimizations(), !this.included) {\n" +
  "      this.included = true;\n" +
  "      e:\n" +
  "        if (!this.context.usesTopLevelAwait) {\n" +
  "          let e5 = this.parent;\n" +
  "          do {\n" +
  "            if (e5 instanceof Dn || e5 instanceof Pn)\n" +
  "              break e;\n" +
  "          } while (e5 = e5.parent);\n" +
  "          this.context.usesTopLevelAwait = true;\n" +
  "        }\n" +
  "    }\n" +
  "    this.argument.include(e4, t2);\n" +
  "  }\n" +
  "}\n" +
  "const Tn = { \"!=\": (e4, t2) => e4 != t2, \"!==\": (e4, t2) => e4 !== t2, \"%\": (e4, t2) => e4 % t2, \"&\": (e4, t2) => e4 & t2, \"*\": (e4, t2) => e4 * t2, \"**\": (e4, t2) => e4 ** t2, \"+\": (e4, t2) => e4 + t2, \"-\": (e4, t2) => e4 - t2, \"/\": (e4, t2) => e4 / t2, \"<\": (e4, t2) => e4 < t2, \"<<\": (e4, t2) => e4 << t2, \"<=\": (e4, t2) => e4 <= t2, \"==\": (e4, t2) => e4 == t2, \"===\": (e4, t2) => e4 === t2, \">\": (e4, t2) => e4 > t2, \">=\": (e4, t2) => e4 >= t2, \">>\": (e4, t2) => e4 >> t2, \">>>\": (e4, t2) => e4 >>> t2, \"^\": (e4, t2) => e4 ^ t2, \"|\": (e4, t2) => e4 | t2 };\n" +
  "function Vn(e4, t2, s2) {\n" +
  "  if (s2.arguments.length > 0)\n" +
  "    if (s2.arguments[s2.arguments.length - 1].included)\n" +
  "      for (const i2 of s2.arguments)\n" +
  "        i2.render(e4, t2);\n" +
  "    else {\n" +
  "      let i2 = s2.arguments.length - 2;\n" +
  "      for (; i2 >= 0 && !s2.arguments[i2].included; )\n" +
  "        i2--;\n" +
  "      if (i2 >= 0) {\n" +
  "        for (let n2 = 0; n2 <= i2; n2++)\n" +
  "          s2.arguments[n2].render(e4, t2);\n" +
  "        e4.remove(mn(e4.original, \",\", s2.arguments[i2].end), s2.end - 1);\n" +
  "      } else\n" +
  "        e4.remove(mn(e4.original, \"(\", s2.callee.end) + 1, s2.end - 1);\n" +
  "    }\n" +
  "}\n" +
  "class Bn extends ei {\n" +
  "  deoptimizeArgumentsOnInteractionAtPath() {\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4) {\n" +
  "    return e4.length > 0 || null === this.value && 110 !== this.context.code.charCodeAt(this.start) || \"bigint\" == typeof this.value || 47 === this.context.code.charCodeAt(this.start) ? ne : this.value;\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4) {\n" +
  "    return 1 !== e4.length ? le : bs(this.members, e4[0]);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    switch (t2.type) {\n" +
  "      case 0:\n" +
  "        return e4.length > (null === this.value ? 0 : 1);\n" +
  "      case 1:\n" +
  "        return true;\n" +
  "      case 2:\n" +
  "        return !!(this.included && this.value instanceof RegExp && (this.value.global || this.value.sticky)) || (1 !== e4.length || Es(this.members, e4[0], t2, s2));\n" +
  "    }\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.members = function(e4) {\n" +
  "      if (e4 instanceof RegExp)\n" +
  "        return ys;\n" +
  "      switch (typeof e4) {\n" +
  "        case \"boolean\":\n" +
  "          return ms;\n" +
  "        case \"number\":\n" +
  "          return gs;\n" +
  "        case \"string\":\n" +
  "          return xs;\n" +
  "      }\n" +
  "      return /* @__PURE__ */ Object.create(null);\n" +
  "    }(this.value);\n" +
  "  }\n" +
  "  parseNode(e4) {\n" +
  "    this.value = e4.value, this.regex = e4.regex, super.parseNode(e4);\n" +
  "  }\n" +
  "  render(e4) {\n" +
  "    \"string\" == typeof this.value && e4.indentExclusionRanges.push([this.start + 1, this.end - 1]);\n" +
  "  }\n" +
  "}\n" +
  "function zn(e4) {\n" +
  "  return e4.computed ? function(e5) {\n" +
  "    if (e5 instanceof Bn)\n" +
  "      return String(e5.value);\n" +
  "    return null;\n" +
  "  }(e4.property) : e4.property.name;\n" +
  "}\n" +
  "function Fn(e4) {\n" +
  "  const t2 = e4.propertyKey, s2 = e4.object;\n" +
  "  if (\"string\" == typeof t2) {\n" +
  "    if (s2 instanceof hn)\n" +
  "      return [{ key: s2.name, pos: s2.start }, { key: t2, pos: e4.property.start }];\n" +
  "    if (s2 instanceof jn) {\n" +
  "      const i2 = Fn(s2);\n" +
  "      return i2 && [...i2, { key: t2, pos: e4.property.start }];\n" +
  "    }\n" +
  "  }\n" +
  "  return null;\n" +
  "}\n" +
  "class jn extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.variable = null, this.assignmentDeoptimized = false, this.bound = false, this.expressionsToBeDeoptimized = [], this.isUndefined = false;\n" +
  "  }\n" +
  "  bind() {\n" +
  "    this.bound = true;\n" +
  "    const e4 = Fn(this), t2 = e4 && this.scope.findVariable(e4[0].key);\n" +
  "    if (t2 == null ? void 0 : t2.isNamespace) {\n" +
  "      const s2 = Un(t2, e4.slice(1), this.context);\n" +
  "      s2 ? \"undefined\" === s2 ? this.isUndefined = true : (this.variable = s2, this.scope.addNamespaceMemberAccess(function(e5) {\n" +
  "        let t3 = e5[0].key;\n" +
  "        for (let s3 = 1; s3 < e5.length; s3++)\n" +
  "          t3 += \".\" + e5[s3].key;\n" +
  "        return t3;\n" +
  "      }(e4), s2)) : super.bind();\n" +
  "    } else\n" +
  "      super.bind();\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    this.variable ? this.variable.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) : this.isUndefined || (t2.length < 7 ? this.object.deoptimizeArgumentsOnInteractionAtPath(e4, [this.getPropertyKey(), ...t2], s2) : ce(e4));\n" +
  "  }\n" +
  "  deoptimizeCache() {\n" +
  "    const { expressionsToBeDeoptimized: e4, object: t2 } = this;\n" +
  "    this.expressionsToBeDeoptimized = ye, this.propertyKey = q, t2.deoptimizePath(Q);\n" +
  "    for (const t3 of e4)\n" +
  "      t3.deoptimizeCache();\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    if (0 === e4.length && this.disallowNamespaceReassignment(), this.variable)\n" +
  "      this.variable.deoptimizePath(e4);\n" +
  "    else if (!this.isUndefined && e4.length < 7) {\n" +
  "      const t2 = this.getPropertyKey();\n" +
  "      this.object.deoptimizePath([t2 === q ? H : t2, ...e4]);\n" +
  "    }\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    return this.variable ? this.variable.getLiteralValueAtPath(e4, t2, s2) : this.isUndefined ? void 0 : this.propertyKey !== q && e4.length < 7 ? (this.expressionsToBeDeoptimized.push(s2), this.object.getLiteralValueAtPath([this.getPropertyKey(), ...e4], t2, s2)) : ne;\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    return this.variable ? this.variable.getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) : this.isUndefined ? [rs, false] : this.propertyKey !== q && e4.length < 7 ? (this.expressionsToBeDeoptimized.push(i2), this.object.getReturnExpressionWhenCalledAtPath([this.getPropertyKey(), ...e4], t2, s2, i2)) : le;\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    return this.deoptimized || this.applyDeoptimizations(), this.property.hasEffects(e4) || this.object.hasEffects(e4) || this.hasAccessEffect(e4);\n" +
  "  }\n" +
  "  hasEffectsAsAssignmentTarget(e4, t2) {\n" +
  "    return t2 && !this.deoptimized && this.applyDeoptimizations(), this.assignmentDeoptimized || this.applyAssignmentDeoptimization(), this.property.hasEffects(e4) || this.object.hasEffects(e4) || t2 && this.hasAccessEffect(e4) || this.hasEffectsOnInteractionAtPath(X, this.assignmentInteraction, e4);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return this.variable ? this.variable.hasEffectsOnInteractionAtPath(e4, t2, s2) : !!this.isUndefined || (!(e4.length < 7) || this.object.hasEffectsOnInteractionAtPath([this.getPropertyKey(), ...e4], t2, s2));\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.deoptimized || this.applyDeoptimizations(), this.includeProperties(e4, t2);\n" +
  "  }\n" +
  "  includeAsAssignmentTarget(e4, t2, s2) {\n" +
  "    this.assignmentDeoptimized || this.applyAssignmentDeoptimization(), s2 ? this.include(e4, t2) : this.includeProperties(e4, t2);\n" +
  "  }\n" +
  "  includeCallArguments(e4, t2) {\n" +
  "    this.variable ? this.variable.includeCallArguments(e4, t2) : super.includeCallArguments(e4, t2);\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.propertyKey = zn(this), this.accessInteraction = { args: [this.object], type: 0 };\n" +
  "  }\n" +
  "  isSkippedAsOptional(e4) {\n" +
  "    var _a2, _b;\n" +
  "    return !this.variable && !this.isUndefined && (((_b = (_a2 = this.object).isSkippedAsOptional) == null ? void 0 : _b.call(_a2, e4)) || this.optional && null == this.object.getLiteralValueAtPath(X, se, e4));\n" +
  "  }\n" +
  "  render(e4, t2, { renderedParentType: s2, isCalleeOfRenderedParent: i2, renderedSurroundingElement: n2 } = me) {\n" +
  "    if (this.variable || this.isUndefined) {\n" +
  "      const { snippets: { getPropertyAccess: n3 } } = t2;\n" +
  "      let r2 = this.variable ? this.variable.getName(n3) : \"undefined\";\n" +
  "      s2 && i2 && (r2 = \"0, \" + r2), e4.overwrite(this.start, this.end, r2, { contentOnly: true, storeName: true });\n" +
  "    } else\n" +
  "      s2 && i2 && e4.appendRight(this.start, \"0, \"), this.object.render(e4, t2, { renderedSurroundingElement: n2 }), this.property.render(e4, t2);\n" +
  "  }\n" +
  "  setAssignedValue(e4) {\n" +
  "    this.assignmentInteraction = { args: [this.object, e4], type: 1 };\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true;\n" +
  "    const { propertyReadSideEffects: e4 } = this.context.options.treeshake;\n" +
  "    if (this.bound && e4 && !this.variable && !this.isUndefined) {\n" +
  "      const e5 = this.getPropertyKey();\n" +
  "      this.object.deoptimizeArgumentsOnInteractionAtPath(this.accessInteraction, [e5], se), this.context.requestTreeshakingPass();\n" +
  "    }\n" +
  "  }\n" +
  "  applyAssignmentDeoptimization() {\n" +
  "    this.assignmentDeoptimized = true;\n" +
  "    const { propertyReadSideEffects: e4 } = this.context.options.treeshake;\n" +
  "    this.bound && e4 && !this.variable && !this.isUndefined && (this.object.deoptimizeArgumentsOnInteractionAtPath(this.assignmentInteraction, [this.getPropertyKey()], se), this.context.requestTreeshakingPass());\n" +
  "  }\n" +
  "  disallowNamespaceReassignment() {\n" +
  "    if (this.object instanceof hn) {\n" +
  "      this.scope.findVariable(this.object.name).isNamespace && (this.variable && this.context.includeVariableInModule(this.variable), this.context.log(Ae, Vt(this.object.name, this.context.module.id), this.start));\n" +
  "    }\n" +
  "  }\n" +
  "  getPropertyKey() {\n" +
  "    if (null === this.propertyKey) {\n" +
  "      this.propertyKey = q;\n" +
  "      const e4 = this.property.getLiteralValueAtPath(X, se, this);\n" +
  "      return this.propertyKey = e4 === Y ? e4 : \"symbol\" == typeof e4 ? q : String(e4);\n" +
  "    }\n" +
  "    return this.propertyKey;\n" +
  "  }\n" +
  "  hasAccessEffect(e4) {\n" +
  "    const { propertyReadSideEffects: t2 } = this.context.options.treeshake;\n" +
  "    return !(this.variable || this.isUndefined) && t2 && (\"always\" === t2 || this.object.hasEffectsOnInteractionAtPath([this.getPropertyKey()], this.accessInteraction, e4));\n" +
  "  }\n" +
  "  includeProperties(e4, t2) {\n" +
  "    this.included || (this.included = true, this.variable && this.context.includeVariableInModule(this.variable)), this.object.include(e4, t2), this.property.include(e4, t2);\n" +
  "  }\n" +
  "}\n" +
  "function Un(e4, t2, s2) {\n" +
  "  if (0 === t2.length)\n" +
  "    return e4;\n" +
  "  if (!e4.isNamespace || e4 instanceof fe)\n" +
  "    return null;\n" +
  "  const i2 = t2[0].key, n2 = e4.context.traceExport(i2);\n" +
  "  if (!n2) {\n" +
  "    if (1 === t2.length) {\n" +
  "      const n3 = e4.context.fileName;\n" +
  "      return s2.log(Ae, Ut(i2, s2.module.id, n3), t2[0].pos), \"undefined\";\n" +
  "    }\n" +
  "    return null;\n" +
  "  }\n" +
  "  return Un(n2, t2.slice(1), s2);\n" +
  "}\n" +
  "class Gn extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.returnExpression = null, this.deoptimizableDependentExpressions = [], this.expressionsToBeDeoptimized = /* @__PURE__ */ new Set();\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    const { args: i2 } = e4, [n2, r2] = this.getReturnExpression(s2);\n" +
  "    if (r2)\n" +
  "      return;\n" +
  "    const o2 = i2.filter((e5) => !!e5 && e5 !== ae);\n" +
  "    if (0 !== o2.length)\n" +
  "      if (n2 === ae)\n" +
  "        for (const e5 of o2)\n" +
  "          e5.deoptimizePath(Q);\n" +
  "      else\n" +
  "        s2.withTrackedEntityAtPath(t2, n2, () => {\n" +
  "          for (const e5 of o2)\n" +
  "            this.expressionsToBeDeoptimized.add(e5);\n" +
  "          n2.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2);\n" +
  "        }, null);\n" +
  "  }\n" +
  "  deoptimizeCache() {\n" +
  "    var _a2;\n" +
  "    if (((_a2 = this.returnExpression) == null ? void 0 : _a2[0]) !== ae) {\n" +
  "      this.returnExpression = le;\n" +
  "      const { deoptimizableDependentExpressions: e4, expressionsToBeDeoptimized: t2 } = this;\n" +
  "      this.expressionsToBeDeoptimized = xe, this.deoptimizableDependentExpressions = ye;\n" +
  "      for (const t3 of e4)\n" +
  "        t3.deoptimizeCache();\n" +
  "      for (const e5 of t2)\n" +
  "        e5.deoptimizePath(Q);\n" +
  "    }\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    if (0 === e4.length || this.context.deoptimizationTracker.trackEntityAtPathAndGetIfTracked(e4, this))\n" +
  "      return;\n" +
  "    const [t2] = this.getReturnExpression();\n" +
  "    t2 !== ae && t2.deoptimizePath(e4);\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    const [i2] = this.getReturnExpression(t2);\n" +
  "    return i2 === ae ? ne : t2.withTrackedEntityAtPath(e4, i2, () => (this.deoptimizableDependentExpressions.push(s2), i2.getLiteralValueAtPath(e4, t2, s2)), ne);\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    const n2 = this.getReturnExpression(s2);\n" +
  "    return n2[0] === ae ? n2 : s2.withTrackedEntityAtPath(e4, n2, () => {\n" +
  "      this.deoptimizableDependentExpressions.push(i2);\n" +
  "      const [r2, o2] = n2[0].getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2);\n" +
  "      return [r2, o2 || n2[1]];\n" +
  "    }, le);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    const { type: i2 } = t2;\n" +
  "    if (2 === i2) {\n" +
  "      const { args: i3, withNew: n3 } = t2;\n" +
  "      if ((n3 ? s2.instantiated : s2.called).trackEntityAtPathAndGetIfTracked(e4, i3, this))\n" +
  "        return false;\n" +
  "    } else if ((1 === i2 ? s2.assigned : s2.accessed).trackEntityAtPathAndGetIfTracked(e4, this))\n" +
  "      return false;\n" +
  "    const [n2, r2] = this.getReturnExpression();\n" +
  "    return (1 === i2 || !r2) && n2.hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "}\n" +
  "class Wn extends Gn {\n" +
  "  bind() {\n" +
  "    if (super.bind(), this.callee instanceof hn) {\n" +
  "      this.scope.findVariable(this.callee.name).isNamespace && this.context.log(Ae, Ot(this.callee.name), this.start), \"eval\" === this.callee.name && this.context.log(Ae, { code: \"EVAL\", id: e4 = this.context.module.id, message: `Use of eval in \"\u{24}{V(e4)}\" is strongly discouraged as it poses security risks and may cause issues with minification.`, url: De(\"troubleshooting/#avoiding-eval\") }, this.start);\n" +
  "    }\n" +
  "    var e4;\n" +
  "    this.interaction = { args: [this.callee instanceof jn && !this.callee.variable ? this.callee.object : null, ...this.arguments], type: 2, withNew: false };\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    try {\n" +
  "      for (const t2 of this.arguments)\n" +
  "        if (t2.hasEffects(e4))\n" +
  "          return true;\n" +
  "      return !this.annotationPure && (this.callee.hasEffects(e4) || this.callee.hasEffectsOnInteractionAtPath(X, this.interaction, e4));\n" +
  "    } finally {\n" +
  "      this.deoptimized || this.applyDeoptimizations();\n" +
  "    }\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.deoptimized || this.applyDeoptimizations(), t2 ? (super.include(e4, t2), t2 === Js && this.callee instanceof hn && this.callee.variable && this.callee.variable.markCalledFromTryStatement()) : (this.included = true, this.callee.include(e4, false)), this.callee.includeCallArguments(e4, this.arguments);\n" +
  "  }\n" +
  "  isSkippedAsOptional(e4) {\n" +
  "    var _a2, _b;\n" +
  "    return ((_b = (_a2 = this.callee).isSkippedAsOptional) == null ? void 0 : _b.call(_a2, e4)) || this.optional && null == this.callee.getLiteralValueAtPath(X, se, e4);\n" +
  "  }\n" +
  "  render(e4, t2, { renderedSurroundingElement: s2 } = me) {\n" +
  "    this.callee.render(e4, t2, { isCalleeOfRenderedParent: true, renderedSurroundingElement: s2 }), Vn(e4, t2, this);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true, this.callee.deoptimizeArgumentsOnInteractionAtPath(this.interaction, X, se), this.context.requestTreeshakingPass();\n" +
  "  }\n" +
  "  getReturnExpression(e4 = se) {\n" +
  "    return null === this.returnExpression ? (this.returnExpression = le, this.returnExpression = this.callee.getReturnExpressionWhenCalledAtPath(X, this.interaction, e4, this)) : this.returnExpression;\n" +
  "  }\n" +
  "}\n" +
  "class qn extends Bi {\n" +
  "  addDeclaration(e4, t2, s2, i2) {\n" +
  "    const n2 = this.variables.get(e4.name);\n" +
  "    return n2 ? (this.parent.addDeclaration(e4, t2, rs, i2), n2.addDeclaration(e4, s2), n2) : this.parent.addDeclaration(e4, t2, s2, i2);\n" +
  "  }\n" +
  "}\n" +
  "class Hn extends Vi {\n" +
  "  constructor(e4, t2, s2) {\n" +
  "    super(e4), this.variables.set(\"this\", this.thisVariable = new Pi(\"this\", null, t2, s2)), this.instanceScope = new Vi(this), this.instanceScope.variables.set(\"this\", new Mn(s2));\n" +
  "  }\n" +
  "  findLexicalBoundary() {\n" +
  "    return this;\n" +
  "  }\n" +
  "}\n" +
  "class Kn extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.accessedValue = null;\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return 0 === e4.type && \"get\" === this.kind && 0 === t2.length || 1 === e4.type && \"set\" === this.kind && 0 === t2.length ? this.value.deoptimizeArgumentsOnInteractionAtPath({ args: e4.args, type: 2, withNew: false }, X, s2) : void this.getAccessedValue()[0].deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  deoptimizeCache() {\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    this.getAccessedValue()[0].deoptimizePath(e4);\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    return this.getAccessedValue()[0].getLiteralValueAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    return this.getAccessedValue()[0].getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    return this.key.hasEffects(e4);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return \"get\" === this.kind && 0 === t2.type && 0 === e4.length || \"set\" === this.kind && 1 === t2.type ? this.value.hasEffectsOnInteractionAtPath(X, { args: t2.args, type: 2, withNew: false }, s2) : this.getAccessedValue()[0].hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "  getAccessedValue() {\n" +
  "    return null === this.accessedValue ? \"get\" === this.kind ? (this.accessedValue = le, this.accessedValue = this.value.getReturnExpressionWhenCalledAtPath(X, de, se, this)) : this.accessedValue = [this.value, false] : this.accessedValue;\n" +
  "  }\n" +
  "}\n" +
  "class Yn extends Kn {\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "}\n" +
  "class Xn extends oe {\n" +
  "  constructor(e4, t2) {\n" +
  "    super(), this.object = e4, this.key = t2;\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    this.object.deoptimizeArgumentsOnInteractionAtPath(e4, [this.key, ...t2], s2);\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    this.object.deoptimizePath([this.key, ...e4]);\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    return this.object.getLiteralValueAtPath([this.key, ...e4], t2, s2);\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    return this.object.getReturnExpressionWhenCalledAtPath([this.key, ...e4], t2, s2, i2);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return this.object.hasEffectsOnInteractionAtPath([this.key, ...e4], t2, s2);\n" +
  "  }\n" +
  "}\n" +
  "class Qn extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.objectEntity = null;\n" +
  "  }\n" +
  "  createScope(e4) {\n" +
  "    this.scope = new Vi(e4);\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    this.getObjectEntity().deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  deoptimizeCache() {\n" +
  "    this.getObjectEntity().deoptimizeAllProperties();\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    this.getObjectEntity().deoptimizePath(e4);\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    return this.getObjectEntity().getLiteralValueAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    return this.getObjectEntity().getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    var _a2, _b;\n" +
  "    this.deoptimized || this.applyDeoptimizations();\n" +
  "    const t2 = ((_a2 = this.superClass) == null ? void 0 : _a2.hasEffects(e4)) || this.body.hasEffects(e4);\n" +
  "    return (_b = this.id) == null ? void 0 : _b.markDeclarationReached(), t2 || super.hasEffects(e4);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    var _a2;\n" +
  "    return 2 === t2.type && 0 === e4.length ? !t2.withNew || (null === this.classConstructor ? (_a2 = this.superClass) == null ? void 0 : _a2.hasEffectsOnInteractionAtPath(e4, t2, s2) : this.classConstructor.hasEffectsOnInteractionAtPath(e4, t2, s2)) || false : this.getObjectEntity().hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    var _a2;\n" +
  "    this.deoptimized || this.applyDeoptimizations(), this.included = true, (_a2 = this.superClass) == null ? void 0 : _a2.include(e4, t2), this.body.include(e4, t2), this.id && (this.id.markDeclarationReached(), this.id.include());\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    var _a2;\n" +
  "    (_a2 = this.id) == null ? void 0 : _a2.declare(\"class\", this);\n" +
  "    for (const e4 of this.body.body)\n" +
  "      if (e4 instanceof Yn && \"constructor\" === e4.kind)\n" +
  "        return void (this.classConstructor = e4);\n" +
  "    this.classConstructor = null;\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true;\n" +
  "    for (const e4 of this.body.body)\n" +
  "      e4.static || e4 instanceof Yn && \"constructor\" === e4.kind || e4.deoptimizePath(Q);\n" +
  "    this.context.requestTreeshakingPass();\n" +
  "  }\n" +
  "  getObjectEntity() {\n" +
  "    if (null !== this.objectEntity)\n" +
  "      return this.objectEntity;\n" +
  "    const e4 = [], t2 = [];\n" +
  "    for (const s2 of this.body.body) {\n" +
  "      const i2 = s2.static ? e4 : t2, n2 = s2.kind;\n" +
  "      if (i2 === t2 && !n2)\n" +
  "        continue;\n" +
  "      const r2 = \"set\" === n2 || \"get\" === n2 ? n2 : \"init\";\n" +
  "      let o2;\n" +
  "      if (s2.computed) {\n" +
  "        const e5 = s2.key.getLiteralValueAtPath(X, se, this);\n" +
  "        if (\"symbol\" == typeof e5) {\n" +
  "          i2.push({ key: q, kind: r2, property: s2 });\n" +
  "          continue;\n" +
  "        }\n" +
  "        o2 = String(e5);\n" +
  "      } else\n" +
  "        o2 = s2.key instanceof hn ? s2.key.name : String(s2.key.value);\n" +
  "      i2.push({ key: o2, kind: r2, property: s2 });\n" +
  "    }\n" +
  "    return e4.unshift({ key: \"prototype\", kind: \"init\", property: new li(t2, this.superClass ? new Xn(this.superClass, \"prototype\") : ui) }), this.objectEntity = new li(e4, this.superClass || ui);\n" +
  "  }\n" +
  "}\n" +
  "class Zn extends Qn {\n" +
  "  initialise() {\n" +
  "    super.initialise(), null !== this.id && (this.id.variable.isId = true);\n" +
  "  }\n" +
  "  parseNode(e4) {\n" +
  "    null !== e4.id && (this.id = new hn(e4.id, this, this.scope.parent)), super.parseNode(e4);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    var _a2;\n" +
  "    const { exportNamesByVariable: s2, format: i2, snippets: { _: n2, getPropertyAccess: r2 } } = t2;\n" +
  "    if (this.id) {\n" +
  "      const { variable: o2, name: a2 } = this.id;\n" +
  "      \"system\" === i2 && s2.has(o2) && e4.appendLeft(this.end, `\u{24}{n2}\u{24}{Cn([o2], t2)};`);\n" +
  "      const l2 = o2.getName(r2);\n" +
  "      if (l2 !== a2)\n" +
  "        return (_a2 = this.superClass) == null ? void 0 : _a2.render(e4, t2), this.body.render(e4, { ...t2, useOriginalName: (e5) => e5 === o2 }), e4.prependRight(this.start, `let \u{24}{l2}\u{24}{n2}=\u{24}{n2}`), void e4.prependLeft(this.end, \";\");\n" +
  "    }\n" +
  "    super.render(e4, t2);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    super.applyDeoptimizations();\n" +
  "    const { id: e4, scope: t2 } = this;\n" +
  "    if (e4) {\n" +
  "      const { name: s2, variable: i2 } = e4;\n" +
  "      for (const e5 of t2.accessedOutsideVariables.values())\n" +
  "        e5 !== i2 && e5.forbidName(s2);\n" +
  "    }\n" +
  "  }\n" +
  "}\n" +
  "class Jn extends Qn {\n" +
  "  render(e4, t2, { renderedSurroundingElement: s2 } = me) {\n" +
  "    super.render(e4, t2), s2 === Rs && (e4.appendRight(this.start, \"(\"), e4.prependLeft(this.end, \")\"));\n" +
  "  }\n" +
  "}\n" +
  "class er extends oe {\n" +
  "  constructor(e4) {\n" +
  "    super(), this.expressions = e4, this.included = false;\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    for (const t2 of this.expressions)\n" +
  "      t2.deoptimizePath(e4);\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    return [new er(this.expressions.map((n2) => n2.getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2)[0])), false];\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    for (const i2 of this.expressions)\n" +
  "      if (i2.hasEffectsOnInteractionAtPath(e4, t2, s2))\n" +
  "        return true;\n" +
  "    return false;\n" +
  "  }\n" +
  "}\n" +
  "function tr(e4, t2) {\n" +
  "  const { brokenFlow: s2, hasBreak: i2, hasContinue: n2, ignore: r2 } = e4, { breaks: o2, continues: a2 } = r2;\n" +
  "  return r2.breaks = true, r2.continues = true, e4.hasBreak = false, e4.hasContinue = false, !!t2.hasEffects(e4) || (r2.breaks = o2, r2.continues = a2, e4.hasBreak = i2, e4.hasContinue = n2, e4.brokenFlow = s2, false);\n" +
  "}\n" +
  "function sr(e4, t2, s2) {\n" +
  "  const { brokenFlow: i2, hasBreak: n2, hasContinue: r2 } = e4;\n" +
  "  e4.hasBreak = false, e4.hasContinue = false, t2.include(e4, s2, { asSingleStatement: true }), e4.hasBreak = n2, e4.hasContinue = r2, e4.brokenFlow = i2;\n" +
  "}\n" +
  "class ir extends ei {\n" +
  "  hasEffects() {\n" +
  "    return false;\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.context.addExport(this);\n" +
  "  }\n" +
  "  render(e4, t2, s2) {\n" +
  "    e4.remove(s2.start, s2.end);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "}\n" +
  "ir.prototype.needsBoundaries = true;\n" +
  "class nr extends Dn {\n" +
  "  initialise() {\n" +
  "    super.initialise(), null !== this.id && (this.id.variable.isId = true);\n" +
  "  }\n" +
  "  parseNode(e4) {\n" +
  "    null !== e4.id && (this.id = new hn(e4.id, this, this.scope.parent)), super.parseNode(e4);\n" +
  "  }\n" +
  "}\n" +
  "class rr extends ei {\n" +
  "  include(e4, t2) {\n" +
  "    super.include(e4, t2), t2 && this.context.includeVariableInModule(this.variable);\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    const e4 = this.declaration;\n" +
  "    this.declarationName = e4.id && e4.id.name || this.declaration.name, this.variable = this.scope.addExportDefaultDeclaration(this.declarationName || this.context.getModuleName(), this, this.context), this.context.addExport(this);\n" +
  "  }\n" +
  "  render(e4, t2, s2) {\n" +
  "    const { start: i2, end: n2 } = s2, r2 = function(e5, t3) {\n" +
  "      return yn(e5, mn(e5, \"default\", t3) + 7);\n" +
  "    }(e4.original, this.start);\n" +
  "    if (this.declaration instanceof nr)\n" +
  "      this.renderNamedDeclaration(e4, r2, null === this.declaration.id ? function(e5, t3) {\n" +
  "        const s3 = mn(e5, \"function\", t3) + 8;\n" +
  "        e5 = e5.slice(s3, mn(e5, \"(\", s3));\n" +
  "        const i3 = mn(e5, \"*\");\n" +
  "        return -1 === i3 ? s3 : s3 + i3 + 1;\n" +
  "      }(e4.original, r2) : null, t2);\n" +
  "    else if (this.declaration instanceof Zn)\n" +
  "      this.renderNamedDeclaration(e4, r2, null === this.declaration.id ? mn(e4.original, \"class\", i2) + 5 : null, t2);\n" +
  "    else {\n" +
  "      if (this.variable.getOriginalVariable() !== this.variable)\n" +
  "        return void dn(this, e4, i2, n2);\n" +
  "      if (!this.variable.included)\n" +
  "        return e4.remove(this.start, r2), this.declaration.render(e4, t2, { renderedSurroundingElement: Rs }), void (\";\" !== e4.original[this.end - 1] && e4.appendLeft(this.end, \";\"));\n" +
  "      this.renderVariableDeclaration(e4, r2, t2);\n" +
  "    }\n" +
  "    this.declaration.render(e4, t2);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "  renderNamedDeclaration(e4, t2, s2, i2) {\n" +
  "    const { exportNamesByVariable: n2, format: r2, snippets: { getPropertyAccess: o2 } } = i2, a2 = this.variable.getName(o2);\n" +
  "    e4.remove(this.start, t2), null !== s2 && e4.appendLeft(s2, ` \u{24}{a2}`), \"system\" === r2 && this.declaration instanceof Zn && n2.has(this.variable) && e4.appendLeft(this.end, ` \u{24}{Cn([this.variable], i2)};`);\n" +
  "  }\n" +
  "  renderVariableDeclaration(e4, t2, { format: s2, exportNamesByVariable: i2, snippets: { cnst: n2, getPropertyAccess: r2 } }) {\n" +
  "    const o2 = 59 === e4.original.charCodeAt(this.end - 1), a2 = \"system\" === s2 && i2.get(this.variable);\n" +
  "    a2 ? (e4.overwrite(this.start, t2, `\u{24}{n2} \u{24}{this.variable.getName(r2)} = exports('\u{24}{a2[0]}', `), e4.appendRight(o2 ? this.end - 1 : this.end, \")\" + (o2 ? \"\" : \";\"))) : (e4.overwrite(this.start, t2, `\u{24}{n2} \u{24}{this.variable.getName(r2)} = `), o2 || e4.appendLeft(this.end, \";\"));\n" +
  "  }\n" +
  "}\n" +
  "rr.prototype.needsBoundaries = true;\n" +
  "class or extends ei {\n" +
  "  bind() {\n" +
  "    var _a2;\n" +
  "    (_a2 = this.declaration) == null ? void 0 : _a2.bind();\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    var _a2;\n" +
  "    return !!((_a2 = this.declaration) == null ? void 0 : _a2.hasEffects(e4));\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.context.addExport(this);\n" +
  "  }\n" +
  "  render(e4, t2, s2) {\n" +
  "    const { start: i2, end: n2 } = s2;\n" +
  "    null === this.declaration ? e4.remove(i2, n2) : (e4.remove(this.start, this.declaration.start), this.declaration.render(e4, t2, { end: n2, start: i2 }));\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "}\n" +
  "or.prototype.needsBoundaries = true;\n" +
  "class ar extends Dn {\n" +
  "  render(e4, t2, { renderedSurroundingElement: s2 } = me) {\n" +
  "    super.render(e4, t2), s2 === Rs && (e4.appendRight(this.start, \"(\"), e4.prependLeft(this.end, \")\"));\n" +
  "  }\n" +
  "}\n" +
  "class lr extends Sn {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.hoistedDeclarations = [];\n" +
  "  }\n" +
  "  addDeclaration(e4, t2, s2, i2) {\n" +
  "    return this.hoistedDeclarations.push(e4), super.addDeclaration(e4, t2, s2, i2);\n" +
  "  }\n" +
  "}\n" +
  "const cr = Symbol(\"unset\");\n" +
  "class hr extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.testValue = cr;\n" +
  "  }\n" +
  "  deoptimizeCache() {\n" +
  "    this.testValue = ne;\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    var _a2;\n" +
  "    if (this.test.hasEffects(e4))\n" +
  "      return true;\n" +
  "    const t2 = this.getTestValue();\n" +
  "    if (\"symbol\" == typeof t2) {\n" +
  "      const { brokenFlow: t3 } = e4;\n" +
  "      if (this.consequent.hasEffects(e4))\n" +
  "        return true;\n" +
  "      const s2 = e4.brokenFlow;\n" +
  "      return e4.brokenFlow = t3, null === this.alternate ? false : !!this.alternate.hasEffects(e4) || (e4.brokenFlow = e4.brokenFlow && s2, false);\n" +
  "    }\n" +
  "    return t2 ? this.consequent.hasEffects(e4) : !!((_a2 = this.alternate) == null ? void 0 : _a2.hasEffects(e4));\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    if (this.included = true, t2)\n" +
  "      this.includeRecursively(t2, e4);\n" +
  "    else {\n" +
  "      const t3 = this.getTestValue();\n" +
  "      \"symbol\" == typeof t3 ? this.includeUnknownTest(e4) : this.includeKnownTest(e4, t3);\n" +
  "    }\n" +
  "  }\n" +
  "  parseNode(e4) {\n" +
  "    this.consequentScope = new lr(this.scope), this.consequent = new (this.context.getNodeConstructor(e4.consequent.type))(e4.consequent, this, this.consequentScope), e4.alternate && (this.alternateScope = new lr(this.scope), this.alternate = new (this.context.getNodeConstructor(e4.alternate.type))(e4.alternate, this, this.alternateScope)), super.parseNode(e4);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    const { snippets: { getPropertyAccess: s2 } } = t2, i2 = this.getTestValue(), n2 = [], r2 = this.test.included, o2 = !this.context.options.treeshake;\n" +
  "    r2 ? this.test.render(e4, t2) : e4.remove(this.start, this.consequent.start), this.consequent.included && (o2 || \"symbol\" == typeof i2 || i2) ? this.consequent.render(e4, t2) : (e4.overwrite(this.consequent.start, this.consequent.end, r2 ? \";\" : \"\"), n2.push(...this.consequentScope.hoistedDeclarations)), this.alternate && (!this.alternate.included || !o2 && \"symbol\" != typeof i2 && i2 ? (r2 && this.shouldKeepAlternateBranch() ? e4.overwrite(this.alternate.start, this.end, \";\") : e4.remove(this.consequent.end, this.end), n2.push(...this.alternateScope.hoistedDeclarations)) : (r2 ? 101 === e4.original.charCodeAt(this.alternate.start - 1) && e4.prependLeft(this.alternate.start, \" \") : e4.remove(this.consequent.end, this.alternate.start), this.alternate.render(e4, t2))), this.renderHoistedDeclarations(n2, e4, s2);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "  getTestValue() {\n" +
  "    return this.testValue === cr ? this.testValue = this.test.getLiteralValueAtPath(X, se, this) : this.testValue;\n" +
  "  }\n" +
  "  includeKnownTest(e4, t2) {\n" +
  "    var _a2;\n" +
  "    this.test.shouldBeIncluded(e4) && this.test.include(e4, false), t2 && this.consequent.shouldBeIncluded(e4) && this.consequent.include(e4, false, { asSingleStatement: true }), !t2 && ((_a2 = this.alternate) == null ? void 0 : _a2.shouldBeIncluded(e4)) && this.alternate.include(e4, false, { asSingleStatement: true });\n" +
  "  }\n" +
  "  includeRecursively(e4, t2) {\n" +
  "    var _a2;\n" +
  "    this.test.include(t2, e4), this.consequent.include(t2, e4), (_a2 = this.alternate) == null ? void 0 : _a2.include(t2, e4);\n" +
  "  }\n" +
  "  includeUnknownTest(e4) {\n" +
  "    var _a2;\n" +
  "    this.test.include(e4, false);\n" +
  "    const { brokenFlow: t2 } = e4;\n" +
  "    let s2 = false;\n" +
  "    this.consequent.shouldBeIncluded(e4) && (this.consequent.include(e4, false, { asSingleStatement: true }), s2 = e4.brokenFlow, e4.brokenFlow = t2), ((_a2 = this.alternate) == null ? void 0 : _a2.shouldBeIncluded(e4)) && (this.alternate.include(e4, false, { asSingleStatement: true }), e4.brokenFlow = e4.brokenFlow && s2);\n" +
  "  }\n" +
  "  renderHoistedDeclarations(e4, t2, s2) {\n" +
  "    const i2 = [...new Set(e4.map((e5) => {\n" +
  "      const t3 = e5.variable;\n" +
  "      return t3.included ? t3.getName(s2) : \"\";\n" +
  "    }))].filter(Boolean).join(\", \");\n" +
  "    if (i2) {\n" +
  "      const e5 = this.parent.type, s3 = e5 !== Ts && e5 !== ws;\n" +
  "      t2.prependRight(this.start, `\u{24}{s3 ? \"{ \" : \"\"}var \u{24}{i2}; `), s3 && t2.appendLeft(this.end, \" }\");\n" +
  "    }\n" +
  "  }\n" +
  "  shouldKeepAlternateBranch() {\n" +
  "    let e4 = this.parent;\n" +
  "    do {\n" +
  "      if (e4 instanceof hr && e4.alternate)\n" +
  "        return true;\n" +
  "      if (e4 instanceof kn)\n" +
  "        return false;\n" +
  "      e4 = e4.parent;\n" +
  "    } while (e4);\n" +
  "    return false;\n" +
  "  }\n" +
  "}\n" +
  "class ur extends ei {\n" +
  "  bind() {\n" +
  "  }\n" +
  "  hasEffects() {\n" +
  "    return false;\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.context.addImport(this);\n" +
  "  }\n" +
  "  render(e4, t2, s2) {\n" +
  "    e4.remove(s2.start, s2.end);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "}\n" +
  "ur.prototype.needsBoundaries = true;\n" +
  "class dr extends ei {\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "}\n" +
  "const pr = \"_interopDefault\", fr = \"_interopDefaultCompat\", mr = \"_interopNamespace\", gr = \"_interopNamespaceCompat\", yr = \"_interopNamespaceDefault\", xr = \"_interopNamespaceDefaultOnly\", Er = \"_mergeNamespaces\", br = \"_documentCurrentScript\", vr = { auto: pr, compat: fr, default: null, defaultOnly: null, esModule: null }, Sr = (e4, t2) => \"esModule\" === e4 || t2 && (\"auto\" === e4 || \"compat\" === e4), Ar = { auto: mr, compat: gr, default: yr, defaultOnly: xr, esModule: null }, kr = (e4, t2) => \"esModule\" !== e4 && Sr(e4, t2), Ir = (e4, t2, s2, i2, n2, r2, o2) => {\n" +
  "  const a2 = new Set(e4);\n" +
  "  for (const e5 of Br)\n" +
  "    t2.has(e5) && a2.add(e5);\n" +
  "  return Br.map((e5) => a2.has(e5) ? wr[e5](s2, i2, n2, r2, o2, a2) : \"\").join(\"\");\n" +
  "}, wr = { [br]: (e4, { _: t2, n: s2 }) => `var\u{24}{t2}\u{24}{br}\u{24}{t2}=\u{24}{t2}typeof\u{24}{t2}document\u{24}{t2}!==\u{24}{t2}'undefined'\u{24}{t2}?\u{24}{t2}document.currentScript\u{24}{t2}:\u{24}{t2}null;\u{24}{s2}`, [fr](e4, t2, s2) {\n" +
  "  const { _: i2, getDirectReturnFunction: n2, n: r2 } = t2, [o2, a2] = n2([\"e\"], { functionReturn: true, lineBreakIndent: null, name: fr });\n" +
  "  return `\u{24}{o2}\u{24}{\u{24}r(t2)}\u{24}{i2}?\u{24}{i2}\u{24}{s2 ? Pr(t2) : Cr(t2)}\u{24}{a2}\u{24}{r2}\u{24}{r2}`;\n" +
  "}, [pr](e4, t2, s2) {\n" +
  "  const { _: i2, getDirectReturnFunction: n2, n: r2 } = t2, [o2, a2] = n2([\"e\"], { functionReturn: true, lineBreakIndent: null, name: pr });\n" +
  "  return `\u{24}{o2}e\u{24}{i2}&&\u{24}{i2}e.__esModule\u{24}{i2}?\u{24}{i2}\u{24}{s2 ? Pr(t2) : Cr(t2)}\u{24}{a2}\u{24}{r2}\u{24}{r2}`;\n" +
  "}, [gr](e4, t2, s2, i2, n2, r2) {\n" +
  "  const { _: o2, getDirectReturnFunction: a2, n: l2 } = t2;\n" +
  "  if (r2.has(yr)) {\n" +
  "    const [e5, s3] = a2([\"e\"], { functionReturn: true, lineBreakIndent: null, name: gr });\n" +
  "    return `\u{24}{e5}\u{24}{\u{24}r(t2)}\u{24}{o2}?\u{24}{o2}e\u{24}{o2}:\u{24}{o2}\u{24}{yr}(e)\u{24}{s3}\u{24}{l2}\u{24}{l2}`;\n" +
  "  }\n" +
  "  return `function \u{24}{gr}(e)\u{24}{o2}{\u{24}{l2}\u{24}{e4}if\u{24}{o2}(\u{24}{\u{24}r(t2)})\u{24}{o2}return e;\u{24}{l2}` + Nr(e4, e4, t2, s2, i2, n2) + `}\u{24}{l2}\u{24}{l2}`;\n" +
  "}, [xr](e4, t2, s2, i2, n2) {\n" +
  "  const { getDirectReturnFunction: r2, getObject: o2, n: a2 } = t2, [l2, c2] = r2([\"e\"], { functionReturn: true, lineBreakIndent: null, name: xr });\n" +
  "  return `\u{24}{l2}\u{24}{Tr(i2, Vr(n2, o2([[\"__proto__\", \"null\"], [\"default\", \"e\"]], { lineBreakIndent: null }), t2))}\u{24}{c2}\u{24}{a2}\u{24}{a2}`;\n" +
  "}, [yr](e4, t2, s2, i2, n2) {\n" +
  "  const { _: r2, n: o2 } = t2;\n" +
  "  return `function \u{24}{yr}(e)\u{24}{r2}{\u{24}{o2}` + Nr(e4, e4, t2, s2, i2, n2) + `}\u{24}{o2}\u{24}{o2}`;\n" +
  "}, [mr](e4, t2, s2, i2, n2, r2) {\n" +
  "  const { _: o2, getDirectReturnFunction: a2, n: l2 } = t2;\n" +
  "  if (r2.has(yr)) {\n" +
  "    const [e5, t3] = a2([\"e\"], { functionReturn: true, lineBreakIndent: null, name: mr });\n" +
  "    return `\u{24}{e5}e\u{24}{o2}&&\u{24}{o2}e.__esModule\u{24}{o2}?\u{24}{o2}e\u{24}{o2}:\u{24}{o2}\u{24}{yr}(e)\u{24}{t3}\u{24}{l2}\u{24}{l2}`;\n" +
  "  }\n" +
  "  return `function \u{24}{mr}(e)\u{24}{o2}{\u{24}{l2}\u{24}{e4}if\u{24}{o2}(e\u{24}{o2}&&\u{24}{o2}e.__esModule)\u{24}{o2}return e;\u{24}{l2}` + Nr(e4, e4, t2, s2, i2, n2) + `}\u{24}{l2}\u{24}{l2}`;\n" +
  "}, [Er](e4, t2, s2, i2, n2) {\n" +
  "  const { _: r2, cnst: o2, n: a2 } = t2, l2 = \"var\" === o2 && s2;\n" +
  "  return `function \u{24}{Er}(n, m)\u{24}{r2}{\u{24}{a2}\u{24}{e4}\u{24}{Rr(`{\u{24}{a2}\u{24}{e4}\u{24}{e4}\u{24}{e4}if\u{24}{r2}(k\u{24}{r2}!==\u{24}{r2}'default'\u{24}{r2}&&\u{24}{r2}!(k in n))\u{24}{r2}{\u{24}{a2}` + (s2 ? l2 ? Or : Dr : Lr)(e4, e4 + e4 + e4 + e4, t2) + `\u{24}{e4}\u{24}{e4}\u{24}{e4}}\u{24}{a2}\u{24}{e4}\u{24}{e4}}`, l2, e4, t2)}\u{24}{a2}\u{24}{e4}return \u{24}{Tr(i2, Vr(n2, \"n\", t2))};\u{24}{a2}}\u{24}{a2}\u{24}{a2}`;\n" +
  "} }, Pr = ({ _: e4, getObject: t2 }) => `e\u{24}{e4}:\u{24}{e4}\u{24}{t2([[\"default\", \"e\"]], { lineBreakIndent: null })}`, Cr = ({ _: e4, getPropertyAccess: t2 }) => `e\u{24}{t2(\"default\")}\u{24}{e4}:\u{24}{e4}e`, \u{24}r = ({ _: e4 }) => `e\u{24}{e4}&&\u{24}{e4}typeof e\u{24}{e4}===\u{24}{e4}'object'\u{24}{e4}&&\u{24}{e4}'default'\u{24}{e4}in e`, Nr = (e4, t2, s2, i2, n2, r2) => {\n" +
  "  const { _: o2, cnst: a2, getObject: l2, getPropertyAccess: c2, n: h2, s: u2 } = s2, d2 = `{\u{24}{h2}` + (i2 ? Mr : Lr)(e4, t2 + e4 + e4, s2) + `\u{24}{t2}\u{24}{e4}}`;\n" +
  "  return `\u{24}{t2}\u{24}{a2} n\u{24}{o2}=\u{24}{o2}Object.create(null\u{24}{r2 ? `,\u{24}{o2}{\u{24}{o2}[Symbol.toStringTag]:\u{24}{o2}\u{24}{zr(l2)}\u{24}{o2}}` : \"\"});\u{24}{h2}\u{24}{t2}if\u{24}{o2}(e)\u{24}{o2}{\u{24}{h2}\u{24}{t2}\u{24}{e4}\u{24}{_r(d2, !i2, s2)}\u{24}{h2}\u{24}{t2}}\u{24}{h2}\u{24}{t2}n\u{24}{c2(\"default\")}\u{24}{o2}=\u{24}{o2}e;\u{24}{h2}\u{24}{t2}return \u{24}{Tr(n2, \"n\")}\u{24}{u2}\u{24}{h2}`;\n" +
  "}, _r = (e4, t2, { _: s2, cnst: i2, getFunctionIntro: n2, s: r2 }) => \"var\" !== i2 || t2 ? `for\u{24}{s2}(\u{24}{i2} k in e)\u{24}{s2}\u{24}{e4}` : `Object.keys(e).forEach(\u{24}{n2([\"k\"], { isAsync: false, name: null })}\u{24}{e4})\u{24}{r2}`, Rr = (e4, t2, s2, { _: i2, cnst: n2, getDirectReturnFunction: r2, getFunctionIntro: o2, n: a2 }) => {\n" +
  "  if (t2) {\n" +
  "    const [t3, n3] = r2([\"e\"], { functionReturn: false, lineBreakIndent: { base: s2, t: s2 }, name: null });\n" +
  "    return `m.forEach(\u{24}{t3}e\u{24}{i2}&&\u{24}{i2}typeof e\u{24}{i2}!==\u{24}{i2}'string'\u{24}{i2}&&\u{24}{i2}!Array.isArray(e)\u{24}{i2}&&\u{24}{i2}Object.keys(e).forEach(\u{24}{o2([\"k\"], { isAsync: false, name: null })}\u{24}{e4})\u{24}{n3});`;\n" +
  "  }\n" +
  "  return `for\u{24}{i2}(var i\u{24}{i2}=\u{24}{i2}0;\u{24}{i2}i\u{24}{i2}<\u{24}{i2}m.length;\u{24}{i2}i++)\u{24}{i2}{\u{24}{a2}\u{24}{s2}\u{24}{s2}\u{24}{n2} e\u{24}{i2}=\u{24}{i2}m[i];\u{24}{a2}\u{24}{s2}\u{24}{s2}if\u{24}{i2}(typeof e\u{24}{i2}!==\u{24}{i2}'string'\u{24}{i2}&&\u{24}{i2}!Array.isArray(e))\u{24}{i2}{\u{24}{i2}for\u{24}{i2}(\u{24}{n2} k in e)\u{24}{i2}\u{24}{e4}\u{24}{i2}}\u{24}{a2}\u{24}{s2}}`;\n" +
  "}, Mr = (e4, t2, s2) => {\n" +
  "  const { _: i2, n: n2 } = s2;\n" +
  "  return `\u{24}{t2}if\u{24}{i2}(k\u{24}{i2}!==\u{24}{i2}'default')\u{24}{i2}{\u{24}{n2}` + Or(e4, t2 + e4, s2) + `\u{24}{t2}}\u{24}{n2}`;\n" +
  "}, Or = (e4, t2, { _: s2, cnst: i2, getDirectReturnFunction: n2, n: r2 }) => {\n" +
  "  const [o2, a2] = n2([], { functionReturn: true, lineBreakIndent: null, name: null });\n" +
  "  return `\u{24}{t2}\u{24}{i2} d\u{24}{s2}=\u{24}{s2}Object.getOwnPropertyDescriptor(e,\u{24}{s2}k);\u{24}{r2}\u{24}{t2}Object.defineProperty(n,\u{24}{s2}k,\u{24}{s2}d.get\u{24}{s2}?\u{24}{s2}d\u{24}{s2}:\u{24}{s2}{\u{24}{r2}\u{24}{t2}\u{24}{e4}enumerable:\u{24}{s2}true,\u{24}{r2}\u{24}{t2}\u{24}{e4}get:\u{24}{s2}\u{24}{o2}e[k]\u{24}{a2}\u{24}{r2}\u{24}{t2}});\u{24}{r2}`;\n" +
  "}, Dr = (e4, t2, { _: s2, cnst: i2, getDirectReturnFunction: n2, n: r2 }) => {\n" +
  "  const [o2, a2] = n2([], { functionReturn: true, lineBreakIndent: null, name: null });\n" +
  "  return `\u{24}{t2}\u{24}{i2} d\u{24}{s2}=\u{24}{s2}Object.getOwnPropertyDescriptor(e,\u{24}{s2}k);\u{24}{r2}\u{24}{t2}if\u{24}{s2}(d)\u{24}{s2}{\u{24}{r2}\u{24}{t2}\u{24}{e4}Object.defineProperty(n,\u{24}{s2}k,\u{24}{s2}d.get\u{24}{s2}?\u{24}{s2}d\u{24}{s2}:\u{24}{s2}{\u{24}{r2}\u{24}{t2}\u{24}{e4}\u{24}{e4}enumerable:\u{24}{s2}true,\u{24}{r2}\u{24}{t2}\u{24}{e4}\u{24}{e4}get:\u{24}{s2}\u{24}{o2}e[k]\u{24}{a2}\u{24}{r2}\u{24}{t2}\u{24}{e4}});\u{24}{r2}\u{24}{t2}}\u{24}{r2}`;\n" +
  "}, Lr = (e4, t2, { _: s2, n: i2 }) => `\u{24}{t2}n[k]\u{24}{s2}=\u{24}{s2}e[k];\u{24}{i2}`, Tr = (e4, t2) => e4 ? `Object.freeze(\u{24}{t2})` : t2, Vr = (e4, t2, { _: s2, getObject: i2 }) => e4 ? `Object.defineProperty(\u{24}{t2},\u{24}{s2}Symbol.toStringTag,\u{24}{s2}\u{24}{zr(i2)})` : t2, Br = Object.keys(wr);\n" +
  "function zr(e4) {\n" +
  "  return e4([[\"value\", \"'Module'\"]], { lineBreakIndent: null });\n" +
  "}\n" +
  "function Fr(e4, t2) {\n" +
  "  return null !== e4.renderBaseName && t2.has(e4) && e4.isReassigned;\n" +
  "}\n" +
  "class jr extends ei {\n" +
  "  declareDeclarator(e4) {\n" +
  "    this.id.declare(e4, this.init || rs);\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    this.id.deoptimizePath(e4);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    var _a2;\n" +
  "    this.deoptimized || this.applyDeoptimizations();\n" +
  "    const t2 = (_a2 = this.init) == null ? void 0 : _a2.hasEffects(e4);\n" +
  "    return this.id.markDeclarationReached(), t2 || this.id.hasEffects(e4);\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    const { deoptimized: s2, id: i2, init: n2 } = this;\n" +
  "    s2 || this.applyDeoptimizations(), this.included = true, n2 == null ? void 0 : n2.include(e4, t2), i2.markDeclarationReached(), (t2 || i2.shouldBeIncluded(e4)) && i2.include(e4, t2);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    const { exportNamesByVariable: s2, snippets: { _: i2, getPropertyAccess: n2 } } = t2, { end: r2, id: o2, init: a2, start: l2 } = this, c2 = o2.included;\n" +
  "    if (c2)\n" +
  "      o2.render(e4, t2);\n" +
  "    else {\n" +
  "      const t3 = mn(e4.original, \"=\", o2.end);\n" +
  "      e4.remove(l2, yn(e4.original, t3 + 1));\n" +
  "    }\n" +
  "    if (a2) {\n" +
  "      if (o2 instanceof hn && a2 instanceof Jn && !a2.id) {\n" +
  "        o2.variable.getName(n2) !== o2.name && e4.appendLeft(a2.start + 5, ` \u{24}{o2.name}`);\n" +
  "      }\n" +
  "      a2.render(e4, t2, c2 ? me : { renderedSurroundingElement: Rs });\n" +
  "    } else\n" +
  "      o2 instanceof hn && Fr(o2.variable, s2) && e4.appendLeft(r2, `\u{24}{i2}=\u{24}{i2}void 0`);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true;\n" +
  "    const { id: e4, init: t2 } = this;\n" +
  "    if (t2 && e4 instanceof hn && t2 instanceof Jn && !t2.id) {\n" +
  "      const { name: s2, variable: i2 } = e4;\n" +
  "      for (const e5 of t2.scope.accessedOutsideVariables.values())\n" +
  "        e5 !== i2 && e5.forbidName(s2);\n" +
  "    }\n" +
  "  }\n" +
  "}\n" +
  "function Ur(e4, t2, s2) {\n" +
  "  return \"external\" === t2 ? Ar[s2(e4 instanceof Jt ? e4.id : null)] : \"default\" === t2 ? xr : null;\n" +
  "}\n" +
  "const Gr = { amd: [\"require\"], cjs: [\"require\"], system: [\"module\"] };\n" +
  "function Wr(e4) {\n" +
  "  const t2 = [];\n" +
  "  for (const s2 of e4.properties) {\n" +
  "    if (\"RestElement\" === s2.type || s2.computed || \"Identifier\" !== s2.key.type)\n" +
  "      return;\n" +
  "    t2.push(s2.key.name);\n" +
  "  }\n" +
  "  return t2;\n" +
  "}\n" +
  "class qr extends ei {\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "}\n" +
  "const Hr = \"ROLLUP_FILE_URL_\", Kr = \"import\";\n" +
  "const Yr = [\"cjs\", \"iife\", \"umd\"], Xr = { amd: [\"document\", \"module\", \"URL\"], cjs: [\"document\", \"require\", \"URL\", br], es: [], iife: [\"document\", \"URL\", br], system: [\"module\"], umd: [\"document\", \"require\", \"URL\", br] }, Qr = { amd: [\"document\", \"require\", \"URL\"], cjs: [\"document\", \"require\", \"URL\"], es: [], iife: [\"document\", \"URL\"], system: [\"module\", \"URL\"], umd: [\"document\", \"require\", \"URL\"] }, Zr = (e4, t2 = \"URL\") => `new \u{24}{t2}(\u{24}{e4}).href`, Jr = (e4, t2 = false) => Zr(`'\u{24}{L(e4)}', \u{24}{t2 ? \"typeof document === 'undefined' ? location.href : \" : \"\"}document.currentScript && document.currentScript.src || document.baseURI`), eo = (e4) => (t2, { chunkId: s2 }) => {\n" +
  "  const i2 = e4(s2);\n" +
  "  return null === t2 ? `({ url: \u{24}{i2} })` : \"url\" === t2 ? i2 : \"undefined\";\n" +
  "}, to = (e4) => `require('u' + 'rl').pathToFileURL(\u{24}{e4}).href`, so = (e4) => to(`__dirname + '/\u{24}{e4}'`), io = (e4, t2 = false) => `\u{24}{t2 ? \"typeof document === 'undefined' ? location.href : \" : \"\"}(\u{24}{br} && \u{24}{br}.src || new URL('\u{24}{L(e4)}', document.baseURI).href)`, no = { amd: (e4) => (\".\" !== e4[0] && (e4 = \"./\" + e4), Zr(`require.toUrl('\u{24}{e4}'), document.baseURI`)), cjs: (e4) => `(typeof document === 'undefined' ? \u{24}{so(e4)} : \u{24}{Jr(e4)})`, es: (e4) => Zr(`'\u{24}{e4}', import.meta.url`), iife: (e4) => Jr(e4), system: (e4) => Zr(`'\u{24}{e4}', module.meta.url`), umd: (e4) => `(typeof document === 'undefined' && typeof location === 'undefined' ? \u{24}{so(e4)} : \u{24}{Jr(e4, true)})` }, ro = { amd: eo(() => Zr(\"module.uri, document.baseURI\")), cjs: eo((e4) => `(typeof document === 'undefined' ? \u{24}{to(\"__filename\")} : \u{24}{io(e4)})`), iife: eo((e4) => io(e4)), system: (e4, { snippets: { getPropertyAccess: t2 } }) => null === e4 ? \"module.meta\" : `module.meta\u{24}{t2(e4)}`, umd: eo((e4) => `(typeof document === 'undefined' && typeof location === 'undefined' ? \u{24}{to(\"__filename\")} : \u{24}{io(e4, true)})`) };\n" +
  "class oo extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.hasCachedEffect = null, this.hasLoggedEffect = false;\n" +
  "  }\n" +
  "  hasCachedEffects() {\n" +
  "    return !!this.included && (null === this.hasCachedEffect ? this.hasCachedEffect = this.hasEffects(is()) : this.hasCachedEffect);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    for (const t2 of this.body)\n" +
  "      if (t2.hasEffects(e4)) {\n" +
  "        if (this.context.options.experimentalLogSideEffects && !this.hasLoggedEffect) {\n" +
  "          this.hasLoggedEffect = true;\n" +
  "          const { code: e5, log: s2, module: i2 } = this.context;\n" +
  "          s2(ke, Tt(e5, i2.id, Ce(e5, t2.start, { offsetLine: 1 })), t2.start);\n" +
  "        }\n" +
  "        return this.hasCachedEffect = true;\n" +
  "      }\n" +
  "    return false;\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.included = true;\n" +
  "    for (const s2 of this.body)\n" +
  "      (t2 || s2.shouldBeIncluded(e4)) && s2.include(e4, t2);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    let s2 = this.start;\n" +
  "    if (e4.original.startsWith(\"#!\") && (s2 = Math.min(e4.original.indexOf(\"\\n\") + 1, this.end), e4.remove(0, s2)), this.body.length > 0) {\n" +
  "      for (; \"/\" === e4.original[s2] && /[*/]/.test(e4.original[s2 + 1]); ) {\n" +
  "        const t3 = xn(e4.original.slice(s2, this.body[0].start));\n" +
  "        if (-1 === t3[0])\n" +
  "          break;\n" +
  "        s2 += t3[1];\n" +
  "      }\n" +
  "      En(this.body, e4, s2, this.end, t2);\n" +
  "    } else\n" +
  "      super.render(e4, t2);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "}\n" +
  "class ao extends ei {\n" +
  "  hasEffects(e4) {\n" +
  "    var _a2;\n" +
  "    if ((_a2 = this.test) == null ? void 0 : _a2.hasEffects(e4))\n" +
  "      return true;\n" +
  "    for (const t2 of this.consequent) {\n" +
  "      if (e4.brokenFlow)\n" +
  "        break;\n" +
  "      if (t2.hasEffects(e4))\n" +
  "        return true;\n" +
  "    }\n" +
  "    return false;\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    var _a2;\n" +
  "    this.included = true, (_a2 = this.test) == null ? void 0 : _a2.include(e4, t2);\n" +
  "    for (const s2 of this.consequent)\n" +
  "      (t2 || s2.shouldBeIncluded(e4)) && s2.include(e4, t2);\n" +
  "  }\n" +
  "  render(e4, t2, s2) {\n" +
  "    if (this.consequent.length > 0) {\n" +
  "      this.test && this.test.render(e4, t2);\n" +
  "      const i2 = this.test ? this.test.end : mn(e4.original, \"default\", this.start) + 7, n2 = mn(e4.original, \":\", i2) + 1;\n" +
  "      En(this.consequent, e4, n2, s2.end, t2);\n" +
  "    } else\n" +
  "      super.render(e4, t2);\n" +
  "  }\n" +
  "}\n" +
  "ao.prototype.needsBoundaries = true;\n" +
  "class lo extends ei {\n" +
  "  deoptimizeArgumentsOnInteractionAtPath() {\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4) {\n" +
  "    return e4.length > 0 || 1 !== this.quasis.length ? ne : this.quasis[0].value.cooked;\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4) {\n" +
  "    return 1 !== e4.length ? le : bs(xs, e4[0]);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return 0 === t2.type ? e4.length > 1 : 2 !== t2.type || 1 !== e4.length || Es(xs, e4[0], t2, s2);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    e4.indentExclusionRanges.push([this.start, this.end]), super.render(e4, t2);\n" +
  "  }\n" +
  "}\n" +
  "class co extends pe {\n" +
  "  constructor() {\n" +
  "    super(\"undefined\");\n" +
  "  }\n" +
  "  getLiteralValueAtPath() {\n" +
  "  }\n" +
  "}\n" +
  "class ho extends Pi {\n" +
  "  constructor(e4, t2, s2) {\n" +
  "    super(e4, t2, t2.declaration, s2), this.hasId = false, this.originalId = null, this.originalVariable = null;\n" +
  "    const i2 = t2.declaration;\n" +
  "    (i2 instanceof nr || i2 instanceof Zn) && i2.id ? (this.hasId = true, this.originalId = i2.id) : i2 instanceof hn && (this.originalId = i2);\n" +
  "  }\n" +
  "  addReference(e4) {\n" +
  "    this.hasId || (this.name = e4.name);\n" +
  "  }\n" +
  "  forbidName(e4) {\n" +
  "    const t2 = this.getOriginalVariable();\n" +
  "    t2 === this ? super.forbidName(e4) : t2.forbidName(e4);\n" +
  "  }\n" +
  "  getAssignedVariableName() {\n" +
  "    return this.originalId && this.originalId.name || null;\n" +
  "  }\n" +
  "  getBaseVariableName() {\n" +
  "    const e4 = this.getOriginalVariable();\n" +
  "    return e4 === this ? super.getBaseVariableName() : e4.getBaseVariableName();\n" +
  "  }\n" +
  "  getDirectOriginalVariable() {\n" +
  "    return !this.originalId || !this.hasId && (this.originalId.isPossibleTDZ() || this.originalId.variable.isReassigned || this.originalId.variable instanceof co || \"syntheticNamespace\" in this.originalId.variable) ? null : this.originalId.variable;\n" +
  "  }\n" +
  "  getName(e4) {\n" +
  "    const t2 = this.getOriginalVariable();\n" +
  "    return t2 === this ? super.getName(e4) : t2.getName(e4);\n" +
  "  }\n" +
  "  getOriginalVariable() {\n" +
  "    if (this.originalVariable)\n" +
  "      return this.originalVariable;\n" +
  "    let e4, t2 = this;\n" +
  "    const s2 = /* @__PURE__ */ new Set();\n" +
  "    do {\n" +
  "      s2.add(t2), e4 = t2, t2 = e4.getDirectOriginalVariable();\n" +
  "    } while (t2 instanceof ho && !s2.has(t2));\n" +
  "    return this.originalVariable = t2 || e4;\n" +
  "  }\n" +
  "}\n" +
  "class uo extends Vi {\n" +
  "  constructor(e4, t2) {\n" +
  "    super(e4), this.context = t2, this.variables.set(\"this\", new Pi(\"this\", null, rs, t2));\n" +
  "  }\n" +
  "  addExportDefaultDeclaration(e4, t2, s2) {\n" +
  "    const i2 = new ho(e4, t2, s2);\n" +
  "    return this.variables.set(\"default\", i2), i2;\n" +
  "  }\n" +
  "  addNamespaceMemberAccess() {\n" +
  "  }\n" +
  "  deconflict(e4, t2, s2) {\n" +
  "    for (const i2 of this.children)\n" +
  "      i2.deconflict(e4, t2, s2);\n" +
  "  }\n" +
  "  findLexicalBoundary() {\n" +
  "    return this;\n" +
  "  }\n" +
  "  findVariable(e4) {\n" +
  "    const t2 = this.variables.get(e4) || this.accessedOutsideVariables.get(e4);\n" +
  "    if (t2)\n" +
  "      return t2;\n" +
  "    const s2 = this.context.traceVariable(e4) || this.parent.findVariable(e4);\n" +
  "    return s2 instanceof ln && this.accessedOutsideVariables.set(e4, s2), s2;\n" +
  "  }\n" +
  "}\n" +
  "const po = { \"!\": (e4) => !e4, \"+\": (e4) => +e4, \"-\": (e4) => -e4, delete: () => ne, typeof: (e4) => typeof e4, void: () => {\n" +
  "}, \"~\": (e4) => ~e4 };\n" +
  "class fo extends ei {\n" +
  "  deoptimizePath() {\n" +
  "    for (const e4 of this.declarations)\n" +
  "      e4.deoptimizePath(X);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath() {\n" +
  "    return false;\n" +
  "  }\n" +
  "  include(e4, t2, { asSingleStatement: s2 } = me) {\n" +
  "    this.included = true;\n" +
  "    for (const i2 of this.declarations) {\n" +
  "      (t2 || i2.shouldBeIncluded(e4)) && i2.include(e4, t2);\n" +
  "      const { id: n2, init: r2 } = i2;\n" +
  "      s2 && n2.include(e4, t2), r2 && n2.included && !r2.included && (n2 instanceof _n || n2 instanceof wi) && r2.include(e4, t2);\n" +
  "    }\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    for (const e4 of this.declarations)\n" +
  "      e4.declareDeclarator(this.kind);\n" +
  "  }\n" +
  "  render(e4, t2, s2 = me) {\n" +
  "    if (function(e5, t3) {\n" +
  "      for (const s3 of e5) {\n" +
  "        if (!s3.id.included)\n" +
  "          return false;\n" +
  "        if (s3.id.type === Os) {\n" +
  "          if (t3.has(s3.id.variable))\n" +
  "            return false;\n" +
  "        } else {\n" +
  "          const e6 = [];\n" +
  "          if (s3.id.addExportedVariables(e6, t3), e6.length > 0)\n" +
  "            return false;\n" +
  "        }\n" +
  "      }\n" +
  "      return true;\n" +
  "    }(this.declarations, t2.exportNamesByVariable)) {\n" +
  "      for (const s3 of this.declarations)\n" +
  "        s3.render(e4, t2);\n" +
  "      s2.isNoStatement || 59 === e4.original.charCodeAt(this.end - 1) || e4.appendLeft(this.end, \";\");\n" +
  "    } else\n" +
  "      this.renderReplacedDeclarations(e4, t2);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "  renderDeclarationEnd(e4, t2, s2, i2, n2, r2, o2) {\n" +
  "    59 === e4.original.charCodeAt(this.end - 1) && e4.remove(this.end - 1, this.end), t2 += \";\", null === s2 ? e4.appendLeft(n2, t2) : (10 !== e4.original.charCodeAt(i2 - 1) || 10 !== e4.original.charCodeAt(this.end) && 13 !== e4.original.charCodeAt(this.end) || (i2--, 13 === e4.original.charCodeAt(i2) && i2--), i2 === s2 + 1 ? e4.overwrite(s2, n2, t2) : (e4.overwrite(s2, s2 + 1, t2), e4.remove(i2, n2))), r2.length > 0 && e4.appendLeft(n2, ` \u{24}{Cn(r2, o2)};`);\n" +
  "  }\n" +
  "  renderReplacedDeclarations(e4, t2) {\n" +
  "    const s2 = bn(this.declarations, e4, this.start + this.kind.length, this.end - (59 === e4.original.charCodeAt(this.end - 1) ? 1 : 0));\n" +
  "    let i2, n2;\n" +
  "    n2 = yn(e4.original, this.start + this.kind.length);\n" +
  "    let r2 = n2 - 1;\n" +
  "    e4.remove(this.start, r2);\n" +
  "    let o2, l2 = false, c2 = false, h2 = \"\";\n" +
  "    const u2 = [], d2 = function(e5, t3, s3) {\n" +
  "      var _a2;\n" +
  "      let i3 = null;\n" +
  "      if (\"system\" === t3.format) {\n" +
  "        for (const { node: n3 } of e5)\n" +
  "          n3.id instanceof hn && n3.init && 0 === s3.length && 1 === ((_a2 = t3.exportNamesByVariable.get(n3.id.variable)) == null ? void 0 : _a2.length) ? (i3 = n3.id.variable, s3.push(i3)) : n3.id.addExportedVariables(s3, t3.exportNamesByVariable);\n" +
  "        s3.length > 1 ? i3 = null : i3 && (s3.length = 0);\n" +
  "      }\n" +
  "      return i3;\n" +
  "    }(s2, t2, u2);\n" +
  "    for (const { node: u3, start: p2, separator: f2, contentEnd: m2, end: g2 } of s2)\n" +
  "      if (u3.included) {\n" +
  "        if (u3.render(e4, t2), o2 = \"\", !u3.id.included || u3.id instanceof hn && Fr(u3.id.variable, t2.exportNamesByVariable))\n" +
  "          c2 && (h2 += \";\"), l2 = false;\n" +
  "        else {\n" +
  "          if (d2 && d2 === u3.id.variable) {\n" +
  "            const s3 = mn(e4.original, \"=\", u3.id.end);\n" +
  "            \u{24}n(d2, yn(e4.original, s3 + 1), null === f2 ? m2 : f2, e4, t2);\n" +
  "          }\n" +
  "          l2 ? h2 += \",\" : (c2 && (h2 += \";\"), o2 += `\u{24}{this.kind} `, l2 = true);\n" +
  "        }\n" +
  "        n2 === r2 + 1 ? e4.overwrite(r2, n2, h2 + o2) : (e4.overwrite(r2, r2 + 1, h2), e4.appendLeft(n2, o2)), i2 = m2, n2 = g2, c2 = true, r2 = f2, h2 = \"\";\n" +
  "      } else\n" +
  "        e4.remove(p2, g2);\n" +
  "    this.renderDeclarationEnd(e4, h2, r2, i2, n2, u2, t2);\n" +
  "  }\n" +
  "}\n" +
  "const mo = { ArrayExpression: Ii, ArrayPattern: wi, ArrowFunctionExpression: Pn, AssignmentExpression: class extends ei {\n" +
  "  hasEffects(e4) {\n" +
  "    const { deoptimized: t2, left: s2, operator: i2, right: n2 } = this;\n" +
  "    return t2 || this.applyDeoptimizations(), n2.hasEffects(e4) || s2.hasEffectsAsAssignmentTarget(e4, \"=\" !== i2);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return this.right.hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    const { deoptimized: s2, left: i2, right: n2, operator: r2 } = this;\n" +
  "    s2 || this.applyDeoptimizations(), this.included = true, (t2 || \"=\" !== r2 || i2.included || i2.hasEffectsAsAssignmentTarget(is(), false)) && i2.includeAsAssignmentTarget(e4, t2, \"=\" !== r2), n2.include(e4, t2);\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.left.setAssignedValue(this.right);\n" +
  "  }\n" +
  "  render(e4, t2, { preventASI: s2, renderedParentType: i2, renderedSurroundingElement: n2 } = me) {\n" +
  "    const { left: r2, right: o2, start: a2, end: l2, parent: c2 } = this;\n" +
  "    if (r2.included)\n" +
  "      r2.render(e4, t2), o2.render(e4, t2);\n" +
  "    else {\n" +
  "      const l3 = yn(e4.original, mn(e4.original, \"=\", r2.end) + 1);\n" +
  "      e4.remove(a2, l3), s2 && vn(e4, l3, o2.start), o2.render(e4, t2, { renderedParentType: i2 || c2.type, renderedSurroundingElement: n2 || c2.type });\n" +
  "    }\n" +
  "    if (\"system\" === t2.format)\n" +
  "      if (r2 instanceof hn) {\n" +
  "        const s3 = r2.variable, i3 = t2.exportNamesByVariable.get(s3);\n" +
  "        if (i3)\n" +
  "          return void (1 === i3.length ? \u{24}n(s3, a2, l2, e4, t2) : Nn(s3, a2, l2, c2.type !== Rs, e4, t2));\n" +
  "      } else {\n" +
  "        const s3 = [];\n" +
  "        if (r2.addExportedVariables(s3, t2.exportNamesByVariable), s3.length > 0)\n" +
  "          return void function(e5, t3, s4, i3, n3, r3) {\n" +
  "            const { _: o3, getDirectReturnIifeLeft: a3 } = r3.snippets;\n" +
  "            n3.prependRight(t3, a3([\"v\"], `\u{24}{Cn(e5, r3)},\u{24}{o3}v`, { needsArrowReturnParens: true, needsWrappedFunction: i3 })), n3.appendLeft(s4, \")\");\n" +
  "          }(s3, a2, l2, n2 === Rs, e4, t2);\n" +
  "      }\n" +
  "    r2.included && r2 instanceof _n && (n2 === Rs || n2 === ks) && (e4.appendRight(a2, \"(\"), e4.prependLeft(l2, \")\"));\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true, this.left.deoptimizePath(X), this.right.deoptimizePath(Q), this.context.requestTreeshakingPass();\n" +
  "  }\n" +
  "}, AssignmentPattern: class extends ei {\n" +
  "  addExportedVariables(e4, t2) {\n" +
  "    this.left.addExportedVariables(e4, t2);\n" +
  "  }\n" +
  "  declare(e4, t2) {\n" +
  "    return this.left.declare(e4, t2);\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    0 === e4.length && this.left.deoptimizePath(e4);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return e4.length > 0 || this.left.hasEffectsOnInteractionAtPath(X, t2, s2);\n" +
  "  }\n" +
  "  markDeclarationReached() {\n" +
  "    this.left.markDeclarationReached();\n" +
  "  }\n" +
  "  render(e4, t2, { isShorthandProperty: s2 } = me) {\n" +
  "    this.left.render(e4, t2, { isShorthandProperty: s2 }), this.right.render(e4, t2);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true, this.left.deoptimizePath(X), this.right.deoptimizePath(Q), this.context.requestTreeshakingPass();\n" +
  "  }\n" +
  "}, AwaitExpression: Ln, BinaryExpression: class extends ei {\n" +
  "  deoptimizeCache() {\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    if (e4.length > 0)\n" +
  "      return ne;\n" +
  "    const i2 = this.left.getLiteralValueAtPath(X, t2, s2);\n" +
  "    if (\"symbol\" == typeof i2)\n" +
  "      return ne;\n" +
  "    const n2 = this.right.getLiteralValueAtPath(X, t2, s2);\n" +
  "    if (\"symbol\" == typeof n2)\n" +
  "      return ne;\n" +
  "    const r2 = Tn[this.operator];\n" +
  "    return r2 ? r2(i2, n2) : ne;\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    return \"+\" === this.operator && this.parent instanceof An && \"\" === this.left.getLiteralValueAtPath(X, se, this) || super.hasEffects(e4);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, { type: t2 }) {\n" +
  "    return 0 !== t2 || e4.length > 1;\n" +
  "  }\n" +
  "  render(e4, t2, { renderedSurroundingElement: s2 } = me) {\n" +
  "    this.left.render(e4, t2, { renderedSurroundingElement: s2 }), this.right.render(e4, t2);\n" +
  "  }\n" +
  "}, BlockStatement: kn, BreakStatement: class extends ei {\n" +
  "  hasEffects(e4) {\n" +
  "    if (this.label) {\n" +
  "      if (!e4.ignore.labels.has(this.label.name))\n" +
  "        return true;\n" +
  "      e4.includedLabels.add(this.label.name);\n" +
  "    } else {\n" +
  "      if (!e4.ignore.breaks)\n" +
  "        return true;\n" +
  "      e4.hasBreak = true;\n" +
  "    }\n" +
  "    return e4.brokenFlow = true, false;\n" +
  "  }\n" +
  "  include(e4) {\n" +
  "    this.included = true, this.label ? (this.label.include(), e4.includedLabels.add(this.label.name)) : e4.hasBreak = true, e4.brokenFlow = true;\n" +
  "  }\n" +
  "}, CallExpression: Wn, CatchClause: class extends ei {\n" +
  "  createScope(e4) {\n" +
  "    this.scope = new qn(e4, this.context);\n" +
  "  }\n" +
  "  parseNode(e4) {\n" +
  "    const { param: t2 } = e4;\n" +
  "    t2 && (this.param = new (this.context.getNodeConstructor(t2.type))(t2, this, this.scope), this.param.declare(\"parameter\", ae)), super.parseNode(e4);\n" +
  "  }\n" +
  "}, ChainExpression: class extends ei {\n" +
  "  deoptimizeCache() {\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    if (!this.expression.isSkippedAsOptional(s2))\n" +
  "      return this.expression.getLiteralValueAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    return !this.expression.isSkippedAsOptional(this) && this.expression.hasEffects(e4);\n" +
  "  }\n" +
  "}, ClassBody: class extends ei {\n" +
  "  createScope(e4) {\n" +
  "    this.scope = new Hn(e4, this.parent, this.context);\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.included = true, this.context.includeVariableInModule(this.scope.thisVariable);\n" +
  "    for (const s2 of this.body)\n" +
  "      s2.include(e4, t2);\n" +
  "  }\n" +
  "  parseNode(e4) {\n" +
  "    const t2 = this.body = [];\n" +
  "    for (const s2 of e4.body)\n" +
  "      t2.push(new (this.context.getNodeConstructor(s2.type))(s2, this, s2.static ? this.scope : this.scope.instanceScope));\n" +
  "    super.parseNode(e4);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "}, ClassDeclaration: Zn, ClassExpression: Jn, ConditionalExpression: class extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.expressionsToBeDeoptimized = [], this.isBranchResolutionAnalysed = false, this.usedBranch = null;\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    this.consequent.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2), this.alternate.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  deoptimizeCache() {\n" +
  "    if (null !== this.usedBranch) {\n" +
  "      const e4 = this.usedBranch === this.consequent ? this.alternate : this.consequent;\n" +
  "      this.usedBranch = null, e4.deoptimizePath(Q);\n" +
  "      const { expressionsToBeDeoptimized: t2 } = this;\n" +
  "      this.expressionsToBeDeoptimized = ye;\n" +
  "      for (const e5 of t2)\n" +
  "        e5.deoptimizeCache();\n" +
  "    }\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    const t2 = this.getUsedBranch();\n" +
  "    t2 ? t2.deoptimizePath(e4) : (this.consequent.deoptimizePath(e4), this.alternate.deoptimizePath(e4));\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    const i2 = this.getUsedBranch();\n" +
  "    return i2 ? (this.expressionsToBeDeoptimized.push(s2), i2.getLiteralValueAtPath(e4, t2, s2)) : ne;\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    const n2 = this.getUsedBranch();\n" +
  "    return n2 ? (this.expressionsToBeDeoptimized.push(i2), n2.getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2)) : [new er([this.consequent.getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2)[0], this.alternate.getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2)[0]]), false];\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    if (this.test.hasEffects(e4))\n" +
  "      return true;\n" +
  "    const t2 = this.getUsedBranch();\n" +
  "    return t2 ? t2.hasEffects(e4) : this.consequent.hasEffects(e4) || this.alternate.hasEffects(e4);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    const i2 = this.getUsedBranch();\n" +
  "    return i2 ? i2.hasEffectsOnInteractionAtPath(e4, t2, s2) : this.consequent.hasEffectsOnInteractionAtPath(e4, t2, s2) || this.alternate.hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.included = true;\n" +
  "    const s2 = this.getUsedBranch();\n" +
  "    t2 || this.test.shouldBeIncluded(e4) || null === s2 ? (this.test.include(e4, t2), this.consequent.include(e4, t2), this.alternate.include(e4, t2)) : s2.include(e4, t2);\n" +
  "  }\n" +
  "  includeCallArguments(e4, t2) {\n" +
  "    const s2 = this.getUsedBranch();\n" +
  "    s2 ? s2.includeCallArguments(e4, t2) : (this.consequent.includeCallArguments(e4, t2), this.alternate.includeCallArguments(e4, t2));\n" +
  "  }\n" +
  "  render(e4, t2, { isCalleeOfRenderedParent: s2, preventASI: i2, renderedParentType: n2, renderedSurroundingElement: r2 } = me) {\n" +
  "    const o2 = this.getUsedBranch();\n" +
  "    if (this.test.included)\n" +
  "      this.test.render(e4, t2, { renderedSurroundingElement: r2 }), this.consequent.render(e4, t2), this.alternate.render(e4, t2);\n" +
  "    else {\n" +
  "      const a2 = mn(e4.original, \":\", this.consequent.end), l2 = yn(e4.original, (this.consequent.included ? mn(e4.original, \"?\", this.test.end) : a2) + 1);\n" +
  "      i2 && vn(e4, l2, o2.start), e4.remove(this.start, l2), this.consequent.included && e4.remove(a2, this.end), pn(this, e4), o2.render(e4, t2, { isCalleeOfRenderedParent: s2, preventASI: true, renderedParentType: n2 || this.parent.type, renderedSurroundingElement: r2 || this.parent.type });\n" +
  "    }\n" +
  "  }\n" +
  "  getUsedBranch() {\n" +
  "    if (this.isBranchResolutionAnalysed)\n" +
  "      return this.usedBranch;\n" +
  "    this.isBranchResolutionAnalysed = true;\n" +
  "    const e4 = this.test.getLiteralValueAtPath(X, se, this);\n" +
  "    return \"symbol\" == typeof e4 ? null : this.usedBranch = e4 ? this.consequent : this.alternate;\n" +
  "  }\n" +
  "}, ContinueStatement: class extends ei {\n" +
  "  hasEffects(e4) {\n" +
  "    if (this.label) {\n" +
  "      if (!e4.ignore.labels.has(this.label.name))\n" +
  "        return true;\n" +
  "      e4.includedLabels.add(this.label.name);\n" +
  "    } else {\n" +
  "      if (!e4.ignore.continues)\n" +
  "        return true;\n" +
  "      e4.hasContinue = true;\n" +
  "    }\n" +
  "    return e4.brokenFlow = true, false;\n" +
  "  }\n" +
  "  include(e4) {\n" +
  "    this.included = true, this.label ? (this.label.include(), e4.includedLabels.add(this.label.name)) : e4.hasContinue = true, e4.brokenFlow = true;\n" +
  "  }\n" +
  "}, DoWhileStatement: class extends ei {\n" +
  "  hasEffects(e4) {\n" +
  "    return !!this.test.hasEffects(e4) || tr(e4, this.body);\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.included = true, this.test.include(e4, t2), sr(e4, this.body, t2);\n" +
  "  }\n" +
  "}, EmptyStatement: class extends ei {\n" +
  "  hasEffects() {\n" +
  "    return false;\n" +
  "  }\n" +
  "}, ExportAllDeclaration: ir, ExportDefaultDeclaration: rr, ExportNamedDeclaration: or, ExportSpecifier: class extends ei {\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "}, ExpressionStatement: An, ForInStatement: class extends ei {\n" +
  "  createScope(e4) {\n" +
  "    this.scope = new Sn(e4);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    const { body: t2, deoptimized: s2, left: i2, right: n2 } = this;\n" +
  "    return s2 || this.applyDeoptimizations(), !(!i2.hasEffectsAsAssignmentTarget(e4, false) && !n2.hasEffects(e4)) || tr(e4, t2);\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    const { body: s2, deoptimized: i2, left: n2, right: r2 } = this;\n" +
  "    i2 || this.applyDeoptimizations(), this.included = true, n2.includeAsAssignmentTarget(e4, t2 || true, false), r2.include(e4, t2), sr(e4, s2, t2);\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.left.setAssignedValue(ae);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    this.left.render(e4, t2, fn), this.right.render(e4, t2, fn), 110 === e4.original.charCodeAt(this.right.start - 1) && e4.prependLeft(this.right.start, \" \"), this.body.render(e4, t2);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true, this.left.deoptimizePath(X), this.context.requestTreeshakingPass();\n" +
  "  }\n" +
  "}, ForOfStatement: class extends ei {\n" +
  "  createScope(e4) {\n" +
  "    this.scope = new Sn(e4);\n" +
  "  }\n" +
  "  hasEffects() {\n" +
  "    return this.deoptimized || this.applyDeoptimizations(), true;\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    const { body: s2, deoptimized: i2, left: n2, right: r2 } = this;\n" +
  "    i2 || this.applyDeoptimizations(), this.included = true, n2.includeAsAssignmentTarget(e4, t2 || true, false), r2.include(e4, t2), sr(e4, s2, t2);\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.left.setAssignedValue(ae);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    this.left.render(e4, t2, fn), this.right.render(e4, t2, fn), 102 === e4.original.charCodeAt(this.right.start - 1) && e4.prependLeft(this.right.start, \" \"), this.body.render(e4, t2);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true, this.left.deoptimizePath(X), this.right.deoptimizePath(Q), this.context.requestTreeshakingPass();\n" +
  "  }\n" +
  "}, ForStatement: class extends ei {\n" +
  "  createScope(e4) {\n" +
  "    this.scope = new Sn(e4);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    var _a2, _b, _c2;\n" +
  "    return !!(((_a2 = this.init) == null ? void 0 : _a2.hasEffects(e4)) || ((_b = this.test) == null ? void 0 : _b.hasEffects(e4)) || ((_c2 = this.update) == null ? void 0 : _c2.hasEffects(e4))) || tr(e4, this.body);\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    var _a2, _b, _c2;\n" +
  "    this.included = true, (_a2 = this.init) == null ? void 0 : _a2.include(e4, t2, { asSingleStatement: true }), (_b = this.test) == null ? void 0 : _b.include(e4, t2), (_c2 = this.update) == null ? void 0 : _c2.include(e4, t2), sr(e4, this.body, t2);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    var _a2, _b, _c2;\n" +
  "    (_a2 = this.init) == null ? void 0 : _a2.render(e4, t2, fn), (_b = this.test) == null ? void 0 : _b.render(e4, t2, fn), (_c2 = this.update) == null ? void 0 : _c2.render(e4, t2, fn), this.body.render(e4, t2);\n" +
  "  }\n" +
  "}, FunctionDeclaration: nr, FunctionExpression: ar, Identifier: hn, IfStatement: hr, ImportAttribute: class extends ei {\n" +
  "}, ImportDeclaration: ur, ImportDefaultSpecifier: dr, ImportExpression: class extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.inlineNamespace = null, this.assertions = null, this.mechanism = null, this.namespaceExportName = void 0, this.resolution = null, this.resolutionString = null;\n" +
  "  }\n" +
  "  bind() {\n" +
  "    this.source.bind();\n" +
  "  }\n" +
  "  getDeterministicImportedNames() {\n" +
  "    const e4 = this.parent;\n" +
  "    if (e4 instanceof An)\n" +
  "      return ye;\n" +
  "    if (e4 instanceof Ln) {\n" +
  "      const t2 = e4.parent;\n" +
  "      if (t2 instanceof An)\n" +
  "        return ye;\n" +
  "      if (t2 instanceof jr) {\n" +
  "        const e5 = t2.id;\n" +
  "        return e5 instanceof _n ? Wr(e5) : void 0;\n" +
  "      }\n" +
  "      if (t2 instanceof jn) {\n" +
  "        const e5 = t2.property;\n" +
  "        if (!t2.computed && e5 instanceof hn)\n" +
  "          return [e5.name];\n" +
  "      }\n" +
  "    } else if (e4 instanceof jn) {\n" +
  "      const t2 = e4.parent, s2 = e4.property;\n" +
  "      if (!(t2 instanceof Wn && s2 instanceof hn))\n" +
  "        return;\n" +
  "      const i2 = s2.name;\n" +
  "      if (t2.parent instanceof An && [\"catch\", \"finally\"].includes(i2))\n" +
  "        return ye;\n" +
  "      if (\"then\" !== i2)\n" +
  "        return;\n" +
  "      if (0 === t2.arguments.length)\n" +
  "        return ye;\n" +
  "      const n2 = t2.arguments[0];\n" +
  "      if (1 !== t2.arguments.length || !(n2 instanceof Pn || n2 instanceof ar))\n" +
  "        return;\n" +
  "      if (0 === n2.params.length)\n" +
  "        return ye;\n" +
  "      const r2 = n2.params[0];\n" +
  "      return 1 === n2.params.length && r2 instanceof _n ? Wr(r2) : void 0;\n" +
  "    }\n" +
  "  }\n" +
  "  hasEffects() {\n" +
  "    return true;\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.included || (this.included = true, this.context.includeDynamicImport(this), this.scope.addAccessedDynamicImport(this)), this.source.include(e4, t2);\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.context.addDynamicImport(this);\n" +
  "  }\n" +
  "  parseNode(e4) {\n" +
  "    super.parseNode(e4, [\"source\"]);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    const { snippets: { _: s2, getDirectReturnFunction: i2, getObject: n2, getPropertyAccess: r2 } } = t2;\n" +
  "    if (this.inlineNamespace) {\n" +
  "      const [t3, s3] = i2([], { functionReturn: true, lineBreakIndent: null, name: null });\n" +
  "      e4.overwrite(this.start, this.end, `Promise.resolve().then(\u{24}{t3}\u{24}{this.inlineNamespace.getName(r2)}\u{24}{s3})`);\n" +
  "    } else {\n" +
  "      if (this.mechanism && (e4.overwrite(this.start, mn(e4.original, \"(\", this.start + 6) + 1, this.mechanism.left), e4.overwrite(this.end - 1, this.end, this.mechanism.right)), this.resolutionString) {\n" +
  "        if (e4.overwrite(this.source.start, this.source.end, this.resolutionString), this.namespaceExportName) {\n" +
  "          const [t3, s3] = i2([\"n\"], { functionReturn: true, lineBreakIndent: null, name: null });\n" +
  "          e4.prependLeft(this.end, `.then(\u{24}{t3}n.\u{24}{this.namespaceExportName}\u{24}{s3})`);\n" +
  "        }\n" +
  "      } else\n" +
  "        this.source.render(e4, t2);\n" +
  "      true !== this.assertions && (this.arguments && e4.overwrite(this.source.end, this.end - 1, \"\", { contentOnly: true }), this.assertions && e4.appendLeft(this.end - 1, `,\u{24}{s2}\u{24}{n2([[\"assert\", this.assertions]], { lineBreakIndent: null })}`));\n" +
  "    }\n" +
  "  }\n" +
  "  setExternalResolution(e4, t2, s2, i2, n2, r2, o2, a2, l2) {\n" +
  "    const { format: c2 } = s2;\n" +
  "    this.inlineNamespace = null, this.resolution = t2, this.resolutionString = o2, this.namespaceExportName = a2, this.assertions = l2;\n" +
  "    const h2 = [...Gr[c2] || []];\n" +
  "    let u2;\n" +
  "    ({ helper: u2, mechanism: this.mechanism } = this.getDynamicImportMechanismAndHelper(t2, e4, s2, i2, n2)), u2 && h2.push(u2), h2.length > 0 && this.scope.addAccessedGlobals(h2, r2);\n" +
  "  }\n" +
  "  setInternalResolution(e4) {\n" +
  "    this.inlineNamespace = e4;\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "  getDynamicImportMechanismAndHelper(e4, t2, { compact: s2, dynamicImportFunction: i2, dynamicImportInCjs: n2, format: r2, generatedCode: { arrowFunctions: o2 }, interop: a2 }, { _: l2, getDirectReturnFunction: c2, getDirectReturnIifeLeft: h2 }, u2) {\n" +
  "    const d2 = u2.hookFirstSync(\"renderDynamicImport\", [{ customResolution: \"string\" == typeof this.resolution ? this.resolution : null, format: r2, moduleId: this.context.module.id, targetModuleId: this.resolution && \"string\" != typeof this.resolution ? this.resolution.id : null }]);\n" +
  "    if (d2)\n" +
  "      return { helper: null, mechanism: d2 };\n" +
  "    const p2 = !this.resolution || \"string\" == typeof this.resolution;\n" +
  "    switch (r2) {\n" +
  "      case \"cjs\": {\n" +
  "        if (n2 && (!e4 || \"string\" == typeof e4 || e4 instanceof Jt))\n" +
  "          return { helper: null, mechanism: null };\n" +
  "        const s3 = Ur(e4, t2, a2);\n" +
  "        let i3 = \"require(\", r3 = \")\";\n" +
  "        s3 && (i3 = `/*#__PURE__*/\u{24}{s3}(\u{24}{i3}`, r3 += \")\");\n" +
  "        const [l3, u3] = c2([], { functionReturn: true, lineBreakIndent: null, name: null });\n" +
  "        return i3 = `Promise.resolve().then(\u{24}{l3}\u{24}{i3}`, r3 += `\u{24}{u3})`, !o2 && p2 && (i3 = h2([\"t\"], `\u{24}{i3}t\u{24}{r3}`, { needsArrowReturnParens: false, needsWrappedFunction: true }), r3 = \")\"), { helper: s3, mechanism: { left: i3, right: r3 } };\n" +
  "      }\n" +
  "      case \"amd\": {\n" +
  "        const i3 = s2 ? \"c\" : \"resolve\", n3 = s2 ? \"e\" : \"reject\", r3 = Ur(e4, t2, a2), [u3, d3] = c2([\"m\"], { functionReturn: false, lineBreakIndent: null, name: null }), f2 = r3 ? `\u{24}{u3}\u{24}{i3}(/*#__PURE__*/\u{24}{r3}(m))\u{24}{d3}` : i3, [m2, g2] = c2([i3, n3], { functionReturn: false, lineBreakIndent: null, name: null });\n" +
  "        let y2 = `new Promise(\u{24}{m2}require([`, x2 = `],\u{24}{l2}\u{24}{f2},\u{24}{l2}\u{24}{n3})\u{24}{g2})`;\n" +
  "        return !o2 && p2 && (y2 = h2([\"t\"], `\u{24}{y2}t\u{24}{x2}`, { needsArrowReturnParens: false, needsWrappedFunction: true }), x2 = \")\"), { helper: r3, mechanism: { left: y2, right: x2 } };\n" +
  "      }\n" +
  "      case \"system\":\n" +
  "        return { helper: null, mechanism: { left: \"module.import(\", right: \")\" } };\n" +
  "      case \"es\":\n" +
  "        if (i2)\n" +
  "          return { helper: null, mechanism: { left: `\u{24}{i2}(`, right: \")\" } };\n" +
  "    }\n" +
  "    return { helper: null, mechanism: null };\n" +
  "  }\n" +
  "}, ImportNamespaceSpecifier: qr, ImportSpecifier: class extends ei {\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "}, LabeledStatement: class extends ei {\n" +
  "  hasEffects(e4) {\n" +
  "    const t2 = e4.brokenFlow;\n" +
  "    return e4.ignore.labels.add(this.label.name), !!this.body.hasEffects(e4) || (e4.ignore.labels.delete(this.label.name), e4.includedLabels.has(this.label.name) && (e4.includedLabels.delete(this.label.name), e4.brokenFlow = t2), false);\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.included = true;\n" +
  "    const s2 = e4.brokenFlow;\n" +
  "    this.body.include(e4, t2), (t2 || e4.includedLabels.has(this.label.name)) && (this.label.include(), e4.includedLabels.delete(this.label.name), e4.brokenFlow = s2);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    this.label.included ? this.label.render(e4, t2) : e4.remove(this.start, yn(e4.original, mn(e4.original, \":\", this.label.end) + 1)), this.body.render(e4, t2);\n" +
  "  }\n" +
  "}, Literal: Bn, LogicalExpression: class extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.expressionsToBeDeoptimized = [], this.isBranchResolutionAnalysed = false, this.usedBranch = null;\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    this.left.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2), this.right.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  deoptimizeCache() {\n" +
  "    if (this.usedBranch) {\n" +
  "      const e4 = this.usedBranch === this.left ? this.right : this.left;\n" +
  "      this.usedBranch = null, e4.deoptimizePath(Q);\n" +
  "      const { context: t2, expressionsToBeDeoptimized: s2 } = this;\n" +
  "      this.expressionsToBeDeoptimized = ye;\n" +
  "      for (const e5 of s2)\n" +
  "        e5.deoptimizeCache();\n" +
  "      t2.requestTreeshakingPass();\n" +
  "    }\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    const t2 = this.getUsedBranch();\n" +
  "    t2 ? t2.deoptimizePath(e4) : (this.left.deoptimizePath(e4), this.right.deoptimizePath(e4));\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    const i2 = this.getUsedBranch();\n" +
  "    return i2 ? (this.expressionsToBeDeoptimized.push(s2), i2.getLiteralValueAtPath(e4, t2, s2)) : ne;\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    const n2 = this.getUsedBranch();\n" +
  "    return n2 ? (this.expressionsToBeDeoptimized.push(i2), n2.getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2)) : [new er([this.left.getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2)[0], this.right.getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2)[0]]), false];\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    return !!this.left.hasEffects(e4) || this.getUsedBranch() !== this.left && this.right.hasEffects(e4);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    const i2 = this.getUsedBranch();\n" +
  "    return i2 ? i2.hasEffectsOnInteractionAtPath(e4, t2, s2) : this.left.hasEffectsOnInteractionAtPath(e4, t2, s2) || this.right.hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.included = true;\n" +
  "    const s2 = this.getUsedBranch();\n" +
  "    t2 || s2 === this.right && this.left.shouldBeIncluded(e4) || !s2 ? (this.left.include(e4, t2), this.right.include(e4, t2)) : s2.include(e4, t2);\n" +
  "  }\n" +
  "  render(e4, t2, { isCalleeOfRenderedParent: s2, preventASI: i2, renderedParentType: n2, renderedSurroundingElement: r2 } = me) {\n" +
  "    if (this.left.included && this.right.included)\n" +
  "      this.left.render(e4, t2, { preventASI: i2, renderedSurroundingElement: r2 }), this.right.render(e4, t2);\n" +
  "    else {\n" +
  "      const o2 = mn(e4.original, this.operator, this.left.end);\n" +
  "      if (this.right.included) {\n" +
  "        const t3 = yn(e4.original, o2 + 2);\n" +
  "        e4.remove(this.start, t3), i2 && vn(e4, t3, this.right.start);\n" +
  "      } else\n" +
  "        e4.remove(o2, this.end);\n" +
  "      pn(this, e4), this.getUsedBranch().render(e4, t2, { isCalleeOfRenderedParent: s2, preventASI: i2, renderedParentType: n2 || this.parent.type, renderedSurroundingElement: r2 || this.parent.type });\n" +
  "    }\n" +
  "  }\n" +
  "  getUsedBranch() {\n" +
  "    if (!this.isBranchResolutionAnalysed) {\n" +
  "      this.isBranchResolutionAnalysed = true;\n" +
  "      const e4 = this.left.getLiteralValueAtPath(X, se, this);\n" +
  "      if (\"symbol\" == typeof e4)\n" +
  "        return null;\n" +
  "      this.usedBranch = \"||\" === this.operator && e4 || \"&&\" === this.operator && !e4 || \"??\" === this.operator && null != e4 ? this.left : this.right;\n" +
  "    }\n" +
  "    return this.usedBranch;\n" +
  "  }\n" +
  "}, MemberExpression: jn, MetaProperty: class extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.metaProperty = null, this.preliminaryChunkId = null, this.referenceId = null;\n" +
  "  }\n" +
  "  getReferencedFileName(e4) {\n" +
  "    const { meta: { name: t2 }, metaProperty: s2 } = this;\n" +
  "    return t2 === Kr && (s2 == null ? void 0 : s2.startsWith(Hr)) ? e4.getFileName(s2.slice(16)) : null;\n" +
  "  }\n" +
  "  hasEffects() {\n" +
  "    return false;\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, { type: t2 }) {\n" +
  "    return e4.length > 1 || 0 !== t2;\n" +
  "  }\n" +
  "  include() {\n" +
  "    if (!this.included && (this.included = true, this.meta.name === Kr)) {\n" +
  "      this.context.addImportMeta(this);\n" +
  "      const e4 = this.parent, t2 = this.metaProperty = e4 instanceof jn && \"string\" == typeof e4.propertyKey ? e4.propertyKey : null;\n" +
  "      (t2 == null ? void 0 : t2.startsWith(Hr)) && (this.referenceId = t2.slice(16));\n" +
  "    }\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    var _a2;\n" +
  "    const { format: s2, pluginDriver: i2, snippets: n2 } = t2, { context: { module: r2 }, meta: { name: o2 }, metaProperty: a2, parent: l2, preliminaryChunkId: c2, referenceId: h2, start: u2, end: d2 } = this, { id: p2 } = r2;\n" +
  "    if (o2 !== Kr)\n" +
  "      return;\n" +
  "    const f2 = c2;\n" +
  "    if (h2) {\n" +
  "      const t3 = i2.getFileName(h2), n3 = P(_(\u{24}(f2), t3)), r3 = i2.hookFirstSync(\"resolveFileUrl\", [{ chunkId: f2, fileName: t3, format: s2, moduleId: p2, referenceId: h2, relativePath: n3 }]) || no[s2](n3);\n" +
  "      return void e4.overwrite(l2.start, l2.end, r3, { contentOnly: true });\n" +
  "    }\n" +
  "    let m2 = i2.hookFirstSync(\"resolveImportMeta\", [a2, { chunkId: f2, format: s2, moduleId: p2 }]);\n" +
  "    m2 || (m2 = (_a2 = ro[s2]) == null ? void 0 : _a2.call(ro, a2, { chunkId: f2, snippets: n2 }), t2.accessedDocumentCurrentScript || (t2.accessedDocumentCurrentScript = Yr.includes(s2) && \"undefined\" !== m2)), \"string\" == typeof m2 && (l2 instanceof jn ? e4.overwrite(l2.start, l2.end, m2, { contentOnly: true }) : e4.overwrite(u2, d2, m2, { contentOnly: true }));\n" +
  "  }\n" +
  "  setResolution(e4, t2, s2) {\n" +
  "    var _a2;\n" +
  "    this.preliminaryChunkId = s2;\n" +
  "    const i2 = (((_a2 = this.metaProperty) == null ? void 0 : _a2.startsWith(Hr)) ? Qr : Xr)[e4];\n" +
  "    i2.length > 0 && this.scope.addAccessedGlobals(i2, t2);\n" +
  "  }\n" +
  "}, MethodDefinition: Yn, NewExpression: class extends ei {\n" +
  "  hasEffects(e4) {\n" +
  "    try {\n" +
  "      for (const t2 of this.arguments)\n" +
  "        if (t2.hasEffects(e4))\n" +
  "          return true;\n" +
  "      return !this.annotationPure && (this.callee.hasEffects(e4) || this.callee.hasEffectsOnInteractionAtPath(X, this.interaction, e4));\n" +
  "    } finally {\n" +
  "      this.deoptimized || this.applyDeoptimizations();\n" +
  "    }\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, { type: t2 }) {\n" +
  "    return e4.length > 0 || 0 !== t2;\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.deoptimized || this.applyDeoptimizations(), t2 ? super.include(e4, t2) : (this.included = true, this.callee.include(e4, false)), this.callee.includeCallArguments(e4, this.arguments);\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.interaction = { args: [null, ...this.arguments], type: 2, withNew: true };\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    this.callee.render(e4, t2), Vn(e4, t2, this);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true, this.callee.deoptimizeArgumentsOnInteractionAtPath(this.interaction, X, se), this.context.requestTreeshakingPass();\n" +
  "  }\n" +
  "}, ObjectExpression: class extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.objectEntity = null;\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    this.getObjectEntity().deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  deoptimizeCache() {\n" +
  "    this.getObjectEntity().deoptimizeAllProperties();\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    this.getObjectEntity().deoptimizePath(e4);\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    return this.getObjectEntity().getLiteralValueAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    return this.getObjectEntity().getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return this.getObjectEntity().hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  render(e4, t2, { renderedSurroundingElement: s2 } = me) {\n" +
  "    super.render(e4, t2), s2 !== Rs && s2 !== ks || (e4.appendRight(this.start, \"(\"), e4.prependLeft(this.end, \")\"));\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "  getObjectEntity() {\n" +
  "    if (null !== this.objectEntity)\n" +
  "      return this.objectEntity;\n" +
  "    let e4 = ui;\n" +
  "    const t2 = [];\n" +
  "    for (const s2 of this.properties) {\n" +
  "      if (s2 instanceof ti) {\n" +
  "        t2.push({ key: q, kind: \"init\", property: s2 });\n" +
  "        continue;\n" +
  "      }\n" +
  "      let i2;\n" +
  "      if (s2.computed) {\n" +
  "        const e5 = s2.key.getLiteralValueAtPath(X, se, this);\n" +
  "        if (\"symbol\" == typeof e5) {\n" +
  "          t2.push({ key: q, kind: s2.kind, property: s2 });\n" +
  "          continue;\n" +
  "        }\n" +
  "        i2 = String(e5);\n" +
  "      } else if (i2 = s2.key instanceof hn ? s2.key.name : String(s2.key.value), \"__proto__\" === i2 && \"init\" === s2.kind) {\n" +
  "        e4 = s2.value instanceof Bn && null === s2.value.value ? null : s2.value;\n" +
  "        continue;\n" +
  "      }\n" +
  "      t2.push({ key: i2, kind: s2.kind, property: s2 });\n" +
  "    }\n" +
  "    return this.objectEntity = new li(t2, e4);\n" +
  "  }\n" +
  "}, ObjectPattern: _n, PrivateIdentifier: class extends ei {\n" +
  "}, Program: oo, Property: class extends Kn {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.declarationInit = null;\n" +
  "  }\n" +
  "  declare(e4, t2) {\n" +
  "    return this.declarationInit = t2, this.value.declare(e4, ae);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    this.deoptimized || this.applyDeoptimizations();\n" +
  "    const t2 = this.context.options.treeshake.propertyReadSideEffects;\n" +
  "    return \"ObjectPattern\" === this.parent.type && \"always\" === t2 || this.key.hasEffects(e4) || this.value.hasEffects(e4);\n" +
  "  }\n" +
  "  markDeclarationReached() {\n" +
  "    this.value.markDeclarationReached();\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    this.shorthand || this.key.render(e4, t2), this.value.render(e4, t2, { isShorthandProperty: this.shorthand });\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true, null !== this.declarationInit && (this.declarationInit.deoptimizePath([q, q]), this.context.requestTreeshakingPass());\n" +
  "  }\n" +
  "}, PropertyDefinition: class extends ei {\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    var _a2;\n" +
  "    (_a2 = this.value) == null ? void 0 : _a2.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    var _a2;\n" +
  "    (_a2 = this.value) == null ? void 0 : _a2.deoptimizePath(e4);\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    return this.value ? this.value.getLiteralValueAtPath(e4, t2, s2) : ne;\n" +
  "  }\n" +
  "  getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) {\n" +
  "    return this.value ? this.value.getReturnExpressionWhenCalledAtPath(e4, t2, s2, i2) : le;\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    var _a2;\n" +
  "    return this.key.hasEffects(e4) || this.static && !!((_a2 = this.value) == null ? void 0 : _a2.hasEffects(e4));\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return !this.value || this.value.hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "  }\n" +
  "}, RestElement: In, ReturnStatement: class extends ei {\n" +
  "  hasEffects(e4) {\n" +
  "    var _a2;\n" +
  "    return !(e4.ignore.returnYield && !((_a2 = this.argument) == null ? void 0 : _a2.hasEffects(e4))) || (e4.brokenFlow = true, false);\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    var _a2;\n" +
  "    this.included = true, (_a2 = this.argument) == null ? void 0 : _a2.include(e4, t2), e4.brokenFlow = true;\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.scope.addReturnExpression(this.argument || ae);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    this.argument && (this.argument.render(e4, t2, { preventASI: true }), this.argument.start === this.start + 6 && e4.prependLeft(this.start + 6, \" \"));\n" +
  "  }\n" +
  "}, SequenceExpression: class extends ei {\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    this.expressions[this.expressions.length - 1].deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    this.expressions[this.expressions.length - 1].deoptimizePath(e4);\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    return this.expressions[this.expressions.length - 1].getLiteralValueAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    for (const t2 of this.expressions)\n" +
  "      if (t2.hasEffects(e4))\n" +
  "        return true;\n" +
  "    return false;\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return this.expressions[this.expressions.length - 1].hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.included = true;\n" +
  "    const s2 = this.expressions[this.expressions.length - 1];\n" +
  "    for (const i2 of this.expressions)\n" +
  "      (t2 || i2 === s2 && !(this.parent instanceof An) || i2.shouldBeIncluded(e4)) && i2.include(e4, t2);\n" +
  "  }\n" +
  "  render(e4, t2, { renderedParentType: s2, isCalleeOfRenderedParent: i2, preventASI: n2 } = me) {\n" +
  "    let r2 = 0, o2 = null;\n" +
  "    const a2 = this.expressions[this.expressions.length - 1];\n" +
  "    for (const { node: l2, separator: c2, start: h2, end: u2 } of bn(this.expressions, e4, this.start, this.end))\n" +
  "      if (l2.included)\n" +
  "        if (r2++, o2 = c2, 1 === r2 && n2 && vn(e4, h2, l2.start), 1 === r2) {\n" +
  "          const n3 = s2 || this.parent.type;\n" +
  "          l2.render(e4, t2, { isCalleeOfRenderedParent: i2 && l2 === a2, renderedParentType: n3, renderedSurroundingElement: n3 });\n" +
  "        } else\n" +
  "          l2.render(e4, t2);\n" +
  "      else\n" +
  "        dn(l2, e4, h2, u2);\n" +
  "    o2 && e4.remove(o2, this.end);\n" +
  "  }\n" +
  "}, SpreadElement: ti, StaticBlock: class extends ei {\n" +
  "  createScope(e4) {\n" +
  "    this.scope = new Sn(e4);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    for (const t2 of this.body)\n" +
  "      if (t2.hasEffects(e4))\n" +
  "        return true;\n" +
  "    return false;\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.included = true;\n" +
  "    for (const s2 of this.body)\n" +
  "      (t2 || s2.shouldBeIncluded(e4)) && s2.include(e4, t2);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    if (this.body.length > 0) {\n" +
  "      const s2 = mn(e4.original.slice(this.start, this.end), \"{\") + 1;\n" +
  "      En(this.body, e4, this.start + s2, this.end - 1, t2);\n" +
  "    } else\n" +
  "      super.render(e4, t2);\n" +
  "  }\n" +
  "}, Super: class extends ei {\n" +
  "  bind() {\n" +
  "    this.variable = this.scope.findVariable(\"this\");\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    this.variable.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    this.variable.deoptimizePath(e4);\n" +
  "  }\n" +
  "  include() {\n" +
  "    this.included || (this.included = true, this.context.includeVariableInModule(this.variable));\n" +
  "  }\n" +
  "}, SwitchCase: ao, SwitchStatement: class extends ei {\n" +
  "  createScope(e4) {\n" +
  "    this.parentScope = e4, this.scope = new Sn(e4);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    if (this.discriminant.hasEffects(e4))\n" +
  "      return true;\n" +
  "    const { brokenFlow: t2, hasBreak: s2, ignore: i2 } = e4, { breaks: n2 } = i2;\n" +
  "    i2.breaks = true, e4.hasBreak = false;\n" +
  "    let r2 = true;\n" +
  "    for (const s3 of this.cases) {\n" +
  "      if (s3.hasEffects(e4))\n" +
  "        return true;\n" +
  "      r2 && (r2 = e4.brokenFlow && !e4.hasBreak), e4.hasBreak = false, e4.brokenFlow = t2;\n" +
  "    }\n" +
  "    return null !== this.defaultCase && (e4.brokenFlow = r2), i2.breaks = n2, e4.hasBreak = s2, false;\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.included = true, this.discriminant.include(e4, t2);\n" +
  "    const { brokenFlow: s2, hasBreak: i2 } = e4;\n" +
  "    e4.hasBreak = false;\n" +
  "    let n2 = true, r2 = t2 || null !== this.defaultCase && this.defaultCase < this.cases.length - 1;\n" +
  "    for (let i3 = this.cases.length - 1; i3 >= 0; i3--) {\n" +
  "      const o2 = this.cases[i3];\n" +
  "      if (o2.included && (r2 = true), !r2) {\n" +
  "        const e5 = is();\n" +
  "        e5.ignore.breaks = true, r2 = o2.hasEffects(e5);\n" +
  "      }\n" +
  "      r2 ? (o2.include(e4, t2), n2 && (n2 = e4.brokenFlow && !e4.hasBreak), e4.hasBreak = false, e4.brokenFlow = s2) : n2 = s2;\n" +
  "    }\n" +
  "    r2 && null !== this.defaultCase && (e4.brokenFlow = n2), e4.hasBreak = i2;\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    for (let e4 = 0; e4 < this.cases.length; e4++)\n" +
  "      if (null === this.cases[e4].test)\n" +
  "        return void (this.defaultCase = e4);\n" +
  "    this.defaultCase = null;\n" +
  "  }\n" +
  "  parseNode(e4) {\n" +
  "    this.discriminant = new (this.context.getNodeConstructor(e4.discriminant.type))(e4.discriminant, this, this.parentScope), super.parseNode(e4);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    this.discriminant.render(e4, t2), this.cases.length > 0 && En(this.cases, e4, this.cases[0].start, this.end - 1, t2);\n" +
  "  }\n" +
  "}, TaggedTemplateExpression: class extends Gn {\n" +
  "  bind() {\n" +
  "    if (super.bind(), this.tag.type === Os) {\n" +
  "      const e4 = this.tag.name;\n" +
  "      this.scope.findVariable(e4).isNamespace && this.context.log(Ae, Ot(e4), this.start);\n" +
  "    }\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    try {\n" +
  "      for (const t2 of this.quasi.expressions)\n" +
  "        if (t2.hasEffects(e4))\n" +
  "          return true;\n" +
  "      return this.tag.hasEffects(e4) || this.tag.hasEffectsOnInteractionAtPath(X, this.interaction, e4);\n" +
  "    } finally {\n" +
  "      this.deoptimized || this.applyDeoptimizations();\n" +
  "    }\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.deoptimized || this.applyDeoptimizations(), t2 ? super.include(e4, t2) : (this.included = true, this.tag.include(e4, t2), this.quasi.include(e4, t2)), this.tag.includeCallArguments(e4, this.args);\n" +
  "    const [s2] = this.getReturnExpression();\n" +
  "    s2.included || s2.include(e4, false);\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.args = [ae, ...this.quasi.expressions], this.interaction = { args: [this.tag instanceof jn && !this.tag.variable ? this.tag.object : null, ...this.args], type: 2, withNew: false };\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    this.tag.render(e4, t2, { isCalleeOfRenderedParent: true }), this.quasi.render(e4, t2);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true, this.tag.deoptimizeArgumentsOnInteractionAtPath(this.interaction, X, se), this.context.requestTreeshakingPass();\n" +
  "  }\n" +
  "  getReturnExpression(e4 = se) {\n" +
  "    return null === this.returnExpression ? (this.returnExpression = le, this.returnExpression = this.tag.getReturnExpressionWhenCalledAtPath(X, this.interaction, e4, this)) : this.returnExpression;\n" +
  "  }\n" +
  "}, TemplateElement: class extends ei {\n" +
  "  bind() {\n" +
  "  }\n" +
  "  hasEffects() {\n" +
  "    return false;\n" +
  "  }\n" +
  "  include() {\n" +
  "    this.included = true;\n" +
  "  }\n" +
  "  parseNode(e4) {\n" +
  "    this.value = e4.value, super.parseNode(e4);\n" +
  "  }\n" +
  "  render() {\n" +
  "  }\n" +
  "}, TemplateLiteral: lo, ThisExpression: class extends ei {\n" +
  "  bind() {\n" +
  "    this.variable = this.scope.findVariable(\"this\");\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    this.variable.deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    this.variable.deoptimizePath(e4);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    return 0 === e4.length ? 0 !== t2.type : this.variable.hasEffectsOnInteractionAtPath(e4, t2, s2);\n" +
  "  }\n" +
  "  include() {\n" +
  "    this.included || (this.included = true, this.context.includeVariableInModule(this.variable));\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.alias = this.scope.findLexicalBoundary() instanceof uo ? this.context.moduleContext : null, \"undefined\" === this.alias && this.context.log(Ae, { code: \"THIS_IS_UNDEFINED\", message: \"The 'this' keyword is equivalent to 'undefined' at the top level of an ES module, and has been rewritten\", url: De(\"troubleshooting/#error-this-is-undefined\") }, this.start);\n" +
  "  }\n" +
  "  render(e4) {\n" +
  "    null !== this.alias && e4.overwrite(this.start, this.end, this.alias, { contentOnly: false, storeName: true });\n" +
  "  }\n" +
  "}, ThrowStatement: class extends ei {\n" +
  "  hasEffects() {\n" +
  "    return true;\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.included = true, this.argument.include(e4, t2), e4.brokenFlow = true;\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    this.argument.render(e4, t2, { preventASI: true }), this.argument.start === this.start + 5 && e4.prependLeft(this.start + 5, \" \");\n" +
  "  }\n" +
  "}, TryStatement: class extends ei {\n" +
  "  constructor() {\n" +
  "    super(...arguments), this.directlyIncluded = false, this.includedLabelsAfterBlock = null;\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    var _a2;\n" +
  "    return (this.context.options.treeshake.tryCatchDeoptimization ? this.block.body.length > 0 : this.block.hasEffects(e4)) || !!((_a2 = this.finalizer) == null ? void 0 : _a2.hasEffects(e4));\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    var _a2, _b;\n" +
  "    const s2 = (_a2 = this.context.options.treeshake) == null ? void 0 : _a2.tryCatchDeoptimization, { brokenFlow: i2, includedLabels: n2 } = e4;\n" +
  "    if (this.directlyIncluded && s2) {\n" +
  "      if (this.includedLabelsAfterBlock)\n" +
  "        for (const e5 of this.includedLabelsAfterBlock)\n" +
  "          n2.add(e5);\n" +
  "    } else\n" +
  "      this.included = true, this.directlyIncluded = true, this.block.include(e4, s2 ? Js : t2), n2.size > 0 && (this.includedLabelsAfterBlock = [...n2]), e4.brokenFlow = i2;\n" +
  "    null !== this.handler && (this.handler.include(e4, t2), e4.brokenFlow = i2), (_b = this.finalizer) == null ? void 0 : _b.include(e4, t2);\n" +
  "  }\n" +
  "}, UnaryExpression: class extends ei {\n" +
  "  getLiteralValueAtPath(e4, t2, s2) {\n" +
  "    if (e4.length > 0)\n" +
  "      return ne;\n" +
  "    const i2 = this.argument.getLiteralValueAtPath(X, t2, s2);\n" +
  "    return \"symbol\" == typeof i2 ? ne : po[this.operator](i2);\n" +
  "  }\n" +
  "  hasEffects(e4) {\n" +
  "    return this.deoptimized || this.applyDeoptimizations(), !(\"typeof\" === this.operator && this.argument instanceof hn) && (this.argument.hasEffects(e4) || \"delete\" === this.operator && this.argument.hasEffectsOnInteractionAtPath(X, ue, e4));\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, { type: t2 }) {\n" +
  "    return 0 !== t2 || e4.length > (\"void\" === this.operator ? 0 : 1);\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    this.deoptimized = true, \"delete\" === this.operator && (this.argument.deoptimizePath(X), this.context.requestTreeshakingPass());\n" +
  "  }\n" +
  "}, UnknownNode: class extends ei {\n" +
  "  hasEffects() {\n" +
  "    return true;\n" +
  "  }\n" +
  "  include(e4) {\n" +
  "    super.include(e4, true);\n" +
  "  }\n" +
  "}, UpdateExpression: class extends ei {\n" +
  "  hasEffects(e4) {\n" +
  "    return this.deoptimized || this.applyDeoptimizations(), this.argument.hasEffectsAsAssignmentTarget(e4, true);\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, { type: t2 }) {\n" +
  "    return e4.length > 1 || 0 !== t2;\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.deoptimized || this.applyDeoptimizations(), this.included = true, this.argument.includeAsAssignmentTarget(e4, t2, true);\n" +
  "  }\n" +
  "  initialise() {\n" +
  "    this.argument.setAssignedValue(ae);\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    const { exportNamesByVariable: s2, format: i2, snippets: { _: n2 } } = t2;\n" +
  "    if (this.argument.render(e4, t2), \"system\" === i2) {\n" +
  "      const i3 = this.argument.variable, r2 = s2.get(i3);\n" +
  "      if (r2)\n" +
  "        if (this.prefix)\n" +
  "          1 === r2.length ? \u{24}n(i3, this.start, this.end, e4, t2) : Nn(i3, this.start, this.end, this.parent.type !== Rs, e4, t2);\n" +
  "        else {\n" +
  "          const s3 = this.operator[0];\n" +
  "          !function(e5, t3, s4, i4, n3, r3, o2) {\n" +
  "            const { _: a2 } = r3.snippets;\n" +
  "            n3.prependRight(t3, `\u{24}{Cn([e5], r3, o2)},\u{24}{a2}`), i4 && (n3.prependRight(t3, \"(\"), n3.appendLeft(s4, \")\"));\n" +
  "          }(i3, this.start, this.end, this.parent.type !== Rs, e4, t2, `\u{24}{n2}\u{24}{s3}\u{24}{n2}1`);\n" +
  "        }\n" +
  "    }\n" +
  "  }\n" +
  "  applyDeoptimizations() {\n" +
  "    if (this.deoptimized = true, this.argument.deoptimizePath(X), this.argument instanceof hn) {\n" +
  "      this.scope.findVariable(this.argument.name).isReassigned = true;\n" +
  "    }\n" +
  "    this.context.requestTreeshakingPass();\n" +
  "  }\n" +
  "}, VariableDeclaration: fo, VariableDeclarator: jr, WhileStatement: class extends ei {\n" +
  "  hasEffects(e4) {\n" +
  "    return !!this.test.hasEffects(e4) || tr(e4, this.body);\n" +
  "  }\n" +
  "  include(e4, t2) {\n" +
  "    this.included = true, this.test.include(e4, t2), sr(e4, this.body, t2);\n" +
  "  }\n" +
  "}, YieldExpression: class extends ei {\n" +
  "  hasEffects(e4) {\n" +
  "    var _a2;\n" +
  "    return this.deoptimized || this.applyDeoptimizations(), !(e4.ignore.returnYield && !((_a2 = this.argument) == null ? void 0 : _a2.hasEffects(e4)));\n" +
  "  }\n" +
  "  render(e4, t2) {\n" +
  "    this.argument && (this.argument.render(e4, t2, { preventASI: true }), this.argument.start === this.start + 5 && e4.prependLeft(this.start + 5, \" \"));\n" +
  "  }\n" +
  "} }, go = \"_missingExportShim\";\n" +
  "class yo extends pe {\n" +
  "  constructor(e4) {\n" +
  "    super(go), this.module = e4;\n" +
  "  }\n" +
  "  include() {\n" +
  "    super.include(), this.module.needsExportShim = true;\n" +
  "  }\n" +
  "}\n" +
  "class xo extends pe {\n" +
  "  constructor(e4) {\n" +
  "    super(e4.getModuleName()), this.memberVariables = null, this.mergedNamespaces = [], this.referencedEarly = false, this.references = [], this.context = e4, this.module = e4.module;\n" +
  "  }\n" +
  "  addReference(e4) {\n" +
  "    this.references.push(e4), this.name = e4.name;\n" +
  "  }\n" +
  "  deoptimizeArgumentsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    var _a2;\n" +
  "    if (t2.length > 1 || 1 === t2.length && 2 === e4.type) {\n" +
  "      const i2 = t2[0];\n" +
  "      \"string\" == typeof i2 ? (_a2 = this.getMemberVariables()[i2]) == null ? void 0 : _a2.deoptimizeArgumentsOnInteractionAtPath(e4, t2.slice(1), s2) : ce(e4);\n" +
  "    }\n" +
  "  }\n" +
  "  deoptimizePath(e4) {\n" +
  "    var _a2;\n" +
  "    if (e4.length > 1) {\n" +
  "      const t2 = e4[0];\n" +
  "      \"string\" == typeof t2 && ((_a2 = this.getMemberVariables()[t2]) == null ? void 0 : _a2.deoptimizePath(e4.slice(1)));\n" +
  "    }\n" +
  "  }\n" +
  "  getLiteralValueAtPath(e4) {\n" +
  "    return e4[0] === Y ? \"Module\" : ne;\n" +
  "  }\n" +
  "  getMemberVariables() {\n" +
  "    if (this.memberVariables)\n" +
  "      return this.memberVariables;\n" +
  "    const e4 = /* @__PURE__ */ Object.create(null), t2 = [...this.context.getExports(), ...this.context.getReexports()].sort();\n" +
  "    for (const s2 of t2)\n" +
  "      if (\"*\" !== s2[0] && s2 !== this.module.info.syntheticNamedExports) {\n" +
  "        const t3 = this.context.traceExport(s2);\n" +
  "        t3 && (e4[s2] = t3);\n" +
  "      }\n" +
  "    return this.memberVariables = e4;\n" +
  "  }\n" +
  "  hasEffectsOnInteractionAtPath(e4, t2, s2) {\n" +
  "    const { type: i2 } = t2;\n" +
  "    if (0 === e4.length)\n" +
  "      return true;\n" +
  "    if (1 === e4.length && 2 !== i2)\n" +
  "      return 1 === i2;\n" +
  "    const n2 = e4[0];\n" +
  "    if (\"string\" != typeof n2)\n" +
  "      return true;\n" +
  "    const r2 = this.getMemberVariables()[n2];\n" +
  "    return !r2 || r2.hasEffectsOnInteractionAtPath(e4.slice(1), t2, s2);\n" +
  "  }\n" +
  "  include() {\n" +
  "    this.included = true, this.context.includeAllExports();\n" +
  "  }\n" +
  "  prepare(e4) {\n" +
  "    this.mergedNamespaces.length > 0 && this.module.scope.addAccessedGlobals([Er], e4);\n" +
  "  }\n" +
  "  renderBlock(e4) {\n" +
  "    const { exportNamesByVariable: t2, format: s2, freeze: i2, indent: n2, namespaceToStringTag: r2, snippets: { _: o2, cnst: a2, getObject: l2, getPropertyAccess: c2, n: h2, s: u2 } } = e4, d2 = this.getMemberVariables(), p2 = Object.entries(d2).filter(([e5, t3]) => t3.included).map(([e5, t3]) => this.referencedEarly || t3.isReassigned || t3 === this ? [null, `get \u{24}{e5}\u{24}{o2}()\u{24}{o2}{\u{24}{o2}return \u{24}{t3.getName(c2)}\u{24}{u2}\u{24}{o2}}`] : [e5, t3.getName(c2)]);\n" +
  "    p2.unshift([null, `__proto__:\u{24}{o2}null`]);\n" +
  "    let f2 = l2(p2, { lineBreakIndent: { base: \"\", t: n2 } });\n" +
  "    if (this.mergedNamespaces.length > 0) {\n" +
  "      const e5 = this.mergedNamespaces.map((e6) => e6.getName(c2));\n" +
  "      f2 = `/*#__PURE__*/\u{24}{Er}(\u{24}{f2},\u{24}{o2}[\u{24}{e5.join(`,\u{24}{o2}`)}])`;\n" +
  "    } else\n" +
  "      r2 && (f2 = `/*#__PURE__*/Object.defineProperty(\u{24}{f2},\u{24}{o2}Symbol.toStringTag,\u{24}{o2}\u{24}{zr(l2)})`), i2 && (f2 = `/*#__PURE__*/Object.freeze(\u{24}{f2})`);\n" +
  "    return f2 = `\u{24}{a2} \u{24}{this.getName(c2)}\u{24}{o2}=\u{24}{o2}\u{24}{f2};`, \"system\" === s2 && t2.has(this) && (f2 += `\u{24}{h2}\u{24}{Cn([this], e4)};`), f2;\n" +
  "  }\n" +
  "  renderFirst() {\n" +
  "    return this.referencedEarly;\n" +
  "  }\n" +
  "  setMergedNamespaces(e4) {\n" +
  "    this.mergedNamespaces = e4;\n" +
  "    const t2 = this.context.getModuleExecIndex();\n" +
  "    for (const e5 of this.references)\n" +
  "      if (e5.context.getModuleExecIndex() <= t2) {\n" +
  "        this.referencedEarly = true;\n" +
  "        break;\n" +
  "      }\n" +
  "  }\n" +
  "}\n" +
  "xo.prototype.isNamespace = true;\n" +
  "class Eo extends pe {\n" +
  "  constructor(e4, t2, s2) {\n" +
  "    super(t2), this.baseVariable = null, this.context = e4, this.module = e4.module, this.syntheticNamespace = s2;\n" +
  "  }\n" +
  "  getBaseVariable() {\n" +
  "    if (this.baseVariable)\n" +
  "      return this.baseVariable;\n" +
  "    let e4 = this.syntheticNamespace;\n" +
  "    for (; e4 instanceof ho || e4 instanceof Eo; ) {\n" +
  "      if (e4 instanceof ho) {\n" +
  "        const t2 = e4.getOriginalVariable();\n" +
  "        if (t2 === e4)\n" +
  "          break;\n" +
  "        e4 = t2;\n" +
  "      }\n" +
  "      e4 instanceof Eo && (e4 = e4.syntheticNamespace);\n" +
  "    }\n" +
  "    return this.baseVariable = e4;\n" +
  "  }\n" +
  "  getBaseVariableName() {\n" +
  "    return this.syntheticNamespace.getBaseVariableName();\n" +
  "  }\n" +
  "  getName(e4) {\n" +
  "    return `\u{24}{this.syntheticNamespace.getName(e4)}\u{24}{e4(this.name)}`;\n" +
  "  }\n" +
  "  include() {\n" +
  "    this.included = true, this.context.includeVariableInModule(this.syntheticNamespace);\n" +
  "  }\n" +
  "  setRenderNames(e4, t2) {\n" +
  "    super.setRenderNames(e4, t2);\n" +
  "  }\n" +
  "}\n" +
  "var bo;\n" +
  "!function(e4) {\n" +
  "  e4[e4.LOAD_AND_PARSE = 0] = \"LOAD_AND_PARSE\", e4[e4.ANALYSE = 1] = \"ANALYSE\", e4[e4.GENERATE = 2] = \"GENERATE\";\n" +
  "}(bo || (bo = {}));\n" +
  "const vo = /* @__PURE__ */ new WeakMap();\n" +
  "function So(e4, t2) {\n" +
  "  if (e4) {\n" +
  "    const t3 = vo.get(e4);\n" +
  "    t3 && function(e5) {\n" +
  "      void 0 === e5.encodedMappings && e5.decodedMappings && (e5.encodedMappings = i.encode(e5.decodedMappings)), e5.decodedMappings = void 0;\n" +
  "    }(t3);\n" +
  "  }\n" +
  "  if (t2)\n" +
  "    for (const e5 of t2)\n" +
  "      e5.missing || So(e5);\n" +
  "}\n" +
  "function Ao(e4) {\n" +
  "  if (!e4)\n" +
  "    return null;\n" +
  "  if (\"string\" == typeof e4 && (e4 = JSON.parse(e4)), !e4.mappings)\n" +
  "    return { mappings: [], names: [], sources: [], version: 3 };\n" +
  "  const t2 = e4.mappings, s2 = Array.isArray(t2), n2 = { decodedMappings: s2 ? t2 : void 0, encodedMappings: s2 ? void 0 : t2 }, r2 = { ...e4, get mappings() {\n" +
  "    return n2.decodedMappings || (n2.decodedMappings = n2.encodedMappings ? i.decode(n2.encodedMappings) : [], n2.encodedMappings = void 0), n2.decodedMappings;\n" +
  "  } };\n" +
  "  return vo.set(r2, n2), r2;\n" +
  "}\n" +
  "function ko(e4) {\n" +
  "  return e4.id;\n" +
  "}\n" +
  "const Io = (e4) => {\n" +
  "  const t2 = e4.key;\n" +
  "  return t2 && (t2.name || t2.value);\n" +
  "};\n" +
  "function wo(e4, t2) {\n" +
  "  const s2 = Object.keys(e4);\n" +
  "  return s2.length !== Object.keys(t2).length || s2.some((s3) => e4[s3] !== t2[s3]);\n" +
  "}\n" +
  "var Po = \"performance\" in (\"undefined\" == typeof globalThis ? \"undefined\" == typeof window ? {} : window : globalThis) ? performance : { now: () => 0 }, Co = { memoryUsage: () => ({ heapUsed: 0 }) };\n" +
  "let \u{24}o = /* @__PURE__ */ new Map();\n" +
  "function No(e4, t2) {\n" +
  "  switch (t2) {\n" +
  "    case 1:\n" +
  "      return `# \u{24}{e4}`;\n" +
  "    case 2:\n" +
  "      return `## \u{24}{e4}`;\n" +
  "    case 3:\n" +
  "      return e4;\n" +
  "    default:\n" +
  "      return `\u{24}{\"  \".repeat(t2 - 4)}- \u{24}{e4}`;\n" +
  "  }\n" +
  "}\n" +
  "function _o(e4, t2 = 3) {\n" +
  "  e4 = No(e4, t2);\n" +
  "  const s2 = Co.memoryUsage().heapUsed, i2 = Po.now(), n2 = \u{24}o.get(e4);\n" +
  "  void 0 === n2 ? \u{24}o.set(e4, { memory: 0, startMemory: s2, startTime: i2, time: 0, totalMemory: 0 }) : (n2.startMemory = s2, n2.startTime = i2);\n" +
  "}\n" +
  "function Ro(e4, t2 = 3) {\n" +
  "  e4 = No(e4, t2);\n" +
  "  const s2 = \u{24}o.get(e4);\n" +
  "  if (void 0 !== s2) {\n" +
  "    const e5 = Co.memoryUsage().heapUsed;\n" +
  "    s2.memory += e5 - s2.startMemory, s2.time += Po.now() - s2.startTime, s2.totalMemory = Math.max(s2.totalMemory, e5);\n" +
  "  }\n" +
  "}\n" +
  "function Mo() {\n" +
  "  const e4 = {};\n" +
  "  for (const [t2, { memory: s2, time: i2, totalMemory: n2 }] of \u{24}o)\n" +
  "    e4[t2] = [i2, s2, n2];\n" +
  "  return e4;\n" +
  "}\n" +
  "let Oo = Ui, Do = Ui;\n" +
  "const Lo = [\"augmentChunkHash\", \"buildEnd\", \"buildStart\", \"generateBundle\", \"load\", \"moduleParsed\", \"options\", \"outputOptions\", \"renderChunk\", \"renderDynamicImport\", \"renderStart\", \"resolveDynamicImport\", \"resolveFileUrl\", \"resolveId\", \"resolveImportMeta\", \"shouldTransformCachedModule\", \"transform\", \"writeBundle\"];\n" +
  "function To(e4, t2) {\n" +
  "  if (e4._hasTimer)\n" +
  "    return e4;\n" +
  "  e4._hasTimer = true;\n" +
  "  for (const s2 of Lo)\n" +
  "    if (s2 in e4) {\n" +
  "      let i2 = `plugin \u{24}{t2}`;\n" +
  "      e4.name && (i2 += ` (\u{24}{e4.name})`), i2 += ` - \u{24}{s2}`;\n" +
  "      const n2 = function(...e5) {\n" +
  "        Oo(i2, 4);\n" +
  "        const t3 = r2.apply(this, e5);\n" +
  "        return Do(i2, 4), t3;\n" +
  "      };\n" +
  "      let r2;\n" +
  "      \"function\" == typeof e4[s2].handler ? (r2 = e4[s2].handler, e4[s2].handler = n2) : (r2 = e4[s2], e4[s2] = n2);\n" +
  "    }\n" +
  "  return e4;\n" +
  "}\n" +
  "function Vo(e4) {\n" +
  "  e4.isExecuted = true;\n" +
  "  const t2 = [e4], s2 = /* @__PURE__ */ new Set();\n" +
  "  for (const e5 of t2)\n" +
  "    for (const i2 of [...e5.dependencies, ...e5.implicitlyLoadedBefore])\n" +
  "      i2 instanceof Jt || i2.isExecuted || !i2.info.moduleSideEffects && !e5.implicitlyLoadedBefore.has(i2) || s2.has(i2.id) || (i2.isExecuted = true, s2.add(i2.id), t2.push(i2));\n" +
  "}\n" +
  "const Bo = { identifier: null, localName: go };\n" +
  "function zo(e4, t2, s2, i2, n2 = /* @__PURE__ */ new Map()) {\n" +
  "  const r2 = n2.get(t2);\n" +
  "  if (r2) {\n" +
  "    if (r2.has(e4))\n" +
  "      return i2 ? [null] : Qe((o2 = t2, a2 = e4.id, { code: rt, exporter: a2, message: `\"\u{24}{o2}\" cannot be exported from \"\u{24}{V(a2)}\" as it is a reexport that references itself.` }));\n" +
  "    r2.add(e4);\n" +
  "  } else\n" +
  "    n2.set(t2, /* @__PURE__ */ new Set([e4]));\n" +
  "  var o2, a2;\n" +
  "  return e4.getVariableForExportName(t2, { importerForSideEffects: s2, isExportAllSearch: i2, searchedNamesAndModules: n2 });\n" +
  "}\n" +
  "function Fo(e4, t2) {\n" +
  "  const s2 = U(t2.sideEffectDependenciesByVariable, e4, G);\n" +
  "  let i2 = e4;\n" +
  "  const n2 = /* @__PURE__ */ new Set([i2]);\n" +
  "  for (; ; ) {\n" +
  "    const e5 = i2.module;\n" +
  "    if (i2 = i2 instanceof ho ? i2.getDirectOriginalVariable() : i2 instanceof Eo ? i2.syntheticNamespace : null, !i2 || n2.has(i2))\n" +
  "      break;\n" +
  "    n2.add(i2), s2.add(e5);\n" +
  "    const t3 = e5.sideEffectDependenciesByVariable.get(i2);\n" +
  "    if (t3)\n" +
  "      for (const e6 of t3)\n" +
  "        s2.add(e6);\n" +
  "  }\n" +
  "  return s2;\n" +
  "}\n" +
  "class jo {\n" +
  "  constructor(e4, t2, s2, i2, n2, r2, o2, a2) {\n" +
  "    this.graph = e4, this.id = t2, this.options = s2, this.alternativeReexportModules = /* @__PURE__ */ new Map(), this.chunkFileNames = /* @__PURE__ */ new Set(), this.chunkNames = [], this.cycles = /* @__PURE__ */ new Set(), this.dependencies = /* @__PURE__ */ new Set(), this.dynamicDependencies = /* @__PURE__ */ new Set(), this.dynamicImporters = [], this.dynamicImports = [], this.execIndex = 1 / 0, this.implicitlyLoadedAfter = /* @__PURE__ */ new Set(), this.implicitlyLoadedBefore = /* @__PURE__ */ new Set(), this.importDescriptions = /* @__PURE__ */ new Map(), this.importMetas = [], this.importedFromNotTreeshaken = false, this.importers = [], this.includedDynamicImporters = [], this.includedImports = /* @__PURE__ */ new Set(), this.isExecuted = false, this.isUserDefinedEntryPoint = false, this.needsExportShim = false, this.sideEffectDependenciesByVariable = /* @__PURE__ */ new Map(), this.sourcesWithAssertions = /* @__PURE__ */ new Map(), this.allExportNames = null, this.ast = null, this.exportAllModules = [], this.exportAllSources = /* @__PURE__ */ new Set(), this.exportNamesByVariable = null, this.exportShimVariable = new yo(this), this.exports = /* @__PURE__ */ new Map(), this.namespaceReexportsByName = /* @__PURE__ */ new Map(), this.reexportDescriptions = /* @__PURE__ */ new Map(), this.relevantDependencies = null, this.syntheticExports = /* @__PURE__ */ new Map(), this.syntheticNamespace = null, this.transformDependencies = [], this.transitiveReexports = null, this.excludeFromSourcemap = /\\0/.test(t2), this.context = s2.moduleContext(t2), this.preserveSignature = this.options.preserveEntrySignatures;\n" +
  "    const l2 = this, { dynamicImports: c2, dynamicImporters: h2, exportAllSources: u2, exports: d2, implicitlyLoadedAfter: p2, implicitlyLoadedBefore: f2, importers: m2, reexportDescriptions: g2, sourcesWithAssertions: y2 } = this;\n" +
  "    this.info = { assertions: a2, ast: null, code: null, get dynamicallyImportedIdResolutions() {\n" +
  "      return c2.map(({ argument: e5 }) => \"string\" == typeof e5 && l2.resolvedIds[e5]).filter(Boolean);\n" +
  "    }, get dynamicallyImportedIds() {\n" +
  "      return c2.map(({ id: e5 }) => e5).filter((e5) => null != e5);\n" +
  "    }, get dynamicImporters() {\n" +
  "      return h2.sort();\n" +
  "    }, get exportedBindings() {\n" +
  "      const e5 = { \".\": [...d2.keys()] };\n" +
  "      for (const [t3, { source: s3 }] of g2)\n" +
  "        (e5[s3] ?? (e5[s3] = [])).push(t3);\n" +
  "      for (const t3 of u2)\n" +
  "        (e5[t3] ?? (e5[t3] = [])).push(\"*\");\n" +
  "      return e5;\n" +
  "    }, get exports() {\n" +
  "      return [...d2.keys(), ...g2.keys(), ...[...u2].map(() => \"*\")];\n" +
  "    }, get hasDefaultExport() {\n" +
  "      return l2.ast ? l2.exports.has(\"default\") || g2.has(\"default\") : null;\n" +
  "    }, get hasModuleSideEffects() {\n" +
  "      return Qt(\"Accessing ModuleInfo.hasModuleSideEffects from plugins is deprecated. Please use ModuleInfo.moduleSideEffects instead.\", Xe, true, s2), this.moduleSideEffects;\n" +
  "    }, id: t2, get implicitlyLoadedAfterOneOf() {\n" +
  "      return Array.from(p2, ko).sort();\n" +
  "    }, get implicitlyLoadedBefore() {\n" +
  "      return Array.from(f2, ko).sort();\n" +
  "    }, get importedIdResolutions() {\n" +
  "      return Array.from(y2.keys(), (e5) => l2.resolvedIds[e5]).filter(Boolean);\n" +
  "    }, get importedIds() {\n" +
  "      return Array.from(y2.keys(), (e5) => {\n" +
  "        var _a2;\n" +
  "        return (_a2 = l2.resolvedIds[e5]) == null ? void 0 : _a2.id;\n" +
  "      }).filter(Boolean);\n" +
  "    }, get importers() {\n" +
  "      return m2.sort();\n" +
  "    }, isEntry: i2, isExternal: false, get isIncluded() {\n" +
  "      return e4.phase !== bo.GENERATE ? null : l2.isIncluded();\n" +
  "    }, meta: { ...o2 }, moduleSideEffects: n2, syntheticNamedExports: r2 }, Object.defineProperty(this.info, \"hasModuleSideEffects\", { enumerable: false });\n" +
  "  }\n" +
  "  basename() {\n" +
  "    const e4 = C(this.id), t2 = N(this.id);\n" +
  "    return Se(t2 ? e4.slice(0, -t2.length) : e4);\n" +
  "  }\n" +
  "  bindReferences() {\n" +
  "    this.ast.bind();\n" +
  "  }\n" +
  "  error(e4, t2) {\n" +
  "    return this.addLocationToLogProps(e4, t2), Qe(e4);\n" +
  "  }\n" +
  "  estimateSize() {\n" +
  "    let e4 = 0;\n" +
  "    for (const t2 of this.ast.body)\n" +
  "      t2.included && (e4 += t2.end - t2.start);\n" +
  "    return e4;\n" +
  "  }\n" +
  "  getAllExportNames() {\n" +
  "    if (this.allExportNames)\n" +
  "      return this.allExportNames;\n" +
  "    this.allExportNames = /* @__PURE__ */ new Set([...this.exports.keys(), ...this.reexportDescriptions.keys()]);\n" +
  "    for (const e4 of this.exportAllModules)\n" +
  "      if (e4 instanceof Jt)\n" +
  "        this.allExportNames.add(`*\u{24}{e4.id}`);\n" +
  "      else\n" +
  "        for (const t2 of e4.getAllExportNames())\n" +
  "          \"default\" !== t2 && this.allExportNames.add(t2);\n" +
  "    return \"string\" == typeof this.info.syntheticNamedExports && this.allExportNames.delete(this.info.syntheticNamedExports), this.allExportNames;\n" +
  "  }\n" +
  "  getDependenciesToBeIncluded() {\n" +
  "    if (this.relevantDependencies)\n" +
  "      return this.relevantDependencies;\n" +
  "    this.relevantDependencies = /* @__PURE__ */ new Set();\n" +
  "    const e4 = /* @__PURE__ */ new Set(), t2 = /* @__PURE__ */ new Set(), s2 = new Set(this.includedImports);\n" +
  "    if (this.info.isEntry || this.includedDynamicImporters.length > 0 || this.namespace.included || this.implicitlyLoadedAfter.size > 0)\n" +
  "      for (const e5 of [...this.getReexports(), ...this.getExports()]) {\n" +
  "        const [t3] = this.getVariableForExportName(e5);\n" +
  "        (t3 == null ? void 0 : t3.included) && s2.add(t3);\n" +
  "      }\n" +
  "    for (let i2 of s2) {\n" +
  "      const s3 = this.sideEffectDependenciesByVariable.get(i2);\n" +
  "      if (s3)\n" +
  "        for (const e5 of s3)\n" +
  "          t2.add(e5);\n" +
  "      i2 instanceof Eo ? i2 = i2.getBaseVariable() : i2 instanceof ho && (i2 = i2.getOriginalVariable()), e4.add(i2.module);\n" +
  "    }\n" +
  "    if (this.options.treeshake && \"no-treeshake\" !== this.info.moduleSideEffects)\n" +
  "      this.addRelevantSideEffectDependencies(this.relevantDependencies, e4, t2);\n" +
  "    else\n" +
  "      for (const e5 of this.dependencies)\n" +
  "        this.relevantDependencies.add(e5);\n" +
  "    for (const t3 of e4)\n" +
  "      this.relevantDependencies.add(t3);\n" +
  "    return this.relevantDependencies;\n" +
  "  }\n" +
  "  getExportNamesByVariable() {\n" +
  "    if (this.exportNamesByVariable)\n" +
  "      return this.exportNamesByVariable;\n" +
  "    const e4 = /* @__PURE__ */ new Map();\n" +
  "    for (const t2 of this.getAllExportNames()) {\n" +
  "      let [s2] = this.getVariableForExportName(t2);\n" +
  "      if (s2 instanceof ho && (s2 = s2.getOriginalVariable()), !s2 || !(s2.included || s2 instanceof fe))\n" +
  "        continue;\n" +
  "      const i2 = e4.get(s2);\n" +
  "      i2 ? i2.push(t2) : e4.set(s2, [t2]);\n" +
  "    }\n" +
  "    return this.exportNamesByVariable = e4;\n" +
  "  }\n" +
  "  getExports() {\n" +
  "    return [...this.exports.keys()];\n" +
  "  }\n" +
  "  getReexports() {\n" +
  "    if (this.transitiveReexports)\n" +
  "      return this.transitiveReexports;\n" +
  "    this.transitiveReexports = [];\n" +
  "    const e4 = new Set(this.reexportDescriptions.keys());\n" +
  "    for (const t2 of this.exportAllModules)\n" +
  "      if (t2 instanceof Jt)\n" +
  "        e4.add(`*\u{24}{t2.id}`);\n" +
  "      else\n" +
  "        for (const s2 of [...t2.getReexports(), ...t2.getExports()])\n" +
  "          \"default\" !== s2 && e4.add(s2);\n" +
  "    return this.transitiveReexports = [...e4];\n" +
  "  }\n" +
  "  getRenderedExports() {\n" +
  "    const e4 = [], t2 = [];\n" +
  "    for (const s2 of this.exports.keys()) {\n" +
  "      const [i2] = this.getVariableForExportName(s2);\n" +
  "      (i2 && i2.included ? e4 : t2).push(s2);\n" +
  "    }\n" +
  "    return { removedExports: t2, renderedExports: e4 };\n" +
  "  }\n" +
  "  getSyntheticNamespace() {\n" +
  "    return null === this.syntheticNamespace && (this.syntheticNamespace = void 0, [this.syntheticNamespace] = this.getVariableForExportName(\"string\" == typeof this.info.syntheticNamedExports ? this.info.syntheticNamedExports : \"default\", { onlyExplicit: true })), this.syntheticNamespace ? this.syntheticNamespace : Qe((e4 = this.id, t2 = this.info.syntheticNamedExports, { code: \"SYNTHETIC_NAMED_EXPORTS_NEED_NAMESPACE_EXPORT\", exporter: e4, message: `Module \"\u{24}{V(e4)}\" that is marked with \\`syntheticNamedExports: \u{24}{JSON.stringify(t2)}\\` needs \u{24}{\"string\" == typeof t2 && \"default\" !== t2 ? `an explicit export named \"\u{24}{t2}\"` : \"a default export\"} that does not reexport an unresolved named export of the same module.` }));\n" +
  "    var e4, t2;\n" +
  "  }\n" +
  "  getVariableForExportName(e4, { importerForSideEffects: t2, isExportAllSearch: s2, onlyExplicit: i2, searchedNamesAndModules: n2 } = ge) {\n" +
  "    if (\"*\" === e4[0]) {\n" +
  "      if (1 === e4.length)\n" +
  "        return [this.namespace];\n" +
  "      return this.graph.modulesById.get(e4.slice(1)).getVariableForExportName(\"*\");\n" +
  "    }\n" +
  "    const r2 = this.reexportDescriptions.get(e4);\n" +
  "    if (r2) {\n" +
  "      const [e5] = zo(r2.module, r2.localName, t2, false, n2);\n" +
  "      return e5 ? (t2 && (Uo(e5, t2, this), this.info.moduleSideEffects && U(t2.sideEffectDependenciesByVariable, e5, G).add(this)), [e5]) : this.error(Ut(r2.localName, this.id, r2.module.id), r2.start);\n" +
  "    }\n" +
  "    const o2 = this.exports.get(e4);\n" +
  "    if (o2) {\n" +
  "      if (o2 === Bo)\n" +
  "        return [this.exportShimVariable];\n" +
  "      const e5 = o2.localName, s3 = this.traceVariable(e5, { importerForSideEffects: t2, searchedNamesAndModules: n2 });\n" +
  "      return t2 && (Uo(s3, t2, this), U(t2.sideEffectDependenciesByVariable, s3, G).add(this)), [s3];\n" +
  "    }\n" +
  "    if (i2)\n" +
  "      return [null];\n" +
  "    if (\"default\" !== e4) {\n" +
  "      const s3 = this.namespaceReexportsByName.get(e4) ?? this.getVariableFromNamespaceReexports(e4, t2, n2);\n" +
  "      if (this.namespaceReexportsByName.set(e4, s3), s3[0])\n" +
  "        return s3;\n" +
  "    }\n" +
  "    return this.info.syntheticNamedExports ? [U(this.syntheticExports, e4, () => new Eo(this.astContext, e4, this.getSyntheticNamespace()))] : !s2 && this.options.shimMissingExports ? (this.shimMissingExport(e4), [this.exportShimVariable]) : [null];\n" +
  "  }\n" +
  "  hasEffects() {\n" +
  "    return \"no-treeshake\" === this.info.moduleSideEffects || this.ast.hasCachedEffects();\n" +
  "  }\n" +
  "  include() {\n" +
  "    const e4 = ss();\n" +
  "    this.ast.shouldBeIncluded(e4) && this.ast.include(e4, false);\n" +
  "  }\n" +
  "  includeAllExports(e4) {\n" +
  "    this.isExecuted || (Vo(this), this.graph.needsTreeshakingPass = true);\n" +
  "    for (const t2 of this.exports.keys())\n" +
  "      if (e4 || t2 !== this.info.syntheticNamedExports) {\n" +
  "        const e5 = this.getVariableForExportName(t2)[0];\n" +
  "        e5.deoptimizePath(Q), e5.included || this.includeVariable(e5);\n" +
  "      }\n" +
  "    for (const e5 of this.getReexports()) {\n" +
  "      const [t2] = this.getVariableForExportName(e5);\n" +
  "      t2 && (t2.deoptimizePath(Q), t2.included || this.includeVariable(t2), t2 instanceof fe && (t2.module.reexported = true));\n" +
  "    }\n" +
  "    e4 && this.namespace.setMergedNamespaces(this.includeAndGetAdditionalMergedNamespaces());\n" +
  "  }\n" +
  "  includeAllInBundle() {\n" +
  "    this.ast.include(ss(), true), this.includeAllExports(false);\n" +
  "  }\n" +
  "  includeExportsByNames(e4) {\n" +
  "    this.isExecuted || (Vo(this), this.graph.needsTreeshakingPass = true);\n" +
  "    let t2 = false;\n" +
  "    for (const s2 of e4) {\n" +
  "      const e5 = this.getVariableForExportName(s2)[0];\n" +
  "      e5 && (e5.deoptimizePath(Q), e5.included || this.includeVariable(e5)), this.exports.has(s2) || this.reexportDescriptions.has(s2) || (t2 = true);\n" +
  "    }\n" +
  "    t2 && this.namespace.setMergedNamespaces(this.includeAndGetAdditionalMergedNamespaces());\n" +
  "  }\n" +
  "  isIncluded() {\n" +
  "    return this.ast && (this.ast.included || this.namespace.included || this.importedFromNotTreeshaken || this.exportShimVariable.included);\n" +
  "  }\n" +
  "  linkImports() {\n" +
  "    this.addModulesToImportDescriptions(this.importDescriptions), this.addModulesToImportDescriptions(this.reexportDescriptions);\n" +
  "    const e4 = [];\n" +
  "    for (const t2 of this.exportAllSources) {\n" +
  "      const s2 = this.graph.modulesById.get(this.resolvedIds[t2].id);\n" +
  "      s2 instanceof Jt ? e4.push(s2) : this.exportAllModules.push(s2);\n" +
  "    }\n" +
  "    this.exportAllModules.push(...e4);\n" +
  "  }\n" +
  "  log(e4, t2, s2) {\n" +
  "    this.addLocationToLogProps(t2, s2), this.options.onLog(e4, t2);\n" +
  "  }\n" +
  "  render(e4) {\n" +
  "    const t2 = this.magicString.clone();\n" +
  "    this.ast.render(t2, e4), t2.trim();\n" +
  "    const { usesTopLevelAwait: s2 } = this.astContext;\n" +
  "    return s2 && \"es\" !== e4.format && \"system\" !== e4.format ? Qe((i2 = this.id, n2 = e4.format, { code: \"INVALID_TLA_FORMAT\", id: i2, message: `Module format \"\u{24}{n2}\" does not support top-level await. Use the \"es\" or \"system\" output formats rather.` })) : { source: t2, usesTopLevelAwait: s2 };\n" +
  "    var i2, n2;\n" +
  "  }\n" +
  "  setSource({ ast: e4, code: t2, customTransformCache: s2, originalCode: i2, originalSourcemap: n2, resolvedIds: r2, sourcemapChain: o2, transformDependencies: a2, transformFiles: l2, ...c2 }) {\n" +
  "    Oo(\"generate ast\", 3), this.info.code = t2, this.originalCode = i2, this.originalSourcemap = Ao(n2), this.sourcemapChain = o2.map((e5) => e5.missing ? e5 : Ao(e5)), So(this.originalSourcemap, this.sourcemapChain), l2 && (this.transformFiles = l2), this.transformDependencies = a2, this.customTransformCache = s2, this.updateOptions(c2);\n" +
  "    const h2 = e4 ?? this.tryParse();\n" +
  "    Do(\"generate ast\", 3), Oo(\"analyze ast\", 3), this.resolvedIds = r2 ?? /* @__PURE__ */ Object.create(null);\n" +
  "    const u2 = this.id;\n" +
  "    this.magicString = new y(t2, { filename: this.excludeFromSourcemap ? null : u2, indentExclusionRanges: [] }), this.astContext = { addDynamicImport: this.addDynamicImport.bind(this), addExport: this.addExport.bind(this), addImport: this.addImport.bind(this), addImportMeta: this.addImportMeta.bind(this), code: t2, deoptimizationTracker: this.graph.deoptimizationTracker, error: this.error.bind(this), fileName: u2, getExports: this.getExports.bind(this), getModuleExecIndex: () => this.execIndex, getModuleName: this.basename.bind(this), getNodeConstructor: (e5) => mo[e5] || mo.UnknownNode, getReexports: this.getReexports.bind(this), importDescriptions: this.importDescriptions, includeAllExports: () => this.includeAllExports(true), includeDynamicImport: this.includeDynamicImport.bind(this), includeVariableInModule: this.includeVariableInModule.bind(this), log: this.log.bind(this), magicString: this.magicString, manualPureFunctions: this.graph.pureFunctions, module: this, moduleContext: this.context, options: this.options, requestTreeshakingPass: () => this.graph.needsTreeshakingPass = true, traceExport: (e5) => this.getVariableForExportName(e5)[0], traceVariable: this.traceVariable.bind(this), usesTopLevelAwait: false }, this.scope = new uo(this.graph.scope, this.astContext), this.namespace = new xo(this.astContext), this.ast = new oo(h2, { context: this.astContext, type: \"Module\" }, this.scope), e4 || false !== this.options.cache ? this.info.ast = h2 : Object.defineProperty(this.info, \"ast\", { get: () => {\n" +
  "      if (this.graph.astLru.has(u2))\n" +
  "        return this.graph.astLru.get(u2);\n" +
  "      {\n" +
  "        const e5 = this.tryParse();\n" +
  "        return this.graph.astLru.set(u2, e5), e5;\n" +
  "      }\n" +
  "    } }), Do(\"analyze ast\", 3);\n" +
  "  }\n" +
  "  toJSON() {\n" +
  "    return { assertions: this.info.assertions, ast: this.info.ast, code: this.info.code, customTransformCache: this.customTransformCache, dependencies: Array.from(this.dependencies, ko), id: this.id, meta: this.info.meta, moduleSideEffects: this.info.moduleSideEffects, originalCode: this.originalCode, originalSourcemap: this.originalSourcemap, resolvedIds: this.resolvedIds, sourcemapChain: this.sourcemapChain, syntheticNamedExports: this.info.syntheticNamedExports, transformDependencies: this.transformDependencies, transformFiles: this.transformFiles };\n" +
  "  }\n" +
  "  traceVariable(e4, { importerForSideEffects: t2, isExportAllSearch: s2, searchedNamesAndModules: i2 } = ge) {\n" +
  "    const n2 = this.scope.variables.get(e4);\n" +
  "    if (n2)\n" +
  "      return n2;\n" +
  "    const r2 = this.importDescriptions.get(e4);\n" +
  "    if (r2) {\n" +
  "      const e5 = r2.module;\n" +
  "      if (e5 instanceof jo && \"*\" === r2.name)\n" +
  "        return e5.namespace;\n" +
  "      const [n3] = zo(e5, r2.name, t2 || this, s2, i2);\n" +
  "      return n3 || this.error(Ut(r2.name, this.id, e5.id), r2.start);\n" +
  "    }\n" +
  "    return null;\n" +
  "  }\n" +
  "  updateOptions({ meta: e4, moduleSideEffects: t2, syntheticNamedExports: s2 }) {\n" +
  "    null != t2 && (this.info.moduleSideEffects = t2), null != s2 && (this.info.syntheticNamedExports = s2), null != e4 && Object.assign(this.info.meta, e4);\n" +
  "  }\n" +
  "  addDynamicImport(e4) {\n" +
  "    let t2 = e4.source;\n" +
  "    t2 instanceof lo ? 1 === t2.quasis.length && t2.quasis[0].value.cooked && (t2 = t2.quasis[0].value.cooked) : t2 instanceof Bn && \"string\" == typeof t2.value && (t2 = t2.value), this.dynamicImports.push({ argument: t2, id: null, node: e4, resolution: null });\n" +
  "  }\n" +
  "  addExport(e4) {\n" +
  "    if (e4 instanceof rr)\n" +
  "      this.exports.set(\"default\", { identifier: e4.variable.getAssignedVariableName(), localName: \"default\" });\n" +
  "    else if (e4 instanceof ir) {\n" +
  "      const t2 = e4.source.value;\n" +
  "      if (this.addSource(t2, e4), e4.exported) {\n" +
  "        const s2 = e4.exported.name;\n" +
  "        this.reexportDescriptions.set(s2, { localName: \"*\", module: null, source: t2, start: e4.start });\n" +
  "      } else\n" +
  "        this.exportAllSources.add(t2);\n" +
  "    } else if (e4.source instanceof Bn) {\n" +
  "      const t2 = e4.source.value;\n" +
  "      this.addSource(t2, e4);\n" +
  "      for (const { exported: s2, local: i2, start: n2 } of e4.specifiers) {\n" +
  "        const e5 = s2 instanceof Bn ? s2.value : s2.name;\n" +
  "        this.reexportDescriptions.set(e5, { localName: i2 instanceof Bn ? i2.value : i2.name, module: null, source: t2, start: n2 });\n" +
  "      }\n" +
  "    } else if (e4.declaration) {\n" +
  "      const t2 = e4.declaration;\n" +
  "      if (t2 instanceof fo)\n" +
  "        for (const e5 of t2.declarations)\n" +
  "          for (const t3 of ts(e5.id))\n" +
  "            this.exports.set(t3, { identifier: null, localName: t3 });\n" +
  "      else {\n" +
  "        const e5 = t2.id.name;\n" +
  "        this.exports.set(e5, { identifier: null, localName: e5 });\n" +
  "      }\n" +
  "    } else\n" +
  "      for (const { local: t2, exported: s2 } of e4.specifiers) {\n" +
  "        const e5 = t2.name, i2 = s2 instanceof hn ? s2.name : s2.value;\n" +
  "        this.exports.set(i2, { identifier: null, localName: e5 });\n" +
  "      }\n" +
  "  }\n" +
  "  addImport(e4) {\n" +
  "    const t2 = e4.source.value;\n" +
  "    this.addSource(t2, e4);\n" +
  "    for (const s2 of e4.specifiers) {\n" +
  "      const e5 = s2 instanceof dr ? \"default\" : s2 instanceof qr ? \"*\" : s2.imported instanceof hn ? s2.imported.name : s2.imported.value;\n" +
  "      this.importDescriptions.set(s2.local.name, { module: null, name: e5, source: t2, start: s2.start });\n" +
  "    }\n" +
  "  }\n" +
  "  addImportMeta(e4) {\n" +
  "    this.importMetas.push(e4);\n" +
  "  }\n" +
  "  addLocationToLogProps(e4, t2) {\n" +
  "    e4.id = this.id, e4.pos = t2;\n" +
  "    let s2 = this.info.code;\n" +
  "    const i2 = Ce(s2, t2, { offsetLine: 1 });\n" +
  "    if (i2) {\n" +
  "      let { column: n2, line: r2 } = i2;\n" +
  "      try {\n" +
  "        ({ column: n2, line: r2 } = function(e5, t3) {\n" +
  "          const s3 = e5.filter((e6) => !e6.missing);\n" +
  "          e:\n" +
  "            for (; s3.length > 0; ) {\n" +
  "              const e6 = s3.pop().mappings[t3.line - 1];\n" +
  "              if (e6) {\n" +
  "                const s4 = e6.filter((e7) => e7.length > 1), i3 = s4[s4.length - 1];\n" +
  "                for (const e7 of s4)\n" +
  "                  if (e7[0] >= t3.column || e7 === i3) {\n" +
  "                    t3 = { column: e7[3], line: e7[2] + 1 };\n" +
  "                    continue e;\n" +
  "                  }\n" +
  "              }\n" +
  "              throw new Error(\"Can't resolve original location of error.\");\n" +
  "            }\n" +
  "          return t3;\n" +
  "        }(this.sourcemapChain, { column: n2, line: r2 })), s2 = this.originalCode;\n" +
  "      } catch (e5) {\n" +
  "        this.options.onLog(Ae, function(e6, t3, s3, i3, n3) {\n" +
  "          return { cause: e6, code: \"SOURCEMAP_ERROR\", id: t3, loc: { column: s3, file: t3, line: i3 }, message: `Error when using sourcemap for reporting an error: \u{24}{e6.message}`, pos: n3 };\n" +
  "        }(e5, this.id, n2, r2, t2));\n" +
  "      }\n" +
  "      Ze(e4, { column: n2, line: r2 }, s2, this.id);\n" +
  "    }\n" +
  "  }\n" +
  "  addModulesToImportDescriptions(e4) {\n" +
  "    for (const t2 of e4.values()) {\n" +
  "      const { id: e5 } = this.resolvedIds[t2.source];\n" +
  "      t2.module = this.graph.modulesById.get(e5);\n" +
  "    }\n" +
  "  }\n" +
  "  addRelevantSideEffectDependencies(e4, t2, s2) {\n" +
  "    const i2 = /* @__PURE__ */ new Set(), n2 = (r2) => {\n" +
  "      for (const o2 of r2)\n" +
  "        i2.has(o2) || (i2.add(o2), t2.has(o2) ? e4.add(o2) : (o2.info.moduleSideEffects || s2.has(o2)) && (o2 instanceof Jt || o2.hasEffects() ? e4.add(o2) : n2(o2.dependencies)));\n" +
  "    };\n" +
  "    n2(this.dependencies), n2(s2);\n" +
  "  }\n" +
  "  addSource(e4, t2) {\n" +
  "    const s2 = (i2 = t2.assertions, (i2 == null ? void 0 : i2.length) ? Object.fromEntries(i2.map((e5) => [Io(e5), e5.value.value])) : ge);\n" +
  "    var i2;\n" +
  "    const n2 = this.sourcesWithAssertions.get(e4);\n" +
  "    n2 ? wo(n2, s2) && this.log(Ae, Bt(n2, s2, e4, this.id), t2.start) : this.sourcesWithAssertions.set(e4, s2);\n" +
  "  }\n" +
  "  getVariableFromNamespaceReexports(e4, t2, s2) {\n" +
  "    let i2 = null;\n" +
  "    const n2 = /* @__PURE__ */ new Map(), r2 = /* @__PURE__ */ new Set();\n" +
  "    for (const o3 of this.exportAllModules) {\n" +
  "      if (o3.info.syntheticNamedExports === e4)\n" +
  "        continue;\n" +
  "      const [a3, l3] = zo(o3, e4, t2, true, Go(s2));\n" +
  "      o3 instanceof Jt || l3 ? r2.add(a3) : a3 instanceof Eo ? i2 || (i2 = a3) : a3 && n2.set(a3, o3);\n" +
  "    }\n" +
  "    if (n2.size > 0) {\n" +
  "      const t3 = [...n2], s3 = t3[0][0];\n" +
  "      return 1 === t3.length ? [s3] : (this.options.onLog(Ae, (o2 = e4, a2 = this.id, l2 = t3.map(([, e5]) => e5.id), { binding: o2, code: \"NAMESPACE_CONFLICT\", ids: l2, message: `Conflicting namespaces: \"\u{24}{V(a2)}\" re-exports \"\u{24}{o2}\" from one of the modules \u{24}{Oe(l2.map((e5) => V(e5)))} (will be ignored).`, reexporter: a2 })), [null]);\n" +
  "    }\n" +
  "    var o2, a2, l2;\n" +
  "    if (r2.size > 0) {\n" +
  "      const t3 = [...r2], s3 = t3[0];\n" +
  "      return t3.length > 1 && this.options.onLog(Ae, function(e5, t4, s4, i3) {\n" +
  "        return { binding: e5, code: \"AMBIGUOUS_EXTERNAL_NAMESPACES\", ids: i3, message: `Ambiguous external namespace resolution: \"\u{24}{V(t4)}\" re-exports \"\u{24}{e5}\" from one of the external modules \u{24}{Oe(i3.map((e6) => V(e6)))}, guessing \"\u{24}{V(s4)}\".`, reexporter: t4 };\n" +
  "      }(e4, this.id, s3.module.id, t3.map((e5) => e5.module.id))), [s3, true];\n" +
  "    }\n" +
  "    return i2 ? [i2] : [null];\n" +
  "  }\n" +
  "  includeAndGetAdditionalMergedNamespaces() {\n" +
  "    const e4 = /* @__PURE__ */ new Set(), t2 = /* @__PURE__ */ new Set();\n" +
  "    for (const s2 of [this, ...this.exportAllModules])\n" +
  "      if (s2 instanceof Jt) {\n" +
  "        const [t3] = s2.getVariableForExportName(\"*\");\n" +
  "        t3.include(), this.includedImports.add(t3), e4.add(t3);\n" +
  "      } else if (s2.info.syntheticNamedExports) {\n" +
  "        const e5 = s2.getSyntheticNamespace();\n" +
  "        e5.include(), this.includedImports.add(e5), t2.add(e5);\n" +
  "      }\n" +
  "    return [...t2, ...e4];\n" +
  "  }\n" +
  "  includeDynamicImport(e4) {\n" +
  "    const t2 = this.dynamicImports.find((t3) => t3.node === e4).resolution;\n" +
  "    if (t2 instanceof jo) {\n" +
  "      t2.includedDynamicImporters.push(this);\n" +
  "      const s2 = this.options.treeshake ? e4.getDeterministicImportedNames() : void 0;\n" +
  "      s2 ? t2.includeExportsByNames(s2) : t2.includeAllExports(true);\n" +
  "    }\n" +
  "  }\n" +
  "  includeVariable(e4) {\n" +
  "    const t2 = e4.module;\n" +
  "    if (e4.included)\n" +
  "      t2 instanceof jo && t2 !== this && Fo(e4, this);\n" +
  "    else if (e4.include(), this.graph.needsTreeshakingPass = true, t2 instanceof jo && (t2.isExecuted || Vo(t2), t2 !== this)) {\n" +
  "      const t3 = Fo(e4, this);\n" +
  "      for (const e5 of t3)\n" +
  "        e5.isExecuted || Vo(e5);\n" +
  "    }\n" +
  "  }\n" +
  "  includeVariableInModule(e4) {\n" +
  "    this.includeVariable(e4);\n" +
  "    const t2 = e4.module;\n" +
  "    t2 && t2 !== this && this.includedImports.add(e4);\n" +
  "  }\n" +
  "  shimMissingExport(e4) {\n" +
  "    var t2, s2;\n" +
  "    this.options.onLog(Ae, (t2 = this.id, { binding: s2 = e4, code: \"SHIMMED_EXPORT\", exporter: t2, message: `Missing export \"\u{24}{s2}\" has been shimmed in module \"\u{24}{V(t2)}\".` })), this.exports.set(e4, Bo);\n" +
  "  }\n" +
  "  tryParse() {\n" +
  "    try {\n" +
  "      return this.graph.contextParse(this.info.code);\n" +
  "    } catch (e4) {\n" +
  "      return this.error(function(e5, t2) {\n" +
  "        let s2 = e5.message.replace(/ \\(\\d+:\\d+\\)\u{24}/, \"\");\n" +
  "        return t2.endsWith(\".json\") ? s2 += \" (Note that you need @rollup/plugin-json to import JSON files)\" : t2.endsWith(\".js\") || (s2 += \" (Note that you need plugins to import files that are not JavaScript)\"), { cause: e5, code: \"PARSE_ERROR\", id: t2, message: s2 };\n" +
  "      }(e4, this.id), e4.pos);\n" +
  "    }\n" +
  "  }\n" +
  "}\n" +
  "function Uo(e4, t2, s2) {\n" +
  "  if (e4.module instanceof jo && e4.module !== s2) {\n" +
  "    const i2 = e4.module.cycles;\n" +
  "    if (i2.size > 0) {\n" +
  "      const n2 = s2.cycles;\n" +
  "      for (const r2 of n2)\n" +
  "        if (i2.has(r2)) {\n" +
  "          t2.alternativeReexportModules.set(e4, s2);\n" +
  "          break;\n" +
  "        }\n" +
  "    }\n" +
  "  }\n" +
  "}\n" +
  "const Go = (e4) => e4 && new Map(Array.from(e4, ([e5, t2]) => [e5, new Set(t2)]));\n" +
  "function Wo(e4) {\n" +
  "  return e4.endsWith(\".js\") ? e4.slice(0, -3) : e4;\n" +
  "}\n" +
  "function qo(e4, t2) {\n" +
  "  return e4.autoId ? `\u{24}{e4.basePath ? e4.basePath + \"/\" : \"\"}\u{24}{Wo(t2)}` : e4.id ?? \"\";\n" +
  "}\n" +
  "function Ho(e4, t2, s2, i2, n2, r2, o2, a2 = \"return \") {\n" +
  "  const { _: l2, getDirectReturnFunction: c2, getFunctionIntro: h2, getPropertyAccess: u2, n: d2, s: p2 } = n2;\n" +
  "  if (!s2)\n" +
  "    return `\u{24}{d2}\u{24}{d2}\u{24}{a2}\u{24}{function(e5, t3, s3, i3, n3) {\n" +
  "      if (e5.length > 0)\n" +
  "        return e5[0].local;\n" +
  "      for (const { defaultVariableName: e6, importPath: r3, isChunk: o3, name: a3, namedExportsMode: l3, namespaceVariableName: c3, reexports: h3 } of t3)\n" +
  "        if (h3)\n" +
  "          return Ko(a3, h3[0].imported, l3, o3, e6, c3, s3, r3, i3, n3);\n" +
  "    }(e4, t2, i2, o2, u2)};`;\n" +
  "  let f2 = \"\";\n" +
  "  for (const { defaultVariableName: e5, importPath: n3, isChunk: a3, name: h3, namedExportsMode: p3, namespaceVariableName: m2, reexports: g2 } of t2)\n" +
  "    if (g2 && s2) {\n" +
  "      for (const t3 of g2)\n" +
  "        if (\"*\" !== t3.reexported) {\n" +
  "          const s3 = Ko(h3, t3.imported, p3, a3, e5, m2, i2, n3, o2, u2);\n" +
  "          if (f2 && (f2 += d2), \"*\" !== t3.imported && t3.needsLiveBinding) {\n" +
  "            const [e6, i3] = c2([], { functionReturn: true, lineBreakIndent: null, name: null });\n" +
  "            f2 += `Object.defineProperty(exports,\u{24}{l2}'\u{24}{t3.reexported}',\u{24}{l2}{\u{24}{d2}\u{24}{r2}enumerable:\u{24}{l2}true,\u{24}{d2}\u{24}{r2}get:\u{24}{l2}\u{24}{e6}\u{24}{s3}\u{24}{i3}\u{24}{d2}});`;\n" +
  "          } else\n" +
  "            f2 += `exports\u{24}{u2(t3.reexported)}\u{24}{l2}=\u{24}{l2}\u{24}{s3};`;\n" +
  "        }\n" +
  "    }\n" +
  "  for (const { exported: t3, local: s3 } of e4) {\n" +
  "    const e5 = `exports\u{24}{u2(t3)}`;\n" +
  "    e5 !== s3 && (f2 && (f2 += d2), f2 += `\u{24}{e5}\u{24}{l2}=\u{24}{l2}\u{24}{s3};`);\n" +
  "  }\n" +
  "  for (const { name: e5, reexports: i3 } of t2)\n" +
  "    if (i3 && s2) {\n" +
  "      for (const t3 of i3)\n" +
  "        if (\"*\" === t3.reexported) {\n" +
  "          f2 && (f2 += d2);\n" +
  "          const s3 = `{\u{24}{d2}\u{24}{r2}if\u{24}{l2}(k\u{24}{l2}!==\u{24}{l2}'default'\u{24}{l2}&&\u{24}{l2}!Object.prototype.hasOwnProperty.call(exports,\u{24}{l2}k))\u{24}{l2}\u{24}{Qo(e5, t3.needsLiveBinding, r2, n2)}\u{24}{p2}\u{24}{d2}}`;\n" +
  "          f2 += `Object.keys(\u{24}{e5}).forEach(\u{24}{h2([\"k\"], { isAsync: false, name: null })}\u{24}{s3});`;\n" +
  "        }\n" +
  "    }\n" +
  "  return f2 ? `\u{24}{d2}\u{24}{d2}\u{24}{f2}` : \"\";\n" +
  "}\n" +
  "function Ko(e4, t2, s2, i2, n2, r2, o2, a2, l2, c2) {\n" +
  "  if (\"default\" === t2) {\n" +
  "    if (!i2) {\n" +
  "      const t3 = o2(a2), s3 = vr[t3] ? n2 : e4;\n" +
  "      return Sr(t3, l2) ? `\u{24}{s3}\u{24}{c2(\"default\")}` : s3;\n" +
  "    }\n" +
  "    return s2 ? `\u{24}{e4}\u{24}{c2(\"default\")}` : e4;\n" +
  "  }\n" +
  "  return \"*\" === t2 ? (i2 ? !s2 : Ar[o2(a2)]) ? r2 : e4 : `\u{24}{e4}\u{24}{c2(t2)}`;\n" +
  "}\n" +
  "function Yo(e4) {\n" +
  "  return e4([[\"value\", \"true\"]], { lineBreakIndent: null });\n" +
  "}\n" +
  "function Xo(e4, t2, s2, { _: i2, getObject: n2 }) {\n" +
  "  if (e4) {\n" +
  "    if (t2)\n" +
  "      return s2 ? `Object.defineProperties(exports,\u{24}{i2}\u{24}{n2([[\"__esModule\", Yo(n2)], [null, `[Symbol.toStringTag]:\u{24}{i2}\u{24}{zr(n2)}`]], { lineBreakIndent: null })});` : `Object.defineProperty(exports,\u{24}{i2}'__esModule',\u{24}{i2}\u{24}{Yo(n2)});`;\n" +
  "    if (s2)\n" +
  "      return `Object.defineProperty(exports,\u{24}{i2}Symbol.toStringTag,\u{24}{i2}\u{24}{zr(n2)});`;\n" +
  "  }\n" +
  "  return \"\";\n" +
  "}\n" +
  "const Qo = (e4, t2, s2, { _: i2, getDirectReturnFunction: n2, n: r2 }) => {\n" +
  "  if (t2) {\n" +
  "    const [t3, o2] = n2([], { functionReturn: true, lineBreakIndent: null, name: null });\n" +
  "    return `Object.defineProperty(exports,\u{24}{i2}k,\u{24}{i2}{\u{24}{r2}\u{24}{s2}\u{24}{s2}enumerable:\u{24}{i2}true,\u{24}{r2}\u{24}{s2}\u{24}{s2}get:\u{24}{i2}\u{24}{t3}\u{24}{e4}[k]\u{24}{o2}\u{24}{r2}\u{24}{s2}})`;\n" +
  "  }\n" +
  "  return `exports[k]\u{24}{i2}=\u{24}{i2}\u{24}{e4}[k]`;\n" +
  "};\n" +
  "function Zo(e4, t2, s2, i2, n2, r2, o2, a2) {\n" +
  "  const { _: l2, cnst: c2, n: h2 } = a2, u2 = /* @__PURE__ */ new Set(), d2 = [], p2 = (e5, t3, s3) => {\n" +
  "    u2.add(t3), d2.push(`\u{24}{c2} \u{24}{e5}\u{24}{l2}=\u{24}{l2}/*#__PURE__*/\u{24}{t3}(\u{24}{s3});`);\n" +
  "  };\n" +
  "  for (const { defaultVariableName: s3, imports: i3, importPath: n3, isChunk: r3, name: o3, namedExportsMode: a3, namespaceVariableName: l3, reexports: c3 } of e4)\n" +
  "    if (r3) {\n" +
  "      for (const { imported: e5, reexported: t3 } of [...i3 || [], ...c3 || []])\n" +
  "        if (\"*\" === e5 && \"*\" !== t3) {\n" +
  "          a3 || p2(l3, xr, o3);\n" +
  "          break;\n" +
  "        }\n" +
  "    } else {\n" +
  "      const e5 = t2(n3);\n" +
  "      let r4 = false, a4 = false;\n" +
  "      for (const { imported: t3, reexported: n4 } of [...i3 || [], ...c3 || []]) {\n" +
  "        let i4, c4;\n" +
  "        \"default\" === t3 ? r4 || (r4 = true, s3 !== l3 && (c4 = s3, i4 = vr[e5])) : \"*\" !== t3 || \"*\" === n4 || a4 || (a4 = true, i4 = Ar[e5], c4 = l3), i4 && p2(c4, i4, o3);\n" +
  "      }\n" +
  "    }\n" +
  "  return `\u{24}{Ir(u2, r2, o2, a2, s2, i2, n2)}\u{24}{d2.length > 0 ? `\u{24}{d2.join(h2)}\u{24}{h2}\u{24}{h2}` : \"\"}`;\n" +
  "}\n" +
  "function Jo(e4, t2) {\n" +
  "  return \".\" !== e4[0] ? e4 : t2 ? (s2 = e4).endsWith(\".js\") ? s2 : s2 + \".js\" : Wo(e4);\n" +
  "  var s2;\n" +
  "}\n" +
  "const ea = /* @__PURE__ */ new Set([...t([\"assert\", \"async_hooks\", \"buffer\", \"child_process\", \"cluster\", \"console\", \"constants\", \"crypto\", \"dgram\", \"diagnostics_channel\", \"dns\", \"domain\", \"events\", \"fs\", \"http\", \"http2\", \"https\", \"inspector\", \"module\", \"net\", \"os\", \"path\", \"perf_hooks\", \"process\", \"punycode\", \"querystring\", \"readline\", \"repl\", \"stream\", \"string_decoder\", \"timers\", \"tls\", \"trace_events\", \"tty\", \"url\", \"util\", \"v8\", \"vm\", \"wasi\", \"worker_threads\", \"zlib\"]), \"assert/strict\", \"dns/promises\", \"fs/promises\", \"path/posix\", \"path/win32\", \"readline/promises\", \"stream/consumers\", \"stream/promises\", \"stream/web\", \"timers/promises\", \"util/types\"]);\n" +
  "function ta(e4, t2) {\n" +
  "  const s2 = t2.map(({ importPath: e5 }) => e5).filter((e5) => ea.has(e5) || e5.startsWith(\"node:\"));\n" +
  "  0 !== s2.length && e4(Ae, function(e5) {\n" +
  "    return { code: vt, ids: e5, message: `Creating a browser bundle that depends on Node.js built-in modules (\u{24}{Oe(e5)}). You might need to include https://github.com/FredKSchott/rollup-plugin-polyfill-node` };\n" +
  "  }(s2));\n" +
  "}\n" +
  "const sa = (e4, t2) => e4.split(\".\").map(t2).join(\"\");\n" +
  "function ia(e4, t2, s2, i2, { _: n2, getPropertyAccess: r2 }) {\n" +
  "  const o2 = e4.split(\".\");\n" +
  "  o2[0] = (\"function\" == typeof s2 ? s2(o2[0]) : s2[o2[0]]) || o2[0];\n" +
  "  const a2 = o2.pop();\n" +
  "  let l2 = t2, c2 = [...o2.map((e5) => (l2 += r2(e5), `\u{24}{l2}\u{24}{n2}=\u{24}{n2}\u{24}{l2}\u{24}{n2}||\u{24}{n2}{}`)), `\u{24}{l2}\u{24}{r2(a2)}`].join(`,\u{24}{n2}`) + `\u{24}{n2}=\u{24}{n2}\u{24}{i2}`;\n" +
  "  return o2.length > 0 && (c2 = `(\u{24}{c2})`), c2;\n" +
  "}\n" +
  "function na(e4) {\n" +
  "  let t2 = e4.length;\n" +
  "  for (; t2--; ) {\n" +
  "    const { imports: s2, reexports: i2 } = e4[t2];\n" +
  "    if (s2 || i2)\n" +
  "      return e4.slice(0, t2 + 1);\n" +
  "  }\n" +
  "  return [];\n" +
  "}\n" +
  "const ra = ({ dependencies: e4, exports: t2 }) => {\n" +
  "  const s2 = new Set(t2.map((e5) => e5.exported));\n" +
  "  s2.add(\"default\");\n" +
  "  for (const { reexports: t3 } of e4)\n" +
  "    if (t3)\n" +
  "      for (const e5 of t3)\n" +
  "        \"*\" !== e5.reexported && s2.add(e5.reexported);\n" +
  "  return s2;\n" +
  "}, oa = (e4, t2, { _: s2, cnst: i2, getObject: n2, n: r2 }) => e4 ? `\u{24}{r2}\u{24}{t2}\u{24}{i2} _starExcludes\u{24}{s2}=\u{24}{s2}\u{24}{n2([...e4].map((e5) => [e5, \"1\"]), { lineBreakIndent: { base: t2, t: t2 } })};` : \"\", aa = (e4, t2, { _: s2, n: i2 }) => e4.length > 0 ? `\u{24}{i2}\u{24}{t2}var \u{24}{e4.join(`,\u{24}{s2}`)};` : \"\", la = (e4, t2, s2) => ca(e4.filter((e5) => e5.hoisted).map((e5) => ({ name: e5.exported, value: e5.local })), t2, s2);\n" +
  "function ca(e4, t2, { _: s2, n: i2 }) {\n" +
  "  return 0 === e4.length ? \"\" : 1 === e4.length ? `exports('\u{24}{e4[0].name}',\u{24}{s2}\u{24}{e4[0].value});\u{24}{i2}\u{24}{i2}` : `exports({\u{24}{i2}` + e4.map(({ name: e5, value: i3 }) => `\u{24}{t2}\u{24}{e5}:\u{24}{s2}\u{24}{i3}`).join(`,\u{24}{i2}`) + `\u{24}{i2}});\u{24}{i2}\u{24}{i2}`;\n" +
  "}\n" +
  "const ha = (e4, t2, s2) => ca(e4.filter((e5) => e5.expression).map((e5) => ({ name: e5.exported, value: e5.local })), t2, s2), ua = (e4, t2, s2) => ca(e4.filter((e5) => e5.local === go).map((e5) => ({ name: e5.exported, value: go })), t2, s2);\n" +
  "function da(e4, t2, s2) {\n" +
  "  return e4 ? `\u{24}{t2}\u{24}{sa(e4, s2)}` : \"null\";\n" +
  "}\n" +
  "var pa = { amd: function(e4, { accessedGlobals: t2, dependencies: s2, exports: i2, hasDefaultExport: n2, hasExports: r2, id: o2, indent: a2, intro: l2, isEntryFacade: c2, isModuleFacade: h2, namedExportsMode: u2, log: d2, outro: p2, snippets: f2 }, { amd: m2, esModule: g2, externalLiveBindings: y2, freeze: x2, interop: E2, namespaceToStringTag: b2, strict: v2 }) {\n" +
  "  ta(d2, s2);\n" +
  "  const S2 = s2.map((e5) => `'\u{24}{Jo(e5.importPath, m2.forceJsExtensionForImports)}'`), A2 = s2.map((e5) => e5.name), { n: k2, getNonArrowFunctionIntro: I2, _: w2 } = f2;\n" +
  "  u2 && r2 && (A2.unshift(\"exports\"), S2.unshift(\"'exports'\")), t2.has(\"require\") && (A2.unshift(\"require\"), S2.unshift(\"'require'\")), t2.has(\"module\") && (A2.unshift(\"module\"), S2.unshift(\"'module'\"));\n" +
  "  const P2 = qo(m2, o2), C2 = (P2 ? `'\u{24}{P2}',\u{24}{w2}` : \"\") + (S2.length > 0 ? `[\u{24}{S2.join(`,\u{24}{w2}`)}],\u{24}{w2}` : \"\"), \u{24}2 = v2 ? `\u{24}{w2}'use strict';` : \"\";\n" +
  "  e4.prepend(`\u{24}{l2}\u{24}{Zo(s2, E2, y2, x2, b2, t2, a2, f2)}`);\n" +
  "  const N2 = Ho(i2, s2, u2, E2, f2, a2, y2);\n" +
  "  let _2 = Xo(u2 && r2, c2 && (true === g2 || \"if-default-prop\" === g2 && n2), h2 && b2, f2);\n" +
  "  _2 && (_2 = k2 + k2 + _2), e4.append(`\u{24}{N2}\u{24}{_2}\u{24}{p2}`).indent(a2).prepend(`\u{24}{m2.define}(\u{24}{C2}(\u{24}{I2(A2, { isAsync: false, name: null })}{\u{24}{\u{24}2}\u{24}{k2}\u{24}{k2}`).append(`\u{24}{k2}\u{24}{k2}}));`);\n" +
  "}, cjs: function(e4, { accessedGlobals: t2, dependencies: s2, exports: i2, hasDefaultExport: n2, hasExports: r2, indent: o2, intro: a2, isEntryFacade: l2, isModuleFacade: c2, namedExportsMode: h2, outro: u2, snippets: d2 }, { compact: p2, esModule: f2, externalLiveBindings: m2, freeze: g2, interop: y2, namespaceToStringTag: x2, strict: E2 }) {\n" +
  "  const { _: b2, n: v2 } = d2, S2 = E2 ? `'use strict';\u{24}{v2}\u{24}{v2}` : \"\";\n" +
  "  let A2 = Xo(h2 && r2, l2 && (true === f2 || \"if-default-prop\" === f2 && n2), c2 && x2, d2);\n" +
  "  A2 && (A2 += v2 + v2);\n" +
  "  const k2 = function(e5, { _: t3, cnst: s3, n: i3 }, n3) {\n" +
  "    let r3 = \"\", o3 = false;\n" +
  "    for (const { importPath: a3, name: l3, reexports: c3, imports: h3 } of e5)\n" +
  "      c3 || h3 ? (r3 += n3 && o3 ? \",\" : `\u{24}{r3 ? `;\u{24}{i3}` : \"\"}\u{24}{s3} `, o3 = true, r3 += `\u{24}{l3}\u{24}{t3}=\u{24}{t3}require('\u{24}{a3}')`) : (r3 && (r3 += n3 && !o3 ? \",\" : `;\u{24}{i3}`), o3 = false, r3 += `require('\u{24}{a3}')`);\n" +
  "    if (r3)\n" +
  "      return `\u{24}{r3};\u{24}{i3}\u{24}{i3}`;\n" +
  "    return \"\";\n" +
  "  }(s2, d2, p2), I2 = Zo(s2, y2, m2, g2, x2, t2, o2, d2);\n" +
  "  e4.prepend(`\u{24}{S2}\u{24}{a2}\u{24}{A2}\u{24}{k2}\u{24}{I2}`);\n" +
  "  const w2 = Ho(i2, s2, h2, y2, d2, o2, m2, `module.exports\u{24}{b2}=\u{24}{b2}`);\n" +
  "  e4.append(`\u{24}{w2}\u{24}{u2}`);\n" +
  "}, es: function(e4, { accessedGlobals: t2, indent: s2, intro: i2, outro: n2, dependencies: r2, exports: o2, snippets: a2 }, { externalLiveBindings: l2, freeze: c2, namespaceToStringTag: h2 }) {\n" +
  "  const { n: u2 } = a2, d2 = function(e5, { _: t3 }) {\n" +
  "    const s3 = [];\n" +
  "    for (const { importPath: i3, reexports: n3, imports: r3, name: o3, assertions: a3 } of e5) {\n" +
  "      const e6 = `'\u{24}{i3}'\u{24}{a3 ? `\u{24}{t3}assert\u{24}{t3}\u{24}{a3}` : \"\"};`;\n" +
  "      if (n3 || r3) {\n" +
  "        if (r3) {\n" +
  "          let i4 = null, n4 = null;\n" +
  "          const o4 = [];\n" +
  "          for (const e7 of r3)\n" +
  "            \"default\" === e7.imported ? i4 = e7 : \"*\" === e7.imported ? n4 = e7 : o4.push(e7);\n" +
  "          n4 && s3.push(`import\u{24}{t3}*\u{24}{t3}as \u{24}{n4.local} from\u{24}{t3}\u{24}{e6}`), i4 && 0 === o4.length ? s3.push(`import \u{24}{i4.local} from\u{24}{t3}\u{24}{e6}`) : o4.length > 0 && s3.push(`import \u{24}{i4 ? `\u{24}{i4.local},\u{24}{t3}` : \"\"}{\u{24}{t3}\u{24}{o4.map((e7) => e7.imported === e7.local ? e7.imported : `\u{24}{e7.imported} as \u{24}{e7.local}`).join(`,\u{24}{t3}`)}\u{24}{t3}}\u{24}{t3}from\u{24}{t3}\u{24}{e6}`);\n" +
  "        }\n" +
  "        if (n3) {\n" +
  "          let i4 = null;\n" +
  "          const a4 = [], l3 = [];\n" +
  "          for (const e7 of n3)\n" +
  "            \"*\" === e7.reexported ? i4 = e7 : \"*\" === e7.imported ? a4.push(e7) : l3.push(e7);\n" +
  "          if (i4 && s3.push(`export\u{24}{t3}*\u{24}{t3}from\u{24}{t3}\u{24}{e6}`), a4.length > 0) {\n" +
  "            r3 && r3.some((e7) => \"*\" === e7.imported && e7.local === o3) || s3.push(`import\u{24}{t3}*\u{24}{t3}as \u{24}{o3} from\u{24}{t3}\u{24}{e6}`);\n" +
  "            for (const e7 of a4)\n" +
  "              s3.push(`export\u{24}{t3}{\u{24}{t3}\u{24}{o3 === e7.reexported ? o3 : `\u{24}{o3} as \u{24}{e7.reexported}`} };`);\n" +
  "          }\n" +
  "          l3.length > 0 && s3.push(`export\u{24}{t3}{\u{24}{t3}\u{24}{l3.map((e7) => e7.imported === e7.reexported ? e7.imported : `\u{24}{e7.imported} as \u{24}{e7.reexported}`).join(`,\u{24}{t3}`)}\u{24}{t3}}\u{24}{t3}from\u{24}{t3}\u{24}{e6}`);\n" +
  "        }\n" +
  "      } else\n" +
  "        s3.push(`import\u{24}{t3}\u{24}{e6}`);\n" +
  "    }\n" +
  "    return s3;\n" +
  "  }(r2, a2);\n" +
  "  d2.length > 0 && (i2 += d2.join(u2) + u2 + u2), (i2 += Ir(null, t2, s2, a2, l2, c2, h2)) && e4.prepend(i2);\n" +
  "  const p2 = function(e5, { _: t3, cnst: s3 }) {\n" +
  "    const i3 = [], n3 = [];\n" +
  "    for (const r3 of e5)\n" +
  "      r3.expression && i3.push(`\u{24}{s3} \u{24}{r3.local}\u{24}{t3}=\u{24}{t3}\u{24}{r3.expression};`), n3.push(r3.exported === r3.local ? r3.local : `\u{24}{r3.local} as \u{24}{r3.exported}`);\n" +
  "    n3.length > 0 && i3.push(`export\u{24}{t3}{\u{24}{t3}\u{24}{n3.join(`,\u{24}{t3}`)}\u{24}{t3}};`);\n" +
  "    return i3;\n" +
  "  }(o2, a2);\n" +
  "  p2.length > 0 && e4.append(u2 + u2 + p2.join(u2).trim()), n2 && e4.append(n2), e4.trim();\n" +
  "}, iife: function(e4, { accessedGlobals: t2, dependencies: s2, exports: i2, hasDefaultExport: n2, hasExports: r2, indent: o2, intro: a2, namedExportsMode: l2, log: c2, outro: h2, snippets: u2 }, { compact: d2, esModule: p2, extend: f2, freeze: m2, externalLiveBindings: g2, globals: y2, interop: x2, name: E2, namespaceToStringTag: b2, strict: v2 }) {\n" +
  "  const { _: S2, getNonArrowFunctionIntro: A2, getPropertyAccess: k2, n: I2 } = u2, w2 = E2 && E2.includes(\".\"), P2 = !f2 && !w2;\n" +
  "  if (E2 && P2 && (ve(C2 = E2) || be.test(C2)))\n" +
  "    return Qe(function(e5) {\n" +
  "      return { code: ct, message: `Given name \"\u{24}{e5}\" is not a legal JS identifier. If you need this, you can try \"output.extend: true\".`, url: De(Fe) };\n" +
  "    }(E2));\n" +
  "  var C2;\n" +
  "  ta(c2, s2);\n" +
  "  const \u{24}2 = na(s2), N2 = \u{24}2.map((e5) => e5.globalName || \"null\"), _2 = \u{24}2.map((e5) => e5.name);\n" +
  "  r2 && !E2 && c2(Ae, { code: bt, message: 'If you do not supply \"output.name\", you may not be able to access the exports of an IIFE bundle.', url: De(Ke) }), l2 && r2 && (f2 ? (N2.unshift(`this\u{24}{sa(E2, k2)}\u{24}{S2}=\u{24}{S2}this\u{24}{sa(E2, k2)}\u{24}{S2}||\u{24}{S2}{}`), _2.unshift(\"exports\")) : (N2.unshift(\"{}\"), _2.unshift(\"exports\")));\n" +
  "  const R2 = v2 ? `\u{24}{o2}'use strict';\u{24}{I2}` : \"\", M2 = Zo(s2, x2, g2, m2, b2, t2, o2, u2);\n" +
  "  e4.prepend(`\u{24}{a2}\u{24}{M2}`);\n" +
  "  let O2 = `(\u{24}{A2(_2, { isAsync: false, name: null })}{\u{24}{I2}\u{24}{R2}\u{24}{I2}`;\n" +
  "  r2 && (!E2 || f2 && l2 || (O2 = (P2 ? `var \u{24}{E2}` : `this\u{24}{sa(E2, k2)}`) + `\u{24}{S2}=\u{24}{S2}\u{24}{O2}`), w2 && (O2 = function(e5, t3, s3, { _: i3, getPropertyAccess: n3, s: r3 }, o3) {\n" +
  "    const a3 = e5.split(\".\");\n" +
  "    a3[0] = (\"function\" == typeof s3 ? s3(a3[0]) : s3[a3[0]]) || a3[0], a3.pop();\n" +
  "    let l3 = t3;\n" +
  "    return a3.map((e6) => (l3 += n3(e6), `\u{24}{l3}\u{24}{i3}=\u{24}{i3}\u{24}{l3}\u{24}{i3}||\u{24}{i3}{}\u{24}{r3}`)).join(o3 ? \",\" : \"\\n\") + (o3 && a3.length > 0 ? \";\" : \"\\n\");\n" +
  "  }(E2, \"this\", y2, u2, d2) + O2));\n" +
  "  let D2 = `\u{24}{I2}\u{24}{I2}})(\u{24}{N2.join(`,\u{24}{S2}`)});`;\n" +
  "  r2 && !f2 && l2 && (D2 = `\u{24}{I2}\u{24}{I2}\u{24}{o2}return exports;\u{24}{D2}`);\n" +
  "  const L2 = Ho(i2, s2, l2, x2, u2, o2, g2);\n" +
  "  let T2 = Xo(l2 && r2, true === p2 || \"if-default-prop\" === p2 && n2, b2, u2);\n" +
  "  T2 && (T2 = I2 + I2 + T2), e4.append(`\u{24}{L2}\u{24}{T2}\u{24}{h2}`).indent(o2).prepend(O2).append(D2);\n" +
  "}, system: function(e4, { accessedGlobals: t2, dependencies: s2, exports: i2, hasExports: n2, indent: r2, intro: o2, snippets: a2, outro: l2, usesTopLevelAwait: c2 }, { externalLiveBindings: h2, freeze: u2, name: d2, namespaceToStringTag: p2, strict: f2, systemNullSetters: m2 }) {\n" +
  "  const { _: g2, getFunctionIntro: y2, getNonArrowFunctionIntro: x2, n: E2, s: b2 } = a2, { importBindings: v2, setters: S2, starExcludes: A2 } = function(e5, t3, s3, { _: i3, cnst: n3, getObject: r3, getPropertyAccess: o3, n: a3 }) {\n" +
  "    const l3 = [], c3 = [];\n" +
  "    let h3 = null;\n" +
  "    for (const { imports: u3, reexports: d3 } of e5) {\n" +
  "      const p3 = [];\n" +
  "      if (u3)\n" +
  "        for (const e6 of u3)\n" +
  "          l3.push(e6.local), \"*\" === e6.imported ? p3.push(`\u{24}{e6.local}\u{24}{i3}=\u{24}{i3}module;`) : p3.push(`\u{24}{e6.local}\u{24}{i3}=\u{24}{i3}module\u{24}{o3(e6.imported)};`);\n" +
  "      if (d3) {\n" +
  "        const a4 = [];\n" +
  "        let l4 = false;\n" +
  "        for (const { imported: e6, reexported: t4 } of d3)\n" +
  "          \"*\" === t4 ? l4 = true : a4.push([t4, \"*\" === e6 ? \"module\" : `module\u{24}{o3(e6)}`]);\n" +
  "        if (a4.length > 1 || l4) {\n" +
  "          const o4 = r3(a4, { lineBreakIndent: null });\n" +
  "          l4 ? (h3 || (h3 = ra({ dependencies: e5, exports: t3 })), p3.push(`\u{24}{n3} setter\u{24}{i3}=\u{24}{i3}\u{24}{o4};`, `for\u{24}{i3}(\u{24}{n3} name in module)\u{24}{i3}{`, `\u{24}{s3}if\u{24}{i3}(!_starExcludes[name])\u{24}{i3}setter[name]\u{24}{i3}=\u{24}{i3}module[name];`, \"}\", \"exports(setter);\")) : p3.push(`exports(\u{24}{o4});`);\n" +
  "        } else {\n" +
  "          const [e6, t4] = a4[0];\n" +
  "          p3.push(`exports('\u{24}{e6}',\u{24}{i3}\u{24}{t4});`);\n" +
  "        }\n" +
  "      }\n" +
  "      c3.push(p3.join(`\u{24}{a3}\u{24}{s3}\u{24}{s3}\u{24}{s3}`));\n" +
  "    }\n" +
  "    return { importBindings: l3, setters: c3, starExcludes: h3 };\n" +
  "  }(s2, i2, r2, a2), k2 = d2 ? `'\u{24}{d2}',\u{24}{g2}` : \"\", I2 = t2.has(\"module\") ? [\"exports\", \"module\"] : n2 ? [\"exports\"] : [];\n" +
  "  let w2 = `System.register(\u{24}{k2}[` + s2.map(({ importPath: e5 }) => `'\u{24}{e5}'`).join(`,\u{24}{g2}`) + `],\u{24}{g2}(\u{24}{x2(I2, { isAsync: false, name: null })}{\u{24}{E2}\u{24}{r2}\u{24}{f2 ? \"'use strict';\" : \"\"}` + oa(A2, r2, a2) + aa(v2, r2, a2) + `\u{24}{E2}\u{24}{r2}return\u{24}{g2}{\u{24}{S2.length > 0 ? `\u{24}{E2}\u{24}{r2}\u{24}{r2}setters:\u{24}{g2}[\u{24}{S2.map((e5) => e5 ? `\u{24}{y2([\"module\"], { isAsync: false, name: null })}{\u{24}{E2}\u{24}{r2}\u{24}{r2}\u{24}{r2}\u{24}{e5}\u{24}{E2}\u{24}{r2}\u{24}{r2}}` : m2 ? \"null\" : `\u{24}{y2([], { isAsync: false, name: null })}{}`).join(`,\u{24}{g2}`)}],` : \"\"}\u{24}{E2}`;\n" +
  "  w2 += `\u{24}{r2}\u{24}{r2}execute:\u{24}{g2}(\u{24}{x2([], { isAsync: c2, name: null })}{\u{24}{E2}\u{24}{E2}`;\n" +
  "  const P2 = `\u{24}{r2}\u{24}{r2}})\u{24}{E2}\u{24}{r2}}\u{24}{b2}\u{24}{E2}}));`;\n" +
  "  e4.prepend(o2 + Ir(null, t2, r2, a2, h2, u2, p2) + la(i2, r2, a2)).append(`\u{24}{l2}\u{24}{E2}\u{24}{E2}` + ha(i2, r2, a2) + ua(i2, r2, a2)).indent(`\u{24}{r2}\u{24}{r2}\u{24}{r2}`).append(P2).prepend(w2);\n" +
  "}, umd: function(e4, { accessedGlobals: t2, dependencies: s2, exports: i2, hasDefaultExport: n2, hasExports: r2, id: o2, indent: a2, intro: l2, namedExportsMode: c2, log: h2, outro: u2, snippets: d2 }, { amd: p2, compact: f2, esModule: m2, extend: g2, externalLiveBindings: y2, freeze: x2, interop: E2, name: b2, namespaceToStringTag: v2, globals: S2, noConflict: A2, strict: k2 }) {\n" +
  "  const { _: I2, cnst: w2, getFunctionIntro: P2, getNonArrowFunctionIntro: C2, getPropertyAccess: \u{24}2, n: N2, s: _2 } = d2, R2 = f2 ? \"f\" : \"factory\", M2 = f2 ? \"g\" : \"global\";\n" +
  "  if (r2 && !b2)\n" +
  "    return Qe({ code: bt, message: 'You must supply \"output.name\" for UMD bundles that have exports so that the exports are accessible in environments without a module loader.', url: De(Ke) });\n" +
  "  ta(h2, s2);\n" +
  "  const O2 = s2.map((e5) => `'\u{24}{Jo(e5.importPath, p2.forceJsExtensionForImports)}'`), D2 = s2.map((e5) => `require('\u{24}{e5.importPath}')`), L2 = na(s2), T2 = L2.map((e5) => da(e5.globalName, M2, \u{24}2)), V2 = L2.map((e5) => e5.name);\n" +
  "  c2 && (r2 || A2) && (O2.unshift(\"'exports'\"), D2.unshift(\"exports\"), T2.unshift(ia(b2, M2, S2, (g2 ? `\u{24}{da(b2, M2, \u{24}2)}\u{24}{I2}||\u{24}{I2}` : \"\") + \"{}\", d2)), V2.unshift(\"exports\"));\n" +
  "  const B2 = qo(p2, o2), z2 = (B2 ? `'\u{24}{B2}',\u{24}{I2}` : \"\") + (O2.length > 0 ? `[\u{24}{O2.join(`,\u{24}{I2}`)}],\u{24}{I2}` : \"\"), F2 = p2.define, j2 = !c2 && r2 ? `module.exports\u{24}{I2}=\u{24}{I2}` : \"\", U2 = k2 ? `\u{24}{I2}'use strict';\u{24}{N2}` : \"\";\n" +
  "  let G2;\n" +
  "  if (A2) {\n" +
  "    const e5 = f2 ? \"e\" : \"exports\";\n" +
  "    let t3;\n" +
  "    if (!c2 && r2)\n" +
  "      t3 = `\u{24}{w2} \u{24}{e5}\u{24}{I2}=\u{24}{I2}\u{24}{ia(b2, M2, S2, `\u{24}{R2}(\u{24}{T2.join(`,\u{24}{I2}`)})`, d2)};`;\n" +
  "    else {\n" +
  "      t3 = `\u{24}{w2} \u{24}{e5}\u{24}{I2}=\u{24}{I2}\u{24}{T2.shift()};\u{24}{N2}\u{24}{a2}\u{24}{a2}\u{24}{R2}(\u{24}{[e5, ...T2].join(`,\u{24}{I2}`)});`;\n" +
  "    }\n" +
  "    G2 = `(\u{24}{P2([], { isAsync: false, name: null })}{\u{24}{N2}\u{24}{a2}\u{24}{a2}\u{24}{w2} current\u{24}{I2}=\u{24}{I2}\u{24}{function(e6, t4, { _: s3, getPropertyAccess: i3 }) {\n" +
  "      let n3 = t4;\n" +
  "      return e6.split(\".\").map((e7) => n3 += i3(e7)).join(`\u{24}{s3}&&\u{24}{s3}`);\n" +
  "    }(b2, M2, d2)};\u{24}{N2}\u{24}{a2}\u{24}{a2}\u{24}{t3}\u{24}{N2}\u{24}{a2}\u{24}{a2}\u{24}{e5}.noConflict\u{24}{I2}=\u{24}{I2}\u{24}{P2([], { isAsync: false, name: null })}{\u{24}{I2}\u{24}{da(b2, M2, \u{24}2)}\u{24}{I2}=\u{24}{I2}current;\u{24}{I2}return \u{24}{e5}\u{24}{_2}\u{24}{I2}};\u{24}{N2}\u{24}{a2}})()`;\n" +
  "  } else\n" +
  "    G2 = `\u{24}{R2}(\u{24}{T2.join(`,\u{24}{I2}`)})`, !c2 && r2 && (G2 = ia(b2, M2, S2, G2, d2));\n" +
  "  const W2 = r2 || A2 && c2 || T2.length > 0, q2 = [R2];\n" +
  "  W2 && q2.unshift(M2);\n" +
  "  const H2 = W2 ? `this,\u{24}{I2}` : \"\", K2 = W2 ? `(\u{24}{M2}\u{24}{I2}=\u{24}{I2}typeof globalThis\u{24}{I2}!==\u{24}{I2}'undefined'\u{24}{I2}?\u{24}{I2}globalThis\u{24}{I2}:\u{24}{I2}\u{24}{M2}\u{24}{I2}||\u{24}{I2}self,\u{24}{I2}` : \"\", Y2 = W2 ? \")\" : \"\", X2 = W2 ? `\u{24}{a2}typeof exports\u{24}{I2}===\u{24}{I2}'object'\u{24}{I2}&&\u{24}{I2}typeof module\u{24}{I2}!==\u{24}{I2}'undefined'\u{24}{I2}?\u{24}{I2}\u{24}{j2}\u{24}{R2}(\u{24}{D2.join(`,\u{24}{I2}`)})\u{24}{I2}:\u{24}{N2}` : \"\", Q2 = `(\u{24}{C2(q2, { isAsync: false, name: null })}{\u{24}{N2}` + X2 + `\u{24}{a2}typeof \u{24}{F2}\u{24}{I2}===\u{24}{I2}'function'\u{24}{I2}&&\u{24}{I2}\u{24}{F2}.amd\u{24}{I2}?\u{24}{I2}\u{24}{F2}(\u{24}{z2}\u{24}{R2})\u{24}{I2}:\u{24}{N2}\u{24}{a2}\u{24}{K2}\u{24}{G2}\u{24}{Y2};\u{24}{N2}})(\u{24}{H2}(\u{24}{C2(V2, { isAsync: false, name: null })}{\u{24}{U2}\u{24}{N2}`, Z2 = N2 + N2 + \"}));\";\n" +
  "  e4.prepend(`\u{24}{l2}\u{24}{Zo(s2, E2, y2, x2, v2, t2, a2, d2)}`);\n" +
  "  const J2 = Ho(i2, s2, c2, E2, d2, a2, y2);\n" +
  "  let ee2 = Xo(c2 && r2, true === m2 || \"if-default-prop\" === m2 && n2, v2, d2);\n" +
  "  ee2 && (ee2 = N2 + N2 + ee2), e4.append(`\u{24}{J2}\u{24}{ee2}\u{24}{u2}`).trim().indent(a2).append(Z2).prepend(Q2);\n" +
  "} };\n" +
  "const fa = (e4, t2) => t2 ? `\u{24}{e4}\n" +
  "\u{24}{t2}` : e4, ma = (e4, t2) => t2 ? `\u{24}{e4}\n" +
  "\n" +
  "\u{24}{t2}` : e4;\n" +
  "async function ga(e4, t2, s2) {\n" +
  "  try {\n" +
  "    let [i3, n3, r3, o2] = await Promise.all([t2.hookReduceValue(\"banner\", e4.banner(s2), [s2], fa), t2.hookReduceValue(\"footer\", e4.footer(s2), [s2], fa), t2.hookReduceValue(\"intro\", e4.intro(s2), [s2], ma), t2.hookReduceValue(\"outro\", e4.outro(s2), [s2], ma)]);\n" +
  "    return r3 && (r3 += \"\\n\\n\"), o2 && (o2 = `\n" +
  "\n" +
  "\u{24}{o2}`), i3 && (i3 += \"\\n\"), n3 && (n3 = \"\\n\" + n3), { banner: i3, footer: n3, intro: r3, outro: o2 };\n" +
  "  } catch (e5) {\n" +
  "    return Qe((i2 = e5.message, n2 = e5.hook, r2 = e5.plugin, { code: Je, message: `Could not retrieve \"\u{24}{n2}\". Check configuration of plugin \"\u{24}{r2}\".\n" +
  "	Error Message: \u{24}{i2}` }));\n" +
  "  }\n" +
  "  var i2, n2, r2;\n" +
  "}\n" +
  "const ya = { amd: ba, cjs: ba, es: Ea, iife: ba, system: Ea, umd: ba };\n" +
  "function xa(e4, t2, s2, i2, n2, r2, o2, a2, l2, c2, h2, u2, d2, p2) {\n" +
  "  const f2 = [...e4].reverse();\n" +
  "  for (const e5 of f2)\n" +
  "    e5.scope.addUsedOutsideNames(i2, n2, u2, d2);\n" +
  "  !function(e5, t3, s3) {\n" +
  "    for (const i3 of t3) {\n" +
  "      for (const t4 of i3.scope.variables.values())\n" +
  "        t4.included && !(t4.renderBaseName || t4 instanceof ho && t4.getOriginalVariable() !== t4) && t4.setRenderNames(null, Li(t4.name, e5, t4.forbiddenNames));\n" +
  "      if (s3.has(i3)) {\n" +
  "        const t4 = i3.namespace;\n" +
  "        t4.setRenderNames(null, Li(t4.name, e5, t4.forbiddenNames));\n" +
  "      }\n" +
  "    }\n" +
  "  }(i2, f2, p2), ya[n2](i2, s2, t2, r2, o2, a2, l2, c2, h2);\n" +
  "  for (const e5 of f2)\n" +
  "    e5.scope.deconflict(n2, u2, d2);\n" +
  "}\n" +
  "function Ea(e4, t2, s2, i2, n2, r2, o2, a2, l2) {\n" +
  "  for (const t3 of s2.dependencies)\n" +
  "    (n2 || t3 instanceof j) && (t3.variableName = Li(t3.suggestedVariableName, e4, null));\n" +
  "  for (const s3 of t2) {\n" +
  "    const t3 = s3.module, i3 = s3.name;\n" +
  "    s3.isNamespace && (n2 || t3 instanceof Jt) ? s3.setRenderNames(null, (t3 instanceof Jt ? a2.get(t3) : o2.get(t3)).variableName) : t3 instanceof Jt && \"default\" === i3 ? s3.setRenderNames(null, Li([...t3.exportedVariables].some(([e5, t4]) => \"*\" === t4 && e5.included) ? t3.suggestedVariableName + \"__default\" : t3.suggestedVariableName, e4, s3.forbiddenNames)) : s3.setRenderNames(null, Li(i3, e4, s3.forbiddenNames));\n" +
  "  }\n" +
  "  for (const t3 of l2)\n" +
  "    t3.setRenderNames(null, Li(t3.name, e4, t3.forbiddenNames));\n" +
  "}\n" +
  "function ba(e4, t2, { deconflictedDefault: s2, deconflictedNamespace: i2, dependencies: n2 }, r2, o2, a2, l2, c2) {\n" +
  "  for (const t3 of n2)\n" +
  "    t3.variableName = Li(t3.suggestedVariableName, e4, null);\n" +
  "  for (const t3 of i2)\n" +
  "    t3.namespaceVariableName = Li(`\u{24}{t3.suggestedVariableName}__namespace`, e4, null);\n" +
  "  for (const t3 of s2)\n" +
  "    t3.defaultVariableName = i2.has(t3) && kr(r2(t3.id), a2) ? t3.namespaceVariableName : Li(`\u{24}{t3.suggestedVariableName}__default`, e4, null);\n" +
  "  for (const e5 of t2) {\n" +
  "    const t3 = e5.module;\n" +
  "    if (t3 instanceof Jt) {\n" +
  "      const s3 = c2.get(t3), i3 = e5.name;\n" +
  "      if (\"default\" === i3) {\n" +
  "        const i4 = r2(t3.id), n3 = vr[i4] ? s3.defaultVariableName : s3.variableName;\n" +
  "        Sr(i4, a2) ? e5.setRenderNames(n3, \"default\") : e5.setRenderNames(null, n3);\n" +
  "      } else\n" +
  "        \"*\" === i3 ? e5.setRenderNames(null, Ar[r2(t3.id)] ? s3.namespaceVariableName : s3.variableName) : e5.setRenderNames(s3.variableName, null);\n" +
  "    } else {\n" +
  "      const s3 = l2.get(t3);\n" +
  "      o2 && e5.isNamespace ? e5.setRenderNames(null, \"default\" === s3.exportMode ? s3.namespaceVariableName : s3.variableName) : \"default\" === s3.exportMode ? e5.setRenderNames(null, s3.variableName) : e5.setRenderNames(s3.variableName, s3.getVariableExportName(e5));\n" +
  "    }\n" +
  "  }\n" +
  "}\n" +
  "function va(e4, { exports: t2, name: s2, format: i2 }, n2, r2) {\n" +
  "  const o2 = e4.getExportNames();\n" +
  "  if (\"default\" === t2) {\n" +
  "    if (1 !== o2.length || \"default\" !== o2[0])\n" +
  "      return Qe(Ft(\"default\", o2, n2));\n" +
  "  } else if (\"none\" === t2 && o2.length > 0)\n" +
  "    return Qe(Ft(\"none\", o2, n2));\n" +
  "  return \"auto\" === t2 && (0 === o2.length ? t2 = \"none\" : 1 === o2.length && \"default\" === o2[0] ? t2 = \"default\" : (\"es\" !== i2 && \"system\" !== i2 && o2.includes(\"default\") && r2(Ae, function(e5, t3) {\n" +
  "    return { code: At, id: e5, message: `Entry module \"\u{24}{V(e5)}\" is using named and default exports together. Consumers of your bundle will have to use \\`\u{24}{t3 || \"chunk\"}.default\\` to access the default export, which may not be what you want. Use \\`output.exports: \"named\"\\` to disable this warning.`, url: De(ze) };\n" +
  "  }(n2, s2)), t2 = \"named\")), t2;\n" +
  "}\n" +
  "function Sa(e4) {\n" +
  "  const t2 = e4.split(\"\\n\"), s2 = t2.filter((e5) => /^\\t+/.test(e5)), i2 = t2.filter((e5) => /^ {2,}/.test(e5));\n" +
  "  if (0 === s2.length && 0 === i2.length)\n" +
  "    return null;\n" +
  "  if (s2.length >= i2.length)\n" +
  "    return \"	\";\n" +
  "  const n2 = i2.reduce((e5, t3) => {\n" +
  "    const s3 = /^ +/.exec(t3)[0].length;\n" +
  "    return Math.min(s3, e5);\n" +
  "  }, 1 / 0);\n" +
  "  return \" \".repeat(n2);\n" +
  "}\n" +
  "function Aa(e4, t2, s2, i2, n2, r2) {\n" +
  "  const o2 = e4.getDependenciesToBeIncluded();\n" +
  "  for (const e5 of o2) {\n" +
  "    if (e5 instanceof Jt) {\n" +
  "      t2.push(r2.get(e5));\n" +
  "      continue;\n" +
  "    }\n" +
  "    const o3 = n2.get(e5);\n" +
  "    o3 === i2 ? s2.has(e5) || (s2.add(e5), Aa(e5, t2, s2, i2, n2, r2)) : t2.push(o3);\n" +
  "  }\n" +
  "}\n" +
  "const ka = \"!~{\", Ia = \"}~\", wa = new RegExp(`\u{24}{ka}[0-9a-zA-Z_\u{24}]{1,59}\u{24}{Ia}`, \"g\"), Pa = (e4, t2) => e4.replace(wa, (e5) => t2.get(e5) || e5), Ca = (e4, t2, s2) => e4.replace(wa, (e5) => e5 === t2 ? s2 : e5), \u{24}a = (e4, t2) => {\n" +
  "  const s2 = /* @__PURE__ */ new Set(), i2 = e4.replace(wa, (e5) => t2.has(e5) ? (s2.add(e5), `\u{24}{ka}\u{24}{\"0\".repeat(e5.length - 5)}\u{24}{Ia}`) : e5);\n" +
  "  return { containedPlaceholders: s2, transformedCode: i2 };\n" +
  "}, Na = Symbol(\"bundleKeys\"), _a = { type: \"placeholder\" };\n" +
  "function Ra(e4, t2, s2) {\n" +
  "  return B(e4) ? Qe(Xt(`Invalid pattern \"\u{24}{e4}\" for \"\u{24}{t2}\", patterns can be neither absolute nor relative paths. If you want your files to be stored in a subdirectory, write its name without a leading slash like this: subdirectory/pattern.`)) : e4.replace(/\\[(\\w+)(:\\d+)?]/g, (e5, i2, n2) => {\n" +
  "    if (!s2.hasOwnProperty(i2) || n2 && \"hash\" !== i2)\n" +
  "      return Qe(Xt(`\"[\u{24}{i2}\u{24}{n2 || \"\"}]\" is not a valid placeholder in the \"\u{24}{t2}\" pattern.`));\n" +
  "    const r2 = s2[i2](n2 && Number.parseInt(n2.slice(1)));\n" +
  "    return B(r2) ? Qe(Xt(`Invalid substitution \"\u{24}{r2}\" for placeholder \"[\u{24}{i2}]\" in \"\u{24}{t2}\" pattern, can be neither absolute nor relative path.`)) : r2;\n" +
  "  });\n" +
  "}\n" +
  "function Ma(e4, { [Na]: t2 }) {\n" +
  "  if (!t2.has(e4.toLowerCase()))\n" +
  "    return e4;\n" +
  "  const s2 = N(e4);\n" +
  "  e4 = e4.slice(0, Math.max(0, e4.length - s2.length));\n" +
  "  let i2, n2 = 1;\n" +
  "  for (; t2.has((i2 = e4 + ++n2 + s2).toLowerCase()); )\n" +
  "    ;\n" +
  "  return i2;\n" +
  "}\n" +
  "const Oa = /* @__PURE__ */ new Set([\".js\", \".jsx\", \".ts\", \".tsx\", \".mjs\", \".mts\", \".cjs\", \".cts\"]);\n" +
  "function Da(e4, t2, s2, i2) {\n" +
  "  const n2 = \"function\" == typeof t2 ? t2(e4.id) : t2[e4.id];\n" +
  "  return n2 || (s2 ? (i2(Ae, (r2 = e4.id, o2 = e4.variableName, { code: xt, id: r2, message: `No name was provided for external module \"\u{24}{r2}\" in \"output.globals\" – guessing \"\u{24}{o2}\".`, names: [o2], url: De(Ge) })), e4.variableName) : void 0);\n" +
  "  var r2, o2;\n" +
  "}\n" +
  "class La {\n" +
  "  constructor(e4, t2, s2, i2, n2, r2, o2, a2, l2, c2, h2, u2, d2, p2, f2) {\n" +
  "    this.orderedModules = e4, this.inputOptions = t2, this.outputOptions = s2, this.unsetOptions = i2, this.pluginDriver = n2, this.modulesById = r2, this.chunkByModule = o2, this.externalChunkByModule = a2, this.facadeChunkByModule = l2, this.includedNamespaces = c2, this.manualChunkAlias = h2, this.getPlaceholder = u2, this.bundle = d2, this.inputBase = p2, this.snippets = f2, this.entryModules = [], this.exportMode = \"named\", this.facadeModule = null, this.namespaceVariableName = \"\", this.variableName = \"\", this.accessedGlobalsByScope = /* @__PURE__ */ new Map(), this.dependencies = /* @__PURE__ */ new Set(), this.dynamicEntryModules = [], this.dynamicName = null, this.exportNamesByVariable = /* @__PURE__ */ new Map(), this.exports = /* @__PURE__ */ new Set(), this.exportsByName = /* @__PURE__ */ new Map(), this.fileName = null, this.implicitEntryModules = [], this.implicitlyLoadedBefore = /* @__PURE__ */ new Set(), this.imports = /* @__PURE__ */ new Set(), this.includedDynamicImports = null, this.includedReexportsByModule = /* @__PURE__ */ new Map(), this.isEmpty = true, this.name = null, this.needsExportsShim = false, this.preRenderedChunkInfo = null, this.preliminaryFileName = null, this.preliminarySourcemapFileName = null, this.renderedChunkInfo = null, this.renderedDependencies = null, this.renderedModules = /* @__PURE__ */ Object.create(null), this.sortedExportNames = null, this.strictFacade = false, this.execIndex = e4.length > 0 ? e4[0].execIndex : 1 / 0;\n" +
  "    const m2 = new Set(e4);\n" +
  "    for (const t3 of e4) {\n" +
  "      o2.set(t3, this), t3.namespace.included && !s2.preserveModules && c2.add(t3), this.isEmpty && t3.isIncluded() && (this.isEmpty = false), (t3.info.isEntry || s2.preserveModules) && this.entryModules.push(t3);\n" +
  "      for (const e5 of t3.includedDynamicImporters)\n" +
  "        m2.has(e5) || (this.dynamicEntryModules.push(t3), t3.info.syntheticNamedExports && (c2.add(t3), this.exports.add(t3.namespace)));\n" +
  "      t3.implicitlyLoadedAfter.size > 0 && this.implicitEntryModules.push(t3);\n" +
  "    }\n" +
  "    this.suggestedVariableName = Se(this.generateVariableName());\n" +
  "  }\n" +
  "  static generateFacade(e4, t2, s2, i2, n2, r2, o2, a2, l2, c2, h2, u2, d2, p2, f2) {\n" +
  "    const m2 = new La([], e4, t2, s2, i2, n2, r2, o2, a2, l2, null, u2, d2, p2, f2);\n" +
  "    m2.assignFacadeName(h2, c2), a2.has(c2) || a2.set(c2, m2);\n" +
  "    for (const e5 of c2.getDependenciesToBeIncluded())\n" +
  "      m2.dependencies.add(e5 instanceof jo ? r2.get(e5) : o2.get(e5));\n" +
  "    return !m2.dependencies.has(r2.get(c2)) && c2.info.moduleSideEffects && c2.hasEffects() && m2.dependencies.add(r2.get(c2)), m2.ensureReexportsAreAvailableForModule(c2), m2.facadeModule = c2, m2.strictFacade = true, m2;\n" +
  "  }\n" +
  "  canModuleBeFacade(e4, t2) {\n" +
  "    const s2 = e4.getExportNamesByVariable();\n" +
  "    for (const e5 of this.exports)\n" +
  "      if (!s2.has(e5))\n" +
  "        return false;\n" +
  "    for (const i2 of t2)\n" +
  "      if (!(i2.module === e4 || s2.has(i2) || i2 instanceof Eo && s2.has(i2.getBaseVariable())))\n" +
  "        return false;\n" +
  "    return true;\n" +
  "  }\n" +
  "  finalizeChunk(e4, t2, s2, i2) {\n" +
  "    const n2 = this.getRenderedChunkInfo(), r2 = (e5) => Pa(e5, i2), o2 = n2.fileName, a2 = this.fileName = r2(o2);\n" +
  "    return { ...n2, code: e4, dynamicImports: n2.dynamicImports.map(r2), fileName: a2, implicitlyLoadedBefore: n2.implicitlyLoadedBefore.map(r2), importedBindings: Object.fromEntries(Object.entries(n2.importedBindings).map(([e5, t3]) => [r2(e5), t3])), imports: n2.imports.map(r2), map: t2, preliminaryFileName: o2, referencedFiles: n2.referencedFiles.map(r2), sourcemapFileName: s2 };\n" +
  "  }\n" +
  "  generateExports() {\n" +
  "    this.sortedExportNames = null;\n" +
  "    const e4 = new Set(this.exports);\n" +
  "    if (null !== this.facadeModule && (false !== this.facadeModule.preserveSignature || this.strictFacade)) {\n" +
  "      const t2 = this.facadeModule.getExportNamesByVariable();\n" +
  "      for (const [s2, i2] of t2) {\n" +
  "        this.exportNamesByVariable.set(s2, [...i2]);\n" +
  "        for (const e5 of i2)\n" +
  "          this.exportsByName.set(e5, s2);\n" +
  "        e4.delete(s2);\n" +
  "      }\n" +
  "    }\n" +
  "    this.outputOptions.minifyInternalExports ? function(e5, t2, s2) {\n" +
  "      let i2 = 0;\n" +
  "      for (const n2 of e5) {\n" +
  "        let [e6] = n2.name;\n" +
  "        if (t2.has(e6))\n" +
  "          do {\n" +
  "            e6 = Di(++i2), 49 === e6.charCodeAt(0) && (i2 += 9 * 64 ** (e6.length - 1), e6 = Di(i2));\n" +
  "          } while (Ee.has(e6) || t2.has(e6));\n" +
  "        t2.set(e6, n2), s2.set(n2, [e6]);\n" +
  "      }\n" +
  "    }(e4, this.exportsByName, this.exportNamesByVariable) : function(e5, t2, s2) {\n" +
  "      for (const i2 of e5) {\n" +
  "        let e6 = 0, n2 = i2.name;\n" +
  "        for (; t2.has(n2); )\n" +
  "          n2 = i2.name + \"\u{24}\" + ++e6;\n" +
  "        t2.set(n2, i2), s2.set(i2, [n2]);\n" +
  "      }\n" +
  "    }(e4, this.exportsByName, this.exportNamesByVariable), (this.outputOptions.preserveModules || this.facadeModule && this.facadeModule.info.isEntry) && (this.exportMode = va(this, this.outputOptions, this.facadeModule.id, this.inputOptions.onLog));\n" +
  "  }\n" +
  "  generateFacades() {\n" +
  "    var _a2;\n" +
  "    const e4 = [], t2 = /* @__PURE__ */ new Set([...this.entryModules, ...this.implicitEntryModules]), s2 = new Set(this.dynamicEntryModules.map(({ namespace: e5 }) => e5));\n" +
  "    for (const e5 of t2)\n" +
  "      if (e5.preserveSignature)\n" +
  "        for (const t3 of e5.getExportNamesByVariable().keys())\n" +
  "          this.chunkByModule.get(t3.module) === this && s2.add(t3);\n" +
  "    for (const i2 of t2) {\n" +
  "      const t3 = Array.from(new Set(i2.chunkNames.filter(({ isUserDefined: e5 }) => e5).map(({ name: e5 }) => e5)), (e5) => ({ name: e5 }));\n" +
  "      if (0 === t3.length && i2.isUserDefinedEntryPoint && t3.push({}), t3.push(...Array.from(i2.chunkFileNames, (e5) => ({ fileName: e5 }))), 0 === t3.length && t3.push({}), !this.facadeModule) {\n" +
  "        const e5 = !this.outputOptions.preserveModules && (\"strict\" === i2.preserveSignature || \"exports-only\" === i2.preserveSignature && i2.getExportNamesByVariable().size > 0);\n" +
  "        e5 && !this.canModuleBeFacade(i2, s2) || (this.facadeModule = i2, this.facadeChunkByModule.set(i2, this), i2.preserveSignature && (this.strictFacade = e5), this.assignFacadeName(t3.shift(), i2, this.outputOptions.preserveModules));\n" +
  "      }\n" +
  "      for (const s3 of t3)\n" +
  "        e4.push(La.generateFacade(this.inputOptions, this.outputOptions, this.unsetOptions, this.pluginDriver, this.modulesById, this.chunkByModule, this.externalChunkByModule, this.facadeChunkByModule, this.includedNamespaces, i2, s3, this.getPlaceholder, this.bundle, this.inputBase, this.snippets));\n" +
  "    }\n" +
  "    for (const e5 of this.dynamicEntryModules)\n" +
  "      e5.info.syntheticNamedExports || (!this.facadeModule && this.canModuleBeFacade(e5, s2) ? (this.facadeModule = e5, this.facadeChunkByModule.set(e5, this), this.strictFacade = true, this.dynamicName = Ta(e5)) : this.facadeModule === e5 && !this.strictFacade && this.canModuleBeFacade(e5, s2) ? this.strictFacade = true : ((_a2 = this.facadeChunkByModule.get(e5)) == null ? void 0 : _a2.strictFacade) || (this.includedNamespaces.add(e5), this.exports.add(e5.namespace)));\n" +
  "    return this.outputOptions.preserveModules || this.addNecessaryImportsForFacades(), e4;\n" +
  "  }\n" +
  "  getChunkName() {\n" +
  "    return this.name ?? (this.name = this.outputOptions.sanitizeFileName(this.getFallbackChunkName()));\n" +
  "  }\n" +
  "  getExportNames() {\n" +
  "    return this.sortedExportNames ?? (this.sortedExportNames = [...this.exportsByName.keys()].sort());\n" +
  "  }\n" +
  "  getFileName() {\n" +
  "    return this.fileName || this.getPreliminaryFileName().fileName;\n" +
  "  }\n" +
  "  getImportPath(e4) {\n" +
  "    return L(F(e4, this.getFileName(), \"amd\" === this.outputOptions.format && !this.outputOptions.amd.forceJsExtensionForImports, true));\n" +
  "  }\n" +
  "  getPreliminaryFileName() {\n" +
  "    var _a2;\n" +
  "    if (this.preliminaryFileName)\n" +
  "      return this.preliminaryFileName;\n" +
  "    let e4, t2 = null;\n" +
  "    const { chunkFileNames: s2, entryFileNames: i2, file: n2, format: r2, preserveModules: o2 } = this.outputOptions;\n" +
  "    if (n2)\n" +
  "      e4 = C(n2);\n" +
  "    else if (null === this.fileName) {\n" +
  "      const [n3, a2] = o2 || ((_a2 = this.facadeModule) == null ? void 0 : _a2.isUserDefinedEntryPoint) ? [i2, \"output.entryFileNames\"] : [s2, \"output.chunkFileNames\"];\n" +
  "      e4 = Ra(\"function\" == typeof n3 ? n3(this.getPreRenderedChunkInfo()) : n3, a2, { format: () => r2, hash: (e5) => t2 || (t2 = this.getPlaceholder(a2, e5)), name: () => this.getChunkName() }), t2 || (e4 = Ma(e4, this.bundle));\n" +
  "    } else\n" +
  "      e4 = this.fileName;\n" +
  "    return t2 || (this.bundle[e4] = _a), this.preliminaryFileName = { fileName: e4, hashPlaceholder: t2 };\n" +
  "  }\n" +
  "  getPreliminarySourcemapFileName() {\n" +
  "    if (this.preliminarySourcemapFileName)\n" +
  "      return this.preliminarySourcemapFileName;\n" +
  "    let e4 = null, t2 = null;\n" +
  "    const { sourcemapFileNames: s2, format: i2 } = this.outputOptions;\n" +
  "    if (!s2)\n" +
  "      return null;\n" +
  "    {\n" +
  "      const [n2, r2] = [s2, \"output.sourcemapFileNames\"];\n" +
  "      e4 = Ra(\"function\" == typeof n2 ? n2(this.getPreRenderedChunkInfo()) : n2, r2, { chunkhash: () => this.getPreliminaryFileName().hashPlaceholder || \"\", format: () => i2, hash: (e5) => t2 || (t2 = this.getPlaceholder(r2, e5)), name: () => this.getChunkName() }), t2 || (e4 = Ma(e4, this.bundle));\n" +
  "    }\n" +
  "    return this.preliminarySourcemapFileName = { fileName: e4, hashPlaceholder: t2 };\n" +
  "  }\n" +
  "  getRenderedChunkInfo() {\n" +
  "    return this.renderedChunkInfo ? this.renderedChunkInfo : this.renderedChunkInfo = { ...this.getPreRenderedChunkInfo(), dynamicImports: this.getDynamicDependencies().map(Fa), fileName: this.getFileName(), implicitlyLoadedBefore: Array.from(this.implicitlyLoadedBefore, Fa), importedBindings: Ba(this.getRenderedDependencies(), Fa), imports: Array.from(this.dependencies, Fa), modules: this.renderedModules, referencedFiles: this.getReferencedFiles() };\n" +
  "  }\n" +
  "  getVariableExportName(e4) {\n" +
  "    return this.outputOptions.preserveModules && e4 instanceof xo ? \"*\" : this.exportNamesByVariable.get(e4)[0];\n" +
  "  }\n" +
  "  link() {\n" +
  "    this.dependencies = function(e4, t2, s2, i2) {\n" +
  "      const n2 = [], r2 = /* @__PURE__ */ new Set();\n" +
  "      for (let o3 = t2.length - 1; o3 >= 0; o3--) {\n" +
  "        const a2 = t2[o3];\n" +
  "        if (!r2.has(a2)) {\n" +
  "          const t3 = [];\n" +
  "          Aa(a2, t3, r2, e4, s2, i2), n2.unshift(t3);\n" +
  "        }\n" +
  "      }\n" +
  "      const o2 = /* @__PURE__ */ new Set();\n" +
  "      for (const e5 of n2)\n" +
  "        for (const t3 of e5)\n" +
  "          o2.add(t3);\n" +
  "      return o2;\n" +
  "    }(this, this.orderedModules, this.chunkByModule, this.externalChunkByModule);\n" +
  "    for (const e4 of this.orderedModules)\n" +
  "      this.addImplicitlyLoadedBeforeFromModule(e4), this.setUpChunkImportsAndExportsForModule(e4);\n" +
  "  }\n" +
  "  async render() {\n" +
  "    const { dependencies: e4, exportMode: t2, facadeModule: s2, inputOptions: { onLog: i2 }, outputOptions: n2, pluginDriver: r2, snippets: o2 } = this, { format: a2, hoistTransitiveImports: l2, preserveModules: c2 } = n2;\n" +
  "    if (l2 && !c2 && null !== s2)\n" +
  "      for (const t3 of e4)\n" +
  "        t3 instanceof La && this.inlineChunkDependencies(t3);\n" +
  "    const h2 = this.getPreliminaryFileName(), u2 = this.getPreliminarySourcemapFileName(), { accessedGlobals: d2, indent: p2, magicString: f2, renderedSource: m2, usedModules: g2, usesTopLevelAwait: y2 } = this.renderModules(h2.fileName), x2 = [...this.getRenderedDependencies().values()], E2 = \"none\" === t2 ? [] : this.getChunkExportDeclarations(a2);\n" +
  "    let b2 = E2.length > 0, v2 = false;\n" +
  "    for (const e5 of x2) {\n" +
  "      const { reexports: t3 } = e5;\n" +
  "      (t3 == null ? void 0 : t3.length) && (b2 = true, !v2 && t3.some((e6) => \"default\" === e6.reexported) && (v2 = true), \"es\" === a2 && (e5.reexports = t3.filter(({ reexported: e6 }) => !E2.find(({ exported: t4 }) => t4 === e6))));\n" +
  "    }\n" +
  "    if (!v2) {\n" +
  "      for (const { exported: e5 } of E2)\n" +
  "        if (\"default\" === e5) {\n" +
  "          v2 = true;\n" +
  "          break;\n" +
  "        }\n" +
  "    }\n" +
  "    const { intro: S2, outro: A2, banner: k2, footer: I2 } = await ga(n2, r2, this.getRenderedChunkInfo());\n" +
  "    return pa[a2](m2, { accessedGlobals: d2, dependencies: x2, exports: E2, hasDefaultExport: v2, hasExports: b2, id: h2.fileName, indent: p2, intro: S2, isEntryFacade: c2 || null !== s2 && s2.info.isEntry, isModuleFacade: null !== s2, log: i2, namedExportsMode: \"default\" !== t2, outro: A2, snippets: o2, usesTopLevelAwait: y2 }, n2), k2 && f2.prepend(k2), I2 && f2.append(I2), { chunk: this, magicString: f2, preliminaryFileName: h2, preliminarySourcemapFileName: u2, usedModules: g2 };\n" +
  "  }\n" +
  "  addImplicitlyLoadedBeforeFromModule(e4) {\n" +
  "    const { chunkByModule: t2, implicitlyLoadedBefore: s2 } = this;\n" +
  "    for (const i2 of e4.implicitlyLoadedBefore) {\n" +
  "      const e5 = t2.get(i2);\n" +
  "      e5 && e5 !== this && s2.add(e5);\n" +
  "    }\n" +
  "  }\n" +
  "  addNecessaryImportsForFacades() {\n" +
  "    for (const [e4, t2] of this.includedReexportsByModule)\n" +
  "      if (this.includedNamespaces.has(e4))\n" +
  "        for (const e5 of t2)\n" +
  "          this.imports.add(e5);\n" +
  "  }\n" +
  "  assignFacadeName({ fileName: e4, name: t2 }, s2, i2) {\n" +
  "    e4 ? this.fileName = e4 : this.name = this.outputOptions.sanitizeFileName(t2 || (i2 ? this.getPreserveModulesChunkNameFromModule(s2) : Ta(s2)));\n" +
  "  }\n" +
  "  checkCircularDependencyImport(e4, t2) {\n" +
  "    var _a2;\n" +
  "    const s2 = e4.module;\n" +
  "    if (s2 instanceof jo) {\n" +
  "      const l2 = this.chunkByModule.get(s2);\n" +
  "      let c2;\n" +
  "      do {\n" +
  "        if (c2 = t2.alternativeReexportModules.get(e4), c2) {\n" +
  "          this.chunkByModule.get(c2) !== l2 && this.inputOptions.onLog(Ae, (i2 = ((_a2 = s2.getExportNamesByVariable().get(e4)) == null ? void 0 : _a2[0]) || \"*\", n2 = s2.id, r2 = c2.id, o2 = t2.id, a2 = this.outputOptions.preserveModules, { code: \"CYCLIC_CROSS_CHUNK_REEXPORT\", exporter: n2, id: o2, message: `Export \"\u{24}{i2}\" of module \"\u{24}{V(n2)}\" was reexported through module \"\u{24}{V(r2)}\" while both modules are dependencies of each other and will end up in different chunks by current Rollup settings. This scenario is not well supported at the moment as it will produce a circular dependency between chunks and will likely lead to broken execution order.\n" +
  "Either change the import in \"\u{24}{V(o2)}\" to point directly to the exporting module or \u{24}{a2 ? 'do not use \"output.preserveModules\"' : 'reconfigure \"output.manualChunks\"'} to ensure these modules end up in the same chunk.`, reexporter: r2 })), t2 = c2;\n" +
  "        }\n" +
  "      } while (c2);\n" +
  "    }\n" +
  "    var i2, n2, r2, o2, a2;\n" +
  "  }\n" +
  "  ensureReexportsAreAvailableForModule(e4) {\n" +
  "    const t2 = [], s2 = e4.getExportNamesByVariable();\n" +
  "    for (const i2 of s2.keys()) {\n" +
  "      const s3 = i2 instanceof Eo, n2 = s3 ? i2.getBaseVariable() : i2;\n" +
  "      if (this.checkCircularDependencyImport(n2, e4), !(n2 instanceof xo && this.outputOptions.preserveModules)) {\n" +
  "        const e5 = n2.module;\n" +
  "        if (e5 instanceof jo) {\n" +
  "          const i3 = this.chunkByModule.get(e5);\n" +
  "          i3 && i3 !== this && (i3.exports.add(n2), t2.push(n2), s3 && this.imports.add(n2));\n" +
  "        }\n" +
  "      }\n" +
  "    }\n" +
  "    t2.length > 0 && this.includedReexportsByModule.set(e4, t2);\n" +
  "  }\n" +
  "  generateVariableName() {\n" +
  "    if (this.manualChunkAlias)\n" +
  "      return this.manualChunkAlias;\n" +
  "    const e4 = this.entryModules[0] || this.implicitEntryModules[0] || this.dynamicEntryModules[0] || this.orderedModules[this.orderedModules.length - 1];\n" +
  "    return e4 ? Ta(e4) : \"chunk\";\n" +
  "  }\n" +
  "  getChunkExportDeclarations(e4) {\n" +
  "    const t2 = [];\n" +
  "    for (const s2 of this.getExportNames()) {\n" +
  "      if (\"*\" === s2[0])\n" +
  "        continue;\n" +
  "      const i2 = this.exportsByName.get(s2);\n" +
  "      if (!(i2 instanceof Eo)) {\n" +
  "        const t3 = i2.module;\n" +
  "        if (t3) {\n" +
  "          const i3 = this.chunkByModule.get(t3);\n" +
  "          if (i3 !== this) {\n" +
  "            if (!i3 || \"es\" !== e4)\n" +
  "              continue;\n" +
  "            const t4 = this.renderedDependencies.get(i3);\n" +
  "            if (!t4)\n" +
  "              continue;\n" +
  "            const { imports: n3, reexports: r3 } = t4, o3 = r3 == null ? void 0 : r3.find(({ reexported: e5 }) => e5 === s2), a2 = n3 == null ? void 0 : n3.find(({ imported: e5 }) => e5 === (o3 == null ? void 0 : o3.imported));\n" +
  "            if (!a2)\n" +
  "              continue;\n" +
  "          }\n" +
  "        }\n" +
  "      }\n" +
  "      let n2 = null, r2 = false, o2 = i2.getName(this.snippets.getPropertyAccess);\n" +
  "      if (i2 instanceof Pi) {\n" +
  "        for (const e5 of i2.declarations)\n" +
  "          if (e5.parent instanceof nr || e5 instanceof rr && e5.declaration instanceof nr) {\n" +
  "            r2 = true;\n" +
  "            break;\n" +
  "          }\n" +
  "      } else\n" +
  "        i2 instanceof Eo && (n2 = o2, \"es\" === e4 && (o2 = i2.renderName));\n" +
  "      t2.push({ exported: s2, expression: n2, hoisted: r2, local: o2 });\n" +
  "    }\n" +
  "    return t2;\n" +
  "  }\n" +
  "  getDependenciesToBeDeconflicted(e4, t2, s2) {\n" +
  "    const i2 = /* @__PURE__ */ new Set(), n2 = /* @__PURE__ */ new Set(), r2 = /* @__PURE__ */ new Set();\n" +
  "    for (const t3 of [...this.exportNamesByVariable.keys(), ...this.imports])\n" +
  "      if (e4 || t3.isNamespace) {\n" +
  "        const o2 = t3.module;\n" +
  "        if (o2 instanceof Jt) {\n" +
  "          const a2 = this.externalChunkByModule.get(o2);\n" +
  "          i2.add(a2), e4 && (\"default\" === t3.name ? vr[s2(o2.id)] && n2.add(a2) : \"*\" === t3.name && Ar[s2(o2.id)] && r2.add(a2));\n" +
  "        } else {\n" +
  "          const s3 = this.chunkByModule.get(o2);\n" +
  "          s3 !== this && (i2.add(s3), e4 && \"default\" === s3.exportMode && t3.isNamespace && r2.add(s3));\n" +
  "        }\n" +
  "      }\n" +
  "    if (t2)\n" +
  "      for (const e5 of this.dependencies)\n" +
  "        i2.add(e5);\n" +
  "    return { deconflictedDefault: n2, deconflictedNamespace: r2, dependencies: i2 };\n" +
  "  }\n" +
  "  getDynamicDependencies() {\n" +
  "    return this.getIncludedDynamicImports().map((e4) => e4.facadeChunk || e4.chunk || e4.externalChunk || e4.resolution).filter((e4) => e4 !== this && (e4 instanceof La || e4 instanceof j));\n" +
  "  }\n" +
  "  getDynamicImportStringAndAssertions(e4, t2) {\n" +
  "    if (e4 instanceof Jt) {\n" +
  "      const s2 = this.externalChunkByModule.get(e4);\n" +
  "      return [`'\u{24}{s2.getImportPath(t2)}'`, s2.getImportAssertions(this.snippets)];\n" +
  "    }\n" +
  "    return [e4 || \"\", \"es\" === this.outputOptions.format && this.outputOptions.externalImportAssertions || null];\n" +
  "  }\n" +
  "  getFallbackChunkName() {\n" +
  "    return this.manualChunkAlias ? this.manualChunkAlias : this.dynamicName ? this.dynamicName : this.fileName ? T(this.fileName) : T(this.orderedModules[this.orderedModules.length - 1].id);\n" +
  "  }\n" +
  "  getImportSpecifiers() {\n" +
  "    const { interop: e4 } = this.outputOptions, t2 = /* @__PURE__ */ new Map();\n" +
  "    for (const s2 of this.imports) {\n" +
  "      const i2 = s2.module;\n" +
  "      let n2, r2;\n" +
  "      if (i2 instanceof Jt) {\n" +
  "        if (n2 = this.externalChunkByModule.get(i2), r2 = s2.name, \"default\" !== r2 && \"*\" !== r2 && \"defaultOnly\" === e4(i2.id))\n" +
  "          return Qe(Kt(i2.id, r2, false));\n" +
  "      } else\n" +
  "        n2 = this.chunkByModule.get(i2), r2 = n2.getVariableExportName(s2);\n" +
  "      U(t2, n2, W).push({ imported: r2, local: s2.getName(this.snippets.getPropertyAccess) });\n" +
  "    }\n" +
  "    return t2;\n" +
  "  }\n" +
  "  getIncludedDynamicImports() {\n" +
  "    if (this.includedDynamicImports)\n" +
  "      return this.includedDynamicImports;\n" +
  "    const e4 = [];\n" +
  "    for (const t2 of this.orderedModules)\n" +
  "      for (const { node: s2, resolution: i2 } of t2.dynamicImports)\n" +
  "        s2.included && e4.push(i2 instanceof jo ? { chunk: this.chunkByModule.get(i2), externalChunk: null, facadeChunk: this.facadeChunkByModule.get(i2), node: s2, resolution: i2 } : i2 instanceof Jt ? { chunk: null, externalChunk: this.externalChunkByModule.get(i2), facadeChunk: null, node: s2, resolution: i2 } : { chunk: null, externalChunk: null, facadeChunk: null, node: s2, resolution: i2 });\n" +
  "    return this.includedDynamicImports = e4;\n" +
  "  }\n" +
  "  getPreRenderedChunkInfo() {\n" +
  "    if (this.preRenderedChunkInfo)\n" +
  "      return this.preRenderedChunkInfo;\n" +
  "    const { dynamicEntryModules: e4, facadeModule: t2, implicitEntryModules: s2, orderedModules: i2 } = this;\n" +
  "    return this.preRenderedChunkInfo = { exports: this.getExportNames(), facadeModuleId: t2 && t2.id, isDynamicEntry: e4.length > 0, isEntry: !!(t2 == null ? void 0 : t2.info.isEntry), isImplicitEntry: s2.length > 0, moduleIds: i2.map(({ id: e5 }) => e5), name: this.getChunkName(), type: \"chunk\" };\n" +
  "  }\n" +
  "  getPreserveModulesChunkNameFromModule(e4) {\n" +
  "    const t2 = Va(e4);\n" +
  "    if (t2)\n" +
  "      return t2;\n" +
  "    const { preserveModulesRoot: s2, sanitizeFileName: i2 } = this.outputOptions, n2 = i2(P(e4.id.split(za, 1)[0])), r2 = N(n2), o2 = Oa.has(r2) ? n2.slice(0, -r2.length) : n2;\n" +
  "    return I(o2) ? s2 && R(o2).startsWith(s2) ? o2.slice(s2.length).replace(/^[/\\\\]/, \"\") : _(this.inputBase, o2) : `_virtual/\u{24}{C(o2)}`;\n" +
  "  }\n" +
  "  getReexportSpecifiers() {\n" +
  "    const { externalLiveBindings: e4, interop: t2 } = this.outputOptions, s2 = /* @__PURE__ */ new Map();\n" +
  "    for (let i2 of this.getExportNames()) {\n" +
  "      let n2, r2, o2 = false;\n" +
  "      if (\"*\" === i2[0]) {\n" +
  "        const s3 = i2.slice(1);\n" +
  "        \"defaultOnly\" === t2(s3) && this.inputOptions.onLog(Ae, Yt(s3)), o2 = e4, n2 = this.externalChunkByModule.get(this.modulesById.get(s3)), r2 = i2 = \"*\";\n" +
  "      } else {\n" +
  "        const s3 = this.exportsByName.get(i2);\n" +
  "        if (s3 instanceof Eo)\n" +
  "          continue;\n" +
  "        const a2 = s3.module;\n" +
  "        if (a2 instanceof jo) {\n" +
  "          if (n2 = this.chunkByModule.get(a2), n2 === this)\n" +
  "            continue;\n" +
  "          r2 = n2.getVariableExportName(s3), o2 = s3.isReassigned;\n" +
  "        } else {\n" +
  "          if (n2 = this.externalChunkByModule.get(a2), r2 = s3.name, \"default\" !== r2 && \"*\" !== r2 && \"defaultOnly\" === t2(a2.id))\n" +
  "            return Qe(Kt(a2.id, r2, true));\n" +
  "          o2 = e4 && (\"default\" !== r2 || Sr(t2(a2.id), true));\n" +
  "        }\n" +
  "      }\n" +
  "      U(s2, n2, W).push({ imported: r2, needsLiveBinding: o2, reexported: i2 });\n" +
  "    }\n" +
  "    return s2;\n" +
  "  }\n" +
  "  getReferencedFiles() {\n" +
  "    const e4 = /* @__PURE__ */ new Set();\n" +
  "    for (const t2 of this.orderedModules)\n" +
  "      for (const s2 of t2.importMetas) {\n" +
  "        const t3 = s2.getReferencedFileName(this.pluginDriver);\n" +
  "        t3 && e4.add(t3);\n" +
  "      }\n" +
  "    return [...e4];\n" +
  "  }\n" +
  "  getRenderedDependencies() {\n" +
  "    if (this.renderedDependencies)\n" +
  "      return this.renderedDependencies;\n" +
  "    const e4 = this.getImportSpecifiers(), t2 = this.getReexportSpecifiers(), s2 = /* @__PURE__ */ new Map(), i2 = this.getFileName();\n" +
  "    for (const n2 of this.dependencies) {\n" +
  "      const r2 = e4.get(n2) || null, o2 = t2.get(n2) || null, a2 = n2 instanceof j || \"default\" !== n2.exportMode, l2 = n2.getImportPath(i2);\n" +
  "      s2.set(n2, { assertions: n2 instanceof j ? n2.getImportAssertions(this.snippets) : null, defaultVariableName: n2.defaultVariableName, globalName: n2 instanceof j && (\"umd\" === this.outputOptions.format || \"iife\" === this.outputOptions.format) && Da(n2, this.outputOptions.globals, null !== (r2 || o2), this.inputOptions.onLog), importPath: l2, imports: r2, isChunk: n2 instanceof La, name: n2.variableName, namedExportsMode: a2, namespaceVariableName: n2.namespaceVariableName, reexports: o2 });\n" +
  "    }\n" +
  "    return this.renderedDependencies = s2;\n" +
  "  }\n" +
  "  inlineChunkDependencies(e4) {\n" +
  "    for (const t2 of e4.dependencies)\n" +
  "      this.dependencies.has(t2) || (this.dependencies.add(t2), t2 instanceof La && this.inlineChunkDependencies(t2));\n" +
  "  }\n" +
  "  renderModules(e4) {\n" +
  "    var _a2;\n" +
  "    const { accessedGlobalsByScope: t2, dependencies: s2, exportNamesByVariable: i2, includedNamespaces: n2, inputOptions: { onLog: r2 }, isEmpty: o2, orderedModules: a2, outputOptions: l2, pluginDriver: c2, renderedModules: h2, snippets: u2 } = this, { compact: d2, dynamicImportFunction: p2, format: f2, freeze: m2, namespaceToStringTag: g2 } = l2, { _: x2, cnst: b2, n: v2 } = u2;\n" +
  "    this.setDynamicImportResolutions(e4), this.setImportMetaResolutions(e4), this.setIdentifierRenderResolutions();\n" +
  "    const S2 = new E({ separator: `\u{24}{v2}\u{24}{v2}` }), A2 = function(e5, t3) {\n" +
  "      if (true !== t3.indent)\n" +
  "        return t3.indent;\n" +
  "      for (const t4 of e5) {\n" +
  "        const e6 = Sa(t4.originalCode);\n" +
  "        if (null !== e6)\n" +
  "          return e6;\n" +
  "      }\n" +
  "      return \"	\";\n" +
  "    }(a2, l2), k2 = [];\n" +
  "    let I2 = \"\";\n" +
  "    const w2 = /* @__PURE__ */ new Set(), P2 = /* @__PURE__ */ new Map(), C2 = { accessedDocumentCurrentScript: false, dynamicImportFunction: p2, exportNamesByVariable: i2, format: f2, freeze: m2, indent: A2, namespaceToStringTag: g2, pluginDriver: c2, snippets: u2, useOriginalName: null };\n" +
  "    let \u{24}2 = false;\n" +
  "    for (const e5 of a2) {\n" +
  "      let s3, i3 = 0;\n" +
  "      if (e5.isIncluded() || n2.has(e5)) {\n" +
  "        const r4 = e5.render(C2);\n" +
  "        !C2.accessedDocumentCurrentScript && Yr.includes(f2) && ((_a2 = this.accessedGlobalsByScope.get(e5.scope)) == null ? void 0 : _a2.delete(br)), C2.accessedDocumentCurrentScript = false, { source: s3 } = r4, \u{24}2 || (\u{24}2 = r4.usesTopLevelAwait), i3 = s3.length(), i3 && (d2 && s3.lastLine().includes(\"//\") && s3.append(\"\\n\"), P2.set(e5, s3), S2.addSource(s3), k2.push(e5));\n" +
  "        const o4 = e5.namespace;\n" +
  "        if (n2.has(e5)) {\n" +
  "          const e6 = o4.renderBlock(C2);\n" +
  "          o4.renderFirst() ? I2 += v2 + e6 : S2.addSource(new y(e6));\n" +
  "        }\n" +
  "        const a3 = t2.get(e5.scope);\n" +
  "        if (a3)\n" +
  "          for (const e6 of a3)\n" +
  "            w2.add(e6);\n" +
  "      }\n" +
  "      const { renderedExports: r3, removedExports: o3 } = e5.getRenderedExports();\n" +
  "      h2[e5.id] = { get code() {\n" +
  "        return (s3 == null ? void 0 : s3.toString()) ?? null;\n" +
  "      }, originalLength: e5.originalCode.length, removedExports: o3, renderedExports: r3, renderedLength: i3 };\n" +
  "    }\n" +
  "    I2 && S2.prepend(I2 + v2 + v2), this.needsExportsShim && S2.prepend(`\u{24}{v2}\u{24}{b2} \u{24}{go}\u{24}{x2}=\u{24}{x2}void 0;\u{24}{v2}\u{24}{v2}`);\n" +
  "    const N2 = d2 ? S2 : S2.trim();\n" +
  "    var _2;\n" +
  "    return o2 && 0 === this.getExportNames().length && 0 === s2.size && r2(Ae, { code: \"EMPTY_BUNDLE\", message: `Generated an empty chunk: \"\u{24}{_2 = this.getChunkName()}\".`, names: [_2] }), { accessedGlobals: w2, indent: A2, magicString: S2, renderedSource: N2, usedModules: k2, usesTopLevelAwait: \u{24}2 };\n" +
  "  }\n" +
  "  setDynamicImportResolutions(e4) {\n" +
  "    const { accessedGlobalsByScope: t2, outputOptions: s2, pluginDriver: i2, snippets: n2 } = this;\n" +
  "    for (const r2 of this.getIncludedDynamicImports())\n" +
  "      if (r2.chunk) {\n" +
  "        const { chunk: o2, facadeChunk: a2, node: l2, resolution: c2 } = r2;\n" +
  "        o2 === this ? l2.setInternalResolution(c2.namespace) : l2.setExternalResolution((a2 || o2).exportMode, c2, s2, n2, i2, t2, `'\u{24}{(a2 || o2).getImportPath(e4)}'`, !(a2 == null ? void 0 : a2.strictFacade) && o2.exportNamesByVariable.get(c2.namespace)[0], null);\n" +
  "      } else {\n" +
  "        const { node: o2, resolution: a2 } = r2, [l2, c2] = this.getDynamicImportStringAndAssertions(a2, e4);\n" +
  "        o2.setExternalResolution(\"external\", a2, s2, n2, i2, t2, l2, false, c2);\n" +
  "      }\n" +
  "  }\n" +
  "  setIdentifierRenderResolutions() {\n" +
  "    const { format: e4, interop: t2, namespaceToStringTag: s2, preserveModules: i2, externalLiveBindings: n2 } = this.outputOptions, r2 = /* @__PURE__ */ new Set();\n" +
  "    for (const t3 of this.getExportNames()) {\n" +
  "      const s3 = this.exportsByName.get(t3);\n" +
  "      \"es\" !== e4 && \"system\" !== e4 && s3.isReassigned && !s3.isId ? s3.setRenderNames(\"exports\", t3) : s3 instanceof Eo ? r2.add(s3) : s3.setRenderNames(null, null);\n" +
  "    }\n" +
  "    for (const e5 of this.orderedModules)\n" +
  "      if (e5.needsExportShim) {\n" +
  "        this.needsExportsShim = true;\n" +
  "        break;\n" +
  "      }\n" +
  "    const o2 = /* @__PURE__ */ new Set([\"Object\", \"Promise\"]);\n" +
  "    switch (this.needsExportsShim && o2.add(go), s2 && o2.add(\"Symbol\"), e4) {\n" +
  "      case \"system\":\n" +
  "        o2.add(\"module\").add(\"exports\");\n" +
  "        break;\n" +
  "      case \"es\":\n" +
  "        break;\n" +
  "      case \"cjs\":\n" +
  "        o2.add(\"module\").add(\"require\").add(\"__filename\").add(\"__dirname\");\n" +
  "      default:\n" +
  "        o2.add(\"exports\");\n" +
  "        for (const e5 of Br)\n" +
  "          o2.add(e5);\n" +
  "    }\n" +
  "    xa(this.orderedModules, this.getDependenciesToBeDeconflicted(\"es\" !== e4 && \"system\" !== e4, \"amd\" === e4 || \"umd\" === e4 || \"iife\" === e4, t2), this.imports, o2, e4, t2, i2, n2, this.chunkByModule, this.externalChunkByModule, r2, this.exportNamesByVariable, this.accessedGlobalsByScope, this.includedNamespaces);\n" +
  "  }\n" +
  "  setImportMetaResolutions(e4) {\n" +
  "    const { accessedGlobalsByScope: t2, includedNamespaces: s2, orderedModules: i2, outputOptions: { format: n2 } } = this;\n" +
  "    for (const r2 of i2) {\n" +
  "      for (const s3 of r2.importMetas)\n" +
  "        s3.setResolution(n2, t2, e4);\n" +
  "      s2.has(r2) && r2.namespace.prepare(t2);\n" +
  "    }\n" +
  "  }\n" +
  "  setUpChunkImportsAndExportsForModule(e4) {\n" +
  "    const t2 = new Set(e4.includedImports);\n" +
  "    if (!this.outputOptions.preserveModules && this.includedNamespaces.has(e4)) {\n" +
  "      const s2 = e4.namespace.getMemberVariables();\n" +
  "      for (const e5 of Object.values(s2))\n" +
  "        e5.included && t2.add(e5);\n" +
  "    }\n" +
  "    for (let s2 of t2) {\n" +
  "      s2 instanceof ho && (s2 = s2.getOriginalVariable()), s2 instanceof Eo && (s2 = s2.getBaseVariable());\n" +
  "      const t3 = this.chunkByModule.get(s2.module);\n" +
  "      t3 !== this && (this.imports.add(s2), s2.module instanceof jo && (this.checkCircularDependencyImport(s2, e4), s2 instanceof xo && this.outputOptions.preserveModules || t3.exports.add(s2)));\n" +
  "    }\n" +
  "    (this.includedNamespaces.has(e4) || e4.info.isEntry && false !== e4.preserveSignature || e4.includedDynamicImporters.some((e5) => this.chunkByModule.get(e5) !== this)) && this.ensureReexportsAreAvailableForModule(e4);\n" +
  "    for (const { node: t3, resolution: s2 } of e4.dynamicImports)\n" +
  "      t3.included && s2 instanceof jo && this.chunkByModule.get(s2) === this && !this.includedNamespaces.has(s2) && (this.includedNamespaces.add(s2), this.ensureReexportsAreAvailableForModule(s2));\n" +
  "  }\n" +
  "}\n" +
  "function Ta(e4) {\n" +
  "  return Va(e4) ?? T(e4.id);\n" +
  "}\n" +
  "function Va(e4) {\n" +
  "  var _a2, _b;\n" +
  "  return ((_a2 = e4.chunkNames.find(({ isUserDefined: e5 }) => e5)) == null ? void 0 : _a2.name) ?? ((_b = e4.chunkNames[0]) == null ? void 0 : _b.name);\n" +
  "}\n" +
  "function Ba(e4, t2) {\n" +
  "  const s2 = {};\n" +
  "  for (const [i2, n2] of e4) {\n" +
  "    const e5 = /* @__PURE__ */ new Set();\n" +
  "    if (n2.imports)\n" +
  "      for (const { imported: t3 } of n2.imports)\n" +
  "        e5.add(t3);\n" +
  "    if (n2.reexports)\n" +
  "      for (const { imported: t3 } of n2.reexports)\n" +
  "        e5.add(t3);\n" +
  "    s2[t2(i2)] = [...e5];\n" +
  "  }\n" +
  "  return s2;\n" +
  "}\n" +
  "const za = /[#?]/, Fa = (e4) => e4.getFileName();\n" +
  "function* ja(e4) {\n" +
  "  for (const t2 of e4)\n" +
  "    yield* t2;\n" +
  "}\n" +
  "function Ua(e4, t2, s2, i2) {\n" +
  "  const { chunkDefinitions: n2, modulesInManualChunks: r2 } = function(e5) {\n" +
  "    const t3 = [], s3 = new Set(e5.keys()), i3 = /* @__PURE__ */ Object.create(null);\n" +
  "    for (const [t4, n3] of e5)\n" +
  "      Ga(t4, i3[n3] || (i3[n3] = []), s3);\n" +
  "    for (const [e6, s4] of Object.entries(i3))\n" +
  "      t3.push({ alias: e6, modules: s4 });\n" +
  "    return { chunkDefinitions: t3, modulesInManualChunks: s3 };\n" +
  "  }(t2), { allEntries: o2, dependentEntriesByModule: a2, dynamicallyDependentEntriesByDynamicEntry: l2, dynamicImportsByEntry: c2 } = function(e5) {\n" +
  "    const t3 = /* @__PURE__ */ new Set(), s3 = /* @__PURE__ */ new Map(), i3 = [], n3 = new Set(e5);\n" +
  "    let r3 = 0;\n" +
  "    for (const e6 of n3) {\n" +
  "      const o4 = /* @__PURE__ */ new Set();\n" +
  "      i3.push(o4);\n" +
  "      const a4 = /* @__PURE__ */ new Set([e6]);\n" +
  "      for (const e7 of a4) {\n" +
  "        U(s3, e7, G).add(r3);\n" +
  "        for (const t4 of e7.getDependenciesToBeIncluded())\n" +
  "          t4 instanceof Jt || a4.add(t4);\n" +
  "        for (const { resolution: s4 } of e7.dynamicImports)\n" +
  "          s4 instanceof jo && s4.includedDynamicImporters.length > 0 && !n3.has(s4) && (t3.add(s4), n3.add(s4), o4.add(s4));\n" +
  "        for (const s4 of e7.implicitlyLoadedBefore)\n" +
  "          n3.has(s4) || (t3.add(s4), n3.add(s4));\n" +
  "      }\n" +
  "      r3++;\n" +
  "    }\n" +
  "    const o3 = [...n3], { dynamicEntries: a3, dynamicImportsByEntry: l3 } = function(e6, t4, s4) {\n" +
  "      const i4 = /* @__PURE__ */ new Map(), n4 = /* @__PURE__ */ new Set();\n" +
  "      for (const [s5, r5] of e6.entries())\n" +
  "        i4.set(r5, s5), t4.has(r5) && n4.add(s5);\n" +
  "      const r4 = [];\n" +
  "      for (const e7 of s4) {\n" +
  "        const t5 = /* @__PURE__ */ new Set();\n" +
  "        for (const s5 of e7)\n" +
  "          t5.add(i4.get(s5));\n" +
  "        r4.push(t5);\n" +
  "      }\n" +
  "      return { dynamicEntries: n4, dynamicImportsByEntry: r4 };\n" +
  "    }(o3, t3, i3);\n" +
  "    return { allEntries: o3, dependentEntriesByModule: s3, dynamicallyDependentEntriesByDynamicEntry: Wa(s3, a3, o3), dynamicImportsByEntry: l3 };\n" +
  "  }(e4), h2 = qa(function* (e5, t3) {\n" +
  "    for (const [s3, i3] of e5)\n" +
  "      t3.has(s3) || (yield { dependentEntries: i3, modules: [s3] });\n" +
  "  }(a2, r2));\n" +
  "  return function(e5, t3, s3, i3) {\n" +
  "    const n3 = i3.map(() => 0n), r3 = i3.map((e6, s4) => t3.has(s4) ? -1n : 0n);\n" +
  "    let o3 = 1n;\n" +
  "    for (const { dependentEntries: t4 } of e5) {\n" +
  "      for (const e6 of t4)\n" +
  "        n3[e6] |= o3;\n" +
  "      o3 <<= 1n;\n" +
  "    }\n" +
  "    const a3 = t3;\n" +
  "    for (const [e6, t4] of a3) {\n" +
  "      a3.delete(e6);\n" +
  "      const i4 = r3[e6];\n" +
  "      let o4 = i4;\n" +
  "      for (const e7 of t4)\n" +
  "        o4 &= n3[e7] | r3[e7];\n" +
  "      if (o4 !== i4) {\n" +
  "        r3[e6] = o4;\n" +
  "        for (const t5 of s3[e6])\n" +
  "          U(a3, t5, G).add(e6);\n" +
  "      }\n" +
  "    }\n" +
  "    o3 = 1n;\n" +
  "    for (const { dependentEntries: t4 } of e5) {\n" +
  "      for (const e6 of t4)\n" +
  "        (r3[e6] & o3) === o3 && t4.delete(e6);\n" +
  "      o3 <<= 1n;\n" +
  "    }\n" +
  "  }(h2, l2, c2, o2), n2.push(...function(e5, t3, s3, i3) {\n" +
  "    Oo(\"optimize chunks\", 3);\n" +
  "    const n3 = function(e6, t4, s4) {\n" +
  "      const i4 = [], n4 = [], r3 = /* @__PURE__ */ new Map(), o3 = [];\n" +
  "      let a3 = 0n, l3 = 1n;\n" +
  "      for (const { dependentEntries: t5, modules: c3 } of e6) {\n" +
  "        const e7 = { containedAtoms: l3, correlatedAtoms: 0n, dependencies: /* @__PURE__ */ new Set(), dependentChunks: /* @__PURE__ */ new Set(), dependentEntries: t5, modules: c3, pure: true, size: 0 };\n" +
  "        let h3 = 0, u2 = true;\n" +
  "        for (const t6 of c3)\n" +
  "          r3.set(t6, e7), t6.isIncluded() && (u2 && (u2 = !t6.hasEffects()), h3 += s4 > 1 ? t6.estimateSize() : 1);\n" +
  "        e7.pure = u2, e7.size = h3, o3.push(h3), u2 || (a3 |= l3), (h3 < s4 ? i4 : n4).push(e7), l3 <<= 1n;\n" +
  "      }\n" +
  "      if (0 === i4.length)\n" +
  "        return null;\n" +
  "      return a3 |= function(e7, t5, s5, i5) {\n" +
  "        const n5 = /* @__PURE__ */ new Map();\n" +
  "        let r4 = 0n;\n" +
  "        const o4 = [];\n" +
  "        for (let e8 = 0; e8 < s5; e8++)\n" +
  "          o4.push(0n);\n" +
  "        for (const s6 of e7) {\n" +
  "          s6.sort(Ya);\n" +
  "          for (const e8 of s6) {\n" +
  "            const { dependencies: s7, dependentEntries: a4, modules: l4 } = e8;\n" +
  "            for (const o5 of l4)\n" +
  "              for (const a5 of o5.getDependenciesToBeIncluded())\n" +
  "                if (a5 instanceof Jt)\n" +
  "                  a5.info.moduleSideEffects && (e8.containedAtoms |= U(n5, a5, () => {\n" +
  "                    const e9 = i5;\n" +
  "                    return i5 <<= 1n, r4 |= e9, e9;\n" +
  "                  }));\n" +
  "                else {\n" +
  "                  const i6 = t5.get(a5);\n" +
  "                  i6 && i6 !== e8 && (s7.add(i6), i6.dependentChunks.add(e8));\n" +
  "                }\n" +
  "            const { containedAtoms: c3 } = e8;\n" +
  "            for (const e9 of a4)\n" +
  "              o4[e9] |= c3;\n" +
  "          }\n" +
  "        }\n" +
  "        for (const t6 of e7)\n" +
  "          for (const e8 of t6) {\n" +
  "            const { dependentEntries: t7 } = e8;\n" +
  "            e8.correlatedAtoms = -1n;\n" +
  "            for (const s6 of t7)\n" +
  "              e8.correlatedAtoms &= o4[s6];\n" +
  "          }\n" +
  "        return r4;\n" +
  "      }([n4, i4], r3, t4, l3), { big: new Set(n4), sideEffectAtoms: a3, sizeByAtom: o3, small: new Set(i4) };\n" +
  "    }(e5, t3, s3);\n" +
  "    if (!n3)\n" +
  "      return Do(\"optimize chunks\", 3), e5;\n" +
  "    return s3 > 1 && i3(\"info\", Wt(e5.length, n3.small.size, \"Initially\")), function(e6, t4) {\n" +
  "      const { small: s4 } = e6;\n" +
  "      for (const i4 of s4) {\n" +
  "        const n4 = Ha(i4, e6, t4 <= 1 ? 1 : 1 / 0);\n" +
  "        if (n4) {\n" +
  "          const { containedAtoms: r3, correlatedAtoms: o3, modules: a3, pure: l3, size: c3 } = i4;\n" +
  "          s4.delete(i4), Ka(n4, t4, e6).delete(n4), n4.modules.push(...a3), n4.size += c3, n4.pure && (n4.pure = l3);\n" +
  "          const { dependencies: h3, dependentChunks: u2, dependentEntries: d2 } = n4;\n" +
  "          n4.correlatedAtoms &= o3, n4.containedAtoms |= r3;\n" +
  "          for (const e7 of i4.dependentEntries)\n" +
  "            d2.add(e7);\n" +
  "          for (const e7 of i4.dependencies)\n" +
  "            h3.add(e7), e7.dependentChunks.delete(i4), e7.dependentChunks.add(n4);\n" +
  "          for (const e7 of i4.dependentChunks)\n" +
  "            u2.add(e7), e7.dependencies.delete(i4), e7.dependencies.add(n4);\n" +
  "          h3.delete(n4), u2.delete(n4), Ka(n4, t4, e6).add(n4);\n" +
  "        }\n" +
  "      }\n" +
  "    }(n3, s3), s3 > 1 && i3(\"info\", Wt(n3.small.size + n3.big.size, n3.small.size, \"After merging chunks\")), Do(\"optimize chunks\", 3), [...n3.small, ...n3.big];\n" +
  "  }(qa(h2), o2.length, s2, i2).map(({ modules: e5 }) => ({ alias: null, modules: e5 }))), n2;\n" +
  "}\n" +
  "function Ga(e4, t2, s2) {\n" +
  "  const i2 = /* @__PURE__ */ new Set([e4]);\n" +
  "  for (const e5 of i2) {\n" +
  "    s2.add(e5), t2.push(e5);\n" +
  "    for (const t3 of e5.dependencies)\n" +
  "      t3 instanceof Jt || s2.has(t3) || i2.add(t3);\n" +
  "  }\n" +
  "}\n" +
  "function Wa(e4, t2, s2) {\n" +
  "  const i2 = /* @__PURE__ */ new Map();\n" +
  "  for (const n2 of t2) {\n" +
  "    const t3 = U(i2, n2, G), r2 = s2[n2];\n" +
  "    for (const s3 of ja([r2.includedDynamicImporters, r2.implicitlyLoadedAfter]))\n" +
  "      for (const i3 of e4.get(s3))\n" +
  "        t3.add(i3);\n" +
  "  }\n" +
  "  return i2;\n" +
  "}\n" +
  "function qa(e4) {\n" +
  "  var t2;\n" +
  "  const s2 = /* @__PURE__ */ Object.create(null);\n" +
  "  for (const { dependentEntries: i2, modules: n2 } of e4) {\n" +
  "    let e5 = 0n;\n" +
  "    for (const t3 of i2)\n" +
  "      e5 |= 1n << BigInt(t3);\n" +
  "    (s2[t2 = String(e5)] || (s2[t2] = { dependentEntries: new Set(i2), modules: [] })).modules.push(...n2);\n" +
  "  }\n" +
  "  return Object.values(s2);\n" +
  "}\n" +
  "function Ha(e4, { big: t2, sideEffectAtoms: s2, sizeByAtom: i2, small: n2 }, r2) {\n" +
  "  let o2 = null;\n" +
  "  for (const a2 of ja([n2, t2])) {\n" +
  "    if (e4 === a2)\n" +
  "      continue;\n" +
  "    const t3 = Xa(e4, a2, r2, s2, i2);\n" +
  "    if (t3 < r2) {\n" +
  "      if (o2 = a2, 0 === t3)\n" +
  "        break;\n" +
  "      r2 = t3;\n" +
  "    }\n" +
  "  }\n" +
  "  return o2;\n" +
  "}\n" +
  "function Ka(e4, t2, s2) {\n" +
  "  return e4.size < t2 ? s2.small : s2.big;\n" +
  "}\n" +
  "function Ya({ size: e4 }, { size: t2 }) {\n" +
  "  return e4 - t2;\n" +
  "}\n" +
  "function Xa(e4, t2, s2, i2, n2) {\n" +
  "  const r2 = Qa(e4, t2, s2, i2, n2);\n" +
  "  return r2 < s2 ? r2 + Qa(t2, e4, s2 - r2, i2, n2) : 1 / 0;\n" +
  "}\n" +
  "function Qa(e4, t2, s2, i2, n2) {\n" +
  "  const { correlatedAtoms: r2 } = t2;\n" +
  "  let o2 = e4.containedAtoms;\n" +
  "  const a2 = o2 & i2;\n" +
  "  if ((r2 & a2) !== a2)\n" +
  "    return 1 / 0;\n" +
  "  const l2 = new Set(e4.dependencies);\n" +
  "  for (const { dependencies: e5, containedAtoms: s3 } of l2) {\n" +
  "    o2 |= s3;\n" +
  "    const n3 = s3 & i2;\n" +
  "    if ((r2 & n3) !== n3)\n" +
  "      return 1 / 0;\n" +
  "    for (const s4 of e5) {\n" +
  "      if (s4 === t2)\n" +
  "        return 1 / 0;\n" +
  "      l2.add(s4);\n" +
  "    }\n" +
  "  }\n" +
  "  return function(e5, t3, s3) {\n" +
  "    let i3 = 0, n3 = 0, r3 = 1n;\n" +
  "    const { length: o3 } = s3;\n" +
  "    for (; n3 < o3; n3++)\n" +
  "      if ((e5 & r3) === r3 && (i3 += s3[n3]), r3 <<= 1n, i3 >= t3)\n" +
  "        return 1 / 0;\n" +
  "    return i3;\n" +
  "  }(o2 & ~r2, s2, n2);\n" +
  "}\n" +
  "const Za = (e4, t2) => e4.execIndex > t2.execIndex ? 1 : -1;\n" +
  "function Ja(e4, t2, s2) {\n" +
  "  const i2 = Symbol(e4.id), n2 = [e4.id];\n" +
  "  let r2 = t2;\n" +
  "  for (e4.cycles.add(i2); r2 !== e4; )\n" +
  "    r2.cycles.add(i2), n2.push(r2.id), r2 = s2.get(r2);\n" +
  "  return n2.push(n2[0]), n2.reverse(), n2;\n" +
  "}\n" +
  "const el = (e4, t2) => t2 ? `(\u{24}{e4})` : e4, tl = /^(?!\\d)[\\w\u{24}]+\u{24}/;\n" +
  "class sl {\n" +
  "  constructor(e4, t2) {\n" +
  "    this.isOriginal = true, this.filename = e4, this.content = t2;\n" +
  "  }\n" +
  "  traceSegment(e4, t2, s2) {\n" +
  "    return { column: t2, line: e4, name: s2, source: this };\n" +
  "  }\n" +
  "}\n" +
  "class il {\n" +
  "  constructor(e4, t2) {\n" +
  "    this.sources = t2, this.names = e4.names, this.mappings = e4.mappings;\n" +
  "  }\n" +
  "  traceMappings() {\n" +
  "    const e4 = [], t2 = /* @__PURE__ */ new Map(), s2 = [], i2 = [], n2 = /* @__PURE__ */ new Map(), r2 = [];\n" +
  "    for (const o2 of this.mappings) {\n" +
  "      const a2 = [];\n" +
  "      for (const r3 of o2) {\n" +
  "        if (1 === r3.length)\n" +
  "          continue;\n" +
  "        const o3 = this.sources[r3[1]];\n" +
  "        if (!o3)\n" +
  "          continue;\n" +
  "        const l2 = o3.traceSegment(r3[2], r3[3], 5 === r3.length ? this.names[r3[4]] : \"\");\n" +
  "        if (l2) {\n" +
  "          const { column: o4, line: c2, name: h2, source: { content: u2, filename: d2 } } = l2;\n" +
  "          let p2 = t2.get(d2);\n" +
  "          if (void 0 === p2)\n" +
  "            p2 = e4.length, e4.push(d2), t2.set(d2, p2), s2[p2] = u2;\n" +
  "          else if (null == s2[p2])\n" +
  "            s2[p2] = u2;\n" +
  "          else if (null != u2 && s2[p2] !== u2)\n" +
  "            return Qe(Ht(d2));\n" +
  "          const f2 = [r3[0], p2, c2, o4];\n" +
  "          if (h2) {\n" +
  "            let e5 = n2.get(h2);\n" +
  "            void 0 === e5 && (e5 = i2.length, i2.push(h2), n2.set(h2, e5)), f2[4] = e5;\n" +
  "          }\n" +
  "          a2.push(f2);\n" +
  "        }\n" +
  "      }\n" +
  "      r2.push(a2);\n" +
  "    }\n" +
  "    return { mappings: r2, names: i2, sources: e4, sourcesContent: s2 };\n" +
  "  }\n" +
  "  traceSegment(e4, t2, s2) {\n" +
  "    const i2 = this.mappings[e4];\n" +
  "    if (!i2)\n" +
  "      return null;\n" +
  "    let n2 = 0, r2 = i2.length - 1;\n" +
  "    for (; n2 <= r2; ) {\n" +
  "      const e5 = n2 + r2 >> 1, o2 = i2[e5];\n" +
  "      if (o2[0] === t2 || n2 === r2) {\n" +
  "        if (1 == o2.length)\n" +
  "          return null;\n" +
  "        const e6 = this.sources[o2[1]];\n" +
  "        return e6 ? e6.traceSegment(o2[2], o2[3], 5 === o2.length ? this.names[o2[4]] : s2) : null;\n" +
  "      }\n" +
  "      o2[0] > t2 ? r2 = e5 - 1 : n2 = e5 + 1;\n" +
  "    }\n" +
  "    return null;\n" +
  "  }\n" +
  "}\n" +
  "function nl(e4) {\n" +
  "  return function(t2, s2) {\n" +
  "    return s2.missing ? (e4(Ae, (i2 = s2.plugin, { code: Pt, message: `Sourcemap is likely to be incorrect: a plugin (\u{24}{i2}) was used to transform files, but didn't generate a sourcemap for the transformation. Consult the plugin documentation for help`, plugin: i2, url: De(Te) })), new il({ mappings: [], names: [] }, [t2])) : new il(s2, [t2]);\n" +
  "    var i2;\n" +
  "  };\n" +
  "}\n" +
  "function rl(e4, t2, s2, i2, n2) {\n" +
  "  let r2;\n" +
  "  if (s2) {\n" +
  "    const t3 = s2.sources, i3 = s2.sourcesContent || [], n3 = \u{24}(e4) || \".\", o2 = s2.sourceRoot || \".\", a2 = t3.map((e5, t4) => new sl(R(n3, o2, e5), i3[t4]));\n" +
  "    r2 = new il(s2, a2);\n" +
  "  } else\n" +
  "    r2 = new sl(e4, t2);\n" +
  "  return i2.reduce(n2, r2);\n" +
  "}\n" +
  "var ol = {}, al = ll;\n" +
  "function ll(e4, t2) {\n" +
  "  if (!e4)\n" +
  "    throw new Error(t2 || \"Assertion failed\");\n" +
  "}\n" +
  "ll.equal = function(e4, t2, s2) {\n" +
  "  if (e4 != t2)\n" +
  "    throw new Error(s2 || \"Assertion failed: \" + e4 + \" != \" + t2);\n" +
  "};\n" +
  "var cl = { exports: {} };\n" +
  "\"function\" == typeof Object.create ? cl.exports = function(e4, t2) {\n" +
  "  t2 && (e4.super_ = t2, e4.prototype = Object.create(t2.prototype, { constructor: { value: e4, enumerable: false, writable: true, configurable: true } }));\n" +
  "} : cl.exports = function(e4, t2) {\n" +
  "  if (t2) {\n" +
  "    e4.super_ = t2;\n" +
  "    var s2 = function() {\n" +
  "    };\n" +
  "    s2.prototype = t2.prototype, e4.prototype = new s2(), e4.prototype.constructor = e4;\n" +
  "  }\n" +
  "};\n" +
  "var hl = cl.exports, ul = al, dl = hl;\n" +
  "function pl(e4, t2) {\n" +
  "  return 55296 == (64512 & e4.charCodeAt(t2)) && (!(t2 < 0 || t2 + 1 >= e4.length) && 56320 == (64512 & e4.charCodeAt(t2 + 1)));\n" +
  "}\n" +
  "function fl(e4) {\n" +
  "  return (e4 >>> 24 | e4 >>> 8 & 65280 | e4 << 8 & 16711680 | (255 & e4) << 24) >>> 0;\n" +
  "}\n" +
  "function ml(e4) {\n" +
  "  return 1 === e4.length ? \"0\" + e4 : e4;\n" +
  "}\n" +
  "function gl(e4) {\n" +
  "  return 7 === e4.length ? \"0\" + e4 : 6 === e4.length ? \"00\" + e4 : 5 === e4.length ? \"000\" + e4 : 4 === e4.length ? \"0000\" + e4 : 3 === e4.length ? \"00000\" + e4 : 2 === e4.length ? \"000000\" + e4 : 1 === e4.length ? \"0000000\" + e4 : e4;\n" +
  "}\n" +
  "ol.inherits = dl, ol.toArray = function(e4, t2) {\n" +
  "  if (Array.isArray(e4))\n" +
  "    return e4.slice();\n" +
  "  if (!e4)\n" +
  "    return [];\n" +
  "  var s2 = [];\n" +
  "  if (\"string\" == typeof e4)\n" +
  "    if (t2) {\n" +
  "      if (\"hex\" === t2)\n" +
  "        for ((e4 = e4.replace(/[^a-z0-9]+/gi, \"\")).length % 2 != 0 && (e4 = \"0\" + e4), n2 = 0; n2 < e4.length; n2 += 2)\n" +
  "          s2.push(parseInt(e4[n2] + e4[n2 + 1], 16));\n" +
  "    } else\n" +
  "      for (var i2 = 0, n2 = 0; n2 < e4.length; n2++) {\n" +
  "        var r2 = e4.charCodeAt(n2);\n" +
  "        r2 < 128 ? s2[i2++] = r2 : r2 < 2048 ? (s2[i2++] = r2 >> 6 | 192, s2[i2++] = 63 & r2 | 128) : pl(e4, n2) ? (r2 = 65536 + ((1023 & r2) << 10) + (1023 & e4.charCodeAt(++n2)), s2[i2++] = r2 >> 18 | 240, s2[i2++] = r2 >> 12 & 63 | 128, s2[i2++] = r2 >> 6 & 63 | 128, s2[i2++] = 63 & r2 | 128) : (s2[i2++] = r2 >> 12 | 224, s2[i2++] = r2 >> 6 & 63 | 128, s2[i2++] = 63 & r2 | 128);\n" +
  "      }\n" +
  "  else\n" +
  "    for (n2 = 0; n2 < e4.length; n2++)\n" +
  "      s2[n2] = 0 | e4[n2];\n" +
  "  return s2;\n" +
  "}, ol.toHex = function(e4) {\n" +
  "  for (var t2 = \"\", s2 = 0; s2 < e4.length; s2++)\n" +
  "    t2 += ml(e4[s2].toString(16));\n" +
  "  return t2;\n" +
  "}, ol.htonl = fl, ol.toHex32 = function(e4, t2) {\n" +
  "  for (var s2 = \"\", i2 = 0; i2 < e4.length; i2++) {\n" +
  "    var n2 = e4[i2];\n" +
  "    \"little\" === t2 && (n2 = fl(n2)), s2 += gl(n2.toString(16));\n" +
  "  }\n" +
  "  return s2;\n" +
  "}, ol.zero2 = ml, ol.zero8 = gl, ol.join32 = function(e4, t2, s2, i2) {\n" +
  "  var n2 = s2 - t2;\n" +
  "  ul(n2 % 4 == 0);\n" +
  "  for (var r2 = new Array(n2 / 4), o2 = 0, a2 = t2; o2 < r2.length; o2++, a2 += 4) {\n" +
  "    var l2;\n" +
  "    l2 = \"big\" === i2 ? e4[a2] << 24 | e4[a2 + 1] << 16 | e4[a2 + 2] << 8 | e4[a2 + 3] : e4[a2 + 3] << 24 | e4[a2 + 2] << 16 | e4[a2 + 1] << 8 | e4[a2], r2[o2] = l2 >>> 0;\n" +
  "  }\n" +
  "  return r2;\n" +
  "}, ol.split32 = function(e4, t2) {\n" +
  "  for (var s2 = new Array(4 * e4.length), i2 = 0, n2 = 0; i2 < e4.length; i2++, n2 += 4) {\n" +
  "    var r2 = e4[i2];\n" +
  "    \"big\" === t2 ? (s2[n2] = r2 >>> 24, s2[n2 + 1] = r2 >>> 16 & 255, s2[n2 + 2] = r2 >>> 8 & 255, s2[n2 + 3] = 255 & r2) : (s2[n2 + 3] = r2 >>> 24, s2[n2 + 2] = r2 >>> 16 & 255, s2[n2 + 1] = r2 >>> 8 & 255, s2[n2] = 255 & r2);\n" +
  "  }\n" +
  "  return s2;\n" +
  "}, ol.rotr32 = function(e4, t2) {\n" +
  "  return e4 >>> t2 | e4 << 32 - t2;\n" +
  "}, ol.rotl32 = function(e4, t2) {\n" +
  "  return e4 << t2 | e4 >>> 32 - t2;\n" +
  "}, ol.sum32 = function(e4, t2) {\n" +
  "  return e4 + t2 >>> 0;\n" +
  "}, ol.sum32_3 = function(e4, t2, s2) {\n" +
  "  return e4 + t2 + s2 >>> 0;\n" +
  "}, ol.sum32_4 = function(e4, t2, s2, i2) {\n" +
  "  return e4 + t2 + s2 + i2 >>> 0;\n" +
  "}, ol.sum32_5 = function(e4, t2, s2, i2, n2) {\n" +
  "  return e4 + t2 + s2 + i2 + n2 >>> 0;\n" +
  "}, ol.sum64 = function(e4, t2, s2, i2) {\n" +
  "  var n2 = e4[t2], r2 = i2 + e4[t2 + 1] >>> 0, o2 = (r2 < i2 ? 1 : 0) + s2 + n2;\n" +
  "  e4[t2] = o2 >>> 0, e4[t2 + 1] = r2;\n" +
  "}, ol.sum64_hi = function(e4, t2, s2, i2) {\n" +
  "  return (t2 + i2 >>> 0 < t2 ? 1 : 0) + e4 + s2 >>> 0;\n" +
  "}, ol.sum64_lo = function(e4, t2, s2, i2) {\n" +
  "  return t2 + i2 >>> 0;\n" +
  "}, ol.sum64_4_hi = function(e4, t2, s2, i2, n2, r2, o2, a2) {\n" +
  "  var l2 = 0, c2 = t2;\n" +
  "  return l2 += (c2 = c2 + i2 >>> 0) < t2 ? 1 : 0, l2 += (c2 = c2 + r2 >>> 0) < r2 ? 1 : 0, e4 + s2 + n2 + o2 + (l2 += (c2 = c2 + a2 >>> 0) < a2 ? 1 : 0) >>> 0;\n" +
  "}, ol.sum64_4_lo = function(e4, t2, s2, i2, n2, r2, o2, a2) {\n" +
  "  return t2 + i2 + r2 + a2 >>> 0;\n" +
  "}, ol.sum64_5_hi = function(e4, t2, s2, i2, n2, r2, o2, a2, l2, c2) {\n" +
  "  var h2 = 0, u2 = t2;\n" +
  "  return h2 += (u2 = u2 + i2 >>> 0) < t2 ? 1 : 0, h2 += (u2 = u2 + r2 >>> 0) < r2 ? 1 : 0, h2 += (u2 = u2 + a2 >>> 0) < a2 ? 1 : 0, e4 + s2 + n2 + o2 + l2 + (h2 += (u2 = u2 + c2 >>> 0) < c2 ? 1 : 0) >>> 0;\n" +
  "}, ol.sum64_5_lo = function(e4, t2, s2, i2, n2, r2, o2, a2, l2, c2) {\n" +
  "  return t2 + i2 + r2 + a2 + c2 >>> 0;\n" +
  "}, ol.rotr64_hi = function(e4, t2, s2) {\n" +
  "  return (t2 << 32 - s2 | e4 >>> s2) >>> 0;\n" +
  "}, ol.rotr64_lo = function(e4, t2, s2) {\n" +
  "  return (e4 << 32 - s2 | t2 >>> s2) >>> 0;\n" +
  "}, ol.shr64_hi = function(e4, t2, s2) {\n" +
  "  return e4 >>> s2;\n" +
  "}, ol.shr64_lo = function(e4, t2, s2) {\n" +
  "  return (e4 << 32 - s2 | t2 >>> s2) >>> 0;\n" +
  "};\n" +
  "var yl = {}, xl = ol, El = al;\n" +
  "function bl() {\n" +
  "  this.pending = null, this.pendingTotal = 0, this.blockSize = this.constructor.blockSize, this.outSize = this.constructor.outSize, this.hmacStrength = this.constructor.hmacStrength, this.padLength = this.constructor.padLength / 8, this.endian = \"big\", this._delta8 = this.blockSize / 8, this._delta32 = this.blockSize / 32;\n" +
  "}\n" +
  "yl.BlockHash = bl, bl.prototype.update = function(e4, t2) {\n" +
  "  if (e4 = xl.toArray(e4, t2), this.pending ? this.pending = this.pending.concat(e4) : this.pending = e4, this.pendingTotal += e4.length, this.pending.length >= this._delta8) {\n" +
  "    var s2 = (e4 = this.pending).length % this._delta8;\n" +
  "    this.pending = e4.slice(e4.length - s2, e4.length), 0 === this.pending.length && (this.pending = null), e4 = xl.join32(e4, 0, e4.length - s2, this.endian);\n" +
  "    for (var i2 = 0; i2 < e4.length; i2 += this._delta32)\n" +
  "      this._update(e4, i2, i2 + this._delta32);\n" +
  "  }\n" +
  "  return this;\n" +
  "}, bl.prototype.digest = function(e4) {\n" +
  "  return this.update(this._pad()), El(null === this.pending), this._digest(e4);\n" +
  "}, bl.prototype._pad = function() {\n" +
  "  var e4 = this.pendingTotal, t2 = this._delta8, s2 = t2 - (e4 + this.padLength) % t2, i2 = new Array(s2 + this.padLength);\n" +
  "  i2[0] = 128;\n" +
  "  for (var n2 = 1; n2 < s2; n2++)\n" +
  "    i2[n2] = 0;\n" +
  "  if (e4 <<= 3, \"big\" === this.endian) {\n" +
  "    for (var r2 = 8; r2 < this.padLength; r2++)\n" +
  "      i2[n2++] = 0;\n" +
  "    i2[n2++] = 0, i2[n2++] = 0, i2[n2++] = 0, i2[n2++] = 0, i2[n2++] = e4 >>> 24 & 255, i2[n2++] = e4 >>> 16 & 255, i2[n2++] = e4 >>> 8 & 255, i2[n2++] = 255 & e4;\n" +
  "  } else\n" +
  "    for (i2[n2++] = 255 & e4, i2[n2++] = e4 >>> 8 & 255, i2[n2++] = e4 >>> 16 & 255, i2[n2++] = e4 >>> 24 & 255, i2[n2++] = 0, i2[n2++] = 0, i2[n2++] = 0, i2[n2++] = 0, r2 = 8; r2 < this.padLength; r2++)\n" +
  "      i2[n2++] = 0;\n" +
  "  return i2;\n" +
  "};\n" +
  "var vl = {}, Sl = ol.rotr32;\n" +
  "function Al(e4, t2, s2) {\n" +
  "  return e4 & t2 ^ ~e4 & s2;\n" +
  "}\n" +
  "function kl(e4, t2, s2) {\n" +
  "  return e4 & t2 ^ e4 & s2 ^ t2 & s2;\n" +
  "}\n" +
  "function Il(e4, t2, s2) {\n" +
  "  return e4 ^ t2 ^ s2;\n" +
  "}\n" +
  "vl.ft_1 = function(e4, t2, s2, i2) {\n" +
  "  return 0 === e4 ? Al(t2, s2, i2) : 1 === e4 || 3 === e4 ? Il(t2, s2, i2) : 2 === e4 ? kl(t2, s2, i2) : void 0;\n" +
  "}, vl.ch32 = Al, vl.maj32 = kl, vl.p32 = Il, vl.s0_256 = function(e4) {\n" +
  "  return Sl(e4, 2) ^ Sl(e4, 13) ^ Sl(e4, 22);\n" +
  "}, vl.s1_256 = function(e4) {\n" +
  "  return Sl(e4, 6) ^ Sl(e4, 11) ^ Sl(e4, 25);\n" +
  "}, vl.g0_256 = function(e4) {\n" +
  "  return Sl(e4, 7) ^ Sl(e4, 18) ^ e4 >>> 3;\n" +
  "}, vl.g1_256 = function(e4) {\n" +
  "  return Sl(e4, 17) ^ Sl(e4, 19) ^ e4 >>> 10;\n" +
  "};\n" +
  "var wl = ol, Pl = yl, Cl = vl, \u{24}l = al, Nl = wl.sum32, _l = wl.sum32_4, Rl = wl.sum32_5, Ml = Cl.ch32, Ol = Cl.maj32, Dl = Cl.s0_256, Ll = Cl.s1_256, Tl = Cl.g0_256, Vl = Cl.g1_256, Bl = Pl.BlockHash, zl = [1116352408, 1899447441, 3049323471, 3921009573, 961987163, 1508970993, 2453635748, 2870763221, 3624381080, 310598401, 607225278, 1426881987, 1925078388, 2162078206, 2614888103, 3248222580, 3835390401, 4022224774, 264347078, 604807628, 770255983, 1249150122, 1555081692, 1996064986, 2554220882, 2821834349, 2952996808, 3210313671, 3336571891, 3584528711, 113926993, 338241895, 666307205, 773529912, 1294757372, 1396182291, 1695183700, 1986661051, 2177026350, 2456956037, 2730485921, 2820302411, 3259730800, 3345764771, 3516065817, 3600352804, 4094571909, 275423344, 430227734, 506948616, 659060556, 883997877, 958139571, 1322822218, 1537002063, 1747873779, 1955562222, 2024104815, 2227730452, 2361852424, 2428436474, 2756734187, 3204031479, 3329325298];\n" +
  "function Fl() {\n" +
  "  if (!(this instanceof Fl))\n" +
  "    return new Fl();\n" +
  "  Bl.call(this), this.h = [1779033703, 3144134277, 1013904242, 2773480762, 1359893119, 2600822924, 528734635, 1541459225], this.k = zl, this.W = new Array(64);\n" +
  "}\n" +
  "wl.inherits(Fl, Bl);\n" +
  "var jl = Fl;\n" +
  "Fl.blockSize = 512, Fl.outSize = 256, Fl.hmacStrength = 192, Fl.padLength = 64, Fl.prototype._update = function(e4, t2) {\n" +
  "  for (var s2 = this.W, i2 = 0; i2 < 16; i2++)\n" +
  "    s2[i2] = e4[t2 + i2];\n" +
  "  for (; i2 < s2.length; i2++)\n" +
  "    s2[i2] = _l(Vl(s2[i2 - 2]), s2[i2 - 7], Tl(s2[i2 - 15]), s2[i2 - 16]);\n" +
  "  var n2 = this.h[0], r2 = this.h[1], o2 = this.h[2], a2 = this.h[3], l2 = this.h[4], c2 = this.h[5], h2 = this.h[6], u2 = this.h[7];\n" +
  "  for (\u{24}l(this.k.length === s2.length), i2 = 0; i2 < s2.length; i2++) {\n" +
  "    var d2 = Rl(u2, Ll(l2), Ml(l2, c2, h2), this.k[i2], s2[i2]), p2 = Nl(Dl(n2), Ol(n2, r2, o2));\n" +
  "    u2 = h2, h2 = c2, c2 = l2, l2 = Nl(a2, d2), a2 = o2, o2 = r2, r2 = n2, n2 = Nl(d2, p2);\n" +
  "  }\n" +
  "  this.h[0] = Nl(this.h[0], n2), this.h[1] = Nl(this.h[1], r2), this.h[2] = Nl(this.h[2], o2), this.h[3] = Nl(this.h[3], a2), this.h[4] = Nl(this.h[4], l2), this.h[5] = Nl(this.h[5], c2), this.h[6] = Nl(this.h[6], h2), this.h[7] = Nl(this.h[7], u2);\n" +
  "}, Fl.prototype._digest = function(e4) {\n" +
  "  return \"hex\" === e4 ? wl.toHex32(this.h, \"big\") : wl.split32(this.h, \"big\");\n" +
  "};\n" +
  "var Ul = t(jl);\n" +
  "const Gl = () => Ul();\n" +
  "async function Wl(e4, t2, s2, i2, n2) {\n" +
  "  Oo(\"render chunks\", 2), function(e5) {\n" +
  "    for (const t3 of e5)\n" +
  "      t3.facadeModule && t3.facadeModule.isUserDefinedEntryPoint && t3.getPreliminaryFileName();\n" +
  "  }(e4);\n" +
  "  const r2 = await Promise.all(e4.map((e5) => e5.render()));\n" +
  "  Do(\"render chunks\", 2), Oo(\"transform chunks\", 2);\n" +
  "  const o2 = function(e5) {\n" +
  "    return Object.fromEntries(e5.map((e6) => {\n" +
  "      const t3 = e6.getRenderedChunkInfo();\n" +
  "      return [t3.fileName, t3];\n" +
  "    }));\n" +
  "  }(e4), { initialHashesByPlaceholder: a2, nonHashedChunksWithPlaceholders: l2, renderedChunksByPlaceholder: c2, hashDependenciesByPlaceholder: h2 } = await async function(e5, t3, s3, i3, n3) {\n" +
  "    const r3 = [], o3 = /* @__PURE__ */ new Map(), a3 = /* @__PURE__ */ new Map(), l3 = /* @__PURE__ */ new Map(), c3 = /* @__PURE__ */ new Set();\n" +
  "    for (const { preliminaryFileName: { hashPlaceholder: t4 } } of e5)\n" +
  "      t4 && c3.add(t4);\n" +
  "    return await Promise.all(e5.map(async ({ chunk: e6, preliminaryFileName: { fileName: h3, hashPlaceholder: u3 }, preliminarySourcemapFileName: d2, magicString: p2, usedModules: f2 }) => {\n" +
  "      const m2 = { chunk: e6, fileName: h3, sourcemapFileName: (d2 == null ? void 0 : d2.fileName) ?? null, ...await ql(p2, h3, f2, t3, s3, i3, n3) }, { code: g2, map: y2 } = m2;\n" +
  "      if (u3) {\n" +
  "        const { containedPlaceholders: t4, transformedCode: s4 } = \u{24}a(g2, c3), n4 = Gl().update(s4), r4 = i3.hookReduceValueSync(\"augmentChunkHash\", \"\", [e6.getRenderedChunkInfo()], (e7, t5) => (t5 && (e7 += t5), e7));\n" +
  "        r4 && n4.update(r4), o3.set(u3, m2), a3.set(u3, { containedPlaceholders: t4, contentHash: n4.digest(\"hex\") });\n" +
  "      } else\n" +
  "        r3.push(m2);\n" +
  "      const x2 = d2 == null ? void 0 : d2.hashPlaceholder;\n" +
  "      y2 && x2 && l3.set(d2.hashPlaceholder, Gl().update(y2.toString()).digest(\"hex\").slice(0, d2.hashPlaceholder.length));\n" +
  "    })), { hashDependenciesByPlaceholder: a3, initialHashesByPlaceholder: l3, nonHashedChunksWithPlaceholders: r3, renderedChunksByPlaceholder: o3 };\n" +
  "  }(r2, o2, i2, s2, n2), u2 = function(e5, t3, s3, i3) {\n" +
  "    const n3 = new Map(s3);\n" +
  "    for (const [s4, { fileName: r3 }] of e5) {\n" +
  "      let e6 = Gl();\n" +
  "      const o3 = /* @__PURE__ */ new Set([s4]);\n" +
  "      for (const s5 of o3) {\n" +
  "        const { containedPlaceholders: i4, contentHash: n4 } = t3.get(s5);\n" +
  "        e6.update(n4);\n" +
  "        for (const e7 of i4)\n" +
  "          o3.add(e7);\n" +
  "      }\n" +
  "      let a3, l3;\n" +
  "      do {\n" +
  "        l3 && (e6 = Gl().update(l3)), l3 = e6.digest(\"hex\").slice(0, s4.length), a3 = Ca(r3, s4, l3);\n" +
  "      } while (i3[Na].has(a3.toLowerCase()));\n" +
  "      i3[a3] = _a, n3.set(s4, l3);\n" +
  "    }\n" +
  "    return n3;\n" +
  "  }(c2, h2, a2, t2);\n" +
  "  !function(e5, t3, s3, i3, n3, r3) {\n" +
  "    for (const { chunk: i4, code: o3, fileName: a3, sourcemapFileName: l3, map: c3 } of e5.values()) {\n" +
  "      let e6 = Pa(o3, t3);\n" +
  "      const h3 = Pa(a3, t3);\n" +
  "      let u3 = null;\n" +
  "      c3 && (u3 = l3 ? Pa(l3, t3) : `\u{24}{h3}.map`, c3.file = Pa(c3.file, t3), e6 += Hl(u3, c3, n3, r3)), s3[h3] = i4.finalizeChunk(e6, c3, u3, t3);\n" +
  "    }\n" +
  "    for (const { chunk: e6, code: o3, fileName: a3, sourcemapFileName: l3, map: c3 } of i3) {\n" +
  "      let i4 = t3.size > 0 ? Pa(o3, t3) : o3, h3 = null;\n" +
  "      c3 && (h3 = l3 ? Pa(l3, t3) : `\u{24}{a3}.map`, i4 += Hl(h3, c3, n3, r3)), s3[a3] = e6.finalizeChunk(i4, c3, h3, t3);\n" +
  "    }\n" +
  "  }(c2, u2, t2, l2, s2, i2), Do(\"transform chunks\", 2);\n" +
  "}\n" +
  "async function ql(e4, t2, s2, i2, n2, r2, o2) {\n" +
  "  let a2 = null;\n" +
  "  const c2 = [];\n" +
  "  let h2 = await r2.hookReduceArg0(\"renderChunk\", [e4.toString(), i2[t2], n2, { chunks: i2 }], (e5, t3, s3) => {\n" +
  "    if (null == t3)\n" +
  "      return e5;\n" +
  "    if (\"string\" == typeof t3 && (t3 = { code: t3, map: void 0 }), null !== t3.map) {\n" +
  "      const e6 = Ao(t3.map);\n" +
  "      c2.push(e6 || { missing: true, plugin: s3.name });\n" +
  "    }\n" +
  "    return t3.code;\n" +
  "  });\n" +
  "  const { compact: u2, dir: d2, file: p2, sourcemap: f2, sourcemapExcludeSources: m2, sourcemapFile: g2, sourcemapPathTransform: y2, sourcemapIgnoreList: x2 } = n2;\n" +
  "  if (u2 || \"\\n\" === h2[h2.length - 1] || (h2 += \"\\n\"), f2) {\n" +
  "    let i3;\n" +
  "    Oo(\"sourcemaps\", 3), i3 = p2 ? R(g2 || p2) : d2 ? R(d2, t2) : R(t2);\n" +
  "    a2 = function(e5, t3, s3, i4, n3, r3) {\n" +
  "      const o3 = nl(r3), a3 = s3.filter((e6) => !e6.excludeFromSourcemap).map((e6) => rl(e6.id, e6.originalCode, e6.originalSourcemap, e6.sourcemapChain, o3)), c3 = new il(t3, a3), h3 = i4.reduce(o3, c3);\n" +
  "      let { sources: u3, sourcesContent: d3, names: p3, mappings: f3 } = h3.traceMappings();\n" +
  "      if (e5) {\n" +
  "        const t4 = \u{24}(e5);\n" +
  "        u3 = u3.map((e6) => _(t4, e6)), e5 = C(e5);\n" +
  "      }\n" +
  "      d3 = n3 ? null : d3;\n" +
  "      for (const e6 of s3)\n" +
  "        So(e6.originalSourcemap, e6.sourcemapChain);\n" +
  "      return new l({ file: e5, mappings: f3, names: p3, sources: u3, sourcesContent: d3 });\n" +
  "    }(i3, e4.generateDecodedMap({}), s2, c2, m2, o2);\n" +
  "    for (let e5 = 0; e5 < a2.sources.length; ++e5) {\n" +
  "      let t3 = a2.sources[e5];\n" +
  "      const s3 = `\u{24}{i3}.map`, n3 = x2(t3, s3);\n" +
  "      \"boolean\" != typeof n3 && Qe(Xt(\"sourcemapIgnoreList function must return a boolean.\")), n3 && (void 0 === a2.x_google_ignoreList && (a2.x_google_ignoreList = []), a2.x_google_ignoreList.includes(e5) || a2.x_google_ignoreList.push(e5)), y2 && (t3 = y2(t3, s3), \"string\" != typeof t3 && Qe(Xt(\"sourcemapPathTransform function must return a string.\"))), a2.sources[e5] = P(t3);\n" +
  "    }\n" +
  "    Do(\"sourcemaps\", 3);\n" +
  "  }\n" +
  "  return { code: h2, map: a2 };\n" +
  "}\n" +
  "function Hl(e4, t2, s2, { sourcemap: i2, sourcemapBaseUrl: n2 }) {\n" +
  "  let r2;\n" +
  "  if (\"inline\" === i2)\n" +
  "    r2 = t2.toUrl();\n" +
  "  else {\n" +
  "    const i3 = C(e4);\n" +
  "    r2 = n2 ? new URL(i3, n2).toString() : i3, s2.emitFile({ fileName: e4, source: t2.toString(), type: \"asset\" });\n" +
  "  }\n" +
  "  return \"hidden\" === i2 ? \"\" : `//# \u{24}{Fs}=\u{24}{r2}\n" +
  "`;\n" +
  "}\n" +
  "class Kl {\n" +
  "  constructor(e4, t2, s2, i2, n2) {\n" +
  "    this.outputOptions = e4, this.unsetOptions = t2, this.inputOptions = s2, this.pluginDriver = i2, this.graph = n2, this.facadeChunkByModule = /* @__PURE__ */ new Map(), this.includedNamespaces = /* @__PURE__ */ new Set();\n" +
  "  }\n" +
  "  async generate(e4) {\n" +
  "    Oo(\"GENERATE\", 1);\n" +
  "    const t2 = /* @__PURE__ */ Object.create(null), s2 = ((e5) => {\n" +
  "      const t3 = /* @__PURE__ */ new Set();\n" +
  "      return new Proxy(e5, { deleteProperty: (e6, s3) => (\"string\" == typeof s3 && t3.delete(s3.toLowerCase()), Reflect.deleteProperty(e6, s3)), get: (e6, s3) => s3 === Na ? t3 : Reflect.get(e6, s3), set: (e6, s3, i2) => (\"string\" == typeof s3 && t3.add(s3.toLowerCase()), Reflect.set(e6, s3, i2)) });\n" +
  "    })(t2);\n" +
  "    this.pluginDriver.setOutputBundle(s2, this.outputOptions);\n" +
  "    try {\n" +
  "      Oo(\"initialize render\", 2), await this.pluginDriver.hookParallel(\"renderStart\", [this.outputOptions, this.inputOptions]), Do(\"initialize render\", 2), Oo(\"generate chunks\", 2);\n" +
  "      const e5 = (() => {\n" +
  "        let e6 = 0;\n" +
  "        return (t4, s3 = 8) => {\n" +
  "          if (s3 > 64)\n" +
  "            return Qe(Xt(`Hashes cannot be longer than 64 characters, received \u{24}{s3}. Check the \"\u{24}{t4}\" option.`));\n" +
  "          const i2 = `\u{24}{ka}\u{24}{Di(++e6).padStart(s3 - 5, \"0\")}\u{24}{Ia}`;\n" +
  "          return i2.length > s3 ? Qe(Xt(`To generate hashes for this number of chunks (currently \u{24}{e6}), you need a minimum hash size of \u{24}{i2.length}, received \u{24}{s3}. Check the \"\u{24}{t4}\" option.`)) : i2;\n" +
  "        };\n" +
  "      })(), t3 = await this.generateChunks(s2, e5);\n" +
  "      t3.length > 1 && function(e6, t4) {\n" +
  "        if (\"umd\" === e6.format || \"iife\" === e6.format)\n" +
  "          return Qe(jt(\"output.format\", je, \"UMD and IIFE output formats are not supported for code-splitting builds\", e6.format));\n" +
  "        if (\"string\" == typeof e6.file)\n" +
  "          return Qe(jt(\"output.file\", Be, 'when building multiple chunks, the \"output.dir\" option must be used, not \"output.file\". To inline dynamic imports, set the \"inlineDynamicImports\" option'));\n" +
  "        if (e6.sourcemapFile)\n" +
  "          return Qe(jt(\"output.sourcemapFile\", Ye, '\"output.sourcemapFile\" is only supported for single-file builds'));\n" +
  "        !e6.amd.autoId && e6.amd.id && t4(Ae, jt(\"output.amd.id\", Ve, 'this option is only properly supported for single-file builds. Use \"output.amd.autoId\" and \"output.amd.basePath\" instead'));\n" +
  "      }(this.outputOptions, this.inputOptions.onLog), this.pluginDriver.setChunkInformation(this.facadeChunkByModule);\n" +
  "      for (const e6 of t3)\n" +
  "        e6.generateExports();\n" +
  "      Do(\"generate chunks\", 2), await Wl(t3, s2, this.pluginDriver, this.outputOptions, this.inputOptions.onLog);\n" +
  "    } catch (e5) {\n" +
  "      throw await this.pluginDriver.hookParallel(\"renderError\", [e5]), e5;\n" +
  "    }\n" +
  "    return ((e5) => {\n" +
  "      const t3 = /* @__PURE__ */ new Set(), s3 = Object.values(e5);\n" +
  "      for (const e6 of s3)\n" +
  "        \"asset\" === e6.type && e6.needsCodeReference && t3.add(e6.fileName);\n" +
  "      for (const e6 of s3)\n" +
  "        if (\"chunk\" === e6.type)\n" +
  "          for (const s4 of e6.referencedFiles)\n" +
  "            t3.has(s4) && t3.delete(s4);\n" +
  "      for (const s4 of t3)\n" +
  "        delete e5[s4];\n" +
  "    })(s2), Oo(\"generate bundle\", 2), await this.pluginDriver.hookSeq(\"generateBundle\", [this.outputOptions, s2, e4]), this.finaliseAssets(s2), Do(\"generate bundle\", 2), Do(\"GENERATE\", 1), t2;\n" +
  "  }\n" +
  "  async addManualChunks(e4) {\n" +
  "    const t2 = /* @__PURE__ */ new Map(), s2 = await Promise.all(Object.entries(e4).map(async ([e5, t3]) => ({ alias: e5, entries: await this.graph.moduleLoader.addAdditionalModules(t3, true) })));\n" +
  "    for (const { alias: e5, entries: i2 } of s2)\n" +
  "      for (const s3 of i2)\n" +
  "        Yl(e5, s3, t2);\n" +
  "    return t2;\n" +
  "  }\n" +
  "  assignManualChunks(e4) {\n" +
  "    const t2 = [], s2 = { getModuleIds: () => this.graph.modulesById.keys(), getModuleInfo: this.graph.getModuleInfo };\n" +
  "    for (const i3 of this.graph.modulesById.values())\n" +
  "      if (i3 instanceof jo) {\n" +
  "        const n2 = e4(i3.id, s2);\n" +
  "        \"string\" == typeof n2 && t2.push([n2, i3]);\n" +
  "      }\n" +
  "    t2.sort(([e5], [t3]) => e5 > t3 ? 1 : e5 < t3 ? -1 : 0);\n" +
  "    const i2 = /* @__PURE__ */ new Map();\n" +
  "    for (const [e5, s3] of t2)\n" +
  "      Yl(e5, s3, i2);\n" +
  "    return i2;\n" +
  "  }\n" +
  "  finaliseAssets(e4) {\n" +
  "    if (this.outputOptions.validate) {\n" +
  "      for (const t2 of Object.values(e4))\n" +
  "        if (\"code\" in t2)\n" +
  "          try {\n" +
  "            this.graph.contextParse(t2.code, { ecmaVersion: \"latest\" });\n" +
  "          } catch (e5) {\n" +
  "            this.inputOptions.onLog(Ae, Dt(t2, e5));\n" +
  "          }\n" +
  "    }\n" +
  "    this.pluginDriver.finaliseAssets();\n" +
  "  }\n" +
  "  async generateChunks(e4, t2) {\n" +
  "    const { experimentalMinChunkSize: s2, inlineDynamicImports: i2, manualChunks: n2, preserveModules: r2 } = this.outputOptions, o2 = \"object\" == typeof n2 ? await this.addManualChunks(n2) : this.assignManualChunks(n2), a2 = function({ compact: e5, generatedCode: { arrowFunctions: t3, constBindings: s3, objectShorthand: i3, reservedNamesAsProps: n3 } }) {\n" +
  "      const { _: r3, n: o3, s: a3 } = e5 ? { _: \"\", n: \"\", s: \"\" } : { _: \" \", n: \"\\n\", s: \";\" }, l3 = s3 ? \"const\" : \"var\", c3 = (e6, { isAsync: t4, name: s4 }) => `\u{24}{t4 ? \"async \" : \"\"}function\u{24}{s4 ? ` \u{24}{s4}` : \"\"}\u{24}{r3}(\u{24}{e6.join(`,\u{24}{r3}`)})\u{24}{r3}`, h3 = t3 ? (e6, { isAsync: t4, name: s4 }) => {\n" +
  "        const i4 = 1 === e6.length;\n" +
  "        return `\u{24}{s4 ? `\u{24}{l3} \u{24}{s4}\u{24}{r3}=\u{24}{r3}` : \"\"}\u{24}{t4 ? `async\u{24}{i4 ? \" \" : r3}` : \"\"}\u{24}{i4 ? e6[0] : `(\u{24}{e6.join(`,\u{24}{r3}`)})`}\u{24}{r3}=>\u{24}{r3}`;\n" +
  "      } : c3, u3 = (e6, { functionReturn: s4, lineBreakIndent: i4, name: n4 }) => [`\u{24}{h3(e6, { isAsync: false, name: n4 })}\u{24}{t3 ? i4 ? `\u{24}{o3}\u{24}{i4.base}\u{24}{i4.t}` : \"\" : `{\u{24}{i4 ? `\u{24}{o3}\u{24}{i4.base}\u{24}{i4.t}` : r3}\u{24}{s4 ? \"return \" : \"\"}`}`, t3 ? `\u{24}{n4 ? \";\" : \"\"}\u{24}{i4 ? `\u{24}{o3}\u{24}{i4.base}` : \"\"}` : `\u{24}{a3}\u{24}{i4 ? `\u{24}{o3}\u{24}{i4.base}` : r3}}`], d3 = n3 ? (e6) => tl.test(e6) : (e6) => !Ee.has(e6) && tl.test(e6);\n" +
  "      return { _: r3, cnst: l3, getDirectReturnFunction: u3, getDirectReturnIifeLeft: (e6, s4, { needsArrowReturnParens: i4, needsWrappedFunction: n4 }) => {\n" +
  "        const [r4, o4] = u3(e6, { functionReturn: true, lineBreakIndent: null, name: null });\n" +
  "        return `\u{24}{el(`\u{24}{r4}\u{24}{el(s4, t3 && i4)}\u{24}{o4}`, t3 || n4)}(`;\n" +
  "      }, getFunctionIntro: h3, getNonArrowFunctionIntro: c3, getObject(e6, { lineBreakIndent: t4 }) {\n" +
  "        const s4 = t4 ? `\u{24}{o3}\u{24}{t4.base}\u{24}{t4.t}` : r3;\n" +
  "        return `{\u{24}{e6.map(([e7, t5]) => {\n" +
  "          if (null === e7)\n" +
  "            return `\u{24}{s4}\u{24}{t5}`;\n" +
  "          const n4 = !d3(e7);\n" +
  "          return e7 === t5 && i3 && !n4 ? s4 + e7 : `\u{24}{s4}\u{24}{n4 ? `'\u{24}{e7}'` : e7}:\u{24}{r3}\u{24}{t5}`;\n" +
  "        }).join(\",\")}\u{24}{0 === e6.length ? \"\" : t4 ? `\u{24}{o3}\u{24}{t4.base}` : r3}}`;\n" +
  "      }, getPropertyAccess: (e6) => d3(e6) ? `.\u{24}{e6}` : `[\u{24}{JSON.stringify(e6)}]`, n: o3, s: a3 };\n" +
  "    }(this.outputOptions), l2 = function(e5) {\n" +
  "      const t3 = [];\n" +
  "      for (const s3 of e5.values())\n" +
  "        s3 instanceof jo && (s3.isIncluded() || s3.info.isEntry || s3.includedDynamicImporters.length > 0) && t3.push(s3);\n" +
  "      return t3;\n" +
  "    }(this.graph.modulesById), c2 = function(e5) {\n" +
  "      if (0 === e5.length)\n" +
  "        return \"/\";\n" +
  "      if (1 === e5.length)\n" +
  "        return \u{24}(e5[0]);\n" +
  "      const t3 = e5.slice(1).reduce((e6, t4) => {\n" +
  "        const s3 = t4.split(/\\/+|\\\\+/);\n" +
  "        let i3;\n" +
  "        for (i3 = 0; e6[i3] === s3[i3] && i3 < Math.min(e6.length, s3.length); i3++)\n" +
  "          ;\n" +
  "        return e6.slice(0, i3);\n" +
  "      }, e5[0].split(/\\/+|\\\\+/));\n" +
  "      return t3.length > 1 ? t3.join(\"/\") : \"/\";\n" +
  "    }(function(e5, t3) {\n" +
  "      const s3 = [];\n" +
  "      for (const i3 of e5)\n" +
  "        (i3.info.isEntry || t3) && I(i3.id) && s3.push(i3.id);\n" +
  "      return s3;\n" +
  "    }(l2, r2)), h2 = function(e5, t3, s3) {\n" +
  "      const i3 = /* @__PURE__ */ new Map();\n" +
  "      for (const n3 of e5.values())\n" +
  "        n3 instanceof Jt && i3.set(n3, new j(n3, t3, s3));\n" +
  "      return i3;\n" +
  "    }(this.graph.modulesById, this.outputOptions, c2), u2 = [], d2 = /* @__PURE__ */ new Map();\n" +
  "    for (const { alias: n3, modules: p3 } of i2 ? [{ alias: null, modules: l2 }] : r2 ? l2.map((e5) => ({ alias: null, modules: [e5] })) : Ua(this.graph.entryModules, o2, s2, this.inputOptions.onLog)) {\n" +
  "      p3.sort(Za);\n" +
  "      const s3 = new La(p3, this.inputOptions, this.outputOptions, this.unsetOptions, this.pluginDriver, this.graph.modulesById, d2, h2, this.facadeChunkByModule, this.includedNamespaces, n3, t2, e4, c2, a2);\n" +
  "      u2.push(s3);\n" +
  "    }\n" +
  "    for (const e5 of u2)\n" +
  "      e5.link();\n" +
  "    const p2 = [];\n" +
  "    for (const e5 of u2)\n" +
  "      p2.push(...e5.generateFacades());\n" +
  "    return [...u2, ...p2];\n" +
  "  }\n" +
  "}\n" +
  "function Yl(e4, t2, s2) {\n" +
  "  const i2 = s2.get(t2);\n" +
  "  if (\"string\" == typeof i2 && i2 !== e4)\n" +
  "    return Qe((n2 = t2.id, r2 = e4, o2 = i2, { code: ht, message: `Cannot assign \"\u{24}{V(n2)}\" to the \"\u{24}{r2}\" chunk as it is already in the \"\u{24}{o2}\" chunk.` }));\n" +
  "  var n2, r2, o2;\n" +
  "  s2.set(t2, e4);\n" +
  "}\n" +
  "var Xl = [509, 0, 227, 0, 150, 4, 294, 9, 1368, 2, 2, 1, 6, 3, 41, 2, 5, 0, 166, 1, 574, 3, 9, 9, 370, 1, 81, 2, 71, 10, 50, 3, 123, 2, 54, 14, 32, 10, 3, 1, 11, 3, 46, 10, 8, 0, 46, 9, 7, 2, 37, 13, 2, 9, 6, 1, 45, 0, 13, 2, 49, 13, 9, 3, 2, 11, 83, 11, 7, 0, 3, 0, 158, 11, 6, 9, 7, 3, 56, 1, 2, 6, 3, 1, 3, 2, 10, 0, 11, 1, 3, 6, 4, 4, 193, 17, 10, 9, 5, 0, 82, 19, 13, 9, 214, 6, 3, 8, 28, 1, 83, 16, 16, 9, 82, 12, 9, 9, 84, 14, 5, 9, 243, 14, 166, 9, 71, 5, 2, 1, 3, 3, 2, 0, 2, 1, 13, 9, 120, 6, 3, 6, 4, 0, 29, 9, 41, 6, 2, 3, 9, 0, 10, 10, 47, 15, 406, 7, 2, 7, 17, 9, 57, 21, 2, 13, 123, 5, 4, 0, 2, 1, 2, 6, 2, 0, 9, 9, 49, 4, 2, 1, 2, 4, 9, 9, 330, 3, 10, 1, 2, 0, 49, 6, 4, 4, 14, 9, 5351, 0, 7, 14, 13835, 9, 87, 9, 39, 4, 60, 6, 26, 9, 1014, 0, 2, 54, 8, 3, 82, 0, 12, 1, 19628, 1, 4706, 45, 3, 22, 543, 4, 4, 5, 9, 7, 3, 6, 31, 3, 149, 2, 1418, 49, 513, 54, 5, 49, 9, 0, 15, 0, 23, 4, 2, 14, 1361, 6, 2, 16, 3, 6, 2, 1, 2, 4, 101, 0, 161, 6, 10, 9, 357, 0, 62, 13, 499, 13, 983, 6, 110, 6, 6, 9, 4759, 9, 787719, 239], Ql = [0, 11, 2, 25, 2, 18, 2, 1, 2, 14, 3, 13, 35, 122, 70, 52, 268, 28, 4, 48, 48, 31, 14, 29, 6, 37, 11, 29, 3, 35, 5, 7, 2, 4, 43, 157, 19, 35, 5, 35, 5, 39, 9, 51, 13, 10, 2, 14, 2, 6, 2, 1, 2, 10, 2, 14, 2, 6, 2, 1, 68, 310, 10, 21, 11, 7, 25, 5, 2, 41, 2, 8, 70, 5, 3, 0, 2, 43, 2, 1, 4, 0, 3, 22, 11, 22, 10, 30, 66, 18, 2, 1, 11, 21, 11, 25, 71, 55, 7, 1, 65, 0, 16, 3, 2, 2, 2, 28, 43, 28, 4, 28, 36, 7, 2, 27, 28, 53, 11, 21, 11, 18, 14, 17, 111, 72, 56, 50, 14, 50, 14, 35, 349, 41, 7, 1, 79, 28, 11, 0, 9, 21, 43, 17, 47, 20, 28, 22, 13, 52, 58, 1, 3, 0, 14, 44, 33, 24, 27, 35, 30, 0, 3, 0, 9, 34, 4, 0, 13, 47, 15, 3, 22, 0, 2, 0, 36, 17, 2, 24, 20, 1, 64, 6, 2, 0, 2, 3, 2, 14, 2, 9, 8, 46, 39, 7, 3, 1, 3, 21, 2, 6, 2, 1, 2, 4, 4, 0, 19, 0, 13, 4, 159, 52, 19, 3, 21, 2, 31, 47, 21, 1, 2, 0, 185, 46, 42, 3, 37, 47, 21, 0, 60, 42, 14, 0, 72, 26, 38, 6, 186, 43, 117, 63, 32, 7, 3, 0, 3, 7, 2, 1, 2, 23, 16, 0, 2, 0, 95, 7, 3, 38, 17, 0, 2, 0, 29, 0, 11, 39, 8, 0, 22, 0, 12, 45, 20, 0, 19, 72, 264, 8, 2, 36, 18, 0, 50, 29, 113, 6, 2, 1, 2, 37, 22, 0, 26, 5, 2, 1, 2, 31, 15, 0, 328, 18, 16, 0, 2, 12, 2, 33, 125, 0, 80, 921, 103, 110, 18, 195, 2637, 96, 16, 1071, 18, 5, 4026, 582, 8634, 568, 8, 30, 18, 78, 18, 29, 19, 47, 17, 3, 32, 20, 6, 18, 689, 63, 129, 74, 6, 0, 67, 12, 65, 1, 2, 0, 29, 6135, 9, 1237, 43, 8, 8936, 3, 2, 6, 2, 1, 2, 290, 16, 0, 30, 2, 3, 0, 15, 3, 9, 395, 2309, 106, 6, 12, 4, 8, 8, 9, 5991, 84, 2, 70, 2, 1, 3, 0, 3, 1, 3, 3, 2, 11, 2, 0, 2, 6, 2, 64, 2, 3, 3, 7, 2, 6, 2, 27, 2, 3, 2, 4, 2, 0, 4, 6, 2, 339, 3, 24, 2, 24, 2, 30, 2, 24, 2, 30, 2, 24, 2, 30, 2, 24, 2, 30, 2, 24, 2, 7, 1845, 30, 7, 5, 262, 61, 147, 44, 11, 6, 17, 0, 322, 29, 19, 43, 485, 27, 757, 6, 2, 3, 2, 1, 2, 14, 2, 196, 60, 67, 8, 0, 1205, 3, 2, 26, 2, 1, 2, 0, 3, 0, 2, 9, 2, 3, 2, 0, 2, 0, 7, 0, 5, 0, 2, 0, 2, 0, 2, 2, 2, 1, 2, 0, 3, 0, 2, 0, 2, 0, 2, 0, 2, 0, 2, 1, 2, 0, 3, 3, 2, 6, 2, 3, 2, 3, 2, 0, 2, 9, 2, 16, 6, 2, 2, 4, 2, 16, 4421, 42719, 33, 4153, 7, 221, 3, 5761, 15, 7472, 3104, 541, 1507, 4938, 6, 4191], Zl = \"ªµºÀ-ÖØ-öø-ˁˆ-ˑˠ-ˤˬˮͰ-ʹͶͷͺ-ͽͿΆΈ-ΊΌΎ-ΡΣ-ϵϷ-ҁҊ-ԯԱ-Ֆՙՠ-ֈא-תׯ-ײؠ-يٮٯٱ-ۓەۥۦۮۯۺ-ۼۿܐܒ-ܯݍ-ޥޱߊ-ߪߴߵߺࠀ-ࠕࠚࠤࠨࡀ-ࡘࡠ-ࡪࡰ-ࢇࢉ-ࢎࢠ-ࣉऄ-हऽॐक़-ॡॱ-ঀঅ-ঌএঐও-নপ-রলশ-হঽৎড়ঢ়য়-ৡৰৱৼਅ-ਊਏਐਓ-ਨਪ-ਰਲਲ਼ਵਸ਼ਸਹਖ਼-ੜਫ਼ੲ-ੴઅ-ઍએ-ઑઓ-નપ-રલળવ-હઽૐૠૡૹଅ-ଌଏଐଓ-ନପ-ରଲଳଵ-ହଽଡ଼ଢ଼ୟ-ୡୱஃஅ-ஊஎ-ஐஒ-கஙசஜஞடணதந-பம-ஹௐఅ-ఌఎ-ఐఒ-నప-హఽౘ-ౚౝౠౡಀಅ-ಌಎ-ಐಒ-ನಪ-ಳವ-ಹಽೝೞೠೡೱೲഄ-ഌഎ-ഐഒ-ഺഽൎൔ-ൖൟ-ൡൺ-ൿඅ-ඖක-නඳ-රලව-ෆก-ะาำเ-ๆກຂຄຆ-ຊຌ-ຣລວ-ະາຳຽເ-ໄໆໜ-ໟༀཀ-ཇཉ-ཬྈ-ྌက-ဪဿၐ-ၕၚ-ၝၡၥၦၮ-ၰၵ-ႁႎႠ-ჅჇჍა-ჺჼ-ቈቊ-ቍቐ-ቖቘቚ-ቝበ-ኈኊ-ኍነ-ኰኲ-ኵኸ-ኾዀዂ-ዅወ-ዖዘ-ጐጒ-ጕጘ-ፚᎀ-ᎏᎠ-Ᏽᏸ-ᏽᐁ-ᙬᙯ-ᙿᚁ-ᚚᚠ-ᛪᛮ-ᛸᜀ-ᜑᜟ-ᜱᝀ-ᝑᝠ-ᝬᝮ-ᝰក-ឳៗៜᠠ-ᡸᢀ-ᢨᢪᢰ-ᣵᤀ-ᤞᥐ-ᥭᥰ-ᥴᦀ-ᦫᦰ-ᧉᨀ-ᨖᨠ-ᩔᪧᬅ-ᬳᭅ-ᭌᮃ-ᮠᮮᮯᮺ-ᯥᰀ-ᰣᱍ-ᱏᱚ-ᱽᲀ-ᲈᲐ-ᲺᲽ-Ჿᳩ-ᳬᳮ-ᳳᳵᳶᳺᴀ-ᶿḀ-ἕἘ-Ἕἠ-ὅὈ-Ὅὐ-ὗὙὛὝὟ-ώᾀ-ᾴᾶ-ᾼιῂ-ῄῆ-ῌῐ-ΐῖ-Ίῠ-Ῥῲ-ῴῶ-ῼⁱⁿₐ-ₜℂℇℊ-ℓℕ℘-ℝℤΩℨK-ℹℼ-ℿⅅ-ⅉⅎⅠ-ↈⰀ-ⳤⳫ-ⳮⳲⳳⴀ-ⴥⴧⴭⴰ-ⵧⵯⶀ-ⶖⶠ-ⶦⶨ-ⶮⶰ-ⶶⶸ-ⶾⷀ-ⷆⷈ-ⷎⷐ-ⷖⷘ-ⷞ々-〇〡-〩〱-〵〸-〼ぁ-ゖ゛-ゟァ-ヺー-ヿㄅ-ㄯㄱ-ㆎㆠ-ㆿㇰ-ㇿ㐀-䶿一-ꒌꓐ-ꓽꔀ-ꘌꘐ-ꘟꘪꘫꙀ-ꙮꙿ-ꚝꚠ-ꛯꜗ-ꜟꜢ-ꞈꞋ-ꟊꟐꟑꟓꟕ-ꟙꟲ-ꠁꠃ-ꠅꠇ-ꠊꠌ-ꠢꡀ-ꡳꢂ-ꢳꣲ-ꣷꣻꣽꣾꤊ-ꤥꤰ-ꥆꥠ-ꥼꦄ-ꦲꧏꧠ-ꧤꧦ-ꧯꧺ-ꧾꨀ-ꨨꩀ-ꩂꩄ-ꩋꩠ-ꩶꩺꩾ-ꪯꪱꪵꪶꪹ-ꪽꫀꫂꫛ-ꫝꫠ-ꫪꫲ-ꫴꬁ-ꬆꬉ-ꬎꬑ-ꬖꬠ-ꬦꬨ-ꬮꬰ-ꭚꭜ-ꭩꭰ-ꯢ가-힣ힰ-ퟆퟋ-ퟻ豈-舘並-龎ﬀ-ﬆﬓ-ﬗיִײַ-ﬨשׁ-זּטּ-לּמּנּסּףּפּצּ-ﮱﯓ-ﴽﵐ-ﶏﶒ-ﷇﷰ-ﷻﹰ-ﹴﹶ-ﻼＡ-Ｚａ-ｚｦ-ﾾￂ-ￇￊ-ￏￒ-ￗￚ-ￜ\", Jl = { 3: \"abstract boolean byte char class double enum export extends final float goto implements import int interface long native package private protected public short static super synchronized throws transient volatile\", 5: \"class enum extends super const export import\", 6: \"enum\", strict: \"implements interface let package private protected public static yield\", strictBind: \"eval arguments\" }, ec = \"break case catch continue debugger default do else finally for function if return switch throw try var while with null true false instanceof typeof void delete new in this\", tc = { 5: ec, \"5module\": ec + \" export import\", 6: ec + \" const class extends export import super\" }, sc = /^in(stanceof)?\u{24}/, ic = new RegExp(\"[\" + Zl + \"]\"), nc = new RegExp(\"[\" + Zl + \"‌‍·̀-ͯ·҃-֑҇-ׇֽֿׁׂׅׄؐ-ًؚ-٩ٰۖ-ۜ۟-۪ۤۧۨ-ۭ۰-۹ܑܰ-݊ަ-ް߀-߉߫-߽߳ࠖ-࠙ࠛ-ࠣࠥ-ࠧࠩ-࡙࠭-࡛࢘-࢟࣊-ࣣ࣡-ःऺ-़ा-ॏ॑-ॗॢॣ०-९ঁ-ঃ়া-ৄেৈো-্ৗৢৣ০-৯৾ਁ-ਃ਼ਾ-ੂੇੈੋ-੍ੑ੦-ੱੵઁ-ઃ઼ા-ૅે-ૉો-્ૢૣ૦-૯ૺ-૿ଁ-ଃ଼ା-ୄେୈୋ-୍୕-ୗୢୣ୦-୯ஂா-ூெ-ைொ-்ௗ௦-௯ఀ-ఄ఼ా-ౄె-ైొ-్ౕౖౢౣ౦-౯ಁ-ಃ಼ಾ-ೄೆ-ೈೊ-್ೕೖೢೣ೦-೯ೳഀ-ഃ഻഼ാ-ൄെ-ൈൊ-്ൗൢൣ൦-൯ඁ-ඃ්ා-ුූෘ-ෟ෦-෯ෲෳัิ-ฺ็-๎๐-๙ັິ-ຼ່-໎໐-໙༘༙༠-༩༹༵༷༾༿ཱ-྄྆྇ྍ-ྗྙ-ྼ࿆ါ-ှ၀-၉ၖ-ၙၞ-ၠၢ-ၤၧ-ၭၱ-ၴႂ-ႍႏ-ႝ፝-፟፩-፱ᜒ-᜕ᜲ-᜴ᝒᝓᝲᝳ឴-៓៝០-៩᠋-᠍᠏-᠙ᢩᤠ-ᤫᤰ-᤻᥆-᥏᧐-᧚ᨗ-ᨛᩕ-ᩞ᩠-᩿᩼-᪉᪐-᪙᪰-᪽ᪿ-ᫎᬀ-ᬄ᬴-᭄᭐-᭙᭫-᭳ᮀ-ᮂᮡ-ᮭ᮰-᮹᯦-᯳ᰤ-᰷᱀-᱉᱐-᱙᳐-᳔᳒-᳨᳭᳴᳷-᳹᷀-᷿‿⁀⁔⃐-⃥⃜⃡-⃰⳯-⵿⳱ⷠ-〪ⷿ-゙゚〯꘠-꘩꙯ꙴ-꙽ꚞꚟ꛰꛱ꠂ꠆ꠋꠣ-ꠧ꠬ꢀꢁꢴ-ꣅ꣐-꣙꣠-꣱ꣿ-꤉ꤦ-꤭ꥇ-꥓ꦀ-ꦃ꦳-꧀꧐-꧙ꧥ꧰-꧹ꨩ-ꨶꩃꩌꩍ꩐-꩙ꩻ-ꩽꪰꪲ-ꪴꪷꪸꪾ꪿꫁ꫫ-ꫯꫵ꫶ꯣ-ꯪ꯬꯭꯰-꯹ﬞ︀-️︠-︯︳︴﹍-﹏０-９＿]\");\n" +
  "function rc(e4, t2) {\n" +
  "  for (var s2 = 65536, i2 = 0; i2 < t2.length; i2 += 2) {\n" +
  "    if ((s2 += t2[i2]) > e4)\n" +
  "      return false;\n" +
  "    if ((s2 += t2[i2 + 1]) >= e4)\n" +
  "      return true;\n" +
  "  }\n" +
  "  return false;\n" +
  "}\n" +
  "function oc(e4, t2) {\n" +
  "  return e4 < 65 ? 36 === e4 : e4 < 91 || (e4 < 97 ? 95 === e4 : e4 < 123 || (e4 <= 65535 ? e4 >= 170 && ic.test(String.fromCharCode(e4)) : false !== t2 && rc(e4, Ql)));\n" +
  "}\n" +
  "function ac(e4, t2) {\n" +
  "  return e4 < 48 ? 36 === e4 : e4 < 58 || !(e4 < 65) && (e4 < 91 || (e4 < 97 ? 95 === e4 : e4 < 123 || (e4 <= 65535 ? e4 >= 170 && nc.test(String.fromCharCode(e4)) : false !== t2 && (rc(e4, Ql) || rc(e4, Xl)))));\n" +
  "}\n" +
  "var lc = function(e4, t2) {\n" +
  "  void 0 === t2 && (t2 = {}), this.label = e4, this.keyword = t2.keyword, this.beforeExpr = !!t2.beforeExpr, this.startsExpr = !!t2.startsExpr, this.isLoop = !!t2.isLoop, this.isAssign = !!t2.isAssign, this.prefix = !!t2.prefix, this.postfix = !!t2.postfix, this.binop = t2.binop || null, this.updateContext = null;\n" +
  "};\n" +
  "function cc(e4, t2) {\n" +
  "  return new lc(e4, { beforeExpr: true, binop: t2 });\n" +
  "}\n" +
  "var hc = { beforeExpr: true }, uc = { startsExpr: true }, dc = {};\n" +
  "function pc(e4, t2) {\n" +
  "  return void 0 === t2 && (t2 = {}), t2.keyword = e4, dc[e4] = new lc(e4, t2);\n" +
  "}\n" +
  "var fc = { num: new lc(\"num\", uc), regexp: new lc(\"regexp\", uc), string: new lc(\"string\", uc), name: new lc(\"name\", uc), privateId: new lc(\"privateId\", uc), eof: new lc(\"eof\"), bracketL: new lc(\"[\", { beforeExpr: true, startsExpr: true }), bracketR: new lc(\"]\"), braceL: new lc(\"{\", { beforeExpr: true, startsExpr: true }), braceR: new lc(\"}\"), parenL: new lc(\"(\", { beforeExpr: true, startsExpr: true }), parenR: new lc(\")\"), comma: new lc(\",\", hc), semi: new lc(\";\", hc), colon: new lc(\":\", hc), dot: new lc(\".\"), question: new lc(\"?\", hc), questionDot: new lc(\"?.\"), arrow: new lc(\"=>\", hc), template: new lc(\"template\"), invalidTemplate: new lc(\"invalidTemplate\"), ellipsis: new lc(\"...\", hc), backQuote: new lc(\"`\", uc), dollarBraceL: new lc(\"\u{24}{\", { beforeExpr: true, startsExpr: true }), eq: new lc(\"=\", { beforeExpr: true, isAssign: true }), assign: new lc(\"_=\", { beforeExpr: true, isAssign: true }), incDec: new lc(\"++/--\", { prefix: true, postfix: true, startsExpr: true }), prefix: new lc(\"!/~\", { beforeExpr: true, prefix: true, startsExpr: true }), logicalOR: cc(\"||\", 1), logicalAND: cc(\"&&\", 2), bitwiseOR: cc(\"|\", 3), bitwiseXOR: cc(\"^\", 4), bitwiseAND: cc(\"&\", 5), equality: cc(\"==/!=/===/!==\", 6), relational: cc(\"</>/<=/>=\", 7), bitShift: cc(\"<</>>/>>>\", 8), plusMin: new lc(\"+/-\", { beforeExpr: true, binop: 9, prefix: true, startsExpr: true }), modulo: cc(\"%\", 10), star: cc(\"*\", 10), slash: cc(\"/\", 10), starstar: new lc(\"**\", { beforeExpr: true }), coalesce: cc(\"??\", 1), _break: pc(\"break\"), _case: pc(\"case\", hc), _catch: pc(\"catch\"), _continue: pc(\"continue\"), _debugger: pc(\"debugger\"), _default: pc(\"default\", hc), _do: pc(\"do\", { isLoop: true, beforeExpr: true }), _else: pc(\"else\", hc), _finally: pc(\"finally\"), _for: pc(\"for\", { isLoop: true }), _function: pc(\"function\", uc), _if: pc(\"if\"), _return: pc(\"return\", hc), _switch: pc(\"switch\"), _throw: pc(\"throw\", hc), _try: pc(\"try\"), _var: pc(\"var\"), _const: pc(\"const\"), _while: pc(\"while\", { isLoop: true }), _with: pc(\"with\"), _new: pc(\"new\", { beforeExpr: true, startsExpr: true }), _this: pc(\"this\", uc), _super: pc(\"super\", uc), _class: pc(\"class\", uc), _extends: pc(\"extends\", hc), _export: pc(\"export\"), _import: pc(\"import\", uc), _null: pc(\"null\", uc), _true: pc(\"true\", uc), _false: pc(\"false\", uc), _in: pc(\"in\", { beforeExpr: true, binop: 7 }), _instanceof: pc(\"instanceof\", { beforeExpr: true, binop: 7 }), _typeof: pc(\"typeof\", { beforeExpr: true, prefix: true, startsExpr: true }), _void: pc(\"void\", { beforeExpr: true, prefix: true, startsExpr: true }), _delete: pc(\"delete\", { beforeExpr: true, prefix: true, startsExpr: true }) }, mc = /\\r\\n?|\\n|\\u2028|\\u2029/, gc = new RegExp(mc.source, \"g\");\n" +
  "function yc(e4) {\n" +
  "  return 10 === e4 || 13 === e4 || 8232 === e4 || 8233 === e4;\n" +
  "}\n" +
  "function xc(e4, t2, s2) {\n" +
  "  void 0 === s2 && (s2 = e4.length);\n" +
  "  for (var i2 = t2; i2 < s2; i2++) {\n" +
  "    var n2 = e4.charCodeAt(i2);\n" +
  "    if (yc(n2))\n" +
  "      return i2 < s2 - 1 && 13 === n2 && 10 === e4.charCodeAt(i2 + 1) ? i2 + 2 : i2 + 1;\n" +
  "  }\n" +
  "  return -1;\n" +
  "}\n" +
  "var Ec = /[\\u1680\\u2000-\\u200a\\u202f\\u205f\\u3000\\ufeff]/, bc = /(?:\\s|\\/\\/.*|\\/\\*[^]*?\\*\\/)*/g, vc = Object.prototype, Sc = vc.hasOwnProperty, Ac = vc.toString, kc = Object.hasOwn || function(e4, t2) {\n" +
  "  return Sc.call(e4, t2);\n" +
  "}, Ic = Array.isArray || function(e4) {\n" +
  "  return \"[object Array]\" === Ac.call(e4);\n" +
  "};\n" +
  "function wc(e4) {\n" +
  "  return new RegExp(\"^(?:\" + e4.replace(/ /g, \"|\") + \")\u{24}\");\n" +
  "}\n" +
  "function Pc(e4) {\n" +
  "  return e4 <= 65535 ? String.fromCharCode(e4) : (e4 -= 65536, String.fromCharCode(55296 + (e4 >> 10), 56320 + (1023 & e4)));\n" +
  "}\n" +
  "var Cc = /(?:[\\uD800-\\uDBFF](?![\\uDC00-\\uDFFF])|(?:[^\\uD800-\\uDBFF]|^)[\\uDC00-\\uDFFF])/, \u{24}c = function(e4, t2) {\n" +
  "  this.line = e4, this.column = t2;\n" +
  "};\n" +
  "\u{24}c.prototype.offset = function(e4) {\n" +
  "  return new \u{24}c(this.line, this.column + e4);\n" +
  "};\n" +
  "var Nc = function(e4, t2, s2) {\n" +
  "  this.start = t2, this.end = s2, null !== e4.sourceFile && (this.source = e4.sourceFile);\n" +
  "};\n" +
  "function _c(e4, t2) {\n" +
  "  for (var s2 = 1, i2 = 0; ; ) {\n" +
  "    var n2 = xc(e4, i2, t2);\n" +
  "    if (n2 < 0)\n" +
  "      return new \u{24}c(s2, t2 - i2);\n" +
  "    ++s2, i2 = n2;\n" +
  "  }\n" +
  "}\n" +
  "var Rc = { ecmaVersion: null, sourceType: \"script\", onInsertedSemicolon: null, onTrailingComma: null, allowReserved: null, allowReturnOutsideFunction: false, allowImportExportEverywhere: false, allowAwaitOutsideFunction: null, allowSuperOutsideMethod: null, allowHashBang: false, checkPrivateFields: true, locations: false, onToken: null, onComment: null, ranges: false, program: null, sourceFile: null, directSourceFile: null, preserveParens: false }, Mc = false;\n" +
  "function Oc(e4) {\n" +
  "  var t2 = {};\n" +
  "  for (var s2 in Rc)\n" +
  "    t2[s2] = e4 && kc(e4, s2) ? e4[s2] : Rc[s2];\n" +
  "  if (\"latest\" === t2.ecmaVersion ? t2.ecmaVersion = 1e8 : null == t2.ecmaVersion ? (!Mc && \"object\" == typeof console && console.warn && (Mc = true, console.warn(\"Since Acorn 8.0.0, options.ecmaVersion is required.\\nDefaulting to 2020, but this will stop working in the future.\")), t2.ecmaVersion = 11) : t2.ecmaVersion >= 2015 && (t2.ecmaVersion -= 2009), null == t2.allowReserved && (t2.allowReserved = t2.ecmaVersion < 5), e4 && null != e4.allowHashBang || (t2.allowHashBang = t2.ecmaVersion >= 14), Ic(t2.onToken)) {\n" +
  "    var i2 = t2.onToken;\n" +
  "    t2.onToken = function(e5) {\n" +
  "      return i2.push(e5);\n" +
  "    };\n" +
  "  }\n" +
  "  return Ic(t2.onComment) && (t2.onComment = function(e5, t3) {\n" +
  "    return function(s3, i3, n2, r2, o2, a2) {\n" +
  "      var l2 = { type: s3 ? \"Block\" : \"Line\", value: i3, start: n2, end: r2 };\n" +
  "      e5.locations && (l2.loc = new Nc(this, o2, a2)), e5.ranges && (l2.range = [n2, r2]), t3.push(l2);\n" +
  "    };\n" +
  "  }(t2, t2.onComment)), t2;\n" +
  "}\n" +
  "var Dc = 256;\n" +
  "function Lc(e4, t2) {\n" +
  "  return 2 | (e4 ? 4 : 0) | (t2 ? 8 : 0);\n" +
  "}\n" +
  "var Tc = function(e4, t2, s2) {\n" +
  "  this.options = e4 = Oc(e4), this.sourceFile = e4.sourceFile, this.keywords = wc(tc[e4.ecmaVersion >= 6 ? 6 : \"module\" === e4.sourceType ? \"5module\" : 5]);\n" +
  "  var i2 = \"\";\n" +
  "  true !== e4.allowReserved && (i2 = Jl[e4.ecmaVersion >= 6 ? 6 : 5 === e4.ecmaVersion ? 5 : 3], \"module\" === e4.sourceType && (i2 += \" await\")), this.reservedWords = wc(i2);\n" +
  "  var n2 = (i2 ? i2 + \" \" : \"\") + Jl.strict;\n" +
  "  this.reservedWordsStrict = wc(n2), this.reservedWordsStrictBind = wc(n2 + \" \" + Jl.strictBind), this.input = String(t2), this.containsEsc = false, s2 ? (this.pos = s2, this.lineStart = this.input.lastIndexOf(\"\\n\", s2 - 1) + 1, this.curLine = this.input.slice(0, this.lineStart).split(mc).length) : (this.pos = this.lineStart = 0, this.curLine = 1), this.type = fc.eof, this.value = null, this.start = this.end = this.pos, this.startLoc = this.endLoc = this.curPosition(), this.lastTokEndLoc = this.lastTokStartLoc = null, this.lastTokStart = this.lastTokEnd = this.pos, this.context = this.initialContext(), this.exprAllowed = true, this.inModule = \"module\" === e4.sourceType, this.strict = this.inModule || this.strictDirective(this.pos), this.potentialArrowAt = -1, this.potentialArrowInForAwait = false, this.yieldPos = this.awaitPos = this.awaitIdentPos = 0, this.labels = [], this.undefinedExports = /* @__PURE__ */ Object.create(null), 0 === this.pos && e4.allowHashBang && \"#!\" === this.input.slice(0, 2) && this.skipLineComment(2), this.scopeStack = [], this.enterScope(1), this.regexpState = null, this.privateNameStack = [];\n" +
  "}, Vc = { inFunction: { configurable: true }, inGenerator: { configurable: true }, inAsync: { configurable: true }, canAwait: { configurable: true }, allowSuper: { configurable: true }, allowDirectSuper: { configurable: true }, treatFunctionsAsVar: { configurable: true }, allowNewDotTarget: { configurable: true }, inClassStaticBlock: { configurable: true } };\n" +
  "Tc.prototype.parse = function() {\n" +
  "  var e4 = this.options.program || this.startNode();\n" +
  "  return this.nextToken(), this.parseTopLevel(e4);\n" +
  "}, Vc.inFunction.get = function() {\n" +
  "  return (2 & this.currentVarScope().flags) > 0;\n" +
  "}, Vc.inGenerator.get = function() {\n" +
  "  return (8 & this.currentVarScope().flags) > 0 && !this.currentVarScope().inClassFieldInit;\n" +
  "}, Vc.inAsync.get = function() {\n" +
  "  return (4 & this.currentVarScope().flags) > 0 && !this.currentVarScope().inClassFieldInit;\n" +
  "}, Vc.canAwait.get = function() {\n" +
  "  for (var e4 = this.scopeStack.length - 1; e4 >= 0; e4--) {\n" +
  "    var t2 = this.scopeStack[e4];\n" +
  "    if (t2.inClassFieldInit || t2.flags & Dc)\n" +
  "      return false;\n" +
  "    if (2 & t2.flags)\n" +
  "      return (4 & t2.flags) > 0;\n" +
  "  }\n" +
  "  return this.inModule && this.options.ecmaVersion >= 13 || this.options.allowAwaitOutsideFunction;\n" +
  "}, Vc.allowSuper.get = function() {\n" +
  "  var e4 = this.currentThisScope(), t2 = e4.flags, s2 = e4.inClassFieldInit;\n" +
  "  return (64 & t2) > 0 || s2 || this.options.allowSuperOutsideMethod;\n" +
  "}, Vc.allowDirectSuper.get = function() {\n" +
  "  return (128 & this.currentThisScope().flags) > 0;\n" +
  "}, Vc.treatFunctionsAsVar.get = function() {\n" +
  "  return this.treatFunctionsAsVarInScope(this.currentScope());\n" +
  "}, Vc.allowNewDotTarget.get = function() {\n" +
  "  var e4 = this.currentThisScope(), t2 = e4.flags, s2 = e4.inClassFieldInit;\n" +
  "  return (258 & t2) > 0 || s2;\n" +
  "}, Vc.inClassStaticBlock.get = function() {\n" +
  "  return (this.currentVarScope().flags & Dc) > 0;\n" +
  "}, Tc.extend = function() {\n" +
  "  for (var e4 = [], t2 = arguments.length; t2--; )\n" +
  "    e4[t2] = arguments[t2];\n" +
  "  for (var s2 = this, i2 = 0; i2 < e4.length; i2++)\n" +
  "    s2 = e4[i2](s2);\n" +
  "  return s2;\n" +
  "}, Tc.parse = function(e4, t2) {\n" +
  "  return new this(t2, e4).parse();\n" +
  "}, Tc.parseExpressionAt = function(e4, t2, s2) {\n" +
  "  var i2 = new this(s2, e4, t2);\n" +
  "  return i2.nextToken(), i2.parseExpression();\n" +
  "}, Tc.tokenizer = function(e4, t2) {\n" +
  "  return new this(t2, e4);\n" +
  "}, Object.defineProperties(Tc.prototype, Vc);\n" +
  "var Bc = Tc.prototype, zc = /^(?:'((?:\\\\.|[^'\\\\])*?)'|\"((?:\\\\.|[^\"\\\\])*?)\")/;\n" +
  "Bc.strictDirective = function(e4) {\n" +
  "  if (this.options.ecmaVersion < 5)\n" +
  "    return false;\n" +
  "  for (; ; ) {\n" +
  "    bc.lastIndex = e4, e4 += bc.exec(this.input)[0].length;\n" +
  "    var t2 = zc.exec(this.input.slice(e4));\n" +
  "    if (!t2)\n" +
  "      return false;\n" +
  "    if (\"use strict\" === (t2[1] || t2[2])) {\n" +
  "      bc.lastIndex = e4 + t2[0].length;\n" +
  "      var s2 = bc.exec(this.input), i2 = s2.index + s2[0].length, n2 = this.input.charAt(i2);\n" +
  "      return \";\" === n2 || \"}\" === n2 || mc.test(s2[0]) && !(/[(`.[+\\-/*%<>=,?^&]/.test(n2) || \"!\" === n2 && \"=\" === this.input.charAt(i2 + 1));\n" +
  "    }\n" +
  "    e4 += t2[0].length, bc.lastIndex = e4, e4 += bc.exec(this.input)[0].length, \";\" === this.input[e4] && e4++;\n" +
  "  }\n" +
  "}, Bc.eat = function(e4) {\n" +
  "  return this.type === e4 && (this.next(), true);\n" +
  "}, Bc.isContextual = function(e4) {\n" +
  "  return this.type === fc.name && this.value === e4 && !this.containsEsc;\n" +
  "}, Bc.eatContextual = function(e4) {\n" +
  "  return !!this.isContextual(e4) && (this.next(), true);\n" +
  "}, Bc.expectContextual = function(e4) {\n" +
  "  this.eatContextual(e4) || this.unexpected();\n" +
  "}, Bc.canInsertSemicolon = function() {\n" +
  "  return this.type === fc.eof || this.type === fc.braceR || mc.test(this.input.slice(this.lastTokEnd, this.start));\n" +
  "}, Bc.insertSemicolon = function() {\n" +
  "  if (this.canInsertSemicolon())\n" +
  "    return this.options.onInsertedSemicolon && this.options.onInsertedSemicolon(this.lastTokEnd, this.lastTokEndLoc), true;\n" +
  "}, Bc.semicolon = function() {\n" +
  "  this.eat(fc.semi) || this.insertSemicolon() || this.unexpected();\n" +
  "}, Bc.afterTrailingComma = function(e4, t2) {\n" +
  "  if (this.type === e4)\n" +
  "    return this.options.onTrailingComma && this.options.onTrailingComma(this.lastTokStart, this.lastTokStartLoc), t2 || this.next(), true;\n" +
  "}, Bc.expect = function(e4) {\n" +
  "  this.eat(e4) || this.unexpected();\n" +
  "}, Bc.unexpected = function(e4) {\n" +
  "  this.raise(null != e4 ? e4 : this.start, \"Unexpected token\");\n" +
  "};\n" +
  "var Fc = function() {\n" +
  "  this.shorthandAssign = this.trailingComma = this.parenthesizedAssign = this.parenthesizedBind = this.doubleProto = -1;\n" +
  "};\n" +
  "Bc.checkPatternErrors = function(e4, t2) {\n" +
  "  if (e4) {\n" +
  "    e4.trailingComma > -1 && this.raiseRecoverable(e4.trailingComma, \"Comma is not permitted after the rest element\");\n" +
  "    var s2 = t2 ? e4.parenthesizedAssign : e4.parenthesizedBind;\n" +
  "    s2 > -1 && this.raiseRecoverable(s2, t2 ? \"Assigning to rvalue\" : \"Parenthesized pattern\");\n" +
  "  }\n" +
  "}, Bc.checkExpressionErrors = function(e4, t2) {\n" +
  "  if (!e4)\n" +
  "    return false;\n" +
  "  var s2 = e4.shorthandAssign, i2 = e4.doubleProto;\n" +
  "  if (!t2)\n" +
  "    return s2 >= 0 || i2 >= 0;\n" +
  "  s2 >= 0 && this.raise(s2, \"Shorthand property assignments are valid only in destructuring patterns\"), i2 >= 0 && this.raiseRecoverable(i2, \"Redefinition of __proto__ property\");\n" +
  "}, Bc.checkYieldAwaitInDefaultParams = function() {\n" +
  "  this.yieldPos && (!this.awaitPos || this.yieldPos < this.awaitPos) && this.raise(this.yieldPos, \"Yield expression cannot be a default value\"), this.awaitPos && this.raise(this.awaitPos, \"Await expression cannot be a default value\");\n" +
  "}, Bc.isSimpleAssignTarget = function(e4) {\n" +
  "  return \"ParenthesizedExpression\" === e4.type ? this.isSimpleAssignTarget(e4.expression) : \"Identifier\" === e4.type || \"MemberExpression\" === e4.type;\n" +
  "};\n" +
  "var jc = Tc.prototype;\n" +
  "jc.parseTopLevel = function(e4) {\n" +
  "  var t2 = /* @__PURE__ */ Object.create(null);\n" +
  "  for (e4.body || (e4.body = []); this.type !== fc.eof; ) {\n" +
  "    var s2 = this.parseStatement(null, true, t2);\n" +
  "    e4.body.push(s2);\n" +
  "  }\n" +
  "  if (this.inModule)\n" +
  "    for (var i2 = 0, n2 = Object.keys(this.undefinedExports); i2 < n2.length; i2 += 1) {\n" +
  "      var r2 = n2[i2];\n" +
  "      this.raiseRecoverable(this.undefinedExports[r2].start, \"Export '\" + r2 + \"' is not defined\");\n" +
  "    }\n" +
  "  return this.adaptDirectivePrologue(e4.body), this.next(), e4.sourceType = this.options.sourceType, this.finishNode(e4, \"Program\");\n" +
  "};\n" +
  "var Uc = { kind: \"loop\" }, Gc = { kind: \"switch\" };\n" +
  "jc.isLet = function(e4) {\n" +
  "  if (this.options.ecmaVersion < 6 || !this.isContextual(\"let\"))\n" +
  "    return false;\n" +
  "  bc.lastIndex = this.pos;\n" +
  "  var t2 = bc.exec(this.input), s2 = this.pos + t2[0].length, i2 = this.input.charCodeAt(s2);\n" +
  "  if (91 === i2 || 92 === i2)\n" +
  "    return true;\n" +
  "  if (e4)\n" +
  "    return false;\n" +
  "  if (123 === i2 || i2 > 55295 && i2 < 56320)\n" +
  "    return true;\n" +
  "  if (oc(i2, true)) {\n" +
  "    for (var n2 = s2 + 1; ac(i2 = this.input.charCodeAt(n2), true); )\n" +
  "      ++n2;\n" +
  "    if (92 === i2 || i2 > 55295 && i2 < 56320)\n" +
  "      return true;\n" +
  "    var r2 = this.input.slice(s2, n2);\n" +
  "    if (!sc.test(r2))\n" +
  "      return true;\n" +
  "  }\n" +
  "  return false;\n" +
  "}, jc.isAsyncFunction = function() {\n" +
  "  if (this.options.ecmaVersion < 8 || !this.isContextual(\"async\"))\n" +
  "    return false;\n" +
  "  bc.lastIndex = this.pos;\n" +
  "  var e4, t2 = bc.exec(this.input), s2 = this.pos + t2[0].length;\n" +
  "  return !(mc.test(this.input.slice(this.pos, s2)) || \"function\" !== this.input.slice(s2, s2 + 8) || s2 + 8 !== this.input.length && (ac(e4 = this.input.charCodeAt(s2 + 8)) || e4 > 55295 && e4 < 56320));\n" +
  "}, jc.parseStatement = function(e4, t2, s2) {\n" +
  "  var i2, n2 = this.type, r2 = this.startNode();\n" +
  "  switch (this.isLet(e4) && (n2 = fc._var, i2 = \"let\"), n2) {\n" +
  "    case fc._break:\n" +
  "    case fc._continue:\n" +
  "      return this.parseBreakContinueStatement(r2, n2.keyword);\n" +
  "    case fc._debugger:\n" +
  "      return this.parseDebuggerStatement(r2);\n" +
  "    case fc._do:\n" +
  "      return this.parseDoStatement(r2);\n" +
  "    case fc._for:\n" +
  "      return this.parseForStatement(r2);\n" +
  "    case fc._function:\n" +
  "      return e4 && (this.strict || \"if\" !== e4 && \"label\" !== e4) && this.options.ecmaVersion >= 6 && this.unexpected(), this.parseFunctionStatement(r2, false, !e4);\n" +
  "    case fc._class:\n" +
  "      return e4 && this.unexpected(), this.parseClass(r2, true);\n" +
  "    case fc._if:\n" +
  "      return this.parseIfStatement(r2);\n" +
  "    case fc._return:\n" +
  "      return this.parseReturnStatement(r2);\n" +
  "    case fc._switch:\n" +
  "      return this.parseSwitchStatement(r2);\n" +
  "    case fc._throw:\n" +
  "      return this.parseThrowStatement(r2);\n" +
  "    case fc._try:\n" +
  "      return this.parseTryStatement(r2);\n" +
  "    case fc._const:\n" +
  "    case fc._var:\n" +
  "      return i2 = i2 || this.value, e4 && \"var\" !== i2 && this.unexpected(), this.parseVarStatement(r2, i2);\n" +
  "    case fc._while:\n" +
  "      return this.parseWhileStatement(r2);\n" +
  "    case fc._with:\n" +
  "      return this.parseWithStatement(r2);\n" +
  "    case fc.braceL:\n" +
  "      return this.parseBlock(true, r2);\n" +
  "    case fc.semi:\n" +
  "      return this.parseEmptyStatement(r2);\n" +
  "    case fc._export:\n" +
  "    case fc._import:\n" +
  "      if (this.options.ecmaVersion > 10 && n2 === fc._import) {\n" +
  "        bc.lastIndex = this.pos;\n" +
  "        var o2 = bc.exec(this.input), a2 = this.pos + o2[0].length, l2 = this.input.charCodeAt(a2);\n" +
  "        if (40 === l2 || 46 === l2)\n" +
  "          return this.parseExpressionStatement(r2, this.parseExpression());\n" +
  "      }\n" +
  "      return this.options.allowImportExportEverywhere || (t2 || this.raise(this.start, \"'import' and 'export' may only appear at the top level\"), this.inModule || this.raise(this.start, \"'import' and 'export' may appear only with 'sourceType: module'\")), n2 === fc._import ? this.parseImport(r2) : this.parseExport(r2, s2);\n" +
  "    default:\n" +
  "      if (this.isAsyncFunction())\n" +
  "        return e4 && this.unexpected(), this.next(), this.parseFunctionStatement(r2, true, !e4);\n" +
  "      var c2 = this.value, h2 = this.parseExpression();\n" +
  "      return n2 === fc.name && \"Identifier\" === h2.type && this.eat(fc.colon) ? this.parseLabeledStatement(r2, c2, h2, e4) : this.parseExpressionStatement(r2, h2);\n" +
  "  }\n" +
  "}, jc.parseBreakContinueStatement = function(e4, t2) {\n" +
  "  var s2 = \"break\" === t2;\n" +
  "  this.next(), this.eat(fc.semi) || this.insertSemicolon() ? e4.label = null : this.type !== fc.name ? this.unexpected() : (e4.label = this.parseIdent(), this.semicolon());\n" +
  "  for (var i2 = 0; i2 < this.labels.length; ++i2) {\n" +
  "    var n2 = this.labels[i2];\n" +
  "    if (null == e4.label || n2.name === e4.label.name) {\n" +
  "      if (null != n2.kind && (s2 || \"loop\" === n2.kind))\n" +
  "        break;\n" +
  "      if (e4.label && s2)\n" +
  "        break;\n" +
  "    }\n" +
  "  }\n" +
  "  return i2 === this.labels.length && this.raise(e4.start, \"Unsyntactic \" + t2), this.finishNode(e4, s2 ? \"BreakStatement\" : \"ContinueStatement\");\n" +
  "}, jc.parseDebuggerStatement = function(e4) {\n" +
  "  return this.next(), this.semicolon(), this.finishNode(e4, \"DebuggerStatement\");\n" +
  "}, jc.parseDoStatement = function(e4) {\n" +
  "  return this.next(), this.labels.push(Uc), e4.body = this.parseStatement(\"do\"), this.labels.pop(), this.expect(fc._while), e4.test = this.parseParenExpression(), this.options.ecmaVersion >= 6 ? this.eat(fc.semi) : this.semicolon(), this.finishNode(e4, \"DoWhileStatement\");\n" +
  "}, jc.parseForStatement = function(e4) {\n" +
  "  this.next();\n" +
  "  var t2 = this.options.ecmaVersion >= 9 && this.canAwait && this.eatContextual(\"await\") ? this.lastTokStart : -1;\n" +
  "  if (this.labels.push(Uc), this.enterScope(0), this.expect(fc.parenL), this.type === fc.semi)\n" +
  "    return t2 > -1 && this.unexpected(t2), this.parseFor(e4, null);\n" +
  "  var s2 = this.isLet();\n" +
  "  if (this.type === fc._var || this.type === fc._const || s2) {\n" +
  "    var i2 = this.startNode(), n2 = s2 ? \"let\" : this.value;\n" +
  "    return this.next(), this.parseVar(i2, true, n2), this.finishNode(i2, \"VariableDeclaration\"), (this.type === fc._in || this.options.ecmaVersion >= 6 && this.isContextual(\"of\")) && 1 === i2.declarations.length ? (this.options.ecmaVersion >= 9 && (this.type === fc._in ? t2 > -1 && this.unexpected(t2) : e4.await = t2 > -1), this.parseForIn(e4, i2)) : (t2 > -1 && this.unexpected(t2), this.parseFor(e4, i2));\n" +
  "  }\n" +
  "  var r2 = this.isContextual(\"let\"), o2 = false, a2 = new Fc(), l2 = this.parseExpression(!(t2 > -1) || \"await\", a2);\n" +
  "  return this.type === fc._in || (o2 = this.options.ecmaVersion >= 6 && this.isContextual(\"of\")) ? (this.options.ecmaVersion >= 9 && (this.type === fc._in ? t2 > -1 && this.unexpected(t2) : e4.await = t2 > -1), r2 && o2 && this.raise(l2.start, \"The left-hand side of a for-of loop may not start with 'let'.\"), this.toAssignable(l2, false, a2), this.checkLValPattern(l2), this.parseForIn(e4, l2)) : (this.checkExpressionErrors(a2, true), t2 > -1 && this.unexpected(t2), this.parseFor(e4, l2));\n" +
  "}, jc.parseFunctionStatement = function(e4, t2, s2) {\n" +
  "  return this.next(), this.parseFunction(e4, qc | (s2 ? 0 : Hc), false, t2);\n" +
  "}, jc.parseIfStatement = function(e4) {\n" +
  "  return this.next(), e4.test = this.parseParenExpression(), e4.consequent = this.parseStatement(\"if\"), e4.alternate = this.eat(fc._else) ? this.parseStatement(\"if\") : null, this.finishNode(e4, \"IfStatement\");\n" +
  "}, jc.parseReturnStatement = function(e4) {\n" +
  "  return this.inFunction || this.options.allowReturnOutsideFunction || this.raise(this.start, \"'return' outside of function\"), this.next(), this.eat(fc.semi) || this.insertSemicolon() ? e4.argument = null : (e4.argument = this.parseExpression(), this.semicolon()), this.finishNode(e4, \"ReturnStatement\");\n" +
  "}, jc.parseSwitchStatement = function(e4) {\n" +
  "  var t2;\n" +
  "  this.next(), e4.discriminant = this.parseParenExpression(), e4.cases = [], this.expect(fc.braceL), this.labels.push(Gc), this.enterScope(0);\n" +
  "  for (var s2 = false; this.type !== fc.braceR; )\n" +
  "    if (this.type === fc._case || this.type === fc._default) {\n" +
  "      var i2 = this.type === fc._case;\n" +
  "      t2 && this.finishNode(t2, \"SwitchCase\"), e4.cases.push(t2 = this.startNode()), t2.consequent = [], this.next(), i2 ? t2.test = this.parseExpression() : (s2 && this.raiseRecoverable(this.lastTokStart, \"Multiple default clauses\"), s2 = true, t2.test = null), this.expect(fc.colon);\n" +
  "    } else\n" +
  "      t2 || this.unexpected(), t2.consequent.push(this.parseStatement(null));\n" +
  "  return this.exitScope(), t2 && this.finishNode(t2, \"SwitchCase\"), this.next(), this.labels.pop(), this.finishNode(e4, \"SwitchStatement\");\n" +
  "}, jc.parseThrowStatement = function(e4) {\n" +
  "  return this.next(), mc.test(this.input.slice(this.lastTokEnd, this.start)) && this.raise(this.lastTokEnd, \"Illegal newline after throw\"), e4.argument = this.parseExpression(), this.semicolon(), this.finishNode(e4, \"ThrowStatement\");\n" +
  "};\n" +
  "var Wc = [];\n" +
  "jc.parseCatchClauseParam = function() {\n" +
  "  var e4 = this.parseBindingAtom(), t2 = \"Identifier\" === e4.type;\n" +
  "  return this.enterScope(t2 ? 32 : 0), this.checkLValPattern(e4, t2 ? 4 : 2), this.expect(fc.parenR), e4;\n" +
  "}, jc.parseTryStatement = function(e4) {\n" +
  "  if (this.next(), e4.block = this.parseBlock(), e4.handler = null, this.type === fc._catch) {\n" +
  "    var t2 = this.startNode();\n" +
  "    this.next(), this.eat(fc.parenL) ? t2.param = this.parseCatchClauseParam() : (this.options.ecmaVersion < 10 && this.unexpected(), t2.param = null, this.enterScope(0)), t2.body = this.parseBlock(false), this.exitScope(), e4.handler = this.finishNode(t2, \"CatchClause\");\n" +
  "  }\n" +
  "  return e4.finalizer = this.eat(fc._finally) ? this.parseBlock() : null, e4.handler || e4.finalizer || this.raise(e4.start, \"Missing catch or finally clause\"), this.finishNode(e4, \"TryStatement\");\n" +
  "}, jc.parseVarStatement = function(e4, t2, s2) {\n" +
  "  return this.next(), this.parseVar(e4, false, t2, s2), this.semicolon(), this.finishNode(e4, \"VariableDeclaration\");\n" +
  "}, jc.parseWhileStatement = function(e4) {\n" +
  "  return this.next(), e4.test = this.parseParenExpression(), this.labels.push(Uc), e4.body = this.parseStatement(\"while\"), this.labels.pop(), this.finishNode(e4, \"WhileStatement\");\n" +
  "}, jc.parseWithStatement = function(e4) {\n" +
  "  return this.strict && this.raise(this.start, \"'with' in strict mode\"), this.next(), e4.object = this.parseParenExpression(), e4.body = this.parseStatement(\"with\"), this.finishNode(e4, \"WithStatement\");\n" +
  "}, jc.parseEmptyStatement = function(e4) {\n" +
  "  return this.next(), this.finishNode(e4, \"EmptyStatement\");\n" +
  "}, jc.parseLabeledStatement = function(e4, t2, s2, i2) {\n" +
  "  for (var n2 = 0, r2 = this.labels; n2 < r2.length; n2 += 1) {\n" +
  "    r2[n2].name === t2 && this.raise(s2.start, \"Label '\" + t2 + \"' is already declared\");\n" +
  "  }\n" +
  "  for (var o2 = this.type.isLoop ? \"loop\" : this.type === fc._switch ? \"switch\" : null, a2 = this.labels.length - 1; a2 >= 0; a2--) {\n" +
  "    var l2 = this.labels[a2];\n" +
  "    if (l2.statementStart !== e4.start)\n" +
  "      break;\n" +
  "    l2.statementStart = this.start, l2.kind = o2;\n" +
  "  }\n" +
  "  return this.labels.push({ name: t2, kind: o2, statementStart: this.start }), e4.body = this.parseStatement(i2 ? -1 === i2.indexOf(\"label\") ? i2 + \"label\" : i2 : \"label\"), this.labels.pop(), e4.label = s2, this.finishNode(e4, \"LabeledStatement\");\n" +
  "}, jc.parseExpressionStatement = function(e4, t2) {\n" +
  "  return e4.expression = t2, this.semicolon(), this.finishNode(e4, \"ExpressionStatement\");\n" +
  "}, jc.parseBlock = function(e4, t2, s2) {\n" +
  "  for (void 0 === e4 && (e4 = true), void 0 === t2 && (t2 = this.startNode()), t2.body = [], this.expect(fc.braceL), e4 && this.enterScope(0); this.type !== fc.braceR; ) {\n" +
  "    var i2 = this.parseStatement(null);\n" +
  "    t2.body.push(i2);\n" +
  "  }\n" +
  "  return s2 && (this.strict = false), this.next(), e4 && this.exitScope(), this.finishNode(t2, \"BlockStatement\");\n" +
  "}, jc.parseFor = function(e4, t2) {\n" +
  "  return e4.init = t2, this.expect(fc.semi), e4.test = this.type === fc.semi ? null : this.parseExpression(), this.expect(fc.semi), e4.update = this.type === fc.parenR ? null : this.parseExpression(), this.expect(fc.parenR), e4.body = this.parseStatement(\"for\"), this.exitScope(), this.labels.pop(), this.finishNode(e4, \"ForStatement\");\n" +
  "}, jc.parseForIn = function(e4, t2) {\n" +
  "  var s2 = this.type === fc._in;\n" +
  "  return this.next(), \"VariableDeclaration\" === t2.type && null != t2.declarations[0].init && (!s2 || this.options.ecmaVersion < 8 || this.strict || \"var\" !== t2.kind || \"Identifier\" !== t2.declarations[0].id.type) && this.raise(t2.start, (s2 ? \"for-in\" : \"for-of\") + \" loop variable declaration may not have an initializer\"), e4.left = t2, e4.right = s2 ? this.parseExpression() : this.parseMaybeAssign(), this.expect(fc.parenR), e4.body = this.parseStatement(\"for\"), this.exitScope(), this.labels.pop(), this.finishNode(e4, s2 ? \"ForInStatement\" : \"ForOfStatement\");\n" +
  "}, jc.parseVar = function(e4, t2, s2, i2) {\n" +
  "  for (e4.declarations = [], e4.kind = s2; ; ) {\n" +
  "    var n2 = this.startNode();\n" +
  "    if (this.parseVarId(n2, s2), this.eat(fc.eq) ? n2.init = this.parseMaybeAssign(t2) : i2 || \"const\" !== s2 || this.type === fc._in || this.options.ecmaVersion >= 6 && this.isContextual(\"of\") ? i2 || \"Identifier\" === n2.id.type || t2 && (this.type === fc._in || this.isContextual(\"of\")) ? n2.init = null : this.raise(this.lastTokEnd, \"Complex binding patterns require an initialization value\") : this.unexpected(), e4.declarations.push(this.finishNode(n2, \"VariableDeclarator\")), !this.eat(fc.comma))\n" +
  "      break;\n" +
  "  }\n" +
  "  return e4;\n" +
  "}, jc.parseVarId = function(e4, t2) {\n" +
  "  e4.id = this.parseBindingAtom(), this.checkLValPattern(e4.id, \"var\" === t2 ? 1 : 2, false);\n" +
  "};\n" +
  "var qc = 1, Hc = 2;\n" +
  "function Kc(e4, t2) {\n" +
  "  var s2 = t2.key.name, i2 = e4[s2], n2 = \"true\";\n" +
  "  return \"MethodDefinition\" !== t2.type || \"get\" !== t2.kind && \"set\" !== t2.kind || (n2 = (t2.static ? \"s\" : \"i\") + t2.kind), \"iget\" === i2 && \"iset\" === n2 || \"iset\" === i2 && \"iget\" === n2 || \"sget\" === i2 && \"sset\" === n2 || \"sset\" === i2 && \"sget\" === n2 ? (e4[s2] = \"true\", false) : !!i2 || (e4[s2] = n2, false);\n" +
  "}\n" +
  "function Yc(e4, t2) {\n" +
  "  var s2 = e4.computed, i2 = e4.key;\n" +
  "  return !s2 && (\"Identifier\" === i2.type && i2.name === t2 || \"Literal\" === i2.type && i2.value === t2);\n" +
  "}\n" +
  "jc.parseFunction = function(e4, t2, s2, i2, n2) {\n" +
  "  this.initFunction(e4), (this.options.ecmaVersion >= 9 || this.options.ecmaVersion >= 6 && !i2) && (this.type === fc.star && t2 & Hc && this.unexpected(), e4.generator = this.eat(fc.star)), this.options.ecmaVersion >= 8 && (e4.async = !!i2), t2 & qc && (e4.id = 4 & t2 && this.type !== fc.name ? null : this.parseIdent(), !e4.id || t2 & Hc || this.checkLValSimple(e4.id, this.strict || e4.generator || e4.async ? this.treatFunctionsAsVar ? 1 : 2 : 3));\n" +
  "  var r2 = this.yieldPos, o2 = this.awaitPos, a2 = this.awaitIdentPos;\n" +
  "  return this.yieldPos = 0, this.awaitPos = 0, this.awaitIdentPos = 0, this.enterScope(Lc(e4.async, e4.generator)), t2 & qc || (e4.id = this.type === fc.name ? this.parseIdent() : null), this.parseFunctionParams(e4), this.parseFunctionBody(e4, s2, false, n2), this.yieldPos = r2, this.awaitPos = o2, this.awaitIdentPos = a2, this.finishNode(e4, t2 & qc ? \"FunctionDeclaration\" : \"FunctionExpression\");\n" +
  "}, jc.parseFunctionParams = function(e4) {\n" +
  "  this.expect(fc.parenL), e4.params = this.parseBindingList(fc.parenR, false, this.options.ecmaVersion >= 8), this.checkYieldAwaitInDefaultParams();\n" +
  "}, jc.parseClass = function(e4, t2) {\n" +
  "  this.next();\n" +
  "  var s2 = this.strict;\n" +
  "  this.strict = true, this.parseClassId(e4, t2), this.parseClassSuper(e4);\n" +
  "  var i2 = this.enterClassBody(), n2 = this.startNode(), r2 = false;\n" +
  "  for (n2.body = [], this.expect(fc.braceL); this.type !== fc.braceR; ) {\n" +
  "    var o2 = this.parseClassElement(null !== e4.superClass);\n" +
  "    o2 && (n2.body.push(o2), \"MethodDefinition\" === o2.type && \"constructor\" === o2.kind ? (r2 && this.raiseRecoverable(o2.start, \"Duplicate constructor in the same class\"), r2 = true) : o2.key && \"PrivateIdentifier\" === o2.key.type && Kc(i2, o2) && this.raiseRecoverable(o2.key.start, \"Identifier '#\" + o2.key.name + \"' has already been declared\"));\n" +
  "  }\n" +
  "  return this.strict = s2, this.next(), e4.body = this.finishNode(n2, \"ClassBody\"), this.exitClassBody(), this.finishNode(e4, t2 ? \"ClassDeclaration\" : \"ClassExpression\");\n" +
  "}, jc.parseClassElement = function(e4) {\n" +
  "  if (this.eat(fc.semi))\n" +
  "    return null;\n" +
  "  var t2 = this.options.ecmaVersion, s2 = this.startNode(), i2 = \"\", n2 = false, r2 = false, o2 = \"method\", a2 = false;\n" +
  "  if (this.eatContextual(\"static\")) {\n" +
  "    if (t2 >= 13 && this.eat(fc.braceL))\n" +
  "      return this.parseClassStaticBlock(s2), s2;\n" +
  "    this.isClassElementNameStart() || this.type === fc.star ? a2 = true : i2 = \"static\";\n" +
  "  }\n" +
  "  if (s2.static = a2, !i2 && t2 >= 8 && this.eatContextual(\"async\") && (!this.isClassElementNameStart() && this.type !== fc.star || this.canInsertSemicolon() ? i2 = \"async\" : r2 = true), !i2 && (t2 >= 9 || !r2) && this.eat(fc.star) && (n2 = true), !i2 && !r2 && !n2) {\n" +
  "    var l2 = this.value;\n" +
  "    (this.eatContextual(\"get\") || this.eatContextual(\"set\")) && (this.isClassElementNameStart() ? o2 = l2 : i2 = l2);\n" +
  "  }\n" +
  "  if (i2 ? (s2.computed = false, s2.key = this.startNodeAt(this.lastTokStart, this.lastTokStartLoc), s2.key.name = i2, this.finishNode(s2.key, \"Identifier\")) : this.parseClassElementName(s2), t2 < 13 || this.type === fc.parenL || \"method\" !== o2 || n2 || r2) {\n" +
  "    var c2 = !s2.static && Yc(s2, \"constructor\"), h2 = c2 && e4;\n" +
  "    c2 && \"method\" !== o2 && this.raise(s2.key.start, \"Constructor can't have get/set modifier\"), s2.kind = c2 ? \"constructor\" : o2, this.parseClassMethod(s2, n2, r2, h2);\n" +
  "  } else\n" +
  "    this.parseClassField(s2);\n" +
  "  return s2;\n" +
  "}, jc.isClassElementNameStart = function() {\n" +
  "  return this.type === fc.name || this.type === fc.privateId || this.type === fc.num || this.type === fc.string || this.type === fc.bracketL || this.type.keyword;\n" +
  "}, jc.parseClassElementName = function(e4) {\n" +
  "  this.type === fc.privateId ? (\"constructor\" === this.value && this.raise(this.start, \"Classes can't have an element named '#constructor'\"), e4.computed = false, e4.key = this.parsePrivateIdent()) : this.parsePropertyName(e4);\n" +
  "}, jc.parseClassMethod = function(e4, t2, s2, i2) {\n" +
  "  var n2 = e4.key;\n" +
  "  \"constructor\" === e4.kind ? (t2 && this.raise(n2.start, \"Constructor can't be a generator\"), s2 && this.raise(n2.start, \"Constructor can't be an async method\")) : e4.static && Yc(e4, \"prototype\") && this.raise(n2.start, \"Classes may not have a static property named prototype\");\n" +
  "  var r2 = e4.value = this.parseMethod(t2, s2, i2);\n" +
  "  return \"get\" === e4.kind && 0 !== r2.params.length && this.raiseRecoverable(r2.start, \"getter should have no params\"), \"set\" === e4.kind && 1 !== r2.params.length && this.raiseRecoverable(r2.start, \"setter should have exactly one param\"), \"set\" === e4.kind && \"RestElement\" === r2.params[0].type && this.raiseRecoverable(r2.params[0].start, \"Setter cannot use rest params\"), this.finishNode(e4, \"MethodDefinition\");\n" +
  "}, jc.parseClassField = function(e4) {\n" +
  "  if (Yc(e4, \"constructor\") ? this.raise(e4.key.start, \"Classes can't have a field named 'constructor'\") : e4.static && Yc(e4, \"prototype\") && this.raise(e4.key.start, \"Classes can't have a static field named 'prototype'\"), this.eat(fc.eq)) {\n" +
  "    var t2 = this.currentThisScope(), s2 = t2.inClassFieldInit;\n" +
  "    t2.inClassFieldInit = true, e4.value = this.parseMaybeAssign(), t2.inClassFieldInit = s2;\n" +
  "  } else\n" +
  "    e4.value = null;\n" +
  "  return this.semicolon(), this.finishNode(e4, \"PropertyDefinition\");\n" +
  "}, jc.parseClassStaticBlock = function(e4) {\n" +
  "  e4.body = [];\n" +
  "  var t2 = this.labels;\n" +
  "  for (this.labels = [], this.enterScope(320); this.type !== fc.braceR; ) {\n" +
  "    var s2 = this.parseStatement(null);\n" +
  "    e4.body.push(s2);\n" +
  "  }\n" +
  "  return this.next(), this.exitScope(), this.labels = t2, this.finishNode(e4, \"StaticBlock\");\n" +
  "}, jc.parseClassId = function(e4, t2) {\n" +
  "  this.type === fc.name ? (e4.id = this.parseIdent(), t2 && this.checkLValSimple(e4.id, 2, false)) : (true === t2 && this.unexpected(), e4.id = null);\n" +
  "}, jc.parseClassSuper = function(e4) {\n" +
  "  e4.superClass = this.eat(fc._extends) ? this.parseExprSubscripts(null, false) : null;\n" +
  "}, jc.enterClassBody = function() {\n" +
  "  var e4 = { declared: /* @__PURE__ */ Object.create(null), used: [] };\n" +
  "  return this.privateNameStack.push(e4), e4.declared;\n" +
  "}, jc.exitClassBody = function() {\n" +
  "  var e4 = this.privateNameStack.pop(), t2 = e4.declared, s2 = e4.used;\n" +
  "  if (this.options.checkPrivateFields)\n" +
  "    for (var i2 = this.privateNameStack.length, n2 = 0 === i2 ? null : this.privateNameStack[i2 - 1], r2 = 0; r2 < s2.length; ++r2) {\n" +
  "      var o2 = s2[r2];\n" +
  "      kc(t2, o2.name) || (n2 ? n2.used.push(o2) : this.raiseRecoverable(o2.start, \"Private field '#\" + o2.name + \"' must be declared in an enclosing class\"));\n" +
  "    }\n" +
  "}, jc.parseExportAllDeclaration = function(e4, t2) {\n" +
  "  return this.options.ecmaVersion >= 11 && (this.eatContextual(\"as\") ? (e4.exported = this.parseModuleExportName(), this.checkExport(t2, e4.exported, this.lastTokStart)) : e4.exported = null), this.expectContextual(\"from\"), this.type !== fc.string && this.unexpected(), e4.source = this.parseExprAtom(), this.semicolon(), this.finishNode(e4, \"ExportAllDeclaration\");\n" +
  "}, jc.parseExport = function(e4, t2) {\n" +
  "  if (this.next(), this.eat(fc.star))\n" +
  "    return this.parseExportAllDeclaration(e4, t2);\n" +
  "  if (this.eat(fc._default))\n" +
  "    return this.checkExport(t2, \"default\", this.lastTokStart), e4.declaration = this.parseExportDefaultDeclaration(), this.finishNode(e4, \"ExportDefaultDeclaration\");\n" +
  "  if (this.shouldParseExportStatement())\n" +
  "    e4.declaration = this.parseExportDeclaration(e4), \"VariableDeclaration\" === e4.declaration.type ? this.checkVariableExport(t2, e4.declaration.declarations) : this.checkExport(t2, e4.declaration.id, e4.declaration.id.start), e4.specifiers = [], e4.source = null;\n" +
  "  else {\n" +
  "    if (e4.declaration = null, e4.specifiers = this.parseExportSpecifiers(t2), this.eatContextual(\"from\"))\n" +
  "      this.type !== fc.string && this.unexpected(), e4.source = this.parseExprAtom();\n" +
  "    else {\n" +
  "      for (var s2 = 0, i2 = e4.specifiers; s2 < i2.length; s2 += 1) {\n" +
  "        var n2 = i2[s2];\n" +
  "        this.checkUnreserved(n2.local), this.checkLocalExport(n2.local), \"Literal\" === n2.local.type && this.raise(n2.local.start, \"A string literal cannot be used as an exported binding without `from`.\");\n" +
  "      }\n" +
  "      e4.source = null;\n" +
  "    }\n" +
  "    this.semicolon();\n" +
  "  }\n" +
  "  return this.finishNode(e4, \"ExportNamedDeclaration\");\n" +
  "}, jc.parseExportDeclaration = function(e4) {\n" +
  "  return this.parseStatement(null);\n" +
  "}, jc.parseExportDefaultDeclaration = function() {\n" +
  "  var e4;\n" +
  "  if (this.type === fc._function || (e4 = this.isAsyncFunction())) {\n" +
  "    var t2 = this.startNode();\n" +
  "    return this.next(), e4 && this.next(), this.parseFunction(t2, 4 | qc, false, e4);\n" +
  "  }\n" +
  "  if (this.type === fc._class) {\n" +
  "    var s2 = this.startNode();\n" +
  "    return this.parseClass(s2, \"nullableID\");\n" +
  "  }\n" +
  "  var i2 = this.parseMaybeAssign();\n" +
  "  return this.semicolon(), i2;\n" +
  "}, jc.checkExport = function(e4, t2, s2) {\n" +
  "  e4 && (\"string\" != typeof t2 && (t2 = \"Identifier\" === t2.type ? t2.name : t2.value), kc(e4, t2) && this.raiseRecoverable(s2, \"Duplicate export '\" + t2 + \"'\"), e4[t2] = true);\n" +
  "}, jc.checkPatternExport = function(e4, t2) {\n" +
  "  var s2 = t2.type;\n" +
  "  if (\"Identifier\" === s2)\n" +
  "    this.checkExport(e4, t2, t2.start);\n" +
  "  else if (\"ObjectPattern\" === s2)\n" +
  "    for (var i2 = 0, n2 = t2.properties; i2 < n2.length; i2 += 1) {\n" +
  "      var r2 = n2[i2];\n" +
  "      this.checkPatternExport(e4, r2);\n" +
  "    }\n" +
  "  else if (\"ArrayPattern\" === s2)\n" +
  "    for (var o2 = 0, a2 = t2.elements; o2 < a2.length; o2 += 1) {\n" +
  "      var l2 = a2[o2];\n" +
  "      l2 && this.checkPatternExport(e4, l2);\n" +
  "    }\n" +
  "  else\n" +
  "    \"Property\" === s2 ? this.checkPatternExport(e4, t2.value) : \"AssignmentPattern\" === s2 ? this.checkPatternExport(e4, t2.left) : \"RestElement\" === s2 ? this.checkPatternExport(e4, t2.argument) : \"ParenthesizedExpression\" === s2 && this.checkPatternExport(e4, t2.expression);\n" +
  "}, jc.checkVariableExport = function(e4, t2) {\n" +
  "  if (e4)\n" +
  "    for (var s2 = 0, i2 = t2; s2 < i2.length; s2 += 1) {\n" +
  "      var n2 = i2[s2];\n" +
  "      this.checkPatternExport(e4, n2.id);\n" +
  "    }\n" +
  "}, jc.shouldParseExportStatement = function() {\n" +
  "  return \"var\" === this.type.keyword || \"const\" === this.type.keyword || \"class\" === this.type.keyword || \"function\" === this.type.keyword || this.isLet() || this.isAsyncFunction();\n" +
  "}, jc.parseExportSpecifier = function(e4) {\n" +
  "  var t2 = this.startNode();\n" +
  "  return t2.local = this.parseModuleExportName(), t2.exported = this.eatContextual(\"as\") ? this.parseModuleExportName() : t2.local, this.checkExport(e4, t2.exported, t2.exported.start), this.finishNode(t2, \"ExportSpecifier\");\n" +
  "}, jc.parseExportSpecifiers = function(e4) {\n" +
  "  var t2 = [], s2 = true;\n" +
  "  for (this.expect(fc.braceL); !this.eat(fc.braceR); ) {\n" +
  "    if (s2)\n" +
  "      s2 = false;\n" +
  "    else if (this.expect(fc.comma), this.afterTrailingComma(fc.braceR))\n" +
  "      break;\n" +
  "    t2.push(this.parseExportSpecifier(e4));\n" +
  "  }\n" +
  "  return t2;\n" +
  "}, jc.parseImport = function(e4) {\n" +
  "  return this.next(), this.type === fc.string ? (e4.specifiers = Wc, e4.source = this.parseExprAtom()) : (e4.specifiers = this.parseImportSpecifiers(), this.expectContextual(\"from\"), e4.source = this.type === fc.string ? this.parseExprAtom() : this.unexpected()), this.semicolon(), this.finishNode(e4, \"ImportDeclaration\");\n" +
  "}, jc.parseImportSpecifier = function() {\n" +
  "  var e4 = this.startNode();\n" +
  "  return e4.imported = this.parseModuleExportName(), this.eatContextual(\"as\") ? e4.local = this.parseIdent() : (this.checkUnreserved(e4.imported), e4.local = e4.imported), this.checkLValSimple(e4.local, 2), this.finishNode(e4, \"ImportSpecifier\");\n" +
  "}, jc.parseImportDefaultSpecifier = function() {\n" +
  "  var e4 = this.startNode();\n" +
  "  return e4.local = this.parseIdent(), this.checkLValSimple(e4.local, 2), this.finishNode(e4, \"ImportDefaultSpecifier\");\n" +
  "}, jc.parseImportNamespaceSpecifier = function() {\n" +
  "  var e4 = this.startNode();\n" +
  "  return this.next(), this.expectContextual(\"as\"), e4.local = this.parseIdent(), this.checkLValSimple(e4.local, 2), this.finishNode(e4, \"ImportNamespaceSpecifier\");\n" +
  "}, jc.parseImportSpecifiers = function() {\n" +
  "  var e4 = [], t2 = true;\n" +
  "  if (this.type === fc.name && (e4.push(this.parseImportDefaultSpecifier()), !this.eat(fc.comma)))\n" +
  "    return e4;\n" +
  "  if (this.type === fc.star)\n" +
  "    return e4.push(this.parseImportNamespaceSpecifier()), e4;\n" +
  "  for (this.expect(fc.braceL); !this.eat(fc.braceR); ) {\n" +
  "    if (t2)\n" +
  "      t2 = false;\n" +
  "    else if (this.expect(fc.comma), this.afterTrailingComma(fc.braceR))\n" +
  "      break;\n" +
  "    e4.push(this.parseImportSpecifier());\n" +
  "  }\n" +
  "  return e4;\n" +
  "}, jc.parseModuleExportName = function() {\n" +
  "  if (this.options.ecmaVersion >= 13 && this.type === fc.string) {\n" +
  "    var e4 = this.parseLiteral(this.value);\n" +
  "    return Cc.test(e4.value) && this.raise(e4.start, \"An export name cannot include a lone surrogate.\"), e4;\n" +
  "  }\n" +
  "  return this.parseIdent(true);\n" +
  "}, jc.adaptDirectivePrologue = function(e4) {\n" +
  "  for (var t2 = 0; t2 < e4.length && this.isDirectiveCandidate(e4[t2]); ++t2)\n" +
  "    e4[t2].directive = e4[t2].expression.raw.slice(1, -1);\n" +
  "}, jc.isDirectiveCandidate = function(e4) {\n" +
  "  return this.options.ecmaVersion >= 5 && \"ExpressionStatement\" === e4.type && \"Literal\" === e4.expression.type && \"string\" == typeof e4.expression.value && ('\"' === this.input[e4.start] || \"'\" === this.input[e4.start]);\n" +
  "};\n" +
  "var Xc = Tc.prototype;\n" +
  "Xc.toAssignable = function(e4, t2, s2) {\n" +
  "  if (this.options.ecmaVersion >= 6 && e4)\n" +
  "    switch (e4.type) {\n" +
  "      case \"Identifier\":\n" +
  "        this.inAsync && \"await\" === e4.name && this.raise(e4.start, \"Cannot use 'await' as identifier inside an async function\");\n" +
  "        break;\n" +
  "      case \"ObjectPattern\":\n" +
  "      case \"ArrayPattern\":\n" +
  "      case \"AssignmentPattern\":\n" +
  "      case \"RestElement\":\n" +
  "        break;\n" +
  "      case \"ObjectExpression\":\n" +
  "        e4.type = \"ObjectPattern\", s2 && this.checkPatternErrors(s2, true);\n" +
  "        for (var i2 = 0, n2 = e4.properties; i2 < n2.length; i2 += 1) {\n" +
  "          var r2 = n2[i2];\n" +
  "          this.toAssignable(r2, t2), \"RestElement\" !== r2.type || \"ArrayPattern\" !== r2.argument.type && \"ObjectPattern\" !== r2.argument.type || this.raise(r2.argument.start, \"Unexpected token\");\n" +
  "        }\n" +
  "        break;\n" +
  "      case \"Property\":\n" +
  "        \"init\" !== e4.kind && this.raise(e4.key.start, \"Object pattern can't contain getter or setter\"), this.toAssignable(e4.value, t2);\n" +
  "        break;\n" +
  "      case \"ArrayExpression\":\n" +
  "        e4.type = \"ArrayPattern\", s2 && this.checkPatternErrors(s2, true), this.toAssignableList(e4.elements, t2);\n" +
  "        break;\n" +
  "      case \"SpreadElement\":\n" +
  "        e4.type = \"RestElement\", this.toAssignable(e4.argument, t2), \"AssignmentPattern\" === e4.argument.type && this.raise(e4.argument.start, \"Rest elements cannot have a default value\");\n" +
  "        break;\n" +
  "      case \"AssignmentExpression\":\n" +
  "        \"=\" !== e4.operator && this.raise(e4.left.end, \"Only '=' operator can be used for specifying default value.\"), e4.type = \"AssignmentPattern\", delete e4.operator, this.toAssignable(e4.left, t2);\n" +
  "        break;\n" +
  "      case \"ParenthesizedExpression\":\n" +
  "        this.toAssignable(e4.expression, t2, s2);\n" +
  "        break;\n" +
  "      case \"ChainExpression\":\n" +
  "        this.raiseRecoverable(e4.start, \"Optional chaining cannot appear in left-hand side\");\n" +
  "        break;\n" +
  "      case \"MemberExpression\":\n" +
  "        if (!t2)\n" +
  "          break;\n" +
  "      default:\n" +
  "        this.raise(e4.start, \"Assigning to rvalue\");\n" +
  "    }\n" +
  "  else\n" +
  "    s2 && this.checkPatternErrors(s2, true);\n" +
  "  return e4;\n" +
  "}, Xc.toAssignableList = function(e4, t2) {\n" +
  "  for (var s2 = e4.length, i2 = 0; i2 < s2; i2++) {\n" +
  "    var n2 = e4[i2];\n" +
  "    n2 && this.toAssignable(n2, t2);\n" +
  "  }\n" +
  "  if (s2) {\n" +
  "    var r2 = e4[s2 - 1];\n" +
  "    6 === this.options.ecmaVersion && t2 && r2 && \"RestElement\" === r2.type && \"Identifier\" !== r2.argument.type && this.unexpected(r2.argument.start);\n" +
  "  }\n" +
  "  return e4;\n" +
  "}, Xc.parseSpread = function(e4) {\n" +
  "  var t2 = this.startNode();\n" +
  "  return this.next(), t2.argument = this.parseMaybeAssign(false, e4), this.finishNode(t2, \"SpreadElement\");\n" +
  "}, Xc.parseRestBinding = function() {\n" +
  "  var e4 = this.startNode();\n" +
  "  return this.next(), 6 === this.options.ecmaVersion && this.type !== fc.name && this.unexpected(), e4.argument = this.parseBindingAtom(), this.finishNode(e4, \"RestElement\");\n" +
  "}, Xc.parseBindingAtom = function() {\n" +
  "  if (this.options.ecmaVersion >= 6)\n" +
  "    switch (this.type) {\n" +
  "      case fc.bracketL:\n" +
  "        var e4 = this.startNode();\n" +
  "        return this.next(), e4.elements = this.parseBindingList(fc.bracketR, true, true), this.finishNode(e4, \"ArrayPattern\");\n" +
  "      case fc.braceL:\n" +
  "        return this.parseObj(true);\n" +
  "    }\n" +
  "  return this.parseIdent();\n" +
  "}, Xc.parseBindingList = function(e4, t2, s2, i2) {\n" +
  "  for (var n2 = [], r2 = true; !this.eat(e4); )\n" +
  "    if (r2 ? r2 = false : this.expect(fc.comma), t2 && this.type === fc.comma)\n" +
  "      n2.push(null);\n" +
  "    else {\n" +
  "      if (s2 && this.afterTrailingComma(e4))\n" +
  "        break;\n" +
  "      if (this.type === fc.ellipsis) {\n" +
  "        var o2 = this.parseRestBinding();\n" +
  "        this.parseBindingListItem(o2), n2.push(o2), this.type === fc.comma && this.raiseRecoverable(this.start, \"Comma is not permitted after the rest element\"), this.expect(e4);\n" +
  "        break;\n" +
  "      }\n" +
  "      n2.push(this.parseAssignableListItem(i2));\n" +
  "    }\n" +
  "  return n2;\n" +
  "}, Xc.parseAssignableListItem = function(e4) {\n" +
  "  var t2 = this.parseMaybeDefault(this.start, this.startLoc);\n" +
  "  return this.parseBindingListItem(t2), t2;\n" +
  "}, Xc.parseBindingListItem = function(e4) {\n" +
  "  return e4;\n" +
  "}, Xc.parseMaybeDefault = function(e4, t2, s2) {\n" +
  "  if (s2 = s2 || this.parseBindingAtom(), this.options.ecmaVersion < 6 || !this.eat(fc.eq))\n" +
  "    return s2;\n" +
  "  var i2 = this.startNodeAt(e4, t2);\n" +
  "  return i2.left = s2, i2.right = this.parseMaybeAssign(), this.finishNode(i2, \"AssignmentPattern\");\n" +
  "}, Xc.checkLValSimple = function(e4, t2, s2) {\n" +
  "  void 0 === t2 && (t2 = 0);\n" +
  "  var i2 = 0 !== t2;\n" +
  "  switch (e4.type) {\n" +
  "    case \"Identifier\":\n" +
  "      this.strict && this.reservedWordsStrictBind.test(e4.name) && this.raiseRecoverable(e4.start, (i2 ? \"Binding \" : \"Assigning to \") + e4.name + \" in strict mode\"), i2 && (2 === t2 && \"let\" === e4.name && this.raiseRecoverable(e4.start, \"let is disallowed as a lexically bound name\"), s2 && (kc(s2, e4.name) && this.raiseRecoverable(e4.start, \"Argument name clash\"), s2[e4.name] = true), 5 !== t2 && this.declareName(e4.name, t2, e4.start));\n" +
  "      break;\n" +
  "    case \"ChainExpression\":\n" +
  "      this.raiseRecoverable(e4.start, \"Optional chaining cannot appear in left-hand side\");\n" +
  "      break;\n" +
  "    case \"MemberExpression\":\n" +
  "      i2 && this.raiseRecoverable(e4.start, \"Binding member expression\");\n" +
  "      break;\n" +
  "    case \"ParenthesizedExpression\":\n" +
  "      return i2 && this.raiseRecoverable(e4.start, \"Binding parenthesized expression\"), this.checkLValSimple(e4.expression, t2, s2);\n" +
  "    default:\n" +
  "      this.raise(e4.start, (i2 ? \"Binding\" : \"Assigning to\") + \" rvalue\");\n" +
  "  }\n" +
  "}, Xc.checkLValPattern = function(e4, t2, s2) {\n" +
  "  switch (void 0 === t2 && (t2 = 0), e4.type) {\n" +
  "    case \"ObjectPattern\":\n" +
  "      for (var i2 = 0, n2 = e4.properties; i2 < n2.length; i2 += 1) {\n" +
  "        var r2 = n2[i2];\n" +
  "        this.checkLValInnerPattern(r2, t2, s2);\n" +
  "      }\n" +
  "      break;\n" +
  "    case \"ArrayPattern\":\n" +
  "      for (var o2 = 0, a2 = e4.elements; o2 < a2.length; o2 += 1) {\n" +
  "        var l2 = a2[o2];\n" +
  "        l2 && this.checkLValInnerPattern(l2, t2, s2);\n" +
  "      }\n" +
  "      break;\n" +
  "    default:\n" +
  "      this.checkLValSimple(e4, t2, s2);\n" +
  "  }\n" +
  "}, Xc.checkLValInnerPattern = function(e4, t2, s2) {\n" +
  "  switch (void 0 === t2 && (t2 = 0), e4.type) {\n" +
  "    case \"Property\":\n" +
  "      this.checkLValInnerPattern(e4.value, t2, s2);\n" +
  "      break;\n" +
  "    case \"AssignmentPattern\":\n" +
  "      this.checkLValPattern(e4.left, t2, s2);\n" +
  "      break;\n" +
  "    case \"RestElement\":\n" +
  "      this.checkLValPattern(e4.argument, t2, s2);\n" +
  "      break;\n" +
  "    default:\n" +
  "      this.checkLValPattern(e4, t2, s2);\n" +
  "  }\n" +
  "};\n" +
  "var Qc = function(e4, t2, s2, i2, n2) {\n" +
  "  this.token = e4, this.isExpr = !!t2, this.preserveSpace = !!s2, this.override = i2, this.generator = !!n2;\n" +
  "}, Zc = { b_stat: new Qc(\"{\", false), b_expr: new Qc(\"{\", true), b_tmpl: new Qc(\"\u{24}{\", false), p_stat: new Qc(\"(\", false), p_expr: new Qc(\"(\", true), q_tmpl: new Qc(\"`\", true, true, function(e4) {\n" +
  "  return e4.tryReadTemplateToken();\n" +
  "}), f_stat: new Qc(\"function\", false), f_expr: new Qc(\"function\", true), f_expr_gen: new Qc(\"function\", true, false, null, true), f_gen: new Qc(\"function\", false, false, null, true) }, Jc = Tc.prototype;\n" +
  "Jc.initialContext = function() {\n" +
  "  return [Zc.b_stat];\n" +
  "}, Jc.curContext = function() {\n" +
  "  return this.context[this.context.length - 1];\n" +
  "}, Jc.braceIsBlock = function(e4) {\n" +
  "  var t2 = this.curContext();\n" +
  "  return t2 === Zc.f_expr || t2 === Zc.f_stat || (e4 !== fc.colon || t2 !== Zc.b_stat && t2 !== Zc.b_expr ? e4 === fc._return || e4 === fc.name && this.exprAllowed ? mc.test(this.input.slice(this.lastTokEnd, this.start)) : e4 === fc._else || e4 === fc.semi || e4 === fc.eof || e4 === fc.parenR || e4 === fc.arrow || (e4 === fc.braceL ? t2 === Zc.b_stat : e4 !== fc._var && e4 !== fc._const && e4 !== fc.name && !this.exprAllowed) : !t2.isExpr);\n" +
  "}, Jc.inGeneratorContext = function() {\n" +
  "  for (var e4 = this.context.length - 1; e4 >= 1; e4--) {\n" +
  "    var t2 = this.context[e4];\n" +
  "    if (\"function\" === t2.token)\n" +
  "      return t2.generator;\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Jc.updateContext = function(e4) {\n" +
  "  var t2, s2 = this.type;\n" +
  "  s2.keyword && e4 === fc.dot ? this.exprAllowed = false : (t2 = s2.updateContext) ? t2.call(this, e4) : this.exprAllowed = s2.beforeExpr;\n" +
  "}, Jc.overrideContext = function(e4) {\n" +
  "  this.curContext() !== e4 && (this.context[this.context.length - 1] = e4);\n" +
  "}, fc.parenR.updateContext = fc.braceR.updateContext = function() {\n" +
  "  if (1 !== this.context.length) {\n" +
  "    var e4 = this.context.pop();\n" +
  "    e4 === Zc.b_stat && \"function\" === this.curContext().token && (e4 = this.context.pop()), this.exprAllowed = !e4.isExpr;\n" +
  "  } else\n" +
  "    this.exprAllowed = true;\n" +
  "}, fc.braceL.updateContext = function(e4) {\n" +
  "  this.context.push(this.braceIsBlock(e4) ? Zc.b_stat : Zc.b_expr), this.exprAllowed = true;\n" +
  "}, fc.dollarBraceL.updateContext = function() {\n" +
  "  this.context.push(Zc.b_tmpl), this.exprAllowed = true;\n" +
  "}, fc.parenL.updateContext = function(e4) {\n" +
  "  var t2 = e4 === fc._if || e4 === fc._for || e4 === fc._with || e4 === fc._while;\n" +
  "  this.context.push(t2 ? Zc.p_stat : Zc.p_expr), this.exprAllowed = true;\n" +
  "}, fc.incDec.updateContext = function() {\n" +
  "}, fc._function.updateContext = fc._class.updateContext = function(e4) {\n" +
  "  !e4.beforeExpr || e4 === fc._else || e4 === fc.semi && this.curContext() !== Zc.p_stat || e4 === fc._return && mc.test(this.input.slice(this.lastTokEnd, this.start)) || (e4 === fc.colon || e4 === fc.braceL) && this.curContext() === Zc.b_stat ? this.context.push(Zc.f_stat) : this.context.push(Zc.f_expr), this.exprAllowed = false;\n" +
  "}, fc.backQuote.updateContext = function() {\n" +
  "  this.curContext() === Zc.q_tmpl ? this.context.pop() : this.context.push(Zc.q_tmpl), this.exprAllowed = false;\n" +
  "}, fc.star.updateContext = function(e4) {\n" +
  "  if (e4 === fc._function) {\n" +
  "    var t2 = this.context.length - 1;\n" +
  "    this.context[t2] === Zc.f_expr ? this.context[t2] = Zc.f_expr_gen : this.context[t2] = Zc.f_gen;\n" +
  "  }\n" +
  "  this.exprAllowed = true;\n" +
  "}, fc.name.updateContext = function(e4) {\n" +
  "  var t2 = false;\n" +
  "  this.options.ecmaVersion >= 6 && e4 !== fc.dot && (\"of\" === this.value && !this.exprAllowed || \"yield\" === this.value && this.inGeneratorContext()) && (t2 = true), this.exprAllowed = t2;\n" +
  "};\n" +
  "var eh = Tc.prototype;\n" +
  "function th(e4) {\n" +
  "  return \"MemberExpression\" === e4.type && \"PrivateIdentifier\" === e4.property.type || \"ChainExpression\" === e4.type && th(e4.expression);\n" +
  "}\n" +
  "eh.checkPropClash = function(e4, t2, s2) {\n" +
  "  if (!(this.options.ecmaVersion >= 9 && \"SpreadElement\" === e4.type || this.options.ecmaVersion >= 6 && (e4.computed || e4.method || e4.shorthand))) {\n" +
  "    var i2, n2 = e4.key;\n" +
  "    switch (n2.type) {\n" +
  "      case \"Identifier\":\n" +
  "        i2 = n2.name;\n" +
  "        break;\n" +
  "      case \"Literal\":\n" +
  "        i2 = String(n2.value);\n" +
  "        break;\n" +
  "      default:\n" +
  "        return;\n" +
  "    }\n" +
  "    var r2 = e4.kind;\n" +
  "    if (this.options.ecmaVersion >= 6)\n" +
  "      \"__proto__\" === i2 && \"init\" === r2 && (t2.proto && (s2 ? s2.doubleProto < 0 && (s2.doubleProto = n2.start) : this.raiseRecoverable(n2.start, \"Redefinition of __proto__ property\")), t2.proto = true);\n" +
  "    else {\n" +
  "      var o2 = t2[i2 = \"\u{24}\" + i2];\n" +
  "      if (o2)\n" +
  "        (\"init\" === r2 ? this.strict && o2.init || o2.get || o2.set : o2.init || o2[r2]) && this.raiseRecoverable(n2.start, \"Redefinition of property\");\n" +
  "      else\n" +
  "        o2 = t2[i2] = { init: false, get: false, set: false };\n" +
  "      o2[r2] = true;\n" +
  "    }\n" +
  "  }\n" +
  "}, eh.parseExpression = function(e4, t2) {\n" +
  "  var s2 = this.start, i2 = this.startLoc, n2 = this.parseMaybeAssign(e4, t2);\n" +
  "  if (this.type === fc.comma) {\n" +
  "    var r2 = this.startNodeAt(s2, i2);\n" +
  "    for (r2.expressions = [n2]; this.eat(fc.comma); )\n" +
  "      r2.expressions.push(this.parseMaybeAssign(e4, t2));\n" +
  "    return this.finishNode(r2, \"SequenceExpression\");\n" +
  "  }\n" +
  "  return n2;\n" +
  "}, eh.parseMaybeAssign = function(e4, t2, s2) {\n" +
  "  if (this.isContextual(\"yield\")) {\n" +
  "    if (this.inGenerator)\n" +
  "      return this.parseYield(e4);\n" +
  "    this.exprAllowed = false;\n" +
  "  }\n" +
  "  var i2 = false, n2 = -1, r2 = -1, o2 = -1;\n" +
  "  t2 ? (n2 = t2.parenthesizedAssign, r2 = t2.trailingComma, o2 = t2.doubleProto, t2.parenthesizedAssign = t2.trailingComma = -1) : (t2 = new Fc(), i2 = true);\n" +
  "  var a2 = this.start, l2 = this.startLoc;\n" +
  "  this.type !== fc.parenL && this.type !== fc.name || (this.potentialArrowAt = this.start, this.potentialArrowInForAwait = \"await\" === e4);\n" +
  "  var c2 = this.parseMaybeConditional(e4, t2);\n" +
  "  if (s2 && (c2 = s2.call(this, c2, a2, l2)), this.type.isAssign) {\n" +
  "    var h2 = this.startNodeAt(a2, l2);\n" +
  "    return h2.operator = this.value, this.type === fc.eq && (c2 = this.toAssignable(c2, false, t2)), i2 || (t2.parenthesizedAssign = t2.trailingComma = t2.doubleProto = -1), t2.shorthandAssign >= c2.start && (t2.shorthandAssign = -1), this.type === fc.eq ? this.checkLValPattern(c2) : this.checkLValSimple(c2), h2.left = c2, this.next(), h2.right = this.parseMaybeAssign(e4), o2 > -1 && (t2.doubleProto = o2), this.finishNode(h2, \"AssignmentExpression\");\n" +
  "  }\n" +
  "  return i2 && this.checkExpressionErrors(t2, true), n2 > -1 && (t2.parenthesizedAssign = n2), r2 > -1 && (t2.trailingComma = r2), c2;\n" +
  "}, eh.parseMaybeConditional = function(e4, t2) {\n" +
  "  var s2 = this.start, i2 = this.startLoc, n2 = this.parseExprOps(e4, t2);\n" +
  "  if (this.checkExpressionErrors(t2))\n" +
  "    return n2;\n" +
  "  if (this.eat(fc.question)) {\n" +
  "    var r2 = this.startNodeAt(s2, i2);\n" +
  "    return r2.test = n2, r2.consequent = this.parseMaybeAssign(), this.expect(fc.colon), r2.alternate = this.parseMaybeAssign(e4), this.finishNode(r2, \"ConditionalExpression\");\n" +
  "  }\n" +
  "  return n2;\n" +
  "}, eh.parseExprOps = function(e4, t2) {\n" +
  "  var s2 = this.start, i2 = this.startLoc, n2 = this.parseMaybeUnary(t2, false, false, e4);\n" +
  "  return this.checkExpressionErrors(t2) || n2.start === s2 && \"ArrowFunctionExpression\" === n2.type ? n2 : this.parseExprOp(n2, s2, i2, -1, e4);\n" +
  "}, eh.parseExprOp = function(e4, t2, s2, i2, n2) {\n" +
  "  var r2 = this.type.binop;\n" +
  "  if (null != r2 && (!n2 || this.type !== fc._in) && r2 > i2) {\n" +
  "    var o2 = this.type === fc.logicalOR || this.type === fc.logicalAND, a2 = this.type === fc.coalesce;\n" +
  "    a2 && (r2 = fc.logicalAND.binop);\n" +
  "    var l2 = this.value;\n" +
  "    this.next();\n" +
  "    var c2 = this.start, h2 = this.startLoc, u2 = this.parseExprOp(this.parseMaybeUnary(null, false, false, n2), c2, h2, r2, n2), d2 = this.buildBinary(t2, s2, e4, u2, l2, o2 || a2);\n" +
  "    return (o2 && this.type === fc.coalesce || a2 && (this.type === fc.logicalOR || this.type === fc.logicalAND)) && this.raiseRecoverable(this.start, \"Logical expressions and coalesce expressions cannot be mixed. Wrap either by parentheses\"), this.parseExprOp(d2, t2, s2, i2, n2);\n" +
  "  }\n" +
  "  return e4;\n" +
  "}, eh.buildBinary = function(e4, t2, s2, i2, n2, r2) {\n" +
  "  \"PrivateIdentifier\" === i2.type && this.raise(i2.start, \"Private identifier can only be left side of binary expression\");\n" +
  "  var o2 = this.startNodeAt(e4, t2);\n" +
  "  return o2.left = s2, o2.operator = n2, o2.right = i2, this.finishNode(o2, r2 ? \"LogicalExpression\" : \"BinaryExpression\");\n" +
  "}, eh.parseMaybeUnary = function(e4, t2, s2, i2) {\n" +
  "  var n2, r2 = this.start, o2 = this.startLoc;\n" +
  "  if (this.isContextual(\"await\") && this.canAwait)\n" +
  "    n2 = this.parseAwait(i2), t2 = true;\n" +
  "  else if (this.type.prefix) {\n" +
  "    var a2 = this.startNode(), l2 = this.type === fc.incDec;\n" +
  "    a2.operator = this.value, a2.prefix = true, this.next(), a2.argument = this.parseMaybeUnary(null, true, l2, i2), this.checkExpressionErrors(e4, true), l2 ? this.checkLValSimple(a2.argument) : this.strict && \"delete\" === a2.operator && \"Identifier\" === a2.argument.type ? this.raiseRecoverable(a2.start, \"Deleting local variable in strict mode\") : \"delete\" === a2.operator && th(a2.argument) ? this.raiseRecoverable(a2.start, \"Private fields can not be deleted\") : t2 = true, n2 = this.finishNode(a2, l2 ? \"UpdateExpression\" : \"UnaryExpression\");\n" +
  "  } else if (t2 || this.type !== fc.privateId) {\n" +
  "    if (n2 = this.parseExprSubscripts(e4, i2), this.checkExpressionErrors(e4))\n" +
  "      return n2;\n" +
  "    for (; this.type.postfix && !this.canInsertSemicolon(); ) {\n" +
  "      var c2 = this.startNodeAt(r2, o2);\n" +
  "      c2.operator = this.value, c2.prefix = false, c2.argument = n2, this.checkLValSimple(n2), this.next(), n2 = this.finishNode(c2, \"UpdateExpression\");\n" +
  "    }\n" +
  "  } else\n" +
  "    (i2 || 0 === this.privateNameStack.length) && this.options.checkPrivateFields && this.unexpected(), n2 = this.parsePrivateIdent(), this.type !== fc._in && this.unexpected();\n" +
  "  return s2 || !this.eat(fc.starstar) ? n2 : t2 ? void this.unexpected(this.lastTokStart) : this.buildBinary(r2, o2, n2, this.parseMaybeUnary(null, false, false, i2), \"**\", false);\n" +
  "}, eh.parseExprSubscripts = function(e4, t2) {\n" +
  "  var s2 = this.start, i2 = this.startLoc, n2 = this.parseExprAtom(e4, t2);\n" +
  "  if (\"ArrowFunctionExpression\" === n2.type && \")\" !== this.input.slice(this.lastTokStart, this.lastTokEnd))\n" +
  "    return n2;\n" +
  "  var r2 = this.parseSubscripts(n2, s2, i2, false, t2);\n" +
  "  return e4 && \"MemberExpression\" === r2.type && (e4.parenthesizedAssign >= r2.start && (e4.parenthesizedAssign = -1), e4.parenthesizedBind >= r2.start && (e4.parenthesizedBind = -1), e4.trailingComma >= r2.start && (e4.trailingComma = -1)), r2;\n" +
  "}, eh.parseSubscripts = function(e4, t2, s2, i2, n2) {\n" +
  "  for (var r2 = this.options.ecmaVersion >= 8 && \"Identifier\" === e4.type && \"async\" === e4.name && this.lastTokEnd === e4.end && !this.canInsertSemicolon() && e4.end - e4.start == 5 && this.potentialArrowAt === e4.start, o2 = false; ; ) {\n" +
  "    var a2 = this.parseSubscript(e4, t2, s2, i2, r2, o2, n2);\n" +
  "    if (a2.optional && (o2 = true), a2 === e4 || \"ArrowFunctionExpression\" === a2.type) {\n" +
  "      if (o2) {\n" +
  "        var l2 = this.startNodeAt(t2, s2);\n" +
  "        l2.expression = a2, a2 = this.finishNode(l2, \"ChainExpression\");\n" +
  "      }\n" +
  "      return a2;\n" +
  "    }\n" +
  "    e4 = a2;\n" +
  "  }\n" +
  "}, eh.shouldParseAsyncArrow = function() {\n" +
  "  return !this.canInsertSemicolon() && this.eat(fc.arrow);\n" +
  "}, eh.parseSubscriptAsyncArrow = function(e4, t2, s2, i2) {\n" +
  "  return this.parseArrowExpression(this.startNodeAt(e4, t2), s2, true, i2);\n" +
  "}, eh.parseSubscript = function(e4, t2, s2, i2, n2, r2, o2) {\n" +
  "  var a2 = this.options.ecmaVersion >= 11, l2 = a2 && this.eat(fc.questionDot);\n" +
  "  i2 && l2 && this.raise(this.lastTokStart, \"Optional chaining cannot appear in the callee of new expressions\");\n" +
  "  var c2 = this.eat(fc.bracketL);\n" +
  "  if (c2 || l2 && this.type !== fc.parenL && this.type !== fc.backQuote || this.eat(fc.dot)) {\n" +
  "    var h2 = this.startNodeAt(t2, s2);\n" +
  "    h2.object = e4, c2 ? (h2.property = this.parseExpression(), this.expect(fc.bracketR)) : this.type === fc.privateId && \"Super\" !== e4.type ? h2.property = this.parsePrivateIdent() : h2.property = this.parseIdent(\"never\" !== this.options.allowReserved), h2.computed = !!c2, a2 && (h2.optional = l2), e4 = this.finishNode(h2, \"MemberExpression\");\n" +
  "  } else if (!i2 && this.eat(fc.parenL)) {\n" +
  "    var u2 = new Fc(), d2 = this.yieldPos, p2 = this.awaitPos, f2 = this.awaitIdentPos;\n" +
  "    this.yieldPos = 0, this.awaitPos = 0, this.awaitIdentPos = 0;\n" +
  "    var m2 = this.parseExprList(fc.parenR, this.options.ecmaVersion >= 8, false, u2);\n" +
  "    if (n2 && !l2 && this.shouldParseAsyncArrow())\n" +
  "      return this.checkPatternErrors(u2, false), this.checkYieldAwaitInDefaultParams(), this.awaitIdentPos > 0 && this.raise(this.awaitIdentPos, \"Cannot use 'await' as identifier inside an async function\"), this.yieldPos = d2, this.awaitPos = p2, this.awaitIdentPos = f2, this.parseSubscriptAsyncArrow(t2, s2, m2, o2);\n" +
  "    this.checkExpressionErrors(u2, true), this.yieldPos = d2 || this.yieldPos, this.awaitPos = p2 || this.awaitPos, this.awaitIdentPos = f2 || this.awaitIdentPos;\n" +
  "    var g2 = this.startNodeAt(t2, s2);\n" +
  "    g2.callee = e4, g2.arguments = m2, a2 && (g2.optional = l2), e4 = this.finishNode(g2, \"CallExpression\");\n" +
  "  } else if (this.type === fc.backQuote) {\n" +
  "    (l2 || r2) && this.raise(this.start, \"Optional chaining cannot appear in the tag of tagged template expressions\");\n" +
  "    var y2 = this.startNodeAt(t2, s2);\n" +
  "    y2.tag = e4, y2.quasi = this.parseTemplate({ isTagged: true }), e4 = this.finishNode(y2, \"TaggedTemplateExpression\");\n" +
  "  }\n" +
  "  return e4;\n" +
  "}, eh.parseExprAtom = function(e4, t2, s2) {\n" +
  "  this.type === fc.slash && this.readRegexp();\n" +
  "  var i2, n2 = this.potentialArrowAt === this.start;\n" +
  "  switch (this.type) {\n" +
  "    case fc._super:\n" +
  "      return this.allowSuper || this.raise(this.start, \"'super' keyword outside a method\"), i2 = this.startNode(), this.next(), this.type !== fc.parenL || this.allowDirectSuper || this.raise(i2.start, \"super() call outside constructor of a subclass\"), this.type !== fc.dot && this.type !== fc.bracketL && this.type !== fc.parenL && this.unexpected(), this.finishNode(i2, \"Super\");\n" +
  "    case fc._this:\n" +
  "      return i2 = this.startNode(), this.next(), this.finishNode(i2, \"ThisExpression\");\n" +
  "    case fc.name:\n" +
  "      var r2 = this.start, o2 = this.startLoc, a2 = this.containsEsc, l2 = this.parseIdent(false);\n" +
  "      if (this.options.ecmaVersion >= 8 && !a2 && \"async\" === l2.name && !this.canInsertSemicolon() && this.eat(fc._function))\n" +
  "        return this.overrideContext(Zc.f_expr), this.parseFunction(this.startNodeAt(r2, o2), 0, false, true, t2);\n" +
  "      if (n2 && !this.canInsertSemicolon()) {\n" +
  "        if (this.eat(fc.arrow))\n" +
  "          return this.parseArrowExpression(this.startNodeAt(r2, o2), [l2], false, t2);\n" +
  "        if (this.options.ecmaVersion >= 8 && \"async\" === l2.name && this.type === fc.name && !a2 && (!this.potentialArrowInForAwait || \"of\" !== this.value || this.containsEsc))\n" +
  "          return l2 = this.parseIdent(false), !this.canInsertSemicolon() && this.eat(fc.arrow) || this.unexpected(), this.parseArrowExpression(this.startNodeAt(r2, o2), [l2], true, t2);\n" +
  "      }\n" +
  "      return l2;\n" +
  "    case fc.regexp:\n" +
  "      var c2 = this.value;\n" +
  "      return (i2 = this.parseLiteral(c2.value)).regex = { pattern: c2.pattern, flags: c2.flags }, i2;\n" +
  "    case fc.num:\n" +
  "    case fc.string:\n" +
  "      return this.parseLiteral(this.value);\n" +
  "    case fc._null:\n" +
  "    case fc._true:\n" +
  "    case fc._false:\n" +
  "      return (i2 = this.startNode()).value = this.type === fc._null ? null : this.type === fc._true, i2.raw = this.type.keyword, this.next(), this.finishNode(i2, \"Literal\");\n" +
  "    case fc.parenL:\n" +
  "      var h2 = this.start, u2 = this.parseParenAndDistinguishExpression(n2, t2);\n" +
  "      return e4 && (e4.parenthesizedAssign < 0 && !this.isSimpleAssignTarget(u2) && (e4.parenthesizedAssign = h2), e4.parenthesizedBind < 0 && (e4.parenthesizedBind = h2)), u2;\n" +
  "    case fc.bracketL:\n" +
  "      return i2 = this.startNode(), this.next(), i2.elements = this.parseExprList(fc.bracketR, true, true, e4), this.finishNode(i2, \"ArrayExpression\");\n" +
  "    case fc.braceL:\n" +
  "      return this.overrideContext(Zc.b_expr), this.parseObj(false, e4);\n" +
  "    case fc._function:\n" +
  "      return i2 = this.startNode(), this.next(), this.parseFunction(i2, 0);\n" +
  "    case fc._class:\n" +
  "      return this.parseClass(this.startNode(), false);\n" +
  "    case fc._new:\n" +
  "      return this.parseNew();\n" +
  "    case fc.backQuote:\n" +
  "      return this.parseTemplate();\n" +
  "    case fc._import:\n" +
  "      return this.options.ecmaVersion >= 11 ? this.parseExprImport(s2) : this.unexpected();\n" +
  "    default:\n" +
  "      return this.parseExprAtomDefault();\n" +
  "  }\n" +
  "}, eh.parseExprAtomDefault = function() {\n" +
  "  this.unexpected();\n" +
  "}, eh.parseExprImport = function(e4) {\n" +
  "  var t2 = this.startNode();\n" +
  "  this.containsEsc && this.raiseRecoverable(this.start, \"Escape sequence in keyword import\");\n" +
  "  var s2 = this.parseIdent(true);\n" +
  "  return this.type !== fc.parenL || e4 ? this.type === fc.dot ? (t2.meta = s2, this.parseImportMeta(t2)) : void this.unexpected() : this.parseDynamicImport(t2);\n" +
  "}, eh.parseDynamicImport = function(e4) {\n" +
  "  if (this.next(), e4.source = this.parseMaybeAssign(), !this.eat(fc.parenR)) {\n" +
  "    var t2 = this.start;\n" +
  "    this.eat(fc.comma) && this.eat(fc.parenR) ? this.raiseRecoverable(t2, \"Trailing comma is not allowed in import()\") : this.unexpected(t2);\n" +
  "  }\n" +
  "  return this.finishNode(e4, \"ImportExpression\");\n" +
  "}, eh.parseImportMeta = function(e4) {\n" +
  "  this.next();\n" +
  "  var t2 = this.containsEsc;\n" +
  "  return e4.property = this.parseIdent(true), \"meta\" !== e4.property.name && this.raiseRecoverable(e4.property.start, \"The only valid meta property for import is 'import.meta'\"), t2 && this.raiseRecoverable(e4.start, \"'import.meta' must not contain escaped characters\"), \"module\" === this.options.sourceType || this.options.allowImportExportEverywhere || this.raiseRecoverable(e4.start, \"Cannot use 'import.meta' outside a module\"), this.finishNode(e4, \"MetaProperty\");\n" +
  "}, eh.parseLiteral = function(e4) {\n" +
  "  var t2 = this.startNode();\n" +
  "  return t2.value = e4, t2.raw = this.input.slice(this.start, this.end), 110 === t2.raw.charCodeAt(t2.raw.length - 1) && (t2.bigint = t2.raw.slice(0, -1).replace(/_/g, \"\")), this.next(), this.finishNode(t2, \"Literal\");\n" +
  "}, eh.parseParenExpression = function() {\n" +
  "  this.expect(fc.parenL);\n" +
  "  var e4 = this.parseExpression();\n" +
  "  return this.expect(fc.parenR), e4;\n" +
  "}, eh.shouldParseArrow = function(e4) {\n" +
  "  return !this.canInsertSemicolon();\n" +
  "}, eh.parseParenAndDistinguishExpression = function(e4, t2) {\n" +
  "  var s2, i2 = this.start, n2 = this.startLoc, r2 = this.options.ecmaVersion >= 8;\n" +
  "  if (this.options.ecmaVersion >= 6) {\n" +
  "    this.next();\n" +
  "    var o2, a2 = this.start, l2 = this.startLoc, c2 = [], h2 = true, u2 = false, d2 = new Fc(), p2 = this.yieldPos, f2 = this.awaitPos;\n" +
  "    for (this.yieldPos = 0, this.awaitPos = 0; this.type !== fc.parenR; ) {\n" +
  "      if (h2 ? h2 = false : this.expect(fc.comma), r2 && this.afterTrailingComma(fc.parenR, true)) {\n" +
  "        u2 = true;\n" +
  "        break;\n" +
  "      }\n" +
  "      if (this.type === fc.ellipsis) {\n" +
  "        o2 = this.start, c2.push(this.parseParenItem(this.parseRestBinding())), this.type === fc.comma && this.raiseRecoverable(this.start, \"Comma is not permitted after the rest element\");\n" +
  "        break;\n" +
  "      }\n" +
  "      c2.push(this.parseMaybeAssign(false, d2, this.parseParenItem));\n" +
  "    }\n" +
  "    var m2 = this.lastTokEnd, g2 = this.lastTokEndLoc;\n" +
  "    if (this.expect(fc.parenR), e4 && this.shouldParseArrow(c2) && this.eat(fc.arrow))\n" +
  "      return this.checkPatternErrors(d2, false), this.checkYieldAwaitInDefaultParams(), this.yieldPos = p2, this.awaitPos = f2, this.parseParenArrowList(i2, n2, c2, t2);\n" +
  "    c2.length && !u2 || this.unexpected(this.lastTokStart), o2 && this.unexpected(o2), this.checkExpressionErrors(d2, true), this.yieldPos = p2 || this.yieldPos, this.awaitPos = f2 || this.awaitPos, c2.length > 1 ? ((s2 = this.startNodeAt(a2, l2)).expressions = c2, this.finishNodeAt(s2, \"SequenceExpression\", m2, g2)) : s2 = c2[0];\n" +
  "  } else\n" +
  "    s2 = this.parseParenExpression();\n" +
  "  if (this.options.preserveParens) {\n" +
  "    var y2 = this.startNodeAt(i2, n2);\n" +
  "    return y2.expression = s2, this.finishNode(y2, \"ParenthesizedExpression\");\n" +
  "  }\n" +
  "  return s2;\n" +
  "}, eh.parseParenItem = function(e4) {\n" +
  "  return e4;\n" +
  "}, eh.parseParenArrowList = function(e4, t2, s2, i2) {\n" +
  "  return this.parseArrowExpression(this.startNodeAt(e4, t2), s2, false, i2);\n" +
  "};\n" +
  "var sh = [];\n" +
  "eh.parseNew = function() {\n" +
  "  this.containsEsc && this.raiseRecoverable(this.start, \"Escape sequence in keyword new\");\n" +
  "  var e4 = this.startNode(), t2 = this.parseIdent(true);\n" +
  "  if (this.options.ecmaVersion >= 6 && this.eat(fc.dot)) {\n" +
  "    e4.meta = t2;\n" +
  "    var s2 = this.containsEsc;\n" +
  "    return e4.property = this.parseIdent(true), \"target\" !== e4.property.name && this.raiseRecoverable(e4.property.start, \"The only valid meta property for new is 'new.target'\"), s2 && this.raiseRecoverable(e4.start, \"'new.target' must not contain escaped characters\"), this.allowNewDotTarget || this.raiseRecoverable(e4.start, \"'new.target' can only be used in functions and class static block\"), this.finishNode(e4, \"MetaProperty\");\n" +
  "  }\n" +
  "  var i2 = this.start, n2 = this.startLoc;\n" +
  "  return e4.callee = this.parseSubscripts(this.parseExprAtom(null, false, true), i2, n2, true, false), this.eat(fc.parenL) ? e4.arguments = this.parseExprList(fc.parenR, this.options.ecmaVersion >= 8, false) : e4.arguments = sh, this.finishNode(e4, \"NewExpression\");\n" +
  "}, eh.parseTemplateElement = function(e4) {\n" +
  "  var t2 = e4.isTagged, s2 = this.startNode();\n" +
  "  return this.type === fc.invalidTemplate ? (t2 || this.raiseRecoverable(this.start, \"Bad escape sequence in untagged template literal\"), s2.value = { raw: this.value, cooked: null }) : s2.value = { raw: this.input.slice(this.start, this.end).replace(/\\r\\n?/g, \"\\n\"), cooked: this.value }, this.next(), s2.tail = this.type === fc.backQuote, this.finishNode(s2, \"TemplateElement\");\n" +
  "}, eh.parseTemplate = function(e4) {\n" +
  "  void 0 === e4 && (e4 = {});\n" +
  "  var t2 = e4.isTagged;\n" +
  "  void 0 === t2 && (t2 = false);\n" +
  "  var s2 = this.startNode();\n" +
  "  this.next(), s2.expressions = [];\n" +
  "  var i2 = this.parseTemplateElement({ isTagged: t2 });\n" +
  "  for (s2.quasis = [i2]; !i2.tail; )\n" +
  "    this.type === fc.eof && this.raise(this.pos, \"Unterminated template literal\"), this.expect(fc.dollarBraceL), s2.expressions.push(this.parseExpression()), this.expect(fc.braceR), s2.quasis.push(i2 = this.parseTemplateElement({ isTagged: t2 }));\n" +
  "  return this.next(), this.finishNode(s2, \"TemplateLiteral\");\n" +
  "}, eh.isAsyncProp = function(e4) {\n" +
  "  return !e4.computed && \"Identifier\" === e4.key.type && \"async\" === e4.key.name && (this.type === fc.name || this.type === fc.num || this.type === fc.string || this.type === fc.bracketL || this.type.keyword || this.options.ecmaVersion >= 9 && this.type === fc.star) && !mc.test(this.input.slice(this.lastTokEnd, this.start));\n" +
  "}, eh.parseObj = function(e4, t2) {\n" +
  "  var s2 = this.startNode(), i2 = true, n2 = {};\n" +
  "  for (s2.properties = [], this.next(); !this.eat(fc.braceR); ) {\n" +
  "    if (i2)\n" +
  "      i2 = false;\n" +
  "    else if (this.expect(fc.comma), this.options.ecmaVersion >= 5 && this.afterTrailingComma(fc.braceR))\n" +
  "      break;\n" +
  "    var r2 = this.parseProperty(e4, t2);\n" +
  "    e4 || this.checkPropClash(r2, n2, t2), s2.properties.push(r2);\n" +
  "  }\n" +
  "  return this.finishNode(s2, e4 ? \"ObjectPattern\" : \"ObjectExpression\");\n" +
  "}, eh.parseProperty = function(e4, t2) {\n" +
  "  var s2, i2, n2, r2, o2 = this.startNode();\n" +
  "  if (this.options.ecmaVersion >= 9 && this.eat(fc.ellipsis))\n" +
  "    return e4 ? (o2.argument = this.parseIdent(false), this.type === fc.comma && this.raiseRecoverable(this.start, \"Comma is not permitted after the rest element\"), this.finishNode(o2, \"RestElement\")) : (o2.argument = this.parseMaybeAssign(false, t2), this.type === fc.comma && t2 && t2.trailingComma < 0 && (t2.trailingComma = this.start), this.finishNode(o2, \"SpreadElement\"));\n" +
  "  this.options.ecmaVersion >= 6 && (o2.method = false, o2.shorthand = false, (e4 || t2) && (n2 = this.start, r2 = this.startLoc), e4 || (s2 = this.eat(fc.star)));\n" +
  "  var a2 = this.containsEsc;\n" +
  "  return this.parsePropertyName(o2), !e4 && !a2 && this.options.ecmaVersion >= 8 && !s2 && this.isAsyncProp(o2) ? (i2 = true, s2 = this.options.ecmaVersion >= 9 && this.eat(fc.star), this.parsePropertyName(o2)) : i2 = false, this.parsePropertyValue(o2, e4, s2, i2, n2, r2, t2, a2), this.finishNode(o2, \"Property\");\n" +
  "}, eh.parseGetterSetter = function(e4) {\n" +
  "  e4.kind = e4.key.name, this.parsePropertyName(e4), e4.value = this.parseMethod(false);\n" +
  "  var t2 = \"get\" === e4.kind ? 0 : 1;\n" +
  "  if (e4.value.params.length !== t2) {\n" +
  "    var s2 = e4.value.start;\n" +
  "    \"get\" === e4.kind ? this.raiseRecoverable(s2, \"getter should have no params\") : this.raiseRecoverable(s2, \"setter should have exactly one param\");\n" +
  "  } else\n" +
  "    \"set\" === e4.kind && \"RestElement\" === e4.value.params[0].type && this.raiseRecoverable(e4.value.params[0].start, \"Setter cannot use rest params\");\n" +
  "}, eh.parsePropertyValue = function(e4, t2, s2, i2, n2, r2, o2, a2) {\n" +
  "  (s2 || i2) && this.type === fc.colon && this.unexpected(), this.eat(fc.colon) ? (e4.value = t2 ? this.parseMaybeDefault(this.start, this.startLoc) : this.parseMaybeAssign(false, o2), e4.kind = \"init\") : this.options.ecmaVersion >= 6 && this.type === fc.parenL ? (t2 && this.unexpected(), e4.kind = \"init\", e4.method = true, e4.value = this.parseMethod(s2, i2)) : t2 || a2 || !(this.options.ecmaVersion >= 5) || e4.computed || \"Identifier\" !== e4.key.type || \"get\" !== e4.key.name && \"set\" !== e4.key.name || this.type === fc.comma || this.type === fc.braceR || this.type === fc.eq ? this.options.ecmaVersion >= 6 && !e4.computed && \"Identifier\" === e4.key.type ? ((s2 || i2) && this.unexpected(), this.checkUnreserved(e4.key), \"await\" !== e4.key.name || this.awaitIdentPos || (this.awaitIdentPos = n2), e4.kind = \"init\", t2 ? e4.value = this.parseMaybeDefault(n2, r2, this.copyNode(e4.key)) : this.type === fc.eq && o2 ? (o2.shorthandAssign < 0 && (o2.shorthandAssign = this.start), e4.value = this.parseMaybeDefault(n2, r2, this.copyNode(e4.key))) : e4.value = this.copyNode(e4.key), e4.shorthand = true) : this.unexpected() : ((s2 || i2) && this.unexpected(), this.parseGetterSetter(e4));\n" +
  "}, eh.parsePropertyName = function(e4) {\n" +
  "  if (this.options.ecmaVersion >= 6) {\n" +
  "    if (this.eat(fc.bracketL))\n" +
  "      return e4.computed = true, e4.key = this.parseMaybeAssign(), this.expect(fc.bracketR), e4.key;\n" +
  "    e4.computed = false;\n" +
  "  }\n" +
  "  return e4.key = this.type === fc.num || this.type === fc.string ? this.parseExprAtom() : this.parseIdent(\"never\" !== this.options.allowReserved);\n" +
  "}, eh.initFunction = function(e4) {\n" +
  "  e4.id = null, this.options.ecmaVersion >= 6 && (e4.generator = e4.expression = false), this.options.ecmaVersion >= 8 && (e4.async = false);\n" +
  "}, eh.parseMethod = function(e4, t2, s2) {\n" +
  "  var i2 = this.startNode(), n2 = this.yieldPos, r2 = this.awaitPos, o2 = this.awaitIdentPos;\n" +
  "  return this.initFunction(i2), this.options.ecmaVersion >= 6 && (i2.generator = e4), this.options.ecmaVersion >= 8 && (i2.async = !!t2), this.yieldPos = 0, this.awaitPos = 0, this.awaitIdentPos = 0, this.enterScope(64 | Lc(t2, i2.generator) | (s2 ? 128 : 0)), this.expect(fc.parenL), i2.params = this.parseBindingList(fc.parenR, false, this.options.ecmaVersion >= 8), this.checkYieldAwaitInDefaultParams(), this.parseFunctionBody(i2, false, true, false), this.yieldPos = n2, this.awaitPos = r2, this.awaitIdentPos = o2, this.finishNode(i2, \"FunctionExpression\");\n" +
  "}, eh.parseArrowExpression = function(e4, t2, s2, i2) {\n" +
  "  var n2 = this.yieldPos, r2 = this.awaitPos, o2 = this.awaitIdentPos;\n" +
  "  return this.enterScope(16 | Lc(s2, false)), this.initFunction(e4), this.options.ecmaVersion >= 8 && (e4.async = !!s2), this.yieldPos = 0, this.awaitPos = 0, this.awaitIdentPos = 0, e4.params = this.toAssignableList(t2, true), this.parseFunctionBody(e4, true, false, i2), this.yieldPos = n2, this.awaitPos = r2, this.awaitIdentPos = o2, this.finishNode(e4, \"ArrowFunctionExpression\");\n" +
  "}, eh.parseFunctionBody = function(e4, t2, s2, i2) {\n" +
  "  var n2 = t2 && this.type !== fc.braceL, r2 = this.strict, o2 = false;\n" +
  "  if (n2)\n" +
  "    e4.body = this.parseMaybeAssign(i2), e4.expression = true, this.checkParams(e4, false);\n" +
  "  else {\n" +
  "    var a2 = this.options.ecmaVersion >= 7 && !this.isSimpleParamList(e4.params);\n" +
  "    r2 && !a2 || (o2 = this.strictDirective(this.end)) && a2 && this.raiseRecoverable(e4.start, \"Illegal 'use strict' directive in function with non-simple parameter list\");\n" +
  "    var l2 = this.labels;\n" +
  "    this.labels = [], o2 && (this.strict = true), this.checkParams(e4, !r2 && !o2 && !t2 && !s2 && this.isSimpleParamList(e4.params)), this.strict && e4.id && this.checkLValSimple(e4.id, 5), e4.body = this.parseBlock(false, void 0, o2 && !r2), e4.expression = false, this.adaptDirectivePrologue(e4.body.body), this.labels = l2;\n" +
  "  }\n" +
  "  this.exitScope();\n" +
  "}, eh.isSimpleParamList = function(e4) {\n" +
  "  for (var t2 = 0, s2 = e4; t2 < s2.length; t2 += 1) {\n" +
  "    if (\"Identifier\" !== s2[t2].type)\n" +
  "      return false;\n" +
  "  }\n" +
  "  return true;\n" +
  "}, eh.checkParams = function(e4, t2) {\n" +
  "  for (var s2 = /* @__PURE__ */ Object.create(null), i2 = 0, n2 = e4.params; i2 < n2.length; i2 += 1) {\n" +
  "    var r2 = n2[i2];\n" +
  "    this.checkLValInnerPattern(r2, 1, t2 ? null : s2);\n" +
  "  }\n" +
  "}, eh.parseExprList = function(e4, t2, s2, i2) {\n" +
  "  for (var n2 = [], r2 = true; !this.eat(e4); ) {\n" +
  "    if (r2)\n" +
  "      r2 = false;\n" +
  "    else if (this.expect(fc.comma), t2 && this.afterTrailingComma(e4))\n" +
  "      break;\n" +
  "    var o2 = void 0;\n" +
  "    s2 && this.type === fc.comma ? o2 = null : this.type === fc.ellipsis ? (o2 = this.parseSpread(i2), i2 && this.type === fc.comma && i2.trailingComma < 0 && (i2.trailingComma = this.start)) : o2 = this.parseMaybeAssign(false, i2), n2.push(o2);\n" +
  "  }\n" +
  "  return n2;\n" +
  "}, eh.checkUnreserved = function(e4) {\n" +
  "  var t2 = e4.start, s2 = e4.end, i2 = e4.name;\n" +
  "  (this.inGenerator && \"yield\" === i2 && this.raiseRecoverable(t2, \"Cannot use 'yield' as identifier inside a generator\"), this.inAsync && \"await\" === i2 && this.raiseRecoverable(t2, \"Cannot use 'await' as identifier inside an async function\"), this.currentThisScope().inClassFieldInit && \"arguments\" === i2 && this.raiseRecoverable(t2, \"Cannot use 'arguments' in class field initializer\"), !this.inClassStaticBlock || \"arguments\" !== i2 && \"await\" !== i2 || this.raise(t2, \"Cannot use \" + i2 + \" in class static initialization block\"), this.keywords.test(i2) && this.raise(t2, \"Unexpected keyword '\" + i2 + \"'\"), this.options.ecmaVersion < 6 && -1 !== this.input.slice(t2, s2).indexOf(\"\\\\\")) || (this.strict ? this.reservedWordsStrict : this.reservedWords).test(i2) && (this.inAsync || \"await\" !== i2 || this.raiseRecoverable(t2, \"Cannot use keyword 'await' outside an async function\"), this.raiseRecoverable(t2, \"The keyword '\" + i2 + \"' is reserved\"));\n" +
  "}, eh.parseIdent = function(e4) {\n" +
  "  var t2 = this.parseIdentNode();\n" +
  "  return this.next(!!e4), this.finishNode(t2, \"Identifier\"), e4 || (this.checkUnreserved(t2), \"await\" !== t2.name || this.awaitIdentPos || (this.awaitIdentPos = t2.start)), t2;\n" +
  "}, eh.parseIdentNode = function() {\n" +
  "  var e4 = this.startNode();\n" +
  "  return this.type === fc.name ? e4.name = this.value : this.type.keyword ? (e4.name = this.type.keyword, \"class\" !== e4.name && \"function\" !== e4.name || this.lastTokEnd === this.lastTokStart + 1 && 46 === this.input.charCodeAt(this.lastTokStart) || this.context.pop()) : this.unexpected(), e4;\n" +
  "}, eh.parsePrivateIdent = function() {\n" +
  "  var e4 = this.startNode();\n" +
  "  return this.type === fc.privateId ? e4.name = this.value : this.unexpected(), this.next(), this.finishNode(e4, \"PrivateIdentifier\"), this.options.checkPrivateFields && (0 === this.privateNameStack.length ? this.raise(e4.start, \"Private field '#\" + e4.name + \"' must be declared in an enclosing class\") : this.privateNameStack[this.privateNameStack.length - 1].used.push(e4)), e4;\n" +
  "}, eh.parseYield = function(e4) {\n" +
  "  this.yieldPos || (this.yieldPos = this.start);\n" +
  "  var t2 = this.startNode();\n" +
  "  return this.next(), this.type === fc.semi || this.canInsertSemicolon() || this.type !== fc.star && !this.type.startsExpr ? (t2.delegate = false, t2.argument = null) : (t2.delegate = this.eat(fc.star), t2.argument = this.parseMaybeAssign(e4)), this.finishNode(t2, \"YieldExpression\");\n" +
  "}, eh.parseAwait = function(e4) {\n" +
  "  this.awaitPos || (this.awaitPos = this.start);\n" +
  "  var t2 = this.startNode();\n" +
  "  return this.next(), t2.argument = this.parseMaybeUnary(null, true, false, e4), this.finishNode(t2, \"AwaitExpression\");\n" +
  "};\n" +
  "var ih = Tc.prototype;\n" +
  "ih.raise = function(e4, t2) {\n" +
  "  var s2 = _c(this.input, e4);\n" +
  "  t2 += \" (\" + s2.line + \":\" + s2.column + \")\";\n" +
  "  var i2 = new SyntaxError(t2);\n" +
  "  throw i2.pos = e4, i2.loc = s2, i2.raisedAt = this.pos, i2;\n" +
  "}, ih.raiseRecoverable = ih.raise, ih.curPosition = function() {\n" +
  "  if (this.options.locations)\n" +
  "    return new \u{24}c(this.curLine, this.pos - this.lineStart);\n" +
  "};\n" +
  "var nh = Tc.prototype, rh = function(e4) {\n" +
  "  this.flags = e4, this.var = [], this.lexical = [], this.functions = [], this.inClassFieldInit = false;\n" +
  "};\n" +
  "nh.enterScope = function(e4) {\n" +
  "  this.scopeStack.push(new rh(e4));\n" +
  "}, nh.exitScope = function() {\n" +
  "  this.scopeStack.pop();\n" +
  "}, nh.treatFunctionsAsVarInScope = function(e4) {\n" +
  "  return 2 & e4.flags || !this.inModule && 1 & e4.flags;\n" +
  "}, nh.declareName = function(e4, t2, s2) {\n" +
  "  var i2 = false;\n" +
  "  if (2 === t2) {\n" +
  "    var n2 = this.currentScope();\n" +
  "    i2 = n2.lexical.indexOf(e4) > -1 || n2.functions.indexOf(e4) > -1 || n2.var.indexOf(e4) > -1, n2.lexical.push(e4), this.inModule && 1 & n2.flags && delete this.undefinedExports[e4];\n" +
  "  } else if (4 === t2) {\n" +
  "    this.currentScope().lexical.push(e4);\n" +
  "  } else if (3 === t2) {\n" +
  "    var r2 = this.currentScope();\n" +
  "    i2 = this.treatFunctionsAsVar ? r2.lexical.indexOf(e4) > -1 : r2.lexical.indexOf(e4) > -1 || r2.var.indexOf(e4) > -1, r2.functions.push(e4);\n" +
  "  } else\n" +
  "    for (var o2 = this.scopeStack.length - 1; o2 >= 0; --o2) {\n" +
  "      var a2 = this.scopeStack[o2];\n" +
  "      if (a2.lexical.indexOf(e4) > -1 && !(32 & a2.flags && a2.lexical[0] === e4) || !this.treatFunctionsAsVarInScope(a2) && a2.functions.indexOf(e4) > -1) {\n" +
  "        i2 = true;\n" +
  "        break;\n" +
  "      }\n" +
  "      if (a2.var.push(e4), this.inModule && 1 & a2.flags && delete this.undefinedExports[e4], 259 & a2.flags)\n" +
  "        break;\n" +
  "    }\n" +
  "  i2 && this.raiseRecoverable(s2, \"Identifier '\" + e4 + \"' has already been declared\");\n" +
  "}, nh.checkLocalExport = function(e4) {\n" +
  "  -1 === this.scopeStack[0].lexical.indexOf(e4.name) && -1 === this.scopeStack[0].var.indexOf(e4.name) && (this.undefinedExports[e4.name] = e4);\n" +
  "}, nh.currentScope = function() {\n" +
  "  return this.scopeStack[this.scopeStack.length - 1];\n" +
  "}, nh.currentVarScope = function() {\n" +
  "  for (var e4 = this.scopeStack.length - 1; ; e4--) {\n" +
  "    var t2 = this.scopeStack[e4];\n" +
  "    if (259 & t2.flags)\n" +
  "      return t2;\n" +
  "  }\n" +
  "}, nh.currentThisScope = function() {\n" +
  "  for (var e4 = this.scopeStack.length - 1; ; e4--) {\n" +
  "    var t2 = this.scopeStack[e4];\n" +
  "    if (259 & t2.flags && !(16 & t2.flags))\n" +
  "      return t2;\n" +
  "  }\n" +
  "};\n" +
  "var oh = function(e4, t2, s2) {\n" +
  "  this.type = \"\", this.start = t2, this.end = 0, e4.options.locations && (this.loc = new Nc(e4, s2)), e4.options.directSourceFile && (this.sourceFile = e4.options.directSourceFile), e4.options.ranges && (this.range = [t2, 0]);\n" +
  "}, ah = Tc.prototype;\n" +
  "function lh(e4, t2, s2, i2) {\n" +
  "  return e4.type = t2, e4.end = s2, this.options.locations && (e4.loc.end = i2), this.options.ranges && (e4.range[1] = s2), e4;\n" +
  "}\n" +
  "ah.startNode = function() {\n" +
  "  return new oh(this, this.start, this.startLoc);\n" +
  "}, ah.startNodeAt = function(e4, t2) {\n" +
  "  return new oh(this, e4, t2);\n" +
  "}, ah.finishNode = function(e4, t2) {\n" +
  "  return lh.call(this, e4, t2, this.lastTokEnd, this.lastTokEndLoc);\n" +
  "}, ah.finishNodeAt = function(e4, t2, s2, i2) {\n" +
  "  return lh.call(this, e4, t2, s2, i2);\n" +
  "}, ah.copyNode = function(e4) {\n" +
  "  var t2 = new oh(this, e4.start, this.startLoc);\n" +
  "  for (var s2 in e4)\n" +
  "    t2[s2] = e4[s2];\n" +
  "  return t2;\n" +
  "};\n" +
  "var ch = \"ASCII ASCII_Hex_Digit AHex Alphabetic Alpha Any Assigned Bidi_Control Bidi_C Bidi_Mirrored Bidi_M Case_Ignorable CI Cased Changes_When_Casefolded CWCF Changes_When_Casemapped CWCM Changes_When_Lowercased CWL Changes_When_NFKC_Casefolded CWKCF Changes_When_Titlecased CWT Changes_When_Uppercased CWU Dash Default_Ignorable_Code_Point DI Deprecated Dep Diacritic Dia Emoji Emoji_Component Emoji_Modifier Emoji_Modifier_Base Emoji_Presentation Extender Ext Grapheme_Base Gr_Base Grapheme_Extend Gr_Ext Hex_Digit Hex IDS_Binary_Operator IDSB IDS_Trinary_Operator IDST ID_Continue IDC ID_Start IDS Ideographic Ideo Join_Control Join_C Logical_Order_Exception LOE Lowercase Lower Math Noncharacter_Code_Point NChar Pattern_Syntax Pat_Syn Pattern_White_Space Pat_WS Quotation_Mark QMark Radical Regional_Indicator RI Sentence_Terminal STerm Soft_Dotted SD Terminal_Punctuation Term Unified_Ideograph UIdeo Uppercase Upper Variation_Selector VS White_Space space XID_Continue XIDC XID_Start XIDS\", hh = ch + \" Extended_Pictographic\", uh = hh + \" EBase EComp EMod EPres ExtPict\", dh = { 9: ch, 10: hh, 11: hh, 12: uh, 13: uh, 14: uh }, ph = { 9: \"\", 10: \"\", 11: \"\", 12: \"\", 13: \"\", 14: \"Basic_Emoji Emoji_Keycap_Sequence RGI_Emoji_Modifier_Sequence RGI_Emoji_Flag_Sequence RGI_Emoji_Tag_Sequence RGI_Emoji_ZWJ_Sequence RGI_Emoji\" }, fh = \"Cased_Letter LC Close_Punctuation Pe Connector_Punctuation Pc Control Cc cntrl Currency_Symbol Sc Dash_Punctuation Pd Decimal_Number Nd digit Enclosing_Mark Me Final_Punctuation Pf Format Cf Initial_Punctuation Pi Letter L Letter_Number Nl Line_Separator Zl Lowercase_Letter Ll Mark M Combining_Mark Math_Symbol Sm Modifier_Letter Lm Modifier_Symbol Sk Nonspacing_Mark Mn Number N Open_Punctuation Ps Other C Other_Letter Lo Other_Number No Other_Punctuation Po Other_Symbol So Paragraph_Separator Zp Private_Use Co Punctuation P punct Separator Z Space_Separator Zs Spacing_Mark Mc Surrogate Cs Symbol S Titlecase_Letter Lt Unassigned Cn Uppercase_Letter Lu\", mh = \"Adlam Adlm Ahom Anatolian_Hieroglyphs Hluw Arabic Arab Armenian Armn Avestan Avst Balinese Bali Bamum Bamu Bassa_Vah Bass Batak Batk Bengali Beng Bhaiksuki Bhks Bopomofo Bopo Brahmi Brah Braille Brai Buginese Bugi Buhid Buhd Canadian_Aboriginal Cans Carian Cari Caucasian_Albanian Aghb Chakma Cakm Cham Cham Cherokee Cher Common Zyyy Coptic Copt Qaac Cuneiform Xsux Cypriot Cprt Cyrillic Cyrl Deseret Dsrt Devanagari Deva Duployan Dupl Egyptian_Hieroglyphs Egyp Elbasan Elba Ethiopic Ethi Georgian Geor Glagolitic Glag Gothic Goth Grantha Gran Greek Grek Gujarati Gujr Gurmukhi Guru Han Hani Hangul Hang Hanunoo Hano Hatran Hatr Hebrew Hebr Hiragana Hira Imperial_Aramaic Armi Inherited Zinh Qaai Inscriptional_Pahlavi Phli Inscriptional_Parthian Prti Javanese Java Kaithi Kthi Kannada Knda Katakana Kana Kayah_Li Kali Kharoshthi Khar Khmer Khmr Khojki Khoj Khudawadi Sind Lao Laoo Latin Latn Lepcha Lepc Limbu Limb Linear_A Lina Linear_B Linb Lisu Lisu Lycian Lyci Lydian Lydi Mahajani Mahj Malayalam Mlym Mandaic Mand Manichaean Mani Marchen Marc Masaram_Gondi Gonm Meetei_Mayek Mtei Mende_Kikakui Mend Meroitic_Cursive Merc Meroitic_Hieroglyphs Mero Miao Plrd Modi Mongolian Mong Mro Mroo Multani Mult Myanmar Mymr Nabataean Nbat New_Tai_Lue Talu Newa Newa Nko Nkoo Nushu Nshu Ogham Ogam Ol_Chiki Olck Old_Hungarian Hung Old_Italic Ital Old_North_Arabian Narb Old_Permic Perm Old_Persian Xpeo Old_South_Arabian Sarb Old_Turkic Orkh Oriya Orya Osage Osge Osmanya Osma Pahawh_Hmong Hmng Palmyrene Palm Pau_Cin_Hau Pauc Phags_Pa Phag Phoenician Phnx Psalter_Pahlavi Phlp Rejang Rjng Runic Runr Samaritan Samr Saurashtra Saur Sharada Shrd Shavian Shaw Siddham Sidd SignWriting Sgnw Sinhala Sinh Sora_Sompeng Sora Soyombo Soyo Sundanese Sund Syloti_Nagri Sylo Syriac Syrc Tagalog Tglg Tagbanwa Tagb Tai_Le Tale Tai_Tham Lana Tai_Viet Tavt Takri Takr Tamil Taml Tangut Tang Telugu Telu Thaana Thaa Thai Thai Tibetan Tibt Tifinagh Tfng Tirhuta Tirh Ugaritic Ugar Vai Vaii Warang_Citi Wara Yi Yiii Zanabazar_Square Zanb\", gh = mh + \" Dogra Dogr Gunjala_Gondi Gong Hanifi_Rohingya Rohg Makasar Maka Medefaidrin Medf Old_Sogdian Sogo Sogdian Sogd\", yh = gh + \" Elymaic Elym Nandinagari Nand Nyiakeng_Puachue_Hmong Hmnp Wancho Wcho\", xh = yh + \" Chorasmian Chrs Diak Dives_Akuru Khitan_Small_Script Kits Yezi Yezidi\", Eh = xh + \" Cypro_Minoan Cpmn Old_Uyghur Ougr Tangsa Tnsa Toto Vithkuqi Vith\", bh = { 9: mh, 10: gh, 11: yh, 12: xh, 13: Eh, 14: Eh + \" Hrkt Katakana_Or_Hiragana Kawi Nag_Mundari Nagm Unknown Zzzz\" }, vh = {};\n" +
  "function Sh(e4) {\n" +
  "  var t2 = vh[e4] = { binary: wc(dh[e4] + \" \" + fh), binaryOfStrings: wc(ph[e4]), nonBinary: { General_Category: wc(fh), Script: wc(bh[e4]) } };\n" +
  "  t2.nonBinary.Script_Extensions = t2.nonBinary.Script, t2.nonBinary.gc = t2.nonBinary.General_Category, t2.nonBinary.sc = t2.nonBinary.Script, t2.nonBinary.scx = t2.nonBinary.Script_Extensions;\n" +
  "}\n" +
  "for (var Ah = 0, kh = [9, 10, 11, 12, 13, 14]; Ah < kh.length; Ah += 1) {\n" +
  "  Sh(kh[Ah]);\n" +
  "}\n" +
  "var Ih = Tc.prototype, wh = function(e4) {\n" +
  "  this.parser = e4, this.validFlags = \"gim\" + (e4.options.ecmaVersion >= 6 ? \"uy\" : \"\") + (e4.options.ecmaVersion >= 9 ? \"s\" : \"\") + (e4.options.ecmaVersion >= 13 ? \"d\" : \"\") + (e4.options.ecmaVersion >= 15 ? \"v\" : \"\"), this.unicodeProperties = vh[e4.options.ecmaVersion >= 14 ? 14 : e4.options.ecmaVersion], this.source = \"\", this.flags = \"\", this.start = 0, this.switchU = false, this.switchV = false, this.switchN = false, this.pos = 0, this.lastIntValue = 0, this.lastStringValue = \"\", this.lastAssertionIsQuantifiable = false, this.numCapturingParens = 0, this.maxBackReference = 0, this.groupNames = [], this.backReferenceNames = [];\n" +
  "};\n" +
  "function Ph(e4) {\n" +
  "  return 36 === e4 || e4 >= 40 && e4 <= 43 || 46 === e4 || 63 === e4 || e4 >= 91 && e4 <= 94 || e4 >= 123 && e4 <= 125;\n" +
  "}\n" +
  "function Ch(e4) {\n" +
  "  return e4 >= 65 && e4 <= 90 || e4 >= 97 && e4 <= 122;\n" +
  "}\n" +
  "wh.prototype.reset = function(e4, t2, s2) {\n" +
  "  var i2 = -1 !== s2.indexOf(\"v\"), n2 = -1 !== s2.indexOf(\"u\");\n" +
  "  this.start = 0 | e4, this.source = t2 + \"\", this.flags = s2, i2 && this.parser.options.ecmaVersion >= 15 ? (this.switchU = true, this.switchV = true, this.switchN = true) : (this.switchU = n2 && this.parser.options.ecmaVersion >= 6, this.switchV = false, this.switchN = n2 && this.parser.options.ecmaVersion >= 9);\n" +
  "}, wh.prototype.raise = function(e4) {\n" +
  "  this.parser.raiseRecoverable(this.start, \"Invalid regular expression: /\" + this.source + \"/: \" + e4);\n" +
  "}, wh.prototype.at = function(e4, t2) {\n" +
  "  void 0 === t2 && (t2 = false);\n" +
  "  var s2 = this.source, i2 = s2.length;\n" +
  "  if (e4 >= i2)\n" +
  "    return -1;\n" +
  "  var n2 = s2.charCodeAt(e4);\n" +
  "  if (!t2 && !this.switchU || n2 <= 55295 || n2 >= 57344 || e4 + 1 >= i2)\n" +
  "    return n2;\n" +
  "  var r2 = s2.charCodeAt(e4 + 1);\n" +
  "  return r2 >= 56320 && r2 <= 57343 ? (n2 << 10) + r2 - 56613888 : n2;\n" +
  "}, wh.prototype.nextIndex = function(e4, t2) {\n" +
  "  void 0 === t2 && (t2 = false);\n" +
  "  var s2 = this.source, i2 = s2.length;\n" +
  "  if (e4 >= i2)\n" +
  "    return i2;\n" +
  "  var n2, r2 = s2.charCodeAt(e4);\n" +
  "  return !t2 && !this.switchU || r2 <= 55295 || r2 >= 57344 || e4 + 1 >= i2 || (n2 = s2.charCodeAt(e4 + 1)) < 56320 || n2 > 57343 ? e4 + 1 : e4 + 2;\n" +
  "}, wh.prototype.current = function(e4) {\n" +
  "  return void 0 === e4 && (e4 = false), this.at(this.pos, e4);\n" +
  "}, wh.prototype.lookahead = function(e4) {\n" +
  "  return void 0 === e4 && (e4 = false), this.at(this.nextIndex(this.pos, e4), e4);\n" +
  "}, wh.prototype.advance = function(e4) {\n" +
  "  void 0 === e4 && (e4 = false), this.pos = this.nextIndex(this.pos, e4);\n" +
  "}, wh.prototype.eat = function(e4, t2) {\n" +
  "  return void 0 === t2 && (t2 = false), this.current(t2) === e4 && (this.advance(t2), true);\n" +
  "}, wh.prototype.eatChars = function(e4, t2) {\n" +
  "  void 0 === t2 && (t2 = false);\n" +
  "  for (var s2 = this.pos, i2 = 0, n2 = e4; i2 < n2.length; i2 += 1) {\n" +
  "    var r2 = n2[i2], o2 = this.at(s2, t2);\n" +
  "    if (-1 === o2 || o2 !== r2)\n" +
  "      return false;\n" +
  "    s2 = this.nextIndex(s2, t2);\n" +
  "  }\n" +
  "  return this.pos = s2, true;\n" +
  "}, Ih.validateRegExpFlags = function(e4) {\n" +
  "  for (var t2 = e4.validFlags, s2 = e4.flags, i2 = false, n2 = false, r2 = 0; r2 < s2.length; r2++) {\n" +
  "    var o2 = s2.charAt(r2);\n" +
  "    -1 === t2.indexOf(o2) && this.raise(e4.start, \"Invalid regular expression flag\"), s2.indexOf(o2, r2 + 1) > -1 && this.raise(e4.start, \"Duplicate regular expression flag\"), \"u\" === o2 && (i2 = true), \"v\" === o2 && (n2 = true);\n" +
  "  }\n" +
  "  this.options.ecmaVersion >= 15 && i2 && n2 && this.raise(e4.start, \"Invalid regular expression flag\");\n" +
  "}, Ih.validateRegExpPattern = function(e4) {\n" +
  "  this.regexp_pattern(e4), !e4.switchN && this.options.ecmaVersion >= 9 && e4.groupNames.length > 0 && (e4.switchN = true, this.regexp_pattern(e4));\n" +
  "}, Ih.regexp_pattern = function(e4) {\n" +
  "  e4.pos = 0, e4.lastIntValue = 0, e4.lastStringValue = \"\", e4.lastAssertionIsQuantifiable = false, e4.numCapturingParens = 0, e4.maxBackReference = 0, e4.groupNames.length = 0, e4.backReferenceNames.length = 0, this.regexp_disjunction(e4), e4.pos !== e4.source.length && (e4.eat(41) && e4.raise(\"Unmatched ')'\"), (e4.eat(93) || e4.eat(125)) && e4.raise(\"Lone quantifier brackets\")), e4.maxBackReference > e4.numCapturingParens && e4.raise(\"Invalid escape\");\n" +
  "  for (var t2 = 0, s2 = e4.backReferenceNames; t2 < s2.length; t2 += 1) {\n" +
  "    var i2 = s2[t2];\n" +
  "    -1 === e4.groupNames.indexOf(i2) && e4.raise(\"Invalid named capture referenced\");\n" +
  "  }\n" +
  "}, Ih.regexp_disjunction = function(e4) {\n" +
  "  for (this.regexp_alternative(e4); e4.eat(124); )\n" +
  "    this.regexp_alternative(e4);\n" +
  "  this.regexp_eatQuantifier(e4, true) && e4.raise(\"Nothing to repeat\"), e4.eat(123) && e4.raise(\"Lone quantifier brackets\");\n" +
  "}, Ih.regexp_alternative = function(e4) {\n" +
  "  for (; e4.pos < e4.source.length && this.regexp_eatTerm(e4); )\n" +
  "    ;\n" +
  "}, Ih.regexp_eatTerm = function(e4) {\n" +
  "  return this.regexp_eatAssertion(e4) ? (e4.lastAssertionIsQuantifiable && this.regexp_eatQuantifier(e4) && e4.switchU && e4.raise(\"Invalid quantifier\"), true) : !!(e4.switchU ? this.regexp_eatAtom(e4) : this.regexp_eatExtendedAtom(e4)) && (this.regexp_eatQuantifier(e4), true);\n" +
  "}, Ih.regexp_eatAssertion = function(e4) {\n" +
  "  var t2 = e4.pos;\n" +
  "  if (e4.lastAssertionIsQuantifiable = false, e4.eat(94) || e4.eat(36))\n" +
  "    return true;\n" +
  "  if (e4.eat(92)) {\n" +
  "    if (e4.eat(66) || e4.eat(98))\n" +
  "      return true;\n" +
  "    e4.pos = t2;\n" +
  "  }\n" +
  "  if (e4.eat(40) && e4.eat(63)) {\n" +
  "    var s2 = false;\n" +
  "    if (this.options.ecmaVersion >= 9 && (s2 = e4.eat(60)), e4.eat(61) || e4.eat(33))\n" +
  "      return this.regexp_disjunction(e4), e4.eat(41) || e4.raise(\"Unterminated group\"), e4.lastAssertionIsQuantifiable = !s2, true;\n" +
  "  }\n" +
  "  return e4.pos = t2, false;\n" +
  "}, Ih.regexp_eatQuantifier = function(e4, t2) {\n" +
  "  return void 0 === t2 && (t2 = false), !!this.regexp_eatQuantifierPrefix(e4, t2) && (e4.eat(63), true);\n" +
  "}, Ih.regexp_eatQuantifierPrefix = function(e4, t2) {\n" +
  "  return e4.eat(42) || e4.eat(43) || e4.eat(63) || this.regexp_eatBracedQuantifier(e4, t2);\n" +
  "}, Ih.regexp_eatBracedQuantifier = function(e4, t2) {\n" +
  "  var s2 = e4.pos;\n" +
  "  if (e4.eat(123)) {\n" +
  "    var i2 = 0, n2 = -1;\n" +
  "    if (this.regexp_eatDecimalDigits(e4) && (i2 = e4.lastIntValue, e4.eat(44) && this.regexp_eatDecimalDigits(e4) && (n2 = e4.lastIntValue), e4.eat(125)))\n" +
  "      return -1 !== n2 && n2 < i2 && !t2 && e4.raise(\"numbers out of order in {} quantifier\"), true;\n" +
  "    e4.switchU && !t2 && e4.raise(\"Incomplete quantifier\"), e4.pos = s2;\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Ih.regexp_eatAtom = function(e4) {\n" +
  "  return this.regexp_eatPatternCharacters(e4) || e4.eat(46) || this.regexp_eatReverseSolidusAtomEscape(e4) || this.regexp_eatCharacterClass(e4) || this.regexp_eatUncapturingGroup(e4) || this.regexp_eatCapturingGroup(e4);\n" +
  "}, Ih.regexp_eatReverseSolidusAtomEscape = function(e4) {\n" +
  "  var t2 = e4.pos;\n" +
  "  if (e4.eat(92)) {\n" +
  "    if (this.regexp_eatAtomEscape(e4))\n" +
  "      return true;\n" +
  "    e4.pos = t2;\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Ih.regexp_eatUncapturingGroup = function(e4) {\n" +
  "  var t2 = e4.pos;\n" +
  "  if (e4.eat(40)) {\n" +
  "    if (e4.eat(63) && e4.eat(58)) {\n" +
  "      if (this.regexp_disjunction(e4), e4.eat(41))\n" +
  "        return true;\n" +
  "      e4.raise(\"Unterminated group\");\n" +
  "    }\n" +
  "    e4.pos = t2;\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Ih.regexp_eatCapturingGroup = function(e4) {\n" +
  "  if (e4.eat(40)) {\n" +
  "    if (this.options.ecmaVersion >= 9 ? this.regexp_groupSpecifier(e4) : 63 === e4.current() && e4.raise(\"Invalid group\"), this.regexp_disjunction(e4), e4.eat(41))\n" +
  "      return e4.numCapturingParens += 1, true;\n" +
  "    e4.raise(\"Unterminated group\");\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Ih.regexp_eatExtendedAtom = function(e4) {\n" +
  "  return e4.eat(46) || this.regexp_eatReverseSolidusAtomEscape(e4) || this.regexp_eatCharacterClass(e4) || this.regexp_eatUncapturingGroup(e4) || this.regexp_eatCapturingGroup(e4) || this.regexp_eatInvalidBracedQuantifier(e4) || this.regexp_eatExtendedPatternCharacter(e4);\n" +
  "}, Ih.regexp_eatInvalidBracedQuantifier = function(e4) {\n" +
  "  return this.regexp_eatBracedQuantifier(e4, true) && e4.raise(\"Nothing to repeat\"), false;\n" +
  "}, Ih.regexp_eatSyntaxCharacter = function(e4) {\n" +
  "  var t2 = e4.current();\n" +
  "  return !!Ph(t2) && (e4.lastIntValue = t2, e4.advance(), true);\n" +
  "}, Ih.regexp_eatPatternCharacters = function(e4) {\n" +
  "  for (var t2 = e4.pos, s2 = 0; -1 !== (s2 = e4.current()) && !Ph(s2); )\n" +
  "    e4.advance();\n" +
  "  return e4.pos !== t2;\n" +
  "}, Ih.regexp_eatExtendedPatternCharacter = function(e4) {\n" +
  "  var t2 = e4.current();\n" +
  "  return !(-1 === t2 || 36 === t2 || t2 >= 40 && t2 <= 43 || 46 === t2 || 63 === t2 || 91 === t2 || 94 === t2 || 124 === t2) && (e4.advance(), true);\n" +
  "}, Ih.regexp_groupSpecifier = function(e4) {\n" +
  "  if (e4.eat(63)) {\n" +
  "    if (this.regexp_eatGroupName(e4))\n" +
  "      return -1 !== e4.groupNames.indexOf(e4.lastStringValue) && e4.raise(\"Duplicate capture group name\"), void e4.groupNames.push(e4.lastStringValue);\n" +
  "    e4.raise(\"Invalid group\");\n" +
  "  }\n" +
  "}, Ih.regexp_eatGroupName = function(e4) {\n" +
  "  if (e4.lastStringValue = \"\", e4.eat(60)) {\n" +
  "    if (this.regexp_eatRegExpIdentifierName(e4) && e4.eat(62))\n" +
  "      return true;\n" +
  "    e4.raise(\"Invalid capture group name\");\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Ih.regexp_eatRegExpIdentifierName = function(e4) {\n" +
  "  if (e4.lastStringValue = \"\", this.regexp_eatRegExpIdentifierStart(e4)) {\n" +
  "    for (e4.lastStringValue += Pc(e4.lastIntValue); this.regexp_eatRegExpIdentifierPart(e4); )\n" +
  "      e4.lastStringValue += Pc(e4.lastIntValue);\n" +
  "    return true;\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Ih.regexp_eatRegExpIdentifierStart = function(e4) {\n" +
  "  var t2 = e4.pos, s2 = this.options.ecmaVersion >= 11, i2 = e4.current(s2);\n" +
  "  return e4.advance(s2), 92 === i2 && this.regexp_eatRegExpUnicodeEscapeSequence(e4, s2) && (i2 = e4.lastIntValue), function(e5) {\n" +
  "    return oc(e5, true) || 36 === e5 || 95 === e5;\n" +
  "  }(i2) ? (e4.lastIntValue = i2, true) : (e4.pos = t2, false);\n" +
  "}, Ih.regexp_eatRegExpIdentifierPart = function(e4) {\n" +
  "  var t2 = e4.pos, s2 = this.options.ecmaVersion >= 11, i2 = e4.current(s2);\n" +
  "  return e4.advance(s2), 92 === i2 && this.regexp_eatRegExpUnicodeEscapeSequence(e4, s2) && (i2 = e4.lastIntValue), function(e5) {\n" +
  "    return ac(e5, true) || 36 === e5 || 95 === e5 || 8204 === e5 || 8205 === e5;\n" +
  "  }(i2) ? (e4.lastIntValue = i2, true) : (e4.pos = t2, false);\n" +
  "}, Ih.regexp_eatAtomEscape = function(e4) {\n" +
  "  return !!(this.regexp_eatBackReference(e4) || this.regexp_eatCharacterClassEscape(e4) || this.regexp_eatCharacterEscape(e4) || e4.switchN && this.regexp_eatKGroupName(e4)) || (e4.switchU && (99 === e4.current() && e4.raise(\"Invalid unicode escape\"), e4.raise(\"Invalid escape\")), false);\n" +
  "}, Ih.regexp_eatBackReference = function(e4) {\n" +
  "  var t2 = e4.pos;\n" +
  "  if (this.regexp_eatDecimalEscape(e4)) {\n" +
  "    var s2 = e4.lastIntValue;\n" +
  "    if (e4.switchU)\n" +
  "      return s2 > e4.maxBackReference && (e4.maxBackReference = s2), true;\n" +
  "    if (s2 <= e4.numCapturingParens)\n" +
  "      return true;\n" +
  "    e4.pos = t2;\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Ih.regexp_eatKGroupName = function(e4) {\n" +
  "  if (e4.eat(107)) {\n" +
  "    if (this.regexp_eatGroupName(e4))\n" +
  "      return e4.backReferenceNames.push(e4.lastStringValue), true;\n" +
  "    e4.raise(\"Invalid named reference\");\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Ih.regexp_eatCharacterEscape = function(e4) {\n" +
  "  return this.regexp_eatControlEscape(e4) || this.regexp_eatCControlLetter(e4) || this.regexp_eatZero(e4) || this.regexp_eatHexEscapeSequence(e4) || this.regexp_eatRegExpUnicodeEscapeSequence(e4, false) || !e4.switchU && this.regexp_eatLegacyOctalEscapeSequence(e4) || this.regexp_eatIdentityEscape(e4);\n" +
  "}, Ih.regexp_eatCControlLetter = function(e4) {\n" +
  "  var t2 = e4.pos;\n" +
  "  if (e4.eat(99)) {\n" +
  "    if (this.regexp_eatControlLetter(e4))\n" +
  "      return true;\n" +
  "    e4.pos = t2;\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Ih.regexp_eatZero = function(e4) {\n" +
  "  return 48 === e4.current() && !_h(e4.lookahead()) && (e4.lastIntValue = 0, e4.advance(), true);\n" +
  "}, Ih.regexp_eatControlEscape = function(e4) {\n" +
  "  var t2 = e4.current();\n" +
  "  return 116 === t2 ? (e4.lastIntValue = 9, e4.advance(), true) : 110 === t2 ? (e4.lastIntValue = 10, e4.advance(), true) : 118 === t2 ? (e4.lastIntValue = 11, e4.advance(), true) : 102 === t2 ? (e4.lastIntValue = 12, e4.advance(), true) : 114 === t2 && (e4.lastIntValue = 13, e4.advance(), true);\n" +
  "}, Ih.regexp_eatControlLetter = function(e4) {\n" +
  "  var t2 = e4.current();\n" +
  "  return !!Ch(t2) && (e4.lastIntValue = t2 % 32, e4.advance(), true);\n" +
  "}, Ih.regexp_eatRegExpUnicodeEscapeSequence = function(e4, t2) {\n" +
  "  void 0 === t2 && (t2 = false);\n" +
  "  var s2, i2 = e4.pos, n2 = t2 || e4.switchU;\n" +
  "  if (e4.eat(117)) {\n" +
  "    if (this.regexp_eatFixedHexDigits(e4, 4)) {\n" +
  "      var r2 = e4.lastIntValue;\n" +
  "      if (n2 && r2 >= 55296 && r2 <= 56319) {\n" +
  "        var o2 = e4.pos;\n" +
  "        if (e4.eat(92) && e4.eat(117) && this.regexp_eatFixedHexDigits(e4, 4)) {\n" +
  "          var a2 = e4.lastIntValue;\n" +
  "          if (a2 >= 56320 && a2 <= 57343)\n" +
  "            return e4.lastIntValue = 1024 * (r2 - 55296) + (a2 - 56320) + 65536, true;\n" +
  "        }\n" +
  "        e4.pos = o2, e4.lastIntValue = r2;\n" +
  "      }\n" +
  "      return true;\n" +
  "    }\n" +
  "    if (n2 && e4.eat(123) && this.regexp_eatHexDigits(e4) && e4.eat(125) && ((s2 = e4.lastIntValue) >= 0 && s2 <= 1114111))\n" +
  "      return true;\n" +
  "    n2 && e4.raise(\"Invalid unicode escape\"), e4.pos = i2;\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Ih.regexp_eatIdentityEscape = function(e4) {\n" +
  "  if (e4.switchU)\n" +
  "    return !!this.regexp_eatSyntaxCharacter(e4) || !!e4.eat(47) && (e4.lastIntValue = 47, true);\n" +
  "  var t2 = e4.current();\n" +
  "  return !(99 === t2 || e4.switchN && 107 === t2) && (e4.lastIntValue = t2, e4.advance(), true);\n" +
  "}, Ih.regexp_eatDecimalEscape = function(e4) {\n" +
  "  e4.lastIntValue = 0;\n" +
  "  var t2 = e4.current();\n" +
  "  if (t2 >= 49 && t2 <= 57) {\n" +
  "    do {\n" +
  "      e4.lastIntValue = 10 * e4.lastIntValue + (t2 - 48), e4.advance();\n" +
  "    } while ((t2 = e4.current()) >= 48 && t2 <= 57);\n" +
  "    return true;\n" +
  "  }\n" +
  "  return false;\n" +
  "};\n" +
  "function \u{24}h(e4) {\n" +
  "  return Ch(e4) || 95 === e4;\n" +
  "}\n" +
  "function Nh(e4) {\n" +
  "  return \u{24}h(e4) || _h(e4);\n" +
  "}\n" +
  "function _h(e4) {\n" +
  "  return e4 >= 48 && e4 <= 57;\n" +
  "}\n" +
  "function Rh(e4) {\n" +
  "  return e4 >= 48 && e4 <= 57 || e4 >= 65 && e4 <= 70 || e4 >= 97 && e4 <= 102;\n" +
  "}\n" +
  "function Mh(e4) {\n" +
  "  return e4 >= 65 && e4 <= 70 ? e4 - 65 + 10 : e4 >= 97 && e4 <= 102 ? e4 - 97 + 10 : e4 - 48;\n" +
  "}\n" +
  "function Oh(e4) {\n" +
  "  return e4 >= 48 && e4 <= 55;\n" +
  "}\n" +
  "Ih.regexp_eatCharacterClassEscape = function(e4) {\n" +
  "  var t2 = e4.current();\n" +
  "  if (function(e5) {\n" +
  "    return 100 === e5 || 68 === e5 || 115 === e5 || 83 === e5 || 119 === e5 || 87 === e5;\n" +
  "  }(t2))\n" +
  "    return e4.lastIntValue = -1, e4.advance(), 1;\n" +
  "  var s2 = false;\n" +
  "  if (e4.switchU && this.options.ecmaVersion >= 9 && ((s2 = 80 === t2) || 112 === t2)) {\n" +
  "    var i2;\n" +
  "    if (e4.lastIntValue = -1, e4.advance(), e4.eat(123) && (i2 = this.regexp_eatUnicodePropertyValueExpression(e4)) && e4.eat(125))\n" +
  "      return s2 && 2 === i2 && e4.raise(\"Invalid property name\"), i2;\n" +
  "    e4.raise(\"Invalid property name\");\n" +
  "  }\n" +
  "  return 0;\n" +
  "}, Ih.regexp_eatUnicodePropertyValueExpression = function(e4) {\n" +
  "  var t2 = e4.pos;\n" +
  "  if (this.regexp_eatUnicodePropertyName(e4) && e4.eat(61)) {\n" +
  "    var s2 = e4.lastStringValue;\n" +
  "    if (this.regexp_eatUnicodePropertyValue(e4)) {\n" +
  "      var i2 = e4.lastStringValue;\n" +
  "      return this.regexp_validateUnicodePropertyNameAndValue(e4, s2, i2), 1;\n" +
  "    }\n" +
  "  }\n" +
  "  if (e4.pos = t2, this.regexp_eatLoneUnicodePropertyNameOrValue(e4)) {\n" +
  "    var n2 = e4.lastStringValue;\n" +
  "    return this.regexp_validateUnicodePropertyNameOrValue(e4, n2);\n" +
  "  }\n" +
  "  return 0;\n" +
  "}, Ih.regexp_validateUnicodePropertyNameAndValue = function(e4, t2, s2) {\n" +
  "  kc(e4.unicodeProperties.nonBinary, t2) || e4.raise(\"Invalid property name\"), e4.unicodeProperties.nonBinary[t2].test(s2) || e4.raise(\"Invalid property value\");\n" +
  "}, Ih.regexp_validateUnicodePropertyNameOrValue = function(e4, t2) {\n" +
  "  return e4.unicodeProperties.binary.test(t2) ? 1 : e4.switchV && e4.unicodeProperties.binaryOfStrings.test(t2) ? 2 : void e4.raise(\"Invalid property name\");\n" +
  "}, Ih.regexp_eatUnicodePropertyName = function(e4) {\n" +
  "  var t2 = 0;\n" +
  "  for (e4.lastStringValue = \"\"; \u{24}h(t2 = e4.current()); )\n" +
  "    e4.lastStringValue += Pc(t2), e4.advance();\n" +
  "  return \"\" !== e4.lastStringValue;\n" +
  "}, Ih.regexp_eatUnicodePropertyValue = function(e4) {\n" +
  "  var t2 = 0;\n" +
  "  for (e4.lastStringValue = \"\"; Nh(t2 = e4.current()); )\n" +
  "    e4.lastStringValue += Pc(t2), e4.advance();\n" +
  "  return \"\" !== e4.lastStringValue;\n" +
  "}, Ih.regexp_eatLoneUnicodePropertyNameOrValue = function(e4) {\n" +
  "  return this.regexp_eatUnicodePropertyValue(e4);\n" +
  "}, Ih.regexp_eatCharacterClass = function(e4) {\n" +
  "  if (e4.eat(91)) {\n" +
  "    var t2 = e4.eat(94), s2 = this.regexp_classContents(e4);\n" +
  "    return e4.eat(93) || e4.raise(\"Unterminated character class\"), t2 && 2 === s2 && e4.raise(\"Negated character class may contain strings\"), true;\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Ih.regexp_classContents = function(e4) {\n" +
  "  return 93 === e4.current() ? 1 : e4.switchV ? this.regexp_classSetExpression(e4) : (this.regexp_nonEmptyClassRanges(e4), 1);\n" +
  "}, Ih.regexp_nonEmptyClassRanges = function(e4) {\n" +
  "  for (; this.regexp_eatClassAtom(e4); ) {\n" +
  "    var t2 = e4.lastIntValue;\n" +
  "    if (e4.eat(45) && this.regexp_eatClassAtom(e4)) {\n" +
  "      var s2 = e4.lastIntValue;\n" +
  "      !e4.switchU || -1 !== t2 && -1 !== s2 || e4.raise(\"Invalid character class\"), -1 !== t2 && -1 !== s2 && t2 > s2 && e4.raise(\"Range out of order in character class\");\n" +
  "    }\n" +
  "  }\n" +
  "}, Ih.regexp_eatClassAtom = function(e4) {\n" +
  "  var t2 = e4.pos;\n" +
  "  if (e4.eat(92)) {\n" +
  "    if (this.regexp_eatClassEscape(e4))\n" +
  "      return true;\n" +
  "    if (e4.switchU) {\n" +
  "      var s2 = e4.current();\n" +
  "      (99 === s2 || Oh(s2)) && e4.raise(\"Invalid class escape\"), e4.raise(\"Invalid escape\");\n" +
  "    }\n" +
  "    e4.pos = t2;\n" +
  "  }\n" +
  "  var i2 = e4.current();\n" +
  "  return 93 !== i2 && (e4.lastIntValue = i2, e4.advance(), true);\n" +
  "}, Ih.regexp_eatClassEscape = function(e4) {\n" +
  "  var t2 = e4.pos;\n" +
  "  if (e4.eat(98))\n" +
  "    return e4.lastIntValue = 8, true;\n" +
  "  if (e4.switchU && e4.eat(45))\n" +
  "    return e4.lastIntValue = 45, true;\n" +
  "  if (!e4.switchU && e4.eat(99)) {\n" +
  "    if (this.regexp_eatClassControlLetter(e4))\n" +
  "      return true;\n" +
  "    e4.pos = t2;\n" +
  "  }\n" +
  "  return this.regexp_eatCharacterClassEscape(e4) || this.regexp_eatCharacterEscape(e4);\n" +
  "}, Ih.regexp_classSetExpression = function(e4) {\n" +
  "  var t2, s2 = 1;\n" +
  "  if (this.regexp_eatClassSetRange(e4))\n" +
  "    ;\n" +
  "  else if (t2 = this.regexp_eatClassSetOperand(e4)) {\n" +
  "    2 === t2 && (s2 = 2);\n" +
  "    for (var i2 = e4.pos; e4.eatChars([38, 38]); )\n" +
  "      38 !== e4.current() && (t2 = this.regexp_eatClassSetOperand(e4)) ? 2 !== t2 && (s2 = 1) : e4.raise(\"Invalid character in character class\");\n" +
  "    if (i2 !== e4.pos)\n" +
  "      return s2;\n" +
  "    for (; e4.eatChars([45, 45]); )\n" +
  "      this.regexp_eatClassSetOperand(e4) || e4.raise(\"Invalid character in character class\");\n" +
  "    if (i2 !== e4.pos)\n" +
  "      return s2;\n" +
  "  } else\n" +
  "    e4.raise(\"Invalid character in character class\");\n" +
  "  for (; ; )\n" +
  "    if (!this.regexp_eatClassSetRange(e4)) {\n" +
  "      if (!(t2 = this.regexp_eatClassSetOperand(e4)))\n" +
  "        return s2;\n" +
  "      2 === t2 && (s2 = 2);\n" +
  "    }\n" +
  "}, Ih.regexp_eatClassSetRange = function(e4) {\n" +
  "  var t2 = e4.pos;\n" +
  "  if (this.regexp_eatClassSetCharacter(e4)) {\n" +
  "    var s2 = e4.lastIntValue;\n" +
  "    if (e4.eat(45) && this.regexp_eatClassSetCharacter(e4)) {\n" +
  "      var i2 = e4.lastIntValue;\n" +
  "      return -1 !== s2 && -1 !== i2 && s2 > i2 && e4.raise(\"Range out of order in character class\"), true;\n" +
  "    }\n" +
  "    e4.pos = t2;\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Ih.regexp_eatClassSetOperand = function(e4) {\n" +
  "  return this.regexp_eatClassSetCharacter(e4) ? 1 : this.regexp_eatClassStringDisjunction(e4) || this.regexp_eatNestedClass(e4);\n" +
  "}, Ih.regexp_eatNestedClass = function(e4) {\n" +
  "  var t2 = e4.pos;\n" +
  "  if (e4.eat(91)) {\n" +
  "    var s2 = e4.eat(94), i2 = this.regexp_classContents(e4);\n" +
  "    if (e4.eat(93))\n" +
  "      return s2 && 2 === i2 && e4.raise(\"Negated character class may contain strings\"), i2;\n" +
  "    e4.pos = t2;\n" +
  "  }\n" +
  "  if (e4.eat(92)) {\n" +
  "    var n2 = this.regexp_eatCharacterClassEscape(e4);\n" +
  "    if (n2)\n" +
  "      return n2;\n" +
  "    e4.pos = t2;\n" +
  "  }\n" +
  "  return null;\n" +
  "}, Ih.regexp_eatClassStringDisjunction = function(e4) {\n" +
  "  var t2 = e4.pos;\n" +
  "  if (e4.eatChars([92, 113])) {\n" +
  "    if (e4.eat(123)) {\n" +
  "      var s2 = this.regexp_classStringDisjunctionContents(e4);\n" +
  "      if (e4.eat(125))\n" +
  "        return s2;\n" +
  "    } else\n" +
  "      e4.raise(\"Invalid escape\");\n" +
  "    e4.pos = t2;\n" +
  "  }\n" +
  "  return null;\n" +
  "}, Ih.regexp_classStringDisjunctionContents = function(e4) {\n" +
  "  for (var t2 = this.regexp_classString(e4); e4.eat(124); )\n" +
  "    2 === this.regexp_classString(e4) && (t2 = 2);\n" +
  "  return t2;\n" +
  "}, Ih.regexp_classString = function(e4) {\n" +
  "  for (var t2 = 0; this.regexp_eatClassSetCharacter(e4); )\n" +
  "    t2++;\n" +
  "  return 1 === t2 ? 1 : 2;\n" +
  "}, Ih.regexp_eatClassSetCharacter = function(e4) {\n" +
  "  var t2 = e4.pos;\n" +
  "  if (e4.eat(92))\n" +
  "    return !(!this.regexp_eatCharacterEscape(e4) && !this.regexp_eatClassSetReservedPunctuator(e4)) || (e4.eat(98) ? (e4.lastIntValue = 8, true) : (e4.pos = t2, false));\n" +
  "  var s2 = e4.current();\n" +
  "  return !(s2 < 0 || s2 === e4.lookahead() && function(e5) {\n" +
  "    return 33 === e5 || e5 >= 35 && e5 <= 38 || e5 >= 42 && e5 <= 44 || 46 === e5 || e5 >= 58 && e5 <= 64 || 94 === e5 || 96 === e5 || 126 === e5;\n" +
  "  }(s2)) && (!function(e5) {\n" +
  "    return 40 === e5 || 41 === e5 || 45 === e5 || 47 === e5 || e5 >= 91 && e5 <= 93 || e5 >= 123 && e5 <= 125;\n" +
  "  }(s2) && (e4.advance(), e4.lastIntValue = s2, true));\n" +
  "}, Ih.regexp_eatClassSetReservedPunctuator = function(e4) {\n" +
  "  var t2 = e4.current();\n" +
  "  return !!function(e5) {\n" +
  "    return 33 === e5 || 35 === e5 || 37 === e5 || 38 === e5 || 44 === e5 || 45 === e5 || e5 >= 58 && e5 <= 62 || 64 === e5 || 96 === e5 || 126 === e5;\n" +
  "  }(t2) && (e4.lastIntValue = t2, e4.advance(), true);\n" +
  "}, Ih.regexp_eatClassControlLetter = function(e4) {\n" +
  "  var t2 = e4.current();\n" +
  "  return !(!_h(t2) && 95 !== t2) && (e4.lastIntValue = t2 % 32, e4.advance(), true);\n" +
  "}, Ih.regexp_eatHexEscapeSequence = function(e4) {\n" +
  "  var t2 = e4.pos;\n" +
  "  if (e4.eat(120)) {\n" +
  "    if (this.regexp_eatFixedHexDigits(e4, 2))\n" +
  "      return true;\n" +
  "    e4.switchU && e4.raise(\"Invalid escape\"), e4.pos = t2;\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Ih.regexp_eatDecimalDigits = function(e4) {\n" +
  "  var t2 = e4.pos, s2 = 0;\n" +
  "  for (e4.lastIntValue = 0; _h(s2 = e4.current()); )\n" +
  "    e4.lastIntValue = 10 * e4.lastIntValue + (s2 - 48), e4.advance();\n" +
  "  return e4.pos !== t2;\n" +
  "}, Ih.regexp_eatHexDigits = function(e4) {\n" +
  "  var t2 = e4.pos, s2 = 0;\n" +
  "  for (e4.lastIntValue = 0; Rh(s2 = e4.current()); )\n" +
  "    e4.lastIntValue = 16 * e4.lastIntValue + Mh(s2), e4.advance();\n" +
  "  return e4.pos !== t2;\n" +
  "}, Ih.regexp_eatLegacyOctalEscapeSequence = function(e4) {\n" +
  "  if (this.regexp_eatOctalDigit(e4)) {\n" +
  "    var t2 = e4.lastIntValue;\n" +
  "    if (this.regexp_eatOctalDigit(e4)) {\n" +
  "      var s2 = e4.lastIntValue;\n" +
  "      t2 <= 3 && this.regexp_eatOctalDigit(e4) ? e4.lastIntValue = 64 * t2 + 8 * s2 + e4.lastIntValue : e4.lastIntValue = 8 * t2 + s2;\n" +
  "    } else\n" +
  "      e4.lastIntValue = t2;\n" +
  "    return true;\n" +
  "  }\n" +
  "  return false;\n" +
  "}, Ih.regexp_eatOctalDigit = function(e4) {\n" +
  "  var t2 = e4.current();\n" +
  "  return Oh(t2) ? (e4.lastIntValue = t2 - 48, e4.advance(), true) : (e4.lastIntValue = 0, false);\n" +
  "}, Ih.regexp_eatFixedHexDigits = function(e4, t2) {\n" +
  "  var s2 = e4.pos;\n" +
  "  e4.lastIntValue = 0;\n" +
  "  for (var i2 = 0; i2 < t2; ++i2) {\n" +
  "    var n2 = e4.current();\n" +
  "    if (!Rh(n2))\n" +
  "      return e4.pos = s2, false;\n" +
  "    e4.lastIntValue = 16 * e4.lastIntValue + Mh(n2), e4.advance();\n" +
  "  }\n" +
  "  return true;\n" +
  "};\n" +
  "var Dh = function(e4) {\n" +
  "  this.type = e4.type, this.value = e4.value, this.start = e4.start, this.end = e4.end, e4.options.locations && (this.loc = new Nc(e4, e4.startLoc, e4.endLoc)), e4.options.ranges && (this.range = [e4.start, e4.end]);\n" +
  "}, Lh = Tc.prototype;\n" +
  "function Th(e4) {\n" +
  "  return \"function\" != typeof BigInt ? null : BigInt(e4.replace(/_/g, \"\"));\n" +
  "}\n" +
  "Lh.next = function(e4) {\n" +
  "  !e4 && this.type.keyword && this.containsEsc && this.raiseRecoverable(this.start, \"Escape sequence in keyword \" + this.type.keyword), this.options.onToken && this.options.onToken(new Dh(this)), this.lastTokEnd = this.end, this.lastTokStart = this.start, this.lastTokEndLoc = this.endLoc, this.lastTokStartLoc = this.startLoc, this.nextToken();\n" +
  "}, Lh.getToken = function() {\n" +
  "  return this.next(), new Dh(this);\n" +
  "}, \"undefined\" != typeof Symbol && (Lh[Symbol.iterator] = function() {\n" +
  "  var e4 = this;\n" +
  "  return { next: function() {\n" +
  "    var t2 = e4.getToken();\n" +
  "    return { done: t2.type === fc.eof, value: t2 };\n" +
  "  } };\n" +
  "}), Lh.nextToken = function() {\n" +
  "  var e4 = this.curContext();\n" +
  "  return e4 && e4.preserveSpace || this.skipSpace(), this.start = this.pos, this.options.locations && (this.startLoc = this.curPosition()), this.pos >= this.input.length ? this.finishToken(fc.eof) : e4.override ? e4.override(this) : void this.readToken(this.fullCharCodeAtPos());\n" +
  "}, Lh.readToken = function(e4) {\n" +
  "  return oc(e4, this.options.ecmaVersion >= 6) || 92 === e4 ? this.readWord() : this.getTokenFromCode(e4);\n" +
  "}, Lh.fullCharCodeAtPos = function() {\n" +
  "  var e4 = this.input.charCodeAt(this.pos);\n" +
  "  if (e4 <= 55295 || e4 >= 56320)\n" +
  "    return e4;\n" +
  "  var t2 = this.input.charCodeAt(this.pos + 1);\n" +
  "  return t2 <= 56319 || t2 >= 57344 ? e4 : (e4 << 10) + t2 - 56613888;\n" +
  "}, Lh.skipBlockComment = function() {\n" +
  "  var e4 = this.options.onComment && this.curPosition(), t2 = this.pos, s2 = this.input.indexOf(\"*/\", this.pos += 2);\n" +
  "  if (-1 === s2 && this.raise(this.pos - 2, \"Unterminated comment\"), this.pos = s2 + 2, this.options.locations)\n" +
  "    for (var i2 = void 0, n2 = t2; (i2 = xc(this.input, n2, this.pos)) > -1; )\n" +
  "      ++this.curLine, n2 = this.lineStart = i2;\n" +
  "  this.options.onComment && this.options.onComment(true, this.input.slice(t2 + 2, s2), t2, this.pos, e4, this.curPosition());\n" +
  "}, Lh.skipLineComment = function(e4) {\n" +
  "  for (var t2 = this.pos, s2 = this.options.onComment && this.curPosition(), i2 = this.input.charCodeAt(this.pos += e4); this.pos < this.input.length && !yc(i2); )\n" +
  "    i2 = this.input.charCodeAt(++this.pos);\n" +
  "  this.options.onComment && this.options.onComment(false, this.input.slice(t2 + e4, this.pos), t2, this.pos, s2, this.curPosition());\n" +
  "}, Lh.skipSpace = function() {\n" +
  "  e:\n" +
  "    for (; this.pos < this.input.length; ) {\n" +
  "      var e4 = this.input.charCodeAt(this.pos);\n" +
  "      switch (e4) {\n" +
  "        case 32:\n" +
  "        case 160:\n" +
  "          ++this.pos;\n" +
  "          break;\n" +
  "        case 13:\n" +
  "          10 === this.input.charCodeAt(this.pos + 1) && ++this.pos;\n" +
  "        case 10:\n" +
  "        case 8232:\n" +
  "        case 8233:\n" +
  "          ++this.pos, this.options.locations && (++this.curLine, this.lineStart = this.pos);\n" +
  "          break;\n" +
  "        case 47:\n" +
  "          switch (this.input.charCodeAt(this.pos + 1)) {\n" +
  "            case 42:\n" +
  "              this.skipBlockComment();\n" +
  "              break;\n" +
  "            case 47:\n" +
  "              this.skipLineComment(2);\n" +
  "              break;\n" +
  "            default:\n" +
  "              break e;\n" +
  "          }\n" +
  "          break;\n" +
  "        default:\n" +
  "          if (!(e4 > 8 && e4 < 14 || e4 >= 5760 && Ec.test(String.fromCharCode(e4))))\n" +
  "            break e;\n" +
  "          ++this.pos;\n" +
  "      }\n" +
  "    }\n" +
  "}, Lh.finishToken = function(e4, t2) {\n" +
  "  this.end = this.pos, this.options.locations && (this.endLoc = this.curPosition());\n" +
  "  var s2 = this.type;\n" +
  "  this.type = e4, this.value = t2, this.updateContext(s2);\n" +
  "}, Lh.readToken_dot = function() {\n" +
  "  var e4 = this.input.charCodeAt(this.pos + 1);\n" +
  "  if (e4 >= 48 && e4 <= 57)\n" +
  "    return this.readNumber(true);\n" +
  "  var t2 = this.input.charCodeAt(this.pos + 2);\n" +
  "  return this.options.ecmaVersion >= 6 && 46 === e4 && 46 === t2 ? (this.pos += 3, this.finishToken(fc.ellipsis)) : (++this.pos, this.finishToken(fc.dot));\n" +
  "}, Lh.readToken_slash = function() {\n" +
  "  var e4 = this.input.charCodeAt(this.pos + 1);\n" +
  "  return this.exprAllowed ? (++this.pos, this.readRegexp()) : 61 === e4 ? this.finishOp(fc.assign, 2) : this.finishOp(fc.slash, 1);\n" +
  "}, Lh.readToken_mult_modulo_exp = function(e4) {\n" +
  "  var t2 = this.input.charCodeAt(this.pos + 1), s2 = 1, i2 = 42 === e4 ? fc.star : fc.modulo;\n" +
  "  return this.options.ecmaVersion >= 7 && 42 === e4 && 42 === t2 && (++s2, i2 = fc.starstar, t2 = this.input.charCodeAt(this.pos + 2)), 61 === t2 ? this.finishOp(fc.assign, s2 + 1) : this.finishOp(i2, s2);\n" +
  "}, Lh.readToken_pipe_amp = function(e4) {\n" +
  "  var t2 = this.input.charCodeAt(this.pos + 1);\n" +
  "  if (t2 === e4) {\n" +
  "    if (this.options.ecmaVersion >= 12) {\n" +
  "      if (61 === this.input.charCodeAt(this.pos + 2))\n" +
  "        return this.finishOp(fc.assign, 3);\n" +
  "    }\n" +
  "    return this.finishOp(124 === e4 ? fc.logicalOR : fc.logicalAND, 2);\n" +
  "  }\n" +
  "  return 61 === t2 ? this.finishOp(fc.assign, 2) : this.finishOp(124 === e4 ? fc.bitwiseOR : fc.bitwiseAND, 1);\n" +
  "}, Lh.readToken_caret = function() {\n" +
  "  return 61 === this.input.charCodeAt(this.pos + 1) ? this.finishOp(fc.assign, 2) : this.finishOp(fc.bitwiseXOR, 1);\n" +
  "}, Lh.readToken_plus_min = function(e4) {\n" +
  "  var t2 = this.input.charCodeAt(this.pos + 1);\n" +
  "  return t2 === e4 ? 45 !== t2 || this.inModule || 62 !== this.input.charCodeAt(this.pos + 2) || 0 !== this.lastTokEnd && !mc.test(this.input.slice(this.lastTokEnd, this.pos)) ? this.finishOp(fc.incDec, 2) : (this.skipLineComment(3), this.skipSpace(), this.nextToken()) : 61 === t2 ? this.finishOp(fc.assign, 2) : this.finishOp(fc.plusMin, 1);\n" +
  "}, Lh.readToken_lt_gt = function(e4) {\n" +
  "  var t2 = this.input.charCodeAt(this.pos + 1), s2 = 1;\n" +
  "  return t2 === e4 ? (s2 = 62 === e4 && 62 === this.input.charCodeAt(this.pos + 2) ? 3 : 2, 61 === this.input.charCodeAt(this.pos + s2) ? this.finishOp(fc.assign, s2 + 1) : this.finishOp(fc.bitShift, s2)) : 33 !== t2 || 60 !== e4 || this.inModule || 45 !== this.input.charCodeAt(this.pos + 2) || 45 !== this.input.charCodeAt(this.pos + 3) ? (61 === t2 && (s2 = 2), this.finishOp(fc.relational, s2)) : (this.skipLineComment(4), this.skipSpace(), this.nextToken());\n" +
  "}, Lh.readToken_eq_excl = function(e4) {\n" +
  "  var t2 = this.input.charCodeAt(this.pos + 1);\n" +
  "  return 61 === t2 ? this.finishOp(fc.equality, 61 === this.input.charCodeAt(this.pos + 2) ? 3 : 2) : 61 === e4 && 62 === t2 && this.options.ecmaVersion >= 6 ? (this.pos += 2, this.finishToken(fc.arrow)) : this.finishOp(61 === e4 ? fc.eq : fc.prefix, 1);\n" +
  "}, Lh.readToken_question = function() {\n" +
  "  var e4 = this.options.ecmaVersion;\n" +
  "  if (e4 >= 11) {\n" +
  "    var t2 = this.input.charCodeAt(this.pos + 1);\n" +
  "    if (46 === t2) {\n" +
  "      var s2 = this.input.charCodeAt(this.pos + 2);\n" +
  "      if (s2 < 48 || s2 > 57)\n" +
  "        return this.finishOp(fc.questionDot, 2);\n" +
  "    }\n" +
  "    if (63 === t2) {\n" +
  "      if (e4 >= 12) {\n" +
  "        if (61 === this.input.charCodeAt(this.pos + 2))\n" +
  "          return this.finishOp(fc.assign, 3);\n" +
  "      }\n" +
  "      return this.finishOp(fc.coalesce, 2);\n" +
  "    }\n" +
  "  }\n" +
  "  return this.finishOp(fc.question, 1);\n" +
  "}, Lh.readToken_numberSign = function() {\n" +
  "  var e4 = 35;\n" +
  "  if (this.options.ecmaVersion >= 13 && (++this.pos, oc(e4 = this.fullCharCodeAtPos(), true) || 92 === e4))\n" +
  "    return this.finishToken(fc.privateId, this.readWord1());\n" +
  "  this.raise(this.pos, \"Unexpected character '\" + Pc(e4) + \"'\");\n" +
  "}, Lh.getTokenFromCode = function(e4) {\n" +
  "  switch (e4) {\n" +
  "    case 46:\n" +
  "      return this.readToken_dot();\n" +
  "    case 40:\n" +
  "      return ++this.pos, this.finishToken(fc.parenL);\n" +
  "    case 41:\n" +
  "      return ++this.pos, this.finishToken(fc.parenR);\n" +
  "    case 59:\n" +
  "      return ++this.pos, this.finishToken(fc.semi);\n" +
  "    case 44:\n" +
  "      return ++this.pos, this.finishToken(fc.comma);\n" +
  "    case 91:\n" +
  "      return ++this.pos, this.finishToken(fc.bracketL);\n" +
  "    case 93:\n" +
  "      return ++this.pos, this.finishToken(fc.bracketR);\n" +
  "    case 123:\n" +
  "      return ++this.pos, this.finishToken(fc.braceL);\n" +
  "    case 125:\n" +
  "      return ++this.pos, this.finishToken(fc.braceR);\n" +
  "    case 58:\n" +
  "      return ++this.pos, this.finishToken(fc.colon);\n" +
  "    case 96:\n" +
  "      if (this.options.ecmaVersion < 6)\n" +
  "        break;\n" +
  "      return ++this.pos, this.finishToken(fc.backQuote);\n" +
  "    case 48:\n" +
  "      var t2 = this.input.charCodeAt(this.pos + 1);\n" +
  "      if (120 === t2 || 88 === t2)\n" +
  "        return this.readRadixNumber(16);\n" +
  "      if (this.options.ecmaVersion >= 6) {\n" +
  "        if (111 === t2 || 79 === t2)\n" +
  "          return this.readRadixNumber(8);\n" +
  "        if (98 === t2 || 66 === t2)\n" +
  "          return this.readRadixNumber(2);\n" +
  "      }\n" +
  "    case 49:\n" +
  "    case 50:\n" +
  "    case 51:\n" +
  "    case 52:\n" +
  "    case 53:\n" +
  "    case 54:\n" +
  "    case 55:\n" +
  "    case 56:\n" +
  "    case 57:\n" +
  "      return this.readNumber(false);\n" +
  "    case 34:\n" +
  "    case 39:\n" +
  "      return this.readString(e4);\n" +
  "    case 47:\n" +
  "      return this.readToken_slash();\n" +
  "    case 37:\n" +
  "    case 42:\n" +
  "      return this.readToken_mult_modulo_exp(e4);\n" +
  "    case 124:\n" +
  "    case 38:\n" +
  "      return this.readToken_pipe_amp(e4);\n" +
  "    case 94:\n" +
  "      return this.readToken_caret();\n" +
  "    case 43:\n" +
  "    case 45:\n" +
  "      return this.readToken_plus_min(e4);\n" +
  "    case 60:\n" +
  "    case 62:\n" +
  "      return this.readToken_lt_gt(e4);\n" +
  "    case 61:\n" +
  "    case 33:\n" +
  "      return this.readToken_eq_excl(e4);\n" +
  "    case 63:\n" +
  "      return this.readToken_question();\n" +
  "    case 126:\n" +
  "      return this.finishOp(fc.prefix, 1);\n" +
  "    case 35:\n" +
  "      return this.readToken_numberSign();\n" +
  "  }\n" +
  "  this.raise(this.pos, \"Unexpected character '\" + Pc(e4) + \"'\");\n" +
  "}, Lh.finishOp = function(e4, t2) {\n" +
  "  var s2 = this.input.slice(this.pos, this.pos + t2);\n" +
  "  return this.pos += t2, this.finishToken(e4, s2);\n" +
  "}, Lh.readRegexp = function() {\n" +
  "  for (var e4, t2, s2 = this.pos; ; ) {\n" +
  "    this.pos >= this.input.length && this.raise(s2, \"Unterminated regular expression\");\n" +
  "    var i2 = this.input.charAt(this.pos);\n" +
  "    if (mc.test(i2) && this.raise(s2, \"Unterminated regular expression\"), e4)\n" +
  "      e4 = false;\n" +
  "    else {\n" +
  "      if (\"[\" === i2)\n" +
  "        t2 = true;\n" +
  "      else if (\"]\" === i2 && t2)\n" +
  "        t2 = false;\n" +
  "      else if (\"/\" === i2 && !t2)\n" +
  "        break;\n" +
  "      e4 = \"\\\\\" === i2;\n" +
  "    }\n" +
  "    ++this.pos;\n" +
  "  }\n" +
  "  var n2 = this.input.slice(s2, this.pos);\n" +
  "  ++this.pos;\n" +
  "  var r2 = this.pos, o2 = this.readWord1();\n" +
  "  this.containsEsc && this.unexpected(r2);\n" +
  "  var a2 = this.regexpState || (this.regexpState = new wh(this));\n" +
  "  a2.reset(s2, n2, o2), this.validateRegExpFlags(a2), this.validateRegExpPattern(a2);\n" +
  "  var l2 = null;\n" +
  "  try {\n" +
  "    l2 = new RegExp(n2, o2);\n" +
  "  } catch (e5) {\n" +
  "  }\n" +
  "  return this.finishToken(fc.regexp, { pattern: n2, flags: o2, value: l2 });\n" +
  "}, Lh.readInt = function(e4, t2, s2) {\n" +
  "  for (var i2 = this.options.ecmaVersion >= 12 && void 0 === t2, n2 = s2 && 48 === this.input.charCodeAt(this.pos), r2 = this.pos, o2 = 0, a2 = 0, l2 = 0, c2 = null == t2 ? 1 / 0 : t2; l2 < c2; ++l2, ++this.pos) {\n" +
  "    var h2 = this.input.charCodeAt(this.pos), u2 = void 0;\n" +
  "    if (i2 && 95 === h2)\n" +
  "      n2 && this.raiseRecoverable(this.pos, \"Numeric separator is not allowed in legacy octal numeric literals\"), 95 === a2 && this.raiseRecoverable(this.pos, \"Numeric separator must be exactly one underscore\"), 0 === l2 && this.raiseRecoverable(this.pos, \"Numeric separator is not allowed at the first of digits\"), a2 = h2;\n" +
  "    else {\n" +
  "      if ((u2 = h2 >= 97 ? h2 - 97 + 10 : h2 >= 65 ? h2 - 65 + 10 : h2 >= 48 && h2 <= 57 ? h2 - 48 : 1 / 0) >= e4)\n" +
  "        break;\n" +
  "      a2 = h2, o2 = o2 * e4 + u2;\n" +
  "    }\n" +
  "  }\n" +
  "  return i2 && 95 === a2 && this.raiseRecoverable(this.pos - 1, \"Numeric separator is not allowed at the last of digits\"), this.pos === r2 || null != t2 && this.pos - r2 !== t2 ? null : o2;\n" +
  "}, Lh.readRadixNumber = function(e4) {\n" +
  "  var t2 = this.pos;\n" +
  "  this.pos += 2;\n" +
  "  var s2 = this.readInt(e4);\n" +
  "  return null == s2 && this.raise(this.start + 2, \"Expected number in radix \" + e4), this.options.ecmaVersion >= 11 && 110 === this.input.charCodeAt(this.pos) ? (s2 = Th(this.input.slice(t2, this.pos)), ++this.pos) : oc(this.fullCharCodeAtPos()) && this.raise(this.pos, \"Identifier directly after number\"), this.finishToken(fc.num, s2);\n" +
  "}, Lh.readNumber = function(e4) {\n" +
  "  var t2 = this.pos;\n" +
  "  e4 || null !== this.readInt(10, void 0, true) || this.raise(t2, \"Invalid number\");\n" +
  "  var s2 = this.pos - t2 >= 2 && 48 === this.input.charCodeAt(t2);\n" +
  "  s2 && this.strict && this.raise(t2, \"Invalid number\");\n" +
  "  var i2 = this.input.charCodeAt(this.pos);\n" +
  "  if (!s2 && !e4 && this.options.ecmaVersion >= 11 && 110 === i2) {\n" +
  "    var n2 = Th(this.input.slice(t2, this.pos));\n" +
  "    return ++this.pos, oc(this.fullCharCodeAtPos()) && this.raise(this.pos, \"Identifier directly after number\"), this.finishToken(fc.num, n2);\n" +
  "  }\n" +
  "  s2 && /[89]/.test(this.input.slice(t2, this.pos)) && (s2 = false), 46 !== i2 || s2 || (++this.pos, this.readInt(10), i2 = this.input.charCodeAt(this.pos)), 69 !== i2 && 101 !== i2 || s2 || (43 !== (i2 = this.input.charCodeAt(++this.pos)) && 45 !== i2 || ++this.pos, null === this.readInt(10) && this.raise(t2, \"Invalid number\")), oc(this.fullCharCodeAtPos()) && this.raise(this.pos, \"Identifier directly after number\");\n" +
  "  var r2, o2 = (r2 = this.input.slice(t2, this.pos), s2 ? parseInt(r2, 8) : parseFloat(r2.replace(/_/g, \"\")));\n" +
  "  return this.finishToken(fc.num, o2);\n" +
  "}, Lh.readCodePoint = function() {\n" +
  "  var e4;\n" +
  "  if (123 === this.input.charCodeAt(this.pos)) {\n" +
  "    this.options.ecmaVersion < 6 && this.unexpected();\n" +
  "    var t2 = ++this.pos;\n" +
  "    e4 = this.readHexChar(this.input.indexOf(\"}\", this.pos) - this.pos), ++this.pos, e4 > 1114111 && this.invalidStringToken(t2, \"Code point out of bounds\");\n" +
  "  } else\n" +
  "    e4 = this.readHexChar(4);\n" +
  "  return e4;\n" +
  "}, Lh.readString = function(e4) {\n" +
  "  for (var t2 = \"\", s2 = ++this.pos; ; ) {\n" +
  "    this.pos >= this.input.length && this.raise(this.start, \"Unterminated string constant\");\n" +
  "    var i2 = this.input.charCodeAt(this.pos);\n" +
  "    if (i2 === e4)\n" +
  "      break;\n" +
  "    92 === i2 ? (t2 += this.input.slice(s2, this.pos), t2 += this.readEscapedChar(false), s2 = this.pos) : 8232 === i2 || 8233 === i2 ? (this.options.ecmaVersion < 10 && this.raise(this.start, \"Unterminated string constant\"), ++this.pos, this.options.locations && (this.curLine++, this.lineStart = this.pos)) : (yc(i2) && this.raise(this.start, \"Unterminated string constant\"), ++this.pos);\n" +
  "  }\n" +
  "  return t2 += this.input.slice(s2, this.pos++), this.finishToken(fc.string, t2);\n" +
  "};\n" +
  "var Vh = {};\n" +
  "Lh.tryReadTemplateToken = function() {\n" +
  "  this.inTemplateElement = true;\n" +
  "  try {\n" +
  "    this.readTmplToken();\n" +
  "  } catch (e4) {\n" +
  "    if (e4 !== Vh)\n" +
  "      throw e4;\n" +
  "    this.readInvalidTemplateToken();\n" +
  "  }\n" +
  "  this.inTemplateElement = false;\n" +
  "}, Lh.invalidStringToken = function(e4, t2) {\n" +
  "  if (this.inTemplateElement && this.options.ecmaVersion >= 9)\n" +
  "    throw Vh;\n" +
  "  this.raise(e4, t2);\n" +
  "}, Lh.readTmplToken = function() {\n" +
  "  for (var e4 = \"\", t2 = this.pos; ; ) {\n" +
  "    this.pos >= this.input.length && this.raise(this.start, \"Unterminated template\");\n" +
  "    var s2 = this.input.charCodeAt(this.pos);\n" +
  "    if (96 === s2 || 36 === s2 && 123 === this.input.charCodeAt(this.pos + 1))\n" +
  "      return this.pos !== this.start || this.type !== fc.template && this.type !== fc.invalidTemplate ? (e4 += this.input.slice(t2, this.pos), this.finishToken(fc.template, e4)) : 36 === s2 ? (this.pos += 2, this.finishToken(fc.dollarBraceL)) : (++this.pos, this.finishToken(fc.backQuote));\n" +
  "    if (92 === s2)\n" +
  "      e4 += this.input.slice(t2, this.pos), e4 += this.readEscapedChar(true), t2 = this.pos;\n" +
  "    else if (yc(s2)) {\n" +
  "      switch (e4 += this.input.slice(t2, this.pos), ++this.pos, s2) {\n" +
  "        case 13:\n" +
  "          10 === this.input.charCodeAt(this.pos) && ++this.pos;\n" +
  "        case 10:\n" +
  "          e4 += \"\\n\";\n" +
  "          break;\n" +
  "        default:\n" +
  "          e4 += String.fromCharCode(s2);\n" +
  "      }\n" +
  "      this.options.locations && (++this.curLine, this.lineStart = this.pos), t2 = this.pos;\n" +
  "    } else\n" +
  "      ++this.pos;\n" +
  "  }\n" +
  "}, Lh.readInvalidTemplateToken = function() {\n" +
  "  for (; this.pos < this.input.length; this.pos++)\n" +
  "    switch (this.input[this.pos]) {\n" +
  "      case \"\\\\\":\n" +
  "        ++this.pos;\n" +
  "        break;\n" +
  "      case \"\u{24}\":\n" +
  "        if (\"{\" !== this.input[this.pos + 1])\n" +
  "          break;\n" +
  "      case \"`\":\n" +
  "        return this.finishToken(fc.invalidTemplate, this.input.slice(this.start, this.pos));\n" +
  "    }\n" +
  "  this.raise(this.start, \"Unterminated template\");\n" +
  "}, Lh.readEscapedChar = function(e4) {\n" +
  "  var t2 = this.input.charCodeAt(++this.pos);\n" +
  "  switch (++this.pos, t2) {\n" +
  "    case 110:\n" +
  "      return \"\\n\";\n" +
  "    case 114:\n" +
  "      return \"\\r\";\n" +
  "    case 120:\n" +
  "      return String.fromCharCode(this.readHexChar(2));\n" +
  "    case 117:\n" +
  "      return Pc(this.readCodePoint());\n" +
  "    case 116:\n" +
  "      return \"	\";\n" +
  "    case 98:\n" +
  "      return \"\\b\";\n" +
  "    case 118:\n" +
  "      return \"\\v\";\n" +
  "    case 102:\n" +
  "      return \"\\f\";\n" +
  "    case 13:\n" +
  "      10 === this.input.charCodeAt(this.pos) && ++this.pos;\n" +
  "    case 10:\n" +
  "      return this.options.locations && (this.lineStart = this.pos, ++this.curLine), \"\";\n" +
  "    case 56:\n" +
  "    case 57:\n" +
  "      if (this.strict && this.invalidStringToken(this.pos - 1, \"Invalid escape sequence\"), e4) {\n" +
  "        var s2 = this.pos - 1;\n" +
  "        this.invalidStringToken(s2, \"Invalid escape sequence in template string\");\n" +
  "      }\n" +
  "    default:\n" +
  "      if (t2 >= 48 && t2 <= 55) {\n" +
  "        var i2 = this.input.substr(this.pos - 1, 3).match(/^[0-7]+/)[0], n2 = parseInt(i2, 8);\n" +
  "        return n2 > 255 && (i2 = i2.slice(0, -1), n2 = parseInt(i2, 8)), this.pos += i2.length - 1, t2 = this.input.charCodeAt(this.pos), \"0\" === i2 && 56 !== t2 && 57 !== t2 || !this.strict && !e4 || this.invalidStringToken(this.pos - 1 - i2.length, e4 ? \"Octal literal in template string\" : \"Octal literal in strict mode\"), String.fromCharCode(n2);\n" +
  "      }\n" +
  "      return yc(t2) ? \"\" : String.fromCharCode(t2);\n" +
  "  }\n" +
  "}, Lh.readHexChar = function(e4) {\n" +
  "  var t2 = this.pos, s2 = this.readInt(16, e4);\n" +
  "  return null === s2 && this.invalidStringToken(t2, \"Bad character escape sequence\"), s2;\n" +
  "}, Lh.readWord1 = function() {\n" +
  "  this.containsEsc = false;\n" +
  "  for (var e4 = \"\", t2 = true, s2 = this.pos, i2 = this.options.ecmaVersion >= 6; this.pos < this.input.length; ) {\n" +
  "    var n2 = this.fullCharCodeAtPos();\n" +
  "    if (ac(n2, i2))\n" +
  "      this.pos += n2 <= 65535 ? 1 : 2;\n" +
  "    else {\n" +
  "      if (92 !== n2)\n" +
  "        break;\n" +
  "      this.containsEsc = true, e4 += this.input.slice(s2, this.pos);\n" +
  "      var r2 = this.pos;\n" +
  "      117 !== this.input.charCodeAt(++this.pos) && this.invalidStringToken(this.pos, \"Expecting Unicode escape sequence \\\\uXXXX\"), ++this.pos;\n" +
  "      var o2 = this.readCodePoint();\n" +
  "      (t2 ? oc : ac)(o2, i2) || this.invalidStringToken(r2, \"Invalid Unicode escape\"), e4 += Pc(o2), s2 = this.pos;\n" +
  "    }\n" +
  "    t2 = false;\n" +
  "  }\n" +
  "  return e4 + this.input.slice(s2, this.pos);\n" +
  "}, Lh.readWord = function() {\n" +
  "  var e4 = this.readWord1(), t2 = fc.name;\n" +
  "  return this.keywords.test(e4) && (t2 = dc[e4]), this.finishToken(t2, e4);\n" +
  "};\n" +
  "var Bh = \"8.10.0\";\n" +
  "Tc.acorn = { Parser: Tc, version: Bh, defaultOptions: Rc, Position: \u{24}c, SourceLocation: Nc, getLineInfo: _c, Node: oh, TokenType: lc, tokTypes: fc, keywordTypes: dc, TokContext: Qc, tokContexts: Zc, isIdentifierChar: ac, isIdentifierStart: oc, Token: Dh, isNewLine: yc, lineBreak: mc, lineBreakG: gc, nonASCIIwhitespace: Ec };\n" +
  "var zh = Object.freeze({ __proto__: null, Node: oh, Parser: Tc, Position: \u{24}c, SourceLocation: Nc, TokContext: Qc, Token: Dh, TokenType: lc, defaultOptions: Rc, getLineInfo: _c, isIdentifierChar: ac, isIdentifierStart: oc, isNewLine: yc, keywordTypes: dc, lineBreak: mc, lineBreakG: gc, nonASCIIwhitespace: Ec, parse: function(e4, t2) {\n" +
  "  return Tc.parse(e4, t2);\n" +
  "}, parseExpressionAt: function(e4, t2, s2) {\n" +
  "  return Tc.parseExpressionAt(e4, t2, s2);\n" +
  "}, tokContexts: Zc, tokTypes: fc, tokenizer: function(e4, t2) {\n" +
  "  return Tc.tokenizer(e4, t2);\n" +
  "}, version: Bh });\n" +
  "const Fh = (e4) => () => Qe(function(e5) {\n" +
  "  return { code: \"NO_FS_IN_BROWSER\", message: `Cannot access the file system (via \"\u{24}{e5}\") when using the browser build of Rollup. Make sure you supply a plugin with custom resolveId and load hooks to Rollup.`, url: De(\"plugin-development/#a-simple-example\") };\n" +
  "}(e4)), jh = Fh(\"fs.mkdir\"), Uh = Fh(\"fs.readFile\"), Gh = Fh(\"fs.writeFile\");\n" +
  "async function Wh(e4, t2, s2, i2, n2, r2, o2, a2, l2) {\n" +
  "  const c2 = await function(e5, t3, s3, i3, n3, r3, o3, a3) {\n" +
  "    let l3 = null, c3 = null;\n" +
  "    if (n3) {\n" +
  "      l3 = /* @__PURE__ */ new Set();\n" +
  "      for (const s4 of n3)\n" +
  "        e5 === s4.source && t3 === s4.importer && l3.add(s4.plugin);\n" +
  "      c3 = (e6, t4) => ({ ...e6, resolve: (e7, s4, { assertions: r4, custom: o4, isEntry: a4, skipSelf: l4 } = me) => i3(e7, s4, o4, a4, r4 || ge, l4 ? [...n3, { importer: s4, plugin: t4, source: e7 }] : n3) });\n" +
  "    }\n" +
  "    return s3.hookFirstAndGetPlugin(\"resolveId\", [e5, t3, { assertions: a3, custom: r3, isEntry: o3 }], c3, l3);\n" +
  "  }(e4, t2, i2, n2, r2, o2, a2, l2);\n" +
  "  return null == c2 ? Fh(\"path.resolve\")() : c2[0];\n" +
  "}\n" +
  "const qh = \"at position \", Hh = \"at output position \";\n" +
  "const Kh = { delete: () => false, get() {\n" +
  "}, has: () => false, set() {\n" +
  "} };\n" +
  "function Yh(e4) {\n" +
  "  return e4.startsWith(qh) || e4.startsWith(Hh) ? Qe({ code: tt, message: \"A plugin is trying to use the Rollup cache but is not declaring a plugin name or cacheKey.\" }) : Qe({ code: at, message: `The plugin name \u{24}{e4} is being used twice in the same build. Plugin names must be distinct or provide a cacheKey (please post an issue to the plugin if you are a plugin user).` });\n" +
  "}\n" +
  "const Xh = (e4, t2, s2 = tu) => {\n" +
  "  const { onwarn: i2, onLog: n2 } = e4, r2 = Qh(s2, i2);\n" +
  "  if (n2) {\n" +
  "    const e5 = we[t2];\n" +
  "    return (t3, s3) => n2(t3, Zh(s3), (t4, s4) => {\n" +
  "      if (\"error\" === t4)\n" +
  "        return Qe(Jh(s4));\n" +
  "      we[t4] >= e5 && r2(t4, Jh(s4));\n" +
  "    });\n" +
  "  }\n" +
  "  return r2;\n" +
  "}, Qh = (e4, t2) => t2 ? (s2, i2) => {\n" +
  "  s2 === Ae ? t2(Zh(i2), (t3) => e4(Ae, Jh(t3))) : e4(s2, i2);\n" +
  "} : e4, Zh = (e4) => (Object.defineProperty(e4, \"toString\", { value: () => eu(e4), writable: true }), e4), Jh = (e4) => \"string\" == typeof e4 ? { message: e4 } : \"function\" == typeof e4 ? Jh(e4()) : e4, eu = (e4) => {\n" +
  "  let t2 = \"\";\n" +
  "  return e4.plugin && (t2 += `(\u{24}{e4.plugin} plugin) `), e4.loc && (t2 += `\u{24}{V(e4.loc.file)} (\u{24}{e4.loc.line}:\u{24}{e4.loc.column}) `), t2 + e4.message;\n" +
  "}, tu = (e4, t2) => {\n" +
  "  const s2 = eu(t2);\n" +
  "  switch (e4) {\n" +
  "    case Ae:\n" +
  "      return console.warn(s2);\n" +
  "    case Ie:\n" +
  "      return console.debug(s2);\n" +
  "    default:\n" +
  "      return console.info(s2);\n" +
  "  }\n" +
  "};\n" +
  "function su(e4, t2, s2, i2, n2 = /\u{24}./) {\n" +
  "  const r2 = new Set(t2), o2 = Object.keys(e4).filter((e5) => !(r2.has(e5) || n2.test(e5)));\n" +
  "  o2.length > 0 && i2(Ae, function(e5, t3, s3) {\n" +
  "    return { code: \u{24}t, message: `Unknown \u{24}{e5}: \u{24}{t3.join(\", \")}. Allowed options: \u{24}{s3.join(\", \")}` };\n" +
  "  }(s2, o2, [...r2].sort()));\n" +
  "}\n" +
  "const iu = { recommended: { annotations: true, correctVarValueBeforeDeclaration: false, manualPureFunctions: ye, moduleSideEffects: () => true, propertyReadSideEffects: true, tryCatchDeoptimization: true, unknownGlobalSideEffects: false }, safest: { annotations: true, correctVarValueBeforeDeclaration: true, manualPureFunctions: ye, moduleSideEffects: () => true, propertyReadSideEffects: true, tryCatchDeoptimization: true, unknownGlobalSideEffects: true }, smallest: { annotations: true, correctVarValueBeforeDeclaration: false, manualPureFunctions: ye, moduleSideEffects: () => false, propertyReadSideEffects: false, tryCatchDeoptimization: false, unknownGlobalSideEffects: false } }, nu = { es2015: { arrowFunctions: true, constBindings: true, objectShorthand: true, reservedNamesAsProps: true, symbols: true }, es5: { arrowFunctions: false, constBindings: false, objectShorthand: false, reservedNamesAsProps: true, symbols: false } }, ru = (e4, t2, s2, i2, n2) => {\n" +
  "  const r2 = e4 == null ? void 0 : e4.preset;\n" +
  "  if (r2) {\n" +
  "    const n3 = t2[r2];\n" +
  "    if (n3)\n" +
  "      return { ...n3, ...e4 };\n" +
  "    Qe(jt(`\u{24}{s2}.preset`, i2, `valid values are \u{24}{Oe(Object.keys(t2))}`, r2));\n" +
  "  }\n" +
  "  return ((e5, t3, s3, i3) => (n3) => {\n" +
  "    if (\"string\" == typeof n3) {\n" +
  "      const r3 = e5[n3];\n" +
  "      if (r3)\n" +
  "        return r3;\n" +
  "      Qe(jt(t3, s3, `valid values are \u{24}{i3}\u{24}{Oe(Object.keys(e5))}. You can also supply an object for more fine-grained control`, n3));\n" +
  "    }\n" +
  "    return ((e6) => e6 && \"object\" == typeof e6 ? e6 : {})(n3);\n" +
  "  })(t2, s2, i2, n2)(e4);\n" +
  "}, ou = async (e4) => (await async function(e5) {\n" +
  "  do {\n" +
  "    e5 = (await Promise.all(e5)).flat(1 / 0);\n" +
  "  } while (e5.some((e6) => e6 == null ? void 0 : e6.then));\n" +
  "  return e5;\n" +
  "}([e4])).filter(Boolean);\n" +
  "async function au(e4, t2, s2, i2) {\n" +
  "  const n2 = t2.id, r2 = [];\n" +
  "  let o2 = null === e4.map ? null : Ao(e4.map);\n" +
  "  const a2 = e4.code;\n" +
  "  let c2 = e4.ast;\n" +
  "  const h2 = [], u2 = [];\n" +
  "  let d2 = false;\n" +
  "  const p2 = () => d2 = true;\n" +
  "  let f2 = \"\", m2 = e4.code;\n" +
  "  const g2 = (e5) => (t3, s3) => {\n" +
  "    t3 = Jh(t3), s3 && Ze(t3, s3, m2, n2), t3.id = n2, t3.hook = \"transform\", e5(t3);\n" +
  "  };\n" +
  "  let x2;\n" +
  "  try {\n" +
  "    x2 = await s2.hookReduceArg0(\"transform\", [m2, n2], function(e5, s3, n3) {\n" +
  "      let o3, a3;\n" +
  "      if (\"string\" == typeof s3)\n" +
  "        o3 = s3;\n" +
  "      else {\n" +
  "        if (!s3 || \"object\" != typeof s3)\n" +
  "          return e5;\n" +
  "        if (t2.updateOptions(s3), null == s3.code)\n" +
  "          return (s3.map || s3.ast) && i2(Ae, function(e6) {\n" +
  "            return { code: kt, message: `The plugin \"\u{24}{e6}\" returned a \"map\" or \"ast\" without returning a \"code\". This will be ignored.` };\n" +
  "          }(n3.name)), e5;\n" +
  "        ({ code: o3, map: a3, ast: c2 } = s3);\n" +
  "      }\n" +
  "      return null !== a3 && r2.push(Ao(\"string\" == typeof a3 ? JSON.parse(a3) : a3) || { missing: true, plugin: n3.name }), m2 = o3, o3;\n" +
  "    }, (e5, t3) => {\n" +
  "      return f2 = t3.name, { ...e5, addWatchFile(t4) {\n" +
  "        h2.push(t4), e5.addWatchFile(t4);\n" +
  "      }, cache: d2 ? e5.cache : (c3 = e5.cache, x3 = p2, { delete: (e6) => (x3(), c3.delete(e6)), get: (e6) => (x3(), c3.get(e6)), has: (e6) => (x3(), c3.has(e6)), set: (e6, t4) => (x3(), c3.set(e6, t4)) }), debug: g2(e5.debug), emitFile: (e6) => (u2.push(e6), s2.emitFile(e6)), error: (t4, s3) => (\"string\" == typeof t4 && (t4 = { message: t4 }), s3 && Ze(t4, s3, m2, n2), t4.id = n2, t4.hook = \"transform\", e5.error(t4)), getCombinedSourcemap() {\n" +
  "        const e6 = function(e7, t4, s3, i3, n3) {\n" +
  "          return 0 === i3.length ? s3 : Ao({ version: 3, ...rl(e7, t4, s3, i3, nl(n3)).traceMappings() });\n" +
  "        }(n2, a2, o2, r2, i2);\n" +
  "        if (!e6) {\n" +
  "          return new y(a2).generateMap({ hires: true, includeContent: true, source: n2 });\n" +
  "        }\n" +
  "        return o2 !== e6 && (o2 = e6, r2.length = 0), new l({ ...e6, file: null, sourcesContent: e6.sourcesContent });\n" +
  "      }, info: g2(e5.info), setAssetSource() {\n" +
  "        return this.error({ code: gt, message: \"setAssetSource cannot be called in transform for caching reasons. Use emitFile with a source, or call setAssetSource in another hook.\" });\n" +
  "      }, warn: g2(e5.warn) };\n" +
  "      var c3, x3;\n" +
  "    });\n" +
  "  } catch (e5) {\n" +
  "    return Qe(qt(e5, f2, { hook: \"transform\", id: n2 }));\n" +
  "  }\n" +
  "  return !d2 && u2.length > 0 && (t2.transformFiles = u2), { ast: c2, code: x2, customTransformCache: d2, originalCode: a2, originalSourcemap: o2, sourcemapChain: r2, transformDependencies: h2 };\n" +
  "}\n" +
  "const lu = \"resolveDependencies\";\n" +
  "class cu {\n" +
  "  constructor(e4, t2, s2, i2) {\n" +
  "    this.graph = e4, this.modulesById = t2, this.options = s2, this.pluginDriver = i2, this.implicitEntryModules = /* @__PURE__ */ new Set(), this.indexedEntryModules = [], this.latestLoadModulesPromise = Promise.resolve(), this.moduleLoadPromises = /* @__PURE__ */ new Map(), this.modulesWithLoadedDependencies = /* @__PURE__ */ new Set(), this.nextChunkNamePriority = 0, this.nextEntryModuleIndex = 0, this.resolveId = async (e5, t3, s3, i3, n2, r2 = null) => this.getResolvedIdWithDefaults(this.getNormalizedResolvedIdWithoutDefaults(!this.options.external(e5, t3, false) && await Wh(e5, t3, this.options.preserveSymlinks, this.pluginDriver, this.resolveId, r2, s3, \"boolean\" == typeof i3 ? i3 : !t3, n2), t3, e5), n2), this.hasModuleSideEffects = s2.treeshake ? s2.treeshake.moduleSideEffects : () => true;\n" +
  "  }\n" +
  "  async addAdditionalModules(e4, t2) {\n" +
  "    const s2 = this.extendLoadModulesPromise(Promise.all(e4.map((e5) => this.loadEntryModule(e5, false, void 0, null, t2))));\n" +
  "    return await this.awaitLoadModulesPromise(), s2;\n" +
  "  }\n" +
  "  async addEntryModules(e4, t2) {\n" +
  "    const s2 = this.nextEntryModuleIndex;\n" +
  "    this.nextEntryModuleIndex += e4.length;\n" +
  "    const i2 = this.nextChunkNamePriority;\n" +
  "    this.nextChunkNamePriority += e4.length;\n" +
  "    const n2 = await this.extendLoadModulesPromise(Promise.all(e4.map(({ id: e5, importer: t3 }) => this.loadEntryModule(e5, true, t3, null))).then((n3) => {\n" +
  "      for (const [r2, o2] of n3.entries()) {\n" +
  "        o2.isUserDefinedEntryPoint = o2.isUserDefinedEntryPoint || t2, uu(o2, e4[r2], t2, i2 + r2);\n" +
  "        const n4 = this.indexedEntryModules.find((e5) => e5.module === o2);\n" +
  "        n4 ? n4.index = Math.min(n4.index, s2 + r2) : this.indexedEntryModules.push({ index: s2 + r2, module: o2 });\n" +
  "      }\n" +
  "      return this.indexedEntryModules.sort(({ index: e5 }, { index: t3 }) => e5 > t3 ? 1 : -1), n3;\n" +
  "    }));\n" +
  "    return await this.awaitLoadModulesPromise(), { entryModules: this.indexedEntryModules.map(({ module: e5 }) => e5), implicitEntryModules: [...this.implicitEntryModules], newEntryModules: n2 };\n" +
  "  }\n" +
  "  async emitChunk({ fileName: e4, id: t2, importer: s2, name: i2, implicitlyLoadedAfterOneOf: n2, preserveSignature: r2 }) {\n" +
  "    const o2 = { fileName: e4 || null, id: t2, importer: s2, name: i2 || null }, a2 = n2 ? await this.addEntryWithImplicitDependants(o2, n2) : (await this.addEntryModules([o2], false)).newEntryModules[0];\n" +
  "    return null != r2 && (a2.preserveSignature = r2), a2;\n" +
  "  }\n" +
  "  async preloadModule(e4) {\n" +
  "    return (await this.fetchModule(this.getResolvedIdWithDefaults(e4, ge), void 0, false, !e4.resolveDependencies || lu)).info;\n" +
  "  }\n" +
  "  addEntryWithImplicitDependants(e4, t2) {\n" +
  "    const s2 = this.nextChunkNamePriority++;\n" +
  "    return this.extendLoadModulesPromise(this.loadEntryModule(e4.id, false, e4.importer, null).then(async (i2) => {\n" +
  "      if (uu(i2, e4, false, s2), !i2.info.isEntry) {\n" +
  "        this.implicitEntryModules.add(i2);\n" +
  "        const s3 = await Promise.all(t2.map((t3) => this.loadEntryModule(t3, false, e4.importer, i2.id)));\n" +
  "        for (const e5 of s3)\n" +
  "          i2.implicitlyLoadedAfter.add(e5);\n" +
  "        for (const e5 of i2.implicitlyLoadedAfter)\n" +
  "          e5.implicitlyLoadedBefore.add(i2);\n" +
  "      }\n" +
  "      return i2;\n" +
  "    }));\n" +
  "  }\n" +
  "  async addModuleSource(e4, t2, s2) {\n" +
  "    let i2;\n" +
  "    try {\n" +
  "      i2 = await this.graph.fileOperationQueue.run(async () => await this.pluginDriver.hookFirst(\"load\", [e4]) ?? await Uh(e4, \"utf8\"));\n" +
  "    } catch (s3) {\n" +
  "      let i3 = `Could not load \u{24}{e4}`;\n" +
  "      throw t2 && (i3 += ` (imported by \u{24}{V(t2)})`), i3 += `: \u{24}{s3.message}`, s3.message = i3, s3;\n" +
  "    }\n" +
  "    const n2 = \"string\" == typeof i2 ? { code: i2 } : null != i2 && \"object\" == typeof i2 && \"string\" == typeof i2.code ? i2 : Qe(function(e5) {\n" +
  "      return { code: \"BAD_LOADER\", message: `Error loading \"\u{24}{V(e5)}\": plugin load hook should return a string, a { code, map } object, or nothing/null.` };\n" +
  "    }(e4)), r2 = this.graph.cachedModules.get(e4);\n" +
  "    if (!r2 || r2.customTransformCache || r2.originalCode !== n2.code || await this.pluginDriver.hookFirst(\"shouldTransformCachedModule\", [{ ast: r2.ast, code: r2.code, id: r2.id, meta: r2.meta, moduleSideEffects: r2.moduleSideEffects, resolvedSources: r2.resolvedIds, syntheticNamedExports: r2.syntheticNamedExports }]))\n" +
  "      s2.updateOptions(n2), s2.setSource(await au(n2, s2, this.pluginDriver, this.options.onLog));\n" +
  "    else {\n" +
  "      if (r2.transformFiles)\n" +
  "        for (const e5 of r2.transformFiles)\n" +
  "          this.pluginDriver.emitFile(e5);\n" +
  "      s2.setSource(r2);\n" +
  "    }\n" +
  "  }\n" +
  "  async awaitLoadModulesPromise() {\n" +
  "    let e4;\n" +
  "    do {\n" +
  "      e4 = this.latestLoadModulesPromise, await e4;\n" +
  "    } while (e4 !== this.latestLoadModulesPromise);\n" +
  "  }\n" +
  "  extendLoadModulesPromise(e4) {\n" +
  "    return this.latestLoadModulesPromise = Promise.all([e4, this.latestLoadModulesPromise]), this.latestLoadModulesPromise.catch(() => {\n" +
  "    }), e4;\n" +
  "  }\n" +
  "  async fetchDynamicDependencies(e4, t2) {\n" +
  "    const s2 = await Promise.all(t2.map((t3) => t3.then(async ([t4, s3]) => null === s3 ? null : \"string\" == typeof s3 ? (t4.resolution = s3, null) : t4.resolution = await this.fetchResolvedDependency(V(s3.id), e4.id, s3))));\n" +
  "    for (const t3 of s2)\n" +
  "      t3 && (e4.dynamicDependencies.add(t3), t3.dynamicImporters.push(e4.id));\n" +
  "  }\n" +
  "  async fetchModule({ assertions: e4, id: t2, meta: s2, moduleSideEffects: i2, syntheticNamedExports: n2 }, r2, o2, a2) {\n" +
  "    const l2 = this.modulesById.get(t2);\n" +
  "    if (l2 instanceof jo)\n" +
  "      return r2 && wo(e4, l2.info.assertions) && this.options.onLog(Ae, Bt(l2.info.assertions, e4, t2, r2)), await this.handleExistingModule(l2, o2, a2), l2;\n" +
  "    if (l2 instanceof Jt)\n" +
  "      return Qe({ code: \"EXTERNAL_MODULES_CANNOT_BE_TRANSFORMED_TO_MODULES\", message: `\u{24}{l2.id} is resolved as a module now, but it was an external module before. Please check whether there are conflicts in your Rollup options \"external\" and \"manualChunks\", manualChunks cannot include external modules.` });\n" +
  "    const c2 = new jo(this.graph, t2, this.options, o2, i2, n2, s2, e4);\n" +
  "    this.modulesById.set(t2, c2), this.graph.watchFiles[t2] = true;\n" +
  "    const h2 = this.addModuleSource(t2, r2, c2).then(() => [this.getResolveStaticDependencyPromises(c2), this.getResolveDynamicImportPromises(c2), u2]), u2 = pu(h2).then(() => this.pluginDriver.hookParallel(\"moduleParsed\", [c2.info]));\n" +
  "    u2.catch(() => {\n" +
  "    }), this.moduleLoadPromises.set(c2, h2);\n" +
  "    const d2 = await h2;\n" +
  "    return a2 ? a2 === lu && await u2 : await this.fetchModuleDependencies(c2, ...d2), c2;\n" +
  "  }\n" +
  "  async fetchModuleDependencies(e4, t2, s2, i2) {\n" +
  "    this.modulesWithLoadedDependencies.has(e4) || (this.modulesWithLoadedDependencies.add(e4), await Promise.all([this.fetchStaticDependencies(e4, t2), this.fetchDynamicDependencies(e4, s2)]), e4.linkImports(), await i2);\n" +
  "  }\n" +
  "  fetchResolvedDependency(e4, t2, s2) {\n" +
  "    if (s2.external) {\n" +
  "      const { assertions: i2, external: n2, id: r2, moduleSideEffects: o2, meta: a2 } = s2;\n" +
  "      let l2 = this.modulesById.get(r2);\n" +
  "      if (l2) {\n" +
  "        if (!(l2 instanceof Jt))\n" +
  "          return Qe(function(e5, t3) {\n" +
  "            return { code: \"INVALID_EXTERNAL_ID\", message: `\"\u{24}{e5}\" is imported as an external by \"\u{24}{V(t3)}\", but is already an existing non-external module id.` };\n" +
  "          }(e4, t2));\n" +
  "        wo(l2.info.assertions, i2) && this.options.onLog(Ae, Bt(l2.info.assertions, i2, e4, t2));\n" +
  "      } else\n" +
  "        l2 = new Jt(this.options, r2, o2, a2, \"absolute\" !== n2 && I(r2), i2), this.modulesById.set(r2, l2);\n" +
  "      return Promise.resolve(l2);\n" +
  "    }\n" +
  "    return this.fetchModule(s2, t2, false, false);\n" +
  "  }\n" +
  "  async fetchStaticDependencies(e4, t2) {\n" +
  "    for (const s2 of await Promise.all(t2.map((t3) => t3.then(([t4, s3]) => this.fetchResolvedDependency(t4, e4.id, s3)))))\n" +
  "      e4.dependencies.add(s2), s2.importers.push(e4.id);\n" +
  "    if (!this.options.treeshake || \"no-treeshake\" === e4.info.moduleSideEffects)\n" +
  "      for (const t3 of e4.dependencies)\n" +
  "        t3 instanceof jo && (t3.importedFromNotTreeshaken = true);\n" +
  "  }\n" +
  "  getNormalizedResolvedIdWithoutDefaults(e4, t2, s2) {\n" +
  "    const { makeAbsoluteExternalsRelative: i2 } = this.options;\n" +
  "    if (e4) {\n" +
  "      if (\"object\" == typeof e4) {\n" +
  "        const n4 = e4.external || this.options.external(e4.id, t2, true);\n" +
  "        return { ...e4, external: n4 && (\"relative\" === n4 || !I(e4.id) || true === n4 && du(e4.id, s2, i2) || \"absolute\") };\n" +
  "      }\n" +
  "      const n3 = this.options.external(e4, t2, true);\n" +
  "      return { external: n3 && (du(e4, s2, i2) || \"absolute\"), id: n3 && i2 ? hu(e4, t2) : e4 };\n" +
  "    }\n" +
  "    const n2 = i2 ? hu(s2, t2) : s2;\n" +
  "    return false === e4 || this.options.external(n2, t2, true) ? { external: du(n2, s2, i2) || \"absolute\", id: n2 } : null;\n" +
  "  }\n" +
  "  getResolveDynamicImportPromises(e4) {\n" +
  "    return e4.dynamicImports.map(async (t2) => {\n" +
  "      const s2 = await this.resolveDynamicImport(e4, \"string\" == typeof t2.argument ? t2.argument : t2.argument.esTreeNode, e4.id, function(e5) {\n" +
  "        var _a2, _b, _c2;\n" +
  "        const t3 = (_c2 = (_b = (_a2 = e5.arguments) == null ? void 0 : _a2[0]) == null ? void 0 : _b.properties.find((e6) => \"assert\" === Io(e6))) == null ? void 0 : _c2.value;\n" +
  "        if (!t3)\n" +
  "          return ge;\n" +
  "        const s3 = t3.properties.map((e6) => {\n" +
  "          const t4 = Io(e6);\n" +
  "          return \"string\" == typeof t4 && \"string\" == typeof e6.value.value ? [t4, e6.value.value] : null;\n" +
  "        }).filter((e6) => !!e6);\n" +
  "        return s3.length > 0 ? Object.fromEntries(s3) : ge;\n" +
  "      }(t2.node));\n" +
  "      return s2 && \"object\" == typeof s2 && (t2.id = s2.id), [t2, s2];\n" +
  "    });\n" +
  "  }\n" +
  "  getResolveStaticDependencyPromises(e4) {\n" +
  "    return Array.from(e4.sourcesWithAssertions, async ([t2, s2]) => [t2, e4.resolvedIds[t2] = e4.resolvedIds[t2] || this.handleInvalidResolvedId(await this.resolveId(t2, e4.id, ge, false, s2), t2, e4.id, s2)]);\n" +
  "  }\n" +
  "  getResolvedIdWithDefaults(e4, t2) {\n" +
  "    if (!e4)\n" +
  "      return null;\n" +
  "    const s2 = e4.external || false;\n" +
  "    return { assertions: e4.assertions || t2, external: s2, id: e4.id, meta: e4.meta || {}, moduleSideEffects: e4.moduleSideEffects ?? this.hasModuleSideEffects(e4.id, !!s2), resolvedBy: e4.resolvedBy ?? \"rollup\", syntheticNamedExports: e4.syntheticNamedExports ?? false };\n" +
  "  }\n" +
  "  async handleExistingModule(e4, t2, s2) {\n" +
  "    const i2 = this.moduleLoadPromises.get(e4);\n" +
  "    if (s2)\n" +
  "      return s2 === lu ? pu(i2) : i2;\n" +
  "    if (t2) {\n" +
  "      e4.info.isEntry = true, this.implicitEntryModules.delete(e4);\n" +
  "      for (const t3 of e4.implicitlyLoadedAfter)\n" +
  "        t3.implicitlyLoadedBefore.delete(e4);\n" +
  "      e4.implicitlyLoadedAfter.clear();\n" +
  "    }\n" +
  "    return this.fetchModuleDependencies(e4, ...await i2);\n" +
  "  }\n" +
  "  handleInvalidResolvedId(e4, t2, s2, i2) {\n" +
  "    return null === e4 ? w(t2) ? Qe(function(e5, t3) {\n" +
  "      return { code: _t, exporter: e5, id: t3, message: `Could not resolve \"\u{24}{e5}\" from \"\u{24}{V(t3)}\"` };\n" +
  "    }(t2, s2)) : (this.options.onLog(Ae, function(e5, t3) {\n" +
  "      return { code: _t, exporter: e5, id: t3, message: `\"\u{24}{e5}\" is imported by \"\u{24}{V(t3)}\", but could not be resolved – treating it as an external dependency.`, url: De(\"troubleshooting/#warning-treating-module-as-external-dependency\") };\n" +
  "    }(t2, s2)), { assertions: i2, external: true, id: t2, meta: {}, moduleSideEffects: this.hasModuleSideEffects(t2, true), resolvedBy: \"rollup\", syntheticNamedExports: false }) : (e4.external && e4.syntheticNamedExports && this.options.onLog(Ae, function(e5, t3) {\n" +
  "      return { code: \"EXTERNAL_SYNTHETIC_EXPORTS\", exporter: e5, message: `External \"\u{24}{e5}\" cannot have \"syntheticNamedExports\" enabled (imported by \"\u{24}{V(t3)}\").` };\n" +
  "    }(t2, s2)), e4);\n" +
  "  }\n" +
  "  async loadEntryModule(e4, t2, s2, i2, n2 = false) {\n" +
  "    const r2 = await Wh(e4, s2, this.options.preserveSymlinks, this.pluginDriver, this.resolveId, null, ge, true, ge);\n" +
  "    if (null == r2)\n" +
  "      return Qe(null === i2 ? function(e5) {\n" +
  "        return { code: Nt, message: `Could not resolve entry module \"\u{24}{V(e5)}\".` };\n" +
  "      }(e4) : function(e5, t3) {\n" +
  "        return { code: Et, message: `Module \"\u{24}{V(e5)}\" that should be implicitly loaded before \"\u{24}{V(t3)}\" could not be resolved.` };\n" +
  "      }(e4, i2));\n" +
  "    const o2 = \"object\" == typeof r2 && r2.external;\n" +
  "    return false === r2 || o2 ? Qe(null === i2 ? o2 && n2 ? { code: \"EXTERNAL_MODULES_CANNOT_BE_INCLUDED_IN_MANUAL_CHUNKS\", message: `\"\u{24}{e4}\" cannot be included in manualChunks because it is resolved as an external module by the \"external\" option or plugins.` } : function(e5) {\n" +
  "      return { code: Nt, message: `Entry module \"\u{24}{V(e5)}\" cannot be external.` };\n" +
  "    }(e4) : function(e5, t3) {\n" +
  "      return { code: Et, message: `Module \"\u{24}{V(e5)}\" that should be implicitly loaded before \"\u{24}{V(t3)}\" cannot be external.` };\n" +
  "    }(e4, i2)) : this.fetchModule(this.getResolvedIdWithDefaults(\"object\" == typeof r2 ? r2 : { id: r2 }, ge), void 0, t2, false);\n" +
  "  }\n" +
  "  async resolveDynamicImport(e4, t2, s2, i2) {\n" +
  "    const n2 = await this.pluginDriver.hookFirst(\"resolveDynamicImport\", [t2, s2, { assertions: i2 }]);\n" +
  "    if (\"string\" != typeof t2)\n" +
  "      return \"string\" == typeof n2 ? n2 : n2 ? this.getResolvedIdWithDefaults(n2, i2) : null;\n" +
  "    if (null == n2) {\n" +
  "      const n3 = e4.resolvedIds[t2];\n" +
  "      return n3 ? (wo(n3.assertions, i2) && this.options.onLog(Ae, Bt(n3.assertions, i2, t2, s2)), n3) : e4.resolvedIds[t2] = this.handleInvalidResolvedId(await this.resolveId(t2, e4.id, ge, false, i2), t2, e4.id, i2);\n" +
  "    }\n" +
  "    return this.handleInvalidResolvedId(this.getResolvedIdWithDefaults(this.getNormalizedResolvedIdWithoutDefaults(n2, s2, t2), i2), t2, s2, i2);\n" +
  "  }\n" +
  "}\n" +
  "function hu(e4, t2) {\n" +
  "  return w(e4) ? t2 ? R(t2, \"..\", e4) : R(e4) : e4;\n" +
  "}\n" +
  "function uu(e4, { fileName: t2, name: s2 }, i2, n2) {\n" +
  "  var _a2;\n" +
  "  if (null !== t2)\n" +
  "    e4.chunkFileNames.add(t2);\n" +
  "  else if (null !== s2) {\n" +
  "    let t3 = 0;\n" +
  "    for (; ((_a2 = e4.chunkNames[t3]) == null ? void 0 : _a2.priority) < n2; )\n" +
  "      t3++;\n" +
  "    e4.chunkNames.splice(t3, 0, { isUserDefined: i2, name: s2, priority: n2 });\n" +
  "  }\n" +
  "}\n" +
  "function du(e4, t2, s2) {\n" +
  "  return true === s2 || \"ifRelativeSource\" === s2 && w(t2) || !I(e4);\n" +
  "}\n" +
  "async function pu(e4) {\n" +
  "  const [t2, s2] = await e4;\n" +
  "  return Promise.all([...t2, ...s2]);\n" +
  "}\n" +
  "class fu extends Ti {\n" +
  "  constructor() {\n" +
  "    super(), this.parent = null, this.variables.set(\"undefined\", new co());\n" +
  "  }\n" +
  "  findVariable(e4) {\n" +
  "    let t2 = this.variables.get(e4);\n" +
  "    return t2 || (t2 = new ln(e4), this.variables.set(e4, t2)), t2;\n" +
  "  }\n" +
  "}\n" +
  "function mu(e4) {\n" +
  "  return Gl().update(e4).digest(\"hex\");\n" +
  "}\n" +
  "function gu(e4, t2, s2, i2, n2) {\n" +
  "  const r2 = i2.sanitizeFileName(e4 || \"asset\");\n" +
  "  return Ma(Ra(\"function\" == typeof i2.assetFileNames ? i2.assetFileNames({ name: e4, source: t2, type: \"asset\" }) : i2.assetFileNames, \"output.assetFileNames\", { ext: () => N(r2).slice(1), extname: () => N(r2), hash: (e5) => s2.slice(0, Math.max(0, e5 || 8)), name: () => r2.slice(0, Math.max(0, r2.length - N(r2).length)) }), n2);\n" +
  "}\n" +
  "function yu(e4, { bundle: t2 }, s2) {\n" +
  "  t2[Na].has(e4.toLowerCase()) ? s2(Ae, function(e5) {\n" +
  "    return { code: lt, message: `The emitted file \"\u{24}{e5}\" overwrites a previously emitted file of the same name.` };\n" +
  "  }(e4)) : t2[e4] = _a;\n" +
  "}\n" +
  "const xu = /* @__PURE__ */ new Set([\"chunk\", \"asset\", \"prebuilt-chunk\"]);\n" +
  "function Eu(e4, t2, s2) {\n" +
  "  if (!(\"string\" == typeof e4 || e4 instanceof Uint8Array)) {\n" +
  "    const e5 = t2.fileName || t2.name || s2;\n" +
  "    return Qe(Xt(`Could not set source for \u{24}{\"string\" == typeof e5 ? `asset \"\u{24}{e5}\"` : \"unnamed asset\"}, asset source needs to be a string, Uint8Array or Buffer.`));\n" +
  "  }\n" +
  "  return e4;\n" +
  "}\n" +
  "function bu(e4, t2) {\n" +
  "  return \"string\" != typeof e4.fileName ? Qe((s2 = e4.name || t2, { code: st, message: `Plugin error - Unable to get file name for asset \"\u{24}{s2}\". Ensure that the source is set and that generate is called first. If you reference assets via import.meta.ROLLUP_FILE_URL_<referenceId>, you need to either have set their source after \"renderStart\" or need to provide an explicit \"fileName\" when emitting them.` })) : e4.fileName;\n" +
  "  var s2;\n" +
  "}\n" +
  "function vu(e4, t2) {\n" +
  "  return e4.fileName ? e4.fileName : t2 ? t2.get(e4.module).getFileName() : Qe((s2 = e4.fileName || e4.name, { code: nt, message: `Plugin error - Unable to get file name for emitted chunk \"\u{24}{s2}\". You can only get file names once chunks have been generated after the \"renderStart\" hook.` }));\n" +
  "  var s2;\n" +
  "}\n" +
  "class Su {\n" +
  "  constructor(e4, t2, s2) {\n" +
  "    this.graph = e4, this.options = t2, this.facadeChunkByModule = null, this.nextIdBase = 1, this.output = null, this.outputFileEmitters = [], this.emitFile = (e5) => function(e6) {\n" +
  "      return Boolean(e6 && xu.has(e6.type));\n" +
  "    }(e5) ? \"prebuilt-chunk\" === e5.type ? this.emitPrebuiltChunk(e5) : function(e6) {\n" +
  "      const t3 = e6.fileName || e6.name;\n" +
  "      return !t3 || \"string\" == typeof t3 && !B(t3);\n" +
  "    }(e5) ? \"chunk\" === e5.type ? this.emitChunk(e5) : this.emitAsset(e5) : Qe(Xt(`The \"fileName\" or \"name\" properties of emitted chunks and assets must be strings that are neither absolute nor relative paths, received \"\u{24}{e5.fileName || e5.name}\".`)) : Qe(Xt(`Emitted files must be of type \"asset\", \"chunk\" or \"prebuilt-chunk\", received \"\u{24}{e5 && e5.type}\".`)), this.finaliseAssets = () => {\n" +
  "      for (const [e5, t3] of this.filesByReferenceId)\n" +
  "        if (\"asset\" === t3.type && \"string\" != typeof t3.fileName)\n" +
  "          return Qe({ code: \"ASSET_SOURCE_MISSING\", message: `Plugin error creating asset \"\u{24}{t3.name || e5}\" - no asset source set.` });\n" +
  "    }, this.getFileName = (e5) => {\n" +
  "      const t3 = this.filesByReferenceId.get(e5);\n" +
  "      return t3 ? \"chunk\" === t3.type ? vu(t3, this.facadeChunkByModule) : \"prebuilt-chunk\" === t3.type ? t3.fileName : bu(t3, e5) : Qe({ code: \"FILE_NOT_FOUND\", message: `Plugin error - Unable to get file name for unknown file \"\u{24}{e5}\".` });\n" +
  "    }, this.setAssetSource = (e5, t3) => {\n" +
  "      const s3 = this.filesByReferenceId.get(e5);\n" +
  "      if (!s3)\n" +
  "        return Qe({ code: \"ASSET_NOT_FOUND\", message: `Plugin error - Unable to set the source for unknown asset \"\u{24}{e5}\".` });\n" +
  "      if (\"asset\" !== s3.type)\n" +
  "        return Qe(Xt(`Asset sources can only be set for emitted assets but \"\u{24}{e5}\" is an emitted chunk.`));\n" +
  "      if (void 0 !== s3.source)\n" +
  "        return Qe({ code: \"ASSET_SOURCE_ALREADY_SET\", message: `Unable to set the source for asset \"\u{24}{s3.name || e5}\", source already set.` });\n" +
  "      const i2 = Eu(t3, s3, e5);\n" +
  "      if (this.output)\n" +
  "        this.finalizeAdditionalAsset(s3, i2, this.output);\n" +
  "      else {\n" +
  "        s3.source = i2;\n" +
  "        for (const e6 of this.outputFileEmitters)\n" +
  "          e6.finalizeAdditionalAsset(s3, i2, e6.output);\n" +
  "      }\n" +
  "    }, this.setChunkInformation = (e5) => {\n" +
  "      this.facadeChunkByModule = e5;\n" +
  "    }, this.setOutputBundle = (e5, t3) => {\n" +
  "      const s3 = this.output = { bundle: e5, fileNamesBySource: /* @__PURE__ */ new Map(), outputOptions: t3 };\n" +
  "      for (const e6 of this.filesByReferenceId.values())\n" +
  "        e6.fileName && yu(e6.fileName, s3, this.options.onLog);\n" +
  "      const i2 = /* @__PURE__ */ new Map();\n" +
  "      for (const e6 of this.filesByReferenceId.values())\n" +
  "        if (\"asset\" === e6.type && void 0 !== e6.source)\n" +
  "          if (e6.fileName)\n" +
  "            this.finalizeAdditionalAsset(e6, e6.source, s3);\n" +
  "          else {\n" +
  "            U(i2, mu(e6.source), () => []).push(e6);\n" +
  "          }\n" +
  "        else\n" +
  "          \"prebuilt-chunk\" === e6.type && (this.output.bundle[e6.fileName] = this.createPrebuiltChunk(e6));\n" +
  "      for (const [e6, t4] of i2)\n" +
  "        this.finalizeAssetsWithSameSource(t4, e6, s3);\n" +
  "    }, this.filesByReferenceId = s2 ? new Map(s2.filesByReferenceId) : /* @__PURE__ */ new Map(), s2 == null ? void 0 : s2.addOutputFileEmitter(this);\n" +
  "  }\n" +
  "  addOutputFileEmitter(e4) {\n" +
  "    this.outputFileEmitters.push(e4);\n" +
  "  }\n" +
  "  assignReferenceId(e4, t2) {\n" +
  "    let s2 = t2;\n" +
  "    do {\n" +
  "      s2 = Gl().update(s2).digest(\"hex\").slice(0, 8);\n" +
  "    } while (this.filesByReferenceId.has(s2) || this.outputFileEmitters.some(({ filesByReferenceId: e5 }) => e5.has(s2)));\n" +
  "    e4.referenceId = s2, this.filesByReferenceId.set(s2, e4);\n" +
  "    for (const { filesByReferenceId: t3 } of this.outputFileEmitters)\n" +
  "      t3.set(s2, e4);\n" +
  "    return s2;\n" +
  "  }\n" +
  "  createPrebuiltChunk(e4) {\n" +
  "    return { code: e4.code, dynamicImports: [], exports: e4.exports || [], facadeModuleId: null, fileName: e4.fileName, implicitlyLoadedBefore: [], importedBindings: {}, imports: [], isDynamicEntry: false, isEntry: false, isImplicitEntry: false, map: e4.map || null, moduleIds: [], modules: {}, name: e4.fileName, preliminaryFileName: e4.fileName, referencedFiles: [], sourcemapFileName: e4.sourcemapFileName || null, type: \"chunk\" };\n" +
  "  }\n" +
  "  emitAsset(e4) {\n" +
  "    const t2 = void 0 === e4.source ? void 0 : Eu(e4.source, e4, null), s2 = { fileName: e4.fileName, name: e4.name, needsCodeReference: !!e4.needsCodeReference, referenceId: \"\", source: t2, type: \"asset\" }, i2 = this.assignReferenceId(s2, e4.fileName || e4.name || String(this.nextIdBase++));\n" +
  "    if (this.output)\n" +
  "      this.emitAssetWithReferenceId(s2, this.output);\n" +
  "    else\n" +
  "      for (const e5 of this.outputFileEmitters)\n" +
  "        e5.emitAssetWithReferenceId(s2, e5.output);\n" +
  "    return i2;\n" +
  "  }\n" +
  "  emitAssetWithReferenceId(e4, t2) {\n" +
  "    const { fileName: s2, source: i2 } = e4;\n" +
  "    s2 && yu(s2, t2, this.options.onLog), void 0 !== i2 && this.finalizeAdditionalAsset(e4, i2, t2);\n" +
  "  }\n" +
  "  emitChunk(e4) {\n" +
  "    if (this.graph.phase > bo.LOAD_AND_PARSE)\n" +
  "      return Qe({ code: mt, message: \"Cannot emit chunks after module loading has finished.\" });\n" +
  "    if (\"string\" != typeof e4.id)\n" +
  "      return Qe(Xt(`Emitted chunks need to have a valid string id, received \"\u{24}{e4.id}\"`));\n" +
  "    const t2 = { fileName: e4.fileName, module: null, name: e4.name || e4.id, referenceId: \"\", type: \"chunk\" };\n" +
  "    return this.graph.moduleLoader.emitChunk(e4).then((e5) => t2.module = e5).catch(() => {\n" +
  "    }), this.assignReferenceId(t2, e4.id);\n" +
  "  }\n" +
  "  emitPrebuiltChunk(e4) {\n" +
  "    if (\"string\" != typeof e4.code)\n" +
  "      return Qe(Xt(`Emitted prebuilt chunks need to have a valid string code, received \"\u{24}{e4.code}\".`));\n" +
  "    if (\"string\" != typeof e4.fileName || B(e4.fileName))\n" +
  "      return Qe(Xt(`The \"fileName\" property of emitted prebuilt chunks must be strings that are neither absolute nor relative paths, received \"\u{24}{e4.fileName}\".`));\n" +
  "    const t2 = { code: e4.code, exports: e4.exports, fileName: e4.fileName, map: e4.map, referenceId: \"\", type: \"prebuilt-chunk\" }, s2 = this.assignReferenceId(t2, t2.fileName);\n" +
  "    return this.output && (this.output.bundle[t2.fileName] = this.createPrebuiltChunk(t2)), s2;\n" +
  "  }\n" +
  "  finalizeAdditionalAsset(e4, t2, { bundle: s2, fileNamesBySource: i2, outputOptions: n2 }) {\n" +
  "    let { fileName: r2, needsCodeReference: o2, referenceId: a2 } = e4;\n" +
  "    if (!r2) {\n" +
  "      const o3 = mu(t2);\n" +
  "      r2 = i2.get(o3), r2 || (r2 = gu(e4.name, t2, o3, n2, s2), i2.set(o3, r2));\n" +
  "    }\n" +
  "    const l2 = { ...e4, fileName: r2, source: t2 };\n" +
  "    this.filesByReferenceId.set(a2, l2);\n" +
  "    const c2 = s2[r2];\n" +
  "    \"asset\" === (c2 == null ? void 0 : c2.type) ? c2.needsCodeReference && (c2.needsCodeReference = o2) : s2[r2] = { fileName: r2, name: e4.name, needsCodeReference: o2, source: t2, type: \"asset\" };\n" +
  "  }\n" +
  "  finalizeAssetsWithSameSource(e4, t2, { bundle: s2, fileNamesBySource: i2, outputOptions: n2 }) {\n" +
  "    let r2, o2 = \"\", a2 = true;\n" +
  "    for (const i3 of e4) {\n" +
  "      a2 && (a2 = i3.needsCodeReference);\n" +
  "      const e5 = gu(i3.name, i3.source, t2, n2, s2);\n" +
  "      (!o2 || e5.length < o2.length || e5.length === o2.length && e5 < o2) && (o2 = e5, r2 = i3);\n" +
  "    }\n" +
  "    i2.set(t2, o2);\n" +
  "    for (const t3 of e4) {\n" +
  "      const e5 = { ...t3, fileName: o2 };\n" +
  "      this.filesByReferenceId.set(t3.referenceId, e5);\n" +
  "    }\n" +
  "    s2[o2] = { fileName: o2, name: r2.name, needsCodeReference: a2, source: r2.source, type: \"asset\" };\n" +
  "  }\n" +
  "}\n" +
  "function Au(e4, t2, s2, i2, n2) {\n" +
  "  return we[e4] < we[n2] ? Ui : (n3, r2) => {\n" +
  "    null != r2 && s2(Ae, { code: dt, message: `Plugin \"\u{24}{i2}\" tried to add a file position to a log or warning. This is only supported in the \"transform\" hook at the moment and will be ignored.` }), (n3 = Jh(n3)).code && !n3.pluginCode && (n3.pluginCode = n3.code), n3.code = t2, n3.plugin = i2, s2(e4, n3);\n" +
  "  };\n" +
  "}\n" +
  "function ku(t2, s2, i2, n2, r2, o2) {\n" +
  "  const { logLevel: a2, onLog: l2 } = n2;\n" +
  "  let c2, h2 = true;\n" +
  "  if (\"string\" != typeof t2.cacheKey && (t2.name.startsWith(qh) || t2.name.startsWith(Hh) || o2.has(t2.name) ? h2 = false : o2.add(t2.name)), s2)\n" +
  "    if (h2) {\n" +
  "      const e4 = t2.cacheKey || t2.name;\n" +
  "      d2 = s2[e4] || (s2[e4] = /* @__PURE__ */ Object.create(null)), c2 = { delete: (e5) => delete d2[e5], get(e5) {\n" +
  "        const t3 = d2[e5];\n" +
  "        if (t3)\n" +
  "          return t3[0] = 0, t3[1];\n" +
  "      }, has(e5) {\n" +
  "        const t3 = d2[e5];\n" +
  "        return !!t3 && (t3[0] = 0, true);\n" +
  "      }, set(e5, t3) {\n" +
  "        d2[e5] = [0, t3];\n" +
  "      } };\n" +
  "    } else\n" +
  "      u2 = t2.name, c2 = { delete: () => Yh(u2), get: () => Yh(u2), has: () => Yh(u2), set: () => Yh(u2) };\n" +
  "  else\n" +
  "    c2 = Kh;\n" +
  "  var u2, d2;\n" +
  "  return { addWatchFile(e4) {\n" +
  "    if (i2.phase >= bo.GENERATE)\n" +
  "      return this.error({ code: mt, message: 'Cannot call \"addWatchFile\" after the build has finished.' });\n" +
  "    i2.watchFiles[e4] = true;\n" +
  "  }, cache: c2, debug: Au(Ie, \"PLUGIN_LOG\", l2, t2.name, a2), emitFile: r2.emitFile.bind(r2), error: (e4) => Qe(qt(Jh(e4), t2.name)), getFileName: r2.getFileName, getModuleIds: () => i2.modulesById.keys(), getModuleInfo: i2.getModuleInfo, getWatchFiles: () => Object.keys(i2.watchFiles), info: Au(ke, \"PLUGIN_LOG\", l2, t2.name, a2), load: (e4) => i2.moduleLoader.preloadModule(e4), meta: { rollupVersion: e, watchMode: i2.watchMode }, get moduleIds() {\n" +
  "    const e4 = i2.modulesById.keys();\n" +
  "    return function* () {\n" +
  "      Qt(`Accessing \"this.moduleIds\" on the plugin context by plugin \u{24}{t2.name} is deprecated. The \"this.getModuleIds\" plugin context function should be used instead.`, \"plugin-development/#this-getmoduleids\", true, n2, t2.name), yield* e4;\n" +
  "    }();\n" +
  "  }, parse: i2.contextParse.bind(i2), resolve: (e4, s3, { assertions: n3, custom: r3, isEntry: o3, skipSelf: a3 } = me) => i2.moduleLoader.resolveId(e4, s3, r3, o3, n3 || ge, a3 ? [{ importer: s3, plugin: t2, source: e4 }] : null), setAssetSource: r2.setAssetSource, warn: Au(Ae, \"PLUGIN_WARNING\", l2, t2.name, a2) };\n" +
  "}\n" +
  "const Iu = Object.keys({ buildEnd: 1, buildStart: 1, closeBundle: 1, closeWatcher: 1, load: 1, moduleParsed: 1, onLog: 1, options: 1, resolveDynamicImport: 1, resolveId: 1, shouldTransformCachedModule: 1, transform: 1, watchChange: 1 });\n" +
  "class wu {\n" +
  "  constructor(e4, t2, s2, i2, n2) {\n" +
  "    this.graph = e4, this.options = t2, this.pluginCache = i2, this.sortedPlugins = /* @__PURE__ */ new Map(), this.unfulfilledActions = /* @__PURE__ */ new Set(), this.fileEmitter = new Su(e4, t2, n2 && n2.fileEmitter), this.emitFile = this.fileEmitter.emitFile.bind(this.fileEmitter), this.getFileName = this.fileEmitter.getFileName.bind(this.fileEmitter), this.finaliseAssets = this.fileEmitter.finaliseAssets.bind(this.fileEmitter), this.setChunkInformation = this.fileEmitter.setChunkInformation.bind(this.fileEmitter), this.setOutputBundle = this.fileEmitter.setOutputBundle.bind(this.fileEmitter), this.plugins = [...n2 ? n2.plugins : [], ...s2];\n" +
  "    const r2 = /* @__PURE__ */ new Set();\n" +
  "    if (this.pluginContexts = new Map(this.plugins.map((s3) => [s3, ku(s3, i2, e4, t2, this.fileEmitter, r2)])), n2)\n" +
  "      for (const e5 of s2)\n" +
  "        for (const s3 of Iu)\n" +
  "          s3 in e5 && t2.onLog(Ae, (o2 = e5.name, { code: \"INPUT_HOOK_IN_OUTPUT_PLUGIN\", message: `The \"\u{24}{s3}\" hook used by the output plugin \u{24}{o2} is a build time hook and will not be run for that plugin. Either this plugin cannot be used as an output plugin, or it should have an option to configure it as an output plugin.` }));\n" +
  "    var o2;\n" +
  "  }\n" +
  "  createOutputPluginDriver(e4) {\n" +
  "    return new wu(this.graph, this.options, e4, this.pluginCache, this);\n" +
  "  }\n" +
  "  getUnfulfilledHookActions() {\n" +
  "    return this.unfulfilledActions;\n" +
  "  }\n" +
  "  hookFirst(e4, t2, s2, i2) {\n" +
  "    return this.hookFirstAndGetPlugin(e4, t2, s2, i2).then((e5) => e5 && e5[0]);\n" +
  "  }\n" +
  "  async hookFirstAndGetPlugin(e4, t2, s2, i2) {\n" +
  "    for (const n2 of this.getSortedPlugins(e4)) {\n" +
  "      if (i2 == null ? void 0 : i2.has(n2))\n" +
  "        continue;\n" +
  "      const r2 = await this.runHook(e4, t2, n2, s2);\n" +
  "      if (null != r2)\n" +
  "        return [r2, n2];\n" +
  "    }\n" +
  "    return null;\n" +
  "  }\n" +
  "  hookFirstSync(e4, t2, s2) {\n" +
  "    for (const i2 of this.getSortedPlugins(e4)) {\n" +
  "      const n2 = this.runHookSync(e4, t2, i2, s2);\n" +
  "      if (null != n2)\n" +
  "        return n2;\n" +
  "    }\n" +
  "    return null;\n" +
  "  }\n" +
  "  async hookParallel(e4, t2, s2) {\n" +
  "    const i2 = [];\n" +
  "    for (const n2 of this.getSortedPlugins(e4))\n" +
  "      n2[e4].sequential ? (await Promise.all(i2), i2.length = 0, await this.runHook(e4, t2, n2, s2)) : i2.push(this.runHook(e4, t2, n2, s2));\n" +
  "    await Promise.all(i2);\n" +
  "  }\n" +
  "  hookReduceArg0(e4, [t2, ...s2], i2, n2) {\n" +
  "    let r2 = Promise.resolve(t2);\n" +
  "    for (const t3 of this.getSortedPlugins(e4))\n" +
  "      r2 = r2.then((r3) => this.runHook(e4, [r3, ...s2], t3, n2).then((e5) => i2.call(this.pluginContexts.get(t3), r3, e5, t3)));\n" +
  "    return r2;\n" +
  "  }\n" +
  "  hookReduceArg0Sync(e4, [t2, ...s2], i2, n2) {\n" +
  "    for (const r2 of this.getSortedPlugins(e4)) {\n" +
  "      const o2 = [t2, ...s2], a2 = this.runHookSync(e4, o2, r2, n2);\n" +
  "      t2 = i2.call(this.pluginContexts.get(r2), t2, a2, r2);\n" +
  "    }\n" +
  "    return t2;\n" +
  "  }\n" +
  "  async hookReduceValue(e4, t2, s2, i2) {\n" +
  "    const n2 = [], r2 = [];\n" +
  "    for (const t3 of this.getSortedPlugins(e4, \u{24}u))\n" +
  "      t3[e4].sequential ? (n2.push(...await Promise.all(r2)), r2.length = 0, n2.push(await this.runHook(e4, s2, t3))) : r2.push(this.runHook(e4, s2, t3));\n" +
  "    return n2.push(...await Promise.all(r2)), n2.reduce(i2, await t2);\n" +
  "  }\n" +
  "  hookReduceValueSync(e4, t2, s2, i2, n2) {\n" +
  "    let r2 = t2;\n" +
  "    for (const t3 of this.getSortedPlugins(e4)) {\n" +
  "      const o2 = this.runHookSync(e4, s2, t3, n2);\n" +
  "      r2 = i2.call(this.pluginContexts.get(t3), r2, o2, t3);\n" +
  "    }\n" +
  "    return r2;\n" +
  "  }\n" +
  "  hookSeq(e4, t2, s2) {\n" +
  "    let i2 = Promise.resolve();\n" +
  "    for (const n2 of this.getSortedPlugins(e4))\n" +
  "      i2 = i2.then(() => this.runHook(e4, t2, n2, s2));\n" +
  "    return i2.then(Nu);\n" +
  "  }\n" +
  "  getSortedPlugins(e4, t2) {\n" +
  "    return U(this.sortedPlugins, e4, () => Pu(e4, this.plugins, t2));\n" +
  "  }\n" +
  "  runHook(e4, t2, s2, i2) {\n" +
  "    const n2 = s2[e4], r2 = \"object\" == typeof n2 ? n2.handler : n2;\n" +
  "    let o2 = this.pluginContexts.get(s2);\n" +
  "    i2 && (o2 = i2(o2, s2));\n" +
  "    let a2 = null;\n" +
  "    return Promise.resolve().then(() => {\n" +
  "      if (\"function\" != typeof r2)\n" +
  "        return r2;\n" +
  "      const i3 = r2.apply(o2, t2);\n" +
  "      return (i3 == null ? void 0 : i3.then) ? (a2 = [s2.name, e4, t2], this.unfulfilledActions.add(a2), Promise.resolve(i3).then((e5) => (this.unfulfilledActions.delete(a2), e5))) : i3;\n" +
  "    }).catch((t3) => (null !== a2 && this.unfulfilledActions.delete(a2), Qe(qt(t3, s2.name, { hook: e4 }))));\n" +
  "  }\n" +
  "  runHookSync(e4, t2, s2, i2) {\n" +
  "    const n2 = s2[e4], r2 = \"object\" == typeof n2 ? n2.handler : n2;\n" +
  "    let o2 = this.pluginContexts.get(s2);\n" +
  "    i2 && (o2 = i2(o2, s2));\n" +
  "    try {\n" +
  "      return r2.apply(o2, t2);\n" +
  "    } catch (t3) {\n" +
  "      return Qe(qt(t3, s2.name, { hook: e4 }));\n" +
  "    }\n" +
  "  }\n" +
  "}\n" +
  "function Pu(e4, t2, s2 = Cu) {\n" +
  "  const i2 = [], n2 = [], r2 = [];\n" +
  "  for (const o2 of t2) {\n" +
  "    const t3 = o2[e4];\n" +
  "    if (t3) {\n" +
  "      if (\"object\" == typeof t3) {\n" +
  "        if (s2(t3.handler, e4, o2), \"pre\" === t3.order) {\n" +
  "          i2.push(o2);\n" +
  "          continue;\n" +
  "        }\n" +
  "        if (\"post\" === t3.order) {\n" +
  "          r2.push(o2);\n" +
  "          continue;\n" +
  "        }\n" +
  "      } else\n" +
  "        s2(t3, e4, o2);\n" +
  "      n2.push(o2);\n" +
  "    }\n" +
  "  }\n" +
  "  return [...i2, ...n2, ...r2];\n" +
  "}\n" +
  "function Cu(e4, t2, s2) {\n" +
  "  \"function\" != typeof e4 && Qe(function(e5, t3) {\n" +
  "    return { code: ft, hook: e5, message: `Error running plugin hook \"\u{24}{e5}\" for plugin \"\u{24}{t3}\", expected a function hook or an object with a \"handler\" function.`, plugin: t3 };\n" +
  "  }(t2, s2.name));\n" +
  "}\n" +
  "function \u{24}u(e4, t2, s2) {\n" +
  "  if (\"string\" != typeof e4 && \"function\" != typeof e4)\n" +
  "    return Qe(function(e5, t3) {\n" +
  "      return { code: ft, hook: e5, message: `Error running plugin hook \"\u{24}{e5}\" for plugin \"\u{24}{t3}\", expected a string, a function hook or an object with a \"handler\" string or function.`, plugin: t3 };\n" +
  "    }(t2, s2.name));\n" +
  "}\n" +
  "function Nu() {\n" +
  "}\n" +
  "class _u {\n" +
  "  constructor(e4) {\n" +
  "    this.maxParallel = e4, this.queue = [], this.workerCount = 0;\n" +
  "  }\n" +
  "  run(e4) {\n" +
  "    return new Promise((t2, s2) => {\n" +
  "      this.queue.push({ reject: s2, resolve: t2, task: e4 }), this.work();\n" +
  "    });\n" +
  "  }\n" +
  "  async work() {\n" +
  "    if (this.workerCount >= this.maxParallel)\n" +
  "      return;\n" +
  "    let e4;\n" +
  "    for (this.workerCount++; e4 = this.queue.shift(); ) {\n" +
  "      const { reject: t2, resolve: s2, task: i2 } = e4;\n" +
  "      try {\n" +
  "        s2(await i2());\n" +
  "      } catch (e5) {\n" +
  "        t2(e5);\n" +
  "      }\n" +
  "    }\n" +
  "    this.workerCount--;\n" +
  "  }\n" +
  "}\n" +
  "class Ru {\n" +
  "  constructor(e4, t2) {\n" +
  "    var _a2, _b;\n" +
  "    if (this.options = e4, this.astLru = function(e5) {\n" +
  "      var t3, s2, i2, n2 = e5 || 1;\n" +
  "      function r2(e6, r3) {\n" +
  "        ++t3 > n2 && (i2 = s2, o2(1), ++t3), s2[e6] = r3;\n" +
  "      }\n" +
  "      function o2(e6) {\n" +
  "        t3 = 0, s2 = /* @__PURE__ */ Object.create(null), e6 || (i2 = /* @__PURE__ */ Object.create(null));\n" +
  "      }\n" +
  "      return o2(), { clear: o2, has: function(e6) {\n" +
  "        return void 0 !== s2[e6] || void 0 !== i2[e6];\n" +
  "      }, get: function(e6) {\n" +
  "        var t4 = s2[e6];\n" +
  "        return void 0 !== t4 ? t4 : void 0 !== (t4 = i2[e6]) ? (r2(e6, t4), t4) : void 0;\n" +
  "      }, set: function(e6, t4) {\n" +
  "        void 0 !== s2[e6] ? s2[e6] = t4 : r2(e6, t4);\n" +
  "      } };\n" +
  "    }(5), this.cachedModules = /* @__PURE__ */ new Map(), this.deoptimizationTracker = new te(), this.entryModules = [], this.modulesById = /* @__PURE__ */ new Map(), this.needsTreeshakingPass = false, this.phase = bo.LOAD_AND_PARSE, this.scope = new fu(), this.watchFiles = /* @__PURE__ */ Object.create(null), this.watchMode = false, this.externalModules = [], this.implicitEntryModules = [], this.modules = [], this.getModuleInfo = (e5) => {\n" +
  "      const t3 = this.modulesById.get(e5);\n" +
  "      return t3 ? t3.info : null;\n" +
  "    }, false !== e4.cache) {\n" +
  "      if ((_a2 = e4.cache) == null ? void 0 : _a2.modules)\n" +
  "        for (const t3 of e4.cache.modules)\n" +
  "          this.cachedModules.set(t3.id, t3);\n" +
  "      this.pluginCache = ((_b = e4.cache) == null ? void 0 : _b.plugins) || /* @__PURE__ */ Object.create(null);\n" +
  "      for (const e5 in this.pluginCache) {\n" +
  "        const t3 = this.pluginCache[e5];\n" +
  "        for (const e6 of Object.values(t3))\n" +
  "          e6[0]++;\n" +
  "      }\n" +
  "    }\n" +
  "    if (t2) {\n" +
  "      this.watchMode = true;\n" +
  "      const e5 = (...e6) => this.pluginDriver.hookParallel(\"watchChange\", e6), s2 = () => this.pluginDriver.hookParallel(\"closeWatcher\", []);\n" +
  "      t2.onCurrentRun(\"change\", e5), t2.onCurrentRun(\"close\", s2);\n" +
  "    }\n" +
  "    this.pluginDriver = new wu(this, e4, e4.plugins, this.pluginCache), this.acornParser = Tc.extend(...e4.acornInjectPlugins), this.moduleLoader = new cu(this, this.modulesById, this.options, this.pluginDriver), this.fileOperationQueue = new _u(e4.maxParallelFileOps), this.pureFunctions = (({ treeshake: e5 }) => {\n" +
  "      const t3 = /* @__PURE__ */ Object.create(null);\n" +
  "      for (const s2 of e5 ? e5.manualPureFunctions : []) {\n" +
  "        let e6 = t3;\n" +
  "        for (const t4 of s2.split(\".\"))\n" +
  "          e6 = e6[t4] || (e6[t4] = /* @__PURE__ */ Object.create(null));\n" +
  "        e6[ji] = true;\n" +
  "      }\n" +
  "      return t3;\n" +
  "    })(e4);\n" +
  "  }\n" +
  "  async build() {\n" +
  "    Oo(\"generate module graph\", 2), await this.generateModuleGraph(), Do(\"generate module graph\", 2), Oo(\"sort and bind modules\", 2), this.phase = bo.ANALYSE, this.sortModules(), Do(\"sort and bind modules\", 2), Oo(\"mark included statements\", 2), this.includeStatements(), Do(\"mark included statements\", 2), this.phase = bo.GENERATE;\n" +
  "  }\n" +
  "  contextParse(e4, t2 = {}) {\n" +
  "    const s2 = t2.onComment, i2 = [];\n" +
  "    t2.onComment = s2 && \"function\" == typeof s2 ? (e5, n3, r2, o2, ...a2) => (i2.push({ end: o2, start: r2, type: e5 ? \"Block\" : \"Line\", value: n3 }), s2.call(t2, e5, n3, r2, o2, ...a2)) : i2;\n" +
  "    const n2 = this.acornParser.parse(e4, { ...this.options.acorn, ...t2 });\n" +
  "    return \"object\" == typeof s2 && s2.push(...i2), t2.onComment = s2, function(e5, t3, s3) {\n" +
  "      const i3 = [], n3 = [];\n" +
  "      for (const t4 of e5) {\n" +
  "        for (const [e6, s4] of Xs)\n" +
  "          s4.test(t4.value) && i3.push({ ...t4, annotationType: e6 });\n" +
  "        js.test(t4.value) && n3.push(t4);\n" +
  "      }\n" +
  "      for (const e6 of n3)\n" +
  "        Qs(t3, e6, false);\n" +
  "      Ws(t3, { annotationIndex: 0, annotations: i3, code: s3 });\n" +
  "    }(i2, n2, e4), n2;\n" +
  "  }\n" +
  "  getCache() {\n" +
  "    for (const e4 in this.pluginCache) {\n" +
  "      const t2 = this.pluginCache[e4];\n" +
  "      let s2 = true;\n" +
  "      for (const [e5, i2] of Object.entries(t2))\n" +
  "        i2[0] >= this.options.experimentalCacheExpiry ? delete t2[e5] : s2 = false;\n" +
  "      s2 && delete this.pluginCache[e4];\n" +
  "    }\n" +
  "    return { modules: this.modules.map((e4) => e4.toJSON()), plugins: this.pluginCache };\n" +
  "  }\n" +
  "  async generateModuleGraph() {\n" +
  "    var e4;\n" +
  "    if ({ entryModules: this.entryModules, implicitEntryModules: this.implicitEntryModules } = await this.moduleLoader.addEntryModules((e4 = this.options.input, Array.isArray(e4) ? e4.map((e5) => ({ fileName: null, id: e5, implicitlyLoadedAfter: [], importer: void 0, name: null })) : Object.entries(e4).map(([e5, t2]) => ({ fileName: null, id: t2, implicitlyLoadedAfter: [], importer: void 0, name: e5 }))), true), 0 === this.entryModules.length)\n" +
  "      throw new Error(\"You must supply options.input to rollup\");\n" +
  "    for (const e5 of this.modulesById.values())\n" +
  "      e5 instanceof jo ? this.modules.push(e5) : this.externalModules.push(e5);\n" +
  "  }\n" +
  "  includeStatements() {\n" +
  "    const e4 = [...this.entryModules, ...this.implicitEntryModules];\n" +
  "    for (const t2 of e4)\n" +
  "      Vo(t2);\n" +
  "    if (this.options.treeshake) {\n" +
  "      let t2 = 1;\n" +
  "      do {\n" +
  "        Oo(`treeshaking pass \u{24}{t2}`, 3), this.needsTreeshakingPass = false;\n" +
  "        for (const e5 of this.modules)\n" +
  "          e5.isExecuted && (\"no-treeshake\" === e5.info.moduleSideEffects ? e5.includeAllInBundle() : e5.include());\n" +
  "        if (1 === t2)\n" +
  "          for (const t3 of e4)\n" +
  "            false !== t3.preserveSignature && (t3.includeAllExports(false), this.needsTreeshakingPass = true);\n" +
  "        Do(\"treeshaking pass \" + t2++, 3);\n" +
  "      } while (this.needsTreeshakingPass);\n" +
  "    } else\n" +
  "      for (const e5 of this.modules)\n" +
  "        e5.includeAllInBundle();\n" +
  "    for (const e5 of this.externalModules)\n" +
  "      e5.warnUnusedImports();\n" +
  "    for (const e5 of this.implicitEntryModules)\n" +
  "      for (const t2 of e5.implicitlyLoadedAfter)\n" +
  "        t2.info.isEntry || t2.isIncluded() || Qe(Gt(t2));\n" +
  "  }\n" +
  "  sortModules() {\n" +
  "    const { orderedModules: e4, cyclePaths: t2 } = function(e5) {\n" +
  "      let t3 = 0;\n" +
  "      const s2 = [], i2 = /* @__PURE__ */ new Set(), n2 = /* @__PURE__ */ new Set(), r2 = /* @__PURE__ */ new Map(), o2 = [], a2 = (e6) => {\n" +
  "        if (e6 instanceof jo) {\n" +
  "          for (const t4 of e6.dependencies)\n" +
  "            r2.has(t4) ? i2.has(t4) || s2.push(Ja(t4, e6, r2)) : (r2.set(t4, e6), a2(t4));\n" +
  "          for (const t4 of e6.implicitlyLoadedBefore)\n" +
  "            n2.add(t4);\n" +
  "          for (const { resolution: t4 } of e6.dynamicImports)\n" +
  "            t4 instanceof jo && n2.add(t4);\n" +
  "          o2.push(e6);\n" +
  "        }\n" +
  "        e6.execIndex = t3++, i2.add(e6);\n" +
  "      };\n" +
  "      for (const t4 of e5)\n" +
  "        r2.has(t4) || (r2.set(t4, null), a2(t4));\n" +
  "      for (const e6 of n2)\n" +
  "        r2.has(e6) || (r2.set(e6, null), a2(e6));\n" +
  "      return { cyclePaths: s2, orderedModules: o2 };\n" +
  "    }(this.entryModules);\n" +
  "    for (const e5 of t2)\n" +
  "      this.options.onLog(Ae, Lt(e5));\n" +
  "    this.modules = e4;\n" +
  "    for (const e5 of this.modules)\n" +
  "      e5.bindReferences();\n" +
  "    this.warnForMissingExports();\n" +
  "  }\n" +
  "  warnForMissingExports() {\n" +
  "    for (const e4 of this.modules)\n" +
  "      for (const t2 of e4.importDescriptions.values())\n" +
  "        \"*\" === t2.name || t2.module.getVariableForExportName(t2.name)[0] || e4.log(Ae, Ut(t2.name, e4.id, t2.module.id), t2.start);\n" +
  "  }\n" +
  "}\n" +
  "function Mu(e4, t2) {\n" +
  "  return t2();\n" +
  "}\n" +
  "function Ou(t2, s2, i2, n2) {\n" +
  "  t2 = Pu(\"onLog\", t2);\n" +
  "  const r2 = we[n2], o2 = (n3, a2, l2 = xe) => {\n" +
  "    if (!(we[n3] < r2)) {\n" +
  "      for (const s3 of t2) {\n" +
  "        if (l2.has(s3))\n" +
  "          continue;\n" +
  "        const { onLog: t3 } = s3, c2 = (e4) => we[e4] < r2 ? Ui : (t4) => o2(e4, Jh(t4), new Set(l2).add(s3));\n" +
  "        if (false === (\"handler\" in t3 ? t3.handler : t3).call({ debug: c2(Ie), error: (e4) => Qe(Jh(e4)), info: c2(ke), meta: { rollupVersion: e, watchMode: i2 }, warn: c2(Ae) }, n3, a2))\n" +
  "          return;\n" +
  "      }\n" +
  "      s2(n3, a2);\n" +
  "    }\n" +
  "  };\n" +
  "  return o2;\n" +
  "}\n" +
  "const Du = \"{\".charCodeAt(0), Lu = \" \".charCodeAt(0), Tu = \"assert\";\n" +
  "function Vu(e4) {\n" +
  "  const t2 = e4.acorn || zh, { tokTypes: s2, TokenType: i2 } = t2;\n" +
  "  return class extends e4 {\n" +
  "    constructor(...e5) {\n" +
  "      super(...e5), this.assertToken = new i2(Tu);\n" +
  "    }\n" +
  "    _codeAt(e5) {\n" +
  "      return this.input.charCodeAt(e5);\n" +
  "    }\n" +
  "    _eat(e5) {\n" +
  "      this.type !== e5 && this.unexpected(), this.next();\n" +
  "    }\n" +
  "    readToken(e5) {\n" +
  "      let t3 = 0;\n" +
  "      for (; t3 < 6; t3++)\n" +
  "        if (this._codeAt(this.pos + t3) !== Tu.charCodeAt(t3))\n" +
  "          return super.readToken(e5);\n" +
  "      for (; this._codeAt(this.pos + t3) !== Du; t3++)\n" +
  "        if (this._codeAt(this.pos + t3) !== Lu)\n" +
  "          return super.readToken(e5);\n" +
  "      return \"{\" === this.type.label ? super.readToken(e5) : (this.pos += 6, this.finishToken(this.assertToken));\n" +
  "    }\n" +
  "    parseDynamicImport(e5) {\n" +
  "      if (this.next(), e5.source = this.parseMaybeAssign(), this.eat(s2.comma)) {\n" +
  "        const t3 = this.parseObj(false);\n" +
  "        e5.arguments = [t3];\n" +
  "      }\n" +
  "      return this._eat(s2.parenR), this.finishNode(e5, \"ImportExpression\");\n" +
  "    }\n" +
  "    parseExport(e5, t3) {\n" +
  "      if (this.next(), this.eat(s2.star)) {\n" +
  "        if (this.options.ecmaVersion >= 11 && (this.eatContextual(\"as\") ? (e5.exported = this.parseIdent(true), this.checkExport(t3, e5.exported.name, this.lastTokStart)) : e5.exported = null), this.expectContextual(\"from\"), this.type !== s2.string && this.unexpected(), e5.source = this.parseExprAtom(), this.type === this.assertToken || this.type === s2._with) {\n" +
  "          this.next();\n" +
  "          const t4 = this.parseImportAssertions();\n" +
  "          t4 && (e5.assertions = t4);\n" +
  "        }\n" +
  "        return this.semicolon(), this.finishNode(e5, \"ExportAllDeclaration\");\n" +
  "      }\n" +
  "      if (this.eat(s2._default)) {\n" +
  "        var i3;\n" +
  "        if (this.checkExport(t3, \"default\", this.lastTokStart), this.type === s2._function || (i3 = this.isAsyncFunction())) {\n" +
  "          var n2 = this.startNode();\n" +
  "          this.next(), i3 && this.next(), e5.declaration = this.parseFunction(n2, 5, false, i3);\n" +
  "        } else if (this.type === s2._class) {\n" +
  "          var r2 = this.startNode();\n" +
  "          e5.declaration = this.parseClass(r2, \"nullableID\");\n" +
  "        } else\n" +
  "          e5.declaration = this.parseMaybeAssign(), this.semicolon();\n" +
  "        return this.finishNode(e5, \"ExportDefaultDeclaration\");\n" +
  "      }\n" +
  "      if (this.shouldParseExportStatement())\n" +
  "        e5.declaration = this.parseStatement(null), \"VariableDeclaration\" === e5.declaration.type ? this.checkVariableExport(t3, e5.declaration.declarations) : this.checkExport(t3, e5.declaration.id.name, e5.declaration.id.start), e5.specifiers = [], e5.source = null;\n" +
  "      else {\n" +
  "        if (e5.declaration = null, e5.specifiers = this.parseExportSpecifiers(t3), this.eatContextual(\"from\")) {\n" +
  "          if (this.type !== s2.string && this.unexpected(), e5.source = this.parseExprAtom(), this.type === this.assertToken || this.type === s2._with) {\n" +
  "            this.next();\n" +
  "            const t4 = this.parseImportAssertions();\n" +
  "            t4 && (e5.assertions = t4);\n" +
  "          }\n" +
  "        } else {\n" +
  "          for (var o2 = 0, a2 = e5.specifiers; o2 < a2.length; o2 += 1) {\n" +
  "            var l2 = a2[o2];\n" +
  "            this.checkUnreserved(l2.local), this.checkLocalExport(l2.local);\n" +
  "          }\n" +
  "          e5.source = null;\n" +
  "        }\n" +
  "        this.semicolon();\n" +
  "      }\n" +
  "      return this.finishNode(e5, \"ExportNamedDeclaration\");\n" +
  "    }\n" +
  "    parseImport(e5) {\n" +
  "      if (this.next(), this.type === s2.string ? (e5.specifiers = [], e5.source = this.parseExprAtom()) : (e5.specifiers = this.parseImportSpecifiers(), this.expectContextual(\"from\"), e5.source = this.type === s2.string ? this.parseExprAtom() : this.unexpected()), this.type === this.assertToken || this.type == s2._with) {\n" +
  "        this.next();\n" +
  "        const t3 = this.parseImportAssertions();\n" +
  "        t3 && (e5.assertions = t3);\n" +
  "      }\n" +
  "      return this.semicolon(), this.finishNode(e5, \"ImportDeclaration\");\n" +
  "    }\n" +
  "    parseImportAssertions() {\n" +
  "      this._eat(s2.braceL);\n" +
  "      const e5 = this.parseAssertEntries();\n" +
  "      return this._eat(s2.braceR), e5;\n" +
  "    }\n" +
  "    parseAssertEntries() {\n" +
  "      const e5 = [], t3 = /* @__PURE__ */ new Set();\n" +
  "      do {\n" +
  "        if (this.type === s2.braceR)\n" +
  "          break;\n" +
  "        const i3 = this.startNode();\n" +
  "        let n2;\n" +
  "        n2 = this.type === s2.string ? this.parseLiteral(this.value) : this.parseIdent(true), this.next(), i3.key = n2, t3.has(i3.key.name) && this.raise(this.pos, \"Duplicated key in assertions\"), t3.add(i3.key.name), this.type !== s2.string && this.raise(this.pos, \"Only string is supported as an assertion value\"), i3.value = this.parseLiteral(this.value), e5.push(this.finishNode(i3, \"ImportAttribute\"));\n" +
  "      } while (this.eat(s2.comma));\n" +
  "      return e5;\n" +
  "    }\n" +
  "  };\n" +
  "}\n" +
  "function Bu(e4) {\n" +
  "  return Array.isArray(e4) ? e4.filter(Boolean) : e4 ? [e4] : [];\n" +
  "}\n" +
  "const zu = (e4) => ({ ecmaVersion: \"latest\", sourceType: \"module\", ...e4.acorn }), Fu = (e4) => [Vu, ...Bu(e4.acornInjectPlugins)], ju = (e4) => {\n" +
  "  var _a2;\n" +
  "  return true === e4.cache ? void 0 : ((_a2 = e4.cache) == null ? void 0 : _a2.cache) || e4.cache;\n" +
  "}, Uu = (e4) => {\n" +
  "  if (true === e4)\n" +
  "    return () => true;\n" +
  "  if (\"function\" == typeof e4)\n" +
  "    return (t2, ...s2) => !t2.startsWith(\"\\0\") && e4(t2, ...s2) || false;\n" +
  "  if (e4) {\n" +
  "    const t2 = /* @__PURE__ */ new Set(), s2 = [];\n" +
  "    for (const i2 of Bu(e4))\n" +
  "      i2 instanceof RegExp ? s2.push(i2) : t2.add(i2);\n" +
  "    return (e5, ...i2) => t2.has(e5) || s2.some((t3) => t3.test(e5));\n" +
  "  }\n" +
  "  return () => false;\n" +
  "}, Gu = (e4, t2, s2) => {\n" +
  "  const i2 = e4.inlineDynamicImports;\n" +
  "  return i2 && Zt('The \"inlineDynamicImports\" option is deprecated. Use the \"output.inlineDynamicImports\" option instead.', We, true, t2, s2), i2;\n" +
  "}, Wu = (e4) => {\n" +
  "  const t2 = e4.input;\n" +
  "  return null == t2 ? [] : \"string\" == typeof t2 ? [t2] : t2;\n" +
  "}, qu = (e4, t2, s2) => {\n" +
  "  const i2 = e4.manualChunks;\n" +
  "  return i2 && Zt('The \"manualChunks\" option is deprecated. Use the \"output.manualChunks\" option instead.', He, true, t2, s2), i2;\n" +
  "}, Hu = (e4, t2, s2) => {\n" +
  "  const i2 = e4.maxParallelFileReads;\n" +
  "  \"number\" == typeof i2 && Zt('The \"maxParallelFileReads\" option is deprecated. Use the \"maxParallelFileOps\" option instead.', \"configuration-options/#maxparallelfileops\", true, t2, s2);\n" +
  "  const n2 = e4.maxParallelFileOps ?? i2;\n" +
  "  return \"number\" == typeof n2 ? n2 <= 0 ? 1 / 0 : n2 : 20;\n" +
  "}, Ku = (e4, t2) => {\n" +
  "  const s2 = e4.moduleContext;\n" +
  "  if (\"function\" == typeof s2)\n" +
  "    return (e5) => s2(e5) ?? t2;\n" +
  "  if (s2) {\n" +
  "    const e5 = /* @__PURE__ */ Object.create(null);\n" +
  "    for (const [t3, i2] of Object.entries(s2))\n" +
  "      e5[R(t3)] = i2;\n" +
  "    return (s3) => e5[s3] ?? t2;\n" +
  "  }\n" +
  "  return () => t2;\n" +
  "}, Yu = (e4, t2, s2) => {\n" +
  "  const i2 = e4.preserveModules;\n" +
  "  return i2 && Zt('The \"preserveModules\" option is deprecated. Use the \"output.preserveModules\" option instead.', \"configuration-options/#output-preservemodules\", true, t2, s2), i2;\n" +
  "}, Xu = (e4) => {\n" +
  "  if (false === e4.treeshake)\n" +
  "    return false;\n" +
  "  const t2 = ru(e4.treeshake, iu, \"treeshake\", \"configuration-options/#treeshake\", \"false, true, \");\n" +
  "  return { annotations: false !== t2.annotations, correctVarValueBeforeDeclaration: true === t2.correctVarValueBeforeDeclaration, manualPureFunctions: t2.manualPureFunctions ?? ye, moduleSideEffects: Qu(t2.moduleSideEffects), propertyReadSideEffects: \"always\" === t2.propertyReadSideEffects ? \"always\" : false !== t2.propertyReadSideEffects, tryCatchDeoptimization: false !== t2.tryCatchDeoptimization, unknownGlobalSideEffects: false !== t2.unknownGlobalSideEffects };\n" +
  "}, Qu = (e4) => {\n" +
  "  if (\"boolean\" == typeof e4)\n" +
  "    return () => e4;\n" +
  "  if (\"no-external\" === e4)\n" +
  "    return (e5, t2) => !t2;\n" +
  "  if (\"function\" == typeof e4)\n" +
  "    return (t2, s2) => !!t2.startsWith(\"\\0\") || false !== e4(t2, s2);\n" +
  "  if (Array.isArray(e4)) {\n" +
  "    const t2 = new Set(e4);\n" +
  "    return (e5) => t2.has(e5);\n" +
  "  }\n" +
  "  return e4 && Qe(jt(\"treeshake.moduleSideEffects\", \"configuration-options/#treeshake-modulesideeffects\", 'please use one of false, \"no-external\", a function or an array')), () => true;\n" +
  "}, Zu = /[\\u0000-\\u001F\"#\u{24}&*+,:;<=>?[\\]^`{|}\\u007F]/g, Ju = /^[a-z]:/i;\n" +
  "function ed(e4) {\n" +
  "  const t2 = Ju.exec(e4), s2 = t2 ? t2[0] : \"\";\n" +
  "  return s2 + e4.slice(s2.length).replace(Zu, \"_\");\n" +
  "}\n" +
  "const td = (e4, t2, s2) => {\n" +
  "  const { file: i2 } = e4;\n" +
  "  if (\"string\" == typeof i2) {\n" +
  "    if (t2)\n" +
  "      return Qe(jt(\"output.file\", Be, 'you must set \"output.dir\" instead of \"output.file\" when using the \"output.preserveModules\" option'));\n" +
  "    if (!Array.isArray(s2.input))\n" +
  "      return Qe(jt(\"output.file\", Be, 'you must set \"output.dir\" instead of \"output.file\" when providing named inputs'));\n" +
  "  }\n" +
  "  return i2;\n" +
  "}, sd = (e4) => {\n" +
  "  const t2 = e4.format;\n" +
  "  switch (t2) {\n" +
  "    case void 0:\n" +
  "    case \"es\":\n" +
  "    case \"esm\":\n" +
  "    case \"module\":\n" +
  "      return \"es\";\n" +
  "    case \"cjs\":\n" +
  "    case \"commonjs\":\n" +
  "      return \"cjs\";\n" +
  "    case \"system\":\n" +
  "    case \"systemjs\":\n" +
  "      return \"system\";\n" +
  "    case \"amd\":\n" +
  "    case \"iife\":\n" +
  "    case \"umd\":\n" +
  "      return t2;\n" +
  "    default:\n" +
  "      return Qe(jt(\"output.format\", je, 'Valid values are \"amd\", \"cjs\", \"system\", \"es\", \"iife\" or \"umd\"', t2));\n" +
  "  }\n" +
  "}, id = (e4, t2) => {\n" +
  "  const s2 = (e4.inlineDynamicImports ?? t2.inlineDynamicImports) || false, { input: i2 } = t2;\n" +
  "  return s2 && (Array.isArray(i2) ? i2 : Object.keys(i2)).length > 1 ? Qe(jt(\"output.inlineDynamicImports\", We, 'multiple inputs are not supported when \"output.inlineDynamicImports\" is true')) : s2;\n" +
  "}, nd = (e4, t2, s2) => {\n" +
  "  const i2 = (e4.preserveModules ?? s2.preserveModules) || false;\n" +
  "  if (i2) {\n" +
  "    if (t2)\n" +
  "      return Qe(jt(\"output.inlineDynamicImports\", We, 'this option is not supported for \"output.preserveModules\"'));\n" +
  "    if (false === s2.preserveEntrySignatures)\n" +
  "      return Qe(jt(\"preserveEntrySignatures\", \"configuration-options/#preserveentrysignatures\", 'setting this option to false is not supported for \"output.preserveModules\"'));\n" +
  "  }\n" +
  "  return i2;\n" +
  "}, rd = (e4, t2) => {\n" +
  "  const s2 = e4.preferConst;\n" +
  "  return null != s2 && Qt('The \"output.preferConst\" option is deprecated. Use the \"output.generatedCode.constBindings\" option instead.', \"configuration-options/#output-generatedcode-constbindings\", true, t2), !!s2;\n" +
  "}, od = (e4) => {\n" +
  "  const { preserveModulesRoot: t2 } = e4;\n" +
  "  if (null != t2)\n" +
  "    return R(t2);\n" +
  "}, ad = (e4) => {\n" +
  "  const t2 = { autoId: false, basePath: \"\", define: \"define\", forceJsExtensionForImports: false, ...e4.amd };\n" +
  "  return (t2.autoId || t2.basePath) && t2.id ? Qe(jt(\"output.amd.id\", Ve, 'this option cannot be used together with \"output.amd.autoId\"/\"output.amd.basePath\"')) : t2.basePath && !t2.autoId ? Qe(jt(\"output.amd.basePath\", \"configuration-options/#output-amd-basepath\", 'this option only works with \"output.amd.autoId\"')) : t2.autoId ? { autoId: true, basePath: t2.basePath, define: t2.define, forceJsExtensionForImports: t2.forceJsExtensionForImports } : { autoId: false, define: t2.define, forceJsExtensionForImports: t2.forceJsExtensionForImports, id: t2.id };\n" +
  "}, ld = (e4, t2) => {\n" +
  "  const s2 = e4[t2];\n" +
  "  return \"function\" == typeof s2 ? s2 : () => s2 || \"\";\n" +
  "}, cd = (e4, t2) => {\n" +
  "  const { dir: s2 } = e4;\n" +
  "  return \"string\" == typeof s2 && \"string\" == typeof t2 ? Qe(jt(\"output.dir\", Be, 'you must set either \"output.file\" for a single-file build or \"output.dir\" when generating multiple chunks')) : s2;\n" +
  "}, hd = (e4, t2, s2) => {\n" +
  "  const i2 = e4.dynamicImportFunction;\n" +
  "  return i2 && (Qt('The \"output.dynamicImportFunction\" option is deprecated. Use the \"renderDynamicImport\" plugin hook instead.', \"plugin-development/#renderdynamicimport\", true, t2), \"es\" !== s2 && t2.onLog(Ae, jt(\"output.dynamicImportFunction\", \"configuration-options/#output-dynamicimportfunction\", 'this option is ignored for formats other than \"es\"'))), i2;\n" +
  "}, ud = (e4, t2) => {\n" +
  "  const s2 = e4.entryFileNames;\n" +
  "  return null == s2 && t2.add(\"entryFileNames\"), s2 ?? \"[name].js\";\n" +
  "};\n" +
  "function dd(e4, t2) {\n" +
  "  const s2 = e4.experimentalDeepDynamicChunkOptimization;\n" +
  "  return null != s2 && Qt('The \"output.experimentalDeepDynamicChunkOptimization\" option is deprecated as Rollup always runs the full chunking algorithm now. The option should be removed.', Ue, true, t2), s2 || false;\n" +
  "}\n" +
  "function pd(e4, t2) {\n" +
  "  const s2 = e4.exports;\n" +
  "  if (null == s2)\n" +
  "    t2.add(\"exports\");\n" +
  "  else if (![\"default\", \"named\", \"none\", \"auto\"].includes(s2))\n" +
  "    return Qe({ code: ut, message: `\"output.exports\" must be \"default\", \"named\", \"none\", \"auto\", or left unspecified (defaults to \"auto\"), received \"\u{24}{s2}\".`, url: De(ze) });\n" +
  "  return s2 || \"auto\";\n" +
  "}\n" +
  "const fd = (e4, t2) => {\n" +
  "  const s2 = ru(e4.generatedCode, nu, \"output.generatedCode\", \"configuration-options/#output-generatedcode\", \"\");\n" +
  "  return { arrowFunctions: true === s2.arrowFunctions, constBindings: true === s2.constBindings || t2, objectShorthand: true === s2.objectShorthand, reservedNamesAsProps: false !== s2.reservedNamesAsProps, symbols: true === s2.symbols };\n" +
  "}, md = (e4, t2) => {\n" +
  "  if (t2)\n" +
  "    return \"\";\n" +
  "  const s2 = e4.indent;\n" +
  "  return false === s2 ? \"\" : s2 ?? true;\n" +
  "}, gd = /* @__PURE__ */ new Set([\"compat\", \"auto\", \"esModule\", \"default\", \"defaultOnly\"]), yd = (e4) => {\n" +
  "  const t2 = e4.interop;\n" +
  "  if (\"function\" == typeof t2) {\n" +
  "    const e5 = /* @__PURE__ */ Object.create(null);\n" +
  "    let s2 = null;\n" +
  "    return (i2) => null === i2 ? s2 || xd(s2 = t2(i2)) : i2 in e5 ? e5[i2] : xd(e5[i2] = t2(i2));\n" +
  "  }\n" +
  "  return void 0 === t2 ? () => \"default\" : () => xd(t2);\n" +
  "}, xd = (e4) => gd.has(e4) ? e4 : Qe(jt(\"output.interop\", qe, `use one of \u{24}{Array.from(gd, (e5) => JSON.stringify(e5)).join(\", \")}`, e4)), Ed = (e4, t2, s2, i2) => {\n" +
  "  const n2 = e4.manualChunks || i2.manualChunks;\n" +
  "  if (n2) {\n" +
  "    if (t2)\n" +
  "      return Qe(jt(\"output.manualChunks\", He, 'this option is not supported for \"output.inlineDynamicImports\"'));\n" +
  "    if (s2)\n" +
  "      return Qe(jt(\"output.manualChunks\", He, 'this option is not supported for \"output.preserveModules\"'));\n" +
  "  }\n" +
  "  return n2 || {};\n" +
  "}, bd = (e4, t2, s2) => e4.minifyInternalExports ?? (s2 || \"es\" === t2 || \"system\" === t2), vd = (e4, t2, s2) => {\n" +
  "  const i2 = e4.namespaceToStringTag;\n" +
  "  return null != i2 ? (Qt('The \"output.namespaceToStringTag\" option is deprecated. Use the \"output.generatedCode.symbols\" option instead.', \"configuration-options/#output-generatedcode-symbols\", true, s2), i2) : t2.symbols || false;\n" +
  "}, Sd = (e4, t2) => {\n" +
  "  const s2 = e4.sourcemapFileNames;\n" +
  "  return null == s2 && t2.add(\"sourcemapFileNames\"), s2;\n" +
  "}, Ad = (e4) => {\n" +
  "  const { sourcemapBaseUrl: t2 } = e4;\n" +
  "  if (t2)\n" +
  "    return function(e5) {\n" +
  "      try {\n" +
  "        new URL(e5);\n" +
  "      } catch {\n" +
  "        return false;\n" +
  "      }\n" +
  "      return true;\n" +
  "    }(t2) ? (s2 = t2).endsWith(\"/\") ? s2 : s2 + \"/\" : Qe(jt(\"output.sourcemapBaseUrl\", \"configuration-options/#output-sourcemapbaseurl\", `must be a valid URL, received \u{24}{JSON.stringify(t2)}`));\n" +
  "  var s2;\n" +
  "};\n" +
  "function kd(t2) {\n" +
  "  return async function(t3, s2) {\n" +
  "    const { options: i2, unsetOptions: n2 } = await async function(t4, s3) {\n" +
  "      if (!t4)\n" +
  "        throw new Error(\"You must supply an options object to rollup\");\n" +
  "      const i3 = await async function(t5, s4) {\n" +
  "        const i4 = Pu(\"options\", await ou(t5.plugins)), n4 = t5.logLevel || ke, r4 = Ou(i4, Xh(t5, n4), s4, n4);\n" +
  "        for (const o3 of i4) {\n" +
  "          const { name: i5, options: a3 } = o3, l2 = \"handler\" in a3 ? a3.handler : a3, c2 = await l2.call({ debug: Au(Ie, \"PLUGIN_LOG\", r4, i5, n4), error: (e4) => Qe(qt(Jh(e4), i5, { hook: \"onLog\" })), info: Au(ke, \"PLUGIN_LOG\", r4, i5, n4), meta: { rollupVersion: e, watchMode: s4 }, warn: Au(Ae, \"PLUGIN_WARNING\", r4, i5, n4) }, t5);\n" +
  "          c2 && (t5 = c2);\n" +
  "        }\n" +
  "        return t5;\n" +
  "      }(t4, s3), { options: n3, unsetOptions: r3 } = await async function(e4, t5) {\n" +
  "        const s4 = /* @__PURE__ */ new Set(), i4 = e4.context ?? \"undefined\", n4 = await ou(e4.plugins), r4 = e4.logLevel || ke, o3 = Ou(n4, Xh(e4, r4), t5, r4), a3 = e4.strictDeprecations || false, l2 = Hu(e4, o3, a3), c2 = { acorn: zu(e4), acornInjectPlugins: Fu(e4), cache: ju(e4), context: i4, experimentalCacheExpiry: e4.experimentalCacheExpiry ?? 10, experimentalLogSideEffects: e4.experimentalLogSideEffects || false, external: Uu(e4.external), inlineDynamicImports: Gu(e4, o3, a3), input: Wu(e4), logLevel: r4, makeAbsoluteExternalsRelative: e4.makeAbsoluteExternalsRelative ?? \"ifRelativeSource\", manualChunks: qu(e4, o3, a3), maxParallelFileOps: l2, maxParallelFileReads: l2, moduleContext: Ku(e4, i4), onLog: o3, onwarn: (e5) => o3(Ae, e5), perf: e4.perf || false, plugins: n4, preserveEntrySignatures: e4.preserveEntrySignatures ?? \"exports-only\", preserveModules: Yu(e4, o3, a3), preserveSymlinks: e4.preserveSymlinks || false, shimMissingExports: e4.shimMissingExports || false, strictDeprecations: a3, treeshake: Xu(e4) };\n" +
  "        return su(e4, [...Object.keys(c2), \"watch\"], \"input options\", o3, /^(output)\u{24}/), { options: c2, unsetOptions: s4 };\n" +
  "      }(i3, s3);\n" +
  "      return Id(n3.plugins, qh), { options: n3, unsetOptions: r3 };\n" +
  "    }(t3, null !== s2);\n" +
  "    !function(e4) {\n" +
  "      e4.perf ? (\u{24}o = /* @__PURE__ */ new Map(), Oo = _o, Do = Ro, e4.plugins = e4.plugins.map(To)) : (Oo = Ui, Do = Ui);\n" +
  "    }(i2);\n" +
  "    const r2 = new Ru(i2, s2), o2 = false !== t3.cache;\n" +
  "    t3.cache && (i2.cache = void 0, t3.cache = void 0);\n" +
  "    Oo(\"BUILD\", 1), await Mu(r2.pluginDriver, async () => {\n" +
  "      try {\n" +
  "        Oo(\"initialize\", 2), await r2.pluginDriver.hookParallel(\"buildStart\", [i2]), Do(\"initialize\", 2), await r2.build();\n" +
  "      } catch (e4) {\n" +
  "        const t4 = Object.keys(r2.watchFiles);\n" +
  "        throw t4.length > 0 && (e4.watchFiles = t4), await r2.pluginDriver.hookParallel(\"buildEnd\", [e4]), await r2.pluginDriver.hookParallel(\"closeBundle\", []), e4;\n" +
  "      }\n" +
  "      await r2.pluginDriver.hookParallel(\"buildEnd\", []);\n" +
  "    }), Do(\"BUILD\", 1);\n" +
  "    const a2 = { cache: o2 ? r2.getCache() : void 0, async close() {\n" +
  "      a2.closed || (a2.closed = true, await r2.pluginDriver.hookParallel(\"closeBundle\", []));\n" +
  "    }, closed: false, generate: async (e4) => a2.closed ? Qe(Mt()) : wd(false, i2, n2, e4, r2), watchFiles: Object.keys(r2.watchFiles), write: async (e4) => a2.closed ? Qe(Mt()) : wd(true, i2, n2, e4, r2) };\n" +
  "    i2.perf && (a2.getTimings = Mo);\n" +
  "    return a2;\n" +
  "  }(t2, null);\n" +
  "}\n" +
  "function Id(e4, t2) {\n" +
  "  for (const [s2, i2] of e4.entries())\n" +
  "    i2.name || (i2.name = `\u{24}{t2}\u{24}{s2 + 1}`);\n" +
  "}\n" +
  "async function wd(e4, t2, s2, i2, n2) {\n" +
  "  const { options: r2, outputPluginDriver: o2, unsetOptions: a2 } = await async function(e5, t3, s3, i3) {\n" +
  "    if (!e5)\n" +
  "      throw new Error(\"You must supply an options object\");\n" +
  "    const n3 = await ou(e5.plugins);\n" +
  "    Id(n3, Hh);\n" +
  "    const r3 = t3.createOutputPluginDriver(n3);\n" +
  "    return { ...await Pd(s3, i3, e5, r3), outputPluginDriver: r3 };\n" +
  "  }(i2, n2.pluginDriver, t2, s2);\n" +
  "  return Mu(0, async () => {\n" +
  "    const s3 = new Kl(r2, a2, t2, o2, n2), i3 = await s3.generate(e4);\n" +
  "    if (e4) {\n" +
  "      if (Oo(\"WRITE\", 1), !r2.dir && !r2.file)\n" +
  "        return Qe({ code: St, message: 'You must specify \"output.file\" or \"output.dir\" for the build.', url: De(Be) });\n" +
  "      await Promise.all(Object.values(i3).map((e5) => n2.fileOperationQueue.run(() => async function(e6, t3) {\n" +
  "        const s4 = R(t3.dir || \u{24}(t3.file), e6.fileName);\n" +
  "        return await jh(\u{24}(s4), { recursive: true }), Gh(s4, \"asset\" === e6.type ? e6.source : e6.code);\n" +
  "      }(e5, r2)))), await o2.hookParallel(\"writeBundle\", [r2, i3]), Do(\"WRITE\", 1);\n" +
  "    }\n" +
  "    return l2 = i3, { output: Object.values(l2).filter((e5) => Object.keys(e5).length > 0).sort((e5, t3) => \u{24}d(e5) - \u{24}d(t3)) };\n" +
  "    var l2;\n" +
  "  });\n" +
  "}\n" +
  "function Pd(e4, t2, s2, i2) {\n" +
  "  return async function(e5, t3, s3) {\n" +
  "    const i3 = new Set(s3), n2 = e5.compact || false, r2 = sd(e5), o2 = id(e5, t3), a2 = nd(e5, o2, t3), l2 = td(e5, a2, t3), c2 = rd(e5, t3), h2 = fd(e5, c2), u2 = { amd: ad(e5), assetFileNames: e5.assetFileNames ?? \"assets/[name]-[hash][extname]\", banner: ld(e5, \"banner\"), chunkFileNames: e5.chunkFileNames ?? \"[name]-[hash].js\", compact: n2, dir: cd(e5, l2), dynamicImportFunction: hd(e5, t3, r2), dynamicImportInCjs: e5.dynamicImportInCjs ?? true, entryFileNames: ud(e5, i3), esModule: e5.esModule ?? \"if-default-prop\", experimentalDeepDynamicChunkOptimization: dd(e5, t3), experimentalMinChunkSize: e5.experimentalMinChunkSize ?? 1, exports: pd(e5, i3), extend: e5.extend || false, externalImportAssertions: e5.externalImportAssertions ?? true, externalLiveBindings: e5.externalLiveBindings ?? true, file: l2, footer: ld(e5, \"footer\"), format: r2, freeze: e5.freeze ?? true, generatedCode: h2, globals: e5.globals || {}, hoistTransitiveImports: e5.hoistTransitiveImports ?? true, indent: md(e5, n2), inlineDynamicImports: o2, interop: yd(e5), intro: ld(e5, \"intro\"), manualChunks: Ed(e5, o2, a2, t3), minifyInternalExports: bd(e5, r2, n2), name: e5.name, namespaceToStringTag: vd(e5, h2, t3), noConflict: e5.noConflict || false, outro: ld(e5, \"outro\"), paths: e5.paths || {}, plugins: await ou(e5.plugins), preferConst: c2, preserveModules: a2, preserveModulesRoot: od(e5), sanitizeFileName: \"function\" == typeof e5.sanitizeFileName ? e5.sanitizeFileName : false === e5.sanitizeFileName ? (e6) => e6 : ed, sourcemap: e5.sourcemap || false, sourcemapBaseUrl: Ad(e5), sourcemapExcludeSources: e5.sourcemapExcludeSources || false, sourcemapFile: e5.sourcemapFile, sourcemapFileNames: Sd(e5, i3), sourcemapIgnoreList: \"function\" == typeof e5.sourcemapIgnoreList ? e5.sourcemapIgnoreList : false === e5.sourcemapIgnoreList ? () => false : (e6) => e6.includes(\"node_modules\"), sourcemapPathTransform: e5.sourcemapPathTransform, strict: e5.strict ?? true, systemNullSetters: e5.systemNullSetters ?? true, validate: e5.validate || false };\n" +
  "    return su(e5, Object.keys(u2), \"output options\", t3.onLog), { options: u2, unsetOptions: i3 };\n" +
  "  }(i2.hookReduceArg0Sync(\"outputOptions\", [s2], (e5, t3) => t3 || e5, (e5) => {\n" +
  "    const t3 = () => e5.error({ code: it, message: 'Cannot emit files or set asset sources in the \"outputOptions\" hook, use the \"renderStart\" hook instead.' });\n" +
  "    return { ...e5, emitFile: t3, setAssetSource: t3 };\n" +
  "  }), e4, t2);\n" +
  "}\n" +
  "var Cd;\n" +
  "function \u{24}d(e4) {\n" +
  "  return \"asset\" === e4.type ? Cd.ASSET : e4.isEntry ? Cd.ENTRY_CHUNK : Cd.SECONDARY_CHUNK;\n" +
  "}\n" +
  "!function(e4) {\n" +
  "  e4[e4.ENTRY_CHUNK = 0] = \"ENTRY_CHUNK\", e4[e4.SECONDARY_CHUNK = 1] = \"SECONDARY_CHUNK\", e4[e4.ASSET = 2] = \"ASSET\";\n" +
  "}(Cd || (Cd = {}));\n" +
  "function normalizeArray(parts, allowAboveRoot) {\n" +
  "  const res = [];\n" +
  "  for (var i2 = 0; i2 < parts.length; i2++) {\n" +
  "    const p2 = parts[i2];\n" +
  "    if (!p2 || p2 === \".\")\n" +
  "      continue;\n" +
  "    if (p2 === \"..\") {\n" +
  "      if (res.length && res[res.length - 1] !== \"..\") {\n" +
  "        res.pop();\n" +
  "      } else if (allowAboveRoot) {\n" +
  "        res.push(\"..\");\n" +
  "      }\n" +
  "    } else {\n" +
  "      res.push(p2);\n" +
  "    }\n" +
  "  }\n" +
  "  return res;\n" +
  "}\n" +
  "function absolutePath(path, basePath) {\n" +
  "  if (path.indexOf(\":\") > 0)\n" +
  "    return path;\n" +
  "  if (!path.startsWith(\"./\"))\n" +
  "    return path;\n" +
  "  let resolvedPath = path;\n" +
  "  if (basePath && !resolvedPath.startsWith(\"/\")) {\n" +
  "    resolvedPath = basePath + \"/../\" + path;\n" +
  "  }\n" +
  "  resolvedPath = normalizeArray(\n" +
  "    resolvedPath.split(\"/\"),\n" +
  "    false\n" +
  "  ).join(\"/\");\n" +
  "  return \"/\" + resolvedPath;\n" +
  "}\n" +
  "async function rollupTransform(path, source) {\n" +
  "  if (path.endsWith(\".lib\"))\n" +
  "    path += \".js\";\n" +
  "  const parts = absolutePath(\"./parts/\", path);\n" +
  "  const inputOptions = {\n" +
  "    input: path,\n" +
  "    shimMissingExports: false,\n" +
  "    treeshake: false,\n" +
  "    external(id2, importer) {\n" +
  "      id2 = absolutePath(id2, importer);\n" +
  "      return id2 != path && !id2.startsWith(parts);\n" +
  "    },\n" +
  "    plugins: [\n" +
  "      {\n" +
  "        name: \"rollup-adapter\",\n" +
  "        resolveId(importee, importer) {\n" +
  "          console.debug(\"resolveId:importee=\" + importee + \",importer=\" + importer);\n" +
  "          if (importee.endsWith(\".xjs\")) {\n" +
  "            importee = importee.substring(0, importee.length - \".xjs\".length) + \".js\";\n" +
  "          }\n" +
  "          if (!importee.endsWith(\".js\") && !importee.endsWith(\".mjs\")) {\n" +
  "            importee += \".js\";\n" +
  "          }\n" +
  "          return absolutePath(importee, importer);\n" +
  "        },\n" +
  "        load(id2) {\n" +
  "          console.debug(\"load:id=\" + id2);\n" +
  "          if (id2 == path) {\n" +
  "            return source;\n" +
  "          } else {\n" +
  "            return jsLibLoader(id2);\n" +
  "          }\n" +
  "        }\n" +
  "      }\n" +
  "      // commonjs(),\n" +
  "      // tsPlugin\n" +
  "    ]\n" +
  "  };\n" +
  "  const outputOptions = {\n" +
  "    format: \"system\",\n" +
  "    minifyInternalExports: false,\n" +
  "    //preserveModules:true,\n" +
  "    generatedCode: \"es2015\",\n" +
  "    chunkFileNames: \"[name]\",\n" +
  "    sanitizeFileName: false,\n" +
  "    // 如果为true, 'nop:utils'将被替换为/nop_utils\n" +
  "    manualChunks(id2) {\n" +
  "      return \"app\";\n" +
  "    }\n" +
  "  };\n" +
  "  const bundle = await kd(inputOptions);\n" +
  "  const generated = await bundle.generate(outputOptions);\n" +
  "  let { code } = generated.output[0];\n" +
  "  code = code.replace(/\\'\\.\\/@nop\\/utils\\.js\\'/g, \"'@nop/utils'\");\n" +
  "  return code;\n" +
  "}\n" +
  "export {\n" +
  "  rollupTransform\n" +
  "};\n" +
  ""

///|
///文本常量 other_text_90
let other_text_90 : String = "export {rollupTransform } from './libs/nop-server-tool.mjs'\n" +
  "\n" +
  "export function test_map(s){\n" +
  "    console.log('s='+s)\n" +
  "    return {\n" +
  "        a: 1,\n" +
  "        b: {\n" +
  "            c:[1,2,'a']\n" +
  "        }\n" +
  "    }\n" +
  "}"

///|
///文本常量 other_text_91
let other_text_91 : String = "/nop/web/beans/web-defaults.beans.xml"

///|
///文本常量 other_text_92
let other_text_92 : String = "test: a"

///|
///文本常量 other_text_93
let other_text_93 : String = "/nop/integration/beans/oss-defaults.beans.xml"

///|
///文本常量 other_text_94
let other_text_94 : String = "/nop/integration/beans/zxing-defaults.beans.xml"

///|
///文本常量 other_text_95
let other_text_95 : String = ""

///|
///文本常量 other_text_96
let other_text_96 : String = ""

///|
///文本常量 other_text_97
let other_text_97 : String = ""

///|
///文本常量 other_text_98
let other_text_98 : String = ""

///|
///文本常量 other_text_99
let other_text_99 : String = ""

///|
///文本常量 other_text_100
let other_text_100 : String = "io.nop.api.core.annotations.cache.Cache\n" +
  "io.nop.api.core.annotations.cache.CacheEvicts\n" +
  "io.nop.api.core.annotations.orm.SingleSession\n" +
  "io.nop.api.core.annotations.txn.TccMethod\n" +
  "io.nop.api.core.annotations.txn.TccTransactional\n" +
  "io.nop.api.core.annotations.txn.Transactional"

///|
///文本常量 other_text_101
let other_text_101 : String = ""

///|
///文本常量 other_text_102
let other_text_102 : String = ""

///|
///文本常量 other_text_103
let other_text_103 : String = "*\n" +
  "!target/*-runner\n" +
  "!target/*-runner.jar\n" +
  "!target/lib/*\n" +
  "!target/quarkus-app/*"

///|
///文本常量 other_text_104
let other_text_104 : String = "*.xml text eol=lf\n" +
  "*.yaml text eol=lf\n" +
  "*.xlib text eol=lf\n" +
  "*.xdef text eol=lf\n" +
  "*.xmeta text eol=lf\n" +
  "*.java text eol=lf\n" +
  "*.xwf text eol=lf\n" +
  "*.xgen text eol=lf\n" +
  "*.xrun text eol=lf\n" +
  "*.xtask text eol=lf\n" +
  "*.sql text eol=lf\n" +
  "*.json text eol=lf\n" +
  "*.json5 text eol=lf\n" +
  "*.xbiz text eol=lf\n" +
  "*.interp text eol=lf\n" +
  "*.tokens text eol=lf\n" +
  "*.xpl text eol=lf\n" +
  "*.md text eol=lf\n" +
  "*.csv text eol=lf\n" +
  ""

///|
///文本常量 other_text_105
let other_text_105 : String = "#Maven\n" +
  "target/\n" +
  "pom.xml.tag\n" +
  "pom.xml.releaseBackup\n" +
  "pom.xml.versionsBackup\n" +
  "release.properties\n" +
  ".flattened-pom.xml\n" +
  "\n" +
  "# Eclipse\n" +
  ".project\n" +
  ".classpath\n" +
  ".settings/\n" +
  "bin/\n" +
  "\n" +
  "# IntelliJ\n" +
  ".idea\n" +
  "*.ipr\n" +
  "*.iml\n" +
  "*.iws\n" +
  "\n" +
  "# NetBeans\n" +
  "nb-configuration.xml\n" +
  "\n" +
  "# Visual Studio Code\n" +
  ".vscode\n" +
  ".factorypath\n" +
  "\n" +
  "# OSX\n" +
  ".DS_Store\n" +
  "\n" +
  "# Vim\n" +
  "*.swp\n" +
  "*.swo\n" +
  "\n" +
  "# patch\n" +
  "*.orig\n" +
  "*.rej\n" +
  "\n" +
  "# Plugin directory\n" +
  "/.quarkus/cli/plugins/\n" +
  "\n" +
  "_dump\n" +
  "/db"

///|
///文本常量 other_text_106
let other_text_106 : String = ""

///|
///文本常量 other_text_107
let other_text_107 : String = ""

///|
///文本常量 other_text_108
let other_text_108 : String = ""

///|
///文本常量 other_text_109
let other_text_109 : String = ""

///|
///文本常量 other_text_110
let other_text_110 : String = "/nop/record/beans/record-mapping-defaults.beans.xml"

///|
///文本常量 other_text_111
let other_text_111 : String = "<simple name=\"a\" x:schema=\"/simple/simple.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "   <description>b</description>\n" +
  "</simple>"

///|
///文本常量 other_text_112
let other_text_112 : String = "/nop/message/beans/message-core-defaults.beans.xml"

///|
///文本常量 other_text_113
let other_text_113 : String = "/nop/message/kafka/beans/kafka-defaults.beans.xml\n" +
  ""

///|
///文本常量 other_text_114
let other_text_114 : String = "/nop/message/pulsar/beans/pulsar-defaults.beans.xml\n" +
  ""

///|
///文本常量 other_text_115
let other_text_115 : String = ""

///|
///文本常量 other_text_116
let other_text_116 : String = ""

///|
///文本常量 other_text_117
let other_text_117 : String = ""

///|
///文本常量 other_text_118
let other_text_118 : String = ""

///|
///文本常量 other_text_119
let other_text_119 : String = "/nop/http/beans/http-api.beans.xml"

///|
///文本常量 other_text_120
let other_text_120 : String = "/nop/http/beans/http-client-jdk.beans.xml"

///|
///文本常量 other_text_121
let other_text_121 : String = "/nop/http/beans/http-client-oauth.beans.xml"

///|
///文本常量 other_text_122
let other_text_122 : String = ""

///|
///文本常量 other_text_123
let other_text_123 : String = "/nop/dao/beans/dao-defaults.beans.xml"

///|
///文本常量 other_text_124
let other_text_124 : String = "/nop/db-migration/beans/default.beans.xml\n" + ""

///|
///文本常量 other_text_125
let other_text_125 : String = ""

///|
///文本常量 other_text_126
let other_text_126 : String = "/nop/dbtool/beans/dbtool-defaults.beans.xml\n" +
  ""

///|
///文本常量 other_text_127
let other_text_127 : String = "/nop/orm/beans/nop-orm-geo.beans.xml"

///|
///文本常量 other_text_128
let other_text_128 : String = ""

///|
///文本常量 other_text_129
let other_text_129 : String = "/nop/orm/beans/orm-defaults.beans.xml"

///|
///文本常量 other_text_130
let other_text_130 : String = ""

///|
///文本常量 other_text_131
let other_text_131 : String = ""

///|
///文本常量 other_text_132
let other_text_132 : String = "/nop/quarkus/beans/quarkus-defaults.beans.xml"

///|
///文本常量 other_text_133
let other_text_133 : String = "/nop/report/beans/report-chart-defaults.beans.xml\n" +
  ""

///|
///文本常量 other_text_134
let other_text_134 : String = "/nop/report/beans/report-defaults.beans.xml"

///|
///文本常量 other_text_135
let other_text_135 : String = ""

///|
///文本常量 other_text_136
let other_text_136 : String = ""

///|
///文本常量 other_text_137
let other_text_137 : String = "/nop/report/beans/report-ext.beans.xml"

///|
///文本常量 other_text_138
let other_text_138 : String = ""

///|
///文本常量 other_text_139
let other_text_139 : String = "/nop/report/beans/report-pdf-defaults.beans.xml"

///|
///文本常量 other_text_140
let other_text_140 : String = ""

///|
///文本常量 other_text_141
let other_text_141 : String = ""

///|
///文本常量 other_text_142
let other_text_142 : String = ""

///|
///文本常量 other_text_143
let other_text_143 : String = ""

///|
///文本常量 other_text_144
let other_text_144 : String = ""

///|
///文本常量 other_text_145
let other_text_145 : String = ""

///|
///文本常量 other_text_146
let other_text_146 : String = ""

///|
///文本常量 other_text_147
let other_text_147 : String = "/nop/rule/beans/rule-defaults.beans.xml"

///|
///文本常量 other_text_148
let other_text_148 : String = ""

///|
///文本常量 other_text_149
let other_text_149 : String = ""

///|
///文本常量 other_text_150
let other_text_150 : String = ""

///|
///文本常量 other_text_151
let other_text_151 : String = ""

///|
///文本常量 other_text_152
let other_text_152 : String = ""

///|
///文本常量 other_text_153
let other_text_153 : String = "/nop/search/beans/search-core.beans.xml"

///|
///文本常量 other_text_154
let other_text_154 : String = "/nop/search/beans/search-defaults.beans.xml"

///|
///文本常量 other_text_155
let other_text_155 : String = "/nop/auth/beans/auth-core-defaults.beans.xml"

///|
///文本常量 other_text_156
let other_text_156 : String = ""

///|
///文本常量 other_text_157
let other_text_157 : String = "/nop/biz/beans/biz-defaults.beans.xml"

///|
///文本常量 other_text_158
let other_text_158 : String = ""

///|
///文本常量 other_text_159
let other_text_159 : String = "/nop/gateway/beans/gateway-defaults.beans.xml"

///|
///文本常量 other_text_160
let other_text_160 : String = "/nop/rpc/beans/grpc-defaults.beans.xml"

///|
///文本常量 other_text_161
let other_text_161 : String = ""

///|
///文本常量 other_text_162
let other_text_162 : String = ""

///|
///文本常量 other_text_163
let other_text_163 : String = ""

///|
///文本常量 other_text_164
let other_text_164 : String = ""

///|
///文本常量 other_text_165
let other_text_165 : String = "# ============================================================================\n" +
  "# nop-stream metrics 配置模板（item 16, P-REQ-4）\n" +
  "#\n" +
  "# 复制到部署配置并按需修改。全部键均有默认值；不配置 = 仅进程内组合注册表\n" +
  "# 累计（无任何外发）。指标名与语义的唯一权威名表见\n" +
  "# docs-for-ai/03-modules/nop-stream.md。\n" +
  "# ============================================================================\n" +
  "\n" +
  "# ----------------------------------------------------------------------------\n" +
  "# Sink 1: Prometheus pull（引擎内建，推荐）\n" +
  "# 在 coordinator 进程内启用运维 HTTP 端点，暴露 GET /metrics：\n" +
  "#   默认 Prometheus TextFormat 0.0.4；Accept: application/openmetrics-text\n" +
  "#   协商输出 OpenMetrics 格式。指标族覆盖 job/cluster/node 三级。\n" +
  "# 默认绑定 127.0.0.1（零认证）。跨机采集改为 0.0.0.0 时【硬性要求】同时配置\n" +
  "# 认证 token（F-09b）：非 loopback bind 且无 token 时 server 拒绝启动——\n" +
  "# 跨机暴露的运维端点（作业生命周期/threaddump/metrics）不允许无认证。\n" +
  "# 配置 token 后所有请求须携带 \"Authorization: Bearer <token>\"（缺失/错误 → 401）。\n" +
  "# ----------------------------------------------------------------------------\n" +
  "nop.stream.ops.http.enabled=true\n" +
  "nop.stream.ops.http.port=8901\n" +
  "nop.stream.ops.http.bind=127.0.0.1\n" +
  "# 跨机暴露时必配（bind != 127.0.0.1/localhost/::1 时的启动前置条件）：\n" +
  "# nop.stream.ops.http.token=<secret>\n" +
  "# 单独关闭指标暴露（保留 REST 运维端点）时置 false：\n" +
  "# nop.stream.ops.metrics.enabled=true\n" +
  "\n" +
  "# 多 JVM 分布式模式（item 32）：TaskManager 进程经 launch 参数启用同一端点\n" +
  "# （TaskManagerMain ... opsHttpPort=<port> [opsHttpBind=<addr>]，默认关闭）——\n" +
  "# task/operator/io 层指标与通道队列水位 gauge（nop_stream_io_channel_queue_size）\n" +
  "# 从各 TM 进程直接刮取。TM 端口避开 JC 端口（JC 默认 8901；演练 JC 8931，\n" +
  "# TM 自独立基址如 8941 起 base+i 分配）。pull 为主模型：跨机 TM 由部署侧\n" +
  "# Prometheus federation / remote write 聚合，引擎不内建 push 路径。\n" +
  "\n" +
  "# ----------------------------------------------------------------------------\n" +
  "# Sink 2: 周期日志输出（引擎内建）\n" +
  "# 每个周期把全部 meter 快照（平台 MeterPrinter 格式）输出到进程日志，\n" +
  "# 供日志采集管道（如 Filebeat/ Loki）消费。\n" +
  "# ----------------------------------------------------------------------------\n" +
  "# nop.stream.metrics.log.enabled=true\n" +
  "# nop.stream.metrics.log.interval-ms=60000\n" +
  "# nop.stream.metrics.log.target=stdout\n" +
  "\n" +
  "# ----------------------------------------------------------------------------\n" +
  "# Sink 3: 周期文件快照（引擎内建）\n" +
  "# 每个周期把 meter 快照原子重写到指定文件（.tmp + ATOMIC_MOVE），\n" +
  "# 供 sidecar / cron 采集器拉取。target=file 时必须提供 file 路径。\n" +
  "# ----------------------------------------------------------------------------\n" +
  "# nop.stream.metrics.log.enabled=true\n" +
  "# nop.stream.metrics.log.interval-ms=30000\n" +
  "# nop.stream.metrics.log.target=file\n" +
  "# nop.stream.metrics.log.file=/var/log/nop-stream/metrics.txt\n" +
  "\n" +
  "# ----------------------------------------------------------------------------\n" +
  "# 其他采集模式（引擎不内建，按 JVM/平台侧方式接入，此处仅备忘）：\n" +
  "#  - JMX：经 JVM 侧 prometheus JMX exporter agent 挂载，无需引擎配置；\n" +
  "#  - PushGateway：经外部 scrape relay 从 /metrics 拉取后推送，\n" +
  "#    引擎不内建 push 路径（独立进程形态下 pull 为主模型）。\n" +
  "# ----------------------------------------------------------------------------\n" +
  "\n" +
  "# ----------------------------------------------------------------------------\n" +
  "# 指标治理（item 16 Phase 4 交付的治理配置族，一并备忘；详见 owner doc）\n" +
  "# checkpoint 观测历史最大条数（REST /jobs/{jobId}/checkpoints history 上限）：\n" +
  "# nop.stream.ops.checkpoint-history.max-entries=100\n" +
  "# checkpoint 观测历史保留时长（分钟，条数与时长双约束裁剪）：\n" +
  "# nop.stream.ops.checkpoint-history.retention-minutes=1440\n" +
  "# 终态作业记录保留时长（分钟）：\n" +
  "# nop.stream.ops.job-record.retention-minutes=1440\n" +
  "# 治理扫描周期（毫秒）：\n" +
  "# nop.stream.ops.governance.cleanup-interval-ms=300000\n" +
  "# ----------------------------------------------------------------------------\n" +
  ""

///|
///文本常量 other_text_166
let other_text_166 : String = ""

///|
///文本常量 other_text_167
let other_text_167 : String = ""

///|
///文本常量 other_text_168
let other_text_168 : String = ""

///|
///文本常量 other_text_169
let other_text_169 : String = ""

///|
///文本常量 other_text_170
let other_text_170 : String = ""

///|
///文本常量 other_text_171
let other_text_171 : String = ""

///|
///文本常量 other_text_172
let other_text_172 : String = "/nop/task/beans/task-defaults.beans.xml"

///|
///文本常量 other_text_173
let other_text_173 : String = ""

///|
///文本常量 other_text_174
let other_text_174 : String = "/nop/task/beans/task-ext.beans.xml"

///|
///文本常量 other_text_175
let other_text_175 : String = ""

///|
///文本常量 other_text_176
let other_text_176 : String = ""

///|
///文本常量 other_text_177
let other_text_177 : String = ""

///|
///文本常量 other_text_178
let other_text_178 : String = "/nop/tcc/beans/tcc-core-defaults.beans.xml"

///|
///文本常量 other_text_179
let other_text_179 : String = ""

///|
///文本常量 other_text_180
let other_text_180 : String = "/nop/tcc/integration/beans/tcc-gateway.beans.xml"

///|
///文本常量 other_text_181
let other_text_181 : String = ""

///|
///文本常量 other_text_182
let other_text_182 : String = ""

///|
///文本常量 other_text_183
let other_text_183 : String = ""

///|
///文本常量 other_text_184
let other_text_184 : String = ""

///|
///文本常量 other_text_185
let other_text_185 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    ruleId: demo/broken-count\n" +
  "    messageContains: \"System.out.println\"\n" +
  "  - line: 5\n" +
  "    ruleId: demo/broken-count\n" +
  "    messageContains: \"System.out.println\"\n" +
  ""

///|
///文本常量 other_text_186
let other_text_186 : String = "diagnostics:\n" +
  "  - line: 99\n" +
  "    ruleId: demo/broken-line\n" +
  "    messageContains: \"System.out.println\"\n" +
  ""

///|
///文本常量 other_text_187
let other_text_187 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    ruleId: demo/broken-message\n" +
  "    messageContains: \"absent-fragment-xyz\"\n" +
  ""

///|
///文本常量 other_text_188
let other_text_188 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    ruleId: demo/broken-missing-rule\n" +
  "    messageContains: \"System.out.println\"\n" +
  ""

///|
///文本常量 other_text_189
let other_text_189 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    ruleId: demo/other-rule\n" +
  "    messageContains: \"System.out.println\"\n" +
  ""

///|
///文本常量 other_text_190
let other_text_190 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    ruleId: demo/no-print\n" +
  "    messageContains: \"System.out.println\"\n" +
  ""

///|
///文本常量 other_text_191
let other_text_191 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: demo/composite-close\n" +
  "    messageContains: \"Direct close()\"\n" +
  ""

///|
///文本常量 other_text_192
let other_text_192 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: demo/composite-close\n" +
  "    messageContains: \"Direct close()\"\n" +
  "  - line: 4\n" +
  "    endLine: 4\n" +
  "    ruleId: demo/composite-close\n" +
  "    messageContains: \"Direct close()\"\n" +
  ""

///|
///文本常量 other_text_193
let other_text_193 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: demo/different-text\n" +
  "    messageContains: \"constraint demo\"\n" +
  "  - line: 7\n" +
  "    endLine: 7\n" +
  "    ruleId: demo/different-text\n" +
  "    messageContains: \"constraint demo\"\n" +
  ""

///|
///文本常量 other_text_194
let other_text_194 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: demo/in-list\n" +
  "    messageContains: \"constraint demo\"\n" +
  "  - line: 4\n" +
  "    endLine: 4\n" +
  "    ruleId: demo/in-list\n" +
  "    messageContains: \"constraint demo\"\n" +
  ""

///|
///文本常量 other_text_195
let other_text_195 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: demo/not-exists\n" +
  "    messageContains: \"constraint demo\"\n" +
  "  - line: 8\n" +
  "    endLine: 8\n" +
  "    ruleId: demo/not-exists\n" +
  "    messageContains: \"constraint demo\"\n" +
  ""

///|
///文本常量 other_text_196
let other_text_196 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: demo/regex-capture\n" +
  "    messageContains: \"constraint demo\"\n" +
  "  - line: 4\n" +
  "    endLine: 4\n" +
  "    ruleId: demo/regex-capture\n" +
  "    messageContains: \"constraint demo\"\n" +
  ""

///|
///文本常量 other_text_197
let other_text_197 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: demo/same-text\n" +
  "    messageContains: \"constraint demo\"\n" +
  "  - line: 7\n" +
  "    endLine: 7\n" +
  "    ruleId: demo/same-text\n" +
  "    messageContains: \"constraint demo\"\n" +
  ""

///|
///文本常量 other_text_198
let other_text_198 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: demo/within-depth\n" +
  "    messageContains: \"constraint demo\"\n" +
  "  - line: 7\n" +
  "    endLine: 7\n" +
  "    ruleId: demo/within-depth\n" +
  "    messageContains: \"constraint demo\"\n" +
  ""

///|
///文本常量 other_text_199
let other_text_199 : String = "diagnostics:\n" +
  "  - line: 6\n" +
  "    endLine: 6\n" +
  "    ruleId: demo/no-console\n" +
  "    messageContains: \"System.out.println\"\n" +
  ""

///|
///文本常量 other_text_200
let other_text_200 : String = "diagnostics:\n" +
  "  - line: 6\n" +
  "    endLine: 7\n" +
  "    ruleId: demo/no-dynamic-dispatch\n" +
  "    messageContains: \"dynamic method dispatch\"\n" +
  ""

///|
///文本常量 other_text_201
let other_text_201 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: demo/xml-no-legacy-driver\n" +
  "    messageContains: \"legacy JDBC driver\"\n" +
  ""

///|
///文本常量 other_text_202
let other_text_202 : String = ""

///|
///文本常量 other_text_203
let other_text_203 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    endLine: 2\n" +
  "    ruleId: nop-lint/no-string-throw\n" +
  "    messageContains: \"Error object\"\n" +
  ""

///|
///文本常量 other_text_204
let other_text_204 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    endLine: 2\n" +
  "    ruleId: demo/ts-no-console\n" +
  "    messageContains: \"console.log\"\n" +
  ""

///|
///文本常量 other_text_205
let other_text_205 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    endLine: 2\n" +
  "    ruleId: demo/ts-no-console\n" +
  "    messageContains: \"console.log\"\n" +
  "  - line: 6\n" +
  "    endLine: 6\n" +
  "    ruleId: demo/ts-no-console\n" +
  "    messageContains: \"console.log\"\n" +
  ""

///|
///文本常量 other_text_206
let other_text_206 : String = "diagnostics:\n" +
  "  - line: 1\n" +
  "    endLine: 4\n" +
  "    ruleId: demo/ts-no-enum\n" +
  "    messageContains: \"union types\"\n" +
  ""

///|
///文本常量 other_text_207
let other_text_207 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: demo/dataflow-l3\n" +
  "    messageContains: \"const=3\"\n" +
  ""

///|
///文本常量 other_text_208
let other_text_208 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: quality/self-assigned-local\n" +
  "    messageContains: \"(self-assignment has no effect): x\"\n" +
  ""

///|
///文本常量 other_text_209
let other_text_209 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: quality/unused-local-variable\n" +
  "    messageContains: \"(unused local variable): unused\"\n" +
  ""

///|
///文本常量 other_text_210
let other_text_210 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    endLine: 14\n" +
  "    ruleId: demo/metrics-complexity\n" +
  "    messageContains: \"cyclomatic=4\"\n" +
  ""

///|
///文本常量 other_text_211
let other_text_211 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    endLine: 18\n" +
  "    ruleId: quality/method-cognitive-complexity\n" +
  "    messageContains: \"cognitive=21\"\n" +
  ""

///|
///文本常量 other_text_212
let other_text_212 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    endLine: 16\n" +
  "    ruleId: quality/method-cyclomatic-complexity\n" +
  "    messageContains: \"cyclomatic=12\"\n" +
  ""

///|
///文本常量 other_text_213
let other_text_213 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    endLine: 13\n" +
  "    ruleId: quality/method-npath-complexity\n" +
  "    messageContains: \"npath=256\"\n" +
  ""

///|
///文本常量 other_text_214
let other_text_214 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: demo/scope-shadow\n" +
  "    messageContains: \"shadow: value\"\n" +
  ""

///|
///文本常量 other_text_215
let other_text_215 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    endLine: 4\n" +
  "    ruleId: demo/semantic-l4\n" +
  "    messageContains: \"overridable\"\n" +
  ""

///|
///文本常量 other_text_216
let other_text_216 : String = "diagnostics:\n" +
  "  - line: 4\n" +
  "    endLine: 4\n" +
  "    ruleId: api/no-nonslf4j-logger-call\n" +
  "    messageContains: \"payload.error\"\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: api/no-nonslf4j-logger-call\n" +
  "    messageContains: \"sink.log\"\n" +
  ""

///|
///文本常量 other_text_217
let other_text_217 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    endLine: 4\n" +
  "    ruleId: api/no-proxy-hostile-method\n" +
  "    messageContains: \"(proxy-hostile public method): greet\"\n" +
  ""

///|
///文本常量 other_text_218
let other_text_218 : String = "diagnostics:\n" +
  "  - line: 7\n" +
  "    endLine: 9\n" +
  "    ruleId: antipattern/catch-npe\n" +
  "    messageContains: \"catching NullPointerException\"\n" +
  ""

///|
///文本常量 other_text_219
let other_text_219 : String = "diagnostics:\n" +
  "  - line: 10\n" +
  "    endLine: 14\n" +
  "    ruleId: antipattern/double-brace-init\n" +
  "    messageContains: \"double-brace initialization on HashMap\"\n" +
  "  - line: 18\n" +
  "    endLine: 22\n" +
  "    ruleId: antipattern/double-brace-init\n" +
  "    messageContains: \"double-brace initialization on ArrayList\"\n" +
  ""

///|
///文本常量 other_text_220
let other_text_220 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 6\n" +
  "    ruleId: antipattern/empty-if-block\n" +
  "    messageContains: \"empty if consequence block\"\n" +
  ""

///|
///文本常量 other_text_221
let other_text_221 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 8\n" +
  "    ruleId: antipattern/empty-if-block\n" +
  "    messageContains: \"empty if consequence block\"\n" +
  ""

///|
///文本常量 other_text_222
let other_text_222 : String = "diagnostics:\n" +
  "  - line: 8\n" +
  "    endLine: 9\n" +
  "    ruleId: antipattern/empty-sync-block\n" +
  "    messageContains: \"empty synchronized body\"\n" +
  ""

///|
///文本常量 other_text_223
let other_text_223 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: antipattern/new-primitive-boxing\n" +
  "    messageContains: \"use valueOf or autoboxing\"\n" +
  "  - line: 6\n" +
  "    endLine: 6\n" +
  "    ruleId: antipattern/new-primitive-boxing\n" +
  "    messageContains: \"use valueOf or autoboxing\"\n" +
  "  - line: 7\n" +
  "    endLine: 7\n" +
  "    ruleId: antipattern/new-primitive-boxing\n" +
  "    messageContains: \"use valueOf or autoboxing\"\n" +
  ""

///|
///文本常量 other_text_224
let other_text_224 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: antipattern/print-stack-trace\n" +
  "    messageContains: \"Do not call printStackTrace\"\n" +
  "  - line: 6\n" +
  "    endLine: 6\n" +
  "    ruleId: antipattern/print-stack-trace\n" +
  "    messageContains: \"Do not call printStackTrace\"\n" +
  ""

///|
///文本常量 other_text_225
let other_text_225 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: antipattern/system-exit\n" +
  "    messageContains: \"Do not call System.exit\"\n" +
  "  - line: 6\n" +
  "    endLine: 6\n" +
  "    ruleId: antipattern/system-exit\n" +
  "    messageContains: \"Do not call System.exit\"\n" +
  ""

///|
///文本常量 other_text_226
let other_text_226 : String = "diagnostics:\n" +
  "  - line: 7\n" +
  "    endLine: 9\n" +
  "    ruleId: antipattern/throw-in-finally\n" +
  "    messageContains: \"Do not throw inside finally\"\n" +
  ""

///|
///文本常量 other_text_227
let other_text_227 : String = "diagnostics:\n" +
  "  - line: 6\n" +
  "    endLine: 6\n" +
  "    ruleId: nop/bizmodel-dao-access\n" +
  "    messageContains: \"must not call dao().getEntityById()\"\n" +
  ""

///|
///文本常量 other_text_228
let other_text_228 : String = "diagnostics:\n" +
  "  - line: 7\n" +
  "    endLine: 7\n" +
  "    ruleId: nop/bizmodel-dao-access\n" +
  "    messageContains: \"must not call dao().saveEntity()\"\n" +
  "  - line: 10\n" +
  "    endLine: 10\n" +
  "    ruleId: nop/bizmodel-dao-access\n" +
  "    messageContains: \"must not call dao().removeEntity()\"\n" +
  ""

///|
///文本常量 other_text_229
let other_text_229 : String = "diagnostics:\n" +
  "  - line: 6\n" +
  "    endLine: 6\n" +
  "    ruleId: nop/bizmodel-safe-api\n" +
  "    messageContains: \"bypasses the CrudBizModel unified flow\"\n" +
  "  - line: 10\n" +
  "    endLine: 10\n" +
  "    ruleId: nop/bizmodel-safe-api\n" +
  "    messageContains: \"bypasses the CrudBizModel unified flow\"\n" +
  ""

///|
///文本常量 other_text_230
let other_text_230 : String = "diagnostics:\n" +
  "  - line: 6\n" +
  "    endLine: 6\n" +
  "    ruleId: nop/bizmodel-safe-api\n" +
  "    messageContains: \"bypasses the CrudBizModel unified flow\"\n" +
  "  - line: 10\n" +
  "    endLine: 10\n" +
  "    ruleId: nop/bizmodel-safe-api\n" +
  "    messageContains: \"bypasses the CrudBizModel unified flow\"\n" +
  ""

///|
///文本常量 other_text_231
let other_text_231 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: nop/ibiz-missing-annotation\n" +
  "    messageContains: \"must declare @BizQuery/@BizMutation/@BizAction\"\n" +
  "  - line: 10\n" +
  "    endLine: 10\n" +
  "    ruleId: nop/ibiz-missing-annotation\n" +
  "    messageContains: \"must declare @BizQuery/@BizMutation/@BizAction\"\n" +
  ""

///|
///文本常量 other_text_232
let other_text_232 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: nop/ibiz-missing-annotation\n" +
  "    messageContains: \"must declare @BizQuery/@BizMutation/@BizAction\"\n" +
  "  - line: 10\n" +
  "    endLine: 10\n" +
  "    ruleId: nop/ibiz-missing-annotation\n" +
  "    messageContains: \"must declare @BizQuery/@BizMutation/@BizAction\"\n" +
  ""

///|
///文本常量 other_text_233
let other_text_233 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: nop/ibiz-missing-context\n" +
  "    messageContains: \"must accept IServiceContext as last parameter\"\n" +
  "  - line: 9\n" +
  "    endLine: 9\n" +
  "    ruleId: nop/ibiz-missing-context\n" +
  "    messageContains: \"must accept IServiceContext as last parameter\"\n" +
  ""

///|
///文本常量 other_text_234
let other_text_234 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: nop/ibiz-missing-context\n" +
  "    messageContains: \"must accept IServiceContext as last parameter\"\n" +
  "  - line: 7\n" +
  "    endLine: 7\n" +
  "    ruleId: nop/ibiz-missing-context\n" +
  "    messageContains: \"must accept IServiceContext as last parameter\"\n" +
  ""

///|
///文本常量 other_text_235
let other_text_235 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: demo/no-print-demo\n" +
  "    messageContains: \"debugging\"\n" +
  ""

///|
///文本常量 other_text_236
let other_text_236 : String = "diagnostics:\n" +
  "  - line: 7\n" +
  "    endLine: 8\n" +
  "    ruleId: exception/empty-finally-block\n" +
  "    messageContains: \"empty finally\"\n" +
  ""

///|
///文本常量 other_text_237
let other_text_237 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    ruleId: exception/equals-null\n" +
  "    messageContains: \"equals(null)\"\n" +
  ""

///|
///文本常量 other_text_238
let other_text_238 : String = "diagnostics:\n" +
  "  - line: 7\n" +
  "    endLine: 9\n" +
  "    ruleId: exception/no-catch-throwable\n" +
  "    messageContains: \"also swallows Errors\"\n" +
  ""

///|
///文本常量 other_text_239
let other_text_239 : String = "diagnostics:\n" +
  "  - line: 8\n" +
  "    endLine: 9\n" +
  "    ruleId: nop/no-empty-catch\n" +
  "    messageContains: \"Empty catch block swallows\"\n" +
  ""

///|
///文本常量 other_text_240
let other_text_240 : String = "diagnostics:\n" +
  "  - line: 8\n" +
  "    endLine: 9\n" +
  "    ruleId: nop/no-empty-catch\n" +
  "    messageContains: \"Empty catch block swallows\"\n" +
  "  - line: 9\n" +
  "    endLine: 10\n" +
  "    ruleId: nop/no-empty-catch\n" +
  "    messageContains: \"Empty catch block swallows\"\n" +
  "  - line: 16\n" +
  "    endLine: 17\n" +
  "    ruleId: nop/no-empty-catch\n" +
  "    messageContains: \"Empty catch block swallows\"\n" +
  ""

///|
///文本常量 other_text_241
let other_text_241 : String = "diagnostics:\n" +
  "  - line: 13\n" +
  "    endLine: 15\n" +
  "    ruleId: nop/no-log-getmessage\n" +
  "    messageContains: \"full stack trace is lost\"\n" +
  "  - line: 22\n" +
  "    endLine: 24\n" +
  "    ruleId: nop/no-log-getmessage\n" +
  "    messageContains: \"full stack trace is lost\"\n" +
  ""

///|
///文本常量 other_text_242
let other_text_242 : String = "diagnostics:\n" +
  "  - line: 13\n" +
  "    endLine: 16\n" +
  "    ruleId: nop/no-log-getmessage\n" +
  "    messageContains: \"full stack trace is lost\"\n" +
  "  - line: 22\n" +
  "    endLine: 25\n" +
  "    ruleId: nop/no-log-getmessage\n" +
  "    messageContains: \"full stack trace is lost\"\n" +
  ""

///|
///文本常量 other_text_243
let other_text_243 : String = "diagnostics:\n" +
  "  - line: 7\n" +
  "    endLine: 7\n" +
  "    ruleId: nop/no-raw-exception\n" +
  "    messageContains: \"instead of RuntimeException/Exception\"\n" +
  "  - line: 9\n" +
  "    endLine: 9\n" +
  "    ruleId: nop/no-raw-exception\n" +
  "    messageContains: \"instead of RuntimeException/Exception\"\n" +
  ""

///|
///文本常量 other_text_244
let other_text_244 : String = "diagnostics:\n" +
  "  - line: 7\n" +
  "    endLine: 7\n" +
  "    ruleId: nop/no-raw-exception\n" +
  "    messageContains: \"instead of RuntimeException/Exception\"\n" +
  "  - line: 16\n" +
  "    endLine: 16\n" +
  "    ruleId: nop/no-raw-exception\n" +
  "    messageContains: \"instead of RuntimeException/Exception\"\n" +
  ""

///|
///文本常量 other_text_245
let other_text_245 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    ruleId: exception/no-raw-throws\n" +
  "    messageContains: \"RuntimeException\"\n" +
  "  - line: 5\n" +
  "    ruleId: exception/no-raw-throws\n" +
  "    messageContains: \"Error\"\n" +
  "  - line: 8\n" +
  "    ruleId: exception/no-raw-throws\n" +
  "    messageContains: \"Throwable\"\n" +
  "  - line: 11\n" +
  "    ruleId: exception/no-raw-throws\n" +
  "    messageContains: \"RuntimeException\"\n" +
  "  - line: 11\n" +
  "    ruleId: exception/no-raw-throws\n" +
  "    messageContains: \"Error\"\n" +
  ""

///|
///文本常量 other_text_246
let other_text_246 : String = "diagnostics:\n" +
  "  - line: 6\n" +
  "    ruleId: exception/no-throw-npe\n" +
  "    messageContains: \"NullPointerException\"\n" +
  "  - line: 8\n" +
  "    ruleId: exception/no-throw-npe\n" +
  "    messageContains: \"NullPointerException\"\n" +
  ""

///|
///文本常量 other_text_247
let other_text_247 : String = "diagnostics:\n" +
  "  - line: 14\n" +
  "    endLine: 17\n" +
  "    ruleId: nop/silent-swallow\n" +
  "    messageContains: \"silently swallows\"\n" +
  "  - line: 24\n" +
  "    endLine: 26\n" +
  "    ruleId: nop/silent-swallow\n" +
  "    messageContains: \"silently swallows\"\n" +
  ""

///|
///文本常量 other_text_248
let other_text_248 : String = "diagnostics:\n" +
  "  - line: 16\n" +
  "    endLine: 19\n" +
  "    ruleId: nop/silent-swallow\n" +
  "    messageContains: \"silently swallows\"\n" +
  "  - line: 26\n" +
  "    endLine: 29\n" +
  "    ruleId: nop/silent-swallow\n" +
  "    messageContains: \"silently swallows\"\n" +
  "  - line: 37\n" +
  "    endLine: 39\n" +
  "    ruleId: nop/silent-swallow\n" +
  "    messageContains: \"silently swallows\"\n" +
  "  - line: 47\n" +
  "    endLine: 49\n" +
  "    ruleId: nop/silent-swallow\n" +
  "    messageContains: \"silently swallows\"\n" +
  "  - line: 56\n" +
  "    endLine: 57\n" +
  "    ruleId: nop/silent-swallow\n" +
  "    messageContains: \"silently swallows\"\n" +
  ""

///|
///文本常量 other_text_249
let other_text_249 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    ruleId: exception/throw-null\n" +
  "    messageContains: \"throw null\"\n" +
  ""

///|
///文本常量 other_text_250
let other_text_250 : String = "diagnostics:\n" +
  "  - line: 4\n" +
  "    endLine: 5\n" +
  "    ruleId: nop/no-direct-datasource-inject\n" +
  "    messageContains: \"DataSource injected directly\"\n" +
  "  - line: 7\n" +
  "    endLine: 7\n" +
  "    ruleId: nop/no-direct-datasource-inject\n" +
  "    messageContains: \"DataSource injected directly\"\n" +
  ""

///|
///文本常量 other_text_251
let other_text_251 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: nop/no-vfs-violation\n" +
  "    messageContains: \"Direct file IO bypasses VFS\"\n" +
  "  - line: 8\n" +
  "    endLine: 8\n" +
  "    ruleId: nop/no-vfs-violation\n" +
  "    messageContains: \"Direct file IO bypasses VFS\"\n" +
  ""

///|
///文本常量 other_text_252
let other_text_252 : String = "diagnostics:\n" +
  "  - line: 8\n" +
  "    endLine: 8\n" +
  "    ruleId: nop/no-vfs-violation\n" +
  "    messageContains: \"Direct file IO bypasses VFS\"\n" +
  "  - line: 9\n" +
  "    endLine: 9\n" +
  "    ruleId: nop/no-vfs-violation\n" +
  "    messageContains: \"Direct file IO bypasses VFS\"\n" +
  "  - line: 10\n" +
  "    endLine: 10\n" +
  "    ruleId: nop/no-vfs-violation\n" +
  "    messageContains: \"Direct file IO bypasses VFS\"\n" +
  "  - line: 11\n" +
  "    endLine: 11\n" +
  "    ruleId: nop/no-vfs-violation\n" +
  "    messageContains: \"Direct file IO bypasses VFS\"\n" +
  "  - line: 12\n" +
  "    endLine: 12\n" +
  "    ruleId: nop/no-vfs-violation\n" +
  "    messageContains: \"Direct file IO bypasses VFS\"\n" +
  "  - line: 14\n" +
  "    endLine: 14\n" +
  "    ruleId: nop/no-vfs-violation\n" +
  "    messageContains: \"Direct file IO bypasses VFS\"\n" +
  "  - line: 14\n" +
  "    endLine: 14\n" +
  "    ruleId: nop/no-vfs-violation\n" +
  "    messageContains: \"Direct file IO bypasses VFS\"\n" +
  ""

///|
///文本常量 other_text_253
let other_text_253 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    ruleId: nop-bean-naming\n" +
  "    messageContains: \"myService\"\n" +
  "  - line: 4\n" +
  "    ruleId: nop-bean-naming\n" +
  "    messageContains: \"worker\"\n" +
  "  - line: 5\n" +
  "    ruleId: nop-bean-naming\n" +
  "    messageContains: \"taskStore\"\n" +
  ""

///|
///文本常量 other_text_254
let other_text_254 : String = "diagnostics:\n" +
  "  - line: 4\n" +
  "    ruleId: nop-orm-icons\n" +
  "    messageContains: \"icon\"\n" +
  ""

///|
///文本常量 other_text_255
let other_text_255 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    ruleId: nop-orm-icons\n" +
  "    messageContains: \"ext:icon\"\n" +
  "  - line: 3\n" +
  "    ruleId: nop-orm-icons\n" +
  "    messageContains: \"ext:icon\"\n" +
  ""

///|
///文本常量 other_text_256
let other_text_256 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: nop-orm-mandatory-default\n" +
  "    messageContains: \"mandatory column should declare a defaultValue\"\n" +
  ""

///|
///文本常量 other_text_257
let other_text_257 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: nop-orm-mandatory-default\n" +
  "    messageContains: \"mandatory column should declare a defaultValue\"\n" +
  ""

///|
///文本常量 other_text_258
let other_text_258 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    endLine: 2\n" +
  "    ruleId: nop-orm-unique-key\n" +
  "    messageContains: \"unique-key\"\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: nop-orm-unique-key\n" +
  "    messageContains: \"unique-key\"\n" +
  ""

///|
///文本常量 other_text_259
let other_text_259 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: nop-xbiz-auth-not-sole-guard\n" +
  "    messageContains: \"must not be the sole guard\"\n" +
  ""

///|
///文本常量 other_text_260
let other_text_260 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: nop-xbiz-auth-not-sole-guard\n" +
  "    messageContains: \"must not be the sole guard\"\n" +
  ""

///|
///文本常量 other_text_261
let other_text_261 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: nop-xdsl-credential-plaintext\n" +
  "    messageContains: \"credential\"\n" +
  ""

///|
///文本常量 other_text_262
let other_text_262 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    endLine: 2\n" +
  "    ruleId: nop-xdsl-delta-derivation\n" +
  "    messageContains: \"replace\"\n" +
  ""

///|
///文本常量 other_text_263
let other_text_263 : String = "diagnostics:\n" +
  "  - line: 8\n" +
  "    endLine: 8\n" +
  "    ruleId: nop-xdsl-edge-partition\n" +
  "    messageContains: \"keyExpr\"\n" +
  ""

///|
///文本常量 other_text_264
let other_text_264 : String = "diagnostics:\n" +
  "  - line: 8\n" +
  "    endLine: 8\n" +
  "    ruleId: nop-xdsl-edge-partition\n" +
  "    messageContains: \"keyExpr\"\n" +
  ""

///|
///文本常量 other_text_265
let other_text_265 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: nop-xdsl-transform-naming\n" +
  "    messageContains: \"kebab-case\"\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: nop-xdsl-transform-naming\n" +
  "    messageContains: \"name\"\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: nop-xdsl-transform-naming\n" +
  "    messageContains: \"kebab-case\"\n" +
  ""

///|
///文本常量 other_text_266
let other_text_266 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    endLine: 2\n" +
  "    ruleId: nop-xdsl-undeclared-consumer\n" +
  "    messageContains: \"coders\"\n" +
  "  - line: 9\n" +
  "    endLine: 9\n" +
  "    ruleId: nop-xdsl-undeclared-consumer\n" +
  "    messageContains: \"params\"\n" +
  "  - line: 17\n" +
  "    endLine: 17\n" +
  "    ruleId: nop-xdsl-undeclared-consumer\n" +
  "    messageContains: \"queueCapacity\"\n" +
  ""

///|
///文本常量 other_text_267
let other_text_267 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: nop-xdsl-watermark-required\n" +
  "    messageContains: \"timestampsAndWatermarks\"\n" +
  ""

///|
///文本常量 other_text_268
let other_text_268 : String = "diagnostics:\n" +
  "  - line: 8\n" +
  "    endLine: 8\n" +
  "    ruleId: nop/query-limit-required\n" +
  "    messageContains: \"query without a result cap\"\n" +
  "  - line: 16\n" +
  "    endLine: 16\n" +
  "    ruleId: nop/query-limit-required\n" +
  "    messageContains: \"query without a result cap\"\n" +
  ""

///|
///文本常量 other_text_269
let other_text_269 : String = "diagnostics:\n" +
  "  - line: 7\n" +
  "    ruleId: quality/biginteger-instantiation\n" +
  "    messageContains: \"valueOf\"\n" +
  "  - line: 8\n" +
  "    ruleId: quality/biginteger-instantiation\n" +
  "    messageContains: \"valueOf\"\n" +
  "  - line: 9\n" +
  "    ruleId: quality/biginteger-instantiation\n" +
  "    messageContains: \"valueOf\"\n" +
  ""

///|
///文本常量 other_text_270
let other_text_270 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    endLine: 2\n" +
  "    ruleId: quality/clone-return-type-mismatch\n" +
  "    messageContains: \"clone()\"\n" +
  ""

///|
///文本常量 other_text_271
let other_text_271 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    ruleId: quality/closeable-not-closed\n" +
  "    messageContains: \"never closed\"\n" +
  ""

///|
///文本常量 other_text_272
let other_text_272 : String = "diagnostics:\n" +
  "  - line: 7\n" +
  "    ruleId: quality/collection-size-nonnegative\n" +
  "    messageContains: \"never negative\"\n" +
  ""

///|
///文本常量 other_text_273
let other_text_273 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 6\n" +
  "    ruleId: quality/control-statement-braces\n" +
  "    messageContains: \"not a block\"\n" +
  "  - line: 7\n" +
  "    endLine: 7\n" +
  "    ruleId: quality/control-statement-braces\n" +
  "    messageContains: \"not a block\"\n" +
  ""

///|
///文本常量 other_text_274
let other_text_274 : String = "diagnostics:\n" +
  "  - line: 4\n" +
  "    endLine: 6\n" +
  "    ruleId: quality/covariant-equals\n" +
  "    messageContains: \"covariant equals overload\"\n" +
  "  - line: 12\n" +
  "    endLine: 14\n" +
  "    ruleId: quality/covariant-equals\n" +
  "    messageContains: \"covariant equals overload\"\n" +
  ""

///|
///文本常量 other_text_275
let other_text_275 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 6\n" +
  "    ruleId: quality/empty-while-body\n" +
  "    messageContains: \"empty while body\"\n" +
  ""

///|
///文本常量 other_text_276
let other_text_276 : String = "diagnostics:\n" +
  "  - line: 4\n" +
  "    ruleId: quality/no-branching-in-loop-body\n" +
  "    messageContains: \"return_statement\"\n" +
  "  - line: 7\n" +
  "    ruleId: quality/no-branching-in-loop-body\n" +
  "    messageContains: \"break_statement\"\n" +
  "  - line: 10\n" +
  "    ruleId: quality/no-branching-in-loop-body\n" +
  "    messageContains: \"continue_statement\"\n" +
  "  - line: 13\n" +
  "    ruleId: quality/no-branching-in-loop-body\n" +
  "    messageContains: \"return_statement\"\n" +
  ""

///|
///文本常量 other_text_277
let other_text_277 : String = "diagnostics:\n" +
  "  - line: 4\n" +
  "    endLine: 4\n" +
  "    ruleId: quality/no-clone-without-cloneable\n" +
  "    messageContains: \"Cloneable\"\n" +
  ""

///|
///文本常量 other_text_278
let other_text_278 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 7\n" +
  "    ruleId: quality/no-constant-condition\n" +
  "    messageContains: \"constant condition\"\n" +
  "  - line: 8\n" +
  "    endLine: 10\n" +
  "    ruleId: quality/no-constant-condition\n" +
  "    messageContains: \"constant condition\"\n" +
  ""

///|
///文本常量 other_text_279
let other_text_279 : String = "diagnostics:\n" +
  "  - line: 4\n" +
  "    endLine: 7\n" +
  "    ruleId: quality/no-finalize\n" +
  "    messageContains: \"overriding finalize\"\n" +
  ""

///|
///文本常量 other_text_280
let other_text_280 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    ruleId: quality/no-native-method\n" +
  "    messageContains: \"native\"\n" +
  "  - line: 4\n" +
  "    ruleId: quality/no-native-method\n" +
  "    messageContains: \"native\"\n" +
  ""

///|
///文本常量 other_text_281
let other_text_281 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: quality/no-return-null\n" +
  "    messageContains: \"return null\"\n" +
  "  - line: 8\n" +
  "    endLine: 8\n" +
  "    ruleId: quality/no-return-null\n" +
  "    messageContains: \"return null\"\n" +
  ""

///|
///文本常量 other_text_282
let other_text_282 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    ruleId: quality/no-self-compare\n" +
  "    messageContains: \"self-compare\"\n" +
  "  - line: 8\n" +
  "    ruleId: quality/no-self-compare\n" +
  "    messageContains: \"self-compare\"\n" +
  ""

///|
///文本常量 other_text_283
let other_text_283 : String = "diagnostics:\n" +
  "  - line: 1\n" +
  "    endLine: 1\n" +
  "    ruleId: quality/no-star-import\n" +
  "    messageContains: \"Wildcard\"\n" +
  "  - line: 2\n" +
  "    endLine: 2\n" +
  "    ruleId: quality/no-star-import\n" +
  "    messageContains: \"Wildcard\"\n" +
  ""

///|
///文本常量 other_text_284
let other_text_284 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: quality/no-string-regex-methods\n" +
  "    messageContains: \"matches\"\n" +
  "  - line: 4\n" +
  "    endLine: 4\n" +
  "    ruleId: quality/no-string-regex-methods\n" +
  "    messageContains: \"replaceAll\"\n" +
  "  - line: 4\n" +
  "    endLine: 4\n" +
  "    ruleId: quality/no-string-regex-methods\n" +
  "    messageContains: \"replaceFirst\"\n" +
  "  - line: 4\n" +
  "    endLine: 4\n" +
  "    ruleId: quality/no-string-regex-methods\n" +
  "    messageContains: \"split\"\n" +
  "  - line: 6\n" +
  "    endLine: 6\n" +
  "    ruleId: quality/no-string-regex-methods\n" +
  "    messageContains: \"split\"\n" +
  "  - line: 10\n" +
  "    endLine: 10\n" +
  "    ruleId: quality/no-string-regex-methods\n" +
  "    messageContains: \"split\"\n" +
  ""

///|
///文本常量 other_text_285
let other_text_285 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: quality/no-system-out\n" +
  "    messageContains: \"System.out\"\n" +
  "  - line: 4\n" +
  "    endLine: 4\n" +
  "    ruleId: quality/no-system-out\n" +
  "    messageContains: \"System\"\n" +
  ""

///|
///文本常量 other_text_286
let other_text_286 : String = "diagnostics:\n" +
  "  - line: 2\n" +
  "    endLine: 2\n" +
  "    ruleId: quality/no-transactional-annotation\n" +
  "    messageContains: \"Transactional\"\n" +
  "  - line: 6\n" +
  "    endLine: 6\n" +
  "    ruleId: quality/no-transactional-annotation\n" +
  "    messageContains: \"Transactional\"\n" +
  ""

///|
///文本常量 other_text_287
let other_text_287 : String = "diagnostics:\n" +
  "  - line: 4\n" +
  "    endLine: 4\n" +
  "    ruleId: quality/proper-clone-implementation\n" +
  "    messageContains: \"super.clone()\"\n" +
  "  - line: 12\n" +
  "    endLine: 12\n" +
  "    ruleId: quality/proper-clone-implementation\n" +
  "    messageContains: \"super.clone()\"\n" +
  ""

///|
///文本常量 other_text_288
let other_text_288 : String = "diagnostics:\n" +
  "  - line: 7\n" +
  "    ruleId: quality/random-mod\n" +
  "    messageContains: \"biased\"\n" +
  "  - line: 8\n" +
  "    ruleId: quality/random-mod\n" +
  "    messageContains: \"biased\"\n" +
  ""

///|
///文本常量 other_text_289
let other_text_289 : String = "diagnostics:\n" +
  "  - line: 7\n" +
  "    endLine: 7\n" +
  "    ruleId: quality/replace-hashtable\n" +
  "    messageContains: \"Replace legacy Hashtable\"\n" +
  ""

///|
///文本常量 other_text_290
let other_text_290 : String = "diagnostics:\n" +
  "  - line: 7\n" +
  "    endLine: 7\n" +
  "    ruleId: quality/replace-vector\n" +
  "    messageContains: \"Replace legacy Vector\"\n" +
  ""

///|
///文本常量 other_text_291
let other_text_291 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    ruleId: quality/self-comparison\n" +
  "    messageContains: \"self-comparison\"\n" +
  ""

///|
///文本常量 other_text_292
let other_text_292 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    ruleId: quality/self-equals\n" +
  "    messageContains: \"self-equals\"\n" +
  ""

///|
///文本常量 other_text_293
let other_text_293 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    ruleId: quality/string-instantiation\n" +
  "    messageContains: \"String copy\"\n" +
  "  - line: 6\n" +
  "    ruleId: quality/string-instantiation\n" +
  "    messageContains: \"String copy\"\n" +
  ""

///|
///文本常量 other_text_294
let other_text_294 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    ruleId: quality/string-literal-equality\n" +
  "    messageContains: \"equals\"\n" +
  "  - line: 6\n" +
  "    ruleId: quality/string-literal-equality\n" +
  "    messageContains: \"equals\"\n" +
  "  - line: 9\n" +
  "    ruleId: quality/string-literal-equality\n" +
  "    messageContains: \"equals\"\n" +
  ""

///|
///文本常量 other_text_295
let other_text_295 : String = "diagnostics:\n" +
  "  - line: 7\n" +
  "    ruleId: quality/use-collection-isempty\n" +
  "    messageContains: \"isEmpty()\"\n" +
  ""

///|
///文本常量 other_text_296
let other_text_296 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: security/no-class-forname\n" +
  "    messageContains: \"Do not load classes reflectively\"\n" +
  ""

///|
///文本常量 other_text_297
let other_text_297 : String = "diagnostics:\n" +
  "  - line: 10\n" +
  "    endLine: 10\n" +
  "    ruleId: security/no-des-encryption\n" +
  "    messageContains: \"DES is broken\"\n" +
  "  - line: 14\n" +
  "    endLine: 14\n" +
  "    ruleId: security/no-des-encryption\n" +
  "    messageContains: \"DES is broken\"\n" +
  ""

///|
///文本常量 other_text_298
let other_text_298 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: security/no-hardcoded-crypto\n" +
  "    messageContains: \"Hardcoded\"\n" +
  "  - line: 6\n" +
  "    endLine: 6\n" +
  "    ruleId: security/no-hardcoded-crypto\n" +
  "    messageContains: \"Hardcoded\"\n" +
  ""

///|
///文本常量 other_text_299
let other_text_299 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    ruleId: security/no-hardcoded-iv\n" +
  "    messageContains: \"hardcoded\"\n" +
  "  - line: 9\n" +
  "    ruleId: security/no-hardcoded-iv\n" +
  "    messageContains: \"hardcoded\"\n" +
  ""

///|
///文本常量 other_text_300
let other_text_300 : String = "diagnostics:\n" +
  "  - line: 8\n" +
  "    endLine: 8\n" +
  "    ruleId: security/no-md5-digest\n" +
  "    messageContains: \"MD5 is broken\"\n" +
  "  - line: 12\n" +
  "    endLine: 12\n" +
  "    ruleId: security/no-md5-digest\n" +
  "    messageContains: \"MD5 is broken\"\n" +
  ""

///|
///文本常量 other_text_301
let other_text_301 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: security/no-runtime-exec\n" +
  "    messageContains: \"Do not spawn OS processes\"\n" +
  ""

///|
///文本常量 other_text_302
let other_text_302 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: security/no-sensitive-literal\n" +
  "    messageContains: \"JDBC\"\n" +
  "  - line: 4\n" +
  "    endLine: 4\n" +
  "    ruleId: security/no-sensitive-literal\n" +
  "    messageContains: \"JDBC\"\n" +
  ""

///|
///文本常量 other_text_303
let other_text_303 : String = "diagnostics:\n" +
  "  - line: 8\n" +
  "    endLine: 8\n" +
  "    ruleId: demo/no-suppress-demo\n" +
  "    messageContains: \"debugging\"\n" +
  ""

///|
///文本常量 other_text_304
let other_text_304 : String = "diagnostics:\n" +
  "  - line: 5\n" +
  "    endLine: 5\n" +
  "    ruleId: demo/no-suppress-demo\n" +
  "    messageContains: \"debugging\"\n" +
  ""

///|
///文本常量 other_text_305
let other_text_305 : String = "diagnostics:\n" +
  "  - line: 1\n" +
  "    endLine: 1\n" +
  "    ruleId: unpaired-disable\n" +
  "    messageContains: \"never closed\"\n" +
  ""

///|
///文本常量 other_text_306
let other_text_306 : String = "diagnostics:\n" +
  "  - line: 3\n" +
  "    endLine: 3\n" +
  "    ruleId: unused-disable-directive\n" +
  "    messageContains: \"suppresses nothing\"\n" +
  "  - line: 4\n" +
  "    endLine: 4\n" +
  "    ruleId: demo/no-suppress-demo\n" +
  "    messageContains: \"debugging\"\n" +
  ""

///|
///文本常量 other_text_307
let other_text_307 : String = ""

///|
///文本常量 other_text_308
let other_text_308 : String = ""

///|
///文本常量 other_text_309
let other_text_309 : String = "/nop/shell/beans/shell-defaults.beans.xml"

///|
///文本常量 other_text_310
let other_text_310 : String = ""

///|
///文本常量 other_text_311
let other_text_311 : String = ""

///|
///文本常量 other_text_312
let other_text_312 : String = ""

///|
///文本常量 other_text_313
let other_text_313 : String = ""

///|
///文本常量 other_text_314
let other_text_314 : String = ""

///|
///文本常量 other_text_315
let other_text_315 : String = ""

///|
///文本常量 other_text_316
let other_text_316 : String = ""

///|
///文本常量 other_text_317
let other_text_317 : String = "/* @generate\n" +
  "  <ofd-gen:GenerateCss xpl:lib=\"/nop/web/xlib/ofd-gen.xlib\" modelPath=\"/nop/wf/designer/oa-flow.graph-designer.xml\" />\n" +
  "*/"

///|
/// `asset-other` family 全量 src 文本项表（pin 顺序 = inventory 顺序）。
pub fn other_corpus_items() -> Array[OtherCorpusItem] {
  [
    {
      path: "nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/autoconfig/nop-ai-agent.beans",
      rel_path: "nop/autoconfig/nop-ai-agent.beans",
      sha256: "54c86f8cf348997e9ef16df2fbd159dae0467101c8fb9619eed3a83d94861a69",
      text: other_text_0,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/ai/prompts/deepwiki/generate-readme.task.xml.example",
      rel_path: "nop/ai/prompts/deepwiki/generate-readme.task.xml.example",
      sha256: "ad963d2b403c41c9b3034ced64d6138a356a5c04cd07221a2e5bb3725fe2f10e",
      text: other_text_1,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/autoconfig/nop-ai-core.beans",
      rel_path: "nop/autoconfig/nop-ai-core.beans",
      sha256: "a91bac4df5d8e9e4252e03d254d369e1532f668ddbabcf8d70269fc4037c9352",
      text: other_text_2,
    },
    {
      path: "nop-ai/nop-ai-dao/src/main/resources/_vfs/nop/ai/_module",
      rel_path: "nop/ai/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_3,
    },
    {
      path: "nop-ai/nop-ai-gateway/src/main/resources/_vfs/nop/autoconfig/nop-ai-gateway.beans",
      rel_path: "nop/autoconfig/nop-ai-gateway.beans",
      sha256: "b30a4528305b24f0c844f8445c03443b9c4d9cd8e701bf1952966a05e1d931da",
      text: other_text_4,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/nop/ai/_module",
      rel_path: "nop/ai/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_5,
    },
    {
      path: "nop-ai/nop-ai-rag/src/main/resources/_vfs/nop/autoconfig/nop-ai-rag.beans",
      rel_path: "nop/autoconfig/nop-ai-rag.beans",
      sha256: "a8576634c4ec619d0f994be614065a56395510d7cfb2b5363ed0a4a028aebd47",
      text: other_text_6,
    },
    {
      path: "nop-ai/nop-ai-rag/src/test/resources/_vfs/nop/autoconfig/nop-ai-rag-test.beans",
      rel_path: "nop/autoconfig/nop-ai-rag-test.beans",
      sha256: "bfe4a73e0811dff1995e69b54509ad05bb1dff8b2890a91ff9a50e89d036356f",
      text: other_text_7,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/_module",
      rel_path: "nop/ai/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_8,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/autoconfig/nop-ai-toolkit.beans",
      rel_path: "nop/autoconfig/nop-ai-toolkit.beans",
      sha256: "8dd02865a5224d8ca3bf12c06e637cdfe4f3a2b416b0ca8890c2cc80b6d9e13e",
      text: other_text_9,
    },
    {
      path: "nop-ai/nop-ai-tools/src/main/resources/_vfs/nop/autoconfig/ai-mcp-server.beans",
      rel_path: "nop/autoconfig/ai-mcp-server.beans",
      sha256: "1e41676c8439be28ea281c6ccc702afac94a5d5864ad0a3c4b1b44b767d4e2f4",
      text: other_text_10,
    },
    {
      path: "nop-ai/nop-ai-tools/src/main/resources/_vfs/nop/autoconfig/nop-ai-tools.beans",
      rel_path: "nop/autoconfig/nop-ai-tools.beans",
      sha256: "057172df8a6365866fb396dbaa815238f0221d15237eb322c2b45dd4eb99df27",
      text: other_text_11,
    },
    {
      path: "nop-ai/nop-ai-web/src/main/resources/_vfs/nop/ai/_module",
      rel_path: "nop/ai/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_12,
    },
    {
      path: "nop-auth/nop-auth-dao/src/main/resources/_vfs/nop/auth/_module",
      rel_path: "nop/auth/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_13,
    },
    {
      path: "nop-auth/nop-auth-meta/src/main/resources/_vfs/nop/auth/_module",
      rel_path: "nop/auth/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_14,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/_module",
      rel_path: "nop/auth/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_15,
    },
    {
      path: "nop-auth/nop-auth-sso/src/main/resources/_vfs/nop/autoconfig/nop-auth-sso.beans",
      rel_path: "nop/autoconfig/nop-auth-sso.beans",
      sha256: "df075814fac8eee4c2212e216cafd86e7345a03141d8244b16c9617bb3f995fa",
      text: other_text_16,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/_module",
      rel_path: "nop/auth/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_17,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-dao/src/main/resources/_vfs/nop/oauth/_module",
      rel_path: "nop/oauth/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_18,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-meta/src/main/resources/_vfs/nop/oauth/_module",
      rel_path: "nop/oauth/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_19,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/src/main/resources/_vfs/nop/oauth/_module",
      rel_path: "nop/oauth/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_20,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-web/src/main/resources/_vfs/nop/oauth/_module",
      rel_path: "nop/oauth/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_21,
    },
    {
      path: "nop-autotest/nop-autotest-dbtool/src/test/resources/_vfs/nop/db_diff/_module",
      rel_path: "nop/db_diff/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_22,
    },
    {
      path: "nop-batch/nop-batch-biz/src/main/resources/_vfs/nop/autoconfig/nop-biz-report.beans",
      rel_path: "nop/autoconfig/nop-biz-report.beans",
      sha256: "de1237c5ba699846a423dd2ebacc722a40ca5039a8a68c3bebfb316b75d7d867",
      text: other_text_23,
    },
    {
      path: "nop-batch/nop-batch-dao/src/main/resources/_vfs/nop/batch/_module",
      rel_path: "nop/batch/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_24,
    },
    {
      path: "nop-batch/nop-batch-dsl/src/main/resources/_vfs/nop/autoconfig/nop-batch-dsl.beans",
      rel_path: "nop/autoconfig/nop-batch-dsl.beans",
      sha256: "18207963b14327dd1ab7239387758edd31458aef08fff5d16ffbb7c7ac45268d",
      text: other_text_25,
    },
    {
      path: "nop-batch/nop-batch-meta/src/main/resources/_vfs/nop/batch/_module",
      rel_path: "nop/batch/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_26,
    },
    {
      path: "nop-batch/nop-batch-service/src/main/resources/_vfs/nop/batch/_module",
      rel_path: "nop/batch/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_27,
    },
    {
      path: "nop-batch/nop-batch-web/src/main/resources/_vfs/nop/batch/_module",
      rel_path: "nop/batch/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_28,
    },
    {
      path: "nop-cluster/nop-cluster-nacos/src/main/resources/_vfs/nop/autoconfig/nop-cluster-nacos.beans",
      rel_path: "nop/autoconfig/nop-cluster-nacos.beans",
      sha256: "b9e73cd4412f0366e93a94a86dcdc972eb2864e07f18445e0bcb34498c344bf8",
      text: other_text_29,
    },
    {
      path: "nop-cluster/nop-cluster-sentinel/src/main/resources/_vfs/nop/autoconfig/nop-cluster-sentinel.beans",
      rel_path: "nop/autoconfig/nop-cluster-sentinel.beans",
      sha256: "33f25cf1c4db879213aabd20f4de12b48aead289d3a3e80137b7c1b2a613b5eb",
      text: other_text_30,
    },
    {
      path: "nop-cluster/nop-hazelcast/nop-hazelcast-core/src/main/resources/_vfs/nop/autoconfig/nop-hazelcast-core.beans",
      rel_path: "nop/autoconfig/nop-hazelcast-core.beans",
      sha256: "61edf6578c7977849c7188cc1e6b5709d012739fca32ed507855202fc5596544",
      text: other_text_31,
    },
    {
      path: "nop-cluster/nop-rpc-cluster/src/main/resources/_vfs/nop/autoconfig/nop-rpc-cluster.beans",
      rel_path: "nop/autoconfig/nop-rpc-cluster.beans",
      sha256: "b834aba68f2d93e9ff9008a6208a25d1f9c87852a561cbba7e07b7913f146244",
      text: other_text_32,
    },
    {
      path: "nop-code/nop-code-dao/src/main/resources/_vfs/nop/code/_module",
      rel_path: "nop/code/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_33,
    },
    {
      path: "nop-code/nop-code-flow/src/main/resources/_vfs/nop/code/_module",
      rel_path: "nop/code/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_34,
    },
    {
      path: "nop-code/nop-code-lang-csharp/src/main/resources/_vfs/nop/code/_module",
      rel_path: "nop/code/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_35,
    },
    {
      path: "nop-code/nop-code-lang-go/src/main/resources/_vfs/nop/code/_module",
      rel_path: "nop/code/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_36,
    },
    {
      path: "nop-code/nop-code-lang-java/src/main/resources/_vfs/nop/code/_module",
      rel_path: "nop/code/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_37,
    },
    {
      path: "nop-code/nop-code-lang-python/src/main/resources/_vfs/nop/code/_module",
      rel_path: "nop/code/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_38,
    },
    {
      path: "nop-code/nop-code-lang-rust/src/main/resources/_vfs/nop/code/_module",
      rel_path: "nop/code/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_39,
    },
    {
      path: "nop-code/nop-code-lang-typescript/src/main/resources/_vfs/nop/code/_module",
      rel_path: "nop/code/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_40,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/nop/code/_module",
      rel_path: "nop/code/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_41,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/_module",
      rel_path: "nop/code/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_42,
    },
    {
      path: "nop-code/nop-code-service/src/test/resources/_vfs/nop/autoconfig/aaa-test-text-embedding.beans",
      rel_path: "nop/autoconfig/aaa-test-text-embedding.beans",
      sha256: "fda863ab5f19d44a319f66cc4b273220fa24bf5734a0283caa55d24833f9a306",
      text: other_text_43,
    },
    {
      path: "nop-code/nop-code-web/src/main/resources/_vfs/nop/code/_module",
      rel_path: "nop/code/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_44,
    },
    {
      path: "nop-credential/nop-credential-dao/src/main/resources/_vfs/nop/credential/_module",
      rel_path: "nop/credential/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_45,
    },
    {
      path: "nop-credential/nop-credential-meta/src/main/resources/_vfs/nop/credential/_module",
      rel_path: "nop/credential/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_46,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/_module",
      rel_path: "nop/credential/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_47,
    },
    {
      path: "nop-credential/nop-credential-web/src/main/resources/_vfs/nop/credential/_module",
      rel_path: "nop/credential/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_48,
    },
    {
      path: "nop-datav/nop-datav-dao/src/main/resources/_vfs/nop/datav/_module",
      rel_path: "nop/datav/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_49,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/nop/datav/_module",
      rel_path: "nop/datav/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_50,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/_module",
      rel_path: "nop/datav/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_51,
    },
    {
      path: "nop-datav/nop-datav-web/src/main/resources/_vfs/nop/datav/_module",
      rel_path: "nop/datav/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_52,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-dao/src/main/resources/_vfs/demo/ddd/_module",
      rel_path: "demo/ddd/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_53,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-meta/src/main/resources/_vfs/demo/ddd/_module",
      rel_path: "demo/ddd/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_54,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/_module",
      rel_path: "demo/ddd/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_55,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-web/src/main/resources/_vfs/demo/ddd/_module",
      rel_path: "demo/ddd/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_56,
    },
    {
      path: "nop-demo/nop-delta-demo/src/main/resources/_vfs/nop/demo/_module",
      rel_path: "nop/demo/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_57,
    },
    {
      path: "nop-demo/nop-orm-demo/src/test/resources/_vfs/orm/demo/_module",
      rel_path: "orm/demo/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_58,
    },
    {
      path: "nop-demo/nop-quarkus-demo/src/main/resources/_vfs/nop/aop/nop-quarkus-demo.annotations",
      rel_path: "nop/aop/nop-quarkus-demo.annotations",
      sha256: "0cc649c15090648581d14033c3bed13781887e15f09e4e36d93d6160d813215f",
      text: other_text_59,
    },
    {
      path: "nop-demo/nop-quarkus-demo/src/main/resources/_vfs/nop/demo/_module",
      rel_path: "nop/demo/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_60,
    },
    {
      path: "nop-demo/nop-rpc-client-demo/src/main/resources/_vfs/nop/demo/_module",
      rel_path: "nop/demo/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_61,
    },
    {
      path: "nop-demo/nop-spring-demo-no-orm/src/main/resources/_vfs/nop/demo/_module",
      rel_path: "nop/demo/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_62,
    },
    {
      path: "nop-demo/nop-spring-demo/src/test/resources/_vfs/nop/spring/_module",
      rel_path: "nop/spring/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_63,
    },
    {
      path: "nop-demo/nop-spring-gateway-demo-service/src/main/resources/_vfs/nop/demo/_module",
      rel_path: "nop/demo/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_64,
    },
    {
      path: "nop-demo/nop-spring-security-demo/src/main/resources/_vfs/nop/demo/_module",
      rel_path: "nop/demo/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_65,
    },
    {
      path: "nop-demo/nop-spring-simple-demo/src/main/resources/_vfs/nop/demo/_module",
      rel_path: "nop/demo/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_66,
    },
    {
      path: "nop-dev-tools/nop-actuator/src/main/resources/_vfs/nop/actuator/_module",
      rel_path: "nop/actuator/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_67,
    },
    {
      path: "nop-dev-tools/nop-api-workbench/src/main/resources/_vfs/nop/api-workbench/_module",
      rel_path: "nop/api-workbench/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_68,
    },
    {
      path: "nop-dev-tools/nop-api-workbench/src/main/resources/_vfs/nop/autoconfig/nop-api-workbench.beans",
      rel_path: "nop/autoconfig/nop-api-workbench.beans",
      sha256: "4dd31dc15b6ae1bb8422d6a07a558307cb8dbdddd1591e476bd2a51e0e2143e8",
      text: other_text_69,
    },
    {
      path: "nop-dev-tools/nop-devtools-recorder/src/main/resources/_vfs/nop/autoconfig/nop-devtools-recorder.beans",
      rel_path: "nop/autoconfig/nop-devtools-recorder.beans",
      sha256: "7d94338979fb86a723540ef2f839d53ca3fd5e9ae7899e7535cb11fe86408fbb",
      text: other_text_70,
    },
    {
      path: "nop-dev-tools/nop-devtools-recorder/src/test/resources/_vfs/nop/autoconfig/nop-devtools-recorder-test.beans",
      rel_path: "nop/autoconfig/nop-devtools-recorder-test.beans",
      sha256: "11048859a261fa597e7e93165b482fc3ebf4581c4ce70e5d86669b7cfc02cb85",
      text: other_text_71,
    },
    {
      path: "nop-dev-tools/nop-devtools-recorder/src/test/resources/_vfs/nop/e2e/_module",
      rel_path: "nop/e2e/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_72,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/ast/xlang-1.ast",
      rel_path: "test/ast/xlang-1.ast",
      sha256: "c7ca1bc8de7400f3d916893e73f32383616a552e53de3fa9fb8a15c633b1c8f1",
      text: other_text_73,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/ast/xlang-script-1.ast",
      rel_path: "test/ast/xlang-script-1.ast",
      sha256: "9e99c415ec441204e9ecd3edd8c9f3a50fc1d396aac6b19daa1f066881056098",
      text: other_text_74,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/ast/xlang-script-err-1.ast",
      rel_path: "test/ast/xlang-script-err-1.ast",
      sha256: "fae55aa0fda333175f53fc66c8171eec585db7578a2289364742302c1382a679",
      text: other_text_75,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/reference/default.xform",
      rel_path: "test/reference/default.xform",
      sha256: "88b02c5c10150c240c3b3196f776bcafa7cd9a30c1de63c01132bbe268a67421",
      text: other_text_76,
    },
    {
      path: "nop-duckdb/src/main/resources/_vfs/nop/duckdb/_module",
      rel_path: "nop/duckdb/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_77,
    },
    {
      path: "nop-duckdb/src/test/resources/_vfs/nop/duckdb/_module",
      rel_path: "nop/duckdb/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_78,
    },
    {
      path: "nop-dyn/nop-dyn-dao/src/main/resources/_vfs/nop/dyn/_module",
      rel_path: "nop/dyn/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_79,
    },
    {
      path: "nop-dyn/nop-dyn-meta/src/main/resources/_vfs/nop/dyn/_module",
      rel_path: "nop/dyn/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_80,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/_module",
      rel_path: "nop/dyn/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_81,
    },
    {
      path: "nop-dyn/nop-dyn-web/src/main/resources/_vfs/nop/dyn/_module",
      rel_path: "nop/dyn/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_82,
    },
    {
      path: "nop-file/nop-file-dao/src/main/resources/_vfs/nop/file/_module",
      rel_path: "nop/file/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_83,
    },
    {
      path: "nop-file/nop-file-meta/src/main/resources/_vfs/nop/file/_module",
      rel_path: "nop/file/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_84,
    },
    {
      path: "nop-file/nop-file-service/src/main/resources/_vfs/nop/file/_module",
      rel_path: "nop/file/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_85,
    },
    {
      path: "nop-file/nop-file-web/src/main/resources/_vfs/nop/file/_module",
      rel_path: "nop/file/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_86,
    },
    {
      path: "nop-format/nop-converter/src/main/resources/_vfs/nop/autoconfig/nop-converter.beans",
      rel_path: "nop/autoconfig/nop-converter.beans",
      sha256: "97bc0cdd5808c7370f137d2b7901dd7d6f57189851b95525f5e28f4f8bde764c",
      text: other_text_87,
    },
    {
      path: "nop-format/nop-record/src/main/resources/_vfs/nop/autoconfig/nop-record.beans",
      rel_path: "nop/autoconfig/nop-record.beans",
      sha256: "d26db4ee9093026fe93165bd74e36aea2e7bca1c91cb48c3b22ba72ff1a98e30",
      text: other_text_88,
    },
    {
      path: "nop-frontend-support/nop-js/src/main/resources/_vfs/nop/js/libs/nop-server-tool.mjs",
      rel_path: "nop/js/libs/nop-server-tool.mjs",
      sha256: "a3a5783b48deeced3aa8bb4e1be82dc38e19a889337412db1bf269996f86d5e1",
      text: other_text_89,
    },
    {
      path: "nop-frontend-support/nop-js/src/test/resources/_vfs/nop/js/test-server.mjs",
      rel_path: "nop/js/test-server.mjs",
      sha256: "237fcf6d30b9cc864383a477ded8d7ea89d0abbbe2ca834907dde2131ff6531d",
      text: other_text_90,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/autoconfig/nop-web.beans",
      rel_path: "nop/autoconfig/nop-web.beans",
      sha256: "b460edf9071e3ff91c3edd1a9a4dbd951bdaf2f051072d8953bc6e3f02a9bca6",
      text: other_text_91,
    },
    {
      path: "nop-frontend-support/nop-web/src/test/resources/_vfs/nop/test/pages/test.page.yaml.bak",
      rel_path: "nop/test/pages/test.page.yaml.bak",
      sha256: "370d7240910321f5a86ecdc0b1d27755caf7b7943e0f16fa1c974074d3752c14",
      text: other_text_92,
    },
    {
      path: "nop-integration/nop-integration-oss/src/main/resources/_vfs/nop/autoconfig/nop-integration-oss.beans",
      rel_path: "nop/autoconfig/nop-integration-oss.beans",
      sha256: "36f6ec52c5c41fd964b6a9aa997d7d3cc9bd1d74f417f4599e7af72f32328e23",
      text: other_text_93,
    },
    {
      path: "nop-integration/nop-integration-zxing/src/main/resources/_vfs/nop/autoconfig/nop-integration-zxing.beans",
      rel_path: "nop/autoconfig/nop-integration-zxing.beans",
      sha256: "591897a68572fe0dd7dd2399874d773d2f834469aac3a885889cfe508b514a55",
      text: other_text_94,
    },
    {
      path: "nop-job/nop-job-dao/src/main/resources/_vfs/nop/job/_module",
      rel_path: "nop/job/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_95,
    },
    {
      path: "nop-job/nop-job-local/src/main/resources/_vfs/nop/job/_module",
      rel_path: "nop/job/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_96,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/nop/job/_module",
      rel_path: "nop/job/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_97,
    },
    {
      path: "nop-job/nop-job-service/src/main/resources/_vfs/nop/job/_module",
      rel_path: "nop/job/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_98,
    },
    {
      path: "nop-job/nop-job-web/src/main/resources/_vfs/nop/job/_module",
      rel_path: "nop/job/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_99,
    },
    {
      path: "nop-kernel/nop-api-core/src/main/resources/_vfs/nop/aop/nop-api-core.annotations",
      rel_path: "nop/aop/nop-api-core.annotations",
      sha256: "886be4de33a80e54a51348c86b6678803c60f922798144c155a5ec51189c30f1",
      text: other_text_100,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn/{moduleId}/_module",
      rel_path: "nop/templates/dyn/{moduleId}/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_101,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/meta/src/main/resources/_vfs/{moduleId}/_module",
      rel_path: "{moduleId}/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_102,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/.dockerignore",
      rel_path: "nop/templates/orm/.dockerignore",
      sha256: "39b0bd3b7287783b4c4a24b533ea13483f7b7c7f59d2b5d9eb7c3f0ca1786d35",
      text: other_text_103,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/.gitattributes",
      rel_path: "nop/templates/orm/.gitattributes",
      sha256: "ad356f619e9e5ebbb34ddf01d687698b426da3825a4e91af99574258ee1cd4e3",
      text: other_text_104,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/.gitignore",
      rel_path: "nop/templates/orm/.gitignore",
      sha256: "f0099d813d3e9aea549e2dc0613667e1a0bdcea6219fefa67bfa63cc5642c8fc",
      text: other_text_105,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{!disableWebModule}{appName}-web/src/main/resources/_vfs/{moduleId}/_module",
      rel_path: "{moduleId}/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_106,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-dao/src/main/resources/_vfs/{moduleId}/_module",
      rel_path: "{moduleId}/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_107,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-service/src/main/resources/_vfs/{moduleId}/_module",
      rel_path: "{moduleId}/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_108,
    },
    {
      path: "nop-kernel/nop-core/src/main/resources/_vfs/nop/core/_module",
      rel_path: "nop/core/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_109,
    },
    {
      path: "nop-kernel/nop-record-mapping/src/main/resources/_vfs/nop/autoconfig/nop-record-mapping.beans",
      rel_path: "nop/autoconfig/nop-record-mapping.beans",
      sha256: "a6b7a53ed76d556a71f015ef841e5bff5fbf4db21157c205ee2dbadb4487ba2c",
      text: other_text_110,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/simple/test.simple",
      rel_path: "simple/test.simple",
      sha256: "1f8d862685dd887a745da06da671e9a78e405c91d156a69c0506469951574003",
      text: other_text_111,
    },
    {
      path: "nop-message/nop-message-core/src/main/resources/_vfs/nop/autoconfig/nop-message-core.beans",
      rel_path: "nop/autoconfig/nop-message-core.beans",
      sha256: "69dbfd1e2a3ffa8657e6f18edc1d6c18f277a6b46e4e19eeaa70fdfdb6b0f056",
      text: other_text_112,
    },
    {
      path: "nop-message/nop-message-kafka/src/main/resources/_vfs/nop/autoconfig/nop-message-kafka.beans",
      rel_path: "nop/autoconfig/nop-message-kafka.beans",
      sha256: "044d52ca8c385a7c2b962288b84f8744ae09f471e8cea15919dbc3968551032d",
      text: other_text_113,
    },
    {
      path: "nop-message/nop-message-pulsar/src/main/resources/_vfs/nop/autoconfig/nop-message-pulsar.beans",
      rel_path: "nop/autoconfig/nop-message-pulsar.beans",
      sha256: "2c5b7cafe90b161197c7e7163d44e34fe97f8a5def4fc4e7ad0f7e1d7dc7611a",
      text: other_text_114,
    },
    {
      path: "nop-metadata/nop-metadata-dao/src/main/resources/_vfs/nop/metadata/_module",
      rel_path: "nop/metadata/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_115,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/nop/metadata/_module",
      rel_path: "nop/metadata/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_116,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/_module",
      rel_path: "nop/metadata/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_117,
    },
    {
      path: "nop-metadata/nop-metadata-web/src/main/resources/_vfs/nop/metadata/_module",
      rel_path: "nop/metadata/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_118,
    },
    {
      path: "nop-network/nop-http/nop-http-api/src/main/resources/_vfs/nop/autoconfig/nop-http-api.beans",
      rel_path: "nop/autoconfig/nop-http-api.beans",
      sha256: "e08b5861896feb8bd5316f461b892271555ff31d1d89db3a4a5926dab7b0dc8d",
      text: other_text_119,
    },
    {
      path: "nop-network/nop-http/nop-http-client-jdk/src/main/resources/_vfs/nop/autoconfig/nop-http-client-jdk.beans",
      rel_path: "nop/autoconfig/nop-http-client-jdk.beans",
      sha256: "db6253c037066c3aa59bbf7c990a4c351a8330f656c8cd3d0e0f7b17b4e1459f",
      text: other_text_120,
    },
    {
      path: "nop-network/nop-http/nop-http-client-oauth/src/main/resources/_vfs/nop/autoconfig/nop-http-oauth.beans",
      rel_path: "nop/autoconfig/nop-http-oauth.beans",
      sha256: "eae8daa8742506fa521b4b43bd52dc2ff42ccc1b3db968cf1516567d59cf9968",
      text: other_text_121,
    },
    {
      path: "nop-observability/src/main/resources/_vfs/nop/observability/_module",
      rel_path: "nop/observability/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_122,
    },
    {
      path: "nop-persistence/nop-dao/src/main/resources/_vfs/nop/autoconfig/nop-dao.beans",
      rel_path: "nop/autoconfig/nop-dao.beans",
      sha256: "a2c6653bdd3ffee3c032f36aa61ae46a17b381baeb90ae22843af2510d5aebdf",
      text: other_text_123,
    },
    {
      path: "nop-persistence/nop-db-migration/src/main/resources/_vfs/nop/autoconfig/nop-db-migration.beans",
      rel_path: "nop/autoconfig/nop-db-migration.beans",
      sha256: "6a4f23f91e166a619768ffbf988c67a1b419b20c8fd75581781444dd02451b69",
      text: other_text_124,
    },
    {
      path: "nop-persistence/nop-db-migration/src/main/resources/_vfs/nop/db-migration/_module",
      rel_path: "nop/db-migration/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_125,
    },
    {
      path: "nop-persistence/nop-dbtool/nop-dbtool-core/src/main/resources/_vfs/nop/autoconfig/nop-dbtool.beans",
      rel_path: "nop/autoconfig/nop-dbtool.beans",
      sha256: "b5493d4c987dfb4e4e5a5e01dd5a196d340156ea212d5c1fbc0177954b8c90b1",
      text: other_text_126,
    },
    {
      path: "nop-persistence/nop-orm-geo/src/main/resources/_vfs/nop/autoconfig/nop-orm-geo.beans",
      rel_path: "nop/autoconfig/nop-orm-geo.beans",
      sha256: "cde6ce9e2076431ed1f2d1f275b246de2c286c251ed43d319c90a4dd395e338b",
      text: other_text_127,
    },
    {
      path: "nop-persistence/nop-orm-geo/src/test/resources/_vfs/nop/test/_module",
      rel_path: "nop/test/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_128,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/autoconfig/nop-orm.beans",
      rel_path: "nop/autoconfig/nop-orm.beans",
      sha256: "94af153c35fab30ceb9b3fc9dd023900e1b0be4d485244215e0f2adb0c18189a",
      text: other_text_129,
    },
    {
      path: "nop-persistence/nop-orm/src/test/resources/_vfs/nop/test/_module",
      rel_path: "nop/test/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_130,
    },
    {
      path: "nop-quarkus/nop-quarkus-file/src/main/resources/_vfs/nop/file/_module",
      rel_path: "nop/file/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_131,
    },
    {
      path: "nop-quarkus/nop-quarkus-web-starter/src/main/resources/_vfs/nop/autoconfig/nop-quarkus-web-starter.beans",
      rel_path: "nop/autoconfig/nop-quarkus-web-starter.beans",
      sha256: "9795714691a0c929eb94606bc0b9f7429cc6f7a963ae7b8207bb01a2c8ecef76",
      text: other_text_132,
    },
    {
      path: "nop-report/nop-chart-report/src/main/resources/_vfs/nop/autoconfig/nop-chart-report.beans",
      rel_path: "nop/autoconfig/nop-chart-report.beans",
      sha256: "8287a628bd6b90ac693ac4f4b5e64d3dc9d5237d5d20580902ef35868419721d",
      text: other_text_133,
    },
    {
      path: "nop-report/nop-report-core/src/main/resources/_vfs/nop/autoconfig/nop-report.beans",
      rel_path: "nop/autoconfig/nop-report.beans",
      sha256: "de6a1cd71edb2b71d2856074cf16e6d282753952a1d7d02279de87e409fc5779",
      text: other_text_134,
    },
    {
      path: "nop-report/nop-report-dao/src/main/resources/_vfs/nop/report/_module",
      rel_path: "nop/report/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_135,
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/_module",
      rel_path: "nop/report/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_136,
    },
    {
      path: "nop-report/nop-report-ext/src/main/resources/_vfs/nop/autoconfig/nop-report-ext.beans",
      rel_path: "nop/autoconfig/nop-report-ext.beans",
      sha256: "3efadf444d988772cd7f89f6811165518b1de06a662365ceab0261e038d0ef46",
      text: other_text_137,
    },
    {
      path: "nop-report/nop-report-meta/src/main/resources/_vfs/nop/report/_module",
      rel_path: "nop/report/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_138,
    },
    {
      path: "nop-report/nop-report-pdf/src/main/resources/_vfs/nop/autoconfig/nop-report-pdf.beans",
      rel_path: "nop/autoconfig/nop-report-pdf.beans",
      sha256: "6d25da383e1a3b5b094b6d3f36293db2767e71ce0097d3f081f639a85f5dc1f8",
      text: other_text_139,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/_module",
      rel_path: "nop/report/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_140,
    },
    {
      path: "nop-report/nop-report-web/src/main/resources/_vfs/nop/report/_module",
      rel_path: "nop/report/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_141,
    },
    {
      path: "nop-retry/nop-retry-dao/src/main/resources/_vfs/nop/retry/_module",
      rel_path: "nop/retry/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_142,
    },
    {
      path: "nop-retry/nop-retry-engine/src/main/resources/_vfs/nop/retry/_module",
      rel_path: "nop/retry/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_143,
    },
    {
      path: "nop-retry/nop-retry-meta/src/main/resources/_vfs/nop/retry/_module",
      rel_path: "nop/retry/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_144,
    },
    {
      path: "nop-retry/nop-retry-service/src/main/resources/_vfs/nop/retry/_module",
      rel_path: "nop/retry/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_145,
    },
    {
      path: "nop-retry/nop-retry-web/src/main/resources/_vfs/nop/retry/_module",
      rel_path: "nop/retry/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_146,
    },
    {
      path: "nop-rule/nop-rule-core/src/main/resources/_vfs/nop/autoconfig/nop-rule-core.beans",
      rel_path: "nop/autoconfig/nop-rule-core.beans",
      sha256: "4018efc5cc18f08cda0337be7a6bff76554b9785ecbfa00e617e44d017c88696",
      text: other_text_147,
    },
    {
      path: "nop-rule/nop-rule-dao/src/main/resources/_vfs/nop/rule/_module",
      rel_path: "nop/rule/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_148,
    },
    {
      path: "nop-rule/nop-rule-meta/src/main/resources/_vfs/nop/rule/_module",
      rel_path: "nop/rule/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_149,
    },
    {
      path: "nop-rule/nop-rule-service/src/main/resources/_vfs/nop/rule/_module",
      rel_path: "nop/rule/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_150,
    },
    {
      path: "nop-rule/nop-rule-web/src/main/resources/_vfs/nop/rule/_module",
      rel_path: "nop/rule/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_151,
    },
    {
      path: "nop-runner/nop-cli/demo/_vfs/app/demo/_module",
      rel_path: "app/demo/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_152,
    },
    {
      path: "nop-search/nop-search-core/src/main/resources/_vfs/nop/autoconfig/nop-search-core.beans",
      rel_path: "nop/autoconfig/nop-search-core.beans",
      sha256: "0b83d5bff1a0ddaa1cecb5622adaa5ceea64391313d2fcea2a43efe5de07833d",
      text: other_text_153,
    },
    {
      path: "nop-search/nop-search-lucene/src/main/resources/_vfs/nop/autoconfig/nop-search.beans",
      rel_path: "nop/autoconfig/nop-search.beans",
      sha256: "f4752855a1f5348c8adfff1a4a5b141af0694858c31cd46ab1489a316905b146",
      text: other_text_154,
    },
    {
      path: "nop-service-framework/nop-biz-auth-core/src/main/resources/_vfs/nop/autoconfig/nop-auth-core.beans",
      rel_path: "nop/autoconfig/nop-auth-core.beans",
      sha256: "12ea858002a3ae1bba68b6d1b6e73872c27aa43bd9d462aa4410ec5e8cd6ac17",
      text: other_text_155,
    },
    {
      path: "nop-service-framework/nop-biz-file-core/src/main/resources/_vfs/nop/file/_module",
      rel_path: "nop/file/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_156,
    },
    {
      path: "nop-service-framework/nop-biz/src/main/resources/_vfs/nop/autoconfig/nop-biz.beans",
      rel_path: "nop/autoconfig/nop-biz.beans",
      sha256: "513f79d91a1685eef797dd6f2257ace2eb2265758df947b8926e34310a8f4707",
      text: other_text_157,
    },
    {
      path: "nop-service-framework/nop-biz/src/test/resources/_vfs/nop/test/_module",
      rel_path: "nop/test/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_158,
    },
    {
      path: "nop-service-framework/nop-gateway/src/main/resources/_vfs/nop/autoconfig/nop-gateway.beans",
      rel_path: "nop/autoconfig/nop-gateway.beans",
      sha256: "89d7dbde317236dfdad3009f57c45e4a5bcfb8b045a9e979d1a3f27765f1c599",
      text: other_text_159,
    },
    {
      path: "nop-service-framework/nop-graphql/nop-graphql-grpc/src/main/resources/_vfs/nop/autoconfig/nop-rpc-grpc.beans",
      rel_path: "nop/autoconfig/nop-rpc-grpc.beans",
      sha256: "dc119eb385913686eb827c44e7a55a92de7246afd6162e0f0657c27c0e4cafbe",
      text: other_text_160,
    },
    {
      path: "nop-service-framework/nop-graphql/nop-graphql-grpc/src/test/resources/_vfs/nop/rpc/_module",
      rel_path: "nop/rpc/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_161,
    },
    {
      path: "nop-spring/nop-spring-delta/src/main/resources/_vfs/nop/spring/_module",
      rel_path: "nop/spring/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_162,
    },
    {
      path: "nop-spring/nop-spring-file/src/main/resources/_vfs/nop/file/_module",
      rel_path: "nop/file/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_163,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/main/resources/_vfs/nop/stream/_module",
      rel_path: "nop/stream/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_164,
    },
    {
      path: "nop-stream/nop-stream-runtime/src/main/resources/_vfs/nop/stream/conf/metrics.properties.template",
      rel_path: "nop/stream/conf/metrics.properties.template",
      sha256: "8e0c3013b7144b7c7c056b8318b31a3d27e9d397b4cf6730a6bdd4dcb2b94d9c",
      text: other_text_165,
    },
    {
      path: "nop-stream/nop-stream-sql/src/main/resources/_vfs/nop/stream-sql/_module",
      rel_path: "nop/stream-sql/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_166,
    },
    {
      path: "nop-stream/nop-stream-sql/src/main/resources/_vfs/nop/stream/sql/_module",
      rel_path: "nop/stream/sql/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_167,
    },
    {
      path: "nop-sys/nop-sys-dao/src/main/resources/_vfs/nop/sys/_module",
      rel_path: "nop/sys/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_168,
    },
    {
      path: "nop-sys/nop-sys-meta/src/main/resources/_vfs/nop/sys/_module",
      rel_path: "nop/sys/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_169,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/_module",
      rel_path: "nop/sys/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_170,
    },
    {
      path: "nop-sys/nop-sys-web/src/main/resources/_vfs/nop/sys/_module",
      rel_path: "nop/sys/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_171,
    },
    {
      path: "nop-task/nop-task-core/src/main/resources/_vfs/nop/autoconfig/nop-task-core.beans",
      rel_path: "nop/autoconfig/nop-task-core.beans",
      sha256: "6e619ff800d09a913f35bd0b5c83898b62ae28251a6dcc9c80c1b3225c272f7f",
      text: other_text_172,
    },
    {
      path: "nop-task/nop-task-dao/src/main/resources/_vfs/nop/task/_module",
      rel_path: "nop/task/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_173,
    },
    {
      path: "nop-task/nop-task-ext/src/main/resources/_vfs/nop/autoconfig/nop-task-ext.beans",
      rel_path: "nop/autoconfig/nop-task-ext.beans",
      sha256: "b4068244a259854247eefdd659b9052badaf24878a96049bd76687cd44bd03fe",
      text: other_text_174,
    },
    {
      path: "nop-task/nop-task-meta/src/main/resources/_vfs/nop/task/_module",
      rel_path: "nop/task/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_175,
    },
    {
      path: "nop-task/nop-task-service/src/main/resources/_vfs/nop/task/_module",
      rel_path: "nop/task/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_176,
    },
    {
      path: "nop-task/nop-task-web/src/main/resources/_vfs/nop/task/_module",
      rel_path: "nop/task/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_177,
    },
    {
      path: "nop-tcc/nop-tcc-core/src/main/resources/_vfs/nop/autoconfig/nop-tcc-core.beans",
      rel_path: "nop/autoconfig/nop-tcc-core.beans",
      sha256: "605a0120950f0cd412e0d641b7d895176fe8a6de208af4080ff7c58c573b1207",
      text: other_text_178,
    },
    {
      path: "nop-tcc/nop-tcc-dao/src/main/resources/_vfs/nop/tcc/_module",
      rel_path: "nop/tcc/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_179,
    },
    {
      path: "nop-tcc/nop-tcc-integration/src/main/resources/_vfs/nop/autoconfig/nop-tcc-integration.beans",
      rel_path: "nop/autoconfig/nop-tcc-integration.beans",
      sha256: "78daa664c6d6b99da870633225b71409aa88472e5141abec77d5520ef893f1d1",
      text: other_text_180,
    },
    {
      path: "nop-tcc/nop-tcc-meta/src/main/resources/_vfs/nop/tcc/_module",
      rel_path: "nop/tcc/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_181,
    },
    {
      path: "nop-tcc/nop-tcc-service/src/main/resources/_vfs/nop/tcc/_module",
      rel_path: "nop/tcc/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_182,
    },
    {
      path: "nop-tcc/nop-tcc-web/src/main/resources/_vfs/nop/tcc/_module",
      rel_path: "nop/tcc/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_183,
    },
    {
      path: "nop-tools/nop-git/nop-git-ioc/src/main/resources/_vfs/nop/git/_module",
      rel_path: "nop/git/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_184,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/count-mismatch/invalid/one.expect",
      rel_path: "test/lint/broken-suites/demo/count-mismatch/invalid/one.expect",
      sha256: "4ca62dfdcb9a41f66d0618c00dea3d21acb27fac196454dc16c42ed1c3b80f8c",
      text: other_text_185,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/line-mismatch/invalid/shifted.expect",
      rel_path: "test/lint/broken-suites/demo/line-mismatch/invalid/shifted.expect",
      sha256: "6510b58cd5d7b45278cbef146090c965177ac3d445bd2044512206ed1ff94c84",
      text: other_text_186,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/message-mismatch/invalid/hit.expect",
      rel_path: "test/lint/broken-suites/demo/message-mismatch/invalid/hit.expect",
      sha256: "118851a127160c4b06b7489e1c912a575ee163e1631dff83b6edd72a10641cac",
      text: other_text_187,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/missing-rule-file/invalid/hit.expect",
      rel_path: "test/lint/broken-suites/demo/missing-rule-file/invalid/hit.expect",
      sha256: "1a4a6293161b1267a118d6f90ff6ca7f76e7a69c1d71d15c05cdc9ac897d7be1",
      text: other_text_188,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/ruleid-mismatch/invalid/hit.expect",
      rel_path: "test/lint/broken-suites/demo/ruleid-mismatch/invalid/hit.expect",
      sha256: "bc3986f379fdbd4a51a3e15663e31228d0cce08baea6e0b1fee41cd4605cd837",
      text: other_text_189,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/cli-test-suites-green/green/demo-suite/invalid/basic.expect",
      rel_path: "test/lint/cli-test-suites-green/green/demo-suite/invalid/basic.expect",
      sha256: "a1e9726189af543f66a4618ce89b6ab8fb63ae4511dfbad5050aafa07e053829",
      text: other_text_190,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/composite/demo-composite-close/invalid/direct-close.expect",
      rel_path: "test/lint/suites/composite/demo-composite-close/invalid/direct-close.expect",
      sha256: "7de8b3f750630ac9417436b78f8888909a3fc4124ea378ae6c27fd930af06687",
      text: other_text_191,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/composite/demo-composite-close/invalid/two-closes.expect",
      rel_path: "test/lint/suites/composite/demo-composite-close/invalid/two-closes.expect",
      sha256: "a28be5d5c60b7dc0d7e017b705f11375d4b9f74798ae47f72a29fe7378d27d80",
      text: other_text_192,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/different-text-demo/invalid/basic.expect",
      rel_path: "test/lint/suites/constraints/different-text-demo/invalid/basic.expect",
      sha256: "fff02d277a2fea4baa03b5eff24f9960d159376d3b6f1f4d3fc620c9865d496a",
      text: other_text_193,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/in-list-demo/invalid/basic.expect",
      rel_path: "test/lint/suites/constraints/in-list-demo/invalid/basic.expect",
      sha256: "8d4512929dc153780c1b7b8dd44c4a1c150b75c3c98fa11737463f9be7cab5a6",
      text: other_text_194,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/not-exists-demo/invalid/basic.expect",
      rel_path: "test/lint/suites/constraints/not-exists-demo/invalid/basic.expect",
      sha256: "dfc55c8997270206425b15463626ddbca212fba28825c36df1cf391c81be1d1f",
      text: other_text_195,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/regex-capture-demo/invalid/basic.expect",
      rel_path: "test/lint/suites/constraints/regex-capture-demo/invalid/basic.expect",
      sha256: "a1cf5fa457edd7a66d682569c0199ebb855b6c5747c570d6bda43c69431dcbcf",
      text: other_text_196,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/same-text-demo/invalid/basic.expect",
      rel_path: "test/lint/suites/constraints/same-text-demo/invalid/basic.expect",
      sha256: "44da8d3c9f24d13dbe89de1b0e564ce767398cdce31db91f7b26a0335a82e910",
      text: other_text_197,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/within-depth-demo/invalid/basic.expect",
      rel_path: "test/lint/suites/constraints/within-depth-demo/invalid/basic.expect",
      sha256: "b2bf525c3f26b43d8eace2d8b004606883fc7e49d13c94122f5ddfd2c54c8643",
      text: other_text_198,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/demo/no-console/invalid/basic.expect",
      rel_path: "test/lint/suites/demo/no-console/invalid/basic.expect",
      sha256: "9ec649402ac2bc475fd6e0a1e13fd9454e9fa0b5da43f82e0828e7531d748003",
      text: other_text_199,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/demo/no-dynamic-dispatch/invalid/multiline.expect",
      rel_path: "test/lint/suites/demo/no-dynamic-dispatch/invalid/multiline.expect",
      sha256: "24b4c308a5c87fe255ef2afdd1887a5521eef7b0b5fba7c2c4ffdaec679fe4fb",
      text: other_text_200,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/xml/demo-xml-driver/invalid/driver.expect",
      rel_path: "test/lint/suites/xml/demo-xml-driver/invalid/driver.expect",
      sha256: "f246518ad2599a6aa3bcde7dfd9568765dad5a00d075f080ec963823c06e89a8",
      text: other_text_201,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-graphql/src/main/resources/_vfs/nop/lint/_module",
      rel_path: "nop/lint/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_202,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/l2-suites/no-string-throw/invalid/string-literal.expect",
      rel_path: "test/lint/l2-suites/no-string-throw/invalid/string-literal.expect",
      sha256: "582629705249c603640c53a5ef229b84c709c16ee86ca1c61827f8d5b8754bca",
      text: other_text_203,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/suites/demo/ts-no-console/invalid/basic.expect",
      rel_path: "test/lint/suites/demo/ts-no-console/invalid/basic.expect",
      sha256: "6572100158a5ca9cfb39ea3f2d45b8fe19270c3c030d1c0408cc37e33f69ea70",
      text: other_text_204,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/suites/demo/ts-no-console/invalid/multiple.expect",
      rel_path: "test/lint/suites/demo/ts-no-console/invalid/multiple.expect",
      sha256: "a6b45990728a123f7eba1def2fe7af2d63ba8f460ecdcfe23af7f80672b26de3",
      text: other_text_205,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/suites/demo/ts-no-enum/invalid/basic.expect",
      rel_path: "test/lint/suites/demo/ts-no-enum/invalid/basic.expect",
      sha256: "de53bd561abcde1408208c30f509d1ce4697e6c079f8d6ba17460653ba205c7d",
      text: other_text_206,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/dataflow-l3/invalid/constant.expect",
      rel_path: "test/lint/deep-suites/dataflow-l3/invalid/constant.expect",
      sha256: "a201298dbc730599930b7426dd8aadf19febea1d5fb4cc04097d1f2985fd8055",
      text: other_text_207,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/dataflow-self-assigned-local/invalid/basic.expect",
      rel_path: "test/lint/deep-suites/dataflow-self-assigned-local/invalid/basic.expect",
      sha256: "4ca2de54ac35c2757c33bbd689ec51f783ba72a90d0a834b79bef3f88b556334",
      text: other_text_208,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/dataflow-unused-local-variable/invalid/basic.expect",
      rel_path: "test/lint/deep-suites/dataflow-unused-local-variable/invalid/basic.expect",
      sha256: "50ac7b1ccd4f9ef3dee3b252b4e6eed412cda190f1ee947e38478d704c3f4b51",
      text: other_text_209,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-complexity/invalid/complex.expect",
      rel_path: "test/lint/deep-suites/metrics-complexity/invalid/complex.expect",
      sha256: "c0a85c0a879ef62c4fc301d87fb56489a1ccc48ecc0e2ed12436f596fcd0a185",
      text: other_text_210,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-method-cognitive-complexity/invalid/basic.expect",
      rel_path: "test/lint/deep-suites/metrics-method-cognitive-complexity/invalid/basic.expect",
      sha256: "6ec30dc2bfb56cf606ea80b19dda75babf361e7a26ab333a3967ed82a1ad6546",
      text: other_text_211,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-method-cyclomatic-complexity/invalid/basic.expect",
      rel_path: "test/lint/deep-suites/metrics-method-cyclomatic-complexity/invalid/basic.expect",
      sha256: "9202d317acf88aa0188ee913dcee8517abf12d8185a54fa3b48e93d8115de0e4",
      text: other_text_212,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-method-npath-complexity/invalid/basic.expect",
      rel_path: "test/lint/deep-suites/metrics-method-npath-complexity/invalid/basic.expect",
      sha256: "2a180aa088c5b9cb1b2320bf859c132b6a0c5fefda5cb48b4a5d62e2b389fb3c",
      text: other_text_213,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/scope-shadow/invalid/shadow.expect",
      rel_path: "test/lint/deep-suites/scope-shadow/invalid/shadow.expect",
      sha256: "6e4a8a0333d810fd6d3fa67beae983116fa9bc30fc4975fdff66e8946b9877d8",
      text: other_text_214,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/semantic-l4/invalid/locked.expect",
      rel_path: "test/lint/deep-suites/semantic-l4/invalid/locked.expect",
      sha256: "a80f4c1a4508bd55dc997367e51a848a459f210f9f7776a27ebfe0a58508063f",
      text: other_text_215,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/semantic-no-nonslf4j-logger-call/invalid/basic.expect",
      rel_path: "test/lint/deep-suites/semantic-no-nonslf4j-logger-call/invalid/basic.expect",
      sha256: "d395a1510b883a312d8702f84a84349b972835596d06764e9764209525dec9cf",
      text: other_text_216,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/semantic-no-proxy-hostile-method/invalid/basic.expect",
      rel_path: "test/lint/deep-suites/semantic-no-proxy-hostile-method/invalid/basic.expect",
      sha256: "bbcfcb73d04ca8837d204557b2837026f46a7f1af62876fadeb6fd8df8e91755",
      text: other_text_217,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/catch-npe/invalid/basic.expect",
      rel_path: "test/lint/suites/antipattern/catch-npe/invalid/basic.expect",
      sha256: "2fc0a4342b3ceceb24ef8d8b1f10d26793acc88fb60f3acb832da94a73a558cb",
      text: other_text_218,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/double-brace-init/invalid/basic.expect",
      rel_path: "test/lint/suites/antipattern/double-brace-init/invalid/basic.expect",
      sha256: "3db7cc8e77be61cd1277b28fe250fa5011fde3d7ea0ceb477e1ebf8524e8e7a9",
      text: other_text_219,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/empty-if-block/invalid/basic.expect",
      rel_path: "test/lint/suites/antipattern/empty-if-block/invalid/basic.expect",
      sha256: "ce7e3251b7991d18a9a183afafb427bac6feb30d95f418df93f08a4f65560399",
      text: other_text_220,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/empty-if-block/invalid/boundary.expect",
      rel_path: "test/lint/suites/antipattern/empty-if-block/invalid/boundary.expect",
      sha256: "d11b1b7cdd18999641fa15baaff2b8f518e0e4269d01a236928423ae32abc23d",
      text: other_text_221,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/empty-sync-block/invalid/basic.expect",
      rel_path: "test/lint/suites/antipattern/empty-sync-block/invalid/basic.expect",
      sha256: "41125b6db7ad7ad54c3e6cee8bbda1b0a02a68c8329fb5ee5985d3fee4e4d522",
      text: other_text_222,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/new-primitive-boxing/invalid/basic.expect",
      rel_path: "test/lint/suites/antipattern/new-primitive-boxing/invalid/basic.expect",
      sha256: "367d96dc8a3b384d2a5be6134229caccbd462922855043e742f54dbed0ed3edb",
      text: other_text_223,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/print-stack-trace/invalid/basic.expect",
      rel_path: "test/lint/suites/antipattern/print-stack-trace/invalid/basic.expect",
      sha256: "8ff6e2471f7ab55b1d04fbe0734e74966b29db7de698e8de7947fe3ff659e86d",
      text: other_text_224,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/system-exit/invalid/basic.expect",
      rel_path: "test/lint/suites/antipattern/system-exit/invalid/basic.expect",
      sha256: "cacb0433011bdcc65be53f1a702fa3d66394b2c2fae8bd03fb2128b35190ae0f",
      text: other_text_225,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/throw-in-finally/invalid/basic.expect",
      rel_path: "test/lint/suites/antipattern/throw-in-finally/invalid/basic.expect",
      sha256: "bf9b929a791907f585dfe198dfa126f473e1ffed65d72b94e21cbd9474196bfa",
      text: other_text_226,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/bizmodel-dao-access/invalid/basic.expect",
      rel_path: "test/lint/suites/api/bizmodel-dao-access/invalid/basic.expect",
      sha256: "4f4f9a96d7d3ee1e7ea0e7168996bf4b7ac46c9e7d92ee888f9cff5236e41f47",
      text: other_text_227,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/bizmodel-dao-access/invalid/boundary.expect",
      rel_path: "test/lint/suites/api/bizmodel-dao-access/invalid/boundary.expect",
      sha256: "2a9a701b1dab4bd0faba9da40635e6d5d31bb6307261667dfbfacb4d28008f8d",
      text: other_text_228,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/bizmodel-safe-api/invalid/basic.expect",
      rel_path: "test/lint/suites/api/bizmodel-safe-api/invalid/basic.expect",
      sha256: "26a93e39456427f8ee27750aa8cd8e0ee38a41a012996823176e347b141aecce",
      text: other_text_229,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/bizmodel-safe-api/invalid/boundary.expect",
      rel_path: "test/lint/suites/api/bizmodel-safe-api/invalid/boundary.expect",
      sha256: "26a93e39456427f8ee27750aa8cd8e0ee38a41a012996823176e347b141aecce",
      text: other_text_230,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/ibiz-missing-annotation/invalid/basic.expect",
      rel_path: "test/lint/suites/api/ibiz-missing-annotation/invalid/basic.expect",
      sha256: "91a7bec3876a1fac4e310626755cd7777389a2877649c41b5c694b001302762e",
      text: other_text_231,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/ibiz-missing-annotation/invalid/boundary.expect",
      rel_path: "test/lint/suites/api/ibiz-missing-annotation/invalid/boundary.expect",
      sha256: "91a7bec3876a1fac4e310626755cd7777389a2877649c41b5c694b001302762e",
      text: other_text_232,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/ibiz-missing-context/invalid/basic.expect",
      rel_path: "test/lint/suites/api/ibiz-missing-context/invalid/basic.expect",
      sha256: "6282a7fe40d6307c6affbb4d20e98321d1839390201f6c1e223a6c648e8bb4b5",
      text: other_text_233,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/ibiz-missing-context/invalid/boundary.expect",
      rel_path: "test/lint/suites/api/ibiz-missing-context/invalid/boundary.expect",
      sha256: "ea5c22f72ab7352417124d2708119f82a849c5e3166baea547940119ae4f740c",
      text: other_text_234,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/autofix/no-print-demo/invalid/basic.expect",
      rel_path: "test/lint/suites/autofix/no-print-demo/invalid/basic.expect",
      sha256: "aa8a3c90ac6655c3d83951e25a28255e463ff0bb9947dc191f3ec187f01faa32",
      text: other_text_235,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/empty-finally-block/invalid/basic.expect",
      rel_path: "test/lint/suites/exception/empty-finally-block/invalid/basic.expect",
      sha256: "a0f5f2f3d8cf8bb88edf5fc860d2b00c738990af251b5674bde2087d1b136207",
      text: other_text_236,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/equals-null/invalid/basic.expect",
      rel_path: "test/lint/suites/exception/equals-null/invalid/basic.expect",
      sha256: "a776d084079718cf80cccdc114f711eeaf527fe73fd25e8f322ed5d8db68a02d",
      text: other_text_237,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-catch-throwable/invalid/basic.expect",
      rel_path: "test/lint/suites/exception/no-catch-throwable/invalid/basic.expect",
      sha256: "4ff75e5b91487254ddd67f4e3c8d111ebb959e7b92c66937b7122f9b18843d04",
      text: other_text_238,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-empty-catch/invalid/basic.expect",
      rel_path: "test/lint/suites/exception/no-empty-catch/invalid/basic.expect",
      sha256: "b7c2e5303c3ef4615a4931970b4eebc8f524568a3116f9268177d9667404efb0",
      text: other_text_239,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-empty-catch/invalid/boundary.expect",
      rel_path: "test/lint/suites/exception/no-empty-catch/invalid/boundary.expect",
      sha256: "ae703df395b70eb8e5b30fddd5bc3a9c4ef7c17df68ca6c019d15be5d6b4c8f3",
      text: other_text_240,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-log-getmessage/invalid/basic.expect",
      rel_path: "test/lint/suites/exception/no-log-getmessage/invalid/basic.expect",
      sha256: "668b7d44fb6b45da1e48cd99b240151dc41590898156e4ed75d1d3bec65c3eaa",
      text: other_text_241,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-log-getmessage/invalid/boundary.expect",
      rel_path: "test/lint/suites/exception/no-log-getmessage/invalid/boundary.expect",
      sha256: "0549fa1cc7397333b1eb6378555c3f152da6d5c36953218f12ee256cd4c59081",
      text: other_text_242,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-raw-exception/invalid/basic.expect",
      rel_path: "test/lint/suites/exception/no-raw-exception/invalid/basic.expect",
      sha256: "23c196fa0f7508f2ff6baf89e23a057d68bab005114c62d7d416c1b9dbd823d5",
      text: other_text_243,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-raw-exception/invalid/boundary.expect",
      rel_path: "test/lint/suites/exception/no-raw-exception/invalid/boundary.expect",
      sha256: "0e1e7c660dfcad9dac5f3e41374f9584faf9adef4fa6e299352544fc54f837cc",
      text: other_text_244,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-raw-throws/invalid/basic.expect",
      rel_path: "test/lint/suites/exception/no-raw-throws/invalid/basic.expect",
      sha256: "721a48c96f87a2900936ff8aa9edf778e5c13a9341bca40023fcad9bcacd0a02",
      text: other_text_245,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-throw-npe/invalid/basic.expect",
      rel_path: "test/lint/suites/exception/no-throw-npe/invalid/basic.expect",
      sha256: "177a2bf62006a6d5048ff56cbb61afa97432dbb5a611574abead372d09ed365c",
      text: other_text_246,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/silent-swallow/invalid/basic.expect",
      rel_path: "test/lint/suites/exception/silent-swallow/invalid/basic.expect",
      sha256: "4688289aea806b589ed47678e50f19a7f19bb7cc92b3b3c36946a3711224575f",
      text: other_text_247,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/silent-swallow/invalid/boundary.expect",
      rel_path: "test/lint/suites/exception/silent-swallow/invalid/boundary.expect",
      sha256: "1da93b575ba506f3400edba1540c1310de919294584c46178ec09679bf6b1961",
      text: other_text_248,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/throw-null/invalid/basic.expect",
      rel_path: "test/lint/suites/exception/throw-null/invalid/basic.expect",
      sha256: "d564d07addaf782aaf745ffc9e552517db7d426d3d2034b20a78539a3494877c",
      text: other_text_249,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/no-direct-datasource-inject/invalid/basic.expect",
      rel_path: "test/lint/suites/nop/no-direct-datasource-inject/invalid/basic.expect",
      sha256: "d60d9da20b171f4d88e1f089c1272eda20b421a4c98ae62389b866549eeae1b5",
      text: other_text_250,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/no-vfs-violation/invalid/basic.expect",
      rel_path: "test/lint/suites/nop/no-vfs-violation/invalid/basic.expect",
      sha256: "cbf62ee0b9d4b8ec1ef59bb80007dae96625438fd5e0bd8980f65fa5b0b4a1bd",
      text: other_text_251,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/no-vfs-violation/invalid/boundary.expect",
      rel_path: "test/lint/suites/nop/no-vfs-violation/invalid/boundary.expect",
      sha256: "7da8ace2eb57a3db7fb42aca34923b17ddca54f8ae506fa8e2f4be9afbaafc20",
      text: other_text_252,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-bean-naming/invalid/basic.beans.expect",
      rel_path: "test/lint/suites/nop/nop-bean-naming/invalid/basic.beans.expect",
      sha256: "b2e0d9da2d5795cca9030ad894fe7925f755791d8ed72a3727dee10e10a7bd5b",
      text: other_text_253,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-orm-icons/invalid/basic.action-auth.expect",
      rel_path: "test/lint/suites/nop/nop-orm-icons/invalid/basic.action-auth.expect",
      sha256: "7f6611ff401b39cee64abba8e0ea1d6bd9cd71f62f2b8f94d85cea1c3a8b9914",
      text: other_text_254,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-orm-icons/invalid/basic.orm.expect",
      rel_path: "test/lint/suites/nop/nop-orm-icons/invalid/basic.orm.expect",
      sha256: "db9a6870e2dfb7c6e234baaf95e9c8662ed760d3913f96516532037d3d779c82",
      text: other_text_255,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-orm-mandatory-default/invalid/basic.expect",
      rel_path: "test/lint/suites/nop/nop-orm-mandatory-default/invalid/basic.expect",
      sha256: "88440a071ce7f131f500ae014b63d2a33210186c0141d6091637327cb5c5fea5",
      text: other_text_256,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-orm-mandatory-default/invalid/boundary.expect",
      rel_path: "test/lint/suites/nop/nop-orm-mandatory-default/invalid/boundary.expect",
      sha256: "88440a071ce7f131f500ae014b63d2a33210186c0141d6091637327cb5c5fea5",
      text: other_text_257,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-orm-unique-key/invalid/basic.orm.expect",
      rel_path: "test/lint/suites/nop/nop-orm-unique-key/invalid/basic.orm.expect",
      sha256: "59e3c8dd3368433a8ea4d3e7baffe94c956f9b2c0d0f48685d0173a8419441f0",
      text: other_text_258,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/basic.expect",
      rel_path: "test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/basic.expect",
      sha256: "b75bc84ae34c92dbf0317746b4c3c2300e5e728cbcb3b47c81edae5c97991a14",
      text: other_text_259,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/boundary.expect",
      rel_path: "test/lint/suites/nop/nop-xbiz-auth-not-sole-guard/invalid/boundary.expect",
      sha256: "b75bc84ae34c92dbf0317746b4c3c2300e5e728cbcb3b47c81edae5c97991a14",
      text: other_text_260,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xdsl-credential-plaintext/invalid/plaintext-param.stream.expect",
      rel_path: "test/lint/suites/nop/nop-xdsl-credential-plaintext/invalid/plaintext-param.stream.expect",
      sha256: "bdba5af5b23546394cfb5de1630eaf2fa46beaddcc76a3c103a0c356c0506c98",
      text: other_text_261,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xdsl-delta-derivation/invalid/whole-rewrite.stream.expect",
      rel_path: "test/lint/suites/nop/nop-xdsl-delta-derivation/invalid/whole-rewrite.stream.expect",
      sha256: "53435b5641c7d94282c8b1ffa0906abcfdcac66fcf984cd6ae5fa1dc383b2668",
      text: other_text_262,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xdsl-edge-partition/invalid/hash-without-key.stream.expect",
      rel_path: "test/lint/suites/nop/nop-xdsl-edge-partition/invalid/hash-without-key.stream.expect",
      sha256: "f5d959c63fa2c4b7b9ded1f557e1c085fb5a060bd71499c876dc008b4204433d",
      text: other_text_263,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xdsl-edge-partition/invalid/keyexpr-on-forward.stream.expect",
      rel_path: "test/lint/suites/nop/nop-xdsl-edge-partition/invalid/keyexpr-on-forward.stream.expect",
      sha256: "f5d959c63fa2c4b7b9ded1f557e1c085fb5a060bd71499c876dc008b4204433d",
      text: other_text_264,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xdsl-transform-naming/invalid/camel-ids.stream.expect",
      rel_path: "test/lint/suites/nop/nop-xdsl-transform-naming/invalid/camel-ids.stream.expect",
      sha256: "5a6c558a17bb31deef32c5c774fd482e66ab3a3fda5c8683cd3e687339a8d7ae",
      text: other_text_265,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xdsl-undeclared-consumer/invalid/unconsumed-faces.stream.expect",
      rel_path: "test/lint/suites/nop/nop-xdsl-undeclared-consumer/invalid/unconsumed-faces.stream.expect",
      sha256: "58ffd8b2bea5d0dd4876aff3ad2830db6cb83af2dcfd6e2715f5c57724bebdfe",
      text: other_text_266,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/nop-xdsl-watermark-required/invalid/no-watermarks.stream.expect",
      rel_path: "test/lint/suites/nop/nop-xdsl-watermark-required/invalid/no-watermarks.stream.expect",
      sha256: "8687ad5cc2a8679a7208729b12a0ea011e335c63589349e58de7047de292789b",
      text: other_text_267,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/query-limit-required/invalid/basic.expect",
      rel_path: "test/lint/suites/nop/query-limit-required/invalid/basic.expect",
      sha256: "2555fb1ee32f7a66e7bb89ac671e75859c2272ddf3ab3316d79479f570eacd46",
      text: other_text_268,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/biginteger-instantiation/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/biginteger-instantiation/invalid/basic.expect",
      sha256: "bc64dae998ed1998f890f23970d8ed68f16a6339a4b112dd06db97ebcb28f2d4",
      text: other_text_269,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/clone-return-type-mismatch/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/clone-return-type-mismatch/invalid/basic.expect",
      sha256: "ddb2a119751e4e852eb02669be0f080e19670243acabfd2e429c870f34ccf60f",
      text: other_text_270,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/closeable-not-closed/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/closeable-not-closed/invalid/basic.expect",
      sha256: "565b6e4e29d6868e472467697e4d5efb4279a84fc6072de66e64ae6a7fe48aed",
      text: other_text_271,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/collection-size-nonnegative/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/collection-size-nonnegative/invalid/basic.expect",
      sha256: "8e6dd18889feedd6354799cdfe39d79e26a04374b5be487e16754f06486c65ea",
      text: other_text_272,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/control-statement-braces/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/control-statement-braces/invalid/basic.expect",
      sha256: "ac2de7eae7fb44768eaffe6fecfc34967ca1fee6158d7dbd504edbb4f5fbf495",
      text: other_text_273,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/covariant-equals/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/covariant-equals/invalid/basic.expect",
      sha256: "f4153c1e966b7370dda2c399e368a9afb3225b33eb6787fd33512bf8f3fa354d",
      text: other_text_274,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/empty-while-body/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/empty-while-body/invalid/basic.expect",
      sha256: "a751a993495fa85da8e4dadc3c5512152f4ff645a4be9d8520863fca39e6c49d",
      text: other_text_275,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-branching-in-loop-body/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/no-branching-in-loop-body/invalid/basic.expect",
      sha256: "e65c6466533cd509db30375502fcef3cf4a71fb7fa2bfeb8959522bb5aa1d5c5",
      text: other_text_276,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-clone-without-cloneable/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/no-clone-without-cloneable/invalid/basic.expect",
      sha256: "96b08b96174c375aaed355158aec5b66c2e5c371d65153358345dbb4f40069d1",
      text: other_text_277,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-constant-condition/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/no-constant-condition/invalid/basic.expect",
      sha256: "f7955fac8b46df9ebcdca540e1a845336da1ff14d292a36f693bbe449f6fd7f4",
      text: other_text_278,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-finalize/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/no-finalize/invalid/basic.expect",
      sha256: "6e163c19833ac0e5a7b0794e6f127e3d7b71923e83d8cf07690dbcdcf3d8aed8",
      text: other_text_279,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-native-method/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/no-native-method/invalid/basic.expect",
      sha256: "80166e2453f623c75a0d1da51580240f6c20e973d26305c60fe4eeec5dd0e1b1",
      text: other_text_280,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-return-null/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/no-return-null/invalid/basic.expect",
      sha256: "54ece2b8320a810719640fd10da3c8b1ea68578e985b17ebcb134bef8a08eb14",
      text: other_text_281,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-self-compare/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/no-self-compare/invalid/basic.expect",
      sha256: "d9b03abc346f38b430c26080c83c6ff4b50039218fdb3013b96e84c5b50cad23",
      text: other_text_282,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-star-import/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/no-star-import/invalid/basic.expect",
      sha256: "2e7f98a4623dc4af3f1e085a457018771d23c25662f806e9626db32c5043358a",
      text: other_text_283,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-string-regex-methods/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/no-string-regex-methods/invalid/basic.expect",
      sha256: "46e6d452ef62322ee73a3e66996897e60dbac93463bf2b7550eaf3e34ed8c847",
      text: other_text_284,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-system-out/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/no-system-out/invalid/basic.expect",
      sha256: "c4bdea7ba7b29c887f335797425753b74b22aba90ac9a93f2279288d6dbb8597",
      text: other_text_285,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-transactional-annotation/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/no-transactional-annotation/invalid/basic.expect",
      sha256: "a5baca69a92c35b23857cfc98c0cbfc91bd4bc90aabd189f33238a988160e635",
      text: other_text_286,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/proper-clone-implementation/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/proper-clone-implementation/invalid/basic.expect",
      sha256: "3ebdcf90558527deab123c7b088c224764a6b138b83a4ee697aa3e96fd12c4ed",
      text: other_text_287,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/random-mod/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/random-mod/invalid/basic.expect",
      sha256: "474128fbfbf1cb51dd7f3159e58b04abcd31635da21c2c044c8db720edc63f2c",
      text: other_text_288,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/replace-hashtable/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/replace-hashtable/invalid/basic.expect",
      sha256: "7832594489c39de632f446aea9c8dd338e52163ac150fce22e584bee14b1eb37",
      text: other_text_289,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/replace-vector/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/replace-vector/invalid/basic.expect",
      sha256: "c774263608797f80eaa5039a60cdd05d4efee3420c214575564bd517d095aec7",
      text: other_text_290,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/self-comparison/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/self-comparison/invalid/basic.expect",
      sha256: "1ca31e29aacc19cd393835eea5c0903dfac8a2de3bbb33f4284dbc55316a3364",
      text: other_text_291,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/self-equals/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/self-equals/invalid/basic.expect",
      sha256: "48047b77cad27189ef8aba73ba34023c830864ed4380da076113fd9281e127a0",
      text: other_text_292,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/string-instantiation/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/string-instantiation/invalid/basic.expect",
      sha256: "24d06652db94898ab40b1643f5f4f8d76fa039f18cdce622225221b8739952c2",
      text: other_text_293,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/string-literal-equality/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/string-literal-equality/invalid/basic.expect",
      sha256: "a9cf187b9badecda06f7367f4fc428fdfff18c5e7dbf20354eac262e01a38039",
      text: other_text_294,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/use-collection-isempty/invalid/basic.expect",
      rel_path: "test/lint/suites/quality/use-collection-isempty/invalid/basic.expect",
      sha256: "662933245306140a2152518ecc8da2418447fb3a2ec4b8dc33ad51c719493342",
      text: other_text_295,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-class-forname/invalid/basic.expect",
      rel_path: "test/lint/suites/security/no-class-forname/invalid/basic.expect",
      sha256: "4d632debe5f8c67df5a687f69351c8e839787484cf18e6feb325290a5f253f07",
      text: other_text_296,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-des-encryption/invalid/basic.expect",
      rel_path: "test/lint/suites/security/no-des-encryption/invalid/basic.expect",
      sha256: "e081f03c261a11d7d8b2a54d7985ca3596c53acbf81fb2058d222bcd9ed89ed1",
      text: other_text_297,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-hardcoded-crypto/invalid/basic.expect",
      rel_path: "test/lint/suites/security/no-hardcoded-crypto/invalid/basic.expect",
      sha256: "2d49a6ae7576c03e176afbcfde6759c33a3eeff307e64c48551efb5e8c17d0f2",
      text: other_text_298,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-hardcoded-iv/invalid/basic.expect",
      rel_path: "test/lint/suites/security/no-hardcoded-iv/invalid/basic.expect",
      sha256: "496c88c8fdcdb6bc199cb40fd5d6f6c1802fc710b3ec00f7a32ab5508a5867f7",
      text: other_text_299,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-md5-digest/invalid/basic.expect",
      rel_path: "test/lint/suites/security/no-md5-digest/invalid/basic.expect",
      sha256: "caf7fa29b4f62ccc4c7f4fd257117274dc9458889e93f8da423515515fc4c90a",
      text: other_text_300,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-runtime-exec/invalid/basic.expect",
      rel_path: "test/lint/suites/security/no-runtime-exec/invalid/basic.expect",
      sha256: "6577c8e9ea659eabeebce52f59eec48d8fb1070787be5fb96454533cf1727f93",
      text: other_text_301,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-sensitive-literal/invalid/basic.expect",
      rel_path: "test/lint/suites/security/no-sensitive-literal/invalid/basic.expect",
      sha256: "f94234a5acba14d62cfa01bfd582f53c916e91525101a3b13548c56c208bd590",
      text: other_text_302,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/annotation-suppressed.expect",
      rel_path: "test/lint/suites/suppression/no-suppress-demo/invalid/annotation-suppressed.expect",
      sha256: "0134f986af1791c30203d213713d01969c23a367d2ab28fee3a9b4a3cca15019",
      text: other_text_303,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/comment-suppressed.expect",
      rel_path: "test/lint/suites/suppression/no-suppress-demo/invalid/comment-suppressed.expect",
      sha256: "69229c666abe8789afdc595e1187d4eba34cd2ddc5a19029cd518941212d0dac",
      text: other_text_304,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/unpaired-disable.expect",
      rel_path: "test/lint/suites/suppression/no-suppress-demo/invalid/unpaired-disable.expect",
      sha256: "7f70f55a472740376b72448f75f6c54fb18df1875e4be82afbb8579987e95199",
      text: other_text_305,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/unused-directive.expect",
      rel_path: "test/lint/suites/suppression/no-suppress-demo/invalid/unused-directive.expect",
      sha256: "1da682ae59d8bdb267bec915a10f8ebcf508704963d4f95b4ca776f9a9a2c145",
      text: other_text_306,
    },
    {
      path: "nop-tools/nop-refactor/nop-refactor-graphql/src/main/resources/_vfs/nop/refactor/_module",
      rel_path: "nop/refactor/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_307,
    },
    {
      path: "nop-tools/nop-treesitter/src/main/resources/_vfs/nop/treesitter/_module",
      rel_path: "nop/treesitter/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_308,
    },
    {
      path: "nop-utils/nop-shell/src/main/resources/_vfs/nop/autoconfig/nop-shell.beans",
      rel_path: "nop/autoconfig/nop-shell.beans",
      sha256: "673e586040052d5562fd8c794185c19d38bebbba60bc53c0b52ef2a7fdd6a404",
      text: other_text_309,
    },
    {
      path: "nop-wf/nop-wf-ai/src/main/resources/_vfs/nop/wf/_module",
      rel_path: "nop/wf/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_310,
    },
    {
      path: "nop-wf/nop-wf-dao/src/main/resources/_vfs/nop/wf/_module",
      rel_path: "nop/wf/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_311,
    },
    {
      path: "nop-wf/nop-wf-meta/src/main/resources/_vfs/nop/wf/_module",
      rel_path: "nop/wf/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_312,
    },
    {
      path: "nop-wf/nop-wf-scheduler/src/main/resources/_vfs/nop/wf/_module",
      rel_path: "nop/wf/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_313,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/_module",
      rel_path: "nop/wf/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_314,
    },
    {
      path: "nop-wf/nop-wf-service/src/test/resources/_vfs/nop/test/_module",
      rel_path: "nop/test/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_315,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/_module",
      rel_path: "nop/wf/_module",
      sha256: "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855",
      text: other_text_316,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfDefinition/ofd-models.lib.xcss",
      rel_path: "nop/wf/pages/NopWfDefinition/ofd-models.lib.xcss",
      sha256: "9573bbf16dce24ef489659cfb6cb8628315294bb84e9f2bee79ace299ad349ee",
      text: other_text_317,
    },
  ]
}

///|
/// `asset-other` family 全量 src 二进制项登记向量表（pin 顺序）。
pub fn other_binary_corpus_items() -> Array[OtherBinaryCorpusItem] {
  [
    {
      path: "nop-report/nop-report-docx/src/test/resources/_vfs/test/test-word-report.docx",
      rel_path: "test/test-word-report.docx",
      sha256: "a82aa9cae8e82706542d7f1f59ce0dedb07281fd4b9fecce60829dd278e62270",
      byte_len: 24466,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-pdf/src/test/resources/_vfs/fonts/default.ttf",
      rel_path: "fonts/default.ttf",
      sha256: "1e5b4376b01f79380de1a03c817b37c6bfde3ddafa7f38e06fd8b602aa44d149",
      byte_len: 13909428,
      magic4: "00010000",
    },
    {
      path: "nop-wf/nop-wf-service/src/test/resources/_vfs/nop/wf/beeflow/payment-application/diagram.png",
      rel_path: "nop/wf/beeflow/payment-application/diagram.png",
      sha256: "0a7963017ea96a1925b319fd30eea007a72babfd7eff9fbcf6da36b3ea0d1a38",
      byte_len: 23921,
      magic4: "89504e47",
    },
    {
      path: "nop-wf/nop-wf-service/src/test/resources/_vfs/nop/wf/beeflow/salary-adjustment/diagram.png",
      rel_path: "nop/wf/beeflow/salary-adjustment/diagram.png",
      sha256: "6b1fd6569567bf9777b54b8f2861d47af2e1bd8d8322a68a59c30c863c361f52",
      byte_len: 54416,
      magic4: "89504e47",
    },
  ]
}

///|
/// inventory `asset-other` family 全量 item 数（total = src + build）。
pub const EXPECTED_OTHER_COUNT : Int32 = 633

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_OTHER_SRC_COUNT : Int32 = 322

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_OTHER_BUILD_COUNT : Int32 = 311
