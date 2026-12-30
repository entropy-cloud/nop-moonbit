/// inventory `flux` family 全量语料（28 items = src 14 +
/// 构建副本 14（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-xml-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；逐 item 从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_xml_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// MoonBit 测试面无文件系统：live-load 由生成器读取并 verbatim 嵌入
/// （本工具链无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct FluxCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 flux_text_0
let flux_text_0 : String = "# Flux 版本：form api → submitAction；amis actionType: submit / onEvent click page-action → button onClick（component:submit / namespace:method）。\n" +
  "type: page\n" +
  "xui:import: /nop/auth/pages/DemoPage/demo.lib.js\n" +
  "body:\n" +
  "  type: form\n" +
  "  id: demoForm\n" +
  "  submitAction:\n" +
  "    action: ajax\n" +
  "    args:\n" +
  "      url: \"@action:demo.testAction\"\n" +
  "      method: post\n" +
  "      data:\n" +
  "        a: 1\n" +
  "  body:\n" +
  "    - type: button\n" +
  "      label: TestActionInLib\n" +
  "      variant: primary\n" +
  "      onClick:\n" +
  "        action: component:submit\n" +
  "        componentId: demoForm\n" +
  "\n" +
  "    - type: input-text\n" +
  "      name: myVar\n" +
  "      value: 3\n" +
  "\n" +
  "    - type: button\n" +
  "      label: Action Flow\n" +
  "      variant: success\n" +
  "      onClick:\n" +
  "        action: demo:handlePageAction\n" +
  "        args:\n" +
  "          a: \"\u{24}{myVar}\"\n" +
  ""

///|
///文本常量 flux_text_1
let flux_text_1 : String = "# Flux 版本：form initApi → data-source + loadAction；tree 的 source.api → data-source + options 绑定；\n" +
  "# amis button actionType:ajax → onClick ajax；wrapper 容器去除。\n" +
  "type: page\n" +
  "title: \"@i18n:common.authorization\"\n" +
  "body:\n" +
  "  - type: data-source\n" +
  "    name: roleResources\n" +
  "    action: ajax\n" +
  "    args:\n" +
  "      url: \"@query:NopAuthRole__get/resourceIds\"\n" +
  "      method: get\n" +
  "      data:\n" +
  "        id: \"\u{24}{roleId}\"\n" +
  "\n" +
  "  - type: data-source\n" +
  "    name: resourceTree\n" +
  "    action: ajax\n" +
  "    args:\n" +
  "      url: \"@query:NopAuthResource__findList/value:id,label:displayName,children @TreeChildren(max:5)\"\n" +
  "      method: get\n" +
  "      data:\n" +
  "        filter_resourceType: TOPM\n" +
  "        filter_siteId: \"\u{24}{siteId}\"\n" +
  "\n" +
  "  - type: form\n" +
  "    id: assignAuthForm\n" +
  "    loadAction:\n" +
  "      action: setValue\n" +
  "      args: \"\u{24}{roleResources}\"\n" +
  "    body:\n" +
  "      - label: '@i18n:prop.label.NopAuthResource.siteId|站点ID'\n" +
  "        required: true\n" +
  "        type: button-group-select\n" +
  "        multiple: false\n" +
  "        source: '@dict:obj/NopAuthSite'\n" +
  "        value: main\n" +
  "        name: siteId\n" +
  "\n" +
  "      - type: input-tree\n" +
  "        name: resourceIds\n" +
  "        multiple: true\n" +
  "        cascade: true\n" +
  "        label: false\n" +
  "        options: \"\u{24}{resourceTree}\"\n" +
  "\n" +
  "      - type: button\n" +
  "        label: \"@i18n:common.submit\"\n" +
  "        variant: primary\n" +
  "        onClick:\n" +
  "          action: ajax\n" +
  "          args:\n" +
  "            url: \"@mutation:NopAuthRole__updateRoleResources\"\n" +
  "            method: post\n" +
  "            data:\n" +
  "              siteId: \"\u{24}{siteId}\"\n" +
  "              resourceIds: \"\u{24}{resourceIds}\"\n" +
  "              roleId: \"\u{24}{roleId}\"\n" +
  ""

///|
///文本常量 flux_text_2
let flux_text_2 : String = "# Flux 版本的修改密码页面。\n" +
  "# amis form api/messages/resetAfterSubmit → flux submitAction + onSubmitSuccess/onSubmitError；\n" +
  "# amis actionType: submit → button onClick component:submit。\n" +
  "type: page\n" +
  "body:\n" +
  "  type: form\n" +
  "  id: changePassForm\n" +
  "  title: \"@i18n:common.changePassword\"\n" +
  "  submitAction:\n" +
  "    action: ajax\n" +
  "    args:\n" +
  "      url: \"@mutation:NopAuthUser__changeSelfPassword\"\n" +
  "      method: post\n" +
  "      data:\n" +
  "        oldPassword: \"\u{24}{oldPassword}\"\n" +
  "        newPassword: \"\u{24}{newPassword}\"\n" +
  "  onSubmitSuccess:\n" +
  "    action: showToast\n" +
  "    args:\n" +
  "      level: success\n" +
  "      message: \"@i18n:common.executeSucceed\"\n" +
  "  onSubmitError:\n" +
  "    action: showToast\n" +
  "    args:\n" +
  "      level: error\n" +
  "      message: \"@i18n:common.executeFailed\"\n" +
  "  # flux 没有 amis 的字段级 validations 映射，跨字段校验必须写表单级 rules。\n" +
  "  rules:\n" +
  "    - rule: equalsField\n" +
  "      field: newPassword\n" +
  "      target: __password2\n" +
  "      message: \"@i18n:common.passwordNotMatch\"\n" +
  "  body:\n" +
  "    - type: input-password\n" +
  "      name: oldPassword\n" +
  "      required: true\n" +
  "      label: \"@i18n:common.oldPassword\"\n" +
  "\n" +
  "    - type: input-password\n" +
  "      name: newPassword\n" +
  "      required: true\n" +
  "      label: \"@i18n:common.newPassword\"\n" +
  "\n" +
  "    - type: input-password\n" +
  "      name: __password2\n" +
  "      required: true\n" +
  "      label: \"@i18n:common.repeatPassword\"\n" +
  "\n" +
  "    - type: button\n" +
  "      label: \"@i18n:common.submit\"\n" +
  "      variant: primary\n" +
  "      onClick:\n" +
  "        action: component:submit\n" +
  "        componentId: changePassForm\n" +
  ""

///|
///文本常量 flux_text_3
let flux_text_3 : String = "# Flux 版本：web:GenPage 改为 flux-web:GenPage；body/filter 的 x:virtual 覆盖为 delta 机制，与渲染框架无关。\n" +
  "x:gen-extends: |\n" +
  "  <flux-web:GenPage view=\"NopAuthUser.view.xml\" page=\"main\" xpl:lib=\"/nop/web/xlib/flux-web.xlib\" />\n" +
  "\n" +
  "body:\n" +
  "  name: crud-grid\n" +
  "  filter:\n" +
  "    id: crud-filter\n" +
  "    actions:\n" +
  "      - id: submit-button\n" +
  "        icon: fa fa-snapchat\n" +
  "        x:virtual: true\n" +
  "    x:virtual: true\n" +
  "  x:virtual: true\n" +
  ""

///|
///文本常量 flux_text_4
let flux_text_4 : String = "# Flux 版本的校验器测试页。核心为 std:GenValidator（元数据驱动，与渲染框架无关），保留原 x:gen-extends。\n" +
  "type: page\n" +
  "body:\n" +
  "  type: form\n" +
  "  debug: true\n" +
  "  body:\n" +
  "    \"x:gen-extends\": |\n" +
  "      <std:GenValidator metaPath=\"DemoValidator.xmeta\" xpl:lib=\"/nop/web/xlib/std.xlib\" />\n" +
  ""

///|
///文本常量 flux_text_5
let flux_text_5 : String = "# Flux 版本：AMS 的 button-toolbar 渲染器在 Flux 中不存在，改用 flex + button 组合承载。\n" +
  "type: page\n" +
  "body:\n" +
  "  type: flex\n" +
  "  gap: 8\n" +
  "  body:\n" +
  "    - type: button\n" +
  "      label: \"testValidate?valid\"\n" +
  "      onClick:\n" +
  "        action: ajax\n" +
  "        args: { url: \"/r/Demo__testValidate?orderId=1&materialId=2\", method: post }\n" +
  "        messages: { success: \"成功了！欧耶\", failed: \"失败了呢。。\" }\n" +
  "    - type: button\n" +
  "      variant: primary\n" +
  "      label: \"testValidate?invalid\"\n" +
  "      onClick:\n" +
  "        action: ajax\n" +
  "        args: { url: \"/r/Demo__testValidate?orderId=1&materialId=3\", method: post }\n" +
  "    - type: button\n" +
  "      label: \"testValidate2?valid\"\n" +
  "      onClick:\n" +
  "        action: ajax\n" +
  "        args: { url: \"/r/Demo__testValidate2?orderId=1&materialId=2\", method: post }\n" +
  "        messages: { success: \"成功了！欧耶\", failed: \"失败了呢。。\" }\n" +
  "    - type: button\n" +
  "      variant: secondary\n" +
  "      label: \"testValidate?invalid\"\n" +
  "      onClick:\n" +
  "        action: ajax\n" +
  "        args: { url: \"/r/Demo__testValidate2?orderId=1&materialId=3\", method: post }\n" +
  "    - type: button\n" +
  "      variant: success\n" +
  "      label: \"testValidate3?valid\"\n" +
  "      onClick:\n" +
  "        action: ajax\n" +
  "        args: { url: \"/r/Demo__testValidate?orderId=1&materialId=2\", method: post }\n" +
  "        messages: { success: \"成功了！欧耶\", failed: \"失败了呢。。\" }\n" +
  "    - type: button\n" +
  "      variant: warning\n" +
  "      label: \"testValidate3?invalid\"\n" +
  "      onClick:\n" +
  "        action: ajax\n" +
  "        args: { url: \"/r/Demo__testValidate?orderId=1&materialId=3\", method: post }\n" +
  ""

///|
///文本常量 flux_text_6
let flux_text_6 : String = "# Flux 版本的 AI 智能生成弹窗。原 ami​s form api 改为 flux submitAction。\n" +
  "type: dialog\n" +
  "title: AI智能生成\n" +
  "size: md\n" +
  "body:\n" +
  "  type: form\n" +
  "  submitAction:\n" +
  "    action: ajax\n" +
  "    args:\n" +
  "      url: \"@mutation:NopDynModule__generateByAI\"\n" +
  "      method: post\n" +
  "  mode: vertical\n" +
  "  body:\n" +
  "    - type: textarea\n" +
  "      name: response\n" +
  "      label: 文心一言的响应消息\n" +
  ""

///|
///文本常量 flux_text_7
let flux_text_7 : String = "title: flux-title\n" +
  "body:\n" +
  "  type: text\n" +
  "  text: __RENDERED_BY_FLUX__\n" +
  ""

///|
///文本常量 flux_text_8
let flux_text_8 : String = "type: page\n" +
  "title: subA-flux\n" +
  "body:\n" +
  "  type: text\n" +
  "  text: __SUB_A_FLUX__\n" +
  ""

///|
///文本常量 flux_text_9
let flux_text_9 : String = "type: page\n" +
  "title: subB-flux\n" +
  "body:\n" +
  "  type: text\n" +
  "  text: __SUB_B_FLUX__\n" +
  ""

///|
///文本常量 flux_text_10
let flux_text_10 : String = "# Flux 版本：asideResizor → asideResizable；amis 页面级 toolbar → flux page 的 header 槽位\n" +
  "# （flux 无 toolbar region）；actionType download → flux 原生 download 动作；reload → refreshSource；\n" +
  "# service → data-source；tpl → html。\n" +
  "type: page\n" +
  "aside:\n" +
  "  - type: input-tree\n" +
  "    name: tree\n" +
  "    source: /r/ReportDemo__getDemoReports\n" +
  "    rootLabel: 报表示例\n" +
  "    value: ''\n" +
  "    unfold: true\n" +
  "    multiple: false\n" +
  "    draggable: false\n" +
  "    highlight: true\n" +
  "    hideRoot: false\n" +
  "    rootCreatable: false\n" +
  "    rootLevel: 1\n" +
  "    labelField: label\n" +
  "    valueField: value\n" +
  "    childrenField: children\n" +
  "asideResizable: true\n" +
  "asideClassName: w-64\n" +
  "header:\n" +
  "  - type: button\n" +
  "    variant: primary\n" +
  "    label: 下载报表模型\n" +
  "    onClick:\n" +
  "      action: download\n" +
  "      args:\n" +
  "        api:\n" +
  "          url: \"/p/ReportDemo__downloadModel?reportName=\u{24}{tree}\"\n" +
  "          method: get\n" +
  "          responseType: blob\n" +
  "  - type: button\n" +
  "    variant: primary\n" +
  "    label: 导出Excel\n" +
  "    onClick:\n" +
  "      action: download\n" +
  "      args:\n" +
  "        api:\n" +
  "          url: \"/p/ReportDemo__download?reportName=\u{24}{tree}&renderType=xlsx\"\n" +
  "          method: get\n" +
  "          responseType: blob\n" +
  "  - type: button\n" +
  "    variant: primary\n" +
  "    label: 更新显示\n" +
  "    onClick:\n" +
  "      action: refreshSource\n" +
  "      targetId: reportService\n" +
  "body:\n" +
  "  # data-source 自身不渲染，结果以 name 发布给兄弟节点消费；when 只挂在 data-source\n" +
  "  # 上，未选报表时不发请求（见 flux-guide/design-patterns/data-source.md）。\n" +
  "  # 参数显式写在 data 里；不要写 method: get —— 宿主 http.ts 以页面上的 method 覆盖\n" +
  "  # resolver 强制的 POST，GET 不带 body，会把 reportName 丢掉（后端报 field-null-arg）。\n" +
  "  - type: data-source\n" +
  "    name: reportService\n" +
  "    action: ajax\n" +
  "    args:\n" +
  "      url: \"@query:ReportDemo__renderHtml\"\n" +
  "      data:\n" +
  "        reportName: \"\u{24}{tree}\"\n" +
  "    when: \"\u{24}{tree}\"\n" +
  "  # amis 的 tpl:'\u{24}{reportHtml|raw}' 在 flux 对应 html 渲染器（报告站内 HTML 属可信内容）\n" +
  "  - type: html\n" +
  "    content: \"\u{24}{reportService}\"\n" +
  "    sanitize: false\n" +
  ""

///|
///文本常量 flux_text_11
let flux_text_11 : String = "# Flux 版本：amis service → data-source（结果以 data-source name 发布，兄弟节点消费）；\n" +
  "# amis form target 机制 → 按钮 onClick refreshSource；tpl → text。\n" +
  "type: page\n" +
  "body:\n" +
  "  # data-source 自身不渲染，结果以 name 发布给兄弟节点消费；when 只挂在 data-source\n" +
  "  # 上，查询条件未填时不发请求（见 flux-guide/design-patterns/data-source.md）。\n" +
  "  # 表单值默认不发布到页面作用域——表单配 valuesPath: queryForm 后才可被兄弟节点读取\n" +
  "  # （否则 \u{24}{title} 在页面作用域恒为空，点查询无任何请求发出）。\n" +
  "  # 参数显式写在 data 里（后端签名为 renderHtml(@Name(\"reportName\") String,\n" +
  "  # @Optional @Name(\"data\") Map)，故 title 放在 data.data）。\n" +
  "  - type: data-source\n" +
  "    name: reportService\n" +
  "    action: ajax\n" +
  "    args:\n" +
  "      # 不要写 method: get —— 宿主 http.ts 以页面上的 method 覆盖 resolver 强制的\n" +
  "      # POST；GET 不带 body，会丢掉 reportName/data，后端报 field-null-arg。\n" +
  "      url: \"@query:ReportDemo__renderHtml\"\n" +
  "      data:\n" +
  "        reportName: \"\u{24}{queryForm?.reportName}\"\n" +
  "        data:\n" +
  "          title: \"\u{24}{queryForm?.title}\"\n" +
  "    when: \"\u{24}{queryForm?.title}\"\n" +
  "\n" +
  "  - type: form\n" +
  "    id: queryForm\n" +
  "    # 把表单值发布到页面作用域 queryForm，供兄弟 data-source / html 消费\n" +
  "    valuesPath: queryForm\n" +
  "    title: 查询条件\n" +
  "    mode: horizontal\n" +
  "    body:\n" +
  "      - type: hidden\n" +
  "        name: reportName\n" +
  "        value: /ext/report-with-params.xpt.xlsx\n" +
  "      - type: input-text\n" +
  "        name: title\n" +
  "        required: true\n" +
  "        label: 标题\n" +
  "      - type: button\n" +
  "        label: 查询\n" +
  "        variant: primary\n" +
  "        onClick:\n" +
  "          action: refreshSource\n" +
  "          targetId: reportService\n" +
  "\n" +
  "  # amis 的 tpl:'\u{24}{reportHtml|raw}' 在 flux 对应 html 渲染器（报告站内 HTML 属可信内容）\n" +
  "  - type: html\n" +
  "    content: \"\u{24}{reportService}\"\n" +
  "    sanitize: false\n" +
  ""

///|
///文本常量 flux_text_12
let flux_text_12 : String = "{\n" +
  "  \"type\": \"page\",\n" +
  "  \"title\": \"搜索引擎服务测试平台\",\n" +
  "  \"subTitle\": \"基于 Nop Search Engine API\",\n" +
  "  \"body\": [\n" +
  "    {\n" +
  "      \"type\": \"tabs\",\n" +
  "      \"items\": [\n" +
  "        {\n" +
  "          \"title\": \"目录索引\",\n" +
  "          \"icon\": \"fa fa-folder-open\",\n" +
  "          \"body\": {\n" +
  "            \"type\": \"form\",\n" +
  "            \"id\": \"indexDirForm\",\n" +
  "            \"title\": \"从目录建立索引\",\n" +
  "            \"submitAction\": {\n" +
  "              \"action\": \"ajax\",\n" +
  "              \"args\": { \"url\": \"/r/SearchEngine__indexDir\", \"method\": \"post\" }\n" +
  "            },\n" +
  "            \"onSubmitSuccess\": {\n" +
  "              \"action\": \"setValue\",\n" +
  "              \"args\": { \"apiData\": \"\u{24}{result}\" }\n" +
  "            },\n" +
  "            \"body\": [\n" +
  "              {\n" +
  "                \"type\": \"flex\",\n" +
  "                \"body\": [\n" +
  "                  {\n" +
  "                    \"type\": \"input-text\",\n" +
  "                    \"name\": \"topic\",\n" +
  "                    \"label\": \"索引Topic\",\n" +
  "                    \"placeholder\": \"例如：my_documents\",\n" +
  "                    \"required\": true,\n" +
  "                    \"value\": \"test_topic\",\n" +
  "                    \"description\": \"将文件索引到指定Topic下\"\n" +
  "                  },\n" +
  "                  {\n" +
  "                    \"type\": \"input-text\",\n" +
  "                    \"name\": \"path\",\n" +
  "                    \"label\": \"目录路径\",\n" +
  "                    \"placeholder\": \"/path/to/your/documents\",\n" +
  "                    \"required\": true,\n" +
  "                    \"description\": \"服务器上的绝对路径\"\n" +
  "                  }\n" +
  "                ]\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"input-text\",\n" +
  "                \"name\": \"pattern\",\n" +
  "                \"label\": \"文件过滤模式\",\n" +
  "                \"placeholder\": \"例如：.*\\\\.md\u{24} 或 /path/to/specific/file\\\\.java\u{24}\",\n" +
  "                \"description\": \"匹配完整路径的正则表达式模式\"\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"button\",\n" +
  "                \"label\": \"建立索引\",\n" +
  "                \"variant\": \"primary\",\n" +
  "                \"onClick\": { \"action\": \"component:submit\", \"componentId\": \"indexDirForm\" }\n" +
  "              }\n" +
  "            ]\n" +
  "          }\n" +
  "        },\n" +
  "        {\n" +
  "          \"title\": \"高级搜索\",\n" +
  "          \"icon\": \"fa fa-search-plus\",\n" +
  "          \"body\": {\n" +
  "            \"type\": \"form\",\n" +
  "            \"id\": \"searchForm\",\n" +
  "            \"title\": \"高级搜索\",\n" +
  "            \"submitAction\": {\n" +
  "              \"action\": \"ajax\",\n" +
  "              \"args\": { \"url\": \"/r/SearchEngine__search\", \"method\": \"post\" }\n" +
  "            },\n" +
  "            \"onSubmitSuccess\": {\n" +
  "              \"action\": \"setValue\",\n" +
  "              \"args\": { \"apiData\": \"\u{24}{result}\" }\n" +
  "            },\n" +
  "            \"body\": [\n" +
  "              {\n" +
  "                \"type\": \"grid\",\n" +
  "                \"columns\": [\n" +
  "                  {\n" +
  "                    \"body\": [\n" +
  "                      {\n" +
  "                        \"type\": \"input-text\",\n" +
  "                        \"name\": \"request.topic\",\n" +
  "                        \"label\": \"索引Topic\",\n" +
  "                        \"required\": true,\n" +
  "                        \"value\": \"test_topic\"\n" +
  "                      }\n" +
  "                    ]\n" +
  "                  },\n" +
  "                  {\n" +
  "                    \"body\": [\n" +
  "                      {\n" +
  "                        \"type\": \"input-text\",\n" +
  "                        \"name\": \"request.query\",\n" +
  "                        \"label\": \"查询关键词\",\n" +
  "                        \"required\": true\n" +
  "                      }\n" +
  "                    ]\n" +
  "                  }\n" +
  "                ]\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"input-tag\",\n" +
  "                \"name\": \"request.tags\",\n" +
  "                \"label\": \"标签列表\",\n" +
  "                \"placeholder\": \"添加标签，如：技术,Java\"\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"switch\",\n" +
  "                \"name\": \"request.matchAllTags\",\n" +
  "                \"label\": \"匹配模式\",\n" +
  "                \"onText\": \"满足所有标签 (AND)\",\n" +
  "                \"offText\": \"满足任一标签 (OR)\",\n" +
  "                \"value\": false\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"input-number\",\n" +
  "                \"name\": \"request.limit\",\n" +
  "                \"label\": \"返回结果数量\",\n" +
  "                \"value\": 10,\n" +
  "                \"min\": 1,\n" +
  "                \"max\": 100\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"input-number\",\n" +
  "                \"name\": \"request.similarityThreshold\",\n" +
  "                \"label\": \"相似度阈值\",\n" +
  "                \"value\": 0,\n" +
  "                \"min\": 0,\n" +
  "                \"max\": 1,\n" +
  "                \"step\": 0.05,\n" +
  "                \"precision\": 2\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"json-editor\",\n" +
  "                \"name\": \"request.filter\",\n" +
  "                \"label\": \"高级过滤器 (TreeBean)\",\n" +
  "                \"language\": \"json\",\n" +
  "                \"options\": { \"modes\": [\"tree\", \"code\"], \"mode\": \"tree\" },\n" +
  "                \"value\": \"\"\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"button\",\n" +
  "                \"label\": \"执行搜索\",\n" +
  "                \"variant\": \"primary\",\n" +
  "                \"onClick\": { \"action\": \"component:submit\", \"componentId\": \"searchForm\" }\n" +
  "              }\n" +
  "            ]\n" +
  "          }\n" +
  "        },\n" +
  "        {\n" +
  "          \"title\": \"获取文档\",\n" +
  "          \"icon\": \"fa fa-file-download\",\n" +
  "          \"body\": {\n" +
  "            \"type\": \"form\",\n" +
  "            \"id\": \"getDocForm\",\n" +
  "            \"title\": \"获取文档\",\n" +
  "            \"submitAction\": {\n" +
  "              \"action\": \"ajax\",\n" +
  "              \"args\": { \"url\": \"/r/SearchEngine__getDoc\", \"method\": \"get\" }\n" +
  "            },\n" +
  "            \"onSubmitSuccess\": {\n" +
  "              \"action\": \"setValue\",\n" +
  "              \"args\": { \"apiData\": \"\u{24}{result}\" }\n" +
  "            },\n" +
  "            \"body\": [\n" +
  "              {\n" +
  "                \"type\": \"input-text\",\n" +
  "                \"name\": \"topic\",\n" +
  "                \"label\": \"索引Topic\",\n" +
  "                \"required\": true,\n" +
  "                \"value\": \"test_topic\"\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"input-text\",\n" +
  "                \"name\": \"docId\",\n" +
  "                \"label\": \"文档ID\",\n" +
  "                \"required\": true\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"button\",\n" +
  "                \"label\": \"获取文档\",\n" +
  "                \"variant\": \"primary\",\n" +
  "                \"onClick\": { \"action\": \"component:submit\", \"componentId\": \"getDocForm\" }\n" +
  "              }\n" +
  "            ]\n" +
  "          }\n" +
  "        },\n" +
  "        {\n" +
  "          \"title\": \"添加文档\",\n" +
  "          \"icon\": \"fa fa-file-upload\",\n" +
  "          \"body\": {\n" +
  "            \"type\": \"form\",\n" +
  "            \"id\": \"addDocForm\",\n" +
  "            \"title\": \"添加文档\",\n" +
  "            \"submitAction\": {\n" +
  "              \"action\": \"ajax\",\n" +
  "              \"args\": { \"url\": \"/r/SearchEngine__addDoc\", \"method\": \"post\" }\n" +
  "            },\n" +
  "            \"onSubmitSuccess\": {\n" +
  "              \"action\": \"setValue\",\n" +
  "              \"args\": { \"apiData\": \"\u{24}{result}\" }\n" +
  "            },\n" +
  "            \"body\": [\n" +
  "              {\n" +
  "                \"type\": \"input-text\",\n" +
  "                \"name\": \"topic\",\n" +
  "                \"label\": \"索引Topic\",\n" +
  "                \"required\": true,\n" +
  "                \"value\": \"test_topic\"\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"json-editor\",\n" +
  "                \"name\": \"doc\",\n" +
  "                \"label\": \"文档内容\",\n" +
  "                \"language\": \"json\",\n" +
  "                \"options\": { \"modes\": [\"tree\", \"code\"], \"mode\": \"tree\" },\n" +
  "                \"value\": {\n" +
  "                  \"id\": \"test_doc_001\",\n" +
  "                  \"title\": \"测试文档\",\n" +
  "                  \"content\": \"文档内容...\",\n" +
  "                  \"tagSet\": [\"测试\"],\n" +
  "                  \"publishTime\": 1710000000000\n" +
  "                },\n" +
  "                \"required\": true,\n" +
  "                \"size\": \"lg\"\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"button\",\n" +
  "                \"label\": \"添加文档\",\n" +
  "                \"variant\": \"primary\",\n" +
  "                \"onClick\": { \"action\": \"component:submit\", \"componentId\": \"addDocForm\" }\n" +
  "              }\n" +
  "            ]\n" +
  "          }\n" +
  "        },\n" +
  "        {\n" +
  "          \"title\": \"删除文档\",\n" +
  "          \"icon\": \"fa fa-trash-alt\",\n" +
  "          \"body\": {\n" +
  "            \"type\": \"form\",\n" +
  "            \"id\": \"removeDocsForm\",\n" +
  "            \"title\": \"删除文档\",\n" +
  "            \"submitAction\": {\n" +
  "              \"action\": \"ajax\",\n" +
  "              \"args\": { \"url\": \"/r/SearchEngine__removeDocs\", \"method\": \"post\" },\n" +
  "              \"confirmText\": \"确定删除这些文档吗？\"\n" +
  "            },\n" +
  "            \"onSubmitSuccess\": {\n" +
  "              \"action\": \"setValue\",\n" +
  "              \"args\": { \"apiData\": \"\u{24}{result}\" }\n" +
  "            },\n" +
  "            \"body\": [\n" +
  "              {\n" +
  "                \"type\": \"alert\",\n" +
  "                \"level\": \"warning\",\n" +
  "                \"body\": \"警告：删除操作不可逆！\",\n" +
  "                \"showCloseButton\": true\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"input-text\",\n" +
  "                \"name\": \"topic\",\n" +
  "                \"label\": \"索引Topic\",\n" +
  "                \"required\": true,\n" +
  "                \"value\": \"test_topic\"\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"textarea\",\n" +
  "                \"name\": \"docIds\",\n" +
  "                \"label\": \"文档ID列表\",\n" +
  "                \"required\": true,\n" +
  "                \"placeholder\": \"每行一个ID\",\n" +
  "                \"rows\": 3\n" +
  "              },\n" +
  "              {\n" +
  "                \"type\": \"button\",\n" +
  "                \"label\": \"删除文档\",\n" +
  "                \"variant\": \"danger\",\n" +
  "                \"onClick\": { \"action\": \"component:submit\", \"componentId\": \"removeDocsForm\" }\n" +
  "              }\n" +
  "            ],\n" +
  "            \"data\": {\n" +
  "              \"docIdsArray\": \"\u{24}{docIds.split('\\\\n')}\"\n" +
  "            }\n" +
  "          }\n" +
  "        }\n" +
  "      ]\n" +
  "    },\n" +
  "    { \"type\": \"separator\" },\n" +
  "    {\n" +
  "      \"type\": \"text\",\n" +
  "      \"id\": \"api-result-panel\",\n" +
  "      \"name\": \"api-result-panel\",\n" +
  "      \"title\": \"API响应结果\",\n" +
  "      \"text\": \"\u{24}{JSON.stringify(apiData, null, 4)}\"\n" +
  "    }\n" +
  "  ]\n" +
  "}\n" +
  ""

///|
///文本常量 flux_text_13
let flux_text_13 : String = "# Flux 版本的工作流设计器页。\n" +
  "#\n" +
  "# 设计契约 ai-dev/design/nop-wf/workflow-designer-integration.md §3.5：\n" +
  "# - 页面只装配 dynamic-renderer + spinner fallback，所有领域 schema 由服务端返回\n" +
  "#   （designer-page schema：type/config/document/toolbar），保证\"页面可变、契约稳定\"。\n" +
  "# - loadAction 经 ajax 调用 WorkflowDesignerService__loadDesignerPage，wfDefId 由\n" +
  "#   NopWfDefinition.view.xml 的 design 行操作 drawer 传入（drawer.data）。\n" +
  "# - 保存按钮、撤销/重做/网格开关等工具栏装配在服务端返回的 page 级 toolbar region\n" +
  "#   （非 DesignerConfig.toolbar —— 内置工具栏仅支持单命名 action，无 then 链）。\n" +
  "type: page\n" +
  "title: \"@i18n:common.flowDesigner\"\n" +
  "bodyClassName: flex overflow-auto\n" +
  "body:\n" +
  "  - type: dynamic-renderer\n" +
  "    name: wf-designer-renderer\n" +
  "    loadAction:\n" +
  "      action: ajax\n" +
  "      args:\n" +
  "        url: \"/r/WorkflowDesignerService__loadDesignerPage\"\n" +
  "        method: GET\n" +
  "        data:\n" +
  "          wfDefId: \"\u{24}{wfDefId}\"\n" +
  "    body:\n" +
  "      - type: spinner\n" +
  "        message: \"@i18n:common.loading | 加载中\"\n" +
  ""

///|
/// `flux` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn flux_corpus_items() -> Array[FluxCorpusItem] {
  [
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/DemoPage/demo.flux.yaml",
      rel_path: "nop/auth/pages/DemoPage/demo.flux.yaml",
      sha256: "fa26ca50cecfb063c90e7fdeb881ea8613ecb862d5999fdfccb12a265ca89e92",
      text: flux_text_0,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthRole/assign-auth.flux.yaml",
      rel_path: "nop/auth/pages/NopAuthRole/assign-auth.flux.yaml",
      sha256: "ed6d3210129630cdfb1f0419421b9067b393d62f52c7fe2851bc39c74f82aa78",
      text: flux_text_1,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthUser/change-self-pass.flux.yaml",
      rel_path: "nop/auth/pages/NopAuthUser/change-self-pass.flux.yaml",
      sha256: "62b3814ef44167e2b4301dec4d9749a0752e965c43a4cf20c11b7a34beaf2c96",
      text: flux_text_2,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthUser/demo.flux.yaml",
      rel_path: "nop/auth/pages/NopAuthUser/demo.flux.yaml",
      sha256: "351eb171b97d36e846da7604856cc2c23a1e54ca8a831a44998fe49603d38e90",
      text: flux_text_3,
    },
    {
      path: "nop-demo/nop-quarkus-demo/src/main/resources/_vfs/nop/demo/pages/Demo/edit-validator.flux.yaml",
      rel_path: "nop/demo/pages/Demo/edit-validator.flux.yaml",
      sha256: "b62a5b900315e352c614a94982ecd4b45c110bd17bcc0cc174ce753f8a17e0ae",
      text: flux_text_4,
    },
    {
      path: "nop-demo/nop-quarkus-demo/src/main/resources/_vfs/nop/demo/pages/Demo/test-validator.flux.yaml",
      rel_path: "nop/demo/pages/Demo/test-validator.flux.yaml",
      sha256: "83d998a5bb6175e71015f9a7a62ff4f9a1e9eeb24d7c0a197a0883ed4ea41aca",
      text: flux_text_5,
    },
    {
      path: "nop-dyn/nop-dyn-web/src/main/resources/_vfs/nop/dyn/pages/NopDynModule/ai-gen.flux.yaml",
      rel_path: "nop/dyn/pages/NopDynModule/ai-gen.flux.yaml",
      sha256: "2c92690cebc54edea450150c5374d3aac868e3a676dafb54945b10a7e587ec9f",
      text: flux_text_6,
    },
    {
      path: "nop-frontend-support/nop-web/src/test/resources/_vfs/nop/test/pages/test-flux-fallback/main.flux.yaml",
      rel_path: "nop/test/pages/test-flux-fallback/main.flux.yaml",
      sha256: "3928bdd4c9800718c43f7a4883b253f1bff1f0f8ce94491dadf9a863df4c107d",
      text: flux_text_7,
    },
    {
      path: "nop-frontend-support/nop-web/src/test/resources/_vfs/nop/test/pages/test-flux-subpage/subA.flux.yaml",
      rel_path: "nop/test/pages/test-flux-subpage/subA.flux.yaml",
      sha256: "5709d016cc8caf7869143cf30d02d591edbe30f728fd75a1677bc38428ea6e1e",
      text: flux_text_8,
    },
    {
      path: "nop-frontend-support/nop-web/src/test/resources/_vfs/nop/test/pages/test-flux-subpage/subB.flux.yaml",
      rel_path: "nop/test/pages/test-flux-subpage/subB.flux.yaml",
      sha256: "206bf7ce8bf0051f5f41a5aa03aa85606597c661e6e174d7b30b8daa92caf4b1",
      text: flux_text_9,
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/pages/demo.flux.yaml",
      rel_path: "nop/report/demo/pages/demo.flux.yaml",
      sha256: "4d1abb8e9cdfdb864a4025eda35949cc62f1e7e7db377bc07f46014565494908",
      text: flux_text_10,
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/pages/report-with-params.flux.yaml",
      rel_path: "nop/report/demo/pages/report-with-params.flux.yaml",
      sha256: "5770946cbebf6ff98e0aad6ce962ecb0121a99a4081bf4fcd8417258618bf38a",
      text: flux_text_11,
    },
    {
      path: "nop-search/nop-search-core/src/main/resources/_vfs/nop/search/pages/SearchEngine/api-demo.flux.yaml",
      rel_path: "nop/search/pages/SearchEngine/api-demo.flux.yaml",
      sha256: "78e8e6a915b7f0fc2595a7073c8087bf5be7c4588db3cedc397963202053c291",
      text: flux_text_12,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/designer/designer.flux.yaml",
      rel_path: "nop/wf/designer/designer.flux.yaml",
      sha256: "cb3db466741bdeff0a350763cf08d0dac12e70d417329d371c7ccdf2d6677ce9",
      text: flux_text_13,
    },
  ]
}

///|
/// inventory `flux` family 全量 item 数（total = src + build）。
pub const EXPECTED_FLUX_COUNT : Int32 = 28

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_FLUX_SRC_COUNT : Int32 = 14

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_FLUX_BUILD_COUNT : Int32 = 14
