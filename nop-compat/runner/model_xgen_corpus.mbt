/// inventory `xgen` family 全量语料（282 items = src 142 +
/// 构建副本 140（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-xml-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；逐 item 从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_xml_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// MoonBit 测试面无文件系统：live-load 由生成器读取并 verbatim 嵌入
/// （本工具链无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct XgenCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 xgen_text_0
let xgen_text_0 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<project xmlns=\"http://maven.apache.org/POM/4.0.0\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "         xsi:schemaLocation=\"http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd\">\n" +
  "\n" +
  "    <parent>\n" +
  "        <artifactId>nop-entropy</artifactId>\n" +
  "        <groupId>io.github.entropy-cloud</groupId>\n" +
  "        <version>2.0.0-SNAPSHOT</version>\n" +
  "    </parent>\n" +
  "\n" +
  "    <modelVersion>4.0.0</modelVersion>\n" +
  "\n" +
  "    <groupId>\u{24}{mavenGroupId}</groupId>\n" +
  "\n" +
  "    <artifactId>\u{24}{appName}</artifactId>\n" +
  "\n" +
  "    <version>2.0.0-SNAPSHOT</version>\n" +
  "\n" +
  "    <packaging>pom</packaging>\n" +
  "\n" +
  "    <modules>\n" +
  "        <module>\u{24}{appName}-codegen</module>\n" +
  "    </modules>\n" +
  "</project>"

///|
///文本常量 xgen_text_1
let xgen_text_1 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<project xmlns=\"http://maven.apache.org/POM/4.0.0\"\n" +
  "         xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "         xsi:schemaLocation=\"http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd\">\n" +
  "    <parent>\n" +
  "        <artifactId>\u{24}{appName}</artifactId>\n" +
  "        <groupId>\u{24}{mavenGroupId}</groupId>\n" +
  "        <version>1.0.0-SNAPSHOT</version>\n" +
  "    </parent>\n" +
  "\n" +
  "    <modelVersion>4.0.0</modelVersion>\n" +
  "\n" +
  "    <artifactId>\u{24}{appName}-codegen</artifactId>\n" +
  "\n" +
  "\n" +
  "    <packaging>jar</packaging>\n" +
  "\n" +
  "    <dependencies>\n" +
  "        <!-- 解析orm.xlsx模型文件需要依赖 -->\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-ooxml-xlsx</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-orm</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <!-- 解析api.xlsx模型文件需要依赖 -->\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-graphql-core</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-xlang-debugger</artifactId>\n" +
  "        </dependency>\n" +
  "    </dependencies>\n" +
  "\n" +
  "    <build>\n" +
  "        <plugins>\n" +
  "            <plugin>\n" +
  "                <groupId>org.codehaus.mojo</groupId>\n" +
  "                <artifactId>exec-maven-plugin</artifactId>\n" +
  "            </plugin>\n" +
  "        </plugins>\n" +
  "    </build>\n" +
  "\n" +
  "</project>"

///|
///文本常量 xgen_text_2
let xgen_text_2 : String = "<c:script xpl:ignoreTag=\"true\"><![CDATA[\n" +
  "// 根据ORM模型生成dao/entity/xbiz\n" +
  "codeGenerator.withTargetDir(\"../\").renderModel('../../model/\u{24}{moduleName}.orm.xml','/nop/templates/orm', '/',\u{24}scope);\n" +
  "codeGenerator.withTargetDir(\"../\u{24}{appName}-dao/src/main/java\").renderModel('../../\u{24}{appName}-dao/src/main/resources/_vfs/\u{24}{moduleId}/orm/app.orm.xml',\n" +
  "    '/nop/templates/orm-entity','/',\u{24}scope);\n" +
  "]]></c:script>\n" +
  ""

///|
///文本常量 xgen_text_3
let xgen_text_3 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!-- __XGEN_TPL_FORCE_OVERRIDE__ 如果文件已存在，则强制合并更新 -->\n" +
  "<gen:MergeXml resource=\"\u{24}{targetResource}\" xpl:lib=\"/nop/codegen/xlib/gen.xlib\" xmlns:gen=\"gen\">\n" +
  "    <update>\n" +
  "        <!-- 如果pom文件已经存在，则只是追加module定义 -->\n" +
  "        <project>\n" +
  "            <modules>\n" +
  "                <module xml:multiple=\"true\">\u{24}{appName}-codegen</module>\n" +
  "                <module xml:multiple=\"true\">\u{24}{appName}-api</module>\n" +
  "                <module xml:multiple=\"true\">\u{24}{appName}-dao</module>\n" +
  "                <module xml:multiple=\"true\">\u{24}{appName}-meta</module>\n" +
  "                <module xml:multiple=\"true\">\u{24}{appName}-service</module>\n" +
  "                <module xml:multiple=\"true\">\u{24}{appName}-web</module>\n" +
  "            </modules>\n" +
  "        </project>\n" +
  "    </update>\n" +
  "    <create>\n" +
  "        <project xmlns=\"http://maven.apache.org/POM/4.0.0\"\n" +
  "                 xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "                 xsi:schemaLocation=\"http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd\">\n" +
  "\n" +
  "            <parent>\n" +
  "                <artifactId>nop-entropy</artifactId>\n" +
  "                <groupId>io.github.entropy-cloud</groupId>\n" +
  "                <version>\u{24}{ormModel['ext:platformVersion'] || '2.0.0-SNAPSHOT'}</version>\n" +
  "            </parent>\n" +
  "\n" +
  "            <modelVersion>4.0.0</modelVersion>\n" +
  "\n" +
  "            <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "            <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}</artifactId>\n" +
  "            <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "\n" +
  "            <packaging>pom</packaging>\n" +
  "\n" +
  "            <modules>\n" +
  "                <module>\u{24}{appName}-codegen</module>\n" +
  "                <module>\u{24}{appName}-api</module>\n" +
  "                <module>\u{24}{appName}-dao</module>\n" +
  "                <module>\u{24}{appName}-meta</module>\n" +
  "                <module>\u{24}{appName}-service</module>\n" +
  "                <module>\u{24}{appName}-web</module>\n" +
  "            </modules>\n" +
  "\n" +
  "        </project>\n" +
  "    </create>\n" +
  "</gen:MergeXml>"

///|
///文本常量 xgen_text_4
let xgen_text_4 : String = "<meta x:schema=\"/nop/schema/xmeta.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:dump=\"true\">\n" +
  "  <entityName>\u{24}{entityModel.name}</entityName>\n" +
  "\n" +
  "  <primaryKey>\u{24}{_.join(entityModel.pkColumnNames,',')}</primaryKey>\n" +
  "  <c:script>const dispCol = entityModel.getColumnByTag('disp')</c:script>\n" +
  "  <displayProp xpl:if=\"dispCol\">\u{24}{dispCol.name}</displayProp>\n" +
  "\n" +
  "  <c:print>\n" +
  "    <x:gen-extends111>\n" +
  "      <meta-reload:DefaultMetaGenExtends xpl:lib=\"/nop/core/xlib/meta-reload.xlib\"/>\n" +
  "    </x:gen-extends111>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "      <meta-reload:DefaultMetaPostExtends xpl:lib=\"/nop/core/xlib/meta-reload.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "  </c:print>\n" +
  "\n" +
  "  <c:import from=\"/nop/codegen/xlib/meta-gen.xlib\"/>\n" +
  "\n" +
  "  <props>\n" +
  "    <c:for var=\"col\" items=\"\u{24}{entityModel.columns}\">\n" +
  "      <prop name=\"\u{24}{col.name}___11111\" displayName=\"\u{24}{col.displayName}\" propId=\"\u{24}{col.propId}\"/>\n" +
  "    </c:for>\n" +
  "  </props>\n" +
  "  <meta-gen:GenMetaExt entityModel=\"\u{24}{entityModel}\" xpl:lib=\"/nop/codegen/xlib/meta-gen.xlib\"/>\n" +
  "</meta>\n" +
  ""

///|
///文本常量 xgen_text_5
let xgen_text_5 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "package \u{24}{parser.packageName};\n" +
  "\n" +
  "import \u{24}{parser.antlrPackage}.\u{24}{parser.name}\u{24}{parser.parserGrammar?'Parser':''}BaseVisitor;\n" +
  "import \u{24}{parser.antlrPackage}.\u{24}{parser.name}Parser.*;\n" +
  "import io.nop.api.core.exceptions.NopException;  //NOPMD - suppressed UnusedImports - Auto Gen Code\n" +
  "import io.nop.api.core.util.SourceLocation; //NOPMD - suppressed UnusedImports - Auto Gen Code\n" +
  "import io.nop.commons.util.CollectionHelper;//NOPMD - suppressed UnusedImports - Auto Gen Code\n" +
  "import io.nop.commons.util.StringHelper;//NOPMD - suppressed UnusedImports - Auto Gen Code\n" +
  "import org.antlr.v4.runtime.tree.ParseTree;\n" +
  "import io.nop.antlr4.common.ParseTreeHelper;\n" +
  "import java.util.List;\n" +
  "import java.util.ArrayList;\n" +
  "import java.util.Collections;\n" +
  "\n" +
  "import \u{24}{ast.packageName}.\u{24}{ast.name}Node;\n" +
  "\n" +
  "<c:for var=\"_import\" items=\"\u{24}{grammar.astImports}\">\n" +
  "import \u{24}{_import};\n" +
  "</c:for>\n" +
  "\n" +
  "// tell cpd to start ignoring code - CPD-OFF\n" +
  "@SuppressWarnings({\"PMD.UnnecessaryFullyQualifiedName\",\"java:S116\"})\n" +
  "public abstract class _\u{24}{parser.name}ASTBuildVisitor extends \u{24}{parser.name}\u{24}{parser.parserGrammar?'Parser':''}BaseVisitor&lt;\u{24}{ast.name}Node>{\n" +
  "<c:for var=\"rule\" items=\"\u{24}{grammar.rules}\">\n" +
  "  <c:script>\n" +
  "    if(rule.notInAst())\n" +
  "        continue;\n" +
  "  </c:script>\n" +
  "\n" +
  "  <c:choose>\n" +
  "  <!-- 解析得到AST节点列表 -->\n" +
  "      <when test=\"\u{24}{rule.list}\">\n" +
  "public \u{24}{rule.parseFuncDecl}{\n" +
  "    \u{24}{rule.returnType} list = new ArrayList&lt;>();\n" +
  "    List&lt;\u{24}{rule.element.contextName}> elms = ctx.\u{24}{rule.element.ruleName}();\n" +
  "    if(elms != null){\n" +
  "      for(\u{24}{rule.element.contextName} elm: elms){\n" +
  "         list.add(\u{24}{rule.element.parseFuncName}(elm));\n" +
  "      }\n" +
  "    }\n" +
  "    return list;\n" +
  "}\n" +
  "      </when>\n" +
  "\n" +
  "<!-- 单个终止符号解析得到单个AST节点 -->\n" +
  "      <when test=\"\u{24}{rule.astProp}\">\n" +
  "public \u{24}{rule.parseFuncDecl}{\n" +
  "    \u{24}{rule.returnType} ret = new \u{24}{rule.returnType}();\n" +
  "    ret.setLocation(ParseTreeHelper.loc(ctx));\n" +
  "    ret.\u{24}{rule.astProp.\u{24}methodSet()}(\u{24}{rule.astPropParseFuncName}(ParseTreeHelper.terminalNode(ctx)));\n" +
  "    ret.normalize();\n" +
  "    ret.validate();\n" +
  "    return ret;\n" +
  "}\n" +
  "      </when>\n" +
  "\n" +
  "      <when test=\"\u{24}{rule.innerRule}\">\n" +
  "        public \u{24}{rule.parseFuncDecl}{\n" +
  "           \u{24}{rule.innerRule.contextName} node = ctx.\u{24}{rule.innerRule.ruleName}();\n" +
  "           return node == null ? null : \u{24}{rule.innerRule.parseFuncName}(node);\n" +
  "        }\n" +
  "      </when>\n" +
  "\n" +
  "            <when test=\"\u{24}{rule.group and rule.astNodeName}\">\n" +
  "      public \u{24}{rule.parseFuncDecl}{\n" +
  "        <c:choose>\n" +
  "          <when test=\"\u{24}{rule.childHasAltLabel}\">\n" +
  "            return (\u{24}{rule.returnType})ctx.accept(this);\n" +
  "          </when>\n" +
  "          <otherwise>\n" +
  "            return (\u{24}{rule.returnType})this.visitChildren(ctx);\n" +
  "          </otherwise>\n" +
  "        </c:choose>\n" +
  "      }\n" +
  "            </when>\n" +
  "\n" +
  "\n" +
  "            <when test=\"\u{24}{rule.astNodeName}\">\n" +
  "      public \u{24}{rule.parseFuncDecl}{\n" +
  "          \u{24}{rule.returnType} ret = new \u{24}{rule.returnType}();\n" +
  "          ret.setLocation(ParseTreeHelper.loc(ctx));\n" +
  "          <c:for var=\"entry\" items=\"\u{24}{rule.astAssigns.entrySet()}\">\n" +
  "             ret.\u{24}{entry.key.\u{24}methodSet()}(\u{24}{entry.value});\n" +
  "          </c:for>\n" +
  "          <c:for var=\"entry\" items=\"\u{24}{rule.properties.entrySet()}\">\n" +
  "            <c:script>\n" +
  "               let propName = entry.getKey();\n" +
  "               let propRule = entry.getValue();\n" +
  "            </c:script>\n" +
  "            if(ctx.\u{24}{propRule.propLabel} != null){\n" +
  "               ret.\u{24}{propName.\u{24}methodSet()}(\u{24}{propRule.single? 'io.nop.commons.util.CollectionHelper.safeSingletonList':''}(\u{24}{propRule.parseFuncName}(ctx.\u{24}{propRule.propLabel})));\n" +
  "            }<c:if test=\"\u{24}{propRule.returnList}\">else{\n" +
  "               ret.\u{24}{propName.\u{24}methodSet()}(Collections.emptyList());\n" +
  "            }\n" +
  "            </c:if>\n" +
  "          </c:for>\n" +
  "            ret.normalize();\n" +
  "            ret.validate();\n" +
  "          return ret;\n" +
  "      }\n" +
  "            </when>\n" +
  "  </c:choose>\n" +
  "\n" +
  "</c:for>\n" +
  "\n" +
  "<c:for var=\"entry\" items=\"\u{24}{grammar.propParseFuncDecls.entrySet()}\">\n" +
  "  /**\n" +
  "   * rules: \u{24}{entry.value.join(',')}\n" +
  "   */\n" +
  "  public abstract \u{24}{entry.key};\n" +
  "</c:for>\n" +
  "}\n" +
  " // resume CPD analysis - CPD-ON\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_6
let xgen_text_6 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "package \u{24}{parser.packageName};\n" +
  "\n" +
  "import org.antlr.v4.runtime.tree.ParseTree;\n" +
  "import static io.nop.antlr4.common.ParseTreeHelper.text;\n" +
  "\n" +
  "@SuppressWarnings({\"PMD.UnnecessaryFullyQualifiedName\"})\n" +
  "public class \u{24}{parser.name}ASTBuildVisitor extends _\u{24}{parser.name}ASTBuildVisitor{\n" +
  "<c:for var=\"entry\" items=\"\u{24}{grammar.propParseFuncDecls.entrySet()}\">\n" +
  "  /**\n" +
  "   * rules: \u{24}{entry.value.join(',')}\n" +
  "   */\n" +
  "  public \u{24}{entry.key}{\n" +
  "      <c:script>\n" +
  "        import io.nop.api.core.convert.ConvertHelper;\n" +
  "        let type = entry.key.\u{24}firstPart(' ');\n" +
  "      </c:script>\n" +
  "      <c:choose>\n" +
  "        <when test=\"\u{24}{type == 'java.lang.String' || type == 'String'}\">\n" +
  "           return text(node);\n" +
  "        </when>\n" +
  "        <otherwise>\n" +
  "           return \u{24}{ ConvertHelper.getDefaultValueForType(type).\u{24}toString()};\n" +
  "        </otherwise>\n" +
  "      </c:choose>\n" +
  "  }\n" +
  "</c:for>\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_7
let xgen_text_7 : String = "<c:unit xpl:outputMode=\"text\">//__XGEN_FORCE_OVERRIDE__\n" +
  "package \u{24}{parser.packageName};\n" +
  "\n" +
  "import io.nop.antlr4.common.ParseTreeResult;\n" +
  "import \u{24}{parser.antlrPackage}.\u{24}{parser.name}Parser;\n" +
  "import io.nop.api.core.util.SourceLocation;\n" +
  "import io.nop.core.resource.IResource;\n" +
  "import io.nop.core.resource.component.parse.ITextResourceParser;\n" +
  "import \u{24}{ast.packageName}.\u{24}{parser.mainRule.\u{24}capitalize()};\n" +
  "\n" +
  "public class \u{24}{parser.name}ASTParser implements ITextResourceParser&lt;\u{24}{parser.mainRule.\u{24}capitalize()}> {\n" +
  "    @Override\n" +
  "    public \u{24}{parser.mainRule.\u{24}capitalize()} parseFromResource(IResource resource, boolean ignoreUnknown) {\n" +
  "        \u{24}{parser.name}ParseTreeParser parser = newParser();\n" +
  "        ParseTreeResult parseTree = parser.parseFromResource(resource, ignoreUnknown);\n" +
  "        if (parseTree == null)\n" +
  "            return null;\n" +
  "        return transform(parseTree);\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public \u{24}{parser.mainRule.\u{24}capitalize()} parseFromText(SourceLocation loc, String text) {\n" +
  "        \u{24}{parser.name}ParseTreeParser parser = newParser();\n" +
  "        ParseTreeResult parseTree = parser.parseFromText(loc, text);\n" +
  "        if (parseTree == null)\n" +
  "            return null;\n" +
  "        return transform(parseTree);\n" +
  "    }\n" +
  "\n" +
  "    protected \u{24}{parser.name}ParseTreeParser newParser() {\n" +
  "        return new \u{24}{parser.name}ParseTreeParser();\n" +
  "    }\n" +
  "\n" +
  "    protected \u{24}{parser.mainRule.\u{24}capitalize()} transform(ParseTreeResult parseTree) {\n" +
  "        \u{24}{parser.mainRule.\u{24}capitalize()} program = new \u{24}{parser.name}ASTBuildVisitor()\n" +
  "            .visit\u{24}{parser.mainRule.\u{24}capitalize()}((\u{24}{parser.name}Parser.\u{24}{parser.mainRule.\u{24}capitalize()}Context) parseTree.getParseTree());\n" +
  "        return program;\n" +
  "    }\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_8
let xgen_text_8 : String = "<c:unit xpl:outputMode=\"text\">//__XGEN_FORCE_OVERRIDE__\n" +
  "package \u{24}{parser.packageName};\n" +
  "\n" +
  "import io.nop.antlr4.common.AbstractParseTreeParser;\n" +
  "import io.nop.antlr4.common.ParseTreeResult;\n" +
  "import org.antlr.v4.runtime.CharStream;\n" +
  "import org.antlr.v4.runtime.CommonTokenStream;\n" +
  "import org.antlr.v4.runtime.TokenStream;\n" +
  "import \u{24}{parser.antlrPackage}.\u{24}{parser.name}Parser;\n" +
  "import \u{24}{parser.antlrPackage}.\u{24}{parser.name}Lexer;\n" +
  "\n" +
  "public class \u{24}{parser.name}ParseTreeParser extends AbstractParseTreeParser {\n" +
  "    static final \u{24}{parser.name}ParseTreeParser _instance = new \u{24}{parser.name}ParseTreeParser();\n" +
  "\n" +
  "    public static final \u{24}{parser.name}ParseTreeParser instance() {\n" +
  "        return _instance;\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    protected ParseTreeResult doParse(CharStream stream) {\n" +
  "        \u{24}{parser.name}Lexer lexer = new \u{24}{parser.name}Lexer(stream);\n" +
  "        config(lexer);\n" +
  "        TokenStream ts = new CommonTokenStream(lexer);\n" +
  "\n" +
  "        \u{24}{parser.name}Parser parser = new \u{24}{parser.name}Parser(ts);\n" +
  "\n" +
  "        return twoPhaseParse(parser, p -> p.\u{24}{parser.mainRule}());\n" +
  "    }\n" +
  "\n" +
  "    static final int[] PRIMARY_EXPECTED_TOKENS = new int[]{\n" +
  "       <c:for var=\"token\" items=\"\u{24}{parser.primaryExpectedTokens}\">\n" +
  "            \u{24}{parser.name}Lexer.\u{24}{token},\n" +
  "       </c:for>\n" +
  "    };\n" +
  "\n" +
  "    @Override\n" +
  "    protected int[] getPrimaryExpectedTokens() {\n" +
  "        return PRIMARY_EXPECTED_TOKENS;\n" +
  "    }\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_9
let xgen_text_9 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<auth x:schema=\"/nop/schema/action-auth.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:i18n-en=\"i18n-en\"\n" +
  "       xmlns:auth-gen=\"auth-gen\" xmlns:xpl=\"xpl\">\n" +
  "    <c:print>\n" +
  "        <x:post-extends>\n" +
  "            <auth-gen:DefaultActionAuthPostExtends xpl:lib=\"/nop/auth/xlib/auth-gen.xlib\"/>\n" +
  "        </x:post-extends>\n" +
  "    </c:print>\n" +
  "    <site id=\"main\">\n" +
  "        <resource id=\"test-api-\u{24}{apiModelName}\" displayName=\"测试\u{24}{apiModelName}\" i18n-en:displayName=\"Test \u{24}{apiModelName}\" icon=\"ion:grid-outline\" resourceType=\"TOPM\"\n" +
  "                  routePath=\"/test-api-\u{24}{apiModelName}\" component=\"layouts/default/index\">\n" +
  "            <children>\n" +
  "                <c:for var=\"serviceModel\" items=\"\u{24}{apiModel.services}\">\n" +
  "                    <resource id=\"\u{24}{serviceModel.name}-main\" displayName=\"\u{24}{serviceModel.displayName}\"\n" +
  "                              i18n-en:displayName=\"\u{24}{serviceModel['i18n-en:displayName']}\"\n" +
  "                              icon=\"ant-design:appstore-twotone\"\n" +
  "                              component=\"AMIS\" resourceType=\"SUBM\"\n" +
  "                              url=\"/\u{24}{moduleId}/pages/\u{24}{serviceModel.name}/main.page.yaml\"/>\n" +
  "                </c:for>\n" +
  "\n" +
  "            </children>\n" +
  "        </resource>\n" +
  "    </site>\n" +
  "</auth>\n" +
  ""

///|
///文本常量 xgen_text_10
let xgen_text_10 : String = "<view x:schema=\"/nop/schema/xui/xview.xdef\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <controlLib>/nop/web/xlib/control.xlib</controlLib>\n" +
  "\n" +
  "    <c:import from=\"/nop/codegen/xlib/web-gen.xlib\"/>\n" +
  "\n" +
  "    <c:print>\n" +
  "        <x:gen-extends>\n" +
  "            <api-web:DefaultGenExtends xpl:lib=\"/nop/web/xlib/api-web.xlib\" />\n" +
  "        </x:gen-extends>\n" +
  "    </c:print>\n" +
  "\n" +
  "    <forms>\n" +
  "        <c:script><![CDATA[\n" +
  "            let formNames = new Set();\n" +
  "            serviceModel.methods.forEach(method=>{\n" +
  "                const messageName = method.requestMessage.\u{24}simpleClassName();\n" +
  "                if(apiModel.messages.getByKey(messageName))\n" +
  "                    formNames.add(messageName)\n" +
  "            });\n" +
  "        ]]></c:script>\n" +
  "        <c:for var=\"formName\" items=\"\u{24}{formNames}\">\n" +
  "            <form id=\"\u{24}{formName}\" editMode=\"edit\">\n" +
  "                <c:script>\n" +
  "                    let message = apiModel.messages.getByKey(formName);\n" +
  "                </c:script>\n" +
  "                <objMeta>/\u{24}{moduleId}/model/\u{24}{serviceModel.name}/\u{24}{message.name}.xmeta</objMeta>\n" +
  "                <layout>\n" +
  "                    <c:for var=\"field\" items=\"\u{24}{message?.fields}\">\n" +
  "                        \u{24}{field.name}\n" +
  "                    </c:for>\n" +
  "                </layout>\n" +
  "\n" +
  "                <cells>\n" +
  "                    <c:for var=\"field\" items=\"\u{24}{message?.fields}\">\n" +
  "                        <cell id=\"\u{24}{field.name}\" label=\"\u{24}{field.displayName}\"/>\n" +
  "                    </c:for>\n" +
  "                </cells>\n" +
  "            </form>\n" +
  "        </c:for>\n" +
  "\n" +
  "    </forms>\n" +
  "\n" +
  "    <pages>\n" +
  "        <c:for var=\"method\" items=\"\u{24}{serviceModel.methods}\">\n" +
  "            <simple name=\"\u{24}{method.name}\" form=\"\u{24}{method.requestMessage.\u{24}simpleClassName()}\">\n" +
  "\n" +
  "                <actions>\n" +
  "                    <action id=\"\u{24}{serviceModel.name}__\u{24}{method.name}-cancel\" label=\"@i18n:common.cancel|取消\" actionType=\"cancel\">\n" +
  "                    </action>\n" +
  "\n" +
  "                    <action id=\"\u{24}{serviceModel.name}__\u{24}{method.name}-submit\" label=\"@i18n:common.submit|提交\" level=\"primary\" actionType=\"ajax\">\n" +
  "                        <api url=\"/r/\u{24}{serviceModel.name}__\u{24}{method.name}\">\n" +
  "                            <adaptor>\n" +
  "                                return {...payload,data:{ __result: JSON.stringify(payload.data || '',null,\"  \") }}\n" +
  "                            </adaptor>\n" +
  "                        </api>\n" +
  "\n" +
  "                        <messages>\n" +
  "                            <success>_</success>\n" +
  "                        </messages>\n" +
  "\n" +
  "                        <feedback page=\"json-result\" />\n" +
  "                    </action>\n" +
  "                </actions>\n" +
  "            </simple>\n" +
  "        </c:for>\n" +
  "\n" +
  "\n" +
  "        <tabs name=\"main\" tabsMode=\"vertical\" mountOnEnter=\"true\" unmountOnExit=\"true\">\n" +
  "            <c:for var=\"method\" items=\"\u{24}{serviceModel.methods}\">\n" +
  "                <tab name=\"\u{24}{method.name}\" page=\"\u{24}{method.name}\"\n" +
  "                     title=\"\u{24}{method.displayName || method.name}\"/>\n" +
  "            </c:for>\n" +
  "        </tabs>\n" +
  "\n" +
  "    </pages>\n" +
  "</view>"

///|
///文本常量 xgen_text_11
let xgen_text_11 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "    <c:out escape=\"none\"><![CDATA[\n" +
  "x:gen-extends: |\n" +
  "    <web:GenPage view=\"\u{24}{serviceModel.name}.view.xml\" page=\"main\" xpl:lib=\"/nop/web/xlib/web.xlib\" />\n" +
  "]]></c:out>\n" +
  "\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_12
let xgen_text_12 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "    <c:out escape=\"none\"><![CDATA[\n" +
  "x:gen-extends: |\n" +
  "    <web:GenPage view=\"\u{24}{serviceModel.name}.view.xml\" page=\"\u{24}{serviceMethod.name}\" xpl:lib=\"/nop/web/xlib/web.xlib\" />\n" +
  "]]></c:out>\n" +
  "\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_13
let xgen_text_13 : String = "<view x:extends=\"_\u{24}{serviceModel.name}.view.xml\" x:schema=\"/nop/schema/xui/xview.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "     <pages>\n" +
  "\n" +
  "        <tabs name=\"main\">\n" +
  "        </tabs>\n" +
  "\n" +
  "    </pages>\n" +
  "</view>"

///|
///文本常量 xgen_text_14
let xgen_text_14 : String = "<c:unit xpl:outputMode=\"text\">//__XGEN_FORCE_OVERRIDE__\n" +
  "    package \u{24}{apiPackageName}.beans._gen;\n" +
  "\n" +
  "    import io.nop.api.core.annotations.meta.PropMeta;\n" +
  "    import java.util.List;\n" +
  "    import java.util.Map;\n" +
  "    import java.util.Set;\n" +
  "\n" +
  "    @SuppressWarnings({\"PMD\",\"java:S116\",\"java:S115\"})\n" +
  "    public class _\u{24}{messageModel.name}{\n" +
  "\n" +
  "    <c:for var=\"field\" items=\"\u{24}{messageModel.fields}\"><![CDATA[\n" +
  "        private \u{24}{field.codegenJavaType} _\u{24}{field.name};\n" +
  "\n" +
  "        /**\n" +
  "         * \u{24}{field.displayName} \u{24}{field.description}\n" +
  "         */\n" +
  "        @PropMeta(propId=\u{24}{field.propId},displayName=\"\u{24}{field.displayName.\u{24}escapeJava()}\")\n" +
  "        public \u{24}{field.codegenJavaType} \u{24}{field.name.\u{24}methodGet()}(){\n" +
  "            return _\u{24}{field.name};\n" +
  "        }\n" +
  "\n" +
  "        /**\n" +
  "         * \u{24}{field.displayName} \u{24}{field.description}\n" +
  "         */\n" +
  "        public void \u{24}{field.name.\u{24}methodSet()}(\u{24}{field.codegenJavaType} value){\n" +
  "            this._\u{24}{field.name} = value;\n" +
  "        }\n" +
  "    ]]></c:for>\n" +
  "    }\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xgen_text_15
let xgen_text_15 : String = "<c:unit xpl:outputMode=\"text\"><![CDATA[package \u{24}{apiPackageName}.beans;\n" +
  "\n" +
  "import io.nop.api.core.annotations.data.DataBean;\n" +
  "import \u{24}{apiPackageName}.beans._gen._\u{24}{messageModel.name};\n" +
  "\n" +
  "@DataBean\n" +
  "public class \u{24}{messageModel.name} extends _\u{24}{messageModel.name}{\n" +
  "    public \u{24}{messageModel.name}(){\n" +
  "    }\n" +
  "}\n" +
  "]]></c:unit>"

///|
///文本常量 xgen_text_16
let xgen_text_16 : String = "<c:unit xpl:outputMode=\"text\">//__XGEN_FORCE_OVERRIDE__\n" +
  "    package \u{24}{apiPackageName};\n" +
  "\n" +
  "    import java.util.concurrent.CompletionStage;\n" +
  "\n" +
  "    import io.nop.api.core.beans.ApiRequest;\n" +
  "    import io.nop.api.core.beans.ApiResponse;\n" +
  "    import io.nop.api.core.util.FutureHelper;\n" +
  "    import io.nop.api.core.util.ICancelToken;\n" +
  "    import io.nop.api.core.annotations.biz.BizModel;\n" +
  "    import io.nop.api.core.annotations.biz.BizMutation;\n" +
  "    import io.nop.api.core.annotations.biz.BizQuery;\n" +
  "    import io.nop.api.core.annotations.biz.RequestBean;\n" +
  "    import static io.nop.api.core.ApiConstants.SYS_PARAM_SELECTION;\n" +
  "\n" +
  "    import jakarta.ws.rs.POST;\n" +
  "    import jakarta.ws.rs.Path;\n" +
  "    import jakarta.ws.rs.Consumes;\n" +
  "    import jakarta.ws.rs.core.MediaType;\n" +
  "    import jakarta.ws.rs.QueryParam;\n" +
  "\n" +
  "    <gen:CollectApiMessageImports xpl:lib=\"/nop/codegen/xlib/gen.xlib\"\n" +
  "                                  serviceModel=\"\u{24}{serviceModel}\" xpl:return=\"types\" />\n" +
  "    <c:for var=\"type\" items=\"\u{24}{types}\">\n" +
  "        import \u{24}{type};\n" +
  "    </c:for>\n" +
  "\n" +
  "    <c:script>\n" +
  "        function normalizeReturnType(type){\n" +
  "           return type == 'void' ? 'Void' : type;\n" +
  "        }\n" +
  "    </c:script>\n" +
  "\n" +
  "    /**\n" +
  "     * \u{24}{serviceModel.displayName} \u{24}{serviceModel.description}\n" +
  "     */\n" +
  "    @BizModel(\"\u{24}{serviceModel.bizObjName}\")\n" +
  "    public interface \u{24}{serviceModel.name}{\n" +
  "\n" +
  "    <c:for var=\"method\" items=\"\u{24}{serviceModel.methods}\"><![CDATA[\n" +
  "\n" +
  "        /**\n" +
  "         * \u{24}{method.displayName} \u{24}{method.description}\n" +
  "         */\n" +
  "        @POST\n" +
  "        @Path(\"/r/\u{24}{serviceModel.bizObjName}__\u{24}{method.name}\")\n" +
  "        @Consumes(MediaType.APPLICATION_JSON)\n" +
  "        @\u{24}{method.mutation?'BizMutation':'BizQuery'}(\"\u{24}{method.name}\")\n" +
  "        CompletionStage<ApiResponse<\u{24}{normalizeReturnType(method.simpleResponseMessage)}>> \u{24}{method.name}Async(\u{24}{method.voidRequest ? '': '@RequestBean '+method.simpleRequestMessage + ' request,'}\n" +
  "            @QueryParam(SYS_PARAM_SELECTION) String selection);\n" +
  "\n" +
  "\n" +
  "        /**\n" +
  "         * \u{24}{method.displayName} \u{24}{method.description}\n" +
  "         */\n" +
  "        @POST\n" +
  "        @Path(\"/r/\u{24}{serviceModel.bizObjName}__\u{24}{method.name}\")\n" +
  "        @Consumes(MediaType.APPLICATION_JSON)\n" +
  "        @\u{24}{method.mutation?'BizMutation':'BizQuery'}(\"\u{24}{method.name}\")\n" +
  "        ApiResponse<\u{24}{normalizeReturnType(method.simpleResponseMessage)}> \u{24}{method.name}(\u{24}{method.voidRequest ? '': '@RequestBean '+method.simpleRequestMessage + ' request,'}\n" +
  "             @QueryParam(SYS_PARAM_SELECTION) String selection);\n" +
  "\n" +
  "    ]]></c:for>\n" +
  "\n" +
  "    <c:for var=\"method\" items=\"\u{24}{serviceModel.methods}\"><![CDATA[\n" +
  "        /**\n" +
  "         * \u{24}{method.displayName} \u{24}{method.description}\n" +
  "         */\n" +
  "        @POST\n" +
  "        @Path(\"/r/\u{24}{serviceModel.bizObjName}__\u{24}{method.name}\")\n" +
  "        @Consumes(MediaType.APPLICATION_JSON)\n" +
  "        @\u{24}{method.mutation?'BizMutation':'BizQuery'}(\"\u{24}{method.name}\")\n" +
  "        CompletionStage<ApiResponse<\u{24}{normalizeReturnType(method.simpleResponseMessage)}>> api_\u{24}{method.name}Async(ApiRequest<\u{24}{method.simpleRequestMessage}> request,\n" +
  "            ICancelToken cancelToken);\n" +
  "\n" +
  "        /**\n" +
  "         * \u{24}{method.displayName} \u{24}{method.description}\n" +
  "         */\n" +
  "        @POST\n" +
  "        @Path(\"/r/\u{24}{serviceModel.bizObjName}__\u{24}{method.name}\")\n" +
  "        @Consumes(MediaType.APPLICATION_JSON)\n" +
  "        @\u{24}{method.mutation?'BizMutation':'BizQuery'}(\"\u{24}{method.name}\")\n" +
  "        ApiResponse<\u{24}{normalizeReturnType(method.simpleResponseMessage)}> api_\u{24}{method.name}(ApiRequest<\u{24}{method.simpleRequestMessage}> request,\n" +
  "            ICancelToken cancelToken);\n" +
  "]]></c:for>\n" +
  "    }\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_17
let xgen_text_17 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<c:unit xpl:outputMode=\"text\"><c:out escape=\"none\"><![CDATA[<!--__XGEN_FORCE_OVERRIDE__-->\n" +
  "]]></c:out>\n" +
  "    <c:import from=\"/nop/codegen/xlib/gen.xlib\"/>\n" +
  "\n" +
  "    <gen:DslModelToXNode model=\"\u{24}{apiModel}\" defaultXdefPath=\"/nop/schema/api.xdef\" xpl:return=\"modelNode\"/>\n" +
  "    <c:script><![CDATA[\n" +
  "modelNode.removeAttr('ext:extends');\n" +
  "modelNode.setAttr('xmlns:i18n-en','i18n-en');\n" +
  "modelNode.setAttr('xmlns:ref-i18n-en','ref-i18n-en');\n" +
  "modelNode.setAttr('xmlns:ext','ext');\n" +
  "modelNode.setAttr('xmlns:xpl','xpl');\n" +
  "modelNode.setAttr('xmlns:ui','ui');\n" +
  "]]></c:script>\u{24}{modelNode.outerXml(false,false)}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_18
let xgen_text_18 : String = "<meta x:schema=\"/nop/schema/xmeta.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:i18n-en=\"i18n-en\"\n" +
  "      displayName=\"\u{24}{messageModel.displayName}\" i18n-en:displayName=\"\u{24}{messageModel['i18n-en:displayName']}\"\n" +
  "      ext:model=\"api\" tagSet=\"\u{24}{_.join(messageModel.tagSet,',')}\">\n" +
  "\n" +
  "    <props>\n" +
  "        <c:for var=\"field\" items=\"\u{24}{messageModel.fields}\">\n" +
  "            <prop name=\"\u{24}{field.name}\" displayName=\"\u{24}{field.displayName}\"\n" +
  "                  i18n-en:displayName=\"\u{24}{field['i18n-en:displayName']}\"\n" +
  "                  mandatory=\"\u{24}{field.mandatory?true:null}\" ui:show=\"\u{24}{field['ui:show']}\">\n" +
  "                <schema type=\"\u{24}{field.codegenJavaType}\" domain=\"\u{24}{field.schema.domain}\"\n" +
  "                        precision=\"\u{24}{field.schema.precision}\"\n" +
  "                        scale=\"\u{24}{field.schema.scale}\" dict=\"\u{24}{field.schema.dict}\"/>\n" +
  "            </prop>\n" +
  "        </c:for>\n" +
  "    </props>\n" +
  "\n" +
  "</meta>\n" +
  ""

///|
///文本常量 xgen_text_19
let xgen_text_19 : String = "<meta x:schema=\"/nop/schema/xmeta.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      x:extends=\"_\u{24}{messageModel.name}.xmeta\">\n" +
  "    <props/>\n" +
  "</meta>"

///|
///文本常量 xgen_text_20
let xgen_text_20 : String = "<c:unit xpl:outputMode=\"text\">package \u{24}{servicePackageName}.impl;\n" +
  "\n" +
  "    import java.util.concurrent.CompletionStage;\n" +
  "    import io.nop.core.context.IServiceContext;\n" +
  "    import io.nop.api.core.util.FutureHelper;\n" +
  "    import io.nop.api.core.beans.FieldSelectionBean;\n" +
  "    import io.nop.api.core.annotations.biz.BizModel;\n" +
  "    import io.nop.api.core.annotations.biz.BizQuery;\n" +
  "    import io.nop.api.core.annotations.biz.BizMutation;\n" +
  "    import io.nop.api.core.annotations.biz.RequestBean;\n" +
  "    import \u{24}{servicePackageName}.\u{24}{serviceModel.name}Spi;\n" +
  "\n" +
  "    <gen:CollectApiMessageImports xpl:lib=\"/nop/codegen/xlib/gen.xlib\"\n" +
  "                                  serviceModel=\"\u{24}{serviceModel}\" xpl:return=\"types\" />\n" +
  "    <c:for var=\"type\" items=\"\u{24}{types}\">\n" +
  "        import \u{24}{type};\n" +
  "    </c:for>\n" +
  "\n" +
  "    @BizModel(\"\u{24}{serviceModel.bizObjName}\")\n" +
  "    public class \u{24}{serviceModel.name}Impl implements \u{24}{serviceModel.name}Spi{\n" +
  "\n" +
  "    <c:for var=\"method\" items=\"\u{24}{serviceModel.methods}\">\n" +
  "        <c:choose>\n" +
  "            <when test=\"\u{24}{method.tagSet?.contains('sync')}\"><![CDATA[\n" +
  "     @\u{24}{method.mutation?'BizMutation':'BizQuery'}\n" +
  "     @Override\n" +
  "     public \u{24}{method.simpleResponseMessage} \u{24}{method.name}(\u{24}{method.voidRequest ? '': '@RequestBean '+method.simpleRequestMessage + ' request,'}\n" +
  "          FieldSelectionBean selection, IServiceContext ctx){\n" +
  "        \u{24}{method.simpleResponseMessage != 'void' ? 'return null;': ''}\n" +
  "     }\n" +
  "            ]]></when>\n" +
  "            <otherwise><![CDATA[\n" +
  "     @\u{24}{method.mutation?'BizMutation':'BizQuery'}\n" +
  "     @Override\n" +
  "     public CompletionStage<\u{24}{method.simpleResponseMessage == 'void' ? 'Void' : method.simpleResponseMessage}> \u{24}{method.name}Async(\n" +
  "         \u{24}{method.voidRequest ? '': '@RequestBean '+method.simpleRequestMessage + ' request,'} FieldSelectionBean selection, IServiceContext ctx){\n" +
  "        return FutureHelper.success(null);\n" +
  "     }\n" +
  "            ]]></otherwise>\n" +
  "        </c:choose>\n" +
  "    </c:for>\n" +
  "    }\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_21
let xgen_text_21 : String = "<c:unit xpl:outputMode=\"text\">//__XGEN_FORCE_OVERRIDE__\n" +
  "    package \u{24}{servicePackageName};\n" +
  "\n" +
  "    import java.util.concurrent.CompletionStage;\n" +
  "    import io.nop.core.context.IServiceContext;\n" +
  "    import io.nop.api.core.beans.FieldSelectionBean;\n" +
  "\n" +
  "    <gen:CollectApiMessageImports xpl:lib=\"/nop/codegen/xlib/gen.xlib\"\n" +
  "                                  serviceModel=\"\u{24}{serviceModel}\" xpl:return=\"types\" />\n" +
  "    <c:for var=\"type\" items=\"\u{24}{types}\">\n" +
  "        import \u{24}{type};\n" +
  "    </c:for>\n" +
  "\n" +
  "    <c:script>\n" +
  "        function normalizeReturnType(type){\n" +
  "        return type == 'void' ? 'Void' : type;\n" +
  "        }\n" +
  "    </c:script>\n" +
  "\n" +
  "    /**\n" +
  "     * \u{24}{serviceModel.displayName} \u{24}{serviceModel.description}\n" +
  "     */\n" +
  "    @SuppressWarnings({\"PMD\"})\n" +
  "    public interface \u{24}{serviceModel.name}Spi{\n" +
  "\n" +
  "    <c:for var=\"method\" items=\"\u{24}{serviceModel.methods}\">\n" +
  "        <c:choose>\n" +
  "            <when test=\"\u{24}{method.tagSet?.contains('sync')}\"><![CDATA[\n" +
  "     /**\n" +
  "      * \u{24}{method.displayName} \u{24}{method.description}\n" +
  "      */\n" +
  "     \u{24}{method.simpleResponseMessage} \u{24}{method.name}(\u{24}{method.voidRequest ? '': method.simpleRequestMessage + ' request,'}\n" +
  "            FieldSelectionBean selection, IServiceContext ctx);\n" +
  "            ]]></when>\n" +
  "            <otherwise><![CDATA[\n" +
  "     /**\n" +
  "      * \u{24}{method.displayName} \u{24}{method.description}\n" +
  "      */\n" +
  "     CompletionStage<\u{24}{normalizeReturnType(method.simpleResponseMessage)}> \u{24}{method.name}Async(\u{24}{method.voidRequest ? '': method.simpleRequestMessage + ' request,'}\n" +
  "            FieldSelectionBean selection, IServiceContext ctx);\n" +
  "            ]]></otherwise>\n" +
  "        </c:choose>\n" +
  "    </c:for>\n" +
  "    }\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_22
let xgen_text_22 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <c:for var=\"serviceModel\" items=\"\u{24}{apiModel.services}\">\n" +
  "        <bean id=\"\u{24}{servicePackageName}.\u{24}{serviceModel.name}Spi\" ioc:default=\"true\"\n" +
  "              class=\"\u{24}{servicePackageName}.impl.\u{24}{serviceModel.name}Impl\"/>\n" +
  "    </c:for>\n" +
  "\n" +
  "</beans>"

///|
///文本常量 xgen_text_23
let xgen_text_23 : String = "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\">\n" +
  "\n" +
  "    <c:print>\n" +
  "        <x:config>\n" +
  "            <c:import from=\"/nop/core/xlib/biz.xlib\" />\n" +
  "            <c:import from=\"/nop/core/xlib/filter.xlib\" />\n" +
  "            <c:import from=\"/nop/biz/xlib/bo.xlib\" />\n" +
  "        </x:config>\n" +
  "    </c:print>\n" +
  "\n" +
  "\n" +
  "    <actions>\n" +
  "        <c:for var=\"method\" items=\"\u{24}{serviceModel.methods}\">\n" +
  "            <c:unit xpl:is=\"\u{24}{method.mutation?'mutation':'query'}\" displayName=\"\u{24}{method.displayName}\"\n" +
  "                    x:abstract=\"\u{24}{method.tagSet?.contains('biz') ? null: true}\">\n" +
  "                <arg name=\"request\" kind=\"RequestBean\" type=\"\u{24}{method.requestMessage}\" xpl:if=\"!method.voidRequest\"/>\n" +
  "                <source xpl:if=\"method['ext:source']\">\n" +
  "                    \u{24}{raw(method['ext:source'].xml())}\n" +
  "                </source>\n" +
  "            </c:unit>\n" +
  "        </c:for>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xgen_text_24
let xgen_text_24 : String = "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"_\u{24}{serviceModel.name}.xbiz\">\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xgen_text_25
let xgen_text_25 : String = "<c:unit xpl:outputMode=\"text\">//__XGEN_FORCE_OVERRIDE__\n" +
  "package \u{24}{ast.packageName}._gen;\n" +
  "\n" +
  "import \u{24}{astNode.className};\n" +
  "import \u{24}{ast.packageName}.\u{24}{ast.name}Node; //NOPMD NOSONAR - suppressed UnusedImports - Auto Gen Code\n" +
  "<c:if test=\"\u{24}{!astNode.abstract}\">\n" +
  "import \u{24}{ast.packageName}.\u{24}{ast.name}Kind;\n" +
  "import io.nop.core.lang.json.IJsonHandler;\n" +
  "import io.nop.api.core.util.ProcessResult;\n" +
  "import java.util.function.Function;\n" +
  "import java.util.function.Consumer;\n" +
  "</c:if>\n" +
  "\n" +
  "// tell cpd to start ignoring code - CPD-OFF\n" +
  "@SuppressWarnings({\"PMD.UselessOverridingMethod\",\"PMD.UnusedLocalVariable\",\"java:S116\",\"java:S3008\",\"java:S1602\",\n" +
  "        \"PMD.UnnecessaryFullyQualifiedName\",\"PMD.UnnecessaryImport\",\"PMD.EmptyControlStatement\"})\n" +
  "public abstract class _\u{24}{astNode.simpleClassName} extends \u{24}{astNode.extendsType ?? ast.name + 'Node'} \u{24}{astNode.implementsTypes?.join(',')?.\u{24}wrap('implements ','')}{\n" +
  "    <c:for var=\"_f\" items=\"\u{24}{astNode.localProps}\">\n" +
  "    protected \u{24}{_f.type} \u{24}{_f.name};\n" +
  "    </c:for>\n" +
  "\n" +
  "    public _\u{24}{astNode.simpleClassName}(){\n" +
  "    }\n" +
  "\n" +
  "    <c:for var=\"_f\" items=\"\u{24}{astNode.localProps}\">\n" +
  "    public \u{24}{_f.type} \u{24}{_f.name.\u{24}methodGet()}(){\n" +
  "        return \u{24}{_f.name};\n" +
  "    }\n" +
  "\n" +
  "    public void \u{24}{_f.name.\u{24}methodSet()}(\u{24}{_f.type} value){\n" +
  "        checkAllowChange();\n" +
  "        <c:choose>\n" +
  "        <when test=\"\u{24}{ast.getDefine(_f.simpleClassName)}\">if(value != null) value.setASTParent(this);\n" +
  "        </when>\n" +
  "            <when test=\"\u{24}{ast.getDefine(_f.itemSimpleClassName)}\">\n" +
  "                if(value != null){\n" +
  "                  value.forEach(node->node.setASTParent((\u{24}{ast.name}Node)this));\n" +
  "                }\n" +
  "            </when>\n" +
  "        </c:choose>\n" +
  "        this.\u{24}{_f.name} = value;\n" +
  "    }\n" +
  "    <c:if test=\"\u{24}{ast.getDefine(_f.itemSimpleClassName)}\">\n" +
  "    public \u{24}{_f.type} \u{24}{_f.name.\u{24}methodMake()}(){\n" +
  "        \u{24}{_f.type} list = \u{24}{_f.name.\u{24}methodGet()}();\n" +
  "        if(list == null){\n" +
  "            list = new java.util.ArrayList&lt;>();\n" +
  "            \u{24}{_f.name.\u{24}methodSet()}(list);\n" +
  "        }\n" +
  "        return list;\n" +
  "    }\n" +
  "    </c:if>\n" +
  "    </c:for>\n" +
  "\n" +
  "    public void validate(){\n" +
  "       super.validate();\n" +
  "     <c:for var=\"_f\" items=\"\u{24}{astNode.localProps}\">\n" +
  "       <c:if test=\"\u{24}{_f.mandatory and !_f.type.primitive}\">\n" +
  "          checkMandatory(\"\u{24}{_f.name}\",\u{24}{_f.name.\u{24}methodGet()}());\n" +
  "       </c:if>\n" +
  "\n" +
  "      <c:if test=\"\u{24}{_f.schema.minItems > 0}\">\n" +
  "         checkMinItems(\"\u{24}{_f.name}\",\u{24}{_f.name.\u{24}methodGet()}(),\u{24}{_f.schema.minItems});\n" +
  "      </c:if>\n" +
  "\n" +
  "        <c:if test=\"\u{24}{_f.schema.maxItems > 0}\">\n" +
  "           checkMaxItems(\"\u{24}{_f.name}\",\u{24}{_f.name.\u{24}methodGet()}(),\u{24}{_f.schema.maxItems});\n" +
  "        </c:if>\n" +
  "     </c:for>\n" +
  "    }\n" +
  "\n" +
  "<c:if test=\"\u{24}{astNode.abstract}\">\n" +
  "    @Override\n" +
  "    public abstract \u{24}{astNode.simpleClassName} deepClone();\n" +
  "</c:if>\n" +
  "\n" +
  "\n" +
  "<c:if test=\"\u{24}{!astNode.abstract}\">\n" +
  "    public \u{24}{astNode.simpleClassName} newInstance(){\n" +
  "      return new \u{24}{astNode.simpleClassName}();\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public \u{24}{astNode.simpleClassName} deepClone(){\n" +
  "       \u{24}{astNode.simpleClassName} ret = newInstance();\n" +
  "    ret.setLocation(getLocation());\n" +
  "    ret.setLeadingComment(getLeadingComment());\n" +
  "    ret.setTrailingComment(getTrailingComment());\n" +
  "    copyExtFieldsTo(ret);\n" +
  "    <c:for var=\"_f\" items=\"\u{24}{astNode.props}\">\n" +
  "        <c:choose>\n" +
  "            <when test=\"\u{24}{!_f.type.primitive}\">\n" +
  "                if(\u{24}{_f.name} != null){\n" +
  "                  <c:choose>\n" +
  "                      <when test=\"\u{24}{ast.getDefine(_f.itemSimpleClassName)}\">\n" +
  "                          \u{24}{_f.type} copy_\u{24}{_f.name} = new java.util.ArrayList&lt;>(\u{24}{_f.name}.size());\n" +
  "                          for(\u{24}{_f.componentType} item: \u{24}{_f.name}){\n" +
  "                              copy_\u{24}{_f.name}.add(item.deepClone());\n" +
  "                          }\n" +
  "                          ret.\u{24}{_f.name.\u{24}methodSet()}(copy_\u{24}{_f.name});\n" +
  "                      </when>\n" +
  "                      <when test=\"\u{24}{ast.getDefine(_f.simpleClassName)}\">\n" +
  "                          ret.\u{24}{_f.name.\u{24}methodSet()}(\u{24}{_f.name}.deepClone());\n" +
  "                      </when>\n" +
  "                      <otherwise>\n" +
  "                          ret.\u{24}{_f.name.\u{24}methodSet()}(\u{24}{_f.name});\n" +
  "                      </otherwise>\n" +
  "                  </c:choose>\n" +
  "                }\n" +
  "            </when>\n" +
  "            <otherwise>\n" +
  "                ret.\u{24}{_f.name.\u{24}methodSet()}(\u{24}{_f.name});\n" +
  "            </otherwise>\n" +
  "        </c:choose>\n" +
  "\n" +
  "    </c:for>\n" +
  "       return ret;\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public void forEachChild(Consumer&lt;\u{24}{ast.name}Node> processor){\n" +
  "    <c:for var=\"_f\" items=\"\u{24}{astNode.props}\">\n" +
  "        <c:if test=\"\u{24}{ast.getDefine(_f.simpleClassName)}\">\n" +
  "            if(\u{24}{_f.name} != null)\n" +
  "                processor.accept(\u{24}{_f.name});\n" +
  "        </c:if>\n" +
  "        <c:if test=\"\u{24}{ast.getDefine(_f.itemSimpleClassName)}\">\n" +
  "            if(\u{24}{_f.name} != null){\n" +
  "               for(\u{24}{_f.componentType} child: \u{24}{_f.name}){\n" +
  "                    processor.accept(child);\n" +
  "                }\n" +
  "            }</c:if>\n" +
  "    </c:for>\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public ProcessResult processChild(Function&lt;\u{24}{ast.name}Node,ProcessResult> processor){\n" +
  "    <c:for var=\"_f\" items=\"\u{24}{astNode.props}\">\n" +
  "        <c:if test=\"\u{24}{ast.getDefine(_f.simpleClassName)}\">\n" +
  "            if(\u{24}{_f.name} != null &amp;&amp; processor.apply(\u{24}{_f.name}) == ProcessResult.STOP)\n" +
  "               return ProcessResult.STOP;\n" +
  "        </c:if>\n" +
  "        <c:if test=\"\u{24}{ast.getDefine(_f.itemSimpleClassName)}\">\n" +
  "            if(\u{24}{_f.name} != null){\n" +
  "               for(\u{24}{_f.componentType} child: \u{24}{_f.name}){\n" +
  "                    if(processor.apply(child) == ProcessResult.STOP)\n" +
  "                        return ProcessResult.STOP;\n" +
  "               }\n" +
  "            }</c:if>\n" +
  "    </c:for>\n" +
  "       return ProcessResult.CONTINUE;\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public boolean replaceChild(\u{24}{ast.name}Node oldChild, \u{24}{ast.name}Node newChild){\n" +
  "    <c:for var=\"_f\" items=\"\u{24}{astNode.props}\">\n" +
  "        <c:if test=\"\u{24}{ast.getDefine(_f.simpleClassName)}\">\n" +
  "            if(this.\u{24}{_f.name} == oldChild){\n" +
  "               this.\u{24}{_f.name.\u{24}methodSet()}((\u{24}{_f.type})newChild);\n" +
  "               return true;\n" +
  "            }\n" +
  "        </c:if>\n" +
  "        <c:if test=\"\u{24}{ast.getDefine(_f.itemSimpleClassName)}\">\n" +
  "            if(this.\u{24}{_f.name} != null){\n" +
  "               int index = this.\u{24}{_f.name}.indexOf(oldChild);\n" +
  "               if(index >= 0){\n" +
  "                   java.util.List&lt;\u{24}{_f.componentType}> list = this.replaceInList(this.\u{24}{_f.name},index,newChild);\n" +
  "                   this.\u{24}{_f.name.\u{24}methodSet()}(list);\n" +
  "                   return true;\n" +
  "               }\n" +
  "            }</c:if>\n" +
  "    </c:for>\n" +
  "        return false;\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public boolean removeChild(\u{24}{ast.name}Node child){\n" +
  "    <c:for var=\"_f\" items=\"\u{24}{astNode.props}\">\n" +
  "        <c:if test=\"\u{24}{ast.getDefine(_f.simpleClassName)}\">\n" +
  "            if(this.\u{24}{_f.name} == child){\n" +
  "                this.\u{24}{_f.name.\u{24}methodSet()}(null);\n" +
  "                return true;\n" +
  "            }\n" +
  "        </c:if>\n" +
  "        <c:if test=\"\u{24}{ast.getDefine(_f.itemSimpleClassName)}\">\n" +
  "            if(this.\u{24}{_f.name} != null){\n" +
  "               int index = this.\u{24}{_f.name}.indexOf(child);\n" +
  "               if(index >= 0){\n" +
  "                   java.util.List&lt;\u{24}{_f.componentType}> list = this.removeInList(this.\u{24}{_f.name},index);\n" +
  "                   this.\u{24}{_f.name.\u{24}methodSet()}(list);\n" +
  "                   return true;\n" +
  "               }\n" +
  "            }</c:if>\n" +
  "    </c:for>\n" +
  "    return false;\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public boolean isEquivalentTo(\u{24}{ast.name}Node node){\n" +
  "       if(this.getASTKind() != node.getASTKind())\n" +
  "          return false;\n" +
  "    \u{24}{astNode.simpleClassName} other = (\u{24}{astNode.simpleClassName})node;\n" +
  "    <c:for var=\"_f\" items=\"\u{24}{astNode.props}\">\n" +
  "        <c:choose>\n" +
  "        <when test=\"\u{24}{ast.getDefine(_f.simpleClassName)}\">\n" +
  "            if(!isNodeEquivalent(this.\u{24}{_f.name},other.\u{24}{_f.name.\u{24}methodGet()}())){\n" +
  "               return false;\n" +
  "            }\n" +
  "        </when>\n" +
  "        <when test=\"\u{24}{ast.getDefine(_f.itemSimpleClassName)}\">\n" +
  "            if(isListEquivalent(this.\u{24}{_f.name},other.\u{24}{_f.name.\u{24}methodGet()}())){\n" +
  "               return false;\n" +
  "            }</when>\n" +
  "            <otherwise>\n" +
  "                if(!isValueEquivalent(this.\u{24}{_f.name},other.\u{24}{_f.name.\u{24}methodGet()}())){\n" +
  "                   return false;\n" +
  "                }\n" +
  "            </otherwise>\n" +
  "        </c:choose>\n" +
  "    </c:for>\n" +
  "        return true;\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public \u{24}{ast.name}Kind getASTKind(){\n" +
  "       return \u{24}{ast.name}Kind.\u{24}{astNode.simpleClassName};\n" +
  "    }\n" +
  "\n" +
  "    protected void serializeFields(IJsonHandler json) {\n" +
  "        <c:for var=\"_f\" items=\"\u{24}{astNode.props}\">\n" +
  "            <c:choose>\n" +
  "                <when test=\"\u{24}{!_f.type.primitive}\">\n" +
  "                    if(\u{24}{_f.name} != null){\n" +
  "                      <c:choose>\n" +
  "                          <when test=\"\u{24}{ast.getDefine(_f.itemSimpleClassName)}\">\n" +
  "                              if(!\u{24}{_f.name}.isEmpty())\n" +
  "                                json.put(\"\u{24}{_f.name}\", \u{24}{_f.name});\n" +
  "                          </when>\n" +
  "                          <otherwise>\n" +
  "                              json.put(\"\u{24}{_f.name}\", \u{24}{_f.name});\n" +
  "                          </otherwise>\n" +
  "                      </c:choose>\n" +
  "                    }\n" +
  "                </when>\n" +
  "                <otherwise>\n" +
  "                   json.put(\"\u{24}{_f.name}\", \u{24}{_f.name});\n" +
  "                </otherwise>\n" +
  "            </c:choose>\n" +
  "        </c:for>\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public void freeze(boolean cascade){\n" +
  "      super.freeze(cascade);\n" +
  "        <c:for var=\"_f\" items=\"\u{24}{astNode.props}\">\n" +
  "            <c:if test=\"\u{24}{ast.getDefine(_f.simpleClassName)}\">\n" +
  "                if(\u{24}{_f.name} != null)\n" +
  "                    \u{24}{_f.name}.freeze(cascade);</c:if>\n" +
  "            <c:if test=\"\u{24}{ast.getDefine(_f.itemSimpleClassName)}\">\n" +
  "                \u{24}{_f.name} = io.nop.api.core.util.FreezeHelper.freezeList(\u{24}{_f.name},cascade);         </c:if>\n" +
  "        </c:for>\n" +
  "    }\n" +
  "</c:if>\n" +
  "}\n" +
  " // resume CPD analysis - CPD-ON\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_26
let xgen_text_26 : String = "<c:unit xpl:outputMode=\"text\">//__XGEN_FORCE_OVERRIDE__\n" +
  "package \u{24}{ast.packageName};\n" +
  "\n" +
  "public enum \u{24}{ast.name}Kind{\n" +
  "<c:script>\n" +
  "  let n=0;\n" +
  "</c:script>\n" +
  "    <c:for var=\"_classModel\" items=\"\u{24}{ast.defines}\" index=\"index\">\n" +
  "        <c:if test=\"\u{24}{!_classModel.abstract}\">\n" +
  "            \u{24}{_classModel.simpleClassName}, // ordinal: \u{24}{n++}\n" +
  "        </c:if>\n" +
  "    </c:for>\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_27
let xgen_text_27 : String = "<c:unit xpl:outputMode=\"text\">//__XGEN_FORCE_OVERRIDE__\n" +
  "package \u{24}{ast.packageName};\n" +
  "import io.nop.core.lang.ast.ASTNode;\n" +
  "import io.nop.api.core.ApiConstants;\n" +
  "\n" +
  "public abstract class \u{24}{ast.name}Node extends ASTNode&lt;\u{24}{ast.name}Node> {\n" +
  "\n" +
  "	public abstract \u{24}{ast.name}Kind getASTKind();\n" +
  "\n" +
  "	public String getASTType() {\n" +
  "		return getASTKind().toString();\n" +
  "	}\n" +
  "\n" +
  "	public abstract \u{24}{ast.name}Node deepClone();\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_28
let xgen_text_28 : String = "<c:unit xpl:outputMode=\"text\">//__XGEN_FORCE_OVERRIDE__\n" +
  "package \u{24}{ast.packageName};\n" +
  "\n" +
  "import io.nop.core.lang.ast.optimize.AbstractOptimizer;\n" +
  "\n" +
  "// tell cpd to start ignoring code - CPD-OFF\n" +
  "@SuppressWarnings({\"PMD.UnnecessaryFullyQualifiedName\"})\n" +
  "public class \u{24}{ast.name}Optimizer&lt;C> extends AbstractOptimizer&lt;\u{24}{ast.name}Node,C>{\n" +
  "\n" +
  "    public \u{24}{ast.name}Node optimize(\u{24}{ast.name}Node node,C context){\n" +
  "        switch(node.getASTKind()){\n" +
  "        <c:for var=\"_classModel\" items=\"\u{24}{ast.defines}\">\n" +
  "            <c:if test=\"\u{24}{!_classModel.abstract}\">\n" +
  "                case \u{24}{_classModel.simpleClassName}:\n" +
  "                return optimize\u{24}{_classModel.simpleClassName}((\u{24}{_classModel.simpleClassName})node,context);\n" +
  "            </c:if>\n" +
  "        </c:for>\n" +
  "        default:\n" +
  "        throw new IllegalArgumentException(\"invalid ast kind\");\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    <c:for var=\"_classModel\" items=\"\u{24}{ast.defines}\">\n" +
  "    <c:if test=\"\u{24}{!_classModel.abstract}\">\n" +
  "	public \u{24}{ast.name}Node optimize\u{24}{_classModel.simpleClassName}(\u{24}{_classModel.simpleClassName} node, C context){\n" +
  "        \u{24}{_classModel.simpleClassName} ret = node;\n" +
  "\n" +
  "        <c:for var=\"_f\" items=\"\u{24}{_classModel.props}\">\n" +
  "\n" +
  "                <c:if test=\"\u{24}{ast.getDefine(_f.itemSimpleClassName) or ast.getDefine(_f.simpleClassName)}\">\n" +
  "                    if(node.\u{24}{_f.name.\u{24}methodGet()}() != null){\n" +
  "                    <c:choose>\n" +
  "                        <when test=\"\u{24}{ast.getDefine(_f.itemSimpleClassName)}\">\n" +
  "                            \u{24}{_f.type} \u{24}{_f.name}Opt = optimizeList(node.\u{24}{_f.name.\u{24}methodGet()}(),true, context);\n" +
  "                            if(\u{24}{_f.name}Opt != node.\u{24}{_f.name.\u{24}methodGet()}()){\n" +
  "                                incChangeCount();\n" +
  "                                if(shouldClone(ret,node))  { clearParent(\u{24}{_f.name}Opt); ret = node.deepClone();}\n" +
  "                                ret.\u{24}{_f.name.\u{24}methodSet()}(\u{24}{_f.name}Opt);\n" +
  "                            }\n" +
  "                        </when>\n" +
  "                        <when test=\"\u{24}{ast.getDefine(_f.simpleClassName)}\">\n" +
  "                            \u{24}{_f.type} \u{24}{_f.name}Opt = (\u{24}{_f.type})optimize(node.\u{24}{_f.name.\u{24}methodGet()}(),context);\n" +
  "                            if(\u{24}{_f.name}Opt != node.\u{24}{_f.name.\u{24}methodGet()}()){\n" +
  "                               incChangeCount();\n" +
  "                               if(shouldClone(ret,node)) { \u{24}{_f.name}Opt.setASTParent(null); ret = node.deepClone();}\n" +
  "                               ret.\u{24}{_f.name.\u{24}methodSet()}(\u{24}{_f.name}Opt);\n" +
  "                            }\n" +
  "                        </when>\n" +
  "                    </c:choose>\n" +
  "                    }\n" +
  "                </c:if>\n" +
  "\n" +
  "        </c:for>\n" +
  "		return ret;\n" +
  "	}\n" +
  "    </c:if></c:for>\n" +
  "}\n" +
  "// resume CPD analysis - CPD-ON\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_29
let xgen_text_29 : String = "<c:unit xpl:outputMode=\"text\">//__XGEN_FORCE_OVERRIDE__\n" +
  "package \u{24}{ast.packageName};\n" +
  "\n" +
  "// tell cpd to start ignoring code - CPD-OFF\n" +
  "public class \u{24}{ast.name}Processor&lt;T,C>{\n" +
  "\n" +
  "    public T processAST(\u{24}{ast.name}Node node, C context){\n" +
  "        if(node == null)\n" +
  "            return null;\n" +
  "       switch(node.getASTKind()){\n" +
  "    <c:for var=\"_classModel\" items=\"\u{24}{ast.defines}\">\n" +
  "        <c:if test=\"\u{24}{!_classModel.abstract}\">\n" +
  "            case \u{24}{_classModel.simpleClassName}:\n" +
  "                return process\u{24}{_classModel.simpleClassName}((\u{24}{_classModel.simpleClassName})node,context);\n" +
  "        </c:if>\n" +
  "    </c:for>\n" +
  "          default:\n" +
  "             throw new IllegalArgumentException(\"invalid ast kind\");\n" +
  "       }\n" +
  "    }\n" +
  "\n" +
  "    <c:for var=\"_classModel\" items=\"\u{24}{ast.defines}\">\n" +
  "    <c:if test=\"\u{24}{!_classModel.abstract}\">\n" +
  "	public T process\u{24}{_classModel.simpleClassName}(\u{24}{_classModel.simpleClassName} node, C context){\n" +
  "        return defaultProcess(node, context);\n" +
  "	}\n" +
  "    </c:if></c:for>\n" +
  "\n" +
  "    public T defaultProcess(\u{24}{ast.name}Node node, C context){\n" +
  "        return null;\n" +
  "    }\n" +
  "}\n" +
  "// resume CPD analysis - CPD-ON\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_30
let xgen_text_30 : String = "<c:unit xpl:outputMode=\"text\">//__XGEN_FORCE_OVERRIDE__\n" +
  "package \u{24}{ast.packageName};\n" +
  "\n" +
  "import io.nop.commons.functional.visit.AbstractVisitor;\n" +
  "\n" +
  "// tell cpd to start ignoring code - CPD-OFF\n" +
  "public class \u{24}{ast.name}Visitor extends AbstractVisitor&lt;\u{24}{ast.name}Node>{\n" +
  "\n" +
  "    @Override\n" +
  "    public void visit(\u{24}{ast.name}Node node){\n" +
  "        switch(node.getASTKind()){\n" +
  "        <c:for var=\"_classModel\" items=\"\u{24}{ast.defines}\">\n" +
  "            <c:if test=\"\u{24}{!_classModel.abstract}\">\n" +
  "                case \u{24}{_classModel.simpleClassName}:\n" +
  "                    visit\u{24}{_classModel.simpleClassName}((\u{24}{_classModel.simpleClassName})node);\n" +
  "                    return;\n" +
  "            </c:if>\n" +
  "        </c:for>\n" +
  "        default:\n" +
  "        throw new IllegalArgumentException(\"invalid ast kind\");\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    <c:for var=\"_classModel\" items=\"\u{24}{ast.defines}\">\n" +
  "        <c:if test=\"\u{24}{!_classModel.abstract}\">\n" +
  "            public void visit\u{24}{_classModel.simpleClassName}(\u{24}{_classModel.simpleClassName} node){\n" +
  "            <c:for var=\"_f\" items=\"\u{24}{_classModel.props}\">\n" +
  "                <c:if test=\"\u{24}{ast.getDefine(_f.simpleClassName)}\">\n" +
  "                    this.visitChild(node.\u{24}{_f.name.\u{24}methodGet()}());</c:if>\n" +
  "                <c:if test=\"\u{24}{ast.getDefine(_f.itemSimpleClassName)}\">\n" +
  "                    this.visitChildren(node.\u{24}{_f.name.\u{24}methodGet()}());         </c:if>\n" +
  "            </c:for>\n" +
  "            }\n" +
  "        </c:if>\n" +
  "    </c:for>\n" +
  "}\n" +
  "// resume CPD analysis - CPD-ON\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_31
let xgen_text_31 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "package \u{24}{ast.packageName};\n" +
  "\n" +
  "import \u{24}{ast.packageName}._gen._\u{24}{astNode.simpleClassName};\n" +
  "\n" +
  "public \u{24}{astNode.abstract ? 'abstract': ''} class \u{24}{astNode.simpleClassName} extends _\u{24}{astNode.simpleClassName}{\n" +
  "\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_32
let xgen_text_32 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!-- __XGEN_TPL_FORCE_OVERRIDE__ 如果文件已存在，则强制合并更新 -->\n" +
  "<gen:MergeXml resource=\"\u{24}{targetResource}\" xpl:lib=\"/nop/codegen/xlib/gen.xlib\" xmlns:gen=\"gen\">\n" +
  "<update>\n" +
  "   <!-- 如果pom文件已经存在，则只是追加module定义 -->\n" +
  "    <project>\n" +
  "          <modules>\n" +
  "                <module xml:multiple=\"true\">\u{24}{appName}-codegen</module>\n" +
  "                <module xml:multiple=\"true\">\u{24}{appName}-api</module>\n" +
  "                <module xml:multiple=\"true\">\u{24}{appName}-dao</module>\n" +
  "                <module xml:multiple=\"true\">\u{24}{appName}-meta</module>\n" +
  "                <module xml:multiple=\"true\">\u{24}{appName}-service</module>\n" +
  "            </modules>\n" +
  "    </project>\n" +
  "</update>\n" +
  "<create>\n" +
  "<project xmlns=\"http://maven.apache.org/POM/4.0.0\"\n" +
  "         xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "         xsi:schemaLocation=\"http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd\">\n" +
  "\n" +
  "    <parent>\n" +
  "        <artifactId>nop-entropy</artifactId>\n" +
  "        <groupId>io.github.entropy-cloud</groupId>\n" +
  "        <version>\u{24}{ormModel['ext:platformVersion'] || '2.0.0-SNAPSHOT'}</version>\n" +
  "    </parent>\n" +
  "\n" +
  "    <modelVersion>4.0.0</modelVersion>\n" +
  "\n" +
  "    <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "    <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}</artifactId>\n" +
  "    <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "\n" +
  "    <packaging>pom</packaging>\n" +
  "\n" +
  "    <modules>\n" +
  "        <module>\u{24}{appName}-codegen</module>\n" +
  "        <module>\u{24}{appName}-api</module>\n" +
  "        <module>\u{24}{appName}-dao</module>\n" +
  "        <module>\u{24}{appName}-meta</module>\n" +
  "        <module>\u{24}{appName}-service</module>\n" +
  "    </modules>\n" +
  "\n" +
  "</project>\n" +
  "</create>\n" +
  "</gen:MergeXml>"

///|
///文本常量 xgen_text_33
let xgen_text_33 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<project xmlns=\"http://maven.apache.org/POM/4.0.0\"\n" +
  "         xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "         xsi:schemaLocation=\"http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd\">\n" +
  "    <parent>\n" +
  "        <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}</artifactId>\n" +
  "        <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "        <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "    </parent>\n" +
  "\n" +
  "    <modelVersion>4.0.0</modelVersion>\n" +
  "\n" +
  "    <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-codegen</artifactId>\n" +
  "\n" +
  "\n" +
  "    <packaging>jar</packaging>\n" +
  "\n" +
  "    <dependencies>\n" +
  "        <!-- 解析orm.xlsx模型文件需要依赖 -->\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-ooxml-xlsx</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-orm</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <!-- 解析api.xlsx模型文件需要依赖 -->\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-graphql-core</artifactId>\n" +
  "        </dependency>\n" +
  "        \n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-xlang-debugger</artifactId>\n" +
  "        </dependency>\n" +
  "    </dependencies>\n" +
  "\n" +
  "    <build>\n" +
  "        <plugins>\n" +
  "            <plugin>\n" +
  "                <groupId>org.codehaus.mojo</groupId>\n" +
  "                <artifactId>exec-maven-plugin</artifactId>\n" +
  "            </plugin>\n" +
  "        </plugins>\n" +
  "    </build>\n" +
  "\n" +
  "</project>"

///|
///文本常量 xgen_text_34
let xgen_text_34 : String = "<c:script xpl:ignoreTag=\"true\"><![CDATA[\n" +
  "// 根据ORM模型生成dao/entity/xbiz\n" +
  "codeGenerator.withTargetDir(\"../\").renderModel('../../model/\u{24}{moduleName}.orm.\u{24}{codeGenPath.endsWith(\".xlsx\")?\"xlsx\":\"xml\"}','/nop/templates/backend', '/',\u{24}scope);\n" +
  "codeGenerator.withTargetDir(\"../\u{24}{appName}-dao/src/main/java\").renderModel('../../\u{24}{appName}-dao/src/main/resources/_vfs/\u{24}{moduleId}/orm/app.orm.xml',\n" +
  "    '/nop/templates/orm-entity','/',\u{24}scope);\n" +
  "]]></c:script>"

///|
///文本常量 xgen_text_35
let xgen_text_35 : String = "<c:unit xpl:outputMode=\"text\"><![CDATA[\n" +
  "package \u{24}{basePackageName}.codegen;\n" +
  "\n" +
  "import io.nop.api.core.config.AppConfig;\n" +
  "import io.nop.codegen.XCodeGenerator;\n" +
  "import io.nop.commons.util.MavenDirHelper;\n" +
  "import io.nop.core.CoreConfigs;\n" +
  "import io.nop.core.CoreConstants;\n" +
  "import io.nop.core.initialize.CoreInitialization;\n" +
  "\n" +
  "import java.io.File;\n" +
  "\n" +
  "// 辅助调试所生成的临时代码\n" +
  "public class \u{24}{moduleClassPrefix}CodeGen {\n" +
  "    public static void main(String[] args) {\n" +
  "        AppConfig.getConfigProvider().updateConfigValue(CoreConfigs.CFG_CORE_MAX_INITIALIZE_LEVEL, CoreConstants.INITIALIZER_PRIORITY_ANALYZE);\n" +
  "\n" +
  "        CoreInitialization.initialize();\n" +
  "        try {\n" +
  "            File projectDir = MavenDirHelper.projectDir(\u{24}{moduleClassPrefix}CodeGen.class);\n" +
  "            XCodeGenerator.runPostcompile(projectDir, \"/\", false);\n" +
  "        } finally {\n" +
  "            CoreInitialization.destroy();\n" +
  "        }\n" +
  "    }\n" +
  "}\n" +
  "]]></c:unit>"

///|
///文本常量 xgen_text_36
let xgen_text_36 : String = "<c:include src=\"/nop/templates/orm/{appName}-dao/src/main/resources/_vfs/{moduleId}/orm/{deltaDir}/_app.orm.xml.xgen\" />"

///|
///文本常量 xgen_text_37
let xgen_text_37 : String = "<c:unit xpl:outputMode=\"text\"></c:unit>\n" + ""

///|
///文本常量 xgen_text_38
let xgen_text_38 : String = "<c:unit xpl:outputMode=\"text\"></c:unit>\n" + ""

///|
///文本常量 xgen_text_39
let xgen_text_39 : String = "<c:unit xpl:outputMode=\"text\">//__XGEN_FORCE_OVERRIDE__\n" +
  "    package \u{24}{apiPackageName}.beans;\n" +
  "\n" +
  "    import com.fasterxml.jackson.annotation.JsonInclude;\n" +
  "    import io.nop.api.core.annotations.data.DataBean;\n" +
  "    import io.nop.api.core.annotations.meta.PropMeta;\n" +
  "    import io.nop.api.core.api.CrudInputBase;\n" +
  "    <c:script><![CDATA[\n" +
  "        import io.nop.commons.util.StringHelper;\n" +
  "        let objMeta = entityModel.objMeta;\n" +
  "        let validProps = objMeta.props.filter(prop => {\n" +
  "            let propType = prop.type?.toString() || '';\n" +
  "            return prop.name.indexOf('.') < 0\n" +
  "                && prop.name.indexOf(':') < 0\n" +
  "                && prop['ext:kind'] != 'component'\n" +
  "                && !propType.startsWith('io.nop.orm.component.');\n" +
  "        });\n" +
  "        let inputProps = validProps.filter(prop => prop.insertable || prop.updatable);\n" +
  "        let inputSimpleProps = inputProps.filter(prop => !prop.bizObjName && !prop.itemBizObjName);\n" +
  "        let inputObjectProps = inputProps.filter(prop => prop.bizObjName || prop.itemBizObjName);\n" +
  "        let hasSimpleList = inputSimpleProps.filter(prop => prop.schema?.schemaKind == 'list').size() > 0;\n" +
  "        let hasToMany = hasSimpleList || inputObjectProps.filter(prop => prop.itemBizObjName).size() > 0;\n" +
  "    ]]></c:script>\n" +
  "    <c:if test=\"\u{24}{hasToMany}\">import java.util.List;\n" +
  "    </c:if>\n" +
  "    @DataBean\n" +
  "    @JsonInclude(JsonInclude.Include.NON_NULL)\n" +
  "    @SuppressWarnings({\"PMD\",\"java:S116\",\"java:S115\"})\n" +
  "    public class \u{24}{entityModel.shortName}InputBean extends CrudInputBase {\n" +
  "\n" +
  "    <c:for var=\"prop\" items=\"\u{24}{inputSimpleProps}\"><![CDATA[\n" +
  "        private \u{24}{StringHelper.simplifyJavaType(prop.type?.toString() || 'Object')} _\u{24}{prop.name};\n" +
  "\n" +
  "    ]]><c:if test=\"\u{24}{prop.propId}\"><![CDATA[\n" +
  "        @PropMeta(propId=\u{24}{prop.propId})\n" +
  "    ]]></c:if><![CDATA[\n" +
  "        public \u{24}{StringHelper.simplifyJavaType(prop.type?.toString() || 'Object')} \u{24}{prop.name.\u{24}methodGet()}(){\n" +
  "            return _\u{24}{prop.name};\n" +
  "        }\n" +
  "\n" +
  "        public void \u{24}{prop.name.\u{24}methodSet()}(\u{24}{StringHelper.simplifyJavaType(prop.type?.toString() || 'Object')} value){\n" +
  "            this._\u{24}{prop.name} = value;\n" +
  "        }\n" +
  "\n" +
  "]]></c:for>\n" +
  "    <c:for var=\"prop\" items=\"\u{24}{inputObjectProps}\">\n" +
  "        <c:script><![CDATA[\n" +
  "            let relType = prop.bizObjName\n" +
  "                ? prop.bizObjName + 'InputBean'\n" +
  "                : 'List<' + prop.itemBizObjName + 'InputBean>';\n" +
  "        ]]></c:script><![CDATA[\n" +
  "        private \u{24}{relType} _\u{24}{prop.name};\n" +
  "\n" +
  "        public \u{24}{relType} \u{24}{prop.name.\u{24}methodGet()}(){\n" +
  "            return _\u{24}{prop.name};\n" +
  "        }\n" +
  "\n" +
  "        public void \u{24}{prop.name.\u{24}methodSet()}(\u{24}{relType} value){\n" +
  "            this._\u{24}{prop.name} = value;\n" +
  "        }\n" +
  "\n" +
  "]]></c:for>\n" +
  "    }\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xgen_text_40
let xgen_text_40 : String = "<c:unit xpl:outputMode=\"text\">//__XGEN_FORCE_OVERRIDE__\n" +
  "    package \u{24}{apiPackageName}.beans;\n" +
  "\n" +
  "    import com.fasterxml.jackson.annotation.JsonInclude;\n" +
  "    import io.nop.api.core.annotations.data.DataBean;\n" +
  "    import io.nop.api.core.annotations.meta.PropMeta;\n" +
  "    <c:script><![CDATA[\n" +
  "        import io.nop.commons.util.StringHelper;\n" +
  "        let objMeta = entityModel.objMeta;\n" +
  "        let validProps = objMeta.props.filter(prop => {\n" +
  "            let propType = prop.type?.toString() || '';\n" +
  "            return prop.name.indexOf('.') < 0\n" +
  "                && prop.name.indexOf(':') < 0\n" +
  "                && prop['ext:kind'] != 'component'\n" +
  "                && !propType.startsWith('io.nop.orm.component.');\n" +
  "        });\n" +
  "        let outputProps = validProps.filter(prop => prop.published != false);\n" +
  "        let outputSimpleProps = outputProps.filter(prop => !prop.bizObjName && !prop.itemBizObjName);\n" +
  "        let outputObjectProps = outputProps.filter(prop => prop.bizObjName || prop.itemBizObjName);\n" +
  "        let hasSimpleList = outputSimpleProps.filter(prop => prop.schema?.schemaKind == 'list').size() > 0;\n" +
  "        let hasToMany = hasSimpleList || outputObjectProps.filter(prop => prop.itemBizObjName).size() > 0;\n" +
  "    ]]></c:script>\n" +
  "    <c:if test=\"\u{24}{hasToMany}\">import java.util.List;\n" +
  "    </c:if>\n" +
  "    import java.util.Map;\n" +
  "\n" +
  "    @DataBean\n" +
  "    @JsonInclude(JsonInclude.Include.NON_NULL)\n" +
  "    @SuppressWarnings({\"PMD\",\"java:S116\",\"java:S115\"})\n" +
  "    public class \u{24}{entityModel.shortName}OutputBean {\n" +
  "\n" +
  "    <c:for var=\"prop\" items=\"\u{24}{outputSimpleProps}\"><![CDATA[\n" +
  "        private \u{24}{StringHelper.simplifyJavaType(prop.type?.toString() || 'Object')} _\u{24}{prop.name};\n" +
  "\n" +
  "    ]]><c:if test=\"\u{24}{prop.propId}\"><![CDATA[\n" +
  "        @PropMeta(propId=\u{24}{prop.propId})\n" +
  "    ]]></c:if><![CDATA[\n" +
  "        public \u{24}{StringHelper.simplifyJavaType(prop.type?.toString() || 'Object')} \u{24}{prop.name.\u{24}methodGet()}(){\n" +
  "            return _\u{24}{prop.name};\n" +
  "        }\n" +
  "\n" +
  "        public void \u{24}{prop.name.\u{24}methodSet()}(\u{24}{StringHelper.simplifyJavaType(prop.type?.toString() || 'Object')} value){\n" +
  "            this._\u{24}{prop.name} = value;\n" +
  "        }\n" +
  "\n" +
  "]]></c:for>\n" +
  "    <c:for var=\"prop\" items=\"\u{24}{outputObjectProps}\">\n" +
  "        <c:script><![CDATA[\n" +
  "            let relType = prop.bizObjName ? 'Map<String,Object>' : 'List<Map<String,Object>>';\n" +
  "        ]]></c:script><![CDATA[\n" +
  "        private \u{24}{relType} _\u{24}{prop.name};\n" +
  "\n" +
  "        public \u{24}{relType} \u{24}{prop.name.\u{24}methodGet()}(){\n" +
  "            return _\u{24}{prop.name};\n" +
  "        }\n" +
  "\n" +
  "        public void \u{24}{prop.name.\u{24}methodSet()}(\u{24}{relType} value){\n" +
  "            this._\u{24}{prop.name} = value;\n" +
  "        }\n" +
  "\n" +
  "]]></c:for>\n" +
  "    }\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xgen_text_41
let xgen_text_41 : String = "<c:unit xpl:outputMode=\"text\"></c:unit>\n" + ""

///|
///文本常量 xgen_text_42
let xgen_text_42 : String = "<c:unit xpl:outputMode=\"text\">//__XGEN_FORCE_OVERRIDE__\n" +
  "    package \u{24}{apiPackageName}.crud;\n" +
  "\n" +
  "    import io.nop.api.core.annotations.biz.BizModel;\n" +
  "    import \u{24}{apiPackageName}.beans.\u{24}{entityModel.shortName}InputBean;\n" +
  "    import \u{24}{apiPackageName}.beans.\u{24}{entityModel.shortName}OutputBean;\n" +
  "    import io.nop.api.core.api.ICrudApi;\n" +
  "    <c:script><![CDATA[\n" +
  "        let isTree = entityModel.objMeta.tree?.parentProp;\n" +
  "    ]]></c:script>\n" +
  "    <c:if test=\"\u{24}{isTree}\">import io.nop.api.core.api.ICrudTreeApi;\n" +
  "    </c:if>\n" +
  "\n" +
  "    @BizModel(\"\u{24}{entityModel.shortName}\")\n" +
  "    @SuppressWarnings({\"PMD\",\"java:S116\",\"java:S115\"})\n" +
  "    public interface \u{24}{entityModel.shortName}Api<![CDATA[ extends ICrudApi<\u{24}{entityModel.shortName}InputBean, \u{24}{entityModel.shortName}OutputBean>]]><c:if test=\"\u{24}{isTree}\"><![CDATA[,\n" +
  "        ICrudTreeApi<\u{24}{entityModel.shortName}OutputBean>]]></c:if><![CDATA[ {\n" +
  "    }\n" +
  "]]></c:unit>\n" +
  ""

///|
///文本常量 xgen_text_43
let xgen_text_43 : String = "<c:print>\n" +
  "   <c:log info=\"load module:\u{24}{moduleModel.moduleName}\" />\n" +
  "</c:print>"

///|
///文本常量 xgen_text_44
let xgen_text_44 : String = "<c:print>\n" +
  "   <c:log info=\"unload module:\u{24}{moduleModel.moduleName}\" />\n" +
  "</c:print>"

///|
///文本常量 xgen_text_45
let xgen_text_45 : String = "<c:include src=\"/nop/templates/meta/src/main/resources/_vfs/{moduleId}/model/{!entityModel.notGenCode}{entityModel.shortName}/{deltaDir}/_{entityModel.shortName}.xmeta.xgen\" />"

///|
///文本常量 xgen_text_46
let xgen_text_46 : String = "<c:include src=\"/nop/templates/dyn/{moduleId}/model/{entityMeta.bizObjName}/{entityMeta.bizObjName}.xbiz.xgen\" />"

///|
///文本常量 xgen_text_47
let xgen_text_47 : String = "<c:include src=\"/nop/templates/orm/{appName}-dao/src/main/resources/_vfs/{moduleId}/orm/{deltaDir}/_app.orm.xml.xgen\" />"

///|
///文本常量 xgen_text_48
let xgen_text_48 : String = "<c:unit>\n" +
  "<c:script>\n" +
  " const metaInfo = {objMeta};\n" +
  "</c:script>\n" +
  "<c:include src=\"/nop/templates/orm-web/src/main/resources/_vfs/{moduleId}/pages/{metaInfo.objName}/_gen/_{metaInfo.objName}.view.xml.xgen\" />\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_49
let xgen_text_49 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "<c:out escape=\"none\"><![CDATA[\n" +
  "x:gen-extends: |\n" +
  "    <web:GenPage view=\"\u{24}{bizObjName}.view.xml\" page=\"\u{24}{pageName}\" xpl:lib=\"/nop/web/xlib/web.xlib\" />\n" +
  "]]></c:out>\n" +
  "\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_50
let xgen_text_50 : String = "<c:include src=\"/nop/templates/meta/src/main/resources/_vfs/{moduleId}/model/{!entityModel.notGenCode}{entityModel.shortName}/{deltaDir}/_{entityModel.shortName}.xmeta.xgen\" />"

///|
///文本常量 xgen_text_51
let xgen_text_51 : String = "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" graphql:base=\"crud\" xmlns:graphql=\"graphql\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends xpl:ignoreTag=\"true\">\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"\u{24}{entityMeta.entityName}\" xpl:disableNs=\"xpl\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends xpl:ignoreTag=\"true\">\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" xpl:disableNs=\"xpl\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions xpl:if=\"entityMeta.functionMetas\">\n" +
  "        <c:for var=\"funcMeta\" items=\"\u{24}{entityMeta.functionMetas}\">\n" +
  "            <c:script><![CDATA[\n" +
  "                if(funcMeta.functionType == 'loader')\n" +
  "                    continue;\n" +
  "            ]]></c:script>\n" +
  "            <c:unit xpl:is=\"\u{24}{funcMeta.functionType}\" name=\"\u{24}{funcMeta.name}\" displayName=\"\u{24}{funcMeta.displayName}\">\n" +
  "                \u{24}{raw(funcMeta.funcMetaNode?.innerXml())}\n" +
  "                <arg name=\"selection\" kind=\"FieldSelection\"/>\n" +
  "                <arg name=\"svcCtx\" kind=\"ServiceContext\"/>\n" +
  "\n" +
  "                <return graphql:type=\"\u{24}{funcMeta.returnGqlType}\" type=\"\u{24}{funcMeta.returnType}\"/>\n" +
  "                <source>\u{24}{raw(funcMeta.sourceXml)}</source>\n" +
  "            </c:unit>\n" +
  "        </c:for>\n" +
  "    </actions>\n" +
  "\n" +
  "    <loaders xpl:if=\"entityMeta.functionMetas\">\n" +
  "        <c:for var=\"funcMeta\" items=\"\u{24}{entityMeta.functionMetas}\">\n" +
  "\n" +
  "            <loader xpl:if=\"funcMeta.functionType == 'loader'\" name=\"\u{24}{funcMeta.name}\"\n" +
  "                    displayName=\"\u{24}{funcMeta.displayName}\">\n" +
  "                \u{24}{raw(funcMeta.funcMetaNode?.innerXml())}\n" +
  "\n" +
  "                <arg name=\"source\" kind=\"ContextSource\"/>\n" +
  "                <arg name=\"selection\" kind=\"FieldSelection\"/>\n" +
  "                <arg name=\"svcCtx\" kind=\"ServiceContext\"/>\n" +
  "\n" +
  "                <return graphql:type=\"\u{24}{funcMeta.returnGqlType}\" type=\"\u{24}{funcMeta.returnType}\"/>\n" +
  "\n" +
  "                <source>\u{24}{raw(funcMeta.sourceXml)}</source>\n" +
  "            </loader>\n" +
  "        </c:for>\n" +
  "    </loaders>\n" +
  "</biz>"

///|
///文本常量 xgen_text_52
let xgen_text_52 : String = "<c:include src=\"/nop/templates/orm/{appName}-dao/src/main/resources/_vfs/{moduleId}/orm/{deltaDir}/_app.orm.xml.xgen\" />"

///|
///文本常量 xgen_text_53
let xgen_text_53 : String = "<c:unit xpl:outputMode=\"text\">{\n" +
  "<c:for var=\"prop\" items=\"\u{24}{metaInfo.objMeta.props}\">\n" +
  "  \"\u{24}{prop.name}\": \u{24}{prop.stdDataType?.demoJsonValue ?? \"null\"},\n" +
  "</c:for>\n" +
  "}</c:unit>"

///|
///文本常量 xgen_text_54
let xgen_text_54 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "<c:script>\n" +
  "    import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "    import io.nop.core.lang.json.JsonTool;\n" +
  "    import java.util.TreeMap;\n" +
  "\n" +
  "    const root = { entity: {label: new TreeMap() }, prop: {label: new TreeMap() }};\n" +
  "    const entityLabel = root.entity.label;\n" +
  "    const propLabel = root.prop.label;\n" +
  "\n" +
  "    for(let resource of metaResources){\n" +
  "        let meta = SchemaLoader.loadXMeta(resource.path);\n" +
  "        let entityName = meta.bizObjName || resource.path.\u{24}fileNameNoExt();\n" +
  "\n" +
  "        entityLabel[entityName] = meta.displayName;\n" +
  "        let propsMap = new TreeMap();\n" +
  "        propLabel[entityName] = propsMap;\n" +
  "\n" +
  "        for(let prop of meta.props){\n" +
  "            propsMap[prop.name] = prop.displayName;\n" +
  "        }\n" +
  "    }\n" +
  "</c:script>\n" +
  "\n" +
  "<c:unit>\u{24}{JsonTool.serializeToYaml(root)}</c:unit>\n" +
  "\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_55
let xgen_text_55 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "\"x:extends\": _\u{24}{moduleName}.i18n.yaml\n" +
  "# key: \"value\"\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_56
let xgen_text_56 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "<c:script><![CDATA[\n" +
  "    import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "    import io.nop.core.lang.json.JsonTool;\n" +
  "    import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "    import io.nop.core.resource.VirtualFileSystem;\n" +
  "\n" +
  "    const root = { entity: {label: {} }, prop: {label: {}}};\n" +
  "    const entityLabel = root.entity.label;\n" +
  "    const propLabel = root.prop.label;\n" +
  "\n" +
  "    for(let resource of metaResources){\n" +
  "        let meta = SchemaLoader.loadXMeta(resource.path);\n" +
  "        let entityName = meta.bizObjName || resource.path.\u{24}fileNameNoExt();\n" +
  "\n" +
  "        entityLabel[entityName] = meta.getExtProp('i18n-en:displayName') || meta['i18n-en:displayName'];\n" +
  "        let propsMap = {};\n" +
  "        propLabel[entityName] = propsMap;\n" +
  "        for(let prop of meta.props){\n" +
  "            propsMap[prop.name] = prop.getExtProp('i18n-en:displayName') || prop['i18n-en:displayName'];\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // load ORM model to generate dict i18n\n" +
  "    let ormPath = \"/\" + moduleId + \"/orm/app.orm.xml\";\n" +
  "    let ormRes = VirtualFileSystem.instance().getResource(ormPath);\n" +
  "    if (ormRes != null && ormRes.exists()) {\n" +
  "        let ormModel = ResourceComponentManager.instance().loadComponentModel(ormPath);\n" +
  "        if (ormModel != null && ormModel.dicts != null && ormModel.dicts.length > 0) {\n" +
  "            let dictLabelMap = {};\n" +
  "            let dictOptionLabelMap = {};\n" +
  "            let dictLabelCount = 0;\n" +
  "            let optDictCount = 0;\n" +
  "\n" +
  "            for(let dict of ormModel.dicts){\n" +
  "                let enLabel = dict['i18n-en:label'];\n" +
  "                if (enLabel) {\n" +
  "                    dictLabelMap[dict.name] = enLabel;\n" +
  "                    dictLabelCount++;\n" +
  "                }\n" +
  "                if (dict.options != null && dict.options.length > 0) {\n" +
  "                    let optMap = {};\n" +
  "                    let optCount = 0;\n" +
  "                    for(let option of dict.options){\n" +
  "                        let optEn = option['i18n-en:label'];\n" +
  "                        if (optEn) {\n" +
  "                            optMap[option.value] = optEn;\n" +
  "                            optCount++;\n" +
  "                        }\n" +
  "                    }\n" +
  "                    if (optCount > 0) {\n" +
  "                        dictOptionLabelMap[dict.name] = optMap;\n" +
  "                        optDictCount++;\n" +
  "                    }\n" +
  "                }\n" +
  "            }\n" +
  "\n" +
  "            if (dictLabelCount > 0) {\n" +
  "                root.dict = { label: dictLabelMap };\n" +
  "            }\n" +
  "            if (optDictCount > 0) {\n" +
  "                root['dict.option.label'] = dictOptionLabelMap;\n" +
  "            }\n" +
  "        }\n" +
  "    }\n" +
  "]]></c:script>\n" +
  "\n" +
  "<c:unit>\u{24}{JsonTool.serializeToYaml(root)}</c:unit>\n" +
  "\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xgen_text_57
let xgen_text_57 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "\"x:extends\": _\u{24}{moduleName}.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_58
let xgen_text_58 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "<c:script>\n" +
  "    import io.nop.core.lang.json.JsonTool;\n" +
  "\n" +
  "    const moduleMeta = {\n" +
  "        moduleId: moduleId,\n" +
  "        moduleName: moduleName,\n" +
  "        appName: appName,\n" +
  "        icon: ormModel['ext:icon']\n" +
  "    };\n" +
  "</c:script>\n" +
  "\n" +
  "<c:unit>\u{24}{JsonTool.serialize(moduleMeta, true)}</c:unit>\n" +
  "\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xgen_text_59
let xgen_text_59 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "{\n" +
  "  \"x:extends\": \"_module-meta.json\"\n" +
  "}\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xgen_text_60
let xgen_text_60 : String = "<meta x:schema=\"/nop/schema/xmeta.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:i18n-en=\"i18n-en\" xmlns:ext=\"ext\"\n" +
  "      xmlns:xpl=\"xpl\" ext:model=\"orm\" ext:icon=\"\u{24}{entityModel['ext:icon']}\"\n" +
  "      ext:web-renderer=\"\u{24}{entityModel['ext:web-renderer'] || ormModel['ext:web-renderer'] || ''}\"\n" +
  "      xmlns:c=\"c\" xmlns:graphql=\"graphql\" xmlns:meta-gen=\"meta-gen\" xmlns:biz=\"biz\"\n" +
  "      displayName=\"\u{24}{entityModel.displayName}\" i18n-en:displayName=\"\u{24}{entityModel['i18n-en:displayName']}\"\n" +
  "      tagSet=\"\u{24}{_.join(entityModel.tagSet,',')}\" xmlns:ui=\"ui\" xmlns:orm=\"orm\">\n" +
  "    <entityName>\u{24}{entityModel.name}</entityName>\n" +
  "\n" +
  "    <primaryKey>\u{24}{_.join(entityModel.pkColumnNames,',')}</primaryKey>\n" +
  "    <c:script>const dispCol = entityModel.getColumnByTag('disp')</c:script>\n" +
  "    <displayProp xpl:if=\"dispCol\">\u{24}{dispCol.name}</displayProp>\n" +
  "\n" +
  "    <c:print>\n" +
  "        <x:gen-extends>\n" +
  "            <meta-gen:DefaultMetaGenExtends xpl:lib=\"/nop/core/xlib/meta-gen.xlib\"/>\n" +
  "        </x:gen-extends>\n" +
  "\n" +
  "        <x:post-extends>\n" +
  "            <meta-gen:DefaultMetaPostExtends xpl:lib=\"/nop/core/xlib/meta-gen.xlib\"/>\n" +
  "        </x:post-extends>\n" +
  "    </c:print>\n" +
  "\n" +
  "    <keys>\n" +
  "        <c:for var=\"uniqueKey\" items=\"\u{24}{entityModel.uniqueKeys}\">\n" +
  "            <key name=\"\u{24}{uniqueKey.name}\" props=\"\u{24}{_.join(uniqueKey.columns,',')}\"\n" +
  "                 displayName=\"\u{24}{uniqueKey.displayName}\"/>\n" +
  "        </c:for>\n" +
  "    </keys>\n" +
  "\n" +
  "    <c:script><![CDATA[\n" +
  "        const sortProps = entityModel.columns.filter(col=> col.containsTag('sort') || col.containsTag('sort-desc'));\n" +
  "        const parentProp = entityModel.getColumnByTag('parent');\n" +
  "\n" +
  "        function buildColControl(col){\n" +
  "           if(parentProp == col){\n" +
  "              const childrenProp = parentProp.columnRefs?.[0]?.refPropName;\n" +
  "              if(childrenProp){\n" +
  "                 // 如果具有parent和children属性，则使用tree控件来选择\n" +
  "                 return \"tree-parent\";\n" +
  "              }\n" +
  "           }\n" +
  "        }\n" +
  "\n" +
  "        function buildColDepends(col){\n" +
  "\n" +
  "        }\n" +
  "    ]]></c:script>\n" +
  "    <orderBy xpl:if=\"sortProps.size() > 0\">\n" +
  "        <c:for var=\"sortProp\" items=\"\u{24}{sortProps}\">\n" +
  "            <field name=\"\u{24}{sortProp.name}\" desc=\"\u{24}{sortProp.containsTag('sort-desc')}\"/>\n" +
  "        </c:for>\n" +
  "    </orderBy>\n" +
  "\n" +
  "    <c:if test=\"\u{24}{parentProp}\">\n" +
  "        <tree isLeafProp=\"\u{24}{entityModel.getColumnByTag('is-leaf')?.name}\" parentProp=\"\u{24}{parentProp.name}\"\n" +
  "              childrenProp=\"\u{24}{parentProp.columnRefs?.[0]?.refPropName}\"\n" +
  "              levelProp=\"\u{24}{entityModel.getColumnByTag('tree-level')?.name}\"\n" +
  "              rootLevelValue=\"\u{24}{entityModel.getColumnByTag('tree-level')?.['ext:rootLevel']}\"\n" +
  "        />\n" +
  "    </c:if>\n" +
  "\n" +
  "    <c:import from=\"/nop/codegen/xlib/meta-gen.xlib\"/>\n" +
  "\n" +
  "    <props>\n" +
  "        <c:for var=\"col\" items=\"\u{24}{entityModel.columns}\">\n" +
  "            <c:script><![CDATA[\n" +
  "                // 是否是数据库列对应的增强对象\n" +
  "                let colComp = entityModel.getComponent(col.name + \"Component\");\n" +
  "                let jsonCol = colComp != null && colComp.className.\u{24}simpleClassName() == 'JsonOrmComponent'\n" +
  "            ]]></c:script>\n" +
  "            <prop name=\"\u{24}{col.name}\" displayName=\"\u{24}{col.displayName}\" propId=\"\u{24}{col.propId}\"\n" +
  "                  i18n-en:displayName=\"\u{24}{col['i18n-en:displayName']}\" tagSet=\"\u{24}{_.join(col.tagSet,',')}\"\n" +
  "                  mandatory=\"\u{24}{col.mandatory || null}\" published=\"\u{24}{col.tagSet?.contains('not-pub') ? false:null}\"\n" +
  "                  queryable=\"\u{24}{col.tagSet?.contains('not-query') ? false: true}\"\n" +
  "                  sortable=\"\u{24}{col.tagSet?.contains('not-sort')?false:true}\"\n" +
  "                  insertable=\"\u{24}{xpl('meta-gen:IsColInsertable',col)}\" updatable=\"\u{24}{xpl('meta-gen:IsColUpdatable',col)}\"\n" +
  "                  internal=\"\u{24}{xpl('meta-gen:IsColInternal',col)||null}\" depends=\"\u{24}{buildColDepends(col)}\"\n" +
  "                  graphql:jsonComponentProp=\"\u{24}{jsonCol? col.name + 'Component' : null}\"\n" +
  "                  graphql:type=\"\u{24}{col.primary and col.stdDataType.toString() == 'long' ? 'String':null}\"\n" +
  "                  ui:show=\"\u{24}{col['ui:show']}\" ui:control=\"\u{24}{col['ui:control'] || buildColControl(col)}\"\n" +
  "                  biz:codeRule=\"\u{24}{col?.tagSet?.contains('code')?entityModel.shortName+'@'+col.name:null}\"\n" +
  "                  ext:relation=\"\u{24}{col.columnRefs?.[0]?.name}\" defaultValue=\"\u{24}{col.defaultValue}\"\n" +
  "                  x:override=\"\u{24}{col.tagSet?.contains('del') ? 'remove':null}\"\n" +
  "            >\n" +
  "                <schema stdDomain=\"\u{24}{col.stdDomain}\" domain=\"\u{24}{col.domain}\" type=\"\u{24}{col.javaTypeName}\"\n" +
  "                        precision=\"\u{24}{col.precision}\" scale=\"\u{24}{col.scale}\"\n" +
  "                        dict=\"\u{24}{col['ext:dict']}\"/>\n" +
  "            </prop>\n" +
  "        </c:for>\n" +
  "\n" +
  "        <c:for var=\"rel\" items=\"\u{24}{entityModel.relations}\">\n" +
  "            <c:script><![CDATA[\n" +
  "                import io.nop.orm.support.OrmManyToManyHelper;\n" +
  "\n" +
  "                if(rel.tagSet?.contains('no-meta')) continue;\n" +
  "                const useGrid = rel.tagSet?.contains('grid');\n" +
  "\n" +
  "                const refMappingInfo = OrmManyToManyHelper.getRefMappingInfo(rel);\n" +
  "            ]]></c:script>\n" +
  "            <prop name=\"\u{24}{rel.name}\" displayName=\"\u{24}{rel.displayName}\"\n" +
  "                  i18n-en:displayName=\"\u{24}{rel['i18n-en:displayName']}\" tagSet=\"\u{24}{_.join(rel.tagSet,',')}\"\n" +
  "                  ext:kind=\"\u{24}{rel.toOneRelation?'to-one':'to-many'}\" internal=\"true\"\n" +
  "                  queryable=\"\u{24}{rel.toOneRelation?true:null}\"\n" +
  "                  ui:control=\"\u{24}{rel['ui:control']}\" ui:editGrid=\"\u{24}{useGrid ? 'sub-grid-edit':null}\"\n" +
  "                  ui:viewGrid=\"\u{24}{useGrid ?'sub-grid-view':null}\"\n" +
  "                  ext:joinLeftProp=\"\u{24}{rel.singleColumnJoin?.leftProp}\"\n" +
  "                  ext:joinRightProp=\"\u{24}{rel.singleColumnJoin?.rightProp}\"\n" +
  "                  ext:joinRightDisplayProp=\"\u{24}{rel.singleColumnJoin?.rightDisplayPropModel?.name}\"\n" +
  "                  orm:manyToManyRefProp=\"\u{24}{refMappingInfo?.manyToManyRefProp}\"\n" +
  "                  biz:moduleId=\"\u{24}{rel.refEntityModel['biz:moduleId']}\"\n" +
  "                  insertable=\"\u{24}{rel.tagSet?.contains('insertable')}\" updatable=\"\u{24}{rel.tagSet?.contains('updatable')}\"\n" +
  "                  mandatory=\"\u{24}{(rel.toOneRelation and rel.mandatory) || null}\" lazy=\"true\"\n" +
  "                  published=\"\u{24}{rel.tagSet?.contains('pub') ? null :false}\">\n" +
  "                <schema bizObjName=\"\u{24}{rel.refEntityName.\u{24}lastPart('.')}\" xpl:if=\"rel.toOneRelation\"/>\n" +
  "                <schema xpl:if=\"rel.toManyRelation\">\n" +
  "                    <item bizObjName=\"\u{24}{rel.refEntityName.\u{24}lastPart('.')}\"/>\n" +
  "                </schema>\n" +
  "            </prop>\n" +
  "            <c:if test=\"\u{24}{rel.tagSet?.contains('pub') and rel.toOneRelation and rel.singleColumnJoin?.rightDisplayPropModel}\">\n" +
  "                <prop name=\"\u{24}{rel.name}.\u{24}{rel.singleColumnJoin.rightDisplayPropModel.name}\"\n" +
  "                      displayName=\"\u{24}{rel.displayName}\" i18n-en:displayName=\"\u{24}{rel['i18n-en:displayName']}\"\n" +
  "                      internal=\"true\" queryable=\"true\" sortable=\"true\" lazy=\"true\">\n" +
  "                    <schema type=\"String\"/>\n" +
  "                </prop>\n" +
  "            </c:if>\n" +
  "        </c:for>\n" +
  "\n" +
  "        <c:for var=\"comp\" items=\"\u{24}{entityModel.components}\">\n" +
  "            <c:script><![CDATA[\n" +
  "                if(comp.tagSet?.contains('no-meta')) continue;\n" +
  "                const insertable = comp.tagSet?.contains('edit');\n" +
  "                const updatable = comp.tagSet?.contains('edit');\n" +
  "            ]]></c:script>\n" +
  "            <c:choose>\n" +
  "                <when test=\"\u{24}{comp.className == 'io.nop.orm.component.OrmFileComponent'}\">\n" +
  "                    <prop name=\"\u{24}{comp.name}FileStatus\" displayName=\"\u{24}{comp.displayName}\"\n" +
  "                          mapToProp=\"\u{24}{comp.name}.fileStatus\"\n" +
  "                          i18n-en:displayName=\"\u{24}{comp['i18n-en:displayName']}\" internal=\"true\"\n" +
  "                          lazy=\"\u{24}{comp.tagSet?.contains('eager')?false:true}\"\n" +
  "                          published=\"\u{24}{comp.tagSet?.contains('not-pub') ? false : null}\">\n" +
  "                        <schema type=\"io.nop.api.core.beans.file.FileStatusBean\"/>\n" +
  "                    </prop>\n" +
  "                </when>\n" +
  "                <when test=\"\u{24}{comp.className == 'io.nop.orm.component.OrmFileListComponent'}\">\n" +
  "                    <prop name=\"\u{24}{comp.name}FileStatusList\" displayName=\"\u{24}{comp.displayName}\"\n" +
  "                          mapToProp=\"\u{24}{comp.name}.fileStatusList\"\n" +
  "                          i18n-en:displayName=\"\u{24}{comp['i18n-en:displayName']}\" internal=\"true\"\n" +
  "                          lazy=\"\u{24}{comp.tagSet?.contains('eager')?false:true}\"\n" +
  "                          published=\"\u{24}{comp.tagSet?.contains('not-pub') ? false : null}\">\n" +
  "                        <schema type=\"List&lt;io.nop.api.core.beans.file.FileStatusBean>\"/>\n" +
  "                    </prop>\n" +
  "                </when>\n" +
  "                <otherwise>\n" +
  "                    <prop name=\"\u{24}{comp.name}\" displayName=\"\u{24}{comp.displayName}\"\n" +
  "                          i18n-en:displayName=\"\u{24}{comp['i18n-en:displayName']}\" tagSet=\"\u{24}{_.join(comp.tagSet,',')}\"\n" +
  "                          ext:kind=\"component\" internal=\"true\" ui:control=\"\u{24}{comp['ui:control']}\"\n" +
  "                          insertable=\"\u{24}{insertable}\" updatable=\"\u{24}{updatable}\"\n" +
  "                          mandatory=\"\u{24}{comp.mandatory || null}\" lazy=\"\u{24}{comp.tagSet?.contains('eager')?false:true}\"\n" +
  "                          published=\"\u{24}{comp.tagSet?.contains('not-pub') ? false : null}\">\n" +
  "                        <schema type=\"\u{24}{comp.javaTypeName}\"/>\n" +
  "                    </prop>\n" +
  "                </otherwise>\n" +
  "            </c:choose>\n" +
  "        </c:for>\n" +
  "\n" +
  "        <c:for var=\"alias\" items=\"\u{24}{entityModel.aliases}\">\n" +
  "            <c:script>if(alias.tagSet?.contains('no-meta')) continue;\n" +
  "                const insertable = alias.tagSet?.contains('edit');\n" +
  "                const updatable = alias.tagSet?.contains('edit');\n" +
  "            </c:script>\n" +
  "            <prop name=\"\u{24}{alias.name}\" displayName=\"\u{24}{alias.displayName}\"\n" +
  "                  i18n-en:displayName=\"\u{24}{alias['i18n-en:displayName']}\" tagSet=\"\u{24}{_.join(alias.tagSet,',')}\"\n" +
  "                  ext:kind=\"alias\" internal=\"\u{24}{alias.tagSet?.contains('sys')}\" ui:control=\"\u{24}{alias['ui:control']}\"\n" +
  "                  insertable=\"\u{24}{insertable}\" updatable=\"\u{24}{updatable}\"\n" +
  "                  mandatory=\"\u{24}{alias.mandatory || null}\" lazy=\"\u{24}{alias.tagSet?.contains('eager')?false:true}\"\n" +
  "                  published=\"\u{24}{alias.tagSet?.contains('not-pub') ? false : null}\">\n" +
  "                <schema type=\"\u{24}{alias.javaTypeName}\"/>\n" +
  "            </prop>\n" +
  "        </c:for>\n" +
  "\n" +
  "        <c:for var=\"rel\" items=\"\u{24}{entityModel.relations}\">\n" +
  "            <c:script><![CDATA[\n" +
  "                import io.nop.orm.support.OrmMappingTableMeta\n" +
  "\n" +
  "                if(rel.tagSet?.contains('not-gen')) continue;\n" +
  "\n" +
  "                if(!OrmMappingTableMeta.isMappingTable(rel.refEntityModel))\n" +
  "                   continue;\n" +
  "\n" +
  "                const mappingMeta = new OrmMappingTableMeta(rel.refEntityModel);\n" +
  "\n" +
  "                const mappingPropInfo = mappingMeta.getMappingPropInfo(rel);\n" +
  "                const tagSet = mappingPropInfo?.tagSet || rel.tagSet;\n" +
  "                const insertable = tagSet?.contains('insertable');\n" +
  "                const updatable = tagSet?.contains('updatable');\n" +
  "                const published = tagSet?.contains('pub') ? null : false;\n" +
  "\n" +
  "            ]]></c:script>\n" +
  "            <prop name=\"\u{24}{mappingPropInfo.propName}\" displayName=\"\u{24}{mappingPropInfo.displayName}\"\n" +
  "                  i18n-en:displayName=\"\u{24}{mappingPropInfo.enDisplayName}\" published=\"\u{24}{published}\"\n" +
  "                  insertable=\"\u{24}{insertable}\" updatable=\"\u{24}{updatable}\" tagSet=\"\u{24}{tagSet?.join(',')}\"\n" +
  "                  biz:moduleId=\"\u{24}{mappingPropInfo.bizModuleId}\" depends=\"~\u{24}{rel.name}\"\n" +
  "                  xpl:if=\"mappingPropInfo\" internal=\"true\" lazy=\"true\">\n" +
  "                <c:iif test=\"\u{24}{mappingPropInfo.toMany}\">\n" +
  "                    <c:unit>\n" +
  "                        <schema>\n" +
  "                            <item bizObjName=\"\u{24}{mappingPropInfo.bizObjName}\"/>\n" +
  "                        </schema>\n" +
  "                        <getter><![CDATA[\n" +
  "                            import io.nop.orm.support.OrmEntityHelper;\n" +
  "                            return OrmEntityHelper.getRefProps(\n" +
  "                                entity[\"\u{24}{rel.name}\"], \"\u{24}{mappingPropInfo.refPropNameInMappingTable}\");\n" +
  "                        ]]></getter>\n" +
  "                    </c:unit>\n" +
  "                    <c:unit>\n" +
  "                        <schema bizObjName=\"\u{24}{mappingPropInfo.bizObjName}\"/>\n" +
  "                        <c:unit xpl:ignoreTag=\"true\"><![CDATA[\n" +
  "                            import io.nop.orm.support.OrmEntityHelper;\n" +
  "                            return OrmEntityHelper.getPropFromSingleton(\n" +
  "                                 entity[\"\u{24}{rel.name}\"], \"\u{24}{mappingPropInfo.refPropNameInMappingTable}\");\n" +
  "                        ]]></c:unit>\n" +
  "                    </c:unit>\n" +
  "                </c:iif>\n" +
  "            </prop>\n" +
  "\n" +
  "            <prop name=\"\u{24}{mappingPropInfo.mappingIdProp}\" displayName=\"\u{24}{mappingPropInfo.displayName}\"\n" +
  "                  i18n-en:displayName=\"\u{24}{mappingPropInfo.enDisplayName}\" published=\"\u{24}{published}\"\n" +
  "                  insertable=\"\u{24}{insertable}\" updatable=\"\u{24}{updatable}\"\n" +
  "                  graphql:labelProp=\"\u{24}{mappingPropInfo.mappingLabelProp}\" lazy=\"true\"\n" +
  "                  ui:pickerUrl=\"/\u{24}{moduleId}/pages/\u{24}{mappingPropInfo.bizObjName}/picker.page.yaml\" ui:refLabelProp=\"\u{24}{mappingPropInfo.refLabelProp}\"\n" +
  "                  xpl:if=\"mappingPropInfo\" internal=\"true\" depends=\"~\u{24}{rel.name}\">\n" +
  "                <c:iif test=\"\u{24}{mappingPropInfo.toMany}\">\n" +
  "                    <c:unit>\n" +
  "                        <schema type=\"List&lt;String>\" domain=\"ref-ids\"/>\n" +
  "                        <getter><![CDATA[\n" +
  "                            import io.nop.orm.support.OrmEntityHelper;\n" +
  "                            return OrmEntityHelper.getRefIds(\n" +
  "                                 entity[\"\u{24}{rel.name}\"], \"\u{24}{mappingPropInfo.refPropNameInMappingTable}\");\n" +
  "                        ]]></getter>\n" +
  "                        <setter><![CDATA[\n" +
  "                            import io.nop.orm.support.OrmEntityHelper;\n" +
  "                            OrmEntityHelper.setRefIds(\n" +
  "                                 entity[\"\u{24}{rel.name}\"], \"\u{24}{mappingPropInfo.refPropNameInMappingTable}\",value);\n" +
  "                        ]]></setter>\n" +
  "                    </c:unit>\n" +
  "                    <c:unit>\n" +
  "                        <schema type=\"String\" domain=\"ref-id\"/>\n" +
  "                        <getter><![CDATA[\n" +
  "                            import io.nop.orm.support.OrmEntityHelper;\n" +
  "                            return OrmEntityHelper.getRefIdFromSingleton(\n" +
  "                                 entity[\"\u{24}{rel.name}\"], \"\u{24}{mappingPropInfo.refPropNameInMappingTable}\");\n" +
  "                        ]]></getter>\n" +
  "                        <setter><![CDATA[\n" +
  "                            import io.nop.orm.support.OrmEntityHelper;\n" +
  "                            OrmEntityHelper.setRefIdFromSingleton(\n" +
  "                                 entity[\"\u{24}{rel.name}\"], \"\u{24}{mappingPropInfo.refPropNameInMappingTable}\",value);\n" +
  "                        ]]></setter>\n" +
  "                    </c:unit>\n" +
  "                </c:iif>\n" +
  "            </prop>\n" +
  "\n" +
  "            <prop name=\"\u{24}{mappingPropInfo.mappingLabelProp}\" displayName=\"\u{24}{mappingPropInfo.displayName}\"\n" +
  "                  i18n-en:displayName=\"\u{24}{mappingPropInfo.enDisplayName}\" published=\"\u{24}{published}\"\n" +
  "                  xpl:if=\"mappingPropInfo\" internal=\"true\" depends=\"~\u{24}{rel.name}\" lazy=\"true\">\n" +
  "                <schema type=\"String\" />\n" +
  "                <getter><![CDATA[\n" +
  "                    import io.nop.orm.support.OrmEntityHelper;\n" +
  "                    return OrmEntityHelper.getLabelForRefProps(\n" +
  "                         entity[\"\u{24}{rel.name}\"], \"\u{24}{mappingPropInfo.refPropNameInMappingTable}\");\n" +
  "                ]]></getter>\n" +
  "            </prop>\n" +
  "\n" +
  "        </c:for>\n" +
  "    </props>\n" +
  "\n" +
  "    <meta-gen:GenMetaExt entityModel=\"\u{24}{entityModel}\" xpl:lib=\"/nop/codegen/xlib/meta-gen.xlib\"/>\n" +
  "</meta>\n" +
  ""

///|
///文本常量 xgen_text_61
let xgen_text_61 : String = "<meta x:schema=\"/nop/schema/xmeta.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      x:extends=\"\u{24}{deltaDir?'super,' + deltaDir+'/': ''}_\u{24}{entityModel.shortName}.xmeta\">\n" +
  "    <props/>\n" +
  "</meta>"

///|
///文本常量 xgen_text_62
let xgen_text_62 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<project xmlns=\"http://maven.apache.org/POM/4.0.0\" xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "         xsi:schemaLocation=\"http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd\">\n" +
  "\n" +
  "    <parent>\n" +
  "        <artifactId>nop-entropy</artifactId>\n" +
  "        <groupId>io.github.entropy-cloud</groupId>\n" +
  "        <version>2.0.0-SNAPSHOT</version>\n" +
  "        <relativePath></relativePath>\n" +
  "    </parent>\n" +
  "\n" +
  "    <modelVersion>4.0.0</modelVersion>\n" +
  "\n" +
  "    <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-dao</artifactId>\n" +
  "    <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "\n" +
  "    <dependencies>\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-api-core</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-orm</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-sys-dao</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-config</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-ioc</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-autotest-junit</artifactId>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>org.junit.jupiter</groupId>\n" +
  "            <artifactId>junit-jupiter</artifactId>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>org.junit.jupiter</groupId>\n" +
  "            <artifactId>junit-jupiter-params</artifactId>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>com.h2database</groupId>\n" +
  "            <artifactId>h2</artifactId>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>com.mysql</groupId>\n" +
  "            <artifactId>mysql-connector-j</artifactId>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "    </dependencies>\n" +
  "</project>"

///|
///文本常量 xgen_text_63
let xgen_text_63 : String = "<c:unit xpl:outputMode=\"text\">package \u{24}{entityModel.classPackageName}._gen;\n" +
  "\n" +
  "import io.nop.orm.model.IEntityModel;\n" +
  "import io.nop.orm.support.\u{24}{entityModel.kvTable ? 'AbstractOrmKeyValueTable' : 'DynamicOrmEntity'};\n" +
  "import io.nop.orm.support.OrmEntitySet; //NOPMD - suppressed UnusedImports - Auto Gen Code\n" +
  "import io.nop.orm.IOrmEntitySet; //NOPMD - suppressed UnusedImports - Auto Gen Code\n" +
  "<c:if test=\"\u{24}{entityModel.columns.some(col => col.domain === 'compactExt')}\">import io.nop.orm.support.IOrmCompactExtFieldSupport;</c:if>\n" +
  "import io.nop.api.core.convert.ConvertHelper;\n" +
  "import java.util.Map;\n" +
  "import java.util.HashMap;\n" +
  "import java.util.Arrays;\n" +
  "import java.util.List;\n" +
  "\n" +
  "import \u{24}{entityModel.classPackageName}.\u{24}{entityModel.simpleClassName};\n" +
  "\n" +
  "// tell cpd to start ignoring code - CPD-OFF\n" +
  "/**\n" +
  " *  \u{24}{entityModel.displayName}: \u{24}{entityModel.tableName}\n" +
  " */\n" +
  "@SuppressWarnings({\"PMD.UselessOverridingMethod\",\"PMD.UnusedLocalVariable\",\"java:S3008\",\"java:S1602\",\"java:S1128\",\"java:S1161\",\n" +
  "        \"PMD.UnnecessaryFullyQualifiedName\",\"PMD.EmptyControlStatement\",\"java:S116\",\"java:S115\",\"java:S101\",\"java:S3776\"})\n" +
  "public class _\u{24}{entityModel.simpleClassName} extends \u{24}{entityModel['ext:baseClass'] ||  (entityModel.kvTable ? 'AbstractOrmKeyValueTable' : 'DynamicOrmEntity')}<c:if test=\"\u{24}{entityModel.columns.some(col => col.domain === 'compactExt')}\"> implements IOrmCompactExtFieldSupport</c:if>{\n" +
  "    <c:for var=\"col\" items=\"\u{24}{entityModel.columns}\">\n" +
  "        <c:script> if(col.notGenCode) continue</c:script>\n" +
  "    /* \u{24}{col.displayName}: \u{24}{col.code} \u{24}{col.stdSqlType} */\n" +
  "    public static final String PROP_NAME_\u{24}{col.name} = \"\u{24}{col.name}\";\n" +
  "    public static final int PROP_ID_\u{24}{col.name} = \u{24}{col.propId};\n" +
  "    </c:for>\n" +
  "\n" +
  "    private static int _PROP_ID_BOUND = \u{24}{entityModel.propIdBound};\n" +
  "\n" +
  "    <c:for var=\"rel\" items=\"\u{24}{entityModel.relations}\">\n" +
  "    <c:script> if(rel.notGenCode) continue</c:script>\n" +
  "    /* relation: \u{24}{rel.displayName} */\n" +
  "    public static final String PROP_NAME_\u{24}{rel.name} = \"\u{24}{rel.name}\";\n" +
  "    </c:for>\n" +
  "\n" +
  "    <c:for var=\"alias\" items=\"\u{24}{entityModel.aliases}\">\n" +
  "    <c:script> if(alias.notGenCode) continue</c:script>\n" +
  "    /* alias: \u{24}{alias.propPath} \u{24}{alias.displayName} */\n" +
  "    public static final String PROP_NAME_\u{24}{alias.name} = \"\u{24}{alias.name}\";\n" +
  "    </c:for>\n" +
  "\n" +
  "    <c:for var=\"prop\" items=\"\u{24}{entityModel.computes}\">\n" +
  "    <c:script> if(prop.notGenCode) continue</c:script>\n" +
  "    /* compute: \u{24}{prop.displayName} */\n" +
  "    public static final String PROP_NAME_\u{24}{prop.name} = \"\u{24}{prop.name}\";\n" +
  "    </c:for>\n" +
  "\n" +
  "    <c:for var=\"prop\" items=\"\u{24}{entityModel.components}\">\n" +
  "    <c:script> if(prop.notGenCode) continue</c:script>\n" +
  "    /* component: \u{24}{prop.displayName} */\n" +
  "    public static final String PROP_NAME_\u{24}{prop.name} = \"\u{24}{prop.name}\";\n" +
  "    </c:for>\n" +
  "\n" +
  "    protected static final List&lt;String> PK_PROP_NAMES = Arrays.asList(\u{24}{entityModel.pkColumns.map(col=>'PROP_NAME_'+col.name).join(',')});\n" +
  "    protected static final int[] PK_PROP_IDS = new int[]{\u{24}{entityModel.pkColumns.map(col=>'PROP_ID_'+col.name).join(',')}};\n" +
  "\n" +
  "    private static final String[] PROP_ID_TO_NAME = new String[\u{24}{entityModel.propIdBound}];\n" +
  "    private static final Map&lt;String,Integer> PROP_NAME_TO_ID = new HashMap&lt;>();\n" +
  "    static{\n" +
  "      <c:for var=\"col\" items=\"\u{24}{entityModel.columns}\">\n" +
  "      <c:script> if(col.notGenCode) continue</c:script>\n" +
  "          PROP_ID_TO_NAME[PROP_ID_\u{24}{col.name}] = PROP_NAME_\u{24}{col.name};\n" +
  "          PROP_NAME_TO_ID.put(PROP_NAME_\u{24}{col.name}, PROP_ID_\u{24}{col.name});\n" +
  "      </c:for>\n" +
  "    }\n" +
  "\n" +
  "    <c:for var=\"col\" items=\"\u{24}{entityModel.columns}\">\n" +
  "    <c:script> if(col.notGenCode) continue</c:script>\n" +
  "    /* \u{24}{col.displayName}: \u{24}{col.code} */\n" +
  "    private \u{24}{col.javaClassName} _\u{24}{col.name};\n" +
  "    </c:for>\n" +
  "\n" +
  "    public _\u{24}{entityModel.simpleClassName}(){\n" +
  "        // for debug\n" +
  "    }\n" +
  "\n" +
  "    protected \u{24}{entityModel.simpleClassName} newInstance(){\n" +
  "        \u{24}{entityModel.simpleClassName} entity = new \u{24}{entityModel.simpleClassName}();\n" +
  "        entity.orm_attach(orm_enhancer());\n" +
  "        entity.orm_entityModel(orm_entityModel());\n" +
  "        return entity;\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public \u{24}{entityModel.simpleClassName} cloneInstance() {\n" +
  "        \u{24}{entityModel.simpleClassName} entity = newInstance();\n" +
  "        orm_forEachInitedProp((value, propId) -> {\n" +
  "            entity.orm_propValue(propId,value);\n" +
  "        });\n" +
  "        return entity;\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public String orm_entityName() {\n" +
  "      // 如果存在实体模型对象，则以模型对象上的设置为准\n" +
  "      IEntityModel entityModel = orm_entityModel();\n" +
  "      if(entityModel != null)\n" +
  "          return entityModel.getName();\n" +
  "      return \"\u{24}{entityModel.name}\";\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public int orm_propIdBound(){\n" +
  "      IEntityModel entityModel = orm_entityModel();\n" +
  "      if(entityModel != null)\n" +
  "          return entityModel.getPropIdBound();\n" +
  "      return _PROP_ID_BOUND;\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public Object orm_id() {\n" +
  "    <c:choose>\n" +
  "     <when test=\"\u{24}{entityModel.compositePk}\">\n" +
  "        return buildCompositeId(PK_PROP_NAMES,PK_PROP_IDS);\n" +
  "     </when>\n" +
  "     <otherwise>\n" +
  "        return buildSimpleId(PROP_ID_\u{24}{entityModel.idProp.name});\n" +
  "     </otherwise>\n" +
  "    </c:choose>\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public boolean orm_isPrimary(int propId) {\n" +
  "        <c:choose>\n" +
  "          <when test=\"\u{24}{entityModel.compositePk}\">\n" +
  "            return \u{24}{entityModel.pkColumns.map(col=> 'propId == PROP_ID_'+col.name).join(\" || \")};\n" +
  "          </when>\n" +
  "          <otherwise>\n" +
  "            return propId == PROP_ID_\u{24}{entityModel.idProp.name};\n" +
  "          </otherwise>\n" +
  "        </c:choose>\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public String orm_propName(int propId) {\n" +
  "        if(propId >= PROP_ID_TO_NAME.length)\n" +
  "            return super.orm_propName(propId);\n" +
  "        String propName = PROP_ID_TO_NAME[propId];\n" +
  "        if(propName == null)\n" +
  "           return super.orm_propName(propId);\n" +
  "        return propName;\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public int orm_propId(String propName) {\n" +
  "        Integer propId = PROP_NAME_TO_ID.get(propName);\n" +
  "        if(propId == null)\n" +
  "            return super.orm_propId(propName);\n" +
  "        return propId;\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public Object orm_propValue(int propId) {\n" +
  "        switch(propId){\n" +
  "        <c:for var=\"col\" items=\"\u{24}{entityModel.columns}\">\n" +
  "        <c:script> if(col.notGenCode) continue</c:script>\n" +
  "            case PROP_ID_\u{24}{col.name}:\n" +
  "               return \u{24}{col.name.\u{24}methodGet()}();\n" +
  "        </c:for>\n" +
  "           default:\n" +
  "              return super.orm_propValue(propId);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    <c:script>\n" +
  "      function getConvertMethod(type){\n" +
  "         if(type == 'io.nop.commons.bytes.ByteString')\n" +
  "            return 'io.nop.commons.bytes.ByteString.from';\n" +
  "         if(type == 'io.nop.commons.type.GeometryObject')\n" +
  "            return 'io.nop.orm.geo.util.GeometryObjectHelper.toGeometryObject';\n" +
  "         return 'ConvertHelper.to' + type.\u{24}lastPart('.');\n" +
  "      }\n" +
  "    </c:script>\n" +
  "\n" +
  "    @Override\n" +
  "    public void orm_propValue(int propId, Object value){\n" +
  "        switch(propId){\n" +
  "        <c:for var=\"col\" items=\"\u{24}{entityModel.columns}\">\n" +
  "        <c:script> if(col.notGenCode) continue</c:script>\n" +
  "            case PROP_ID_\u{24}{col.name}:{\n" +
  "               \u{24}{col.javaClassName} typedValue = null;\n" +
  "               if(value != null){\n" +
  "                   typedValue = \u{24}{getConvertMethod(col.javaClassName)}(value,\n" +
  "                       err-> newTypeConversionError(PROP_NAME_\u{24}{col.name}));\n" +
  "               }\n" +
  "               \u{24}{col.name.\u{24}methodSet()}(typedValue);\n" +
  "               break;\n" +
  "            }\n" +
  "        </c:for>\n" +
  "           default:\n" +
  "              super.orm_propValue(propId,value);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public void orm_internalSet(int propId, Object value) {\n" +
  "        switch(propId){\n" +
  "        <c:for var=\"col\" items=\"\u{24}{entityModel.columns}\">\n" +
  "        <c:script> if(col.notGenCode) continue</c:script>\n" +
  "            case PROP_ID_\u{24}{col.name}:{\n" +
  "               onInitProp(propId);\n" +
  "               this._\u{24}{col.name} = (\u{24}{col.javaClassName})value;\n" +
  "               <c:if test=\"\u{24}{col.primary}\">orm_id(); // 如果是设置主键字段，则触发watcher</c:if>\n" +
  "               break;\n" +
  "            }\n" +
  "        </c:for>\n" +
  "           default:\n" +
  "              super.orm_internalSet(propId,value);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    <c:for var=\"col\" items=\"\u{24}{entityModel.columns}\">\n" +
  "    <c:script> if(col.notGenCode) continue</c:script>\n" +
  "    /**\n" +
  "     * \u{24}{col.displayName}: \u{24}{col.code}\n" +
  "     */\n" +
  "    public final \u{24}{col.javaClassName} \u{24}{col.name.\u{24}methodGet()}(){\n" +
  "         onPropGet(PROP_ID_\u{24}{col.name});\n" +
  "         return _\u{24}{col.name};\n" +
  "    }\n" +
  "\n" +
  "    /**\n" +
  "     * \u{24}{col.displayName}: \u{24}{col.code}\n" +
  "     */\n" +
  "    public final void \u{24}{col.name.\u{24}methodSet()}(\u{24}{col.javaClassName} value){\n" +
  "        if(onPropSet(PROP_ID_\u{24}{col.name},value)){\n" +
  "            this._\u{24}{col.name} = value;\n" +
  "            internalClearRefs(PROP_ID_\u{24}{col.name});\n" +
  "            <c:if test=\"\u{24}{col.primary}\">orm_id();</c:if>\n" +
  "        }\n" +
  "    }\n" +
  "    </c:for>\n" +
  "\n" +
  "<c:for var=\"rel\" items=\"\u{24}{entityModel.relations}\">\n" +
  "<c:script> if(rel.notGenCode) continue</c:script>\n" +
  "    <c:choose>\n" +
  "       <when test=\"\u{24}{rel.toOneRelation}\">\n" +
  "    /**\n" +
  "     * \u{24}{rel.displayName}\n" +
  "     */\n" +
  "    public final \u{24}{rel.refEntityModel.className} \u{24}{rel.name.\u{24}methodGet()}(){\n" +
  "       return (\u{24}{rel.refEntityModel.className})internalGetRefEntity(PROP_NAME_\u{24}{rel.name});\n" +
  "    }\n" +
  "\n" +
  "    public final void \u{24}{rel.name.\u{24}methodSet()}(\u{24}{rel.refEntityModel.className} refEntity){\n" +
  "   <c:choose>\n" +
  "        <when test=\"\u{24}{rel.oneToOne and rel.reverseDepends}\">\n" +
  "            internalSetReverseRefEntity(PROP_NAME_\u{24}{rel.name}, refEntity, ()->{\n" +
  "            <c:for var=\"join\" items=\"\u{24}{rel.join}\">\n" +
  "                <c:if test=\"\u{24}{join.rightProp}\">\n" +
  "                    <c:choose>\n" +
  "                        <when test=\"\u{24}{join.leftType == join.rightType}\">\n" +
  "                            refEntity.\u{24}{join.rightProp.\u{24}methodSet()}(\u{24}{join.leftProp? 'this.'+join.leftProp.\u{24}methodGet()+'()'\n" +
  "                                            : \u{24}JSON.stringify(join.leftValue)});\n" +
  "                        </when>\n" +
  "                        <otherwise>\n" +
  "                            refEntity.orm_propValue(\u{24}{rel.refEntityModel.name}.PROP_ID_\u{24}{join.rightProp},\n" +
  "                            \u{24}{join.leftProp? 'this.'+join.leftProp.\u{24}methodGet()+'()': \u{24}JSON.stringify(join.leftValue)});\n" +
  "                        </otherwise>\n" +
  "                    </c:choose>\n" +
  "                </c:if>\n" +
  "            </c:for>\n" +
  "            });\n" +
  "        </when>\n" +
  "       <otherwise>\n" +
  "           if(refEntity == null){\n" +
  "           <c:for var=\"join\" items=\"\u{24}{rel.join}\">\n" +
  "               <c:if test=\"\u{24}{join.leftProp}\">\n" +
  "                   this.\u{24}{join.leftProp.\u{24}methodSet()}(null);\n" +
  "               </c:if>\n" +
  "           </c:for>\n" +
  "           }else{\n" +
  "           internalSetRefEntity(PROP_NAME_\u{24}{rel.name}, refEntity,()->{\n" +
  "           <c:for var=\"join\" items=\"\u{24}{rel.join}\">\n" +
  "               <c:if test=\"\u{24}{join.leftProp}\">\n" +
  "                   <c:choose>\n" +
  "                       <when test=\"\u{24}{join.leftType == join.rightType}\">\n" +
  "                           this.\u{24}{join.leftProp.\u{24}methodSet()}(\u{24}{join.rightProp? 'refEntity.'+join.rightProp.\u{24}methodGet()+'()'\n" +
  "                                           : \u{24}JSON.stringify(join.rightValue)});\n" +
  "                       </when>\n" +
  "                       <otherwise>\n" +
  "                           this.orm_propValue(PROP_ID_\u{24}{join.leftProp},\n" +
  "                           \u{24}{join.rightProp? 'refEntity.'+join.rightProp.\u{24}methodGet()+'()': \u{24}JSON.stringify(join.rightValue)});\n" +
  "                       </otherwise>\n" +
  "                   </c:choose>\n" +
  "               </c:if>\n" +
  "           </c:for>\n" +
  "           });\n" +
  "           }\n" +
  "       </otherwise>\n" +
  "   </c:choose>\n" +
  "    }\n" +
  "       </when>\n" +
  "\n" +
  "       <otherwise>\n" +
  "           <c:script><![CDATA[\n" +
  "               function buildRefEntityParam(rel){\n" +
  "                  if(rel.refEntityModel.name == rel.refEntityModel.className)\n" +
  "                    return rel.refEntityModel.name + '.class';\n" +
  "                  return rel.refEntityModel.className + '.class,\"'+rel.refEntityModel.name+'\"';\n" +
  "               }\n" +
  "\n" +
  "               function buildRefPropName(rel){\n" +
  "                    if(!rel.refPropName) return 'null'\n" +
  "                    if(rel.refEntityModel.name == rel.refEntityModel.className)\n" +
  "                        return rel.refEntityName + '.PROP_NAME_' + rel.refPropName;\n" +
  "                    return rel.refPropName.\u{24}quote()\n" +
  "               }\n" +
  "\n" +
  "               function buildRefKeyProp(rel){\n" +
  "                   if(!rel.keyProp) return 'null';\n" +
  "                    if(rel.refEntityModel.name == rel.refEntityModel.className)\n" +
  "                        return rel.refEntityName + '.PROP_NAME_' + rel.keyProp;\n" +
  "                    return rel.keyProp.\u{24}quote()\n" +
  "               }\n" +
  "           ]]></c:script>\n" +
  "    private final OrmEntitySet&lt;\u{24}{rel.refEntityModel.className}> _\u{24}{rel.name} = new OrmEntitySet&lt;>(this, PROP_NAME_\u{24}{rel.name},\n" +
  "        \u{24}{buildRefPropName(rel)}, \u{24}{buildRefKeyProp(rel)},\u{24}{buildRefEntityParam(rel)});\n" +
  "\n" +
  "    /**\n" +
  "     * \u{24}{rel.displayName}。 refPropName: \u{24}{rel.refPropName}, keyProp: \u{24}{rel.keyProp}\n" +
  "     */\n" +
  "    public final IOrmEntitySet&lt;\u{24}{rel.refEntityModel.className}> \u{24}{rel.name.\u{24}methodGet()}(){\n" +
  "       return _\u{24}{rel.name};\n" +
  "    }\n" +
  "       </otherwise>\n" +
  "    </c:choose>\n" +
  "</c:for>\n" +
  "\n" +
  "<c:for var=\"prop\" items=\"\u{24}{entityModel.aliases}\">\n" +
  "<c:script> if(prop.notGenCode) continue</c:script>\n" +
  "   public final \u{24}{prop.type} \u{24}{prop.name.\u{24}methodGet()}(){\n" +
  "      return (\u{24}{prop.type})internalGetAliasValue(\"\u{24}{prop.propPath}\");\n" +
  "   }\n" +
  "\n" +
  "   public void \u{24}{prop.name.\u{24}methodSet()}(\u{24}{prop.type} value){\n" +
  "      internalSetAliasValue(\"\u{24}{prop.propPath}\",value);\n" +
  "   }\n" +
  "</c:for>\n" +
  "\n" +
  "<c:for var=\"prop\" items=\"\u{24}{entityModel.components}\">\n" +
  "<c:script> if(prop.notGenCode) continue</c:script>\n" +
  "   private \u{24}{prop.className} _\u{24}{prop.name};\n" +
  "\n" +
  "   private static Map&lt;String,Integer> COMPONENT_PROP_ID_MAP_\u{24}{prop.name} = new HashMap&lt;>();\n" +
  "   static{\n" +
  "      <c:for var=\"compProp\" items=\"\u{24}{prop.props}\">\n" +
  "         COMPONENT_PROP_ID_MAP_\u{24}{prop.name}.put(\u{24}{prop.className}.PROP_NAME_\u{24}{compProp.name},PROP_ID_\u{24}{compProp.column});\n" +
  "      </c:for>\n" +
  "   }\n" +
  "\n" +
  "   public final \u{24}{prop.className} \u{24}{prop.name.\u{24}methodGet()}(){\n" +
  "      if(_\u{24}{prop.name} == null){\n" +
  "          _\u{24}{prop.name} = new \u{24}{prop.className}();\n" +
  "          _\u{24}{prop.name}.bindToEntity(this, COMPONENT_PROP_ID_MAP_\u{24}{prop.name});\n" +
  "      }\n" +
  "      return _\u{24}{prop.name};\n" +
  "   }\n" +
  "</c:for>\n" +
  "<c:for var=\"rel\" items=\"\u{24}{entityModel.relations}\">\n" +
  "    <c:script><![CDATA[\n" +
  "         import io.nop.orm.support.OrmMappingTableMeta\n" +
  "\n" +
  "        if(rel.notGenCode) continue;\n" +
  "\n" +
  "        if(!OrmMappingTableMeta.isMappingTable(rel.refEntityModel))\n" +
  "           continue;\n" +
  "\n" +
  "        const mappingMeta = new OrmMappingTableMeta(rel.refEntityModel);\n" +
  "\n" +
  "        const mappingPropInfo = mappingMeta.getMappingPropInfo(rel);\n" +
  "        if(!mappingPropInfo) continue;\n" +
  "    ]]></c:script>\n" +
  "    <c:if test=\"\u{24}{mappingPropInfo and !mappingPropInfo.toMany}\"><![CDATA[\n" +
  "        public final \u{24}{mappingPropInfo.refClassName} \u{24}{mappingInfo.propName.\u{24}methodGet()}(){\n" +
  "            return (\u{24}{mappingPropInfo.refClassName})io.nop.orm.support.OrmEntityHelper.getPropFromSingleton(\u{24}{rel.name.\u{24}methodGet()}(),\"\u{24}{mappingPropInfo.refPropNameInMappingTable}\");\n" +
  "        }\n" +
  "\n" +
  "        public final String \u{24}{mappingPropInfo.mappingIdProp.\u{24}methodGet()}(){\n" +
  "            return io.nop.orm.support.OrmEntityHelper.getRefIdFromSingleton(\u{24}{rel.name.\u{24}methodGet()}(),\"\u{24}{mappingPropInfo.refPropNameInMappingTable}\");\n" +
  "        }\n" +
  "\n" +
  "        public void \u{24}{mappingPropInfo.mappingIdProp.\u{24}methodSet()}(String value){\n" +
  "            io.nop.orm.support.OrmEntityHelper.setRefIdFromSingleton(\u{24}{rel.name.\u{24}methodGet()}(),\"\u{24}{mappingPropInfo.refPropNameInMappingTable}\",value);\n" +
  "        }\n" +
  "    ]]></c:if>\n" +
  "\n" +
  "    <c:if test=\"\u{24}{mappingPropInfo and mappingPropInfo.toMany}\"><![CDATA[\n" +
  "        public final List<\u{24}{mappingPropInfo.refClassName}> \u{24}{mappingPropInfo.propName.\u{24}methodGet()}(){\n" +
  "            return (List<\u{24}{mappingPropInfo.refClassName}>)io.nop.orm.support.OrmEntityHelper.getRefProps(\u{24}{rel.name.\u{24}methodGet()}(),\"\u{24}{mappingPropInfo.refPropNameInMappingTable}\");\n" +
  "        }\n" +
  "\n" +
  "        public final List<String> \u{24}{mappingPropInfo.mappingIdProp.\u{24}methodGet()}(){\n" +
  "            return io.nop.orm.support.OrmEntityHelper.getRefIds(\u{24}{rel.name.\u{24}methodGet()}(),\"\u{24}{mappingPropInfo.refPropNameInMappingTable}\");\n" +
  "        }\n" +
  "\n" +
  "        public void \u{24}{mappingPropInfo.mappingIdProp.\u{24}methodSet()}(List<String> value){\n" +
  "            io.nop.orm.support.OrmEntityHelper.setRefIds(\u{24}{rel.name.\u{24}methodGet()}(),\"\u{24}{mappingPropInfo.refPropNameInMappingTable}\",value);\n" +
  "        }\n" +
  "    ]]></c:if>\n" +
  "\n" +
  "    public final String \u{24}{mappingPropInfo.mappingLabelProp.\u{24}methodGet()}(){\n" +
  "        return io.nop.orm.support.OrmEntityHelper.getLabelForRefProps(\u{24}{rel.name.\u{24}methodGet()}(),\"\u{24}{mappingPropInfo.refPropNameInMappingTable}\");\n" +
  "    }\n" +
  "\n" +
  "</c:for>\n" +
  "}\n" +
  "// resume CPD analysis - CPD-ON\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_64
let xgen_text_64 : String = "<c:unit xpl:outputMode=\"text\">package \u{24}{entityModel.classPackageName}._gen;\n" +
  "\n" +
  "import io.nop.orm.support.OrmCompositePk;\n" +
  "import \u{24}{entityModel.classPackageName}.\u{24}{entityModel.simpleClassName};\n" +
  "\n" +
  "/**\n" +
  " * 用于生成复合主键的帮助类\n" +
  " */\n" +
  "@SuppressWarnings({\"PMD.UnnecessaryFullyQualifiedName\"})\n" +
  "public class \u{24}{entityModel.simpleClassName}PkBuilder{\n" +
  "    private Object[] values = new Object[\u{24}{entityModel.pkColumns.size()}];\n" +
  "\n" +
  "   <c:for var=\"col\" items=\"\u{24}{entityModel.pkColumns}\" index=\"index\">\n" +
  "    public \u{24}{entityModel.simpleClassName}PkBuilder \u{24}{col.name.\u{24}methodSet()}(\u{24}{col.javaClassName} value){\n" +
  "        this.values[\u{24}{index}] = value;\n" +
  "        return this;\n" +
  "    }\n" +
  "   </c:for>\n" +
  "\n" +
  "    public OrmCompositePk build(){\n" +
  "        return OrmCompositePk.buildNotNull(\u{24}{entityModel.simpleClassName}.PK_PROP_NAMES,values);\n" +
  "    }\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_65
let xgen_text_65 : String = "<c:unit xpl:outputMode=\"text\">package \u{24}{entityModel.classPackageName};\n" +
  "\n" +
  "import io.nop.api.core.annotations.biz.BizObjName;\n" +
  "import \u{24}{entityModel.classPackageName}._gen._\u{24}{entityModel.simpleClassName};\n" +
  "<c:if test=\"\u{24}{entityModel.compositePk}\">\n" +
  "import \u{24}{entityModel.classPackageName}._gen.\u{24}{entityModel.simpleClassName}PkBuilder;\n" +
  "</c:if>\n" +
  "\n" +
  "@BizObjName(\"\u{24}{entityModel.shortName}\")\n" +
  "public class \u{24}{entityModel.simpleClassName} extends _\u{24}{entityModel.simpleClassName}{\n" +
  "\n" +
  "<c:if test=\"\u{24}{entityModel.compositePk}\">\n" +
  "    public static \u{24}{entityModel.simpleClassName}PkBuilder newPk(){\n" +
  "        return new \u{24}{entityModel.simpleClassName}PkBuilder();\n" +
  "    }\n" +
  "</c:if>\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_66
let xgen_text_66 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "<c:for var=\"entity\" items=\"\u{24}{codeGenModel.entities}\">\n" +
  "class \u{24}{entity.name.\u{24}simpleClassName()}{\n" +
  "<c:for var=\"col\" items=\"\u{24}{entity.columns}\">\n" +
  "  \u{24}{col.javaClassName.\u{24}simpleClassName()} \u{24}{col.name}; //\u{24}{col.displayName}\n" +
  "</c:for>\n" +
  "<c:for var=\"rel\" items=\"\u{24}{entity.toOneRelations}\">\n" +
  "  \u{24}{rel.refEntityName.\u{24}simpleClassName()} \u{24}{rel.name}; //\u{24}{rel.displayName}\n" +
  "</c:for>\n" +
  "<c:for var=\"rel\" items=\"\u{24}{entity.toManyRelations}\">\n" +
  "  Set&lt;\u{24}{rel.refEntityName.\u{24}simpleClassName()}> \u{24}{rel.name}; //\u{24}{rel.displayName}\n" +
  "</c:for>\n" +
  "}\n" +
  "</c:for>\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_67
let xgen_text_67 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "<c:script>\n" +
  "    import io.nop.core.lang.json.JsonTool;\n" +
  "    import io.nop.core.resource.VirtualFileSystem;\n" +
  "    import io.nop.xlang.xdsl.DslModelHelper;\n" +
  "    import java.util.TreeMap;\n" +
  "\n" +
  "    const root = { site: { resource: new TreeMap() } };\n" +
  "    const resourceMap = root.site.resource;\n" +
  "    const resource = VirtualFileSystem.instance().getResource('/' + moduleId + '/auth/' + moduleName + '.action-auth.xml');\n" +
  "    const actionAuth = resource.exists() ? DslModelHelper.loadDslModelAsJson(resource, false) : null;\n" +
  "\n" +
  "    function addResourceI18n(menu) {\n" +
  "        if (!menu || !menu.id)\n" +
  "            return;\n" +
  "\n" +
  "        const enDisplayName = menu['i18n-en:displayName'] || '';\n" +
  "        resourceMap[menu.id] = {\n" +
  "            displayName: enDisplayName\n" +
  "        };\n" +
  "\n" +
  "        const children = menu.children;\n" +
  "        if (children) {\n" +
  "            for (let child of children) {\n" +
  "                addResourceI18n(child);\n" +
  "            }\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    if (actionAuth) {\n" +
  "        const sites = actionAuth.sites;\n" +
  "        if (sites) {\n" +
  "            for (let site of sites) {\n" +
  "                const menus = site.resources;\n" +
  "                if (!menus)\n" +
  "                    continue;\n" +
  "\n" +
  "                for (let menu of menus) {\n" +
  "                    addResourceI18n(menu);\n" +
  "                }\n" +
  "            }\n" +
  "        }\n" +
  "    }\n" +
  "</c:script>\n" +
  "\n" +
  "<c:unit>\u{24}{JsonTool.serializeToYaml(root)}</c:unit>\n" +
  "\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xgen_text_68
let xgen_text_68 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "\"x:extends\": _\u{24}{moduleName}-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xgen_text_69
let xgen_text_69 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<auth x:schema=\"/nop/schema/action-auth.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:i18n-en=\"i18n-en\"\n" +
  "       xmlns:auth-gen=\"auth-gen\" xmlns:xpl=\"xpl\">\n" +
  "    <c:print>\n" +
  "        <x:post-extends>\n" +
  "            <auth-gen:DefaultActionAuthPostExtends xpl:lib=\"/nop/auth/xlib/auth-gen.xlib\"/>\n" +
  "        </x:post-extends>\n" +
  "    </c:print>\n" +
  "    <site id=\"main\">\n" +
  "        <resource id=\"test-orm-\u{24}{moduleName}\" displayName=\"测试\u{24}{moduleName}\" i18n-en:displayName=\"Test \u{24}{moduleName}\" icon=\"\u{24}{moduleMeta.icon || 'ion:grid-outline'}\" resourceType=\"TOPM\"\n" +
  "                  orderNo=\"10000\" routePath=\"/test-orm-\u{24}{moduleName}\" component=\"layouts/default/index\">\n" +
  "            <children>\n" +
  "                <c:script>\n" +
  "                    let index = 1;\n" +
  "                </c:script>\n" +
  "                <c:for var=\"metaInfo\" items=\"\u{24}{metaInfos}\">\n" +
  "                    <c:script><![CDATA[\n" +
  "                        const objName = metaInfo.objName;\n" +
  "                        const objMeta = metaInfo.objMeta;\n" +
  "                        const enDisplayName = objMeta.getExtProp('i18n-en:displayName') || objMeta['i18n-en:displayName'] || '';\n" +
  "                    ]]></c:script>\n" +
  "                    <c:if test=\"\u{24}{objMeta['ext:model'] == 'orm'}\">\n" +
  "                        <resource id=\"\u{24}{objName}-main\" displayName=\"\u{24}{objMeta.displayName}\" orderNo=\"\u{24}{10000+(index++)}\"\n" +
  "                                  i18n-en:displayName=\"\u{24}{enDisplayName}\"\n" +
  "                                  icon=\"\u{24}{objMeta['ext:icon'] || 'blocks'}\"\n" +
  "                                  component=\"\u{24}{objMeta['ext:web-renderer'] == 'flux' ? 'FLUX': 'AMIS'}\" resourceType=\"SUBM\"\n" +
  "                                  url=\"/\u{24}{moduleId}/pages/\u{24}{objName}/main.page.yaml\">\n" +
  "                            <children>\n" +
  "                                <resource id=\"FNPT:\u{24}{objName}:query\" displayName=\"查询\u{24}{objMeta.displayName}\"\n" +
  "                                          i18n-en:displayName=\"\u{24}{enDisplayName ? 'Query ' + enDisplayName : ''}\"\n" +
  "                                          orderNo=\"\u{24}{10000+(index++)}\" resourceType=\"FNPT\" >\n" +
  "                                    <permissions>\u{24}{objName}:query</permissions>\n" +
  "                                </resource>\n" +
  "                                <resource id=\"FNPT:\u{24}{objName}:mutation\" displayName=\"修改\u{24}{objMeta.displayName}\"\n" +
  "                                          i18n-en:displayName=\"\u{24}{enDisplayName ? 'Modify ' + enDisplayName : ''}\"\n" +
  "                                          orderNo=\"\u{24}{10000+(index++)}\" resourceType=\"FNPT\" >\n" +
  "                                    <permissions>\u{24}{objName}:mutation</permissions>\n" +
  "                                </resource>\n" +
  "                            </children>\n" +
  "                        </resource>\n" +
  "                    </c:if>\n" +
  "                </c:for>\n" +
  "            </children>\n" +
  "        </resource>\n" +
  "    </site>\n" +
  "</auth>\n" +
  ""

///|
///文本常量 xgen_text_70
let xgen_text_70 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<auth x:extends=\"_\u{24}{moduleName}.action-auth.xml\" x:schema=\"/nop/schema/action-auth.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" >\n" +
  "    <site id=\"main\">\n" +
  "    </site>\n" +
  "</auth>"

///|
///文本常量 xgen_text_71
let xgen_text_71 : String = "<view x:schema=\"/nop/schema/xui/xview.xdef\" bizObjName=\"\u{24}{metaInfo.objName}\"\n" +
  "      xmlns:i18n-en=\"i18n-en\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:j=\"j\" xmlns:c=\"c\"\n" +
  "      xmlns:gql=\"gql\" xmlns:view-gen=\"view-gen\" xmlns:xpl=\"xpl\">\n" +
  "    <c:script>\n" +
  "        let objMeta = metaInfo.objMeta;\n" +
  "        let enDisplayName = objMeta.getExtProp('i18n-en:displayName') || objMeta['i18n-en:displayName'] || '';\n" +
  "        let renderer = objMeta.getExtProp('web:renderer') || objMeta['ext:web-renderer'] || '';\n" +
  "    </c:script>\n" +
  "\n" +
  "    <objMeta>\u{24}{objMeta.resourceStdPath()}</objMeta>\n" +
  "    <c:choose>\n" +
  "        <when test=\"\u{24}{renderer == 'flux'}\"><controlLib>/nop/web/xlib/flux-control.xlib</controlLib></when>\n" +
  "        <otherwise><controlLib>/nop/web/xlib/control.xlib</controlLib></otherwise>\n" +
  "    </c:choose>\n" +
  "\n" +
  "    <c:print>\n" +
  "        <x:gen-extends>\n" +
  "            <view-gen:DefaultViewGenExtends xpl:lib=\"/nop/web/xlib/view-gen.xlib\"/>\n" +
  "        </x:gen-extends>\n" +
  "\n" +
  "        <x:post-extends>\n" +
  "            <view-gen:DefaultViewPostExtends xpl:lib=\"/nop/web/xlib/view-gen.xlib\"/>\n" +
  "        </x:post-extends>\n" +
  "    </c:print>\n" +
  "\n" +
  "\n" +
  "    <c:import from=\"/nop/codegen/xlib/web-gen.xlib\"/>\n" +
  "\n" +
  "    <c:script><![CDATA[\n" +
  "      import io.nop.xui.utils.XuiHelper;\n" +
  "\n" +
  "      const allProps = objMeta.props;\n" +
  "      const visibleProps = allProps.filter(prop=> prop.published and !prop.internal and prop.schema?.simpleSchema and !prop['ui:show']?.contains('X'))\n" +
  "      // ui:show=X表示不在界面上显示，ui:show=L表示不在列表中显示。ext:kind不为null时对应component/alias/relation等复杂字段\n" +
  "      const listProps = visibleProps.filter(prop => !prop['ui:show']?.contains('L'))\n" +
  "      const insertableProps = visibleProps.filter(prop=> prop.insertable)\n" +
  "      const editableProps = visibleProps.filter(prop=> prop.updatable || prop.insertable)\n" +
  "      const queryableProps = visibleProps.filter(prop=> prop.queryable and !prop['ui:show']?.contains('Q') and !prop.containsTag('aside'))\n" +
  "      const asideFilterProps = visibleProps.filter(prop=> prop.queryable and !prop['ui:show']?.contains('Q') and prop.containsTag('aside'))\n" +
  "\n" +
  "      const refGridProps = _.first(visibleProps.filter(prop => XuiHelper.getRelationProp(prop,objMeta)?.containsTag('ref-grid')),1)\n" +
  "\n" +
  "      const parentProp = objMeta.tree?.parentProp;\n" +
  "      const childrenProp = objMeta.tree?.childrenProp;\n" +
  "\n" +
  "      // 日志表不支持添加和修改。视图只允许读取\n" +
  "      const supportAdd = !objMeta.containsTag('view') and !objMeta.containsTag('log');\n" +
  "      const supportUpdate = !objMeta.containsTag('view') and !objMeta.containsTag('log');\n" +
  "      const supportDelete = !objMeta.containsTag('view')\n" +
  "      const useAddForm = !supportUpdate or insertableProps.size() != editableProps.size()\n" +
  "    ]]></c:script>\n" +
  "\n" +
  "    <grids>\n" +
  "        <grid id=\"list\" x:abstract=\"true\">\n" +
  "            <cols>\n" +
  "                <c:for var=\"prop\" items=\"\u{24}{visibleProps}\">\n" +
  "                    <c:out escape=\"none\"><![CDATA[<!-- \u{24}{prop.displayName?.\u{24}safeXmlComment()} -->]]></c:out>\n" +
  "                    <col id=\"\u{24}{prop.name}\" mandatory=\"\u{24}{prop.mandatory ? true: null}\" ui:number=\"\u{24}{prop.stdDataType?.numericType?true:null}\"\n" +
  "                         sortable=\"\u{24}{prop.sortable?true:null}\" x:abstract=\"\u{24}{listProps.contains(prop)?null:true}\"/>\n" +
  "                </c:for>\n" +
  "            </cols>\n" +
  "        </grid>\n" +
  "\n" +
  "        <grid id=\"tree-list\" xpl:if=\"objMeta.tree?.childrenProp\" x:prototype=\"list\">\n" +
  "            <selection>\u{24}{objMeta.tree?.childrenProp} @TreeChildren(max:5)</selection>\n" +
  "        </grid>\n" +
  "\n" +
  "        <grid id=\"pick-list\" x:prototype=\"list\" x:abstract=\"true\">\n" +
  "        </grid>\n" +
  "\n" +
  "        <!-- 具有ref-grid标签表示有外键连接，反向会用嵌入子表来表达 -->\n" +
  "        <grid id=\"sub-grid-edit\" x:prototype=\"list\" editMode=\"list-edit\" xpl:if=\"!refGridProps.empty\">\n" +
  "            <cols>\n" +
  "                <c:for var=\"prop\" items=\"\u{24}{visibleProps}\">\n" +
  "                    <col id=\"\u{24}{prop.name}\" x:abstract=\"true\"\n" +
  "                         xpl:if=\"refGridProps.contains(prop) || !editableProps.contains(prop)\"/>\n" +
  "                </c:for>\n" +
  "            </cols>\n" +
  "        </grid>\n" +
  "\n" +
  "        <grid id=\"sub-grid-view\" x:prototype=\"list\" editMode=\"list-view\" xpl:if=\"!refGridProps.empty\">\n" +
  "            <cols>\n" +
  "                <c:for var=\"prop\" items=\"\u{24}{refGridProps}\">\n" +
  "                    <col id=\"\u{24}{prop.name}\" x:abstract=\"true\"/>\n" +
  "                </c:for>\n" +
  "            </cols>\n" +
  "        </grid>\n" +
  "    </grids>\n" +
  "\n" +
  "    <forms>\n" +
  "        <form id=\"view\" editMode=\"view\" title=\"查看-\u{24}{objMeta.displayName}\"\n" +
  "              i18n-en:title=\"\u{24}{enDisplayName ? 'View ' + enDisplayName : ''}\">\n" +
  "            <web-gen:GenLayout props=\"\u{24}{visibleProps}\"/>\n" +
  "        </form>\n" +
  "\n" +
  "        <form id=\"add\" editMode=\"add\"\n" +
  "              title=\"新增-\u{24}{objMeta.displayName}\" i18n-en:title=\"\u{24}{enDisplayName ? 'Add ' + enDisplayName : ''}\"\n" +
  "              xpl:if=\"supportAdd and !useAddForm\" x:prototype=\"edit\">\n" +
  "        </form>\n" +
  "\n" +
  "        <form id=\"add\" editMode=\"add\"\n" +
  "              title=\"新增-\u{24}{objMeta.displayName}\" i18n-en:title=\"\u{24}{enDisplayName ? 'Add ' + enDisplayName : ''}\"\n" +
  "              xpl:if=\"supportAdd and useAddForm\">\n" +
  "            <web-gen:GenLayout props=\"\u{24}{insertableProps}\"/>\n" +
  "        </form>\n" +
  "\n" +
  "        <form id=\"edit\" editMode=\"edit\"\n" +
  "              title=\"编辑-\u{24}{objMeta.displayName}\" i18n-en:title=\"\u{24}{enDisplayName ? 'Edit ' + enDisplayName : ''}\"\n" +
  "              xpl:if=\"supportUpdate\">\n" +
  "            <web-gen:GenLayout props=\"\u{24}{editableProps}\"/>\n" +
  "        </form>\n" +
  "\n" +
  "        <web-gen:GenDefaultQueryForm props=\"\u{24}{queryableProps}\" />\n" +
  "\n" +
  "        <web-gen:GenAsideFilterForm props=\"\u{24}{asideFilterProps}\" />\n" +
  "\n" +
  "        <web-gen:GenBatchUpdateForm supportUpdate=\"\u{24}{supportUpdate}\"/>\n" +
  "    </forms>\n" +
  "\n" +
  "    <pages>\n" +
  "        <crud name=\"view-list\" grid=\"\u{24}{childrenProp ? 'tree-list': 'list'}\" asideFilterForm=\"asideFilter\"\n" +
  "              filterForm=\"query\" x:abstract=\"true\">\n" +
  "            <table autoFillHeight=\"true\" xpl:if=\"!childrenProp\">\n" +
  "                <api url=\"@query:\u{24}{metaInfo.objName}__findPage\" gql:selection=\"{@pageSelection}\"/>\n" +
  "            </table>\n" +
  "\n" +
  "            <table loadDataOnce=\"true\" sortable=\"false\" pager=\"none\" xpl:if=\"childrenProp\">\n" +
  "                <!--\n" +
  "                在url中可以通过{@gql:listSelection}来引用后台根据grid配置生成的字段选择列表\n" +
  "                -->\n" +
  "                <api url=\"@query:\u{24}{metaInfo.objName}__findList?filter_\u{24}{parentProp}=__null\"\n" +
  "                     gql:selection=\"{@listSelection}\"/>\n" +
  "            </table>\n" +
  "        </crud>\n" +
  "\n" +
  "        <crud name=\"main\" grid=\"\u{24}{childrenProp ? 'tree-list': 'list'}\" asideFilterForm=\"asideFilter\" filterForm=\"query\"\n" +
  "              x:abstract=\"true\">\n" +
  "\n" +
  "            <autoGenerateFilter xpl:if=\"objMeta.containsTag('default-query')\" />\n" +
  "\n" +
  "            <table autoFillHeight=\"true\" xpl:if=\"!childrenProp\">\n" +
  "                <api url=\"@query:\u{24}{metaInfo.objName}__findPage\" gql:selection=\"{@pageSelection}\"/>\n" +
  "            </table>\n" +
  "\n" +
  "\n" +
  "            <table loadDataOnce=\"true\" sortable=\"false\" pager=\"none\" xpl:if=\"childrenProp\">\n" +
  "                <!--\n" +
  "                在url中可以通过{@gql:listSelection}来引用后台根据grid配置生成的字段选择列表\n" +
  "                -->\n" +
  "                <api url=\"@query:\u{24}{metaInfo.objName}__findList?filter_\u{24}{parentProp}=__null\"\n" +
  "                     gql:selection=\"{@listSelection}\"/>\n" +
  "            </table>\n" +
  "\n" +
  "            <listActions>\n" +
  "                <action id=\"batch-delete-button\" label=\"@i18n:common.batchDelete\" batch=\"true\"\n" +
  "                        x:abstract=\"\u{24}{supportDelete?null:'true'}\">\n" +
  "                    <api url=\"@mutation:\u{24}{metaInfo.objName}__batchDelete?ids=\u{24}{'\u{24}'}{ids}\"/>\n" +
  "                    <confirmText>@i18n:common.confirmBatchDelete</confirmText>\n" +
  "                </action>\n" +
  "\n" +
  "                <action id=\"add-button\" level=\"primary\" label=\"@i18n:common.add\"\n" +
  "                        icon=\"fa fa-plus pull-left\" xpl:if=\"supportAdd\">\n" +
  "                    <dialog page=\"add\" x:abstract=\"\u{24}{supportAdd?null:'true'}\"/>\n" +
  "                </action>\n" +
  "            </listActions>\n" +
  "\n" +
  "            <rowActions>\n" +
  "                <action id=\"row-view-button\" level=\"primary\" label=\"@i18n:common.view\">\n" +
  "                    <dialog page=\"view\"/>\n" +
  "                </action>\n" +
  "\n" +
  "                <!-- 一般情况下编辑按钮和删除按钮总是放在【更多】下拉选项中，只有明确指定的时候才会直接显示在操作区。\n" +
  "                    所以这里总是设置x:abstract=true。在派生的view模型中可以通过明确指定来继承这里的配置。\n" +
  "                 -->\n" +
  "                <action id=\"row-update-button\" level=\"primary\" label=\"@i18n:common.edit\"\n" +
  "                        x:abstract=\"true\">\n" +
  "                    <dialog page=\"update\"/>\n" +
  "                </action>\n" +
  "\n" +
  "                <action id=\"row-delete-button\" level=\"danger\" label=\"@i18n:common.delete\"\n" +
  "                        x:abstract=\"true\">\n" +
  "                    <api url=\"@mutation:\u{24}{metaInfo.objName}__delete?id=\u{24}{'\u{24}'}{id}\"/>\n" +
  "                    <confirmText>@i18n:common.confirmDelete</confirmText>\n" +
  "                </action>\n" +
  "\n" +
  "                <actionGroup id=\"row-more-button\" label=\"@i18n:common.more\" level=\"primary\"\n" +
  "                             xpl:if=\"supportDelete or supportUpdate\">\n" +
  "\n" +
  "                    <action id=\"row-update-button\" label=\"@i18n:common.edit\"\n" +
  "                            x:abstract=\"\u{24}{supportUpdate?null:'true'}\">\n" +
  "                        <dialog page=\"update\"/>\n" +
  "                    </action>\n" +
  "\n" +
  "                    <action id=\"row-add-child-button\" label=\"@i18n:common.addChild\" xpl:if=\"parentProp\">\n" +
  "                        <dialog page=\"add-child\"/>\n" +
  "                    </action>\n" +
  "\n" +
  "                    <action id=\"row-delete-button\" label=\"@i18n:common.delete\"\n" +
  "                            x:abstract=\"\u{24}{supportDelete?null:'true'}\">\n" +
  "                        <api url=\"@mutation:\u{24}{metaInfo.objName}__delete?id=\u{24}{'\u{24}'}{id}\"/>\n" +
  "                        <confirmText>@i18n:common.confirmDelete</confirmText>\n" +
  "                    </action>\n" +
  "                </actionGroup>\n" +
  "\n" +
  "\n" +
  "            </rowActions>\n" +
  "        </crud>\n" +
  "\n" +
  "        <picker name=\"picker\" grid=\"pick-list\" asideFilterForm=\"asideFilter\"\n" +
  "                filterForm=\"query\" x:abstract=\"true\">\n" +
  "            <!-- picker缺省去除operations按钮 -->\n" +
  "            <table noOperations=\"true\">\n" +
  "                <api url=\"@query:\u{24}{metaInfo.objName}__findPage\" gql:selection=\"{@pageSelection}\"/>\n" +
  "            </table>\n" +
  "        </picker>\n" +
  "\n" +
  "        <simple name=\"add\" form=\"add\" xpl:if=\"supportAdd\">\n" +
  "            <api url=\"@mutation:\u{24}{metaInfo.objName}__save/id\"/>\n" +
  "        </simple>\n" +
  "\n" +
  "        <simple name=\"view\" form=\"view\">\n" +
  "            <initApi url=\"@query:\u{24}{metaInfo.objName}__get?id=\u{24}{'\u{24}'}{id}\" gql:selection=\"{@formSelection}\"/>\n" +
  "        </simple>\n" +
  "\n" +
  "        <simple name=\"update\" form=\"edit\" xpl:if=\"supportUpdate\">\n" +
  "            <initApi url=\"@query:\u{24}{metaInfo.objName}__get?id=\u{24}{'\u{24}'}{id}\" gql:selection=\"{@formSelection}\"/>\n" +
  "            <api url=\"@mutation:\u{24}{metaInfo.objName}__update/id?id=\u{24}{'\u{24}'}{id}\" withFormData=\"true\"/>\n" +
  "        </simple>\n" +
  "\n" +
  "        <simple name=\"add-child\" form=\"add\" xpl:if=\"supportAdd and parentProp\">\n" +
  "            <api url=\"@mutation:\u{24}{metaInfo.objName}__save/id\" withFormData=\"true\"/>\n" +
  "\n" +
  "            <data>\n" +
  "                <_ j:key=\"\u{24}{parentProp}\">\u{24}{'\u{24}'}{id}</_>\n" +
  "            </data>\n" +
  "        </simple>\n" +
  "\n" +
  "    </pages>\n" +
  "</view>\n" +
  ""

///|
///文本常量 xgen_text_72
let xgen_text_72 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "<c:script>\n" +
  "    let objMeta = metaInfo.objMeta;\n" +
  "    let renderer = objMeta.getExtProp('web:renderer') || objMeta['ext:web-renderer'] || '';\n" +
  "</c:script>\n" +
  "<c:choose>\n" +
  "    <when test=\"\u{24}{renderer == 'flux'}\"><c:out escape=\"none\"><![CDATA[\n" +
  "x:gen-extends: |\n" +
  "    <flux-web:GenPage view=\"\u{24}{metaInfo.objName}.view.xml\" page=\"main\" xpl:lib=\"/nop/web/xlib/flux-web.xlib\" />\n" +
  "]]></c:out></when>\n" +
  "    <otherwise><c:out escape=\"none\"><![CDATA[\n" +
  "x:gen-extends: |\n" +
  "    <web:GenPage view=\"\u{24}{metaInfo.objName}.view.xml\" page=\"main\" xpl:lib=\"/nop/web/xlib/web.xlib\" />\n" +
  "]]></c:out></otherwise>\n" +
  "</c:choose>\n" +
  "\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xgen_text_73
let xgen_text_73 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "<c:script>\n" +
  "    let objMeta = metaInfo.objMeta;\n" +
  "    let renderer = objMeta.getExtProp('web:renderer') || objMeta['ext:web-renderer'] || '';\n" +
  "</c:script>\n" +
  "<c:choose>\n" +
  "    <when test=\"\u{24}{renderer == 'flux'}\"><c:out escape=\"none\"><![CDATA[\n" +
  "x:gen-extends: |\n" +
  "    <flux-web:GenPage view=\"\u{24}{metaInfo.objName}.view.xml\" page=\"picker\" xpl:lib=\"/nop/web/xlib/flux-web.xlib\" />\n" +
  "]]></c:out></when>\n" +
  "    <otherwise><c:out escape=\"none\"><![CDATA[\n" +
  "x:gen-extends: |\n" +
  "    <web:GenPage view=\"\u{24}{metaInfo.objName}.view.xml\" page=\"picker\" xpl:lib=\"/nop/web/xlib/web.xlib\" />\n" +
  "]]></c:out></otherwise>\n" +
  "</c:choose>\n" +
  "\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xgen_text_74
let xgen_text_74 : String = "<view x:extends=\"_gen/_\u{24}{metaInfo.objName}.view.xml\" x:schema=\"/nop/schema/xui/xview.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <c:script>\n" +
  "        const objMeta = metaInfo.objMeta;\n" +
  "        const supportAdd = !objMeta.containsTag('view') and !objMeta.containsTag('log');\n" +
  "        const supportUpdate = !objMeta.containsTag('view') and !objMeta.containsTag('log');\n" +
  "        const visibleProps = objMeta.props.filter(prop=> prop.published and !prop.internal)\n" +
  "        const useEdit = visibleProps.every(prop=> prop.insertable == prop.updatable)\n" +
  "    </c:script>\n" +
  "\n" +
  "    <grids>\n" +
  "      <grid id=\"list\">\n" +
  "      </grid>\n" +
  "\n" +
  "      <grid id=\"pick-list\" />\n" +
  "    </grids>\n" +
  "\n" +
  "    <forms>\n" +
  "\n" +
  "       <form id=\"view\" />\n" +
  "\n" +
  "       <form id=\"edit\" xpl:if=\"supportUpdate\" />\n" +
  "\n" +
  "       <form id=\"add\" xpl:if=\"supportAdd and !useEdit\" />\n" +
  "\n" +
  "    </forms>\n" +
  "\n" +
  "    <pages>\n" +
  "        <crud name=\"main\">\n" +
  "        </crud>\n" +
  "\n" +
  "        <picker name=\"picker\" />\n" +
  "    </pages>\n" +
  "</view>"

///|
///文本常量 xgen_text_75
let xgen_text_75 : String = "<view x:schema=\"/nop/schema/xui/xview.xdef\" bizObjName=\"\u{24}{metaInfo.objName}\"\n" +
  "      xmlns:i18n-en=\"i18n-en\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:j=\"j\" xmlns:c=\"c\"\n" +
  "      xmlns:gql=\"gql\" xmlns:view-gen=\"view-gen\" xmlns:xpl=\"xpl\">\n" +
  "    <c:script>\n" +
  "        let objMeta = metaInfo.objMeta;\n" +
  "        let enDisplayName = objMeta.getExtProp('i18n-en:displayName') || objMeta['i18n-en:displayName'] || '';\n" +
  "        let renderer = objMeta.getExtProp('web:renderer') || objMeta['ext:web-renderer'] || '';\n" +
  "    </c:script>\n" +
  "\n" +
  "    <objMeta>\u{24}{objMeta.resourceStdPath()}</objMeta>\n" +
  "    <c:choose>\n" +
  "        <when test=\"\u{24}{renderer == 'flux'}\"><controlLib>/nop/web/xlib/flux-control.xlib</controlLib></when>\n" +
  "        <otherwise><controlLib>/nop/web/xlib/control.xlib</controlLib></otherwise>\n" +
  "    </c:choose>\n" +
  "\n" +
  "    <c:print>\n" +
  "        <x:gen-extends>\n" +
  "            <view-gen:DefaultViewGenExtends xpl:lib=\"/nop/web/xlib/view-gen.xlib\"/>\n" +
  "        </x:gen-extends>\n" +
  "\n" +
  "        <x:post-extends>\n" +
  "            <view-gen:DefaultViewPostExtends xpl:lib=\"/nop/web/xlib/view-gen.xlib\"/>\n" +
  "        </x:post-extends>\n" +
  "    </c:print>\n" +
  "\n" +
  "\n" +
  "    <c:import from=\"/nop/codegen/xlib/web-gen.xlib\"/>\n" +
  "\n" +
  "    <c:script><![CDATA[\n" +
  "      import io.nop.xui.utils.XuiHelper;\n" +
  "\n" +
  "      const allProps = objMeta.props;\n" +
  "      const visibleProps = allProps.filter(prop=> prop.published and !prop.internal and prop.schema?.simpleSchema and !prop['ui:show']?.contains('X'))\n" +
  "      // ui:show=X表示不在界面上显示，ui:show=L表示不在列表中显示。ext:kind不为null时对应component/alias/relation等复杂字段\n" +
  "      const listProps = visibleProps.filter(prop => !prop['ui:show']?.contains('L'))\n" +
  "      const insertableProps = visibleProps.filter(prop=> prop.insertable)\n" +
  "      const editableProps = visibleProps.filter(prop=> prop.updatable || prop.insertable)\n" +
  "      const queryableProps = visibleProps.filter(prop=> prop.queryable and !prop['ui:show']?.contains('Q') and !prop.containsTag('aside'))\n" +
  "      const asideFilterProps = visibleProps.filter(prop=> prop.queryable and !prop['ui:show']?.contains('Q') and prop.containsTag('aside'))\n" +
  "\n" +
  "      const refGridProps = _.first(visibleProps.filter(prop => XuiHelper.getRelationProp(prop,objMeta)?.containsTag('ref-grid')),1)\n" +
  "\n" +
  "      const parentProp = objMeta.tree?.parentProp;\n" +
  "      const childrenProp = objMeta.tree?.childrenProp;\n" +
  "\n" +
  "      // 日志表不支持添加和修改。视图只允许读取\n" +
  "      const supportAdd = !objMeta.containsTag('view') and !objMeta.containsTag('log');\n" +
  "      const supportUpdate = !objMeta.containsTag('view') and !objMeta.containsTag('log');\n" +
  "      const supportDelete = !objMeta.containsTag('view')\n" +
  "      const useAddForm = !supportUpdate or insertableProps.size() != editableProps.size()\n" +
  "    ]]></c:script>\n" +
  "\n" +
  "    <grids>\n" +
  "        <grid id=\"list\" x:abstract=\"true\">\n" +
  "            <cols>\n" +
  "                <c:for var=\"prop\" items=\"\u{24}{visibleProps}\">\n" +
  "                    <c:out escape=\"none\"><![CDATA[<!-- \u{24}{prop.displayName?.\u{24}safeXmlComment()} -->]]></c:out>\n" +
  "                    <col id=\"\u{24}{prop.name}\" mandatory=\"\u{24}{prop.mandatory ? true: null}\" ui:number=\"\u{24}{prop.stdDataType?.numericType?true:null}\"\n" +
  "                         sortable=\"\u{24}{prop.sortable?true:null}\" x:abstract=\"\u{24}{listProps.contains(prop)?null:true}\"/>\n" +
  "                </c:for>\n" +
  "            </cols>\n" +
  "        </grid>\n" +
  "\n" +
  "        <grid id=\"tree-list\" xpl:if=\"objMeta.tree?.childrenProp\" x:prototype=\"list\">\n" +
  "            <selection>\u{24}{objMeta.tree?.childrenProp} @TreeChildren(max:5)</selection>\n" +
  "        </grid>\n" +
  "\n" +
  "        <grid id=\"pick-list\" x:prototype=\"list\" x:abstract=\"true\">\n" +
  "        </grid>\n" +
  "\n" +
  "        <!-- 具有ref-grid标签表示有外键连接，反向会用嵌入子表来表达 -->\n" +
  "        <grid id=\"sub-grid-edit\" x:prototype=\"list\" editMode=\"list-edit\" xpl:if=\"!refGridProps.empty\">\n" +
  "            <cols>\n" +
  "                <c:for var=\"prop\" items=\"\u{24}{visibleProps}\">\n" +
  "                    <col id=\"\u{24}{prop.name}\" x:abstract=\"true\"\n" +
  "                         xpl:if=\"refGridProps.contains(prop) || !editableProps.contains(prop)\"/>\n" +
  "                </c:for>\n" +
  "            </cols>\n" +
  "        </grid>\n" +
  "\n" +
  "        <grid id=\"sub-grid-view\" x:prototype=\"list\" editMode=\"list-view\" xpl:if=\"!refGridProps.empty\">\n" +
  "            <cols>\n" +
  "                <c:for var=\"prop\" items=\"\u{24}{refGridProps}\">\n" +
  "                    <col id=\"\u{24}{prop.name}\" x:abstract=\"true\"/>\n" +
  "                </c:for>\n" +
  "            </cols>\n" +
  "        </grid>\n" +
  "    </grids>\n" +
  "\n" +
  "    <forms>\n" +
  "        <form id=\"view\" editMode=\"view\" title=\"查看-\u{24}{objMeta.displayName}\"\n" +
  "              i18n-en:title=\"\u{24}{enDisplayName ? 'View ' + enDisplayName : ''}\">\n" +
  "            <web-gen:GenLayout props=\"\u{24}{visibleProps}\"/>\n" +
  "        </form>\n" +
  "\n" +
  "        <form id=\"add\" editMode=\"add\"\n" +
  "              title=\"新增-\u{24}{objMeta.displayName}\" i18n-en:title=\"\u{24}{enDisplayName ? 'Add ' + enDisplayName : ''}\"\n" +
  "              xpl:if=\"supportAdd and !useAddForm\" x:prototype=\"edit\">\n" +
  "        </form>\n" +
  "\n" +
  "        <form id=\"add\" editMode=\"add\"\n" +
  "              title=\"新增-\u{24}{objMeta.displayName}\" i18n-en:title=\"\u{24}{enDisplayName ? 'Add ' + enDisplayName : ''}\"\n" +
  "              xpl:if=\"supportAdd and useAddForm\">\n" +
  "            <web-gen:GenLayout props=\"\u{24}{insertableProps}\"/>\n" +
  "        </form>\n" +
  "\n" +
  "        <form id=\"edit\" editMode=\"edit\"\n" +
  "              title=\"编辑-\u{24}{objMeta.displayName}\" i18n-en:title=\"\u{24}{enDisplayName ? 'Edit ' + enDisplayName : ''}\"\n" +
  "              xpl:if=\"supportUpdate\">\n" +
  "            <web-gen:GenLayout props=\"\u{24}{editableProps}\"/>\n" +
  "        </form>\n" +
  "\n" +
  "        <web-gen:GenDefaultQueryForm props=\"\u{24}{queryableProps}\" />\n" +
  "\n" +
  "        <web-gen:GenAsideFilterForm props=\"\u{24}{asideFilterProps}\" />\n" +
  "\n" +
  "        <web-gen:GenBatchUpdateForm supportUpdate=\"\u{24}{supportUpdate}\"/>\n" +
  "    </forms>\n" +
  "\n" +
  "    <pages>\n" +
  "        <crud name=\"view-list\" grid=\"\u{24}{childrenProp ? 'tree-list': 'list'}\" asideFilterForm=\"asideFilter\"\n" +
  "              filterForm=\"query\" x:abstract=\"true\">\n" +
  "            <table autoFillHeight=\"true\" xpl:if=\"!childrenProp\">\n" +
  "                <api url=\"@query:\u{24}{metaInfo.objName}__findPage\" gql:selection=\"{@pageSelection}\"/>\n" +
  "            </table>\n" +
  "\n" +
  "            <table loadDataOnce=\"true\" sortable=\"false\" pager=\"none\" xpl:if=\"childrenProp\">\n" +
  "                <!--\n" +
  "                在url中可以通过{@gql:listSelection}来引用后台根据grid配置生成的字段选择列表\n" +
  "                -->\n" +
  "                <api url=\"@query:\u{24}{metaInfo.objName}__findList?filter_\u{24}{parentProp}=__null\"\n" +
  "                     gql:selection=\"{@listSelection}\"/>\n" +
  "            </table>\n" +
  "        </crud>\n" +
  "\n" +
  "        <crud name=\"main\" grid=\"\u{24}{childrenProp ? 'tree-list': 'list'}\" asideFilterForm=\"asideFilter\" filterForm=\"query\"\n" +
  "              x:abstract=\"true\">\n" +
  "\n" +
  "            <autoGenerateFilter xpl:if=\"objMeta.containsTag('default-query')\" />\n" +
  "\n" +
  "            <table autoFillHeight=\"true\" xpl:if=\"!childrenProp\">\n" +
  "                <api url=\"@query:\u{24}{metaInfo.objName}__findPage\" gql:selection=\"{@pageSelection}\"/>\n" +
  "            </table>\n" +
  "\n" +
  "\n" +
  "            <table loadDataOnce=\"true\" sortable=\"false\" pager=\"none\" xpl:if=\"childrenProp\">\n" +
  "                <!--\n" +
  "                在url中可以通过{@gql:listSelection}来引用后台根据grid配置生成的字段选择列表\n" +
  "                -->\n" +
  "                <api url=\"@query:\u{24}{metaInfo.objName}__findList?filter_\u{24}{parentProp}=__null\"\n" +
  "                     gql:selection=\"{@listSelection}\"/>\n" +
  "            </table>\n" +
  "\n" +
  "            <listActions>\n" +
  "                <action id=\"batch-delete-button\" label=\"@i18n:common.batchDelete\" batch=\"true\"\n" +
  "                        x:abstract=\"\u{24}{supportDelete?null:'true'}\">\n" +
  "                    <api url=\"@mutation:\u{24}{metaInfo.objName}__batchDelete?ids=\u{24}{'\u{24}'}{ids}\"/>\n" +
  "                    <confirmText>@i18n:common.confirmBatchDelete</confirmText>\n" +
  "                </action>\n" +
  "\n" +
  "                <action id=\"add-button\" level=\"primary\" label=\"@i18n:common.add\"\n" +
  "                        icon=\"fa fa-plus pull-left\" xpl:if=\"supportAdd\">\n" +
  "                    <dialog page=\"add\" x:abstract=\"\u{24}{supportAdd?null:'true'}\"/>\n" +
  "                </action>\n" +
  "            </listActions>\n" +
  "\n" +
  "            <rowActions>\n" +
  "                <action id=\"row-view-button\" level=\"primary\" label=\"@i18n:common.view\">\n" +
  "                    <dialog page=\"view\"/>\n" +
  "                </action>\n" +
  "\n" +
  "                <!-- 一般情况下编辑按钮和删除按钮总是放在【更多】下拉选项中，只有明确指定的时候才会直接显示在操作区。\n" +
  "                    所以这里总是设置x:abstract=true。在派生的view模型中可以通过明确指定来继承这里的配置。\n" +
  "                 -->\n" +
  "                <action id=\"row-update-button\" level=\"primary\" label=\"@i18n:common.edit\"\n" +
  "                        x:abstract=\"true\">\n" +
  "                    <dialog page=\"update\"/>\n" +
  "                </action>\n" +
  "\n" +
  "                <action id=\"row-delete-button\" level=\"danger\" label=\"@i18n:common.delete\"\n" +
  "                        x:abstract=\"true\">\n" +
  "                    <api url=\"@mutation:\u{24}{metaInfo.objName}__delete?id=\u{24}{'\u{24}'}{id}\"/>\n" +
  "                    <confirmText>@i18n:common.confirmDelete</confirmText>\n" +
  "                </action>\n" +
  "\n" +
  "                <actionGroup id=\"row-more-button\" label=\"@i18n:common.more\" level=\"primary\"\n" +
  "                             xpl:if=\"supportDelete or supportUpdate\">\n" +
  "\n" +
  "                    <action id=\"row-update-button\" label=\"@i18n:common.edit\"\n" +
  "                            x:abstract=\"\u{24}{supportUpdate?null:'true'}\">\n" +
  "                        <dialog page=\"update\"/>\n" +
  "                    </action>\n" +
  "\n" +
  "                    <action id=\"row-add-child-button\" label=\"@i18n:common.addChild\" xpl:if=\"parentProp\">\n" +
  "                        <dialog page=\"add-child\"/>\n" +
  "                    </action>\n" +
  "\n" +
  "                    <action id=\"row-delete-button\" label=\"@i18n:common.delete\"\n" +
  "                            x:abstract=\"\u{24}{supportDelete?null:'true'}\">\n" +
  "                        <api url=\"@mutation:\u{24}{metaInfo.objName}__delete?id=\u{24}{'\u{24}'}{id}\"/>\n" +
  "                        <confirmText>@i18n:common.confirmDelete</confirmText>\n" +
  "                    </action>\n" +
  "                </actionGroup>\n" +
  "\n" +
  "\n" +
  "            </rowActions>\n" +
  "        </crud>\n" +
  "\n" +
  "        <picker name=\"picker\" grid=\"pick-list\" asideFilterForm=\"asideFilter\"\n" +
  "                filterForm=\"query\" x:abstract=\"true\">\n" +
  "            <!-- picker缺省去除operations按钮 -->\n" +
  "            <table noOperations=\"true\">\n" +
  "                <api url=\"@query:\u{24}{metaInfo.objName}__findPage\" gql:selection=\"{@pageSelection}\"/>\n" +
  "            </table>\n" +
  "        </picker>\n" +
  "\n" +
  "        <simple name=\"add\" form=\"add\" xpl:if=\"supportAdd\">\n" +
  "            <api url=\"@mutation:\u{24}{metaInfo.objName}__save/id\"/>\n" +
  "        </simple>\n" +
  "\n" +
  "        <simple name=\"view\" form=\"view\">\n" +
  "            <initApi url=\"@query:\u{24}{metaInfo.objName}__get?id=\u{24}{'\u{24}'}{id}\" gql:selection=\"{@formSelection}\"/>\n" +
  "        </simple>\n" +
  "\n" +
  "        <simple name=\"update\" form=\"edit\" xpl:if=\"supportUpdate\">\n" +
  "            <initApi url=\"@query:\u{24}{metaInfo.objName}__get?id=\u{24}{'\u{24}'}{id}\" gql:selection=\"{@formSelection}\"/>\n" +
  "            <api url=\"@mutation:\u{24}{metaInfo.objName}__update/id?id=\u{24}{'\u{24}'}{id}\" withFormData=\"true\"/>\n" +
  "        </simple>\n" +
  "\n" +
  "        <simple name=\"add-child\" form=\"add\" xpl:if=\"supportAdd and parentProp\">\n" +
  "            <api url=\"@mutation:\u{24}{metaInfo.objName}__save/id\" withFormData=\"true\"/>\n" +
  "\n" +
  "            <data>\n" +
  "                <_ j:key=\"\u{24}{parentProp}\">\u{24}{'\u{24}'}{id}</_>\n" +
  "            </data>\n" +
  "        </simple>\n" +
  "\n" +
  "    </pages>\n" +
  "</view>\n" +
  ""

///|
///文本常量 xgen_text_76
let xgen_text_76 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "<c:script>\n" +
  "    let objMeta = metaInfo.objMeta;\n" +
  "    let renderer = objMeta.getExtProp('web:renderer') || objMeta['ext:web-renderer'] || '';\n" +
  "</c:script>\n" +
  "<c:choose>\n" +
  "    <when test=\"\u{24}{renderer == 'flux'}\"><c:out escape=\"none\"><![CDATA[\n" +
  "x:gen-extends: |\n" +
  "    <flux-web:GenPage view=\"\u{24}{metaInfo.objName}.view.xml\" page=\"main\" xpl:lib=\"/nop/web/xlib/flux-web.xlib\" />\n" +
  "]]></c:out></when>\n" +
  "    <otherwise><c:out escape=\"none\"><![CDATA[\n" +
  "x:gen-extends: |\n" +
  "    <web:GenPage view=\"\u{24}{metaInfo.objName}.view.xml\" page=\"main\" xpl:lib=\"/nop/web/xlib/web.xlib\" />\n" +
  "]]></c:out></otherwise>\n" +
  "</c:choose>\n" +
  "\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xgen_text_77
let xgen_text_77 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "<c:script>\n" +
  "    let objMeta = metaInfo.objMeta;\n" +
  "    let renderer = objMeta.getExtProp('web:renderer') || objMeta['ext:web-renderer'] || '';\n" +
  "</c:script>\n" +
  "<c:choose>\n" +
  "    <when test=\"\u{24}{renderer == 'flux'}\"><c:out escape=\"none\"><![CDATA[\n" +
  "x:gen-extends: |\n" +
  "    <flux-web:GenPage view=\"\u{24}{metaInfo.objName}.view.xml\" page=\"picker\" xpl:lib=\"/nop/web/xlib/flux-web.xlib\" />\n" +
  "]]></c:out></when>\n" +
  "    <otherwise><c:out escape=\"none\"><![CDATA[\n" +
  "x:gen-extends: |\n" +
  "    <web:GenPage view=\"\u{24}{metaInfo.objName}.view.xml\" page=\"picker\" xpl:lib=\"/nop/web/xlib/web.xlib\" />\n" +
  "]]></c:out></otherwise>\n" +
  "</c:choose>\n" +
  "\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xgen_text_78
let xgen_text_78 : String = "<view x:extends=\"_gen/_\u{24}{metaInfo.objName}.view.xml\" x:schema=\"/nop/schema/xui/xview.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <c:script>\n" +
  "        const objMeta = metaInfo.objMeta;\n" +
  "        const supportAdd = !objMeta.containsTag('view') and !objMeta.containsTag('log');\n" +
  "        const supportUpdate = !objMeta.containsTag('view') and !objMeta.containsTag('log');\n" +
  "        const visibleProps = objMeta.props.filter(prop=> prop.published and !prop.internal)\n" +
  "        const useEdit = visibleProps.every(prop=> prop.insertable == prop.updatable)\n" +
  "    </c:script>\n" +
  "\n" +
  "    <grids>\n" +
  "      <grid id=\"list\">\n" +
  "      </grid>\n" +
  "\n" +
  "      <grid id=\"pick-list\" />\n" +
  "    </grids>\n" +
  "\n" +
  "    <forms>\n" +
  "\n" +
  "       <form id=\"view\" />\n" +
  "\n" +
  "       <form id=\"edit\" xpl:if=\"supportUpdate\" />\n" +
  "\n" +
  "       <form id=\"add\" xpl:if=\"supportAdd and !useEdit\" />\n" +
  "\n" +
  "    </forms>\n" +
  "\n" +
  "    <pages>\n" +
  "        <crud name=\"main\">\n" +
  "        </crud>\n" +
  "\n" +
  "        <picker name=\"picker\" />\n" +
  "    </pages>\n" +
  "</view>"

///|
///文本常量 xgen_text_79
let xgen_text_79 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "    <c:script>\n" +
  "        import io.nop.orm.ddl.DdlSqlCreator;\n" +
  "        let tables = ormModel.entityModels;\n" +
  "        let sqlText = DdlSqlCreator.forDialect(dialect).addTenantIdForTables(tables);\n" +
  "    </c:script>\n" +
  "    \u{24}{sqlText}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_80
let xgen_text_80 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "<c:script>\n" +
  "import io.nop.orm.ddl.DdlSqlCreator;\n" +
  "let tables = ormModel.entityModelsInTopoOrder;\n" +
  "let sqlText = DdlSqlCreator.forDialect(dialect).createTables(tables,true);\n" +
  "</c:script>\n" +
  "\u{24}{sqlText}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_81
let xgen_text_81 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "<c:script>\n" +
  "import io.nop.orm.ddl.DdlSqlCreator;\n" +
  "let tables = ormModel.entityModelsInTopoOrder;\n" +
  "let sqlText = DdlSqlCreator.forDialect(dialect).dropTables(tables,true);\n" +
  "</c:script>\n" +
  "\u{24}{sqlText}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_82
let xgen_text_82 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!-- __XGEN_TPL_FORCE_OVERRIDE__ 如果文件已存在，则强制合并更新 -->\n" +
  "<gen:MergeXml resource=\"\u{24}{targetResource}\" xpl:lib=\"/nop/codegen/xlib/gen.xlib\" xmlns:gen=\"gen\">\n" +
  "<update>\n" +
  "   <!-- 如果pom文件已经存在，则只是追加module定义 -->\n" +
  "    <project>\n" +
  "          <modules>\n" +
  "                 <module xml:multiple=\"true\">\u{24}{appName}-codegen</module>\n" +
  "                 <module xml:multiple=\"true\">\u{24}{appName}-api</module>\n" +
  "                 <module xml:multiple=\"true\">\u{24}{appName}-dao</module>\n" +
  "                 <module xml:multiple=\"true\">\u{24}{appName}-meta</module>\n" +
  "                 <module xml:multiple=\"true\">\u{24}{appName}-service</module>\n" +
  "                 <module xml:multiple=\"true\">\u{24}{appName}-web</module>\n" +
  "                 <module xml:multiple=\"true\">\u{24}{appName}-app</module>\n" +
  "            </modules>\n" +
  "    </project>\n" +
  "</update>\n" +
  "<create>\n" +
  "<project xmlns=\"http://maven.apache.org/POM/4.0.0\"\n" +
  "         xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "         xsi:schemaLocation=\"http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd\">\n" +
  "\n" +
  "    <parent>\n" +
  "        <artifactId>nop-entropy</artifactId>\n" +
  "        <groupId>io.github.entropy-cloud</groupId>\n" +
  "        <version>\u{24}{ormModel['ext:platformVersion'] || '2.0.0-SNAPSHOT'}</version>\n" +
  "    </parent>\n" +
  "\n" +
  "    <modelVersion>4.0.0</modelVersion>\n" +
  "\n" +
  "    <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "    <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}</artifactId>\n" +
  "    <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "\n" +
  "    <packaging>pom</packaging>\n" +
  "\n" +
  "     <modules>\n" +
  "         <module>\u{24}{appName}-codegen</module>\n" +
  "         <module>\u{24}{appName}-api</module>\n" +
  "         <module>\u{24}{appName}-dao</module>\n" +
  "         <module>\u{24}{appName}-meta</module>\n" +
  "         <module>\u{24}{appName}-service</module>\n" +
  "         <module>\u{24}{appName}-web</module>\n" +
  "         <module>\u{24}{appName}-app</module>\n" +
  "     </modules>\n" +
  "\n" +
  "</project>\n" +
  "</create>\n" +
  "</gen:MergeXml>"

///|
///文本常量 xgen_text_83
let xgen_text_83 : String = "<c:unit xpl:outputMode=\"text\">package \u{24}{basePackageName}.core;\n" +
  "\n" +
  "@SuppressWarnings({\"PMD\",\"java:S116\"})\n" +
  "public interface _\u{24}{moduleClassPrefix}CoreConstants {\n" +
  "    <c:for var=\"dict\" items=\"\u{24}{ormModel.dicts}\">\n" +
  "        <c:script>\n" +
  "            const numberType = dict.valueType == 'int' || dict.valueType == 'byte' || dict.valueType == 'short' || dict.valueType == 'long';\n" +
  "            const dictPrefix = dict.name.\u{24}lastPart('/').replace('-','_').toUpperCase();\n" +
  "        </c:script>\n" +
  "        <c:for var=\"option\" items=\"\u{24}{dict.options}\">\n" +
  "            <c:if test=\"\u{24}{option.code?.\u{24}strip() != null}\">\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{numberType}\"><![CDATA[\n" +
  "    /**\n" +
  "     * \u{24}{dict.label}: \u{24}{option.label} \u{24}{option.description}\n" +
  "     */\n" +
  "    \u{24}{dict.valueType} \u{24}{dictPrefix}_\u{24}{option.code} = \u{24}{option.value};\n" +
  "                    ]]></when>\n" +
  "                    <otherwise><![CDATA[\n" +
  "    /**\n" +
  "     * \u{24}{dict.label}: \u{24}{option.label} \u{24}{option.description}\n" +
  "     */\n" +
  "    String \u{24}{dictPrefix}_\u{24}{option.code} = \u{24}{option.value.toString().\u{24}quote()};\n" +
  "                    ]]></otherwise>\n" +
  "                </c:choose>\n" +
  "            </c:if>\n" +
  "        </c:for>\n" +
  "    </c:for>\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_84
let xgen_text_84 : String = "<c:unit xpl:outputMode=\"text\"><![CDATA[package \u{24}{basePackageName}.core;\n" +
  "\n" +
  "public interface \u{24}{moduleClassPrefix}CoreConstants extends _\u{24}{moduleClassPrefix}CoreConstants{\n" +
  "\n" +
  "}\n" +
  "]]></c:unit>"

///|
///文本常量 xgen_text_85
let xgen_text_85 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<project xmlns=\"http://maven.apache.org/POM/4.0.0\"\n" +
  "         xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "         xsi:schemaLocation=\"http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd\">\n" +
  "    <parent>\n" +
  "        <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}</artifactId>\n" +
  "        <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "        <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "    </parent>\n" +
  "\n" +
  "    <modelVersion>4.0.0</modelVersion>\n" +
  "\n" +
  "    <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-web</artifactId>\n" +
  "\n" +
  "    <dependencies>\n" +
  "        <dependency>\n" +
  "            <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-meta</artifactId>\n" +
  "            <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "            <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <!-- 仅仅用来控制模块编译顺序 -->\n" +
  "        <dependency>\n" +
  "            <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-codegen</artifactId>\n" +
  "            <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "            <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-service</artifactId>\n" +
  "            <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "            <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-web</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-ooxml-xlsx</artifactId>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>org.junit.jupiter</groupId>\n" +
  "            <artifactId>junit-jupiter</artifactId>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-autotest-junit</artifactId>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-xlang-debugger</artifactId>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "    </dependencies>\n" +
  "\n" +
  "    <build>\n" +
  "        <plugins>\n" +
  "            <plugin>\n" +
  "                <groupId>org.codehaus.mojo</groupId>\n" +
  "                <artifactId>exec-maven-plugin</artifactId>\n" +
  "                <configuration>\n" +
  "                    <classpathScope>test</classpathScope>\n" +
  "                </configuration>\n" +
  "            </plugin>\n" +
  "        </plugins>\n" +
  "    </build>\n" +
  "</project>"

///|
///文本常量 xgen_text_86
let xgen_text_86 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<c:script xpl:ignoreTag=\"true\">\n" +
  "// 根据xmeta生成页面文件view.xml/page.yaml\n" +
  "codeGenerator.withTplDir('/nop/templates/orm-web').execute(\"/\",{ moduleId: \"\u{24}{moduleId}\" },\u{24}scope);\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xgen_text_87
let xgen_text_87 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<c:script xpl:ignoreTag=\"true\">\n" +
  "// 基于最终 action-auth.xml 二次生成菜单 i18n，避免与第一阶段页面生成的时序冲突\n" +
  "codeGenerator.withTplDir('/nop/templates/orm-web').execute(\"src/main/resources/_vfs/i18n/en\",{ moduleId: \"\u{24}{moduleId}\" },\u{24}scope);\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xgen_text_88
let xgen_text_88 : String = "<c:unit xpl:outputMode=\"text\"><![CDATA[\n" +
  "package \u{24}{basePackageName}.web;\n" +
  "\n" +
  "import io.nop.api.core.config.AppConfig;\n" +
  "import io.nop.codegen.XCodeGenerator;\n" +
  "import io.nop.commons.util.MavenDirHelper;\n" +
  "import io.nop.core.CoreConfigs;\n" +
  "import io.nop.core.CoreConstants;\n" +
  "import io.nop.core.initialize.CoreInitialization;\n" +
  "\n" +
  "import java.io.File;\n" +
  "\n" +
  "public class \u{24}{moduleClassPrefix}WebCodeGen {\n" +
  "    public static void main(String[] args) {\n" +
  "        AppConfig.getConfigProvider().updateConfigValue(CoreConfigs.CFG_CORE_MAX_INITIALIZE_LEVEL,\n" +
  "                CoreConstants.INITIALIZER_PRIORITY_ANALYZE);\n" +
  "\n" +
  "        CoreInitialization.initialize();\n" +
  "        try {\n" +
  "            File projectDir = MavenDirHelper.projectDir(\u{24}{moduleClassPrefix}WebCodeGen.class);\n" +
  "            XCodeGenerator.runPostcompile(new File(projectDir, \"../\u{24}{moduleName}-codegen\"), \"/\", false);\n" +
  "            XCodeGenerator.runPrecompile(new File(projectDir, \"../\u{24}{moduleName}-meta\"), \"/\", false);\n" +
  "            XCodeGenerator.runPostcompile(new File(projectDir, \"../\u{24}{moduleName}-meta\"), \"/\", false);\n" +
  "            XCodeGenerator.runPrecompile(projectDir, \"/\", false);\n" +
  "            XCodeGenerator.runPrecompile2(projectDir, \"/\", false);\n" +
  "        } finally {\n" +
  "            CoreInitialization.destroy();\n" +
  "        }\n" +
  "    }\n" +
  "}\n" +
  "]]></c:unit>\n" +
  ""

///|
///文本常量 xgen_text_89
let xgen_text_89 : String = "<c:unit xpl:outputMode=\"text\"><![CDATA[\n" +
  "package \u{24}{basePackageName}.web;\n" +
  "\n" +
  "import io.nop.api.core.annotations.autotest.NopTestConfig;\n" +
  "import io.nop.api.core.annotations.core.OptionalBoolean;\n" +
  "import io.nop.autotest.junit.JunitBaseTestCase;\n" +
  "import io.nop.commons.util.FileHelper;\n" +
  "import io.nop.web.page.PageExportOptions;\n" +
  "import io.nop.web.page.PageExportResult;\n" +
  "import io.nop.web.page.PageProvider;\n" +
  "import io.nop.web.page.WebPageExporter;\n" +
  "import jakarta.inject.Inject;\n" +
  "import org.junit.jupiter.api.Test;\n" +
  "\n" +
  "import java.io.File;\n" +
  "\n" +
  "import static org.junit.jupiter.api.Assertions.assertTrue;\n" +
  "\n" +
  "@NopTestConfig(localDb = true, initDatabaseSchema = OptionalBoolean.TRUE)\n" +
  "public class \u{24}{moduleClassPrefix}WebPagesTest extends JunitBaseTestCase {\n" +
  "\n" +
  "    @Inject\n" +
  "    PageProvider pageProvider;\n" +
  "\n" +
  "    @Test\n" +
  "    public void testValidateAllPages() {\n" +
  "        File targetDir = getTargetFile(\"flux-pages\");\n" +
  "        FileHelper.deleteAll(targetDir);\n" +
  "\n" +
  "        PageExportOptions options = new PageExportOptions();\n" +
  "        options.setRenderMode(\"flux\");\n" +
  "\n" +
  "        PageExportResult result = new WebPageExporter(pageProvider).exportPages(options, targetDir);\n" +
  "\n" +
  "        assertTrue(result.getFailedPages().isEmpty(),\n" +
  "                \"Flux page errors (\" + result.getFailedPages().size() + \"):\\n\"\n" +
  "                        + result.getFailedPages().stream()\n" +
  "                                .map(e -> e.getPath() + \"\\t[\" + e.getErrorCode() + \"] \" + e.getMessage())\n" +
  "                                .reduce((a, b) -> a + \"\\n\" + b).orElse(\"\"));\n" +
  "        assertTrue(result.getPages().size() > 0,\n" +
  "                \"No pages exported — check module enablement\");\n" +
  "    }\n" +
  "}\n" +
  "]]></c:unit>\n" +
  ""

///|
///文本常量 xgen_text_90
let xgen_text_90 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<project xmlns=\"http://maven.apache.org/POM/4.0.0\"\n" +
  "         xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "         xsi:schemaLocation=\"http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd\">\n" +
  "\n" +
  "    <modelVersion>4.0.0</modelVersion>\n" +
  "\n" +
  "    <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "    <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-api</artifactId>\n" +
  "    <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "\n" +
  "    <properties>\n" +
  "        <nop-entropy.version>\u{24}{ormModel['ext:platformVersion'] || '2.0.0-SNAPSHOT'}</nop-entropy.version>\n" +
  "        <java.version>11</java.version>\n" +
  "        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>\n" +
  "        <project.reporting.outputEncoding>UTF-8</project.reporting.outputEncoding>\n" +
  "        <maven.compiler.source>\u{24}{'\u{24}'}{java.version}</maven.compiler.source>\n" +
  "        <maven.compiler.target>\u{24}{'\u{24}'}{java.version}</maven.compiler.target>\n" +
  "        <maven.compiler.release>\u{24}{'\u{24}'}{java.version}</maven.compiler.release>\n" +
  "    </properties>\n" +
  "\n" +
  "    <dependencies>\n" +
  "        <!-- api模板只依赖nop-api-core，没有其他依赖 -->\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-api-core</artifactId>\n" +
  "            <version>\u{24}{'\u{24}'}{nop-entropy.version}</version>\n" +
  "        </dependency>\n" +
  "    </dependencies>\n" +
  "\n" +
  "    <build>\n" +
  "        <plugins>\n" +
  "            <plugin>\n" +
  "                <groupId>org.apache.maven.plugins</groupId>\n" +
  "                <artifactId>maven-site-plugin</artifactId>\n" +
  "                <version>4.0.0-M2</version>\n" +
  "            </plugin>\n" +
  "\n" +
  "            <plugin>\n" +
  "                <groupId>org.apache.maven.plugins</groupId>\n" +
  "                <artifactId>maven-project-info-reports-plugin</artifactId>\n" +
  "                <version>3.3.0</version>\n" +
  "            </plugin>\n" +
  "        </plugins>\n" +
  "    </build>\n" +
  "\n" +
  "</project>"

///|
///文本常量 xgen_text_91
let xgen_text_91 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<project xmlns=\"http://maven.apache.org/POM/4.0.0\"\n" +
  "         xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "         xsi:schemaLocation=\"http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd\">\n" +
  "    <parent>\n" +
  "        <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}</artifactId>\n" +
  "        <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "        <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "    </parent>\n" +
  "\n" +
  "    <modelVersion>4.0.0</modelVersion>\n" +
  "\n" +
  "    <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-app</artifactId>\n" +
  "\n" +
  "    <properties>\n" +
  "        <!-- 该模块为独立服务包，不会被其他项目所依赖，故，不发布至仓库 -->\n" +
  "        <maven.deploy.skip>true</maven.deploy.skip>\n" +
  "        <maven.install.skip>true</maven.install.skip>\n" +
  "    </properties>\n" +
  "\n" +
  "    <dependencies>\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-quarkus-web-orm-starter</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-service</artifactId>\n" +
  "            <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "            <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-web</artifactId>\n" +
  "            <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "            <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-auth-web</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-auth-service</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <!-- 运行时内省（nop-actuator）：代码生成缺省引入 jar，端点由配置显式开启（默认关闭） -->\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-actuator</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-web-amis-editor</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-web-site</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.quarkus</groupId>\n" +
  "            <artifactId>quarkus-jdbc-mysql</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.quarkus</groupId>\n" +
  "            <artifactId>quarkus-jdbc-h2</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "    </dependencies>\n" +
  "\n" +
  "    <build>\n" +
  "        <plugins>\n" +
  "            <plugin>\n" +
  "                <artifactId>maven-surefire-plugin</artifactId>\n" +
  "                <version>\u{24}{'\u{24}'}{surefire-plugin.version}</version>\n" +
  "                <configuration>\n" +
  "                    <systemPropertyVariables>\n" +
  "                        <java.util.logging.manager>org.jboss.logmanager.LogManager</java.util.logging.manager>\n" +
  "                        <maven.home>\u{24}{'\u{24}'}{maven.home}</maven.home>\n" +
  "                    </systemPropertyVariables>\n" +
  "                </configuration>\n" +
  "            </plugin>\n" +
  "            <plugin>\n" +
  "                <groupId>io.quarkus</groupId>\n" +
  "                <artifactId>quarkus-maven-plugin</artifactId>\n" +
  "                <version>\u{24}{'\u{24}'}{quarkus.platform.version}</version>\n" +
  "                <executions>\n" +
  "                    <execution>\n" +
  "                        <goals>\n" +
  "                            <goal>build</goal>\n" +
  "                        </goals>\n" +
  "                    </execution>\n" +
  "                </executions>\n" +
  "            </plugin>\n" +
  "            <plugin>\n" +
  "                <groupId>org.codehaus.mojo</groupId>\n" +
  "                <artifactId>exec-maven-plugin</artifactId>\n" +
  "            </plugin>\n" +
  "        </plugins>\n" +
  "    </build>\n" +
  "    <profiles>\n" +
  "        <profile>\n" +
  "            <id>native</id>\n" +
  "            <activation>\n" +
  "                <property>\n" +
  "                    <name>native</name>\n" +
  "                </property>\n" +
  "            </activation>\n" +
  "            <properties>\n" +
  "                <quarkus.package.type>native</quarkus.package.type>\n" +
  "            </properties>\n" +
  "        </profile>\n" +
  "    </profiles>\n" +
  "</project>"

///|
///文本常量 xgen_text_92
let xgen_text_92 : String = "<c:unit xpl:outputMode=\"text\"><![CDATA[####\n" +
  "# This Dockerfile is used in order to build a container that runs the Quarkus application in JVM mode\n" +
  "#\n" +
  "# Before building the container image run:\n" +
  "#\n" +
  "# ./mvnw package\n" +
  "#\n" +
  "# Then, build the image with:\n" +
  "#\n" +
  "# docker build . -f=src/main/docker/Dockerfile.jvm -t=nop/\u{24}{appName}-app\n" +
  "#\n" +
  "# Then run the container using:\n" +
  "#\n" +
  "# docker run -i --rm -p 8080:8080 nop/\u{24}{appName}-app\n" +
  "#\n" +
  "# If you want to include the debug port into your docker image\n" +
  "# you will have to expose the debug port (default 5005 being the default) like this :  EXPOSE 8080 5005.\n" +
  "# Additionally you will have to set -e JAVA_DEBUG=true and -e JAVA_DEBUG_PORT=*:5005\n" +
  "# when running the container\n" +
  "#\n" +
  "# Then run the container using :\n" +
  "#\n" +
  "# docker run -i --rm -p 8080:8080 nop/\u{24}{appName}-app\n" +
  "#\n" +
  "# This image uses the `run-java.sh` script to run the application.\n" +
  "# This scripts computes the command line to execute your Java application, and\n" +
  "# includes memory/GC tuning.\n" +
  "# You can configure the behavior using the following environment properties:\n" +
  "# - JAVA_OPTS: JVM options passed to the `java` command (example: \"-verbose:class\")\n" +
  "# - JAVA_OPTS_APPEND: User specified Java options to be appended to generated options\n" +
  "#   in JAVA_OPTS (example: \"-Dsome.property=foo\")\n" +
  "# - JAVA_MAX_MEM_RATIO: Is used when no `-Xmx` option is given in JAVA_OPTS. This is\n" +
  "#   used to calculate a default maximal heap memory based on a containers restriction.\n" +
  "#   If used in a container without any memory constraints for the container then this\n" +
  "#   option has no effect. If there is a memory constraint then `-Xmx` is set to a ratio\n" +
  "#   of the container available memory as set here. The default is `50` which means 50%\n" +
  "#   of the available memory is used as an upper boundary. You can skip this mechanism by\n" +
  "#   setting this value to `0` in which case no `-Xmx` option is added.\n" +
  "# - JAVA_INITIAL_MEM_RATIO: Is used when no `-Xms` option is given in JAVA_OPTS. This\n" +
  "#   is used to calculate a default initial heap memory based on the maximum heap memory.\n" +
  "#   If used in a container without any memory constraints for the container then this\n" +
  "#   option has no effect. If there is a memory constraint then `-Xms` is set to a ratio\n" +
  "#   of the `-Xmx` memory as set here. The default is `25` which means 25% of the `-Xmx`\n" +
  "#   is used as the initial heap size. You can skip this mechanism by setting this value\n" +
  "#   to `0` in which case no `-Xms` option is added (example: \"25\")\n" +
  "# - JAVA_MAX_INITIAL_MEM: Is used when no `-Xms` option is given in JAVA_OPTS.\n" +
  "#   This is used to calculate the maximum value of the initial heap memory. If used in\n" +
  "#   a container without any memory constraints for the container then this option has\n" +
  "#   no effect. If there is a memory constraint then `-Xms` is limited to the value set\n" +
  "#   here. The default is 4096MB which means the calculated value of `-Xms` never will\n" +
  "#   be greater than 4096MB. The value of this variable is expressed in MB (example: \"4096\")\n" +
  "# - JAVA_DIAGNOSTICS: Set this to get some diagnostics information to standard output\n" +
  "#   when things are happening. This option, if set to true, will set\n" +
  "#  `-XX:+UnlockDiagnosticVMOptions`. Disabled by default (example: \"true\").\n" +
  "# - JAVA_DEBUG: If set remote debugging will be switched on. Disabled by default (example:\n" +
  "#    true\").\n" +
  "# - JAVA_DEBUG_PORT: Port used for remote debugging. Defaults to 5005 (example: \"8787\").\n" +
  "# - CONTAINER_CORE_LIMIT: A calculated core limit as described in\n" +
  "#   https://www.kernel.org/doc/Documentation/scheduler/sched-bwc.txt. (example: \"2\")\n" +
  "# - CONTAINER_MAX_MEMORY: Memory limit given to the container (example: \"1024\").\n" +
  "# - GC_MIN_HEAP_FREE_RATIO: Minimum percentage of heap free after GC to avoid expansion.\n" +
  "#   (example: \"20\")\n" +
  "# - GC_MAX_HEAP_FREE_RATIO: Maximum percentage of heap free after GC to avoid shrinking.\n" +
  "#   (example: \"40\")\n" +
  "# - GC_TIME_RATIO: Specifies the ratio of the time spent outside the garbage collection.\n" +
  "#   (example: \"4\")\n" +
  "# - GC_ADAPTIVE_SIZE_POLICY_WEIGHT: The weighting given to the current GC time versus\n" +
  "#   previous GC times. (example: \"90\")\n" +
  "# - GC_METASPACE_SIZE: The initial metaspace size. (example: \"20\")\n" +
  "# - GC_MAX_METASPACE_SIZE: The maximum metaspace size. (example: \"100\")\n" +
  "# - GC_CONTAINER_OPTIONS: Specify Java GC to use. The value of this variable should\n" +
  "#   contain the necessary JRE command-line options to specify the required GC, which\n" +
  "#   will override the default of `-XX:+UseParallelGC` (example: -XX:+UseG1GC).\n" +
  "# - HTTPS_PROXY: The location of the https proxy. (example: \"myuser@127.0.0.1:8080\")\n" +
  "# - HTTP_PROXY: The location of the http proxy. (example: \"myuser@127.0.0.1:8080\")\n" +
  "# - NO_PROXY: A comma separated lists of hosts, IP addresses or domains that can be\n" +
  "#   accessed directly. (example: \"foo.example.com,bar.example.com\")\n" +
  "#\n" +
  "###\n" +
  "FROM registry.access.redhat.com/ubi10/openjdk-25:1.24\n" +
  "\n" +
  "ENV LANGUAGE='en_US:en'\n" +
  "\n" +
  "\n" +
  "# We make four distinct layers so if there are application changes the library layers can be re-used\n" +
  "COPY --chown=185 target/quarkus-app/lib/ /deployments/lib/\n" +
  "COPY --chown=185 target/quarkus-app/*.jar /deployments/\n" +
  "COPY --chown=185 target/quarkus-app/app/ /deployments/app/\n" +
  "COPY --chown=185 target/quarkus-app/quarkus/ /deployments/quarkus/\n" +
  "\n" +
  "EXPOSE 8080\n" +
  "USER 185\n" +
  "ENV JAVA_OPTS=\"-Dquarkus.http.host=0.0.0.0 -Djava.util.logging.manager=org.jboss.logmanager.LogManager\"\n" +
  "ENV JAVA_APP_JAR=\"/deployments/quarkus-run.jar\"\n" +
  "\n" +
  "ENTRYPOINT [ \"/opt/jboss/container/java/run/run-java.sh\" ]\n" +
  "\n" +
  "]]></c:unit>"

///|
///文本常量 xgen_text_93
let xgen_text_93 : String = "<c:unit xpl:outputMode=\"text\"><![CDATA[####\n" +
  "# This Dockerfile is used in order to build a container that runs the Quarkus application in JVM mode\n" +
  "#\n" +
  "# Before building the container image run:\n" +
  "#\n" +
  "# ./mvnw package -Dquarkus.package.type=legacy-jar\n" +
  "#\n" +
  "# Then, build the image with:\n" +
  "#\n" +
  "# docker build . -f=src/main/docker/Dockerfile.legacy-jar -t=nop/\u{24}{appName}-app .\n" +
  "#\n" +
  "# Then run the container using:\n" +
  "#\n" +
  "# docker run -i --rm -p 8080:8080 nop/\u{24}{appName}-app\n" +
  "#\n" +
  "# If you want to include the debug port into your docker image\n" +
  "# you will have to expose the debug port (default 5005 being the default) like this :  EXPOSE 8080 5005.\n" +
  "# Additionally you will have to set -e JAVA_DEBUG=true and -e JAVA_DEBUG_PORT=*:5005\n" +
  "# when running the container\n" +
  "#\n" +
  "# Then run the container using :\n" +
  "#\n" +
  "# docker run -i --rm -p 8080:8080 nop/\u{24}{appName}-app\n" +
  "#\n" +
  "# This image uses the `run-java.sh` script to run the application.\n" +
  "# This scripts computes the command line to execute your Java application, and\n" +
  "# includes memory/GC tuning.\n" +
  "# You can configure the behavior using the following environment properties:\n" +
  "# - JAVA_OPTS: JVM options passed to the `java` command (example: \"-verbose:class\")\n" +
  "# - JAVA_OPTS_APPEND: User specified Java options to be appended to generated options\n" +
  "#   in JAVA_OPTS (example: \"-Dsome.property=foo\")\n" +
  "# - JAVA_MAX_MEM_RATIO: Is used when no `-Xmx` option is given in JAVA_OPTS. This is\n" +
  "#   used to calculate a default maximal heap memory based on a containers restriction.\n" +
  "#   If used in a container without any memory constraints for the container then this\n" +
  "#   option has no effect. If there is a memory constraint then `-Xmx` is set to a ratio\n" +
  "#   of the container available memory as set here. The default is `50` which means 50%\n" +
  "#   of the available memory is used as an upper boundary. You can skip this mechanism by\n" +
  "#   setting this value to `0` in which case no `-Xmx` option is added.\n" +
  "# - JAVA_INITIAL_MEM_RATIO: Is used when no `-Xms` option is given in JAVA_OPTS. This\n" +
  "#   is used to calculate a default initial heap memory based on the maximum heap memory.\n" +
  "#   If used in a container without any memory constraints for the container then this\n" +
  "#   option has no effect. If there is a memory constraint then `-Xms` is set to a ratio\n" +
  "#   of the `-Xmx` memory as set here. The default is `25` which means 25% of the `-Xmx`\n" +
  "#   is used as the initial heap size. You can skip this mechanism by setting this value\n" +
  "#   to `0` in which case no `-Xms` option is added (example: \"25\")\n" +
  "# - JAVA_MAX_INITIAL_MEM: Is used when no `-Xms` option is given in JAVA_OPTS.\n" +
  "#   This is used to calculate the maximum value of the initial heap memory. If used in\n" +
  "#   a container without any memory constraints for the container then this option has\n" +
  "#   no effect. If there is a memory constraint then `-Xms` is limited to the value set\n" +
  "#   here. The default is 4096MB which means the calculated value of `-Xms` never will\n" +
  "#   be greater than 4096MB. The value of this variable is expressed in MB (example: \"4096\")\n" +
  "# - JAVA_DIAGNOSTICS: Set this to get some diagnostics information to standard output\n" +
  "#   when things are happening. This option, if set to true, will set\n" +
  "#  `-XX:+UnlockDiagnosticVMOptions`. Disabled by default (example: \"true\").\n" +
  "# - JAVA_DEBUG: If set remote debugging will be switched on. Disabled by default (example:\n" +
  "#    true\").\n" +
  "# - JAVA_DEBUG_PORT: Port used for remote debugging. Defaults to 5005 (example: \"8787\").\n" +
  "# - CONTAINER_CORE_LIMIT: A calculated core limit as described in\n" +
  "#   https://www.kernel.org/doc/Documentation/scheduler/sched-bwc.txt. (example: \"2\")\n" +
  "# - CONTAINER_MAX_MEMORY: Memory limit given to the container (example: \"1024\").\n" +
  "# - GC_MIN_HEAP_FREE_RATIO: Minimum percentage of heap free after GC to avoid expansion.\n" +
  "#   (example: \"20\")\n" +
  "# - GC_MAX_HEAP_FREE_RATIO: Maximum percentage of heap free after GC to avoid shrinking.\n" +
  "#   (example: \"40\")\n" +
  "# - GC_TIME_RATIO: Specifies the ratio of the time spent outside the garbage collection.\n" +
  "#   (example: \"4\")\n" +
  "# - GC_ADAPTIVE_SIZE_POLICY_WEIGHT: The weighting given to the current GC time versus\n" +
  "#   previous GC times. (example: \"90\")\n" +
  "# - GC_METASPACE_SIZE: The initial metaspace size. (example: \"20\")\n" +
  "# - GC_MAX_METASPACE_SIZE: The maximum metaspace size. (example: \"100\")\n" +
  "# - GC_CONTAINER_OPTIONS: Specify Java GC to use. The value of this variable should\n" +
  "#   contain the necessary JRE command-line options to specify the required GC, which\n" +
  "#   will override the default of `-XX:+UseParallelGC` (example: -XX:+UseG1GC).\n" +
  "# - HTTPS_PROXY: The location of the https proxy. (example: \"myuser@127.0.0.1:8080\")\n" +
  "# - HTTP_PROXY: The location of the http proxy. (example: \"myuser@127.0.0.1:8080\")\n" +
  "# - NO_PROXY: A comma separated lists of hosts, IP addresses or domains that can be\n" +
  "#   accessed directly. (example: \"foo.example.com,bar.example.com\")\n" +
  "#\n" +
  "###\n" +
  "FROM registry.access.redhat.com/ubi10/openjdk-25:1.24\n" +
  "\n" +
  "ENV LANGUAGE='en_US:en'\n" +
  "\n" +
  "\n" +
  "COPY target/lib/* /deployments/lib/\n" +
  "COPY target/*-runner.jar /deployments/quarkus-run.jar\n" +
  "\n" +
  "EXPOSE 8080\n" +
  "USER 185\n" +
  "ENV JAVA_OPTS=\"-Dquarkus.http.host=0.0.0.0 -Djava.util.logging.manager=org.jboss.logmanager.LogManager\"\n" +
  "ENV JAVA_APP_JAR=\"/deployments/quarkus-run.jar\"\n" +
  "\n" +
  "ENTRYPOINT [ \"/opt/jboss/container/java/run/run-java.sh\" ]\n" +
  "]]></c:unit>"

///|
///文本常量 xgen_text_94
let xgen_text_94 : String = "<c:unit xpl:outputMode=\"text\"><![CDATA[####\n" +
  "# This Dockerfile is used in order to build a container that runs the Quarkus application in native (no JVM) mode.\n" +
  "# It uses a micro base image, tuned for Quarkus native executables.\n" +
  "# It reduces the size of the resulting container image.\n" +
  "# Check https://quarkus.io/guides/quarkus-runtime-base-image for further information about this image.\n" +
  "#\n" +
  "# Before building the container image run:\n" +
  "#\n" +
  "# ./mvnw package -Dnative\n" +
  "#\n" +
  "# Then, build the image with:\n" +
  "#\n" +
  "# docker build . -f=src/main/docker/Dockerfile.native-micro -t=nop/\u{24}{appName}-app .\n" +
  "#\n" +
  "# Then run the container using:\n" +
  "#\n" +
  "# docker run -i --rm -p 8080:8080 nop/\u{24}{appName}-app\n" +
  "#\n" +
  "###\n" +
  "FROM quay.io/quarkus/quarkus-micro-image:2.0\n" +
  "WORKDIR /work/\n" +
  "RUN chown 1001 /work \\\n" +
  "    && chmod \"g+rwX\" /work \\\n" +
  "    && chown 1001:root /work\n" +
  "COPY --chown=1001:root target/*-runner /work/application\n" +
  "\n" +
  "EXPOSE 8080\n" +
  "USER 1001\n" +
  "\n" +
  "ENTRYPOINT [\"./application\", \"-Dquarkus.http.host=0.0.0.0\"]\n" +
  "]]></c:unit>"

///|
///文本常量 xgen_text_95
let xgen_text_95 : String = "<c:unit xpl:outputMode=\"text\"><![CDATA[####\n" +
  "# This Dockerfile is used in order to build a container that runs the Quarkus application in native (no JVM) mode.\n" +
  "#\n" +
  "# Before building the container image run:\n" +
  "#\n" +
  "# ./mvnw package -Dnative\n" +
  "#\n" +
  "# Then, build the image with:\n" +
  "#\n" +
  "# docker build . -f=src/main/docker/Dockerfile.native -t=nop/\u{24}{appName}-app .\n" +
  "#\n" +
  "# Then run the container using:\n" +
  "#\n" +
  "# docker run -i --rm -p 8080:8080 nop/\u{24}{appName}-app\n" +
  "#\n" +
  "###\n" +
  "FROM registry.access.redhat.com/ubi10/ubi-minimal:10.2\n" +
  "WORKDIR /work/\n" +
  "RUN chown 1001 /work \\\n" +
  "    && chmod \"g+rwX\" /work \\\n" +
  "    && chown 1001:root /work\n" +
  "COPY --chown=1001:root target/*-runner /work/application\n" +
  "\n" +
  "EXPOSE 8080\n" +
  "USER 1001\n" +
  "\n" +
  "ENTRYPOINT [\"./application\", \"-Dquarkus.http.host=0.0.0.0\"]\n" +
  "]]></c:unit>"

///|
///文本常量 xgen_text_96
let xgen_text_96 : String = "<c:unit xpl:outputMode=\"text\"><![CDATA[\n" +
  "package \u{24}{basePackageName}.app;\n" +
  "\n" +
  "import io.nop.boot.NopApplication;\n" +
  "import io.nop.core.initialize.CoreInitialization;\n" +
  "import io.nop.quarkus.core.QuarkusIntegration;\n" +
  "import io.quarkus.runtime.Quarkus;\n" +
  "import io.quarkus.runtime.ShutdownEvent;\n" +
  "import io.quarkus.runtime.StartupEvent;\n" +
  "import io.quarkus.runtime.annotations.QuarkusMain;\n" +
  "\n" +
  "import jakarta.enterprise.event.Observes;\n" +
  "\n" +
  "@QuarkusMain\n" +
  "public class \u{24}{moduleClassPrefix}Application {\n" +
  "    static String[] globalArgs;\n" +
  "\n" +
  "    public void start(@Observes StartupEvent event) {\n" +
  "        QuarkusIntegration.start();\n" +
  "\n" +
  "        new NopApplication().run(globalArgs);\n" +
  "    }\n" +
  "\n" +
  "    public void stop(@Observes ShutdownEvent event) {\n" +
  "        CoreInitialization.destroy();\n" +
  "    }\n" +
  "\n" +
  "    public static void main(String... args) {\n" +
  "        globalArgs = args;\n" +
  "        Quarkus.run(args);\n" +
  "    }\n" +
  "}\n" +
  "]]></c:unit>"

///|
///文本常量 xgen_text_97
let xgen_text_97 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<auth x:extends=\"\u{24}{moduleName}.action-auth.xml\" x:schema=\"/nop/schema/action-auth.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" >\n" +
  "    <site id=\"main\">\n" +
  "\n" +
  "    </site>\n" +
  "</auth>"

///|
///文本常量 xgen_text_98
let xgen_text_98 : String = "<data-auth x:schema=\"/nop/schema/data-auth.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "           xmlns:auth-gen=\"auth-gen\" xmlns:xpl=\"xpl\">\n" +
  "\n" +
  "<c:print>\n" +
  "    <x:gen-extends>\n" +
  "        <auth-gen:GenFromModules xpl:lib=\"/nop/auth/xlib/auth-gen.xlib\"/>\n" +
  "    </x:gen-extends>\n" +
  "</c:print>\n" +
  "</data-auth>"

///|
///文本常量 xgen_text_99
let xgen_text_99 : String = "<c:unit xpl:outputMode=\"text\"><![CDATA[\n" +
  "nop:\n" +
  "  debug: true\n" +
  "  auth:\n" +
  "    jwt:\n" +
  "      enc-key: \u{24}{\u{24}String.generateUUID()}\n" +
  "\n" +
  "    login:\n" +
  "      allow-create-default-user: true # 如果用户表为空，则自动创建缺省账户nop, 密码nop-test\n" +
  "\n" +
  "    site-map:\n" +
  "      static-config-path: /\u{24}{moduleId}/auth/app.action-auth.xml\n" +
  "      cache-timeout: 1s\n" +
  "      support-debug: true\n" +
  "\n" +
  "    data-auth-config-path: /\u{24}{moduleId}/auth/app.data-auth.xml\n" +
  "\n" +
  "  web:\n" +
  "    validate-page-model: true\n" +
  "\n" +
  "  orm:\n" +
  "    init-database-schema: true\n" +
  "\n" +
  "  datasource:\n" +
  "    driver-class-name: org.h2.Driver\n" +
  "    jdbc-url: jdbc:h2:./db/test\n" +
  "    username: sa\n" +
  "    password:\n" +
  "#    driver-class-name: com.mysql.cj.jdbc.Driver\n" +
  "#    jdbc-url: jdbc:mysql://127.0.0.1:3306/dev?useUnicode=true&characterEncoding=utf-8&useSSL=true&serverTimezone=UTC\n" +
  "#    username: nop\n" +
  "#    password: nop-test\n" +
  "\n" +
  "# 支持graphql __schema查询，\n" +
  "  graphql:\n" +
  "    schema-introspection:\n" +
  "      enabled: true\n" +
  "\n" +
  "# nop-actuator 随应用打包，但默认不启用：仅显式配置才注册端点\n" +
  "# （nop.actuator.enabled=true 且 nop.actuator.endpoint.<id>.enabled=true，限 admin 角色）\n" +
  "  actuator:\n" +
  "    enabled: false\n" +
  "\n" +
  "# devservices 会启用testcontainers来管理测试数据库\n" +
  "quarkus:\n" +
  "  dev:\n" +
  "    watch:\n" +
  "      enabled: false\n" +
  "\n" +
  "  live-reload:\n" +
  "    enabled: false\n" +
  "\n" +
  "  devservices:\n" +
  "    enabled: false\n" +
  "\n" +
  "  datasource:\n" +
  "    devservices:\n" +
  "      enabled: false\n" +
  "\n" +
  "  http:\n" +
  "    host: 0.0.0.0\n" +
  "    cors: true\n" +
  "\n" +
  "  log:\n" +
  "    level: INFO\n" +
  "\n" +
  "    category:\n" +
  "      \"io.nop\":\n" +
  "        level: INFO\n" +
  "]]></c:unit>"

///|
///文本常量 xgen_text_100
let xgen_text_100 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<project xmlns=\"http://maven.apache.org/POM/4.0.0\"\n" +
  "         xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "         xsi:schemaLocation=\"http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd\">\n" +
  "    <parent>\n" +
  "        <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}</artifactId>\n" +
  "        <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "        <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "    </parent>\n" +
  "\n" +
  "    <modelVersion>4.0.0</modelVersion>\n" +
  "\n" +
  "    <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-codegen</artifactId>\n" +
  "\n" +
  "\n" +
  "    <packaging>jar</packaging>\n" +
  "\n" +
  "    <dependencies>\n" +
  "        <!-- 解析orm.xlsx模型文件需要依赖 -->\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-ooxml-xlsx</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-orm</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <!-- 解析api.xlsx模型文件需要依赖 -->\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-graphql-core</artifactId>\n" +
  "        </dependency>\n" +
  "        \n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-xlang-debugger</artifactId>\n" +
  "        </dependency>\n" +
  "    </dependencies>\n" +
  "\n" +
  "    <build>\n" +
  "        <plugins>\n" +
  "            <plugin>\n" +
  "                <groupId>org.codehaus.mojo</groupId>\n" +
  "                <artifactId>exec-maven-plugin</artifactId>\n" +
  "            </plugin>\n" +
  "        </plugins>\n" +
  "    </build>\n" +
  "\n" +
  "</project>"

///|
///文本常量 xgen_text_101
let xgen_text_101 : String = "<c:script xpl:ignoreTag=\"true\"><![CDATA[\n" +
  "// 根据ORM模型生成dao/entity/xbiz\n" +
  "codeGenerator.withTargetDir(\"../\").renderModel('../../model/\u{24}{moduleName}.orm.xml','/nop/templates/orm', '/',\u{24}scope);\n" +
  "codeGenerator.withTargetDir(\"../\u{24}{appName}-dao/src/main/java\").renderModel('../../\u{24}{appName}-dao/src/main/resources/_vfs/\u{24}{moduleId}/orm/app.orm.xml',\n" +
  "    '/nop/templates/orm-entity','/',\u{24}scope);\n" +
  "]]></c:script>\n" +
  ""

///|
///文本常量 xgen_text_102
let xgen_text_102 : String = "<c:unit xpl:outputMode=\"text\"><![CDATA[\n" +
  "package \u{24}{basePackageName}.codegen;\n" +
  "\n" +
  "import io.nop.api.core.config.AppConfig;\n" +
  "import io.nop.codegen.XCodeGenerator;\n" +
  "import io.nop.commons.util.MavenDirHelper;\n" +
  "import io.nop.core.CoreConfigs;\n" +
  "import io.nop.core.CoreConstants;\n" +
  "import io.nop.core.initialize.CoreInitialization;\n" +
  "\n" +
  "import java.io.File;\n" +
  "\n" +
  "// 辅助调试所生成的临时代码\n" +
  "public class \u{24}{moduleClassPrefix}CodeGen {\n" +
  "    public static void main(String[] args) {\n" +
  "        AppConfig.getConfigProvider().updateConfigValue(CoreConfigs.CFG_CORE_MAX_INITIALIZE_LEVEL, CoreConstants.INITIALIZER_PRIORITY_ANALYZE);\n" +
  "\n" +
  "        CoreInitialization.initialize();\n" +
  "        try {\n" +
  "            File projectDir = MavenDirHelper.projectDir(\u{24}{moduleClassPrefix}CodeGen.class);\n" +
  "            XCodeGenerator.runPostcompile(projectDir, \"/\", false);\n" +
  "        } finally {\n" +
  "            CoreInitialization.destroy();\n" +
  "        }\n" +
  "    }\n" +
  "}\n" +
  "]]></c:unit>"

///|
///文本常量 xgen_text_103
let xgen_text_103 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<project xmlns=\"http://maven.apache.org/POM/4.0.0\"\n" +
  "         xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "         xsi:schemaLocation=\"http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd\">\n" +
  "    <parent>\n" +
  "        <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}</artifactId>\n" +
  "        <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "        <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "    </parent>\n" +
  "\n" +
  "    <modelVersion>4.0.0</modelVersion>\n" +
  "\n" +
  "    <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-dao</artifactId>\n" +
  "\n" +
  "    <dependencies>\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-api-core</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-orm</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <!-- 仅仅用来控制模块编译顺序 -->\n" +
  "        <dependency>\n" +
  "            <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-codegen</artifactId>\n" +
  "            <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "            <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "    </dependencies>\n" +
  "\n" +
  "</project>"

///|
///文本常量 xgen_text_104
let xgen_text_104 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "package \u{24}{basePackageName}.biz;\n" +
  "\n" +
  "import io.nop.orm.biz.ICrudBiz;\n" +
  "\n" +
  "import \u{24}{entityModel.name};\n" +
  "<c:if test=\"\u{24}{entityModel.containsTag('use-approval')}\">\n" +
  "import io.nop.wf.core.biz.IApprovableBiz;\n" +
  "</c:if>\n" +
  "\n" +
  "public interface I\u{24}{entityModel.shortName}Biz extends ICrudBiz&lt;\u{24}{entityModel.shortName}><c:if test=\"\u{24}{entityModel.containsTag('use-approval')}\">, IApprovableBiz&lt;\u{24}{entityModel.shortName}></c:if>{\n" +
  "\n" +
  "}\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xgen_text_105
let xgen_text_105 : String = "<c:unit xpl:outputMode=\"text\">package \u{24}{basePackageName}.dao;\n" +
  "\n" +
  "@SuppressWarnings({\"PMD\",\"java:S116\"})\n" +
  "public interface _\u{24}{moduleClassPrefix}DaoConstants {\n" +
  "    <c:if test=\"\u{24}{!useCoreModule}\">\n" +
  "    <c:for var=\"dict\" items=\"\u{24}{ormModel.dicts}\">\n" +
  "        <c:script>\n" +
  "            const intValue = dict.valueType == 'int';\n" +
  "            const dictPrefix = dict.name.\u{24}lastPart('/').replace('-','_').toUpperCase();\n" +
  "        </c:script>\n" +
  "        <c:for var=\"option\" items=\"\u{24}{dict.options}\">\n" +
  "            <c:if test=\"\u{24}{option.code?.\u{24}strip() != null}\">\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{intValue}\"><![CDATA[\n" +
  "    /**\n" +
  "     * \u{24}{dict.label}: \u{24}{option.label} \u{24}{option.description}\n" +
  "     */\n" +
  "    int \u{24}{dictPrefix}_\u{24}{option.code} = \u{24}{option.value};\n" +
  "                    ]]></when>\n" +
  "                    <otherwise><![CDATA[\n" +
  "    /**\n" +
  "     * \u{24}{dict.label}: \u{24}{option.label} \u{24}{option.description}\n" +
  "     */\n" +
  "    String \u{24}{dictPrefix}_\u{24}{option.code} = \u{24}{option.value.toString().\u{24}quote()};\n" +
  "                    ]]></otherwise>\n" +
  "                </c:choose>\n" +
  "            </c:if>\n" +
  "        </c:for>\n" +
  "    </c:for>\n" +
  "    </c:if>\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_106
let xgen_text_106 : String = "<c:unit xpl:outputMode=\"text\">package \u{24}{basePackageName}.dao.mapper;\n" +
  "\n" +
  "import io.nop.api.core.annotations.orm.SqlLibMapper;\n" +
  "\n" +
  "@SqlLibMapper(\"/\u{24}{moduleId}/sql/\u{24}{entityModel.shortName}.sql-lib.xml\")\n" +
  "public interface \u{24}{entityModel.shortName}Mapper{\n" +
  "\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_107
let xgen_text_107 : String = "<c:unit xpl:outputMode=\"text\"><![CDATA[package \u{24}{basePackageName}.dao;\n" +
  "\n" +
  "public interface \u{24}{moduleClassPrefix}DaoConstants extends _\u{24}{moduleClassPrefix}DaoConstants{\n" +
  "\n" +
  "}\n" +
  "]]></c:unit>"

///|
///文本常量 xgen_text_108
let xgen_text_108 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\" x:extends=\"\u{24}{deltaDir? 'super':null}\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <c:for var=\"entityModel\" items=\"\u{24}{ormModel.entityModels.filter(m=>m.tagSet?.contains('mapper'))}\">\n" +
  "    <bean id=\"\u{24}{basePackageName}.dao.mapper.\u{24}{entityModel.shortName}Mapper\"\n" +
  "        class=\"io.nop.orm.sql_lib.proxy.SqlLibProxyFactoryBean\"\n" +
  "        ioc:type=\"@bean:id\" ioc:bean-method=\"build\">\n" +
  "        <property name=\"mapperClass\" value=\"@bean:type\" />\n" +
  "    </bean>\n" +
  "    </c:for>\n" +
  "</beans>"

///|
///文本常量 xgen_text_109
let xgen_text_109 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<orm x:schema=\"/nop/schema/orm/orm.xdef\"\n" +
  "     x:extends=\"\u{24}{deltaDir? 'super,' + deltaDir+'/' : ''}_app.orm.xml\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"/nop/schema/xpl.xdef\">\n" +
  "\n" +
  "    <entities>\n" +
  "    </entities>\n" +
  "</orm>"

///|
///文本常量 xgen_text_110
let xgen_text_110 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<c:unit xpl:outputMode=\"text\">\n" +
  "    <c:import from=\"/nop/codegen/xlib/gen.xlib\"/>\n" +
  "\n" +
  "    <gen:DslModelToXNode model=\"\u{24}{ormModel}\" defaultXdefPath=\"/nop/schema/orm/orm.xdef\" xpl:return=\"ormNode\"/>\n" +
  "    <c:script><![CDATA[\n" +
  "ormNode.removeAttr('ext:extends');\n" +
  "ormNode.setAttr('xmlns:i18n-en','i18n-en');\n" +
  "ormNode.setAttr('xmlns:ref-i18n-en','ref-i18n-en');\n" +
  "ormNode.setAttr('xmlns:ext','ext');\n" +
  "ormNode.setAttr('xmlns:orm-gen','orm-gen');\n" +
  "ormNode.setAttr('xmlns:xpl','xpl');\n" +
  "ormNode.setAttr('xmlns:ui','ui');\n" +
  "ormNode.prependBodyXml(`<x:gen-extends x:override=\"replace\"><orm-gen:DefaultGenExtends xpl:lib=\"/nop/orm/xlib/orm-gen.xlib\" /></x:gen-extends>`);\n" +
  "ormNode.prependBodyXml(`<x:post-extends x:override=\"replace\"><orm-gen:DefaultPostExtends xpl:lib=\"/nop/orm/xlib/orm-gen.xlib\" /></x:post-extends>`);\n" +
  "\n" +
  "]]></c:script>\u{24}{ormNode.outerXml(false,false)}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_111
let xgen_text_111 : String = "<sql-lib x:schema=\"/nop/schema/orm/sql-lib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"  x:extends=\"\u{24}{deltaDir? 'super':null}\">\n" +
  "    <sqls>\n" +
  "\n" +
  "    </sqls>\n" +
  "</sql-lib>"

///|
///文本常量 xgen_text_112
let xgen_text_112 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<project xmlns=\"http://maven.apache.org/POM/4.0.0\"\n" +
  "         xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "         xsi:schemaLocation=\"http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd\">\n" +
  "    <parent>\n" +
  "        <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}</artifactId>\n" +
  "        <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "        <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "    </parent>\n" +
  "\n" +
  "    <modelVersion>4.0.0</modelVersion>\n" +
  "\n" +
  "    <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-meta</artifactId>\n" +
  "\n" +
  "    <dependencies>\n" +
  "        <!-- 仅仅用来控制模块编译顺序 -->\n" +
  "        <dependency>\n" +
  "            <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-codegen</artifactId>\n" +
  "            <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "            <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-dao</artifactId>\n" +
  "            <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "            <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "    </dependencies>\n" +
  "\n" +
  "    <build>\n" +
  "        <plugins>\n" +
  "            <plugin>\n" +
  "                <groupId>org.codehaus.mojo</groupId>\n" +
  "                <artifactId>exec-maven-plugin</artifactId>\n" +
  "                <configuration>\n" +
  "                    <classpathScope>test</classpathScope>\n" +
  "                </configuration>\n" +
  "            </plugin>\n" +
  "        </plugins>\n" +
  "    </build>\n" +
  "\n" +
  "</project>"

///|
///文本常量 xgen_text_113
let xgen_text_113 : String = "<c:script xpl:ignoreTag=\"true\">\n" +
  "// CRUD API generation is disabled by default.\n" +
  "// To enable, uncomment the following code or pass generateCrudApi=true.\n" +
  "/*\n" +
  "codeGenerator.withTplDir('/nop/templates/crud-api')\n" +
  "    .withTargetDir(\"../\u{24}{appName}-api/src/main/java\")\n" +
  "    .execute(\"/\", { moduleId: \"\u{24}{moduleId}\", apiPackageName: \"\u{24}{basePackageName}.api\" }, \u{24}scope);\n" +
  "*/\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xgen_text_114
let xgen_text_114 : String = "<c:script xpl:ignoreTag=\"true\">\n" +
  "codeGenerator.withTplDir('/nop/templates/i18n').execute(\"/\",{ moduleId: \"\u{24}{moduleId}\" },\u{24}scope);\n" +
  "</c:script>"

///|
///文本常量 xgen_text_115
let xgen_text_115 : String = "<c:script xpl:ignoreTag=\"true\">\n" +
  "codeGenerator.renderModel('/\u{24}{moduleId}/orm/app.orm.xml','/nop/templates/meta', '/',\u{24}scope);\n" +
  "</c:script>"

///|
///文本常量 xgen_text_116
let xgen_text_116 : String = "<c:unit xpl:outputMode=\"text\"><![CDATA[# __XGEN_FORCE_OVERRIDE__\n" +
  "label: \u{24}{dict.label}\n" +
  "locale: \u{24}{dict.locale || 'zh-CN'}\n" +
  "valueType: \u{24}{dict.valueType}\n" +
  "description: \u{24}{dict.description}\n" +
  "options:]]>\n" +
  "<c:for var=\"option\" items=\"\u{24}{dict.options}\">\n" +
  "  - label: \u{24}{option.label.\u{24}escapeYaml()}\n" +
  "    value: \u{24}{dict.valueType == 'int' ? option.value : option.value.toString().\u{24}escapeYaml()}\n" +
  "    description: \u{24}{option.description?.\u{24}escapeYaml()}\n" +
  "  <c:if test=\"\u{24}{option.internal}\">\n" +
  "    internal: true\n" +
  "  </c:if>\n" +
  "  <c:if test=\"\u{24}{option.deprecated}\">\n" +
  "    deprecated: true\n" +
  "  </c:if>\n" +
  "</c:for>\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_117
let xgen_text_117 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<project xmlns=\"http://maven.apache.org/POM/4.0.0\"\n" +
  "         xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "         xsi:schemaLocation=\"http://maven.apache.org/POM/4.0.0 http://maven.apache.org/xsd/maven-4.0.0.xsd\">\n" +
  "    <parent>\n" +
  "        <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}</artifactId>\n" +
  "        <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "        <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "    </parent>\n" +
  "\n" +
  "    <modelVersion>4.0.0</modelVersion>\n" +
  "\n" +
  "    <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-service</artifactId>\n" +
  "\n" +
  "    <dependencies>\n" +
  "        <dependency>\n" +
  "            <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-dao</artifactId>\n" +
  "            <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "            <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <!-- 仅仅用来控制模块编译顺序 -->\n" +
  "        <dependency>\n" +
  "            <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-codegen</artifactId>\n" +
  "            <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "            <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <artifactId>\u{24}{ormModel['ext:mavenArtifactId']}-meta</artifactId>\n" +
  "            <groupId>\u{24}{ormModel['ext:mavenGroupId']}</groupId>\n" +
  "            <version>\u{24}{ormModel['ext:mavenVersion'] || '1.0.0-SNAPSHOT'}</version>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-biz</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-biz-file-core</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-config</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-ioc</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-sys-dao</artifactId>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>io.github.entropy-cloud</groupId>\n" +
  "            <artifactId>nop-autotest-junit</artifactId>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>org.junit.jupiter</groupId>\n" +
  "            <artifactId>junit-jupiter</artifactId>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>org.junit.jupiter</groupId>\n" +
  "            <artifactId>junit-jupiter-params</artifactId>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>com.h2database</groupId>\n" +
  "            <artifactId>h2</artifactId>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "\n" +
  "        <dependency>\n" +
  "            <groupId>com.mysql</groupId>\n" +
  "            <artifactId>mysql-connector-j</artifactId>\n" +
  "            <scope>test</scope>\n" +
  "        </dependency>\n" +
  "    </dependencies>\n" +
  "\n" +
  "    <build>\n" +
  "        <plugins>\n" +
  "            <plugin>\n" +
  "                <groupId>org.codehaus.mojo</groupId>\n" +
  "                <artifactId>exec-maven-plugin</artifactId>\n" +
  "            </plugin>\n" +
  "        </plugins>\n" +
  "    </build>\n" +
  "\n" +
  "\n" +
  "</project>"

///|
///文本常量 xgen_text_118
let xgen_text_118 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "package \u{24}{basePackageName}.service.entity;\n" +
  "\n" +
  "import io.nop.api.core.annotations.biz.BizModel;\n" +
  "import io.nop.biz.crud.CrudBizModel;\n" +
  "\n" +
  "import \u{24}{basePackageName}.biz.I\u{24}{entityModel.shortName}Biz;\n" +
  "import \u{24}{entityModel.className || entityModel.name};\n" +
  "\n" +
  "@BizModel(\"\u{24}{entityModel.shortName}\")\n" +
  "public class \u{24}{entityModel.shortName}BizModel extends CrudBizModel&lt;\u{24}{entityModel.shortName}> implements I\u{24}{entityModel.shortName}Biz{\n" +
  "    public \u{24}{entityModel.shortName}BizModel(){\n" +
  "        setEntityName(\u{24}{entityModel.shortName}.class.getName());\n" +
  "    }\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_119
let xgen_text_119 : String = "<c:unit xpl:outputMode=\"text\">package \u{24}{basePackageName}.service;\n" +
  "\n" +
  "public interface \u{24}{moduleClassPrefix}Configs{\n" +
  "	\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_120
let xgen_text_120 : String = "<c:unit xpl:outputMode=\"text\">package \u{24}{basePackageName}.service;\n" +
  "\n" +
  "public interface \u{24}{moduleClassPrefix}Constants{\n" +
  "	\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_121
let xgen_text_121 : String = "<c:unit xpl:outputMode=\"text\">package \u{24}{basePackageName}.service;\n" +
  "\n" +
  "public interface \u{24}{moduleClassPrefix}Errors{\n" +
  "	\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_122
let xgen_text_122 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<data-auth x:schema=\"/nop/schema/data-auth.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <objs>\n" +
  "\n" +
  "    </objs>\n" +
  "</data-auth>"

///|
///文本常量 xgen_text_123
let xgen_text_123 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:ioc=\"ioc\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"  x:extends=\"/nop/biz/defaults/service-base.beans.xml\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <c:for var=\"entityModel\" items=\"\u{24}{ormModel.entityModels}\">\n" +
  "    <bean id=\"\u{24}{basePackageName}.service.entity.\u{24}{entityModel.shortName}BizModel\" ioc:type=\"@bean:id\"\n" +
  "          ioc:default=\"true\" xpl:if=\"!entityModel.notGenCode\"/>\n" +
  "        <bean id=\"biz_\u{24}{entityModel.shortName}\" class=\"io.nop.biz.proxy.BizProxyFactoryBean\" xpl:if=\"!entityModel.notGenCode\"\n" +
  "              ioc:type=\"\u{24}{basePackageName}.biz.I\u{24}{entityModel.shortName}Biz\" ioc:force-lazy-property=\"true\" lazy-init=\"true\" primary=\"true\">\n" +
  "            <property name=\"bizObjName\" value=\"\u{24}{entityModel.shortName}\"/>\n" +
  "        </bean>\n" +
  "    </c:for>\n" +
  "</beans>"

///|
///文本常量 xgen_text_124
let xgen_text_124 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns=\"http://www.springframework.org/schema/beans\"\n" +
  "       xmlns:xsi=\"http://www.w3.org/2001/XMLSchema-instance\"\n" +
  "       xsi:schemaLocation=\"http://www.springframework.org/schema/beans\n" +
  "        http://www.springframework.org/schema/beans/spring-beans-2.5.xsd\">\n" +
  "\n" +
  "    <import resource=\"_dao.beans.xml\"/>\n" +
  "    <import resource=\"_service.beans.xml\" />\n" +
  "</beans>"

///|
///文本常量 xgen_text_125
let xgen_text_125 : String = "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\"\n" +
  "    tagSet=\"\u{24}{entityModel.containsTag('not-pub')?'not-pub':null}\"\n" +
  "    x:extends=\"\u{24}{entityModel.containsTag('use-approval') ? '/nop/wf/base/approval-support.xbiz' : null}\">\n" +
  "\n" +
  "    <x:gen-extends xpl:ignoreTag=\"true\">\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"\u{24}{entityModel.name}\" xpl:disableNs=\"xpl\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends xpl:ignoreTag=\"true\">\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" xpl:disableNs=\"xpl\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions>\n" +
  "\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xgen_text_126
let xgen_text_126 : String = "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "    x:extends=\"_\u{24}{entityModel.shortName}.xbiz\">\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xgen_text_127
let xgen_text_127 : String = "<c:unit xpl:outputMode=\"text\">package \u{24}{objMeta.packageName}._gen;\n" +
  "\n" +
  "import io.nop.commons.collections.KeyedList; //NOPMD NOSONAR - suppressed UnusedImports - Used for List Prop\n" +
  "import io.nop.core.lang.json.IJsonHandler;\n" +
  "import \u{24}{objMeta.packageName}.\u{24}{objSchema.simpleClassName};\n" +
  "import io.nop.commons.util.ClassHelper;\n" +
  "\n" +
  "<c:script>\n" +
  "import io.nop.commons.type.StdDataType;\n" +
  "\n" +
  "let baseClass = objSchema.extendsType || 'io.nop.core.resource.component.AbstractComponentModel';\n" +
  "if(objSchema.refSchema)\n" +
  "    baseClass = objSchema.refSchema.className;\n" +
  "\n" +
  "let implIfs = null;\n" +
  "if(objSchema.implementsTypes.size() > 0)\n" +
  "   implIfs = 'implements ' + objSchema.implementsTypes.join(',');\n" +
  "\n" +
  "function build_defaults(prop){\n" +
  "   if(prop.schema.isKeyedListType()){\n" +
  "      return \"= KeyedList.emptyList()\"\n" +
  "   } else if(prop.schema.isListSchema()){\n" +
  "      return \"= java.util.Collections.emptyList()\"\n" +
  "   } else if(prop.schema.isMapType() and prop.childName){\n" +
  "      return \"= java.util.Collections.emptyMap()\"\n" +
  "   }\n" +
  "   return StdDataType.toInitializer(prop.defaultValue,prop.type);\n" +
  "}\n" +
  "</c:script>\n" +
  "\n" +
  "// tell cpd to start ignoring code - CPD-OFF\n" +
  "/**\n" +
  " * generate from \u{24}{objSchema.resourcePath()} &lt;p>\n" +
  " * \u{24}{objSchema.description?.\u{24}replace('*/','* /')?.\u{24}replace(\"\\n\",\"\\n * \")}\n" +
  " */\n" +
  "@SuppressWarnings({\"PMD.UselessOverridingMethod\",\"PMD.UnusedLocalVariable\",\n" +
  "    \"PMD.UnnecessaryFullyQualifiedName\",\"PMD.EmptyControlStatement\",\"java:S116\",\"java:S101\",\"java:S1128\",\"java:S1161\"})\n" +
  "public abstract class _\u{24}{objSchema.simpleClassName} extends \u{24}{baseClass} \u{24}{implIfs}{\n" +
  "    <c:for var=\"prop\" items=\"\u{24}{objSchema.localProps}\">\n" +
  "        <c:continue xpl:if=\"prop.name.indexOf(':')>0\" />\n" +
  "    /**\n" +
  "     *  \u{24}{prop.displayName}\n" +
  "     * xml name: \u{24}{prop.xmlName}\n" +
  "     * \u{24}{prop.description?.\u{24}replace('*/','* /')?.\u{24}replace(\"\\n\",\"\\n     * \")}\n" +
  "     */\n" +
  "    private \u{24}{prop.schema.isKeyedListType()? 'KeyedList&lt;' + prop.componentType+'>': prop.type} _\u{24}{prop.name} \u{24}{build_defaults(prop)};\n" +
  "    </c:for>\n" +
  "\n" +
  "\n" +
  "    <c:for var=\"prop\" items=\"\u{24}{objSchema.localProps}\">\n" +
  "        <c:continue xpl:if=\"prop.name.indexOf(':')>0\" /><c:if test=\"\u{24}{!prop.schema.type}\"><c:throw errorCode=\"null type\" params=\"\u{24}{{prop}}\" /></c:if>\n" +
  "    /**\n" +
  "     * \u{24}{prop.displayName}\n" +
  "     * xml name: \u{24}{prop.xmlName}\n" +
  "     *  \u{24}{prop.description?.\u{24}replace('*/','* /')?.\u{24}replace(\"\\n\",\"\\n     * \")}\n" +
  "     */\n" +
  "    \u{24}{prop.deprecated ? '@Deprecated': ''}\n" +
  "    public \u{24}{prop.schema!.type!} \u{24}{prop.methodGetName}(){\n" +
  "      return _\u{24}{prop.name};\n" +
  "    }\n" +
  "\n" +
  "    \u{24}{prop.deprecated ? '@Deprecated': ''}\n" +
  "    public void \u{24}{prop.methodSetName}(\u{24}{prop.schema.type} value){\n" +
  "        checkAllowChange();\n" +
  "        <c:choose>\n" +
  "           <when test=\"\u{24}{prop.schema.isKeyedListType()}\">\u{24}{\u{24}.checkArgument(prop.componentType and !prop.componentType.anyType,\"not define beanClass for prop:\"+objSchema.simpleClassName+'.'+prop.name)}\n" +
  "        this._\u{24}{prop.name} = KeyedList.fromList(value, \u{24}{prop.componentType}::\u{24}{prop.schema.keyProp.\u{24}methodGet()});\n" +
  "           </when>\n" +
  "           <otherwise>\n" +
  "        this._\u{24}{prop.name} = value;\n" +
  "           </otherwise>\n" +
  "        </c:choose>\n" +
  "    }\n" +
  "\n" +
  "    <c:if test=\"\u{24}{prop.schema.isKeyedListType() and prop.childName}\">\n" +
  "    public \u{24}{prop.componentType!} get\u{24}{prop.childName.\u{24}capitalize()}(String name){\n" +
  "        return this._\u{24}{prop.name}.getByKey(name);\n" +
  "    }\n" +
  "\n" +
  "    public boolean has\u{24}{prop.childName.\u{24}capitalize()}(String name){\n" +
  "        return this._\u{24}{prop.name}.containsKey(name);\n" +
  "    }\n" +
  "\n" +
  "    public void add\u{24}{prop.childName.\u{24}capitalize()}(\u{24}{prop.componentType} item) {\n" +
  "        checkAllowChange();\n" +
  "        java.util.List&lt;\u{24}{prop.componentType}> list = this.\u{24}{prop.name.\u{24}methodGet()}();\n" +
  "        if (list == null || list.isEmpty()) {\n" +
  "            list = new KeyedList&lt;>(\u{24}{prop.componentType}::\u{24}{prop.schema.keyProp.\u{24}methodGet()});\n" +
  "            \u{24}{prop.name.\u{24}methodSet()}(list);\n" +
  "        }\n" +
  "        list.add(item);\n" +
  "    }\n" +
  "    </c:if>\n" +
  "\n" +
  "    <c:if test=\"\u{24}{prop.schema.isKeyedListType()}\">\n" +
  "    public java.util.Set&lt;String> keySet_\u{24}{prop.name}(){\n" +
  "        return this._\u{24}{prop.name}.keySet();\n" +
  "    }\n" +
  "\n" +
  "    public boolean has\u{24}{prop.name.\u{24}capitalize()}(){\n" +
  "        return !this._\u{24}{prop.name}.isEmpty();\n" +
  "    }\n" +
  "    </c:if>\n" +
  "\n" +
  "    <c:if test=\"\u{24}{prop.schema.isMapType() and prop.childName}\">\n" +
  "    public \u{24}{prop.schema.type.mapValueType!} get\u{24}{prop.childName.\u{24}capitalize()}(String name){\n" +
  "        return this._\u{24}{prop.name}.get(name);\n" +
  "    }\n" +
  "\n" +
  "    public boolean has\u{24}{prop.childName.\u{24}capitalize()}(String name){\n" +
  "        return this._\u{24}{prop.name}.containsKey(name);\n" +
  "    }\n" +
  "    </c:if>\n" +
  "\n" +
  "    <c:if test=\"\u{24}{prop.schema.isMapType()}\">\n" +
  "    public boolean has\u{24}{prop.name.\u{24}capitalize()}(){\n" +
  "        return this._\u{24}{prop.name} != null &amp;&amp; !this._\u{24}{prop.name}.isEmpty();\n" +
  "    }\n" +
  "    </c:if>\n" +
  "    </c:for>\n" +
  "\n" +
  "    @Override\n" +
  "    public void freeze(boolean cascade){\n" +
  "        if(frozen()) return;\n" +
  "        super.freeze(cascade);\n" +
  "\n" +
  "        if(cascade){ //NOPMD - suppressed EmptyControlStatement - Auto Gen Code\n" +
  "        <c:for var=\"prop\" items=\"\u{24}{objSchema.localProps}\">\n" +
  "         <c:continue xpl:if=\"prop.name.indexOf(':')>0\" />\n" +
  "            <c:if test=\"\u{24}{!prop.schema.isSimpleSchema()}\">\n" +
  "           this._\u{24}{prop.name} = io.nop.api.core.util.FreezeHelper.deepFreeze(this._\u{24}{prop.name});\n" +
  "            </c:if>\n" +
  "        </c:for>\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    protected void outputJson(IJsonHandler out){\n" +
  "        super.outputJson(out);\n" +
  "        <c:for var=\"prop\" items=\"\u{24}{objSchema.localProps}\">\n" +
  "            <c:continue xpl:if=\"prop.name.indexOf(':')>0\" />\n" +
  "        out.putNotNull(\"\u{24}{prop.name}\",this.\u{24}{prop.methodGetName}());</c:for>\n" +
  "    }\n" +
  "\n" +
  "    public \u{24}{objSchema.simpleClassName} cloneInstance(){\n" +
  "        \u{24}{objSchema.simpleClassName} instance = newInstance();\n" +
  "        this.copyTo(instance);\n" +
  "        return instance;\n" +
  "    }\n" +
  "\n" +
  "    protected void copyTo(\u{24}{objSchema.simpleClassName} instance){\n" +
  "        super.copyTo(instance);\n" +
  "        <c:for var=\"prop\" items=\"\u{24}{objSchema.localProps}\">\n" +
  "          <c:continue xpl:if=\"prop.name.indexOf(':')>0\" />\n" +
  "        instance.\u{24}{prop.methodSetName}(this.\u{24}{prop.methodGetName}());</c:for>\n" +
  "    }\n" +
  "\n" +
  "    protected \u{24}{objSchema.simpleClassName} newInstance(){\n" +
  "        return (\u{24}{objSchema.simpleClassName}) ClassHelper.newInstance(getClass());\n" +
  "    }\n" +
  "}\n" +
  " // resume CPD analysis - CPD-ON\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_128
let xgen_text_128 : String = "<c:unit xpl:outputMode=\"text\">package \u{24}{objMeta.packageName};\n" +
  "\n" +
  "import \u{24}{objMeta.packageName}._gen._\u{24}{objSchema.simpleClassName};\n" +
  "\n" +
  "public class \u{24}{objSchema.simpleClassName} extends _\u{24}{objSchema.simpleClassName}{\n" +
  "    public \u{24}{objSchema.simpleClassName}(){\n" +
  "\n" +
  "    }\n" +
  "}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_129
let xgen_text_129 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "\"x:extends\": _\u{24}{moduleName}-web.i18n.yaml\n" +
  "\n" +
  "# key: \"value\"\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_130
let xgen_text_130 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "child:\u{24}{child}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_131
let xgen_text_131 : String = "<c:unit>\u{24}{sub}</c:unit>"

///|
///文本常量 xgen_text_132
let xgen_text_132 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "disabled:\u{24}{child}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_133
let xgen_text_133 : String = "<c:unit xpl:outputMode=\"text\">\u{24}{currentTime}</c:unit>"

///|
///文本常量 xgen_text_134
let xgen_text_134 : String = "<c:unit xpl:outputMode=\"text\">\u{24}{currentTime}</c:unit>"

///|
///文本常量 xgen_text_135
let xgen_text_135 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "__XGEN_FORCE_OVERRIDE__\n" +
  "enabled:\u{24}{child}\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_136
let xgen_text_136 : String = "<c:unit xpl:outputMode=\"text\">\u{24}{currentTime}</c:unit>"

///|
///文本常量 xgen_text_137
let xgen_text_137 : String = "<c:unit xmlns:c=\"c\"><c:out escape=\"none\"><![CDATA[<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!DOCTYPE mapper PUBLIC \"-//mybatis.org//DTD Mapper 3.0//EN\" \"http://mybatis.org/dtd/mybatis-3-mapper.dtd\">\n" +
  "]]></c:out>\n" +
  "    <c:import from=\"/xlib/mapper-gen.xlib\" />\n" +
  "    <c:script>\n" +
  "      function colType(col){\n" +
  "        return xpl('mapper-gen:ColJdbcType',{col});\n" +
  "      }\n" +
  "    </c:script>\n" +
  "\n" +
  "    <mapper namespace=\"\u{24}{entityModel.className}Mapper\">\n" +
  "\n" +
  "        <!-- 基础结果映射 -->\n" +
  "        <resultMap id=\"BaseResultMap\" type=\"\u{24}{entityModel.className}\">\n" +
  "            <c:for var=\"col\" items=\"\u{24}{entityModel.columns}\">\n" +
  "                <c:script>if(col.notGenCode) continue</c:script>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{col.primary}\">\n" +
  "                        <id column=\"\u{24}{col.code}\" property=\"\u{24}{col.name}\" jdbcType=\"\u{24}{colType(col)}\"/>\n" +
  "                    </when>\n" +
  "                    <otherwise>\n" +
  "                        <result column=\"\u{24}{col.code}\" property=\"\u{24}{col.name}\" jdbcType=\"\u{24}{colType(col)}\"/>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "            </c:for>\n" +
  "        </resultMap>\n" +
  "\n" +
  "        <!-- 基础列列表 -->\n" +
  "        <sql id=\"Base_Column_List\">\n" +
  "            <c:for var=\"col\" items=\"\u{24}{entityModel.columns}\" index=\"index\">\n" +
  "                <c:script>if(col.notGenCode) continue</c:script>\n" +
  "                <c:if test=\"\u{24}{index != 0}\">,</c:if>\u{24}{col.code}\n" +
  "            </c:for>\n" +
  "        </sql>\n" +
  "\n" +
  "        <!-- 插入语句 -->\n" +
  "        <insert id=\"insert\" parameterType=\"\u{24}{entityModel.className}\">\n" +
  "            INSERT INTO \u{24}{entityModel.tableName} (\n" +
  "            <include refid=\"Base_Column_List\"/>\n" +
  "            ) VALUES (\n" +
  "            <c:for var=\"col\" items=\"\u{24}{entityModel.columns}\" index=\"index\">\n" +
  "                <c:script>if(col.notGenCode) continue</c:script>\n" +
  "                 <c:if test=\"\u{24}{index != 0}\">,</c:if>\u{24}{'#'}{\u{24}{col.name},jdbcType=\u{24}{colType(col)}}\n" +
  "            </c:for>\n" +
  "            )\n" +
  "        </insert>\n" +
  "\n" +
  "    </mapper>\n" +
  "</c:unit>"

///|
///文本常量 xgen_text_138
let xgen_text_138 : String = "<mapper x:schema=\"/nop/spring/schema/mapper.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "    x:extends=\"_gen/\u{24}{entityModel.shortName}.mapper.xml\">\n" +
  "</mapper>"

///|
///文本常量 xgen_text_139
let xgen_text_139 : String = "<c:script>1 + 1</c:script>\n" + ""

///|
///文本常量 xgen_text_140
let xgen_text_140 : String = "<c:unit xpl:outputMode=\"text\">{\n" +
  "    \u{24}{track(metaModel)}\n" +
  "    objName3: \"\u{24}{metaModel.name}\",\n" +
  "    displayName: \"\u{24}{metaModel.displayName}\",\n" +
  "    tagSet: \"\u{24}{metaModel.tagSet}\"\n" +
  "}</c:unit>"

///|
///文本常量 xgen_text_141
let xgen_text_141 : String = "<c:unit xpl:outputMode=\"text\">{\n" +
  "    \"x:extends\": \"_main.page.json5\",\n" +
  "}</c:unit>"

///|
/// `xgen` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn xgen_corpus_items() -> Array[XgenCorpusItem] {
  [
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/templates/ai-project/pom.xml.xgen",
      rel_path: "nop/ai/templates/ai-project/pom.xml.xgen",
      sha256: "e126d3f0ac569520189d766999258eee5a11db7a87009f98ff38358257b50603",
      text: xgen_text_0,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/templates/ai-project/{appName}-codegen/pom.xml.xgen",
      rel_path: "nop/ai/templates/ai-project/{appName}-codegen/pom.xml.xgen",
      sha256: "b04aa430ba2755053815337ad9982cff7af6da92fb923584b97ddf3a0dd85c43",
      text: xgen_text_1,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/templates/ai-project/{appName}-codegen/postcompile/gen-orm.xgen.xgen",
      rel_path: "nop/ai/templates/ai-project/{appName}-codegen/postcompile/gen-orm.xgen.xgen",
      sha256: "c4e2aed102ade5f857a55cdb006e846787d0847a8231e56826b40b813b720726",
      text: xgen_text_2,
    },
    {
      path: "nop-demo/nop-delta-lib/src/main/resources/_vfs/_delta/default/nop/templates/orm/pom.xml.xgen",
      rel_path: "_delta/default/nop/templates/orm/pom.xml.xgen",
      sha256: "b49336019e050b4c2823145fddd22fe931bc7926573e1aad05cc82535e17c4e8",
      text: xgen_text_3,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/test/resources/_vfs/_delta/default/nop/templates/dyn/{moduleId}/model/{entityMeta.bizObjName}/{!!entityModel}{entityModel.shortName}_one.xmeta.xgen",
      rel_path: "_delta/default/nop/templates/dyn/{moduleId}/model/{entityMeta.bizObjName}/{!!entityModel}{entityModel.shortName}_one.xmeta.xgen",
      sha256: "2cd8e0f2db55782f9597e73cf271181dbb9d720e2fdf3eb2af377d8423648290",
      text: xgen_text_4,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/antlr/src/main/java/{parser.packagePath}/_{parser.name}ASTBuildVisitor.java.xgen",
      rel_path: "nop/templates/antlr/src/main/java/{parser.packagePath}/_{parser.name}ASTBuildVisitor.java.xgen",
      sha256: "4a9d56068bcfd8d193abbe882d3067d8cef0fe3a41f14a3ea229f4da0731c684",
      text: xgen_text_5,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/antlr/src/main/java/{parser.packagePath}/{parser.name}ASTBuildVisitor.java.xgen",
      rel_path: "nop/templates/antlr/src/main/java/{parser.packagePath}/{parser.name}ASTBuildVisitor.java.xgen",
      sha256: "800863ae9dcd6e73a11fe9d86ecdef5830952b88721edcf5d22be2ad44e71477",
      text: xgen_text_6,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/antlr/src/main/java/{parser.packagePath}/{parser.name}ASTParser.java.xgen",
      rel_path: "nop/templates/antlr/src/main/java/{parser.packagePath}/{parser.name}ASTParser.java.xgen",
      sha256: "790c924b3f96023dad483380a1d0b5a03e721b6a23e0737a16cd2e784fc17b7d",
      text: xgen_text_7,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/antlr/src/main/java/{parser.packagePath}/{parser.name}ParseTreeParser.java.xgen",
      rel_path: "nop/templates/antlr/src/main/java/{parser.packagePath}/{parser.name}ParseTreeParser.java.xgen",
      sha256: "d12637f2905b8b4d3cd2550dbd160ca747530a715e11134b4a3fc4ee46e01080",
      text: xgen_text_8,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api-web/src/main/resources/_vfs/{moduleId}/auth/_{apiModelName}-api.action-auth.xml.xgen",
      rel_path: "{moduleId}/auth/_{apiModelName}-api.action-auth.xml.xgen",
      sha256: "751d226260604f02ac41fabdf2628a64caa0bc2c145cda5cedd92cc5be44677a",
      text: xgen_text_9,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api-web/src/main/resources/_vfs/{moduleId}/pages/{serviceModel.name}/_{serviceModel.name}.view.xml.xgen",
      rel_path: "{moduleId}/pages/{serviceModel.name}/_{serviceModel.name}.view.xml.xgen",
      sha256: "179a1ab9e211ae5b4a24b64797bca04e1d8ec62eb6986be689837019bf13fb90",
      text: xgen_text_10,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api-web/src/main/resources/_vfs/{moduleId}/pages/{serviceModel.name}/main.page.yaml.xgen",
      rel_path: "{moduleId}/pages/{serviceModel.name}/main.page.yaml.xgen",
      sha256: "f65335e49ef66c6c5d535927890a99f013d8b2543a80581957d125c399562e27",
      text: xgen_text_11,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api-web/src/main/resources/_vfs/{moduleId}/pages/{serviceModel.name}/{serviceMethod.name}.page.yaml.xgen",
      rel_path: "{moduleId}/pages/{serviceModel.name}/{serviceMethod.name}.page.yaml.xgen",
      sha256: "cfb32eb8e5837c58e40c5c3d31830b3e1b5f0da4f484c47e45a5db299cefaefc",
      text: xgen_text_12,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api-web/src/main/resources/_vfs/{moduleId}/pages/{serviceModel.name}/{serviceModel.name}.view.xml.xgen",
      rel_path: "{moduleId}/pages/{serviceModel.name}/{serviceModel.name}.view.xml.xgen",
      sha256: "ee3d60d79cad126ebaa166ea68e8bf65f22dd7b52740f437e538d3e150ce6c9b",
      text: xgen_text_13,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api/{apiModuleName}/src/main/java/{apiPackagePath}/beans/_gen/_{messageModel.name}.java.xgen",
      rel_path: "nop/templates/api/{apiModuleName}/src/main/java/{apiPackagePath}/beans/_gen/_{messageModel.name}.java.xgen",
      sha256: "78a3c15740513d6e82f558f1fe1974bb7d2a9984ebe02201eb626eb6b5c40af1",
      text: xgen_text_14,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api/{apiModuleName}/src/main/java/{apiPackagePath}/beans/{messageModel.name}.java.xgen",
      rel_path: "nop/templates/api/{apiModuleName}/src/main/java/{apiPackagePath}/beans/{messageModel.name}.java.xgen",
      sha256: "2fb7ab79c31ec8c2fe0132540277edbacf3fece55a789bdd8c06f72fb47fb7ee",
      text: xgen_text_15,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api/{apiModuleName}/src/main/java/{apiPackagePath}/{serviceModel.name}.java.xgen",
      rel_path: "nop/templates/api/{apiModuleName}/src/main/java/{apiPackagePath}/{serviceModel.name}.java.xgen",
      sha256: "c1e5cf7fc9f9a55d4b192122075e10c2104ffb9e57aac3808aaf8fa8d6b24db2",
      text: xgen_text_16,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api/{apiModuleName}/src/main/resources/_vfs/{moduleId}/model/{appName}.api.xml.xgen",
      rel_path: "{moduleId}/model/{appName}.api.xml.xgen",
      sha256: "d2b1608da419297bbc2430da359d79949db0c9c0ce46fc084d2dadc004413031",
      text: xgen_text_17,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api/{metaModuleName}/src/main/resources/_vfs/{moduleId}/model/{serviceModel.name}/_{messageModel.name}.xmeta.xgen",
      rel_path: "{moduleId}/model/{serviceModel.name}/_{messageModel.name}.xmeta.xgen",
      sha256: "7771a185fa87881dba51b0f18cc8daed4a61ce258291803442858ad8e3b3e649",
      text: xgen_text_18,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api/{metaModuleName}/src/main/resources/_vfs/{moduleId}/model/{serviceModel.name}/{messageModel.name}.xmeta.xgen",
      rel_path: "{moduleId}/model/{serviceModel.name}/{messageModel.name}.xmeta.xgen",
      sha256: "70130a09f5672ead75457184bc9b40e99593201741c94b3e4709ccf05934c2b5",
      text: xgen_text_19,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api/{serviceModuleName}/src/main/java/{servicePackagePath}/impl/{serviceModel.name}Impl.java.xgen",
      rel_path: "nop/templates/api/{serviceModuleName}/src/main/java/{servicePackagePath}/impl/{serviceModel.name}Impl.java.xgen",
      sha256: "43d009251fd14262b60216940df30775a2282d645369232677d2c1f8309ad98f",
      text: xgen_text_20,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api/{serviceModuleName}/src/main/java/{servicePackagePath}/{serviceModel.name}Spi.java.xgen",
      rel_path: "nop/templates/api/{serviceModuleName}/src/main/java/{servicePackagePath}/{serviceModel.name}Spi.java.xgen",
      sha256: "f6f33091cad3ee89abdabf1a3aff32ff4fd03406cfb7d3fcd32d0f93e8f46d49",
      text: xgen_text_21,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api/{serviceModuleName}/src/main/resources/_vfs/{moduleId}/beans/_api-impl.beans.xml.xgen",
      rel_path: "{moduleId}/beans/_api-impl.beans.xml.xgen",
      sha256: "72987503db5c86e1d836acb03507d903304a3bfecf52dc79267b7176203b17c6",
      text: xgen_text_22,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api/{serviceModuleName}/src/main/resources/_vfs/{moduleId}/model/{!!serviceModel.tagSet.@biz}{serviceModel.bizObjName}/_{serviceModel.name}.xbiz.xgen",
      rel_path: "{moduleId}/model/{!!serviceModel.tagSet.@biz}{serviceModel.bizObjName}/_{serviceModel.name}.xbiz.xgen",
      sha256: "fb9930136df9da0cf24e7205fb5031570b4b8fa8680d05751c0c139a186b8d45",
      text: xgen_text_23,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/api/{serviceModuleName}/src/main/resources/_vfs/{moduleId}/model/{!!serviceModel.tagSet.@biz}{serviceModel.bizObjName}/{serviceModel.bizObjName}.xbiz.xgen",
      rel_path: "{moduleId}/model/{!!serviceModel.tagSet.@biz}{serviceModel.bizObjName}/{serviceModel.bizObjName}.xbiz.xgen",
      sha256: "77cd952ace47a9afdea9f5ee44a15e608e4c12f3073ba120750bf77c74c1b8a3",
      text: xgen_text_24,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/ast/src/main/java/{ast.packagePath}/_gen/_{astNode.name}.java.xgen",
      rel_path: "nop/templates/ast/src/main/java/{ast.packagePath}/_gen/_{astNode.name}.java.xgen",
      sha256: "334f28cdbd47c77691e1a4c343b31b92097c9dfe6a37350f9e68b5eb3cb9b08e",
      text: xgen_text_25,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Kind.java.xgen",
      rel_path: "nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Kind.java.xgen",
      sha256: "4799cd3ae4b171161c5b13afe38f5b5201975aa03b50e9448ac5d66ebd4f6073",
      text: xgen_text_26,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Node.java.xgen",
      rel_path: "nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Node.java.xgen",
      sha256: "abffb1e1fd2d65d477e5c2c79a274f1c82917095ec7f1d207e524d66381309db",
      text: xgen_text_27,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Optimizer.java.xgen",
      rel_path: "nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Optimizer.java.xgen",
      sha256: "ae13f5b13a052880c4f84f0d9b0fcc6f801546804d7deed8cda78c5102627c07",
      text: xgen_text_28,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Processor.java.xgen",
      rel_path: "nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Processor.java.xgen",
      sha256: "462dcd13fe4cff592381d4483fa6cb4e76d5a6bddf1c5280698a7e5bae9d2288",
      text: xgen_text_29,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Visitor.java.xgen",
      rel_path: "nop/templates/ast/src/main/java/{ast.packagePath}/{ast.name}Visitor.java.xgen",
      sha256: "f6c1f88bd5abdf577b901e9f86436ec7b16940ca543a1ef64adc990da4e77bab",
      text: xgen_text_30,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/ast/src/main/java/{ast.packagePath}/{astNode.name}.java.xgen",
      rel_path: "nop/templates/ast/src/main/java/{ast.packagePath}/{astNode.name}.java.xgen",
      sha256: "c9bc65992b8d681f6107d9793f8a18cc8f9ced28ff3b537aa72465549a2acdd9",
      text: xgen_text_31,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/backend/pom.xml.xgen",
      rel_path: "nop/templates/backend/pom.xml.xgen",
      sha256: "90f2afe689adf093d08a72cc0676f264331104ee00cf964ff853396ef18ae233",
      text: xgen_text_32,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/backend/{appName}-codegen/pom.xml.xgen",
      rel_path: "nop/templates/backend/{appName}-codegen/pom.xml.xgen",
      sha256: "e32fbf660da4aefb8d38b1e1934683fe7f04dd794fb313e78d9c7e4450a46937",
      text: xgen_text_33,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/backend/{appName}-codegen/postcompile/gen-orm.xgen.xgen",
      rel_path: "nop/templates/backend/{appName}-codegen/postcompile/gen-orm.xgen.xgen",
      sha256: "44d323cff15ba25c1921a3152f9f886ab22b9ccb4f413b6f8156f0d24d5e83f5",
      text: xgen_text_34,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/backend/{appName}-codegen/src/test/java/{basePackagePath}/codegen/{moduleClassPrefix}CodeGen.java.xgen",
      rel_path: "nop/templates/backend/{appName}-codegen/src/test/java/{basePackagePath}/codegen/{moduleClassPrefix}CodeGen.java.xgen",
      sha256: "6954e7b76ea868ea3409e585c1c664abf9784df19a1efffeefb507644ae07893",
      text: xgen_text_35,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/cli/app.orm.xml.xgen",
      rel_path: "nop/templates/cli/app.orm.xml.xgen",
      sha256: "1072ce50fb949de8a485f0d734e234abdf9dc0e18b4f7dd9f84b9eddd869e429",
      text: xgen_text_36,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/crud-api/{apiPackagePath}/beans/_gen/{!entityModel.notGenCode}_{entityModel.shortName}InputBean.java.xgen",
      rel_path: "nop/templates/crud-api/{apiPackagePath}/beans/_gen/{!entityModel.notGenCode}_{entityModel.shortName}InputBean.java.xgen",
      sha256: "86d7858ecb18eef6c11b1071af4caa98029165090c0259dc25846308483721d7",
      text: xgen_text_37,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/crud-api/{apiPackagePath}/beans/_gen/{!entityModel.notGenCode}_{entityModel.shortName}OutputBean.java.xgen",
      rel_path: "nop/templates/crud-api/{apiPackagePath}/beans/_gen/{!entityModel.notGenCode}_{entityModel.shortName}OutputBean.java.xgen",
      sha256: "86d7858ecb18eef6c11b1071af4caa98029165090c0259dc25846308483721d7",
      text: xgen_text_38,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/crud-api/{apiPackagePath}/beans/{!entityModel.notGenCode}{entityModel.shortName}InputBean.java.xgen",
      rel_path: "nop/templates/crud-api/{apiPackagePath}/beans/{!entityModel.notGenCode}{entityModel.shortName}InputBean.java.xgen",
      sha256: "38b2b86e58d3b18b5e167c19a4bdf2edd51372d92565d28b5be6317e3fa7e8a9",
      text: xgen_text_39,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/crud-api/{apiPackagePath}/beans/{!entityModel.notGenCode}{entityModel.shortName}OutputBean.java.xgen",
      rel_path: "nop/templates/crud-api/{apiPackagePath}/beans/{!entityModel.notGenCode}{entityModel.shortName}OutputBean.java.xgen",
      sha256: "8e723f4e54b4fc796f95e3d388e21284f70328b4401f1100e1088c7a7e5b62de",
      text: xgen_text_40,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/crud-api/{apiPackagePath}/crud/{!entityModel.notGenCode}_{entityModel.shortName}Api.java.xgen",
      rel_path: "nop/templates/crud-api/{apiPackagePath}/crud/{!entityModel.notGenCode}_{entityModel.shortName}Api.java.xgen",
      sha256: "86d7858ecb18eef6c11b1071af4caa98029165090c0259dc25846308483721d7",
      text: xgen_text_41,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/crud-api/{apiPackagePath}/crud/{!entityModel.notGenCode}{entityModel.shortName}Api.java.xgen",
      rel_path: "nop/templates/crud-api/{apiPackagePath}/crud/{!entityModel.notGenCode}{entityModel.shortName}Api.java.xgen",
      sha256: "1f6e9c460ebfbfc01e8e1f98503bda7f80c8d1e979c7e961e65f7b54c071743c",
      text: xgen_text_42,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn-gen/{enableModuleCore}/{moduleId}/on-load.xpl.xgen",
      rel_path: "nop/templates/dyn-gen/{enableModuleCore}/{moduleId}/on-load.xpl.xgen",
      sha256: "61bcbffe1e1b2e84ad9a42df98f7936f3bc204d2df589506b42be69be06c58ec",
      text: xgen_text_43,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn-gen/{enableModuleCore}/{moduleId}/on-unload.xpl.xgen",
      rel_path: "nop/templates/dyn-gen/{enableModuleCore}/{moduleId}/on-unload.xpl.xgen",
      sha256: "ce89386f977bd7dd754b0d2bc421befbbde35202fdcc79abccdefe0914fb3524",
      text: xgen_text_44,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn-gen/{moduleId}/model/{bizObjName}/{!!entityModel}{entityModel.shortName}.xmeta.xgen",
      rel_path: "nop/templates/dyn-gen/{moduleId}/model/{bizObjName}/{!!entityModel}{entityModel.shortName}.xmeta.xgen",
      sha256: "9b9283c698517c2abfe9f10d38d419ddf17b5dbb3aa5a092e066815bd0de94b5",
      text: xgen_text_45,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn-gen/{moduleId}/model/{bizObjName}/{entityMeta.bizObjName}.xbiz.xgen",
      rel_path: "nop/templates/dyn-gen/{moduleId}/model/{bizObjName}/{entityMeta.bizObjName}.xbiz.xgen",
      sha256: "09dc980568bb1ebbfd9191d1c0d10364389ff8284a863b53e9c7a9c06dffb7bf",
      text: xgen_text_46,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn-gen/{moduleId}/orm/app.orm.xml.xgen",
      rel_path: "nop/templates/dyn-gen/{moduleId}/orm/app.orm.xml.xgen",
      sha256: "1072ce50fb949de8a485f0d734e234abdf9dc0e18b4f7dd9f84b9eddd869e429",
      text: xgen_text_47,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn-gen/{moduleId}/pages/{bizObjName}/{bizObjName}.view.xml.xgen",
      rel_path: "nop/templates/dyn-gen/{moduleId}/pages/{bizObjName}/{bizObjName}.view.xml.xgen",
      sha256: "9a7bc5176e750c4ed44e1f07d1b6965b37b68f403dbb9768fb30a083103b91fb",
      text: xgen_text_48,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn-gen/{moduleId}/pages/{bizObjName}/{pageName}.page.yaml.xgen",
      rel_path: "nop/templates/dyn-gen/{moduleId}/pages/{bizObjName}/{pageName}.page.yaml.xgen",
      sha256: "954afbc5bba3575f3333cec67983f863483ba201f7c0fff25a27dcee3cd7c113",
      text: xgen_text_49,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn/{moduleId}/model/{entityMeta.bizObjName}/{!!entityModel}{entityModel.shortName}.xmeta.xgen",
      rel_path: "nop/templates/dyn/{moduleId}/model/{entityMeta.bizObjName}/{!!entityModel}{entityModel.shortName}.xmeta.xgen",
      sha256: "9b9283c698517c2abfe9f10d38d419ddf17b5dbb3aa5a092e066815bd0de94b5",
      text: xgen_text_50,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn/{moduleId}/model/{entityMeta.bizObjName}/{entityMeta.bizObjName}.xbiz.xgen",
      rel_path: "nop/templates/dyn/{moduleId}/model/{entityMeta.bizObjName}/{entityMeta.bizObjName}.xbiz.xgen",
      sha256: "0751cad89b00536db7033812519193c7e51dcde6c107a5f29c85aba06b43d97c",
      text: xgen_text_51,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/dyn/{moduleId}/orm/app.orm.xml.xgen",
      rel_path: "nop/templates/dyn/{moduleId}/orm/app.orm.xml.xgen",
      sha256: "1072ce50fb949de8a485f0d734e234abdf9dc0e18b4f7dd9f84b9eddd869e429",
      text: xgen_text_52,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/i18n/_templates/_{metaInfo.objName}.json.xgen",
      rel_path: "nop/templates/i18n/_templates/_{metaInfo.objName}.json.xgen",
      sha256: "ed54fada849e3d9250497e1ac39045ea68695592c49931db51c7400b88e3318b",
      text: xgen_text_53,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/i18n/src/main/resources/_vfs/i18n/{defaultLocale}/_{moduleName}.i18n.yaml.xgen",
      rel_path: "i18n/{defaultLocale}/_{moduleName}.i18n.yaml.xgen",
      sha256: "a5cedd8ac9da370a5e619c3b5d1b08e71898c1137499ea6a2936aae02883317c",
      text: xgen_text_54,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/i18n/src/main/resources/_vfs/i18n/{defaultLocale}/{moduleName}.i18n.yaml.xgen",
      rel_path: "i18n/{defaultLocale}/{moduleName}.i18n.yaml.xgen",
      sha256: "d2c7590822682dc7a6a057b84c0becbca003461f8a416eaab71e21bbf4954838",
      text: xgen_text_55,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/i18n/src/main/resources/_vfs/i18n/{enableEn}en/_{moduleName}.i18n.yaml.xgen",
      rel_path: "i18n/{enableEn}en/_{moduleName}.i18n.yaml.xgen",
      sha256: "378b2ee0323832ae4078c7a109622db152129205f292cda23373161c81d42882",
      text: xgen_text_56,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/i18n/src/main/resources/_vfs/i18n/{enableEn}en/{moduleName}.i18n.yaml.xgen",
      rel_path: "i18n/{enableEn}en/{moduleName}.i18n.yaml.xgen",
      sha256: "482633069e4a1c597512edab288ef6f361fb2b2e2183348c600b381412a08e36",
      text: xgen_text_57,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/meta/src/main/resources/_vfs/{moduleId}/model/_module-meta.json.xgen",
      rel_path: "{moduleId}/model/_module-meta.json.xgen",
      sha256: "c7a089e33b8472f357ee42695c96fe53cfec05ed11173215c6872779f4a0f9a0",
      text: xgen_text_58,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/meta/src/main/resources/_vfs/{moduleId}/model/module-meta.json.xgen",
      rel_path: "{moduleId}/model/module-meta.json.xgen",
      sha256: "85a1237b7fb322a61d39a510ef588876b817629d494dd165411c457eddc7cf1c",
      text: xgen_text_59,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/meta/src/main/resources/_vfs/{moduleId}/model/{!entityModel.notGenCode}{entityModel.shortName}/{deltaDir}/_{entityModel.shortName}.xmeta.xgen",
      rel_path: "{moduleId}/model/{!entityModel.notGenCode}{entityModel.shortName}/{deltaDir}/_{entityModel.shortName}.xmeta.xgen",
      sha256: "3a0edbab12a5b10b20dba01e361ea4af188b627b96ad9a456b0b7d08904bed24",
      text: xgen_text_60,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/meta/src/main/resources/_vfs/{moduleId}/model/{!entityModel.notGenCode}{entityModel.shortName}/{entityModel.shortName}.xmeta.xgen",
      rel_path: "{moduleId}/model/{!entityModel.notGenCode}{entityModel.shortName}/{entityModel.shortName}.xmeta.xgen",
      sha256: "729b7bb9ebcace0dd6561886826681ba0b0a617b1e66b5dfcc1fa703f781bec1",
      text: xgen_text_61,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-dao/pom.xml.xgen",
      rel_path: "nop/templates/orm-dao/pom.xml.xgen",
      sha256: "68337ff1e69218e0e491ab323daef4cd5572e4b4d9ca57d126b30c1035f9296e",
      text: xgen_text_62,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-entity/{!entityModel.notGenCode}{entityModel.classPackagePath}/_gen/_{entityModel.simpleClassName}.java.xgen",
      rel_path: "nop/templates/orm-entity/{!entityModel.notGenCode}{entityModel.classPackagePath}/_gen/_{entityModel.simpleClassName}.java.xgen",
      sha256: "d41e10f7ed17df135501fed5a3e7982cb92ea36b3624a1c7bda9865fd0b79bb2",
      text: xgen_text_63,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-entity/{!entityModel.notGenCode}{entityModel.classPackagePath}/_gen/{entityModel.compositePk}{entityModel.simpleClassName}PkBuilder.java.xgen",
      rel_path: "nop/templates/orm-entity/{!entityModel.notGenCode}{entityModel.classPackagePath}/_gen/{entityModel.compositePk}{entityModel.simpleClassName}PkBuilder.java.xgen",
      sha256: "a7af3c3a93bd6cdc41052505295f1a8ca66f9dd7a4508082f23e998f1128e414",
      text: xgen_text_64,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-entity/{!entityModel.notGenCode}{entityModel.classPackagePath}/{entityModel.simpleClassName}.java.xgen",
      rel_path: "nop/templates/orm-entity/{!entityModel.notGenCode}{entityModel.classPackagePath}/{entityModel.simpleClassName}.java.xgen",
      sha256: "4d6db98b34a3fa1e11c667ed4ceef7ea3588fa4193b9c7ffdb065925b03098bc",
      text: xgen_text_65,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-model/model/{appName}.orm.java.xgen",
      rel_path: "nop/templates/orm-model/model/{appName}.orm.java.xgen",
      sha256: "607cd4b0c962d86e98ed3d6d275ebe5b4b383cc0397a376a58aa1090fea8e03b",
      text: xgen_text_66,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-web/src/main/resources/_vfs/i18n/en/_{moduleName}-web.i18n.yaml.xgen",
      rel_path: "i18n/en/_{moduleName}-web.i18n.yaml.xgen",
      sha256: "dc7c42b4524a5cae71b87d7dd374faa07fb6a567b1299ee1a84c16801e4074f3",
      text: xgen_text_67,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-web/src/main/resources/_vfs/i18n/en/{moduleName}-web.i18n.yaml.xgen",
      rel_path: "i18n/en/{moduleName}-web.i18n.yaml.xgen",
      sha256: "b26d1f61c14807cf164c0e33b31304f8e4752a97e41cdd8bcb9901dbd9dc11b1",
      text: xgen_text_68,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-web/src/main/resources/_vfs/{moduleId}/auth/_{moduleName}.action-auth.xml.xgen",
      rel_path: "{moduleId}/auth/_{moduleName}.action-auth.xml.xgen",
      sha256: "858bd03c256b80be686110b3fc9f71c5cdde217f039df64196f9d80cdc59f337",
      text: xgen_text_69,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-web/src/main/resources/_vfs/{moduleId}/auth/{moduleName}.action-auth.xml.xgen",
      rel_path: "{moduleId}/auth/{moduleName}.action-auth.xml.xgen",
      sha256: "fe238e53d14b986d910115c711f5b68bb5da1bc623e7f149884cab44fd960c3c",
      text: xgen_text_70,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-web/src/main/resources/_vfs/{moduleId}/pages/{metaInfo.forEntity}{metaInfo.baseObjName}/_gen/_{metaInfo.objName}.view.xml.xgen",
      rel_path: "{moduleId}/pages/{metaInfo.forEntity}{metaInfo.baseObjName}/_gen/_{metaInfo.objName}.view.xml.xgen",
      sha256: "9f6ee3b75188716371742aa4c992842826b75f98e41c98e47bec5aae6bc82332",
      text: xgen_text_71,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-web/src/main/resources/_vfs/{moduleId}/pages/{metaInfo.forEntity}{metaInfo.baseObjName}/main.page.yaml.xgen",
      rel_path: "{moduleId}/pages/{metaInfo.forEntity}{metaInfo.baseObjName}/main.page.yaml.xgen",
      sha256: "694b9ab0c3201e6a2ce9c33edd8561ae7e32bb7bbd9f08747cb151676160b1a9",
      text: xgen_text_72,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-web/src/main/resources/_vfs/{moduleId}/pages/{metaInfo.forEntity}{metaInfo.baseObjName}/picker.page.yaml.xgen",
      rel_path: "{moduleId}/pages/{metaInfo.forEntity}{metaInfo.baseObjName}/picker.page.yaml.xgen",
      sha256: "d6735287e02faa4c1cc6aaa1ecdce0b72b5e233ffd5f91960cb18ed109799151",
      text: xgen_text_73,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-web/src/main/resources/_vfs/{moduleId}/pages/{metaInfo.forEntity}{metaInfo.baseObjName}/{metaInfo.objName}.view.xml.xgen",
      rel_path: "{moduleId}/pages/{metaInfo.forEntity}{metaInfo.baseObjName}/{metaInfo.objName}.view.xml.xgen",
      sha256: "59e07056aa49a378d846c3eaf662302787a0efa603573547b9d442220016c7de",
      text: xgen_text_74,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-web/src/main/resources/_vfs/{moduleId}/pages/{metaInfo.objName}/_gen/_{metaInfo.objName}.view.xml.xgen",
      rel_path: "{moduleId}/pages/{metaInfo.objName}/_gen/_{metaInfo.objName}.view.xml.xgen",
      sha256: "9f6ee3b75188716371742aa4c992842826b75f98e41c98e47bec5aae6bc82332",
      text: xgen_text_75,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-web/src/main/resources/_vfs/{moduleId}/pages/{metaInfo.objName}/main.page.yaml.xgen",
      rel_path: "{moduleId}/pages/{metaInfo.objName}/main.page.yaml.xgen",
      sha256: "694b9ab0c3201e6a2ce9c33edd8561ae7e32bb7bbd9f08747cb151676160b1a9",
      text: xgen_text_76,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-web/src/main/resources/_vfs/{moduleId}/pages/{metaInfo.objName}/picker.page.yaml.xgen",
      rel_path: "{moduleId}/pages/{metaInfo.objName}/picker.page.yaml.xgen",
      sha256: "d6735287e02faa4c1cc6aaa1ecdce0b72b5e233ffd5f91960cb18ed109799151",
      text: xgen_text_77,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm-web/src/main/resources/_vfs/{moduleId}/pages/{metaInfo.objName}/{metaInfo.objName}.view.xml.xgen",
      rel_path: "{moduleId}/pages/{metaInfo.objName}/{metaInfo.objName}.view.xml.xgen",
      sha256: "59e07056aa49a378d846c3eaf662302787a0efa603573547b9d442220016c7de",
      text: xgen_text_78,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/deploy/sql/{dialect}/_add_tenant_{appName}.sql.xgen",
      rel_path: "nop/templates/orm/deploy/sql/{dialect}/_add_tenant_{appName}.sql.xgen",
      sha256: "db5b9425381bca402f4f8688c7a65f8925e71bcabcf856248870f53b218fb940",
      text: xgen_text_79,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/deploy/sql/{dialect}/_create_{appName}.sql.xgen",
      rel_path: "nop/templates/orm/deploy/sql/{dialect}/_create_{appName}.sql.xgen",
      sha256: "054c76b3654066648679a8db21df3d5d6f7d7edaafae91f8fa9437afbb3b4e89",
      text: xgen_text_80,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/deploy/sql/{dialect}/_drop_{appName}.sql.xgen",
      rel_path: "nop/templates/orm/deploy/sql/{dialect}/_drop_{appName}.sql.xgen",
      sha256: "6d0d140f581d8573ad7fc2cd2e0f685e3f927471e768e00cecba49e129b69e08",
      text: xgen_text_81,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/pom.xml.xgen",
      rel_path: "nop/templates/orm/pom.xml.xgen",
      sha256: "f50e13d10b2463d5d8aed871e9ebc6bd72fe16a4bafacbbdeb2ba40fb71b3b22",
      text: xgen_text_82,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{!!useCoreModule}{appName}-core/src/main/java/{basePackagePath}/core/_{moduleClassPrefix}CoreConstants.java.xgen",
      rel_path: "nop/templates/orm/{!!useCoreModule}{appName}-core/src/main/java/{basePackagePath}/core/_{moduleClassPrefix}CoreConstants.java.xgen",
      sha256: "3cc3e78b5081be0881e8651a19e57c0e883b35bee87de16f2d3e120d21b85719",
      text: xgen_text_83,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{!!useCoreModule}{appName}-core/src/main/java/{basePackagePath}/core/{moduleClassPrefix}CoreConstants.java.xgen",
      rel_path: "nop/templates/orm/{!!useCoreModule}{appName}-core/src/main/java/{basePackagePath}/core/{moduleClassPrefix}CoreConstants.java.xgen",
      sha256: "eb5c4f688b96dec23acf7d0111bccad45fa2b4cce6a9270705372649a0418ccf",
      text: xgen_text_84,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{!disableWebModule}{appName}-web/pom.xml.xgen",
      rel_path: "nop/templates/orm/{!disableWebModule}{appName}-web/pom.xml.xgen",
      sha256: "7dc0dd636e5f27cc17af7f6da6c430d5e58efbe0cf38756c082cae62b483e2e4",
      text: xgen_text_85,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{!disableWebModule}{appName}-web/precompile/gen-page.xgen.xgen",
      rel_path: "nop/templates/orm/{!disableWebModule}{appName}-web/precompile/gen-page.xgen.xgen",
      sha256: "2da3c86499bacb65c5f938dfe6c18110f66c5e3e52403b9f74c64bc9393b612b",
      text: xgen_text_86,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{!disableWebModule}{appName}-web/precompile2/gen-i18n.xgen.xgen",
      rel_path: "nop/templates/orm/{!disableWebModule}{appName}-web/precompile2/gen-i18n.xgen.xgen",
      sha256: "3cd9aaf8197b256e2846b0f2721806f573f4061817251480dfad218eb7b3515e",
      text: xgen_text_87,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{!disableWebModule}{appName}-web/src/test/java/{basePackagePath}/web/{moduleClassPrefix}WebCodeGen.java.xgen",
      rel_path: "nop/templates/orm/{!disableWebModule}{appName}-web/src/test/java/{basePackagePath}/web/{moduleClassPrefix}WebCodeGen.java.xgen",
      sha256: "f854a90d8e4aebc544aa35c0649dff044ad09d2067cee70e7f6759355fbb25bf",
      text: xgen_text_88,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{!disableWebModule}{appName}-web/src/test/java/{basePackagePath}/web/{moduleClassPrefix}WebPagesTest.java.xgen",
      rel_path: "nop/templates/orm/{!disableWebModule}{appName}-web/src/test/java/{basePackagePath}/web/{moduleClassPrefix}WebPagesTest.java.xgen",
      sha256: "8b57a891530d857da33b032f19b1f7cd76b9808869ff49e1ff391f92a8043862",
      text: xgen_text_89,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-api/pom.xml.xgen",
      rel_path: "nop/templates/orm/{appName}-api/pom.xml.xgen",
      sha256: "9dfc955299e52fbad7bae32ca3545fcc07d4f2844cfcd060cdb1a183480c2af2",
      text: xgen_text_90,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-app/pom.xml.xgen",
      rel_path: "nop/templates/orm/{appName}-app/pom.xml.xgen",
      sha256: "3d8f8a9fd0e222e2207d223f794ee18c8c1e5095bd7a68af26303d63883e2719",
      text: xgen_text_91,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-app/src/main/docker/Dockerfile.jvm.xgen",
      rel_path: "nop/templates/orm/{appName}-app/src/main/docker/Dockerfile.jvm.xgen",
      sha256: "3c604b94f4e2f77431b557781c9cc5bdd615da18d725d8c3a4b10ced76af5fcb",
      text: xgen_text_92,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-app/src/main/docker/Dockerfile.legacy-jar.xgen",
      rel_path: "nop/templates/orm/{appName}-app/src/main/docker/Dockerfile.legacy-jar.xgen",
      sha256: "1ed9d3078af51769a1e6dcd4c57362fc89a2ba20519250d047cdc92a5135c9f1",
      text: xgen_text_93,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-app/src/main/docker/Dockerfile.native-micro.xgen",
      rel_path: "nop/templates/orm/{appName}-app/src/main/docker/Dockerfile.native-micro.xgen",
      sha256: "66565a70562db0aad4643a8c09583e7580ccc3d9e8b33dd639ff45bed4c30f4f",
      text: xgen_text_94,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-app/src/main/docker/Dockerfile.native.xgen",
      rel_path: "nop/templates/orm/{appName}-app/src/main/docker/Dockerfile.native.xgen",
      sha256: "5650982c50d9ce723661b09d4afc01f97ec50b18b8bf1a33e01383f7d6a4e2a4",
      text: xgen_text_95,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-app/src/main/java/{basePackagePath}/app/{moduleClassPrefix}Application.java.xgen",
      rel_path: "nop/templates/orm/{appName}-app/src/main/java/{basePackagePath}/app/{moduleClassPrefix}Application.java.xgen",
      sha256: "b73460f0d947ca1b40052e29481d1740c50172bc45020f0994923a070180c4f4",
      text: xgen_text_96,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-app/src/main/resources/_vfs/{moduleId}/auth/app.action-auth.xml.xgen",
      rel_path: "{moduleId}/auth/app.action-auth.xml.xgen",
      sha256: "3d78a6bf2b790f1008f524d264519af6174c7c9ac51e9fa9707366b86a8c4c4a",
      text: xgen_text_97,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-app/src/main/resources/_vfs/{moduleId}/auth/app.data-auth.xml.xgen",
      rel_path: "{moduleId}/auth/app.data-auth.xml.xgen",
      sha256: "f51a7f74192e3e9d20bb95eaf7e997b530fc412cac38554c7aceda5ac16cec96",
      text: xgen_text_98,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-app/src/main/resources/application.yaml.xgen",
      rel_path: "nop/templates/orm/{appName}-app/src/main/resources/application.yaml.xgen",
      sha256: "761d564e50b66a6b4cb56fb470efc7227d3cf8e2ee8ca6175121f02600a918fa",
      text: xgen_text_99,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-codegen/pom.xml.xgen",
      rel_path: "nop/templates/orm/{appName}-codegen/pom.xml.xgen",
      sha256: "e32fbf660da4aefb8d38b1e1934683fe7f04dd794fb313e78d9c7e4450a46937",
      text: xgen_text_100,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-codegen/postcompile/gen-orm.xgen.xgen",
      rel_path: "nop/templates/orm/{appName}-codegen/postcompile/gen-orm.xgen.xgen",
      sha256: "c4e2aed102ade5f857a55cdb006e846787d0847a8231e56826b40b813b720726",
      text: xgen_text_101,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-codegen/src/test/java/{basePackagePath}/codegen/{moduleClassPrefix}CodeGen.java.xgen",
      rel_path: "nop/templates/orm/{appName}-codegen/src/test/java/{basePackagePath}/codegen/{moduleClassPrefix}CodeGen.java.xgen",
      sha256: "6954e7b76ea868ea3409e585c1c664abf9784df19a1efffeefb507644ae07893",
      text: xgen_text_102,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-dao/pom.xml.xgen",
      rel_path: "nop/templates/orm/{appName}-dao/pom.xml.xgen",
      sha256: "65d5d5010acf7fda64c824d17a0dc5e49ac7b0196fe47e8bb114176ab7c15e9a",
      text: xgen_text_103,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-dao/src/main/java/{basePackagePath}/biz/{!entityModel.notGenCode}I{entityModel.shortName}Biz.java.xgen",
      rel_path: "nop/templates/orm/{appName}-dao/src/main/java/{basePackagePath}/biz/{!entityModel.notGenCode}I{entityModel.shortName}Biz.java.xgen",
      sha256: "273a842ebfe962cf544097b7b538cf25f8a1bcafc1ba0fbb7f78237b9e2e986a",
      text: xgen_text_104,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-dao/src/main/java/{basePackagePath}/dao/_{moduleClassPrefix}DaoConstants.java.xgen",
      rel_path: "nop/templates/orm/{appName}-dao/src/main/java/{basePackagePath}/dao/_{moduleClassPrefix}DaoConstants.java.xgen",
      sha256: "fc5f8514f97a2b82e645c82dc089bd1646b71e66ec88393bfadb12ef77533a28",
      text: xgen_text_105,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-dao/src/main/java/{basePackagePath}/dao/mapper/{!!entityModel.tagSet.@mapper}{entityModel.shortName}Mapper.java.xgen",
      rel_path: "nop/templates/orm/{appName}-dao/src/main/java/{basePackagePath}/dao/mapper/{!!entityModel.tagSet.@mapper}{entityModel.shortName}Mapper.java.xgen",
      sha256: "16fb9a7a5abe93207e4e04d8cf8cc85d275181e002ecf6243355bedb5c36b01b",
      text: xgen_text_106,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-dao/src/main/java/{basePackagePath}/dao/{moduleClassPrefix}DaoConstants.java.xgen",
      rel_path: "nop/templates/orm/{appName}-dao/src/main/java/{basePackagePath}/dao/{moduleClassPrefix}DaoConstants.java.xgen",
      sha256: "992045e029f9f511988a0d3e96d755c8987107d2de17f6bcd2fffb4c7edf7503",
      text: xgen_text_107,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-dao/src/main/resources/_vfs/{moduleId}/beans/_dao.beans.xml.xgen",
      rel_path: "{moduleId}/beans/_dao.beans.xml.xgen",
      sha256: "66741aab3bc1fd6674c56cdf117343425dd8bdd3b4454e39844839d2c87c79ae",
      text: xgen_text_108,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-dao/src/main/resources/_vfs/{moduleId}/orm/app.orm.xml.xgen",
      rel_path: "{moduleId}/orm/app.orm.xml.xgen",
      sha256: "8173fbea429d790f58f452a3a41ea2ae15fbfadb36c7ffe98421d37b8c210c84",
      text: xgen_text_109,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-dao/src/main/resources/_vfs/{moduleId}/orm/{deltaDir}/_app.orm.xml.xgen",
      rel_path: "{moduleId}/orm/{deltaDir}/_app.orm.xml.xgen",
      sha256: "48e79eecd445cd8a550667cf72faa3d590a7230dac130b877fcb733488885b79",
      text: xgen_text_110,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-dao/src/main/resources/_vfs/{moduleId}/sql/{!!entityModel.tagSet.@mapper}{entityModel.shortName}.sql-lib.xml.xgen",
      rel_path: "{moduleId}/sql/{!!entityModel.tagSet.@mapper}{entityModel.shortName}.sql-lib.xml.xgen",
      sha256: "dc5c2b8f858d149175d587235e572393ec7bb5f73458ef5a9eb3c9408200592f",
      text: xgen_text_111,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-meta/pom.xml.xgen",
      rel_path: "nop/templates/orm/{appName}-meta/pom.xml.xgen",
      sha256: "ce3db9c46154851ff61b1f329f87999d51911cf98e13cff9cef2a4ba7950d8b7",
      text: xgen_text_112,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-meta/postcompile/gen-crud-api.xgen.xgen",
      rel_path: "nop/templates/orm/{appName}-meta/postcompile/gen-crud-api.xgen.xgen",
      sha256: "7029c8c96d021b7a6c427911f026e9909127fc802b1575942a2c6fd2bc5f39f1",
      text: xgen_text_113,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-meta/postcompile/gen-i18n.xgen.xgen",
      rel_path: "nop/templates/orm/{appName}-meta/postcompile/gen-i18n.xgen.xgen",
      sha256: "b60a985b162f6a1d898434014102009ef5ac992ebebf66b73f81b84eca5c3cb5",
      text: xgen_text_114,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-meta/precompile/gen-meta.xgen.xgen",
      rel_path: "nop/templates/orm/{appName}-meta/precompile/gen-meta.xgen.xgen",
      sha256: "26ce1df498c01987167cc413f21b89955446ae396f2a12f069620950534127df",
      text: xgen_text_115,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-meta/src/main/resources/_vfs/dict/{dict.name}.dict.yaml.xgen",
      rel_path: "dict/{dict.name}.dict.yaml.xgen",
      sha256: "8469c57bf37973879d931a655f5d0bda6fedfe08ed8acc71de4c2ee6b2348a93",
      text: xgen_text_116,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-service/pom.xml.xgen",
      rel_path: "nop/templates/orm/{appName}-service/pom.xml.xgen",
      sha256: "aa18e7c0d4c211a513910e745cf134aa25758c3612e77dd302d43c3a2bb089c4",
      text: xgen_text_117,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-service/src/main/java/{basePackagePath}/service/entity/{!entityModel.notGenCode}{entityModel.shortName}BizModel.java.xgen",
      rel_path: "nop/templates/orm/{appName}-service/src/main/java/{basePackagePath}/service/entity/{!entityModel.notGenCode}{entityModel.shortName}BizModel.java.xgen",
      sha256: "22ba7887270a86647628cf80fb446013298214ca82f1d82086d49cf7247f49a9",
      text: xgen_text_118,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-service/src/main/java/{basePackagePath}/service/{moduleClassPrefix}Configs.java.xgen",
      rel_path: "nop/templates/orm/{appName}-service/src/main/java/{basePackagePath}/service/{moduleClassPrefix}Configs.java.xgen",
      sha256: "fcb8acdb9e2617f262754f4bd12db57a29aeeaf56dc46336baf2e9f8f35aa3f1",
      text: xgen_text_119,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-service/src/main/java/{basePackagePath}/service/{moduleClassPrefix}Constants.java.xgen",
      rel_path: "nop/templates/orm/{appName}-service/src/main/java/{basePackagePath}/service/{moduleClassPrefix}Constants.java.xgen",
      sha256: "99227920c4f60e08e916b69d343facf42cefbee0159e9f0f13f27463fe0ef88f",
      text: xgen_text_120,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-service/src/main/java/{basePackagePath}/service/{moduleClassPrefix}Errors.java.xgen",
      rel_path: "nop/templates/orm/{appName}-service/src/main/java/{basePackagePath}/service/{moduleClassPrefix}Errors.java.xgen",
      sha256: "90b29af7e57f06f82ff412610e4031152dbdbe21a47d786e3c0ab07d5e1854e3",
      text: xgen_text_121,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-service/src/main/resources/_vfs/{moduleId}/auth/{moduleName}.data-auth.xml.xgen",
      rel_path: "{moduleId}/auth/{moduleName}.data-auth.xml.xgen",
      sha256: "9db666caeea0b97f105f21284d9bdfe83372958812b73825ece7e16aefd37384",
      text: xgen_text_122,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-service/src/main/resources/_vfs/{moduleId}/beans/_service.beans.xml.xgen",
      rel_path: "{moduleId}/beans/_service.beans.xml.xgen",
      sha256: "527572a6da54348b44fcb0f8c81e63f83fcae8ee3f4e8f98521b949311089b6c",
      text: xgen_text_123,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-service/src/main/resources/_vfs/{moduleId}/beans/app-service.beans.xml.xgen",
      rel_path: "{moduleId}/beans/app-service.beans.xml.xgen",
      sha256: "bc982dad0a2cd6668e6bbab64239206ef641199232c8ec85f657be32d3406379",
      text: xgen_text_124,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-service/src/main/resources/_vfs/{moduleId}/model/{!entityModel.notGenCode}{entityModel.shortName}/_{entityModel.shortName}.xbiz.xgen",
      rel_path: "{moduleId}/model/{!entityModel.notGenCode}{entityModel.shortName}/_{entityModel.shortName}.xbiz.xgen",
      sha256: "0701d14bcbb81cf12e428b13e58d9a8ea48eae7ed92f297008a640dc909f06b8",
      text: xgen_text_125,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-service/src/main/resources/_vfs/{moduleId}/model/{!entityModel.notGenCode}{entityModel.shortName}/{entityModel.shortName}.xbiz.xgen",
      rel_path: "{moduleId}/model/{!entityModel.notGenCode}{entityModel.shortName}/{entityModel.shortName}.xbiz.xgen",
      sha256: "5ccb423c878269c7f351073157a9dab122d85dff9828f72df410fe0d08371ccd",
      text: xgen_text_126,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/xdsl/src/main/java/{objMeta.packagePath}/_gen/_{objSchema.simpleClassName}.java.xgen",
      rel_path: "nop/templates/xdsl/src/main/java/{objMeta.packagePath}/_gen/_{objSchema.simpleClassName}.java.xgen",
      sha256: "b27fee62773521ef947a54794ed68e71c8a51a7dd2c3136d87d3e15caf967299",
      text: xgen_text_127,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/xdsl/src/main/java/{objMeta.packagePath}/{objSchema.simpleClassName}.java.xgen",
      rel_path: "nop/templates/xdsl/src/main/java/{objMeta.packagePath}/{objSchema.simpleClassName}.java.xgen",
      sha256: "5a651f4bb2d56ae5c3e35634f757dd9edbf553c188c1da9dc2f5d1e41823e742",
      text: xgen_text_128,
    },
    {
      path: "nop-kernel/nop-codegen/src/test/resources/_vfs/test/gen/web.i18n.yaml.xgen",
      rel_path: "test/gen/web.i18n.yaml.xgen",
      sha256: "421038205d57d087667dcdbaa7d743591befb406486221f8b832283540dc79fd",
      text: xgen_text_129,
    },
    {
      path: "nop-kernel/nop-codegen/src/test/resources/_vfs/test/tpls/{child}/_child.txt.xgen",
      rel_path: "test/tpls/{child}/_child.txt.xgen",
      sha256: "9a8bf1a52bd5acc18a413d3de761d9139e9fce3efea060ecde3ea836d71cde98",
      text: xgen_text_130,
    },
    {
      path: "nop-kernel/nop-codegen/src/test/resources/_vfs/test/tpls/{child}/{deltaDir}/{sub}.txt.xgen",
      rel_path: "test/tpls/{child}/{deltaDir}/{sub}.txt.xgen",
      sha256: "15702875e7f18d288c0a65388d51fe692224b85490b2ea73a9f15ff167152f51",
      text: xgen_text_131,
    },
    {
      path: "nop-kernel/nop-codegen/src/test/resources/_vfs/test/tpls/{child}/{disabled}/disabled.txt.xgen",
      rel_path: "test/tpls/{child}/{disabled}/disabled.txt.xgen",
      sha256: "3c79293a1cae6c0455511b9e148282123044c9d7db9202bce51f03aca53b74d2",
      text: xgen_text_132,
    },
    {
      path: "nop-kernel/nop-codegen/src/test/resources/_vfs/test/tpls/{child}/{disabled}date2.txt.xgen",
      rel_path: "test/tpls/{child}/{disabled}date2.txt.xgen",
      sha256: "0dfa4e13f0cb1e30bfaaee80a46536fdc426d30e1e29e39a3ebbb3e06fe3d589",
      text: xgen_text_133,
    },
    {
      path: "nop-kernel/nop-codegen/src/test/resources/_vfs/test/tpls/{child}/{enabled}/_gen/date.txt.xgen",
      rel_path: "test/tpls/{child}/{enabled}/_gen/date.txt.xgen",
      sha256: "0dfa4e13f0cb1e30bfaaee80a46536fdc426d30e1e29e39a3ebbb3e06fe3d589",
      text: xgen_text_134,
    },
    {
      path: "nop-kernel/nop-codegen/src/test/resources/_vfs/test/tpls/{child}/{enabled}/enabled.txt.xgen",
      rel_path: "test/tpls/{child}/{enabled}/enabled.txt.xgen",
      sha256: "345d0775a5af59c1960e23b78fa531314ccbc6a55375bf5b9e5a736e129044ce",
      text: xgen_text_135,
    },
    {
      path: "nop-kernel/nop-codegen/src/test/resources/_vfs/test/tpls/{child}/{enabled}date1.txt.xgen",
      rel_path: "test/tpls/{child}/{enabled}date1.txt.xgen",
      sha256: "0dfa4e13f0cb1e30bfaaee80a46536fdc426d30e1e29e39a3ebbb3e06fe3d589",
      text: xgen_text_136,
    },
    {
      path: "nop-kernel/nop-kernel-cli/demo/_vfs/demo/templates/boot/{appName}-dao/src/main/resources/_vfs/{moduleId}/mapper/_gen/_{entityModel.shortName}.mapper.xml.xgen",
      rel_path: "{moduleId}/mapper/_gen/_{entityModel.shortName}.mapper.xml.xgen",
      sha256: "bee65265b911210d4d026ebf67446a07fe398fc29efaccc004cc069c4c5e2f3c",
      text: xgen_text_137,
    },
    {
      path: "nop-kernel/nop-kernel-cli/demo/_vfs/demo/templates/boot/{appName}-dao/src/main/resources/_vfs/{moduleId}/mapper/{entityModel.shortName}.mapper.xml.xgen",
      rel_path: "{moduleId}/mapper/{entityModel.shortName}.mapper.xml.xgen",
      sha256: "70954c178cb3648f85a32701a4de2d3f92f2ecb6d09839656d633b7930715f8c",
      text: xgen_text_138,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/negatives/build-time.xgen",
      rel_path: "test/xlang/e2e/negatives/build-time.xgen",
      sha256: "fb6e5c6db63cdc20d48513a4764d2b3ded4d3ff053c4d80f443b422bd343a9cd",
      text: xgen_text_139,
    },
    {
      path: "nop-runner/nop-cli-core/src/test/resources/_vfs/nop/test/meta-web/src/resources/_vfs/{metaModel.name}/_main.page.json5.xgen",
      rel_path: "{metaModel.name}/_main.page.json5.xgen",
      sha256: "7c2802cf7f197f7bdd22a86d3c57d7b5a74a4daac7f3d6648e343349b29d9174",
      text: xgen_text_140,
    },
    {
      path: "nop-runner/nop-cli-core/src/test/resources/_vfs/nop/test/meta-web/src/resources/_vfs/{metaModel.name}/main.page.json5.xgen",
      rel_path: "{metaModel.name}/main.page.json5.xgen",
      sha256: "dec5feb55a092f185eaad757b2d40130d2f74bc59a4b461c39979f49ee7d3fff",
      text: xgen_text_141,
    },
  ]
}

///|
/// inventory `xgen` family 全量 item 数（total = src + build）。
pub const EXPECTED_XGEN_COUNT : Int32 = 282

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_XGEN_SRC_COUNT : Int32 = 142

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_XGEN_BUILD_COUNT : Int32 = 140
