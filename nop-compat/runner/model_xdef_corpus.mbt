/// inventory `xdef` family 全量语料（368 items = src 188 +
/// 构建副本 180（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-xml-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；逐 item 从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_xml_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// MoonBit 测试面无文件系统：live-load 由生成器读取并 verbatim 嵌入
/// （本工具链无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct ModelXdefCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 xdef_text_0
let xdef_text_0 : String = "<plan x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      title=\"!string\">\n" +
  "    <steps xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <step name=\"!english\" title=\"!string\" status=\"enum:not_started|in_progress|completed|failed|skipped=not_started\">\n" +
  "            <note>string</note>\n" +
  "        </step>\n" +
  "    </steps>\n" +
  "</plan>"

///|
///文本常量 xdef_text_1
let xdef_text_1 : String = "<api x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "     xmlns:app=\"app\">\n" +
  "\n" +
  "    <services xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <service name=\"!entity-name\" displayName=\"chinese\">\n" +
  "            <description>string</description>\n" +
  "\n" +
  "            <!--\n" +
  "            服务方法。接收requestMessage类型的请求，返回responseMessage类型的响应\n" +
  "            @mutation 如果为false，则表示为只读操作\n" +
  "            -->\n" +
  "            <method name=\"!var-name\" displayName=\"string\" xdef:unique-attr=\"name\"\n" +
  "                    requestMessage=\"class-name\" responseMessage=\"!generic-type\"\n" +
  "                    mutation=\"!boolean=false\" app:useCaseNo=\"csv-set\">\n" +
  "                <description>string</description>\n" +
  "            </method>\n" +
  "\n" +
  "        </service>\n" +
  "    </services>\n" +
  "\n" +
  "    <!--\n" +
  "    @name 服务消息的类名。在整个API定义范围内应该是唯一的。\n" +
  "    -->\n" +
  "    <messages xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <message name=\"!class-name\" displayName=\"chinese\">\n" +
  "            <field name=\"!var-name\" mandatory=\"!boolean=false\"\n" +
  "                   displayName=\"chinese\" xdef:unique-attr=\"name\">\n" +
  "                <schema type=\"java-type\" dict=\"dict-name\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "    </messages>\n" +
  "\n" +
  "    <orm:delta xdef:ref=\"orm.xdef\"/>\n" +
  "</api>"

///|
///文本常量 xdef_text_2
let xdef_text_2 : String = "<auth x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:app=\"app\" xdef:allow-unknown-std-domain=\"true\">\n" +
  "    <site id=\"main\">\n" +
  "        <resource id=\"!unique-english\" displayName=\"!chinese\" icon=\"awesome-font\" xdef:unique-attr=\"id\"\n" +
  "                  routePath=\"unique-module-path\">\n" +
  "            <children xdef:body-type=\"list\" xdef:key-attr=\"id\" xdef:name=\"AuthResourceChildren\">\n" +
  "                <resource id=\"!unique-page-id\" displayName=\"!chinese\" icon=\"awesome-font\"\n" +
  "                          app:useCaseNo=\"string\" app:entityName=\"entity-name\" app:pageName=\"string\" role=\"csv-set\">\n" +
  "                    <description>string</description>\n" +
  "\n" +
  "                    <children xdef:ref=\"AuthResourceChildren\"/>\n" +
  "                </resource>\n" +
  "            </children>\n" +
  "        </resource>\n" +
  "    </site>\n" +
  "\n" +
  "    <roles xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <role name=\"!string\" displayName=\"chinese\">\n" +
  "            <description>string</description>\n" +
  "        </role>\n" +
  "    </roles>\n" +
  "</auth>"

///|
///文本常量 xdef_text_3
let xdef_text_3 : String = "<files x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:xdef=\"/nop/schema/xdef.xdef\" xdef:body-type=\"list\" xdef:key-attr=\"path\">\n" +
  "    <file path=\"file-name\"><![CDATA[\n" +
  "        file-content\n" +
  "    ]]></file>\n" +
  "</files>"

///|
///文本常量 xdef_text_4
let xdef_text_4 : String = "<flow x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <!--AI可以在这里输出重构修改的需求 -->\n" +
  "    <aiFeedback>\n" +
  "        <orm needChange=\"boolean\">文字描述实体模型需要增加的字段-不允许加表</orm>\n" +
  "        <message needChange=\"boolean\">文字描述API接口消息需要增加的字段</message>\n" +
  "        <service needChange=\"boolean\">额外需要引入的Java服务接口定义</service>\n" +
  "    </aiFeedback>\n" +
  "\n" +
  "    <parameters>\n" +
  "        <input name=\"!string\" type=\"java-type\" mandatory=\"boolean\" description=\"string\" xdef:unique-attr=\"name\"/>\n" +
  "        <output name=\"!string\" type=\"java-type\" description=\"string\"/>\n" +
  "    </parameters>\n" +
  "\n" +
  "\n" +
  "    <steps xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:name=\"FlowStepsModel\">\n" +
  "\n" +
  "        <!-- 普通步骤 -->\n" +
  "        <step name=\"!step-name\" description=\"string\" next=\"next-step\"\n" +
  "              nextOnError=\"error-handler-step\">\n" +
  "            xml-dsl\n" +
  "        </step>\n" +
  "\n" +
  "        <!-- 条件判断 -->\n" +
  "        <decision name=\"!step-name\" description=\"string\"\n" +
  "                  nextOnError=\"handle-decision-error\">\n" +
  "            <option eval=\"!expr\" next=\"!target-step\" xdef:unique-attr=\"eval\"/>\n" +
  "            <default next=\"!fallback-step\"/>\n" +
  "        </decision>\n" +
  "\n" +
  "        <!-- 并行分支起点 -->\n" +
  "        <fork name=\"!step-name\" description=\"string\"\n" +
  "              nextOnError=\"handle-fork-error\">\n" +
  "            <branch name=\"!branch-name\" next=\"!target-step\" condition=\"expr\" xdef:unique-attr=\"name\"/>\n" +
  "            <!-- 可定义多个branch -->\n" +
  "        </fork>\n" +
  "\n" +
  "        <!-- 并行分支汇聚点 -->\n" +
  "        <join name=\"!join-name\" description=\"string\" waitType=\"enum:all|any\" next=\"!next-step\"\n" +
  "              nextOnError=\"error-handler-step\">\n" +
  "            xml-dsl\n" +
  "        </join>\n" +
  "\n" +
  "        <!-- 最终步骤 -->\n" +
  "        <end name=\"!end-node\" description=\"string\">\n" +
  "            xml-dsl\n" +
  "        </end>\n" +
  "\n" +
  "    </steps>\n" +
  "\n" +
  "</flow>"

///|
///文本常量 xdef_text_5
let xdef_text_5 : String = "<form x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      title=\"string\" xmlns:xui=\"xui\">\n" +
  "\n" +
  "    <layout>form-layout</layout>\n" +
  "\n" +
  "    <cells xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <cell id=\"!string\" label=\"chinese\">\n" +
  "        </cell>\n" +
  "    </cells>\n" +
  "\n" +
  "    <actions xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <action name=\"!english\" label=\"!chinese\" handler=\"service-method\" xui:role=\"role-csv-set\">\n" +
  "            <visibleOn>conditional-expr</visibleOn>\n" +
  "        </action>\n" +
  "    </actions>\n" +
  "</form>"

///|
///文本常量 xdef_text_6
let xdef_text_6 : String = "<grid x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      title=\"string\" xmlns:xui=\"xui\">\n" +
  "\n" +
  "    <cols xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <col id=\"!string\" xui:picker=\"boolean\">\n" +
  "        </col>\n" +
  "    </cols>\n" +
  "\n" +
  "    <xui:list-actions xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <action name=\"!english\" label=\"!chinese\" handler=\"service-method\" xui:role=\"role-csv-set\">\n" +
  "            <visibleOn>conditional-expr</visibleOn>\n" +
  "        </action>\n" +
  "    </xui:list-actions>\n" +
  "\n" +
  "    <xui:row-actions xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <action name=\"!english\" label=\"!chinese\" handler=\"service-method\" xui:role=\"role-csv-set\">\n" +
  "            <visibleOn>conditional-expr</visibleOn>\n" +
  "        </action>\n" +
  "    </xui:row-actions>\n" +
  "</grid>"

///|
///文本常量 xdef_text_7
let xdef_text_7 : String = "<orm x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "     xmlns:orm=\"orm\" xmlns:ext=\"ext\" xmlns:db=\"db\" xmlns:biz=\"biz\">\n" +
  "\n" +
  "    <dicts xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <dict name=\"!string\" label=\"!chinese\">\n" +
  "            <description>string</description>\n" +
  "            <option xdef:unique-attr=\"value\" value=\"!digits\" code=\"upper-case-java-var-name\"\n" +
  "                    label=\"!chinese\" description=\"string\"/>\n" +
  "        </dict>\n" +
  "    </dicts>\n" +
  "\n" +
  "    <entities xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <entity name=\"!english\" displayName=\"chinese\" db:estimatedRowCount=\"int\" biz:type=\"string\" >\n" +
  "            <comment>description</comment>\n" +
  "            <columns xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <column name=\"!english\" displayName=\"chinese\" mandatory=\"boolean\" primary=\"boolean\"\n" +
  "                        ext:dict=\"dict-name\" ext:defaultValue=\"string\"\n" +
  "                        stdDomain=\"std-domain\" stdSqlType=\"!sql-type\" precision=\"int\" scale=\"int\"\n" +
  "                        orm:ref-table=\"table-name\" comment=\"string\"\n" +
  "                        orm:ref-prop=\"parent-to-children-prop\" orm:ref-prop-display-name=\"chinese\"/>\n" +
  "            </columns>\n" +
  "        </entity>\n" +
  "    </entities>\n" +
  "</orm>"

///|
///文本常量 xdef_text_8
let xdef_text_8 : String = "<prompts x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "         xmlns:xdef=\"/nop/schema/xdef.xdef\" xdef:body-type=\"list\">\n" +
  "\n" +
  "    <propmpt>\n" +
  "        <text>string</text>\n" +
  "        <explanation>string</explanation>\n" +
  "    </propmpt>\n" +
  "\n" +
  "</prompts>"

///|
///文本常量 xdef_text_9
let xdef_text_9 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  " 定长记录文件的描述\n" +
  "\n" +
  " @binary 是否是二进制文件。如果否，则表示是文本文件\n" +
  "-->\n" +
  "<file x:schema=\"/nop/schema/xdef.xdef\" xmlns:xdef=\"xdef\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <header typeRef=\"record-type\"/>\n" +
  "\n" +
  "    <body typeRef=\"record-type\"/>\n" +
  "\n" +
  "    <pagination pageSize=\"!int\">\n" +
  "        <pageHeader typeRef=\"record-type\"/>\n" +
  "        <pageFooter typeRef=\"record-type\"/>\n" +
  "\n" +
  "        <aggregates xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "            <!-- 输出时自动计算一些汇总值 -->\n" +
  "            <aggregate name=\"!prop-name\" aggFunc=\"var-name\" prop=\"string\">\n" +
  "                <valueExpr>xpl-fn:(record,ctx)=>any</valueExpr>\n" +
  "            </aggregate>\n" +
  "        </aggregates>\n" +
  "    </pagination>\n" +
  "\n" +
  "    <aggregates xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!-- 输出时自动计算一些汇总值 -->\n" +
  "        <aggregate name=\"!prop-name\" aggFunc=\"var-name\" prop=\"string\">\n" +
  "            <valueExpr>xpl-fn:(record,ctx)=>any</valueExpr>\n" +
  "        </aggregate>\n" +
  "    </aggregates>\n" +
  "\n" +
  "    <trailer typeRef=\"record-type\"/>\n" +
  "\n" +
  "    <types xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <type baseType=\"class-name\" name=\"!string\" asMap=\"!boolean=false\">\n" +
  "            <fields xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:name=\"RecordFields\">\n" +
  "                <!--\n" +
  "                定长记录的定义\n" +
  "\n" +
  "                @name 对应解析得到的属性名\n" +
  "                @repeatKind 如果是列表结构或者Map结构，则这里用来确定如何判断所有条目已经解析完毕\n" +
  "                @content 如果是输出固定内容，则这里可以是直接的字符串，或者0xFFEE这种hex编码\n" +
  "                @defaultValue 当字段值为空时，会使用这里的缺省值输出\n" +
  "                -->\n" +
  "                <field name=\"!prop-name\" typeRef=\"string\"\n" +
  "                       displayName=\"chinese\" type=\"generic-type\" prop=\"prop-name\"\n" +
  "                       length=\"!int=0\"\n" +
  "                       codec=\"string\" charset=\"string\"\n" +
  "                       padding=\"encoded-bytes\" leftPad=\"!boolean=false\" trim=\"!boolean=false\"\n" +
  "                       virtual=\"!boolean=false\" defaultValue=\"any\" content=\"encoded-bytes\"\n" +
  "                       mandatory=\"!boolean=false\">\n" +
  "\n" +
  "                    <!--\n" +
  "                    动态确定字段类型\n" +
  "                    如果指定了switchOnField，则输出时根据从record[switchOnField]上获取到case类型，然后再映射到type类型，从根对象的types集合中再获取具体定义\n" +
  "                    -->\n" +
  "                    <switchOnField>prop-name</switchOnField>\n" +
  "\n" +
  "                    <!-- 根据record[switchOnField]获取到类型，key为*表示缺省映射 -->\n" +
  "                    <switchTypeMap>string-map</switchTypeMap>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "\n" +
  "            <template>string</template>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "\n" +
  "</file>"

///|
///文本常量 xdef_text_10
let xdef_text_10 : String = "<resource x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xdef:name=\"AuthResource\"\n" +
  "          xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:app=\"app\" xdef:allow-unknown-std-domain=\"true\"\n" +
  "          id=\"!unique-page-id\" displayName=\"!chinese\" icon=\"awesome-font\"\n" +
  "          app:useCaseNo=\"string\" app:entityName=\"entity-name\" app:pageName=\"string\" role=\"csv-set\">\n" +
  "    <description>string</description>\n" +
  "\n" +
  "    <children xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <resource id=\"!unique-page-id\" xdef:ref=\"AuthResource\" />\n" +
  "    </children>\n" +
  "</resource>"

///|
///文本常量 xdef_text_11
let xdef_text_11 : String = "<api x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "     xmlns:app=\"app\">\n" +
  "\n" +
  "    <services xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <service name=\"!entity-name\" displayName=\"chinese\">\n" +
  "            <description>string</description>\n" +
  "\n" +
  "            <!--\n" +
  "            @mutation 如果为false，则表示为只读操作\n" +
  "            -->\n" +
  "            <method name=\"!var-name\" displayName=\"string\" xdef:unique-attr=\"name\"\n" +
  "                    mutation=\"!boolean=false\" app:useCaseNo=\"string\">\n" +
  "                <description>string</description>\n" +
  "            </method>\n" +
  "\n" +
  "        </service>\n" +
  "    </services>\n" +
  "\n" +
  "</api>"

///|
///文本常量 xdef_text_12
let xdef_text_12 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "\n" +
  "<task x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:task=\"task\">\n" +
  "\n" +
  "\n" +
  "    <xdef:define xdef:name=\"TaskStepModel\"\n" +
  "                 displayName=\"string\">\n" +
  "\n" +
  "        <!-- 验证输入数据 -->\n" +
  "        <validator>xpl</validator>\n" +
  "\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <steps xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:bean-child-name=\"step\" xdef:name=\"TaskStepsModel\"\n" +
  "           xdef:bean-body-type=\"List&lt;io.nop.task.model.TaskStepModel>\" xdef:bean-sub-type-prop=\"type\">\n" +
  "\n" +
  "        <step name=\"!var-name\" xdef:ref=\"TaskStepModel\" next=\"step-name\" nextOnError=\"step-name\"\n" +
  "              xdef:name=\"XplTaskStepModel\">\n" +
  "            <input name=\"var-name\" xdef:unique-attr=\"name\"/>\n" +
  "            <output name=\"var-name\" xdef:unique-attr=\"name\"/>\n" +
  "\n" +
  "            <!-- 不满足条件的时候将会自动跳过本步骤 -->\n" +
  "            <when>xpl-predicate</when>\n" +
  "\n" +
  "            <!-- source段中使用XPL模板语言 -->\n" +
  "            <source>xpl</source>\n" +
  "        </step>\n" +
  "\n" +
  "        <!--\n" +
  "        退出steps或者loop\n" +
  "        -->\n" +
  "        <exit name=\"!var-name\" xdef:ref=\"TaskStepModel\" xdef:name=\"ExitTaskStepModel\" next=\"step-name\">\n" +
  "            <!-- 不满足条件的时候将会自动跳过本步骤 -->\n" +
  "            <when>xpl-predicate</when>\n" +
  "            <source>xpl</source>\n" +
  "        </exit>\n" +
  "\n" +
  "        <!-- 退出整个工作流 -->\n" +
  "        <end name=\"!var-name\" xdef:ref=\"TaskStepModel\" xdef:name=\"EndTaskStepModel\">\n" +
  "            <!-- 不满足条件的时候将会自动跳过本步骤 -->\n" +
  "            <when>xpl-predicate</when>\n" +
  "            <source>xpl</source>\n" +
  "        </end>\n" +
  "\n" +
  "        <!--\n" +
  "           依次执行子步骤，一般情况下以最后一个步骤的返回值作为整体的返回值\n" +
  "           -->\n" +
  "        <sequential name=\"!var-name\" xdef:ref=\"TaskStepModel\" next=\"step-name\" nextOnError=\"step-name\">\n" +
  "            <!-- 不满足条件的时候会跳过本步骤 -->\n" +
  "            <when>xpl-predicate</when>\n" +
  "\n" +
  "            <!-- 顺序执行的子步骤 -->\n" +
  "            <steps xdef:ref=\"TaskStepsModel\"/>\n" +
  "        </sequential>\n" +
  "\n" +
  "        <!--\n" +
  "        类似于for循环语句，不断执行body\n" +
  "        -->\n" +
  "        <loop name=\"!var-name\" xdef:ref=\"TaskStepModel\" xdef:name=\"LoopTaskStepModel\" next=\"step-name\"\n" +
  "              nextOnError=\"step-name\"\n" +
  "              indexName=\"var-name\" varName=\"var-name\" itemsExpr=\"!expr\" maxCount=\"!int=0\" varType=\"generic-type\">\n" +
  "\n" +
  "            <while>xpl-predicate</while>\n" +
  "\n" +
  "            <steps xdef:ref=\"TaskStepsModel\"/>\n" +
  "\n" +
  "            <!-- 循环执行直到until条件为真才退出循环。第一次执行时不检查until条件 -->\n" +
  "            <until>xpl-predicate</until>\n" +
  "        </loop>\n" +
  "\n" +
  "        <!--\n" +
  "        类似于switch语句。根据decider的返回结果动态选择执行哪个分支\n" +
  "        -->\n" +
  "        <choose name=\"!var-name\" xdef:ref=\"TaskStepModel\" xdef:name=\"ChooseTaskStepModel\">\n" +
  "            <!-- 不满足条件的时候将会自动跳过本步骤 -->\n" +
  "            <when>xpl-predicate</when>\n" +
  "\n" +
  "            <decider>xpl</decider>\n" +
  "\n" +
  "            <!--\n" +
  "             @match 用于匹配decider返回的值\n" +
  "             @next 满足匹配条件后迁移到指定步骤\n" +
  "             -->\n" +
  "            <case match=\"!string\" next=\"step-name\" xdef:unique-attr=\"match\"/>\n" +
  "\n" +
  "            <otherwise next=\"step-name\"/>\n" +
  "        </choose>\n" +
  "\n" +
  "    </steps>\n" +
  "\n" +
  "    <!-- 仅当需要周期定时执行时才生成这个节点 -->\n" +
  "    <task:schedule cronExpr=\"cron-expr\"/>\n" +
  "\n" +
  "    <task:import>\n" +
  "        <!-- 引入依赖的外部服务函数并声明所依赖的方法 -->\n" +
  "        <service name=\"!string\" xdef:unique-attr=\"name\">\n" +
  "            <description>string</description>\n" +
  "            <method name=\"!var-name\" xdef:unique-attr=\"name\">\n" +
  "                <description>string</description>\n" +
  "                <arg name=\"!var-name\" type=\"java-type\" xdef:unique-attr=\"name\"/>\n" +
  "            </method>\n" +
  "        </service>\n" +
  "    </task:import>\n" +
  "</task>"

///|
///文本常量 xdef_text_13
let xdef_text_13 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "ooxml的文档参考 http://officeopenxml.com/SSstyles.php\n" +
  "\n" +
  "-->\n" +
  "<workbook x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <styles xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <!--\n" +
  "        @rotate 旋转角度（0-180）或者特殊值（255）。 90表示顺时针旋转90度（即文本从上到下），180表示颠倒，而255表示垂直文本（每个字母正常方向，但文本行垂直排列）。\n" +
  "               -->\n" +
  "        <style id=\"!int\" name=\"string\"\n" +
  "               indent=\"int\" locked=\"boolean\" hidden=\"boolean\"\n" +
  "               wrapText=\"!boolean=false\" shrinkToFit=\"!boolean=false\" rotate=\"int\"\n" +
  "               verticalAlign=\"enum:io.nop.office.model.constants.OfficeVerticalAlignment\"\n" +
  "               horizontalAlign=\"enum:io.nop.office.model.constants.OfficeHorizontalAlignment\"\n" +
  "               fillBgColor=\"string\" fillPattern=\"string\" fillFgColor=\"string\"\n" +
  "        >\n" +
  "            <numberFormat>string</numberFormat>\n" +
  "            <!--\n" +
  "            @fontSize 用来表示字体大小的半点，一个点等于两个半点，如表示 12pt 可以这样写\n" +
  "                    24 = 12pt\n" +
  "                    1pt = 20 twips, 1twips=1/1440英寸\n" +
  "            -->\n" +
  "            <font fontSize=\"float\" charSet=\"int\"\n" +
  "                  fontName=\"string\" fontFamily=\"string\" fontColor=\"string\"\n" +
  "                  italic=\"!boolean=false\" bold=\"!boolean=false\" strikeout=\"!boolean=false\"\n" +
  "                  underlineStyle=\"enum:io.nop.office.model.constants.OfficeFontUnderline\"\n" +
  "                  verticalAlign=\"enum:io.nop.office.model.constants.OfficeFontVerticalAlign\"/>\n" +
  "\n" +
  "            <topBorder xdef:name=\"ExcelBorderStyle\"\n" +
  "                       type=\"enum:none|thin|medium|dashed|dotted|thick|double|hair|mediumDashed|dashDot|mediumDashDot|dashDotDot|mediumDashDotDot\"\n" +
  "                       weight=\"!int=0\" color=\"string\"/>\n" +
  "\n" +
  "            <bottomBorder xdef:ref=\"ExcelBorderStyle\"/>\n" +
  "            <leftBorder xdef:ref=\"ExcelBorderStyle\"/>\n" +
  "            <rightBorder xdef:ref=\"ExcelBorderStyle\"/>\n" +
  "        </style>\n" +
  "    </styles>\n" +
  "\n" +
  "    <sheets xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <sheet name=\"!string\" defaultColumnWidth=\"double\" defaultRowHeight=\"double\">\n" +
  "            <table>\n" +
  "\n" +
  "                <cols xdef:body-type=\"list\">\n" +
  "                    <!--\n" +
  "                    @width [列宽] 列的宽度，单位为pt\n" +
  "                    -->\n" +
  "                    <col width=\"double\" hidden=\"!boolean=false\"/>\n" +
  "                </cols>\n" +
  "\n" +
  "                <rows xdef:body-type=\"list\">\n" +
  "                    <row styleId=\"string\" height=\"double\"\n" +
  "                         autoFitHeight=\"!boolean=false\" name=\"string\" hidden=\"!boolean=false\"\n" +
  "                    >\n" +
  "                        <cells xdef:body-type=\"list\">\n" +
  "                            <!--\n" +
  "                               @mergeAcross 向右合并的列数。mergeAcross + 1 == colSpan\n" +
  "                               -->\n" +
  "                            <cell name=\"string\" mergeAcross=\"!int=0\" mergeDown=\"!int=0\"\n" +
  "                                  linkUrl=\"string\" protected=\"boolean\"\n" +
  "                                  styleId=\"string\" type=\"enum:string|int|boolean|decimal|date|datetime\">\n" +
  "                                <value>string</value>\n" +
  "                                <formula>string</formula>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                </rows>\n" +
  "            </table>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</workbook>\n" +
  ""

///|
///文本常量 xdef_text_14
let xdef_text_14 : String = "<xml-dsl x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!-- 实体查询（带关联加载），返回实体列表 -->\n" +
  "    <dbSelectList entity=\"entity-name\" output=\"var-name\" limit=\"int\" offset=\"int\">\n" +
  "        <!-- 查询条件表达式 -->\n" +
  "        <where>t-expr</where>\n" +
  "        <!-- 关联加载关系路径 -->\n" +
  "        <includeRelations>relation-path</includeRelations>\n" +
  "        <orderBy>order-by-sql</orderBy>\n" +
  "    </dbSelectList>\n" +
  "\n" +
  "    <!-- 返回满足条件的第一条记录 -->\n" +
  "    <dbSelectFirst entity=\"entity-name\" output=\"var-name\">\n" +
  "        <!-- 查询条件表达式 -->\n" +
  "        <where>t-expr</where>\n" +
  "        <!-- 关联加载关系路径 -->\n" +
  "        <includeRelations>relation-path</includeRelations>\n" +
  "        <orderBy>order-by-sql</orderBy>\n" +
  "    </dbSelectFirst>\n" +
  "\n" +
  "    <dbInsert entity=\"entity-name\" output=\"var-name-for-new-entity\">\n" +
  "        <field name=\"field-name\">expr</field>\n" +
  "    </dbInsert>\n" +
  "\n" +
  "    <dbDelete entity=\"entity-name\">\n" +
  "        <where>t-expr</where>\n" +
  "    </dbDelete>\n" +
  "\n" +
  "    <!-- 使用EQL对象查询语法返回汇总计算数据 -->\n" +
  "    <dbQueryList output=\"var-name\" limit=\"int\" offset=\"int\">\n" +
  "        eql\n" +
  "    </dbQueryList>\n" +
  "\n" +
  "    <dbQueryFirst output=\"var-name\">\n" +
  "        eql\n" +
  "    </dbQueryFirst>\n" +
  "\n" +
  "    <!-- 条件判断 -->\n" +
  "    <if condition=\"expr\">\n" +
  "        xml-dsl\n" +
  "    </if>\n" +
  "\n" +
  "    <choose>\n" +
  "        <when condition=\"expr\">\n" +
  "            xml-dsl\n" +
  "        </when>\n" +
  "        <otherwise>\n" +
  "            xml-dsl\n" +
  "        </otherwise>\n" +
  "    </choose>\n" +
  "\n" +
  "    <!-- 循环遍历 -->\n" +
  "    <forEach items=\"expr\" var=\"var-name\" index=\"var-name\">\n" +
  "        xml-dsl\n" +
  "    </forEach>\n" +
  "\n" +
  "    <!-- 变量赋值 -->\n" +
  "    <setVar name=\"var-name\">expr</setVar>\n" +
  "\n" +
  "    <setField object=\"var-name\" name=\"var-name\">expr</setField>\n" +
  "\n" +
  "    <!-- 执行表达式，丢弃返回值 -->\n" +
  "    <execJs>expr</execJs>\n" +
  "\n" +
  "    <!-- 结束step，整个流程结束需要使用end步骤 -->\n" +
  "    <exitStep/>\n" +
  "\n" +
  "    <!-- 结束整个流程 -->\n" +
  "    <returnTask>expr</returnTask>\n" +
  "\n" +
  "    <continue/>\n" +
  "\n" +
  "    <break/>\n" +
  "\n" +
  "    <!-- 抛出异常码 -->\n" +
  "    <throw code=\"error-code\" message=\"t-expr\"/>\n" +
  "\n" +
  "    <!-- 抛出已经存在的异常对象 -->\n" +
  "    <rethrow error=\"expr\"/>\n" +
  "\n" +
  "    <!-- 日志记录 -->\n" +
  "    <log level=\"enum:DEBUG|INFO|ERROR\" message=\"t-expr\" error=\"expr\"/>\n" +
  "\n" +
  "    <!-- 服务调用 -->\n" +
  "    <invoke service=\"service-name\" method=\"method-name\" output=\"var-name\">\n" +
  "        <input name=\"string\" type=\"java-type\" displayName=\"chinese\">expr</input>\n" +
  "    </invoke>\n" +
  "\n" +
  "    <try>\n" +
  "        xml-dsl\n" +
  "        <catch>xml-dsl</catch>\n" +
  "        <finally>xml-dsl</finally>\n" +
  "    </try>\n" +
  "\n" +
  "    <!-- 标记需要人工后续处理的决策点 -->\n" +
  "    <todo>问题描述</todo>\n" +
  "</xml-dsl>"

///|
///文本常量 xdef_text_15
let xdef_text_15 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<orm x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "    xmlns:orm=\"orm\">\n" +
  "    <entities xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <entity name=\"!string\" displayName=\"!string\">\n" +
  "            <columns xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <column name=\"!string\" displayName=\"!string\" primary=\"boolean\" mandatory=\"boolean\" orm:ref-table=\"string\"\n" +
  "                        sqlType=\"string\" precision=\"int\" scale=\"int\"/>\n" +
  "            </columns>\n" +
  "        </entity>\n" +
  "    </entities>\n" +
  "</orm>"

///|
///文本常量 xdef_text_16
let xdef_text_16 : String = "<apply-delta-test name=\"!string\" x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <description>string</description>\n" +
  "</apply-delta-test>\n" +
  ""

///|
///文本常量 xdef_text_17
let xdef_text_17 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "包含表单定义，表格定义，以及页面框架组织\n" +
  "-->\n" +
  "<view bizObjName=\"string\" x:schema=\"/nop/schema/xdef.xdef\" xdef:check-ns=\"auth\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"xdef\" x:extends=\"super\">\n" +
  "</view>"

///|
///文本常量 xdef_text_18
let xdef_text_18 : String = "<code-semantics x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "                xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "                xdef:name=\"CodeSemanticsModel\"\n" +
  "                name=\"string\">\n" +
  "    <!--\n" +
  "      N10.1: 平台语义层 DSL（设计 ai-dev/design/nop-code/platform-semantics-design.md §3.1）。\n" +
  "      四类规则彼此独立、可按需组合；每条规则必须携带非空 id（规则命名空间标识，\n" +
  "      冲突消解按 设计 §4.2：特异性优先 → 置信度 → 模型装载序）。结构性唯一性、\n" +
  "      引用合法性由 io.nop.code.core.semantics.CodeSemanticsParser 在运行期强制（fail-closed）。\n" +
  "    -->\n" +
  "\n" +
  "    <propertyMappings xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <propertyMapping id=\"!string\" language=\"!string\">\n" +
  "            <accessors xdef:body-type=\"list\" xdef:key-attr=\"pattern\">\n" +
  "                <accessor pattern=\"!string\" propStyle=\"string\"\n" +
  "                          kind=\"string\" appliesTo=\"string\"/>\n" +
  "            </accessors>\n" +
  "            <excludes xdef:body-type=\"list\" xdef:key-attr=\"pattern\">\n" +
  "                <exclude pattern=\"!string\" owner=\"string\"/>\n" +
  "            </excludes>\n" +
  "        </propertyMapping>\n" +
  "    </propertyMappings>\n" +
  "\n" +
  "    <stringPropPaths xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <stringPropPath id=\"!string\">\n" +
  "            <contexts xdef:body-type=\"list\" xdef:key-attr=\"role\">\n" +
  "                <context fileGlob=\"string\" call=\"string\" argIndex=\"int\"\n" +
  "                         pattern=\"string\" role=\"!string\"/>\n" +
  "            </contexts>\n" +
  "        </stringPropPath>\n" +
  "    </stringPropPaths>\n" +
  "\n" +
  "    <classFolds xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <classFold id=\"!string\" subclassPattern=\"!string\" baseNamePattern=\"!string\">\n" +
  "            <guard baseInGenDir=\"!boolean=false\" sourceModelExists=\"!boolean=false\"/>\n" +
  "            <fold generatedMembers=\"string=redirect-to-base\"/>\n" +
  "            <ownerModel glob=\"string\" linkBy=\"string\"/>\n" +
  "            <visibility generatedClass=\"string=implementation-detail\"/>\n" +
  "        </classFold>\n" +
  "    </classFolds>\n" +
  "\n" +
  "    <refactorPolicies xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <refactorPolicy id=\"!string\">\n" +
  "            <renames xdef:body-type=\"list\" xdef:key-attr=\"target\">\n" +
  "                <rename target=\"!string\" propagate=\"string\"/>\n" +
  "            </renames>\n" +
  "            <forbiddenEdits xdef:body-type=\"list\" xdef:key-attr=\"pathGlob\">\n" +
  "                <forbiddenEdit pathGlob=\"!string\"\n" +
  "                               action=\"string=redirect-to-model\"\n" +
  "                               hint=\"string\"/>\n" +
  "            </forbiddenEdits>\n" +
  "        </refactorPolicy>\n" +
  "    </refactorPolicies>\n" +
  "\n" +
  "    <!--\n" +
  "      Plan 45（使用面分析，设计 ai-dev/design/nop-code/usage-analysis-design.md §3.4/§3.5）：\n" +
  "      使用事实分类规则族。channel/nature 取值域（FRONTEND|BACKEND；STANDARD|BUSINESS|TEST|OBSERVABILITY）\n" +
  "      与写原因词表的合法性由 CodeSemanticsParser 运行期 fail-closed 强制。\n" +
  "    -->\n" +
  "    <usagePolicies xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <usagePolicy id=\"!string\">\n" +
  "            <channels xdef:body-type=\"list\" xdef:key-attr=\"fileGlob\">\n" +
  "                <channel fileGlob=\"!string\" name=\"!string\"/>\n" +
  "            </channels>\n" +
  "            <generatedGlobs xdef:body-type=\"list\" xdef:key-attr=\"glob\">\n" +
  "                <generatedGlob glob=\"!string\"/>\n" +
  "            </generatedGlobs>\n" +
  "            <standardActions xdef:body-type=\"list\" xdef:key-attr=\"pattern\">\n" +
  "                <standardAction pattern=\"!string\" matchBases=\"boolean=true\"/>\n" +
  "            </standardActions>\n" +
  "            <observationExcludes xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "                <observationExclude id=\"!string\" role=\"!string\" fileGlob=\"string\" call=\"string\"/>\n" +
  "            </observationExcludes>\n" +
  "            <readDegrees xdef:body-type=\"list\" xdef:key-attr=\"call\">\n" +
  "                <readDegree call=\"!string\" degree=\"!string\"/>\n" +
  "            </readDegrees>\n" +
  "        </usagePolicy>\n" +
  "    </usagePolicies>\n" +
  "</code-semantics>\n" +
  ""

///|
///文本常量 xdef_text_19
let xdef_text_19 : String = "<prompts x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "         xmlns:xdef=\"/nop/schema/xdef.xdef\" xdef:body-type=\"list\">\n" +
  "\n" +
  "    <propmpt>\n" +
  "        <text>string</text>\n" +
  "        <explanation>string</explanation>\n" +
  "    </propmpt>\n" +
  "\n" +
  "</prompts>"

///|
///文本常量 xdef_text_20
let xdef_text_20 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  " 定长记录文件的描述\n" +
  "\n" +
  " @binary 是否是二进制文件。如果否，则表示是文本文件\n" +
  "-->\n" +
  "<file x:schema=\"/nop/schema/xdef.xdef\" xmlns:xdef=\"xdef\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <header typeRef=\"record-type\"/>\n" +
  "\n" +
  "    <body typeRef=\"record-type\"/>\n" +
  "\n" +
  "    <pagination pageSize=\"!int\">\n" +
  "        <pageHeader typeRef=\"record-type\"/>\n" +
  "        <pageFooter typeRef=\"record-type\"/>\n" +
  "\n" +
  "        <aggregates xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "            <!-- 输出时自动计算一些汇总值 -->\n" +
  "            <aggregate name=\"!prop-name\" aggFunc=\"var-name\" prop=\"string\">\n" +
  "                <valueExpr>xpl-fn:(record,ctx)=>any</valueExpr>\n" +
  "            </aggregate>\n" +
  "        </aggregates>\n" +
  "    </pagination>\n" +
  "\n" +
  "    <aggregates xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!-- 输出时自动计算一些汇总值 -->\n" +
  "        <aggregate name=\"!prop-name\" aggFunc=\"var-name\" prop=\"string\">\n" +
  "            <valueExpr>xpl-fn:(record,ctx)=>any</valueExpr>\n" +
  "        </aggregate>\n" +
  "    </aggregates>\n" +
  "\n" +
  "    <trailer typeRef=\"record-type\"/>\n" +
  "\n" +
  "    <types xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <type baseType=\"class-name\" name=\"!string\" asMap=\"!boolean=false\">\n" +
  "            <fields xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:name=\"RecordFields\">\n" +
  "                <!--\n" +
  "                定长记录的定义\n" +
  "\n" +
  "                @name 对应解析得到的属性名\n" +
  "                @repeatKind 如果是列表结构或者Map结构，则这里用来确定如何判断所有条目已经解析完毕\n" +
  "                @content 如果是输出固定内容，则这里可以是直接的字符串，或者0xFFEE这种hex编码\n" +
  "                @defaultValue 当字段值为空时，会使用这里的缺省值输出\n" +
  "                -->\n" +
  "                <field name=\"!prop-name\" typeRef=\"string\"\n" +
  "                       displayName=\"chinese\" type=\"generic-type\" prop=\"prop-name\"\n" +
  "                       length=\"!int=0\"\n" +
  "                       codec=\"string\" charset=\"string\"\n" +
  "                       padding=\"encoded-bytes\" leftPad=\"!boolean=false\" trim=\"!boolean=false\"\n" +
  "                       virtual=\"!boolean=false\" defaultValue=\"any\" content=\"encoded-bytes\"\n" +
  "                       mandatory=\"!boolean=false\">\n" +
  "\n" +
  "                    <!--\n" +
  "                    动态确定字段类型\n" +
  "                    如果指定了switchOnField，则输出时根据从record[switchOnField]上获取到case类型，然后再映射到type类型，从根对象的types集合中再获取具体定义\n" +
  "                    -->\n" +
  "                    <switchOnField>prop-name</switchOnField>\n" +
  "\n" +
  "                    <!-- 根据record[switchOnField]获取到类型，key为*表示缺省映射 -->\n" +
  "                    <switchTypeMap>string-map</switchTypeMap>\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "\n" +
  "            <template>string</template>\n" +
  "        </type>\n" +
  "    </types>\n" +
  "\n" +
  "</file>"

///|
///文本常量 xdef_text_21
let xdef_text_21 : String = "this is <not a well-formed xdef file"

///|
///文本常量 xdef_text_22
let xdef_text_22 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<demo x:schema=\"/nop/schema/not-exists.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "</demo>\n" +
  ""

///|
///文本常量 xdef_text_23
let xdef_text_23 : String = "<meta x:extends=\"/nop/schema/xmeta.xdef\" x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      xdef:check-ns=\"ui\"\n" +
  ">\n" +
  "    <forms xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <form id=\"!string\" xdef:ref=\"/nop/schema/xui/form.xdef\"/>\n" +
  "    </forms>\n" +
  "</meta>"

///|
///文本常量 xdef_text_24
let xdef_text_24 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "\n" +
  "<!--\n" +
  "plugin 定义的结构层 schema（动态模型模式：不声明 xdef:bean-package/xdef:name，根模型即 DynamicObject，\n" +
  "无需 codegen 生成 _gen 模型类；in-repo 先例：nop-ai-dsl-orm 的 gpt/orm.xdef 同样无 bean-package/name）。\n" +
  "\n" +
  "@name 插件名\n" +
  "@requires 依赖的 plugin id 集合（csv-set，空格分隔）\n" +
  "@if-property 激活条件配置项，格式 propName|expectedValue（缺省 expectedValue 视为 true），如 agent.tools.enabled|true\n" +
  "@activator 激活器 bean id（实例激活时经 IPluginActivator 调用，scope+config 参数传入）\n" +
  "-->\n" +
  "<plugin name=\"!string\" requires=\"csv-set\" if-property=\"string\" activator=\"bean-name\"\n" +
  "        x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <!--\n" +
  "    插件内部 bean 定义。跨文件 xdef:ref 仅解析目标文件根节点（XDefRefResolver 语义），\n" +
  "    故本节点直接合并 beans.xdef 根（BeansModel），bean 定义模型（BeanModel/BeanPropValue 等）完整复用；\n" +
  "    beans.xdef 本身零修改。先例：nop-xdefs schema/task/task.xdef 的 <beans xdef:ref=\"../beans.xdef\"/>。\n" +
  "    -->\n" +
  "    <beans xdef:ref=\"/nop/schema/beans.xdef\"/>\n" +
  "</plugin>\n" +
  ""

///|
///文本常量 xdef_text_25
let xdef_text_25 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "  DevTools 视觉基线模型（plan 2598 WI2）。经 VFS 加载、由 ResourceComponentManager 统一缓存，\n" +
  "  自动获得 x:extends delta 定制与 XML/JSON 格式切换。\n" +
  "  canonical 契约 = nop-chaos-flux packages/nop-debugger/protocol/visual-baseline.schema.json（v1 冻结，\n" +
  "  additionalProperties:false）——本 xdef 的字段集合必须与该 schema 严格一致，新增字段须先回上游。\n" +
  "-->\n" +
  "<baseline x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "          xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "          xdef:bean-package=\"io.nop.devtools.gateway.model\"\n" +
  "          xdef:name=\"DevToolsBaselineModel\">\n" +
  "\n" +
  "    <!-- schemaFingerprint + viewport + step identifier -->\n" +
  "    <key xdef:mandatory=\"true\"/>\n" +
  "    <imageRef xdef:mandatory=\"true\"/>\n" +
  "    <createdAt xdef:mandatory=\"true\">!double</createdAt>\n" +
  "    <schemaFingerprint/>\n" +
  "\n" +
  "    <viewport xdef:name=\"BaselineViewportModel\">\n" +
  "        <width xdef:mandatory=\"true\">!int</width>\n" +
  "        <height xdef:mandatory=\"true\">!int</height>\n" +
  "    </viewport>\n" +
  "\n" +
  "    <!-- schema-aware ignore regions（xui:visual-ignore），列表条目即 region 节点 -->\n" +
  "    <ignoreRegions xdef:body-type=\"list\" xdef:bean-child-name=\"ignoreRegion\">\n" +
  "        <ignoreRegion xdef:name=\"BaselineIgnoreRegionModel\">\n" +
  "            <reason xdef:mandatory=\"true\"/>\n" +
  "            <cid/>\n" +
  "            <rect xdef:name=\"BaselineRectModel\">\n" +
  "                <x xdef:mandatory=\"true\">!double</x>\n" +
  "                <y xdef:mandatory=\"true\">!double</y>\n" +
  "                <width xdef:mandatory=\"true\">!double</width>\n" +
  "                <height xdef:mandatory=\"true\">!double</height>\n" +
  "            </rect>\n" +
  "        </ignoreRegion>\n" +
  "    </ignoreRegions>\n" +
  "</baseline>\n" +
  ""

///|
///文本常量 xdef_text_26
let xdef_text_26 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<example xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "         x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "         x:extends=\"super\"\n" +
  "/>\n" +
  ""

///|
///文本常量 xdef_text_27
let xdef_text_27 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!-- [Example for Unit test]\n" +
  "> This is root node\n" +
  "-->\n" +
  "<example xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "         xmlns:c=\"c\" xmlns:xpl=\"xpl\"\n" +
  "         x:schema=\"/nop/schema/xdef.xdef\" x:dump=\"true\"\n" +
  "         xdef:bean-package=\"io.nop.xlang.xdef.domain\" xdef:name=\"XJsonDomainHandler\"\n" +
  "         xdef:check-ns=\"xui\"\n" +
  ">\n" +
  "    <xdef:post-parse>\n" +
  "        <c:script xpl:dump=\"true\"/>\n" +
  "    </xdef:post-parse>\n" +
  "\n" +
  "    <!-- [Common Node Definition]\n" +
  "    @name [Node Name] This is node name\n" +
  "    -->\n" +
  "    <xdef:define name=\"!string\" xdef:name=\"Common\" x:prototype-override=\"merge\">string</xdef:define>\n" +
  "\n" +
  "    <!-- [Child Node]\n" +
  "    > This is child node\n" +
  "\n" +
  "    @name [Child Name] This is child name\n" +
  "    @type [Child Type] This is child type\n" +
  "    @xdef:unknown-attr This a unknown attribute\n" +
  "    -->\n" +
  "    <child name=\"string\" type=\"dict:test/doc/child-type=node\" xdef:unknown-attr=\"any\"/>\n" +
  "\n" +
  "    <refs xdef:value=\"v-path-list\"/>\n" +
  "\n" +
  "    <var com=\"!var-name=@attr:name,type\" name=\"#!var-name\" type=\"!string\"/>\n" +
  "\n" +
  "    <tag-no-child/>\n" +
  "    <tag-allow-child>xml</tag-allow-child>\n" +
  "\n" +
  "    <xjson>xjson</xjson>\n" +
  "\n" +
  "    <!-- Any child node\n" +
  "\n" +
  "    @xdef:unknown-attr Any attribute\n" +
  "    -->\n" +
  "    <xdef:unknown-tag xdef:unknown-attr=\"any\"/>\n" +
  "</example>\n" +
  ""

///|
///文本常量 xdef_text_28
let xdef_text_28 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<example xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "         x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "         x:extends=\"/test/lang/lang.xdef\"\n" +
  ">\n" +
  "    <child name=\"string\" type=\"dict:test/doc/child-type=node\" xdef:unknown-attr=\"any\"/>\n" +
  "\n" +
  "    <refs>v-path-list</refs>\n" +
  "\n" +
  "    <xjson xdef:any=\"any\" x:any=\"any\">xjson</xjson>\n" +
  "\n" +
  "    <xdef:undefined type=\"string\"/>\n" +
  "    <x:undefined type=\"any\"/>\n" +
  "</example>\n" +
  ""

///|
///文本常量 xdef_text_29
let xdef_text_29 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<example xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "         x:schema=\"/nop/schema/xdef.xdef\" x:dump=\"true\"\n" +
  "         xdef:check-ns=\"xui\"\n" +
  ">\n" +
  "    <child name=\"string\" type=\"dict:test/doc/child-type=node\" xdef:unknown-attr=\"any\"/>\n" +
  "\n" +
  "    <refs>v-path-list</refs>\n" +
  "\n" +
  "    <xjson>xjson</xjson>\n" +
  "\n" +
  "    <union xdef:body-type=\"union\" xdef:bean-sub-type-prop=\"type\">\n" +
  "        <u1 xdef:bean-tag-prop=\"type\"/>\n" +
  "        <u2 xdef:bean-tag-prop=\"type\"/>\n" +
  "    </union>\n" +
  "    <list xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:bean-sub-type-prop=\"type\">\n" +
  "        <l1 name=\"string\" xdef:allow-multiple=\"false\" xdef:bean-tag-prop=\"type\"/>\n" +
  "        <l2 name=\"string\" xdef:bean-tag-prop=\"type\"/>\n" +
  "    </list>\n" +
  "</example>\n" +
  ""

///|
///文本常量 xdef_text_30
let xdef_text_30 : String = "<filter xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "        x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "        xdef:ref=\"FilterCondition\"\n" +
  ">\n" +
  "    <xdef:define xdef:name=\"FilterCondition\"/>\n" +
  "</filter>\n" +
  ""

///|
///文本常量 xdef_text_31
let xdef_text_31 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "Note: 由于 Nop 的元元模型 xdef.xdef 自身会存在一些非严格结构，因此，其在加载时禁用了校验（见 XDefinitionParser#doParseResource），\n" +
  "所以，在单元测试中不能直接对原始的 xdef.xdef 做功能测试（见 TestXLangDocumentationProvider），需要对其结构做一份复制，并去掉校验不通过的节点\n" +
  "-->\n" +
  "\n" +
  "<!--\n" +
  "xdef自身的元模型定义。通过此文件实现对xdef的自举定义，即使用xdef来定义xdef本身。\n" +
  "本文件定义了一般的xdef元模型定义文件中允许使用的xdef属性和标签的具体位置和格式。\n" +
  "\n" +
  "设计核心——同像约束（homoiconic）：\n" +
  "1. 元模型文件的结构与它要约束的最终XML实例文件的结构基本一致，即“模板即是约束”。\n" +
  "2. 区别仅在于：实例文件中的具体标签名、属性值被替换为类型声明（如string、int、var-name），\n" +
  "   并通过xdef命名空间的属性（xdef:value、xdef:mandatory等）附加约束规则。\n" +
  "\n" +
  "@xmlns:xdef-meta 在本文件中，将内置的xdef名字空间重命名为xdef-meta，所以xdef:xxx不再表达xdef语言的语法。利用这种方式，我们可以用xdef元语言\n" +
  "     来定义xdef语言自身。\n" +
  "@xmlns:xdef 在本文件中，xdef不再代表xdef元模型定义的名字空间，而是普通的业务领域名字空间。xdef名字空间被重命名为xdef-meta\n" +
  "@xdef:default-extends 规定缺省的extends模型文件。如果非空，则由此xdef文件描述的模型文件中，总是会缺省继承default-extends所指定的模型文件，\n" +
  "  通过此机制可以引入全局模型假定，简化模型配置。特别是结合x:post-extends机制可以实现自定义的可视化设计器。\n" +
  "@xdef:check-ns  指定一组必须要校验的名字空间。这些名字空间中定义的属性和子节点必须在xdef文件中明确声明，\n" +
  "   xdef:unknown-attr和xdef:unknown-tag不会匹配这些名字空间。\n" +
  "@xdef:prop-ns 对于没有名字空间的属性和标签名，它们会经过camelCase变换作为java对象的属性名。对于具有名字空间的属性名，则\n" +
  "  缺省情况下是作为扩展属性存在，并不会生成对应的java属性。\n" +
  "  如果名字空间在prop-ns范围之内，则会把字符:替换为-之后，再经过camelCase变换作为java对象的属性名。\n" +
  "@xdef:transform 完成x:extends合并操作之后，如果配置了xdef:transform则按照xdef:transform指定的规则变换到新的schema格式下。\n" +
  "@xdef:base 本文件所对应的基础约束，用于识别当前xdef文件是否从某个基础元模型衍生得到\n" +
  "@xdef:model-name-prop 将模型的名称保存到解析后的模型对象上，成为某个属性。因为模型名称有可能体现在它的资源路径中，并不直接在模型中指定\n" +
  "@xdef:transformer-class 加载得到XNode节点之后调用这个类进行格式转换，可以转换得到标准格式，或者执行版本迁移等\n" +
  "-->\n" +
  "<xdef-meta:unknown-tag x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                       xmlns:xdef-meta=\"/nop/schema/xdef.xdef\" xdef-meta:check-ns=\"xdef\"\n" +
  "                       xdef-meta:parse-keep-comment=\"true\"\n" +
  "                       xdef-meta:bean-package=\"io.nop.xlang.xdef.impl\" xdef-meta:name=\"XDefinition\"\n" +
  "                       xdef-meta:ref=\"XDefNode\" xdef-meta:prop-ns=\"xdef\"\n" +
  "\n" +
  "                       xdef:version=\"string\" xdef:default-extends=\"v-path\"\n" +
  "                       xdef:transform=\"v-path\" xdef:transformer-class=\"class-name-set\"\n" +
  "                       xdef:parse-for-html=\"boolean\" xdef:parse-keep-comment=\"boolean\"\n" +
  "                       xdef:bean-package=\"package-name\"\n" +
  "                       xdef:parser-class=\"class-name\"\n" +
  "                       xdef:check-ns=\"word-set\" xdef:prop-ns=\"word-set\" xdef:allow-unknown-std-domain=\"boolean\"\n" +
  "                       xdef:base=\"v-path\" xdef:model-name-prop=\"string\" xdef:model-version-prop=\"string\"\n" +
  "                       xmlns:xdef=\"xdef\">\n" +
  "    <!--\n" +
  "    @xdef:name 将本节点注册为xdef片段，其他节点可以通过xdef:ref来引用该片段。一般对应于Java类名，会根据它和根节点上的xdef:bean-package设置\n" +
  "       自动生成xdef:bean-class属性。\n" +
  "    @xdef:body-type 定义节点的结构类型。set表示子节点需要具有唯一标签名或者唯一key，而list表示可以出现重复的子节点\n" +
  "    @xdef:value 定义节点body的数据类型。在xdef文件中，只有叶子节点可以声明xdef:value\n" +
  "    @xdef:unique-attr 表示本节点允许多个实例，通过指定的属性来进行区分。所有具有指定节点名的子节点解析成一个KeyedList类型的java属性。\n" +
  "    @xdef:key-attr 当body-type=list且key-attr不为空时，则子节点解析后对应KeyedList类型。\n" +
  "    @xdef:allow-multiple 是否允许多个实例。声明了unique-attr，或者父节点声明了key-attr的情况下，\n" +
  "           本节点的allow-multiple缺省为true\n" +
  "    @xdef:unknown-attr 允许本节点具有未明确定义的属性。所有未定义的属性的类型都满足这里的设置。\n" +
  "    @xdef:ref 引用本文件中定义的xdef片段或者外部xdef定义。 引用相当于是继承已有定义。如果再增加属性或者子节点则表示在已有定义基础上扩展。\n" +
  "    @xdef:internal 内部属性，一般保留为系统内部使用，不作为api对外开放\n" +
  "    @xdef:deprecated 已废弃，不应再使用\n" +
  "    @xdef:mandatory 是否是必须存在的子节点\n" +
  "    -->\n" +
  "    <xdef-meta:define xdef-meta:name=\"XDefNode\"\n" +
  "                      xdef-meta:bean-tag-prop=\"tagName\" xdef-meta:unknown-attr=\"!xdef-attr\"\n" +
  "                      xdef-meta:bean-comment-prop=\"comment\"\n" +
  "                      xdef-meta:bean-unknown-attrs-prop=\"attributes\" xdef-meta:bean-unknown-children-prop=\"children\"\n" +
  "                      xdef-meta:value=\"def-type\"\n" +
  "                      xdef:id=\"~string\" xdef:name=\"var-name\" xdef:ref=\"xdef-ref\"\n" +
  "                      xdef:value=\"def-type\" xdef:body-type=\"enum:io.nop.xlang.xdef.XDefBodyType\"\n" +
  "                      xdef:unique-attr=\"xml-name\" xdef:key-attr=\"xml-name\" xdef:order-attr=\"xml-name\"\n" +
  "                      xdef:mandatory=\"boolean\" xdef:ref-resolved=\"~boolean\"\n" +
  "                      xdef:allow-multiple=\"boolean\" xdef:support-extends=\"boolean\"\n" +
  "                      xdef:default-override=\"enum:io.nop.xlang.xdef.XDefOverride\"\n" +
  "                      xdef:internal=\"boolean\" xdef:deprecated=\"boolean\"\n" +
  "                      xdef:unknown-attr=\"def-type\"\n" +
  "                      xdef:bean-class=\"class-name\" xdef:bean-body-type=\"generic-type\"\n" +
  "                      xdef:bean-ref-prop=\"prop-name\" xdef:bean-sub-type-prop=\"prop-name\"\n" +
  "                      xdef:bean-unknown-attrs-prop=\"prop-name\" xdef:bean-unknown-children-prop=\"prop-name\"\n" +
  "                      xdef:bean-body-prop=\"prop-name\" xdef:bean-value-prop=\"prop-name\" xdef:bean-child-name=\"var-name\"\n" +
  "                      xdef:bean-comment-prop=\"prop-name\"\n" +
  "                      xdef:bean-tag-prop=\"prop-name\" xdef:bean-prop=\"prop-name\"\n" +
  "                      xdef:bean-extends-type=\"generic-type\" xdef:bean-implements-types=\"generic-type-list\"\n" +
  "    >\n" +
  "        <!--\n" +
  "        这里的xdef-meta:unknown-tag表示节点下允许任意名称的子节点。因为xdef名字空间已经设置为check-ns，所以这里的xdef-meta:unknown-tag\n" +
  "        不会匹配xdef:unknown-tag节点。\n" +
  "        -->\n" +
  "        <xdef-meta:unknown-tag xdef-meta:ref=\"XDefNode\"/>\n" +
  "\n" +
  "        <!--\n" +
  "       这里的xdef:unknown-tag表示在xdef文件的节点中可以存在xdef:unknown-tag定义。因为xdef名字空间设置为check-ns，因此上面的\n" +
  "       xdef-meta:unknown-tag是无法匹配xdef名字空间的，xdef名字空间中的所有属性和节点都必须明确声明。\n" +
  "        -->\n" +
  "        <xdef:unknown-tag xdef-meta:ref=\"XDefNode\"/>\n" +
  "\n" +
  "        <!-- 转换为objMeta时prop节点上的附加属性 -->\n" +
  "        <xdef:prop name=\"!xml-name\" tagSet=\"csv-set\" xdef-meta:unknown-attr=\"string\" xdef-meta:unique-attr=\"name\"\n" +
  "                   xdef-meta:name=\"XDefProp\"/>\n" +
  "\n" +
  "        <xdef:meta xdef-meta:value=\"xml\"/>\n" +
  "\n" +
  "    </xdef-meta:define>\n" +
  "\n" +
  "\n" +
  "    <!--\n" +
  "   定义xdef片段，可以通过xdef:ref来引用\n" +
  "    -->\n" +
  "    <xdef:define xdef:name=\"!var-name\" xdef-meta:ref=\"XDefNode\" xdef-meta:unique-attr=\"xdef:name\"\n" +
  "                 xdef-meta:bean-child-name=\"xdefDefine\"/>\n" +
  "\n" +
  "    <xdef:pre-parse xdef-meta:value=\"xpl\"/>\n" +
  "\n" +
  "    <xdef:post-parse xdef-meta:value=\"xpl\"/>\n" +
  "\n" +
  "</xdef-meta:unknown-tag>\n" +
  ""

///|
///文本常量 xdef_text_32
let xdef_text_32 : String = "<api xmlns:x=\"/nop/schema/xdsl.xdef\" x:schema=\"/nop/schema/xdef.xdef\" x:extends=\"super\">\n" +
  "\n" +
  "   <messages>\n" +
  "       <message packageName=\"string\" />\n" +
  "   </messages>\n" +
  "</api>"

///|
///文本常量 xdef_text_33
let xdef_text_33 : String = "<meta x:schema=\"/nop/schema/xdef.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      xdef:bean-package=\"io.nop.xlang.xmeta.impl\" x:extends=\"/nop/schema/xmeta.xdef\" xdef:base=\"/nop/schema/xmeta.xdef\"\n" +
  "      xdef:name=\"ObjMetaImpl\">\n" +
  "    <grids xdef:key-attr=\"id\" xdef:body-type=\"list\">\n" +
  "        <grid id=\"!xml-name\" xdef:ref=\"/nop/schema/xui/grid.xdef\"/>\n" +
  "    </grids>\n" +
  "\n" +
  "    <forms xdef:key-attr=\"id\" xdef:body-type=\"list\">\n" +
  "        <form id=\"!xml-name\" xdef:ref=\"/nop/schema/xui/form.xdef\" />\n" +
  "    </forms>\n" +
  "</meta>"

///|
///文本常量 xdef_text_34
let xdef_text_34 : String = "<orm x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "     xdef:bean-package=\"\"\n" +
  "     x:extends=\"super\">\n" +
  "</orm>"

///|
///文本常量 xdef_text_35
let xdef_text_35 : String = "<orm x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "     xdef:bean-package=\"\"\n" +
  "     x:extends=\"super\">\n" +
  "</orm>"

///|
///文本常量 xdef_text_36
let xdef_text_36 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "用于描述用户对页面以及页面上的操作的权限范围。页面和按钮被统一抽象为Resource概念。用户具有角色，角色可以访问指定资源，\n" +
  "具体的资源通过action与系统内部的程序逻辑关联起来。\n" +
  "-->\n" +
  "<auth xdef:bean-package=\"io.nop.auth.core.model\" xdef:name=\"ActionAuthModel\" x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <site id=\"!string\" xdef:ref=\"site.xdef\" xdef:unique-attr=\"id\"/>\n" +
  "\n" +
  "    <role xdef:name=\"AuthRoleModel\" name=\"!string\" xdef:unique-attr=\"name\"\n" +
  "          displayName=\"!string\" primary=\"!boolean=false\">\n" +
  "        <description>string</description>\n" +
  "    </role>\n" +
  "\n" +
  "</auth>"

///|
///文本常量 xdef_text_37
let xdef_text_37 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "Agent Plan Metamodel Definition\n" +
  "\n" +
  "定义AI Agent执行计划的元模型，包含以下特性：\n" +
  "- 阶段驱动（Phase-based）：高层任务分类\n" +
  "- 任务驱动（Task-based）：支持任务递归和并行执行\n" +
  "- 状态跟踪：记录决策、错误、关键问题\n" +
  "\n" +
  "-->\n" +
  "<plan x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xdef:name=\"AgentPlan\" xdef:bean-package=\"io.nop.ai.agent.plan.model\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      title=\"string\" currentPhase=\"string\" currentTaskNo=\"string\"\n" +
  "      createdAt=\"datetime\" updatedAt=\"datetime\" reviewedAt=\"date\"\n" +
  "      status=\"enum:io.nop.ai.agent.model.AgentExecStatus\">\n" +
  "\n" +
  "    <purpose>string</purpose>\n" +
  "\n" +
  "    <goal>string</goal>\n" +
  "\n" +
  "    <currentBaseline>string</currentBaseline>\n" +
  "\n" +
  "    <sources xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <source id=\"!string\" path=\"string\" xdef:name=\"AgentPlanSourceRef\">string</source>\n" +
  "    </sources>\n" +
  "\n" +
  "    <relatedPlans xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <relatedPlan id=\"!string\" path=\"string\" xdef:name=\"AgentPlanRelatedRef\">string</relatedPlan>\n" +
  "    </relatedPlans>\n" +
  "\n" +
  "    <successCriteria xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <criterion id=\"!string\" xdef:name=\"AgentPlanSuccessCriterion\">string</criterion>\n" +
  "    </successCriteria>\n" +
  "\n" +
  "    <nonGoals xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <nonGoal id=\"!string\" xdef:name=\"AgentPlanNonGoalItem\">string</nonGoal>\n" +
  "    </nonGoals>\n" +
  "\n" +
  "    <scope xdef:name=\"AgentPlanScope\">\n" +
  "        <inScope xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "            <inItem id=\"!string\" xdef:name=\"AgentPlanScopeItem\">string</inItem>\n" +
  "        </inScope>\n" +
  "\n" +
  "        <outOfScope xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "            <outItem id=\"!string\" xdef:ref=\"AgentPlanScopeItem\"/>\n" +
  "        </outOfScope>\n" +
  "    </scope>\n" +
  "\n" +
  "    <!-- 读取过的有用文件 -->\n" +
  "    <readFiles xdef:body-type=\"list\">\n" +
  "        <readFile path=\"!full-path\" purpose=\"string\" readAt=\"datetime\" xdef:name=\"AgentPlanReadFileRecord\"/>\n" +
  "    </readFiles>\n" +
  "\n" +
  "    <!-- 编写的文件 -->\n" +
  "    <writtenFiles xdef:body-type=\"list\">\n" +
  "        <writtenFile path=\"!full-path\" summary=\"string\" lastModified=\"datetime\" xdef:name=\"AgentPlanWriteFileRecord\"/>\n" +
  "    </writtenFiles>\n" +
  "\n" +
  "    <!-- 任务阶段列表：用于高层任务分类 -->\n" +
  "    <phases xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "\n" +
  "        <!-- 每个阶段包含多个任务，任务支持递归子任务 -->\n" +
  "        <phase xdef:name=\"AgentPlanPhase\" name=\"!string\"\n" +
  "               kind=\"string\"\n" +
  "               status=\"enum:io.nop.ai.agent.model.AgentExecStatus\"\n" +
  "               startedAt=\"datetime\" completedAt=\"datetime\">\n" +
  "            <!-- 阶段描述（大文本） -->\n" +
  "            <description>string</description>\n" +
  "\n" +
  "            <targets xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "                <target id=\"!string\" path=\"string\" xdef:name=\"AgentPlanTarget\">string</target>\n" +
  "            </targets>\n" +
  "\n" +
  "            <exitCriteria xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "                <criterion id=\"!string\" completed=\"boolean\" required=\"boolean\" blocking=\"boolean\"\n" +
  "                           xdef:name=\"AgentPlanCriterion\">string</criterion>\n" +
  "            </exitCriteria>\n" +
  "\n" +
  "            <!-- 阶段验收门控（design §14.1）：不满足时按 on-fail 动作处理 -->\n" +
  "            <gate on-fail=\"enum:io.nop.ai.agent.plan.model.GateOnFail\" max-retries=\"int\"\n" +
  "                  require-explicit-verdict=\"boolean\" verdict=\"boolean\"\n" +
  "                  xdef:name=\"AgentPlanGate\">\n" +
  "                <criteria xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "                    <criterion id=\"!string\" completed=\"boolean\" required=\"boolean\" blocking=\"boolean\"\n" +
  "                               xdef:ref=\"AgentPlanCriterion\">string</criterion>\n" +
  "                </criteria>\n" +
  "            </gate>\n" +
  "\n" +
  "            <!-- 阶段任务列表：支持递归子任务 -->\n" +
  "            <tasks xdef:body-type=\"list\" xdef:key-attr=\"taskNo\">\n" +
  "                <!--\n" +
  "                @dependsOn 指定依赖的任务编号，使用逗号分隔\n" +
  "                -->\n" +
  "                <task taskNo=\"!string\" title=\"!string\" dependsOn=\"csv-set\"\n" +
  "                      triggerRule=\"enum:io.nop.ai.agent.plan.model.TriggerRule\"\n" +
  "                      status=\"enum:io.nop.ai.agent.model.AgentExecStatus\"\n" +
  "                      startedAt=\"datetime\" completedAt=\"datetime\"\n" +
  "                      xdef:name=\"AgentPlanTaskModel\">\n" +
  "\n" +
  "                    <!-- 任务指令（大文本） -->\n" +
  "                    <instructions>!string</instructions>\n" +
  "\n" +
  "                    <!-- 任务结果消息（大文本） -->\n" +
  "                    <resultMessage>string</resultMessage>\n" +
  "\n" +
  "                    <checks xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "                        <check id=\"!string\" completed=\"boolean\" required=\"boolean\" blocking=\"boolean\"\n" +
  "                               xdef:ref=\"AgentPlanCriterion\"/>\n" +
  "                    </checks>\n" +
  "\n" +
  "                    <!-- 递归子任务列表：支持任务分解 -->\n" +
  "                    <subTasks xdef:body-type=\"list\" xdef:key-attr=\"taskNo\">\n" +
  "                        <task xdef:ref=\"AgentPlanTaskModel\" taskNo=\"!string\"/>\n" +
  "                    </subTasks>\n" +
  "                </task>\n" +
  "            </tasks>\n" +
  "        </phase>\n" +
  "    </phases>\n" +
  "\n" +
  "    <!-- ========== 错误记录 ========== -->\n" +
  "\n" +
  "    <!-- 任务执行过程中遇到的阻断性或值得追踪的错误记录 -->\n" +
  "    <errors xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <error id=\"!string\" encounteredAt=\"datetime\" attemptNumber=\"int\" resolvedAt=\"datetime\" relatedTaskNo=\"string\"\n" +
  "               blocking=\"boolean\"\n" +
  "               xdef:name=\"AgentPlanError\">\n" +
  "            <errorText>string</errorText>\n" +
  "            <resolution>string</resolution>\n" +
  "        </error>\n" +
  "    </errors>\n" +
  "\n" +
  "    <validationChecklist xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <check id=\"!string\" completed=\"boolean\" required=\"boolean\" blocking=\"boolean\"\n" +
  "               xdef:ref=\"AgentPlanCriterion\"/>\n" +
  "    </validationChecklist>\n" +
  "\n" +
  "    <closure reviewedBy=\"string\" reviewedAt=\"datetime\" completedAt=\"datetime\"\n" +
  "             xdef:name=\"AgentPlanClosure\">\n" +
  "        <statusNote>string</statusNote>\n" +
  "        <auditEvidence>string</auditEvidence>\n" +
  "        <followUps xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "            <followUp id=\"!string\" xdef:name=\"AgentPlanFollowUp\">string</followUp>\n" +
  "        </followUps>\n" +
  "    </closure>\n" +
  "</plan>\n" +
  ""

///|
///文本常量 xdef_text_38
let xdef_text_38 : String = "<!--\n" +
  "@name agent的唯一名称\n" +
  "-->\n" +
  "<agent x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xdef:name=\"AgentModel\" xdef:bean-package=\"io.nop.ai.agent.model\"\n" +
  "       xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       name=\"!string\" tagSet=\"csv-set\"\n" +
  "       workDir=\"string\"\n" +
  "       mode=\"enum:react,plan,single-turn|react\">\n" +
  "\n" +
  "    <description>!string</description>\n" +
  "\n" +
  "    <!-- 元数据 -->\n" +
  "    <meta>xjson-map</meta>\n" +
  "\n" +
  "    <!-- 可选的AI大模型访问参数 -->\n" +
  "    <chatOptions xdef:ref=\"chat-options.xdef\"/>\n" +
  "\n" +
  "    <tools>csv-set</tools>\n" +
  "\n" +
  "    <!-- Plan 296 (WS2): tag-based tool visibility. activeTags selects tools by\n" +
  "         tag intersection (empty = no tag restriction); denyTags removes tools\n" +
  "         containing any of these tags; denyTools removes tools by name. -->\n" +
  "    <activeTags>csv-set</activeTags>\n" +
  "    <denyTags>csv-set</denyTags>\n" +
  "    <denyTools>csv-set</denyTools>\n" +
  "\n" +
  "    <availableSkills>csv-set</availableSkills>\n" +
  "\n" +
  "    <requiredSkills>csv-set</requiredSkills>\n" +
  "\n" +
  "    <permissions xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <permission id=\"!string\" resource=\"!string\" action=\"!string\" xdef:name=\"AgentPermissionModel\"/>\n" +
  "    </permissions>\n" +
  "\n" +
  "    <constraints xdef:name=\"AgentConstraintsModel\"\n" +
  "                 maxIterations=\"int\" toolTimeoutSeconds=\"int\" maxParallelTools=\"int\"\n" +
  "                 tokenCompactionThreshold=\"double-percent\"/>\n" +
  "\n" +
  "    <!-- per-agent glob path-rules: ordered allow/deny patterns, first-match-wins -->\n" +
  "    <path-rules xdef:body-type=\"list\">\n" +
  "        <rule xdef:name=\"PathRuleModel\" pattern=\"!string\" access=\"string\"/>\n" +
  "    </path-rules>\n" +
  "\n" +
  "    <!-- 系统提示词，指导agent的行为模式 -->\n" +
  "    <prompt>prompt-syntax</prompt>\n" +
  "\n" +
  "    <hooks xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <on xdef:name=\"AgentHookModel\" id=\"!string\"\n" +
  "            event=\"!event-pattern-string\">xpl-fn:(event, agentRt)=>void\n" +
  "        </on>\n" +
  "    </hooks>\n" +
  "\n" +
  "    <!-- Plan 296 (WS1): onion-style middleware declarations. Each middleware\n" +
  "          wraps the lifecycle point's core (which runs all registered hooks).\n" +
  "          impl = fully-qualified IAgentMiddleware implementation class name;\n" +
  "          point = lifecycle point name (e.g. pre_call, pre_reasoning, ...).\n" +
  "          Uses impl instead of class to avoid the Java reserved-word conflict\n" +
  "          in generated getter (getClass).\n" +
  "\n" +
  "          W3-1 (dual-layer middleware): scope selects the layer.\n" +
  "          - scope=\"session\" (default): per-request session-level middleware,\n" +
  "            point resolves to an AgentLifecyclePoint (pre_call, ...). Plan-296\n" +
  "            behaviour, unchanged.\n" +
  "          - scope=\"execution\": per-attempt execution-level middleware,\n" +
  "            point resolves to an ExecutionPoint (pre_llm_attempt,\n" +
  "            post_llm_attempt, pre_tool_attempt, post_tool_attempt). Fires\n" +
  "            inside the LLM retry loop and the tool dispatch loop, re-evaluated\n" +
  "            on every retry. -->\n" +
  "    <middlewares xdef:body-type=\"list\">\n" +
  "        <middleware xdef:name=\"AgentMiddlewareModel\" impl=\"!class-name\"\n" +
  "                    point=\"!string\" scope=\"enum:session,execution|session\"/>\n" +
  "    </middlewares>\n" +
  "\n" +
  "    <!-- W3-2 (declarative filter chain): ordered filter ID lists that\n" +
  "         resolve to IAgentMiddleware at assembly time (ResolvedFilterChain\n" +
  "         pattern). input-filters = request-side guardrails (default PRE_CALL,\n" +
  "         fires once per request — single-trigger semantics, avoids the\n" +
  "         N+M+K multi-trigger of PRE_REASONING/PRE_ACTING). output-filters =\n" +
  "         response-side guardrails (default POST_CALL). Optional points\n" +
  "         attribute overrides the default lifecycle mapping (D2).\n" +
  "         filter-definitions provides the agent-internal id->impl mapping\n" +
  "         (D1 option B — self-contained, no IoC container injection). -->\n" +
  "    <filter-chain xdef:name=\"AgentFilterChainModel\">\n" +
  "        <filter-definitions xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "            <filter-def xdef:name=\"FilterDefModel\" id=\"!string\" impl=\"!class-name\"/>\n" +
  "        </filter-definitions>\n" +
  "        <input-filters xdef:body-type=\"list\">\n" +
  "            <filter xdef:name=\"FilterRefModel\" ref=\"!string\" points=\"csv-set\"/>\n" +
  "        </input-filters>\n" +
  "        <output-filters xdef:body-type=\"list\">\n" +
  "            <filter xdef:ref=\"FilterRefModel\"/>\n" +
  "        </output-filters>\n" +
  "    </filter-chain>\n" +
  "\n" +
  "    <!-- Plan 231: declarative team declaration. A lead agent declares its\n" +
  "         team structure here; the engine auto-binds the lead session at the\n" +
  "         three execution entry points (doExecute/resumeSession/restoreSession)\n" +
  "         when a functional ITeamManager is wired. Optional; absent => the\n" +
  "         agent does not lead a team. -->\n" +
  "    <team xdef:name=\"TeamModel\" teamName=\"!string\" description=\"string\"\n" +
  "          leadAgentName=\"!string\" maxParallelMembers=\"int\">\n" +
  "        <members xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "            <member xdef:name=\"TeamMemberModel\" name=\"!string\" agentModel=\"!string\"\n" +
  "                    role=\"enum:io.nop.ai.agent.team.MemberRole\"/>\n" +
  "        </members>\n" +
  "    </team>\n" +
  "\n" +
  "    <!-- Plan 231: declarative team-member reference. A member agent declares\n" +
  "         its team membership here; the engine auto-binds the member session\n" +
  "         when a functional ITeamManager is wired. Optional; absent => the\n" +
  "         agent does not join a team. -->\n" +
  "    <team-member xdef:name=\"TeamMemberRefModel\" teamName=\"!string\" memberName=\"!string\"/>\n" +
  "\n" +
  "    <!-- W6-1 (recipe composition): ordered references to shareable behavior\n" +
  "         recipes (*.recipe.xml). At assembly time (loadAgentModel) the\n" +
  "         referenced recipes are merged into this AgentModel in declared order\n" +
  "         (recipe = base layer, agent's own config = override layer). Each\n" +
  "         <recipe> carries 0..n <param> children that render {{paramName}}\n" +
  "         placeholders in the recipe's prompt-template (source-string layer).\n" +
  "         Optional; absent => no recipe merge (zero regression fast-path). -->\n" +
  "    <recipes xdef:body-type=\"list\">\n" +
  "        <recipe xdef:name=\"AgentRecipeRefModel\" ref=\"!string\">\n" +
  "            <params xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <param xdef:name=\"RecipeParamModel\" name=\"!string\" value=\"!string\"/>\n" +
  "            </params>\n" +
  "        </recipe>\n" +
  "    </recipes>\n" +
  "\n" +
  "</agent>"

///|
///文本常量 xdef_text_39
let xdef_text_39 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "[Cost-aware 定价配置面（plan 2682 Phase 1，设计 D1/D3/D10，\n" +
  "ai-dev/design/nop-ai-gateway/04-cost-aware-pricing-and-selection-design.md）]\n" +
  "\n" +
  "默认配置文件路径：/nop/ai/pricing/_default.pricing.xml（opt-in：无文件 = 无定价视图 = 零回归直通）。\n" +
  "通过 llm.register-model.xml 的 xdsl-loader fileType=\"pricing.xml\" 注册，可经\n" +
  "ResourceComponentManager.loadComponentModel 加载，并随平台模型缓存 check-changed\n" +
  "机制自动热更新（与 model-class.xml 同机制，无独立刷新通道）。\n" +
  "\n" +
  "定价层级：provider 级缺省价 + (provider, model) 覆盖价（与 llm.xdef 账号层级语义同构）。\n" +
  "缺表直通语义（D1）：配置中未命中的 (provider, model) = 该候选无成本视图，\n" +
  "不参与成本排序，行为等同现状，不 fail——计价缺失不构成不可用。\n" +
  "\n" +
  "时段 slot 节点定义复用同目录 pricing-slot.xdef（xdef:ref，同 xdef 内不允许重复 xdef:name）。\n" +
  "时段 slot 语义（D3）：有序 list，请求时点命中决定成本倍率；区间含 begin 不含 end；\n" +
  "days 缺省 = 全周；无命中 slot = multiplier 1.0。时区由调用方按\n" +
  "nop.ai.gateway.cost.timezone 配置键折算后传入（D10）。\n" +
  "\n" +
  "字段语义：\n" +
  "@name / @provider / @model   定价键；provider 必填，model 覆盖 provider 缺省\n" +
  "@inputPrice / @outputPrice   每千 token（或 priceUnit 指定计价单位）输入/输出单价，必填\n" +
  "@priceUnit                   可选计价单位名（缺省由消费方约定，本 xdef 只承载字符串）\n" +
  "@begin / @end                HH:mm 时段区间（含 begin 不含 end），必填\n" +
  "@days                        可选 csv 星期（如 Mon,Tue），缺省全周\n" +
  "@multiplier                  该时段成本倍率（double，缺省 1.0）。xdef 只做结构校验，\n" +
  "                             不做数值范围约束；负值等语义校验由 Phase 2 解析 helper\n" +
  "                             加载时 fail-fast 统一兜底\n" +
  "-->\n" +
  "<aiPricing x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "           xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "           xdef:name=\"AiPricingConfig\" xdef:bean-package=\"io.nop.ai.core.model\"\n" +
  ">\n" +
  "\n" +
  "    <!--\n" +
  "    [provider 级缺省价]\n" +
  "\n" +
  "    @provider 名引用 llm.xdef 的 provider 声明；未配置 model 级覆盖时整 provider 生效\n" +
  "    -->\n" +
  "    <providers xdef:body-type=\"list\">\n" +
  "        <provider name=\"!string\" xdef:name=\"AiPricingProviderModel\"\n" +
  "                  inputPrice=\"!double\" outputPrice=\"!double\"\n" +
  "                  priceUnit=\"string\"\n" +
  "        >\n" +
  "\n" +
  "            <!--\n" +
  "            [时段倍率表（有序）]\n" +
  "\n" +
  "            @begin/@end  HH:mm 区间（含 begin 不含 end）\n" +
  "            @days        可选 csv 星期，缺省全周\n" +
  "            @multiplier  时段成本倍率\n" +
  "            -->\n" +
  "            <slots xdef:body-type=\"list\">\n" +
  "                <slot xdef:ref=\"pricing-slot.xdef\"/>\n" +
  "            </slots>\n" +
  "\n" +
  "        </provider>\n" +
  "    </providers>\n" +
  "\n" +
  "    <!--\n" +
  "    [(provider, model) 级覆盖价，字段与 provider 级同构，覆盖优先]\n" +
  "    -->\n" +
  "    <models xdef:body-type=\"list\">\n" +
  "        <model provider=\"!string\" model=\"!string\" xdef:name=\"AiPricingModelModel\"\n" +
  "               inputPrice=\"!double\" outputPrice=\"!double\"\n" +
  "               priceUnit=\"string\"\n" +
  "        >\n" +
  "\n" +
  "            <slots xdef:body-type=\"list\">\n" +
  "                <slot xdef:ref=\"pricing-slot.xdef\"/>\n" +
  "            </slots>\n" +
  "\n" +
  "        </model>\n" +
  "    </models>\n" +
  "\n" +
  "</aiPricing>\n" +
  ""

///|
///文本常量 xdef_text_40
let xdef_text_40 : String = "<options xdef:name=\"ChatOptionsModel\" xdef:bean-package=\"io.nop.ai.core.model\"\n" +
  "         x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "         xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "         provider=\"string\" model=\"string\" seed=\"string\"\n" +
  "         temperature=\"float\"\n" +
  "         topP=\"float\" topK=\"int\"\n" +
  "         maxTokens=\"int\" contextLength=\"int\" stop=\"csv-list\"\n" +
  "/>"

///|
///文本常量 xdef_text_41
let xdef_text_41 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "[跨 provider 有序故障转移声明（plan 2026-08-01-1905-3，设计 §13.4 裁定 A）]\n" +
  "\n" +
  "单一全局有序 provider 优先级表（P1→P2→P3）。每条 provider 引用既有 {provider}.llm.xml 单 provider 配置文件。\n" +
  "failover 恒向优先级更低的方向游走（只取 primary 之后），故环不可能由声明构造——状态模型最简。\n" +
  "\n" +
  "opt-in：配置文件 _vfs/nop/ai/llm/_default.llm-failover.xml。缺省（无文件）= 无 provider 链 = 零回归 fail-loud\n" +
  "（账号链耗尽仍按今日行为 fail-loud，设计 §6.9）。\n" +
  "\n" +
  "@provider  provider 名称（引用 {provider}.llm.xml，必填，x:extends 合并键）\n" +
  "@model     可选 model 覆盖；缺省用目标 provider 的 defaultModel（经 ChatServiceImpl.resolveModel）\n" +
  "@tier      可选 provider tier/cost 声明（声明层留位，非阻塞 follow-up，本计划不做主动成本优化）\n" +
  "-->\n" +
  "<llmFailover x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "             xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "             xdef:name=\"LlmFailoverConfig\" xdef:bean-package=\"io.nop.ai.core.model\"\n" +
  ">\n" +
  "\n" +
  "    <providers xdef:body-type=\"list\" xdef:key-attr=\"provider\">\n" +
  "        <provider provider=\"!string\" xdef:name=\"LlmFailoverProviderModel\"\n" +
  "                  model=\"string\"\n" +
  "                  tier=\"string\"\n" +
  "        />\n" +
  "    </providers>\n" +
  "\n" +
  "</llmFailover>\n" +
  ""

///|
///文本常量 xdef_text_42
let xdef_text_42 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "@rateLimit 为避免调用服务过于频繁，通过rateLimit指定每秒最多允许多少次请求。如果超过则会排队等待。\n" +
  "@concurrencyLimit provider 级账号并发上限缺省（in-flight 请求数，plan 2026-08-15-0604-3，设计 §3.4）。\n" +
  " 与 rateLimit（每秒 QPS，排队语义）不同：达到上限时请求发出前切换账号（跳过语义），两者并存不互斥。\n" +
  " 非 mandatory（缺失 = null = 不限制）。<accounts> 账号未配置 concurrencyLimit 时回退本值；\n" +
  " 显式配置 0/负数 = 显式不限制（不回退）。主账号（无 <account> 实例）限流值取本值。\n" +
  "@logMessage 如果设置为true，则会打印出所有请求和响应消息\n" +
  "-->\n" +
  "<llm x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "     xdef:name=\"LlmModel\" xdef:bean-package=\"io.nop.ai.core.model\"\n" +
  "     apiStyle=\"enum:io.nop.ai.core.model.ApiStyle\"\n" +
  "     defaultModel=\"string\" logMessage=\"!boolean=true\"\n" +
  "     rateLimit=\"double\" defaultRequestTimeout=\"long\"\n" +
  "     supportToolCalls=\"!boolean\" apiKeyHeader=\"string\"\n" +
  "     concurrencyLimit=\"int\"\n" +
  ">\n" +
  "\n" +
  "    <!--\n" +
  "    大模型服务所支持的模型列表。通过defaultModel来指定缺省使用的模型\n" +
  "    -->\n" +
  "    <supportModels>csv-set</supportModels>\n" +
  "\n" +
  "    <aliasMap>string-map</aliasMap>\n" +
  "\n" +
  "    <models xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <model name=\"!string\" xdef:name=\"LlmModelModel\" maxTokensLimit=\"int\" defaultMaxTokens=\"int\" contextLength=\"int\"\n" +
  "               enableThinkingPrompt=\"string\" disableThinkingPrompt=\"string\"\n" +
  "               thinkStartMarker=\"string\" thinkEndMarker=\"string\" supportToolCalls=\"boolean\"\n" +
  "               cacheBreakpoints=\"int\" cacheBreakpointTtl=\"string\" promptCacheKey=\"boolean\" cacheKeyHeader=\"string\"/>\n" +
  "    </models>\n" +
  "\n" +
  "    <!--\n" +
  "    [备用账号链（plan 2026-08-01-1505-1，设计 §3.6）]\n" +
  "    provider 级有序备用账号清单。每个账号 = apiKey（直配值，生产经 Nop config 变量替换/secret 注入）\n" +
  "    + 可选 baseUrl（per-account 覆盖）+ 可选额度元数据（quotaLimit/renewAt，仅声明/诊断用，不做主动熔断）。\n" +
  "\n" +
  "    链语义：<accounts> 是备用账号链（不含主账号）。主账号 = 现有单个 resolveApiKey(provider)\n" +
  "    （config 变量 nop.ai.llm.{provider}.api-key 或 secret 文件），与未配置 <accounts> 时完全一致（零回归）。\n" +
  "    首次调用用主账号；QUOTA_EXCEEDED/AUTH_INVALID 触发后从 accounts[0] 开始依次切换，链耗尽 fail-loud。\n" +
  "\n" +
  "    xdef:key-attr=\"id\"（与 <errorMappings> 同款）：id 用于 x:extends 合并时区分条目，合并后顺序保持。\n" +
  "\n" +
  "    @id          条目唯一标识（x:extends 合并键 + 诊断用）\n" +
  "    @apiKey      该账号的 API key 值（直配；留空则经 resolveApiKey 退回主账号模式）\n" +
  "    @baseUrl     可选 per-account baseUrl 覆盖（如不同账号对应不同代理/区域 endpoint）\n" +
  "    @quotaLimit  可选额度上限（诊断/声明用，不做主动熔断）\n" +
  "    @renewAt     可选额度续费时间（诊断/声明用）\n" +
  "    @concurrencyLimit 账号级并发上限覆盖（in-flight 请求数，plan 2026-08-15-0604-3，设计 §3.4）。\n" +
  "    未配置 = 回退 provider 级缺省（根元素 concurrencyLimit）；provider 级也未配置 = 不限制。\n" +
  "    显式配置 0/负数 = 显式不限制（不回退 provider 缺省）。\n" +
  "    -->\n" +
  "    <accounts xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <account id=\"!string\" xdef:name=\"LlmAccountModel\"\n" +
  "                 apiKey=\"string\"\n" +
  "                 baseUrl=\"string\"\n" +
  "                 quotaLimit=\"long\"\n" +
  "                 renewAt=\"string\"\n" +
  "                 concurrencyLimit=\"int\"\n" +
  "        />\n" +
  "    </accounts>\n" +
  "\n" +
  "    <!--\n" +
  "    服务的基础url，比如http://localhost:11342\n" +
  "    -->\n" +
  "    <baseUrl>string</baseUrl>\n" +
  "\n" +
  "    <!--\n" +
  "    聊天功能的服务端点，比如 /api/chat\n" +
  "    -->\n" +
  "    <chatUrl>string</chatUrl>\n" +
  "\n" +
  "    <!--\n" +
  "    单次生成服务断点，比如 /api/generate\n" +
  "    -->\n" +
  "    <generateUrl>string</generateUrl>\n" +
  "\n" +
  "    <embedUrl>string</embedUrl>\n" +
  "\n" +
  "    <request xdef:name=\"LlmRequestModel\"\n" +
  "             seedPath=\"prop-path\"\n" +
  "             topKPath=\"prop-path\"\n" +
  "             topPPath=\"prop-path\"\n" +
  "             temperaturePath=\"prop-path\"\n" +
  "             maxTokensPath=\"prop-path\"\n" +
  "             stopPath=\"prop-path\"\n" +
  "             contextLengthPath=\"prop-path\"\n" +
  "             thinkingPath=\"prop-path\"\n" +
  "\n" +
  "    />\n" +
  "\n" +
  "    <response xdef:name=\"LlmResponseModel\" xdef:mandatory=\"true\"\n" +
  "              rolePath=\"prop-path\"\n" +
  "              contentPath=\"!prop-path\"\n" +
  "              promptTokensPath=\"prop-path\"\n" +
  "              totalTokensPath=\"prop-path\"\n" +
  "              completionTokensPath=\"prop-path\"\n" +
  "              promptCacheHitTokensPath=\"prop-path\"\n" +
  "              promptCacheCreationTokensPath=\"prop-path\"\n" +
  "              reasoningContentPath=\"prop-path\"\n" +
  "              errorPath=\"prop-path\"\n" +
  "              statusPath=\"prop-path\"\n" +
  "              toolCallsPath=\"prop-path\"\n" +
  "    />\n" +
  "\n" +
  "    <buildHttpRequest>xpl-fn:(httpRequest,chatRequest,chatOptions)=>void</buildHttpRequest>\n" +
  "\n" +
  "    <parseHttpResponse>xpl-fn:(httpResponse,chatResponse, chatOptions)=>void</parseHttpResponse>\n" +
  "\n" +
  "    <!--\n" +
  "    [错误响应字段抽取]\n" +
  "    告诉底层从错误响应体抽取哪些字段用于错误分类（对应 <response> 抽成功体字段）。\n" +
  "    沿用 prop-path（支持点号嵌套，如 OpenAI \"error.type\"）。\n" +
  "    -->\n" +
  "    <errorResponse xdef:name=\"LlmErrorResponseModel\"\n" +
  "                   errorTypePath=\"prop-path\"\n" +
  "                   errorCodePath=\"prop-path\"\n" +
  "                   errorMessagePath=\"prop-path\"\n" +
  "                   retryAfterPath=\"prop-path\"\n" +
  "    />\n" +
  "\n" +
  "    <!--\n" +
  "    [错误映射：多条件合取 → 固定分类]\n" +
  "    把错误字段值 + HTTP 状态映射到固定 ErrorClassification。有序规则表，首条匹配胜出\n" +
  "    （first-match-wins）。\n" +
  "\n" +
  "    ⚠️ xdef:key-attr=\"id\"（与 dialect.xdef <errorCodes xdef:key-attr=\"name\"> 同款）：\n" +
  "    id 用于 x:extends 合并时区分集合条目——子配置（如 azure.llm.xml extends default.llm.xml）\n" +
  "    可用相同 id 覆盖父配置的条目（replaceChild 在原位置替换），或新增 id 追加条目。\n" +
  "    合并后顺序保持：被覆盖条目保留父位置，新增条目追加末尾，故 first-match-wins 仍成立。\n" +
  "    每个 errorMapping 必须有唯一 id（如 openai-quota-exceeded / anthropic-billing）。\n" +
  "\n" +
  "    匹配优先级（对每条 errorMapping 按合并后顺序）：\n" +
  "      1. httpStatus 未设 或 实际状态 ∈ httpStatus\n" +
  "      2. errorTypes 未设 或 抽到的 error.type ∈ errorTypes\n" +
  "      3. errorCodes 未设 或 抽到的 error.code ∈ errorCodes\n" +
  "      4. messagePattern 未设 或 消息匹配正则\n" +
  "      全部命中 → 取该条 classification；全部未命中 → 默认启发式（按 HTTP 状态码）\n" +
  "\n" +
  "    messagePattern 为必需（非可选）：Gemini 429 RESOURCE_EXHAUSTED 限流与配额同型，\n" +
  "    只有消息文本能区分。复刻 dialect.xdef 消息正则规则：空白替下划线、\".\" 跨行、\n" +
  "    大小写无关（参考 DialectSQLExceptionTranslator）。\n" +
  "\n" +
  "    @id 条目唯一标识（x:extends 合并键）\n" +
  "    @classification 固定分类（io.nop.ai.api.chat.ErrorClassification）\n" +
  "    @httpStatus   可选限定，如 \"429\" 或 \"401,403\"\n" +
  "    @errorTypes   体里 error.type 的值集合\n" +
  "    @errorCodes   体里 error.code 的值集合\n" +
  "    @messagePattern 消息正则（空白替下划线、. 跨行、大小写无关）\n" +
  "    @retryAfterPath 该映射专用 retry-after 路径覆盖\n" +
  "    -->\n" +
  "    <errorMappings xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <errorMapping id=\"!string\" xdef:name=\"LlmErrorMappingModel\"\n" +
  "                      classification=\"!enum:io.nop.ai.api.chat.ErrorClassification\"\n" +
  "                      httpStatus=\"csv-set\"\n" +
  "                      errorTypes=\"csv-set\"\n" +
  "                      errorCodes=\"csv-set\"\n" +
  "                      messagePattern=\"string\"\n" +
  "                      retryAfterPath=\"prop-path\"\n" +
  "        />\n" +
  "    </errorMappings>\n" +
  "\n" +
  "    <!--\n" +
  "    [可选全局逃生舱]\n" +
  "    覆盖配置表无法表达的 ~10% 硬场景（Azure 嵌套多拼写 inner_error.code vs innererror.code、\n" +
  "    负向排除等）。配置 <errorMappings> 优先，命中即用；未命中再走本函数；都未命中走默认启发式。\n" +
  "    风格与 <buildHttpRequest>/<parseHttpResponse> 的 xpl-fn 节点一致。\n" +
  "    -->\n" +
  "    <classifyError>xpl-fn:(httpStatus, bodyMap, headers) => io.nop.ai.api.chat.ErrorClassification</classifyError>\n" +
  "\n" +
  "</llm>"

///|
///文本常量 xdef_text_43
let xdef_text_43 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "[模型类路由组声明（plan 2026-08-15-0849-2，设计 §3.3，Q8 裁定：新建配置面）]\n" +
  "\n" +
  "模型按\"级别/类\"组织：每个模型类 = 逻辑路由组，包含一组候选（备选模型 + 账号组合）。\n" +
  "请求携带的模型映射到某模型类后，在该类候选集内游走——不是全局一组账号（设计 §3.3）。\n" +
  "候选集可跨 provider（引用 {provider}.llm.xml 账号链）、跨账号（<accounts> 账号链）、跨模型\n" +
  "（同类候选可含多个 model）。\n" +
  "\n" +
  "opt-in：配置文件 _vfs/nop/ai/llm/_default.model-class.xml。缺省（无文件）= 无路由组 =\n" +
  "零回归（沿用既有单 provider 行为）。请求 model 未归属任何类（成员清单未命中）同样解析为\n" +
  "\"无路由组\"（零回归）。未知 accountRef（引用的账号 id 不在 {provider}.llm.xml <accounts> 中）\n" +
  "与未知 provider 在解析期 fail-fast（不静默吞——Minimum Rules #24）。\n" +
  "\n" +
  "候选展开语义（解析期，LlmConfigHelper 家族）：\n" +
  "- accountRef 未配置：候选展开为\"主账号 + 该 provider 有序账号链\"（主账号在前）；\n" +
  "- accountRef 配置：只展开为该账号（未知 id 解析期 fail-fast）；\n" +
  "- model 未配置：使用该 provider 的 defaultModel。\n" +
  "\n" +
  "@id          模型类唯一标识（x:extends 合并键 + 诊断用）\n" +
  "@members     归属本类的 model 名清单（csv-set；model 名全局匹配，首个声明命中消解歧义）\n" +
  "-->\n" +
  "<modelClass x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "            xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "            xdef:name=\"ModelClassConfig\" xdef:bean-package=\"io.nop.ai.core.model\"\n" +
  ">\n" +
  "\n" +
  "    <modelClasses xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <modelClass id=\"!string\" xdef:name=\"ModelClassModel\" members=\"csv-set\">\n" +
  "\n" +
  "            <!--\n" +
  "            [模型类候选集（声明顺序 = 默认策略的声明序）]\n" +
  "\n" +
  "            @provider    候选 provider 名称（引用 {provider}.llm.xml，必填）\n" +
  "            @model       可选候选 model；省略 = provider 的 defaultModel\n" +
  "            @accountRef  可选账号引用（{provider}.llm.xml <accounts> 中账号 id）；\n" +
  "                         缺省 = 主账号 + 该 provider 有序账号链展开\n" +
  "            -->\n" +
  "            <candidates xdef:body-type=\"list\">\n" +
  "                <candidate provider=\"!string\" xdef:name=\"ModelClassCandidateModel\"\n" +
  "                           model=\"string\"\n" +
  "                           accountRef=\"string\"\n" +
  "                />\n" +
  "            </candidates>\n" +
  "\n" +
  "        </modelClass>\n" +
  "    </modelClasses>\n" +
  "\n" +
  "</modelClass>\n" +
  ""

///|
///文本常量 xdef_text_44
let xdef_text_44 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "[Cost-aware 计价时段 slot（plan 2682 Phase 1，设计 D3）]\n" +
  "\n" +
  "被 ai-pricing.xdef 的 provider 级与 model 级 slots 复用（xdef:ref，先例\n" +
  "orm.xdef → entity.xdef / record-file.xdef → record-simple-field.xdef）。\n" +
  "单独成文件是因为同一 xdef 文件内不允许重复 xdef:name（同节点类型被两处引用）。\n" +
  "\n" +
  "@begin/@end  HH:mm 时段区间（含 begin 不含 end），必填\n" +
  "@days        可选 csv 星期（如 Mon,Tue），缺省全周\n" +
  "@multiplier  该时段成本倍率（double，缺省 1.0）。xdef 只做结构校验，不做数值范围\n" +
  "             约束；负值等语义校验由 Phase 2 解析 helper 加载时 fail-fast 统一兜底\n" +
  "-->\n" +
  "<slot x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      begin=\"!string\" end=\"!string\"\n" +
  "      xdef:name=\"AiPricingSlotModel\" xdef:bean-package=\"io.nop.ai.core.model\"\n" +
  "      days=\"csv-set\"\n" +
  "      multiplier=\"double\"\n" +
  "/>\n" +
  "\n" +
  ""

///|
///文本常量 xdef_text_45
let xdef_text_45 : String = "<!--\n" +
  "-->\n" +
  "<prompt xdef:name=\"PromptModel\" xdef:bean-package=\"io.nop.ai.core.model\"\n" +
  "        x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "        xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "        displayName=\"string\">\n" +
  "\n" +
  "    <description>string</description>\n" +
  "\n" +
  "    <defaultChatOptions xdef:ref=\"chat-options.xdef\"/>\n" +
  "\n" +
  "    <inputs xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        声明模板中使用的变量信息。主要用于模板管理\n" +
  "        -->\n" +
  "        <input name=\"!var-name\" displayName=\"string\" xdef:name=\"PromptInputModel\"\n" +
  "               type=\"generic-type\" optional=\"!boolean=false\" mandatory=\"!boolean=false\">\n" +
  "            <schema xdef:ref=\"../schema/schema.xdef\"/>\n" +
  "            <description>string</description>\n" +
  "\n" +
  "            <defaultExpr>xpl-fn:()=>any</defaultExpr>\n" +
  "\n" +
  "            <parseFromMessage xdef:name=\"PromptInputParseModel\" blockStartMarker=\"string\" blockEndMarker=\"string\">\n" +
  "                <parseFunction>xpl-fn:(message)=>any</parseFunction>\n" +
  "            </parseFromMessage>\n" +
  "        </input>\n" +
  "    </inputs>\n" +
  "\n" +
  "    <outputs xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!-- 解析响应消息，得到结果变量保存到AiResultMessage上\n" +
  "          @skipWhenResponseInvalid 当AichatExchange为invalid状态时，跳过此输出变量的解析\n" +
  "          @parseAfterPostProcess 是否在postProcess调用之前解析\n" +
  "          @format 如果是xml，则尝试从content中解析得到XML节点。如果是json，则尝试解析得到json数据。解析中会自动忽略一些无关的输出信息。\n" +
  "        -->\n" +
  "        <output name=\"!var-name\" displayName=\"string\" xdef:name=\"PromptOutputModel\" type=\"generic-type\"\n" +
  "                optional=\"!boolean=false\" mandatory=\"!boolean=false\"\n" +
  "                format=\"enum:io.nop.ai.core.model.PromptOutputFormat\" codeLang=\"string\"\n" +
  "                skipWhenResponseInvalid=\"!boolean=false\" parseAfterPostProcess=\"!boolean=false\">\n" +
  "            <description>string</description>\n" +
  "            <schema xdef:ref=\"../schema/schema.xdef\"/>\n" +
  "\n" +
  "            <xdefPath>v-path</xdefPath>\n" +
  "            <markdownPath>v-path</markdownPath>\n" +
  "\n" +
  "            <when>xpl-fn:(chatExchange)=>boolean</when>\n" +
  "\n" +
  "            <!-- 当不满足解析条件时，执行defaultExpr返回缺省值 -->\n" +
  "            <defaultExpr>xpl-fn:(chatExchange)=>any</defaultExpr>\n" +
  "\n" +
  "            <!--\n" +
  "            没有指定format的情况下才会使用parseFromResponse配置\n" +
  "            如果指定了source，则执行代码来解析变量。如果没有指定source，但是指定了startMarker和endMarker，则从响应消息中截取相关信息。\n" +
  "            如果以上配置都没有，但是配置了contains，则只要响应消息中包含此字符串，就设置为true。\n" +
  "\n" +
  "            @startMarkerOptional 如果为true，则允许响应消息中没有startMarker，此时认为startMarker在消息的最前方\n" +
  "            @includeStartMarker 如果为true，则将startMarker包含在解析结果中\n" +
  "            -->\n" +
  "            <parseFromResponse xdef:name=\"PromptOutputParseModel\" containsText=\"string\"\n" +
  "                               startMarkerOptional=\"!boolean=false\" blockStartMarker=\"string\" blockEndMarker=\"string\"\n" +
  "                               includeStartMarker=\"!boolean=false\" includeEndMarker=\"!boolean=false\">\n" +
  "                <parseFunction>xpl-fn:(chatExchange)=>any</parseFunction>\n" +
  "            </parseFromResponse>\n" +
  "\n" +
  "            <!-- 对解析得到的value进行后处理。处理之后再执行XDef元模型验证 -->\n" +
  "            <valueNormalizer>xpl-fn:(value,chatExchange)=>any</valueNormalizer>\n" +
  "\n" +
  "            <outputBuilder>xpl-fn:(value,chatExchange)=>any</outputBuilder>\n" +
  "        </output>\n" +
  "    </outputs>\n" +
  "\n" +
  "    <!--\n" +
  "    通过template表达式生成prompt。如果有复杂的动态处理逻辑，可以在preProcess段中完成\n" +
  "    -->\n" +
  "    <template>prompt-syntax</template>\n" +
  "\n" +
  "    <preProcess>xpl-fn:()=>void</preProcess>\n" +
  "\n" +
  "    <!--\n" +
  "    执行完AI模型调用后得到AichatExchange对象，可以通过模板内置的后处理器对返回结果进行再加工。\n" +
  "    这样在切换不同的Prompt模板的时候可以自动切换使用不同的后处理器。\n" +
  "    -->\n" +
  "    <postProcess>xpl-fn:(chatExchange)=>void</postProcess>\n" +
  "</prompt>"

///|
///文本常量 xdef_text_46
let xdef_text_46 : String = "<!--\n" +
  "@name recipe的唯一名称（与 agent name 同为 valid identifier，作为 VFS 主键）\n" +
  "@version 可选版本标记（首版仅作记录，不参与合并语义）\n" +
  "@description 配方描述\n" +
  "-->\n" +
  "<recipe xdef:name=\"RecipeModel\" xdef:bean-package=\"io.nop.ai.agent.model.recipe\"\n" +
  "        x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "        xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "        name=\"!string\" version=\"string\" description=\"string\">\n" +
  "\n" +
  "    <description>string</description>\n" +
  "\n" +
  "    <!-- prompt 模板（源字符串层，{{paramName}} 占位符由引用处 <param> 替换）。\n" +
  "         类型为 string（非 prompt-syntax）：模板参数替换与 prompt 拼接在源字符串层完成，\n" +
  "         合并后统一经 PromptSyntaxParser 解析为 IPromptSyntaxNode（裁定 D/G）。 -->\n" +
  "    <prompt-template>string</prompt-template>\n" +
  "\n" +
  "    <tools>csv-set</tools>\n" +
  "\n" +
  "    <!-- 模型配置快照，复用 chat-options.xdef 的 ChatOptionsModel（裁定 F 逐字段覆盖） -->\n" +
  "    <model-config xdef:ref=\"chat-options.xdef\"/>\n" +
  "\n" +
  "    <!-- hook 链。每个 <on> 引用既有生成类 AgentHookModel（裁定 A：不在 recipe 包内重新生成，\n" +
  "         避免合并时类型不匹配），与 agent.xdef 的 <hooks> 共享同一类型。 -->\n" +
  "    <hooks xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <on xdef:bean-class=\"io.nop.ai.agent.model.AgentHookModel\" id=\"!string\"\n" +
  "            event=\"!event-pattern-string\">xpl-fn:(event, agentRt)=>void\n" +
  "        </on>\n" +
  "    </hooks>\n" +
  "\n" +
  "</recipe>\n" +
  ""

///|
///文本常量 xdef_text_47
let xdef_text_47 : String = "<available-skills x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                   xdef:bean-package=\"io.nop.ai.toolkit.model\">\n" +
  "    <skill name=\"!string\">!string</skill>\n" +
  "</available-skills>\n" +
  ""

///|
///文本常量 xdef_text_48
let xdef_text_48 : String = "<call-tools-response x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                     xdef:body-type=\"list\" xdef:key-attr=\"id\" xdef:bean-body-prop=\"results\"\n" +
  "                     xdef:bean-package=\"io.nop.ai.toolkit.model\" xdef:name=\"AiToolCallsResponse\"\n" +
  "                      xdef:bean-body-type=\"List&lt;io.nop.ai.toolkit.model.AiToolCallResult>\">\n" +
  "\n" +
  "    <xdef:define xdef:name=\"AiToolCallResult\" id=\"!int\"\n" +
  "                 status=\"!enum:success|failure|timeout|processing\" exitCode=\"int\">\n" +
  "        <!--\n" +
  "        @path 如果output很多，不能通过响应结果返回，则可以保存到文件中，此后可以通过read-file工具读取\n" +
  "        -->\n" +
  "        <output path=\"full-path\" totalLines=\"int\" fromLine=\"int\" toLine=\"int\" xdef:name=\"AiToolOutput\">string</output>\n" +
  "\n" +
  "        <error path=\"full-path\" totalLines=\"int\" xdef:name=\"AiToolError\">string</error>\n" +
  "\n" +
  "        <output-files xdef:body-type=\"list\" xdef:key-attr=\"path\">\n" +
  "            <output-file path=\"full-path\" totalLines=\"int\" description=\"string\" xdef:name=\"AiToolOutputFile\"/>\n" +
  "        </output-files>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <tool-result id=\"!int\" xdef:ref=\"AiToolCallResult\" xdef:name=\"AiCommonToolCallResult\" xdef:bean-tag-prop=\"type\"/>\n" +
  "    <agent-result id=\"int\" xdef:ref=\"AiToolCallResult\" xdef:name=\"AiAgentCallResult\" sessionId=\"!string\"\n" +
  "                  xdef:bean-tag-prop=\"type\"/>\n" +
  "\n" +
  "</call-tools-response>"

///|
///文本常量 xdef_text_49
let xdef_text_49 : String = "<call-tools x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "            parallel=\"boolean=true\" maxConcurrency=\"int\"\n" +
  "            xdef:name=\"AiToolCalls\" xdef:bean-package=\"io.nop.ai.toolkit.model\"\n" +
  "            xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "    <xdef:unknown-tag id=\"!int\" xdef:ref=\"tool-call.xdef\"/>\n" +
  "</call-tools>"

///|
///文本常量 xdef_text_50
let xdef_text_50 : String = "<xdef:unknown-tag x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                  xdef:name=\"AiToolCall\" xdef:bean-package=\"io.nop.ai.toolkit.model\"\n" +
  "                  xdef:bean-tag-prop=\"toolName\"\n" +
  "                  id=\"!int\" explanation=\"!string\" xdef:unknown-attr=\"string\" timeoutMs=\"int\">\n" +
  "    <input>string</input>\n" +
  "\n" +
  "    <input-files xdef:body-type=\"list\" xdef:key-attr=\"path\">\n" +
  "        <input-file path=\"!full-path\" description=\"string\" xdef:name=\"AiToolInputFile\"/>\n" +
  "    </input-files>\n" +
  "\n" +
  "    <xdef:unknown-tag xdef:allow-multiple=\"true\" xdef:unknown-attr=\"any\">xml</xdef:unknown-tag>\n" +
  "</xdef:unknown-tag>"

///|
///文本常量 xdef_text_51
let xdef_text_51 : String = "<tool x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xdef:name=\"AiToolModel\" xdef:bean-package=\"io.nop.ai.toolkit.model\"\n" +
  "      name=\"!string\" class=\"class-name\">\n" +
  "\n" +
  "    <!-- schema：描述具体工具的调用格式，内容为任意XML（如patch-text-file、update-todos等） -->\n" +
  "    <schema xdef:mandatory=\"true\">xml</schema>\n" +
  "\n" +
  "    <!-- Plan 304: JSON schema for tool parameters, alternative to XML schema.\n" +
  "         When both are present, the XML schema takes precedence for Nop-internal\n" +
  "         processing; the JSON schema is used for LLM-facing tool definitions. -->\n" +
  "    <schemaJson>json</schemaJson>\n" +
  "\n" +
  "    <!-- 可选的结果格式定义 -->\n" +
  "    <response-schema>xml</response-schema>\n" +
  "\n" +
  "    <!-- description：工具的详细说明，支持纯文本或CDATA -->\n" +
  "    <description xdef:mandatory=\"true\">string</description>\n" +
  "\n" +
  "    <!-- Plan 296 (WS2): tag-based visibility. Tags are arbitrary labels\n" +
  "         (e.g. readonly, admin, channel:webui) used by AgentModel.activeTags\n" +
  "         to filter which tools are exposed to the LLM. Empty = no tags. -->\n" +
  "    <tags>csv-set</tags>\n" +
  "\n" +
  "    <!-- Plan 296 (WS2): meta tools are always visible to the LLM regardless\n" +
  "         of activeTags/denyTags filtering (e.g. set-active-tags). Default false. -->\n" +
  "    <meta>!boolean=false</meta>\n" +
  "\n" +
  "    <!-- example：工具的使用示例，可包含一个或多个具体调用实例 -->\n" +
  "    <examples xdef:body-type=\"list\" xdef:key-attr=\"index\">\n" +
  "        <example index=\"!int\" xdef:name=\"AiToolExample\">\n" +
  "            <call-tools xdef:ref=\"call-tools.xdef\"/>\n" +
  "            <call-tools-response xdef:ref=\"call-tools-response.xdef\"/>\n" +
  "        </example>\n" +
  "    </examples>\n" +
  "\n" +
  "    <!-- Plan 2297 (WI16): model-tunable output budget declaration. Optional —\n" +
  "         absent = runtime defaults (8000 chars, spill allowed). max-chars is\n" +
  "         the per-tool default budget; the model may override per call with the\n" +
  "         reserved `maxOutputChars` argument (clamped to this declared value,\n" +
  "         then to the global hard cap). spill=false disables the full-text\n" +
  "         spill path for this tool (truncation-only degradation). Opt-in\n" +
  "         metadata: NOT auto-injected into any tool's LLM-facing schema\n" +
  "         (prefix-cache stability, plan 2297 前缀缓存影响评估). -->\n" +
  "    <output-budget xdef:name=\"AiToolOutputBudgetModel\" max-chars=\"int\" spill=\"!boolean=true\"/>\n" +
  "\n" +
  "    <!-- Plan 2298 (WI17): concurrency-safety declaration. Default false =\n" +
  "         unsafe — the tool participates in per-path serialization when its\n" +
  "         call arguments carry a reserved path key (path/file_path/filePath):\n" +
  "         same-path calls queue, different paths stay parallel. Declare true\n" +
  "         to exempt a tool (e.g. read-only tools). Additive — absent = unsafe\n" +
  "         (conservative default). -->\n" +
  "    <concurrency-safe>!boolean=false</concurrency-safe>\n" +
  "\n" +
  "    <!-- Plan 2301 (WI25): background-execution capability declaration.\n" +
  "         Default false — a call carrying the reserved `runInBackground=true`\n" +
  "         argument is rejected (fail-loud, never a silent foreground fallback).\n" +
  "         Declare true on bash/shell-class long tools to allow\n" +
  "         runInBackground=true (immediate taskId confirmation; the real result\n" +
  "         arrives as a completion notification through the session input\n" +
  "         channel). Deliberately NOT a tag — tags are the visibility-filter\n" +
  "         mechanism (plan 296); a `background` tag would hide the tool from\n" +
  "         agents whose activeTags do not include it. -->\n" +
  "    <background-capable>!boolean=false</background-capable>\n" +
  "\n" +
  "</tool>"

///|
///文本常量 xdef_text_52
let xdef_text_52 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<api x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xdef:name=\"ApiModel\"\n" +
  "     xdef:bean-package=\"io.nop.rpc.model\" apiPackageName=\"package-name\">\n" +
  "\n" +
  "    <description>string</description>\n" +
  "\n" +
  "\n" +
  "    <import from=\"!string\" as=\"var-name\" public=\"boolean\" xdef:name=\"ApiImportModel\" xdef:unique-attr=\"from\">\n" +
  "        <description>string</description>\n" +
  "    </import>\n" +
  "\n" +
  "    <option name=\"!string\" value=\"!any\" xdef:name=\"ApiOptionModel\" xdef:unique-attr=\"name\">\n" +
  "        <description>string</description>\n" +
  "    </option>\n" +
  "\n" +
  "    <domains xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        数据域定义。orm模型解析完毕之后，domain的定义会合并到column上。如果设置了domain是以domain的设置为准\n" +
  "        -->\n" +
  "        <domain name=\"!string\" displayName=\"string\" xdef:name=\"ApiDomainModel\"\n" +
  "                stdDomain=\"std-domain\" stdSqlType=\"!std-sql-type\" stdDataType=\"std-data-type\"\n" +
  "                precision=\"int\" scale=\"int\"/>\n" +
  "    </domains>\n" +
  "\n" +
  "    <dicts xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <dict name=\"!string\" xdef:ref=\"/nop/schema/orm/dict.xdef\"/>\n" +
  "    </dicts>\n" +
  "\n" +
  "    <!--\n" +
  "    服务对象\n" +
  "    -->\n" +
  "    <services xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <service name=\"!var-name\" className=\"!class-name\" displayName=\"string\" xdef:unique-attr=\"name\"\n" +
  "                 tagSet=\"word-set\" xdef:name=\"ApiServiceModel\">\n" +
  "            <description>string</description>\n" +
  "\n" +
  "            <option name=\"!string\" xdef:ref=\"ApiOptionModel\" xdef:unique-attr=\"name\"/>\n" +
  "\n" +
  "            <!--\n" +
  "            服务方法。接收ApiRequest<T>类型的请求，返回ApiResponse<R>类型的响应\n" +
  "            -->\n" +
  "            <method name=\"!var-name\" displayName=\"string\" tagSet=\"word-set\" xdef:unique-attr=\"name\"\n" +
  "                    streamRequest=\"!boolean=false\" streamResponse=\"!boolean=false\"\n" +
  "                    requestMessage=\"class-name\" responseMessage=\"!generic-type\"\n" +
  "                    xdef:name=\"ApiMethodModel\" mutation=\"!boolean=false\">\n" +
  "                <description>string</description>\n" +
  "\n" +
  "                <option name=\"!string\" xdef:ref=\"ApiOptionModel\" xdef:unique-attr=\"name\"/>\n" +
  "\n" +
  "            </method>\n" +
  "\n" +
  "        </service>\n" +
  "    </services>\n" +
  "\n" +
  "    <!--\n" +
  "    @name 服务消息的类名。在整个API定义范围内应该是唯一的。\n" +
  "    -->\n" +
  "    <messages xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <message name=\"!class-name\" displayName=\"string\" tagSet=\"word-set\"\n" +
  "                 xdef:name=\"ApiMessageModel\" xdef:unique-attr=\"name\" baseClass=\"generic-type\" interfaces=\"generic-type-list\">\n" +
  "            <description>string</description>\n" +
  "\n" +
  "            <option name=\"!string\" xdef:ref=\"ApiOptionModel\" xdef:unique-attr=\"name\"/>\n" +
  "\n" +
  "            <field name=\"!string\" mandatory=\"!boolean=false\" tagSet=\"word-set\" propId=\"!int\"\n" +
  "                   displayName=\"string\" binaryScalarType=\"enum:io.nop.commons.type.BinaryScalarType\" defaultValue=\"string\"\n" +
  "                   xdef:unique-attr=\"name\" xdef:name=\"ApiMessageFieldModel\">\n" +
  "                <description>string</description>\n" +
  "                <schema xdef:ref=\"/nop/schema/schema/schema.xdef\"/>\n" +
  "\n" +
  "                <option name=\"!string\" xdef:ref=\"ApiOptionModel\" xdef:unique-attr=\"name\"/>\n" +
  "\n" +
  "            </field>\n" +
  "        </message>\n" +
  "    </messages>\n" +
  "</api>"

///|
///文本常量 xdef_text_53
let xdef_text_53 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "带ioc前缀的属性和子节点是相对于spring配置格式增加的扩展\n" +
  "\n" +
  "@ioc:default-security-domain 缺省bean的安全域\n" +
  " -->\n" +
  "<beans xdef:name=\"BeansModel\" xdef:check-ns=\"ioc\" xmlns:ioc=\"ioc\" xmlns:util=\"util\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       xmlns:x=\"/nop/schema/xdsl.xdef\" x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "       xsi:schemaLocation=\"string\"\n" +
  "       xdef:bean-package=\"io.nop.ioc.model\" xdef:prop-ns=\"ioc\"\n" +
  "       xdef:bean-extends-type=\"io.nop.xlang.xdsl.AbstractDslModel\"\n" +
  "       default-lazy-init=\"!boolean=false\" ioc:security-domain=\"word-set\">\n" +
  "\n" +
  "    <xdef:define xdef:name=\"BeanPropValue\" xdef:body-type=\"union\" xdef:bean-body-prop=\"body\"\n" +
  "                 xdef:bean-sub-type-prop=\"beanValueType\"\n" +
  "                 xdef:bean-body-type=\"io.nop.ioc.model.IBeanPropValue\">\n" +
  "        <bean xdef:ref=\"BeanValue\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        ref local机制在spring4.0被废除\n" +
  "        -->\n" +
  "        <ref bean=\"!bean-name\" ioc:ignore-depends=\"!boolean=false\" ioc:optional=\"!boolean=false\"\n" +
  "             xdef:name=\"BeanRefValue\"/>\n" +
  "\n" +
  "        <!--\n" +
  "         idref会验证值为container中存在的bean名称。它的功能与value类似，但是增加了校验功能。\n" +
  "         -->\n" +
  "        <idref bean=\"!bean-name\" ioc:ignore-depends=\"!boolean=false\" ioc:optional=\"!boolean=false\"\n" +
  "               xdef:name=\"BeanIdRefValue\"/>\n" +
  "        <set xdef:name=\"BeanSetValue\" xdef:ref=\"BeanCollectionValue\" set-class=\"class-name\"/>\n" +
  "        <list xdef:name=\"BeanListValue\" xdef:ref=\"BeanCollectionValue\" list-class=\"class-name\"/>\n" +
  "        <map xdef:ref=\"BeanMapValue\"/>\n" +
  "        <props xdef:ref=\"BeanPropsValue\"/>\n" +
  "        <value xdef:name=\"BeanSimpleValue\" type=\"class-name\">string</value>\n" +
  "\n" +
  "        <null xdef:name=\"BeanNullValue\"/>\n" +
  "\n" +
  "        <ioc:inject type=\"!generic-type\" ioc:optional=\"!boolean=false\" ioc:ignore-depends=\"!boolean=false\"\n" +
  "                    xdef:name=\"BeanIocInjectValue\"/>\n" +
  "\n" +
  "        <util:constant xdef:name=\"BeanConstantValue\" static-field=\"string\"/>\n" +
  "        <ioc:xpl xdef:name=\"BeanXplValue\" outputMode=\"enum:io.nop.xlang.ast.XLangOutputMode\" xdef:bean-body-prop=\"source\">eval-code</ioc:xpl>\n" +
  "\n" +
  "        <!--\n" +
  "        按照类型或者注解收集所有符合条件的bean，返回bean的集合\n" +
  "        @only-concrete-classes 只收集具体的实现类，忽略抽象类和AOP代理接口对象\n" +
  "        @as-map 如果为true，则收集到的bean按照id组织成Map形式。如果为false，则作为List形式\n" +
  "        -->\n" +
  "        <ioc:collect-beans xdef:name=\"BeanCollectBeansValue\" as-map=\"!boolean=false\" name-prefix=\"string\"\n" +
  "                           include-tag=\"word-set\" exclude-tag=\"word-set\"\n" +
  "                           ioc:ignore-depends=\"!boolean=false\" ioc:optional=\"!boolean=true\"\n" +
  "                           by-type=\"class-name\" by-annotation=\"class-name\" only-concrete-classes=\"!boolean=false\"/>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <xdef:define xdef:name=\"BeanCollectionValue\" xdef:body-type=\"list\" ioc:exclude-null=\"!boolean=false\"\n" +
  "                 xdef:bean-body-prop=\"body\" xdef:bean-sub-type-prop=\"beanValueType\"\n" +
  "                 merge=\"!boolean=false\" xdef:bean-body-type=\"List&lt;io.nop.ioc.model.IBeanPropValue>\">\n" +
  "        <bean xdef:ref=\"BeanValue\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        ref local机制在spring4.0被废除\n" +
  "        -->\n" +
  "        <ref xdef:ref=\"BeanRefValue\"/>\n" +
  "\n" +
  "        <!--\n" +
  "         idref会验证值为bean container中存在的bean名称。它的功能与value类似，但是增加了校验功能。\n" +
  "         -->\n" +
  "        <idref xdef:ref=\"BeanIdRefValue\"/>\n" +
  "        <set xdef:ref=\"BeanSetValue\"/>\n" +
  "        <list xdef:ref=\"BeanListValue\"/>\n" +
  "        <map xdef:ref=\"BeanMapValue\"/>\n" +
  "        <props xdef:ref=\"BeanPropsValue\"/>\n" +
  "        <value xdef:ref=\"BeanSimpleValue\"/>\n" +
  "\n" +
  "        <null xdef:ref=\"BeanNullValue\"/>\n" +
  "\n" +
  "        <util:constant xdef:ref=\"BeanConstantValue\"/>\n" +
  "        <ioc:xpl xdef:ref=\"BeanXplValue\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        按照类型或者注解收集所有符合条件的bean，返回bean的集合\n" +
  "        -->\n" +
  "        <ioc:collect-beans xdef:ref=\"BeanCollectBeansValue\"/>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <xdef:define xdef:name=\"BeanMapValue\" key-type=\"class-name\" value-type=\"class-name\"\n" +
  "                 merge=\"!boolean=false\" map-class=\"class-name\" ioc:exclude-null=\"!boolean=false\"\n" +
  "                 xdef:body-type=\"list\" xdef:key-attr=\"key\">\n" +
  "        <entry key=\"!string\" xdef:name=\"BeanEntryValue\" value=\"string\"\n" +
  "               value-ref=\"bean-name\" xdef:ref=\"BeanPropValue\"/>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <xdef:define xdef:name=\"BeanPropsValue\" merge=\"!boolean=false\" xdef:body-type=\"list\"\n" +
  "                 xdef:key-attr=\"key\" ioc:location=\"v-path\">\n" +
  "        <prop key=\"!string\" xdef:name=\"BeanPropEntryValue\">string</prop>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <!--\n" +
  "      指定parent属性时，从parent对应的bean继承配置。但是class/primary/abstract/autowire-candidate/lazy-init/depends-on等属性不会被继承\n" +
  "\n" +
  "      @autowire-candidate 设置为false时，这个bean不被纳入按照类型进行自动编配的候选集合。\n" +
  "      @factory-method 在spring中factory-method为class上的静态方法，取代普通的构造函数。如果定义了factory-method,\n" +
  "                             则constructor-arg就是factory-method的参数.\n" +
  "      @ioc:security-domain 格式为逗号分隔的字符串，设置bean的安全域。如果xlib具有安全域设置，则安全域必须匹配才能调用bean。\n" +
  "      @ioc:init-order 指定初始化顺序。容器初始化时对于bean按照order顺序初始化，销毁的时候按照反向顺序进行销毁。同样order的bean按照依赖顺序进行初始化\n" +
  "      @ioc:proxy 如果为true，则要求ioc:type不为空。会利用Java的DynamicProxy机制将当前beanInstance包装成指定接口类型。\n" +
  "           当前的beanInstance要求是InvocationHandler类型。\n" +
  "      @ioc:type 指定返回bean的类型，按类型autowire时将使用这里的类型设置。如果不指定，则根据factory-method和class等属性推导\n" +
  "      @ioc:aop 指定了ioc:aop=true的bean才会成为AOP pointcut的目标。\n" +
  "      @ioc:before 在这些bean之前创建当前bean。当前bean是所指定bean的前置依赖，创建任一指定bean时都会强制先创建当前bean。类似于depends-on，只是它在被依赖方（前置方）声明\n" +
  "      @ioc:after 在这些bean之后创建当前bean。所指定的bean是当前bean的前置依赖，创建当前bean时会强制先创建它们。语义与depends-on等价，仅在声明位置不同\n" +
  "      @ioc:force-init 在START_LAZY启动模式下即使设置了lazy-init=false，缺省也不会自动启动。但是如果设置了ioc:force-init，则强制新建。\n" +
  "      @ioc:force-lazy-property 强制所有注入这个bean的属性都延迟设置，也就是在init-method执行之后再初始化这些属性。这些属性也自然被排除到依赖集合之外\n" +
  "     -->\n" +
  "    <xdef:define class=\"class-name\" xdef:name=\"BeanValue\" parent=\"bean-name\"\n" +
  "                 autowire=\"enum:io.nop.ioc.model.AutowireType\" autowire-candidate=\"!boolean=true\"\n" +
  "                 init-method=\"var-name\" destroy-method=\"var-name\" scope=\"var-name\" ioc:security-domain=\"word-set\"\n" +
  "                 ioc:bean-method=\"var-name\" ioc:refresh-config-method=\"var-name\"\n" +
  "                 ioc:type=\"word-set\" ioc:proxy=\"!boolean=false\" ioc:before=\"word-set\" ioc:after=\"word-set\"\n" +
  "                 factory-bean=\"var-name\" factory-method=\"var-name\" ioc:force-lazy-property=\"boolean\"\n" +
  "                 ioc:config-prefix=\"string\" ioc:auto-refresh=\"!boolean=false\" ioc:force-init=\"!boolean=false\"\n" +
  "                 ioc:delay-method=\"var-name\" lazy-init=\"boolean\" ioc:aop=\"!boolean=true\"\n" +
  "                 depends-on=\"word-set\" xdef:key-attr=\"name\" ioc:restart-method=\"var-name\"\n" +
  "                 ioc:init-order=\"!#int=100\">\n" +
  "\n" +
  "        <constructor-arg index=\"!int\" xdef:name=\"BeanConstructorArgModel\"\n" +
  "                         ref=\"string\" value=\"string\"  ioc:skip-if-empty=\"!boolean=false\"\n" +
  "                         xdef:ref=\"BeanPropValue\"\n" +
  "                         xdef:allow-multiple=\"true\" xdef:unique-attr=\"index\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        @ioc:skip-if-empty 当属性值为空时跳过本属性的设置\n" +
  "        @ioc:lazy-property 延迟属性在init-method执行之后才设置。它将自动设置ioc:ignore-depends为true\n" +
  "        -->\n" +
  "        <property name=\"!string\" xdef:name=\"BeanPropertyModel\" ioc:skip-if-empty=\"!boolean=false\" ioc:lazy-property=\"boolean\"\n" +
  "                  xdef:allow-multiple=\"true\" xdef:unique-attr=\"name\" ioc:ignore-depends=\"!boolean=false\"\n" +
  "                  ref=\"bean-name\" value=\"string\" xdef:ref=\"BeanPropValue\" xdef:bean-prop=\"properties\"/>\n" +
  "\n" +
  "        <ioc:interceptor bean=\"!bean-name\" order=\"!#int=100\" xdef:name=\"BeanInterceptorModel\" xdef:unique-attr=\"bean\"/>\n" +
  "\n" +
  "        <ioc:init>eval-code</ioc:init>\n" +
  "        <ioc:destroy>eval-code</ioc:destroy>\n" +
  "        <ioc:delay-start>eval-code</ioc:delay-start>\n" +
  "        <ioc:restart>eval-code</ioc:restart>\n" +
  "        <ioc:refresh-config>eval-code</ioc:refresh-config>\n" +
  "\n" +
  "        <ioc:on-config-refresh invoke=\"string\" observe=\"!word-set\"\n" +
  "                               xdef:name=\"BeanOnConfigRefresh\" xdef:value=\"eval-code\" xdef:bean-body-prop=\"source\">\n" +
  "        </ioc:on-config-refresh>\n" +
  "\n" +
  "        <!--\n" +
  "        满足条件时bean才允许实例化\n" +
  "        -->\n" +
  "        <ioc:condition xdef:name=\"BeanConditionModel\">\n" +
  "\n" +
  "            <!--\n" +
  "            配置变量的值为true或者指定值的时候返回true\n" +
  "            @name 配置变量名\n" +
  "            @value 如果不指定，则缺省为true\n" +
  "            @enableIfMissing 当配置变量的值为空时，是否认为条件为true\n" +
  "            -->\n" +
  "            <if-property xdef:name=\"BeanIfPropertyCondition\" enableIfDebug=\"!boolean=false\"\n" +
  "                         name=\"!string\" value=\"string\" enableIfMissing=\"!boolean=false\"/>\n" +
  "\n" +
  "            <unless-property xdef:name=\"BeanUnlessPropertyCondition\" enableIfDebug=\"!boolean=false\"\n" +
  "                             name=\"!string\" value=\"string\" enableIfMissing=\"!boolean=false\"/>\n" +
  "\n" +
  "            <!--\n" +
  "              是否存在class\n" +
  "            -->\n" +
  "            <on-class>!class-name-set</on-class>\n" +
  "\n" +
  "            <!--\n" +
  "            当不存在指定class时返回true\n" +
  "            -->\n" +
  "            <missing-class>!class-name-set</missing-class>\n" +
  "\n" +
  "            <!--\n" +
  "              检查指定名称的bean是否存在\n" +
  "            -->\n" +
  "            <on-bean>!word-set</on-bean>\n" +
  "\n" +
  "            <missing-bean>!word-set</missing-bean>\n" +
  "\n" +
  "<!--            <on-bean-type>!class-name-set</on-bean-type>-->\n" +
  "\n" +
  "<!--            <on-missing-bean-type>!class-name-set</on-missing-bean-type>-->\n" +
  "\n" +
  "            <!--\n" +
  "                是否存在资源文件\n" +
  "            -->\n" +
  "            <on-resource>csv-set</on-resource>\n" +
  "\n" +
  "            <missing-resource>csv-set</missing-resource>\n" +
  "\n" +
  "            <on-expr>xpl-predicate</on-expr>\n" +
  "\n" +
  "        </ioc:condition>\n" +
  "\n" +
  "        <!--\n" +
  "          将xml属性直接映射到bean属性，支持嵌套结构\n" +
  "        -->\n" +
  "        <ioc:build xdef:unknown-attr=\"any\" xdef:name=\"BeanBuildModel\">xjson-map</ioc:build>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <!--\n" +
  "    @ref 引用bean的定义\n" +
  "    -->\n" +
  "    <ioc:listener xdef:name=\"BeanListenerModel\" id=\"!bean-name\" events=\"csv-set\" ref=\"bean-name\"\n" +
  "                  xdef:unique-attr=\"id\" ioc:allow-override=\"!boolean=false\">\n" +
  "        <ioc:condition xdef:ref=\"BeanConditionModel\"/>\n" +
  "        <source>eval-code</source>\n" +
  "    </ioc:listener>\n" +
  "\n" +
  "    <!--\n" +
  "    @name 类似于alias,可以为bean起多个名称\n" +
  "    @ioc:default 是否缺省bean。如果设置为true，则相当于自动为bean增加condition-on-missing-bean的条件。\n" +
  "    仅当容器中不存在对应名称的bean的定义的时候，此定义才生效。\n" +
  "    @ioc:allow-override 允许覆盖已有的bean的定义。一般情况下bean的id不允许重复。特殊情况下需要强制覆盖时使用这个属性。\n" +
  "    @ioc:sort-order 通过ioc:collect-beans收集列表时按照这个配置进行排序\n" +
  "    -->\n" +
  "    <bean xdef:name=\"BeanModel\" id=\"!bean-name\" name=\"word-set\" ioc:tags=\"word-set\" ioc:sort-order=\"!#int=100\"\n" +
  "          xdef:unique-attr=\"id\" xdef:ref=\"BeanValue\" ioc:allow-override=\"!boolean=false\" ioc:default=\"!boolean=false\"\n" +
  "          abstract=\"!boolean=false\" primary=\"!boolean=false\">\n" +
  "        <!--\n" +
  "        如果bean是interceptor，会检查容器中所有ioc:aop=true的bean，作用于具有指定注解的方法上\n" +
  "        @annotations 本interceptor识别的注解类列表\n" +
  "        -->\n" +
  "        <ioc:pointcut annotations=\"!class-name-set\" order=\"!#int=100\" xdef:name=\"BeanPointcutModel\"/>\n" +
  "    </bean>\n" +
  "\n" +
  "    <!--\n" +
  "     @ioc:config-prefix configPrefix + '.' + propName 作为配置变量名\n" +
  "     @ioc:auto-refresh 当配置发生变化的时候，是否自动更新本对象上的属性\n" +
  "    -->\n" +
  "    <ioc:config xdef:name=\"BeanConfigModel\" xdef:unique-attr=\"id\" ioc:allow-override=\"!boolean=false\"\n" +
  "                id=\"!bean-name\" ioc:config-prefix=\"!string\" name=\"word-set\" parent=\"bean-name\"\n" +
  "                ioc:default=\"!boolean=false\" ioc:sort-order=\"!#int=100\"\n" +
  "                xdef:ref=\"BeanValue\" scope=\"var-name\" ioc:init-order=\"!#int=100\">\n" +
  "    </ioc:config>\n" +
  "\n" +
  "    <!--\n" +
  "    @name 已定义的bean的name或者id\n" +
  "    @alias 逗号分隔的新的bean的别名\n" +
  "    -->\n" +
  "    <alias xdef:name=\"BeanAliasModel\" name=\"!bean-name\" alias=\"!word-set\"\n" +
  "           xdef:unique-attr=\"name\" xdef:bean-prop=\"aliases\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    多次import同一资源只会实际执行一次。所有的bean不允许重名，从而避免出现import顺序不同导致结果不同。\n" +
  "    -->\n" +
  "    <import xdef:name=\"BeanImportModel\" resource=\"!v-path\" xdef:allow-multiple=\"true\" xdef:unique-attr=\"resource\"/>\n" +
  "\n" +
  "    <util:list xdef:name=\"BeanListModel\" xdef:ref=\"BeanListValue\" ioc:allow-override=\"!boolean=false\"\n" +
  "               ioc:init-order=\"!#int=100\" ioc:default=\"!boolean=false\" ioc:sort-order=\"!#int=100\"\n" +
  "               scope=\"var-name\" id=\"!bean-name\" name=\"word-set\" xdef:unique-attr=\"id\" lazy-init=\"boolean=false\"/>\n" +
  "\n" +
  "    <util:set xdef:name=\"BeanSetModel\" xdef:ref=\"BeanSetValue\" ioc:allow-override=\"!boolean=false\"\n" +
  "              ioc:init-order=\"!#int=100\" ioc:default=\"!boolean=false\" ioc:sort-order=\"!#int=100\"\n" +
  "              scope=\"var-name\" id=\"!bean-name\" name=\"word-set\" xdef:unique-attr=\"id\" lazy-init=\"boolean=false\"/>\n" +
  "\n" +
  "    <util:map xdef:name=\"BeanMapModel\" xdef:ref=\"BeanMapValue\" scope=\"var-name\" id=\"!bean-name\"\n" +
  "              lazy-init=\"boolean=false\" ioc:init-order=\"!#int=100\" ioc:default=\"!boolean=false\"\n" +
  "              ioc:sort-order=\"!#int=100\"\n" +
  "              name=\"word-set\" xdef:unique-attr=\"id\" ioc:allow-override=\"!boolean=false\"/>\n" +
  "\n" +
  "    <util:constant xdef:name=\"BeanConstantModel\" id=\"!bean-name\" static-field=\"!string\" name=\"word-set\"\n" +
  "                   ioc:default=\"!boolean=false\" ioc:sort-order=\"!#int=100\"\n" +
  "                   scope=\"var-name\" xdef:unique-attr=\"id\" ioc:allow-override=\"!boolean=false\"/>\n" +
  "</beans>"

///|
///文本常量 xdef_text_54
let xdef_text_54 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "与XState库的概念基本保持一致。为了简化设计，只支持单一状态表示，不支持并行状态和历史状态。这样状态信息可以作为一个字段存放到数据库中。\n" +
  "@initial 初始状态的id\n" +
  "@stateProp 实体上的状态属性名\n" +
  "@ignoreUnknownTransition 权威语义（钉死）：true 时，当前状态下没有任何迁移匹配收到的事件，\n" +
  "StateMachine.doTransit 静默吞没该事件（状态不变）；false 时抛出\n" +
  "ERR_FSM_STATE_NO_TRANSITION_FOR_EVENT。该语义的证明工具链消费契约（E1 守卫完全/E2 死迁移\n" +
  "在吞没配置下的降级分型）与 nop-app-kms 仓 docs/design/fsm-proof-toolchain.md §6 互引一致，\n" +
  "两处任一变更必须同步复核另一处。\n" +
  "-->\n" +
  "<state-machine initial=\"!var-name\" stateProp=\"string\" ignoreUnknownTransition=\"!boolean=false\"\n" +
  "               stateValueType=\"std-data-type\"\n" +
  "               xdef:name=\"StateMachineModel\" xdef:bean-package=\"io.nop.fsm.model\" messageTypeProp=\"string\"\n" +
  "               x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  ">\n" +
  "    <!-- IEvalScope中可以访问的变量。\n" +
  "         值集声明约定（WI16 钉死）：可选属性 valueSet（csv-set，逗号分隔字面量集合）为该变量\n" +
  "         声明有限值集。装载后形态为 Set<String>（StateMachineVarModel.getValueSet()），\n" +
  "         证明工具链（domain-resolver）按此形态把变量识别为有限枚举域并参与守卫可判定性枚举；\n" +
  "         fsm 运行时本身不做值集校验（运行时校验如需要，另行立项）。不使用 std-domain enum\n" +
  "         改写 type：enum 域的选项集在 xdef 层静态钉死，无法表达逐实例（逐模型文件）的选项集。\n" +
  "         守卫字面量反推值集不权威，工具链禁用。 -->\n" +
  "    <var name=\"!var-name\" type=\"generic-type\" displayName=\"string\" xdef:name=\"StateMachineVarModel\"\n" +
  "         valueSet=\"csv-set\" mandatory=\"!boolean=false\" xdef:unique-attr=\"name\">\n" +
  "        <defaultExpr>xpl</defaultExpr>\n" +
  "        <schema xdef:ref=\"../schema/schema.xdef\"/>\n" +
  "    </var>\n" +
  "\n" +
  "    <!--\n" +
  "       @id 为了简化设计，状态的id在整个状态机内部唯一，即子状态的id也不能和父状态id重复。\n" +
  "       @stateValue state的id为字符串形式，但是保存到数据库中的实体状态字段可能是整数值，通过stateValue可以指定对应的保存到数据库中的值。\n" +
  "       @initial 当状态为复合状态，具有嵌套结构时，initial指定初始进入的子状态的id\n" +
  "       @final 是否为结束状态。如果是，则进入此状态会导致子状态机退出。\n" +
  "       @onDone 子状态机成功执行完毕后会触发跳转，这里指定跳转到的目标状态\n" +
  "       @onError 子状态执过程中出现异常时，父状态机可以捕获异常，跳转到指定状态\n" +
  "       -->\n" +
  "    <xdef:define xdef:name=\"StateModel\" id=\"!var-name\" displayName=\"string\" stateValue=\"#any\"\n" +
  "                 initial=\"var-name\" final=\"!boolean=false\"\n" +
  "                 onDone=\"var-name\" onError=\"var-name\">\n" +
  "        <description>string</description>\n" +
  "\n" +
  "        <!--\n" +
  "        进入本状态时执行的action的列表\n" +
  "        -->\n" +
  "        <entry>csv-set</entry>\n" +
  "\n" +
  "        <!--\n" +
  "        退出本状态时执行的action的列表\n" +
  "        -->\n" +
  "        <exit>csv-set</exit>\n" +
  "\n" +
  "        <!--\n" +
  "        进入state时启动activity，离开state时停止activity\n" +
  "        -->\n" +
  "        <activities>csv-set</activities>\n" +
  "\n" +
  "        <!--\n" +
  "            XPL域选用规则（本模型统一约定）：\n" +
  "            - xpl-predicate：布尔守卫表达式，无参数，从IEvalScope读状态机变量。编译到IEvalPredicate\n" +
  "              （FilterBeanExpressionCompiler），可降级为结构化filter bean，保持守卫可分析/可翻译。用于 when。\n" +
  "            - xpl：无值动作（语句序列），编译到IEvalAction。用于 invoke、on-entry、on-exit。\n" +
  "            - xpl-fn:(参数)=>返回类型：带签名函数，编译到IEvalFunction，按声明签名注入实参。\n" +
  "              用于 handle-error、invoke-action、message-type-getter 等需要参数的回调。\n" +
  "            不要把三者混用：守卫统一为xpl-fn会失去谓词的结构化编译路径；无参动作写xpl-fn是纯仪式。\n" +
  "\n" +
  "            @event 事件的名称。规定了如下特殊的名称：always表示自动触发，不需要收到事件。 *表示任意事件都导致触发。\n" +
  "\n" +
  "            event类型为任意字符串（非标识符域）：它是运行时的匹配值而非delta键，且经常由message-type-getter\n" +
  "            根据外部消息类型动态拼接（如 'send_' + msg.type），来源命名习惯不可控。业务事件命名建议统一采用\n" +
  "            模块前缀_动作风格（如 card_overdue、card_chargeoff），下划线是var-name中唯一合法的分隔符，\n" +
  "            这样transition按 <event>_<target> 规范化命名id时风格保持一致。\n" +
  "            孤儿事件（没有任何外部触发点会发出的事件）的检查属于语义校验，由StateMachineValidator等运行时\n" +
  "            校验器负责，不在schema层约束。\n" +
  "\n" +
  "            @id 迁移的标识符，必填，无缺省值。必须显式设置且在状态机内全局唯一，delta定制和工具链均按id定位迁移。\n" +
  "            因此同一个状态中存在多条相同event的迁移（guard守卫分流）时，每一条都必须有不同的id。\n" +
  "            id类型为var-name：Java标识符字符集去掉\u{24}，即以字母或下划线开头（中文等Unicode字母亦可），\n" +
  "            后续为字母/数字/下划线；不支持-、.、/等分隔符。命名建议 <event>_<target>（snake_case）或业务语义camelCase，\n" +
  "            与state的id采用同一字符集规则。\n" +
  "\n" +
  "            @target 迁移到的目标状态。如果internal为true，则表示迁移到内部状态，不会触发entry/exit。如果target为空，则表示保持当前状态只触发监听器\n" +
  "            target直接写目标状态的全局id（状态id在整个状态机内唯一），不支持../或#等相对路径形式。\n" +
  "            @after 语义钉死（声明层，不实现）：本 schema 预留\"时间迁移\"语义——声明形如\n" +
  "            after=\"duration\" 的迁移表示\"进入当前状态后经过指定时长仍未被其他事件迁出，则触发本迁移\"\n" +
  "            （与 XState after / SCXML delay 一致的时间迁移意图）。当前 nop-fsm 运行时不实现 after，\n" +
  "            schema 亦不声明 after 属性；检查器（proof toolchain）遇到 after 声明一律标 unsupported\n" +
  "            （不冒充可判定），运行时实现另行立项。后续若立项实现，需先修订本 schema（plan-first）\n" +
  "            并同步复核 nop-app-kms docs/design/fsm-proof-toolchain.md §10 的对应登记。\n" +
  "            @in 判断当前状态是否为指定状态。格式符合xstate的约定，例如 in=\"#closed\"。 #表示从根路径开始\n" +
  "            @actions 迁移到目标状态之后执行的action的列表\n" +
  "        -->\n" +
  "        <transition xdef:name=\"StateTransitionModel\" id=\"!var-name\" xdef:unique-attr=\"id\" event=\"!string\"\n" +
  "                    in=\"string\"\n" +
  "                    target=\"var-name\" internal=\"!boolean=false\" actions=\"csv-set\">\n" +
  "            <description>string</description>\n" +
  "            <when>xpl-predicate</when>\n" +
  "\n" +
  "            <!--\n" +
  "            在迁移到目标状态之前执行\n" +
  "            -->\n" +
  "            <invoke>xpl</invoke>\n" +
  "\n" +
  "        </transition>\n" +
  "\n" +
  "        <!-- 子状态 -->\n" +
  "        <state id=\"!var-name\" xdef:unique-attr=\"id\" xdef:ref=\"StateModel\"/>\n" +
  "\n" +
  "        <!-- invariant 登记面约定（WI16 钉死）：meta 保留键 \"invariants\" 约定为状态/状态机级\n" +
  "             不变量声明容器（xjson-map 内数组字段，逐条含 id/description 与断言表达式）。\n" +
  "             本 schema 不新增 invariant 子元素（零结构变更）；fsm 运行时不消费 meta.invariants，\n" +
  "             其消费方为证明工具链（kms semantics 封闭键扩展，后续 WI）与人工审计。 -->\n" +
  "        <meta>xjson-map</meta>\n" +
  "\n" +
  "        <!-- 进入状态时触发的监听函数 -->\n" +
  "        <on-entry>xpl</on-entry>\n" +
  "\n" +
  "        <!-- 离开状态时触发的监听函数 -->\n" +
  "        <on-exit>xpl</on-exit>\n" +
  "\n" +
  "        <!--\n" +
  "        状态迁移出现异常时触发的监听函数。如果返回true，则认为异常已经被处理，不对外抛出异常\n" +
  "        -->\n" +
  "        <handle-error>xpl-fn:(err,ctx)=>boolean</handle-error>\n" +
  "\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <state id=\"!var-name\" xdef:unique-attr=\"id\" xdef:ref=\"StateModel\"/>\n" +
  "\n" +
  "    <!-- 进入状态时触发的监听函数 -->\n" +
  "    <on-entry>xpl</on-entry>\n" +
  "\n" +
  "    <!-- 离开状态时触发的监听函数 -->\n" +
  "    <on-exit>xpl</on-exit>\n" +
  "\n" +
  "    <!--\n" +
  "    状态迁移出现异常时触发的监听函数。如果返回true，则认为异常已经被处理，不对外抛出异常\n" +
  "    -->\n" +
  "    <handle-error>xpl-fn:(err,ctx)=>boolean</handle-error>\n" +
  "\n" +
  "    <!-- 根级 meta 与状态级 meta 同约定：保留键 \"invariants\" 为不变量声明容器（见 StateModel 内注释）。 -->\n" +
  "    <meta>xjson-map</meta>\n" +
  "\n" +
  "    <invoke-action>xpl-fn:(action)=>any</invoke-action>\n" +
  "\n" +
  "    <!-- 接收到消息对象后可以根据得到消息类型，然后再结合prefix（如`send_`和`recv_`）得到用于触发StateMachine的event -->\n" +
  "    <message-type-getter>xpl-fn:(message)=>string</message-type-getter>\n" +
  "\n" +
  "</state-machine>\n" +
  ""

///|
///文本常量 xdef_text_55
let xdef_text_55 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "\n" +
  "<!--\n" +
  "  每个业务模型(bizModel)必须关联一个对象模型(objMeta)。BizModel作为后端模型，只返回json, 不允许输出文本， 不包含具体界面实现\n" +
  "  @wfName BizModel可以选择关联一个工作流定义(Workflow)\n" +
  "  @metaDir 根据传入的bizType参数，可以在metaDir目录下动态查找关联的objMeta模型。\n" +
  "  @graphql:base 逗号分隔的biz模型列表，例如crud，表示直接继承CrudBizModel模型中的所有方法\n" +
  "-->\n" +
  "<biz xdef:default-extends=\"/nop/core/defaults/default.xbiz\" wfName=\"string\" metaDir=\"v-path\"\n" +
  "     xdef:bean-package=\"io.nop.biz.model\" xdef:name=\"BizModel\" xdef:check-ns=\"graphql,task,bo\" xmlns:graphql=\"graphql\"\n" +
  "     x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "     graphql:base=\"csv-set\" xmlns:task=\"task\" tagSet=\"csv-set\" xmlns:bo=\"bo\"\n" +
  ">\n" +
  "    <implements>generic-type-list</implements>\n" +
  "\n" +
  "    <!-- 可以强制禁用BizModel(包括Java中定义的方法)中的某些Action。缺省情况下平台会提供大量的操作，有可能从安全角度考虑需要缩小范围 -->\n" +
  "    <disabledActions>word-set</disabledActions>\n" +
  "\n" +
  "    <!-- 如果非空，则只有明确允许的action才对外暴露 -->\n" +
  "    <inheritActions>word-set</inheritActions>\n" +
  "\n" +
  "    <actions xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:bean-child-name=\"action\"\n" +
  "             xdef:bean-body-type=\"List&lt;io.nop.biz.model.BizActionModel>\">\n" +
  "        <!--\n" +
  "          @executor executor + \"Executor\"为BeanLoader中的bean的id, 用于控制异步执行时的分组\n" +
  "          @timeout 异步执行时的超时时间\n" +
  "          @async 是否异步调用。如果是异步调用，则返回CompletionStage。return部分描述的是异步返回的数据的类型\n" +
  "          @idempotent 多次执行不会产生不同的结果\n" +
  "        -->\n" +
  "        <query xdef:name=\"BizActionModel\" name=\"!string\" displayName=\"string\"\n" +
  "               executor=\"string\" bizSequential=\"!boolean=false\" task:name=\"string\" task:version=\"long\" task:path=\"string\"\n" +
  "               timeout=\"long\" disabled=\"!boolean=false\" idempotent=\"!boolean=false\" safe=\"!boolean=false\"\n" +
  "               async=\"!boolean=false\" xdef:bean-tag-prop=\"type\" argsNormalizer=\"bean-name\">\n" +
  "\n" +
  "            <auth xdef:ref=\"../schema/auth.xdef\"/>\n" +
  "\n" +
  "            <!--\n" +
  "              @transactional 是否自动打开事务\n" +
  "            -->\n" +
  "            <txn transactional=\"boolean\" txnGroup=\"string\" xdef:name=\"BizTxnModel\"\n" +
  "                 propagation=\"enum:io.nop.api.core.annotations.txn.TransactionPropagation\"/>\n" +
  "\n" +
  "            <tcc confirmMethod=\"var-name\" cancelMethod=\"!var-name\" xdef:name=\"BizTccModel\"/>\n" +
  "\n" +
  "            <maker-checker tryMethod=\"var-name\" cancelMethod=\"var-name\" xdef:name=\"BizMakerCheckerModel\"/>\n" +
  "\n" +
  "            <!--\n" +
  "             是否缓存action调用结果\n" +
  "            -->\n" +
  "            <cache cacheName=\"string\" cacheKeyExpr=\"expr\" xdef:name=\"BizCacheModel\"/>\n" +
  "\n" +
  "            <cache-evicts xdef:body-type=\"list\">\n" +
  "                <cache-evict cacheName=\"string\" cacheKeyExpr=\"expr\" xdef:name=\"BizCacheEvictModel\"/>\n" +
  "            </cache-evicts>\n" +
  "\n" +
  "            <arg xdef:name=\"BizActionArgModel\" name=\"!var-name\" mandatory=\"!boolean=false\"\n" +
  "                 displayName=\"string\" xdef:unique-attr=\"name\" type=\"generic-type\" graphql:type=\"string\"\n" +
  "                 kind=\"enum:io.nop.api.core.annotations.biz.BizActionArgKind\">\n" +
  "                <description>string</description>\n" +
  "                <defaultExpr>xpl</defaultExpr>\n" +
  "                <schema xdef:ref=\"../schema/schema.xdef\"/>\n" +
  "            </arg>\n" +
  "\n" +
  "            <return xdef:name=\"BizReturnModel\" name=\"string\" mandatory=\"!boolean=false\" type=\"generic-type\"\n" +
  "                    graphql:type=\"string\">\n" +
  "                <schema xdef:ref=\"../schema/schema.xdef\"/>\n" +
  "            </return>\n" +
  "\n" +
  "            <source>xpl</source>\n" +
  "        </query>\n" +
  "\n" +
  "        <mutation name=\"!string\" xdef:ref=\"BizActionModel\" bo:triggerStateChange=\"!boolean=false\"/>\n" +
  "\n" +
  "        <subscription name=\"!string\" xdef:ref=\"BizActionModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        内部函数，不对外暴露为graphql操作\n" +
  "        -->\n" +
  "        <action name=\"!string\" xdef:ref=\"BizActionModel\"/>\n" +
  "    </actions>\n" +
  "\n" +
  "    <loaders xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <loader name=\"!string\" xdef:name=\"BizLoaderModel\" disabled=\"!boolean=false\" autoCreateField=\"!boolean=false\"\n" +
  "                argsNormalizer=\"bean-name\">\n" +
  "            <auth xdef:ref=\"../schema/auth.xdef\"/>\n" +
  "\n" +
  "            <!--\n" +
  "              是否缓存action调用结果\n" +
  "             -->\n" +
  "            <cache xdef:ref=\"BizCacheModel\"/>\n" +
  "\n" +
  "            <arg xdef:ref=\"BizActionArgModel\" name=\"!var-name\" xdef:unique-attr=\"name\"/>\n" +
  "\n" +
  "            <return xdef:ref=\"BizReturnModel\"/>\n" +
  "\n" +
  "            <source>xpl</source>\n" +
  "        </loader>\n" +
  "    </loaders>\n" +
  "\n" +
  "    <interceptors xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <interceptor name=\"!string\" xdef:name=\"BizInterceptorModel\" order=\"!int=100\"\n" +
  "                     forAnnotations=\"class-name-set\" forMethods=\"word-set\">\n" +
  "            <source>xpl</source>\n" +
  "        </interceptor>\n" +
  "    </interceptors>\n" +
  "\n" +
  "    <state-machine xdef:ref=\"state-machine.xdef\"/>\n" +
  "\n" +
  "    <observes xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <!--\n" +
  "          监听全局EventBus上的event。当执行BizModel的action时会触发event, 此时from=bizObjName,event=actionId\n" +
  "        -->\n" +
  "        <observe xdef:name=\"BizObserveModel\" id=\"!string\" from=\"!string\" eventPattern=\"!string\">\n" +
  "            <source>xpl</source>\n" +
  "        </observe>\n" +
  "    </observes>\n" +
  "</biz>"

///|
///文本常量 xdef_text_56
let xdef_text_56 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<config xdef:bean-package=\"io.nop.config.model\" x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "        xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <vars xdef:body-type=\"map\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "          @inheritFrom 如果变量未被明确设置，则依次检查这里的变量列表，试图从中获取一个缺省值。\n" +
  "        -->\n" +
  "        <var name=\"!conf-name\" valueType=\"std-data-type\" displayName=\"string\"\n" +
  "             since=\"string\" internal=\"boolean\" deprecated=\"boolean\"\n" +
  "             defaultValue=\"any\" inheritFrom=\"csv-set\"\n" +
  "             xdef:name=\"ConfigVarModel\"\n" +
  "        >\n" +
  "            <description>string</description>\n" +
  "\n" +
  "            <!-- 嵌套定义 -->\n" +
  "            <vars xdef:body-type=\"map\" xdef:key-attr=\"name\">\n" +
  "                <var name=\"!conf-name\" xdef:ref=\"ConfigVarModel\"/>\n" +
  "            </vars>\n" +
  "        </var>\n" +
  "    </vars>\n" +
  "</config>"

///|
///文本常量 xdef_text_57
let xdef_text_57 : String = "<convert x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "         xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "         xdef:name=\"ConvertConfig\" xdef:bean-package=\"io.nop.converter.config\">\n" +
  "\n" +
  "    <builders xdef:body-type=\"list\" xdef:key-attr=\"fileType\">\n" +
  "        <builder xdef:name=\"ConvertBuilderConfig\"\n" +
  "                 fileType=\"!file-type\" class=\"!class-name\" optional=\"!boolean=false\"/>\n" +
  "    </builders>\n" +
  "\n" +
  "    <converters xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <converter xdef:name=\"ConvertConverterConfig\" optional=\"!boolean=false\"\n" +
  "                   id=\"!string\" from=\"!file-type\" to=\"!file-type\" class=\"!class-name\"/>\n" +
  "    </converters>\n" +
  "\n" +
  "</convert>"

///|
///文本常量 xdef_text_58
let xdef_text_58 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--\n" +
  "    凭证类型元模型定义。用于校验和编辑器支持。\n" +
  "\n" +
  "    注意：本 xdef 不声明 xdef:bean-package —— CredentialType 模型在 nop-credential-api 中手写，\n" +
  "    以保持 api 模块轻量（无 codegen 依赖）。本 schema 仅用于结构校验和编辑器辅助。\n" +
  "\n" +
  "    根元素 credential-type 描述一种凭证类型（如 openai-api-key、generic-secret），\n" +
  "    其 fields/field 子元素声明该类型凭证的字段集合（用于动态表单渲染与脱敏判定）。\n" +
  "\n" +
  "    authType 取值域（W9 二期收敛）：none | apiKey | basic | oauth2。\n" +
  "    authType=oauth2 时必须声明 <oauth2> 元数据（authorizationEndpoint/tokenEndpoint 必填，\n" +
  "    scopes/refreshWindowSeconds 可选）；非 oauth2 类型不得声明 <oauth2>（registry 层拒绝）。\n" +
  "    accessToken/refreshToken/expiresAt/tokenType/scope 五个字段名为引擎保留名，\n" +
  "    类型文件 fields 不得占用（registry 层拒绝）。\n" +
  "-->\n" +
  "<credential-type x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 xdef:name=\"CredentialTypeModel\"\n" +
  "                 name=\"!string\" version=\"string\" displayName=\"string\"\n" +
  "                 authType=\"!enum:none|apiKey|basic|oauth2\" testUrl=\"string\" testAuth=\"string\">\n" +
  "\n" +
  "    <!--\n" +
  "    字段集合。每个 field 描述凭证的一个字段（如 apiKey、orgId、secret）。\n" +
  "    @type 枚举：string | password | number | select | boolean | textarea\n" +
  "    @sensitive 为 true 的字段在 mask() 时以 **** 替换，不可见于明文边界之外\n" +
  "    -->\n" +
  "    <fields xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <field name=\"!string\" label=\"string\" type=\"string\" sensitive=\"boolean\"\n" +
  "               defaultValue=\"string\" required=\"boolean\"\n" +
  "               xdef:name=\"CredentialFieldModel\" xdef:unique-attr=\"name\"/>\n" +
  "    </fields>\n" +
  "\n" +
  "    <!--\n" +
  "    OAuth 2.0 应用元数据（仅 authType=oauth2 可声明，元素本身可选——是否必须由 registry 校验）。\n" +
  "    authorizationEndpoint/tokenEndpoint 必填；scopes 为空格分隔的授权范围；\n" +
  "    refreshWindowSeconds 为惰性刷新窗口（距 expiresAt 剩余秒数，缺省由引擎配置提供）。\n" +
  "    -->\n" +
  "    <oauth2 xdef:name=\"CredentialOAuth2MetadataModel\"\n" +
  "            authorizationEndpoint=\"!string\" tokenEndpoint=\"!string\"\n" +
  "            scopes=\"string\" refreshWindowSeconds=\"int\"/>\n" +
  "\n" +
  "</credential-type>\n" +
  ""

///|
///文本常量 xdef_text_59
let xdef_text_59 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "用于描述系统内置的数据权限规则\n" +
  "-->\n" +
  "<data-auth xdef:bean-package=\"io.nop.auth.core.model\" xdef:name=\"DataAuthModel\" x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "           xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!-- 动态确定角色 -->\n" +
  "    <role-decider>xpl</role-decider>\n" +
  "\n" +
  "    <objs xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "\n" +
  "        <obj name=\"!var-name\" displayName=\"string\" xdef:name=\"ObjDataAuthModel\">\n" +
  "\n" +
  "            <!-- 动态确定角色，如果返回结果非空，则它将取代IUserContext上的角色设置 -->\n" +
  "            <role-decider>xpl</role-decider>\n" +
  "\n" +
  "            <role-auths xdef:body-type=\"list\" xdef:key-attr=\"id\" xdef:order-attr=\"priority\">\n" +
  "                <!--\n" +
  "                @roleIds [角色id] 哪些角色会应用这个权限条目\n" +
  "                @priority [权限规则优先级] 如果一个用户存在多个角色，则按照优先级高的权限约束规则执行。\n" +
  "                    如果多个规则具有相同优先级，则只执行第一条匹配的过滤规则\n" +
  "                -->\n" +
  "                <role-auth id=\"!string\" roleIds=\"!csv-set\" priority=\"!int=100\"\n" +
  "                           xdef:name=\"RoleDataAuthModel\">\n" +
  "                    <description>string</description>\n" +
  "\n" +
  "                    <!-- 动态判断是否应用该权限条目 -->\n" +
  "                    <when>xpl-predicate</when>\n" +
  "\n" +
  "                    <!--\n" +
  "                    检查单个实体是否满足数据权限要求\n" +
  "                    -->\n" +
  "                    <check>xpl-predicate</check>\n" +
  "\n" +
  "                    <!--\n" +
  "                    增加数据权限过滤条件，例如 <eq name=\"internal\" value=\"0\" />\n" +
  "                    -->\n" +
  "                    <filter>xpl-node</filter>\n" +
  "                </role-auth>\n" +
  "            </role-auths>\n" +
  "        </obj>\n" +
  "\n" +
  "    </objs>\n" +
  "\n" +
  "</data-auth>"

///|
///文本常量 xdef_text_60
let xdef_text_60 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "数据库迁移元模型定义（Database Migration Meta-Model Definition）\n" +
  "\n" +
  "设计理念：\n" +
  "1. 类似 Flyway 的易用性：每个变更一个文件，文件名包含版本号\n" +
  "2. 类似 Liquibase 的数据库无关性：使用抽象的变更类型，支持多数据库方言\n" +
  "3. 契合 Nop 平台：使用 xdef 元模型，支持 Delta 定制\n" +
  "\n" +
  "文件命名规范：\n" +
  "- 版本化迁移：V{version}__{description}.migration.xml\n" +
  "  示例：V1.0.0__create_user_table.migration.xml\n" +
  "- 可重复迁移：R__{description}.migration.xml\n" +
  "  示例：R__create_statistics_view.migration.xml\n" +
  "\n" +
  "版本号格式：主版本.次版本.补丁版本（如 1.0.0, 1.0.1, 1.1.0）\n" +
  "执行顺序：按版本号排序，从小到大依次执行\n" +
  "\n" +
  "@version 迁移版本号（必须符合语义化版本规范）\n" +
  "@description 迁移描述\n" +
  "@author 作者\n" +
  "@type v1 的用户声明类型，已废弃：类型由文件名前缀推导（V=versioned，R=repeatable）。\n" +
  "      仍接受声明，但必须与文件名推导值一致，冲突即失败（strict 与 legacy 相同）。\n" +
  "@runOn 运行时机：ON_CHANGE（缺省：未应用或校验和变化时执行）| NEVER（跳过）| ALWAYS（每次执行；\n" +
  "       仅当全部变更为可重放或迁移可重复时允许，校验由计划器负责）\n" +
  "@failOnError 失败时是否抛出异常停止迁移\n" +
  "@ignore 是否忽略此迁移（用于临时禁用某个迁移）\n" +
  "-->\n" +
  "<migration x:schema=\"/nop/schema/xdef.xdef\" \n" +
  "           xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "           xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "           xdef:name=\"DbMigrationModel\" \n" +
  "           xdef:bean-package=\"io.nop.db.migration.model\"\n" +
  "           xdef:bean-extends-type=\"io.nop.xlang.xdsl.AbstractDslModel\"\n" +
  "           version=\"!string\"\n" +
  "           description=\"string\"\n" +
  "           author=\"string\"\n" +
  "           type=\"~string\"\n" +
  "           runOn=\"enum:io.nop.db.migration.RunOnChange\"\n" +
  "           failOnError=\"!boolean=true\"\n" +
  "           ignore=\"!boolean=false\">\n" +
  "\n" +
  "    <comment>string</comment>\n" +
  "\n" +
  "    <!--\n" +
  "    前置条件模型（Preconditions）\n" +
  "\n" +
  "    可嵌套的 and / or / not 树，叶子为类型化条件。每个节点都有全局唯一 id 与可选 onFail\n" +
  "    （HALT 缺省 / CONTINUE / MARK_RAN / WARN）；容器的 onFail 是后代缺省值。新属性一律不写\n" +
  "    xdef 缺省值：解析后为 null，运行期解析为 HALT。\n" +
  "\n" +
  "    <preconditions> 保持 List 形状。块级 onFail 不是 xdef 属性：MigrationFileScanner 在\n" +
  "    raw XNode 阶段读取它并合成为一棵根 and 节点（保留 id __preconditions_root__），因此\n" +
  "    不需要 wrapper 对象。块级 onFail 只承载缺省动作，合成根豁免 and 的「至少 2 个子条件」\n" +
  "    要求（单子条件合法；零子条件是模型错误）。\n" +
  "\n" +
  "    未知属性不报错：按平台 XDSL 语义进入模型的 ext props（xdef:unknown-attr），前置条件\n" +
  "    求值不消费它们。未知元素与未知枚举值仍由 xdef 解析期拒绝。\n" +
  "    -->\n" +
  "    <preconditions xdef:body-type=\"list\"\n" +
  "                   xdef:key-attr=\"id\"\n" +
  "                   xdef:bean-sub-type-prop=\"type\"\n" +
  "                   xdef:bean-child-name=\"precondition\"\n" +
  "                   xdef:bean-body-type=\"List&lt;io.nop.db.migration.model.DbPreconditionModel>\">\n" +
  "        <!--\n" +
  "        逻辑与：全部子条件满足时成立。至少 2 个子条件（块级 onFail 合成的根除外）。\n" +
  "        @id 树内全局唯一\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <and xdef:name=\"AndPrecondition\"\n" +
  "             xdef:ref=\"PreconditionNodeModel\"\n" +
  "             xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "             xdef:body-type=\"list\"\n" +
  "             xdef:bean-body-type=\"List&lt;io.nop.db.migration.model.DbPreconditionModel>\"\n" +
  "             xdef:bean-body-prop=\"preconditions\"\n" +
  "             id=\"!string\"\n" +
  "             onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "             xdef:unknown-attr=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        逻辑或：任一子条件满足时成立。至少 2 个子条件。\n" +
  "        @id 树内全局唯一\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <or xdef:name=\"OrPrecondition\"\n" +
  "            xdef:ref=\"PreconditionNodeModel\"\n" +
  "            xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "            xdef:body-type=\"list\"\n" +
  "            xdef:bean-body-type=\"List&lt;io.nop.db.migration.model.DbPreconditionModel>\"\n" +
  "            xdef:bean-body-prop=\"preconditions\"\n" +
  "            id=\"!string\"\n" +
  "            onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "            xdef:unknown-attr=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        逻辑非：恰好 1 个子条件。\n" +
  "        @id 树内全局唯一\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <not xdef:name=\"NotPrecondition\"\n" +
  "             xdef:ref=\"PreconditionNodeModel\"\n" +
  "             xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "             xdef:body-type=\"list\"\n" +
  "             xdef:bean-body-type=\"List&lt;io.nop.db.migration.model.DbPreconditionModel>\"\n" +
  "             xdef:bean-body-prop=\"preconditions\"\n" +
  "             id=\"!string\"\n" +
  "             onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "             xdef:unknown-attr=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        检查表是否存在\n" +
  "        @tableName 表名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        @expect 期望结果：EXISTS | NOT_EXISTS（缺省按 EXISTS 解释）\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <tableExists xdef:name=\"TableExistsPrecondition\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "                     id=\"!string\"\n" +
  "                     tableName=\"!string\"\n" +
  "                     schemaName=\"string\"\n" +
  "                     expect=\"enum:io.nop.db.migration.PreconditionExpect\"\n" +
  "                     onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "                     xdef:unknown-attr=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        检查列是否存在\n" +
  "        @tableName 表名\n" +
  "        @columnName 列名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        @expect 期望结果\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <columnExists xdef:name=\"ColumnExistsPrecondition\"\n" +
  "                      xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "                      id=\"!string\"\n" +
  "                      tableName=\"!string\"\n" +
  "                      columnName=\"!string\"\n" +
  "                      schemaName=\"string\"\n" +
  "                      expect=\"enum:io.nop.db.migration.PreconditionExpect\"\n" +
  "                      onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "                      xdef:unknown-attr=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        检查索引是否存在\n" +
  "        @indexName 索引名\n" +
  "        @tableName 表名（可选，某些数据库需要）\n" +
  "        @schemaName 模式名（可选）\n" +
  "        @expect 期望结果\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <indexExists xdef:name=\"IndexExistsPrecondition\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "                     id=\"!string\"\n" +
  "                     indexName=\"!string\"\n" +
  "                     tableName=\"string\"\n" +
  "                     schemaName=\"string\"\n" +
  "                     expect=\"enum:io.nop.db.migration.PreconditionExpect\"\n" +
  "                     onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "                     xdef:unknown-attr=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        检查外键是否存在\n" +
  "        @constraintName 外键约束名\n" +
  "        @tableName 表名（可选）\n" +
  "        @schemaName 模式名（可选）\n" +
  "        @expect 期望结果\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <foreignKeyExists xdef:name=\"ForeignKeyExistsPrecondition\"\n" +
  "                          xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "                          id=\"!string\"\n" +
  "                          constraintName=\"!string\"\n" +
  "                          tableName=\"string\"\n" +
  "                          schemaName=\"string\"\n" +
  "                          expect=\"enum:io.nop.db.migration.PreconditionExpect\"\n" +
  "                          onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "                          xdef:unknown-attr=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        检查视图是否存在\n" +
  "        @viewName 视图名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        @expect 期望结果\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <viewExists xdef:name=\"ViewExistsPrecondition\"\n" +
  "                    xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "                    id=\"!string\"\n" +
  "                    viewName=\"!string\"\n" +
  "                    schemaName=\"string\"\n" +
  "                    expect=\"enum:io.nop.db.migration.PreconditionExpect\"\n" +
  "                    onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "                    xdef:unknown-attr=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        检查序列是否存在\n" +
  "        @sequenceName 序列名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        @expect 期望结果\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <sequenceExists xdef:name=\"SequenceExistsPrecondition\"\n" +
  "                        xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "                        id=\"!string\"\n" +
  "                        sequenceName=\"!string\"\n" +
  "                        schemaName=\"string\"\n" +
  "                        expect=\"enum:io.nop.db.migration.PreconditionExpect\"\n" +
  "                        onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "                        xdef:unknown-attr=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        检查表是否为空（COUNT(*) = 0）；expect=NOT_EXISTS 表达「非空」。\n" +
  "        @tableName 表名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        @expect 期望结果\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <tableIsEmpty xdef:name=\"TableIsEmptyPrecondition\"\n" +
  "                      xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "                      id=\"!string\"\n" +
  "                      tableName=\"!string\"\n" +
  "                      schemaName=\"string\"\n" +
  "                      expect=\"enum:io.nop.db.migration.PreconditionExpect\"\n" +
  "                      onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "                      xdef:unknown-attr=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        检查表行数范围：min <= COUNT(*) <= max（min / max 至少一个）。\n" +
  "        @tableName 表名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        @min 最小行数（含）\n" +
  "        @max 最大行数（含）\n" +
  "        @expect 期望结果\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <rowCount xdef:name=\"RowCountPrecondition\"\n" +
  "                  xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "                  id=\"!string\"\n" +
  "                  tableName=\"!string\"\n" +
  "                  schemaName=\"string\"\n" +
  "                  min=\"long\"\n" +
  "                  max=\"long\"\n" +
  "                  expect=\"enum:io.nop.db.migration.PreconditionExpect\"\n" +
  "                  onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "                  xdef:unknown-attr=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        EQL 只读检查：恰好一条 SELECT，经 IOrmTemplate / IOrmSession 执行；\n" +
  "        至少返回一行时成立。无 ORM 运行时是类型化错误，绝不退回裸 SQL。\n" +
  "        @expect 期望结果\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <eqlCheck xdef:name=\"EqlCheckPrecondition\"\n" +
  "                  xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "                  id=\"!string\"\n" +
  "                  expect=\"enum:io.nop.db.migration.PreconditionExpect\"\n" +
  "                  onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "                  xdef:unknown-attr=\"string\">\n" +
  "            <body>string</body>\n" +
  "        </eqlCheck>\n" +
  "\n" +
  "        <!--\n" +
  "        当前数据库方言是否在集合内（经 DbTypeNames 归一：sqlserver == mssql）。\n" +
  "        @dbTypes 数据库类型集合（逗号分隔）\n" +
  "        @expect 期望结果\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <dbms xdef:name=\"DbmsPrecondition\"\n" +
  "              xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "              id=\"!string\"\n" +
  "              dbTypes=\"csv-set\"\n" +
  "              expect=\"enum:io.nop.db.migration.PreconditionExpect\"\n" +
  "              onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "              xdef:unknown-attr=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        指定 version 的迁移是否已应用（SUCCEEDED 或 MARKED_RAN）。\n" +
  "        @version 迁移版本（可重复迁移用稳定键 R__<description>）\n" +
  "        @expect 期望结果\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <changeSetApplied xdef:name=\"ChangeSetAppliedPrecondition\"\n" +
  "                          xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "                          id=\"!string\"\n" +
  "                          version=\"!string\"\n" +
  "                          expect=\"enum:io.nop.db.migration.PreconditionExpect\"\n" +
  "                          onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "                          xdef:unknown-attr=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        自定义条件检查（XPL）。\n" +
  "        @expect 期望结果\n" +
  "        @onFail 失败动作，缺省 HALT\n" +
  "        -->\n" +
  "        <customCondition xdef:name=\"CustomConditionPrecondition\"\n" +
  "                         xdef:bean-extends-type=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "                         id=\"!string\"\n" +
  "                         expect=\"enum:io.nop.db.migration.PreconditionExpect\"\n" +
  "                         onFail=\"enum:io.nop.db.migration.PreconditionOnFail\"\n" +
  "                         xdef:unknown-attr=\"string\">\n" +
  "            <expression>xpl</expression>\n" +
  "        </customCondition>\n" +
  "    </preconditions>\n" +
  "\n" +
  "    <!--\n" +
  "    前置条件节点联合类型：只作为 and / or / not 的递归引用目标，不是用户可见元素。\n" +
  "    每个别名指向上面唯一的一份节点声明，避免契约漂移；联合的 bean 类型固定为\n" +
  "    DbPreconditionModel，使容器继承正确基类而不是 List。\n" +
  "    -->\n" +
  "    <xdef:define xdef:name=\"PreconditionNodeModel\"\n" +
  "                  xdef:body-type=\"union\"\n" +
  "                  xdef:bean-class=\"io.nop.db.migration.model.DbPreconditionModel\"\n" +
  "                  xdef:bean-sub-type-prop=\"type\"\n" +
  "                  xdef:key-attr=\"id\"\n" +
  "                  xdef:bean-child-name=\"precondition\">\n" +
  "        <and xdef:ref=\"AndPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "        <or xdef:ref=\"OrPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "        <not xdef:ref=\"NotPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "        <tableExists xdef:ref=\"TableExistsPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "        <columnExists xdef:ref=\"ColumnExistsPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "        <indexExists xdef:ref=\"IndexExistsPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "        <foreignKeyExists xdef:ref=\"ForeignKeyExistsPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "        <viewExists xdef:ref=\"ViewExistsPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "        <sequenceExists xdef:ref=\"SequenceExistsPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "        <tableIsEmpty xdef:ref=\"TableIsEmptyPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "        <rowCount xdef:ref=\"RowCountPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "        <eqlCheck xdef:ref=\"EqlCheckPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "        <dbms xdef:ref=\"DbmsPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "        <changeSetApplied xdef:ref=\"ChangeSetAppliedPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "        <customCondition xdef:ref=\"CustomConditionPrecondition\" xdef:unknown-attr=\"string\"/>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <!--\n" +
  "    变更集（Changeset）\n" +
  "    包含一组要执行的数据库变更操作\n" +
  "\n" +
  "    @body-type=list 有序列表，按定义顺序执行\n" +
  "    @bean-sub-type-prop=type 支持多种变更类型的多态\n" +
  "    所有变更模型类都继承 DbChangeModel（携带 id/type），否则解析产物无法进入\n" +
  "    List&lt;DbChangeModel> 类型的 changeset 属性（解析期即 ClassCastException）\n" +
  "    -->\n" +
  "    <changeset xdef:name=\"DbChangeset\"\n" +
  "               xdef:body-type=\"list\"\n" +
  "               xdef:key-attr=\"id\"\n" +
  "               xdef:bean-sub-type-prop=\"type\"\n" +
  "               xdef:bean-child-name=\"change\"\n" +
  "               xdef:bean-body-type=\"List&lt;io.nop.db.migration.model.DbChangeModel>\">\n" +
  "        <!--\n" +
  "        创建表\n" +
  "        @name 表名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        @remark 表注释\n" +
  "        -->\n" +
  "        <createTable xdef:name=\"CreateTableChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "                     name=\"!string\" \n" +
  "                     schemaName=\"string\"\n" +
  "                     remark=\"string\">\n" +
  "            <!--\n" +
  "            列定义\n" +
  "            @name 列名\n" +
  "            @type 列类型（使用 Nop 平台的 stdSqlType）\n" +
  "            @size 列大小（如 VARCHAR(255) 中的 255）\n" +
  "            @decimalDigits 小数位数（如 DECIMAL(10,2) 中的 2）\n" +
  "            @nullable 是否允许 NULL\n" +
  "            @defaultValue 默认值\n" +
  "            @remark 列注释\n" +
  "            @primaryKey 是否为主键\n" +
  "            @autoIncrement 是否自增\n" +
  "            -->\n" +
  "            <columns xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <!--\n" +
  "                缺省值（类型化）：至多声明一个。defaultString 经方言 getStringLiteral 渲染；\n" +
  "                defaultNumeric / defaultBoolean / defaultDate（LocalDate）/ defaultDateTime（LocalDateTime）\n" +
  "                分别按数值、布尔、日期、日期时间字面量渲染。\n" +
  "                defaultValue 是 v1 的**原始 SQL 片段**语义，只允许 legacy 兼容档。\n" +
  "                -->\n" +
  "                <column xdef:name=\"ColumnDefinition\"\n" +
  "                        name=\"!string\" \n" +
  "                        type=\"!std-sql-type\"\n" +
  "                        size=\"int\" \n" +
  "                        decimalDigits=\"int\"\n" +
  "                        nullable=\"!boolean=true\"\n" +
  "                        defaultValue=\"~string\"\n" +
  "                        defaultString=\"string\"\n" +
  "                        defaultNumeric=\"number\"\n" +
  "                        defaultBoolean=\"boolean\"\n" +
  "                        defaultDate=\"date\"\n" +
  "                        defaultDateTime=\"datetime\"\n" +
  "                        remark=\"string\"\n" +
  "                        primaryKey=\"!boolean=false\"\n" +
  "                        autoIncrement=\"!boolean=false\"/>\n" +
  "            </columns>\n" +
  "            \n" +
  "            <!--\n" +
  "            主键约束（可选，也可以在列上直接指定 primaryKey）\n" +
  "            @name 约束名\n" +
  "            @columnNames 主键列名列表（逗号分隔）\n" +
  "            -->\n" +
  "            <primaryKey xdef:name=\"PrimaryKeyConstraint\"\n" +
  "                        name=\"string\" \n" +
  "                        columnNames=\"csv-set\"/>\n" +
  "            \n" +
  "            <!--\n" +
  "            唯一约束\n" +
  "            @name 约束名\n" +
  "            @columnNames 列名列表（逗号分隔）\n" +
  "            -->\n" +
  "            <uniqueConstraint xdef:name=\"UniqueConstraint\"\n" +
  "                              name=\"!string\" \n" +
  "                              columnNames=\"csv-set\"/>\n" +
  "            \n" +
  "            <!--\n" +
  "            外键约束\n" +
  "            @name 约束名\n" +
  "            @columnNames 本表列名列表\n" +
  "            @refTableName 引用表名\n" +
  "            @refColumnNames 引用列名列表\n" +
  "            @onDelete 删除时的动作：CASCADE | SET_NULL | NO_ACTION | RESTRICT\n" +
  "            @onUpdate 更新时的动作：CASCADE | SET_NULL | NO_ACTION | RESTRICT\n" +
  "            -->\n" +
  "            <foreignKey xdef:name=\"ForeignKeyConstraint\"\n" +
  "                        name=\"!string\" \n" +
  "                        columnNames=\"csv-set\"\n" +
  "                        refTableName=\"!string\" \n" +
  "                        refColumnNames=\"csv-set\"\n" +
  "                        refSchemaName=\"string\"\n" +
  "                        onDelete=\"enum:io.nop.db.migration.ForeignKeyAction\"\n" +
  "                        onUpdate=\"enum:io.nop.db.migration.ForeignKeyAction\"/>\n" +
  "        </createTable>\n" +
  "\n" +
  "        <!--\n" +
  "        删除表\n" +
  "        @name 表名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        @cascadeConstraints 是否级联删除约束（某些数据库支持）\n" +
  "        -->\n" +
  "        <dropTable xdef:name=\"DropTableChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "                   name=\"!string\" \n" +
  "                   schemaName=\"string\"\n" +
  "                   cascadeConstraints=\"!boolean=false\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        重命名表\n" +
  "        @oldTableName 旧表名\n" +
  "        @newTableName 新表名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        -->\n" +
  "        <renameTable xdef:name=\"RenameTableChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "                     oldTableName=\"!string\" \n" +
  "                     newTableName=\"!string\"\n" +
  "                     schemaName=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        重命名列\n" +
  "        @tableName 表名\n" +
  "        @columnName 旧列名\n" +
  "        @newColumnName 新列名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        -->\n" +
  "        <renameColumn xdef:name=\"RenameColumnChange\"\n" +
  "                      xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                              id=\"!string\"\n" +
  "                      tableName=\"!string\"\n" +
  "                      columnName=\"!string\"\n" +
  "                      newColumnName=\"!string\"\n" +
  "                      schemaName=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        添加列\n" +
  "        @tableName 表名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        -->\n" +
  "        <addColumn xdef:name=\"AddColumnChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "                   tableName=\"!string\" \n" +
  "                   schemaName=\"string\">\n" +
  "            <columns xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <column xdef:ref=\"ColumnDefinition\"/>\n" +
  "            </columns>\n" +
  "        </addColumn>\n" +
  "\n" +
  "        <!--\n" +
  "        删除列\n" +
  "        @tableName 表名\n" +
  "        @columnName 列名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        -->\n" +
  "        <dropColumn xdef:name=\"DropColumnChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "                    tableName=\"!string\" \n" +
  "                    columnName=\"!string\"\n" +
  "                    schemaName=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        修改列\n" +
  "        newDefault* 与列缺省值同族：newDefaultValue 是 v1 的原始 SQL 片段（仅 legacy），\n" +
  "        其余为类型化 v2 值；至多声明一个。\n" +
  "        @tableName 表名\n" +
  "        @columnName 列名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        @newColumnName 新列名（重命名时使用）\n" +
  "        @newType 新类型\n" +
  "        @newSize 新大小\n" +
  "        @newDecimalDigits 新小数位数\n" +
  "        @newNullable 新的 nullable 设置\n" +
  "        @newDefaultValue 新的默认值\n" +
  "        @newRemark 新的列注释\n" +
  "        -->\n" +
  "        <alterColumn xdef:name=\"AlterColumnChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "                     tableName=\"!string\" \n" +
  "                     columnName=\"!string\"\n" +
  "                     schemaName=\"string\"\n" +
  "                     newColumnName=\"string\"\n" +
  "                     newType=\"std-sql-type\"\n" +
  "                     newSize=\"int\"\n" +
  "                     newDecimalDigits=\"int\"\n" +
  "                     newNullable=\"boolean\"\n" +
  "                     newDefaultValue=\"~string\"\n" +
  "                     newDefaultString=\"string\"\n" +
  "                     newDefaultNumeric=\"number\"\n" +
  "                     newDefaultBoolean=\"boolean\"\n" +
  "                     newDefaultDate=\"date\"\n" +
  "                     newDefaultDateTime=\"datetime\"\n" +
  "                     newRemark=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        创建索引\n" +
  "        @name 索引名\n" +
  "        @tableName 表名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        @unique 是否为唯一索引\n" +
  "        @columnNames 列名列表（逗号分隔）\n" +
  "        -->\n" +
  "        <createIndex xdef:name=\"CreateIndexChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "                     name=\"!string\" \n" +
  "                     tableName=\"!string\"\n" +
  "                     schemaName=\"string\"\n" +
  "                     unique=\"!boolean=false\"\n" +
  "                     columnNames=\"csv-set\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        删除索引\n" +
  "        @name 索引名\n" +
  "        @tableName 表名（某些数据库需要）\n" +
  "        @schemaName 模式名（可选）\n" +
  "        -->\n" +
  "        <dropIndex xdef:name=\"DropIndexChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "                   name=\"!string\" \n" +
  "                   tableName=\"string\"\n" +
  "                   schemaName=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        创建视图\n" +
  "        @name 视图名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        @remark 视图注释\n" +
  "        -->\n" +
  "        <createView xdef:name=\"CreateViewChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "                    name=\"!string\" \n" +
  "                    schemaName=\"string\"\n" +
  "                    remark=\"string\">\n" +
  "            <!--\n" +
  "            视图体：v2 为 EQL SELECT；selectSql 是 v1 的原始 SQL 语义，只允许 legacy 兼容档。\n" +
  "            两者恰好声明一个（由模型校验）。\n" +
  "            -->\n" +
  "            <body>string</body>\n" +
  "            <selectSql xdef:deprecated=\"true\">string</selectSql>\n" +
  "        </createView>\n" +
  "\n" +
  "        <!--\n" +
  "        删除视图\n" +
  "        @name 视图名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        -->\n" +
  "        <dropView xdef:name=\"DropViewChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "                  name=\"!string\" \n" +
  "                  schemaName=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        执行自定义 SQL\n" +
  "        用于数据库特定的操作或复杂的数据迁移\n" +
  "\n" +
  "        @reason 必填（strict）：说明为何使用 SQL 逃生舱；legacy 档可缺省\n" +
  "        @splitStatements 是否按分号分割多条SQL（默认 true）\n" +
  "        @stripComments 是否移除注释（默认 false）\n" +
  "        -->\n" +
  "        <sql xdef:name=\"SqlChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "             reason=\"string\"\n" +
  "             splitStatements=\"!boolean=true\"\n" +
  "             stripComments=\"!boolean=false\">\n" +
  "            <!--\n" +
  "            标准SQL（与数据库无关）\n" +
  "            -->\n" +
  "            <body>string</body>\n" +
  "            \n" +
  "            <!--\n" +
  "            数据库特定的SQL\n" +
  "            @dbType 数据库类型（取值为 nop-dao 方言名）：mysql | mariadb | postgresql | oracle | mssql | h2 等。\n" +
  "            兼容别名 sqlserver（等价于 mssql）\n" +
  "            -->\n" +
  "            <dbSpecific xdef:body-type=\"list\" xdef:key-attr=\"dbType\">\n" +
  "                <sql xdef:name=\"DbSpecificSql\" dbType=\"!string\">\n" +
  "                    <body>string</body>\n" +
  "                </sql>\n" +
  "            </dbSpecific>\n" +
  "        </sql>\n" +
  "\n" +
  "        <!--\n" +
  "        插入数据\n" +
  "        @tableName 表名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        -->\n" +
  "        <insert xdef:name=\"InsertDataChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "                tableName=\"!string\" \n" +
  "                schemaName=\"string\">\n" +
  "            <columns xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <column xdef:name=\"InsertColumnModel\" name=\"!string\" value=\"string\" valueNumeric=\"number\" valueBoolean=\"boolean\" valueDate=\"date\"/>\n" +
  "            </columns>\n" +
  "        </insert>\n" +
  "\n" +
  "        <!--\n" +
  "        更新数据\n" +
  "        @tableName 表名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        -->\n" +
  "        <update xdef:name=\"UpdateDataChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "                tableName=\"!string\" \n" +
  "                schemaName=\"string\">\n" +
  "            <columns xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <column xdef:name=\"UpdateColumnModel\" name=\"!string\" value=\"string\" valueNumeric=\"number\" valueBoolean=\"boolean\" valueDate=\"date\"/>\n" +
  "            </columns>\n" +
  "            <!-- where 是 EQL 布尔谓词（v2）；legacy 档允许 SQL 文本按 UNSAFE_SQL 处置 -->\n" +
  "            <where>string</where>\n" +
  "        </update>\n" +
  "\n" +
  "        <!--\n" +
  "        删除数据\n" +
  "        @tableName 表名\n" +
  "        @schemaName 模式名（可选）\n" +
  "        -->\n" +
  "        <delete xdef:name=\"DeleteDataChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "                tableName=\"!string\" \n" +
  "                schemaName=\"string\">\n" +
  "            <!-- where 是 EQL 布尔谓词（v2）；legacy 档允许 SQL 文本按 UNSAFE_SQL 处置 -->\n" +
  "            <where>string</where>\n" +
  "        </delete>\n" +
  "\n" +
  "        <!--\n" +
  "        自定义变更（使用 XPL 脚本实现）\n" +
  "        用于实现复杂的迁移逻辑\n" +
  "        -->\n" +
  "        <customChange xdef:name=\"CustomChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                      id=\"!string\">\n" +
  "            <implementation>xpl</implementation>\n" +
  "        </customChange>\n" +
  "\n" +
  "        <!-- v1 别名：custom 等价于 customChange，只允许 legacy 兼容档 -->\n" +
  "        <custom xdef:ref=\"CustomChange\" xdef:deprecated=\"true\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        执行一条 EQL DML（insert / upsert / update / delete）。\n" +
  "        拒绝 select 与 DDL；恰好一条语句；不得是事务控制语句。\n" +
  "        经 IOrmTemplate / IOrmSession 执行（无 ORM 运行时的入口在计划阶段拒绝）。\n" +
  "        -->\n" +
  "        <eql xdef:name=\"EqlChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                      id=\"!string\">\n" +
  "            <body>string</body>\n" +
  "        </eql>\n" +
  "\n" +
  "        <!--\n" +
  "        数据库类型过滤\n" +
  "        只有在指定的数据库类型上才执行子变更\n" +
  "        @dbTypes 数据库类型列表（逗号分隔）\n" +
  "        -->\n" +
  "        <dbTypeFilter xdef:name=\"DbTypeFilterChange\"\n" +
  "                     xdef:bean-extends-type=\"io.nop.db.migration.model.DbChangeModel\"\n" +
  "                             id=\"!string\"\n" +
  "                      dbTypes=\"csv-set\">\n" +
  "            <changes xdef:body-type=\"list\" xdef:key-attr=\"id\"\n" +
  "                     xdef:bean-sub-type-prop=\"type\"\n" +
  "                     xdef:bean-child-name=\"change\"\n" +
  "                     xdef:bean-body-type=\"List&lt;io.nop.db.migration.model.DbChangeModel>\">\n" +
  "                <!-- 递归引用所有变更类型 -->\n" +
  "                <createTable xdef:ref=\"CreateTableChange\"/>\n" +
  "                <dropTable xdef:ref=\"DropTableChange\"/>\n" +
  "                <renameTable xdef:ref=\"RenameTableChange\"/>\n" +
  "                <renameColumn xdef:ref=\"RenameColumnChange\"/>\n" +
  "                <addColumn xdef:ref=\"AddColumnChange\"/>\n" +
  "                <dropColumn xdef:ref=\"DropColumnChange\"/>\n" +
  "                <alterColumn xdef:ref=\"AlterColumnChange\"/>\n" +
  "                <createIndex xdef:ref=\"CreateIndexChange\"/>\n" +
  "                <dropIndex xdef:ref=\"DropIndexChange\"/>\n" +
  "                <createView xdef:ref=\"CreateViewChange\"/>\n" +
  "                <dropView xdef:ref=\"DropViewChange\"/>\n" +
  "                <sql xdef:ref=\"SqlChange\"/>\n" +
  "                <insert xdef:ref=\"InsertDataChange\"/>\n" +
  "                <update xdef:ref=\"UpdateDataChange\"/>\n" +
  "                <delete xdef:ref=\"DeleteDataChange\"/>\n" +
  "                <customChange xdef:ref=\"CustomChange\"/>\n" +
  "                <custom xdef:ref=\"CustomChange\" xdef:deprecated=\"true\"/>\n" +
  "                <eql xdef:ref=\"EqlChange\"/>\n" +
  "            </changes>\n" +
  "        </dbTypeFilter>\n" +
  "    </changeset>\n" +
  "\n" +
  "    <!--\n" +
  "    回滚定义（Rollback）\n" +
  "    定义如何显式回滚此迁移。\n" +
  "\n" +
  "    策略：\n" +
  "    1. 显式 rollback 块优先；缺省时由变更处理器声明的逆契约生成（可逆/重放分类由处理器派生，\n" +
  "       不在本模型中声明）。\n" +
  "    2. impossible=\"true\" 表示此迁移不可回滚；回滚命令直接拒绝。\n" +
  "    3. 逆操作与正向变更使用同一变更模型、同一渲染器与执行器。\n" +
  "    -->\n" +
  "    <rollback xdef:name=\"RollbackDefinition\"\n" +
  "              impossible=\"!boolean=false\">\n" +
  "        <!--\n" +
  "        回滚变更集，结构与 changeset 相同\n" +
  "        通常包含与 changeset 相反的操作\n" +
  "        -->\n" +
  "        <changes xdef:body-type=\"list\" xdef:key-attr=\"id\"\n" +
  "                 xdef:bean-sub-type-prop=\"type\"\n" +
  "                 xdef:bean-child-name=\"change\"\n" +
  "                 xdef:bean-body-type=\"List&lt;io.nop.db.migration.model.DbChangeModel>\">\n" +
  "            <dropTable xdef:ref=\"DropTableChange\"/>\n" +
  "            <createTable xdef:ref=\"CreateTableChange\"/>\n" +
  "            <dropColumn xdef:ref=\"DropColumnChange\"/>\n" +
  "            <addColumn xdef:ref=\"AddColumnChange\"/>\n" +
  "            <dropIndex xdef:ref=\"DropIndexChange\"/>\n" +
  "            <createIndex xdef:ref=\"CreateIndexChange\"/>\n" +
  "            <dropView xdef:ref=\"DropViewChange\"/>\n" +
  "            <createView xdef:ref=\"CreateViewChange\"/>\n" +
  "            <renameTable xdef:ref=\"RenameTableChange\"/>\n" +
  "            <renameColumn xdef:ref=\"RenameColumnChange\"/>\n" +
  "            <alterColumn xdef:ref=\"AlterColumnChange\"/>\n" +
  "            <insert xdef:ref=\"InsertDataChange\"/>\n" +
  "            <update xdef:ref=\"UpdateDataChange\"/>\n" +
  "            <delete xdef:ref=\"DeleteDataChange\"/>\n" +
  "            <sql xdef:ref=\"SqlChange\"/>\n" +
  "            <customChange xdef:ref=\"CustomChange\"/>\n" +
  "            <custom xdef:ref=\"CustomChange\" xdef:deprecated=\"true\"/>\n" +
  "            <dbTypeFilter xdef:ref=\"DbTypeFilterChange\"/>\n" +
  "            <eql xdef:ref=\"EqlChange\"/>\n" +
  "        </changes>\n" +
  "    </rollback>\n" +
  "\n" +
  "    <!--\n" +
  "    标签（Labels）\n" +
  "    用于分组和选择性执行迁移\n" +
  "    -->\n" +
  "    <!-- 标签表达式：逗号是 OR，and / or / ! 可组合；为空表示匹配 -->\n" +
  "    <labels>string</labels>\n" +
  "\n" +
  "    <!--\n" +
  "    上下文（Contexts）\n" +
  "    用于在不同环境（开发、测试、生产）中控制迁移的执行\n" +
  "    -->\n" +
  "    <!-- 上下文表达式：逗号是 OR，and / or / ! 可组合；为空表示匹配 -->\n" +
  "    <contexts>string</contexts>\n" +
  "\n" +
  "    <!--\n" +
  "    扩展属性（用于存储额外的元数据）\n" +
  "    -->\n" +
  "    <properties xdef:body-type=\"map\">\n" +
  "        <property name=\"!string\" value=\"string\"/>\n" +
  "    </properties>\n" +
  "</migration>\n" +
  ""

///|
///文本常量 xdef_text_61
let xdef_text_61 : String = "<!--\n" +
  "@tableNamePattern 查找数据库中所有表名满足模式要求的表，例如nop_%会匹配nop_auth_user等表。\n" +
  "@exportAllTables 如果设置为true，则导出所有满足tableNamePattern的表。否则以tables配置的表为准，只导出指定的表\n" +
  "@exportFormats 导出文件格式，可以是csv, csv.gz, sql和xlsx\n" +
  "@fetchSize 设置jdbc底层连接使用的fetchSize。MySQL数据库要求fetchSize设置为一个特殊值来启用流数据读取模式\n" +
  "@schemaPattern ORACLE数据库需要指定具体Schema，但是MySQL指定的是Catalog\n" +
  "-->\n" +
  "<export-db x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "           xmlns:xdef=\"/nop/schema/xdef.xdef\" streaming=\"!boolean=true\"\n" +
  "\n" +
  "           threadCount=\"!int=0\" batchSize=\"!int=0\" concurrencyPerTable=\"int\"\n" +
  "           schemaPattern=\"string\" tableNamePattern=\"string\" exportAllTables=\"!boolean=false\"\n" +
  "           xdef:name=\"ExportDbConfig\" xdef:bean-package=\"io.nop.batch.exp.config\"\n" +
  "           exportFormats=\"csv-set\" fetchSize=\"int\"\n" +
  ">\n" +
  "    <jdbc-connection xdef:ref=\"jdbc-connection.xdef\" xdef:support-extends=\"true\"/>\n" +
  "\n" +
  "    <outputDir>string</outputDir>\n" +
  "\n" +
  "    <!-- 排除某些表不导出 -->\n" +
  "    <excludeTableNames>csv-set</excludeTableNames>\n" +
  "\n" +
  "    <checkExportable>xpl-fn:(table)=>boolean</checkExportable>\n" +
  "\n" +
  "    <beforeExport>xpl</beforeExport>\n" +
  "\n" +
  "    <afterExport>xpl</afterExport>\n" +
  "\n" +
  "    <tables xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        @name 导出到文件中的目标表名。所有的表名应该只使用小写字符。\n" +
  "        @from 来源表名，如果不指定，与name相同。\n" +
  "        @exportAllFields 如果设置为true，则导出表中所有字段，即使在fields段中没有定义。否则只导出指定的字段\n" +
  "        -->\n" +
  "        <table name=\"!string\" from=\"string\" concurrency=\"int\"\n" +
  "               xdef:name=\"ExportTableConfig\" exportAllFields=\"!boolean=true\">\n" +
  "\n" +
  "            <!-- 可以根据过滤条件只导出部分数据 -->\n" +
  "            <filter>xpl-node</filter>\n" +
  "\n" +
  "            <!-- 可以导出sql语句产生的结果，而不是导出已有的表 -->\n" +
  "            <sql>xpl-sql</sql>\n" +
  "\n" +
  "            <fields xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <field name=\"!string\" xdef:ref=\"table-field.xdef\"/>\n" +
  "            </fields>\n" +
  "\n" +
  "            <!-- 导出数据时可以对行进行变换，input对应于来源行，output对应于转换后的行 -->\n" +
  "            <transformExpr>xpl</transformExpr>\n" +
  "\n" +
  "            <beforeExport>xpl-fn:(table)=>void</beforeExport>\n" +
  "\n" +
  "            <afterExport>xpl-fn:(table)=>void</afterExport>\n" +
  "        </table>\n" +
  "    </tables>\n" +
  "</export-db>\n" +
  ""

///|
///文本常量 xdef_text_62
let xdef_text_62 : String = "<!--\n" +
  "@importAllTables 导入inputDir目录下的所有表\n" +
  "@checkKeyFields 导入时是否根据keyFields设置检查记录是否已存在。如果存在，则可以选择更新或者忽略\n" +
  "-->\n" +
  "<import-db x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "           xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "           threadCount=\"!int=0\" batchSize=\"!int=0\" concurrencyPerTable=\"int\"\n" +
  "           schemaPattern=\"string\" tableNamePattern=\"string\" importAllTables=\"!boolean=true\"\n" +
  "           xdef:name=\"ImportDbConfig\" xdef:bean-package=\"io.nop.batch.exp.config\"\n" +
  "           checkKeyFields=\"!boolean=true\"\n" +
  ">\n" +
  "    <jdbc-connection xdef:ref=\"jdbc-connection.xdef\" xdef:support-extends=\"true\"/>\n" +
  "\n" +
  "    <inputDir>!string</inputDir>\n" +
  "\n" +
  "    <excludeTableNames>csv-set</excludeTableNames>\n" +
  "\n" +
  "    <checkImportable>xpl-fn:(table)=>boolean</checkImportable>\n" +
  "\n" +
  "    <beforeImport>xpl</beforeImport>\n" +
  "\n" +
  "    <afterImport>xpl</afterImport>\n" +
  "\n" +
  "    <tables xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        @format 导入文件的后缀名\n" +
  "        @importAllFields 导入所有字段，不仅仅是fields指定的字段\n" +
  "        @allowUpdate 导入的时候如果根据keyFields查询到的记录已存在，在更新行。如果不设置或者设置为false，则数据重复时会忽略该行\n" +
  "        -->\n" +
  "        <table name=\"!string\" from=\"string\" format=\"string\" xdef:name=\"ImportTableConfig\" concurrency=\"int\"\n" +
  "               importAllFields=\"!boolean=true\" allowUpdate=\"boolean\" maxSkipCount=\"int\">\n" +
  "\n" +
  "            <!-- 用于指定记录对应的唯一键 -->\n" +
  "            <keyFields>csv-list</keyFields>\n" +
  "\n" +
  "            <!--\n" +
  "             用于过滤导入文件中的记录。input变量对应于每一行数据\n" +
  "            -->\n" +
  "            <filter>xpl-fn:(input)=>boolean</filter>\n" +
  "\n" +
  "            <fields xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <field name=\"!string\" xdef:ref=\"table-field.xdef\"/>\n" +
  "            </fields>\n" +
  "\n" +
  "            <!--\n" +
  "            可以对行数据进行转换，input对应于来源行，output对应于转换后的行\n" +
  "            -->\n" +
  "            <transformExpr>xpl</transformExpr>\n" +
  "\n" +
  "            <beforeImport>xpl-fn:(table)=>void</beforeImport>\n" +
  "\n" +
  "            <afterImport>xpl-fn:(table)=>void</afterImport>\n" +
  "        </table>\n" +
  "    </tables>\n" +
  "</import-db>"

///|
///文本常量 xdef_text_63
let xdef_text_63 : String = "<jdbc-connection x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 username=\"string\" password=\"string\"\n" +
  "                 dialect=\"string\" catalog=\"string\"  maxConnections=\"int\"\n" +
  "                 xdef:name=\"JdbcConnectionConfig\" xdef:bean-package=\"io.nop.batch.exp.config\"\n" +
  ">\n" +
  "    <driverClassName>string</driverClassName>\n" +
  "    <jdbcUrl>string</jdbcUrl>\n" +
  "</jdbc-connection>"

///|
///文本常量 xdef_text_64
let xdef_text_64 : String = "<!--\n" +
  "@ignore 如果设置为true，则该字段不会参与导出导出处理\n" +
  "-->\n" +
  "<field x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       xdef:name=\"TableFieldConfig\" xdef:bean-package=\"io.nop.batch.exp.config\"\n" +
  "       name=\"!string\" from=\"string\" stdDataType=\"std-data-type\" stdSqlType=\"std-sql-type\" ignore=\"!boolean=false\">\n" +
  "\n" +
  "    <!-- 每个字段也可以配置转换函数，实际导出的是转换以后的值。input对应于当前行，value对应于当前字段值 -->\n" +
  "    <transformExpr>xpl</transformExpr>\n" +
  "</field>"

///|
///文本常量 xdef_text_65
let xdef_text_65 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "@editorType [编辑器类型] 比如flow-builder对应于类似钉钉的审批流编辑\n" +
  "-->\n" +
  "<designer x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "          editorType=\"string\" codeGenLib=\"v-path\" framework=\"var-name\"\n" +
  "          xmlns:xdef=\"/nop/schema/xdef.xdef\" xdef:name=\"GraphDesignerModel\"\n" +
  "          xdef:bean-package=\"io.nop.web.page.graph_designer.model\">\n" +
  "\n" +
  "    <zoom initialValue=\"int\" min=\"int\" max=\"int\" step=\"int\" xdef:name=\"GraphDesignerZoomModel\"/>\n" +
  "\n" +
  "    <style>string</style>\n" +
  "\n" +
  "    <!-- 类似于React中styled-component的封装 -->\n" +
  "    <style-components xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <style-component name=\"!var-name\" xdef:ref=\"../xui/style-component.xdef\"/>\n" +
  "    </style-components>\n" +
  "\n" +
  "    <control-bar>xml</control-bar>\n" +
  "\n" +
  "    <imports xdef:body-type=\"list\" xdef:key-attr=\"as\">\n" +
  "        <import as=\"!var-name=@attr:name\" xdef:ref=\"../xui/import.xdef\"/>\n" +
  "    </imports>\n" +
  "\n" +
  "    <components xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <component name=\"!var-name\" xdef:ref=\"../xui/simple-component.xdef\"/>\n" +
  "    </components>\n" +
  "\n" +
  "    <nodes xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        @shape 矩形、圆形等基础形状\n" +
  "        @propsForm 属性表单\n" +
  "        @allowParents 允许嵌入在哪些容器类型中。如果不配置，则允许嵌入到任意容器中\n" +
  "        @kind start表示起始节点，end表示结束节点，normal表示一般节点\n" +
  "        -->\n" +
  "        <node name=\"!token-name\" icon=\"string\" label=\"!string\" abstract=\"boolean\" tagSet=\"csv-set\" propsForm=\"string\"\n" +
  "              base=\"token-name\" shape=\"string\" minWidth=\"int\" maxWidth=\"int\" minHeight=\"int\" maxHeight=\"int\"\n" +
  "              width=\"int\" height=\"int\" fixedAspectRatio=\"boolean\" kind=\"string\"\n" +
  "              draggable=\"!boolean=true\" resizable=\"boolean\" color=\"string\"\n" +
  "              deletable=\"!boolean=true\" addable=\"!boolean=true\"\n" +
  "              textPosition=\"string\" textDraggable=\"boolean\"\n" +
  "              minOccurs=\"int\" maxOccurs=\"int\"\n" +
  "              allowParents=\"csv-set\" xdef:name=\"GraphDesignerNodeModel\"\n" +
  "              layout=\"string\" allowChildren=\"csv-set\"\n" +
  "        >\n" +
  "            <style>string</style>\n" +
  "\n" +
  "            <template>vue-node</template>\n" +
  "\n" +
  "            <anchors xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <anchor name=\"!string\" position=\"string\" tagSet=\"csv-set\" xdef:name=\"GraphDesignerAnchorModel\"/>\n" +
  "            </anchors>\n" +
  "        </node>\n" +
  "    </nodes>\n" +
  "\n" +
  "    <edges xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        @propsForm 属性表单\n" +
  "        -->\n" +
  "        <edge name=\"!token-name\" icon=\"!string\" label=\"!string\" abstract=\"boolean\" tagSet=\"csv-set\" propsForm=\"string\"\n" +
  "              base=\"token-name\" shape=\"string\" width=\"int\" xdef:name=\"GraphDesignerEdgeModel\" kind=\"string\" color=\"string\"\n" +
  "              deletable=\"!boolean=true\" addable=\"!boolean=true\" minOccurs=\"int\" maxOccurs=\"int\"\n" +
  "              allowSources=\"csv-set\" allowTargets=\"csv-set\" type=\"string\">\n" +
  "            <style>string</style>\n" +
  "            <template>vue-node</template>\n" +
  "        </edge>\n" +
  "    </edges>\n" +
  "\n" +
  "    <forms xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <form id=\"!string\" xdef:ref=\"../xui/form.xdef\"/>\n" +
  "    </forms>\n" +
  "\n" +
  "    <script>string</script>\n" +
  "</designer>"

///|
///文本常量 xdef_text_66
let xdef_text_66 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "\n" +
  "<!--\n" +
  " 当public=false时，不会将errorCode和description直接返回给用户层，而是转换为returnAs对应的错误消息。缺省情况下returnAs为global.err_fail\n" +
  "-->\n" +
  "<errors defaultPublic=\"boolean\" xdef:body-type=\"list\" xdef:key-attr=\"code\"\n" +
  "        x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  ">\n" +
  "    <error code=\"!string\" public=\"boolean\" httpStatus=\"int\" returnErrorNo=\"boolean=false\"\n" +
  "           constName=\"string\"\n" +
  "           returnRootCause=\"boolean\" returnAs=\"string\" returnParams=\"boolean\">\n" +
  "        <description>string</description>\n" +
  "\n" +
  "        <!--\n" +
  "        更详细的解释信息\n" +
  "        -->\n" +
  "        <doc>string</doc>\n" +
  "    </error>\n" +
  "</errors>"

///|
///文本常量 xdef_text_67
let xdef_text_67 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<anchor xdef:bean-class=\"io.nop.core.model.table.CellAnchor\"\n" +
  "        row1=\"!int=0\" col1=\"!int=0\" rowDelta=\"!int=1\" colDelta=\"!int=1\"\n" +
  "        dx1=\"!double=0\" dx2=\"!double=0\" dy1=\"!double=0\" dy2=\"!double=0\"\n" +
  "        x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "/>"

///|
///文本常量 xdef_text_68
let xdef_text_68 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "Enhanced Chart Metamodel Definition\n" +
  "Supports comprehensive chart configuration for Apache POI, PDF, and ECharts output formats\n" +
  "\n" +
  "所有的单位统一使用pt(points)，而OOXML中一般是使用EMU\n" +
  "\n" +
  "参考 Apache POI XSSFChart 和 Excel Chart API 设计\n" +
  "对应 Excel 中的 Chart 对象和相关属性\n" +
  "-->\n" +
  "<chart x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xdef:name=\"ChartModel\"\n" +
  "       xdef:bean-package=\"io.nop.excel.chart.model\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       name=\"string\" type=\"enum:io.nop.excel.chart.constants.ChartType\"\n" +
  "       width=\"double-pt\" height=\"double-pt\" autoFit=\"boolean=true\"\n" +
  "       dispBlanksAs=\"enum:io.nop.excel.chart.constants.ChartDispBlankAs\"\n" +
  "       showLabelsOverMax=\"boolean\" plotVisOnly=\"boolean\"\n" +
  "       roundedCorners=\"boolean\"\n" +
  "       styleId=\"string\" lang=\"string\"\n" +
  ">\n" +
  "\n" +
  "    <xdef:define xdef:name=\"ChartSpacingModel\" top=\"double-pt\" right=\"double-pt\" bottom=\"double-pt\" left=\"double-pt\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    Common shape style model based on POI CTShapeProperties\n" +
  "    通用形状样式模型，基于 POI 的 CTShapeProperties\n" +
  "    对应 Excel POI 中的 CTShapeProperties，用于 Legend、DataLabel、Tooltip 等元素的样式\n" +
  "    -->\n" +
  "    <xdef:define opacity=\"double\"\n" +
  "                 xdef:name=\"ChartShapeStyleModel\">\n" +
  "        <!--\n" +
  "               Fill pattern configuration\n" +
  "               对应 Excel POI 中的 FillProperties\n" +
  "               -->\n" +
  "        <fill type=\"enum:io.nop.excel.chart.constants.ChartFillType\"\n" +
  "              pattern=\"enum:io.nop.excel.chart.constants.ChartFillPatternType\"\n" +
  "              backgroundColor=\"string\" foregroundColor=\"string\" opacity=\"double\" xdef:name=\"ChartFillModel\">\n" +
  "            <!--\n" +
  "            Gradient fill support\n" +
  "            对应 Excel 中的渐变填充\n" +
  "            -->\n" +
  "            <gradient enabled=\"boolean\" startColor=\"string\" endColor=\"string\"\n" +
  "                      direction=\"enum:io.nop.excel.chart.constants.ChartGradientDirection\"\n" +
  "                      angle=\"double-deg\" xdef:name=\"ChartGradientModel\"/>\n" +
  "\n" +
  "            <picture title=\"boolean\" stretch=\"boolean\" xdef:name=\"ChartFillPictureModel\"\n" +
  "                     imageUrl=\"string\" embedId=\"string\">\n" +
  "                <data>base64-bytes</data>\n" +
  "            </picture>\n" +
  "        </fill>\n" +
  "\n" +
  "        <!--\n" +
  "       阴影效果（可选）\n" +
  "       @enabled: 是否启用阴影，默认 false\n" +
  "       @color: 阴影颜色\n" +
  "       @blur: 模糊半径，单位 pt\n" +
  "       @opacity: 阴影透明度\n" +
  "       -->\n" +
  "        <shadow enabled=\"boolean=false\" color=\"string\" dir=\"double-deg\"\n" +
  "                blur=\"double-pt\" dist=\"double-pt\"\n" +
  "                opacity=\"double\" xdef:name=\"ChartShadowModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        Chart border styling\n" +
  "        对应 Excel 图表边框设置\n" +
  "        -->\n" +
  "        <border color=\"string\" width=\"double-pt\" style=\"enum:io.nop.excel.chart.constants.ChartLineStyle\"\n" +
  "                radius=\"double-pt\" opacity=\"double\" round=\"boolean\" noFill=\"boolean\"\n" +
  "                xdef:name=\"ChartBorderModel\"/>\n" +
  "\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <!-- 文本样式（对应 CTTextBody） -->\n" +
  "    <xdef:define xdef:name=\"ChartTextStyleModel\"\n" +
  "                 wrapText=\"!boolean=false\" textDirection=\"enum:io.nop.excel.chart.constants.ChartTextDirection\"\n" +
  "                 verticalAlign=\"enum:io.nop.office.model.constants.OfficeVerticalAlignment\"\n" +
  "                 horizontalAlign=\"enum:io.nop.office.model.constants.OfficeHorizontalAlignment\">\n" +
  "        <!-- 字体 -->\n" +
  "        <font xdef:ref=\"font.xdef\"/>\n" +
  "\n" +
  "        <!-- 文本框内边距（文本与形状边框的距离） -->\n" +
  "        <textPadding xdef:ref=\"ChartSpacingModel\"/>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "\n" +
  "    <!--\n" +
  "    控制plotArea的位置和大小。缺省情况下title和legend自动布局。\n" +
  "    x/y/w/h → 左/上/宽/高，数值为百分比。\n" +
  "    -->\n" +
  "    <manualLayout percentX=\"double-percent\" percentY=\"double-percent\" percentW=\"double-percent\"\n" +
  "                  percentH=\"double-percent\"\n" +
  "                  xdef:name=\"ChartManualLayoutModel\"/>\n" +
  "\n" +
  "    <shapeStyle xdef:ref=\"ChartShapeStyleModel\"/>\n" +
  "    <textStyle xdef:ref=\"ChartTextStyleModel\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    Chart title configuration\n" +
  "    对应 Excel POI 中的 XSSFChart.getTitle() 和 ChartTitle\n" +
  "    @overlay 缺省为false，表示元素（标题、图例等）会独占一块区域，绘图区会自动向内收缩，不与它重叠。\n" +
  "         true则表示元素将悬浮在绘图区上方，二者可以重叠，绘图区大小保持不变。\n" +
  "    -->\n" +
  "    <title text=\"string\" visible=\"!boolean=true\" textCellRef=\"string\" overlay=\"boolean=false\"\n" +
  "           position=\"enum:io.nop.excel.chart.constants.ChartTitlePosition\"\n" +
  "           xdef:name=\"ChartTitleModel\">\n" +
  "        <manualLayout xdef:ref=\"ChartManualLayoutModel\"/>\n" +
  "\n" +
  "        <shapeStyle xdef:ref=\"ChartShapeStyleModel\"/>\n" +
  "        <textStyle xdef:ref=\"ChartTextStyleModel\"/>\n" +
  "    </title>\n" +
  "\n" +
  "    <dynamicBindings xdef:name=\"ChartDynamicBindingsModel\">\n" +
  "        <!-- 决定是否生成chart -->\n" +
  "        <chartTestExpr>xpl-fn:(chartModel)=>boolean</chartTestExpr>\n" +
  "\n" +
  "        <!-- 图表标题引用，返回单个单元格地址 -->\n" +
  "        <chartTitleCellRefExpr>xpl-fn:(chartModel)=>string</chartTitleCellRefExpr>\n" +
  "\n" +
  "        <!-- 图表标题直接计算：返回标题文本字符串，直接作为图表标题 -->\n" +
  "        <chartTitleExpr>xpl-fn:(chartModel)=>string</chartTitleExpr>\n" +
  "\n" +
  "        <seriesTestExpr>xpl-fn:(seriesModel,chartModel)=>boolean</seriesTestExpr>\n" +
  "\n" +
  "        <!-- 系列名称引用，返回单个单元格地址 -->\n" +
  "        <seriesNameCellRefExpr>xpl-fn:(seriesModel,chartModel)=>string</seriesNameCellRefExpr>\n" +
  "\n" +
  "        <seriesNameExpr>xpl-fn:(seriesModel,chartModel)=>string</seriesNameExpr>\n" +
  "\n" +
  "        <!-- 系列数值范围引用，返回单元格区域地址 -->\n" +
  "        <seriesDataCellRefExpr>xpl-fn:(seriesModel,chartModel)=>string</seriesDataCellRefExpr>\n" +
  "\n" +
  "        <seriesDataExpr>xpl-fn:(seriesModel,chartModel)=>any</seriesDataExpr>\n" +
  "\n" +
  "        <!-- 系列分类范围引用，返回单元格区域地址（X轴标签） -->\n" +
  "        <seriesCatCellRefExpr>xpl-fn:(seriesModel,chartModel)=>string</seriesCatCellRefExpr>\n" +
  "\n" +
  "        <seriesCatExpr>xpl-fn:(seriesModel,chartModel)=>any</seriesCatExpr>\n" +
  "\n" +
  "        <axisDataCellRefExpr>xpl-fn:(axisModel,chartModel)=>string</axisDataCellRefExpr>\n" +
  "\n" +
  "        <axisTitleCellRefExpr>xpl-fn:(axisModel,chartModel)=>string</axisTitleCellRefExpr>\n" +
  "\n" +
  "        <!-- 坐标轴标题直接计算：返回标题文本字符串，直接作为坐标轴标题 -->\n" +
  "        <axisTitleExpr>xpl-fn:(axisModel,chartModel)=>string</axisTitleExpr>\n" +
  "    </dynamicBindings>\n" +
  "\n" +
  "    <!--\n" +
  "    Chart description for documentation\n" +
  "    对应 Excel 中图表的描述信息\n" +
  "    -->\n" +
  "    <description>string</description>\n" +
  "\n" +
  "    <!--\n" +
  "    Data labels configuration\n" +
  "    对应 Excel POI 中的 DataLabels\n" +
  "    @showVal 是否显示数值（默认true）\n" +
  "    @showCatName 是否显示类别名称\n" +
  "    @showSerName 是否显示系列名称\n" +
  "    @showPercent 是否显示百分比\n" +
  "    @showBubbleSize 是否显示气泡大小\n" +
  "    @showLegendKey 是否显示图例色块\n" +
  "    @separator 多项内容之间的分隔符，如\"\\n\"、\", \"\n" +
  "    @position 标签位置：center、insideEnd、outsideEnd、left、right、top、bottom\n" +
  "    @numberFormat 数字格式串，如\"#,##0.00\"、\"0%\"\n" +
  "    @showLeaderLines 是否自动画引导线\n" +
  "    -->\n" +
  "    <dataLabels xdef:name=\"ChartDataLabelsModel\"\n" +
  "                showLegendKey=\"boolean\"\n" +
  "                showVal=\"boolean\"\n" +
  "                showCatName=\"boolean\"\n" +
  "                showSerName=\"boolean\"\n" +
  "                showPercent=\"boolean\"\n" +
  "                showBubbleSize=\"boolean\"\n" +
  "                showLeaderLines=\"boolean\"\n" +
  "                separator=\"string\"\n" +
  "                position=\"enum:io.nop.excel.chart.constants.ChartDataLabelPosition\"\n" +
  "                numberFormat=\"string\" offsetX=\"double-pt\" offsetY=\"double-pt\">\n" +
  "\n" +
  "        <shapeStyle xdef:ref=\"ChartShapeStyleModel\"/>\n" +
  "        <textStyle xdef:ref=\"ChartTextStyleModel\"/>\n" +
  "    </dataLabels>\n" +
  "\n" +
  "    <plotArea xdef:name=\"ChartPlotAreaModel\">\n" +
  "        <manualLayout xdef:ref=\"ChartManualLayoutModel\"/>\n" +
  "\n" +
  "        <shapeStyle xdef:ref=\"ChartShapeStyleModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "   Data series collection\n" +
  "   对应 Excel POI 中的 XSSFChart.getChartSeries() 集合\n" +
  "   每个 series 对应一个 ChartSeries 对象\n" +
  "   -->\n" +
  "        <seriesList xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "\n" +
  "            <!--\n" +
  "            @invertIfNegative 当系列中的数据点为负值时，使用反转颜色显示（通常是前景色和背景色交换）。\n" +
  "            @axisId 关联的坐标轴ID，默认使用主坐标轴。\n" +
  "            @index 在seriesList中的下标，从0开始。解析的时候会自动重新设置\n" +
  "            @dataCellRef 对于散点图和气泡图，它对应于yVal\n" +
  "            @catCellRef 对于散点图和气泡图，它对应于xVal\n" +
  "            -->\n" +
  "            <series id=\"!string\" name=\"string\" index=\"!int=0\"\n" +
  "                    type=\"enum:io.nop.excel.chart.constants.ChartType\"\n" +
  "                    nameCellRef=\"string\" invertIfNegative=\"boolean=false\" axisId=\"string\"\n" +
  "                    dataCellRef=\"string\" catCellRef=\"string\" smooth=\"boolean\"\n" +
  "                    visible=\"!boolean=true\" xdef:name=\"ChartSeriesModel\">\n" +
  "\n" +
  "                <shapeStyle xdef:ref=\"ChartShapeStyleModel\"/>\n" +
  "\n" +
  "                <!--\n" +
  "               Collection of individual data points with custom styling.\n" +
  "               @index 对应与c:idx\n" +
  "               -->\n" +
  "                <dataPoints xdef:body-type=\"list\" xdef:key-attr=\"index\">\n" +
  "                    <dataPoint xdef:name=\"ChartDataPointModel\" bubble3D=\"boolean\" index=\"!int\"\n" +
  "                               explosion=\"double-percent\"> <!-- for pie/doughnut charts, defines how far a slice is pulled out -->\n" +
  "\n" +
  "                        <!--\n" +
  "                        Shape style specific to this data point, overriding the series-level style.\n" +
  "                        -->\n" +
  "                        <shapeStyle xdef:ref=\"ChartShapeStyleModel\"/>\n" +
  "                    </dataPoint>\n" +
  "                </dataPoints>\n" +
  "\n" +
  "                <!--\n" +
  "                Line/border styling\n" +
  "                对应 Excel POI 中的 LineProperties\n" +
  "                -->\n" +
  "                <lineStyle width=\"double-pt\" color=\"string\"\n" +
  "                           style=\"enum:io.nop.excel.chart.constants.ChartLineStyle\"\n" +
  "                           opacity=\"double\" xdef:name=\"ChartLineStyleModel\"/>\n" +
  "\n" +
  "                <!--\n" +
  "                Data point markers\n" +
  "                对应 Excel POI 中线图和散点图的 Marker 设置\n" +
  "                -->\n" +
  "                <markers enabled=\"boolean=false\" type=\"enum:io.nop.excel.chart.constants.ChartMarkerType\"\n" +
  "                         size=\"double-pt\" xdef:name=\"ChartMarkersModel\">\n" +
  "                    <shapeStyle xdef:ref=\"ChartShapeStyleModel\"/>\n" +
  "                </markers>\n" +
  "\n" +
  "\n" +
  "                <dataLabels xdef:ref=\"ChartDataLabelsModel\"/>\n" +
  "\n" +
  "                <!--\n" +
  "                Animation settings for series\n" +
  "                对应图表动画效果配置\n" +
  "                -->\n" +
  "                <animation enabled=\"boolean=true\" duration=\"long\" easing=\"string\"\n" +
  "                           delay=\"long\" xdef:name=\"ChartAnimationModel\"/>\n" +
  "\n" +
  "\n" +
  "                <!--\n" +
  "                Trend Line Configuration for Chart Series\n" +
  "                图表系列趋势线配置 - 简化版，仅包含与 ECharts 双向转换支持的部分\n" +
  "\n" +
  "                与 ECharts 的 markLine 和 regression 功能对应\n" +
  "                参考 ECharts 配置项：series.markLine, series.regression\n" +
  "                -->\n" +
  "                <trendLines xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "\n" +
  "                    <!--\n" +
  "                    双向转换规则：\n" +
  "                    Excel/POI                 ↔ ECharts\n" +
  "                    type=LINEAR              ↔ markLine.type='average' 或 regression.type='linear'\n" +
  "                    type=MOVING_AVG          ↔ markLine.type='average' (带 period)\n" +
  "                    displayEquation=true     ↔ label.formatter 显示公式\n" +
  "                    不支持的类型             ↔ 转换为 linear 或 忽略\n" +
  "\n" +
  "                    @id 趋势线唯一标识，转换时作为 ECharts markLine 的 name\n" +
  "                    @type 支持转换的类型：LINEAR(线性)/MOVING_AVG(移动平均)\n" +
  "                          ⚠️ 注意：POLYNOMIAL/POWER/EXPONENTIAL/LOGARITHMIC 在 ECharts 中需要自定义实现\n" +
  "                    @period 移动平均周期（仅 MOVING_AVG 有效），对应 ECharts markLine 的 period\n" +
  "                    @name 显示名称，对应 ECharts 中的 name\n" +
  "                    @displayEquation 是否显示公式，对应 ECharts label.formatter\n" +
  "                    -->\n" +
  "                    <trendLine id=\"!string\"\n" +
  "                               type=\"enum:io.nop.excel.chart.constants.ChartTrendLineType=LINEAR\"\n" +
  "                               period=\"int=2\"\n" +
  "                               name=\"string\"\n" +
  "                               displayEquation=\"boolean=false\"\n" +
  "                               xdef:name=\"ChartTrendLineModel\">\n" +
  "                        <lineStyle xdef:ref=\"ChartLineStyleModel\"/>\n" +
  "                    </trendLine>\n" +
  "                </trendLines>\n" +
  "            </series>\n" +
  "        </seriesList>\n" +
  "\n" +
  "        <!--\n" +
  "        Chart axes configuration\n" +
  "        对应 Excel POI 中的 ChartAxis 集合，包括 CategoryAxis 和 ValueAxis\n" +
  "        -->\n" +
  "        <axes xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "            <!--\n" +
  "            @multiLevel 对应多级分类轴\n" +
  "            @primary 是否主坐标轴\n" +
  "            -->\n" +
  "            <axis type=\"enum:io.nop.excel.chart.constants.ChartAxisType\"\n" +
  "                  multiLevel=\"boolean\" primary=\"!boolean=true\"\n" +
  "                  crossAxisId=\"string\" crossAt=\"double\" visible=\"!boolean=true\"\n" +
  "                  crosses=\"enum:io.nop.excel.chart.constants.ChartAxisCrosses\"\n" +
  "                  crossBetween=\"enum:io.nop.excel.chart.constants.ChartAxisCrossBetween\"\n" +
  "                  labelAlign=\"enum:io.nop.excel.chart.constants.ChartLabelAlignment\"\n" +
  "                  position=\"enum:io.nop.excel.chart.constants.ChartAxisPosition\"\n" +
  "                  dataCellRef=\"string\"\n" +
  "                  id=\"!string\" xdef:name=\"ChartAxisModel\">\n" +
  "\n" +
  "                <shapeStyle xdef:ref=\"ChartShapeStyleModel\"/>\n" +
  "                <textStyle xdef:ref=\"ChartTextStyleModel\"/>\n" +
  "\n" +
  "                <!--\n" +
  "                Axis title\n" +
  "                对应 Excel POI 中的 AxisTitle\n" +
  "                -->\n" +
  "                <title text=\"string\" visible=\"!boolean=true\" textCellRef=\"string\" xdef:name=\"ChartAxisTitleModel\">\n" +
  "                    <shapeStyle xdef:ref=\"ChartShapeStyleModel\"/>\n" +
  "                    <textStyle xdef:ref=\"ChartTextStyleModel\"/>\n" +
  "                </title>\n" +
  "\n" +
  "                <!--\n" +
  "                @min        手动最小值；空=自动  → <c:min val=\"double\"/>\n" +
  "                @max        手动最大值；空=自动  → <c:max val=\"double\"/>\n" +
  "                @logBase    对数底数；空=线性轴  → <c:logBase val=\"double\"/>\n" +
  "                @reverse  是否翻转坐标轴方向：false=minMax（默认），true=maxMin  → <c:orientation val=\"minMax|maxMin\"/>\n" +
  "                -->\n" +
  "                <scale min=\"double\" max=\"double\" logBase=\"double\"\n" +
  "                       reverse=\"boolean\"\n" +
  "                       xdef:name=\"ChartAxisScaleModel\"/>\n" +
  "\n" +
  "                <!--\n" +
  "                Unified tick configuration (recommended)\n" +
  "                统一的刻度配置，更符合 OOXML 的平级结构\n" +
  "                \n" +
  "                @visible 是否显示刻度（包括标记和标签）\n" +
  "                @majorTickMark 主刻度线位置：none、inside、outside、cross\n" +
  "                @minorTickMark 次刻度线位置：none、inside、outside、cross\n" +
  "                @labelPosition 刻度标签相对于轴的位置：none、low、high、nextTo\n" +
  "                @labelVisible 是否显示刻度标签\n" +
  "                @labelRotation 标签文字旋转角度\n" +
  "                @labelNumFmt 标签数字格式串，如\"General\"\"#,##0.00\"\"0%\"\n" +
  "                @tickColor 刻度线颜色\n" +
  "                @tickWidth 刻度线宽度\n" +
  "                -->\n" +
  "                <ticks visible=\"!boolean=true\"\n" +
  "                       majorTickMark=\"enum:io.nop.excel.chart.constants.ChartTickMark\"\n" +
  "                       minorTickMark=\"enum:io.nop.excel.chart.constants.ChartTickMark\"\n" +
  "                       labelPosition=\"enum:io.nop.excel.chart.constants.ChartAxisTickLabelPosition\"\n" +
  "                       labelAlignment=\"enum:io.nop.excel.chart.constants.ChartLabelAlignment\"\n" +
  "                       labelVisible=\"boolean=true\"\n" +
  "                       labelRotation=\"double-deg\" labelOffset=\"double-percent\"\n" +
  "                       labelNumFmt=\"string\"\n" +
  "                       tickColor=\"string\"\n" +
  "                       tickWidth=\"double-pt\"\n" +
  "                       xdef:name=\"ChartTicksModel\">\n" +
  "                    <!-- 刻度标签字体 -->\n" +
  "                    <labelFont xdef:ref=\"font.xdef\"/>\n" +
  "                </ticks>\n" +
  "\n" +
  "                <!--\n" +
  "                Grid lines configuration\n" +
  "                对应 Excel POI 中的 ChartGridLines\n" +
  "                -->\n" +
  "                <majorGrid visible=\"!boolean=true\" style=\"enum:io.nop.excel.chart.constants.ChartLineStyle\"\n" +
  "                           color=\"string\"\n" +
  "                           width=\"double-pt\" opacity=\"double\" xdef:name=\"ChartGridModel\"/>\n" +
  "\n" +
  "                <minorGrid xdef:ref=\"ChartGridModel\"/>\n" +
  "\n" +
  "                <!--\n" +
  "                Axis line styling\n" +
  "                对应 Excel POI 中的 AxisLine\n" +
  "                -->\n" +
  "                <lineStyle xdef:ref=\"ChartLineStyleModel\"/>\n" +
  "            </axis>\n" +
  "        </axes>\n" +
  "\n" +
  "        <!--\n" +
  "Chart type specific configurations\n" +
  "-->\n" +
  "\n" +
  "        <!--\n" +
  "        @gapWidth 柱间空隙占柱宽百分比：65=65%。\n" +
  "        @overlap 同一类别中系列重叠比例：100=100% 重叠（堆积效果）。\n" +
  "        -->\n" +
  "        <barConfig xdef:name=\"ChartBarConfigModel\" is3D=\"boolean\" varyColors=\"boolean\"\n" +
  "                   gapWidth=\"int\" overlap=\"int\"\n" +
  "                   dir=\"enum:io.nop.excel.chart.constants.ChartBarDirection\"\n" +
  "                   grouping=\"enum:io.nop.excel.chart.constants.ChartBarGrouping\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        Pie chart specific settings\n" +
  "        对应 Excel POI 中 PieChart 的特殊属性\n" +
  "        -->\n" +
  "        <pieConfig is3D=\"boolean\" varyColors=\"boolean\"\n" +
  "                   innerRadius=\"double-percent\" outerRadius=\"double-percent\" startAngle=\"double-deg\"\n" +
  "                   endAngle=\"double-deg\" padAngle=\"double-deg\" xdef:name=\"ChartPieConfigModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        Line chart specific settings\n" +
  "        对应 Excel POI 中 LineChart 的特殊属性\n" +
  "        @grouping 分组方式：standard、stacked、percentStacked\n" +
  "        @smooth 是否平滑曲线：true/false\n" +
  "        @dropLines 是否显示垂直线到X轴：true/false\n" +
  "        @hiLowLines 是否显示高低线：true/false\n" +
  "        @upDownBars 是否显示涨跌柱：true/false\n" +
  "        -->\n" +
  "        <lineConfig is3D=\"boolean\" varyColors=\"boolean\"\n" +
  "                    grouping=\"enum:io.nop.excel.chart.constants.ChartBarGrouping\"\n" +
  "                    smooth=\"boolean\" dropLines=\"boolean\"\n" +
  "                    hiLowLines=\"boolean\" upDownBars=\"boolean\"\n" +
  "                    xdef:name=\"ChartLineConfigModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        Area chart specific settings\n" +
  "        对应 Excel POI 中 AreaChart 的特殊属性\n" +
  "        @grouping 分组方式：standard、stacked、percentStacked\n" +
  "        @dropLines 是否显示垂直线到X轴：true/false\n" +
  "        -->\n" +
  "        <areaConfig is3D=\"boolean\" varyColors=\"boolean\"\n" +
  "                    grouping=\"enum:io.nop.excel.chart.constants.ChartBarGrouping\"\n" +
  "                    dropLines=\"boolean\" xdef:name=\"ChartAreaConfigModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        Scatter chart specific settings\n" +
  "        对应 Excel POI 中 ScatterChart 的特殊属性\n" +
  "        @scatterStyle 散点图样式：none、line、lineMarker、marker、smooth、smoothMarker\n" +
  "        -->\n" +
  "        <scatterConfig varyColors=\"boolean\" scatterStyle=\"string\"\n" +
  "                       xdef:name=\"ChartScatterConfigModel\">\n" +
  "            <shapeStyle xdef:ref=\"ChartShapeStyleModel\"/>\n" +
  "        </scatterConfig>\n" +
  "\n" +
  "        <!--\n" +
  "        Bubble chart specific settings\n" +
  "        对应 Excel POI 中 BubbleChart 的特殊属性\n" +
  "        @bubble3D 是否3D气泡：true/false\n" +
  "        @bubbleScale 气泡缩放比例：默认100%\n" +
  "        @sizeRepresents 气泡大小表示：area/width\n" +
  "        -->\n" +
  "        <bubbleConfig bubble3D=\"boolean\" bubbleScale=\"double-percent\"\n" +
  "                      sizeRepresents=\"string\" xdef:name=\"ChartBubbleConfigModel\"/>\n" +
  "\n" +
  "        <doughnutConfig is3D=\"boolean\" innerRadius=\"double-percent\" outerRadius=\"double-percent\"\n" +
  "                        startAngle=\"double-deg\" endAngle=\"double-deg\" padAngle=\"double-deg\"\n" +
  "                        varyColors=\"boolean\" holeSize=\"double-percent\"\n" +
  "                        xdef:name=\"ChartDoughnutConfigModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        Radar chart specific settings\n" +
  "        -->\n" +
  "        <radarConfig radius=\"double-percent\" startAngle=\"double-deg\" endAngle=\"double-deg\"\n" +
  "                     radarStyle=\"enum:io.nop.excel.chart.constants.ChartRadarStyle\"\n" +
  "                     varyColors=\"boolean\"\n" +
  "                     xdef:name=\"ChartRadarConfigModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        Heatmap chart specific settings\n" +
  "        -->\n" +
  "        <heatmapConfig cellSize=\"double-pt\" colorRange=\"csv-list\"\n" +
  "                       missingDataColor=\"string\" xdef:name=\"ChartHeatmapConfigModel\"/>\n" +
  "\n" +
  "        <!-- 需要扩展的配置 -->\n" +
  "        <stockConfig xdef:name=\"ChartStockConfigModel\">\n" +
  "            <ohlc open=\"string\" high=\"string\" low=\"string\" close=\"string\" xdef:name=\"ChartStockOhlcConfigModel\"/>\n" +
  "            <candlestick upColor=\"string\" downColor=\"string\" xdef:name=\"ChartCandlestickConfigModel\"/>\n" +
  "            <volume enabled=\"boolean\" axisId=\"string\" xdef:name=\"ChartStockVolumeConfigModel\"/> <!-- 成交量使用次要坐标轴 -->\n" +
  "        </stockConfig>\n" +
  "\n" +
  "        <surfaceConfig xdef:name=\"ChartSurfaceConfigModel\">\n" +
  "            <colorScale min=\"string\" max=\"string\" colors=\"csv-list\" xdef:name=\"ChartColorScaleModel\"/>\n" +
  "            <wireframe enabled=\"boolean\" width=\"double-pt\" xdef:name=\"ChartWireframeModel\"/>\n" +
  "            <contour enabled=\"boolean\" interval=\"double\" xdef:name=\"ChartContourModel\"/>\n" +
  "        </surfaceConfig>\n" +
  "\n" +
  "        <hierarchicalConfig xdef:name=\"ChartHierarchicalConfigModel\"\n" +
  "                            algorithm=\"enum:io.nop.excel.chart.constants.ChartHierarchicalLayout\">\n" +
  "            <levels visible=\"!boolean=true\" depth=\"int\" xdef:name=\"ChartHierarchicalLevelModel\"/>\n" +
  "            <leaves visible=\"!boolean=true\" labelPosition=\"enum:io.nop.excel.chart.constants.ChartLabelPosition\"\n" +
  "                    xdef:name=\"ChartHierarchicalLeafModel\"/>\n" +
  "        </hierarchicalConfig>\n" +
  "\n" +
  "        <waterfallConfig xdef:name=\"ChartWaterfallConfigModel\">\n" +
  "            <connectorLines xdef:ref=\"ChartLineStyleModel\"/>\n" +
  "            <subtotal positions=\"csv-list\" labels=\"csv-list\" xdef:name=\"ChartWaterfallSubtotalModel\"/>\n" +
  "            <total position=\"int\" label=\"string\" xdef:name=\"ChartWaterfallTotalModel\"/>\n" +
  "        </waterfallConfig>\n" +
  "\n" +
  "        <funnelConfig xdef:name=\"ChartFunnelConfigModel\" neckWidth=\"double-percent\" neckHeight=\"double-percent\"\n" +
  "                      sort=\"enum:io.nop.excel.chart.constants.ChartFunnelSort\" gap=\"double-percent\"/>\n" +
  "\n" +
  "        <filters xdef:name=\"ChartFiltersModel\">\n" +
  "            <!-- 值筛选器 -->\n" +
  "            <valueFilter axisId=\"string\" min=\"double\" max=\"double\" enabled=\"boolean\" xdef:name=\"ChartValueFilterModel\"/>\n" +
  "\n" +
  "            <!-- 类别筛选器 -->\n" +
  "            <categoryFilter categories=\"csv-list\" exclude=\"boolean\" enabled=\"boolean\"\n" +
  "                            xdef:name=\"ChartCategoryFilterModel\"/>\n" +
  "\n" +
  "            <!-- 系列筛选器 -->\n" +
  "            <seriesFilter seriesNames=\"csv-list\" exclude=\"boolean\" enabled=\"boolean\"\n" +
  "                          xdef:name=\"ChartSeriesFilterModel\"/>\n" +
  "\n" +
  "            <!-- 顶部N筛选器 -->\n" +
  "            <topNFilter n=\"int\" by=\"enum:io.nop.excel.chart.constants.ChartTopNBy\" enabled=\"boolean\"\n" +
  "                        xdef:name=\"ChartTopNFilterModel\"/>\n" +
  "        </filters>\n" +
  "    </plotArea>\n" +
  "\n" +
  "\n" +
  "    <!--\n" +
  "    Chart legend configuration\n" +
  "    对应 Excel POI 中的 ChartLegend\n" +
  "    -->\n" +
  "    <legend visible=\"!boolean=true\" overlay=\"boolean=false\"\n" +
  "            position=\"enum:io.nop.excel.chart.constants.ChartLegendPosition\"\n" +
  "            orientation=\"enum:io.nop.excel.chart.constants.ChartOrientation\"\n" +
  "            align=\"enum:io.nop.office.model.constants.OfficeHorizontalAlignment\"\n" +
  "            verticalAlign=\"enum:io.nop.office.model.constants.OfficeVerticalAlignment\" xdef:name=\"ChartLegendModel\">\n" +
  "\n" +
  "        <manualLayout xdef:ref=\"ChartManualLayoutModel\"/>\n" +
  "\n" +
  "        <shapeStyle xdef:ref=\"ChartShapeStyleModel\"/>\n" +
  "        <textStyle xdef:ref=\"ChartTextStyleModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        Legend items configuration\n" +
  "        对应 Legend 中各项的显示设置\n" +
  "        -->\n" +
  "        <items selectable=\"boolean=true\" spacing=\"double-pt\"\n" +
  "               itemWidth=\"double-pt\" itemHeight=\"double-pt\" xdef:name=\"ChartLegendItemsModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        Legend pagination for large datasets\n" +
  "        -->\n" +
  "        <paging enabled=\"boolean=false\" pageSize=\"int\" xdef:name=\"ChartLegendPagingModel\"/>\n" +
  "    </legend>\n" +
  "\n" +
  "    <!--\n" +
  "    Global chart styling and theming\n" +
  "    对应 Excel 图表的整体样式主题\n" +
  "    -->\n" +
  "    <style theme=\"string\" xdef:name=\"ChartStyleModel\" colors=\"csv-list\">\n" +
  "\n" +
  "        <!--\n" +
  "        Font configurations for different chart elements\n" +
  "        对应 Excel 中不同元素的字体设置\n" +
  "        -->\n" +
  "        <defaultFont xdef:ref=\"font.xdef\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        Chart background styling\n" +
  "        对应 Excel POI 中的 ChartSpace 背景设置\n" +
  "        -->\n" +
  "        <background color=\"string\" pattern=\"string\" image=\"string\"\n" +
  "                    xdef:name=\"ChartBackgroundModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        Chart border styling\n" +
  "        对应 Excel 图表边框设置\n" +
  "        -->\n" +
  "        <border xdef:ref=\"ChartBorderModel\"/>\n" +
  "    </style>\n" +
  "\n" +
  "    <!--\n" +
  "    Interactive features configuration\n" +
  "    主要用于 Web 图表（ECharts），Excel 图表部分支持\n" +
  "    -->\n" +
  "    <interactions xdef:name=\"ChartInteractionsModel\">\n" +
  "        <!--\n" +
  "        Tooltip configuration\n" +
  "        对应 Excel 图表的数据标签显示\n" +
  "        -->\n" +
  "        <tooltip enabled=\"boolean=true\" trigger=\"string\" format=\"string\"\n" +
  "                 showDelay=\"long\" hideDelay=\"long\" xdef:name=\"ChartTooltipModel\">\n" +
  "            <shapeStyle xdef:ref=\"ChartShapeStyleModel\"/>\n" +
  "            <textStyle xdef:ref=\"ChartTextStyleModel\"/>\n" +
  "        </tooltip>\n" +
  "\n" +
  "        <!--\n" +
  "        Zoom and pan capabilities\n" +
  "        主要用于 Web 图表\n" +
  "        -->\n" +
  "        <zoom enabled=\"boolean=false\" type=\"string\"\n" +
  "              wheelZoom=\"boolean=true\" panZoom=\"boolean=true\" xdef:name=\"ChartZoomModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        Selection capabilities\n" +
  "        主要用于 Web 图表\n" +
  "        -->\n" +
  "        <selection enabled=\"boolean=false\" type=\"string\"\n" +
  "                   multiple=\"boolean=false\" brushStyle=\"string\" xdef:name=\"ChartSelectionModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        Hover effects\n" +
  "        主要用于 Web 图表\n" +
  "        -->\n" +
  "        <hover enabled=\"boolean=true\" highlightPolicy=\"string\" xdef:name=\"ChartHoverModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        Animation configuration\n" +
  "        主要用于 Web 图表\n" +
  "        -->\n" +
  "        <animation enabled=\"boolean=true\" appear=\"string\"\n" +
  "                   update=\"string\" enter=\"string\" leave=\"string\" xdef:name=\"ChartGlobalAnimationModel\"/>\n" +
  "    </interactions>\n" +
  "\n" +
  "\n" +
  "</chart>\n" +
  ""

///|
///文本常量 xdef_text_69
let xdef_text_69 : String = "<table x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       xdef:name=\"ExcelTable\" xdef:bean-package=\"io.nop.excel.model\" xmlns:qr=\"qr\" xdef:check-ns=\"qr\"\n" +
  "       xdef:bean-extends-type=\"io.nop.core.model.table.impl.AbstractTable&lt;io.nop.excel.model.ExcelRow>\"\n" +
  ">\n" +
  "\n" +
  "    <cols xdef:body-type=\"list\">\n" +
  "        <!--\n" +
  "        @width [列宽] 列的宽度，单位为pt\n" +
  "        -->\n" +
  "        <col width=\"double\" xdef:name=\"ExcelColumnConfig\" styleId=\"string\" hidden=\"!boolean=false\">\n" +
  "            <styleIdExpr>xpl</styleIdExpr>\n" +
  "        </col>\n" +
  "    </cols>\n" +
  "\n" +
  "    <rows xdef:body-type=\"list\">\n" +
  "        <row xdef:name=\"ExcelRow\" styleId=\"string\" height=\"double\" id=\"string\"\n" +
  "             autoFitHeight=\"!boolean=false\" name=\"string\" hidden=\"!boolean=false\"\n" +
  "             xdef:bean-extends-type=\"io.nop.core.model.table.impl.AbstractRow\"\n" +
  "        >\n" +
  "            <cells xdef:body-type=\"list\">\n" +
  "                <!--\n" +
  "                   @mergeAcross 向右合并的列数。mergeAcross + 1 == colSpan\n" +
  "                   -->\n" +
  "                <cell id=\"string\" name=\"string\" mergeAcross=\"!int=0\" mergeDown=\"!int=0\" xdef:name=\"ExcelCell\"\n" +
  "                      linkUrl=\"string\" protected=\"boolean\"\n" +
  "                      xdef:bean-extends-type=\"io.nop.core.model.table.impl.AbstractCell\"\n" +
  "                      styleId=\"string\" type=\"enum:io.nop.commons.type.StdDataType\">\n" +
  "\n" +
  "                    <value>any</value>\n" +
  "                    <formula>string</formula>\n" +
  "\n" +
  "                    <richText xdef:name=\"ExcelRichText\" xdef:body-type=\"list\" xdef:bean-body-prop=\"parts\">\n" +
  "                        <part xdef:name=\"ExcelRichTextPart\">\n" +
  "                            <font xdef:ref=\"font.xdef\"/>\n" +
  "                            <text>string</text>\n" +
  "                        </part>\n" +
  "                    </richText>\n" +
  "\n" +
  "                    <comment>string</comment>\n" +
  "                    <!--\n" +
  "                    @exportFormula 导出到Excel时保持公式\n" +
  "                    @expandInplaceCount 在模板中已经预留了几个展开单元格空间。如果展开表达式返回个数小于这个值，则不需要新增单元格。\n" +
  "                    @expandMaxCount 控制展开表达式最多返回多少行\n" +
  "                    @expandMinCount 控制展开表达式返回的条目数不足时，自动补空行\n" +
  "                    @rowExtendForSibling 同一行的兄弟单元格展开时是否自动拉伸本单元格。缺省为true\n" +
  "                    @colExtendForSibling 同一列的兄弟单元格展开时是否自动拉伸本单元格。缺省为true\n" +
  "                    @keepExpandEmpty 当展开集合为空时，如果设置为false，则会删除模板中定义的单元格以及它所在的行或者列。\n" +
  "                               但是如果keepExpandEmpty为true，则只是清除当前单元格以及所有子单元格的内容，但是并不自动删除。缺省为true\n" +
  "                    @exportFormattedValue 如果设置为true，则导出Excel时会应用formatExpr或者Excel配置的NumberFormat，\n" +
  "                        格式化为字符串后导出，而不是导出单元格的原始值。缺省情况下会导出原始值，使用Excel的NumberFormat来格式化\n" +
  "                    -->\n" +
  "                    <model xdef:name=\"XptCellModel\" domain=\"string\" editorId=\"var-name\" viewerId=\"var-name\"\n" +
  "                           field=\"prop-path\" ds=\"var-name\" expandInplaceCount=\"int\"\n" +
  "                           exportFormula=\"boolean\" expandMaxCount=\"int\" expandMinCount=\"int\"\n" +
  "                           expandType=\"enum:io.nop.excel.model.constants.XptExpandType\"\n" +
  "                           keepExpandEmpty=\"boolean\" exportFormattedValue=\"boolean\"\n" +
  "                           rowExtendForSibling=\"boolean\" colExtendForSibling=\"boolean\"\n" +
  "                           rowParent=\"cell-pos\" colParent=\"cell-pos\" dict=\"string\"\n" +
  "                           qr:barcodeFormat=\"string\" qr:margin=\"int\" qr:imgType=\"string\" qr:width=\"double\"\n" +
  "                           qr:height=\"double\" qr:encoding=\"string\" qr:errorCorrection=\"int\"\n" +
  "                    >\n" +
  "                        <!--\n" +
  "                        单元格展开时首先根据expandExpr计算得到expandedValue。如果没有指定expandExpr，但是指定了field和ds,\n" +
  "                        在自动根据ds中的field数据进行分组汇总，返回分组汇总得到的结果。\n" +
  "                        注意：展开表达式执行时还没有完成Excel层次坐标的构建，所以这里不能使用层次坐标表达式\n" +
  "                        -->\n" +
  "                        <expandExpr>xpl</expandExpr>\n" +
  "\n" +
  "                        <!--\n" +
  "                        对expandExpr返回的列表进行排序\n" +
  "                        -->\n" +
  "                        <expandOrderBy>sql-order-by</expandOrderBy>\n" +
  "\n" +
  "                        <!--\n" +
  "                        在单元格展开之后执行，可以通过层次坐标获取到相关联单元格\n" +
  "                        -->\n" +
  "                        <valueExpr>report-expr</valueExpr>\n" +
  "\n" +
  "                        <!--\n" +
  "                        在valueExpr执行后执行，计算得到用于显示的单元格文本\n" +
  "                        -->\n" +
  "                        <formatExpr>report-expr</formatExpr>\n" +
  "                        <linkExpr>report-expr</linkExpr>\n" +
  "                        <styleIdExpr>report-expr</styleIdExpr>\n" +
  "                        <processExpr>report-expr</processExpr>\n" +
  "\n" +
  "                        <!--\n" +
  "                        返回false的时候表示当前单元格所在的行需要被删除\n" +
  "                        -->\n" +
  "                        <rowTestExpr>xpl-predicate</rowTestExpr>\n" +
  "                        <colTestExpr>xpl-predicate</colTestExpr>\n" +
  "\n" +
  "                        <!--\n" +
  "                        条件格式规则集（有序，首个命中的规则生效并覆盖 styleIdExpr 结果）。\n" +
  "                        expr（xpl-predicate，上下文注入 cellValue=当前单元格值）与 min/max 数值区间二选一；\n" +
  "                        min/max 可单边；闭区间；min>max 视为不命中。\n" +
  "                        -->\n" +
  "                        <!--\n" +
  "                        子报表引用：引用另一模板并传参渲染。html 渲染类型下子模板 html 嵌套为单元格内容；\n" +
  "                        xlsx/pdf 取子模板渲染文本。引擎 bean 缺失或递归超限时 fail-fast。\n" +
  "                        -->\n" +
  "                        <subreportPath>string</subreportPath>\n" +
  "                        <subreportParams>report-expr</subreportParams>\n" +
  "\n" +
  "                        <condStyles xdef:body-type=\"list\">\n" +
  "                            <condStyle xdef:name=\"XptCondStyleModel\" styleId=\"!string\">\n" +
  "                                <expr>xpl-predicate</expr>\n" +
  "                                <min>double</min>\n" +
  "                                <max>double</max>\n" +
  "                            </condStyle>\n" +
  "                        </condStyles>\n" +
  "                    </model>\n" +
  "                </cell>\n" +
  "            </cells>\n" +
  "\n" +
  "            <model xdef:name=\"XptRowModel\">\n" +
  "                <testExpr>xpl-predicate</testExpr>\n" +
  "                <visibleExpr>xpl</visibleExpr>\n" +
  "                <styleIdExpr>xpl</styleIdExpr>\n" +
  "            </model>\n" +
  "        </row>\n" +
  "    </rows>\n" +
  "</table>"

///|
///文本常量 xdef_text_70
let xdef_text_70 : String = "<font x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      xdef:ref=\"../office/font.xdef\"\n" +
  "      xdef:name=\"ExcelFont\" xdef:bean-package=\"io.nop.excel.model\"/>\n" +
  ""

///|
///文本常量 xdef_text_71
let xdef_text_71 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "\n" +
  "<!--\n" +
  "导入不涉及到展现控制，仅仅需要考虑后台处理逻辑，因此比导出设计要简单的多。导入策略与导出策略可以共享objMeta上的信息。\n" +
  "@templatePath 空的导入模板文件。导出数据时也会使用这个模板\n" +
  "@xdef 解析得到的模型对象所对应的xdef元模型定义，用于将模型对象序列化为XML格式时使用\n" +
  " -->\n" +
  "<imp defaultStripText=\"!boolean=true\" xdef:name=\"ImportModel\" xdef=\"v-path\"\n" +
  "     xdef:bean-package=\"io.nop.excel.imp.model\" ignoreUnknownSheet=\"!boolean=false\"\n" +
  "     templatePath=\"v-path\" resultType=\"generic-type\" dump=\"!boolean=false\" xdef:check-ns=\"imp,xpt\"\n" +
  "     x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "     xmlns:imp=\"imp\" xmlns:xpt=\"xpt\" bizObjName=\"string\"\n" +
  ">\n" +
  "\n" +
  "    <beforeParse>xpl</beforeParse>\n" +
  "    <afterParse>xpl</afterParse>\n" +
  "\n" +
  "    <xpt:beforeExpand>xml</xpt:beforeExpand>\n" +
  "    <xpt:afterExpand>xml</xpt:afterExpand>\n" +
  "\n" +
  "    <normalizeFieldsExpr>xpl</normalizeFieldsExpr>\n" +
  "\n" +
  "    <validator>xpl</validator>\n" +
  "\n" +
  "    <sheets xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        @name 匹配的sheet的名称\n" +
  "        @namePattern 正则表达式模式。用于匹配需要解析的对应sheet。如果无法通过name匹配，则会尝试按照namePattern来匹配\n" +
  "        @mandatory 当导入数据文件中不存在满足条件的sheet时，是否抛出异常\n" +
  "        @multiple 如果设置为true, 则有可能匹配到多个sheet, 否则只应该匹配到一个sheet。multiple和list不能同时为true\n" +
  "        @field 整个sheet的数据解析为一个字段。如果multiple=true，则field对应List类型，而sheet的数据解析为List中的一个条目。\n" +
  "        @list sheet中的数据是否为列表数据\n" +
  "        @noSeqCol 当list=true时，是否第一列不是序号列。如果不是序号列，则header之后一直到非空行都是数据行。\n" +
  "        -->\n" +
  "        <sheet name=\"!string\" namePattern=\"regex\" sheetNameProp=\"string\" bizObjName=\"string\"\n" +
  "               xdef:name=\"ImportSheetModel\" resultType=\"generic-type\" ignore=\"!boolean=false\"\n" +
  "               multiple=\"!boolean=false\" list=\"!boolean=false\" mandatory=\"!boolean=false\" displayMode=\"string\"\n" +
  "               field=\"string\" sheetVarName=\"string\" keyProp=\"string\" multipleAsMap=\"!boolean=false\"\n" +
  "               imp:treeChildrenProp=\"string\" imp:treeChildKeyProp=\"string\" imp:treeLevelProp=\"string\"\n" +
  "               xpt:defaultRowExtendForSibling=\"boolean\" xpt:defaultColExtendForSibling=\"boolean\"\n" +
  "               headerRowCount=\"!int=0\" noSeqCol=\"!boolean=false\" xpt:singleColLayout=\"boolean\" alias=\"csv-set\"\n" +
  "        >\n" +
  "\n" +
  "            <description>string</description>\n" +
  "\n" +
  "            <parse>xpl</parse>\n" +
  "\n" +
  "            <!--\n" +
  "            如果非空，则满足此条件时本sheet对应的导入操作才执行\n" +
  "            -->\n" +
  "            <when>xpl-predicate</when>\n" +
  "\n" +
  "            <!-- 在利用imp导入模板来作为Excel生成模板时使用。\n" +
  "                导入模板将被转换为xpt报表模板，然后利用NopReport报表引擎实现Excel导出。\n" +
  "                beforeExpand是作为报表导出时在报表执行交叉表展开之前需要执行的Xpl模板语言代码。\n" +
  "            -->\n" +
  "            <xpt:beforeExpand>xml</xpt:beforeExpand>\n" +
  "            <xpt:afterExpand>xml</xpt:afterExpand>\n" +
  "\n" +
  "            <fields xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <!--\n" +
  "                @list [是否列表定义] 解析得到List类型，内部fields定义的是列表条目对象的属性。\n" +
  "                @keyProp 当list=true时，keyProp表示集合中每个对象采用这个属性作为唯一键。解析的得到的列表会使用KeyedList对象\n" +
  "                @computed [是否计算字段]计算字段不需要从文件读取，而是通过valueExpr计算\n" +
  "                @virtual 虚拟字段不会设置到实体上。只是会运行valueExpr表达式\n" +
  "                @prop 实际设置到record上的属性名，如果为空，则prop与name相同\n" +
  "                @ignoreWhenEmpty 当数据为空的时候自动忽略该字段，不设置到record对象上\n" +
  "                @groupField 列表表头中多个字段可能归属于一个分组字段，采用多级表头形式显示\n" +
  "                @noSeqCol 当list=true时，是否第一列不是序号列。如果不是序号列，则header之后一直到非空行都是数据行。\n" +
  "                @xpt:colWidth 自动生成Excel模板的时候列宽是多少\n" +
  "                -->\n" +
  "                <field name=\"!xml-name\" xdef:name=\"ImportFieldModel\" parentProp=\"string\" typeProp=\"prop-name\"\n" +
  "                       displayName=\"string\" stripText=\"boolean\" mandatory=\"!boolean=false\" displayMode=\"string\"\n" +
  "                       list=\"!boolean=false\" computed=\"!boolean=false\" virtual=\"!boolean=false\" groupField=\"xml-name\"\n" +
  "                       keyProp=\"string\" alias=\"csv-set\" prop=\"string\" ignoreWhenEmpty=\"!boolean=false\"\n" +
  "                       importDictLabel=\"!boolean=false\"\n" +
  "                       xpt:formatExpr=\"string\" xpt:exportFormula=\"boolean\" xpt:exportFormattedValue=\"boolean\"\n" +
  "                       xpt:rowExtendForSibling=\"boolean\" xpt:colExtendForSibling=\"boolean\"\n" +
  "                       xpt:labelColSize=\"int\" xpt:valueColSize=\"int\" xpt:singleColLayout=\"boolean\"\n" +
  "                       imp:treeChildrenProp=\"string\" imp:treeChildKeyProp=\"string\" imp:treeLevelProp=\"string\"\n" +
  "                       headerRowCount=\"!int=0\" noSeqCol=\"!boolean=false\" bizObjName=\"string\"\n" +
  "                >\n" +
  "                    <when>xpl-predicate</when>\n" +
  "\n" +
  "                    <!--\n" +
  "                    Excel导出时缺省按照prop名称从相关对象上获取属性值导出。如果设置了valueExpr，则执行valueExpr来获取单元格的值\n" +
  "                    -->\n" +
  "                    <xpt:valueExpr>xml</xpt:valueExpr>\n" +
  "\n" +
  "                    <!--\n" +
  "                    导出数据时动态生成导出列\n" +
  "                    -->\n" +
  "                    <xpt:labelExpandExpr>xml</xpt:labelExpandExpr>\n" +
  "\n" +
  "                    <xpt:labelValueExpr>xml</xpt:labelValueExpr>\n" +
  "\n" +
  "                    <xpt:labelStyleIdExpr>xml</xpt:labelStyleIdExpr>\n" +
  "\n" +
  "                    <!-- 动态计算单元格对应的样式id。id需要在XptWorkbookModel这个sheet页中通过【命名样式】来定义 -->\n" +
  "                    <xpt:styleIdExpr>xml</xpt:styleIdExpr>\n" +
  "\n" +
  "                    <xpt:linkExpr>xml</xpt:linkExpr>\n" +
  "\n" +
  "                    <schema xdef:ref=\"/nop/schema/schema/schema.xdef\"/>\n" +
  "\n" +
  "                    <fields xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                        <field xdef:ref=\"ImportFieldModel\"/>\n" +
  "                    </fields>\n" +
  "\n" +
  "                    <!--\n" +
  "                    执行时上下文中存在record对象。\n" +
  "                    如果是对象字段，record对应于当前对象。对应简单字段，record对应于父对此昂\n" +
  "                    -->\n" +
  "                    <normalizeFieldsExpr>xpl</normalizeFieldsExpr>\n" +
  "\n" +
  "                    <fieldDecider>xpl-fn:(fieldLabel,labelCell)=>string</fieldDecider>\n" +
  "\n" +
  "                    <!--\n" +
  "                    兜底字段：Excel 中无法匹配到任何已定义字段的列（未知列）会被路由到这里。\n" +
  "                    设为 virtual=\"true\" 即可忽略未知列而不报错。对象模式与列表/二维表(list)模式均生效。\n" +
  "                    -->\n" +
  "                    <unknownField xdef:ref=\"ImportFieldModel\"/>\n" +
  "\n" +
  "                    <valueExpr>xpl</valueExpr>\n" +
  "\n" +
  "                    <exportExpr>xpl</exportExpr>\n" +
  "\n" +
  "                </field>\n" +
  "            </fields>\n" +
  "\n" +
  "            <!-- 动态确定Excel单元格所对应的field，返回field的name -->\n" +
  "            <fieldDecider>xpl-fn:(fieldLabel,labelCell)=>string</fieldDecider>\n" +
  "\n" +
  "            <!--\n" +
  "            兜底字段：Excel 中无法匹配到任何已定义字段的列（未知列）会被路由到这里。\n" +
  "            设为 virtual=\"true\" 即可忽略未知列而不报错。对象模式与列表/二维表(list)模式均生效。\n" +
  "            -->\n" +
  "            <unknownField xdef:ref=\"ImportFieldModel\"/>\n" +
  "\n" +
  "            <normalizeFieldsExpr>xpl</normalizeFieldsExpr>\n" +
  "\n" +
  "            <beforeParse>xpl</beforeParse>\n" +
  "            <afterParse>xpl</afterParse>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "\n" +
  "</imp>"

///|
///文本常量 xdef_text_72
let xdef_text_72 : String = "<pageMargins x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "             xdef:name=\"ExcelPageMargins\" xdef:bean-package=\"io.nop.excel.model\"\n" +
  "             top=\"double\" bottom=\"double\" left=\"double\" right=\"double\" header=\"double\" footer=\"double\"/>\n" +
  ""

///|
///文本常量 xdef_text_73
let xdef_text_73 : String = "<!--\n" +
  "            @scale 放大百分比\n" +
  "            @paperSize 为ooxml中定义的标准页面大小。如果设置了paperWidth和paperHeight时，以这两个值为准\n" +
  "            @paperWidth 单位为pt\n" +
  "            @repeatTitleRows 重复标题行范围（1-based 闭区间，如 \"1:2\"），来自 Print_Titles definedNames\n" +
  "            @repeatTitleCols 重复标题列范围（1-based 闭区间，如 \"A:B\"），来自 Print_Titles definedNames\n" +
  "            @fitToWidth 缩放到 N 页宽（目标页数，0或缺省=该维不约束）\n" +
  "            @fitToHeight 缩放到 M 页高（目标页数，0或缺省=该维不约束）\n" +
  "            @differentFirst 首页使用不同的页眉页脚（OOXML headerFooter@differentFirst 的模型级映射）\n" +
  "            @differentOddEven 奇偶页使用不同的页眉页脚（OOXML headerFooter@differentOddEven 的模型级映射）\n" +
  "            -->\n" +
  "<pageSetup x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "           xdef:name=\"ExcelPageSetup\" xdef:bean-package=\"io.nop.excel.model\"\n" +
  "           orientationHorizontal=\"boolean\"\n" +
  "           horizontalCentered=\"boolean\" verticalCentered=\"boolean\"\n" +
  "           paperSize=\"int\" paperWidth=\"float\" paperHeight=\"float\" scale=\"int\"\n" +
  "           fitToHeight=\"int\" fitToWidth=\"int\" gridLines=\"boolean\"\n" +
  "           firstPageNumber=\"int\" blackAndWhite=\"boolean\"\n" +
  "           repeatTitleRows=\"string\" repeatTitleCols=\"string\"\n" +
  "           differentFirst=\"boolean\" differentOddEven=\"boolean\">\n" +
  "    <header xdef:name=\"ExcelHeaderFooter\" imageName=\"string\">\n" +
  "        <!--\n" +
  "        @imageName &G 图片（logo）引用的 sheet 具名图片（sheet/images/name）；空缺省取第一张\n" +
  "        -->\n" +
  "        <left>string</left>\n" +
  "        <center>string</center>\n" +
  "        <right>string</right>\n" +
  "        <leftExpr>xpl</leftExpr>\n" +
  "        <centerExpr>xpl</centerExpr>\n" +
  "        <rightExpr>xpl</rightExpr>\n" +
  "        <style xdef:ref=\"style.xdef\"/>\n" +
  "    </header>\n" +
  "\n" +
  "    <footer xdef:ref=\"ExcelHeaderFooter\"/>\n" +
  "\n" +
  "    <firstHeader xdef:ref=\"ExcelHeaderFooter\"/>\n" +
  "    <firstFooter xdef:ref=\"ExcelHeaderFooter\"/>\n" +
  "    <evenHeader xdef:ref=\"ExcelHeaderFooter\"/>\n" +
  "    <evenFooter xdef:ref=\"ExcelHeaderFooter\"/>\n" +
  "</pageSetup>"

///|
///文本常量 xdef_text_74
let xdef_text_74 : String = "<!--\n" +
  "    Excel 工作表保护配置\n" +
  "    启用后，结合单元格的 locked 属性实现编辑控制\n" +
  "\n" +
  "    @password 保护密码的哈希值（16进制字符串）\n" +
  "    @enabled 是否启用工作表保护（true=启用，false=禁用）\n" +
  "    @selectLockedCells 是否允许选择已锁定的单元格\n" +
  "    @selectUnlockedCells 是否允许选择未锁定的单元格\n" +
  "    @formatCells 是否允许修改单元格格式\n" +
  "    @formatColumns 是否允许调整列宽和列格式\n" +
  "    @formatRows 是否允许调整行高和行格式\n" +
  "    @insertColumns 是否允许插入新列\n" +
  "    @insertRows 是否允许插入新行\n" +
  "    @insertHyperlinks 是否允许插入超链接\n" +
  "    @deleteColumns 是否允许删除列\n" +
  "    @deleteRows 是否允许删除行\n" +
  "    @sort 是否允许排序操作\n" +
  "    @autoFilter 是否允许使用自动筛选\n" +
  "    @pivotTables 是否允许修改数据透视表\n" +
  "    @objects 是否允许操作图形对象（如图片、形状等）\n" +
  "    @scenarios 是否允许编辑方案\n" +
  "\n" +
  "    注意：所有权限属性默认为 true（禁止操作）。当属性值为 false 时，表示允许该操作\n" +
  "    例如：formatCells=\"false\" 表示允许用户修改单元格格式\n" +
  "-->\n" +
  "<sheetProtection x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "                 xdef:name=\"ExcelSheetProtection\" xdef:bean-package=\"io.nop.excel.model\"\n" +
  "                 password=\"string\"\n" +
  "                 enabled=\"boolean\"\n" +
  "                 selectLockedCells=\"boolean\"\n" +
  "                 selectUnlockedCells=\"boolean\"\n" +
  "                 formatCells=\"boolean\"\n" +
  "                 formatColumns=\"boolean\"\n" +
  "                 formatRows=\"boolean\"\n" +
  "                 insertColumns=\"boolean\"\n" +
  "                 insertRows=\"boolean\"\n" +
  "                 insertHyperlinks=\"boolean\"\n" +
  "                 deleteColumns=\"boolean\"\n" +
  "                 deleteRows=\"boolean\"\n" +
  "                 sort=\"boolean\"\n" +
  "                 autoFilter=\"boolean\"\n" +
  "                 pivotTables=\"boolean\"\n" +
  "                 objects=\"boolean\"\n" +
  "                 scenarios=\"boolean\">\n" +
  "</sheetProtection>"

///|
///文本常量 xdef_text_75
let xdef_text_75 : String = "<!--\n" +
  "@rotate 文本旋转角度（ECMA-376 textRotation 语义）：1-90 表示逆时针旋转 value 度（90=自下而上）；91-180 表示顺时针旋转 (value-90) 度（180=自上而下）；255 表示垂直文本（每个字母正常方向，文本行垂直排列）。渲染裁定见 ai-dev/design/nop-report/pdf-pagination.md D12。\n" +
  "       -->\n" +
  "<style x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       id=\"!string\" name=\"string\" xdef:name=\"ExcelStyle\" xdef:bean-package=\"io.nop.excel.model\"\n" +
  "       indent=\"int\" locked=\"boolean\" hidden=\"boolean\"\n" +
  "       wrapText=\"!boolean=false\" shrinkToFit=\"!boolean=false\" rotate=\"int\"\n" +
  "       verticalAlign=\"enum:io.nop.office.model.constants.OfficeVerticalAlignment\"\n" +
  "       horizontalAlign=\"enum:io.nop.office.model.constants.OfficeHorizontalAlignment\"\n" +
  "       fillBgColor=\"string\" fillPattern=\"string\" fillFgColor=\"string\"\n" +
  ">\n" +
  "    <numberFormat>string</numberFormat>\n" +
  "    <!--\n" +
  "    @fontSize 用来表示字体大小的半点，一个点等于两个半点，如表示 12pt 可以这样写\n" +
  "            24 = 12pt\n" +
  "            1pt = 20 twips, 1twips=1/1440英寸\n" +
  "    -->\n" +
  "    <font xdef:ref=\"font.xdef\"/>\n" +
  "\n" +
  "    <topBorder xdef:name=\"ExcelBorderStyle\" xdef:ref=\"../office/border-style.xdef\"/>\n" +
  "\n" +
  "    <bottomBorder xdef:ref=\"ExcelBorderStyle\"/>\n" +
  "    <leftBorder xdef:ref=\"ExcelBorderStyle\"/>\n" +
  "    <rightBorder xdef:ref=\"ExcelBorderStyle\"/>\n" +
  "    <diagonalLeftBorder xdef:ref=\"ExcelBorderStyle\"/>\n" +
  "    <diagonalRightBorder xdef:ref=\"ExcelBorderStyle\"/>\n" +
  "</style>\n" +
  ""

///|
///文本常量 xdef_text_76
let xdef_text_76 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "ooxml的文档参考 http://officeopenxml.com/SSstyles.php\n" +
  "\n" +
  "-->\n" +
  "<workbook x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "          xdef:bean-package=\"io.nop.excel.model\" xdef:check-ns=\"qr\"\n" +
  "          xdef:name=\"ExcelWorkbook\">\n" +
  "\n" +
  "    <props xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <prop name=\"!string\" value=\"string\" xdef:name=\"ExcelProperty\"/>\n" +
  "    </props>\n" +
  "\n" +
  "    <styles xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <!--\n" +
  "        @rotate 旋转角度，从1到360\n" +
  "        -->\n" +
  "        <style id=\"!string\" xdef:ref=\"style.xdef\"/>\n" +
  "    </styles>\n" +
  "\n" +
  "    <defaultFont xdef:ref=\"font.xdef\"/>\n" +
  "\n" +
  "    <sheets xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <sheet name=\"!string\" xdef:name=\"ExcelSheet\" defaultColumnWidth=\"double\" defaultRowHeight=\"double\">\n" +
  "            <table xdef:ref=\"excel-table.xdef\"/>\n" +
  "\n" +
  "            <images xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <!--\n" +
  "                @print 控制图片是否被打印。套打对应的背景图片不需要被打印\n" +
  "                -->\n" +
  "                <image name=\"!string\" xdef:name=\"ExcelImage\" imgType=\"string\"\n" +
  "                       print=\"!boolean=true\" noChangeAspect=\"!boolean=false\" rotateDegree=\"!double=0\">\n" +
  "                    <anchor xdef:name=\"ExcelClientAnchor\"\n" +
  "                            xdef:ref=\"anchor.xdef\"\n" +
  "                            type=\"enum:io.nop.excel.model.constants.ExcelAnchorType\"/>\n" +
  "                    <!-- data为对应图片数据 -->\n" +
  "                    <data>base64-bytes</data>\n" +
  "                    <description>string</description>\n" +
  "                    <linkUrl>string</linkUrl>\n" +
  "                    <linkExpr>report-expr</linkExpr>\n" +
  "                    <testExpr>xpl-predicate</testExpr>\n" +
  "                    <dataExpr>report-expr</dataExpr>\n" +
  "                </image>\n" +
  "            </images>\n" +
  "\n" +
  "            <charts xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <chart name=\"!string\" xdef:ref=\"chart.xdef\" xdef:name=\"ExcelChartModel\">\n" +
  "                    <anchor xdef:ref=\"ExcelClientAnchor\" />\n" +
  "                    <testExpr>xpl-predicate</testExpr>\n" +
  "                </chart>\n" +
  "            </charts>\n" +
  "\n" +
  "            <conditionalStyles xdef:body-type=\"list\" xdef:key-attr=\"range\">\n" +
  "                <!--\n" +
  "                当条件满足时，将对指定区间单元格的样式进行增量修改\n" +
  "                -->\n" +
  "                <conditionalStyle range=\"!string\" xdef:name=\"ExcelConditionalStyle\">\n" +
  "                    <when xdef:ref=\"/nop/schema/query/filter.xdef\"/>\n" +
  "                    <style xdef:ref=\"style.xdef\"/>\n" +
  "                </conditionalStyle>\n" +
  "            </conditionalStyles>\n" +
  "\n" +
  "            <annotations xdef:body-type=\"list\" xdef:key-attr=\"range\">\n" +
  "                <!--\n" +
  "                行区间的类型标注。例如标记表头，表旁，表尾等\n" +
  "                -->\n" +
  "                <annotation range=\"!string\" type=\"!string\" xdef:name=\"ExcelAnnotation\"/>\n" +
  "            </annotations>\n" +
  "\n" +
  "            <sheetOptions xdef:name=\"ExcelSheetOptions\" splitHorizontal=\"int\" splitVertical=\"int\"\n" +
  "                          fitToPage=\"!boolean=false\"/>\n" +
  "\n" +
  "            <sheetProtection xdef:ref=\"sheet-protection.xdef\"/>\n" +
  "\n" +
  "            <dataValidations xdef:body-type=\"list\">\n" +
  "                <!---\n" +
  "                  @sqref 必需。应用此验证规则的单元格或范围。\n" +
  "                  @type 必需。验证类型：'whole', 'decimal', 'list', 'date', 'time', 'textLength', 'custom'。\n" +
  "                  @allowBlank 可选。允许为空，\"1\" 表示 true。\n" +
  "                  @showInputMessage 可选。显示输入消息，\"1\" 表示 true。\n" +
  "                  @promptTitle 可选。输入提示标题。\n" +
  "                  @prompt 可选。输入提示内容。\n" +
  "                  @showErrorMessage 可选。显示错误消息，\"1\" 表示 true。\n" +
  "                  @errorStyle 可选。错误样式：'stop', 'warning', 'information'。\n" +
  "                  @errorTitle 可选。错误标题。\n" +
  "                  @error 必需（当showErrorMessage=\"1\"时）。错误消息内容。\n" +
  "                  @imeMode 可选。输入法模式，主要用于东亚语言输入法控制。\n" +
  "                      - 'noControl'：不控制IME（默认）\n" +
  "                      - 'off'：关闭IME（英文模式）\n" +
  "                      - 'on'：开启IME（中文/日文/韩文输入模式）\n" +
  "                      - 'disabled'：禁用IME\n" +
  "                      - 'hiragana'：平假名模式（日文）\n" +
  "                      - 'fullKatakana'：全角片假名模式（日文）\n" +
  "                      - 'halfKatakana'：半角片假名模式（日文）\n" +
  "                      - 'fullAlpha'：全角字母模式\n" +
  "                      - 'halfAlpha'：半角字母模式\n" +
  "                      - 'fullHangul'：全角韩文模式\n" +
  "                      - 'halfHangul'：半角韩文模式\n" +
  "                  @showDropDown 可选。显示下拉列表，\"1\" 表示 true（仅对list类型有效）。\n" +
  "                  @id 可选。Excel内部使用的GUID标识符。\n" +
  "                -->\n" +
  "                <dataValidation xdef:name=\"ExcelDataValidation\" sqref=\"!string\"\n" +
  "                                type=\"enum:io.nop.excel.model.constants.ExcelDataValidationType\"\n" +
  "                                operator=\"enum:io.nop.excel.model.constants.ExcelDataValidationOperator\"\n" +
  "                                allowBlank=\"boolean\" showInputMessage=\"boolean\"\n" +
  "                                promptTitle=\"string\" prompt=\"string\"\n" +
  "                                showErrorMessage=\"boolean\" showDropDown=\"boolean\"\n" +
  "                                errorStyle=\"enum:io.nop.excel.model.constants.ExcelDataValidationErrorStyle\"\n" +
  "                                errorTitle=\"string\" error=\"string\"\n" +
  "                                imeMode=\"enum:io.nop.excel.model.constants.ExcelDataValidationImeMode\"\n" +
  "                                id=\"string\"\n" +
  "                >\n" +
  "                    <!--\n" +
  "                        <formula1> 必需。第一个公式或值。\n" +
  "                        - 对于数值类型：表示最小值或比较值\n" +
  "                        - 对于 list 类型：表示列表源，如 \"选项1,选项2,选项3\" 或 Sheet1!\u{24}A\u{24}1:\u{24}A\u{24}5\n" +
  "                        - 对于 textLength：表示文本长度限制\n" +
  "                    -->\n" +
  "                    <formula1>string</formula1>\n" +
  "\n" +
  "                    <!--\n" +
  "                        <formula2> 可选。第二个公式或值。\n" +
  "                        - 主要用于 between 和 notBetween 操作符，表示最大值\n" +
  "                        - 对于其他操作符通常为空\n" +
  "                    -->\n" +
  "                    <formula2>string</formula2>\n" +
  "                </dataValidation>\n" +
  "            </dataValidations>\n" +
  "\n" +
  "            <pageSetup xdef:ref=\"page-setup.xdef\"/>\n" +
  "\n" +
  "            <pageMargins xdef:ref=\"page-margins.xdef\"/>\n" +
  "\n" +
  "            <pageBreaks xdef:name=\"ExcelPageBreaks\">\n" +
  "                <cols>int-list</cols>\n" +
  "                <rows>int-list</rows>\n" +
  "            </pageBreaks>\n" +
  "\n" +
  "            <!--\n" +
  "            @sheetVarName 如果非空，则所有顶层的非展开单元格中的field实际都对应于此对象中的field。\n" +
  "                    例如 sheetVarName=entity, 则field=x 实际对应 entity.x\n" +
  "                    如果没有指定sheetVarName, 则field=x，实际对应scope.getValue('x')\n" +
  "            -->\n" +
  "            <model xdef:name=\"XptSheetModel\" sheetVarName=\"string\"\n" +
  "                   defaultRowExtendForSibling=\"boolean\" defaultColExtendForSibling=\"boolean\"\n" +
  "                   loopVarName=\"var-name\" loopIndexName=\"var-name\" loopItemsName=\"var-name\">\n" +
  "                <!--\n" +
  "                如果返回false，则跳过当前sheet的生成。判断通过之后才会执行beginLoop\n" +
  "                -->\n" +
  "                <testExpr>xpl-predicate</testExpr>\n" +
  "\n" +
  "                <!--\n" +
  "                可以根据模板生成多个sheet。 beginLoop如果返回数组，则针对数组中的每一项都生成一个Sheet\n" +
  "                -->\n" +
  "                <beginLoop>xpl</beginLoop>\n" +
  "                <endLoop>xpl</endLoop>\n" +
  "\n" +
  "                <!--\n" +
  "                动态生成sheet的名称，返回值类型必须是字符串\n" +
  "                -->\n" +
  "                <sheetNameExpr>xpl</sheetNameExpr>\n" +
  "\n" +
  "                <beforeExpand>xpl</beforeExpand>\n" +
  "                <afterExpand>xpl</afterExpand>\n" +
  "\n" +
  "            </model>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "\n" +
  "    <!--\n" +
  "    @dump 如果为true，则每一步展开的中间结果都会输出为html\n" +
  "    @dumpDir 配置了dumpDir，则dump的时候会输出到此目录下\n" +
  "    -->\n" +
  "    <model xdef:name=\"XptWorkbookModel\" loopVarName=\"var-name\" loopIndexName=\"var-name\" loopItemsName=\"var-name\"\n" +
  "           removeHiddenCell=\"!boolean=false\" maxSheetNameLength=\"int\" dump=\"boolean\" dumpDir=\"string\">\n" +
  "        <beginLoop>xpl</beginLoop>\n" +
  "        <endLoop>xpl</endLoop>\n" +
  "\n" +
  "        <beforeExpand>xpl</beforeExpand>\n" +
  "        <afterExpand>xpl</afterExpand>\n" +
  "\n" +
  "        <editors xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "            <editor id=\"!string\" xdef:name=\"XptXplModel\">xpl-xjson</editor>\n" +
  "        </editors>\n" +
  "\n" +
  "        <viewers xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "            <viewer id=\"!string\" xdef:ref=\"XptXplModel\"/>\n" +
  "        </viewers>\n" +
  "\n" +
  "        <!--\n" +
  "        @param 报表参数声明。引擎在展开前校验/回填默认值并注入 scope 的 param 变量，模板内以 \u{24}{param.xxx} 取值\n" +
  "        -->\n" +
  "        <params xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "            <param name=\"!string\" xdef:name=\"XptParamModel\"\n" +
  "                   type=\"!std-data-type\" label=\"string\"\n" +
  "                   required=\"!boolean=false\" defaultValue=\"string\" multiple=\"!boolean=false\"\n" +
  "                   controlType=\"string\" dependsOn=\"string\" dictName=\"string\" optionsSql=\"string\"\n" +
  "                   querySpace=\"string\">\n" +
  "                <options xdef:body-type=\"list\">\n" +
  "                    <option label=\"string\" value=\"string\"/>\n" +
  "                </options>\n" +
  "            </param>\n" +
  "        </params>\n" +
  "    </model>\n" +
  "</workbook>"

///|
///文本常量 xdef_text_77
let xdef_text_77 : String = "<gateway x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "         xdef:bean-package=\"io.nop.gateway.model\" xdef:name=\"GatewayModel\">\n" +
  "\n" +
  "    <routes xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <!--\n" +
  "        整体执行过程如下：match => requestMapping => onRequest => invoke|forward => onResponse => responseMapping\n" +
  "\n" +
  "        流式返回时：\n" +
  "        [拦截器onStreamElement] → [路由onStreamElement] → [elementMapping]\n" +
  "\n" +
  "        @unwrapResponse 如果设置为true，则gateway返回给调用者的不是ApiResponse，而是ApiResponse的body\n" +
  "        @errorRouteId 如果配置了errorRouteId，当发生未被捕获的异常时路由到此route进行处理，它的response将作为response返回。\n" +
  "        -->\n" +
  "        <route id=\"!string\" xdef:name=\"GatewayRouteModel\" unwrapResponse=\"boolean\" errorRouteId=\"string\"\n" +
  "               backendMessageConverter=\"bean-name\">\n" +
  "            <!--\n" +
  "            @path 路径匹配规则（按优先级排序）：\n" +
  "            1. 精确匹配: /api/users\n" +
  "            2. 路径变量: /api/{type} 匹配单段，变量值通过path获取\n" +
  "            3. 后缀匹配: /files/*.json 仅最后一段支持\n" +
  "            4. 前缀+变量: /pages/page_{id}.json 仅最后一段支持\n" +
  "            5. 通配所有: /api/** 或 /api/{*path} 匹配所有剩余路径\n" +
  "            -->\n" +
  "            <match path=\"!string\" xdef:name=\"GatewayMatchModel\" httpMethod=\"csv-set\" xdef:mandatory=\"true\">\n" +
  "                <when>xpl-fn:(request:ApiRequest,svcCtx)=>boolean</when>\n" +
  "            </match>\n" +
  "\n" +
  "            <!--\n" +
  "            request是ApiRequest类型，response是\n" +
  "            @bodyMapping 对应于IRecordMappingManager管理的mapping模型\n" +
  "            -->\n" +
  "            <requestMapping allowHeaders=\"csv-set\" disallowHeaders=\"csv-set\" bodyMapping=\"string\"\n" +
  "                            xdef:name=\"GatewayMessageMappingModel\"\n" +
  "                            xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <header name=\"!string\" value=\"t-expr\" xdef:name=\"GatewayMessageHeaderModel\" xdef:unique-attr=\"name\"/>\n" +
  "            </requestMapping>\n" +
  "\n" +
  "            <!-- request是ApiRequest类型，包含headers,selection,data -->\n" +
  "            <onRequest>xpl-fn:(request:ApiRequest,svcCtx)=>ApiRequest</onRequest>\n" +
  "\n" +
  "            <!--\n" +
  "            如果指定了source，则直接执行source代码。否则调用分布式RPC。source/serviceName/url不允许同时为空\n" +
  "\n" +
  "            @serviceName  分布式RPC的服务名\n" +
  "            @url 如果没有指定serviceName，则需要指定远程路径，会直接调用这里的url，通过body传参\n" +
  "            -->\n" +
  "            <invoke xdef:name=\"GatewayInvokeModel\" serviceName=\"string\" serviceMethod=\"string\"\n" +
  "                    confirmMethod=\"string\" cancelMethod=\"string\"\n" +
  "                    url=\"t-expr\" wrapResponse=\"boolean\" httpMethod=\"string\">\n" +
  "                <source>xpl-fn:(request:ApiRequest,svcCtx)=>any</source>\n" +
  "            </invoke>\n" +
  "\n" +
  "            <!-- 路由到已有的route。执行后返回到本route继续执行onResponse和responseMapping。\n" +
  "             若源路由是streaming模式，则目标路由必须也为流式路由。不满足条件时网关会抛出异常。\n" +
  "             -->\n" +
  "            <forward xdef:name=\"GatewayForwardModel\" routeId=\"string\">\n" +
  "                <!-- 动态计算将要路由到的routeId。它会覆盖routeId属性设置 -->\n" +
  "                <dynamicRoute>xpl-fn:(request,svcCtx)=>string</dynamicRoute>\n" +
  "            </forward>\n" +
  "\n" +
  "            <!-- response是ApiResponse类型，包含headers,selection,data -->\n" +
  "            <onResponse>xpl-fn:(response:ApiResponse,svcCtx)=>ApiResponse</onResponse>\n" +
  "\n" +
  "            <!-- 如果进入streaming传送截断，这里的配置将失效 -->\n" +
  "            <responseMapping xdef:ref=\"GatewayMessageMappingModel\"/>\n" +
  "\n" +
  "            <!--\n" +
  "            整个路由过程中出现任何异常都会调用这里的处理函数。如果内部不处理，则可以继续抛出异常。\n" +
  "             -->\n" +
  "            <onError>xpl-fn:(exception,svcCtx)=>ApiResponse</onError>\n" +
  "\n" +
  "            <!-- 如果启用了streaming模式，则进入流式传输截断，onResponse/responseMapping/onError等部分不再使用。\n" +
  "               如果onRequest/invoke失败，整体没有进入流式传输，则仍然使用上面的配置\n" +
  "\n" +
  "              @contentType SSE场景为 text/event-stream，JSON Lines 则为 application/x-ndjson\n" +
  "\n" +
  "              @bufferEnabled 首段缓冲开关（W7 机制 A 落地，plan 2026-08-15-1116-3）：开启后\n" +
  "                 StreamingProcessor 缓冲层在前 N 个元素（bufferSize）或 T 毫秒（bufferTimeMs，\n" +
  "                 先到者越窗）内不向下游转发；窗口内上游失败 → 经重执行回调（拦截器经\n" +
  "                 IGatewayContext attribute 注入）重订阅；缺省 false = 既有零缓冲直通（零回归）\n" +
  "              @bufferSize 首段缓冲窗口元素数 N（>=1；缺省 10）\n" +
  "              @bufferTimeMs 首段缓冲窗口时长 T 毫秒（>=0；缺省 1000）\n" +
  "             -->\n" +
  "            <streaming xdef:name=\"GatewayStreamingModel\" enabled=\"t-expr\" contentType=\"string\" elementMapping=\"string\"\n" +
  "                       bufferEnabled=\"boolean\" bufferSize=\"int\" bufferTimeMs=\"long\">\n" +
  "                <onStreamStart>xpl-fn:(request, svcCtx)=>void</onStreamStart>\n" +
  "\n" +
  "                <onStreamElement>xpl-fn:(element,svcCtx)=>any</onStreamElement>\n" +
  "\n" +
  "                <!-- 流式处理过程中如果出现问题，此时不能再通过通过onError来返回完整响应，则需要调用onStreamError返回特殊的错误信息 -->\n" +
  "                <onStreamError>xpl-fn:(exception,svcCtx)=>any</onStreamError>\n" +
  "\n" +
  "                <onStreamComplete>xpl-fn:(svcCtx)=>any</onStreamComplete>\n" +
  "            </streaming>\n" +
  "\n" +
  "        </route>\n" +
  "    </routes>\n" +
  "\n" +
  "    <interceptors xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <!--\n" +
  "        @bean 可以在NopIoC容器中配置interceptor对应的bean\n" +
  "        -->\n" +
  "        <interceptor id=\"!xml-name\" bean=\"bean-name\" xdef:name=\"GatewayInterceptorModel\">\n" +
  "            <!-- 匹配条件才执行 -->\n" +
  "            <match xdef:ref=\"GatewayMatchModel\"/>\n" +
  "\n" +
  "            <onRequest>xpl-fn:(request,ctx)=>ApiRequest</onRequest>\n" +
  "\n" +
  "            <onResponse>xpl-fn:(response,svcCtx)=>ApiResponse</onResponse>\n" +
  "\n" +
  "            <onError>xpl-fn:(exception,svcCtx)=>ApiResponse</onError>\n" +
  "\n" +
  "            <onStreamStart>xpl-fn:(request,svcCtx)=>void</onStreamStart>\n" +
  "            <onStreamElement>xpl-fn:(element,svcCtx)=>any</onStreamElement>\n" +
  "            <onStreamError>xpl-fn:(exception,svcCtx)=>any</onStreamError>\n" +
  "            <onStreamComplete>xpl-fn:(svcCtx)=>any</onStreamComplete>\n" +
  "        </interceptor>\n" +
  "    </interceptors>\n" +
  "\n" +
  "</gateway>"

///|
///文本常量 xdef_text_78
let xdef_text_78 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<class x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       xdef:name=\"ClassMetaModel\" xdef:bean-package=\"io.nop.core.model.lang\"\n" +
  "       name=\"!var-name\" package=\"class-name\" displayName=\"string\"\n" +
  "       extends=\"generic-type\" implements=\"generic-type-list\">\n" +
  "\n" +
  "    <description>string</description>\n" +
  "\n" +
  "    <annotations>xml</annotations>\n" +
  "\n" +
  "    <fields xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <field name=\"!prop-name\" displayName=\"string\" xdef:name=\"FieldMetaModel\"\n" +
  "               type=\"generic-type\" dict=\"string\" nullable=\"boolean\">\n" +
  "            <description>string</description>\n" +
  "            <annotations>xml</annotations>\n" +
  "        </field>\n" +
  "    </fields>\n" +
  "\n" +
  "    <methods xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <method id=\"!var-name=@attr:name\" xdef:ref=\"method.xdef\"/>\n" +
  "    </methods>\n" +
  "\n" +
  "    <classes xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <class name=\"!var-name\" xdef:ref=\"ClassMetaModel\"/>\n" +
  "    </classes>\n" +
  "</class>"

///|
///文本常量 xdef_text_79
let xdef_text_79 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<unit x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      xdef:name=\"CompilationUnitModel\" xdef:bean-package=\"io.nop.core.model.lang\">\n" +
  "    <imports xdef:body-type=\"list\" xdef:key-attr=\"as\">\n" +
  "        <import from=\"string\" name=\"!string\" as=\"!string=@attr:name\" xdef:name=\"ImportMetaModel\"/>\n" +
  "    </imports>\n" +
  "\n" +
  "    <classes xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <class name=\"!var-name\" xdef:ref=\"class.xdef\"/>\n" +
  "    </classes>\n" +
  "\n" +
  "    <methods xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <method name=\"!var-name\" xdef:ref=\"method.xdef\"/>\n" +
  "    </methods>\n" +
  "\n" +
  "</unit>"

///|
///文本常量 xdef_text_80
let xdef_text_80 : String = "<method x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "        xdef:name=\"MethodMetaModel\" xdef:bean-package=\"io.nop.core.model.lang\"\n" +
  "        id=\"!var-name=@attr:name\" name=\"!var-name\" displayName=\"string\"\n" +
  "        returnType=\"generic-type\">\n" +
  "    <description>string</description>\n" +
  "    <annotations>xml</annotations>\n" +
  "\n" +
  "    <arg name=\"!var-name\" displayName=\"string\" xdef:name=\"MethodArgMetaModel\"\n" +
  "         type=\"generic-type\" nullable=\"boolean\" xdef:unique-attr=\"name\">\n" +
  "        <description>string</description>\n" +
  "    </arg>\n" +
  "\n" +
  "    <code>string</code>\n" +
  "</method>"

///|
///文本常量 xdef_text_81
let xdef_text_81 : String = "<message x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <field name=\"!string\" displayName=\"string\"\n" +
  "           offset=\"int\" absOffset=\"int\" xdef:unique-attr=\"name\">\n" +
  "        <description>string</description>\n" +
  "        <schema xdef:ref=\"/nop/schema/schema/schema.xdef\"/>\n" +
  "    </field>\n" +
  "</message>"

///|
///文本常量 xdef_text_82
let xdef_text_82 : String = "<borderStyle x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "             xdef:name=\"OfficeBorderStyle\" xdef:bean-package=\"io.nop.office.model\"\n" +
  "             type=\"enum:io.nop.office.model.constants.OfficeLineStyle\"\n" +
  "             weight=\"!int=0\" color=\"string\"/>\n" +
  ""

///|
///文本常量 xdef_text_83
let xdef_text_83 : String = "<doc x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "     xdef:bean-package=\"io.nop.office.doc.model\" xdef:check-ns=\"qr\"\n" +
  "     xdef:name=\"OfficeDocModel\" width=\"!double\" height=\"!double\" background=\"string\">\n" +
  "\n" +
  "    <styles xdef:body-type=\"list\" xdef:key-attr=\"id\"\n" +
  "            xdef:bean-sub-type-prop=\"type\"\n" +
  "            xdef:bean-body-type=\"List&lt;io.nop.office.model.OfficeStyle&gt;\">\n" +
  "        <runStyle id=\"!string\" xdef:ref=\"word-run-style.xdef\" xdef:bean-tag-prop=\"type\"/>\n" +
  "        <paragraphStyle id=\"!string\" xdef:ref=\"word-paragraph-style.xdef\" xdef:bean-tag-prop=\"type\"/>\n" +
  "        <cellStyle id=\"!string\" xdef:ref=\"word-cell-style.xdef\" xdef:bean-tag-prop=\"type\"/>\n" +
  "        <tableStyle id=\"!string\" xdef:ref=\"word-table-style.xdef\" xdef:bean-tag-prop=\"type\"/>\n" +
  "        <listStyle id=\"!string\" xdef:ref=\"word-list-style.xdef\" xdef:bean-tag-prop=\"type\"/>\n" +
  "    </styles>\n" +
  "\n" +
  "    <assets xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <asset name=\"!string\" ext=\"string\" xdef:name=\"OfficeImageAsset\">\n" +
  "            <data>base64-bytes</data>\n" +
  "        </asset>\n" +
  "    </assets>\n" +
  "\n" +
  "    <pages xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <page name=\"!string\" xdef:name=\"OfficeDocPageModel\" orientation=\"string\" width=\"double\" height=\"double\">\n" +
  "            <margins xdef:name=\"OfficePageMargins\"\n" +
  "                     top=\"!double=0\" right=\"!double=0\" bottom=\"!double=0\" left=\"!double=0\"\n" +
  "                     header=\"!double=0\" footer=\"!double=0\" gutter=\"!double=0\"/>\n" +
  "\n" +
  "            <model xdef:name=\"OfficeDocPageTemplateModel\"\n" +
  "                   loopVarName=\"var-name\" loopIndexName=\"var-name\" loopItemsName=\"var-name\">\n" +
  "                <testExpr>xpl-predicate</testExpr>\n" +
  "                <beginLoop>xpl</beginLoop>\n" +
  "                <endLoop>xpl</endLoop>\n" +
  "                <beforeRender>xpl</beforeRender>\n" +
  "                <afterRender>xpl</afterRender>\n" +
  "            </model>\n" +
  "\n" +
  "            <header xdef:body-type=\"list\"\n" +
  "                    xdef:bean-sub-type-prop=\"type\"\n" +
  "                    xdef:bean-body-type=\"List&lt;io.nop.office.doc.model.OfficeBlock>\">\n" +
  "                <p id=\"!string\" xdef:name=\"OfficeParagraphModel\" xdef:bean-tag-prop=\"type\">\n" +
  "                    <style xdef:ref=\"word-paragraph-style.xdef\"/>\n" +
  "                    <model xdef:name=\"OfficeParagraphTemplateModel\"\n" +
  "                           loopVarName=\"var-name\" loopIndexName=\"var-name\" loopItemsName=\"var-name\">\n" +
  "                        <testExpr>xpl-predicate</testExpr>\n" +
  "                        <visibleExpr>xpl</visibleExpr>\n" +
  "                        <beginLoop>xpl</beginLoop>\n" +
  "                        <beforeRender>xpl</beforeRender>\n" +
  "                        <afterRender>xpl</afterRender>\n" +
  "                    </model>\n" +
  "                    <runs xdef:body-type=\"list\" xdef:key-attr=\"id\"\n" +
  "                          xdef:bean-sub-type-prop=\"type\"\n" +
  "                          xdef:bean-body-type=\"List&lt;io.nop.office.doc.model.OfficeRun&gt;\">\n" +
  "                        <r id=\"!string\" xdef:name=\"OfficeRunModel\" xdef:bean-tag-prop=\"type\">\n" +
  "                            <style xdef:ref=\"word-run-style.xdef\"/>\n" +
  "                            <model xdef:name=\"OfficeRunTemplateModel\">\n" +
  "                                <testExpr>xpl-predicate</testExpr>\n" +
  "                                <valueExpr>report-expr</valueExpr>\n" +
  "                                <formatExpr>report-expr</formatExpr>\n" +
  "                                <linkExpr>report-expr</linkExpr>\n" +
  "                                <templateExpr>xpl</templateExpr>\n" +
  "                                <beforeRender>xpl</beforeRender>\n" +
  "                                <afterRender>xpl</afterRender>\n" +
  "                            </model>\n" +
  "                            <t>string</t>\n" +
  "                        </r>\n" +
  "                        <tab id=\"!string\" xdef:name=\"OfficeTabModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                        <br id=\"!string\" xdef:name=\"OfficeBreakModel\" xdef:bean-tag-prop=\"type\" brType=\"string\"/>\n" +
  "                        <link id=\"!string\" xdef:name=\"OfficeLinkModel\" xdef:bean-tag-prop=\"type\"\n" +
  "                              href=\"string\" anchor=\"string\">\n" +
  "                            <model xdef:name=\"OfficeLinkTemplateModel\">\n" +
  "                                <testExpr>xpl-predicate</testExpr>\n" +
  "                                <linkExpr>report-expr</linkExpr>\n" +
  "                                <beforeRender>xpl</beforeRender>\n" +
  "                                <afterRender>xpl</afterRender>\n" +
  "                            </model>\n" +
  "                            <runs xdef:body-type=\"list\" xdef:key-attr=\"id\"\n" +
  "                                  xdef:bean-sub-type-prop=\"type\"\n" +
  "                                  xdef:bean-body-type=\"List&lt;io.nop.office.doc.model.OfficeRun&gt;\">\n" +
  "                                <r id=\"!string\" xdef:ref=\"OfficeRunModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                                <tab id=\"!string\" xdef:ref=\"OfficeTabModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                                <br id=\"!string\" xdef:ref=\"OfficeBreakModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                                <link id=\"!string\" xdef:ref=\"OfficeLinkModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                            </runs>\n" +
  "                        </link>\n" +
  "                    </runs>\n" +
  "                </p>\n" +
  "                <table id=\"!string\" xdef:ref=\"word-table.xdef\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <title id=\"!string\" xdef:name=\"OfficeTitleModel\" xdef:bean-tag-prop=\"type\">\n" +
  "                    <style xdef:ref=\"word-paragraph-style.xdef\"/>\n" +
  "                    <model xdef:name=\"OfficeTitleTemplateModel\"\n" +
  "                           loopVarName=\"var-name\" loopIndexName=\"var-name\" loopItemsName=\"var-name\">\n" +
  "                        <testExpr>xpl-predicate</testExpr>\n" +
  "                        <visibleExpr>xpl</visibleExpr>\n" +
  "                        <beginLoop>xpl</beginLoop>\n" +
  "                        <beforeRender>xpl</beforeRender>\n" +
  "                        <afterRender>xpl</afterRender>\n" +
  "                    </model>\n" +
  "                    <runs xdef:body-type=\"list\" xdef:key-attr=\"id\"\n" +
  "                          xdef:bean-sub-type-prop=\"type\"\n" +
  "                          xdef:bean-body-type=\"List&lt;io.nop.office.doc.model.OfficeRun&gt;\">\n" +
  "                        <r id=\"!string\" xdef:ref=\"OfficeRunModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                        <tab id=\"!string\" xdef:ref=\"OfficeTabModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                        <br id=\"!string\" xdef:ref=\"OfficeBreakModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                        <link id=\"!string\" xdef:ref=\"OfficeLinkModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                    </runs>\n" +
  "                </title>\n" +
  "                <list id=\"!string\" xdef:name=\"OfficeListModel\" xdef:bean-tag-prop=\"type\" numId=\"string\" styleId=\"string\">\n" +
  "                    <model xdef:name=\"OfficeListTemplateModel\"\n" +
  "                           loopVarName=\"var-name\" loopIndexName=\"var-name\" loopItemsName=\"var-name\">\n" +
  "                        <testExpr>xpl-predicate</testExpr>\n" +
  "                        <visibleExpr>xpl</visibleExpr>\n" +
  "                        <beginLoop>xpl</beginLoop>\n" +
  "                        <beforeRender>xpl</beforeRender>\n" +
  "                        <afterRender>xpl</afterRender>\n" +
  "                    </model>\n" +
  "                    <items xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "                        <item id=\"!string\" xdef:name=\"OfficeListItemModel\" level=\"!int=0\">\n" +
  "                            <style xdef:ref=\"word-paragraph-style.xdef\"/>\n" +
  "                            <runs xdef:body-type=\"list\" xdef:key-attr=\"id\"\n" +
  "                                  xdef:bean-sub-type-prop=\"type\"\n" +
  "                                  xdef:bean-body-type=\"List&lt;io.nop.office.doc.model.OfficeRun&gt;\">\n" +
  "                                <r id=\"!string\" xdef:ref=\"OfficeRunModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                                <tab id=\"!string\" xdef:ref=\"OfficeTabModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                                <br id=\"!string\" xdef:ref=\"OfficeBreakModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                                <link id=\"!string\" xdef:ref=\"OfficeLinkModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                            </runs>\n" +
  "                        </item>\n" +
  "                    </items>\n" +
  "                </list>\n" +
  "                <image id=\"!string\" xdef:name=\"OfficeImageModel\" xdef:bean-tag-prop=\"type\"\n" +
  "                       assetRef=\"string\" width=\"double\" height=\"double\">\n" +
  "                    <model xdef:name=\"OfficeImageTemplateModel\">\n" +
  "                        <testExpr>xpl-predicate</testExpr>\n" +
  "                        <dataExpr>report-expr</dataExpr>\n" +
  "                        <beforeRender>xpl</beforeRender>\n" +
  "                        <afterRender>xpl</afterRender>\n" +
  "                        <!-- WI8 image binding (B1): chartBinding and codeBinding are\n" +
  "                             mutually exclusive; default sizes encode B5 (chart 800x400,\n" +
  "                             code 0 = service default / content-fit) -->\n" +
  "                        <chartBinding xdef:name=\"OfficeChartBindingModel\"\n" +
  "                                      width=\"!double=800\" height=\"!double=400\">\n" +
  "                            <optionExpr>xpl</optionExpr>\n" +
  "                        </chartBinding>\n" +
  "                        <codeBinding xdef:name=\"OfficeCodeBindingModel\"\n" +
  "                                     codeType=\"!string\" width=\"!double=0\" height=\"!double=0\">\n" +
  "                            <codeExpr>xpl</codeExpr>\n" +
  "                        </codeBinding>\n" +
  "                    </model>\n" +
  "                </image>\n" +
  "                <hyperlink id=\"!string\" xdef:name=\"OfficeHyperlinkModel\" xdef:bean-tag-prop=\"type\"\n" +
  "                           href=\"string\" anchor=\"string\">\n" +
  "                    <model xdef:name=\"OfficeHyperlinkTemplateModel\">\n" +
  "                        <testExpr>xpl-predicate</testExpr>\n" +
  "                        <linkExpr>report-expr</linkExpr>\n" +
  "                        <beforeRender>xpl</beforeRender>\n" +
  "                        <afterRender>xpl</afterRender>\n" +
  "                    </model>\n" +
  "                    <runs xdef:body-type=\"list\" xdef:key-attr=\"id\"\n" +
  "                          xdef:bean-sub-type-prop=\"type\"\n" +
  "                          xdef:bean-body-type=\"List&lt;io.nop.office.doc.model.OfficeRun&gt;\">\n" +
  "                        <r id=\"!string\" xdef:ref=\"OfficeRunModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                        <tab id=\"!string\" xdef:ref=\"OfficeTabModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                        <br id=\"!string\" xdef:ref=\"OfficeBreakModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                        <link id=\"!string\" xdef:ref=\"OfficeLinkModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                    </runs>\n" +
  "                </hyperlink>\n" +
  "                <separator id=\"!string\" xdef:name=\"OfficeSeparatorModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <pageBreak id=\"!string\" xdef:name=\"OfficePageBreakModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "            </header>\n" +
  "\n" +
  "            <footer xdef:body-type=\"list\"\n" +
  "                    xdef:bean-sub-type-prop=\"type\"\n" +
  "                    xdef:bean-body-type=\"List&lt;io.nop.office.doc.model.OfficeBlock>\">\n" +
  "                <p id=\"!string\" xdef:ref=\"OfficeParagraphModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <table id=\"!string\" xdef:ref=\"word-table.xdef\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <title id=\"!string\" xdef:ref=\"OfficeTitleModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <list id=\"!string\" xdef:ref=\"OfficeListModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <image id=\"!string\" xdef:ref=\"OfficeImageModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <hyperlink id=\"!string\" xdef:ref=\"OfficeHyperlinkModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <separator id=\"!string\" xdef:ref=\"OfficeSeparatorModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <pageBreak id=\"!string\" xdef:ref=\"OfficePageBreakModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "            </footer>\n" +
  "\n" +
  "            <body xdef:body-type=\"list\"\n" +
  "                  xdef:bean-sub-type-prop=\"type\"\n" +
  "                  xdef:bean-body-type=\"List&lt;io.nop.office.doc.model.OfficeBlock>\">\n" +
  "                <p id=\"!string\" xdef:ref=\"OfficeParagraphModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <table id=\"!string\" xdef:ref=\"word-table.xdef\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <title id=\"!string\" xdef:ref=\"OfficeTitleModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <list id=\"!string\" xdef:ref=\"OfficeListModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <image id=\"!string\" xdef:ref=\"OfficeImageModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <hyperlink id=\"!string\" xdef:ref=\"OfficeHyperlinkModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <separator id=\"!string\" xdef:ref=\"OfficeSeparatorModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "                <pageBreak id=\"!string\" xdef:ref=\"OfficePageBreakModel\" xdef:bean-tag-prop=\"type\"/>\n" +
  "            </body>\n" +
  "        </page>\n" +
  "    </pages>\n" +
  "\n" +
  "    <model xdef:name=\"OfficeDocTemplateModel\"\n" +
  "           loopVarName=\"var-name\" loopIndexName=\"var-name\" loopItemsName=\"var-name\"\n" +
  "           dump=\"!boolean=false\" normalizeQuote=\"!boolean=false\"\n" +
  "           deleteAllAfterConfigTable=\"!boolean=false\" dumpFile=\"string\">\n" +
  "        <importLibs>csv-list</importLibs>\n" +
  "        <testExpr>xpl-predicate</testExpr>\n" +
  "        <beginLoop>xpl</beginLoop>\n" +
  "        <endLoop>xpl</endLoop>\n" +
  "        <beforeGen>xpl</beforeGen>\n" +
  "        <afterGen>xpl</afterGen>\n" +
  "    </model>\n" +
  "</doc>\n" +
  ""

///|
///文本常量 xdef_text_84
let xdef_text_84 : String = "<font x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      xdef:name=\"OfficeFont\" xdef:bean-package=\"io.nop.office.model\"\n" +
  "      fontSize=\"float\" charSet=\"int\"\n" +
  "      fontName=\"string\" fontFamily=\"string\" fontColor=\"string\"\n" +
  "      italic=\"!boolean=false\" bold=\"!boolean=false\" strikeout=\"!boolean=false\"\n" +
  "      underlineStyle=\"enum:io.nop.office.model.constants.OfficeFontUnderline\"\n" +
  "      verticalAlign=\"enum:io.nop.office.model.constants.OfficeFontVerticalAlign\"/>\n" +
  ""

///|
///文本常量 xdef_text_85
let xdef_text_85 : String = "<style x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       xdef:name=\"WordCellStyle\" xdef:bean-package=\"io.nop.office.model\"\n" +
  "       id=\"string\" name=\"string\" type=\"string\" basedOn=\"string\" default=\"!boolean=false\" backgroundColor=\"string\"\n" +
  "       verticalAlign=\"enum:io.nop.office.model.constants.OfficeVerticalAlignment\">\n" +
  "    <font xdef:ref=\"font.xdef\"/>\n" +
  "    <topBorder xdef:name=\"WordBorderStyle\" xdef:ref=\"border-style.xdef\"/>\n" +
  "    <bottomBorder xdef:ref=\"WordBorderStyle\"/>\n" +
  "    <leftBorder xdef:ref=\"WordBorderStyle\"/>\n" +
  "    <rightBorder xdef:ref=\"WordBorderStyle\"/>\n" +
  "</style>\n" +
  ""

///|
///文本常量 xdef_text_86
let xdef_text_86 : String = "<style x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       xdef:name=\"WordListStyle\" xdef:bean-package=\"io.nop.office.model\"\n" +
  "       id=\"string\" name=\"string\" type=\"string\" basedOn=\"string\" default=\"!boolean=false\"\n" +
  "       numFmt=\"string\" lvlText=\"string\" start=\"!int=1\" level=\"!int=0\" indent=\"double-pt\"/>\n" +
  ""

///|
///文本常量 xdef_text_87
let xdef_text_87 : String = "<style x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       xdef:name=\"WordParagraphStyle\" xdef:bean-package=\"io.nop.office.model\"\n" +
  "       id=\"string\" name=\"string\" type=\"string\" basedOn=\"string\" default=\"!boolean=false\"\n" +
  "       titleLevel=\"int\"\n" +
  "       align=\"enum:io.nop.office.model.constants.OfficeHorizontalAlignment\"\n" +
  "       leftIndent=\"double-pt\" rightIndent=\"double-pt\" firstLineIndent=\"double-pt\"\n" +
  "       lineSpacing=\"double-pt\" spaceBefore=\"double-pt\" spaceAfter=\"double-pt\"/>\n" +
  ""

///|
///文本常量 xdef_text_88
let xdef_text_88 : String = "<style x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       xdef:name=\"WordRunStyle\" xdef:bean-package=\"io.nop.office.model\"\n" +
  "       id=\"string\" name=\"string\" type=\"string\" basedOn=\"string\" default=\"!boolean=false\" highlightColor=\"string\">\n" +
  "    <font xdef:ref=\"font.xdef\"/>\n" +
  "</style>\n" +
  ""

///|
///文本常量 xdef_text_89
let xdef_text_89 : String = "<style x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       xdef:name=\"WordTableStyle\" xdef:bean-package=\"io.nop.office.model\"\n" +
  "       id=\"string\" name=\"string\" type=\"string\" basedOn=\"string\" default=\"!boolean=false\" width=\"double-pt\"\n" +
  "       align=\"enum:io.nop.office.model.constants.OfficeHorizontalAlignment\">\n" +
  "    <cellStyle xdef:ref=\"word-cell-style.xdef\"/>\n" +
  "</style>\n" +
  ""

///|
///文本常量 xdef_text_90
let xdef_text_90 : String = "<table x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       xdef:name=\"WordTable\" xdef:bean-package=\"io.nop.office.doc.model\"\n" +
  "       xdef:bean-extends-type=\"io.nop.core.model.table.impl.AbstractTable&lt;io.nop.office.doc.model.WordTableRow&gt;\"\n" +
  "       id=\"string\" styleId=\"string\">\n" +
  "\n" +
  "    <cols xdef:body-type=\"list\">\n" +
  "        <col width=\"double\" xdef:name=\"WordTableColumnConfig\"\n" +
  "             styleId=\"string\" hidden=\"!boolean=false\">\n" +
  "            <model xdef:name=\"WordTableColumnTemplateModel\">\n" +
  "                <widthExpr>report-expr</widthExpr>\n" +
  "                <styleIdExpr>report-expr</styleIdExpr>\n" +
  "                <hiddenExpr>xpl</hiddenExpr>\n" +
  "            </model>\n" +
  "        </col>\n" +
  "    </cols>\n" +
  "\n" +
  "    <model xdef:name=\"WordTableTemplateModel\" renderType=\"string\">\n" +
  "        <testExpr>xpl-predicate</testExpr>\n" +
  "        <dataExpr>report-expr</dataExpr>\n" +
  "        <expandExpr>xpl</expandExpr>\n" +
  "        <styleIdExpr>report-expr</styleIdExpr>\n" +
  "        <beforeRender>xpl</beforeRender>\n" +
  "        <afterRender>xpl</afterRender>\n" +
  "    </model>\n" +
  "\n" +
  "    <rows xdef:body-type=\"list\">\n" +
  "        <row xdef:name=\"WordTableRow\"\n" +
  "             styleId=\"string\" height=\"double\" id=\"string\" hidden=\"!boolean=false\"\n" +
  "             xdef:bean-extends-type=\"io.nop.core.model.table.impl.AbstractRow\">\n" +
  "            <model xdef:name=\"WordTableRowTemplateModel\">\n" +
  "                <testExpr>xpl-predicate</testExpr>\n" +
  "                <visibleExpr>xpl</visibleExpr>\n" +
  "                <styleIdExpr>report-expr</styleIdExpr>\n" +
  "                <heightExpr>report-expr</heightExpr>\n" +
  "            </model>\n" +
  "            <cells xdef:body-type=\"list\">\n" +
  "                <cell id=\"string\" mergeAcross=\"!int=0\" mergeDown=\"!int=0\"\n" +
  "                      xdef:name=\"WordTableCell\"\n" +
  "                      xdef:bean-extends-type=\"io.nop.core.model.table.impl.AbstractCell\"\n" +
  "                      styleId=\"string\" comment=\"string\" value=\"string\">\n" +
  "                    <model xdef:name=\"WordTableCellTemplateModel\"\n" +
  "                           name=\"string\" field=\"prop-path\" ds=\"var-name\"\n" +
  "                           editorId=\"var-name\" viewerId=\"var-name\">\n" +
  "                        <testExpr>xpl-predicate</testExpr>\n" +
  "                        <valueExpr>report-expr</valueExpr>\n" +
  "                        <formatExpr>report-expr</formatExpr>\n" +
  "                        <styleIdExpr>report-expr</styleIdExpr>\n" +
  "                        <linkExpr>report-expr</linkExpr>\n" +
  "                        <processExpr>report-expr</processExpr>\n" +
  "                    </model>\n" +
  "                </cell>\n" +
  "            </cells>\n" +
  "        </row>\n" +
  "    </rows>\n" +
  "</table>\n" +
  ""

///|
///文本常量 xdef_text_91
let xdef_text_91 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "@maxStringSize 字符串参数长度超过此长度值之后需要被当作clob看待，采用clob相关的方法去设置\n" +
  "@keywordQuote 列名如果是数据库的关键字，则需要进行转义。这里指定转义时使用的quote字符\n" +
  "@keywordUnderscore 关键字是否允许以下划线为第一个字符。oracle不允许。\n" +
  "@defaultNullsFirst 缺省按照升序排序时，null被被认为是最小还是最大\n" +
  "@streamingFetchSize 查询结果集时，如果数据量很大，则采用streaming方式去获取数据，可能需要设置fetchSize标记。比如MySQL要求设置fetchSize为Integer.MIN_VALUE\n" +
  "-->\n" +
  "<dialect xdef:name=\"DialectModel\" xdef:bean-package=\"io.nop.dao.dialect.model\"\n" +
  "         x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "         xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "         class=\"class-name\" maxStringSize=\"int\" maxBytesSize=\"int\"\n" +
  "         keywordQuote=\"char\" keywordUnderscore=\"boolean=true\"\n" +
  "         defaultNullsFirst=\"boolean\" streamingFetchSize=\"int\"\n" +
  "         tableNameCase=\"enum:io.nop.commons.text.CharacterCase\" columnNameCase=\"enum:io.nop.commons.text.CharacterCase\"\n" +
  ">\n" +
  "\n" +
  "    <driverClassName xdef:mandatory=\"true\">!class-name</driverClassName>\n" +
  "    <dbProductNames xdef:mandatory=\"true\">!csv-set</dbProductNames>\n" +
  "    <jdbcUrlPattern xdef:mandatory=\"true\">!string</jdbcUrlPattern>\n" +
  "\n" +
  "    <sqlExceptionTranslator>class-name</sqlExceptionTranslator>\n" +
  "\n" +
  "    <paginationHandler>class-name</paginationHandler>\n" +
  "\n" +
  "    <!-- JDBC使用这个类存取GEOMETRY类型数据。 IDataTypeHandler类型 -->\n" +
  "    <geometryTypeHandler>class-name</geometryTypeHandler>\n" +
  "\n" +
  "    <jsonTypeHandler>class-name</jsonTypeHandler>\n" +
  "\n" +
  "    <!-- 【merge note / Plan 2307 V4】原 WI11 处置（保留 <upsertHandler> 死配置仅为兼容）已被\n" +
  "        master 侧全量移除取代：xdef 元素与 _DialectModel.upsertHandler 冻结字段一并删除\n" +
  "        （零消费方、零配置使用，删除后 schema 与模型一致，无失配窗口；全仓 dialect xml\n" +
  "        零引用）。ours WI11 裁定文档的\"元素保留\"条目按此归档。 -->\n" +
  "\n" +
  "    <!--\n" +
  "    @supportUpdateTableAlias update语句是否允许表别名。例如 update my_table a where ...\n" +
  "        WI10b 行为注记：EQL 文法与 transform 均接受别名（o.col 可解析），打印期统一抑制别名输出\n" +
  "        （单表 UPDATE 语义无损归一化，flag 翻转不改变输出）。勿按本标志在打印器分支输出——\n" +
  "        \"按 flag 打印\"=静默抑制，已裁定不成立；勿设编译期拒绝门（全方言 false ⇒ 拒绝语义无损写法，\n" +
  "        纯 BC 破坏零收益）。别名语义承载化（多表 UPDATE 文法 WI 立项）时必须以编译期能力门接线。\n" +
  "    @supportDeleteTableAlias delete语句是否允许表别名。例如 delete my_table a where ...\n" +
  "        WI10b 行为注记：同 supportUpdateTableAlias（接受并归一化，单表 DELETE 语义无损）。\n" +
  "    @supportSavePoint\n" +
  "        @deprecated 预留未接线（全仓零消费点）。属性保留、配置兼容（default.dialect.xml 已配 true），勿新增消费依赖。\n" +
  "    @supportTransaction\n" +
  "        @deprecated 预留未接线（全仓零消费点）。属性保留、配置兼容，勿新增消费依赖。\n" +
  "    @supportSequence\n" +
  "        @deprecated 预留未接线（isSupportSequence 唯一调用方为测试；序列 SQL 供给走\n" +
  "        getCreateSequenceSql/getSequenceNextValSql）。属性保留、配置兼容，勿新增消费依赖。\n" +
  "    @supportNullsFirst 对于不支持的数据库，可以通过\n" +
  "        order by if(isnull(field),0,1), field来模拟\n" +
  "    @supportReturningForUpdate Update语句增加returning子句支持\n" +
  "    @supportOutputForUpdate Update语句支持output子句\n" +
  "        WI10b 注记：EQL v1 无 OUTPUT lowering，本标志为能力声明（唯一 true 载体 mssql）；\n" +
  "        MSSQL OUTPUT 语义立项（文法 WI，plan-first）时必须消费本标志。\n" +
  "    @supportUpdateFromJoin WI10b 注记：EQL 文法暂无 UPDATE..FROM（解析失败=响亮），本标志为方言能力声明；\n" +
  "        UPDATE..FROM 文法 WI 立项（plan-first）时必须接线本标志（EqlTransformVisitor#visitSqlUpdate 编译期门）。\n" +
  "    @supportTruncateTable WI10b 注记：EQL 永不消费本标志（TRUNCATE 进 EQL 为 roadmap ledger 永久否决项）；\n" +
  "        保留为 JDBC/DAO 层能力声明，勿在 EQL 内新增消费。\n" +
  "    @supportDeleteFromJoin WI10b 注记：EQL 文法暂无多表 DELETE（解析失败=响亮），本标志为方言能力声明；\n" +
  "        DELETE 多表文法 WI 立项（plan-first）时必须接线本标志。\n" +
  "    @supportILike WI10b 注记：本标志当前无运行时消费点；ilike 的真实门是方言函数表\n" +
  "        （getFunction(\"ilike\") 取不到即报 nop.err.eql.not-support-ilike-operator）。勿将本标志接为\n" +
  "        第二道门——postgresql 继承 false 但已注册 ilike 函数且工作正常，接标志即引入假阴性。\n" +
  "    @useGetStringForDate 使用ResultSet.getString来获取日期时间类型的值。\n" +
  "        h2数据库的Date类型读取存在问题。1899以前的日期按照Date读取会少一天，例如1899-02-03会变成1899-02-02。所以需要改成按照字符串格式读取\n" +
  "    @useAsInFrom select xx from t as v 这种语句是否允许使用as，oracle不允许使用as\n" +
  "    @supportUpsert (Plan 2380 Phase 2) EQL upsert 语句能力位。缺省 false = 编译含 upsert 的语句时\n" +
  "        编译期报错 nop.err.eql.dialect-not-support-feature（feature=upsert），不静默产出目标库不支持的 SQL。\n" +
  "        取值必须与 io.nop.dao.jdbc.UpsertStatements#resolveUpsertStyle 的结论一致：形态解析器返回 null\n" +
  "        （无原生 upsert）的方言本标志必须为 false。方言 XML 的 <features> 是逐属性合并的，子方言会从父方言\n" +
  "        继承 true，因此凡\"父方言 true 而本方言形态解析 null\"者必须显式写 false（postgis/duckdb 即属此列，\n" +
  "        已随 Plan 2380 纳入 UpsertStyle 的 PG 族前缀表，故为 true）。\n" +
  "    @supportReturningForInsert (Plan 2380 Phase 2) INSERT 上返回投影列表形式（无 INTO 宿主变量）的\n" +
  "        RETURNING 能力位。语义只覆盖投影列表形式，**不是**\"该库有没有 RETURNING 子句\"。与既有的\n" +
  "        supportReturningForUpdate 分立：分立是因为两者方言支持集合不同（duckdb 支持 INSERT/DELETE 的\n" +
  "        RETURNING 却不支持 UPDATE 的），且本次扩展不得改动 supportReturningForUpdate 的既有取值（BC）。\n" +
  "    @supportReturningForDelete (Plan 2380 Phase 2) DELETE 上返回投影列表形式的 RETURNING 能力位。\n" +
  "        语义边界同上，与 supportReturningForInsert 同样分立。\n" +
  "    @supportDdlTransaction 该方言的 DDL 能否在显式事务中回滚。语义严格限定为「DDL 可回滚」，\n" +
  "        缺省 false（未配置 = 不支持，保守缺省，绝无 null→true），只有显式 true 才算支持。\n" +
  "        隐式提交方言（MySQL 族、Oracle 族、H2 族）永不置 true：它们的 DDL 会隐式提交事务，\n" +
  "        「失败整体回滚」在这些库上不成立，不得声称可回滚；MSSQL/PostgreSQL/DuckDB 等也必须在\n" +
  "        真库验证通过后才可考虑 true。翻转判据（缺一不可）：(1) 有测试证明该方言文件显式取值；\n" +
  "        (2) 真库上 true 路径失败注入零残留；(3) 同一方言 false 路径（检查点/DIRTY 可检测）通过；\n" +
  "        (4) 多库验证矩阵与 owner doc 同步；(5) 不得仅凭 H2 或其它隐式提交方言的证据翻转。\n" +
  "        与已废弃的 supportTransaction 不同：后者是未接线的旧位（见上），不能表达「DDL 可回滚」。\n" +
  "        消费点：迁移引擎按本能力位决定迁移单元走事务回滚还是检查点协议。\n" +
  "    @alterColumnRequiresFullDefinition (Plan 2678 WI16 Phase 2) 该方言的 ALTER COLUMN/MODIFY\n" +
  "        是否替换整列定义：true = 改 nullability/default 时必须携带新类型（整列定义语义），\n" +
  "        false = 支持按面子句（SET/DROP NOT NULL、SET/DROP DEFAULT）独立变更。\n" +
  "        取值矩阵（plan 2678 D2）：mysql 族（mysql/mariadb，mysql5.7 继承）/oracle 族（含\n" +
  "        oracle-reverse）/mssql = true [文档]；h2 族（WI15 H2 实测）/postgres 族/duckdb = false [文档]；\n" +
  "        db2/dm/es/tdengine = false [未实测，保守缺省，翻转归 WI17 真库矩阵]。\n" +
  "        缺省 false（未配置 = 不要求整列定义，保守缺省，绝无 null→true）。\n" +
  "        G-9 翻转判据：任何取值翻转须有真库 T3 取证（依据五条缺一不可，见\n" +
  "        ai-dev/design/nop-db-migration/03-dialect-and-ddl.md §八），归 WI17 执行。\n" +
  "        消费点：nop-db-migration AlterColumnHandler pre-check（能力位 true 且变更缺 newType\n" +
  "        即响亮失败），取代已废除的精确名前缀集合 FULL_DEFINITION_DIALECT_PREFIXES。\n" +
  "    -->\n" +
  "    <!-- WI12（plan 38 交付⑤）：supportValuesTableSource = FROM (VALUES …) 表源能力位。缺省 false = 编译含 VALUES 表源的查询时编译期报错（feature=valuesTableSource）。h2(+h2gis)/postgresql(+postgis+duckdb)/mssql 配置 true [文档]；mysql 族/oracle 族/db2/dm/tdengine 不配置（响亮或未取证）。 -->\n" +
  "    <features xdef:name=\"DialectFeatures\" xdef:mandatory=\"true\"\n" +
  "              supportExecuteLargeUpdate=\"boolean\" supportLargeMaxRows=\"boolean\"\n" +
  "              supportTransaction=\"boolean\" supportSavePoint=\"boolean\"\n" +
  "              supportBatchUpdate=\"boolean\" supportBatchUpdateCount=\"boolean\"\n" +
  "              supportSequence=\"boolean\" supportTruncateTable=\"boolean\"\n" +
  "              supportUpdateTableAlias=\"boolean\" supportDeleteTableAlias=\"boolean\"\n" +
  "              supportRowValueConstructor=\"boolean\" supportUpdateFromJoin=\"boolean\"\n" +
  "              supportQueryTimeout=\"boolean\" supportWithAsClause=\"boolean\"\n" +
  "              supportDeleteFromJoin=\"boolean\" supportILike=\"boolean\"\n" +
  "              supportNullsFirst=\"boolean\" useGetStringForDate=\"boolean\"\n" +
  "              supportFullJoin=\"boolean\" supportRightJoin=\"boolean\" supportSomeSubQuery=\"boolean\"\n" +
  "              supportReturningForUpdate=\"boolean\" supportOutputForUpdate=\"boolean\"\n" +
  "              useAsInFrom=\"boolean\"\n" +
  "              supportWindowFrameRows=\"boolean\" supportWindowFrameRange=\"boolean\" supportWindowFrameGroups=\"boolean\"\n" +
  "              supportLateral=\"boolean\"\n" +
  "              supportValuesTableSource=\"boolean\"\n" +
  "              supportRollup=\"boolean\" supportCube=\"boolean\"\n" +
  "              supportUpsert=\"boolean\"\n" +
  "              supportReturningForInsert=\"boolean\" supportReturningForDelete=\"boolean\"\n" +
  "              supportDdlTransaction=\"boolean\"\n" +
  "              alterColumnRequiresFullDefinition=\"boolean\"\n" +
  "    />\n" +
  "    <!-- WI5（plan 2665）：supportDdlTransaction = 该方言的 DDL 能否在显式事务中回滚。\n" +
  "         缺省 false；隐式提交方言（MySQL 族/Oracle 族/H2 族）永不 true；生产方言只有在\n" +
  "         真库验证通过后才可翻转（判据见上方 javadoc）。迁移引擎据此选择事务回滚还是\n" +
  "         检查点/DIRTY 协议。 -->\n" +
  "    <!-- WI7b（plan 37）：supportRollup/supportCube = GROUP BY 位置 grouping 操作符\n" +
  "         ROLLUP(...)/CUBE(...) 能力位（EqlTransformVisitor.visitSqlGroupingOp 消费）。\n" +
  "         分立两标志：mysql 函数式 ROLLUP 8.4.3+ 才有（超 G-1 基线 8.0.31）而 CUBE 永无，\n" +
  "         successor 触发条件不同。未配置归一为 false（编译期\n" +
  "         nop.err.eql.dialect-not-support-feature，feature=rollup|cube）。 -->\n" +
  "\n" +
  "\n" +
  "    <!--\n" +
  "     保留的关键字。如果关键字成为列名，则需要用quote来回避\n" +
  "    -->\n" +
  "    <reservedKeywords xdef:mandatory=\"true\">prop-name-set</reservedKeywords>\n" +
  "\n" +
  "    <!--\n" +
  "    特殊的关键字可能无法通过quote来回避，只能重新命名，例如Oracle中全大写的ROWID不能作为列名，无论是否quote\n" +
  "    -->\n" +
  "    <rename>string-map</rename>\n" +
  "\n" +
  "    <!--\n" +
  "    @escapeSlash 对sql字符串字面量进行转义时，是否需要将\\转义为\\\\\n" +
  "    @exceptKeyword 集合算子 EXCEPT 输出的关键字，如 Oracle 配置 minus。特殊值 none = 方言无该集合算子，\n" +
  "        编译含 EXCEPT [ ALL] 的查询时显式报错（WI3 版本门）。未配置时使用缺省关键字 except\n" +
  "    @intersectKeyword 集合算子 INTERSECT 输出的关键字。特殊值 none = 方言无该集合算子，\n" +
  "        编译含 INTERSECT [ ALL] 的查询时显式报错（WI3 版本门；MySQL <= 8.0.30、MariaDB <= 10.2\n" +
  "        无 INTERSECT/EXCEPT）。未配置时使用缺省关键字 intersect\n" +
  "    -->\n" +
  "    <sqls xdef:name=\"DialectSqls\" xdef:mandatory=\"true\" escapeSlash=\"boolean\" exceptKeyword=\"string\"\n" +
  "          intersectKeyword=\"string\"\n" +
  "          insertKeyword=\"string\" updateKeyword=\"string\" trueString=\"string='1'\" falseString=\"string='0'\">\n" +
  "\n" +
  "        <!--\n" +
  "        在数据库层面将字符串转换为**日期**类型的表达式，如 `DATE '{value:yyyy-MM-dd}'`，\n" +
  "        其中，`{value:<pattern>}` 表示 JDBC 层按 `<pattern>` 对 `LocalDate` 进行格式化，且\n" +
  "        `{value:}` 为固定形式，只有 `<pattern>` 是可变的，并采用 `DateTimeFormatter` 的格式规范\n" +
  "        -->\n" +
  "        <dateLiteral>string</dateLiteral>\n" +
  "        <!--\n" +
  "        在数据库层面将字符串转换为**时间**类型的表达式，如 `TIME '{value:HH:mm:ss}'`，\n" +
  "        其中，`{value:<pattern>}` 表示 JDBC 层按 `<pattern>` 对 `LocalTime` 进行格式化，且\n" +
  "        `{value:}` 为固定形式，只有 `<pattern>` 是可变的，并采用 `DateTimeFormatter` 的格式规范\n" +
  "        -->\n" +
  "        <timeLiteral>string</timeLiteral>\n" +
  "        <!--\n" +
  "        在数据库层面将字符串转换为**日期时间**类型的表达式，如 `TIMESTAMP '{value:yyyy-MM-dd HH:mm:ss}'`，\n" +
  "        其中，`{value:<pattern>}` 表示 JDBC 层按 `<pattern>` 对 `LocalDateTime` 进行格式化，且\n" +
  "        `{value:}` 为固定形式，只有 `<pattern>` 是可变的，并采用 `DateTimeFormatter` 的格式规范\n" +
  "        -->\n" +
  "        <dateTimeLiteral>string</dateTimeLiteral>\n" +
  "        <!--\n" +
  "        在数据库层面将字符串转换为**时间戳**类型的表达式，如 `TIMESTAMP '{value:yyyy-MM-dd HH:mm:ss.nnnnnnnnn}'`，\n" +
  "        其中，`{value:<pattern>}` 表示 JDBC 层按 `<pattern>` 对 `Timestamp` 进行格式化，且\n" +
  "        `{value:}` 为固定形式，只有 `<pattern>` 是可变的，并采用 `DateTimeFormatter` 的格式规范\n" +
  "        -->\n" +
  "        <timestampLiteral>string</timestampLiteral>\n" +
  "\n" +
  "        <!--\n" +
  "        WI1 BUG-5 骨架（WI7b 是逐方言模板内容的唯一 owner）：INTERVAL 字面量的\n" +
  "        数据库层输出模板。未配置时为空。占位符形态由 WI7b 裁定（如 {value}/{unit}），\n" +
  "        本 WI 不填任何方言模板内容。\n" +
  "        -->\n" +
  "        <sqlIntervalLiteral>string</sqlIntervalLiteral>\n" +
  "\n" +
  "        <!-- 通过 {sequenceName}来表示参数 -->\n" +
  "        <sequenceNextVal>string</sequenceNextVal>\n" +
  "\n" +
  "        <createSequence>string</createSequence>\n" +
  "\n" +
  "        <dropSequence>string</dropSequence>\n" +
  "\n" +
  "        <dropTable>string</dropTable>\n" +
  "\n" +
  "        <selectFromDual>string</selectFromDual>\n" +
  "\n" +
  "        <!--\n" +
  "        在锁定选中行的语法中，追加到 select 语句的部分，如\n" +
  "        `select xxx from x where y for update` 中的 `for update`\n" +
  "        -->\n" +
  "        <forUpdate>string</forUpdate>\n" +
  "        <!--\n" +
  "        WI12（plan 38）：`FOR UPDATE NOWAIT` 的锁后缀文本（presence = 能力 + 文本二合一）。\n" +
  "        已配置 = 方言支持 nowait 锁选项且输出该文本；未配置 = EQL 编译 nowait=true 的查询时\n" +
  "        编译期报错（nop.err.eql.dialect-not-support-feature, feature=forUpdateNowait）。\n" +
  "        消费点 = AstToSqlGenerator.printForUpdate（SqlQuerySelect.nowait）。\n" +
  "        继承链显式关断形态 = `<forUpdateNowait x:override=\"replace\"/>`（空 = 未配置）。\n" +
  "        -->\n" +
  "        <forUpdateNowait>string</forUpdateNowait>\n" +
  "        <!--\n" +
  "        WI12（plan 38 交付②）：`FOR UPDATE SKIP LOCKED` 的锁后缀文本。值面契约与\n" +
  "        `<forUpdateNowait>` 一致（presence = 能力 + 文本二合一；未配置 = 编译期报错\n" +
  "        feature=forUpdateSkipLocked；继承链显式关断 = `x:override=\"replace\"` 空覆盖）。\n" +
  "        消费点 = AstToSqlGenerator.printForUpdate（SqlQuerySelect.skipLocked）。\n" +
  "        -->\n" +
  "        <forUpdateSkipLocked>string</forUpdateSkipLocked>\n" +
  "        <!--\n" +
  "        在 `from table_name` 后面追加的关于锁的 SQL 语句，如\n" +
  "        `SELECT xxx FROM x WITH (TABLOCKX)` 中的 `WITH (TABLOCKX)`\n" +
  "        -->\n" +
  "        <lockHint>string</lockHint>\n" +
  "\n" +
  "        <validationQuery>string</validationQuery>\n" +
  "\n" +
  "        <!--\n" +
  "        对象存在性检查模板，参数通常为字符串字面量：\n" +
  "        schemaName, tableName, columnName, indexName, constraintName, sequenceName, viewName\n" +
  "        -->\n" +
  "        <tableExists>string</tableExists>\n" +
  "        <columnExists>string</columnExists>\n" +
  "        <indexExists>string</indexExists>\n" +
  "        <foreignKeyExists>string</foreignKeyExists>\n" +
  "        <sequenceExists>string</sequenceExists>\n" +
  "        <viewExists>string</viewExists>\n" +
  "    </sqls>\n" +
  "\n" +
  "    <errorCodes xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!-- [错误代码映射]\n" +
  "        > 在标签内是以逗号分隔的、不含空白字符的异常错误码（`SQLException#getErrorCode`）、\n" +
  "        > 异常状态（`SQLException#getSQLState`）列表，如 `03000,42000,42601,42602,42622,42804,42P01`。\n" +
  "        > 当执行 SQL 得到的 `SQLException` 中的异常错误码或异常状态在该列表内，\n" +
  "        > 则将转换为 `name` 所对应的 `ErrorCode` 后再抛出。\n" +
  "        >\n" +
  "        > 如果 JDBC 驱动（如 DuckDB）抛出的 `SQLException` 没有提供具体的异常错误码和异常状态信息，\n" +
  "        > 则可以采用正则表达式匹配异常信息（SQLException#getMessage），\n" +
  "        > 但需要将该正则表达式中的空白字符替换为 `_`，如 `.+_with_name_.+_does_not_exist.*`，\n" +
  "        > 其将匹配 `Table with name AUTH_USER does not exist!` 异常。\n" +
  "        > 注：正则表达式默认做多行、大小写无关匹配，且 `.` 包含换行符\n" +
  "\n" +
  "        @useSqlState 设置此属性为true时，使用SQLState变量来映射，而不是ErrorCode。例如PostgreSQL数据库\n" +
  "        -->\n" +
  "        <errorCode name=\"!string\" xdef:bean-body-prop=\"values\" useSqlState=\"boolean\"\n" +
  "                   xdef:name=\"DialectErrorCodeModel\">!word-set</errorCode>\n" +
  "    </errorCodes>\n" +
  "\n" +
  "    <functions xdef:body-type=\"list\" xdef:key-attr=\"name\"\n" +
  "               xdef:bean-body-type=\"List&lt;io.nop.dao.dialect.model.ISqlFunctionModel>\">\n" +
  "        <!--\n" +
  "         @returnFirstArgType 返回类型是否与第一个参数的类型相同\n" +
  "        -->\n" +
  "        <template name=\"!string\" returnType=\"std-sql-type\" argTypes=\"std-sql-type-list\"\n" +
  "                  xdef:name=\"SqlTemplateModel\" returnFirstArgType=\"!boolean=false\" onlyForWindowExpr=\"!boolean=false\"\n" +
  "                  xdef:bean-tag-prop=\"type\">\n" +
  "            <description>string</description>\n" +
  "            <!--\n" +
  "            如果非空，则在单元测试中调用此函数来测试数据库是否支持此函数\n" +
  "            -->\n" +
  "            <testSql>string</testSql>\n" +
  "            <source xdef:mandatory=\"true\">!string</source>\n" +
  "        </template>\n" +
  "\n" +
  "        <function name=\"!string\" className=\"class-name\" xdef:name=\"SqlFunctionModel\" xdef:bean-tag-prop=\"type\">\n" +
  "            <description>string</description>\n" +
  "            <testSql>string</testSql>\n" +
  "        </function>\n" +
  "\n" +
  "        <!--\n" +
  "        sql数据库内部支持的原生函数。\n" +
  "        @hasParenthesis 数据库引擎是否要求函数调用要有括号。在eql语法中总是要求函数调用有括号，但是数据库引擎可能强制要求没有。\n" +
  "            例如oracle中的sysdate\n" +
  "        @argTypes 指定函数参数的类型\n" +
  "        @realName 数据库中的函数名。在dialect中声明的函数名为标准函数名，它会尽量在多个数据库之间保持一致。realName为对应的数据库中的实现函数名\n" +
  "        @special 需要特殊语法支持的函数\n" +
  "        @returnFirstArgType 返回类型是否与第一个参数的类型相同\n" +
  "        -->\n" +
  "        <native name=\"!string\" returnType=\"std-sql-type\" hasParenthesis=\"boolean=true\" argTypes=\"std-sql-type-list\"\n" +
  "                minArgCount=\"int\" maxArgCount=\"int\" realName=\"string\" special=\"boolean\"\n" +
  "                onlyForWindowExpr=\"!boolean=false\"\n" +
  "                xdef:name=\"SqlNativeFunctionModel\" returnFirstArgType=\"!boolean=false\"\n" +
  "                xdef:bean-tag-prop=\"type\">\n" +
  "            <description>string</description>\n" +
  "            <testSql>string</testSql>\n" +
  "        </native>\n" +
  "    </functions>\n" +
  "\n" +
  "    <sqlDataTypes xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        @alias 数据类型的别名列表，通过逗号分隔\n" +
  "        @allowPrecision 类型定义是否已经隐含假定了precision，因此不允许在SQL类型定义中再指定precision。\n" +
  "           allowPrecision为false时，precision仍然可以有值，它表示的是隐含定义的precision\n" +
  "        @code 数据库中的类型名称。oracle数据库中对DATETIME和DATE类型是不区分的，但是这两者原则上应该映射为不同的StdSqlType，\n" +
  "           此时可以通过code来实现区分。即name为DATETIME和DATE，但是code设置为DATE\n" +
  "        @deprecated 虽然数据库支持，但是应用程序并不会使用此类型。IDialect.stdToNativeType转换时会忽略此类型\n" +
  "        -->\n" +
  "        <sqlDataType xdef:name=\"SqlDataTypeModel\" name=\"!string\" code=\"string\" alias=\"csv-set\" allowPrecision=\"boolean\"\n" +
  "                     precision=\"int\" scale=\"int\" stdSqlType=\"!std-sql-type\" jdbcBinder=\"class-name\"\n" +
  "                     deprecated=\"!boolean=false\" allowExceedPrecision=\"!boolean=false\"\n" +
  "        />\n" +
  "    </sqlDataTypes>\n" +
  "\n" +
  "    <discoverySqls xdef:mandatory=\"true\" xdef:name=\"DialectDiscoverySqls\">\n" +
  "        <!--\n" +
  "        查询所有视图的定义\n" +
  "        -->\n" +
  "        <selectViews>string</selectViews>\n" +
  "        <selectTables>string</selectTables>\n" +
  "        <selectIndexes>string</selectIndexes>\n" +
  "        <selectConstaints>string</selectConstaints>\n" +
  "        <selectCatalogs>string</selectCatalogs>\n" +
  "        <selectSchemas>string</selectSchemas>\n" +
  "        <selectTableComments>string</selectTableComments>\n" +
  "        <selectTableColumnComments>string</selectTableColumnComments>\n" +
  "        <selectViewComments>string</selectViewComments>\n" +
  "        <selectViewColumnComments>string</selectViewColumnComments>\n" +
  "        <selectPrimaryKeys>string</selectPrimaryKeys>\n" +
  "        <selectSequences>string</selectSequences>\n" +
  "    </discoverySqls>\n" +
  "\n" +
  "    <allSchemaPattern>string</allSchemaPattern>\n" +
  "\n" +
  "</dialect>\n" +
  ""

///|
///文本常量 xdef_text_92
let xdef_text_92 : String = "<dict name=\"string\" label=\"!string\" valueType=\"string\"\n" +
  "      locale=\"string\" static=\"!boolean=false\" tagSet=\"csv-set\"\n" +
  "      deprecated=\"!boolean=false\" internal=\"!boolean=false\" normalized=\"!boolean=false\"\n" +
  "      xdef:bean-class=\"io.nop.api.core.beans.DictBean\"\n" +
  "      x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  ">\n" +
  "    <description>string</description>\n" +
  "\n" +
  "    <option xdef:unique-attr=\"value\" xdef:bean-class=\"io.nop.api.core.beans.DictOptionBean\"\n" +
  "            label=\"!string\" value=\"string\" code=\"string\" group=\"string\" description=\"string\"\n" +
  "            deprecated=\"!boolean=false\" internal=\"!boolean=false\" />\n" +
  "</dict>\n" +
  ""

///|
///文本常量 xdef_text_93
let xdef_text_93 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "\n" +
  "<!--\n" +
  " @name [实体名] 实体的名称，一般情况下与类名相同\n" +
  " @displayName [显示名]\n" +
  " @className [实体类名] 生成的实体类的类名\n" +
  " @tableName [表名]\n" +
  " @readonly [是否只读]\n" +
  " @tableView [是否视图]\n" +
  " @persistDriver [持久化存储机制] 缺省为jdbc，使用关系数据库存储\n" +
  " @useShard [是否启用分库分表]\n" +
  " @useWorkflow [是否启用工作流支持]\n" +
  " @tagSet [自定义标签列表]\n" +
  " @querySpace [查询空间]\n" +
  " @shardProp [分区属性]\n" +
  " @useGlobalCache [是否启用全局缓存]\n" +
  " @useRevision [是否启用数据修订支持] 启用数据修订要求实体上具有nopRevType/nopRevBeginVer/nopRevEndVer等字段，\n" +
  "     当实体数据发生修改时不会直接修改原记录，而是会修改原记录的nopRevEndVer字段，并插入一条新的记录。\n" +
  " @registerShortName [是否注册短名称] 一般情况下会自动注册实体类的短名称，从而使得eql语句中可以使用短类名，简化sql编写。\n" +
  " @useTenant [是否启用租户]\n" +
  " @tenantProp [租户id列] 租户id所对应的column的name。如果useTenant为true，tenantProp的缺省值为nopTenant。tenant字段一般不在主键集合中\n" +
  " @useLogicalDelete [是否启用逻辑删除] 如果启用逻辑删除，则delete动作将设置deleteFlag属性为1，而不是发出delete语句。查询的时候并不会自动按照\n" +
  "   deleteFlag过滤，选择权交给调用者。\n" +
  " @deleteFlagProp [逻辑删除属性]\n" +
  " @deleteVersionProp [逻辑删除版本列] 逻辑删除时，为了保持唯一键索引的有效性，需要将deleteVersion设置为当前时间，而正常情况下则设置为0。\n" +
  " @notGenCode [是否生成代码] 如果设置为true，则代码生成时将跳过本实体对象，不为它生成实体类。当我们引用其他模块的实体类时应该设置此属性，\n" +
  " 从而避免在本模块中生成其他模块的实体类。\n" +
  " @versionProp [版本列的名称] version机制提供了内置的乐观锁实现。它的数据类型应该是long或者int。\n" +
  " @kvTable [是否键值对表] 表示当前表作为key-value接口保存单个field对应的值。所谓的横表转纵表，就是把普通的table转换为kvTable。\n" +
  "      kvTable为true要求实体对象必须实现IOrmKeyValueTable接口\n" +
  " @checkVersionWhenLazyLoad [是否在延迟加载后检查乐观锁版本] 延迟加载属性之后检查数据的乐观锁版本是否发生变化。\n" +
  "   如果发生变化，则抛出异常。因为乐观锁版本发生变化表示实体上的属性来自于两个版本的修改，从而破坏了数据一致性。\n" +
  " @dimensionalType [数仓维度分类]\n" +
  " @dbCatalog [数据库目录]\n" +
  " @dbSchema [数据库模式]\n" +
  " @dbPkName [数据库主键名]\n" +
  " @creatorProp [创建者属性]\n" +
  " @createTimeProp [创建时间属性]\n" +
  " @updaterProp [更新者属性]\n" +
  " @updateTimeProp [更新时间属性]\n" +
  " @labelProp [标签属性]\n" +
  " @stateProp [状态属性]\n" +
  " @entityModeEnabled [是否启用实体模式]\n" +
  " @noPrimaryKey [是否没有主键] 视图对象有可能没有主键，此时不支持延迟加载，所有字段都是eager字段，而且在session缓存里也没有记录\n" +
  " -->\n" +
  "<entity name=\"!class-name\" className=\"class-name\" displayName=\"string\" tableName=\"!string\"\n" +
  "        readonly=\"!boolean=false\" tableView=\"!boolean=false\" kvTable=\"!boolean=false\" querySpace=\"string=default\"\n" +
  "        persistDriver=\"string=jdbc\" tagSet=\"tag-set\" noPrimaryKey=\"!boolean=false\"\n" +
  "        useShard=\"!boolean=false\" shardProp=\"var-name\" useGlobalCache=\"!boolean=false\"\n" +
  "        useTenant=\"!boolean=false\" tenantProp=\"var-name\"\n" +
  "        useWorkflow=\"!boolean=false\" useRevision=\"!boolean=false\"\n" +
  "        useLogicalDelete=\"!boolean=false\" deleteFlagProp=\"var-name\" deleteVersionProp=\"var-name\"\n" +
  "        versionProp=\"var-name\" dbCatalog=\"string\" dbSchema=\"string\" dbPkName=\"string\"\n" +
  "        createrProp=\"var-name\" createTimeProp=\"var-name\" updaterProp=\"var-name\" updateTimeProp=\"var-name\"\n" +
  "        notGenCode=\"!boolean=false\" registerShortName=\"!boolean=false\"\n" +
  "        maxBatchLoadSize=\"int\" checkVersionWhenLazyLoad=\"!boolean=true\"\n" +
  "        labelProp=\"string\" stateProp=\"var-name\"\n" +
  "        entityModeEnabled=\"!boolean=false\" dimensionalType=\"string\"\n" +
  "        biz:moduleId=\"string\"\n" +
  "        orm:mappingPropName1=\"string\" orm:mappingPropName2=\"string\"\n" +
  "        orm:mappingPropDisplayName1=\"string\" orm:mappingPropDisplayName2=\"string\"\n" +
  "        orm:bizKeyProp=\"string\" orm:approverIdProp=\"string\"\n" +
  "        xdef:default-extends=\"/nop/core/defaults/default.entity.xml\"\n" +
  "        xdef:name=\"OrmEntityModel\" xdef:bean-package=\"io.nop.orm.model\"\n" +
  "        x:schema=\"/nop/schema/xdef.xdef\" xdef:check-ns=\"ui,biz\"\n" +
  "        xmlns:ui=\"ui\" xmlns:biz=\"biz\" xmlns:orm=\"orm\"\n" +
  "        xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  ">\n" +
  "    <!-- [SQL文本] 当实体实际对应数据库视图时，这里为视图的定义SQL语句 -->\n" +
  "    <sqlText>string</sqlText>\n" +
  "\n" +
  "    <!-- [注释] -->\n" +
  "    <comment>string</comment>\n" +
  "\n" +
  "    <filters xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <filter name=\"!var-name\" value=\"any\" xdef:name=\"OrmEntityFilterModel\"/>\n" +
  "    </filters>\n" +
  "\n" +
  "    <!-- 每个column都对应实体上的一个属性。relation本身不创建新的对象属性，而是使用上的属性所覆盖 -->\n" +
  "    <columns xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "          column必须是原子数据类型，它对应于数据库中的字段。其他属性都根据column字段的值衍生而来。\n" +
  "\n" +
  "          @name java实体属性名\n" +
  "          @code 数据库中的列名。code也必须是唯一的\n" +
  "          @propId 每个列都对应唯一的propId。生成代码的时候propId会编程PROP_ID_{propName}这样的常量定义。\n" +
  "            数据库中字段定义顺序与propId顺序一致。propId从1开始，与列的index并不一致，而且从兼容性考虑，propId之间有可能存在被忽略的值\n" +
  "            （例如某字段被从数据库删除，它对应的propId忽略，但是程序中已经使用的其他propId值不变）。当实体修改内容作为json格式保存到数据库中时，\n" +
  "            为减少存储空间，会按照[[propId,oldValue,newValue]]的格式进行存储。\n" +
  "          @primary [是否主键]\n" +
  "          @lazy [是否延迟加载] 如果设置为true，则装载实体时缺省情况下该字段会被延迟加载。clob和blob字段生成代码时会缺省设置为lazy=true\n" +
  "          @mandatory [是否非空] 如果设置为true，则不允许为null或者空字符串\n" +
  "          @sqlText 如果不为空，则表示是sql视图字段，字段为只读列，值不允许被修改。查询的时候会使用sqlText作为获取数据的表达式。\n" +
  "          @fixedValue 字段的值总是取固定值。例如通过一个大宽表来同时支持多个业务实体对象时，可以通过类型列来区分不同的实体类型\n" +
  "        -->\n" +
  "        <column name=\"!var-name\" code=\"!string\" propId=\"!int=0\" displayName=\"string\"\n" +
  "                insertable=\"!boolean=true\" updatable=\"!boolean=true\" jsonPath=\"string\"\n" +
  "                domain=\"string\" stdDomain=\"string\" stdDataType=\"std-data-type\" nativeSqlType=\"string\"\n" +
  "                stdSqlType=\"!std-sql-type\" precision=\"int\" scale=\"int\"\n" +
  "                primary=\"!boolean=false\" fixedValue=\"string\"\n" +
  "                lazy=\"!boolean=false\" sqlText=\"string\" defaultValue=\"string\"\n" +
  "                comment=\"string\" uiHint=\"string\" notGenCode=\"!boolean=false\"\n" +
  "                ui:show=\"string\" ui:control=\"string\" ui:rootLevel=\"string\"\n" +
  "                tagSet=\"tag-set\" mandatory=\"!boolean=false\" xdef:name=\"OrmColumnModel\">\n" +
  "        </column>\n" +
  "    </columns>\n" +
  "\n" +
  "    <aliases xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        关联表上的字段可以通过alias映射为主实体的属性，从而简化程序编写\n" +
  "        -->\n" +
  "        <alias name=\"!prop-name\" displayName=\"string\" propPath=\"!string\" type=\"!generic-type\"\n" +
  "               notGenCode=\"!boolean=false\" tagSet=\"tag-set\"\n" +
  "               xdef:name=\"OrmAliasModel\"/>\n" +
  "    </aliases>\n" +
  "\n" +
  "    <computes xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        根据当前字段值计算得到的属性。在java对象上可以通过get/set方法来实现getter/setter，也可以通过这里的脚本配置来实现。\n" +
  "        compute的结果不会被自动缓存，每次访问都会重新计算。\n" +
  "        -->\n" +
  "        <compute name=\"!prop-name\" displayName=\"string\" type=\"generic-type\" notGenCode=\"!boolean=false\"\n" +
  "                 xdef:name=\"OrmComputePropModel\" tagSet=\"tag-set\" ui:control=\"string\">\n" +
  "            <args xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <arg name=\"!prop-name\" displayName=\"string\" type=\"!generic-type\" xdef:name=\"OrmComputeArgModel\"/>\n" +
  "            </args>\n" +
  "            <getter>xpl</getter>\n" +
  "            <setter>xpl</setter>\n" +
  "        </compute>\n" +
  "    </computes>\n" +
  "\n" +
  "    <!--\n" +
  "       @refPropName [反向关联属性名]  reference在子表上定义，name为子表上对应主表实体的属性名。如果要求主表也反向关联子表，则\n" +
  "         refProp可以用来指定主表上反向关联子表的关联属性名。 例如name=parent, refProp=children\n" +
  "       @embedded 是否是嵌入在主实体中的关联属性。例如json字段，或者graphql远程存储等情况下\n" +
  "       @queryable 是否可以通过eql语法实现关联查询\n" +
  "       @autoCascadeDelete 是否在数据库层面自动实现级联删除\n" +
  "       @cascadeDelete 删除主表时是否自动删除子表\n" +
  "     -->\n" +
  "    <xdef:define xdef:name=\"OrmReferenceModel\" name=\"!prop-name\" displayName=\"string\" persistDriver=\"string\"\n" +
  "                 refEntityName=\"!class-name\" refPropName=\"prop-name\" refDisplayName=\"string\"\n" +
  "                 queryable=\"!boolean=true\" maxBatchLoadSize=\"int\"\n" +
  "                 ui:control=\"string\"\n" +
  "                 tagSet=\"tag-set\" embedded=\"!boolean=false\" notGenCode=\"!boolean=false\"\n" +
  "                 cascadeDelete=\"!boolean=false\" autoCascadeDelete=\"!boolean=false\" xdef:bean-tag-prop=\"type\"\n" +
  "    >\n" +
  "        <comment>string</comment>\n" +
  "\n" +
  "        <!--\n" +
  "        必须是关联到相关实体的主键上\n" +
  "        -->\n" +
  "        <join xdef:body-type=\"list\" xdef:default-override=\"replace\">\n" +
  "            <on leftProp=\"prop-name\" leftValue=\"any\" rightProp=\"prop-name\" rightValue=\"any\"\n" +
  "                xdef:name=\"OrmJoinOnModel\" xdef:allow-multiple=\"true\"/>\n" +
  "        </join>\n" +
  "\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <relations xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:bean-child-name=\"relation\"\n" +
  "               xdef:bean-body-type=\"List&lt;io.nop.orm.model.OrmReferenceModel>\">\n" +
  "        <!--\n" +
  "         @constraint 外键约束名\n" +
  "         @ignoreDepends 在计算表的拓扑依赖顺序时，是否忽略对此关联表的依赖。出现循环依赖时需要进行标注。\n" +
  "         @reverseDepends 一般情况下to-one应该是子表指向父表。而在一对一关联时，reverseDepends=true表示是从父表指向子表。\n" +
  "         -->\n" +
  "        <to-one name=\"!prop-name\" oneToOne=\"!boolean=false\"\n" +
  "                constraint=\"string\" ignoreDepends=\"!boolean=false\" reverseDepends=\"!boolean=false\"\n" +
  "                xdef:name=\"OrmToOneReferenceModel\" xdef:ref=\"OrmReferenceModel\">\n" +
  "            <!--\n" +
  "            一对多的外键关联中父表对象可以存在集合属性来反向引用子表。集合对象可以定义keyProp，并支持排序条件。\n" +
  "            -->\n" +
  "            <ref-set keyProp=\"prop-name\" xdef:name=\"OrmRefSetModel\">\n" +
  "                <sort xdef:ref=\"/nop/schema/query/order-by.xdef\"/>\n" +
  "            </ref-set>\n" +
  "        </to-one>\n" +
  "\n" +
  "        <!--\n" +
  "         @keyProp 如果指定keyProp，则一对多集合中的元素以keyProp为唯一键，因此可以通过属性语法访问。\n" +
  "         例如children集合的keyProp为id, 则children.myElm表示访问children集合中id=myElm的元素。如果child实体设置了kvTable=true，\n" +
  "         则children.myElm实际返回的是children.findById(\"myElm\").getFieldValue()\n" +
  "         @maxSize 如果大于0，则限制集合中的元素个数不能超过maxSize，否则会抛出异常\n" +
  "        -->\n" +
  "        <to-many name=\"!prop-name\" keyProp=\"prop-name\" useGlobalCache=\"!boolean=false\"\n" +
  "                 maxSize=\"int\"\n" +
  "                 xdef:name=\"OrmToManyReferenceModel\" xdef:ref=\"OrmReferenceModel\">\n" +
  "            <sort xdef:ref=\"/nop/schema/query/order-by.xdef\"/>\n" +
  "        </to-many>\n" +
  "    </relations>\n" +
  "\n" +
  "    <components xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        多个字段可能构成一个component对象。component对象如果实现了IOrmComponent接口，则其结果可以被缓存。它的内部实现会自动实现与实体属性的同步\n" +
  "        @needFlush 如果needFlush为true，则保存到数据库之前需要调用IOrmComponent.flushToEntity将组件内部的变换更新到实体字段上\n" +
  "        -->\n" +
  "        <component xdef:name=\"OrmComponentModel\" name=\"!string\" displayName=\"string\" className=\"!class-name\"\n" +
  "                   notGenCode=\"!boolean=false\" needFlush=\"!boolean=true\" tagSet=\"tag-set\"\n" +
  "                   xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:bean-body-prop=\"props\">\n" +
  "            <prop name=\"!var-name\" column=\"!var-name\" xdef:name=\"OrmComponentPropModel\"/>\n" +
  "        </component>\n" +
  "    </components>\n" +
  "\n" +
  "    <unique-keys xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!-- 唯一键\n" +
  "         @constraint 唯一键在数据库中所对应的约束名\n" +
  "         @columns 逗号分隔的列名（name）的列表\n" +
  "         -->\n" +
  "        <unique-key xdef:name=\"OrmUniqueKeyModel\" name=\"!string\" displayName=\"string\" columns=\"!csv-list\"\n" +
  "                    constraint=\"string\" tagSet=\"tag-set\">\n" +
  "            <comment>string</comment>\n" +
  "        </unique-key>\n" +
  "    </unique-keys>\n" +
  "\n" +
  "    <indexes xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!-- 索引\n" +
  "         @unique [是否唯一索引]\n" +
  "         @indexType [索引类型]\n" +
  "         @columns [列名列表]\n" +
  "         -->\n" +
  "        <index xdef:name=\"OrmIndexModel\" name=\"!var-name\" displayName=\"string\" unique=\"boolean\"\n" +
  "               indexType=\"string\" comment=\"string\" tagSet=\"tag-set\">\n" +
  "            <!--\n" +
  "            @desc [是否降序]\n" +
  "            -->\n" +
  "            <column xdef:unique-attr=\"name\" xdef:name=\"OrmIndexColumnModel\" name=\"!var-name\" desc=\"boolean\"\n" +
  "                    xdef:mandatory=\"true\"/>\n" +
  "        </index>\n" +
  "    </indexes>\n" +
  "\n" +
  "</entity>"

///|
///文本常量 xdef_text_94
let xdef_text_94 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "-->\n" +
  "<interceptor x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "             xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "             xdef:name=\"OrmInterceptorModel\" xdef:bean-package=\"io.nop.orm.model.interceptor\">\n" +
  "\n" +
  "    <entity name=\"!class-name\" xdef:name=\"OrmInterceptorEntityModel\" xdef:key-attr=\"id\"\n" +
  "            xdef:unique-attr=\"name\" xdef:bean-prop=\"entities\" xdef:bean-body-prop=\"actions\"\n" +
  "            xdef:body-type=\"list\" xdef:bean-body-type=\"List&lt;io.nop.orm.model.interceptor.OrmInterceptorActionModel>\">\n" +
  "        <!--\n" +
  "        @order 当存在多个同名的action时，由order决定执行顺序\n" +
  "        -->\n" +
  "        <pre-save id=\"!string\" xdef:bean-tag-prop=\"event\" xdef:name=\"OrmInterceptorActionModel\" order=\"!int=100\">\n" +
  "            <source>xpl</source>\n" +
  "        </pre-save>\n" +
  "\n" +
  "        <pre-update id=\"!string\" xdef:ref=\"OrmInterceptorActionModel\"/>\n" +
  "\n" +
  "        <pre-delete id=\"!string\" xdef:ref=\"OrmInterceptorActionModel\"/>\n" +
  "\n" +
  "        <post-reset id=\"!string\" xdef:ref=\"OrmInterceptorActionModel\"/>\n" +
  "\n" +
  "        <post-save id=\"!string\" xdef:ref=\"OrmInterceptorActionModel\"/>\n" +
  "\n" +
  "        <post-update id=\"!string\" xdef:ref=\"OrmInterceptorActionModel\"/>\n" +
  "\n" +
  "        <post-delete id=\"!string\" xdef:ref=\"OrmInterceptorActionModel\"/>\n" +
  "\n" +
  "        <post-load id=\"!string\" xdef:ref=\"OrmInterceptorActionModel\"/>\n" +
  "    </entity>\n" +
  "</interceptor>"

///|
///文本常量 xdef_text_95
let xdef_text_95 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "-->\n" +
  "<orm x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "     xdef:name=\"OrmModel\" xdef:bean-package=\"io.nop.orm.model\"\n" +
  "     xdef:bean-extends-type=\"io.nop.xlang.xdsl.AbstractDslModel\"\n" +
  "     displayName=\"string\" version=\"string\"\n" +
  "     xdef:default-extends=\"/nop/core/defaults/default.orm.xml\">\n" +
  "\n" +
  "    <description>string</description>\n" +
  "\n" +
  "    <domains xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        数据域定义。orm模型解析完毕之后，domain的定义会合并到column上。如果设置了domain是以domain的设置为准\n" +
  "        -->\n" +
  "        <domain name=\"!string\" xdef:name=\"OrmDomainModel\" displayName=\"string\"\n" +
  "                stdDomain=\"std-domain\" stdSqlType=\"!std-sql-type\" stdDataType=\"std-data-type\"\n" +
  "                precision=\"int\" scale=\"int\"/>\n" +
  "    </domains>\n" +
  "\n" +
  "    <dicts xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <dict name=\"!string\" xdef:ref=\"dict.xdef\" />\n" +
  "    </dicts>\n" +
  "\n" +
  "    <packages xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        package仅仅作为界面组织手段\n" +
  "        -->\n" +
  "        <package xdef:name=\"OrmPackageModel\" name=\"!string\" displayName=\"string\">\n" +
  "            <comment>string</comment>\n" +
  "            <diagram>json</diagram>\n" +
  "            <entities>class-name-set</entities>\n" +
  "        </package>\n" +
  "    </packages>\n" +
  "\n" +
  "    <entities xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <entity name=\"!class-name\" xdef:ref=\"entity.xdef\" xdef:support-extends=\"true\"/>\n" +
  "    </entities>\n" +
  "</orm>"

///|
///文本常量 xdef_text_96
let xdef_text_96 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "\n" +
  "<sql-lib xdef:default-extends=\"/nop/core/defaults/default.sql-lib.xml\"\n" +
  "         xdef:name=\"SqlLibModel\" xdef:bean-package=\"io.nop.orm.sql_lib\"\n" +
  "         x:schema=\"/nop/schema/xdef.xdef\" xdef:check-ns=\"dict\"\n" +
  "         xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:dict=\"dict\"\n" +
  ">\n" +
  "\n" +
  "    <!--\n" +
  "          @querySpace 指定查询空间，一般一个querySpace对应一个数据库。\n" +
  "          @cacheKeyExpr 生成缓存key的表达式, 运行时可以根据传入的参数构造出缓存key，例如cacheKeyExpr=\"concat(x,'-',y)\"\n" +
  "          @sqlMethod 指定使用ISqlExecutor接口上的什么方法去执行此sql，具体可选项在SqlMethod枚举类中定义，\n" +
  "          @rowType 可以指定返回结果对应的包装类名称。会按照字段别名映射到对象的属性上，\n" +
  "          @timeout sql执行的超时时间。单位为毫秒\n" +
  "          @fetchSize 设置jdbc的fetchSize为指定值\n" +
  "          @dict:static sql语句返回字典项时使用。static表示为字典项为静态内容可以缓存起来，下次不用再次获取\n" +
  "          @dict:valueType 字段项的值类型\n" +
  "          @dict:normalized 字典项的显示文本是否已经经过规范化处理。\n" +
  "          @ormEntityRefreshBehavior 当SQL语句返回实体数据，并且使用rowType来构建实体对象时所使用的更新策略\n" +
  "          @disableSmartRowMapper 禁用SmartRowMapper机制。缺省情况下，如果只返回一列数据，比如String类型，会自动转换为单列的List<String>。\n" +
  "             禁用SmartRowMapper之后会始终按照Map读取到行数据，然后再转型到rowType等。\n" +
  "          @readOnly 标记此sql项为只读查询（plan 2319）。读写分离场景下，无事务时允许路由到从库。\n" +
  "             缺省为false（语义未知fail-safe走主库）。仅对查询语义明确的sql项标注\n" +
  "        -->\n" +
  "    <xdef:define xdef:name=\"SqlItemModel\" name=\"!var-name\" displayName=\"string\"\n" +
  "                 rowType=\"class-name\" sqlMethod=\"enum:io.nop.orm.sql_lib.SqlMethod\"\n" +
  "                 cacheName=\"string\" cacheKeyExpr=\"expr\" disableSmartRowMapper=\"!boolean=false\"\n" +
  "                 querySpace=\"string=default\" fetchSize=\"int\" timeout=\"int\" disableLogicalDelete=\"!boolean=false\"\n" +
  "                 readOnly=\"!boolean=false\"\n" +
  "                 ormEntityRefreshBehavior=\"enum:io.nop.orm.sql_lib.OrmEntityRefreshBehavior=errorWhenDirty\"\n" +
  "                 xdef:bean-tag-prop=\"type\"\n" +
  "                 dict:static=\"boolean\" dict:valueType=\"std-data-type\" dict:normalized=\"boolean\"\n" +
  "    >\n" +
  "\n" +
  "        <description>string</description>\n" +
  "\n" +
  "        <auth xdef:ref=\"/nop/schema/schema/auth.xdef\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        验证sql正确性时采用的输入数据。当AppConfig.isDebugMode()为true时（调试模式），sql-lib加载后会自动验证sql语句语法正确。\n" +
  "        -->\n" +
  "        <validate-input>xpl</validate-input>\n" +
  "\n" +
  "        <!--\n" +
  "        为sql查询语句补充列的类型信息，便于从ResultSet中抽取指定类型的数据，避免返回数据库引擎内部的数据类型\n" +
  "        -->\n" +
  "        <fields xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "            <!--\n" +
  "            @as 如果指定了as，则重命名该字段值\n" +
  "            @stdSqlType DataSet上提供了getBoolean等一系列读取方法，stdSqlType指定使用哪个方法去读取。\n" +
  "            @stdDataType 如果指定这个属性，则从DataSet读取后会执行转型操作。比如按照DATETIME类型读取，但是转换为String返回等\n" +
  "            -->\n" +
  "            <field name=\"!string\" as=\"string\" stdSqlType=\"std-sql-type\" stdDataType=\"std-data-type\"\n" +
  "                   xdef:name=\"SqlFieldModel\">\n" +
  "                <!--\n" +
  "                 如果指定了computeExpr，则这个值不从数据库获取，直接在java中计算得到。计算表达式在所有其他字段值获取之后执行。\n" +
  "                 -->\n" +
  "                <computeExpr>xpl-fn:(row,fieldModel)=>any</computeExpr>\n" +
  "            </field>\n" +
  "        </fields>\n" +
  "\n" +
  "        <!--\n" +
  "        对应eql查询，获取到结果数据之后，会按照这里的配置自动批量加载结果对象上的关联属性\n" +
  "        -->\n" +
  "        <batchLoadSelection>field-selection</batchLoadSelection>\n" +
  "\n" +
  "        <arg xdef:name=\"SqlItemArgModel\" xdef:unique-attr=\"name\"\n" +
  "             name=\"!var-name\" displayName=\"string\" mandatory=\"boolean\" defaultValue=\"string\">\n" +
  "            <description>string</description>\n" +
  "            <schema xdef:ref=\"../schema/schema.xdef\"/>\n" +
  "        </arg>\n" +
  "\n" +
  "        <buildRowMapper>xpl-fn:(sqlItemModel)=>any</buildRowMapper>\n" +
  "\n" +
  "        <buildResult>xpl-fn:(row,sqlItemModel)=>any</buildResult>\n" +
  "\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <fragments xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <!-- 用于保存可以被复用的SQL片段，在下面的sql配置中可以通过<sql:fragment id=\"xx\" />这种标签函数来引用SQL片段  -->\n" +
  "        <fragment id=\"!xml-name\" xdef:bean-body-prop=\"source\" xdef:name=\"SqlFragmentModel\">xpl-sql</fragment>\n" +
  "    </fragments>\n" +
  "\n" +
  "    <sqls xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:bean-child-name=\"sql\"\n" +
  "          xdef:bean-body-type=\"List&lt;io.nop.orm.sql_lib.SqlItemModel>\">\n" +
  "\n" +
  "        <!--\n" +
  "        @colNameCamelCase sql语句返回的列名是否按照下划线分隔变换成camelCase形式作为返回字段名\n" +
  "        -->\n" +
  "        <sql xdef:name=\"NativeSqlItemModel\" name=\"!var-name\" xdef:ref=\"SqlItemModel\" colNameCamelCase=\"!boolean=false\">\n" +
  "            <source xdef:mandatory=\"true\">xpl-sql</source>\n" +
  "        </sql>\n" +
  "\n" +
  "        <eql name=\"!var-name\" xdef:ref=\"SqlItemModel\" xdef:name=\"EqlSqlItemModel\"\n" +
  "             allowUnderscoreName=\"!boolean=false\" enableFilter=\"!boolean=false\">\n" +
  "            <source xdef:mandatory=\"true\">xpl-sql</source>\n" +
  "        </eql>\n" +
  "\n" +
  "        <!--\n" +
  "        -->\n" +
  "        <query name=\"!var-name\" xdef:ref=\"SqlItemModel\" xdef:name=\"QuerySqlItemModel\">\n" +
  "            <source xdef:mandatory=\"true\">xpl-node</source>\n" +
  "        </query>\n" +
  "    </sqls>\n" +
  "\n" +
  "</sql-lib>"

///|
///文本常量 xdef_text_97
let xdef_text_97 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "\n" +
  "<view-entity x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "             name=\"!class-name\" className=\"class-name\" displayName=\"string\" tagSet=\"csv-set\"\n" +
  "             xdef:name=\"OrmViewEntityModel\" xdef:bean-package=\"io.nop.orm.model\">\n" +
  "\n" +
  "    <comment>string</comment>\n" +
  "\n" +
  "    <member-entity xdef:name=\"OrmViewMemberEntityModel\" name=\"!class-name\" alias=\"!var-name\"\n" +
  "                   xdef:unique-attr=\"alias\" xdef:bean-prop=\"memberEntities\"/>\n" +
  "\n" +
  "    <view-link leftEntityAlias=\"!var-name\" rightEntityAlias=\"!var-name\" xdef:name=\"OrmViewLinkModel\">\n" +
  "        <join xdef:body-type=\"list\">\n" +
  "            <on leftProp=\"prop-name\" leftValue=\"any\" operator=\"string\"\n" +
  "                rightProp=\"prop-name\" rightValue=\"any\"\n" +
  "                xdef:name=\"OrmViewJoinOnModel\" xdef:allow-multiple=\"true\"/>\n" +
  "        </join>\n" +
  "    </view-link>\n" +
  "\n" +
  "    <fields xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        如果指定了formula，则相当于是  formula as fieldName, 否则 相当于 func(owner.sourceProp) as fieldName\n" +
  "        -->\n" +
  "        <field xdef:name=\"OrmViewFieldModel\" name=\"!var-name\" displayName=\"string\"\n" +
  "               domain=\"string\" stdDomain=\"string\" stdDataType=\"std-data-type\" tagSet=\"tag-set\"\n" +
  "               owner=\"var-name\" sourceProp=\"string\" func=\"var-name\">\n" +
  "            <formula>string</formula>\n" +
  "            <comment>string</comment>\n" +
  "        </field>\n" +
  "    </fields>\n" +
  "\n" +
  "</view-entity>\n" +
  ""

///|
///文本常量 xdef_text_98
let xdef_text_98 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<filter xdef:bean-class=\"io.nop.api.core.beans.TreeBean\" xdef:ref=\"FilterCondition\"\n" +
  "        x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "        xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  ">\n" +
  "    <xdef:define xdef:name=\"FilterCondition\" xdef:body-type=\"list\" xdef:bean-tag-prop=\"\u{24}type\"\n" +
  "                 xdef:bean-body-prop=\"\u{24}body\">\n" +
  "        <and xdef:ref=\"FilterCondition\" xdef:allow-multiple=\"true\"/>\n" +
  "        <or xdef:ref=\"FilterCondition\" xdef:allow-multiple=\"true\"/>\n" +
  "        <not xdef:ref=\"FilterCondition\" xdef:allow-multiple=\"true\"/>\n" +
  "\n" +
  "        <!-- 总是为true        -->\n" +
  "        <alwaysTrue xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 总是为false -->\n" +
  "        <alwaysFalse xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 小于 -->\n" +
  "        <lt name=\"!string\" owner=\"string\" value=\"#any\" valueName=\"string\" xdef:allow-multiple=\"true\"\n" +
  "            xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 小于等于 -->\n" +
  "        <le name=\"!string\" owner=\"string\" value=\"#any\" valueName=\"string\" xdef:allow-multiple=\"true\"\n" +
  "            xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 等于 -->\n" +
  "        <eq name=\"!string\" owner=\"string\" value=\"#any\" valueName=\"string\" xdef:allow-multiple=\"true\"\n" +
  "            xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 大于等于 -->\n" +
  "        <ge name=\"!string\" owner=\"string\" value=\"#any\" valueName=\"string\" xdef:allow-multiple=\"true\"\n" +
  "            xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "        <!-- 大于 -->\n" +
  "        <gt name=\"!string\" owner=\"string\" value=\"#any\" valueName=\"string\" xdef:allow-multiple=\"true\"\n" +
  "            xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "        <!-- 不等于 -->\n" +
  "        <ne name=\"!string\" owner=\"string\" value=\"#any\" valueName=\"string\" xdef:allow-multiple=\"true\"\n" +
  "            xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <isTrue name=\"!string\" owner=\"string\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "        <!--\n" +
  "        翻译为SQL语句 name <> 1\n" +
  "        -->\n" +
  "        <notTrue name=\"!string\" owner=\"string\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <isFalse name=\"!string\" owner=\"string\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        翻译为SQL语句 name <> 0\n" +
  "        -->\n" +
  "        <notFalse name=\"!string\" owner=\"string\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 是null值-->\n" +
  "        <isNull name=\"!string\" owner=\"string\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "        <!-- 不是null值 -->\n" +
  "        <notNull name=\"!string\" owner=\"string\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 是null值或者空字符串 -->\n" +
  "        <isEmpty name=\"!string\" owner=\"string\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "        <!-- 不为空 -->\n" +
  "        <notEmpty name=\"!string\" owner=\"string\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 是null值或只包含空白字符-->\n" +
  "        <isBlank name=\"!string\" owner=\"string\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "        <notBlank name=\"!string\" owner=\"string\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 是数字类型或者可以解析为数字类型的字符串 -->\n" +
  "        <isNumber name=\"!string\" owner=\"string\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "        <!-- 不是数字类型 -->\n" +
  "        <notNumber name=\"!string\" owner=\"string\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 值在集合范围之内\n" +
  "        @value 逗号分隔的字符串或者列表类型\n" +
  "        -->\n" +
  "        <in name=\"!string\" owner=\"string\" value=\"#any\" valueName=\"string\" xdef:allow-multiple=\"true\"\n" +
  "            xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        值不在集合范围之内\n" +
  "        @value 逗号分隔的字符串或者列表类型\n" +
  "        -->\n" +
  "        <notIn name=\"!string\" owner=\"string\" value=\"#any\" valueName=\"string\" xdef:allow-multiple=\"true\"\n" +
  "               xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 值在指定范围之内 -->\n" +
  "        <between name=\"!string\" owner=\"string\" min=\"#any\" max=\"#any\" excludeMin=\"boolean\" excludeMax=\"boolean\"\n" +
  "                 xdef:allow-multiple=\"true\" minName=\"string\" maxName=\"string\" xdef:bean-tag-prop=\"\u{24}type\"\n" +
  "        />\n" +
  "        <!-- 日期在指定范围之内 -->\n" +
  "        <dateBetween name=\"!string\" owner=\"string\" min=\"#date\" max=\"#date\" excludeMin=\"boolean\"\n" +
  "                     xdef:bean-tag-prop=\"\u{24}type\"\n" +
  "                     excludeMax=\"boolean\" xdef:allow-multiple=\"true\" minName=\"string\" maxName=\"string\"/>\n" +
  "\n" +
  "        <!-- 年份在指定范围之内 -->\n" +
  "        <yearBetween name=\"!string\" owner=\"string\" min=\"#int\" max=\"#int\" excludeMin=\"boolean\" xdef:bean-tag-prop=\"\u{24}type\"\n" +
  "                     excludeMax=\"boolean\" xdef:allow-multiple=\"true\" minName=\"string\" maxName=\"string\"/>\n" +
  "\n" +
  "        <!-- 时间在指定范围之内 -->\n" +
  "        <timeBetween name=\"!string\" owner=\"string\" min=\"#time\" max=\"#time\" excludeMin=\"boolean\"\n" +
  "                     xdef:bean-tag-prop=\"\u{24}type\"\n" +
  "                     excludeMax=\"boolean\" xdef:allow-multiple=\"true\" minName=\"string\" maxName=\"string\"/>\n" +
  "\n" +
  "        <!-- 日期时间在指定范围之内 -->\n" +
  "        <dateTimeBetween name=\"!string\" owner=\"string\" min=\"#datetime\" max=\"#datetime\" excludeMin=\"boolean\"\n" +
  "                         xdef:bean-tag-prop=\"\u{24}type\"\n" +
  "                         excludeMax=\"boolean\" xdef:allow-multiple=\"true\" minName=\"string\" maxName=\"string\"/>\n" +
  "\n" +
  "        <!-- 字符串具有指定前缀     -->\n" +
  "        <startsWith name=\"!string\" owner=\"string\" value=\"#string\" valueName=\"string\"\n" +
  "                    xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 字符串具有指定后缀 -->\n" +
  "        <endsWith name=\"!string\" owner=\"string\" value=\"#string\" valueName=\"string\"\n" +
  "                  xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 字符串内部包含指定子字符串 -->\n" +
  "        <contains name=\"!string\" owner=\"string\" value=\"#string\" valueName=\"string\"\n" +
  "                  xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 满足正则表达式模式 -->\n" +
  "        <regex name=\"!string\" owner=\"string\" value=\"#string\" valueName=\"string\"\n" +
  "               xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 按照层次码包含自身以及所有子节点 -->\n" +
  "        <includeTree name=\"!string\" owner=\"string\" value=\"#string\" valueName=\"string\"\n" +
  "                     xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!--\n" +
  "          value为多个层次码的列表，按照或者关系进行过滤。\n" +
  "         -->\n" +
  "        <includeTrees name=\"!string\" owner=\"string\" value=\"#csv-set\" valueName=\"string\"\n" +
  "                      xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 字段值的长度在指定范围之内 -->\n" +
  "        <lengthBetween name=\"!string\" owner=\"string\" min=\"#int\" max=\"#int\" excludeMin=\"boolean\" excludeMax=\"boolean\"\n" +
  "                xdef:allow-multiple=\"true\" minName=\"string\" maxName=\"string\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 文本字段值的utf8编码后的长度在指定范围之内 -->\n" +
  "        <utf8LengthBetween name=\"!string\" owner=\"string\" min=\"#int\" max=\"#int\" excludeMin=\"boolean\" excludeMax=\"boolean\"\n" +
  "                    xdef:allow-multiple=\"true\" minName=\"string\" maxName=\"string\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <length name=\"!string\" owner=\"string\" value=\"int\" valueName=\"string\"\n" +
  "                       xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <utf8Length name=\"!string\" owner=\"string\" value=\"int\" valueName=\"string\"\n" +
  "                xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <sql value=\"!sql-obj\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <expr xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\">expr</expr>\n" +
  "\n" +
  "        <!--\n" +
  "        对应于sql的多字段比较，例如 (a,b) > (1,2)这种情况\n" +
  "        -->\n" +
  "        <comp-lt xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:allow-multiple=\"true\"\n" +
  "                 xdef:bean-tag-prop=\"\u{24}type\" xdef:bean-body-prop=\"\u{24}body\">\n" +
  "            <field owner=\"string\" name=\"!string\" value=\"#any\" valueName=\"string\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "        </comp-lt>\n" +
  "\n" +
  "        <comp-le xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:allow-multiple=\"true\"\n" +
  "                 xdef:bean-tag-prop=\"\u{24}type\" xdef:bean-body-prop=\"\u{24}body\">\n" +
  "            <field owner=\"string\" name=\"!string\" value=\"#any\" valueName=\"string\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "        </comp-le>\n" +
  "\n" +
  "        <comp-gt xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:allow-multiple=\"true\"\n" +
  "                 xdef:bean-tag-prop=\"\u{24}type\" xdef:bean-body-prop=\"\u{24}body\">\n" +
  "            <field owner=\"string\" name=\"!string\" value=\"#any\" valueName=\"string\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "        </comp-gt>\n" +
  "\n" +
  "        <comp-ge xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:allow-multiple=\"true\"\n" +
  "                 xdef:bean-tag-prop=\"\u{24}type\" xdef:bean-body-prop=\"\u{24}body\">\n" +
  "            <field owner=\"string\" name=\"!string\" value=\"#any\" valueName=\"string\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "        </comp-ge>\n" +
  "\n" +
  "        <!--        <rel-ne left=\"!string\" right=\"!string\" leftOwner=\"string\" rightOwner=\"string\" xdef:allow-multiple=\"true\"/>-->\n" +
  "        <!--        <rel-eq left=\"!string\" right=\"!string\" leftOwner=\"string\" rightOwner=\"string\" xdef:allow-multiple=\"true\"/>-->\n" +
  "        <!--        <rel-lt left=\"!string\" right=\"!string\" leftOwner=\"string\" rightOwner=\"string\" xdef:allow-multiple=\"true\"/>-->\n" +
  "        <!--        <rel-le left=\"!string\" right=\"!string\" leftOwner=\"string\" rightOwner=\"string\" xdef:allow-multiple=\"true\"/>-->\n" +
  "        <!--        <rel-gt left=\"!string\" right=\"!string\" leftOwner=\"string\" rightOwner=\"string\" xdef:allow-multiple=\"true\"/>-->\n" +
  "        <!--        <rel-ge left=\"!string\" right=\"!string\" leftOwner=\"string\" rightOwner=\"string\" xdef:allow-multiple=\"true\"/>-->\n" +
  "        <!--        <rel-in left=\"!string\" right=\"!string\" leftOwner=\"string\" rightOwner=\"string\" xdef:allow-multiple=\"true\"/>-->\n" +
  "        <!--        <rel-contains left=\"!string\" right=\"!string\" xdef:allow-multiple=\"true\"/>-->\n" +
  "        <!--        <rel-length left=\"!string\" right=\"!string\" leftOwner=\"string\" rightOwner=\"string\" xdef:allow-multiple=\"true\"/>-->\n" +
  "        <!--        <rel-regex left=\"!string\" right=\"!string\" leftOwner=\"string\" rightOwner=\"string\" xdef:allow-multiple=\"true\"/>-->\n" +
  "\n" +
  "        <xdef:unknown-tag xdef:unknown-attr=\"any\" xdef:allow-multiple=\"true\"\n" +
  "                          xdef:bean-tag-prop=\"\u{24}type\" xdef:bean-body-prop=\"\u{24}body\">xml</xdef:unknown-tag>\n" +
  "\n" +
  "    </xdef:define>\n" +
  "\n" +
  "</filter>"

///|
///文本常量 xdef_text_99
let xdef_text_99 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "\n" +
  "<group-by xdef:body-type=\"list\" xdef:key-attr=\"name\"\n" +
  "          x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  ">\n" +
  "    <field name=\"!string\"/>\n" +
  "</group-by>"

///|
///文本常量 xdef_text_100
let xdef_text_100 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "\n" +
  "<order-by xdef:body-type=\"list\" xdef:key-attr=\"name\"\n" +
  "          x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  ">\n" +
  "    <field name=\"!string\" desc=\"!boolean=false\" nullsFirst=\"boolean\"\n" +
  "           xdef:bean-class=\"io.nop.api.core.beans.query.OrderFieldBean\"/>\n" +
  "</order-by>"

///|
///文本常量 xdef_text_101
let xdef_text_101 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<query x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       xdef:name=\"QueryBean\" xdef:bean-package=\"io.nop.api.core.beans.query\"\n" +
  ">\n" +
  "    <fields xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <field name=\"!string\"/>\n" +
  "    </fields>\n" +
  "\n" +
  "    <filter xdef:ref=\"filter.xdef\"/>\n" +
  "\n" +
  "    <orderBy xdef:ref=\"order-by.xdef\"/>\n" +
  "\n" +
  "    <groupBy xdef:ref=\"group-by.xdef\"/>\n" +
  "</query>"

///|
///文本常量 xdef_text_102
let xdef_text_102 : String = "<codec x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "       xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       xdef:name=\"PacketCodecModel\" xdef:bean-package=\"io.nop.record.model\"\n" +
  "       xdef:ref=\"record-definitions.xdef\" lengthEndian=\"enum:io.nop.commons.bytes.EndianKind\"\n" +
  "       lengthFieldLength=\"!int=0\" lengthFieldOffset=\"!int=0\" lengthAdjustment=\"!int=0\"\n" +
  "       lengthFieldCodec=\"string\" initialBytesToStrip=\"!int=0\" maxFrameLength=\"!int=0\"\n" +
  ">\n" +
  "    <encodeTypeDecider>xpl-fn:(msg)=>string</encodeTypeDecider>\n" +
  "\n" +
  "    <decodeTypeDecider>xpl-fn:(input)=>string</decodeTypeDecider>\n" +
  "</codec>"

///|
///文本常量 xdef_text_103
let xdef_text_103 : String = "<definitions x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "             xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "             xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "             xdef:name=\"RecordDefinitions\" xdef:bean-package=\"io.nop.record.model\"\n" +
  "             binary=\"!boolean=false\" defaultCharset=\"string=UTF-8\"\n" +
  "             bitEndian=\"enum:io.nop.commons.bytes.EndianKind\"\n" +
  "             defaultEndian=\"enum:io.nop.commons.bytes.EndianKind\"\n" +
  "             packageName=\"class-name\"\n" +
  ">\n" +
  "    <imports xdef:body-type=\"list\" xdef:key-attr=\"as\">\n" +
  "        <import from=\"v-path\" name=\"!var-name\" as=\"!var-name=@attr:name\" xdef:name=\"RecordImportModel\"/>\n" +
  "    </imports>\n" +
  "\n" +
  "    <types xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <type name=\"!prop-name\" xdef:ref=\"record-object.xdef\" xdef:name=\"RecordTypeMeta\" abstract=\"!boolean=false\"/>\n" +
  "    </types>\n" +
  "\n" +
  "    <dicts xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <dict name=\"!var-name\" xdef:ref=\"../orm/dict.xdef\"/>\n" +
  "    </dicts>\n" +
  "</definitions>"

///|
///文本常量 xdef_text_104
let xdef_text_104 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "定长记录的定义\n" +
  "\n" +
  "@name 对应解析得到的属性名\n" +
  "@repeatKind 如果是列表结构或者Map结构，则这里用来确定如何判断所有条目已经解析完毕\n" +
  "@supportStreaming 当字段类型为集合类型时，如果设置了supportStreaming，则流式解析的时候可以每次只返回一个StreamingItem。\n" +
  "-->\n" +
  "<field x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       name=\"!string\" xdef:ref=\"record-simple-field.xdef\"\n" +
  "       xdef:name=\"RecordFieldMeta\" xdef:bean-package=\"io.nop.record.model\"\n" +
  "       repeatKind=\"enum:io.nop.record.model.FieldRepeatKind\"\n" +
  "       supportStreaming=\"!boolean=false\"\n" +
  "       tagIndex=\"!int=0\" typeRef=\"string\" repeatCountFieldName=\"prop-path\"\n" +
  ">\n" +
  "    <repeatCountField xdef:ref=\"record-simple-field.xdef\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    返回字段的循环次数\n" +
  "    -->\n" +
  "    <repeatCountExpr>xpl-fn:(input,record,ctx)=>long</repeatCountExpr>\n" +
  "\n" +
  "    <!--\n" +
  "    返回字段循环的终止条件\n" +
  "    -->\n" +
  "    <repeatUntil>xpl-fn:(input,record,ctx)=>boolean</repeatUntil>\n" +
  "\n" +
  "    <!--\n" +
  "    动态确定字段类型\n" +
  "    如果指定了switchOnField，则输出时根据从record[switchOnField]上获取到case类型，然后再映射到type类型，从根对象的types集合中再获取具体定义\n" +
  "    -->\n" +
  "    <switchOnField>prop-name</switchOnField>\n" +
  "\n" +
  "    <switchOnRule>peek-match-rule</switchOnRule>\n" +
  "\n" +
  "    <switchOnExpr>xpl-fn:(input,record,ctx)=>string</switchOnExpr>\n" +
  "\n" +
  "    <!-- 根据record[switchOnField]或者switchOnRule获取到类型，key为*表示缺省映射 -->\n" +
  "    <switchTypeMap>string-map</switchTypeMap>\n" +
  "\n" +
  "    <beforeWrite>xpl-fn:(out,record,ctx)=>any</beforeWrite>\n" +
  "\n" +
  "    <beforeRead>xpl-fn:(input,record,ctx)=>any</beforeRead>\n" +
  "\n" +
  "    <afterWrite>xpl-fn:(out,record,ctx)=>any</afterWrite>\n" +
  "\n" +
  "    <!-- 在所有子字段都读取到之后执行 -->\n" +
  "    <afterRead>xpl-fn:(input,record,ctx)=>any</afterRead>\n" +
  "</field>"

///|
///文本常量 xdef_text_105
let xdef_text_105 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  " 定长记录文件的描述\n" +
  "\n" +
  " @binary 是否是二进制文件。如果否，则表示是文本文件\n" +
  " @defaultTextEncoding 如果是文本文件，则这里指定文件的缺省语言编码。\n" +
  "-->\n" +
  "<file x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      xdef:name=\"RecordFileMeta\" xdef:bean-package=\"io.nop.record.model\"\n" +
  "      xdef:ref=\"record-definitions.xdef\">\n" +
  "\n" +
  "    <doc>string</doc>\n" +
  "\n" +
  "    <!--\n" +
  "    翻译为java doc的@see注释\n" +
  "    -->\n" +
  "    <docRef>string</docRef>\n" +
  "\n" +
  "    <params xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <param name=\"!string\" xdef:ref=\"record-param.xdef\"/>\n" +
  "    </params>\n" +
  "\n" +
  "    <header xdef:ref=\"record-object.xdef\"/>\n" +
  "\n" +
  "    <body xdef:name=\"RecordFileBodyMeta\" repeatKind=\"enum:io.nop.record.model.FieldRepeatKind\"\n" +
  "          xdef:ref=\"record-object.xdef\" repeatCountFieldName=\"prop-path\">\n" +
  "\n" +
  "        <repeatCountField xdef:ref=\"record-simple-field.xdef\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        返回body行的循环次数\n" +
  "        -->\n" +
  "        <repeatCountExpr>xpl-fn:(input,record,ctx)=>int</repeatCountExpr>\n" +
  "\n" +
  "        <!--\n" +
  "        返回body行循环的终止条件\n" +
  "        -->\n" +
  "        <repeatUntil>xpl-fn:(input,record,ctx)=>boolean</repeatUntil>\n" +
  "    </body>\n" +
  "\n" +
  "    <!--\n" +
  "    分页生成，每页包含指定条目数，并且有可能会具有页头和页尾\n" +
  "    @pageSize 分页条目数\n" +
  "    @groupByExpr 如果分组表达式不为空，则以返回的分组值进行分页处理。这里假定了record按照顺序处理，当分组值发生变化的时候分页结束\n" +
  "    -->\n" +
  "    <pagination pageSize=\"!int=0\" xdef:name=\"RecordPaginationMeta\">\n" +
  "        <pageHeader xdef:ref=\"record-object.xdef\"/>\n" +
  "        <pageFooter xdef:ref=\"record-object.xdef\"/>\n" +
  "        <groupByExpr>xpl-fn:(record,ctx)=>any</groupByExpr>\n" +
  "\n" +
  "        <aggregates xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "            <!-- 输出时自动计算一些汇总值 -->\n" +
  "            <aggregate name=\"!prop-name\" aggFunc=\"var-name\" xdef:name=\"RecordAggregateFieldMeta\"\n" +
  "                       prop=\"string\">\n" +
  "                <valueExpr>xpl-fn:(record,ctx)=>any</valueExpr>\n" +
  "                <aggregator>xpl-fn:(aggValue, value, ctx)=>any</aggregator>\n" +
  "            </aggregate>\n" +
  "        </aggregates>\n" +
  "    </pagination>\n" +
  "\n" +
  "    <aggregates xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <aggregate name=\"!prop-name\" xdef:ref=\"RecordAggregateFieldMeta\"/>\n" +
  "    </aggregates>\n" +
  "\n" +
  "    <trailer xdef:ref=\"record-object.xdef\"/>\n" +
  "\n" +
  "    <beforeWrite>xpl-fn:(out,ctx)=>any</beforeWrite>\n" +
  "\n" +
  "    <afterWrite>xpl-fn:(out,ctx)=>any</afterWrite>\n" +
  "\n" +
  "    <beforeRead>xpl-fn:(input,ctx)=>any</beforeRead>\n" +
  "\n" +
  "    <afterRead>xpl-fn:(input,ctx)=>any</afterRead>\n" +
  "</file>"

///|
///文本常量 xdef_text_106
let xdef_text_106 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  " 数据对象属性映射规则\n" +
  "-->\n" +
  "<mapping x:schema=\"/nop/schema/xdef.xdef\" name=\"!var-name\" displayName=\"string\" tagSet=\"csv-set\"\n" +
  "         xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:md=\"md\"\n" +
  "         xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "         xdef:name=\"RecordMappingConfig\" xdef:bean-package=\"io.nop.record_mapping.model\"\n" +
  "         baseMapping=\"var-name\" fromClass=\"class-name\" toClass=\"class-name\"\n" +
  "         ignoreUnknownFields=\"!boolean=false\">\n" +
  "\n" +
  "    <description>string</description>\n" +
  "\n" +
  "    <beforeMapping>xpl-fn:(source,target,ctx)=>void</beforeMapping>\n" +
  "\n" +
  "    <afterMapping>xpl-fn:(source,target,ctx)=>void</afterMapping>\n" +
  "\n" +
  "    <fields xdef:key-attr=\"name\" xdef:body-type=\"list\">\n" +
  "        <!--\n" +
  "        @mapping 引用其他RecordMapping映射规则。\n" +
  "        @itemMapping 如果to和from对应的属性是Map类型或者List类型，可以通过itemMapping来指定每个条目所对应的映射规则\n" +
  "        @ignoreWhenEmpty 当数据为空的时候自动忽略该字段，不设置到record对象上\n" +
  "        @optional 如果设置为true，则获取属性前会判断属性是否存在\n" +
  "        @flattenFrom 来源数据中{from}-{index}-{fieldName}这种形式的字段需要被整理为from对应的列表, 然后按照列表格式进行映射。\n" +
  "        @flattenTo 映射得到的列表数据，不直接设置到target对象上，而是按照{from}-{index}-{fieldName}展平\n" +
  "        @varName 如果设置此属性，映射结果不会保存到实体属性，而是以指定名称存储到解析上下文中。后续字段可以通过上下文变量访问该值，常用于条件解析或字段间依赖处理。\n" +
  "        @disableToPropPath 如果禁用propPath，则对于a.b.c这种复合路径，会作为一个完整的key去设置，否则会认为是嵌套对象上的属性\n" +
  "        -->\n" +
  "        <field name=\"!xml-name\" from=\"xml-name\" displayName=\"string\" tagSet=\"csv-set\"\n" +
  "               defaultValue=\"string\" mapping=\"var-name\" virtual=\"!boolean=false\" alias=\"csv-set\"\n" +
  "               type=\"generic-type\" mandatory=\"!boolean=false\" itemMapping=\"var-name\" optional=\"!boolean=false\"\n" +
  "               ignoreWhenEmpty=\"!boolean=false\" flattenFrom=\"!boolean=false\" flattenTo=\"!boolean=false\"\n" +
  "               keyProp=\"xml-name\" xdef:name=\"RecordFieldMappingConfig\"\n" +
  "               varName=\"var-name\" disableFromPropPath=\"!boolean=false\" disableToPropPath=\"!boolean=false\"\n" +
  "               md:format=\"string\" md:titleField=\"xml-name\">\n" +
  "\n" +
  "            <when>xpl-fn:(source,target,ctx)=>boolean</when>\n" +
  "            <computeExpr>xpl-fn:(source,target,ctx)=>any</computeExpr>\n" +
  "            <valueExpr>xpl-fn:(value,ctx)=>any</valueExpr>\n" +
  "\n" +
  "            <newItemExpr>xpl-fn:(source,target,ctx)=>any</newItemExpr>\n" +
  "\n" +
  "            <newInstanceExpr>xpl-fn:(source,target,ctx)=>any</newInstanceExpr>\n" +
  "\n" +
  "            <!--\n" +
  "            当Map或者Collection结构进行映射时，可以判断每个条目是否需要映射\n" +
  "            -->\n" +
  "            <itemFilterExpr>xpl-fn:(item,key,ctx)=>boolean</itemFilterExpr>\n" +
  "\n" +
  "            <schema xdef:ref=\"../schema/schema.xdef\"/>\n" +
  "\n" +
  "            <valueMapper>value-mapper</valueMapper>\n" +
  "\n" +
  "            <beforeFieldMapping>xpl-fn:(source,target,ctx)=>void</beforeFieldMapping>\n" +
  "\n" +
  "            <afterFieldMapping>xpl-fn:(source,target,ctx)=>void</afterFieldMapping>\n" +
  "        </field>\n" +
  "    </fields>\n" +
  "\n" +
  "    <patternFields xdef:key-attr=\"id\" xdef:body-type=\"list\">\n" +
  "        <!--\n" +
  "        patternField和field配置的区别仅在于来源和目标字段名都可以是动态的，其他属性配置完全一样\n" +
  "\n" +
  "        @fromPattern 源字段匹配模式，支持{namedGroup}命名捕获组和*通配符\n" +
  "        @to 目标字段名表达式，支持\u{24}{var}变量插值和表达式\n" +
  "        @ignore 如果设置为true，则匹配的字段将被忽略，不进行映射\n" +
  "        @virtual 虚拟字段，不直接映射值，而是通过computeExpr计算\n" +
  "        -->\n" +
  "        <patternField id=\"!xml-name\" fromPattern=\"string\" to=\"t-expr\"\n" +
  "                      ignore=\"!boolean=false\" sourceType=\"generic-type\"\n" +
  "                      mapping=\"var-name\" virtual=\"!boolean=false\"\n" +
  "                      type=\"generic-type\" mandatory=\"!boolean=false\" itemMapping=\"var-name\" optional=\"!boolean=false\"\n" +
  "                      ignoreWhenEmpty=\"!boolean=false\" flattenFrom=\"!boolean=false\" flattenTo=\"!boolean=false\"\n" +
  "                      keyProp=\"xml-name\" defaultValue=\"string\"\n" +
  "                      varName=\"var-name\" disableFromPropPath=\"!boolean=false\" disableToPropPath=\"!boolean=false\"\n" +
  "                      xdef:name=\"RecordPatternFieldConfig\">\n" +
  "            <when>xpl-fn:(source,target,ctx)=>boolean</when>\n" +
  "            <valueExpr>xpl-fn:(value,ctx)=>any</valueExpr>\n" +
  "            <computeExpr>xpl-fn:(source,target,ctx)=>any</computeExpr>\n" +
  "            <schema xdef:ref=\"../schema/schema.xdef\"/>\n" +
  "\n" +
  "            <newItemExpr>xpl-fn:(source,target,ctx)=>any</newItemExpr>\n" +
  "\n" +
  "            <newInstanceExpr>xpl-fn:(source,target,ctx)=>any</newInstanceExpr>\n" +
  "\n" +
  "            <!--\n" +
  "            当Map或者Collection结构进行映射时，可以判断每个条目是否需要映射\n" +
  "            -->\n" +
  "            <itemFilterExpr>xpl-fn:(item,key,ctx)=>boolean</itemFilterExpr>\n" +
  "\n" +
  "            <valueMapper>value-mapper</valueMapper>\n" +
  "\n" +
  "            <beforeFieldMapping>xpl-fn:(source,target,ctx)=>void</beforeFieldMapping>\n" +
  "\n" +
  "            <afterFieldMapping>xpl-fn:(source,target,ctx)=>void</afterFieldMapping>\n" +
  "        </patternField>\n" +
  "    </patternFields>\n" +
  "\n" +
  "\n" +
  "</mapping>"

///|
///文本常量 xdef_text_107
let xdef_text_107 : String = "<definitions x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "             xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "             xmlns:xdef=\"/nop/schema/xdef.xdef\" default=\"var-name\"\n" +
  "             xdef:name=\"RecordMappingDefinitions\" xdef:bean-package=\"io.nop.record_mapping.model\">\n" +
  "\n" +
  "    <mapping xdef:ref=\"record-mapping.xdef\" name=\"!var-name\" xdef:unique-attr=\"name\"/>\n" +
  "\n" +
  "</definitions>"

///|
///文本常量 xdef_text_108
let xdef_text_108 : String = "<!--\n" +
  "@typeRef 引用types段中定义的类型\n" +
  "@tagsCodec 类似ISO8583协议，支持先输出一个bitmap标记哪些字段需要写出，然后根据tagIndex过滤只写出部分字段\n" +
  "@asMap 表示解析得到Map结构。要求fields中必须包含且只包含两个字段key和value，repeatKind不允许为空。\n" +
  "@rawVarName 解析时将读取到的完整的原始数据暂存到上下文中，如果内部解析报错，则日志信息中原始信息\n" +
  "@varName 如果设置此属性，解析结果不会保存到实体属性，而是以指定名称存储到解析上下文中。后续字段可以通过上下文变量访问该值，常用于条件解析或字段间依赖处理。\n" +
  "    如果是body段得到，则不会返回，而是直接放置到上下文中。\n" +
  "-->\n" +
  "<object x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "        xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "        xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "        xdef:name=\"RecordObjectMeta\" xdef:bean-package=\"io.nop.record.model\"\n" +
  "        length=\"int\" tagsCodec=\"string\" asMap=\"!boolean=false\"\n" +
  "        name=\"prop-name\" displayName=\"string\" rawVarName=\"var-name\" varName=\"var-name\"\n" +
  "        beanClass=\"class-name\" typeRef=\"string\" baseType=\"class-name\">\n" +
  "\n" +
  "    <doc>string</doc>\n" +
  "\n" +
  "    <params xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <param name=\"!string\" xdef:ref=\"record-param.xdef\"/>\n" +
  "    </params>\n" +
  "\n" +
  "    <!--\n" +
  "    动态确定字段长度。在表达式中record指向父结构，_root指向根结构。\n" +
  "    -->\n" +
  "    <lengthExpr>xpl-fn:(input,record,ctx)=>int</lengthExpr>\n" +
  "\n" +
  "    <fields xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <field name=\"!string\" xdef:ref=\"record-field.xdef\"/>\n" +
  "    </fields>\n" +
  "\n" +
  "    <writeWhen>xpl-fn:(record,ctx)=>boolean</writeWhen>\n" +
  "\n" +
  "    <readWhen>xpl-fn:(input,record,ctx)=>boolean</readWhen>\n" +
  "\n" +
  "    <beforeWrite>xpl-fn:(out,record,ctx)=>any</beforeWrite>\n" +
  "\n" +
  "    <afterWrite>xpl-fn:(out,record,ctx)=>any</afterWrite>\n" +
  "\n" +
  "    <beforeRead>xpl-fn:(input,record,ctx)=>any</beforeRead>\n" +
  "\n" +
  "    <!-- 在所有子字段都读取到之后执行 -->\n" +
  "    <afterRead>xpl-fn:(input,record,ctx)=>any</afterRead>\n" +
  "\n" +
  "    <template>string</template>\n" +
  "\n" +
  "</object>"

///|
///文本常量 xdef_text_109
let xdef_text_109 : String = "<param x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "       xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       name=\"!string\" displayName=\"string\" type=\"!generic-type\" mandatory=\"!boolean=false\"\n" +
  "       xdef:name=\"RecordParamMeta\" xdef:bean-package=\"io.nop.record.model\">\n" +
  "    <comment>string</comment>\n" +
  "    <schema xdef:ref=\"../schema/schema.xdef\"/>\n" +
  "</param>\n" +
  ""

///|
///文本常量 xdef_text_110
let xdef_text_110 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "定长记录的定义\n" +
  "\n" +
  "@name 对应解析得到的属性名。如果指定了prop，则以prop为准\n" +
  "@prop 如果设置了此属性，则这个prop才是实际对应的属性名\n" +
  "@displayName 字段的显示名称。抛出用户可读的异常消息时可能会用到\n" +
  "@type 字段解析得到的java类型\n" +
  "@trim 解析得到值之后是否自动执行trim操作，去除padding字符。如果没有指定padding，则去除空格\n" +
  "@virtual 虚拟字段，不解析到java bean中。当它具有fields子字段时可以起到分组作用。fields子字段会作为父对象的字段\n" +
  "@varName 如果设置此属性，解析结果不会保存到实体属性，而是以指定名称存储到解析上下文中。后续字段可以通过上下文变量访问该值，常用于条件解析或字段间依赖处理\n" +
  "@offset 相对于上一个字段的偏移量。如果大于0，解析的时候会跳过指定个数的字符或者字节。从新的位置处开始解析\n" +
  "@length 缺省长度。如果padding不为空，则会补全到该长度\n" +
  "@padding 用于padding的字符\n" +
  "@includeTerminator 解析结果是否包含terminator\n" +
  "@terminator 读取到terminator判断字段结束。注意：尚未实现，模型设置即报错\n" +
  "@skipWhenRead 当读取记录时忽略此字段，此字段可能仅用于输出\n" +
  "@content 如果非空，则表示字段为固定内容。当输出字段到数据文件中时直接使用该内容输出。 这里可以是直接的字符串，或者0xFFEE这种hex编码\n" +
  "@defaultValue 当值为空的时候，会使用这里的缺省值输出\n" +
  "@tillEnd 读取所有剩余部分。注意：尚未实现，模型设置即报错\n" +
  "-->\n" +
  "<field x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       name=\"string\" displayName=\"string\" type=\"generic-type\" prop=\"prop-name\"\n" +
  "       length=\"!int=0\" codec=\"string\" charset=\"string\"\n" +
  "       padding=\"encoded-bytes\" leftPad=\"!boolean=false\" trim=\"!boolean=true\"\n" +
  "       offset=\"!int=0\" virtual=\"!boolean=false\" varName=\"var-name\" format=\"string\"\n" +
  "       content=\"encoded-bytes\" defaultValue=\"any\"\n" +
  "       mandatory=\"!boolean=false\" endian=\"enum:io.nop.commons.bytes.EndianKind\"\n" +
  "       skipWriteWhenEmpty=\"!boolean=false\" skipWhenRead=\"!boolean=false\" skipWhenWrite=\"!boolean=false\"\n" +
  "       xdef:name=\"RecordSimpleFieldMeta\" xdef:bean-package=\"io.nop.record.model\"\n" +
  "       includeTerminator=\"!boolean=false\" terminator=\"encoded-bytes\"\n" +
  "       tillEnd=\"!boolean=false\"\n" +
  ">\n" +
  "    <doc>string</doc>\n" +
  "\n" +
  "    <schema xdef:ref=\"../schema/schema.xdef\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    动态确定字段长度。在表达式中record指向父结构，_root指向根结构。\n" +
  "    -->\n" +
  "    <lengthExpr>xpl-fn:(input,record,ctx)=>int</lengthExpr>\n" +
  "\n" +
  "    <!--\n" +
  "    当表达式返回false时，此字段将被跳过，不会被处理\n" +
  "    -->\n" +
  "    <writeWhen>xpl-fn:(record,ctx)=>boolean</writeWhen>\n" +
  "\n" +
  "    <readWhen>xpl-fn:(input,record,ctx)=>boolean</readWhen>\n" +
  "\n" +
  "    <!-- 解析时对已经解析到的value进行转换  -->\n" +
  "    <transformIn>xpl-fn:(record,value,ctx)=>any</transformIn>\n" +
  "\n" +
  "    <!-- 输出时不从实体上获取，根据表达式计算得到输出值 -->\n" +
  "    <transformOut>xpl-fn:(record,value,ctx)=>any</transformOut>\n" +
  "\n" +
  "    <parseExpr>xpl-fn:(input,record,ctx)=>any</parseExpr>\n" +
  "\n" +
  "    <!-- 导出时通过此表达式获取值，而不是通过prop获取值 -->\n" +
  "    <exportExpr>xpl-fn:(record,ctx)=>any</exportExpr>\n" +
  "\n" +
  "</field>"

///|
///文本常量 xdef_text_111
let xdef_text_111 : String = "<!-- 动态生成消息对象，可用于动态测试 -->\n" +
  "<record x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "        xdef:name=\"RecordTemplateModel\" xdef:bean-package=\"io.nop.record.model\">\n" +
  "\n" +
  "    <template>!xpl-text</template>\n" +
  "\n" +
  "    <fields xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <field name=\"!string\" displayName=\"string\" type=\"generic-type\" xdef:name=\"RecordTemplateFieldModel\"\n" +
  "               mandatory=\"!boolean=false\" optional=\"!boolean=false\" defaultValue=\"string\">\n" +
  "            <generator>xpl</generator>\n" +
  "\n" +
  "            <schema xdef:ref=\"../schema/schema.xdef\"/>\n" +
  "        </field>\n" +
  "    </fields>\n" +
  "\n" +
  "    <generator>xpl</generator>\n" +
  "</record>"

///|
///文本常量 xdef_text_112
let xdef_text_112 : String = "<model name=\"!xml-name\" x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:xdef=\"/nop/schema/xdef.xdef\" xdefPath=\"v-path\">\n" +
  "\n" +
  "    <!--\n" +
  "    配置如何根据resolve-rule:xxx这种类型的模型路径来加载模型。首先在resolveInDir路径下尝试不同的fileType，如果不存在对应的文件或者文件为空，\n" +
  "    则使用defaultLoader来加载。\n" +
  "\n" +
  "    例如rule.register-model中配置resolveInDir=/nop/rule，同时配置了rule.xml和rule.xlsx等文件类型的加载器，\n" +
  "    则调用ResourceComponentManager.instance().loadComponentPath(\"resolve-rule:xxx\")对应于如下过程：\n" +
  "    1. 尝试加载/nop/rule/xxx.rule.xml\n" +
  "    2. 尝试加载/nop/rule/xxx.rule.xlsx\n" +
  "\n" +
  "    这里resolve-为特殊的前缀，它可以拼接在任意的modelType前面表示执行对应模型的resolve功能。\n" +
  "    -->\n" +
  "    <resolve-handler resolveInDir=\"!v-path\" supportVersion=\"!boolean=true\"\n" +
  "                     defaultLoaderBean=\"xml-name\" defaultLoaderClass=\"class-name\"/>\n" +
  "\n" +
  "    <loaders xdef:body-type=\"list\" xdef:key-attr=\"fileType\">\n" +
  "        <xdsl-loader fileType=\"!file-type\" schemaPath=\"!v-path\"\n" +
  "                     xdef:bean-tag-prop=\"type\" optional=\"boolean\"/>\n" +
  "        <xlsx-loader fileType=\"!file-type\" impPath=\"!v-path\"\n" +
  "                     xdef:bean-tag-prop=\"type\" optional=\"boolean\"/>\n" +
  "        <loader fileType=\"!file-type\" class=\"!class-name\" mappingName=\"string\"\n" +
  "                xdef:bean-tag-prop=\"type\" optional=\"boolean\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "    <transformers xdef:body-type=\"list\" xdef:key-attr=\"target\">\n" +
  "        <transformer target=\"!var-name\" class=\"!class-name\" optional=\"boolean\"/>\n" +
  "    </transformers>\n" +
  "\n" +
  "</model>"

///|
///文本常量 xdef_text_113
let xdef_text_113 : String = "<registry x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <models xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <model name=\"!xml-name\" xdef:ref=\"register-model.xdef\"/>\n" +
  "    </models>\n" +
  "\n" +
  "</registry>\n" +
  ""

///|
///文本常量 xdef_text_114
let xdef_text_114 : String = "<rule displayName=\"string\" ruleName=\"string\" ruleVersion=\"long\" traceVars=\"csv-set\" x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xdef:name=\"RuleModel\" xdef:model-name-prop=\"ruleName\" xdef:model-version-prop=\"ruleVersion\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\" xdef:bean-package=\"io.nop.rule.core.model\">\n" +
  "\n" +
  "    <description>string</description>\n" +
  "\n" +
  "    <!--\n" +
  "    在规则匹配前执行，可以用于初始化上下文对象\n" +
  "    -->\n" +
  "    <beforeExecute>xpl</beforeExecute>\n" +
  "\n" +
  "    <!--\n" +
  "    无论规则是否成功匹配，都会执行到这里\n" +
  "    -->\n" +
  "    <afterExecute>xpl</afterExecute>\n" +
  "\n" +
  "    <!--\n" +
  "    @label 对当前判断条件的描述信息\n" +
  "    @multiMatch: 是否允许匹配多个分支，默认为false，即只允许匹配一个分支\n" +
  "    @leafIndex: 记录决策树的叶子节点在所有叶子节点中的顺序号\n" +
  "    -->\n" +
  "    <xdef:define xdef:name=\"RuleDecisionTreeModel\" id=\"string\" label=\"string\" multiMatch=\"!boolean=false\"\n" +
  "                 leafIndex=\"!int=0\" message=\"t-expr\">\n" +
  "\n" +
  "        <predicate>filter-bean</predicate>\n" +
  "\n" +
  "        <children xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "            <child id=\"!string\" xdef:ref=\"RuleDecisionTreeModel\"/>\n" +
  "        </children>\n" +
  "\n" +
  "        <!-- 当前判断分支所对应的业务描述 -->\n" +
  "        <description>string</description>\n" +
  "\n" +
  "        <output name=\"!var-name\" xdef:ref=\"RuleOutputValueModel\" xdef:unique-attr=\"name\"/>\n" +
  "\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <input name=\"!var-name\" xdef:ref=\"schema/var-define.xdef\" computed=\"!boolean=false\"\n" +
  "           mandatory=\"!boolean=false\" xdef:name=\"RuleInputDefineModel\" xdef:unique-attr=\"name\"/>\n" +
  "\n" +
  "\n" +
  "    <!--\n" +
  "    @aggregate 如果存在多个同名的输出时的汇总方式：max,min, sum等\n" +
  "    @useWeight: 是否启用权重配置。如果启用，则存在变量名__weight的变量，类型为Double\n" +
  "    -->\n" +
  "    <output name=\"!var-name\" xdef:ref=\"schema/var-define.xdef\" mandatory=\"!boolean=false\"\n" +
  "            aggregate=\"enum:io.nop.rule.core.model.RuleAggregateMethod\" useWeight=\"!boolean=false\"\n" +
  "            xdef:name=\"RuleOutputDefineModel\" xdef:unique-attr=\"name\"/>\n" +
  "\n" +
  "    <decisionMatrix xdef:name=\"RuleDecisionMatrixModel\">\n" +
  "        <rowDecider xdef:ref=\"RuleDecisionTreeModel\" xdef:mandatory=\"true\"/>\n" +
  "        <colDecider xdef:ref=\"RuleDecisionTreeModel\" xdef:mandatory=\"true\"/>\n" +
  "\n" +
  "        <cells xdef:body-type=\"list\" xdef:key-attr=\"pos\">\n" +
  "            <cell pos=\"!cell-pos\" xdef:name=\"RuleTableCellModel\">\n" +
  "                <output name=\"!string\" xdef:name=\"RuleOutputValueModel\" xdef:unique-attr=\"name\" value=\"string\">\n" +
  "                    <valueExpr>xpl</valueExpr>\n" +
  "                </output>\n" +
  "            </cell>\n" +
  "        </cells>\n" +
  "    </decisionMatrix>\n" +
  "\n" +
  "    <decisionTree xdef:ref=\"RuleDecisionTreeModel\"/>\n" +
  "\n" +
  "</rule>"

///|
///文本常量 xdef_text_115
let xdef_text_115 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "@skipWhenNoAuth 当没有访问权限时是否自动跳过此字段，不返回到前台\n" +
  "-->\n" +
  "<auth xdef:bean-class=\"io.nop.api.core.auth.ActionAuthMeta\"\n" +
  "      x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      roles=\"csv-set\" permissions=\"multi-csv-set\" publicAccess=\"!boolean=false\" skipWhenNoAuth=\"boolean\"/>"

///|
///文本常量 xdef_text_116
let xdef_text_116 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "@typeValue 作为union的选项时，用于区分具体的子类型\n" +
  "@minProperties 最少有多少个属性。对应于json schema中的minProperties属性\n" +
  "@maxProperties 最多有多少个属性\n" +
  "@uniqueProp 可以用于区分同类型的不同对象的唯一标识属性\n" +
  "-->\n" +
  "<schema xdef:ref=\"schema-node.xdef\" typeValue=\"string\" abstract=\"boolean\"\n" +
  "        xdef:name=\"ObjSchemaImpl\" xdef:bean-package=\"io.nop.xlang.xmeta.impl\"\n" +
  "        interface=\"boolean\" extendsType=\"generic-type\" implementsTypes=\"generic-type-list\"\n" +
  "        minProperties=\"int\" maxProperties=\"int\" supportExtends=\"boolean\"\n" +
  "        uniqueProp=\"string\" xdef:check-ns=\"graphql,ui,biz,orm\"\n" +
  "\n" +
  "        x:schema=\"/nop/schema/xdef.xdef\" xmlns:ui=\"ui\" xmlns:graphql=\"graphql\" xmlns:biz=\"biz\" xmlns:orm=\"orm\"\n" +
  "        xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  ">\n" +
  "    <props xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        @mandatory 属性值是否不允许为空值\n" +
  "        @internal 是否内部属性。内部属性不出现在IDE的提示列表中，一般情况下在界面上也不可见。\n" +
  "        @allowCpExpr 是否支持编译期表达式\n" +
  "        @deprecated 是否已废弃。标记为废弃的属性不出现在IDE的提示信息里\n" +
  "        @virtual 是否虚拟字段。虚拟字段不会更新到实体上\n" +
  "        @propId 属性的顺序标识，可以对应于protobuf标准中的propId属性\n" +
  "        @xmlName 转换为xml属性或者节点时对应的标签名，一般情况下与属性名一致\n" +
  "        @childXmlName 子节点的标签名。有时子节点的标签名没有对应于任何对象属性，因此需要单独记录。\n" +
  "        @childName 集合属性中的单个对象的名称。例如children集合中每个对象称为child， attrs集合中每个对象称为attr。生成器会根据childName生成\n" +
  "           get\u{24}{prop.childName}(String name)等方法。\n" +
  "        @defaultOverride 对应于xdef文件中的xdef:default-override设置\n" +
  "        @depends 获取本字段的值的时候，需要依赖其他字段。例如在批量加载的时候，表示需要把相关字段也进行批量加载\n" +
  "        @tagSet 逗号分隔的自定义附加标识\n" +
  "        @defaultValue 缺省值\n" +
  "        @mapToProp 映射到的属性路径，表示当前属性的值会映射到目标对象的哪个属性上\n" +
  "        @xmlPos XML序列化时属性值的位置，枚举类型，包括attr、element、text等选项\n" +
  "        @lazy 是否延迟加载，用于ORM等场景下控制属性的加载时机\n" +
  "        @insertable 是否可插入，控制属性是否允许在插入操作中被设置\n" +
  "         @updatable 是否可更新，控制属性是否允许在更新操作中被修改\n" +
  "         @writeMode relation 写入语义，支持 inline/link/biz 三种模式\n" +
  "         @queryable 是否可查询，控制属性是否可以作为查询条件\n" +
  "        @sortable 是否可排序，控制属性是否可以作为排序字段\n" +
  "        @published 是否发布，控制属性是否对外可见\n" +
  "        @exportable 是否可导出，控制属性是否允许被导出\n" +
  "        @allowFilterOp 允许的过滤操作类型，如eq、like、in等\n" +
  "        @kind 属性类型，枚举类型，用于区分不同类型的属性\n" +
  "        @ui:control UI控件类型，用于指定属性在UI中使用的控件\n" +
  "        @ui:show UI显示条件，控制属性在UI中的显示逻辑\n" +
  "        @ui:labelProp 标签属性，指定用于显示标签的属性\n" +
  "        @ui:filterOp 过滤操作类型，指定UI中可用的过滤操作\n" +
  "        @ui:maxUploadSize 文件上传时最大允许的文件大小，可以是20M这种写法\n" +
  "        @ui:supportFileLink 是否支持文件链接，用于文件上传字段\n" +
  "        @ui:uploadAccept 允许上传的文件类型，如image/*、.pdf等\n" +
  "        @ui:queryMandatory 查询时是否必填，控制查询条件的必填性\n" +
  "        @ui:placeholder 占位符文本，用于输入框提示\n" +
  "        @ui:editGrid 编辑表格配置，定义属性在编辑表格中的显示和行为\n" +
  "        @ui:viewGrid 查看表格配置，定义属性在查看表格中的显示和行为\n" +
  "        @ui:maskPattern 如果设置了maskPattern，则在元编程阶段自动生成transformOut，输出到前台的时候会自动进行掩码转换\n" +
  "        @ui:shortcuts 快捷键配置，定义属性的快捷操作\n" +
  "        @orm:manyToManyRefProp 多对多关联关系中的引用属性\n" +
  "        @xml:mapper XML映射器，用于自定义XML序列化和反序列化\n" +
  "        @graphql:mapper GraphQL映射器，用于自定义GraphQL类型转换\n" +
  "        @biz:codeRule 业务编码规则，用于生成属性的业务编码\n" +
  "        @graphql:datePattern GraphQL日期格式，定义日期类型在GraphQL中的格式化方式，支持标准日期格式和特殊值ms（返回毫秒数）\n" +
  "        @graphql:type GraphQL类型，显式指定属性的GraphQL类型，可覆盖默认类型推导\n" +
  "        @graphql:jsonComponentProp GraphQL JSON组件属性，用于JSON组件的映射，确保组件所需数据被包含在GraphQL查询中\n" +
  "        @graphql:dictName GraphQL字典名称，指定属性使用的字典，与dictValueProp配合使用实现字典编码到显示标签的自动转换\n" +
  "        @graphql:dictValueProp GraphQL字典值属性，指定字典中值对应的属性，与dictName配合使用实现字典编码到显示标签的自动转换\n" +
  "        @graphql:joinLeftProps GraphQL左连接属性，定义左连接的字段集合\n" +
  "        @graphql:joinRightProps GraphQL右连接属性，定义右连接的字段集合\n" +
  "        @graphql:connectionProp GraphQL连接属性，指定关联关系属性，用于GraphQL连接查询\n" +
  "        @graphql:maxFetchSize GraphQL最大获取大小，限制查询时返回的数据量\n" +
  "        @graphql:queryMethod 允许findCount/findFirst/findList/findPage/findConnection等值。这个参数不为空时表示输入类型为GraphQLConnectionInput,\n" +
  "           支持对子表进行查询,findPage/findConnection用于区分返回结果的类型。通过graphql:filter可以指定额外的过滤条件，\n" +
  "           或者通过graphql:connectionProp来指定ORM层面的关联对象属性。\n" +
  "        @graphql:authObjName 指定了graphql:queryMethod之后，实际执行查询时会应用数据权限，一般情况下数据权限由被查询的bizObjName来确定。\n" +
  "           如果明确指定了graphql:authObjName，则使用它所对应的数据权限配置。\n" +
  "        -->\n" +
  "        <prop xdef:name=\"ObjPropMetaImpl\"\n" +
  "              name=\"!prop-path\" displayName=\"string\" type=\"generic-type\"\n" +
  "              mandatory=\"!boolean=false\" internal=\"!boolean=false\" allowCpExpr=\"boolean\"\n" +
  "              deprecated=\"!boolean=false\" defaultValue=\"any\"\n" +
  "              mapToProp=\"prop-path\" propId=\"int\" depends=\"csv-set\"\n" +
  "              xmlName=\"xml-name\" childXmlName=\"xml-name\" xmlPos=\"enum:io.nop.core.lang.xml.XNodeValuePosition\"\n" +
  "              childName=\"prop-name\" defaultOverride=\"enum:io.nop.xlang.xdef.XDefOverride\"\n" +
  "              tagSet=\"tag-set\" lazy=\"!boolean=false\"\n" +
  "               insertable=\"!boolean=false\" updatable=\"!boolean=false\"\n" +
  "               writeMode=\"enum:io.nop.xlang.xmeta.ObjRelationWriteMode\" queryable=\"!boolean=false\"\n" +
  "               sortable=\"!boolean=false\" virtual=\"!boolean=false\" published=\"!boolean=true\" exportable=\"!boolean=true\"\n" +
  "              allowFilterOp=\"word-set\" kind=\"enum:io.nop.xlang.xmeta.ObjPropKind\"\n" +
  "              ui:control=\"xml-name\" ui:show=\"string\" ui:labelProp=\"prop-path\" ui:filterOp=\"xml-name\"\n" +
  "              ui:maxUploadSize=\"long-size\" ui:supportFileLink=\"boolean\" ui:uploadAccept=\"string\"\n" +
  "              ui:queryMandatory=\"boolean\" ui:placeholder=\"string\"\n" +
  "              ui:editGrid=\"string\" ui:viewGrid=\"string\" ui:maskPattern=\"string\" ui:shortcuts=\"string\"\n" +
  "              orm:manyToManyRefProp=\"string\"\n" +
  "              xml:mapper=\"string\" graphql:mapper=\"string\" biz:codeRule=\"string\" graphql:datePattern=\"string\"\n" +
  "              graphql:type=\"string\" graphql:jsonComponentProp=\"string\"\n" +
  "              graphql:dictName=\"string\" graphql:dictValueProp=\"prop-path\"\n" +
  "              graphql:joinLeftProps=\"word-set\" graphql:joinRightProps=\"word-set\"\n" +
  "              graphql:connectionProp=\"prop-name\" graphql:maxFetchSize=\"int\"\n" +
  "              graphql:queryMethod=\"dict:core/std-query-method\" graphql:authObjName=\"string\"\n" +
  "        >\n" +
  "            <description>string</description>\n" +
  "\n" +
  "            <schema xdef:ref=\"schema.xdef\"/>\n" +
  "\n" +
  "            <!--\n" +
  "            用于为GraphQL查询提供额外的过滤条件配置，这些配置会被应用到实际的数据库查询中\n" +
  "            -->\n" +
  "            <graphql:filter>filter-bean</graphql:filter>\n" +
  "\n" +
  "            <!--\n" +
  "            用于指定GraphQL查询时的默认排序规则\n" +
  "            -->\n" +
  "            <graphql:orderBy xdef:ref=\"/nop/schema/query/order-by.xdef\"/>\n" +
  "\n" +
  "            <!--\n" +
  "           用于指定GraphQL查询时的默认字段选择\n" +
  "            -->\n" +
  "            <graphql:selection>field-selection</graphql:selection>\n" +
  "\n" +
  "            <!--\n" +
  "            用于指定GraphQL查询的输入类型\n" +
  "            -->\n" +
  "            <graphql:inputType>class-name</graphql:inputType>\n" +
  "\n" +
  "            <!--\n" +
  "            用于转换GraphQL查询的过滤条件\n" +
  "            -->\n" +
  "            <graphql:transFilter>xpl-fn:(filter,query,forEntity)=>any</graphql:transFilter>\n" +
  "\n" +
  "            <!--\n" +
  "            配置字段级别的权限约束\n" +
  "\n" +
  "            @for 如果为all，则表示所有操作都可以匹配这个权限约束。\n" +
  "                如果设置为read，则表示当读取的时候使用此约束。此时如果没有配置write所对应的auth，则实际不允许修改\n" +
  "                如果设置为write，则表示读取和修改的时候都使用此约束\n" +
  "            -->\n" +
  "            <auth for=\"!xml-name\" xdef:unique-attr=\"for\" xdef:name=\"ObjPropAuthModel\"\n" +
  "                  roles=\"csv-set\" permissions=\"multi-csv-set\" publicAccess=\"!boolean=false\" skipWhenNoAuth=\"boolean\"/>\n" +
  "\n" +
  "\n" +
  "            <!--\n" +
  "            对应graphql的argument\n" +
  "            -->\n" +
  "            <arg xdef:name=\"ObjPropArgModel\" name=\"!var-name\" mandatory=\"!boolean=false\"\n" +
  "                 displayName=\"string\" xdef:unique-attr=\"name\">\n" +
  "                <description>string</description>\n" +
  "                <schema xdef:ref=\"schema.xdef\"/>\n" +
  "            </arg>\n" +
  "\n" +
  "            <!--\n" +
  "             新增或者修改的时候如果前台没有发送本字段的值，则可以根据autoExpr来自动计算得到\n" +
  "            -->\n" +
  "            <autoExpr when=\"!csv-set\" xdef:bean-body-prop=\"source\"\n" +
  "                      xdef:name=\"ObjConditionExpr\">xpl</autoExpr>\n" +
  "\n" +
  "            <!--\n" +
  "            对前台输入的值进行适配转换。通过data变量访问前台提交的数据集合，通过value变量访问前台传入的属性值。返回值为变换后的值\n" +
  "            -->\n" +
  "            <transformIn>xpl</transformIn>\n" +
  "\n" +
  "            <!--\n" +
  "            后台返回的值可能需要进行格式转换。通过entity变量访问当前实体，通过value变量访问属性值，返回值为变换后的值\n" +
  "            -->\n" +
  "            <transformOut>xpl</transformOut>\n" +
  "\n" +
  "            <!--\n" +
  "            根据当前实体生成动态属性。getter和setter都是后台实体对象层的功能，类似Java对象上的get/set。\n" +
  "            上下文中可以通过entity变量访问当前实体对象。\n" +
  "            -->\n" +
  "            <getter>xpl-fn:(entity,args,propMeta)=>any</getter>\n" +
  "\n" +
  "            <!--\n" +
  "            对外部传入的值进行处理，可能会设置entity对象的属性。\n" +
  "            上下文中可以通过entity变量访问当前实体，通过value变量访问设置的属性值\n" +
  "            -->\n" +
  "            <setter>xpl-fn:(entity,value,propMeta)=>void</setter>\n" +
  "        </prop>\n" +
  "    </props>\n" +
  "\n" +
  "    <unknownTag xdef:ref=\"schema.xdef\" xdef:bean-prop=\"unknownTagSchema\"/>\n" +
  "\n" +
  "    <unknownAttr xdef:ref=\"schema.xdef\" xdef:bean-prop=\"unknownAttrSchema\"/>\n" +
  "</schema>\n" +
  ""

///|
///文本常量 xdef_text_117
let xdef_text_117 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "schema节点的基类\n" +
  "\n" +
  "@id 内部处理循环引用时所使用的属性，应用层不应使用。\n" +
  "@name [名称] 对应于SimpleClassName\n" +
  "@displayName [显示名称]\n" +
  "@stdDomain [标准域] 对应于StdDomainRegistry中注册标准类型。参见std-domain.dict.yaml中的说明\n" +
  "@ref\n" +
  "@bizObjName 对应GraphQL中的对象名\n" +
  "-->\n" +
  "<schema xdef:name=\"SchemaNodeImpl\" xdef:bean-package=\"io.nop.xlang.xmeta.impl\"\n" +
  "        id=\"~string\" name=\"var-name\" displayName=\"string\" type=\"generic-type\"\n" +
  "        domain=\"xml-name\" stdDomain=\"xml-name\" ref=\"xdef-ref\" refResolved=\"~boolean\"\n" +
  "        bizObjName=\"string\" stdDomainOptions=\"string\"\n" +
  "        x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "        xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  ">\n" +
  "    <description>string</description>\n" +
  "\n" +
  "    <validator>xpl-fn:(value)=>any</validator>\n" +
  "\n" +
  "</schema>"

///|
///文本常量 xdef_text_118
let xdef_text_118 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  " schema包含如下几种情况：1. 简单数据类型 2. Map（命名属性集合） 3. List（顺序结构，重复结构） 4. Union（switch选择结构）\n" +
  "      Map对应props配置,  List对应item配置, Union对应oneOf配置\n" +
  "\n" +
  "@typeValue 作为union的选项时，用于区分具体的子类型\n" +
  "@minProperties 最少有多少个属性。对应于json schema中的minProperties属性\n" +
  "@maxProperties 最多有多少个属性\n" +
  "@uniqueProp 可以用于区分同类型的不同对象的唯一标识属性\n" +
  "\n" +
  "@subTypeProp 仅在UnionSchema情况下有效，用于区分具体是哪个子类型\n" +
  "\n" +
  "@keyProp 当为列表类型时，keyProp对应列表元素上的唯一标识属性\n" +
  "@type 泛型类型声明\n" +
  "@dict 对应数据字典的名称。可以是常量类的类名，或者dict定义文件的路径\n" +
  "@precision 小数位数\n" +
  "@pattern 正则字符串模式\n" +
  "@minItems 对于集合类型，限制集合中的最少条目数\n" +
  "@excludeMin 是否要求必须严格大于最小值。\n" +
  "-->\n" +
  "<schema xdef:ref=\"schema-node.xdef\" typeValue=\"string\" abstract=\"boolean\"\n" +
  "        xdef:name=\"ISchema\" xdef:bean-package=\"io.nop.xlang.xmeta.impl\" xdef:bean-class=\"io.nop.xlang.xmeta.ISchema\"\n" +
  "        interface=\"boolean\" extendsType=\"generic-type\" implementsTypes=\"generic-type-list\"\n" +
  "        minProperties=\"int\" supportExtends=\"boolean\"\n" +
  "\n" +
  "        subTypeProp=\"prop-name\"\n" +
  "        minItems=\"int\" maxItems=\"int\" keyProp=\"prop-name\" orderProp=\"prop-name\"\n" +
  "\n" +
  "        type=\"generic-type\" domain=\"xml-name\" dict=\"string\"\n" +
  "        precision=\"int\" scale=\"int\" pattern=\"regex\" min=\"double\" max=\"double\"\n" +
  "        utf8Length=\"int\"\n" +
  "        excludeMin=\"boolean\" excludeMax=\"boolean\"\n" +
  "        minValue=\"string\" maxValue=\"string\"\n" +
  "        minLength=\"int\" maxLength=\"int\" multipleOf=\"int\"\n" +
  "\n" +
  "        x:schema=\"/nop/schema/xdef.xdef\" xmlns:biz=\"biz\" xdef:check-ns=\"graphql,ui,biz,orm\"\n" +
  "        xmlns:graphql=\"graphql\" xmlns:ui=\"ui\" xmlns:orm=\"orm\"\n" +
  "        xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  ">\n" +
  "\n" +
  "    <!--\n" +
  "    如果是列表类型，则对应列表元素的schema\n" +
  "    -->\n" +
  "    <item xdef:ref=\"ISchema\" xdef:bean-prop=\"itemSchema\"/>\n" +
  "\n" +
  "    <props xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        @mandatory 属性值是否不允许为空值\n" +
  "        @internal 是否内部属性。内部属性不出现在IDE的提示列表中，一般情况下在界面上也不可见。\n" +
  "        @allowCpExpr 是否支持编译期表达式\n" +
  "        @deprecated 是否已废弃。标记为废弃的属性不出现在IDE的提示信息里\n" +
  "        @propId 属性的顺序标识，可以对应于protobuf标准中的propId属性\n" +
  "        @xmlName 转换为xml属性或者节点时对应的标签名，一般情况下与属性名一致\n" +
  "        @childXmlName 子节点的标签名。有时子节点的标签名没有对应于任何对象属性，因此需要单独记录。\n" +
  "        @childName 集合属性中的单个对象的名称。例如children集合中每个对象称为child， attrs集合中每个对象称为attr。生成器会根据childName生成\n" +
  "           get\u{24}{prop.childName}(String name)等方法。\n" +
  "        @defaultOverride 对应于xdef文件中的xdef:default-override设置\n" +
  "        @depends 获取本字段的值的时候，需要依赖其他字段。例如在批量加载的时候，表示需要把相关字段也进行批量加载\n" +
  "        @tagSet 逗号分隔的自定义附加标识\n" +
  "        @defaultValue 缺省值\n" +
  "        @writeMode relation 写入语义，支持 inline/link/biz 三种模式\n" +
  "        -->\n" +
  "        <prop xdef:name=\"ObjPropMetaImpl\"\n" +
  "              name=\"!prop-name\" displayName=\"string\"\n" +
  "              mandatory=\"!boolean=false\" internal=\"!boolean=false\" allowCpExpr=\"boolean\"\n" +
  "              deprecated=\"!boolean=false\" defaultValue=\"any\"\n" +
  "              mapTo=\"prop-path\" propId=\"int\" depends=\"csv-set\"\n" +
  "              xmlName=\"xml-name\" childXmlName=\"xml-name\" xmlPos=\"enum:io.nop.core.lang.xml.XNodeValuePosition\"\n" +
  "              childName=\"prop-name\" defaultOverride=\"enum:io.nop.xlang.xdef.XDefOverride\"\n" +
  "              tagSet=\"tag-set\" lazy=\"!boolean=false\" type=\"generic-type\" sortable=\"!boolean=false\"\n" +
  "              insertable=\"!boolean=false\" updatable=\"!boolean=false\"\n" +
  "              writeMode=\"enum:io.nop.xlang.xmeta.ObjRelationWriteMode\" queryable=\"!boolean=false\" virtual=\"!boolean=false\"\n" +
  "              published=\"!boolean=true\" exportable=\"!boolean=true\"\n" +
  "              allowFilterOp=\"word-set\" kind=\"enum:io.nop.xlang.xmeta.ObjPropKind\"\n" +
  "              ui:control=\"xml-name\" ui:show=\"string\" ui:labelProp=\"prop-path\" ui:filterOp=\"xml-name\"\n" +
  "              ui:maxUploadSize=\"long-size\" ui:supportFileLink=\"boolean\" ui:uploadAccept=\"string\"\n" +
  "              ui:editGrid=\"string\" ui:viewGrid=\"string\" ui:maskPattern=\"string\" ui:placeholder=\"string\"\n" +
  "              orm:manyToManyRefProp=\"string\"\n" +
  "              xml:mapper=\"string\" graphql:mapper=\"string\" biz:codeRule=\"string\" graphql:datePattern=\"string\"\n" +
  "              graphql:type=\"string\" graphql:jsonComponentProp=\"string\"\n" +
  "              graphql:dictName=\"string\" graphql:dictValueProp=\"prop-path\"\n" +
  "              graphql:joinLeftProps=\"word-set\" graphql:joinRightProps=\"word-set\"\n" +
  "              graphql:connectionProp=\"prop-name\" graphql:maxFetchSize=\"int\"\n" +
  "              graphql:queryMethod=\"dict:core/std-query-method\" graphql:authObjName=\"string\"\n" +
  "        >\n" +
  "            <description>string</description>\n" +
  "\n" +
  "            <schema xdef:ref=\"ISchema\"/>\n" +
  "\n" +
  "            <graphql:filter>filter-bean</graphql:filter>\n" +
  "\n" +
  "            <graphql:orderBy xdef:ref=\"/nop/schema/query/order-by.xdef\"/>\n" +
  "\n" +
  "            <graphql:selection>field-selection</graphql:selection>\n" +
  "\n" +
  "            <graphql:inputType>class-name</graphql:inputType>\n" +
  "\n" +
  "            <graphql:transFilter>xpl-fn:(filter,query,forEntity)=>any</graphql:transFilter>\n" +
  "\n" +
  "            <auth xdef:ref=\"auth.xdef\"/>\n" +
  "\n" +
  "            <!--\n" +
  "            对应graphql的argument\n" +
  "            -->\n" +
  "            <arg xdef:name=\"ObjPropArgModel\" name=\"!var-name\" mandatory=\"!boolean=false\"\n" +
  "                 displayName=\"string\" xdef:unique-attr=\"name\">\n" +
  "                <description>string</description>\n" +
  "                <schema xdef:ref=\"ISchema\"/>\n" +
  "            </arg>\n" +
  "\n" +
  "            <!--\n" +
  "              新增或者修改的时候如果前台没有发送本字段的值，则可以根据autoExpr来自动计算得到\n" +
  "             -->\n" +
  "            <autoExpr when=\"!csv-set\" xdef:bean-body-prop=\"source\"\n" +
  "                      xdef:name=\"ObjConditionExpr\">xpl</autoExpr>\n" +
  "\n" +
  "            <!--\n" +
  "            对前台输入的值进行适配转换\n" +
  "            -->\n" +
  "            <transformIn>xpl</transformIn>\n" +
  "\n" +
  "            <!--\n" +
  "            后台返回的值可能需要进行格式转换\n" +
  "            -->\n" +
  "            <transformOut>xpl</transformOut>\n" +
  "\n" +
  "            <!--\n" +
  "            根据当前实体生成动态属性。getter和setter都是后台实体对象层的功能，类似Java对象上的get/set\n" +
  "            -->\n" +
  "            <getter>xpl-fn:(entity,args,propMeta)=>any</getter>\n" +
  "\n" +
  "            <!--\n" +
  "            对外部传入的值进行处理，可能会设置entity对象的属性\n" +
  "            -->\n" +
  "            <setter>xpl-fn:(entity,value,propMeta)=>void</setter>\n" +
  "        </prop>\n" +
  "    </props>\n" +
  "\n" +
  "    <!--\n" +
  "    符合且仅符合其中一项约束。类似union结构\n" +
  "    -->\n" +
  "    <oneOf xdef:body-type=\"list\">\n" +
  "        <schema xdef:ref=\"ISchema\"/>\n" +
  "    </oneOf>\n" +
  "\n" +
  "    <unknownTag xdef:ref=\"ISchema\" xdef:bean-prop=\"unknownTagSchema\"/>\n" +
  "\n" +
  "    <unknownAttr xdef:ref=\"ISchema\" xdef:bean-prop=\"unknownAttrSchema\"/>\n" +
  "</schema>\n" +
  ""

///|
///文本常量 xdef_text_119
let xdef_text_119 : String = "<var name=\"!var-name\" displayName=\"string\" x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:xdef=\"/nop/schema/xdef.xdef\" xdef:bean-package=\"io.nop.xlang.xmeta\" xdef:name=\"ObjVarDefineModel\"\n" +
  "     type=\"generic-type\">\n" +
  "    <description>string</description>\n" +
  "    <defaultExpr>xpl</defaultExpr>\n" +
  "    <schema xdef:ref=\"schema.xdef\"/>\n" +
  "</var>"

///|
///文本常量 xdef_text_120
let xdef_text_120 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<site id=\"!string\" displayName=\"string\" configVersion=\"string\" supportDebug=\"!boolean=false\"\n" +
  "      xdef:name=\"SiteMapBean\" xdef:bean-package=\"io.nop.auth.api.messages\" x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <!--\n" +
  "   每一个功能点是一个资源，一个资源包含一组后台操作。\n" +
  "\n" +
  "   @id 资源id是全局唯一的。后台通过指定资源id和角色之间的映射关系来实现权限分配\n" +
  "   @depends  资源可能依赖其他的资源。例如[用户管理]资源会依赖于[选择角色]资源。\n" +
  "       为用户赋权时，允许访问资源，则自动允许访问所有依赖的资源。\n" +
  "   @roles 指定哪些角色可以访问本资源对象\n" +
  "   @authCascadeUp 对本资源对象有权限是否自动对上层资源对象有权限\n" +
  "   -->\n" +
  "    <resource xdef:name=\"SiteResourceBean\" xdef:unique-attr=\"id\" resourceType=\"string\"\n" +
  "              id=\"!string\" depends=\"csv-set\" displayName=\"string\" orderNo=\"!int=0\"\n" +
  "              roles=\"csv-set\" authCascadeUp=\"!boolean=true\"\n" +
  "              routePath=\"string\" url=\"string\" target=\"string\" icon=\"string\" component=\"string\"\n" +
  "              hidden=\"!boolean=false\" keepAlive=\"!boolean=false\" noAuth=\"!boolean=false\">\n" +
  "\n" +
  "        <description>string</description>\n" +
  "\n" +
  "        <permissions>word-set</permissions>\n" +
  "\n" +
  "        <meta>json</meta>\n" +
  "\n" +
  "        <props>json</props>\n" +
  "\n" +
  "        <children xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "            <resource id=\"!string\" xdef:ref=\"SiteResourceBean\"/>\n" +
  "        </children>\n" +
  "    </resource>\n" +
  "\n" +
  "</site>\n" +
  ""

///|
///文本常量 xdef_text_121
let xdef_text_121 : String = "<!--\n" +
  "1. 所有模式序列必须以.begin()开始；\n" +
  "2. 模式序列不能以.notFollowedBy()结束；\n" +
  "3. “not”类型的模式不能被optional所修饰；\n" +
  "\n" +
  "\n" +
  "@within 一个模式序列只能有一个时间限制。如果限制了多个时间在不同的单个模式上，会使用最小的那个时间限制。\n" +
  "@afterMatchSkipTo 当afterMatchSkipStrategy 为SKIP_TO_FIRST或者SKIP_TO_LAST时需要设置此参数，对应子pattern的名字\n" +
  "-->\n" +
  "<pattern x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "         xdef:name=\"CepPatternModel\" xdef:bean-package=\"io.nop.stream.cep.model\"\n" +
  "         name=\"!xml-name\" start=\"!xml-name\" within=\"duration\" gapWithin=\"duration\"\n" +
  "         afterMatchSkipStrategy=\"enum:io.nop.stream.cep.model.AfterMatchSkipStrategyKind\"\n" +
  "         afterMatchSkipTo=\"xml-name\"\n" +
  "         xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:bean-sub-type-prop=\"type\"\n" +
  "         xdef:bean-body-type=\"List&lt;io.nop.stream.cep.model.CepPatternPartModel>\"\n" +
  "         xdef:bean-child-name=\"part\" xdef:bean-body-prop=\"parts\"\n" +
  ">\n" +
  "    <!--\n" +
  "    @oneOrMore 匹配一次或者多次\n" +
  "    @optional 模式可选\n" +
  "    @times 重复指定次数\n" +
  "    @greedy 贪心匹配模式\n" +
  "    @timesOrMore 匹配指定次数或者更多次\n" +
  "    -->\n" +
  "    <xdef:define xdef:name=\"CepPatternPartModel\" name=\"!xml-name\" oneOrMore=\"!boolean=false\" timesOrMore=\"int\"\n" +
  "                 consecutive=\"!boolean=false\" allowCombinations=\"!boolean=false\"\n" +
  "                 optional=\"!boolean=false\"\n" +
  "                 times=\"int-range\" windowTime=\"duration\" greedy=\"!boolean=false\" subType=\"class-name\"\n" +
  "                 next=\"xml-name\" followKind=\"enum:io.nop.stream.cep.model.FollowKind\">\n" +
  "\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <single name=\"!xml-name\" xdef:name=\"CepPatternSingleModel\" xdef:ref=\"CepPatternPartModel\">\n" +
  "        <!--\n" +
  "        具有上下文变量event, Context context\n" +
  "        -->\n" +
  "        <where>xpl-fn:(event:any,ctx:any)=>any</where>\n" +
  "\n" +
  "        <!-- 仅适用于oneOrMore（） -->\n" +
  "        <until>xpl-fn:(event:any,ctx:any)=>any</until>\n" +
  "    </single>\n" +
  "\n" +
  "    <group name=\"!xml-name\" xdef:name=\"CepPatternGroupModel\" xdef:ref=\"CepPatternPartModel\"\n" +
  "           start=\"!xml-name\" afterMatchSkipStrategy=\"enum:io.nop.stream.cep.model.AfterMatchSkipStrategyKind\"\n" +
  "           afterMatchSkipTo=\"xml-name\"\n" +
  "           xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:bean-sub-type-prop=\"type\"\n" +
  "           xdef:bean-body-type=\"List&lt;io.nop.stream.cep.model.CepPatternPartModel>\"\n" +
  "           xdef:bean-child-name=\"part\" xdef:bean-body-prop=\"parts\">\n" +
  "        <single xdef:ref=\"CepPatternSingleModel\"/>\n" +
  "        <group xdef:ref=\"CepPatternGroupModel\"/>\n" +
  "    </group>\n" +
  "\n" +
  "</pattern>"

///|
///文本常量 xdef_text_122
let xdef_text_122 : String = "<resource-spec x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "               cpuCores=\"decimal\" taskHeapMemory=\"decimal\" taskOffHeapMemory=\"decimal\" managedMemory=\"decimal\">\n" +
  "    <extend-resource name=\"!string\" xdef:unique-attr=\"name\" value=\"decimal\"/>\n" +
  "</resource-spec>"

///|
///文本常量 xdef_text_123
let xdef_text_123 : String = "<!--\n" +
  "nop-stream 声明式流处理模型定义。\n" +
  "\n" +
  "StreamModel 是 nop-stream 的 canonical 模型，可由三种入口合成：\n" +
  "1. XDSL 声明式定义（本 xdef 描述的形式）\n" +
  "2. Java DataStream API 编程构造\n" +
  "3. Delta 定制合成\n" +
  "\n" +
  "三种入口最终生成同一套 StreamModel，经统一的五阶段执行管线编译执行：\n" +
  "StreamModel → StreamGraph → JobGraph → PartitionedPlan → DeploymentPlan\n" +
  "（GraphExecutionPlan 不是第 6 个管线阶段：它是 LOCAL 模式下 DeploymentPlan 的运行时执行形态，\n" +
  "经 GraphExecutionPlan.build + TaskExecutor 执行）\n" +
  "\n" +
  "核心设计原则：\n" +
  "- 同像约束：xdef 结构与最终 XML 实例结构一致\n" +
  "- 组件注册表：所有可复用组件（windowingStrategies/coders/schemas）通过稳定 ID 引用\n" +
  "- 可逆计算：支持 x:extends 继承和 Delta 定制\n" +
  "-->\n" +
  "<stream x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "        xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "\n" +
  "        xdef:name=\"StreamModel\" xdef:bean-package=\"io.nop.stream.flow.model\"\n" +
  "        xdef:model-name-prop=\"name\" xdef:model-version-prop=\"version\"\n" +
  "        xdef:support-extends=\"true\"\n" +
  "\n" +
  "        name=\"string\" version=\"!long=0\" parallelism=\"!int=1\" watermarkInterval=\"!long=200\"\n" +
  ">\n" +
  "\n" +
  "    <!-- ==================== 全局配置 ==================== -->\n" +
  "\n" +
  "    <!-- Checkpoint 配置 -->\n" +
  "    <checkpoint enabled=\"!boolean=true\" interval=\"!long=60000\" timeout=\"!long=600000\"\n" +
  "                barrierAlignmentTimeout=\"!long=30000\" minPause=\"!long=500\"\n" +
  "                maxConcurrentCheckpoints=\"!int=1\" maxRetainedCheckpoints=\"!int=5\"\n" +
  "                maxConsecutiveCheckpointFailures=\"!int=3\"\n" +
  "                processingGuarantee=\"!enum:io.nop.stream.core.checkpoint.ProcessingGuarantee=STRICT_EXACTLY_ONCE\"\n" +
  "                storageType=\"!string=local\" jobId=\"string\" pipelineId=\"string\"\n" +
  "                jobTerminationMode=\"!enum:io.nop.stream.core.checkpoint.JobTerminationMode=CANCEL\"\n" +
  "                xdef:name=\"CheckpointConfigModel\">\n" +
  "        <storageConfig xdef:key-attr=\"key\" xdef:body-type=\"list\">\n" +
  "            <entry key=\"!string\" value=\"!string\" xdef:name=\"StorageConfigEntryModel\"/>\n" +
  "        </storageConfig>\n" +
  "    </checkpoint>\n" +
  "\n" +
  "    <!-- ==================== 组件注册表 ==================== -->\n" +
  "\n" +
  "    <!-- 窗口策略注册表 -->\n" +
  "    <windowingStrategies xdef:key-attr=\"strategyId\" xdef:body-type=\"list\">\n" +
  "        <strategy strategyId=\"!string\" windowFnId=\"!string\" duration=\"string\" triggerId=\"string\"\n" +
  "                  evictorId=\"string\" earlyResultsPeriod=\"string\"\n" +
  "                  allowedLateness=\"!long=0\"\n" +
  "                  maxDelay=\"long\"\n" +
  "                  accumulationMode=\"!enum:io.nop.stream.core.windowing.AccumulationMode=DISCARDING\"\n" +
  "                  emit=\"!enum:io.nop.stream.core.windowing.StreamEmitMode=CLOSE\"\n" +
  "                  slide=\"string\"\n" +
  "                  xdef:name=\"WindowingStrategyModel\" xdef:unique-attr=\"strategyId\">\n" +
  "            <description>string</description>\n" +
  "        </strategy>\n" +
  "    </windowingStrategies>\n" +
  "\n" +
  "    <!-- WI8c: 参数化聚合注册表——entry 是纯参数描述符（fnId + 取值表达式），\n" +
  "         稳定 ID 供 <aggregate aggregatorRef> 引用；累加语义由聚合求值器提供，\n" +
  "         与 windowingStrategies 同构。schemaId 可选：声明时按该 schema 解析列类型\n" +
  "         供参数类型校验。 -->\n" +
  "    <aggregators xdef:key-attr=\"aggregatorId\" xdef:body-type=\"list\">\n" +
  "        <aggregator aggregatorId=\"!string\" fnId=\"!string\" expr=\"string\" schemaId=\"string\"\n" +
  "                    xdef:name=\"StreamAggregatorModel\" xdef:unique-attr=\"aggregatorId\">\n" +
  "            <description>string</description>\n" +
  "        </aggregator>\n" +
  "    </aggregators>\n" +
  "\n" +
  "    <!-- WI8d: 参数化 join 注册表——entry 是纯声明描述符（joinType + 双键集 +\n" +
  "         可选窗口策略），稳定 ID 供 <join joinRef> 引用；运行时求值由 WI13 的\n" +
  "         buildJoin 承接，本声明面只承载构建期校验。多 key 用逗号分隔。timeout\n" +
  "         为窗口 join 的超时窗口（duration 格式），仅与 windowStrategyRef 同用。\n" +
  "         WI27: leftTimeout/rightTimeout 为非对称宽限（duration 格式，恰一或双声明，\n" +
  "         与 timeout 互斥；未声明侧缺省 0=窗口末即完成）。 -->\n" +
  "    <joins xdef:key-attr=\"joinId\" xdef:body-type=\"list\">\n" +
  "        <joinSpec joinId=\"!string\"\n" +
  "                  joinType=\"enum:io.nop.stream.core.model.JoinType\"\n" +
  "                  leftKeyExprs=\"string\" rightKeyExprs=\"string\"\n" +
  "                  windowStrategyRef=\"string\" timeout=\"string\"\n" +
  "                  leftTimeout=\"string\" rightTimeout=\"string\"\n" +
  "                  xdef:name=\"StreamJoinSpecModel\" xdef:unique-attr=\"joinId\">\n" +
  "            <description>string</description>\n" +
  "        </joinSpec>\n" +
  "    </joins>\n" +
  "\n" +
  "    <!-- 序列化器注册表 -->\n" +
  "    <coders xdef:key-attr=\"id\" xdef:body-type=\"list\">\n" +
  "        <coder id=\"!string\" className=\"!class-name\"\n" +
  "               xdef:name=\"CoderModel\" xdef:unique-attr=\"id\">\n" +
  "            <description>string</description>\n" +
  "        </coder>\n" +
  "    </coders>\n" +
  "\n" +
  "    <!-- Schema 注册表 -->\n" +
  "    <schemas xdef:key-attr=\"id\" xdef:body-type=\"list\">\n" +
  "        <schema id=\"!string\" xdef:name=\"StreamSchemaModel\" xdef:unique-attr=\"id\">\n" +
  "            <fields xdef:key-attr=\"name\" xdef:body-type=\"list\">\n" +
  "                <field name=\"!string\" type=\"!string\" nullable=\"boolean\" defaultValue=\"any\"\n" +
  "                       xdef:name=\"StreamSchemaFieldModel\"/>\n" +
  "            </fields>\n" +
  "        </schema>\n" +
  "    </schemas>\n" +
  "\n" +
  "    <!-- WI17 (plan 25 r2 B4): <sql> 是模型级生成器而非 transform——顶层元素，编译发生在\n" +
  "         builder.build() 的 buildTransforms 之前：SPI（ISqlStreamCompiler，nop-stream-flow\n" +
  "         定义，nop-stream-sql 提供实现）把 SQL 文本编译为完整流模型 XML，builder 解析回读并\n" +
  "         替换父模型内容。<sql> 必须是模型唯一内容（与其他 transforms/edges/registries 并存\n" +
  "         → fail-fast）。schema 为 SQL 面自带声明（D7 受管类型名九名闭集）；sinkBean 由编译器\n" +
  "         追加 sink 声明与边（产物自洽可执行）。 -->\n" +
  "    <!-- WI37/D11: emit 两档 emit=\"UPDATE|CLOSE\"（表面为枚举常量名大写——xdef 枚举字典校验按常量名\n" +
  "         精确匹配，与 accumulationMode 同一约定；2026-10-08 WI37 执行修正 F-1，原小写表述废止）——\n" +
  "         UPDATE 逐记录发射窗口更新（隐含 ACCUMULATING），CLOSE 维持窗口末单次发射；\n" +
  "         挂 <sql> 顶层属性，编译产物落 <strategy emit>（UPDATE 仅窗口聚合查询合法） -->\n" +
  "    <sql sinkBean=\"!string\" emit=\"!enum:io.nop.stream.core.windowing.StreamEmitMode=CLOSE\" xdef:name=\"StreamSqlModel\">\n" +
  "        <schemas xdef:key-attr=\"name\" xdef:body-type=\"list\">\n" +
  "            <!-- WI25/Q1 裁定：lateness 为时间列注解（Feldera LATENESS 形态子集化）——毫秒，仅 TUMBLE\n" +
  "             时间列生效（映射产物 strategy allowedLateness，D9 管线零运行时改动）；非时间列声明\n" +
  "             与无 strategy 路径声明构建期 fail-fast -->\n" +
  "    <field xdef:ref=\"StreamSqlFieldModel\"/>\n" +
  "        </schemas>\n" +
  "        <source>string</source>\n" +
  "    </sql>\n" +
  "\n" +
  "    <!-- 运行环境注册表（支持多环境配置） -->\n" +
  "    <environments xdef:key-attr=\"name\" xdef:body-type=\"list\">\n" +
  "        <environment name=\"!string\"\n" +
  "                     deploymentMode=\"enum:io.nop.stream.core.execution.DeploymentMode\"\n" +
  "                     xdef:name=\"StreamEnvironmentModel\" xdef:unique-attr=\"name\">\n" +
  "            <description>string</description>\n" +
  "        </environment>\n" +
  "    </environments>\n" +
  "\n" +
  "    <!-- WI12（plan 2358）：<streams> 注册表已移除——「命名流跨算子引用」无任何\n" +
  "         消费点（图模型 transforms+edges 已完整表达数据流），schema 面随裁定删除。 -->\n" +
  "    <!-- 需求声明：运行时必须满足的能力集合 -->\n" +
  "    <requirements xdef:body-type=\"list\">\n" +
  "        <requirement value=\"enum:io.nop.stream.core.model.StreamRequirement\" xdef:name=\"StreamRequirementModel\"/>\n" +
  "    </requirements>\n" +
  "\n" +
  "    <!-- Checkpoint 参与者：声明需要参与 checkpoint 的算子 ID -->\n" +
  "    <checkpointParticipants xdef:body-type=\"list\">\n" +
  "        <participant value=\"!string\" xdef:name=\"CheckpointParticipantRefModel\"/>\n" +
  "    </checkpointParticipants>\n" +
  "\n" +
  "    <!-- ==================== 转换节点（DAG 顶点） ==================== -->\n" +
  "\n" +
  "    <!-- 公共基础类型：所有转换节点共享的属性 -->\n" +
  "    <!-- WI8 DSL v2：as 声明输出命名流（边 id = 数据通道身份），input 绑定输入\n" +
  "         命名流——显式 DAG 绑定，不依赖位置性边序（stream-dsl-design §2/§3.1） -->\n" +
  "    <xdef:define xdef:name=\"StreamTransformModel\"\n" +
  "                 id=\"!string\" name=\"string\" bean=\"bean-name\" parallelism=\"int\"\n" +
  "                 as=\"string\" input=\"string\">\n" +
  "        <description>string</description>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <!-- U2：SQL 面自带 schema 列声明（<sql>/<sqlTransform> 共用 define——\n" +
  "         原 <sql> 内联定义提级，类名不变） -->\n" +
  "    <xdef:define xdef:name=\"StreamSqlFieldModel\" name=\"!string\" type=\"!string\" lateness=\"long\"/>\n" +
  "\n" +
  "    <transforms xdef:key-attr=\"id\" xdef:body-type=\"list\" xdef:bean-sub-type-prop=\"type\"\n" +
  "                xdef:bean-child-name=\"transform\" xdef:bean-body-type=\"List&lt;io.nop.stream.flow.model.StreamTransformModel>\">\n" +
  "\n" +
  "        <!-- Source 节点：实现 SourceFunction 接口。U3/deferred-unlock：rateLimitRowsPerSecond/\n" +
  "             rateLimitBytesPerSecond 声明作业级限速（引擎 SourceRateLimiter 令牌桶，与 connector\n" +
  "             参数面独立——任意 bean/xpl 源可达；负值构建期 typed reject；0=不限，不包装）。\n" +
  "             U4/deferred-unlock：tableId 声明表身份（可选）——源记录在发射点盖\n" +
  "             withChangeMetadata(INSERT, tableId)；值自带 ChangeSemanticView 时以值为准；\n" +
  "             空/缺省=未声明 -->\n" +
  "        <source maxParallelism=\"!int=0\"\n" +
  "                consistencyCapability=\"!enum:io.nop.stream.core.common.functions.source.SourceConsistencyCapability=AT_LEAST_ONCE\"\n" +
  "                rateLimitRowsPerSecond=\"!long=0\"\n" +
  "                rateLimitBytesPerSecond=\"!long=0\"\n" +
  "                tableId=\"string\"\n" +
  "                xdef:name=\"StreamSourceModel\" xdef:ref=\"StreamTransformModel\">\n" +
  "            <outputType>generic-type</outputType>\n" +
  "            <source>xpl-fn:(ctx)=>void</source>\n" +
  "            <!-- WI8 DSL v2：连接器体统一为 <script>（与 <source> 同一 xpl 函数语义，\n" +
  "                 两者互斥；normalize 归一到同一引用面） -->\n" +
  "            <script>xpl-fn:(ctx)=>void</script>\n" +
  "            <params xdef:key-attr=\"name\" xdef:body-type=\"list\">\n" +
  "                <param name=\"!var-name\" type=\"generic-type\" defaultValue=\"any\"\n" +
  "                       xdef:name=\"StreamParamModel\"/>\n" +
  "            </params>\n" +
  "        </source>\n" +
  "\n" +
  "        <!-- TimestampsAndWatermarks 节点：事件时间分配 -->\n" +
  "        <timestampsAndWatermarks watermarkStrategyBean=\"bean-name\"\n" +
  "                                  watermarkInterval=\"!long=200\"\n" +
  "                                  xdef:name=\"StreamTimestampsAndWatermarksModel\" xdef:ref=\"StreamTransformModel\">\n" +
  "            <timestampAssigner>xpl-fn:(event:any,recordTimestamp:long)=>long</timestampAssigner>\n" +
  "            <watermarkGenerator>xpl-fn:(event:any,eventTimestamp:long,output:any)=>void</watermarkGenerator>\n" +
  "        </timestampsAndWatermarks>\n" +
  "\n" +
  "        <!-- Map 节点：实现 MapFunction 接口 -->\n" +
  "        <map xdef:name=\"StreamMapModel\" xdef:ref=\"StreamTransformModel\">\n" +
  "            <source>xpl-fn:(event)=>any</source>\n" +
  "        </map>\n" +
  "\n" +
  "        <!-- FlatMap 节点：实现 FlatMapFunction 接口 -->\n" +
  "        <flatMap xdef:name=\"StreamFlatMapModel\" xdef:ref=\"StreamTransformModel\">\n" +
  "            <source>xpl-fn:(event,out)=>void</source>\n" +
  "        </flatMap>\n" +
  "\n" +
  "        <!-- Filter 节点：实现 FilterFunction 接口 -->\n" +
  "        <filter xdef:name=\"StreamFilterModel\" xdef:ref=\"StreamTransformModel\">\n" +
  "            <source>xpl-fn:(event)=>boolean</source>\n" +
  "        </filter>\n" +
  "\n" +
  "        <!-- KeyBy 节点：分区 -->\n" +
  "        <keyBy keyExpr=\"!expr\" xdef:name=\"StreamKeyByModel\" xdef:ref=\"StreamTransformModel\"/>\n" +
  "\n" +
  "        <!-- Window 节点：窗口。WI10：lateData 声明迟到数据侧输出 tag（可选）——\n" +
  "             迟到记录（ts+allowedLateness <= wm 的 skipped 记录）经该 tag 通道发往\n" +
  "             下游顶点；消费协议 <edge from=\"<窗口的 aggregate/reduce 宿主节点>\"\n" +
  "             to=\"<transform>\" outputTag=\"<tag>\">，pairing 校验由\n" +
  "             validateSideOutputDeclarations 前移把关。 -->\n" +
  "        <window strategyRef=\"!string\" lateData=\"string\" xdef:name=\"StreamWindowModel\" xdef:ref=\"StreamTransformModel\">\n" +
  "            <allowedLateness>long</allowedLateness>\n" +
  "            <triggerId>string</triggerId>\n" +
  "            <evictorId>string</evictorId>\n" +
  "            <earlyResultsPeriod>string</earlyResultsPeriod>\n" +
  "        </window>\n" +
  "\n" +
  "        <!-- Aggregate 节点：实现 AggregateFunction 接口。WI8c：bean 与 aggregatorRef\n" +
  "             恰好其一（并存或双缺构建期 fail-fast）；aggregatorRef 引用 <aggregators>\n" +
  "             注册表 entry，累加语义由聚合求值器提供。 -->\n" +
  "        <aggregate aggregatorRef=\"string\" xdef:name=\"StreamAggregateModel\" xdef:ref=\"StreamTransformModel\"/>\n" +
  "\n" +
  "        <!-- Join 节点：等值 join 声明（WI8d）。joinRef 引用 <joins> 注册表 entry；\n" +
  "             上游恰两条边（left/right）。仅声明与构造期校验，运行时由 WI13 buildJoin 承接。 -->\n" +
  "        <join joinRef=\"!string\" xdef:name=\"StreamJoinModel\" xdef:ref=\"StreamTransformModel\"/>\n" +
  "\n" +
  "        <!-- Reduce 节点：实现 ReduceFunction 接口 -->\n" +
  "        <reduce xdef:name=\"StreamReduceModel\" xdef:ref=\"StreamTransformModel\">\n" +
  "            <source>xpl-fn:(a,b)=>any</source>\n" +
  "        </reduce>\n" +
  "\n" +
  "        <!-- Process 节点：通用处理 -->\n" +
  "        <process xdef:name=\"StreamProcessModel\" xdef:ref=\"StreamTransformModel\"/>\n" +
  "\n" +
  "        <!-- CEP 节点：复杂事件处理 -->\n" +
  "        <!-- WI8 DSL v2：单 pattern（patternRef，向后兼容）或多 pattern 多输出\n" +
  "             （pattern 子声明，每个 pattern 经 as= 输出独立命名流——共享上游链，\n" +
  "             不复制 source/keyBy 链；stream-dsl-design §3.3）。两种形态互斥 -->\n" +
  "        <cep patternRef=\"string\" xdef:name=\"StreamCepModel\" xdef:ref=\"StreamTransformModel\">\n" +
  "            <patterns xdef:key-attr=\"name\" xdef:body-type=\"list\">\n" +
  "                <pattern name=\"!xml-name\" as=\"!string\" bean=\"bean-name\"\n" +
  "                         xdef:name=\"StreamCepPatternModel\"/>\n" +
  "            </patterns>\n" +
  "        </cep>\n" +
  "\n" +
  "        <!-- Sink 节点：实现 SinkFunction 接口 -->\n" +
  "        <sink maxParallelism=\"!int=0\"\n" +
  "              consistencyCapability=\"!enum:io.nop.stream.core.common.functions.sink.SinkConsistencyCapability=AT_LEAST_ONCE\"\n" +
  "              xdef:name=\"StreamSinkModel\" xdef:ref=\"StreamTransformModel\">\n" +
  "            <inputType>generic-type</inputType>\n" +
  "            <source>xpl-fn:(event)=>void</source>\n" +
  "            <params xdef:key-attr=\"name\" xdef:body-type=\"list\">\n" +
  "                <param xdef:ref=\"StreamParamModel\"/>\n" +
  "            </params>\n" +
  "        </sink>\n" +
  "\n" +
  "        <!-- Union 节点：合并多条流 -->\n" +
  "        <union xdef:name=\"StreamUnionModel\" xdef:ref=\"StreamTransformModel\"/>\n" +
  "\n" +
  "        <!-- SideOutput 节点：侧输出 -->\n" +
  "        <sideOutput tag=\"!string\" condition=\"expr\"\n" +
  "                     xdef:name=\"StreamSideOutputModel\" xdef:ref=\"StreamTransformModel\"/>\n" +
  "\n" +
  "        <!-- 自定义算子节点 -->\n" +
  "        <custom customType=\"!xml-name\" xdef:name=\"StreamCustomModel\" xdef:ref=\"StreamTransformModel\">\n" +
  "            <source>xpl-fn:(event:any)=>any</source>\n" +
  "            <params xdef:key-attr=\"name\" xdef:body-type=\"list\">\n" +
  "                <param xdef:ref=\"StreamParamModel\"/>\n" +
  "            </params>\n" +
  "        </custom>\n" +
  "\n" +
  "        <!-- U2/deferred-unlock（owner 2026-10-10 解除 WI16 transform 形态延期）：transform 级\n" +
  "             SQL 声明面。<sqlTransform> 是图中单入（入度恰一，入边须 FORWARD 无 outputTag）\n" +
  "             多出（fan-out 合法）的 SQL 变换顶点：EQL 编译产物为完整 <stream> 模型形态的\n" +
  "             片段（FROM 表 source 顶点 id 恒为保留常量 sqlTransformEntry、无 sink），构建期由\n" +
  "             StreamModelDslBuilder 剥离 entry、改名去重后拼接进图。与顶层 <sql> 的边界：\n" +
  "             顶层是 model generator（必须为模型唯一内容、产物含 sink 并替换全部内容），\n" +
  "             本顶点只承载一个变换子链，可与既有 transforms/registries 共存。emit 语义同\n" +
  "             顶层（UPDATE 仅窗口聚合查询合法）；join/UNION 多 source 形态不支持（fail-fast）。 -->\n" +
  "        <sqlTransform emit=\"!enum:io.nop.stream.core.windowing.StreamEmitMode=CLOSE\" xdef:name=\"StreamSqlTransformModel\" xdef:ref=\"StreamTransformModel\">\n" +
  "            <schemas xdef:key-attr=\"name\" xdef:body-type=\"list\">\n" +
  "                <field xdef:ref=\"StreamSqlFieldModel\"/>\n" +
  "            </schemas>\n" +
  "            <source>string</source>\n" +
  "        </sqlTransform>\n" +
  "\n" +
  "    </transforms>\n" +
  "\n" +
  "    <!-- ==================== 边（DAG 边，数据流向） ==================== -->\n" +
  "\n" +
  "    <edges xdef:key-attr=\"id\" xdef:body-type=\"list\">\n" +
  "        <!-- WI7（graph-ir roadmap）：schema 引用 <schemas>/<schema id> 注册表 entry——\n" +
  "             可选声明；声明后与相邻边（同顶点的另一侧）在构建期做字段兼容性校验\n" +
  "             「有 schema 才校验」（StreamEdgeSchemaValidator，typed fail-fast 带定位）；\n" +
  "             不入 IR 执行面（校验期关注点，非运行时数据）；校验在 DSL 构建面（xdef 解析后的\n" +
  "             bean model 可得处）执行，按原始声明边配对——keyBy 摊平派生边不参与校验面。\n" +
  "             演进约束：若未来 schema 声明参与状态布局推导（如按边 schema 生成 valueSchema），\n" +
  "             则升格为结构面，必须进入 GraphIRFingerprint hash face 并升位 ir-fp 版本。 -->\n" +
  "        <edge id=\"!string\" from=\"!string\" to=\"!string\"\n" +
  "              partition=\"!enum:io.nop.stream.core.execution.plan.PartitionPolicy=FORWARD\"\n" +
  "              keyExpr=\"expr\"\n" +
  "              side=\"string\"\n" +
  "              outputTag=\"string\"\n" +
  "              schema=\"string\"\n" +
  "              flowControlPolicy=\"enum:io.nop.stream.core.execution.flow.FlowControlPolicy\"\n" +
  "              queueCapacity=\"int\" receiveWindow=\"int\" packetSize=\"int\"\n" +
  "              xdef:name=\"StreamEdgeModel\">\n" +
  "            <name>string</name>\n" +
  "            <!-- Plan 2648: join side binding — on an edge whose `to` is a <join>\n" +
  "                 node, `side` explicitly binds the edge as the join's left/right\n" +
  "                 input (leftKeyExprs/rightKeyExprs follow this binding). Required\n" +
  "                 on both edges into a join; the normalizer writes it into the IR\n" +
  "                 join params (leftInput/rightInput) and rewriteJoin dispatches by\n" +
  "                 it. Declaration order is NOT the join side contract (IR streams\n" +
  "                 are canonically id-sorted). -->\n" +
  "        </edge>\n" +
  "    </edges>\n" +
  "\n" +
  "    <!-- ==================== 侧输入（Side Input，流间引用） ==================== -->\n" +
  "\n" +
  "    <!-- WI11（plan 2357，WI0(c) 裁定语义）：有限维表构建期只读快照注入——\n" +
  "         from 是 bean id（类型 java.util.function.Supplier<Map<String,Object>>），\n" +
  "         builder 构建期调用 get() 一次物化快照并冻结（低频更新=重启作业刷新）；\n" +
  "         to 是消费 transform 的 id，仅限 map/filter/flatMap 的 xpl-fn 形态（bean\n" +
  "         形态 typed 拒绝——绑定无法注入 IoC 装配的函数）；消费端 xpl 体经\n" +
  "         sideInputs 绑定变量访问（key=sideInput id）。broadcast 是注入方式标记：\n" +
  "         仅支持 true（快照复制到所有并行实例）；xdef 默认值 false 为历史遗留、\n" +
  "         现 typed 拒绝。无流式广播、无 BroadcastState（vision §七 #G36）。 -->\n" +
  "    <sideInputs xdef:key-attr=\"id\" xdef:body-type=\"list\">\n" +
  "        <sideInput id=\"!string\" from=\"!string\" to=\"!string\"\n" +
  "                    broadcast=\"!boolean=false\"\n" +
  "                    xdef:name=\"StreamSideInputModel\">\n" +
  "            <description>string</description>\n" +
  "        </sideInput>\n" +
  "    </sideInputs>\n" +
  "\n" +
  "    <!-- ==================== CEP 模式定义（引用 pattern.xdef） ==================== -->\n" +
  "\n" +
  "    <patterns xdef:key-attr=\"name\" xdef:body-type=\"list\">\n" +
  "        <pattern name=\"!xml-name\" xdef:ref=\"pattern.xdef\"/>\n" +
  "    </patterns>\n" +
  "\n" +
  "    <!-- ==================== 生命周期回调 ==================== -->\n" +
  "\n" +
  "    <onStart>xpl-fn:(streamCtx)=>void</onStart>\n" +
  "    <onEnd>xpl-fn:(streamCtx,err)=>void</onEnd>\n" +
  "    <onError>xpl-fn:(streamCtx,err)=>void</onError>\n" +
  "\n" +
  "</stream>\n" +
  ""

///|
///文本常量 xdef_text_124
let xdef_text_124 : String = "<table-validator x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "                 xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "                 xdef:name=\"TableValidatorModel\">\n" +
  "\n" +
  "    <description>string</description>\n" +
  "\n" +
  "    <columns xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <column name=\"!string\" displayName=\"string\" type=\"generic-type\"\n" +
  "                domain=\"string\" mandatory=\"!boolean=false\"\n" +
  "                xdef:name=\"TableColumnMeta\">\n" +
  "            <schema xdef:ref=\"/nop/schema/schema/schema.xdef\"/>\n" +
  "        </column>\n" +
  "    </columns>\n" +
  "\n" +
  "    <rowValidators xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <validator id=\"!string\" xdef:ref=\"/nop/schema/validator.xdef\"/>\n" +
  "    </rowValidators>\n" +
  "\n" +
  "    <statChecks xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <check id=\"!string\" column=\"!string\" errorCode=\"!string\"\n" +
  "               severity=\"!int=0\" errorDescription=\"string\"\n" +
  "               xdef:name=\"TableStatCheckModel\">\n" +
  "            <statExpr>xpl-fn:(stat,table)=>any</statExpr>\n" +
  "            <between min=\"double\" max=\"double\"/>\n" +
  "            <ge value=\"double\"/>\n" +
  "            <le value=\"double\"/>\n" +
  "            <gt value=\"double\"/>\n" +
  "            <lt value=\"double\"/>\n" +
  "            <condition>filter-bean</condition>\n" +
  "            <errorParams xdef:body-type=\"map\">\n" +
  "                <param name=\"!string\" value=\"string\"/>\n" +
  "            </errorParams>\n" +
  "        </check>\n" +
  "    </statChecks>\n" +
  "\n" +
  "    <tableChecks xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <check id=\"!string\" errorCode=\"!string\" severity=\"!int=0\"\n" +
  "               errorDescription=\"string\"\n" +
  "               xdef:name=\"TableGlobalCheckModel\">\n" +
  "            <rowCount min=\"int\" max=\"int\"/>\n" +
  "            <columnCount min=\"int\" max=\"int\"/>\n" +
  "            <condition>filter-bean</condition>\n" +
  "            <errorParams xdef:body-type=\"map\">\n" +
  "                <param name=\"!string\" value=\"string\"/>\n" +
  "            </errorParams>\n" +
  "        </check>\n" +
  "    </tableChecks>\n" +
  "\n" +
  "    <beforeValidate>xpl</beforeValidate>\n" +
  "    <afterValidate>xpl</afterValidate>\n" +
  "</table-validator>\n" +
  ""

///|
///文本常量 xdef_text_125
let xdef_text_125 : String = "<!--\n" +
  "@concurrency 并行执行chunk循环的线程数。设置executor时chunk任务提交到该线程池执行；未设置executor时兜底提交到平台共享cached线程池执行（池宽上界由配置项nop.commons.concurrent.cached-pool.maxPoolSize控制，缺省200，达界提交报错nop.err.commons.concurrent.cached-pool-saturated），并非串行执行。concurrency与fetchThreadCount超过配置项nop.batch.max-concurrency-cap（缺省200）时任务装配期报错（nop.err.batch.concurrency-exceeds-cap）\n" +
  "@retryOneByOne 重试的时候是否逐个重试，还是一整批重试\n" +
  "@singleMode表示批量读取数据，然后逐条处理、消费，而不是批量消费。\n" +
  "@rateLimit 每秒最多处理多少条记录\n" +
  "@jitterRatio 多线程执行时，如果每个线程处理的batchSize都相同，则可能导致同时读取数据库和同时写数据库，产生资源征用。 通过设置一个随机比例，将每个线程处理的batchSize动态调整为originalBatchSize * (1\n" +
  "                   + jitterRatio * random)， 使得每个线程的每个批次的负载随机化，从而破坏潜在的同步效应。\n" +
  "-->\n" +
  "<batch taskName=\"string\" taskVersion=\"long\" batchSize=\"!int\" concurrency=\"!int=0\" retryOneByOne=\"boolean=false\"\n" +
  "       singleMode=\"boolean=false\" singleSession=\"boolean\" saveState=\"boolean\"\n" +
  "       transactionScope=\"enum:io.nop.batch.core.BatchTransactionScope\"\n" +
  "       rateLimit=\"double\" jitterRatio=\"double\" allowStartIfComplete=\"boolean\" startLimit=\"!int=0\"\n" +
  "       useBatchRequestGenerator=\"!boolean=false\" xdef:ref=\"BatchListenersModel\"\n" +
  "       executor=\"bean-name\" xdef:name=\"BatchTaskModel\" xdef:bean-package=\"io.nop.batch.dsl.model\"\n" +
  "       asyncProcessor=\"boolean\" asyncProcessTimeout=\"duration\" snapshotBuilder=\"bean-name\"\n" +
  "       x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xdef:model-name-prop=\"taskName\" xdef:model-version-prop=\"taskVersion\"\n" +
  "       xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  ">\n" +
  "\n" +
  "    <param name=\"!var-name\" displayName=\"string\" xdef:name=\"BatchParamModel\" defaultValue=\"any\"\n" +
  "           type=\"generic-type\" mandatory=\"!boolean=false\" xdef:unique-attr=\"name\">\n" +
  "        <description>string</description>\n" +
  "        <schema xdef:ref=\"../schema/schema.xdef\"/>\n" +
  "    </param>\n" +
  "\n" +
  "    <!-- taskKey用于区分taskName相同的不同执行实例。同样的taskName+taskKey只允许执行一次 -->\n" +
  "    <taskKeyExpr>xpl-fn:(batchTaskCtx)=>string</taskKeyExpr>\n" +
  "\n" +
  "    <!--\n" +
  "    @onlySaveLastError 如果为true，则只保存最后一次执行失败的信息，否则保存所有执行失败的信息\n" +
  "    @recordKeyExpr 用于生成记录的唯一标识，用于判断记录是否已经处理过。如果recordKeyExpr为空，则认为所有记录都是新的。\n" +
  "    @recordInfoExpr 用于生成记录的附加信息，用于在历史记录表中保存。\n" +
  "    -->\n" +
  "    <historyStore bean=\"bean-name\" xdef:name=\"BatchHistoryStoreModel\"\n" +
  "                  onlySaveLastError=\"!boolean=false\">\n" +
  "        <recordKeyExpr>xpl-fn:(record)=>string</recordKeyExpr>\n" +
  "        <recordInfoExpr>xpl-fn:(record)=>any</recordInfoExpr>\n" +
  "    </historyStore>\n" +
  "\n" +
  "    <retryPolicy maxRetryCount=\"int\" retryDelay=\"int\" maxRetryDelay=\"int\" xdef:name=\"BatchRetryPolicyModel\"\n" +
  "                 exponentialDelay=\"boolean=true\" jitterRatio=\"double=0.3\">\n" +
  "        <exceptionFilter>xpl-fn:(err)=>boolean</exceptionFilter>\n" +
  "    </retryPolicy>\n" +
  "\n" +
  "    <loadRetryPolicy xdef:ref=\"BatchRetryPolicyModel\"/>\n" +
  "\n" +
  "    <skipPolicy maxSkipCount=\"long\" xdef:name=\"BatchSkipPolicyModel\">\n" +
  "        <exceptionFilter>xpl-fn:(err)=>boolean</exceptionFilter>\n" +
  "    </skipPolicy>\n" +
  "\n" +
  "    <inputSorter xdef:ref=\"/nop/schema/query/order-by.xdef\"/>\n" +
  "\n" +
  "    <xdef:define xdef:name=\"BatchListenersModel\">\n" +
  "        <onTaskBegin>xpl-fn:(batchTaskCtx)=>void</onTaskBegin>\n" +
  "        <onBeforeTaskEnd>xpl-fn:(batchTaskCtx)=>void</onBeforeTaskEnd>\n" +
  "        <onTaskEnd>xpl-fn:(batchTaskCtx,err)=>void</onTaskEnd>\n" +
  "\n" +
  "        <onChunkBegin>xpl-fn:(batchChunkCtx)=>void</onChunkBegin>\n" +
  "        <onBeforeChunkEnd>xpl-fn:(batchChunkCtx)=>void</onBeforeChunkEnd>\n" +
  "        <onChunkEnd>xpl-fn:(batchChunkCtx,err)=>void</onChunkEnd>\n" +
  "\n" +
  "        <onChunkTryBegin>xpl-fn:(items, batchChunkCtx)=>void</onChunkTryBegin>\n" +
  "        <onChunkTryEnd>xpl-fn:(batchChunkCtx, err)=>void</onChunkTryEnd>\n" +
  "\n" +
  "        <onLoadBegin>xpl-fn:(batchSize,batchChunkCtx)=>void</onLoadBegin>\n" +
  "        <onLoadEnd>xpl-fn:(batchChunkCtx, err)=>void</onLoadEnd>\n" +
  "\n" +
  "        <onConsumeBegin>xpl-fn:(items, batchChunkCtx)=>void</onConsumeBegin>\n" +
  "        <onConsumeEnd>xpl-fn:(batchChunkCtx, err)=>void</onConsumeEnd>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <!--\n" +
  "\n" +
  "    -->\n" +
  "    <loader bean=\"bean-name\" xdef:name=\"BatchLoaderModel\" aggregator=\"bean-name\" saveState=\"boolean\"\n" +
  "            xdef:ref=\"BatchListenersModel\" xdef:mandatory=\"true\">\n" +
  "\n" +
  "        <!-- 提供分区自动拆分能力 -->\n" +
  "        <dispatcher xdef:name=\"BatchLoaderDispatcherModel\"\n" +
  "                    fetchThreadCount=\"!int=0\" loadBatchSize=\"!int=100\" executor=\"bean-name\"\n" +
  "                    partitionIndexField=\"prop-path\">\n" +
  "            <!-- 如果没有指定partitionIndexField，可以执行代码动态计算得到partitionIndex -->\n" +
  "            <partitionFn>xpl-fn:(item,batchTaskCtx)=>int</partitionFn>\n" +
  "        </dispatcher>\n" +
  "\n" +
  "        <!--\n" +
  "        当resourceIO/newRecordInputProvider/fileModelPath都没有指定的时候，会使用CsvResourceIO\n" +
  "\n" +
  "        @filePath 用于定位数据文件。支持表达式，支持使用\u{24}{}引用变量\n" +
  "        @encoding 文件编码，缺省值为UTF-8\n" +
  "        @resourceLocator 用于定位filePath对应的数据文件。如果不指定，则使用ZipResourceLocator\n" +
  "        @resourceIO 指定resourceIO对应的bean的名称。用于读取数据文件，如果不指定，则使用newRecordInputProvider，或者根据fileModelPath自动生成\n" +
  "        @maxCount 读取的最大记录数，缺省值为-1，表示不限制\n" +
  "        @fileModelPath 文件模型路径。当没有指定resourceIO和newRecordInputProvider时，根据fileModelPath自动生成resourceIO\n" +
  "        -->\n" +
  "        <file-reader filePath=\"!t-expr\" xdef:name=\"BatchFileReaderModel\" encoding=\"t-expr\"\n" +
  "                     csvFormat=\"string\"\n" +
  "                     resourceLocator=\"bean-name\" resourceIO=\"bean-name\" maxCountExpr=\"expr\" fileModelPath=\"v-path\">\n" +
  "            <!-- 动态创建resourceIO -->\n" +
  "            <newRecordInputProvider>xpl</newRecordInputProvider>\n" +
  "\n" +
  "            <filter>xpl-fn:(item,batchTaskCtx)=>boolean</filter>\n" +
  "\n" +
  "            <!--\n" +
  "            仅当使用缺省的CsvResourceIO时会使用这里的配置，它用于指定从数据文件中导入哪些列，如果不指定，则导入所有列。假定数据文件的第一行是列名\n" +
  "            -->\n" +
  "            <headers>csv-list</headers>\n" +
  "            <headerLabels>csv-list</headerLabels>\n" +
  "            <headersNormalizer>xpl-fn:(headers,headerRows)=>List</headersNormalizer>\n" +
  "        </file-reader>\n" +
  "\n" +
  "        <excel-reader filePath=\"!t-expr\" xdef:name=\"BatchExcelReaderModel\" templatePath=\"v-path\" headerRowCount=\"int\"\n" +
  "                      dataSheetName=\"string\" headerSheetName=\"string\" trailerSheetName=\"string\"\n" +
  "                      maxCountExpr=\"expr\">\n" +
  "            <filter>xpl-fn:(item,batchTaskCtx)=>boolean</filter>\n" +
  "\n" +
  "            <headers>csv-list</headers>\n" +
  "            <headerLabels>csv-list</headerLabels>\n" +
  "            <headersNormalizer>xpl-fn:(headers,headerRows)=>List</headersNormalizer>\n" +
  "        </excel-reader>\n" +
  "\n" +
  "        <!--\n" +
  "        @partitionIndexField 实体上的分区标识。如果设置了这个字段，且IBatchTaskContext传入了partitionRange参数，则会自动追加分区过滤条件\n" +
  "        -->\n" +
  "        <orm-reader xdef:name=\"BatchOrmReaderModel\" batchLoadProps=\"csv-list\" partitionIndexField=\"prop-path\"\n" +
  "                    entityName=\"class-name\">\n" +
  "            <query>xpl-node</query>\n" +
  "        </orm-reader>\n" +
  "\n" +
  "        <jdbc-reader querySpace=\"string\" fetchSize=\"int\" sqlName=\"string\" maxRows=\"long\" maxFieldSize=\"int\"\n" +
  "                     queryTimeout=\"int\" partitionIndexField=\"prop-path\"\n" +
  "                     rowMapper=\"bean-name\" streaming=\"!boolean=false\" xdef:name=\"BatchJdbcReaderModel\">\n" +
  "            <sql>xpl-sql</sql>\n" +
  "            <query>xpl-node</query>\n" +
  "        </jdbc-reader>\n" +
  "\n" +
  "        <generator genModelPath=\"v-path\" xdef:name=\"BatchGeneratorModel\" totalCountExpr=\"!expr\"/>\n" +
  "\n" +
  "        <!-- reader读取到items集合之后会调用afterLoad回调函数对结果进行加工 -->\n" +
  "        <afterLoad>xpl-fn:(items, batchLoadCtx)=>void</afterLoad>\n" +
  "\n" +
  "        <source>xpl-fn:(batchSize,batchChunkCtx)=>List</source>\n" +
  "\n" +
  "        <provider>xpl-fn:(batchTaskCtx)=>any</provider>\n" +
  "\n" +
  "        <adapter>xpl-fn:(loader)=>any</adapter>\n" +
  "\n" +
  "    </loader>\n" +
  "\n" +
  "    <processor bean=\"bean-name\" name=\"!var-name\" order=\"!int=0\"\n" +
  "               xdef:unique-attr=\"name\" xdef:name=\"BatchProcessorModel\" xdef:ref=\"BatchListenersModel\">\n" +
  "        <filter>xpl-fn:(item,batchChunkCtx)=>boolean</filter>\n" +
  "        <source>xpl-fn:(item,consume,batchChunkCtx)=>void</source>\n" +
  "        <provider>xpl-fn:(batchTaskCtx)=>any</provider>\n" +
  "        <adapter>xpl-fn:(processor)=>any</adapter>\n" +
  "    </processor>\n" +
  "\n" +
  "    <!-- 选择每一个item所对应的consumer，返回tag列表。 -->\n" +
  "    <tagger bean=\"bean-name\" xdef:name=\"BatchTaggerModel\">\n" +
  "        <source>xpl-fn:(item,batchChunkCtx)=>Collection</source>\n" +
  "    </tagger>\n" +
  "\n" +
  "    <!--\n" +
  "    @forTag 用于匹配tagger所返回的标签。如果没有设置，则表示不受tagger匹配影响，总是消费item\n" +
  "    -->\n" +
  "    <consumer bean=\"bean-name\" name=\"!var-name\" order=\"!int=0\" forTag=\"string\"\n" +
  "              xdef:unique-attr=\"name\" xdef:name=\"BatchConsumerModel\" xdef:ref=\"BatchListenersModel\"\n" +
  "              aggregator=\"bean-name\" metaProvider=\"bean-name\">\n" +
  "        <filter>xpl-fn:(item,batchChunkCtx)=>boolean</filter>\n" +
  "\n" +
  "        <file-writer filePath=\"!t-expr\" xdef:name=\"BatchFileWriterModel\" encoding=\"t-expr\"\n" +
  "                     csvFormat=\"string\"\n" +
  "                     resourceLocator=\"bean-name\" resourceIO=\"bean-name\" fileModelPath=\"v-path\">\n" +
  "            <newRecordOutputProvider>xpl</newRecordOutputProvider>\n" +
  "            <headers>csv-list</headers>\n" +
  "            <headerLabels>csv-list</headerLabels>\n" +
  "        </file-writer>\n" +
  "\n" +
  "        <excel-writer filePath=\"!t-expr\" xdef:name=\"BatchExcelWriterModel\" templatePath=\"v-path\"\n" +
  "                      dataSheetName=\"string\" headerSheetName=\"string\" trailerSheetName=\"string\" headerRowCount=\"int\">\n" +
  "            <headers>csv-list</headers>\n" +
  "            <headerLabels>csv-list</headerLabels>\n" +
  "        </excel-writer>\n" +
  "\n" +
  "        <orm-writer entityName=\"!class-name\" xdef:name=\"BatchOrmWriterModel\" allowUpdate=\"!boolean=false\"\n" +
  "                    allowInsert=\"!boolean=true\">\n" +
  "            <keyFields>csv-set</keyFields>\n" +
  "        </orm-writer>\n" +
  "\n" +
  "        <jdbc-writer querySpace=\"string\" tableName=\"!string\" xdef:name=\"BatchJdbcWriterModel\"\n" +
  "                     allowUpdate=\"!boolean=false\"\n" +
  "                     allowInsert=\"!boolean=true\">\n" +
  "            <keyFields>csv-set</keyFields>\n" +
  "            <!--\n" +
  "             @stdSqlType SQL 类型，可选值：io.nop.commons.type.StdSqlType 枚举\n" +
  "             @stdDataType 数据类型，可选值：io.nop.commons.type.StdDataType 枚举\n" +
  "             -->\n" +
  "            <fields xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <field name=\"!string\" from=\"string\" stdSqlType=\"!std-sql-type\" stdDataType=\"std-data-type\"\n" +
  "                       xdef:name=\"BatchWriteFieldModel\"/>\n" +
  "            </fields>\n" +
  "        </jdbc-writer>\n" +
  "\n" +
  "        <!-- 实际写入之前执行transformer进行结构转换。实际保存的是返回的结果对象。如果transformer的返回值是null，则忽略这个条目 -->\n" +
  "        <transformer>xpl-fn:(item,batchChunkCtx)=>any</transformer>\n" +
  "\n" +
  "        <provider>xpl-fn:(batchTaskCtx)=>any</provider>\n" +
  "\n" +
  "        <source>xpl-fn:(items,batchChunkCtx)=>void</source>\n" +
  "\n" +
  "        <adapter>xpl-fn:(consumer)=>any</adapter>\n" +
  "    </consumer>\n" +
  "\n" +
  "</batch>"

///|
///文本常量 xdef_text_126
let xdef_text_126 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "\n" +
  "<!--\n" +
  "支持异步执行的轻量化任务引擎。持久化状态为可选特性，如果在步骤上配置了saveState，则可以从任意步骤中断并恢复执行。\n" +
  "\n" +
  "@firstStep 当graphMode为true时，第一个执行的步骤id\n" +
  "@useParentBeanContainer 如果设置为false，则任务只使用自身定义的beans，不使用IServiceContext中的beanContainer\n" +
  "-->\n" +
  "<task defaultSaveState=\"!boolean=false\" version=\"!long=0\" recordMetrics=\"!boolean=true\"\n" +
  "      restartable=\"!boolean=true\" graphMode=\"!boolean=false\" enterSteps=\"csv-set\" exitSteps=\"csv-set\"\n" +
  "      useParentBeanContainer=\"!boolean=false\" defaultUseParentScope=\"boolean\"\n" +
  "      x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      xdef:transformer-class=\"io.nop.xlang.xdsl.transformer.InOutNodeTransformer\"\n" +
  "      xdef:name=\"TaskFlowModel\" xdef:bean-package=\"io.nop.task.model\" xmlns:graphql=\"graphql\"\n" +
  "      xdef:ref=\"TaskStepsModel\" xdef:model-name-prop=\"name\" xdef:model-version-prop=\"version\"\n" +
  ">\n" +
  "    <import as=\"!var-name\" class=\"!class-name\" xdef:name=\"TaskImportModel\" xdef:unique-attr=\"as\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    设置task的访问权限\n" +
  "    -->\n" +
  "    <auth xdef:ref=\"../schema/auth.xdef\"/>\n" +
  "\n" +
  "    <beans xdef:ref=\"../beans.xdef\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    @disabled 如果设置为false，则此步骤会被跳过\n" +
  "    @allowFailure 抛出异常时会自动忽略，不会对外抛出异常\n" +
  "    -->\n" +
  "    <xdef:define xdef:name=\"TaskExecutableModel\" executor=\"bean-name\" returnType=\"generic-type\"\n" +
  "                 disabled=\"!boolean=false\" allowFailure=\"!boolean=false\"\n" +
  "                 displayName=\"string\" timeout=\"!long=0\" persistVars=\"csv-set\" catchInternalException=\"boolean\">\n" +
  "\n" +
  "        <description>string</description>\n" +
  "\n" +
  "        <meta>xjson</meta>\n" +
  "\n" +
  "        <!-- 可以根据动态设置的flag来决定是否执行本步骤\n" +
  "        @match 满足flag条件才执行本步骤\n" +
  "        @enable 设置flag，在子步骤范围内，这些flag有效\n" +
  "        @disable 删除flag, 在子步骤范围内，这些flag无效\n" +
  "        @rename 重命名flag。在子步骤范围内，flag被重命名为指定名称\n" +
  "        -->\n" +
  "        <flags match=\"flags-expr\" enable=\"word-set\" disable=\"word-set\" rename=\"string-map\" xdef:name=\"TaskFlagsModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        @persist [是否持久化保存] 标记为persist的变量会自动保存，支持中断后恢复执行。\n" +
  "        注意 input 缺省 persist=true（步骤输入一般来自上游、需要在恢复时重建），\n" +
  "        而 output 的 persist 见下方 output 节点说明，两者缺省值不同\n" +
  "        @secret 标记为敏感的属性在任务状态持久化序列化时被排除（DaoTaskStateStore 落库过滤，\n" +
  "        plan 2380 R1.14 脱敏契约）。注意：secret 属性不会持久化，中断恢复时该属性不可用\n" +
  "        -->\n" +
  "        <input name=\"!var-name\" displayName=\"string\" xdef:name=\"TaskInputModel\" defaultValue=\"any\"\n" +
  "               type=\"generic-type\" mandatory=\"!boolean=false\" role=\"string\" value=\"t-expr\" optional=\"!boolean=false\"\n" +
  "               xdef:unique-attr=\"name\" persist=\"!boolean=true\" fromTaskScope=\"!boolean=false\" dump=\"!boolean=false\"\n" +
  "               secret=\"!boolean=false\">\n" +
  "            <description>string</description>\n" +
  "            <schema xdef:ref=\"../schema/schema.xdef\"/>\n" +
  "            <source>xpl</source>\n" +
  "        </input>\n" +
  "\n" +
  "        <!--\n" +
  "        @persist 输出变量是否需要被持久化到数据库中。如果不设置持久化，则一旦中断任务则会丢失相应的输出变量。\n" +
  "        缺省为 false：输出一般可由步骤体重算，持久化开销大的输出才显式开启（与 input 的 persist=true 缺省不同）\n" +
  "        @exportAs 返回时会将output中的变量设置到parentScope中，一般情况下设置的变量名与output变量名相同。可以通过exportAs来改变这个变量名\n" +
  "        @toTaskScope 如果为true，则输出变量到整个task共享的scope中，否则输出到parentScope中\n" +
  "        -->\n" +
  "        <output name=\"!var-name\" displayName=\"string\" persist=\"!boolean=false\" value=\"t-expr\"\n" +
  "                xdef:name=\"TaskOutputModel\" toTaskScope=\"!boolean=false\" type=\"generic-type\"\n" +
  "                xdef:unique-attr=\"name\" exportAs=\"var-name\" roles=\"csv-set\" dump=\"!boolean=false\"\n" +
  "                secret=\"!boolean=false\">\n" +
  "            <description>string</description>\n" +
  "            <schema xdef:ref=\"../schema/schema.xdef\"/>\n" +
  "            <source>xpl</source>\n" +
  "        </output>\n" +
  "\n" +
  "        <onReload>xpl</onReload>\n" +
  "        <onEnter>xpl</onEnter>\n" +
  "\n" +
  "        <!--\n" +
  "        对taskStep进行增强，返回新的step\n" +
  "\n" +
  "        @order 按照从小到大的顺序排序。order更小的decorator会先被应用\n" +
  "        -->\n" +
  "        <decorator order=\"!int=100\" name=\"!string\" bean=\"bean-name\"\n" +
  "                   xdef:name=\"TaskDecoratorModel\" xdef:unique-attr=\"name\">\n" +
  "            <source>xpl</source>\n" +
  "        </decorator>\n" +
  "\n" +
  "        <!-- 不满足条件的时候将会自动跳过本步骤 -->\n" +
  "        <when>xpl-predicate</when>\n" +
  "\n" +
  "        <!-- 验证输入数据 -->\n" +
  "        <validator>xpl</validator>\n" +
  "\n" +
  "        <!-- 捕获异常后如果不抛出异常，则认为是成功执行，会执行output返回 -->\n" +
  "        <catch>xpl-fn:(exception,stepRt)=>any</catch>\n" +
  "\n" +
  "        <finally>xpl-fn:(exception,stepRt)=>any</finally>\n" +
  "\n" +
  "        <!--\n" +
  "          如果本步骤执行发生异常，则重试本步骤（retry 是步骤级装饰，不是重试整个task）。\n" +
  "        -->\n" +
  "        <retry maxRetryCount=\"!int=0\" retryDelay=\"!int=0\" maxRetryDelay=\"!int=0\"\n" +
  "               exponentialDelay=\"!boolean=true\" xdef:name=\"TaskRetryModel\">\n" +
  "            <!--\n" +
  "              上下文环境中存在exception变量，返回false表示异常不可被恢复，不能继续重试\n" +
  "            -->\n" +
  "            <exception-filter>xpl-fn:(exception)=>boolean</exception-filter>\n" +
  "        </retry>\n" +
  "\n" +
  "        <!--\n" +
  "         限制对同一个key的调用并发数不能超过指定值\n" +
  "        -->\n" +
  "        <throttle maxConcurrency=\"!int\" maxWait=\"!int\" keyExpr=\"expr\" global=\"!boolean=false\"\n" +
  "                  xdef:name=\"TaskThrottleModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "          限制对同一个key的调用速率不能超过指定值\n" +
  "        -->\n" +
  "        <rate-limit requestPerSecond=\"!double\" maxWait=\"!int\" keyExpr=\"expr\" global=\"!boolean=false\"\n" +
  "                    xdef:name=\"TaskRateLimitModel\"/>\n" +
  "\n" +
  "\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <!--\n" +
  "    @concurrent 指定本步骤的scope是否需要支持并发访问，如果是，则scope会使用ConcurrentHashMap，否则就使用普通的HashMap\n" +
  "    @runOnContext 指定本步骤中的操作都使用IContext.runOnContext来执行\n" +
  "    @next 本步骤执行完毕后缺省跳转到的步骤。如果没有指定，则缺省步骤为下一个兄弟节点\n" +
  "    @saveState 是否需要持久化状态用于失败后重新执行本步骤时的状态恢复\n" +
  "    @allowStartIfComplete 如果设置为false, 则重新执行时已经完成的步骤会被跳过\n" +
  "    @nextOnError 如果配置了nextOnError，则当内部抛出异常的时候会被自动包装为ErrorBean对象，并跳转到指定步骤。\n" +
  "    @waitSteps 图模式执行时，需要等待前置步骤执行完毕才能执行本步骤\n" +
  "    @sync 步骤执行时同步调用TaskStepReturn.sync()同步等待本步骤执行完毕，然后再继续执行下一步骤。缺省情况下会使用Promise异步等待。\n" +
  "    -->\n" +
  "    <xdef:define xdef:name=\"TaskStepModel\" xdef:ref=\"TaskExecutableModel\" concurrent=\"!boolean=false\"\n" +
  "                 tagSet=\"csv-set\" name=\"var-name\" sync=\"!boolean=false\" displayName=\"string\"\n" +
  "                 allowStartIfComplete=\"!boolean=false\" internal=\"!boolean=false\" errorName=\"var-name\"\n" +
  "                 runOnContext=\"!boolean=false\" waitSteps=\"csv-set\" waitErrorSteps=\"csv-set\"\n" +
  "                 graphql:operationType=\"string\" recordMetrics=\"!boolean=false\"\n" +
  "                 next=\"string\" nextOnError=\"string\" saveState=\"boolean\" useParentScope=\"boolean\">\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <!--\n" +
  "\n" +
  "    -->\n" +
  "    <xdef:define xdef:name=\"TaskStepsModel\" xdef:support-extends=\"true\"\n" +
  "                 xdef:ref=\"TaskStepModel\">\n" +
  "        <steps xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:bean-child-name=\"step\"\n" +
  "               xdef:bean-body-type=\"List&lt;io.nop.task.model.TaskStepModel>\" xdef:bean-sub-type-prop=\"type\">\n" +
  "\n" +
  "            <!-- 从BeanContainer中获取ITaskStep接口并执行 -->\n" +
  "            <simple name=\"!var-name\" bean=\"!bean-name\" xdef:ref=\"TaskStepModel\" xdef:name=\"SimpleTaskStepModel\"/>\n" +
  "\n" +
  "            <!--\n" +
  "              与xpl步骤相同，但是命名为step，减少AI大模型生成时的错误\n" +
  "             -->\n" +
  "            <step name=\"!var-name\" xdef:ref=\"TaskStepModel\" customType=\"xml-name\"\n" +
  "                  xdef:name=\"XplTaskStepModel\">\n" +
  "                <source>xpl</source>\n" +
  "            </step>\n" +
  "\n" +
  "            <!--\n" +
  "            执行xpl模板语言.\n" +
  "            【Deprecated】 使用step代替\n" +
  "            -->\n" +
  "            <xpl name=\"!var-name\" xdef:ref=\"XplTaskStepModel\"/>\n" +
  "\n" +
  "            <!-- 使用ScriptCompilerRegistry中注册的IScriptCompiler执行脚本语言  -->\n" +
  "            <script name=\"!var-name\" lang=\"!xml-name\" xdef:ref=\"TaskStepModel\"\n" +
  "                    xdef:name=\"ScriptTaskStepModel\">\n" +
  "                <source>string</source>\n" +
  "            </script>\n" +
  "\n" +
  "            <!--\n" +
  "            根据明确指定或者数据依赖关系推导得到的步骤依赖关系来确定步骤执行顺序\n" +
  "            -->\n" +
  "            <graph name=\"!var-name\" enterSteps=\"!csv-set\" exitSteps=\"!csv-set\"\n" +
  "                   xdef:ref=\"TaskStepsModel\" xdef:name=\"GraphTaskStepModel\"/>\n" +
  "\n" +
  "            <!--\n" +
  "            依次执行子步骤，一般情况下以最后一个步骤的返回值作为整体的返回值\n" +
  "            -->\n" +
  "            <sequential name=\"!var-name\" xdef:ref=\"TaskStepsModel\" xdef:name=\"SequentialTaskStepModel\"/>\n" +
  "\n" +
  "            <!-- 类似于Behavior Tree中的Selector机制，依次尝试每个步骤，遇到第一个具有非空返回值的步骤则返回，否则继续执行下一个 -->\n" +
  "            <selector name=\"!var-name\" xdef:ref=\"TaskStepsModel\" xdef:name=\"SelectorTaskStepModel\"/>\n" +
  "\n" +
  "            <!-- 并行执行所有子步骤 -->\n" +
  "            <parallel name=\"!var-name\" xdef:ref=\"TaskStepsModel\" xdef:name=\"ParallelTaskStepModel\"\n" +
  "                      joinType=\"enum:io.nop.commons.concurrent.AsyncJoinType\" autoCancelUnfinished=\"!boolean=true\">\n" +
  "                <!-- 对并行步骤执行结果进行汇总处理 -->\n" +
  "                <aggregator>xpl-fn:(aggResults)=>any</aggregator>\n" +
  "            </parallel>\n" +
  "\n" +
  "            <!--\n" +
  "            推出sequential或者loop\n" +
  "            -->\n" +
  "            <exit name=\"!var-name\" xdef:ref=\"TaskStepModel\" xdef:name=\"ExitTaskStepModel\">\n" +
  "                <source>xpl</source>\n" +
  "            </exit>\n" +
  "\n" +
  "            <!-- 退出整个工作流 -->\n" +
  "            <end name=\"!var-name\" xdef:ref=\"TaskStepModel\" xdef:name=\"EndTaskStepModel\">\n" +
  "                <source>xpl</source>\n" +
  "            </end>\n" +
  "\n" +
  "            <!--\n" +
  "              延迟执行后续step\n" +
  "            -->\n" +
  "            <delay name=\"!var-name\" delayMillisExpr=\"!expr\" xdef:ref=\"TaskStepModel\" xdef:name=\"DelayTaskStepModel\"/>\n" +
  "\n" +
  "            <!-- 调用Thread.sleep阻塞当前线程 -->\n" +
  "            <sleep name=\"!var-name\" sleepMillisExpr=\"!expr\" xdef:ref=\"TaskStepModel\" xdef:name=\"SleepTaskStepModel\"/>\n" +
  "\n" +
  "            <!--\n" +
  "            根据producer返回的集合数据，动态复制本步骤生成n个步骤实例，并行执行\n" +
  "            @varName 对应于fork时的producer产生的某个元素\n" +
  "            @indexName 对应于fork时的实例下标\n" +
  "            -->\n" +
  "            <fork name=\"!var-name\" varName=\"!var-name\" indexName=\"var-name\" xdef:ref=\"TaskStepsModel\"\n" +
  "                  xdef:name=\"ForkTaskStepModel\"\n" +
  "                  joinType=\"enum:io.nop.commons.concurrent.AsyncJoinType\" autoCancelUnfinished=\"!boolean=true\">\n" +
  "                <producer>xpl</producer>\n" +
  "                <!-- 对并行步骤执行结果进行汇总处理 -->\n" +
  "                <aggregator>xpl-fn:(aggResults)=>any</aggregator>\n" +
  "            </fork>\n" +
  "\n" +
  "            <fork-n name=\"!var-name\" indexName=\"var-name\" countExpr=\"!expr\" xdef:ref=\"TaskStepsModel\"\n" +
  "                    xdef:name=\"ForkNTaskStepModel\"\n" +
  "                    joinType=\"enum:io.nop.commons.concurrent.AsyncJoinType\" autoCancelUnfinished=\"!boolean=true\">\n" +
  "                <!-- 对并行步骤执行结果进行汇总处理 -->\n" +
  "                <aggregator>xpl-fn:(aggResults)=>any</aggregator>\n" +
  "            </fork-n>\n" +
  "\n" +
  "            <!--\n" +
  "            执行指定bean上的指定方法\n" +
  "            -->\n" +
  "            <invoke name=\"!var-name\" bean=\"!bean-name\" method=\"!var-name\" xdef:ref=\"TaskStepModel\"\n" +
  "                    xdef:name=\"InvokeTaskStepModel\">\n" +
  "            </invoke>\n" +
  "\n" +
  "            <invoke-static name=\"!var-name\" method=\"!method-ref\" xdef:ref=\"TaskStepModel\"\n" +
  "                           xdef:name=\"InvokeStaticTaskStepModel\"/>\n" +
  "\n" +
  "            <!--\n" +
  "            类似于for循环语句，不断执行body\n" +
  "            -->\n" +
  "            <loop name=\"!var-name\" xdef:ref=\"TaskStepsModel\" xdef:name=\"LoopTaskStepModel\"\n" +
  "                  indexName=\"var-name\" varName=\"var-name\" itemsExpr=\"!expr\" maxCount=\"!int=0\" varType=\"generic-type\">\n" +
  "                <!-- 每次执行前检查 -->\n" +
  "                <while>xpl-predicate</while>\n" +
  "\n" +
  "                <!-- 每次执行后检查 -->\n" +
  "                <until>xpl-predicate</until>\n" +
  "            </loop>\n" +
  "\n" +
  "            <loop-n name=\"!var-name\" xdef:ref=\"TaskStepsModel\" varName=\"var-name\" indexName=\"var-name\"\n" +
  "                    xdef:name=\"LoopNTaskStepModel\" beginExpr=\"!expr\" endExpr=\"!expr\" stepExpr=\"expr\">\n" +
  "            </loop-n>\n" +
  "\n" +
  "            <!--\n" +
  "            类似于switch语句。根据decider的返回结果动态选择执行哪个分支\n" +
  "            -->\n" +
  "            <choose name=\"!var-name\" xdef:ref=\"TaskStepModel\" xdef:name=\"ChooseTaskStepModel\">\n" +
  "                <decider>xpl</decider>\n" +
  "\n" +
  "                <!--\n" +
  "                 @match 用于匹配decider返回的值\n" +
  "                 -->\n" +
  "                <case match=\"!string\" to=\"var-name\" xdef:unique-attr=\"match\"\n" +
  "                      xdef:name=\"TaskChooseCaseModel\" xdef:ref=\"TaskStepsModel\"/>\n" +
  "\n" +
  "                <otherwise to=\"var-name\" xdef:ref=\"TaskStepsModel\" xdef:name=\"TaskChooseOtherwiseModel\"/>\n" +
  "            </choose>\n" +
  "\n" +
  "            <if name=\"!var-name\" xdef:ref=\"TaskStepModel\" xdef:name=\"IfTaskStepModel\">\n" +
  "                <condition>xpl-predicate</condition>\n" +
  "                <then xdef:name=\"IfThenTaskStepModel\" xdef:ref=\"TaskStepsModel\"/>\n" +
  "                <else xdef:name=\"IfElseTaskStepModel\" xdef:ref=\"TaskStepsModel\"/>\n" +
  "            </if>\n" +
  "\n" +
  "            <!-- 调用子任务 -->\n" +
  "            <call-task name=\"!var-name\" taskName=\"string\" taskVersion=\"long\" taskModelPath=\"v-path\"\n" +
  "                       xdef:ref=\"TaskStepModel\" xdef:name=\"CallTaskStepModel\"/>\n" +
  "\n" +
  "            <!--\n" +
  "            调用task step步骤定义库中的某个指定步骤。步骤定义库的基本结构与task相同，只是没有执行能力\n" +
  "            -->\n" +
  "            <call-step name=\"!var-name\" libName=\"string\" libVersion=\"long\" libModelPath=\"v-path\" stepName=\"!var-name\"\n" +
  "                       xdef:ref=\"TaskStepModel\" xdef:name=\"CallStepTaskStepModel\"/>\n" +
  "\n" +
  "            <!--\n" +
  "              挂起当前任务，等待手工触发继续执行\n" +
  "            -->\n" +
  "            <suspend name=\"!var-name\" xdef:ref=\"TaskStepModel\" xdef:name=\"SuspendTaskStepModel\">\n" +
  "                <resume-when>xpl-predicate</resume-when>\n" +
  "            </suspend>\n" +
  "\n" +
  "            <!--\n" +
  "            【Deprecated】 使用step代替\n" +
  "            -->\n" +
  "            <custom name=\"!var-name\" customType=\"!xml-name\" xdef:ref=\"TaskStepModel\"\n" +
  "                    xdef:name=\"CustomTaskStepModel\"/>\n" +
  "\n" +
  "        </steps>\n" +
  "    </xdef:define>\n" +
  "</task>"

///|
///文本常量 xdef_text_127
let xdef_text_127 : String = "<!--\n" +
  "@severity 值越大严重性越高\n" +
  "@fatalSeverity 当exception的severity大于等于fatalSeverity的时候会立刻中断，抛出异常。否则会收集所有异常信息，最后统一抛出\n" +
  "@checkLibPath 在condition段以及check段中可以使用的判断标签\n" +
  "@obj 待验证的对象的构造表达式。例如 obj=\"\u{24}{entity}\"\n" +
  "-->\n" +
  "<validator xdef:bean-package=\"io.nop.core.model.validator\" xdef:name=\"ValidatorModel\"\n" +
  "           errorCode=\"string\" errorParams=\"string-map\" errorDescription=\"string\" errorStatus=\"int\"\n" +
  "           severity=\"!int=0\" fatalSeverity=\"!int=0\" bizFatal=\"boolean\"\n" +
  "           checkLibPath=\"v-path\" obj=\"s-expr\"\n" +
  "           x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  ">\n" +
  "\n" +
  "    <!--\n" +
  "    check检查不通过会抛出异常\n" +
  "\n" +
  "    @errorCode 检查不通过时抛出的异常码。\n" +
  "    @errorParams 检查不通过时异常消息中的参数。格式为x=a.b.c, y, z=u这种形式，相当于执行代码{ x: a.b.c, y: y, z: u}。\n" +
  "       它表示将a.b.c的值赋给变量x, 将当前环境中y的值赋给变量y，将u的值赋给变量z\n" +
  "    @severity 严重程度。值越大严重性越高。如果有多个检查失败，可以选择只返回最严重的错误信息（一个或者多个）\n" +
  "    -->\n" +
  "    <check id=\"!string\" errorCode=\"!string\" errorParams=\"string-map\"\n" +
  "           errorDescription=\"string\" errorStatus=\"int\" bizFatal=\"boolean\"\n" +
  "           xdef:name=\"ValidatorCheckModel\" severity=\"!int=0\"\n" +
  "           xdef:unique-attr=\"id\"\n" +
  "           xdef:bean-body-prop=\"condition\">filter-bean</check>\n" +
  "\n" +
  "    <condition>filter-bean</condition>\n" +
  "</validator>"

///|
///文本常量 xdef_text_128
let xdef_text_128 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "\n" +
  "<!--\n" +
  "@selection 是否允许用户在actors范围内选择，是单选还是多选。缺省情况下所有配置的actor都会被自动选择\n" +
  "@mustInAssignment 是否要求actor必须在assignment范围内选择。如果选择false, 则引擎执行时以前台传入的selectedActors为准，不检查是否它们是否在assignment范围内。\n" +
  "@ignoreNoAssign 是否允许不选择actor。如果不允许，则当selectedActors为空时会抛出异常\n" +
  " -->\n" +
  "<assignment selection=\"enum:io.nop.wf.api.actor.WfAssignmentSelection\" mustInAssignment=\"!boolean=true\"\n" +
  "            ignoreNoAssign=\"!boolean=false\" useManagerWhenNoAssign=\"!boolean=true\"\n" +
  "            xdef:name=\"WfAssignmentModel\" xdef:bean-package=\"io.nop.wf.core.model\" xdef:check-ns=\"wf\"\n" +
  "            x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "            xmlns:wf=\"wf\"\n" +
  ">\n" +
  "    <!--\n" +
  "    从actors集合中过滤得到实际使用的actor列表。仅当selection=auto时才会被使用。\n" +
  "    -->\n" +
  "    <selectExpr>xpl</selectExpr>\n" +
  "\n" +
  "    <!--\n" +
  "    对于每一个actor，从actor对应的user中选择一个作为owner\n" +
  "    -->\n" +
  "    <defaultOwnerExpr>xpl</defaultOwnerExpr>\n" +
  "\n" +
  "    <actors xdef:body-type=\"list\" xdef:key-attr=\"actorModelId\">\n" +
  "        <!--\n" +
  "          @actorModelId actor节点的唯一标识\n" +
  "          @actorType actor类型，如果包含名字空间，则对应于标签库中定义的动态Actor\n" +
  "          @selectUser 选择actor本身还是actor对应的user\n" +
  "          @voteWeight [投票权重]\n" +
  "          @assignForUser 是否为actor中的每个用户生成步骤实例\n" +
  "          @wf:formAuth 表单权限，一般为可编辑的字段列表\n" +
  "          @wf:permissions 操作权限，例如允许回退，允许加签/减签，允许转交等\n" +
  "        -->\n" +
  "        <actor actorModelId=\"!string\" actorId=\"string\" actorType=\"!string\" actorName=\"string\"\n" +
  "               deptId=\"string\" selectUser=\"!boolean=true\"\n" +
  "               voteWeight=\"!int=1\" assignForUser=\"!boolean=false\"\n" +
  "               wf:formAuth=\"string\" wf:permissions=\"csv-set\" wf:upLevel=\"int\"\n" +
  "               xdef:allow-multiple=\"true\" xdef:name=\"WfAssignmentActorModel\"/>\n" +
  "    </actors>\n" +
  "\n" +
  "    <!--\n" +
  "    当actors集合中实际选择的人员为空时会使用defaultActor\n" +
  "    -->\n" +
  "    <defaultActorExpr>xpl</defaultActorExpr>\n" +
  "\n" +
  "</assignment>"

///|
///文本常量 xdef_text_129
let xdef_text_129 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "\n" +
  "<!--\n" +
  "  @allowStepLoop 是否允许步骤之间构成循环（除了backLink连接之外）。为了支持回退操作，需要所有步骤节点构成有向无环图。\n" +
  "  在回退连接上标记backLink=true可以忽略该循环依赖\n" +
  "-->\n" +
  "<workflow displayName=\"string\" bizEntityStateProp=\"prop-name\" bizEntityFlowIdProp=\"prop-name\"\n" +
  "          xdef:default-extends=\"/nop/core/defaults/default.wf.xml\"\n" +
  "          priority=\"!int=100\" allowStepLoop=\"!boolean=false\"\n" +
  "          wfName=\"string\" wfVersion=\"!long=0\" tagSet=\"csv-set\" wfGroup=\"string\"\n" +
  "          x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "          xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "          xdef:name=\"WfModel\" xdef:bean-package=\"io.nop.wf.core.model\"\n" +
  ">\n" +
  "\n" +
  "    <description>string</description>\n" +
  "\n" +
  "    <!-- start只对应唯一启动步骤， 避免多个地方都写判断。可以很方便的实现回退到初始节点 -->\n" +
  "    <start xdef:mandatory=\"true\" startStepName=\"!string\" xdef:name=\"WfStartModel\">\n" +
  "        <!-- when返回false时调用start会抛出异常 -->\n" +
  "        <when>xpl-predicate</when>\n" +
  "        <source>xpl</source>\n" +
  "\n" +
  "        <arg xdef:name=\"WfArgVarModel\" name=\"!var-name\" mandatory=\"!boolean=false\" type=\"generic-type\"\n" +
  "             displayName=\"string\" xdef:unique-attr=\"name\" persist=\"!boolean=false\">\n" +
  "            <description>string</description>\n" +
  "            <schema xdef:ref=\"/nop/schema/schema/schema.xdef\"/>\n" +
  "        </arg>\n" +
  "    </start>\n" +
  "\n" +
  "    <end xdef:name=\"WfEndModel\">\n" +
  "        <source>xpl</source>\n" +
  "        <!--\n" +
  "        返回给父流程的值\n" +
  "        -->\n" +
  "        <output name=\"!var-name\" xdef:unique-attr=\"name\" displayName=\"string\" type=\"generic-type\"\n" +
  "                xdef:name=\"WfReturnVarModel\">\n" +
  "            <description>string</description>\n" +
  "            <source>xpl</source>\n" +
  "        </output>\n" +
  "    </end>\n" +
  "\n" +
  "    <!--\n" +
  "    触发每一个action的时候所执行的权限验证逻辑\n" +
  "    -->\n" +
  "    <check-action-auth>xpl</check-action-auth>\n" +
  "\n" +
  "    <!--\n" +
  "    编辑工作流定义时执行的权限验证逻辑\n" +
  "    -->\n" +
  "    <check-edit-auth>xpl</check-edit-auth>\n" +
  "\n" +
  "    <!--\n" +
  "    对工作流执行管理操作的时候所执行的权限验证逻辑\n" +
  "    -->\n" +
  "    <check-manage-auth>xpl</check-manage-auth>\n" +
  "\n" +
  "    <!--\n" +
  "    启动工作流的时候执行的权限验证逻辑\n" +
  "    -->\n" +
  "    <check-start-auth>xpl</check-start-auth>\n" +
  "\n" +
  "    <!--\n" +
  "    前端设计器所设计的可视化流程图\n" +
  "    -->\n" +
  "    <diagram>string</diagram>\n" +
  "\n" +
  "    <deploy>xpl</deploy>\n" +
  "\n" +
  "    <undeploy>xpl</undeploy>\n" +
  "\n" +
  "    <auths xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <auth xdef:name=\"WfModelAuth\" id=\"!string\" actorType=\"!string\" actorId=\"!string\" deptId=\"string\"\n" +
  "              allowEdit=\"!boolean=false\" allowManage=\"!boolean=false\" allowStart=\"!boolean=false\"/>\n" +
  "    </auths>\n" +
  "\n" +
  "    <on-error>xpl</on-error>\n" +
  "\n" +
  "    <on-signal>xpl</on-signal>\n" +
  "\n" +
  "    <remind-time-expr>xpl</remind-time-expr>\n" +
  "\n" +
  "    <listeners xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <listener id=\"!string\" eventPattern=\"!string\" xdef:name=\"WfListenerModel\">\n" +
  "            <source>xpl</source>\n" +
  "        </listener>\n" +
  "    </listeners>\n" +
  "\n" +
  "    <subscribes xdef:body-type=\"list\" xdef:key-attr=\"id\" xdef:bean-child-name=\"subscribe\">\n" +
  "        <!--\n" +
  "          监听全局EventBus上的event。当执行BizModel的action时会触发event, 此时from=bizObjName,event=actionId\n" +
  "        -->\n" +
  "        <subscribe xdef:name=\"WfSubscribeModel\" id=\"!string\" from=\"!string\" eventPattern=\"!string\">\n" +
  "            <source>xpl</source>\n" +
  "        </subscribe>\n" +
  "    </subscribes>\n" +
  "\n" +
  "    <!--\n" +
  "    @order transition-to节点的执行顺序。当splitType=or的时候，如果排在前面的节点如果满足条件，就不会检查排在后面的节点\n" +
  "    -->\n" +
  "    <xdef:define xdef:name=\"WfTransitionToModel\" caseValue=\"string\" order=\"!int=0\" label=\"string\">\n" +
  "        <when>xpl-predicate</when>\n" +
  "        <before-transition>xpl</before-transition>\n" +
  "        <after-transition>xpl</after-transition>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <actions xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:bean-child-name=\"action\">\n" +
  "        <!--\n" +
  "          suspended状态下所有action都不可用\n" +
  "          @local 是否局部操作，不导致本步骤结束\n" +
  "          @common 是否每个步骤都具有的公共操作\n" +
  "          @persist 是否将action执行记录保存到数据库中\n" +
  "          @specialType 可视化设计器识别的分类标记。每一种specialType对应设计器中的一种图标。\n" +
  "          @waitSignals 对应一组globalVars中必须存在的变量名，只有这些变量为truthy, action才允许被触发\n" +
  "          @forActivated 是否在步骤处于活动状态时可调用\n" +
  "          @forHistory 是否在步骤处于历史状态时可调用\n" +
  "          @forWaiting 是否在工作流步骤处于等待状态时可调用\n" +
  "          @forFlowEnded 是否在工作流结束之后可调用\n" +
  "          @forReject 是否退回操作，退回操作可以没有配置步骤迁移\n" +
  "          @forWithdraw 是否是撤回操作, 撤回操作可以没有配置步骤迁移\n" +
  "        -->\n" +
  "        <action name=\"!string\" displayName=\"string\" local=\"!boolean=false\" common=\"!boolean=false\"\n" +
  "                internal=\"!boolean=false\" group=\"string\"\n" +
  "                persist=\"!boolean=true\" waitSignals=\"csv-set\" specialType=\"string\" sortOrder=\"!int=0\"\n" +
  "                forActivated=\"!boolean=true\" forHistory=\"!boolean=false\" saveActionRecord=\"!boolean=true\"\n" +
  "                forWaiting=\"!boolean=false\" forReject=\"!boolean=false\" forWithdraw=\"!boolean=false\"\n" +
  "                forFlowEnded=\"!boolean=false\" xdef:name=\"WfActionModel\">\n" +
  "\n" +
  "            <description>string</description>\n" +
  "\n" +
  "            <when>xpl-predicate</when>\n" +
  "\n" +
  "            <!-- 仅当common=true的时候使用，用于限制仅应用某些步骤  -->\n" +
  "            <when-steps>csv-set</when-steps>\n" +
  "\n" +
  "            <arg name=\"!var-name\" xdef:ref=\"WfArgVarModel\" xdef:unique-attr=\"name\"/>\n" +
  "\n" +
  "            <source>xpl</source>\n" +
  "\n" +
  "            <!--\n" +
  "              @splitType 分支类型，and表示每个分支都执行，or表示从上至下执行，只执行第一个满足条件的迁移目标。缺省为and\n" +
  "              @appState 设置步骤实例上的appState字段\n" +
  "              @wfAppState  设置工作流实例wfRecord上的appState字段\n" +
  "              @onAppStates 当步骤的appState为指定值的时候才会触发transition\n" +
  "            -->\n" +
  "            <transition splitType=\"enum:io.nop.wf.core.model.WfSplitType\" onAppStates=\"csv-set\"\n" +
  "                        appState=\"#string\" wfAppState=\"#string\" bizEntityState=\"#string\"\n" +
  "                        xdef:name=\"WfTransitionModel\">\n" +
  "\n" +
  "\n" +
  "                <to-end xdef:ref=\"WfTransitionToModel\" xdef:name=\"WfTransitionToEndModel\"/>\n" +
  "\n" +
  "                <!-- 迁移到空步骤。结束本步骤，但是没有创建新的步骤实例 -->\n" +
  "                <to-empty xdef:ref=\"WfTransitionToModel\" xdef:name=\"WfTransitionToEmptyModel\"/>\n" +
  "\n" +
  "                <to-assigned xdef:ref=\"WfTransitionToModel\" backLink=\"boolean=false\"\n" +
  "                             xdef:name=\"WfTransitionToAssignedModel\"/>\n" +
  "\n" +
  "                <!--\n" +
  "                  @backLink 如果是后向连接，则在将流程节点整理为树型结构时将会忽略此连接。\n" +
  "                -->\n" +
  "                <to-step stepName=\"!string\" xdef:ref=\"WfTransitionToModel\" backLink=\"!boolean=false\"\n" +
  "                         xdef:allow-multiple=\"true\"\n" +
  "                         xdef:unique-attr=\"stepName\" xdef:name=\"WfTransitionToStepModel\"/>\n" +
  "            </transition>\n" +
  "\n" +
  "            <after-transition>xpl</after-transition>\n" +
  "        </action>\n" +
  "    </actions>\n" +
  "\n" +
  "    <steps xdef:body-type=\"list\" xdef:key-attr=\"name\" xdef:bean-sub-type-prop=\"type\" xdef:bean-child-name=\"step\"\n" +
  "           xdef:bean-body-type=\"List&lt;io.nop.wf.core.model.WfStepModel>\">\n" +
  "        <!--\n" +
  "          @internal 标记为internal的步骤不会在界面中显示\n" +
  "          @optional 本步骤是否可选步骤，如果不是，则步骤出现异常时将导致异常向父节点传播，最终可能导致整个流程终止\n" +
  "          @priority 优先级\n" +
  "          @waitSignals 对应一组globalVars中必须存在的变量名，只有这些变量不为null, 才activated\n" +
  "          @appState 进入步骤时将record的appState设置为特定值\n" +
  "          @specialType 可视化设计器识别的分类标记。每一种specialType对应设计器中的一种图标。\n" +
  "          @independent 正常情况下整个流程结束时所有正在运行的步骤都会被强制kill，而如果标记为independent，则可以继续保持运行状态。\n" +
  "          @initAsWaiting [初始化为等待状态] 新建步骤时是否自动初始化为等待状态\n" +
  "          @allowWithdraw [允许撤销] 是否允许撤销本步骤\n" +
  "          @allowReject [允许驳回] 是否允许驳回本步骤\n" +
  "          @execGroupType [执行分组类型] 如果指定了执行分组类型，则步骤迁移时每个actor生成一个步骤实例，这些步骤实例属于同一个execGroup。如果使用执行组，\n" +
  "                则所有当前执行分组中的actor都执行完毕之后才会执行步骤迁移，用于引入会签支持\n" +
  "          @dueAction [超时动作] 超时动作\n" +
  "          @passWeight 所有同意的参与者投票权重超过多少记为通过。若配置了check-exec-group-complete/reject槽位，则优先使用槽位判定\n" +
  "        -->\n" +
  "        <step name=\"!string\" displayName=\"string\" xdef:name=\"WfStepModel\" waitSignals=\"csv-set\"\n" +
  "              internal=\"!boolean=false\" wfAppState=\"#string\" bizEntityState=\"#string\"\n" +
  "              optional=\"!boolean=false\" priority=\"!int=100\" appState=\"#string\"\n" +
  "              execGroupType=\"enum:io.nop.wf.core.model.WfExecGroupType\"\n" +
  "              tagSet=\"csv-set\" allowWithdraw=\"!boolean=false\"\n" +
  "              allowReject=\"!boolean=false\" dueAction=\"string\" initAsWaiting=\"!boolean=false\"\n" +
  "              passWeight=\"int\" passPercent=\"double\"\n" +
  "              specialType=\"string\" independent=\"!boolean=false\">\n" +
  "\n" +
  "            <description>string</description>\n" +
  "\n" +
  "            <!-- 是否当前可以激活 -->\n" +
  "            <may-activated>xpl-predicate</may-activated>\n" +
  "\n" +
  "            <!-- 如果不自动迁移，则必须有assignment -->\n" +
  "            <assignment xdef:ref=\"assignment.xdef\"/>\n" +
  "\n" +
  "            <ref-actions xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <ref-action name=\"!string\" xdef:name=\"WfRefActionModel\"/>\n" +
  "            </ref-actions>\n" +
  "\n" +
  "            <!--\n" +
  "            如果配置了超时表达式，则当超时时刻到达时会自动触发dueAction\n" +
  "            -->\n" +
  "            <due-time-expr>xpl</due-time-expr>\n" +
  "\n" +
  "            <!-- 进入步骤实例时执行。on-enter失败时由父步骤的on-error捕获 -->\n" +
  "            <on-enter>xpl</on-enter>\n" +
  "\n" +
  "            <!-- 步骤实例转换为历史状态后执行。在其中可以通过status判断步骤是否是因为被kill而结束 -->\n" +
  "            <on-exit>xpl</on-exit>\n" +
  "\n" +
  "            <!-- 在本步骤执行action/source/transition失败时执行\n" +
  "            -->\n" +
  "            <on-error>xpl</on-error>\n" +
  "\n" +
  "            <!--\n" +
  "              执行source的时候如果发生异常，则可以重试\n" +
  "            -->\n" +
  "            <retry maxRetryCount=\"!int=0\" retryDelay=\"!int=0\" maxRetryDelay=\"!int=0\"\n" +
  "                   exponentialDelay=\"!boolean=true\" xdef:name=\"WfRetryModel\">\n" +
  "                <!--\n" +
  "                  上下文环境中存在\u{24}exception变量，返回false表示异常不可被恢复，不能继续重试\n" +
  "                -->\n" +
  "                <exception-filter>xpl-predicate</exception-filter>\n" +
  "            </retry>\n" +
  "\n" +
  "            <source>xpl</source>\n" +
  "\n" +
  "            <!--\n" +
  "            如果check-complete不为空，则为异步任务，需要等待任务结束才能迁移到下一步骤\n" +
  "            -->\n" +
  "            <check-complete>xpl</check-complete>\n" +
  "\n" +
  "            <!-- 判断整个执行分组是否已经结束 -->\n" +
  "            <check-exec-group-complete>xpl-predicate</check-exec-group-complete>\n" +
  "\n" +
  "            <!-- 判断整个执行分组是否应该拒绝 -->\n" +
  "            <check-exec-group-reject>xpl-predicate</check-exec-group-reject>\n" +
  "\n" +
  "            <!--\n" +
  "\n" +
  "            -->\n" +
  "            <transition xdef:ref=\"WfTransitionModel\"/>\n" +
  "\n" +
  "            <before-transition>xpl</before-transition>\n" +
  "\n" +
  "            <after-transition>xpl</after-transition>\n" +
  "\n" +
  "        </step>\n" +
  "\n" +
  "        <!--\n" +
  "          @joinType joinType=and时等待所有上游步骤都到达时才激活，\n" +
  "                 而joinType=or时只要有一个步骤到达就激活，后续步骤再到达时如果join步骤还处于活动状态，则不会产生新的join步骤。\n" +
  "          @waitStepNames joinType=and时所需要等待的上游步骤，如果未设置则按照图的依赖关系自动分析得到。\n" +
  "        -->\n" +
  "        <join name=\"!string\" xdef:ref=\"WfStepModel\" joinType=\"!enum:io.nop.wf.core.model.WfJoinType=and\"\n" +
  "              waitStepNames=\"csv-set\" xdef:name=\"WfJoinStepModel\">\n" +
  "            <!--\n" +
  "            joinGroupExpr指定join时的分组条件。\n" +
  "            join步骤缺省会等待所有前置步骤结束。如果指定了joinGroupExpr, 则joinGroupExpr相同的步骤会被认为是一组。\n" +
  "            例如上游步骤A, 下游join步骤为B, 在步骤B中设置了joinGroupExpr=\"wf.bizEntity.deptId\", 则下游join步骤B汇聚时，\n" +
  "            会按照实体上标记的deptId进行分组,不同分组的A到达join步骤时会产生不同的B步骤实例。\n" +
  "            -->\n" +
  "            <join-group-expr>xpl</join-group-expr>\n" +
  "\n" +
  "        </join>\n" +
  "\n" +
  "        <!--\n" +
  "        子流程\n" +
  "        -->\n" +
  "        <flow name=\"!string\" xdef:ref=\"WfStepModel\" xdef:name=\"WfSubFlowModel\">\n" +
  "            <start wfName=\"!string\" wfVersion=\"long\"\n" +
  "                   xdef:mandatory=\"true\" xdef:name=\"WfSubFlowStartModel\">\n" +
  "                <arg name=\"!string\" xdef:unique-attr=\"name\" displayName=\"string\" xdef:name=\"WfSubFlowArgModel\">\n" +
  "                    <source>xpl</source>\n" +
  "                </arg>\n" +
  "\n" +
  "                <!--\n" +
  "                将子工作流中的output变量返回到本工作流中作为变量var\n" +
  "                -->\n" +
  "                <return var=\"!string\" output=\"string\" xdef:unique-attr=\"var\"\n" +
  "                        xdef:name=\"WfSubFlowReturnModel\" type=\"generic-type\">\n" +
  "                    <source>xpl</source>\n" +
  "                </return>\n" +
  "            </start>\n" +
  "        </flow>\n" +
  "\n" +
  "    </steps>\n" +
  "\n" +
  "</workflow>\n" +
  ""

///|
///文本常量 xdef_text_130
let xdef_text_130 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "xdef自身的元模型定义。通过此文件实现对xdef的自举定义，即使用xdef来定义xdef本身。\n" +
  "本文件定义了一般的xdef元模型定义文件中允许使用的xdef属性和标签的具体位置和格式。\n" +
  "\n" +
  "设计核心——同像约束（homoiconic）：\n" +
  "1. 元模型文件的结构与它要约束的最终XML实例文件的结构基本一致，即“模板即是约束”。\n" +
  "2. 区别仅在于：实例文件中的具体标签名、属性值被替换为类型声明（如string、int、var-name），\n" +
  "   并通过xdef命名空间的属性（xdef:value、xdef:mandatory等）附加约束规则。\n" +
  "\n" +
  "@xmlns:xdef-meta 在本文件中，将内置的xdef名字空间重命名为xdef-meta，所以xdef:xxx不再表达xdef语言的语法。利用这种方式，我们可以用xdef元语言\n" +
  "     来定义xdef语言自身。\n" +
  "@xmlns:xdef 在本文件中，xdef不再代表xdef元模型定义的名字空间，而是普通的业务领域名字空间。xdef名字空间被重命名为xdef-meta\n" +
  "@xdef:default-extends 规定缺省的extends模型文件。如果非空，则由此xdef文件描述的模型文件中，总是会缺省继承default-extends所指定的模型文件，\n" +
  "  通过此机制可以引入全局模型假定，简化模型配置。特别是结合x:post-extends机制可以实现自定义的可视化设计器。\n" +
  "@xdef:check-ns  指定一组必须要校验的名字空间。这些名字空间中定义的属性和子节点必须在xdef文件中明确声明，\n" +
  "   xdef:unknown-attr和xdef:unknown-tag不会匹配这些名字空间。\n" +
  "@xdef:prop-ns 对于没有名字空间的属性和标签名，它们会经过camelCase变换作为java对象的属性名。对于具有名字空间的属性名，则\n" +
  "  缺省情况下是作为扩展属性存在，并不会生成对应的java属性。\n" +
  "  如果名字空间在prop-ns范围之内，则会把字符:替换为-之后，再经过camelCase变换作为java对象的属性名。\n" +
  "@xdef:transform 完成x:extends合并操作之后，如果配置了xdef:transform则按照xdef:transform指定的规则变换到新的schema格式下。\n" +
  "@xdef:base 本文件所对应的基础约束，用于识别当前xdef文件是否从某个基础元模型衍生得到\n" +
  "@xdef:model-name-prop 将模型的名称保存到解析后的模型对象上，成为某个属性。因为模型名称有可能体现在它的资源路径中，并不直接在模型中指定\n" +
  "@xdef:transformer-class 加载得到XNode节点之后调用这个类进行格式转换，可以转换得到标准格式，或者执行版本迁移等\n" +
  "-->\n" +
  "<xdef-meta:unknown-tag x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                       xmlns:xdef-meta=\"/nop/schema/xdef.xdef\" xdef-meta:check-ns=\"xdef\"\n" +
  "                       xdef-meta:parse-keep-comment=\"true\"\n" +
  "                       xdef-meta:bean-package=\"io.nop.xlang.xdef.impl\" xdef-meta:name=\"XDefinition\"\n" +
  "                       xdef-meta:ref=\"XDefNode\" xdef-meta:prop-ns=\"xdef\"\n" +
  "\n" +
  "                       xdef:version=\"string\" xdef:default-extends=\"v-path\"\n" +
  "                       xdef:transform=\"v-path\" xdef:transformer-class=\"class-name-set\"\n" +
  "                       xdef:parse-for-html=\"boolean\" xdef:parse-keep-comment=\"boolean\"\n" +
  "                       xdef:bean-package=\"package-name\"\n" +
  "                       xdef:parser-class=\"class-name\"\n" +
  "                       xdef:check-ns=\"word-set\" xdef:prop-ns=\"word-set\" xdef:allow-unknown-std-domain=\"boolean\"\n" +
  "                       xdef:base=\"v-path\" xdef:model-name-prop=\"string\" xdef:model-version-prop=\"string\"\n" +
  "                       xmlns:xdef=\"xdef\">\n" +
  "    <!--\n" +
  "    @xdef:name 将本节点注册为xdef片段，其他节点可以通过xdef:ref来引用该片段。一般对应于Java类名，会根据它和根节点上的xdef:bean-package设置\n" +
  "       自动生成xdef:bean-class属性。\n" +
  "    @xdef:body-type 定义节点的结构类型。set表示子节点需要具有唯一标签名或者唯一key，而list表示可以出现重复的子节点\n" +
  "    @xdef:value 定义节点body的数据类型。在xdef文件中，只有叶子节点可以声明xdef:value\n" +
  "    @xdef:unique-attr 表示本节点允许多个实例，通过指定的属性来进行区分。所有具有指定节点名的子节点解析成一个KeyedList类型的java属性。\n" +
  "    @xdef:key-attr 当body-type=list且key-attr不为空时，则子节点解析后对应KeyedList类型。\n" +
  "    @xdef:allow-multiple 是否允许多个实例。声明了unique-attr，或者父节点声明了key-attr的情况下，\n" +
  "           本节点的allow-multiple缺省为true\n" +
  "    @xdef:unknown-attr 允许本节点具有未明确定义的属性。所有未定义的属性的类型都满足这里的设置。\n" +
  "    @xdef:ref 引用本文件中定义的xdef片段或者外部xdef定义。 引用相当于是继承已有定义。如果再增加属性或者子节点则表示在已有定义基础上扩展。\n" +
  "    @xdef:internal 内部属性，一般保留为系统内部使用，不作为api对外开放\n" +
  "    @xdef:deprecated 已废弃，不应再使用\n" +
  "    @xdef:mandatory 是否是必须存在的子节点\n" +
  "    -->\n" +
  "    <xdef-meta:define xdef-meta:name=\"XDefNode\"\n" +
  "                      xdef-meta:bean-tag-prop=\"tagName\" xdef-meta:unknown-attr=\"!xdef-attr\"\n" +
  "                      xdef-meta:bean-comment-prop=\"comment\"\n" +
  "                      xdef-meta:bean-unknown-attrs-prop=\"attributes\" xdef-meta:bean-unknown-children-prop=\"children\"\n" +
  "                      xdef-meta:value=\"def-type\"\n" +
  "                      xdef:id=\"~string\" xdef:name=\"var-name\" xdef:ref=\"xdef-ref\"\n" +
  "                      xdef:value=\"def-type\" xdef:body-type=\"enum:io.nop.xlang.xdef.XDefBodyType\"\n" +
  "                      xdef:unique-attr=\"xml-name\" xdef:key-attr=\"xml-name\" xdef:order-attr=\"xml-name\"\n" +
  "                      xdef:mandatory=\"boolean\" xdef:ref-resolved=\"~boolean\"\n" +
  "                      xdef:allow-multiple=\"boolean\" xdef:support-extends=\"boolean\"\n" +
  "                      xdef:default-override=\"enum:io.nop.xlang.xdef.XDefOverride\"\n" +
  "                      xdef:internal=\"boolean\" xdef:deprecated=\"boolean\"\n" +
  "                      xdef:unknown-attr=\"def-type\"\n" +
  "                      xdef:bean-class=\"class-name\" xdef:bean-body-type=\"generic-type\"\n" +
  "                      xdef:bean-ref-prop=\"prop-name\" xdef:bean-sub-type-prop=\"prop-name\"\n" +
  "                      xdef:bean-unknown-attrs-prop=\"prop-name\" xdef:bean-unknown-children-prop=\"prop-name\"\n" +
  "                      xdef:bean-body-prop=\"prop-name\" xdef:bean-value-prop=\"prop-name\" xdef:bean-child-name=\"var-name\"\n" +
  "                      xdef:bean-comment-prop=\"prop-name\"\n" +
  "                      xdef:bean-tag-prop=\"prop-name\" xdef:bean-prop=\"prop-name\"\n" +
  "                      xdef:bean-extends-type=\"generic-type\" xdef:bean-implements-types=\"generic-type-list\"\n" +
  "    >\n" +
  "        <!--\n" +
  "        这里的xdef-meta:unknown-tag表示节点下允许任意名称的子节点。因为xdef名字空间已经设置为check-ns，所以这里的xdef-meta:unknown-tag\n" +
  "        不会匹配xdef:unknown-tag节点。\n" +
  "        -->\n" +
  "        <xdef-meta:unknown-tag xdef-meta:ref=\"XDefNode\"/>\n" +
  "\n" +
  "        <!--\n" +
  "       这里的xdef:unknown-tag表示在xdef文件的节点中可以存在xdef:unknown-tag定义。因为xdef名字空间设置为check-ns，因此上面的\n" +
  "       xdef-meta:unknown-tag是无法匹配xdef名字空间的，xdef名字空间中的所有属性和节点都必须明确声明。\n" +
  "        -->\n" +
  "        <xdef:unknown-tag xdef-meta:ref=\"XDefNode\"/>\n" +
  "\n" +
  "        <!-- 转换为objMeta时prop节点上的附加属性 -->\n" +
  "        <xdef:prop name=\"!xml-name\" tagSet=\"csv-set\" xdef-meta:unknown-attr=\"string\" xdef-meta:unique-attr=\"name\"\n" +
  "                   xdef-meta:name=\"XDefProp\"/>\n" +
  "\n" +
  "        <xdef:meta xdef-meta:value=\"xml\"/>\n" +
  "\n" +
  "    </xdef-meta:define>\n" +
  "\n" +
  "\n" +
  "    <!--\n" +
  "   定义xdef片段，可以通过xdef:ref来引用\n" +
  "    -->\n" +
  "    <xdef:define xdef:name=\"!var-name\" xdef-meta:ref=\"XDefNode\" xdef-meta:unique-attr=\"xdef:name\"\n" +
  "                 xdef-meta:bean-child-name=\"xdefDefine\"/>\n" +
  "\n" +
  "    <!-- 引入自定义的def-type类型约束，可以在本文件中使用\n" +
  "    @ref 可以引用系统内置的def-type定义，对其进行特化\n" +
  "    -->\n" +
  "    <xdef:def-type xdef-meta:name=\"XDefTypeModel\" name=\"!xml-name\" ref=\"xml-name\" min=\"number\" max=\"number\" minItems=\"int\" maxItems=\"int\"\n" +
  "                   minLength=\"int\" maxLength=\"int\" pattern=\"regex\" dict=\"string\" type=\"generic-type\"\n" +
  "                   description=\"string\" xdef-meta:unique-attr=\"name\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    所有XDef约束规则的公共部分\n" +
  "    @id 规则自身的标识\n" +
  "    @select 选择参与校验的节点集合（xpath/xselector 字符串）\n" +
  "    @errorCode 自定义错误码（可选，缺省使用平台默认错误码）\n" +
  "    @message 自定义错误消息（可选，覆盖默认文案）\n" +
  "    -->\n" +
  "    <xdef-meta:define xdef-meta:name=\"XDefAbstractCheck\" id=\"!var-name\" select=\"!string\" errorCode=\"string\"\n" +
  "                      message=\"string\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    xdef:check-unique 在指定范围内检查唯一性。\n" +
  "\n" +
  "    @scope 校验范围（document/siblings/...，由 XDefCheckScope 枚举定义）\n" +
  "    @prop 从 select 选中的节点获取的唯一属性名\n" +
  "    -->\n" +
  "    <xdef:check-unique id=\"!var-name\" xdef-meta:unique-attr=\"id\" xdef-meta:name=\"XDefCheckUnique\"\n" +
  "                       xdef-meta:ref=\"XDefAbstractCheck\"\n" +
  "                       scope=\"enum:io.nop.xlang.xdef.XDefCheckScope\" prop=\"string\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    xdef:check-ref 在指定范围内检查引用合法性。\n" +
  "\n" +
  "    @scope 校验范围（document/siblings/...，由 XDefCheckScope 枚举定义）\n" +
  "    @prop 从 select 选中的节点上抽取引用集合（例如 depends）。\n" +
  "       引用集合的解析由字段 defType 决定（如 csv-set/csv-list），这里不负责 split。\n" +
  "    @disallowSelf 是否禁止引用自身（缺省 false）\n" +
  "    @targetSelect 被引用节点的选择集合（可选，缺省与 select 相同）\n" +
  "    @targetProp 从 targetSelect 选中节点上抽取 key 的属性名（可选）\n" +
  "    @keyProp select 选中节点自身的标识属性名，供 disallowSelf 使用（可选）\n" +
  "    -->\n" +
  "    <xdef:check-ref id=\"!var-name\" xdef-meta:unique-attr=\"id\" xdef-meta:name=\"XDefCheckRef\"\n" +
  "                    xdef-meta:ref=\"XDefAbstractCheck\"\n" +
  "                    scope=\"enum:io.nop.xlang.xdef.XDefCheckScope\" prop=\"string\"\n" +
  "                    targetSelect=\"string\" targetProp=\"string\" keyProp=\"string\"\n" +
  "                    disallowSelf=\"boolean=false\"/>\n" +
  "\n" +
  "    <!-- 互斥约束（至少一个或完全互斥） -->\n" +
  "    <xdef:check-mutex id=\"!var-name\" xdef-meta:unique-attr=\"id\" xdef-meta:name=\"XDefCheckMutex\"\n" +
  "                      xdef-meta:ref=\"XDefAbstractCheck\"\n" +
  "                      props=\"!csv-list\" atLeastOne=\"boolean\"/>\n" +
  "\n" +
  "    <!-- 条件必填/禁止约束\n" +
  "     @condition 触发条件\n" +
  "     @requiredProps 必须存在的属性列表\n" +
  "     @forbiddenProps 禁止存在的属性列表\n" +
  "     -->\n" +
  "    <xdef:check-require id=\"!var-name\" xdef-meta:unique-attr=\"id\" xdef-meta:name=\"XDefCheckRequire\" xdef-meta:ref=\"XDefAbstractCheck\"\n" +
  "                        condition=\"expr\" requiredProps=\"csv-set\" forbiddenProps=\"csv-set\"/>\n" +
  "\n" +
  "\n" +
  "    <xdef:pre-parse xdef-meta:value=\"xpl\"/>\n" +
  "\n" +
  "    <xdef:post-parse xdef-meta:value=\"xpl\"/>\n" +
  "\n" +
  "</xdef-meta:unknown-tag>"

///|
///文本常量 xdef_text_131
let xdef_text_131 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "x名字空间下的所有属性和子节点都只在合并过程中存在。合并过程完成之后，x名字空间下的所有内容将被删除。因此，xtend合并过程\n" +
  "是一个可以适用于通用xml的一种预处理过程，它不需要任何特定领域的假设，即可为通用xml引入强大的分解、合并机制。\n" +
  "\n" +
  "@x:schema [元模型文件路径] xdef元模型定义文件所在的虚拟路径\n" +
  "@x:extends [基类路径] 继承的模型定义文件的虚拟路径\n" +
  "@x:dump [是否打印合并结果] 执行xtend合并过程的时候，是否打印中间合并结果\n" +
  "@xmlns:x 因为本文件的作用是定义x名字空间的属性和节点，因此将xdsl前缀指向/nop/schema/xdsl.xdef定义，而x名字空间不具有特殊语义。\n" +
  "@x:validated [是否是合并结果] 表示本文件已经经过合并处理并通过了校验，无需再此校验。在nop.debug=true模式下，dsl经过xtend处理后会输出到dump目录下，此目录下的\n" +
  "   内容如果直接作为delta目录来使用，可以提高系统启动速度\n" +
  "-->\n" +
  "<xdef:unknown-tag xdsl:schema=\"/nop/schema/xdef.xdef\"\n" +
  "                  x:schema=\"v-path\" x:extends=\"v-path-list\"\n" +
  "                  x:dump=\"boolean\" xdef:check-ns=\"x\"\n" +
  "                  x:validated=\"boolean\"\n" +
  "                  xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:x=\"x\"\n" +
  "                  xmlns:xdsl=\"/nop/schema/xdsl.xdef\">\n" +
  "    <!--\n" +
  "    除了使用x:extends来继承静态的模型文件之外，还可以通过x:gen-extends来动态生成父模型。\n" +
  "    x:gen-extends段可以生成多个节点，按照从前到后的顺序依次构成继承管理。例如\n" +
  "    <workflow x:extends=\"A,B\">\n" +
  "       <x:gen-extends>\n" +
  "           <C/>\n" +
  "           <D/>\n" +
  "       </x:gen_extends>\n" +
  "\n" +
  "       <x:post-extends>\n" +
  "          <E />\n" +
  "          <F />\n" +
  "       </x:extends>\n" +
  "    </workflow>\n" +
  "    对应的合并关系为  F extends E extends currentNode extends D extends C extends B extends A\n" +
  "    -->\n" +
  "    <x:gen-extends>xpl-node</x:gen-extends>\n" +
  "\n" +
  "    <!--\n" +
  "    当前节点和extends段以及gen-extends合并之后，可以再和post-extends段合并，执行后处理操作。\n" +
  "    一般前端可视化设计器设计的是当前模型节点，而post-extends相当于是可以在设计器设计结果的基础上自动执行后处理操作，可以通过此机制\n" +
  "    来实现对可视化设计器的自定义增强机制。\n" +
  "    -->\n" +
  "    <x:post-extends xdef:default-override=\"append\">xpl-node</x:post-extends>\n" +
  "\n" +
  "    <!--\n" +
  "    根据xdef元模型定义将XML解析为具体的模型对象之后执行此回调函数，可以通过此机制实现一些领域特定的验证工作或者模型增强工作。\n" +
  "    根据xdef文件解析的过程是完全自动化的，是领域无关的，因此可能对一些特殊的、领域特定的约束条件不容易描述，可以通过这里的机制来实现一定的补充。\n" +
  "    -->\n" +
  "    <x:post-parse xdef:default-override=\"append\">xpl</x:post-parse>\n" +
  "\n" +
  "    <!--\n" +
  "    通过c:import引入常量定义和标签库等\n" +
  "    -->\n" +
  "    <x:config xdef:default-override=\"append\">xpl</x:config>\n" +
  "\n" +
  "    <!--\n" +
  "    @x:key-attr [子节点唯一属性] 对于无schema约束的节点，可以通过x:key-attr和x:id来补充唯一标识信息，从而辅助完成节点合并\n" +
  "    @x:id 在节点合并阶段存在的辅助性标识。\n" +
  "    @x:override [合并算子] 指定与继承的父结构进行合并时使用的合并算子\n" +
  "    @x:abstract [是否抽象节点] 抽象节点只是作为模板在dsl文件中存在，其他节点从抽象节点继承，并追加新的内容。\n" +
  "    没有被覆盖的抽象节点在合并整理阶段会自动被删除。这一用法类似于spring配置文件中的abstract的概念。\n" +
  "    @x:virtual [是否虚拟节点] 虚拟节点如果没有被继承，则此节点也会被自动删除。\n" +
  "    @x:inherit [是否必须继承] 是否必须继承基类中的节点，如果基类中没有对应节点，则抛出异常\n" +
  "    @x:final [是否不允许继承] 标记为final的节点不允许被继承覆盖。这一概念类似于java中的final关键字。\n" +
  "    @x:prototype [兄弟节点原型] 兄弟节点之间可以通过x:prototype属性来实现继承关系。x:extends是继承外部文件，而x:prototype是继承同级的兄弟节点。\n" +
  "       它的值为对应节点的唯一id(由xdef:key-attr或者xdef:unique-attr指定的唯一属性)。\n" +
  "    @x:prototype-override [原型合并算子] 当基于x:prototype配置进行节点合并时所对应的合并算子。\n" +
  "    -->\n" +
  "    <xdef:unknown-tag xdef:value=\"any\" xdef:unknown-attr=\"any\" xdef:allow-multiple=\"true\" xdef:name=\"DslNode\"\n" +
  "                      x:extends=\"v-path-list\" x:override=\"enum:io.nop.xlang.xdef.XDefOverride=merge\"\n" +
  "                      x:key-attr=\"xml-name\" x:id=\"string\" x:before=\"string\" x:after=\"string\"\n" +
  "                      x:abstract=\"boolean\" x:final=\"boolean\" x:virtual=\"boolean\" x:default-override=\"enum:io.nop.xlang.xdef.XDefOverride\"\n" +
  "                      x:prototype=\"!string\" x:prototype-override=\"enum:io.nop.xlang.xdef.XDefOverride=merge\"\n" +
  "    >\n" +
  "        <x:gen-extends>xpl-node</x:gen-extends>\n" +
  "\n" +
  "        <x:super xdef:internal=\"true\"/>\n" +
  "        <x:prototye-super xdef:internal=\"true\"/>\n" +
  "\n" +
  "        <xdef:unknown-tag xdef:ref=\"DslNode\"/>\n" +
  "    </xdef:unknown-tag>\n" +
  "</xdef:unknown-tag>"

///|
///文本常量 xdef_text_132
let xdef_text_132 : String = "<xdef:unknown-tag xdef:default-override=\"merge\"\n" +
  "                  x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">xjson</xdef:unknown-tag>"

///|
///文本常量 xdef_text_133
let xdef_text_133 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "  一个标签库可以看作一个服务实例。一个java服务接口可以自动转换为标签库，而标签库也可以自动生成java接口。\n" +
  "  可以通过x:post-extends段实现对标签（函数）的aop加工。\n" +
  "\n" +
  "  @displayName [显示名称]\n" +
  "  @defaultOutputMode [缺省输出模式] 设置xpl标签的缺省输出模式\n" +
  "  @interfaces [接口列表] 标签库提供了一组函数，它们满足哪些接口要求\n" +
  "-->\n" +
  "<lib x:schema=\"/nop/schema/xdef.xdef\" displayName=\"string\"\n" +
  "     interfaces=\"generic-type-list\" namespace=\"ns-name\"\n" +
  "     xdef:bean-package=\"io.nop.xlang.xpl.xlib\"\n" +
  "     xdef:name=\"XplTagLib\" xdef:bean-extends-type=\"io.nop.xlang.xdsl.AbstractDslModel\"\n" +
  "     xdef:default-extends=\"/nop/core/defaults/default.xlib\"\n" +
  "     xdef:parse-for-html=\"true\"\n" +
  "     xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  ">\n" +
  "\n" +
  "    <!--\n" +
  "    [描述信息]\n" +
  "    -->\n" +
  "    <description>string</description>\n" +
  "\n" +
  "    <tags xdef:body-type=\"map\" xdef:bean-child-name=\"tag\">\n" +
  "        <!--\n" +
  "          自定义标签具有返回值和输出文本。所有解析器未识别的没有名字空间的标签都会被直接输出。标签的返回值可以通过xpl:return参数获取，例如\n" +
  "          <my:MyTag c:return=\"x\" />\n" +
  "\n" +
  "          @displayName [显示名称]\n" +
  "          @deprecated [是否废弃] 是否标签已经被废弃。如果已经被废弃，则调用时会打印出调试信息\n" +
  "          @outputMode [输出模式] 设置xpl标签的输出模式\n" +
  "          @macro [是否宏标签] 宏标签在编译期会自动执行，然后再对它的输出结果进行编译。\n" +
  "          @transformer [转换器] 在实际进行编译之前先经过transformer转换\n" +
  "          @schema [结构定义] 在实际编译之前，经过schema验证\n" +
  "          @unknownAttrsVar [未知属性变量名] 所有未知属性构成一个Map类型的变量。只有此参数非空时，才允许调用时传入未定义的属性。\n" +
  "          @attrsVar [已知属性变量名] 所有属性构成一个Map类型的变量。如果此参数非空，则所有属性作为一个整体参数传递，而不是每个属性对应一个变量。\n" +
  "          @callLocationVar [调用位置] 用于记录调用此标签时的源码位置的变量名。通过此变量可以获知此标签是在哪里被调用的，从而可以进行相对路径计算等\n" +
  "          @dump 内部调试支持，用于打印编译期的调试信息。\n" +
  "        -->\n" +
  "        <xdef:unknown-tag displayName=\"string\" schema=\"v-path\" dump=\"~!boolean=false\"\n" +
  "                          deprecated=\"!boolean=false\" macro=\"!boolean=false\" internal=\"!boolean=false\"\n" +
  "                          transformer=\"v-path\" bodyType=\"enum:io.nop.xlang.xpl.XplSlotType\"\n" +
  "                          outputMode=\"enum:io.nop.xlang.ast.XLangOutputMode\"\n" +
  "                          unknownAttrsVar=\"var-name\" attrsVar=\"var-name\" checkNs=\"csv-set\"\n" +
  "                          callLocationVar=\"var-name\" ignoreUnknownAttrs=\"!boolean=false\"\n" +
  "                          xdef:bean-tag-prop=\"tagName\" xdef:name=\"XplTag\" conditionTag=\"!boolean=false\"\n" +
  "        >\n" +
  "            <description>string</description>\n" +
  "\n" +
  "            <example>xml</example>\n" +
  "\n" +
  "            <!-- 对调用标签进行编译期转化 -->\n" +
  "            <transform>xpl-fn:(node)=>any</transform>\n" +
  "\n" +
  "            <!--\n" +
  "            @varName 对应于表达式中可以使用的变量名。一般情况下变量名与属性名相同，但是如果属性名中存在特殊字符，例如on:click或者v-model，\n" +
  "                则将会转换为大小写混排的变量名，例如onClick和vModel。\n" +
  "            @mandatory [是否非空] 是否必须设置该属性，且属性值不能是空值或者空字符串\n" +
  "            @optional [是否可选] 如果不是可选属性，则调用时必须传入该属性，但是属性值允许为空\n" +
  "            @runtime [是否运行时属性] 只有标签是宏标签时起作用。对于宏标签，非运行时属性必须是编译期可以确定的具体值，且在运行期不存在。\n" +
  "                 而运行时属性在标签编译时对应于Expression类型，同时存在于运行期\n" +
  "            @internal [是否内部] 内部属性不出现在IDE的提示信息中\n" +
  "            @deprecated [是否已废弃] 已废弃的属性不推荐在程序中继续被使用\n" +
  "            @defaultValue [缺省值] 当外部调用标签时没有指定属性时会使用缺省值\n" +
  "            -->\n" +
  "            <attr name=\"!xml-name\" varName=\"var-name\" displayName=\"string\" type=\"generic-type\" stdDomain=\"std-domain\"\n" +
  "                  mandatory=\"!boolean=false\" implicit=\"!boolean=false\" optional=\"!boolean=false\"\n" +
  "                  internal=\"!boolean=false\" runtime=\"!boolean=false\"\n" +
  "                  defaultValue=\"string\" deprecated=\"!boolean=false\"\n" +
  "                  xdef:unique-attr=\"name\" xdef:name=\"XplTagAttribute\"\n" +
  "            >\n" +
  "                <description>string</description>\n" +
  "            </attr>\n" +
  "\n" +
  "            <!--\n" +
  "            在普通标签上标记xpl:slot，表示将slot和该节点合并，然后再调用render\n" +
  "\n" +
  "            @multiple 是否允许存在多个指定名称的slot。如果multiple为true，则实际传入的是列表对象\n" +
  "            @slotType slot是被编译为渲染函数还是直接作为XNode数据节点\n" +
  "            @outputMode 当slotType=renderer的时候起作用。如果不设置，则缺省值与标签的outputMode相同。\n" +
  "            -->\n" +
  "            <slot name=\"!var-name\" varName=\"var-name\" displayName=\"string\" stdDomain=\"var-name\" type=\"generic-type\"\n" +
  "                  mandatory=\"!boolean=false\" multiple=\"!boolean=false\" schema=\"v-path\" runtime=\"!boolean=false\"\n" +
  "                  slotType=\"enum:io.nop.xlang.xpl.XplSlotType=renderer\"\n" +
  "                  deprecated=\"!boolean=false\" xdef:unique-attr=\"name\"\n" +
  "                  outputMode=\"enum:io.nop.xlang.ast.XLangOutputMode\"\n" +
  "                  xdef:name=\"XplTagSlot\"\n" +
  "            >\n" +
  "                <arg name=\"!string\" xdef:unique-attr=\"name\" displayName=\"string\" type=\"generic-type\"\n" +
  "                     deprecated=\"!boolean=false\" stdDomain=\"string\" mandatory=\"!boolean=false\" defaultValue=\"any\"\n" +
  "                     implicit=\"!boolean=false\"\n" +
  "                     xdef:name=\"XplTagSlotArg\"\n" +
  "                >\n" +
  "                    <description>string</description>\n" +
  "                </arg>\n" +
  "                <attr xdef:ref=\"XplTagAttribute\"/>\n" +
  "                <description>string</description>\n" +
  "            </slot>\n" +
  "\n" +
  "            <!-- 对标签的参数进行校验 -->\n" +
  "            <validator>xpl</validator>\n" +
  "\n" +
  "            <return type=\"generic-type\" stdDomain=\"var-name\" xdef:bean-prop=\"tagReturn\" xdef:name=\"XplTagReturn\">\n" +
  "                <description>string</description>\n" +
  "            </return>\n" +
  "\n" +
  "            <source xdef:mandatory=\"true\">xml</source>\n" +
  "\n" +
  "        </xdef:unknown-tag>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xdef_text_134
let xdef_text_134 : String = "<!--\n" +
  "在xmeta.xdef的基础上增加了一些扩展字段。明确校验这些扩展字段\n" +
  "-->\n" +
  "<meta xdef:base=\"xmeta.xdef\" x:extends=\"xmeta.xdef\" xdef:check-ns=\"gen,ui,orm,graphql\"\n" +
  "      xmlns:ui=\"ui\" xmlns:orm=\"orm\" xmlns:graphql=\"graphql\"\n" +
  "      x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "<!--    <props>-->\n" +
  "<!--        <prop ui:show=\"string\" graphql:type=\"string\" />-->\n" +
  "<!--    </props>-->\n" +
  "\n" +
  "</meta>"

///|
///文本常量 xdef_text_135
let xdef_text_135 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "@biz:allowGetDeleted\n" +
  "@biz:allowLeftJoinProps\n" +
  "-->\n" +
  "<meta xdef:bean-package=\"io.nop.xlang.xmeta.impl\" xdef:name=\"ObjMetaImpl\" xdef:ref=\"schema/obj-schema.xdef\"\n" +
  "      tagSet=\"tag-set\" xmlName=\"string\" modelNameProp=\"string\" modelVersionProp=\"string\"\n" +
  "      version=\"string\" defaultExtends=\"v-path\"\n" +
  "      parseForHtml=\"boolean\" parseKeepComment=\"boolean\"\n" +
  "      biz:allowLeftJoinProps=\"csv-set\" biz:allowGetDeleted=\"boolean\"\n" +
  "      parserClass=\"class-name\" checkNs=\"csv-set\" propNs=\"csv-set\"\n" +
  "      biz:refsNeedToCheckWhenDelete=\"csv-set\"\n" +
  "      x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:biz=\"biz\"\n" +
  ">\n" +
  "    <entityName>class-name</entityName>\n" +
  "\n" +
  "    <primaryKey>word-set</primaryKey>\n" +
  "\n" +
  "    <!--\n" +
  "    用于显示的字段，例如displayName等。选择控件会使用该字段\n" +
  "    -->\n" +
  "    <displayProp>string</displayProp>\n" +
  "\n" +
  "    <keys xdef:key-attr=\"name\" xdef:body-type=\"list\">\n" +
  "        <!--\n" +
  "        除主键之外的其他唯一键\n" +
  "        -->\n" +
  "        <key name=\"!string\" props=\"!word-set\" displayName=\"string\" xdef:name=\"ObjKeyModel\"/>\n" +
  "    </keys>\n" +
  "\n" +
  "    <!--\n" +
  "    过滤条件。会追加到GraphQL的query查询条件中。因为在update和view的时候也会使用检查这里的过滤条件，\n" +
  "    所以一般就是简单的等于条件的过滤，暂时不考虑更复杂的查询条件。更复杂的业务相关的查询条件应该写在Biz或者sql-lib文件中\n" +
  "    -->\n" +
  "    <filter>filter-bean</filter>\n" +
  "\n" +
  "    <!-- 排序条件。追加到GraphQL的query查询条件中 -->\n" +
  "    <orderBy xdef:ref=\"query/order-by.xdef\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    树形结构\n" +
  "    @parentProp 对应于parentId等指向父节点的字段\n" +
  "    @childrenProp 对应于父对象中对应于子对象的集合属性，例如children\n" +
  "    @levelProp 树形结构的级别树形，例如level=1表示一级节点，2表示二级节点等。如果为空，则使用parentId=__null来过滤得到根节点\n" +
  "    @rootLevelValue 根节点所对应的level字段的值\n" +
  "    -->\n" +
  "    <tree isLeafProp=\"string\" parentProp=\"!string\" childrenProp=\"string\" rootParentValue=\"string\"\n" +
  "          levelProp=\"string\" rootLevelValue=\"string\" sortProp=\"string\" xdef:name=\"ObjTreeModel\"/>\n" +
  "\n" +
  "    <defines xdef:key-attr=\"name\" xdef:body-type=\"list\">\n" +
  "        <define name=\"!var-name\" xdef:ref=\"schema/schema.xdef\"/>\n" +
  "    </defines>\n" +
  "\n" +
  "    <selections xdef:key-attr=\"id\" xdef:body-type=\"list\">\n" +
  "        <!--\n" +
  "        字段选择集合, 采用GraphQL的fieldSelection格式\n" +
  "        -->\n" +
  "        <selection id=\"!var-name\" displayName=\"string\"\n" +
  "                   xdef:name=\"ObjSelectionMeta\" xdef:bean-body-prop=\"mapping\">field-selection</selection>\n" +
  "    </selections>\n" +
  "\n" +
  "</meta>"

///|
///文本常量 xdef_text_136
let xdef_text_136 : String = "<!-- 通用的xml格式 -->\n" +
  "\n" +
  "<_ x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "   xdef:value=\"xml\" xdef:unknown-attr=\"string\">\n" +
  "</_>"

///|
///文本常量 xdef_text_137
let xdef_text_137 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<xdef:unknown-tag x:schema=\"/nop/schema/xdef.xdef\" xdef:ref=\"XplNode\"\n" +
  "                  xdef:unknown-attr=\"any\" xdef:check-ns=\"xpl\"\n" +
  "                  xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                  xmlns:xpl=\"xpl\">\n" +
  "\n" +
  "    <!--\n" +
  "    XPL标签。xpl内置属性的处理顺序与本节点上属性的声明顺序相同，即按照如下顺序\n" +
  "      xpl:enableNs, xpl:disableNs, xpl:slot, xpl:slotArgs， ...\n" +
  "\n" +
  "    - xpl:slot和xpl:slotArgs仅在自定义标签的实现代码中使用，用于标记具名slot的位置和缺省内容。\n" +
  "    - xpl:slotScope仅在调用自定义标签时使用，用于在具名slot上标明slot中可以使用的函数参数列表\n" +
  "\n" +
  "    @xpl:enableNs 启用指定名字空间\n" +
  "    @xpl:disableNs 禁用指定名字空间，*表示禁用所有名字空间。被禁用的名字空间中的自定义标签会被作为文本标签处理。如果禁用了xpl名字空间，则\n" +
  "        所有xpl特定的属性都会被作为普通文本属性被处理。\n" +
  "\n" +
  "    @xpl:slot 用于标记xpl标签的slot部分，它的值为slot名称，在标签声明中必须存在该slot的定义。\n" +
  "    @xpl:slotArgs  声明xpl:slot时传入的参数，格式为Map，例如\n" +
  "       <xui:Buttons xpl:slot=\"buttons\" xpl:slotArgs=\"{a:1,b:x+y,c:'xxx'}\">\n" +
  "            <Button name=\"ss\"/>\n" +
  "        </xui:Buttons>\n" +
  "\n" +
  "    @xpl:attrs 表达式返回Map集合，它们将作为节点的属性被处理。如果xpl:attrs的值为编译期表达式，且在编译期返回Map，则它在编译期会实现属性展开。例如\n" +
  "      <my:MyTag xpl:attrs=\"#{a:1,b:2}\" /> 等价于 <my:MyTag a=\"\u{24}{1}\" b=\"\u{24}{2}\" />\n" +
  "\n" +
  "    @xpl:outputMode 指定本节点的输出模式，如果不指定，则继承上下文环境的输出模式。\n" +
  "    @xpl:lib 引入标签库。等价于执行c:import指令。例如\n" +
  "      <my:MyTag xpl:lib=\"/test/my.xlib\" /> 等价于\n" +
  "      <c:import lib=\"/test/my.xlib\" /> <my:MyTag />。\n" +
  "\n" +
  "    @xpl:dump 如果设置为true，则输出标签的AST树。\n" +
  "\n" +
  "    @xpl:skipIf 如果返回false，则跳过本节点自身，相当于只编译节点的body部分。例如\n" +
  "      <my:MyTag xpl:skipIf=\"true\"><body/></my:MyTag> 等价于 <body/>\n" +
  "    @xpl:if 当条件满足的时候才输出本标签及其body。类似于vue框架的v-if机制\n" +
  "    @xpl:is 类似于vue框架的is属性，用于动态指定标签名。\n" +
  "    @xpl:return 标签的返回值所对应的变量。例如 <my:MyTag xpl:return=\"x\" /> 等价于 var x = xpl `<my:MyTag/>`\n" +
  "    @xpl:invert 对标签的返回值取反。\n" +
  "\n" +
  "    @xpl:ignoreExpr 如果设置为true，则当前节点以及其子节点忽略\u{24}{}包裹起来的EL表达式，而直接把它们作为文本输出\n" +
  "\n" +
  "    @xpl:ignoreTag 如果设置为true，则当前节点及其子节点忽略标签处理器，把所有标签都作为文本输出标签处理。\n" +
  "\n" +
  "    @xpl:allowUnknownTag 缺省情况下所有带有名字空间的标签都被看作是对标签库函数的调用，当发现对应的标签库函数定义不存在时会抛出异常。\n" +
  "      如果设置了xpl:allowUnknownTag=true，则未识别的标签将作为普通文本输出标签被处理。\n" +
  "\n" +
  "    @xpl:slotScope 仅用于xpl自定义标签的具名slot节点。类似于vue组件上的#scope属性，用于声明slot中可用的参数列表，对应于xpl:slotArgs中传入的变量集合。\n" +
  "    -->\n" +
  "    <xdef:define xdef:name=\"XplNode\" xdef:unknown-attr=\"any\"  xdef:value=\"any\"\n" +
  "                 xpl:enableNs=\"csv-set\" xpl:disableNs=\"csv-set\"\n" +
  "                 xpl:slot=\"var-name\" xpl:slotArgs=\"expr\" xpl:slotScope=\"slot-scope\"\n" +
  "                 xpl:attrs=\"expr\" xpl:outputMode=\"enum:io.nop.xlang.ast.XLangOutputMode\"\n" +
  "                 xpl:lib=\"v-path\" xpl:dump=\"boolean\"\n" +
  "                 xpl:skipIf=\"expr\" xpl:if=\"expr\"\n" +
  "                 xpl:is=\"#xml-name\" xpl:return=\"var-name\"\n" +
  "                 xpl:invert=\"boolean\"\n" +
  "                 xpl:ignoreExpr=\"boolean\" xpl:ignoreTag=\"boolean\"\n" +
  "                 xpl:allowUnknownTag=\"boolean\"\n" +
  "    >\n" +
  "        <!--\n" +
  "        decorator机制用于实现对容器结构的抽象，它可以将嵌套的包装节点转换为线性列表形式。例如\n" +
  "        <div>\n" +
  "           <xpl:decorator>\n" +
  "              <windowing />\n" +
  "              <dialog />\n" +
  "           </xpl:decorator>\n" +
  "           <child/>\n" +
  "        </div>\n" +
  "        等价于\n" +
  "        <windowing>\n" +
  "           <dialog>\n" +
  "              <div>\n" +
  "                <child />\n" +
  "              </div>\n" +
  "           </dialog>\n" +
  "        </windowing>\n" +
  "        -->\n" +
  "        <xpl:decorator>xpl</xpl:decorator>\n" +
  "\n" +
  "        <!--\n" +
  "        用在xpl:decorator内部，用于在复杂的包装结构标识出嵌入位置。例如\n" +
  "        <div>\n" +
  "          <xpl:decorator>\n" +
  "             <windowing>\n" +
  "                <title/>\n" +
  "                <xpl:decorated/>\n" +
  "             </windowing>\n" +
  "          </xpl:decorator>\n" +
  "        </div>\n" +
  "\n" +
  "        等价于\n" +
  "        <windowing>\n" +
  "          <title/>\n" +
  "          <div/>\n" +
  "        </windowing>\n" +
  "        -->\n" +
  "        <xpl:decorated/>\n" +
  "        <xdef:unknown-tag xpl:unknown-attr=\"any\" xdef:ref=\"XplNode\"/>\n" +
  "    </xdef:define>\n" +
  "</xdef:unknown-tag>"

///|
///文本常量 xdef_text_138
let xdef_text_138 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "类似xslt的tree转换规则定义\n" +
  "-->\n" +
  "<transform x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "           xmlns:x=\"/nop/schema/xdsl.xdef\" xdef:bean-package=\"io.nop.xlang.xt.model\"\n" +
  "           xdef:prop-ns=\"xt\"\n" +
  "           xdef:name=\"XtTransformModel\" xmlns:xt=\"/nop/schema/xt.xdef\"\n" +
  ">\n" +
  "    <!--\n" +
  "    导入其他的xt转换规则定义\n" +
  "    @prefix 为了避免和当前文件中定义的名称冲突，可以为导入的mapping和transform规则id增加前缀。\n" +
  "    -->\n" +
  "    <import xdef:unique-attr=\"from\" from=\"!v-path\" prefix=\"string\" xdef:name=\"XtImportModel\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    按标签名映射到不同的规则\n" +
  "    @inherits 继承其它mapping规则，允许替换\n" +
  "    -->\n" +
  "    <mapping id=\"!var-name\" inherits=\"csv-set\" xdef:name=\"XtMappingModel\"\n" +
  "             xdef:allow-multiple=\"true\" xdef:unique-attr=\"id\">\n" +
  "        <match tag=\"!xml-name\" xdef:ref=\"XtRuleGroupModel\" xdef:name=\"XtMappingMatchModel\" xdef:unique-attr=\"tag\"/>\n" +
  "        <default xdef:ref=\"XtRuleGroupModel\"/>\n" +
  "    </mapping>\n" +
  "\n" +
  "    <template id=\"!var-name\" xdef:allow-multiple=\"true\" xdef:unique-attr=\"id\"\n" +
  "              xdef:ref=\"XtRuleGroupModel\" xdef:name=\"XtTemplateModel\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    缺省执行main规则进行转换。转换生成的根节点上可能标注了x:schema，用于标识输出节点的schema定义\n" +
  "    -->\n" +
  "    <main xdef:ref=\"XtRuleGroupModel\"/>\n" +
  "\n" +
  "    <xdef:define xdef:name=\"XtRuleModel\" xdef:bean-implements-types=\"io.nop.xlang.xt.model.IXtRuleModel\"/>\n" +
  "\n" +
  "    <xdef:define xdef:name=\"XtRuleGroupModel\" xdef:ref=\"XtRuleModel\"\n" +
  "                  xdef:body-type=\"list\" xdef:bean-sub-type-prop=\"xtType\" xdef:bean-value-prop=\"value\" xdef:value=\"xt-value\"\n" +
  "                  xdef:bean-body-prop=\"body\" xdef:bean-body-type=\"List&lt;io.nop.xlang.xt.model.XtRuleModel>\">\n" +
  "        <!--\n" +
  "        应用指定template\n" +
  "        @xpath 选择目标节点，只会匹配第一个满足要求的节点。如果要对多个节点进行处理，需要使用xt:each。如果不指定,则标识应用于当前节点\n" +
  "        -->\n" +
  "        <xt:apply-template id=\"!string\" xpath=\"xpath\" mandatory=\"!boolean=false\"\n" +
  "                           xdef:name=\"XtApplyTemplateModel\" xdef:ref=\"XtRuleGroupModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        应用指定mapping\n" +
  "        @xpath 选择目标节点，只会匹配第一个满足要求的节点。如果要对多个节点进行处理，需要使用xt:each\n" +
  "        -->\n" +
  "        <xt:apply-mapping id=\"!string\" xpath=\"xpath\" mandatory=\"!boolean=false\"\n" +
  "                          xdef:name=\"XtApplyMappingModel\" xdef:ref=\"XtRuleGroupModel\"/>\n" +
  "\n" +
  "        <xt:copy-node xpath=\"xpath\" mandatory=\"!boolean=false\"\n" +
  "                      xdef:name=\"XtCopyNodeModel\" xdef:ref=\"XtRuleModel\"/>\n" +
  "\n" +
  "        <xt:copy-body xpath=\"xpath\" mandatory=\"!boolean=false\" xdef:name=\"XtCopyBodyModel\" xdef:ref=\"XtRuleModel\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        作为XNode的value输出\n" +
  "        -->\n" +
  "        <xt:value mandatory=\"!boolean=false\" xdef:name=\"XtValueModel\" xdef:ref=\"XtRuleModel\">xt-value</xt:value>\n" +
  "\n" +
  "        <!--\n" +
  "        执行代码来输出转换结果\n" +
  "        -->\n" +
  "        <xt:gen xpath=\"xpath\" xdef:name=\"XtGenModel\" xdef:ref=\"XtRuleModel\">xpl-node</xt:gen>\n" +
  "\n" +
  "        <xt:script xpath=\"xpath\" xdef:name=\"XtScriptModel\" xdef:ref=\"XtRuleModel\">xpl</xt:script>\n" +
  "\n" +
  "        <!--\n" +
  "        对于xpath选中的一组节点，每一个都应用body段的规则\n" +
  "        -->\n" +
  "        <xt:each xpath=\"xpath\" xdef:ref=\"XtRuleGroupModel\" xdef:name=\"XtEachModel\"/>\n" +
  "\n" +
  "        <xt:choose xdef:name=\"XtChooseModel\" xdef:ref=\"XtRuleModel\">\n" +
  "            <when id=\"!string\" test=\"!xt-expr\" xdef:name=\"XtChooseWhenModel\" xdef:ref=\"XtRuleGroupModel\" xdef:unique-attr=\"id\"/>\n" +
  "            <otherwise xdef:ref=\"XtRuleGroupModel\"/>\n" +
  "        </xt:choose>\n" +
  "\n" +
  "        <xt:if test=\"!xt-expr\" xdef:ref=\"XtRuleGroupModel\" xdef:name=\"XtIfModel\"/>\n" +
  "\n" +
  "        <xdef:unknown-tag xdef:bean-tag-prop=\"tagName\" xt:xpath=\"xpath\"\n" +
  "                          xdef:ref=\"XtRuleGroupModel\" xt:attrs=\"expr\" xdef:unknown-attr=\"xt-value\"\n" +
  "                          xdef:bean-unknown-attrs-prop=\"attrs\"\n" +
  "                          xdef:name=\"XtCustomTagModel\"\n" +
  "                          xdef:body-type=\"list\" xdef:bean-sub-type-prop=\"xtType\"\n" +
  "                          xdef:bean-value-prop=\"value\" xdef:value=\"xt-value\"\n" +
  "                          xdef:bean-body-prop=\"body\"/>\n" +
  "\n" +
  "    </xdef:define>\n" +
  "\n" +
  "</transform>"

///|
///文本常量 xdef_text_139
let xdef_text_139 : String = "<!--\n" +
  "@className 外层 CSS 类名\n" +
  "@btnClassName 按钮 CSS 类名\n" +
  "@menuClassName 下拉菜单 CSS 类名\n" +
  "@block 块状样式\n" +
  "@size 尺寸，支持'xs'、'sm'、'md' 、'lg'\n" +
  "@align 位置，可选'left'或'right'\n" +
  "@iconOnly 只显示 icon\n" +
  "@defaultIsOpened 默认是否打开\n" +
  "@closeOnOutside 点击外侧区域是否收起,缺省为true\n" +
  "@closeOnClick 点击按钮后自动关闭下拉菜单\n" +
  "@trigger click 或 hover,触发方式\n" +
  "@hideCaret 隐藏下拉图标\n" +
  "-->\n" +
  "<actionGroup x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "             xmlns:xui=\"xui\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "             id=\"!string\" icon=\"string\" label=\"string\" batch=\"boolean\" level=\"string\"\n" +
  "             xdef:bean-tag-prop=\"type\"\n" +
  "             className=\"string\" btnClassName=\"string\" block=\"boolean\"\n" +
  "             size=\"string\" iconOnly=\"boolean\" defaultIsOpened=\"boolean\"\n" +
  "             closeOnClick=\"boolean\" closeOnOutside=\"boolean\"\n" +
  "             trigger=\"string\" hideCaret=\"boolean\"\n" +
  "             xdef:name=\"UiActionGroupModel\" xui:role=\"csv-set\" xui:permissions=\"csv-set\">\n" +
  "    <disabledOn>string</disabledOn>\n" +
  "    <visibleOn>string</visibleOn>\n" +
  "    <action id=\"!string\" xdef:ref=\"action.xdef\" xdef:unique-attr=\"id\"/>\n" +
  "    <onEvent>xjson-map</onEvent>\n" +
  "</actionGroup>"

///|
///文本常量 xdef_text_140
let xdef_text_140 : String = "<!--\n" +
  "@onClick 点击事件的响应函数，内容为js代码。上下文中存在props变量\n" +
  "@link actionType=link时起作用。用来指定跳转地址，跟 url 不同的是，这是单页跳转方式，不会渲染浏览器，请指定平台内页面地址。可用 \u{24}{xxx} 取值。\n" +
  "@url actionType=url时，url和blank参数起作用，用于浏览器整体跳转\n" +
  "-->\n" +
  "<action x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "        xmlns:xui=\"xui\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "\n" +
  "        id=\"!string\" label=\"string\" icon=\"string\" iconClassName=\"string\" iconOnly=\"boolean\"\n" +
  "        rightIcon=\"string\" rightIconClassName=\"string\" batch=\"boolean\"\n" +
  "        active=\"boolean\" activeLevel=\"string\" activeClassName=\"string\" block=\"boolean\"\n" +
  "        actionType=\"string\" close=\"boolean-or-string\"\n" +
  "        xui:role=\"csv-set\" xui:permissions=\"csv-set\"\n" +
  "        tooltip=\"string\" disabledTip=\"string\" tooltipPlacement=\"string\"\n" +
  "        onClick=\"string\" hotKey=\"string\"\n" +
  "        level=\"string\" size=\"string\" required=\"csv-list\"\n" +
  "        target=\"string\" redirect=\"string\" reload=\"string\" countDown=\"int\" countDownTpl=\"string\"\n" +
  "        link=\"string\" url=\"string\" blank=\"boolean\" copyFormat=\"string\" content=\"string\"\n" +
  "        xdef:bean-package=\"io.nop.xui.model\"\n" +
  "        xdef:name=\"UiActionModel\" xdef:bean-tag-prop=\"type\" xdef:check-ns=\"xui,gql\">\n" +
  "\n" +
  "    <confirmText>string</confirmText>\n" +
  "    <disabledOn>string</disabledOn>\n" +
  "    <visibleOn>string</visibleOn>\n" +
  "\n" +
  "    <!--\n" +
  "    可以通过body定制按钮的显示\n" +
  "    -->\n" +
  "    <body>xjson</body>\n" +
  "\n" +
  "    <api xdef:ref=\"api.xdef\"/>\n" +
  "\n" +
  "    <initApi xdef:ref=\"api.xdef\"/>\n" +
  "\n" +
  "    <messages xdef:bean-class=\"java.util.Map\">\n" +
  "        <success>string</success>\n" +
  "        <failed>string</failed>\n" +
  "    </messages>\n" +
  "\n" +
  "    <!--\n" +
  "    @size sm/lg/xl/full控制不同的大小。full表示全屏\n" +
  "    @closeOnSubmit 对话框内 submitScope=surface 的表单提交成功后自动关闭对话框（AMIS语义，Flux支持）\n" +
  "    -->\n" +
  "    <dialog page=\"!name-or-v-path\" height=\"string\" width=\"string\" size=\"string\" closeOnEsc=\"boolean\"\n" +
  "            closeOnOutside=\"boolean\" showCloseButton=\"boolean\" noActions=\"boolean\"\n" +
  "            closeOnSubmit=\"boolean\"\n" +
  "            title=\"string\"\n" +
  "            xdef:name=\"UiDialogModel\">\n" +
  "        <data>xjson</data>\n" +
  "\n" +
  "        <actions xdef:body-type=\"list\" xdef:key-attr=\"id\" xdef:bean-body-type=\"List&lt;io.nop.xui.model.IUiActionModel>\">\n" +
  "            <action id=\"!string\" xdef:ref=\"UiActionModel\"/>\n" +
  "            <actionGroup\n" +
  "                         id=\"!string\" icon=\"string\" label=\"string\" batch=\"boolean\" level=\"string\"\n" +
  "                         xdef:bean-tag-prop=\"type\"\n" +
  "                         className=\"string\" btnClassName=\"string\" block=\"boolean\"\n" +
  "                         size=\"string\" iconOnly=\"boolean\" defaultIsOpened=\"boolean\"\n" +
  "                         closeOnClick=\"boolean\" closeOnOutside=\"boolean\"\n" +
  "                         trigger=\"string\" hideCaret=\"boolean\"\n" +
  "                         xdef:name=\"UiActionGroupModel\" xui:role=\"csv-set\" xui:permissions=\"csv-set\">\n" +
  "                <disabledOn>string</disabledOn>\n" +
  "                <visibleOn>string</visibleOn>\n" +
  "                <action id=\"!string\" xdef:ref=\"UiActionModel\" xdef:unique-attr=\"id\"/>\n" +
  "            </actionGroup>\n" +
  "        </actions>\n" +
  "    </dialog>\n" +
  "\n" +
  "    <drawer xdef:ref=\"UiDialogModel\" />\n" +
  "\n" +
  "    <feedback xdef:ref=\"UiDialogModel\"/>\n" +
  "\n" +
  "    <!-- Deprecated: AMIS 框架专用（amis 渲染已整体 deprecated，仅 legacy 运行时使用），Flux 不使用。Flux 请使用 onClick。参见 docs-for-ai/04-reference/amis-legacy-deprecation.md -->\n" +
  "    <onEvent>xjson-map</onEvent>\n" +
  "\n" +
  "    <!-- flux框架使用，不使用onEvent -->\n" +
  "    <onClick>xjson-map</onClick>\n" +
  "</action>"

///|
///文本常量 xdef_text_141
let xdef_text_141 : String = "<actions x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "         xmlns:xdef=\"/nop/schema/xdef.xdef\" xdef:bean-body-type=\"List&lt;io.nop.xui.model.IUiActionModel>\"\n" +
  "         xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "    <action id=\"!string\" xdef:ref=\"action.xdef\"/>\n" +
  "    <actionGroup id=\"!string\" xdef:ref=\"action-group.xdef\"/>\n" +
  "</actions>"

///|
///文本常量 xdef_text_142
let xdef_text_142 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "@convertKeyToPath 是否将a.b.c这种路径重新组装为对象。缺省为true\n" +
  "@dataType 设置为form时，将按照application/x-www-form-urlencoded格式提交。\n" +
  "    \"dataType\": \"form-data\"，可配置发送体格式为multipart/form-data。表单中包含文件类型时，自动使用这一类型\n" +
  "@cache 缓存时间，单位为毫秒。在一段时间内多次请求只会返回缓存的记录。\n" +
  "@responseType 配置为blob表示文件下载\n" +
  "@replaceData 返回的数据是否替换掉当前的数据，默认为 false（即追加），设置为true就是完全替换当前数据。\n" +
  "@autoRefresh 当所依赖的参数发生变化的时候，是否自动刷新。缺省为true\n" +
  "@withFormData 明确在data部分中包含form表单中的字段\n" +
  "-->\n" +
  "<api xmlns:x=\"/nop/schema/xdsl.xdef\" x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "     xmlns:xdef=\"/nop/schema/xdef.xdef\" xdef:check-ns=\"gql\" xmlns:gql=\"gql\"\n" +
  "     xdef:name=\"UiApiModel\" xdef:bean-package=\"io.nop.xui.model\"\n" +
  "     url=\"#!string\" method=\"string\" convertKeyToPath=\"boolean\"\n" +
  "     dataType=\"string\" cache=\"int\" responseType=\"string\" gql:selection=\"string\"\n" +
  "      replaceData=\"boolean\" autoRefresh=\"boolean\" withFormData=\"boolean\"\n" +
  "      includeScope=\"string\">\n" +
  "\n" +
  "    <headers>xjson-map</headers>\n" +
  "\n" +
  "    <data>xjson</data>\n" +
  "\n" +
  "    <!--\n" +
  "    仅当满足条件的时候才触发\n" +
  "    -->\n" +
  "    <sendOn>string</sendOn>\n" +
  "\n" +
  "    <!--\n" +
  "    如果开启了自动刷新，这里显式的配置需要跟踪的变量。例如\"trackExpression\": \"\u{24}{a}\"\n" +
  "    -->\n" +
  "    <trackExpression>string</trackExpression>\n" +
  "\n" +
  "    <!--\n" +
  "    对返回的结果数据进行转换\n" +
  "    -->\n" +
  "    <responseData>xjson-map</responseData>\n" +
  "\n" +
  "    <!--\n" +
  "    对请求数据执行转换的函数，参数为api\n" +
  "    -->\n" +
  "    <requestAdaptor>string</requestAdaptor>\n" +
  "\n" +
  "    <!--\n" +
  "      对结果数据进行转换的函数，参数为(payload, response, api)，返回格式为response格式\n" +
  "    -->\n" +
  "    <adaptor>string</adaptor>\n" +
  "</api>"

///|
///文本常量 xdef_text_143
let xdef_text_143 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "单个字段对应的界面描述\n" +
  "\n" +
  "@editMode 编辑模式。view/edit/query/list-view/list-edit/list-query等\n" +
  "@control 直接指定使用的控件类型\n" +
  "@multiValue 如果为true，则表示是多个值。一般为逗号分隔的字符串\n" +
  "@joinValues 当multiValue为true的时候，表示是否是逗号分隔的字符串\n" +
  "@custom 如果为false，则id必须是meta中定义的字段名。如果不是，则会报错。\n" +
  "  用于防止拼写错误或者字段从数据模型中删除后出现无效引用\n" +
  "@selectFirst 对于Options选项，默认选中第一个\n" +
  "@ui:supportFileLink 允许直接输入文件链接作为附件或者图片\n" +
  "-->\n" +
  "<disp id=\"!string\" label=\"boolean-or-string\" editMode=\"xml-name\" prop=\"string\" custom=\"!boolean=false\"\n" +
  "      depends=\"csv-set\" width=\"string\"\n" +
  "      domain=\"xml-name\" stdDomain=\"std-domain\" control=\"xml-name\"\n" +
  "      maxLength=\"int\" minLength=\"int\" minRows=\"int\" charCase=\"string\"\n" +
  "      matchRegexp=\"string\" uploadUrl=\"string\" defaultValue=\"string\"\n" +
  "      selectFirst=\"boolean\" maxUploadSize=\"long-size\" ui:supportFileLink=\"boolean\"\n" +
  "      ui:pickerUrl=\"string\" biz:moduleId=\"string\" ui:shortcuts=\"string\"\n" +
  "      filterOp=\"string\" sourceUrl=\"string\" multiValue=\"!boolean=false\" joinValues=\"!boolean=true\"\n" +
  "      xdef:name=\"UiDisplayMeta\" xdef:bean-package=\"io.nop.xui.model\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\" x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:ui=\"ui\" xmlns:biz=\"biz\"\n" +
  ">\n" +
  "    <bizObjName>string</bizObjName>\n" +
  "\n" +
  "    <idProp>string</idProp>\n" +
  "    <displayProp>string</displayProp>\n" +
  "\n" +
  "    <!--\n" +
  "    对于对象属性或者对象列表属性，使用xview文件中定义的page去显示\n" +
  "    @path 如果对应于xview文件所在路径，则page/grid/form属性必须有一个为非空，根据它们动态构建一个页面。\n" +
  "          也可以直接指定page.yaml文件，直接复用已有的文件。\n" +
  "          如果为空，则试图根据当前模型文件路径猜测得到一个view模型文件路径\n" +
  "    @buttonLabel 如果不为空，则表示使用弹出页面显示。\n" +
  "    -->\n" +
  "    <view path=\"v-path\" page=\"string\" grid=\"string\" form=\"string\" buttonLabel=\"string\"\n" +
  "          xdef:name=\"UiRefViewModel\" addable=\"boolean\" removable=\"boolean\" editable=\"boolean\"\n" +
  "          title=\"string\">\n" +
  "        <data>xjson</data>\n" +
  "        <!--\n" +
  "        嵌入页面/网格的 delta 合并内容：经 WebPageHelper.applyViewOverride（JsonMerger 语义）\n" +
  "        应用到 refView 加载后的基础 JSON 上。map 按 key 合并（! 前缀强制覆盖）、list 按唯一键\n" +
  "        (id/name) 合并、无唯一键整段替换。为 null/空时基础输出不变。\n" +
  "        -->\n" +
  "        <override>xjson</override>\n" +
  "        <actions xdef:ref=\"actions.xdef\"/>\n" +
  "    </view>\n" +
  "\n" +
  "    <!--\n" +
  "    @blank 是否打开新页面\n" +
  "    -->\n" +
  "    <href url=\"!string\" label=\"string\" blank=\"boolean\" xdef:name=\"UiHrefModel\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    对于对象属性或者对象列表属性，通过selection来指定graphql查询字段。\n" +
  "    如果不指定，则可以根据view配置的form或者grid来推定\n" +
  "    -->\n" +
  "    <selection>field-selection</selection>\n" +
  "\n" +
  "    <if>string</if>\n" +
  "\n" +
  "    <visibleOn>string</visibleOn>\n" +
  "    <disabledOn>string</disabledOn>\n" +
  "    <readonlyOn>string</readonlyOn>\n" +
  "    <requiredOn>string</requiredOn>\n" +
  "\n" +
  "    <!--\n" +
  "    根据propMeta, dispMeta, mode等参数生成控件描述\n" +
  "    -->\n" +
  "    <gen-control>xpl-xjson</gen-control>\n" +
  "\n" +
  "    <validator>xjson-map</validator>\n" +
  "\n" +
  "    <className>string</className>\n" +
  "    <classNameExpr>string</classNameExpr>\n" +
  "\n" +
  "    <!-- 输入框中的缺省提示信息 -->\n" +
  "    <placeholder>string</placeholder>\n" +
  "\n" +
  "    <!-- 录入界面上显示的提示信息 -->\n" +
  "    <hint>string</hint>\n" +
  "\n" +
  "    <desc>string</desc>\n" +
  "\n" +
  "    <actions xdef:ref=\"actions.xdef\"/>\n" +
  "</disp>"

///|
///文本常量 xdef_text_144
let xdef_text_144 : String = "<!--\n" +
  "表单模型\n" +
  "@title 表单作为弹出页面使用时对应的对话框标题\n" +
  "@editMode [控件编辑模式] edit:编辑模式, add:新增模式, view:查看模式, query:查询条件。不同的模式下使用的控件可能不同\n" +
  "@layoutControl 如果设置为wizard，则表示采用向导布局来组织页面。如果设置为tabs，则采用标签页来组织页面。\n" +
  "@resetAfterSubmit 提交表单成功后，重置当前表单至初始状态\n" +
  "@persistData 表单默认在重置之后（切换页面、弹框中表单关闭表单），会自动清空掉表单中的所有数据，\n" +
  "  如果你想持久化保留当前表单项的数据而不清空它，那么通过 Form 配置 persistData: \"xxx\"，指定一个 key ，来实现数据持久化保存\n" +
  "\n" +
  "@preventEnterSubmit 表单默认情况下回车就会提交，如果想阻止这个行为，可以设置为false\n" +
  "@interval initApi的调用间隔。Form 支持轮询初始化接口。\n" +
  "@checkInterval 轮询请求的时间间隔，默认为 3 秒。设置 asyncApi 才有效\n" +
  "@initCheckInterval 设置了 initAsyncApi 以后，默认拉取的时间间隔\n" +
  "@initFetch 设置了 initApi 或者 initAsyncApi 后，默认会开始就发请求，设置为 false 后就不会起始就请求接口\n" +
  "@silentPolling 配置刷新时是否显示加载动画\n" +
  "-->\n" +
  "<form id=\"string\" title=\"string\" label=\"string\" editMode=\"xml-name\" layoutMode=\"var-name\" layoutControl=\"xml-name\"\n" +
  "      size=\"string\" defaultColumnRatio=\"int\"\n" +
  "      submitOnChange=\"boolean\" submitOnInit=\"boolean\"\n" +
  "      resetAfterSubmit=\"boolean\" reload=\"string\" target=\"string\" redirect=\"string\"\n" +
  "      persistData=\"string\" persistDataKeys=\"csv-set\" preventEnterSubmit=\"boolean\"\n" +
  "      labelAlign=\"string\" labelWidth=\"string\" submitText=\"string\" wrapWithPanel=\"boolean\"\n" +
  "      inheritData=\"boolean\" promptPageLeave=\"boolean\" interval=\"int\"\n" +
  "      checkInterval=\"int\" initCheckInterval=\"int\"\n" +
  "      initFetch=\"boolean\" silentPolling=\"boolean\" canAccessSuperData=\"boolean\"\n" +
  "      xdef:name=\"UiFormModel\" xdef:bean-package=\"io.nop.xui.model\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\" x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <objMeta>v-path</objMeta>\n" +
  "\n" +
  "    <className>string</className>\n" +
  "    <bodyClassName>string</bodyClassName>\n" +
  "    <panelClassName>string</panelClassName>\n" +
  "\n" +
  "    <layout>form-layout</layout>\n" +
  "\n" +
  "    <renderer>xpl-xjson</renderer>\n" +
  "\n" +
  "    <!--\n" +
  "    表单的静态初始化数据\n" +
  "    -->\n" +
  "    <data>xjson</data>\n" +
  "\n" +
  "    <api xdef:ref=\"api.xdef\"/>\n" +
  "\n" +
  "    <messages xdef:body-type=\"map\">\n" +
  "        <xdef:unknown-tag>string</xdef:unknown-tag>\n" +
  "<!--        <fetchSuccess>string</fetchSuccess>-->\n" +
  "<!--        <fetchFailed>string</fetchFailed>-->\n" +
  "<!--        <saveSuccess>string</saveSuccess>-->\n" +
  "<!--        <saveFailed>string</saveFailed>-->\n" +
  "    </messages>\n" +
  "\n" +
  "    <initApi xdef:ref=\"api.xdef\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    设置此属性后，表单提交发送保存接口后，还会继续轮询请求该接口，直到返回 finished 属性为 true 才 结束。\n" +
  "    -->\n" +
  "    <asyncApi xdef:ref=\"api.xdef\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    	Form 用来获取初始数据的 api,与 initApi 不同的是，会一直轮询请求该接口，直到返回 finished 属性为 true 才 结束。\n" +
  "   -->\n" +
  "    <initAsyncApi xdef:ref=\"api.xdef\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    用表达式来配置\n" +
  "    -->\n" +
  "    <initFetchOn>string</initFetchOn>\n" +
  "\n" +
  "    <!--\n" +
  "    通过表达式来配置停止刷新的条件\n" +
  "    -->\n" +
  "    <stopAutoRefreshWhen>string</stopAutoRefreshWhen>\n" +
  "\n" +
  "    <rules xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <!--\n" +
  "        @name 验证失败时需要高亮的表单项\n" +
  "        -->\n" +
  "        <rule id=\"!string\" rule=\"string\" message=\"string\" name=\"csv-set\" xdef:name=\"UiFormRuleModel\"/>\n" +
  "    </rules>\n" +
  "\n" +
  "    <cells xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <!--\n" +
  "        @notSubmit 仅用于前台控制，不提交到后台\n" +
  "        @custom 如果设置为true，则不要求该字段在meta中定义。否则一般情况下view模型会与某个objMeta绑定，所有字段都会继承meta中定义的属性，如显示名称，类型信息等。\n" +
  "        @submitOnChange 只要控件值发生改变就会自动触发表单提交。\n" +
  "        @clearValueOnHidden 单元格被隐藏的时候自动从scope中删除变量\n" +
  "        -->\n" +
  "        <cell id=\"!string\" notSubmit=\"!boolean=false\" custom=\"!boolean=false\" columnRatio=\"int\"\n" +
  "              collapseTitle=\"string\" titlePosition=\"string\" submitOnChange=\"boolean\"\n" +
  "              readonly=\"boolean\" mandatory=\"boolean\" clearValueOnHidden=\"!boolean=false\"\n" +
  "              xdef:name=\"UiFormCellModel\" xdef:ref=\"disp.xdef\"\n" +
  "        >\n" +
  "        </cell>\n" +
  "    </cells>\n" +
  "\n" +
  "    <selection>field-selection</selection>\n" +
  "</form>"

///|
///文本常量 xdef_text_145
let xdef_text_145 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<forms x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "    <form id=\"!string\" xdef:ref=\"form.xdef\"/>\n" +
  "</forms>"

///|
///文本常量 xdef_text_146
let xdef_text_146 : String = "<!--\n" +
  "@affixHeader 固定表头\n" +
  "@checkOnItemClick 点击数据行是否可以勾选当前行\n" +
  "@selectable 是否支持选择\n" +
  "@multiple 勾选 icon 是否为多选样式checkbox， 默认为radio\n" +
  "@combineNum 表示从左到右多少列内启动自动合并单元格，只要多行的同一个属性值是一样的，就会自动合并。\n" +
  "@combineFromIndex 如果你不想从第一列开始合并单元格，可以配置 combineFromIndex，如果配置为 1，则会跳过第一列的合并。\n" +
  "    如果配置为 2，则会跳过第一列和第二列的合并，从第三行开始向右合并 combineNum 列。\n" +
  "@sortable 如果设置了sortable为false，则忽略列上面的sortable配置，整个表格不支持sortable\n" +
  "-->\n" +
  "<grid id=\"string\" displayName=\"string\" editMode=\"xml-name\" columnNum=\"int\"\n" +
  "      affixHeader=\"boolean\" checkOnItemClick=\"boolean\" sortable=\"boolean\"\n" +
  "      selectable=\"boolean\" multiple=\"boolean\"\n" +
  "      combineNum=\"int\" combineFromIndex=\"int-or-string\"\n" +
  "      ui:addable=\"boolean\" ui:removable=\"boolean\" ui:editable=\"boolean\"\n" +
  "      xdef:name=\"UiGridModel\" xdef:bean-package=\"io.nop.xui.model\" xmlns:ui=\"ui\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\" x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <objMeta>v-path</objMeta>\n" +
  "\n" +
  "    <placeholder>string</placeholder>\n" +
  "\n" +
  "    <className>string</className>\n" +
  "    <headerClassName>string</headerClassName>\n" +
  "    <footerClassName>string</footerClassName>\n" +
  "    <toolbarClassName>string</toolbarClassName>\n" +
  "\n" +
  "    <rowClassName>string</rowClassName>\n" +
  "    <rowClassNameExpr>string</rowClassNameExpr>\n" +
  "\n" +
  "    <stopAutoRefreshWhen>string</stopAutoRefreshWhen>\n" +
  "\n" +
  "    <initApi xdef:ref=\"api.xdef\" />\n" +
  "\n" +
  "    <api xdef:ref=\"api.xdef\"/>\n" +
  "\n" +
  "    <saveOrderApi xdef:ref=\"api.xdef\"/>\n" +
  "\n" +
  "    <cols xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <!--\n" +
  "        @fixed 是否锁定列。left左侧锁定, right表示右侧锁定\n" +
  "        @hidden 如果设置为hidden，则前端表格中不显示此列，也不生成控件\n" +
  "        @breakpoint 列表的列数过多时，breakpoint可以从该列开始折叠到footer部分显示。\n" +
  "        @toggled 控制列是否默认处于toggled（可切换显示）状态，默认为true\n" +
  "        -->\n" +
  "        <col id=\"!string\" xdef:name=\"UiGridColModel\" groupName=\"string\" fixed=\"string\"\n" +
  "             readonly=\"!boolean=false\" hidden=\"!boolean=false\" mandatory=\"!boolean=false\" breakpoint=\"string\"\n" +
  "             sortable=\"!boolean=false\" align=\"string\" toggled=\"!boolean=true\" xdef:ref=\"disp.xdef\" ui:number=\"boolean\"\n" +
  "        >\n" +
  "            <labelClassName>string</labelClassName>\n" +
  "        </col>\n" +
  "    </cols>\n" +
  "\n" +
  "    <itemCheckableOn>string</itemCheckableOn>\n" +
  "\n" +
  "    <prefixRow>xjson-list</prefixRow>\n" +
  "    <affixRow>xjson-list</affixRow>\n" +
  "\n" +
  "    <affixRowClassName>string</affixRowClassName>\n" +
  "    <affixRowClassNameExpr>string</affixRowClassNameExpr>\n" +
  "    <prefixRowClassName>string</prefixRowClassName>\n" +
  "    <prefixRowClassNameExpr>string</prefixRowClassNameExpr>\n" +
  "\n" +
  "\n" +
  "    <!--\n" +
  "    GraphQL查询所需要额外增加的查询字段\n" +
  "    -->\n" +
  "    <selection>field-selection</selection>\n" +
  "\n" +
  "    <filter>filter-bean</filter>\n" +
  "    <orderBy xdef:ref=\"../query/order-by.xdef\"/>\n" +
  "\n" +
  "</grid>"

///|
///文本常量 xdef_text_147
let xdef_text_147 : String = "<import x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "        as=\"!var-name\" name=\"var-name\" from=\"!string\"\n" +
  "        xdef:bean-package=\"io.nop.xui.model\"\n" +
  "        xdef:name=\"UiImportModel\" xmlns:xdef=\"/nop/schema/xdef.xdef\"/>"

///|
///文本常量 xdef_text_148
let xdef_text_148 : String = "<component x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "           name=\"!var-name\"\n" +
  "           xdef:bean-package=\"io.nop.xui.model\"\n" +
  "           xdef:name=\"UiSimpleComponentModel\" xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <imports xdef:body-type=\"list\" xdef:key-attr=\"as\">\n" +
  "        <import as=\"!var-name=@attr:name\" xdef:ref=\"../xui/import.xdef\"/>\n" +
  "    </imports>\n" +
  "\n" +
  "    <components xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <component name=\"!var-name\" xdef:ref=\"UiSimpleComponentModel\"/>\n" +
  "    </components>\n" +
  "\n" +
  "    <prop name=\"!var-name\" type=\"string\" xdef:unique-attr=\"name\" xdef:name=\"UiSimplePropModel\"/>\n" +
  "    <state name=\"!var-name\" type=\"string\" xdef:unique-attr=\"name\" xdef:name=\"UiSimpleStateModel\"/>\n" +
  "    <context name=\"!var-name\" type=\"string\" xdef:unique-attr=\"name\" xdef:name=\"UiSimpleContextModel\"/>\n" +
  "\n" +
  "    <slot name=\"!var-name\" xdef:unique-attr=\"name\" xdef:name=\"UiSimpleSlotModel\"/>\n" +
  "\n" +
  "    <template>vue-node</template>\n" +
  "</component>"

///|
///文本常量 xdef_text_149
let xdef_text_149 : String = "<!--\n" +
  "{\n" +
  "  \"x:type\":\"computed\",\n" +
  "  get: \"\",\n" +
  "  set: \"\"\n" +
  "},\n" +
  "{\n" +
  "  \"x:type\":\"api\"\n" +
  "  url:\"string\",\n" +
  "  params: {\n" +
  "     name： “@vars”\n" +
  "  }\n" +
  "}\n" +
  "-->\n" +
  "<store xdef:name=\"UiStoreModel\" xdef:bean-package=\"io.nop.ui.model\"\n" +
  "       x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  ">\n" +
  "    <import id=\"!string\" from=\"!string\" items=\"string\" as=\"string\" xdef:unique-attr=\"id\"/>\n" +
  "\n" +
  "    <state schema=\"string\">xjson-map</state>\n" +
  "\n" +
  "    <apis xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <api name=\"!string\">xjson-map</api>\n" +
  "    </apis>\n" +
  "\n" +
  "    <methods xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <!--\n" +
  "        具有可选的payload参数\n" +
  "        -->\n" +
  "        <getter name=\"!string\" payload=\"generic-type\">\n" +
  "            <source>xpl-text</source>\n" +
  "        </getter>\n" +
  "\n" +
  "        <computed name=\"!string\">\n" +
  "            <source>xpl-text</source>\n" +
  "        </computed>\n" +
  "\n" +
  "        <mutation name=\"!string\" payload=\"generic-type\" undo=\"string\">\n" +
  "            <source>xpl-text</source>\n" +
  "        </mutation>\n" +
  "\n" +
  "        <action name=\"!string\" payload=\"generic-type\" async=\"boolean\">\n" +
  "            <source>xpl-text</source>\n" +
  "        </action>\n" +
  "\n" +
  "        <!--\n" +
  "        vue事件处理器的modifier可以放到handler上实现\n" +
  "        -->\n" +
  "        <listener name=\"!string\" stop=\"!boolean=false\" ctl=\"!boolean=false\"\n" +
  "                  alt=\"!boolean=false\" keycode=\"csv-set\">\n" +
  "            <source>xpl-text</source>\n" +
  "        </listener>\n" +
  "    </methods>\n" +
  "\n" +
  "    <connectTo>csv-list</connectTo>\n" +
  "\n" +
  "    <children xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <child name=\"!string\" src=\"string\"/>\n" +
  "    </children>\n" +
  "</store>"

///|
///文本常量 xdef_text_150
let xdef_text_150 : String = "<style-component x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"!var-name\" component=\"string\" xdef:bean-package=\"io.nop.xui.model\"\n" +
  "       xdef:name=\"UiStyleComponentModel\">string</style-component>"

///|
///文本常量 xdef_text_151
let xdef_text_151 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<uc xdef:name=\"UiComponentModel\" xdef:bean-package=\"io.nop.xui.model\"\n" +
  "    x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <!--\n" +
  "    <x:gen-extends>\n" +
  "       <xui:UsePage src=\"a.xpage\" page=\"crud\" />\n" +
  "       editor生成XNode，然后编程处理\n" +
  "    </x:gen-extends>\n" +
  "    -->\n" +
  "\n" +
  "    <import as=\"!var-name\" xdef:ref=\"import.xdef\" xdef:unique-attr=\"as\"/>\n" +
  "\n" +
  "    <!--\n" +
  "    全局样式\n" +
  "    -->\n" +
  "    <style>xpl-text</style>\n" +
  "\n" +
  "    <!--\n" +
  "    组件局部样式\n" +
  "    -->\n" +
  "    <scoped-style>xpl-text</scoped-style>\n" +
  "\n" +
  "    <template xdef:support-extends=\"true\">xpl-html</template>\n" +
  "\n" +
  "    <!--\n" +
  "    模块script，只执行一次\n" +
  "    -->\n" +
  "    <script>xpl-text</script>\n" +
  "\n" +
  "    <!--\n" +
  "    组件的setup函数，每次创建组件实例时执行。对应于vue的<script setup>\n" +
  "    -->\n" +
  "    <setup>xpl-text</setup>\n" +
  "\n" +
  "</uc>"

///|
///文本常量 xdef_text_152
let xdef_text_152 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "包含表单定义，表格定义，以及页面框架组织\n" +
  "-->\n" +
  "<view bizObjName=\"string\" x:schema=\"/nop/schema/xdef.xdef\" xdef:check-ns=\"auth\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"xdef\">\n" +
  "\n" +
  "    <xdef:post-parse>\n" +
  "        <c:script>\n" +
  "            _dsl_model.grids?.forEach(grid=> grid.cols.forEach(col=> col.init()))\n" +
  "            _dsl_model.forms?.forEach(form=> form.cells.forEach(cell=> cell.init()))\n" +
  "        </c:script>\n" +
  "    </xdef:post-parse>\n" +
  "    <!--\n" +
  "    meta是可选的信息\n" +
  "    -->\n" +
  "    <objMeta>v-path</objMeta>\n" +
  "\n" +
  "    <!--\n" +
  "    生成前端页面时所使用的控件库\n" +
  "    -->\n" +
  "    <controlLib>v-path</controlLib>\n" +
  "\n" +
  "    <grids xdef:key-attr=\"id\" xdef:body-type=\"list\">\n" +
  "        <grid id=\"!string\" xdef:ref=\"grid.xdef\"/>\n" +
  "    </grids>\n" +
  "\n" +
  "    <forms xdef:key-attr=\"id\" xdef:body-type=\"list\">\n" +
  "        <form id=\"!string\" xdef:ref=\"form.xdef\"/>\n" +
  "    </forms>\n" +
  "\n" +
  "    <!--\n" +
  "    @initFetch 是否默认就拉取\n" +
  "    @interval 刷新时间(最低 1000)\n" +
  "    @silentPolling 配置刷新时是否隐藏加载动画\n" +
  "    -->\n" +
  "    <xdef:define name=\"!string\"\n" +
  "                 asideResizor=\"boolean\" asideMinWidth=\"int\" asideMaxWidth=\"int\"\n" +
  "                 asideClassName=\"string\" asideSticky=\"boolean\"\n" +
  "                 className=\"string\" headerClassName=\"string\" bodyClassName=\"string\"\n" +
  "                 title=\"string\" subTitle=\"string\" initFetch=\"boolean\"\n" +
  "                 interval=\"int\" silentPolling=\"boolean\" colSpan=\"int\" rowSpan=\"int\"\n" +
  "                 xdef:name=\"UiPageModel\">\n" +
  "\n" +
  "        <!--\n" +
  "        页面描述, 标题旁边会出现个小图标，放上去会显示这个属性配置的内容。\n" +
  "        -->\n" +
  "        <remark>string</remark>\n" +
  "\n" +
  "        <!--\n" +
  "        @stopAutoRefreshWhen 通过表达式来配置停止刷新的条件\n" +
  "        -->\n" +
  "        <stopAutoRefreshWhen>string</stopAutoRefreshWhen>\n" +
  "\n" +
  "        <!--\n" +
  "        页面初始化的时候，可以设置一个 API 让其取拉取，发送数据会携带当前 data 数据（包含地址栏参数），获取得数据会合并到 data 中，供组件内使用。\n" +
  "        -->\n" +
  "        <initApi xdef:ref=\"api.xdef\"/>\n" +
  "\n" +
  "        <initFetchOn>string</initFetchOn>\n" +
  "\n" +
  "        <data>xjson</data>\n" +
  "\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <xdef:define xdef:name=\"UiContainerModel\">\n" +
  "\n" +
  "        <!--\n" +
  "        @layoutMode 布局模式。bottom-detail表示上面是列表，下方是明细\n" +
  "        -->\n" +
  "        <crud name=\"!string\" xdef:ref=\"UiPageModel\" grid=\"!string\" xdef:name=\"UiCRUDModel\"\n" +
  "              layoutMode=\"string\" asideFilterForm=\"xml-name\" filterForm=\"xml-name\"\n" +
  "              xdef:bean-tag-prop=\"type\">\n" +
  "\n" +
  "            <!--\n" +
  "            @mode  指定内容区的展示模式。table/grid/cards\n" +
  "            @initFetch 是否初始化的时候拉取数据, 只针对有 filter 的情况, 没有 filter 初始都会拉取数据\n" +
  "            @stopAutoRefreshWhenModalIsOpen 当有弹框时关闭自动刷新，关闭弹框又恢复\n" +
  "            @alwaysShowPagination 总是显示分页设置\n" +
  "            @autoFillHeight 内容区域自适应高度\n" +
  "            @noOperations 不显示操作列，没有行操作按钮\n" +
  "            @operationSize 操作按钮列的宽度\n" +
  "            -->\n" +
  "            <table name=\"string\" mode=\"string\" filterDefaultVisible=\"boolean\" filterTogglable=\"boolean\"\n" +
  "                   stopAutoRefreshWhenModalIsOpen=\"boolean\" maxItemSelectionLength=\"int\"\n" +
  "                   alwaysShowPagination=\"boolean\" initFetch=\"boolean\"\n" +
  "                   autoFillHeight=\"boolean-or-number\" loadDataOnce=\"boolean\"\n" +
  "                   sortable=\"boolean\" noOperations=\"boolean\"\n" +
  "                   multiple=\"boolean\" pickerMode=\"boolean\"\n" +
  "                   rowDrag=\"boolean\" colDrag=\"boolean\" pager=\"string\"\n" +
  "                   operationSize=\"int\">\n" +
  "                <api xdef:ref=\"api.xdef\"/>\n" +
  "                <initFetchOn>string</initFetchOn>\n" +
  "                <stopAutoRefreshWhen>string</stopAutoRefreshWhen>\n" +
  "                <saveOrderApi xdef:ref=\"api.xdef\"/>\n" +
  "            </table>\n" +
  "\n" +
  "            <listActions xdef:ref=\"actions.xdef\"/>\n" +
  "\n" +
  "            <rowActions xdef:ref=\"actions.xdef\"/>\n" +
  "\n" +
  "            <itemActions xdef:ref=\"actions.xdef\"/>\n" +
  "\n" +
  "            <autoGenerateFilter columnsNum=\"int\" showBtnToolbar=\"boolean\" defaultCollapsed=\"boolean\"/>\n" +
  "\n" +
  "            <!--\n" +
  "            点击单行触发的动作。开启 itemAction 后 checkOnItemClick 将会失效。\n" +
  "            -->\n" +
  "            <itemAction xdef:ref=\"action.xdef\"/>\n" +
  "\n" +
  "            <defaultParams>xjson-map</defaultParams>\n" +
  "\n" +
  "            <beforeTable>xjson</beforeTable>\n" +
  "            <afterTable>xjson</afterTable>\n" +
  "        </crud>\n" +
  "\n" +
  "        <!--\n" +
  "         @size 对于picker弹出选择页面，控制弹出窗口的大小\n" +
  "        -->\n" +
  "        <picker xdef:ref=\"UiCRUDModel\" size=\"string\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        根据单个表单模型生成的页面\n" +
  "        @useFormActions 对话框和form都支持actions设置。如果useFormActions为true，则actions实际对应的是form的actions\n" +
  "        -->\n" +
  "        <simple name=\"!string\" form=\"!string\" title=\"string\" panelClassName=\"string\" useFormActions=\"boolean\"\n" +
  "                redirect=\"string\" reload=\"string\" resetAfterSubmit=\"boolean\" noActions=\"boolean\"\n" +
  "                xdef:name=\"UiSimpleModel\" xdef:bean-tag-prop=\"type\">\n" +
  "            <remark>string</remark>\n" +
  "\n" +
  "            <initApi xdef:ref=\"api.xdef\"/>\n" +
  "\n" +
  "            <api xdef:ref=\"api.xdef\"/>\n" +
  "\n" +
  "            <messages xdef:body-type=\"map\">\n" +
  "                <xdef:unknown-tag>string</xdef:unknown-tag>\n" +
  "            </messages>\n" +
  "\n" +
  "            <data>xjson</data>\n" +
  "\n" +
  "            <actions xdef:ref=\"actions.xdef\"/>\n" +
  "\n" +
  "            <beforeForm>xjson</beforeForm>\n" +
  "            <afterForm>xjson</afterForm>\n" +
  "        </simple>\n" +
  "\n" +
  "        <!--\n" +
  "        @mountOnEnter 只有在点中 tab 的时候才渲染\n" +
  "        @unmountOnExit 切换 tab 的时候销毁\n" +
  "        -->\n" +
  "        <tabs name=\"!string\" xdef:ref=\"UiPageModel\" tabsMode=\"string\" tabsClassName=\"string\"\n" +
  "              closeable=\"boolean\" draggable=\"boolean\" mountOnEnter=\"boolean\" unmountOnExit=\"boolean\"\n" +
  "              xdef:name=\"UiTabsModel\" xdef:bean-tag-prop=\"type\">\n" +
  "            <!--\n" +
  "            @reload 设置以后内容每次都会重新渲染，对于 crud 的重新拉取很有用\n" +
  "            @unmountOnExit 每次退出都会销毁当前 tab 栏内容\n" +
  "            @page 如果没有指定，则以name作为page\n" +
  "            -->\n" +
  "            <tab xdef:unique-attr=\"name\" name=\"!string\" page=\"string\" hash=\"string\"\n" +
  "                 icon=\"string\" title=\"!string\" iconPosition=\"string\" lazyLoad=\"boolean\"\n" +
  "                 unmountOnExit=\"boolean\" reload=\"boolean\" className=\"string\" disabled=\"boolean\"\n" +
  "                 xdef:ref=\"UiContainerModel\" xdef:bean-body-prop=\"body\" xdef:body-type=\"list\"/>\n" +
  "        </tabs>\n" +
  "\n" +
  "        <!--\n" +
  "        @actionPrevLabel 上一步按钮文本\n" +
  "        @actionNextLabel 下一步按钮文本\n" +
  "        @actionNextSaveLabel 保存并下一步按钮文本\n" +
  "        @actionFinishLabel 完成按钮文本\n" +
  "        @actionClassName btn-sm btn-default	按钮 CSS 类名\n" +
  "        @reload 操作完后刷新目标对象。请填写目标组件设置的 name 值，如果填写为 window 则让当前页面整体刷新。\n" +
  "        @redirect 操作完后跳转。\n" +
  "        @target 可以把数据提交给别的组件而不是自己保存。请填写目标组件设置的 name 值，如果填写为 window 则把数据同步到地址栏上，同时依赖这些数据的组件会自动重新刷新。\n" +
  "        @startStep 起始默认值，从第几步开始。可支持模版，但是只有在组件创建时渲染模版并设置当前步数，在之后组件被刷新时，当前 step 不会根据 startStep 改变\n" +
  "        @initFetch 当前步骤数据初始化接口是否初始拉取。\n" +
  "        -->\n" +
  "        <wizard name=\"!string\" xdef:bean-tag-prop=\"type\" mode=\"string\" className=\"string\"\n" +
  "                actionClassName=\"string\" initFetch=\"boolean\"\n" +
  "                actionPrevLabel=\"string\" actionNextLabel=\"string\" actionNextSaveLabel=\"string\"\n" +
  "                actionFinishLabel=\"string\"\n" +
  "                reload=\"string\" redirect=\"string\" target=\"string\" startStep=\"string\"\n" +
  "                xdef:name=\"UiWizardModel\">\n" +
  "            <api xdef:ref=\"api.xdef\"/>\n" +
  "            <initApi xdef:ref=\"api.xdef\"/>\n" +
  "\n" +
  "            <!-- 初始是否拉取数据，通过表达式来配置 -->\n" +
  "            <initFetchOn>string</initFetchOn>\n" +
  "\n" +
  "            <!--\n" +
  "            @page 应该对应于一个表单页面\n" +
  "            -->\n" +
  "            <step xdef:unique-attr=\"name\" name=\"!string\" page=\"string\" title=\"!string\"\n" +
  "                  xdef:ref=\"UiContainerModel\" xdef:bean-body-prop=\"body\" xdef:body-type=\"list\"/>\n" +
  "        </wizard>\n" +
  "\n" +
  "        <!--\n" +
  "        group: 二维网格布局容器，按 columns 列数自动排列 item 子项。\n" +
  "        注意:后端 flux-web / web 生成器(impl_GenPage.xpl)目前未实现 type='group' 的渲染分支，\n" +
  "        会抛 nop.err.web.unknown-page-type。group/grid 渲染由独立前端项目消费 view.xml 的 pages/group 完成。\n" +
  "        @columns 网格列数。为整数时按等分列排列；也可直接填 CSS grid-template-columns 原始串(如 \"1fr 2fr\")\n" +
  "        @gap 行列间距(px)\n" +
  "        @autoFlow 对应 CSS grid-auto-flow，自动排列方向/稠密模式\n" +
  "        @alignItems 对应 CSS grid 容器 align-items，子项纵向对齐\n" +
  "        @justifyItems 对应 CSS grid 容器 justify-items，子项横向对齐\n" +
  "        -->\n" +
  "        <group name=\"!string\"\n" +
  "               columns=\"int-or-string\" gap=\"int\"\n" +
  "               autoFlow=\"enum:row|column|dense|row-dense|column-dense\"\n" +
  "               alignItems=\"enum:normal|stretch|center|start|end|baseline\"\n" +
  "               justifyItems=\"enum:normal|stretch|center|start|end|baseline\"\n" +
  "               responsiveColumns=\"string\"\n" +
  "               xdef:name=\"UiGroupModel\"\n" +
  "               xdef:bean-tag-prop=\"type\"\n" +
  "               xdef:ref=\"UiContainerModel\" xdef:bean-body-prop=\"body\" xdef:body-type=\"list\">\n" +
  "        </group>\n" +
  "\n" +
  "        <!--\n" +
  "        embed: 内嵌外部页面/视图容器。path 指向外部 view.xml 或 page.yaml（也可以是缺省后缀的页面名，\n" +
  "        flux 模式同一目录同名 .flux.yaml 优先），将其渲染结果作为当前槽位(complex 四槽位 /\n" +
  "        tabs tab / wizard step / group body)的内容直接输出，并经 <override> 内容做 delta 合并。\n" +
  "        本质是 UiContainerModel 的第七种子类型，用于让标准容器外壳能够内嵌外部页面，弥补\n" +
  "        complex 槽位类型封闭的缺口（经典场景：complex 外壳 + body 槽内嵌 gantt/kanban/calendar 等\n" +
  "        flux 专有页面，页面本体以独立 view.xml / page.yaml 维护）。\n" +
  "        注意: override 走 Io.nop.core.lang.json.delta.JsonMerger 合并语义——map 按 key 合并\n" +
  "        (前缀 ! 强制覆盖), list 按唯一键(id/name)合并、无唯一键则整段替换, 支持 x:override。\n" +
  "        @path 外部 view.xml / page.yaml 的 v-path（或页面名）\n" +
  "        @page path 指向 view.xml 时，选择其中 <pages> 下的页面名\n" +
  "        @grid path 指向 view.xml 时，选择其中 <grids> 下的 grid id（内嵌表格）\n" +
  "        -->\n" +
  "        <embed name=\"!string\" path=\"v-path\" page=\"string\" grid=\"string\" title=\"string\"\n" +
  "               xdef:name=\"UiEmbedPageModel\"\n" +
  "               xdef:ref=\"UiPageModel\"\n" +
  "               xdef:bean-tag-prop=\"type\">\n" +
  "            <override>xjson</override>\n" +
  "        </embed>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <pages xdef:key-attr=\"name\" xdef:body-type=\"list\">\n" +
  "        <crud name=\"!string\" xdef:ref=\"UiCRUDModel\"/>\n" +
  "        <picker name=\"!string\" xdef:ref=\"UiCRUDModel\" size=\"string\"/>\n" +
  "        <simple name=\"!string\" xdef:ref=\"UiSimpleModel\"/>\n" +
  "        <tabs name=\"!string\" xdef:ref=\"UiTabsModel\"/>\n" +
  "        <wizard name=\"!string\" xdef:ref=\"UiWizardModel\"/>\n" +
  "        <group name=\"!string\" xdef:ref=\"UiGroupModel\"/>\n" +
  "        <embed name=\"!string\" xdef:ref=\"UiEmbedPageModel\" />\n" +
  "        <complex name=\"!string\" xdef:name=\"UiComplexPageModel\" xdef:ref=\"UiPageModel\" xdef:bean-tag-prop=\"type\">\n" +
  "            <header xdef:ref=\"UiContainerModel\" xdef:body-type=\"list\" xdef:bean-body-prop=\"body\" />\n" +
  "            <footer xdef:ref=\"UiContainerModel\" xdef:body-type=\"list\" xdef:bean-body-prop=\"body\" />\n" +
  "            <aside xdef:ref=\"UiContainerModel\" xdef:body-type=\"list\" xdef:bean-body-prop=\"body\" />\n" +
  "            <body xdef:ref=\"UiContainerModel\" xdef:body-type=\"list\" xdef:bean-body-prop=\"body\" />\n" +
  "        </complex>\n" +
  "    </pages>\n" +
  "</view>"

///|
///文本常量 xdef_text_153
let xdef_text_153 : String = "<simple name=\"!string\" x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <description>string</description>\n" +
  "</simple>"

///|
///文本常量 xdef_text_154
let xdef_text_154 : String = "<xdef:unknown-tag x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">xjson</xdef:unknown-tag>"

///|
///文本常量 xdef_text_155
let xdef_text_155 : String = "<loop1 x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sub1 xdef:ref=\"loop2.xdef\" b=\"string\">\n" +
  "        <sub1_1/>\n" +
  "    </sub1>\n" +
  "</loop1>"

///|
///文本常量 xdef_text_156
let xdef_text_156 : String = "<loop2 x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sub2 xdef:ref=\"loop1.xdef\"/>\n" +
  "</loop2>"

///|
///文本常量 xdef_text_157
let xdef_text_157 : String = "<model x:schema=\"/nop/schema/xdef.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "       xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <filter>xpl-node</filter>\n" +
  "\n" +
  "</model>"

///|
///文本常量 xdef_text_158
let xdef_text_158 : String = "<merge-missing x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <broken xdef:ref=\"not-exist-ref-target.xdef\"/>\n" +
  "</merge-missing>\n" +
  ""

///|
///文本常量 xdef_text_159
let xdef_text_159 : String = "<merge-multi x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <first xdef:ref=\"merge-ref-target.xdef\"/>\n" +
  "    <second xdef:ref=\"merge-ref-target.xdef\"/>\n" +
  "</merge-multi>\n" +
  ""

///|
///文本常量 xdef_text_160
let xdef_text_160 : String = "<merge-target x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <name xdef:value=\"!string\"/>\n" +
  "</merge-target>\n" +
  ""

///|
///文本常量 xdef_text_161
let xdef_text_161 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<TestElement x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "             xdef:bean-value-prop=\"value\"\n" +
  "             xdef:bean-body-prop=\"items\"\n" +
  "             xdef:body-type=\"list\"\n" +
  "             xdef:value=\"string\">\n" +
  "    <item xdef:unique-attr=\"name\" name=\"!string\" content=\"string\"/>\n" +
  "</TestElement>\n" +
  ""

///|
///文本常量 xdef_text_162
let xdef_text_162 : String = "<root x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "    <resources xdef:body-type=\"map\" xdef:key-attr=\"id\">\n" +
  "        <resource id=\"!string\" url=\"string\" />\n" +
  "    </resources>\n" +
  "</root>"

///|
///文本常量 xdef_text_163
let xdef_text_163 : String = "<rule x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\" >\n" +
  "\n" +
  "    <input name=\"!var-name\" xdef:name=\"RuleInputDefineModel\" xdef:unique-attr=\"name\"/>\n" +
  "\n" +
  "</rule>"

///|
///文本常量 xdef_text_164
let xdef_text_164 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-test x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <xdef:check-require id=\"badCondition\" select=\"//items/item\" condition=\"node.attrText(\"\n" +
  "                        requiredProps=\"ref\"/>\n" +
  "\n" +
  "    <items xdef:body-type=\"list\">\n" +
  "        <item name=\"!xml-name\" ref=\"string\"/>\n" +
  "    </items>\n" +
  "</constraint-test>\n" +
  ""

///|
///文本常量 xdef_text_165
let xdef_text_165 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-test x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <xdef:check-unique id=\"dupRule\" select=\"//items/item\" prop=\"name\"/>\n" +
  "    <xdef:check-mutex id=\"dupRule\" select=\"//items/item\" props=\"a,b\"/>\n" +
  "\n" +
  "    <items xdef:body-type=\"list\">\n" +
  "        <item name=\"!xml-name\" a=\"string\" b=\"string\"/>\n" +
  "    </items>\n" +
  "</constraint-test>\n" +
  ""

///|
///文本常量 xdef_text_166
let xdef_text_166 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-test x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <xdef:check-unique id=\"badSelect\" select=\"//items/[[[\" prop=\"name\"/>\n" +
  "\n" +
  "    <items xdef:body-type=\"list\">\n" +
  "        <item name=\"!xml-name\"/>\n" +
  "    </items>\n" +
  "</constraint-test>\n" +
  ""

///|
///文本常量 xdef_text_167
let xdef_text_167 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-chain x:schema=\"/nop/schema/xdef.xdef\" x:extends=\"/test/test-constraints-parent.xdef\"\n" +
  "                  xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "</constraint-chain>\n" +
  ""

///|
///文本常量 xdef_text_168
let xdef_text_168 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-test x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <xdef:def-type name=\"my-port\" ref=\"int\" min=\"1\" max=\"65535\"/>\n" +
  "\n" +
  "    <items xdef:body-type=\"list\">\n" +
  "        <item name=\"!xml-name\"/>\n" +
  "    </items>\n" +
  "</constraint-test>\n" +
  ""

///|
///文本常量 xdef_text_169
let xdef_text_169 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-test x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <xdef:check-unique id=\"globalScope\" select=\"//items/item\" prop=\"name\" scope=\"global\"/>\n" +
  "\n" +
  "    <items xdef:body-type=\"list\">\n" +
  "        <item name=\"!xml-name\"/>\n" +
  "    </items>\n" +
  "</constraint-test>\n" +
  ""

///|
///文本常量 xdef_text_170
let xdef_text_170 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-chain x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                  xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <xdef:check-unique id=\"chainUnique\" select=\"/constraint-chain/items/item\" prop=\"name\"/>\n" +
  "\n" +
  "    <items xdef:body-type=\"list\">\n" +
  "        <item name=\"!string\"/>\n" +
  "    </items>\n" +
  "</constraint-chain>\n" +
  ""

///|
///文本常量 xdef_text_171
let xdef_text_171 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<ref-test x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "          xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <xdef:check-unique id=\"uniqueStepName\" select=\"/ref-test/steps/step\" prop=\"name\"/>\n" +
  "    <xdef:check-ref id=\"dependsRef\" select=\"/ref-test/steps/step\" prop=\"depends\" targetProp=\"name\"\n" +
  "                    disallowSelf=\"true\"/>\n" +
  "\n" +
  "    <steps xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <step name=\"!xml-name\" depends=\"csv-list\"/>\n" +
  "    </steps>\n" +
  "</ref-test>\n" +
  ""

///|
///文本常量 xdef_text_172
let xdef_text_172 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<sibling-test x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "              xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <xdef:check-unique id=\"siblingsName\" select=\"/sibling-test/groups/group/items/item\" prop=\"name\" scope=\"siblings\"/>\n" +
  "\n" +
  "    <groups xdef:body-type=\"list\">\n" +
  "        <group name=\"!xml-name\">\n" +
  "            <items xdef:body-type=\"list\">\n" +
  "                <item name=\"!string\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "    </groups>\n" +
  "</sibling-test>\n" +
  ""

///|
///文本常量 xdef_text_173
let xdef_text_173 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<constraint-test x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "                 xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "\n" +
  "    <xdef:check-unique id=\"uniqueItemName\" select=\"/constraint-test/groups/group/items/item\" prop=\"name\" scope=\"siblings\"/>\n" +
  "    <xdef:check-unique id=\"uniqueItemCode\" select=\"/constraint-test/groups/group/items/item\" prop=\"code\" errorCode=\"test.err.item-code-duplicated\"\n" +
  "                        message=\"item编码[{attrValue}]在同类目下重复\"/>\n" +
  "    <xdef:check-unique id=\"uniqueByFallback\" select=\"/constraint-test/groups/group/items/item\"/>\n" +
  "    <xdef:check-mutex id=\"mutexKind\" select=\"/constraint-test/groups/group/items/item\" props=\"a,b\" atLeastOne=\"true\"/>\n" +
  "    <xdef:check-require id=\"requireRefWhenSpecial\" select=\"/constraint-test/groups/group/items/item\"\n" +
  "                        condition=\"node.attrText('kind') == 'special'\"\n" +
  "                        requiredProps=\"ref\" forbiddenProps=\"alt\"/>\n" +
  "\n" +
  "    <groups xdef:body-type=\"list\">\n" +
  "        <group name=\"!xml-name\">\n" +
  "            <items xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "                <item name=\"!xml-name\" code=\"string\" kind=\"string\" a=\"string\" b=\"string\" ref=\"string\"\n" +
  "                      alt=\"string\" xdef:unique-attr=\"name\"/>\n" +
  "            </items>\n" +
  "        </group>\n" +
  "    </groups>\n" +
  "</constraint-test>\n" +
  ""

///|
///文本常量 xdef_text_174
let xdef_text_174 : String = "<myNode x:schema=\"/nop/schema/xdef.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "        order-by=\"string=unknown-order\">\n" +
  "</myNode>\n" +
  ""

///|
///文本常量 xdef_text_175
let xdef_text_175 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<filter xdef:ref=\"FilterCondition\"\n" +
  "        x:schema=\"/nop/schema/xdef.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "    <xdef:define xdef:name=\"SimpleFilterNode\" xdef:allow-multiple=\"true\"\n" +
  "                 xdef:bean-class=\"io.nop.api.support.beans.TreeBean\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "    <xdef:define xdef:name=\"FilterCondition\" xdef:body-type=\"list\" xdef:bean-class=\"io.nop.api.support.beans.TreeBean\"\n" +
  "                 xdef:bean-body-type=\"List&lt;io.nop.api.support.beans.TreeBean>\"\n" +
  "                 xdef:bean-tag-prop=\"\u{24}type\" xdef:bean-body-prop=\"\u{24}body\">\n" +
  "\n" +
  "        <and xdef:ref=\"FilterCondition\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "        <or xdef:ref=\"FilterCondition\" xdef:allow-multiple=\"true\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 小于 -->\n" +
  "        <lt name=\"!string\" value=\"number\" xdef:ref=\"SimpleFilterNode\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <!-- 时间在指定范围之内 -->\n" +
  "        <timeBetween name=\"!string\" min=\"time\" max=\"time\" excludeMin=\"boolean\"\n" +
  "                     excludeMax=\"boolean\" xdef:ref=\"SimpleFilterNode\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "        <xdef:unknown-tag xdef:unknown-attr=\"any\" xdef:ref=\"SimpleFilterNode\" xdef:bean-tag-prop=\"\u{24}type\"/>\n" +
  "\n" +
  "    </xdef:define>\n" +
  "\n" +
  "</filter>"

///|
///文本常量 xdef_text_176
let xdef_text_176 : String = "<test-lossless name=\"string\" x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "               xdef:unknown-attr=\"string\">\n" +
  "</test-lossless>\n" +
  ""

///|
///文本常量 xdef_text_177
let xdef_text_177 : String = "<button x:schema=\"/nop/schema/xdef.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "        xmlns:x=\"/nop/schema/xdsl.xdef\" xdef:unknown-attr=\"string\"\n" +
  "        xdef:bean-unknown-attrs-prop=\"attrs\">\n" +
  "\n" +
  "</button>"

///|
///文本常量 xdef_text_178
let xdef_text_178 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "  一个标签库可以看作一个服务实例。一个java服务接口可以自动转换为标签库，而标签库也可以自动生成java接口。\n" +
  "  可以通过x:post-extends段实现对标签（函数）的aop加工。\n" +
  "\n" +
  "  @displayName [显示名称]\n" +
  "  @defaultOutputMode [缺省输出模式] 设置xpl标签的缺省输出模式\n" +
  "  @interfaces [接口列表] 标签库提供了一组函数，它们满足哪些接口要求\n" +
  "-->\n" +
  "<lib x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     displayName=\"string\" defaultOutputMode=\"enum:io.nop.xlang.xpl.XplOutputMode=none\"\n" +
  "     interfaces=\"generic-type-list\" namespace=\"ns-name\"\n" +
  "     xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "     xdef:bean-package=\"io.nop.xlang.xpl.xlib.model\"\n" +
  "     xdef:name=\"XplTagLib\"\n" +
  "     xdef:default-extends=\"/nop/core/defaults/default.xlib\"\n" +
  "     xdef:parse-for-html=\"true\">\n" +
  "\n" +
  "    <!--\n" +
  "    [描述信息]\n" +
  "    -->\n" +
  "    <description>string</description>\n" +
  "\n" +
  "    <tags xdef:body-type=\"map\">\n" +
  "        <!--\n" +
  "          自定义标签具有返回值和输出文本。所有解析器未识别的没有名字空间的标签都会被直接输出。标签的返回值可以通过xpl:return参数获取，例如\n" +
  "          <my:MyTag c:return=\"x\" />\n" +
  "\n" +
  "          @displayName [显示名称]\n" +
  "          @deprecated [是否废弃] 是否标签已经被废弃。如果已经被废弃，则调用时会打印出调试信息\n" +
  "          @outputMode [输出模式] 设置xpl标签的输出模式\n" +
  "          @macro [是否宏标签] 宏标签在编译期会自动执行，然后再对它的输出结果进行编译。\n" +
  "          @transformer [转换器] 在实际进行编译之前先经过transformer转换\n" +
  "          @schema [结构定义] 在实际编译之前，经过schema验证\n" +
  "          @unknownAttrsVar [未知属性变量名] 所有未知属性构成一个Map类型的变量。只有此参数非空时，才允许调用时传入未定义的属性。\n" +
  "          @attrsVar [已知属性变量名] 所有属性构成一个Map类型的变量。如果此参数非空，则所有属性作为一个整体参数传递，而不是每个属性对应一个变量。\n" +
  "        -->\n" +
  "        <xdef:unknown-tag displayName=\"string\" alias=\"csv-set\" schema=\"v-path\"\n" +
  "                          deprecated=\"boolean\" macro=\"boolean\"\n" +
  "                          transformer=\"v-path\" bodyType=\"enum:io.nop.xlang.xpl.XplSlotType\"\n" +
  "                          outputMode=\"enum:io.nop.xlang.xpl.XplOutputMode\"\n" +
  "                          unknownAttrsVar=\"var-name\" attrsVar=\"var-name\"\n" +
  "                          xdef:bean-tag-prop=\"tagName\" xdef:name=\"XplTag\"\n" +
  "        >\n" +
  "            <description>string</description>\n" +
  "\n" +
  "            <example>xml</example>\n" +
  "\n" +
  "            <!--\n" +
  "            @var 对应于表达式中可以使用的变量名。一般情况下变量名与属性名相同，但是如果属性名中存在特殊字符，例如on:click或者v-model，\n" +
  "                则将会转换为大小写混排的变量名，例如onClick和vModel。\n" +
  "            @mandatory [是否非空] 是否必须设置该属性，且属性值不能是空值或者空字符串\n" +
  "            @optional [是否可选] 如果不是可选属性，则调用时必须传入该属性，但是属性值允许为空\n" +
  "            -->\n" +
  "            <attr name=\"!xml-name\" var=\"var-name\" displayName=\"string\" type=\"generic-type\" domain=\"var-name\"\n" +
  "                  mandatory=\"boolean\" implicit=\"boolean\" optional=\"boolean=true\" defaultValue=\"string\"\n" +
  "                  deprecated=\"boolean\" xdef:unique-attr=\"name\" xdef:name=\"XplTagAttribute\"\n" +
  "            >\n" +
  "                <description>string</description>\n" +
  "            </attr>\n" +
  "\n" +
  "            <!--\n" +
  "            在普通标签上标记xpl:slot，表示将slot和该节点合并，然后再调用render\n" +
  "\n" +
  "            @multiple 是否允许存在多个指定名称的slot。如果multiple为true，则实际传入的是列表对象\n" +
  "            -->\n" +
  "            <slot name=\"!var-name\" displayName=\"string\" type=\"generic-type\" domain=\"var-name\"\n" +
  "                  mandatory=\"boolean\" multiple=\"boolean\" schema=\"v-path\"\n" +
  "                  deprecated=\"boolean\" xdef:unique-attr=\"name\"\n" +
  "                  xdef:name=\"XplTagSlot\"\n" +
  "            >\n" +
  "                <arg name=\"!string\" xdef:unique-attr=\"name\" displayName=\"string\" type=\"generic-type\"\n" +
  "                     deprecated=\"boolean\"\n" +
  "                     xdef:name=\"XplTagSlotArg\"\n" +
  "                />\n" +
  "                <attr xdef:ref=\"XplTagAttribute\"/>\n" +
  "                <description>string</description>\n" +
  "            </slot>\n" +
  "\n" +
  "            <!-- 对标签的参数进行校验 -->\n" +
  "            <validator xdef:ref=\"test-filter.xdef\"/>\n" +
  "\n" +
  "            <return type=\"generic-type\" domain=\"var-name\" xdef:name=\"XplTagReturn\">\n" +
  "                <description>string</description>\n" +
  "            </return>\n" +
  "\n" +
  "            <source>xml</source>\n" +
  "\n" +
  "        </xdef:unknown-tag>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xdef_text_179
let xdef_text_179 : String = "<test x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "    xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  ">\n" +
  "    <source>xpl</source>\n" +
  "</test>"

///|
///文本常量 xdef_text_180
let xdef_text_180 : String = "<lib x:schema=\"/nop/schema/xdef.xdef\" xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" fldB=\"string\">\n" +
  "\n" +
  "    <filter>xpl</filter>\n" +
  "\n" +
  "    <xdef:prop name=\"filter\" graphql:mapper=\"xml\"/>\n" +
  "    <xdef:prop name=\"fldB\" graphql:mapper=\"json\"/>\n" +
  "\n" +
  "</lib>"

///|
///文本常量 xdef_text_181
let xdef_text_181 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<dialect xdef:name=\"DialectModel\" xdef:bean-package=\"io.nop.dao.dialect.model\"\n" +
  "         x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "         xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "         class=\"class-name\"\n" +
  "         tableNameCase=\"enum:io.nop.commons.text.CharacterCase\" columnNameCase=\"enum:io.nop.commons.text.CharacterCase\"\n" +
  ">\n" +
  "    <functions xdef:body-type=\"list\" xdef:key-attr=\"name\"\n" +
  "               xdef:bean-body-type=\"List&lt;io.nop.dao.dialect.model.ISqlFunctionModel>\">\n" +
  "        <!--\n" +
  "        sql数据库内部支持的原生函数。\n" +
  "        @hasParenthesis 数据库引擎是否要求函数调用要有括号。在eql语法中总是要求函数调用有括号，但是数据库引擎可能强制要求没有。\n" +
  "            例如oracle中的sysdate\n" +
  "        @argTypes 指定函数参数的类型\n" +
  "        @realName 数据库中的函数名。在dialect中声明的函数名为标准函数名，它会尽量在多个数据库之间保持一致。realName为对应的数据库中的实现函数名\n" +
  "        @special 需要特殊语法支持的函数\n" +
  "        -->\n" +
  "        <native name=\"!string\"\n" +
  "                xdef:name=\"SqlNativeFunctionModel\"\n" +
  "                xdef:bean-tag-prop=\"type\">\n" +
  "        </native>\n" +
  "    </functions>\n" +
  "\n" +
  "</dialect>"

///|
///文本常量 xdef_text_182
let xdef_text_182 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<root x:schema=\"/nop/schema/xdef.xdef\"\n" +
  "      xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      name=\"string\"\n" +
  "      desc=\"string\"\n" +
  "      count=\"int\">\n" +
  "\n" +
  "    <item name=\"!var-name\" xdef:unique-attr=\"name\"/>\n" +
  "\n" +
  "</root>\n" +
  ""

///|
///文本常量 xdef_text_183
let xdef_text_183 : String = "<meta x:extends=\"/nop/schema/xmeta.xdef\" x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "      xdef:check-ns=\"ui\"\n" +
  ">\n" +
  "    <forms xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <form id=\"!string\" xdef:ref=\"/nop/schema/xui/form.xdef\"/>\n" +
  "    </forms>\n" +
  "</meta>"

///|
///文本常量 xdef_text_184
let xdef_text_184 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<mapper namespace=\"class-name\" x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "        xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "    <cache-ref namespace=\"!class-name\"/>\n" +
  "\n" +
  "    <cache type=\"string\" evication=\"string\" flushInterval=\"int\" size=\"int\" readOnly=\"boolean\" blocking=\"boolean\">\n" +
  "        <property xdef:unique-attr=\"name\" name=\"!string\" value=\"!string\"/>\n" +
  "    </cache>\n" +
  "\n" +
  "    <resultMap id=\"!string\" xdef:unique-attr=\"id\" type=\"class-name\" extends=\"generic-type\" autoMapping=\"boolean\">\n" +
  "        <constructor>\n" +
  "            <idArg name=\"!string\" xdef:unique-attr=\"name\" javaType=\"string\"\n" +
  "                   column=\"string\" jdbcType=\"string\" typeHandler=\"class-name\"\n" +
  "                   select=\"string\" resultMap=\"string\"/>\n" +
  "            <arg name=\"!string\" xdef:unique-attr=\"name\" javaType=\"string\"\n" +
  "                 column=\"string\" jdbcType=\"string\" typeHandler=\"class-name\"\n" +
  "                 select=\"string\" resultMap=\"string\"/>\n" +
  "        </constructor>\n" +
  "        <id property=\"!string\" xdef:unique-attr=\"property\" javaType=\"string\"\n" +
  "            column=\"string\" jdbcType=\"string\" typeHandler=\"class-name\"/>\n" +
  "        <result property=\"!string\" xdef:unique-attr=\"property\" javaType=\"string\"\n" +
  "                column=\"string\" jdbcType=\"string\" typeHandler=\"class-name\"/>\n" +
  "\n" +
  "        <association property=\"!string\" xdef:unique-attr=\"property\" column=\"string\" javaType=\"string\"\n" +
  "                     jdbcType=\"string\" typeHandler=\"class-name\"\n" +
  "                     select=\"string\" resultMap=\"string\" notNullColumn=\"string\" columnPrefix=\"string\"\n" +
  "                     resultSet=\"string\" foreignColumn=\"string\" autoMapping=\"boolean\" fetchType=\"string\"/>\n" +
  "        <!--\n" +
  "        @fetchType eager or lazy\n" +
  "        -->\n" +
  "        <collection property=\"!string\" xdef:unique-attr=\"property\" column=\"string\" javaType=\"string\"\n" +
  "                    jdbcType=\"string\" typeHandler=\"class-name\" ofType=\"class-name\"\n" +
  "                    select=\"string\" resultMap=\"string\" notNullColumn=\"string\" columnPrefix=\"string\"\n" +
  "                    resultSet=\"string\" foreignColumn=\"string\" autoMapping=\"boolean\" fetchType=\"string\">\n" +
  "\n" +
  "        </collection>\n" +
  "        <discriminator column=\"string\" jdbcType=\"!string\" javaType=\"class-name\" typeHandler=\"class-name\"/>\n" +
  "    </resultMap>\n" +
  "\n" +
  "    <parameterMap id=\"!string\" xdef:unique-attr=\"id\" type=\"string\">\n" +
  "        <parameter property=\"!string\" xdef:unique-attr=\"property\" javaType=\"class-name\" jdbcType=\"string\"\n" +
  "                   mode=\"string\" resultMap=\"string\" scale=\"int\" typeHandler=\"class-name\"/>\n" +
  "    </parameterMap>\n" +
  "\n" +
  "    <sql xdef:unique-attr=\"id\" id=\"!string\" lang=\"string\" databaseId=\"string\">xml</sql>\n" +
  "\n" +
  "    <insert xdef:unique-attr=\"id\" id=\"!string\" parameterMap=\"string\" parameterType=\"class-name\" timeout=\"int\"\n" +
  "            flushCache=\"boolean\" statementType=\"string\" keyProperty=\"string\" useGeneratedKeys=\"boolean\"\n" +
  "            keyColumn=\"string\" databaseId=\"string\" lang=\"string\">xml</insert>\n" +
  "\n" +
  "    <update xdef:unique-attr=\"id\" id=\"!string\" parameterMap=\"string\" parameterType=\"class-name\" timeout=\"int\"\n" +
  "            flushCache=\"boolean\" statementType=\"string\" keyProperty=\"string\" useGeneratedKeys=\"boolean\"\n" +
  "            keyColumn=\"string\" databaseId=\"string\" lang=\"string\">xml</update>\n" +
  "\n" +
  "\n" +
  "    <delete xdef:unique-attr=\"id\" id=\"!string\" parameterMap=\"string\" parameterType=\"class-name\" timeout=\"int\"\n" +
  "            flushCache=\"boolean\" statementType=\"string\" databaseId=\"string\" lang=\"string\">xml</delete>\n" +
  "\n" +
  "    <!--\n" +
  "    @resultSetType FORWARD_ONLY | SCROLL_INSENSITIVE | SCROLL_SENSITIVE\n" +
  "    @statementType STATEMENT|PREPARED|CALLABLE\n" +
  "    -->\n" +
  "    <select xdef:unique-attr=\"id\" id=\"!string\" parameterMap=\"string\" parameterType=\"class-name\" resultMap=\"string\"\n" +
  "            resultType=\"class-name\" resultSetType=\"string\" statementType=\"string\" fetchSize=\"int\" timeout=\"int\"\n" +
  "            flushCache=\"boolean\" useCache=\"boolean\" databaseId=\"string\" lang=\"string\" resultOrdered=\"boolean\"\n" +
  "            resultSets=\"string\">xml</select>\n" +
  "</mapper>\n" +
  "\n" +
  ""

///|
///文本常量 xdef_text_185
let xdef_text_185 : String = "<task x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" version=\"!int\"\n" +
  "      xmlns:xdef=\"/nop/schema/xdef.xdef\">\n" +
  "    <steps xdef:body-type=\"list\" xdef:key-attr=\"name\">\n" +
  "        <xpl name=\"!var-name\">\n" +
  "            <when>xpl-predicate</when>\n" +
  "            <source>xpl</source>\n" +
  "        </xpl>\n" +
  "    </steps>\n" +
  "\n" +
  "    <output name=\"!var-name\" xdef:unique-attr=\"name\">\n" +
  "        <source>xpl</source>\n" +
  "    </output>\n" +
  "\n" +
  "</task>"

///|
///文本常量 xdef_text_186
let xdef_text_186 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!--\n" +
  "  Rule DSL metamodel for lint rules.\n" +
  "  Design: ai-dev/design/nop-lint/10-xdef-metamodel.md section 2.\n" +
  "  Matcher uniqueness (rule container XOR, nested matcher XOR, any/all\n" +
  "  atLeastOne, stopBy/stopByRule/field pairing), the recursive composite\n" +
  "  surface (any/all/not/matches legal at every matcher-object position,\n" +
  "  roadmap item 24), and the util reference graph (unknown references and\n" +
  "  cycles rejected) are enforced at runtime by\n" +
  "  io.nop.lint.core.rule.RuleDslParser (fail-closed). The xdef:check-mutex\n" +
  "  declarations below record the same intent declaratively; the platform\n" +
  "  constraint validator inspects attribute values only, so the atLeastOne\n" +
  "  flag is deliberately left off to avoid false positives on element-form\n" +
  "  matchers. The two xdef:define fragments are mutually recursive (the same\n" +
  "  mechanism beans.xdef uses):\n" +
  "\n" +
  "  - LintMatcherBody  — the flattened matcher surface (YAML map keys become\n" +
  "    child elements): the form of the rule container, of a util value, and of\n" +
  "    a 'not' inner.\n" +
  "  - LintMatcherUnit  — the object form <matcher> (YAML list items of\n" +
  "    any/all): flat attributes pattern/kind/regex plus the nested composite\n" +
  "    children. Structural YAML depth is finite; cycle detection over the\n" +
  "    reference graph is the parser's job.\n" +
  "-->\n" +
  "<lint-rule x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "           xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "           xdef:name=\"LintRule\"\n" +
  "           xdef:parser-class=\"io.nop.lint.core.rule.RuleDslParser\"\n" +
  "           id=\"!string\"\n" +
  "           language=\"enum:Java|TypeScript|TSX|XML\"\n" +
  "           severity=\"enum:hint|info|warning|error|off\"\n" +
  "           xscriptTimeoutMs=\"int=100\">\n" +
  "\n" +
  "    <xdef:check-mutex id=\"one-matcher\" select=\"/lint-rule/rule\"\n" +
  "                      props=\"pattern,kind,regex,any,all,not,matches,inside,has,follows,precedes\"/>\n" +
  "    <xdef:check-mutex id=\"any-child-matcher\" select=\"/lint-rule/rule/any\"\n" +
  "                      props=\"pattern,kind,regex,any,all,not,matches,inside,has,follows,precedes\"/>\n" +
  "\n" +
  "    <message xdef:mandatory=\"true\">!string</message>\n" +
  "\n" +
  "    <!-- shared util rules (roadmap item 24, design 01 §3.4): id → one\n" +
  "         matcher object with the container's surface; referenced by\n" +
  "         'matches' matchers and stopBy=rule horizons. Existence and cycle\n" +
  "         freedom of the reference graph are enforced by RuleDslParser. -->\n" +
  "    <utils xdef:body-type=\"map\" xdef:key-attr=\"name\">\n" +
  "        <util name=\"!string\" xdef:ref=\"LintMatcherBody\"/>\n" +
  "    </utils>\n" +
  "\n" +
  "    <!-- matcher container: exactly one of\n" +
  "         pattern|kind|regex|any|all|not|matches|inside|has|follows|precedes\n" +
  "         (RuleDslParser XOR) -->\n" +
  "    <rule xdef:ref=\"LintMatcherBody\"/>\n" +
  "\n" +
  "    <!-- flattened matcher surface: the rule container, a util value, and a\n" +
  "         'not' inner all declare exactly one of these keys (XOR at every\n" +
  "         level is the parser's runtime authority). -->\n" +
  "    <!-- per-match value constraints: one leaf key per element; the two\n" +
  "         composite keys (anyOf/allOf) nest the same element shape one level\n" +
  "         (depth cap is the parser's runtime authority). localTypeOf is the\n" +
  "         LTYPE face — single-file declaration bindings, requires: [LTYPE]\n" +
  "         enforced fail-closed by RuleDslParser. -->\n" +
  "    <xdef:define xdef:name=\"LintConstraint\">\n" +
  "        <sameText captures=\"csv-set\"/>\n" +
  "        <differentText captures=\"csv-set\"/>\n" +
  "        <regex capture=\"string\" pattern=\"string\"/>\n" +
  "        <inList capture=\"string\" values=\"csv-set\"/>\n" +
  "        <typeOf capture=\"string\" is=\"string\"/>\n" +
  "        <notExists pattern=\"string\" message=\"string\"/>\n" +
  "        <withinDepth max=\"int\"/>\n" +
  "        <localTypeOf capture=\"string\" is=\"string\"/>\n" +
  "        <anyOf xdef:body-type=\"list\">\n" +
  "            <constraint xdef:ref=\"LintConstraint\"/>\n" +
  "        </anyOf>\n" +
  "        <allOf xdef:body-type=\"list\">\n" +
  "            <constraint xdef:ref=\"LintConstraint\"/>\n" +
  "        </allOf>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <xdef:define xdef:name=\"LintMatcherBody\">\n" +
  "        <pattern>!string</pattern>\n" +
  "        <kind>!string</kind>\n" +
  "        <regex>!string</regex>\n" +
  "        <any xdef:body-type=\"list\">\n" +
  "            <matcher xdef:ref=\"LintMatcherUnit\"/>\n" +
  "        </any>\n" +
  "        <all xdef:body-type=\"list\">\n" +
  "            <matcher xdef:ref=\"LintMatcherUnit\"/>\n" +
  "        </all>\n" +
  "        <not xdef:ref=\"LintMatcherBody\"/>\n" +
  "        <matches>!string</matches>\n" +
  "\n" +
  "        <!-- relational matchers (design 04 §5): stopBy three modes, stopByRule\n" +
  "             mandatory iff stopBy=rule, field only on inside/has; the inner\n" +
  "             shape is pattern XOR context+selector (contextual patterns,\n" +
  "             design 01 §1 — RuleDslParser enforces both directions) -->\n" +
  "        <inside pattern=\"string\" stopBy=\"enum:neighbor|end|rule=end\" stopByRule=\"string\" field=\"string\"\n" +
  "                context=\"string\" selector=\"string\"/>\n" +
  "        <has pattern=\"string\" stopBy=\"enum:neighbor|end|rule=end\" stopByRule=\"string\" field=\"string\"\n" +
  "             context=\"string\" selector=\"string\"/>\n" +
  "        <follows pattern=\"string\" stopBy=\"enum:neighbor|end|rule=end\" stopByRule=\"string\"\n" +
  "                 context=\"string\" selector=\"string\"/>\n" +
  "        <precedes pattern=\"string\" stopBy=\"enum:neighbor|end|rule=end\" stopByRule=\"string\"\n" +
  "                  context=\"string\" selector=\"string\"/>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <!-- object-form matcher unit (roadmap item 24): the list items of\n" +
  "         any/all. Flat attributes keep the backward-compatible branch\n" +
  "         conjunction (pattern+kind on one branch); the nested children carry\n" +
  "         the composite surface. -->\n" +
  "    <xdef:define xdef:name=\"LintMatcherUnit\" pattern=\"string\" kind=\"string\" regex=\"string\">\n" +
  "        <any xdef:body-type=\"list\">\n" +
  "            <matcher xdef:ref=\"LintMatcherUnit\"/>\n" +
  "        </any>\n" +
  "        <all xdef:body-type=\"list\">\n" +
  "            <matcher xdef:ref=\"LintMatcherUnit\"/>\n" +
  "        </all>\n" +
  "        <not xdef:ref=\"LintMatcherBody\"/>\n" +
  "        <matches>string</matches>\n" +
  "        <inside pattern=\"string\" stopBy=\"enum:neighbor|end|rule=end\" stopByRule=\"string\" field=\"string\"\n" +
  "                context=\"string\" selector=\"string\"/>\n" +
  "        <has pattern=\"string\" stopBy=\"enum:neighbor|end|rule=end\" stopByRule=\"string\" field=\"string\"\n" +
  "             context=\"string\" selector=\"string\"/>\n" +
  "        <follows pattern=\"string\" stopBy=\"enum:neighbor|end|rule=end\" stopByRule=\"string\"\n" +
  "                 context=\"string\" selector=\"string\"/>\n" +
  "        <precedes pattern=\"string\" stopBy=\"enum:neighbor|end|rule=end\" stopByRule=\"string\"\n" +
  "                  context=\"string\" selector=\"string\"/>\n" +
  "    </xdef:define>\n" +
  "\n" +
  "    <!-- per-match value constraints (design 01 §3.2/§3.3, roadmap item 22):\n" +
  "         top-level field, one constraint key (camelCase, same as the YAML key)\n" +
  "         per list element. Element XOR, required sub-fields, captures size and\n" +
  "         name shape, withinDepth range, and the typeOf->requires:L2 gate are\n" +
  "         all enforced fail-closed by io.nop.lint.core.rule.RuleDslParser (the\n" +
  "         runtime authority, as for matcher uniqueness). Constraints are value\n" +
  "         predicates over the match's captures: a match is reported only when\n" +
  "         every constraint holds; filtered matches are counted\n" +
  "         (constraintFilteredMatches), never dropped silently. -->\n" +
  "    <constraints xdef:body-type=\"list\">\n" +
  "        <constraint xdef:ref=\"LintConstraint\"/>\n" +
  "    </constraints>\n" +
  "\n" +
  "    <!-- xpl fragment text carried verbatim; XPL compilation belongs to RuleCompiler\n" +
  "         (roadmap item 14). This plan only guarantees text round-trip. -->\n" +
  "    <xscript>string</xscript>\n" +
  "\n" +
  "    <!-- autofix template (roadmap item 25, design 01 §2/§3): description and\n" +
  "         template are mandatory non-blank (RuleDslParser fail-closed); suggest\n" +
  "         defaults to false (suggestion-only, never applied by the fix flow).\n" +
  "         A fix together with xscript, or a fix on the XML language path, is\n" +
  "         rejected (the template would be silently dropped there). -->\n" +
  "    <fix description=\"!string\" template=\"!string\" suggest=\"boolean=false\"/>\n" +
  "\n" +
  "    <!-- rewrite-only template (nop-refactor WI3, design 01 §2 transform):\n" +
  "         matches rewrite the file without ever producing a user-facing\n" +
  "         diagnostic — description and template are mandatory non-blank\n" +
  "         (RuleDslParser fail-closed). Mutually exclusive with fix; rejected\n" +
  "         with xscript, with any severity (top-level or metadata), with\n" +
  "         suggest-carrying fix, and with an explicit autoFixable=false (a\n" +
  "         transform is auto-fixable by definition). The XML language path\n" +
  "         rejects it at compile time, same as fix. `message` stays mandatory\n" +
  "         at the schema level for every rule; for transform rules it is a\n" +
  "         self-description only and never reaches any report surface. -->\n" +
  "    <transform description=\"!string\" template=\"!string\"/>\n" +
  "\n" +
  "    <!-- analyzer dependency levels, e.g. L1,L2 (csv-set) -->\n" +
  "    <requires>csv-set</requires>\n" +
  "\n" +
  "    <metadata category=\"!string\" severity=\"enum:hint|info|warning|error|off\"\n" +
  "              autoFixable=\"boolean=false\" version=\"string=1.0\" source=\"csv-set\"/>\n" +
  "\n" +
  "    <options xdef:body-type=\"map\" xdef:key-attr=\"key\">\n" +
  "        <option key=\"!var-name\" value=\"!string\"/>\n" +
  "    </options>\n" +
  "    <!-- shared environment config injected by the ruleset layer (Phase 2) -->\n" +
  "    <settings xdef:body-type=\"map\" xdef:key-attr=\"key\">\n" +
  "        <setting key=\"!var-name\" value=\"!string\"/>\n" +
  "    </settings>\n" +
  "\n" +
  "    <files include=\"csv-set\" exclude=\"csv-set\"/>\n" +
  "</lint-rule>\n" +
  ""

///|
///文本常量 xdef_text_187
let xdef_text_187 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n" +
  "<!--\n" +
  "  Ruleset DSL metamodel (roadmap item 27, design 10 §3 Phase 2 sketch landed).\n" +
  "  A ruleset bundles inline rules (each carrying the FULL lint-rule surface via\n" +
  "  xdef:ref, the same cross-file-ref + key-attr mechanism table-validator.xdef\n" +
  "  uses) and run-level exemptions (design 09 §4).\n" +
  "\n" +
  "  Landed deltas vs the design 10 §3 sketch (recorded per its §2 decisions):\n" +
  "  - xdef:name=\"LintRuleset\" — the sketch's \"lint-ruleset\" value is not a legal\n" +
  "    var name and fails at load (design 10 §2 var-name ruling).\n" +
  "  - exemption files/ranges are csv-set ATTRIBUTES, not repeated sub-elements:\n" +
  "    the YAML surface maps list values onto csv attributes per design 10 §2\n" +
  "    (duplicate sub-tags crash in the DslModelParser).\n" +
  "\n" +
  "  The runtime authority for semantic validation (reason mandatory, unknown\n" +
  "  exemption rule ids, duplicate rule ids across the ruleset/file coexistence)\n" +
  "  is io.nop.lint.core.rule.RuleSetModel / RuleSetLoader — fail-closed, never a\n" +
  "  silent skip.\n" +
  "-->\n" +
  "<lint-ruleset x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "              xmlns:xdef=\"/nop/schema/xdef.xdef\"\n" +
  "              xdef:name=\"LintRuleset\"\n" +
  "              xdef:parser-class=\"io.nop.lint.core.rule.RuleSetModel\"\n" +
  "              id=\"!string\">\n" +
  "\n" +
  "    <!-- inline rules: each entry is a complete lint-rule model -->\n" +
  "    <rules xdef:body-type=\"list\" xdef:key-attr=\"id\">\n" +
  "        <rule id=\"!string\" xdef:ref=\"/nop/lint/schema/lint-rule.xdef\"/>\n" +
  "    </rules>\n" +
  "\n" +
  "    <!-- run-level exemptions (design 09 §4): rule + reason mandatory; files\n" +
  "         = glob list as csv-set (v1 matching surface); ranges parsed and kept\n" +
  "         but NOT matched by the engine in v1 (rule-defined semantic keys). -->\n" +
  "    <exemptions xdef:body-type=\"list\">\n" +
  "        <exemption rule=\"!string\" reason=\"!string\" files=\"csv-set\" ranges=\"csv-set\"/>\n" +
  "    </exemptions>\n" +
  "</lint-ruleset>\n" +
  ""

///|
/// `xdef` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn xdef_corpus_items() -> Array[ModelXdefCorpusItem] {
  [
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/agent/ai-plan.xdef",
      rel_path: "nop/ai/schema/agent/ai-plan.xdef",
      sha256: "548e9910d1e73637c9b809e8522ba1e2322747a5068adc8488cb43095e5339b0",
      text: xdef_text_0,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/api.xdef",
      rel_path: "nop/ai/schema/coder/api.xdef",
      sha256: "1e2e7890b0f51747dd2900a32ac5102771d9760991712b5bfd5e5ff0993aa16a",
      text: xdef_text_1,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/auth.xdef",
      rel_path: "nop/ai/schema/coder/auth.xdef",
      sha256: "ecf7a71aecd1bf336d42226d80d9270a70f60c65dfe92b177157852a5abbddd7",
      text: xdef_text_2,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/file-contents.xdef",
      rel_path: "nop/ai/schema/coder/file-contents.xdef",
      sha256: "f17b785d2dae0e1248b3879d673b73b44985b9d70a32b3064210a10eee5c8195",
      text: xdef_text_3,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/flow.xdef",
      rel_path: "nop/ai/schema/coder/flow.xdef",
      sha256: "7b998baacb8e1a1bc56375f56ab35c06f0085c7746412a55c15d44357e797bf5",
      text: xdef_text_4,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/form.xdef",
      rel_path: "nop/ai/schema/coder/form.xdef",
      sha256: "fed8305698d954dbdabe883e9a6aede0b7021a94a520d77f2d98c6fd8bafbde9",
      text: xdef_text_5,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/grid.xdef",
      rel_path: "nop/ai/schema/coder/grid.xdef",
      sha256: "57a85939665355d0897de91888ab2bbe6a66fc9d872f654029658a7f8424afc1",
      text: xdef_text_6,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/orm.xdef",
      rel_path: "nop/ai/schema/coder/orm.xdef",
      sha256: "d78f25f677570c9d216f01f528641caac8c586fe61ba2520ff6a8a0a448797c4",
      text: xdef_text_7,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/prompts.xdef",
      rel_path: "nop/ai/schema/coder/prompts.xdef",
      sha256: "b9858cdd86165797b5edcf12ac11428ddcae5c9b74741ab267118ff18f195dc5",
      text: xdef_text_8,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/record-file.xdef",
      rel_path: "nop/ai/schema/coder/record-file.xdef",
      sha256: "9cc3447b947c2423752cd64b134f8b24179f50a526e9e04faf62f83327a78170",
      text: xdef_text_9,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/resource.xdef",
      rel_path: "nop/ai/schema/coder/resource.xdef",
      sha256: "3ee9ea48b9a282897ad8a61e8bb7019e85768b529b1e24120d843780b559555e",
      text: xdef_text_10,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/simple-api.xdef",
      rel_path: "nop/ai/schema/coder/simple-api.xdef",
      sha256: "46652ca6889d889488b195492b86f079d284275413ed09d21cb620c6e55a55cc",
      text: xdef_text_11,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/task.xdef",
      rel_path: "nop/ai/schema/coder/task.xdef",
      sha256: "9729665787a37fde67ed355ae941df1036b3e9bd60ee23c730dc07eabae24a80",
      text: xdef_text_12,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/workbook.xdef",
      rel_path: "nop/ai/schema/coder/workbook.xdef",
      sha256: "970de0861e18048e00b058613cbd36fb499ad13e10c8e22340e1a78e0a951c04",
      text: xdef_text_13,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/schema/coder/xml-dsl.xdef",
      rel_path: "nop/ai/schema/coder/xml-dsl.xdef",
      sha256: "be655cdbdb8a2700cd426a30e0d5521744f421e489460d219f11f716e87df81c",
      text: xdef_text_14,
    },
    {
      path: "nop-ai/nop-ai-dsl-orm/src/main/resources/_vfs/nop/schema/gpt/orm.xdef",
      rel_path: "nop/schema/gpt/orm.xdef",
      sha256: "37bdaf02269522a9ae57b23da73392c931c998ce3de44f6c99009ba89c527848",
      text: xdef_text_15,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/test/resources/_vfs/nop/schema/apply-delta-test.xdef",
      rel_path: "nop/schema/apply-delta-test.xdef",
      sha256: "e5c9ce1e771423dd9ecc32eaea7c1b723c90f8fe473c2c3e0a17d72ef0347f54",
      text: xdef_text_16,
    },
    {
      path: "nop-auth/nop-auth-web/src/test/resources/_vfs/_delta/default/nop/schema/xui/xview.xdef",
      rel_path: "_delta/default/nop/schema/xui/xview.xdef",
      sha256: "d9daba798044194b9546d4c887c611be4e3b6194dd01a80f9ddec49b353c4530",
      text: xdef_text_17,
    },
    {
      path: "nop-code/nop-code-core/src/main/resources/_vfs/nop/code/schema/code-semantics.xdef",
      rel_path: "nop/code/schema/code-semantics.xdef",
      sha256: "9520801c3ce2a0ac675ccfbbafe2905bca7255cf18136c48cf2b7826ef41fd56",
      text: xdef_text_18,
    },
    {
      path: "nop-compat/nop-compat-suite/src/main/resources/nop/compat/suite/cases/dsl/xdef/coder-prompts/input/_vfs/nop/ai/schema/coder/prompts.xdef",
      rel_path: "nop/ai/schema/coder/prompts.xdef",
      sha256: "b9858cdd86165797b5edcf12ac11428ddcae5c9b74741ab267118ff18f195dc5",
      text: xdef_text_19,
    },
    {
      path: "nop-compat/nop-compat-suite/src/main/resources/nop/compat/suite/cases/dsl/xdef/coder-record-file/input/_vfs/nop/ai/schema/coder/record-file.xdef",
      rel_path: "nop/ai/schema/coder/record-file.xdef",
      sha256: "9cc3447b947c2423752cd64b134f8b24179f50a526e9e04faf62f83327a78170",
      text: xdef_text_20,
    },
    {
      path: "nop-compat/nop-compat-suite/src/main/resources/nop/compat/suite/cases/dsl/xdef/error-malformed-xml/input/_vfs/test/broken-format.xdef",
      rel_path: "test/broken-format.xdef",
      sha256: "526fa26ad52dc6f382d43923d66582422e6b64a610057019cd65960a6a795e75",
      text: xdef_text_21,
    },
    {
      path: "nop-compat/nop-compat-suite/src/main/resources/nop/compat/suite/cases/dsl/xdef/error-unknown-schema/input/_vfs/test/unknown-base.xdef",
      rel_path: "test/unknown-base.xdef",
      sha256: "53b9606d5eb6b3f214cd3e4c8659b1bbce6e96c05052f8a51cc327f42d42a260",
      text: xdef_text_22,
    },
    {
      path: "nop-compat/nop-compat-suite/src/main/resources/nop/compat/suite/cases/dsl/xdef/extends-basic/input/_vfs/test/xmeta-ext.xdef",
      rel_path: "test/xmeta-ext.xdef",
      sha256: "8acbb808589007392c176a890af87c5429db0710e6062465db268b5cebdb3112",
      text: xdef_text_23,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-api/src/main/resources/_vfs/nop/schema/plugin/plugin.xdef",
      rel_path: "nop/schema/plugin/plugin.xdef",
      sha256: "36419bf28b5e4f3219b922c4b2560028aec10ec1f4a3905a3a7a51ccd78a16dc",
      text: xdef_text_24,
    },
    {
      path: "nop-dev-tools/nop-devtools-gateway/src/main/resources/_vfs/nop/schema/devtools/baseline.xdef",
      rel_path: "nop/schema/devtools/baseline.xdef",
      sha256: "0670bfdbc887c5080de7391f43dcac1cc83f087905327a16c4489d1311ad720a",
      text: xdef_text_25,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/_delta/test/doc/example.xdef",
      rel_path: "_delta/test/doc/example.xdef",
      sha256: "54fa12b82d8376787d5518cd077ba76cee7bfa535cf3c2ab83a2386c20a63ce2",
      text: xdef_text_26,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/doc/example.xdef",
      rel_path: "test/doc/example.xdef",
      sha256: "e35e4297ef68f0be725b8a40cb7193e68c9db3432280c24b8973b34617496218",
      text: xdef_text_27,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/lang/lang-error.xdef",
      rel_path: "test/lang/lang-error.xdef",
      sha256: "718d5024e50017a9c7e7abfe4ff49985f1144dfddf4d4d28ec2cef932e810d61",
      text: xdef_text_28,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/lang/lang.xdef",
      rel_path: "test/lang/lang.xdef",
      sha256: "daff61f4b038ae6164ff6c57c0a1c68d9a19452ba6a83dacb29e15de5d2a01b5",
      text: xdef_text_29,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/reference/test-filter.xdef",
      rel_path: "test/reference/test-filter.xdef",
      sha256: "5f59b0c0476a76aa98d249fe74b4293f7db4b7424d22203b83832ff6e1a21ebd",
      text: xdef_text_30,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/schema/nop-xdef.xdef",
      rel_path: "test/schema/nop-xdef.xdef",
      sha256: "3a121448808ff70a9b04b9388dc0ffeeec60c2f0a3a0cbc77602d24f50eccb35",
      text: xdef_text_31,
    },
    {
      path: "nop-format/nop-ooxml/nop-ooxml-xlsx/src/test/resources/_vfs/_delta/default/nop/schema/api.xdef",
      rel_path: "_delta/default/nop/schema/api.xdef",
      sha256: "0e44838f73b0fe00d4d1228a6e9c35636b09d65413e2a80748f61dc72818be89",
      text: xdef_text_32,
    },
    {
      path: "nop-frontend-support/nop-ui/src/test/resources/_vfs/test/test.xdef",
      rel_path: "test/test.xdef",
      sha256: "a0e95ce327fa2e473fb4c1cfcd4ae692259c5aef489520a29fbd7a7599881cd9",
      text: xdef_text_33,
    },
    {
      path: "nop-kernel/nop-kernel-cli/demo/_vfs/_delta/default/nop/schema/orm/entity.xdef",
      rel_path: "_delta/default/nop/schema/orm/entity.xdef",
      sha256: "dd386ad0ce0ef188d7fbed865b5a1747a774ede7ebf152021dea289c7b3a0386",
      text: xdef_text_34,
    },
    {
      path: "nop-kernel/nop-kernel-cli/demo/_vfs/_delta/default/nop/schema/orm/orm.xdef",
      rel_path: "_delta/default/nop/schema/orm/orm.xdef",
      sha256: "dd386ad0ce0ef188d7fbed865b5a1747a774ede7ebf152021dea289c7b3a0386",
      text: xdef_text_35,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/action-auth.xdef",
      rel_path: "nop/schema/action-auth.xdef",
      sha256: "925b7c6877a5e4e3e72fdf644ca9662348b96813739819822ac7e8404b9f85dc",
      text: xdef_text_36,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/agent-plan.xdef",
      rel_path: "nop/schema/ai/agent-plan.xdef",
      sha256: "c03afad26efec9b7fbe67aa6ef91d03ee71685a0a930c11d528c9931bbe1eda0",
      text: xdef_text_37,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/agent.xdef",
      rel_path: "nop/schema/ai/agent.xdef",
      sha256: "a38bb022117ed4db7603c607736254805b27217f401ec64f9ce6c59d515c0d38",
      text: xdef_text_38,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/ai-pricing.xdef",
      rel_path: "nop/schema/ai/ai-pricing.xdef",
      sha256: "5d6c095502d6da2fe170aec1a866d153a8b29a82d74834ec1891294b31af0995",
      text: xdef_text_39,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/chat-options.xdef",
      rel_path: "nop/schema/ai/chat-options.xdef",
      sha256: "91c819deef15ef9b57ea5eec6003951a4b809fb49732d2385aba0d16584ca9f1",
      text: xdef_text_40,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/llm-failover.xdef",
      rel_path: "nop/schema/ai/llm-failover.xdef",
      sha256: "bcf7726811c07089087dfe32ea81fdcdea68fd88e832cdaff95ff2ad95cb09ae",
      text: xdef_text_41,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/llm.xdef",
      rel_path: "nop/schema/ai/llm.xdef",
      sha256: "f047c8de9d1ee5539d885c293f9a2d8ec2e35d3accaae45e2f414d7ab47de877",
      text: xdef_text_42,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/model-class.xdef",
      rel_path: "nop/schema/ai/model-class.xdef",
      sha256: "012b2dfc49c3b96c80d09b2d31865f4d0f737c2aa8b387a5852ce5a8721e5155",
      text: xdef_text_43,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/pricing-slot.xdef",
      rel_path: "nop/schema/ai/pricing-slot.xdef",
      sha256: "d493864024cc7cf37e5fe71d810d62d09efa342136226c03b6dc7a5efe8182c8",
      text: xdef_text_44,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/prompt.xdef",
      rel_path: "nop/schema/ai/prompt.xdef",
      sha256: "410690c5f690064c154719b96ab1062d807d0626e22d680c81647826e435665b",
      text: xdef_text_45,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/recipe.xdef",
      rel_path: "nop/schema/ai/recipe.xdef",
      sha256: "02c211d6d3d5e7892960192053d908bc72c9c737f66409e4a55fcff7a2d895a8",
      text: xdef_text_46,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/tool/available-skills.xdef",
      rel_path: "nop/schema/ai/tool/available-skills.xdef",
      sha256: "dccbdcce418fa2e2c61e9da2c7f8f7598df689754a4806e53947376cfa05392c",
      text: xdef_text_47,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/tool/call-tools-response.xdef",
      rel_path: "nop/schema/ai/tool/call-tools-response.xdef",
      sha256: "2a5c505e16d5624dfa952016a7f00aee55e70afccee7c8430bb44a2de014a354",
      text: xdef_text_48,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/tool/call-tools.xdef",
      rel_path: "nop/schema/ai/tool/call-tools.xdef",
      sha256: "9ba48b92785619b1c46d53901a68269c8dad0958b11754158446b563f1ad43f6",
      text: xdef_text_49,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/tool/tool-call.xdef",
      rel_path: "nop/schema/ai/tool/tool-call.xdef",
      sha256: "f29449765f4ef50635610c1baaee7cd5d089f62ccf75fa024e1248bd37ae561c",
      text: xdef_text_50,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/ai/tool/tool.xdef",
      rel_path: "nop/schema/ai/tool/tool.xdef",
      sha256: "a48c03703e63266825056d4a6a53e2773529296c055d30b37cc09e6de5855476",
      text: xdef_text_51,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/api.xdef",
      rel_path: "nop/schema/api.xdef",
      sha256: "1464ce6f8ee2150a2389538a6dc800f7f5025c1a60c696fa084f02d6e09ac450",
      text: xdef_text_52,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/beans.xdef",
      rel_path: "nop/schema/beans.xdef",
      sha256: "222152995a8180c2ec66b65c5b7b0c6ad7e32f137916359322593a0d794762c6",
      text: xdef_text_53,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/biz/state-machine.xdef",
      rel_path: "nop/schema/biz/state-machine.xdef",
      sha256: "187819633385c1fb77cd2c4ff9799b1dae734943cd8068ee4e90c35687f2b592",
      text: xdef_text_54,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/biz/xbiz.xdef",
      rel_path: "nop/schema/biz/xbiz.xdef",
      sha256: "48226a9fb12c0a770191341b845ebc37f21ea314742ba11379638a71f5cca9a6",
      text: xdef_text_55,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/conf.xdef",
      rel_path: "nop/schema/conf.xdef",
      sha256: "a8beed6a1c64d45a077db0ae64de580b82f151eeea6e101a436eab53e021c7fe",
      text: xdef_text_56,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/convert.xdef",
      rel_path: "nop/schema/convert.xdef",
      sha256: "91f4010da5c52f8e25aba3c8390e7722f6d10bc7c72057afba4b1f906b688cc3",
      text: xdef_text_57,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/credential/credential-type.xdef",
      rel_path: "nop/schema/credential/credential-type.xdef",
      sha256: "f53bdc5f35d29b88de568ca457593375a0146a27a855df199d0bd323c1a49cd4",
      text: xdef_text_58,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/data-auth.xdef",
      rel_path: "nop/schema/data-auth.xdef",
      sha256: "e21fe5f585e4751daa41530a9f24a69b473254c50a3d86b5140a6bbcec3afde3",
      text: xdef_text_59,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/db-migration/migration.xdef",
      rel_path: "nop/schema/db-migration/migration.xdef",
      sha256: "e5dd4f65b92260980075f3332e502df630db46cb70177c5a46bedf8123c7925f",
      text: xdef_text_60,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/db/export-db.xdef",
      rel_path: "nop/schema/db/export-db.xdef",
      sha256: "5f7eb05934c8ee7f959f40b039b7e4443ba3466d613eaf570af08dbdda94375c",
      text: xdef_text_61,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/db/import-db.xdef",
      rel_path: "nop/schema/db/import-db.xdef",
      sha256: "057b3e38e28faf1a4cf56ff01607dfe4e6a2d50bd2ea3ca956da71749b99594b",
      text: xdef_text_62,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/db/jdbc-connection.xdef",
      rel_path: "nop/schema/db/jdbc-connection.xdef",
      sha256: "dbdcdcfcef27a56fa6232c37cda6f38dbffe77a4fd1176e51c64fb4cdc71fa0f",
      text: xdef_text_63,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/db/table-field.xdef",
      rel_path: "nop/schema/db/table-field.xdef",
      sha256: "c80411aa30a0743f93ac25e708266023b57239f21244f5a1b9eb52c718ad5127",
      text: xdef_text_64,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/designer/graph-designer.xdef",
      rel_path: "nop/schema/designer/graph-designer.xdef",
      sha256: "3ecf070c98f92a36c40db63f7ec3cf452e9a6419b35f56c0e81a820bf926ed64",
      text: xdef_text_65,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/errors.xdef",
      rel_path: "nop/schema/errors.xdef",
      sha256: "f8557b056b90430f3cdc5246cb0104c4c63085750ef5a9bc6cd28c819c75f6cf",
      text: xdef_text_66,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/excel/anchor.xdef",
      rel_path: "nop/schema/excel/anchor.xdef",
      sha256: "647a3d443cb3dc9903a817f0472a0b7a79269debc6844c0aa82f2420efcc2977",
      text: xdef_text_67,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/excel/chart.xdef",
      rel_path: "nop/schema/excel/chart.xdef",
      sha256: "813be42a13652f55187d99918f17541f7fbc0c25c26b36ac8a1281e2c82d3dc9",
      text: xdef_text_68,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/excel/excel-table.xdef",
      rel_path: "nop/schema/excel/excel-table.xdef",
      sha256: "fb1e1471dd5cd408aa1dd9a4968d65546230ff8e040c29bd76c3574944a78b91",
      text: xdef_text_69,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/excel/font.xdef",
      rel_path: "nop/schema/excel/font.xdef",
      sha256: "8ff5070c75bb52b8f00e9495b7f12e76fb4fe8af46e5f58ce765d4ba68d79bd8",
      text: xdef_text_70,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/excel/imp.xdef",
      rel_path: "nop/schema/excel/imp.xdef",
      sha256: "fc7ef83e9d91f9a8d2960b10f22dbe88c80bda2167d9f496e14756dce2862917",
      text: xdef_text_71,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/excel/page-margins.xdef",
      rel_path: "nop/schema/excel/page-margins.xdef",
      sha256: "2da6ea4bb050eed57c81f38d173bd7ba4b22aafc73b051c5580453d573174912",
      text: xdef_text_72,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/excel/page-setup.xdef",
      rel_path: "nop/schema/excel/page-setup.xdef",
      sha256: "0555a54aaa4e296bbd3a25942276f87e98ea58ccf37aeddfbe5501e4b2580e63",
      text: xdef_text_73,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/excel/sheet-protection.xdef",
      rel_path: "nop/schema/excel/sheet-protection.xdef",
      sha256: "6a2f6b27df2c1468c1823e2898186e47d97f85a88b4ab26dfd03e454f10dd046",
      text: xdef_text_74,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/excel/style.xdef",
      rel_path: "nop/schema/excel/style.xdef",
      sha256: "9cb1d20f77c36e2f3869b769505be9f2cdcc9e189baf8a83d3e73fea3aa7de1d",
      text: xdef_text_75,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/excel/workbook.xdef",
      rel_path: "nop/schema/excel/workbook.xdef",
      sha256: "dfd4aacdf856439d9c8a4cef8087e67880dc4900afc960dfaa8921b942728765",
      text: xdef_text_76,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/gateway.xdef",
      rel_path: "nop/schema/gateway.xdef",
      sha256: "e1de7dde4ca352e9f4c89890eab15b003702af2a012eb36579bf2affc3b6d996",
      text: xdef_text_77,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/lang/class.xdef",
      rel_path: "nop/schema/lang/class.xdef",
      sha256: "1d9848ef31ad1d2c2021ad93c0da91aeba27b972b7589ebb7da9b31670746af6",
      text: xdef_text_78,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/lang/compilation-unit.xdef",
      rel_path: "nop/schema/lang/compilation-unit.xdef",
      sha256: "110840aa4dfa02ac63e7c2ed156986e007efeec1c708c380d2e6c6a810c4aac8",
      text: xdef_text_79,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/lang/method.xdef",
      rel_path: "nop/schema/lang/method.xdef",
      sha256: "0bdbb25e104759f03f6c4715a8e140d0b3b7397669cf30f9be132421c8e4a5b9",
      text: xdef_text_80,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/message.xdef",
      rel_path: "nop/schema/message.xdef",
      sha256: "4f18d048e4ce595b3484adf7d89c3bf009396f12b25fe2a02f072fb880f5fd13",
      text: xdef_text_81,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/office/border-style.xdef",
      rel_path: "nop/schema/office/border-style.xdef",
      sha256: "64ac3bee167833e82bdcdca41db9a7be9bd53cc37dbfa1edf9153c7e51c1b110",
      text: xdef_text_82,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/office/doc.xdef",
      rel_path: "nop/schema/office/doc.xdef",
      sha256: "a0211adec85a1ad26cbc0eaa58c8f2c07ff8ce66b046ba52c0901c008efb0a74",
      text: xdef_text_83,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/office/font.xdef",
      rel_path: "nop/schema/office/font.xdef",
      sha256: "58ab07e004ebf2f4d85231e0381cd02f26bd5b8ec75dce987d5c9b01273b8090",
      text: xdef_text_84,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/office/word-cell-style.xdef",
      rel_path: "nop/schema/office/word-cell-style.xdef",
      sha256: "7ee2a72416681231650c3a27c2adb06fd775e61abd8f190d95c76c9ffdd4a3ef",
      text: xdef_text_85,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/office/word-list-style.xdef",
      rel_path: "nop/schema/office/word-list-style.xdef",
      sha256: "4a7c520cb5d44a21076f1501f5d2ffd12733606b9e515048c1ce3bfdaa5c91c5",
      text: xdef_text_86,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/office/word-paragraph-style.xdef",
      rel_path: "nop/schema/office/word-paragraph-style.xdef",
      sha256: "b6d855644dc5f5f22cb80ddbf2357dbcdebc7fb9b351fb27ba01bc2cbc223b5c",
      text: xdef_text_87,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/office/word-run-style.xdef",
      rel_path: "nop/schema/office/word-run-style.xdef",
      sha256: "d4e48997e378f99fd757b47b757d5e07e318196ccee29079edea5f5a2f1be6f7",
      text: xdef_text_88,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/office/word-table-style.xdef",
      rel_path: "nop/schema/office/word-table-style.xdef",
      sha256: "c5b98133c28222f6a9be4328a66a95af3613bda01a709d7aa0d290dd3f730d15",
      text: xdef_text_89,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/office/word-table.xdef",
      rel_path: "nop/schema/office/word-table.xdef",
      sha256: "cc6403fe2d324aa59337546d04c47efd81b15a690802a53ecd6d99006c44821e",
      text: xdef_text_90,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/orm/dialect.xdef",
      rel_path: "nop/schema/orm/dialect.xdef",
      sha256: "4a6706883409a52ec7500ad99b812c2d1dcd9a81ff90ffa4c5cfefc5235676e2",
      text: xdef_text_91,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/orm/dict.xdef",
      rel_path: "nop/schema/orm/dict.xdef",
      sha256: "33eecf52376ac695bf0922b4d76e069dcc02f0cb72ef8293f2655cd836b42e2e",
      text: xdef_text_92,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/orm/entity.xdef",
      rel_path: "nop/schema/orm/entity.xdef",
      sha256: "ed660d370f9b7fdbd0ed30c95daf4ea402b18767df50c315df8af56f2e3fe1e0",
      text: xdef_text_93,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/orm/orm-interceptor.xdef",
      rel_path: "nop/schema/orm/orm-interceptor.xdef",
      sha256: "bcd68478332f7e307321fb710412f9aebaeed4da9ba1b6c1f74339ad4bfecd46",
      text: xdef_text_94,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/orm/orm.xdef",
      rel_path: "nop/schema/orm/orm.xdef",
      sha256: "68cb6677d0bf06f3610b4a5f564c4f727529423e294ae047af4284f252e1d114",
      text: xdef_text_95,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/orm/sql-lib.xdef",
      rel_path: "nop/schema/orm/sql-lib.xdef",
      sha256: "3618485ccd6df6611a424c17f65ed5270c822936e9b1b90b3672f69e1ecc6861",
      text: xdef_text_96,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/orm/view-entity.xdef",
      rel_path: "nop/schema/orm/view-entity.xdef",
      sha256: "ff4d35975f6dcbb15ef7c4ad3d118fb40df4302c9e705175dac25489645caf0b",
      text: xdef_text_97,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/query/filter.xdef",
      rel_path: "nop/schema/query/filter.xdef",
      sha256: "a480fc1a429890e39fd1ecf1c3fcf7a328e26079d39cab24c4a2753061d8ab88",
      text: xdef_text_98,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/query/group-by.xdef",
      rel_path: "nop/schema/query/group-by.xdef",
      sha256: "22c7b46479ac9b2b7121e9bbb7a835449983556aababaffbc5390b68ce27dffd",
      text: xdef_text_99,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/query/order-by.xdef",
      rel_path: "nop/schema/query/order-by.xdef",
      sha256: "665fda643f997d78b35d34312307a72b11a8555b80d4c86a0cab00d8c43301e3",
      text: xdef_text_100,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/query/query.xdef",
      rel_path: "nop/schema/query/query.xdef",
      sha256: "30d17a35af46e92ef1f354f74d36652b84539a8a72d7dc9902e275be635951dc",
      text: xdef_text_101,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/record/packet-codec.xdef",
      rel_path: "nop/schema/record/packet-codec.xdef",
      sha256: "15240bc5890e74e8d3609f03ebb5b26832cae6b326be6811498cd04b5819bf25",
      text: xdef_text_102,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/record/record-definitions.xdef",
      rel_path: "nop/schema/record/record-definitions.xdef",
      sha256: "73486f764408938d8db28703400a552e8ac56b532a8da5be203898a7797b4e27",
      text: xdef_text_103,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/record/record-field.xdef",
      rel_path: "nop/schema/record/record-field.xdef",
      sha256: "9300b08e7a1503659d01a55de3e52fec942aedd6385bba3f4a5aa92511704fe6",
      text: xdef_text_104,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/record/record-file.xdef",
      rel_path: "nop/schema/record/record-file.xdef",
      sha256: "de5dadb2c650d9c252dcd7de44ff0cf22a78bdbc8f979d92797113d9fbbfcff4",
      text: xdef_text_105,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/record/record-mapping.xdef",
      rel_path: "nop/schema/record/record-mapping.xdef",
      sha256: "58e1b6f360766151f555b7f8e10cdf7e2f8f07b1a0ec81b9a5d69eb54d68148e",
      text: xdef_text_106,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/record/record-mappings.xdef",
      rel_path: "nop/schema/record/record-mappings.xdef",
      sha256: "fe654c375ea9947c675ab15eef713624daacbfd9572ffc855f9410191e273463",
      text: xdef_text_107,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/record/record-object.xdef",
      rel_path: "nop/schema/record/record-object.xdef",
      sha256: "0bb437543a0e0394d33ad6824b1ea72587683c5b5c9c2b5949aa8c0b97be2af6",
      text: xdef_text_108,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/record/record-param.xdef",
      rel_path: "nop/schema/record/record-param.xdef",
      sha256: "323bde864924da16a59a68a58202da9e111cada16ef713798dc817a6992fc81d",
      text: xdef_text_109,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/record/record-simple-field.xdef",
      rel_path: "nop/schema/record/record-simple-field.xdef",
      sha256: "287b913e029bc17686114a8f04a7943f20537d7c45a62ebe7676f8e171fa6e56",
      text: xdef_text_110,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/record/record-template.xdef",
      rel_path: "nop/schema/record/record-template.xdef",
      sha256: "1f802246f5b68e66fa23fb3fd5119f40575c0dda2c37104956348672a6c45c01",
      text: xdef_text_111,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/register-model.xdef",
      rel_path: "nop/schema/register-model.xdef",
      sha256: "2f6b35809902a8adaa297765cd5ef6f017901c713ab1383a27fd524c5cdd8acc",
      text: xdef_text_112,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/registry.xdef",
      rel_path: "nop/schema/registry.xdef",
      sha256: "463b2222178c6e58cc1fe94a954e40cb4309210b0c9bbb8c2f7ed844c21630ff",
      text: xdef_text_113,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/rule.xdef",
      rel_path: "nop/schema/rule.xdef",
      sha256: "160b8908b32a9414e7b2a15b0aa2817e722935f7c2190c11066630f91e9b429a",
      text: xdef_text_114,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/schema/auth.xdef",
      rel_path: "nop/schema/schema/auth.xdef",
      sha256: "1f31567dfe87b0c8ca11a52173c457b8b27424f92c272536b1bae7bd328655df",
      text: xdef_text_115,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/schema/obj-schema.xdef",
      rel_path: "nop/schema/schema/obj-schema.xdef",
      sha256: "9d4fb08133185dc3f6bf5c895b7e886e63a4893f69920c0be334118a4d944b5e",
      text: xdef_text_116,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/schema/schema-node.xdef",
      rel_path: "nop/schema/schema/schema-node.xdef",
      sha256: "2d2048ae613d9f013bffa667790f0b6a2aa644a7a6d242345e3fcec66c3f89e1",
      text: xdef_text_117,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/schema/schema.xdef",
      rel_path: "nop/schema/schema/schema.xdef",
      sha256: "b5fb4006985fa24cfa0f42cc0ecedcda1b70f37aa699a9cc473deb0b8d3e6b2e",
      text: xdef_text_118,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/schema/var-define.xdef",
      rel_path: "nop/schema/schema/var-define.xdef",
      sha256: "3d704f50f05fb3009d7238f4518dfe679873e61fa4a7f2f061da74c027a84a21",
      text: xdef_text_119,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/site.xdef",
      rel_path: "nop/schema/site.xdef",
      sha256: "182a9060761ee8ecdea0d8a49654a61d7f089f17ea1e762c6c6d05671d047d58",
      text: xdef_text_120,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/stream/pattern.xdef",
      rel_path: "nop/schema/stream/pattern.xdef",
      sha256: "67f94b2488e664f11ec633ef3460ca43ffc84dd63348b6e5f07da02e8159f4ba",
      text: xdef_text_121,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/stream/resource-spec.xdef",
      rel_path: "nop/schema/stream/resource-spec.xdef",
      sha256: "9e80626ff8a409481124cc986e103d94b1fb19baca3b8dca8b0062bfb71b8acf",
      text: xdef_text_122,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/stream/stream.xdef",
      rel_path: "nop/schema/stream/stream.xdef",
      sha256: "c089941d5048e1e2eec05f9578a67e97c3d4a2b370dfeaaf2ac930cfa5969fc2",
      text: xdef_text_123,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/table-validator.xdef",
      rel_path: "nop/schema/table-validator.xdef",
      sha256: "fe61e84bf34b87c9fd1a353a762f8018f691d8e19744bee4371c395cda7bca55",
      text: xdef_text_124,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/task/batch.xdef",
      rel_path: "nop/schema/task/batch.xdef",
      sha256: "7566852e323f289b6db6256e251d1b11a09e85017fa982365cc18845ead62cf5",
      text: xdef_text_125,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/task/task.xdef",
      rel_path: "nop/schema/task/task.xdef",
      sha256: "ef38eee25ccd870924e0ba8578b6c99c187ea07db39cbe1f888cd123091929d1",
      text: xdef_text_126,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/validator.xdef",
      rel_path: "nop/schema/validator.xdef",
      sha256: "16b491f0089254956bf464d3565fed866446126a0bbf20191db7100b03da951c",
      text: xdef_text_127,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/wf/assignment.xdef",
      rel_path: "nop/schema/wf/assignment.xdef",
      sha256: "4bba7b4caab4da1cfce5113a8b83bdab4d6a2240dfe0346829cda9f7be413189",
      text: xdef_text_128,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/wf/wf.xdef",
      rel_path: "nop/schema/wf/wf.xdef",
      sha256: "936a7651ce68e9c3889bf5b92e017ae0628b0c86e9220daeb666a8fc31dfc12c",
      text: xdef_text_129,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xdef.xdef",
      rel_path: "nop/schema/xdef.xdef",
      sha256: "37db6cf45ed26aa65c68f8d9cebfd6b4b9beff33d6c33bfdef27ea134c5551f5",
      text: xdef_text_130,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xdsl.xdef",
      rel_path: "nop/schema/xdsl.xdef",
      sha256: "98d33122b000872c44a6c11ab74c2fe35e18ef5be64f8d247165e03741c2ea76",
      text: xdef_text_131,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xjson.xdef",
      rel_path: "nop/schema/xjson.xdef",
      sha256: "8925ab7d06a0691979ab6e34bc9264d27145fb9a890b177ea89d9801ac233bd5",
      text: xdef_text_132,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xlib.xdef",
      rel_path: "nop/schema/xlib.xdef",
      sha256: "5fd42c2f139e87e1ce4bb842ed365d93d4e016e74a1899f13b002ea7c6761f8a",
      text: xdef_text_133,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xmeta-ext.xdef",
      rel_path: "nop/schema/xmeta-ext.xdef",
      sha256: "fe8d35dc62d8ee1e8693ae9a1aba949e941691b14d2e1bb4fd25eed21d106f55",
      text: xdef_text_134,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xmeta.xdef",
      rel_path: "nop/schema/xmeta.xdef",
      sha256: "4581721a6884581872b9d6a8ec222ba8e8f90e805cad895eb0946f15ca3e88b3",
      text: xdef_text_135,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xml.xdef",
      rel_path: "nop/schema/xml.xdef",
      sha256: "89596c37496b80eb6ef4cccfa0e54bba61edd45db1856d29e3ffbcc90f071f8f",
      text: xdef_text_136,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xpl.xdef",
      rel_path: "nop/schema/xpl.xdef",
      sha256: "26aa22493ff8dd90076f9d4e253885b7f58e253f43252ed6c5fc680a52a8c6af",
      text: xdef_text_137,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xt.xdef",
      rel_path: "nop/schema/xt.xdef",
      sha256: "45aee324dd1c4e78850973507be50bd66b8d8885c7ad8a9ffe6af5d857894e46",
      text: xdef_text_138,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xui/action-group.xdef",
      rel_path: "nop/schema/xui/action-group.xdef",
      sha256: "53429bb8e51512e06588e28e5de1f9957c5da81ec84279c0b20be2bf7558f0a4",
      text: xdef_text_139,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xui/action.xdef",
      rel_path: "nop/schema/xui/action.xdef",
      sha256: "0d0ca85ce1a0496b900533455be15a1109c351a34227fefed2df3b937479acd0",
      text: xdef_text_140,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xui/actions.xdef",
      rel_path: "nop/schema/xui/actions.xdef",
      sha256: "ba350e9e4562682450efc814d445fcf1eabceb92fa70d72c9bf9c8801ec62ccd",
      text: xdef_text_141,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xui/api.xdef",
      rel_path: "nop/schema/xui/api.xdef",
      sha256: "59956a730b02f597fb70e53b27f35129e6065167cffbec4437a4b2fdaef1f100",
      text: xdef_text_142,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xui/disp.xdef",
      rel_path: "nop/schema/xui/disp.xdef",
      sha256: "f25fd4b875dd17a6f4e7846068515cb8f8c66cf8f73b1756f54ef7c451c7baf0",
      text: xdef_text_143,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xui/form.xdef",
      rel_path: "nop/schema/xui/form.xdef",
      sha256: "16731efcd51b79d64dfa0cea59ed575b30b0f76440a9419617858e45108bb4ee",
      text: xdef_text_144,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xui/forms.xdef",
      rel_path: "nop/schema/xui/forms.xdef",
      sha256: "79d104b37da2f8c710f9cd33906f1f7da189371f3b7397ae0f456dfbc275ff0e",
      text: xdef_text_145,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xui/grid.xdef",
      rel_path: "nop/schema/xui/grid.xdef",
      sha256: "49bb015bb532b43b29e7688150fe8d20e20b3367c914dff830a421ae5c227f28",
      text: xdef_text_146,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xui/import.xdef",
      rel_path: "nop/schema/xui/import.xdef",
      sha256: "9717c68eb7512323ed943bbf70df1bd85763dd8cdebe93ec040b814ce2f90699",
      text: xdef_text_147,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xui/simple-component.xdef",
      rel_path: "nop/schema/xui/simple-component.xdef",
      sha256: "8c73522dbd88d400aa873dc1bd84b4778f5be737e2dd96beab323840b12a149e",
      text: xdef_text_148,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xui/store.xdef",
      rel_path: "nop/schema/xui/store.xdef",
      sha256: "6793f91a29a1f907e18e8352de830db5842cf1f208ceb25fc1c28dff812008ab",
      text: xdef_text_149,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xui/style-component.xdef",
      rel_path: "nop/schema/xui/style-component.xdef",
      sha256: "b80370f0330d4ae58c2798a313e794b4758be7335514a00390eab4adafbef117",
      text: xdef_text_150,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xui/xuc.xdef",
      rel_path: "nop/schema/xui/xuc.xdef",
      sha256: "f04e805e4564bdf852ad5b4d9e7bfea675ad5086bc8775633688e3676727c7cb",
      text: xdef_text_151,
    },
    {
      path: "nop-kernel/nop-xdefs/src/main/resources/_vfs/nop/schema/xui/xview.xdef",
      rel_path: "nop/schema/xui/xview.xdef",
      sha256: "af94a3e39cebfb39c1a5ac7865f777aba2396cb333a9c6c4b4db7dcceb82cfc0",
      text: xdef_text_152,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/simple/simple.xdef",
      rel_path: "simple/simple.xdef",
      sha256: "c3f8cbdf6a812c24688d24a2966feff964c37d239af4187e8109659814f377da",
      text: xdef_text_153,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/demo-xjson.xdef",
      rel_path: "test/demo-xjson.xdef",
      sha256: "1ab9f4f961fcf9662154854c7ac5d9e2c52c6d21fa0187da43f0d8f02198ee9d",
      text: xdef_text_154,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/loop1.xdef",
      rel_path: "test/loop1.xdef",
      sha256: "5755f62192d9b814d72c00f5cb68468edacef3a8c1b07cc8e4db705e2ed90669",
      text: xdef_text_155,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/loop2.xdef",
      rel_path: "test/loop2.xdef",
      sha256: "c2565dd2e894a597fa559f28c86136af53ac227f7b24325e2ee0e04a527dd059",
      text: xdef_text_156,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/macro/test-macro-gen.xdef",
      rel_path: "test/macro/test-macro-gen.xdef",
      sha256: "2cc6b9aeba4a598eeafa14e232f71e41b54aad64049cb9d53859bdb12a0a90bf",
      text: xdef_text_157,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/merge-missing-ref.xdef",
      rel_path: "test/merge-missing-ref.xdef",
      sha256: "9db9119e9b717a23b5203642e6def4aa2cf5ebd50daadd918c861c58bac00df1",
      text: xdef_text_158,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/merge-multi-ref.xdef",
      rel_path: "test/merge-multi-ref.xdef",
      sha256: "c43883cff64deaf4d0d30c6912260c899a8e0fe176cb17b75d4feed856e176ed",
      text: xdef_text_159,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/merge-ref-target.xdef",
      rel_path: "test/merge-ref-target.xdef",
      sha256: "0258e69a0a74d1f75358599e9ad310fd6635eb455c5bfe3f15f428f2511271c6",
      text: xdef_text_160,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-bean-value-prop.xdef",
      rel_path: "test/test-bean-value-prop.xdef",
      sha256: "5667bfc627697815d02c3d070836fb436c94ce832e4171df18e1f18c0ce4e0fd",
      text: xdef_text_161,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-body-type-map.xdef",
      rel_path: "test/test-body-type-map.xdef",
      sha256: "cd1f4909a2c9d609227f5b850337fc1616330a411d6b02e7e718828ea0ae0939",
      text: xdef_text_162,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-child-list.xdef",
      rel_path: "test/test-child-list.xdef",
      sha256: "15a89a762ff75b07e4fafca8cca3c070e744b2b2761aa69e86785330bbce957f",
      text: xdef_text_163,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-bad-condition.xdef",
      rel_path: "test/test-constraints-bad-condition.xdef",
      sha256: "1a55a0c245691eec8fabfac1e8f5be2e00d1e42ce7df9ec64eff35fda1d61e21",
      text: xdef_text_164,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-bad-id.xdef",
      rel_path: "test/test-constraints-bad-id.xdef",
      sha256: "76ac78670a30717c40329a5a80f4a740bb0f007b7af7cdbb59110dbc960f2d74",
      text: xdef_text_165,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-bad-select.xdef",
      rel_path: "test/test-constraints-bad-select.xdef",
      sha256: "2afd52f5bd5330fb9e9d6d08407fb10fb0f11aa9c54ebf033537031c3a2d8fe4",
      text: xdef_text_166,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-child.xdef",
      rel_path: "test/test-constraints-child.xdef",
      sha256: "a9dc041896b371756ae7c46a484ab4542090f958c2cf794822b2fe502a62e230",
      text: xdef_text_167,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-def-type.xdef",
      rel_path: "test/test-constraints-def-type.xdef",
      sha256: "ece45c915834d477ed56b0b656046694f9698bedeccd8d3615024531d27f54af",
      text: xdef_text_168,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-global-scope.xdef",
      rel_path: "test/test-constraints-global-scope.xdef",
      sha256: "771245f5cfdb4a4744431c1308f194d07bb212d863418d89a82a3a9d80315639",
      text: xdef_text_169,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-parent.xdef",
      rel_path: "test/test-constraints-parent.xdef",
      sha256: "51ef3b805ee5ed85bb9371153d7544f01645b928688142a15ce8b650d8c09656",
      text: xdef_text_170,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-ref.xdef",
      rel_path: "test/test-constraints-ref.xdef",
      sha256: "bce200f3dfe773182166e0c8f70ae47e2859d6709669d13364ed7ae6fdb975e5",
      text: xdef_text_171,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints-siblings.xdef",
      rel_path: "test/test-constraints-siblings.xdef",
      sha256: "eec9c153f40b3ec99a82702f4fa10ceebcb2be0b65d2ca73a0d2b27dc988b022",
      text: xdef_text_172,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-constraints.xdef",
      rel_path: "test/test-constraints.xdef",
      sha256: "e2bab588384472c806dcc373a97ee58bac8cd87063e13a2b701b23e33db9b933",
      text: xdef_text_173,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-default-attr-prop-name.xdef",
      rel_path: "test/test-default-attr-prop-name.xdef",
      sha256: "5ba9a11da6970c0424604d5023ceec1a8eff441d49e070452819c647108c8833",
      text: xdef_text_174,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-filter.xdef",
      rel_path: "test/test-filter.xdef",
      sha256: "cb87662cfac1f9d8a99d28b268ce039d84d20607174d3996d063887aa3ca0478",
      text: xdef_text_175,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-lossless.xdef",
      rel_path: "test/test-lossless.xdef",
      sha256: "a63aca2bab5da4788d4491d909d9c90f47e425a02e551ec2a41e7c42afdf5656",
      text: xdef_text_176,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test-unknown-attr.xdef",
      rel_path: "test/test-unknown-attr.xdef",
      sha256: "65a696633c4c9a228d20669a38d19d4ceeea81d4adc94d78fbf3b8d65a3490d0",
      text: xdef_text_177,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test.xdef",
      rel_path: "test/test.xdef",
      sha256: "53db633a982da9604ed6b38827e4c831b4685ca20be344f1936a585395b7b949",
      text: xdef_text_178,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test2.xdef",
      rel_path: "test/test2.xdef",
      sha256: "670ab426565102b33315cd514ad16740811b61df8a60f90e8699054f1cca4aa3",
      text: xdef_text_179,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test_ext.xdef",
      rel_path: "test/test_ext.xdef",
      sha256: "10185bfd67014a951568d47d8bfe6b4e61f394db5e069e27af8f853b304459da",
      text: xdef_text_180,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test_merge.xdef",
      rel_path: "test/test_merge.xdef",
      sha256: "6043f739c40665390b7092c1b202b799e31bd00bdd7becf34f3564a5fc809ecd",
      text: xdef_text_181,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/wi3-clean.xdef",
      rel_path: "test/wi3-clean.xdef",
      sha256: "2057c47a32de588d0a6111dc9ff7128962082fc5883b11cf532abc9df4449456",
      text: xdef_text_182,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/xmeta-ext.xdef",
      rel_path: "test/xmeta-ext.xdef",
      sha256: "8acbb808589007392c176a890af87c5429db0710e6062465db268b5cebdb3112",
      text: xdef_text_183,
    },
    {
      path: "nop-spring/nop-spring-delta/src/main/resources/_vfs/nop/spring/schema/mapper.xdef",
      rel_path: "nop/spring/schema/mapper.xdef",
      sha256: "9eeb30e7d4854136c5ce362420c270fd1fc1e97da60e4da467d6361e1d37e684",
      text: xdef_text_184,
    },
    {
      path: "nop-task/nop-task-ext/src/test/resources/_vfs/nop/demo/task/task.xdef",
      rel_path: "nop/demo/task/task.xdef",
      sha256: "60249a29ab69c764f697402aad051cda598b26ef08de7fb506e18b04b4001aae",
      text: xdef_text_185,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/main/resources/_vfs/nop/lint/schema/lint-rule.xdef",
      rel_path: "nop/lint/schema/lint-rule.xdef",
      sha256: "e3a93b1a562cf214437b0029bdb6c036f1e4eb4c6be57dc93fca88dd6a50fbde",
      text: xdef_text_186,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/main/resources/_vfs/nop/lint/schema/lint-ruleset.xdef",
      rel_path: "nop/lint/schema/lint-ruleset.xdef",
      sha256: "42247a5e8a049e434381b977d9071250646aa6460e12b96d92dcefbff8f8a002",
      text: xdef_text_187,
    },
  ]
}

///|
/// inventory `xdef` family 全量 item 数（total = src + build）。
pub const EXPECTED_XDEF_COUNT : Int32 = 368

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_XDEF_SRC_COUNT : Int32 = 188

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_XDEF_BUILD_COUNT : Int32 = 180
