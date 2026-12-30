/// inventory `xpl` family 全量语料（190 items = src 95 +
/// 构建副本 95（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-xml-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；逐 item 从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_xml_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// MoonBit 测试面无文件系统：live-load 由生成器读取并 verbatim 嵌入
/// （本工具链无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct XplCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 xpl_text_0
let xpl_text_0 : String = "<c:unit xmlns:c=\"c\">\n" +
  "    <c:script>\n" +
  "        import io.nop.web.page.grapn_designer.GraphDesignerCodeGenerator;\n" +
  "        const generator = new GraphDesignerCodeGenerator(codeGenModel, \"/nop/wf/xlib/ofd-gen.xlib\");\n" +
  "    </c:script>\n" +
  "    <c:out escape=\"none\" value=\"\u{24}{generator.generateCss(designerId)}\"/>\n" +
  "</c:unit>"

///|
///文本常量 xpl_text_1
let xpl_text_1 : String = "<c:unit xmlns:c=\"c\" xmlns:xpl=\"xpl\">\n" +
  "\n" +
  "</c:unit>"

///|
///文本常量 xpl_text_2
let xpl_text_2 : String = "<c:unit xmlns:c=\"c\" xmlns:xpl=\"xpl\">\n" +
  "    <c:import class=\"io.nop.xui.vue.VueTemplateHelper\" />\n" +
  "import { createElement as h} from 'react'\n" +
  "import { NodeContext, registerFlowModel } from '@nop-chaos/nop-sdk'\n" +
  "\n" +
  "    <c:for var=\"nodeModel\" items=\"\u{24}{codeGenModel.nodes}\"><![CDATA[\n" +
  "function NodeComponent_\u{24}{nodeModel.name.\u{24}camelCase('-',false)}(){\n" +
  "    const node = useContext(NodeContext);\n" +
  "    return \u{24}{VueTemplateHelper.vueTemplateToReact(nodeModel.template)};\n" +
  "}\n" +
  "    ]]></c:for>\n" +
  "\n" +
  "    const registerNodes = [\n" +
  "    <c:for var=\"nodeModel\" items=\"\u{24}{codeGenModel.nodes}\">\n" +
  "        {\n" +
  "          type: \"\u{24}{nodeModel.base || 'common'}\",\n" +
  "          name: \"\u{24}{nodeModel.name}\",\n" +
  "          label: \"\u{24}{nodeModel.label}\",\n" +
  "          displayComponent: NodeComponent_\u{24}{nodeModel.name.\u{24}camelCase('-',false)},\n" +
  "          <c:if test=\"\u{24}{nodeModel.start}\">isStart: true,</c:if>\n" +
  "          <c:if test=\"\u{24}{nodeModel.end}\">isEnd: true,</c:if>\n" +
  "          <c:if test=\"\u{24}{nodeModel['ext:conditionNodeType']}\">conditionNodeType: \"\u{24}{nodeModel['ext:conditionNodeType']}\"</c:if>\n" +
  "        },\n" +
  "    </c:for>\n" +
  "    ]\n" +
  "\n" +
  "    registerFlowModel(\"\u{24}{codeGenModel.editorType}\", registerNodes);\n" +
  "</c:unit>"

///|
///文本常量 xpl_text_3
let xpl_text_3 : String = "<c:unit xmlns:c=\"c\" xmlns:xpl=\"xpl\">\n" +
  "\n" +
  "</c:unit>"

///|
///文本常量 xpl_text_4
let xpl_text_4 : String = "<c:unit xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\" xmlns:j=\"j\">\n" +
  "    <c:script>\n" +
  "        // body 级 crud 容器复用 grid_crud.xpl 的无 page 外壳片段；grid_crud.xpl 内部以 pageModel 引用容器模型\n" +
  "        const pageModel = containerModel;\n" +
  "    </c:script>\n" +
  "    <c:include src=\"grid_crud.xpl\"/>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_5
let xpl_text_5 : String = "<c:unit xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\" xmlns:j=\"j\">\n" +
  "    <c:script><![CDATA[\n" +
  "        // xview group → Flux GridSchema 字段映射（设计 §3.4）：\n" +
  "        // columns/gap 透传；autoFlow 枚举映射（row-dense/column-dense → row dense/column dense）；\n" +
  "        // alignItems/justifyItems 过滤 normal/baseline（Flux 枚举仅 start/end/center/stretch）；\n" +
  "        // responsiveColumns（xview string vs Flux {sm,md,lg}）暂不输出\n" +
  "        const gridAttrs = {};\n" +
  "        if (containerModel.columns != null) gridAttrs.columns = containerModel.columns;\n" +
  "        if (containerModel.gap != null) gridAttrs.gap = containerModel.gap;\n" +
  "        if (containerModel.autoFlow != null) {\n" +
  "            const af = containerModel.autoFlow;\n" +
  "            gridAttrs.autoFlow = af == 'row-dense' ? 'row dense' : (af == 'column-dense' ? 'column dense' : af);\n" +
  "        }\n" +
  "        if (containerModel.alignItems != null && containerModel.alignItems != 'normal' && containerModel.alignItems != 'baseline')\n" +
  "            gridAttrs.alignItems = containerModel.alignItems;\n" +
  "        if (containerModel.justifyItems != null && containerModel.justifyItems != 'normal' && containerModel.justifyItems != 'baseline')\n" +
  "            gridAttrs.justifyItems = containerModel.justifyItems;\n" +
  "    ]]></c:script>\n" +
  "\n" +
  "    <grid xpl:attrs=\"gridAttrs\">\n" +
  "        <items j:list=\"true\">\n" +
  "            <c:for var=\"childModel\" items=\"\u{24}{containerModel.body}\">\n" +
  "                <c:script><![CDATA[\n" +
  "                    // colSpan/rowSpan 仅继承 UiPageModel 的容器（crud/tabs）支持；\n" +
  "                    // simple/wizard/group 容器可入 body 但无 span 字段——prop_allow 判存在后访问，避免 unknown-prop\n" +
  "                    let colSpan = null;\n" +
  "                    if (childModel.prop_allow('colSpan')) colSpan = childModel.colSpan;\n" +
  "                    let rowSpan = null;\n" +
  "                    if (childModel.prop_allow('rowSpan')) rowSpan = childModel.rowSpan;\n" +
  "                ]]></c:script>\n" +
  "                <_ key=\"\u{24}{childModel.name}\">\n" +
  "                    <colSpan xpl:if=\"colSpan != null\">\u{24}{colSpan}</colSpan>\n" +
  "                    <rowSpan xpl:if=\"rowSpan != null\">\u{24}{rowSpan}</rowSpan>\n" +
  "                    <body j:list=\"true\">\n" +
  "                        <thisLib:GenContainerModel containerModel=\"\u{24}{childModel}\"/>\n" +
  "                    </body>\n" +
  "                </_>\n" +
  "            </c:for>\n" +
  "        </items>\n" +
  "    </grid>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_6
let xpl_text_6 : String = "<c:unit xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\" xmlns:j=\"j\">\n" +
  "    <c:script><![CDATA[\n" +
  "        import io.nop.xui.utils.XuiHelper;\n" +
  "\n" +
  "        const formModel = viewModel.forms.getByKey(containerModel.form);\n" +
  "        \u{24}.notNull(formModel,\"form=\"+containerModel.form+\",view=\"+viewModel.resourcePath());\n" +
  "\n" +
  "        const formSelection = XuiHelper.getFormSelection(formModel,objMeta);\n" +
  "        const formProps =  XuiHelper.getFormProps(formModel,objMeta);\n" +
  "\n" +
  "        let formData = {}\n" +
  "        formProps.forEach(name=>{\n" +
  "            formData[name] = '\u{24}' + '{' + name + '}';\n" +
  "        })\n" +
  "\n" +
  "        const api = containerModel.api || formModel.api;\n" +
  "        const genScope = {formSelection,formProps,formData}\n" +
  "\n" +
  "        // 与 page_simple.xpl 相同的 submit/load 语义：api → submitAction，initApi → loadAction\n" +
  "        let submitAction = null;\n" +
  "        if(api != null){\n" +
  "            const _n = xpl('thisLib:NormalizeApi', api, genScope);\n" +
  "            if(_n != null){\n" +
  "                submitAction = { action:'ajax', args: _.filterNull({url:_n.url, method: api.method || 'post', data: _n.data, includeScope: _n.includeScope, selection: _n.selection}) };\n" +
  "            }\n" +
  "        }\n" +
  "\n" +
  "        let loadAction = null;\n" +
  "        const initApi = containerModel.initApi || formModel.initApi;\n" +
  "        if(initApi != null){\n" +
  "            const _n = xpl('thisLib:NormalizeApi', initApi, genScope);\n" +
  "            if(_n != null){\n" +
  "                const rawUrl = initApi.url;\n" +
  "                loadAction = { action:'ajax', args: _.filterNull({url: rawUrl, method: initApi.method || 'post', data: _n.data, includeScope: _n.includeScope, selection: _n.selection}) };\n" +
  "            }\n" +
  "        }\n" +
  "    ]]></c:script>\n" +
  "\n" +
  "    <!-- 新增/修改表单缺省 label 上置（vertical）：业务系统 label 常很长，左对齐困难。\n" +
  "         查询表单仍为水平（见 grid_crud.xpl 与 FluxFormDefaultAttrs）。view.xml 可用 layoutMode 覆盖。 -->\n" +
  "    <form name=\"\u{24}{formModel.id}\" id=\"\u{24}{formModel.id}\" mode=\"\u{24}{formModel.layoutMode || (formModel.editMode === 'query' ? 'horizontal' : 'vertical')}\"\n" +
  "          panelClassName=\"\u{24}{containerModel.panelClassName || formModel.panelClassName}\"\n" +
  "          redirect=\"\u{24}{containerModel.redirect || formModel.redirect}\"\n" +
  "          resetAfterSubmit=\"\u{24}{containerModel.resetAfterSubmit ?? formModel.resetAfterSubmit}\"\n" +
  "          reload=\"\u{24}{containerModel.reload || formModel.reload}\"\n" +
  "          submitScope=\"surface\"\n" +
  "          xpl:attrs=\"xpl('thisLib:FluxFormDefaultAttrs',formModel)\">\n" +
  "        <data xpl:attrs=\"formModel.data\" xpl:if=\"formModel.data\"/>\n" +
  "        <loadAction xpl:if=\"loadAction\" xpl:attrs=\"loadAction\"/>\n" +
  "        <api xpl:attrs=\"xpl('thisLib:NormalizeApi',api,genScope)\" xpl:if=\"api\"/>\n" +
  "        <submitAction xpl:attrs=\"submitAction\" xpl:if=\"submitAction\"/>\n" +
  "        <messages xpl:attrs=\"{...containerModel.messages,...formModel.messages}\" />\n" +
  "        <asyncApi xpl:attrs=\"xpl('thisLib:NormalizeApi',formModel.asyncApi,genScope)\" xpl:if=\"formModel.asyncApi\"/>\n" +
  "        <initAsyncApi xpl:attrs=\"xpl('thisLib:NormalizeApi',formModel.initAsyncApi,genScope)\" xpl:if=\"formModel.initAsyncApi\"/>\n" +
  "        <thisLib:GenFormBody formModel=\"\u{24}{formModel}\" objMeta=\"\u{24}{objMeta}\"/>\n" +
  "    </form>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_7
let xpl_text_7 : String = "<c:unit xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\" xmlns:j=\"j\">\n" +
  "    <tabs xpl:attrs=\"xpl('thisLib:FluxTabsDefaultAttrs',containerModel)\">\n" +
  "        <items j:list=\"true\">\n" +
  "            <c:for var=\"tabModel\" items=\"\u{24}{containerModel.tabs}\">\n" +
  "                <_ xpl:attrs=\"xpl('thisLib:FluxTabDefaultAttrs',tabModel)\">\n" +
  "                    <c:choose>\n" +
  "                        <when test=\"\u{24}{tabModel.page}\">\n" +
  "                            <body j:list=\"true\">\n" +
  "                                <_ xpl:attrs=\"xpl('thisLib:LoadPage',tabModel.page)\"/>\n" +
  "                            </body>\n" +
  "                        </when>\n" +
  "                        <when test=\"\u{24}{tabModel.body?.size() > 0}\">\n" +
  "                            <body j:list=\"true\">\n" +
  "                                <c:for var=\"bodyModel\" items=\"\u{24}{tabModel.body}\">\n" +
  "                                    <thisLib:GenContainerModel containerModel=\"\u{24}{bodyModel}\"/>\n" +
  "                                </c:for>\n" +
  "                            </body>\n" +
  "                        </when>\n" +
  "                        <otherwise>\n" +
  "                            <body j:list=\"true\">\n" +
  "                                <_ xpl:attrs=\"xpl('thisLib:LoadPage',tabModel.name)\"/>\n" +
  "                            </body>\n" +
  "                        </otherwise>\n" +
  "                    </c:choose>\n" +
  "                </_>\n" +
  "            </c:for>\n" +
  "        </items>\n" +
  "    </tabs>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_8
let xpl_text_8 : String = "<c:unit xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\" xmlns:j=\"j\">\n" +
  "    <c:script><![CDATA[\n" +
  "        // xview wizard 属性 → Flux WizardSchema 字段映射（设计 §3.3）：\n" +
  "        // mode/action*Label 透传；startStep（1-based 模板串 vs Flux 0-based 实现）暂不映射；\n" +
  "        // className/actionClassName/initFetch/initFetchOn/initApi/reload/redirect/target 丢弃\n" +
  "        const wizardAttrs = _.pickNotNull(containerModel,\n" +
  "            [\"mode\",\"actionPrevLabel\",\"actionNextLabel\",\"actionNextSaveLabel\",\"actionFinishLabel\"]);\n" +
  "    ]]></c:script>\n" +
  "\n" +
  "    <wizard xpl:attrs=\"wizardAttrs\">\n" +
  "        <steps j:list=\"true\">\n" +
  "            <c:for var=\"stepModel\" items=\"\u{24}{containerModel.steps}\">\n" +
  "                <_ key=\"\u{24}{stepModel.name}\" title=\"\u{24}{stepModel.title}\">\n" +
  "                    <c:choose>\n" +
  "                        <when test=\"\u{24}{stepModel.page}\">\n" +
  "                            <body j:list=\"true\">\n" +
  "                                <_ xpl:attrs=\"xpl('thisLib:LoadPage',stepModel.page)\"/>\n" +
  "                            </body>\n" +
  "                        </when>\n" +
  "                        <when test=\"\u{24}{stepModel.body?.size() > 0}\">\n" +
  "                            <body j:list=\"true\">\n" +
  "                                <c:for var=\"stepBodyModel\" items=\"\u{24}{stepModel.body}\">\n" +
  "                                    <thisLib:GenContainerModel containerModel=\"\u{24}{stepBodyModel}\"/>\n" +
  "                                </c:for>\n" +
  "                            </body>\n" +
  "                        </when>\n" +
  "                        <otherwise>\n" +
  "                            <body j:list=\"true\">\n" +
  "                                <_ xpl:attrs=\"xpl('thisLib:LoadPage',stepModel.name)\"/>\n" +
  "                            </body>\n" +
  "                        </otherwise>\n" +
  "                    </c:choose>\n" +
  "                </_>\n" +
  "            </c:for>\n" +
  "        </steps>\n" +
  "    </wizard>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_9
let xpl_text_9 : String = "<c:unit xmlns:j=\"j\" xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\">\n" +
  "    <c:script><![CDATA[\n" +
  "        import io.nop.xui.utils.XuiHelper;\n" +
  "\n" +
  "        let filterForm = viewModel.forms.getByKey(pageModel.filterForm);\n" +
  "        let gridModel = viewModel.grids.getByKey(pageModel.grid);\n" +
  "        \u{24}.notNull(gridModel,\"grid:\"+pageModel.grid);\n" +
  "\n" +
  "        let listSelection = XuiHelper.getListSelection(gridModel,objMeta);\n" +
  "        let pageSelection = 'total,page,items{ ' + listSelection +' }';\n" +
  "\n" +
  "        const genScope = {listSelection,pageSelection,fixedProps: fixedProps.\u{24}toCsvSet()}\n" +
  "        let gridApi = pageModel.table.api || gridModel.api\n" +
  "\n" +
  "        \u{24}.notNull(gridApi.url,\"pageModel.table.api.url is null, page:\"+pageModel.name+',view='+viewModel.resourcePath());\n" +
  "        gridApi = { ...gridApi, url : XuiHelper.appendFilterProps(gridApi.url,fixedProps)}\n" +
  "\n" +
  "        // flux crud 用 loadAction 取数（crud.md §2）。flux fetcher 把 @query:/@mutation: 转 /r/ RPC。\n" +
  "        // dependsOn 为惰性哨兵根（flux 纯命令式 reaction 的 dummy-root 惯例）：满足 reaction 字段契约，根永不写入故不自动触发，重载全由 renderer 命令式驱动。\n" +
  "        const _loadApiNorm = xpl('thisLib:NormalizeApi', gridApi, genScope);\n" +
  "        const loadAction = _loadApiNorm != null ? {action:'ajax', args: _loadApiNorm, dependsOn: ['__crud_load__']} : null;\n" +
  "        const crudName = pageModel.table.name || 'crud-grid';\n" +
  "\n" +
  "        // 默认多选 checkbox（selectable 显式 false 时关闭；picker 模式内容 CRUD 需选择配置\n" +
  "        // 才会登记选区到 \u{24}_picker.selection，否则 picker confirm 恒 disabled）。\n" +
  "        // 序号列固定左侧，首个数据列由 GenGridCol 固定左侧（colIndex==0 → left）。\n" +
  "        const isPicker = pageModel.type == 'picker';\n" +
  "        const selection = isPicker\n" +
  "            ? {type:'checkbox', keepOnPageChange:true, toggleOnRowClick:true}\n" +
  "            : (gridModel.selectable !== false ? {type:'checkbox'} : null);\n" +
  "\n" +
  "        // 树形表格：flux table 仅在 schema 显式给出 rowChildrenField 时才进入 tree 模式并渲染\n" +
  "        // 展开/收起按钮（amis 会自动识别 children，flux 不会）。tree-list 这类 grid 在\n" +
  "        // `<selection>` 中声明 `<childrenProp> @TreeChildren`，据此推导。\n" +
  "        const childrenProp = objMeta?.tree?.childrenProp ?? null;\n" +
  "        const rowChildrenField = childrenProp != null\n" +
  "            && gridModel.selection != null\n" +
  "            && gridModel.selection.getField(childrenProp) != null\n" +
  "            ? childrenProp : null;\n" +
  "        const gridAttrs = xpl('thisLib:FluxGridDefaultAttrs', gridModel);\n" +
  "        if (rowChildrenField != null) {\n" +
  "            gridAttrs.rowChildrenField = rowChildrenField;\n" +
  "        }\n" +
  "\n" +
  "        // picker 模式（v3 契约）：pickerPopup 弹层 + pickerSchema 内容子树。\n" +
  "        // 内容选择发布走 CRUD 自身的 scope-publish 配置，由转换器指向 picker 的固定\n" +
  "        // 约定名 \u{24}_picker.selection / \u{24}_picker.rows（v3.3 单一 scope 发布协议：\n" +
  "        // picker confirm 只读固定变量，不感知内容类型；实例隔离由弹层局域 scope 提供）。\n" +
  "        const pickerPopupAttrs = isPicker ? { type: 'dialog', size: pageModel.size || 'lg' } : null;\n" +
  "        const crudAttrs = isPicker ? {\n" +
  "            ...gridAttrs,\n" +
  "            type: 'crud',\n" +
  "            rowKey: 'id',\n" +
  "            selectionOwnership: 'scope',\n" +
  "            selectionStatePath: '\u{24}_picker.selection',\n" +
  "            dataStatePath: '\u{24}_picker.rows',\n" +
  "            autoClearSelectionOnRefresh: false,\n" +
  "        } : gridAttrs;\n" +
  "    ]]></c:script>\n" +
  "\n" +
  "    <pickerPopup xpl:if=\"isPicker\" xpl:attrs=\"pickerPopupAttrs\"/>\n" +
  "\n" +
  "    <crud xpl:is=\"\u{24}{isPicker? 'pickerSchema': 'crud'}\" name=\"\u{24}{crudName}\" id=\"\u{24}{crudName}\"\n" +
  "          xpl:attrs=\"crudAttrs\"\n" +
  "          defaultParams=\"\u{24}{pageModel.defaultParams}\"\n" +
  "          selection=\"\u{24}{selection}\"\n" +
  "          className=\"erp-crud\"\n" +
  "          headerClassName=\"erp-crud-header\"\n" +
  "          bodyClassName=\"erp-crud-body p-none\"\n" +
  "    >\n" +
  "\n" +
  "        <toolbar j:list=\"true\">\n" +
  "            <thisLib:GenActions actions=\"\u{24}{pageModel.listActions?.filter(a=>!a.batch)}\" genScope=\"\u{24}{genScope}\"/>\n" +
  "            <thisLib:GenActions actions=\"\u{24}{pageModel.listActions?.filter(a=>a.batch)}\" genScope=\"\u{24}{genScope}\"/>\n" +
  "        </toolbar>\n" +
  "\n" +
  "        <footerToolbar j:list=\"true\" xpl:if=\"pageModel.table?.pager != 'none' \" />\n" +
  "\n" +
  "        <loadAction xpl:attrs=\"loadAction\" xpl:if=\"loadAction\"/>\n" +
  "\n" +
  "        <!-- 查询表单缺省水平布局（label 同行、宽度统一）：\n" +
  "             【G-001 修复后】flux 上游修复（plan 2026-08-24-2115-1）后 `queryForm.mode` 直接被校验器读取\n" +
  "             决定渲染 mode（不再是只看 layout），因此这里只需设 `mode=\"horizontal\"`。兼容旧调用：若\n" +
  "             view.xml 设置 `layoutMode='vertical'` 等，校验器优先用 mode，无 mode 时回退到 layout。\n" +
  "             wrapClassName 加 m-b-nm 让字段行紧贴，actionsClassName 让提交/重置按钮靠右带间距。\n" +
  "             labelWidth 可经 view.xml form 或配置变量 nop.xui.crud.query-label-width 覆盖。 -->\n" +
  "        <queryForm xpl:if=\"filterForm\" id=\"\u{24}{crudName}-query-form\"\n" +
  "                   mode=\"\u{24}{filterForm.layoutMode || 'horizontal'}\"\n" +
  "                   labelWidth=\"\u{24}{filterForm.labelWidth || \u{24}config.var('nop.xui.crud.query-label-width') || 80}\"\n" +
  "                   wrapClassName=\"m-b-nm\"\n" +
  "                   actionsClassName=\"m-t-xs flex justify-end gap-sm\">\n" +
  "            <title>@i18n:common.search</title>\n" +
  "            <data xpl:attrs=\"filterForm.data\" xpl:if=\"filterForm.data\"/>\n" +
  "            <submitAction action=\"component:querySubmit\" componentId=\"\u{24}{crudName}\"/>\n" +
  "            <thisLib:GenFormBody formModel=\"\u{24}{filterForm}\" objMeta=\"\u{24}{objMeta}\"/>\n" +
  "        </queryForm>\n" +
  "\n" +
  "        <columns j:list=\"true\">\n" +
  "            <column type=\"index\" name=\"index\" label=\"@i18n:common.index\" width=\"50\" fixed=\"left\" align=\"center\" toggled=\"false\"/>\n" +
  "            <thisLib:GenGridCols gridModel=\"\u{24}{gridModel}\" objMeta=\"\u{24}{objMeta}\" ignoreCols=\"\u{24}{genScope.ignoreCols}\"\n" +
  "                                 filterForm=\"\u{24}{pageModel.autoGenerateFilter ? filterForm:null}\"/>\n" +
  "            <!-- 操作列：默认 180 宽度（之前 140 过窄，多操作按钮挤在一列），可通过 view.xml table.operationSize 覆盖。\n" +
  "                 labelClassName/headerClassName 居中让操作区视觉对齐；超过 4 个按钮自动转入 actionGroup。\n" +
  "                 name 用保留名 __operation：若实体本身有名为 operation 的数据列，两者同名会导致 flux 表格\n" +
  "                 按 name 合并/覆盖列（表头都显示成操作列标签，出现\"多个操作列\"）——见 NopAuthOpLog。-->\n" +
  "            <column type=\"operation\" label=\"@i18n:common.operation\" name=\"__operation\"\n" +
  "                    width=\"\u{24}{pageModel.table?.operationSize || 180}\" fixed=\"right\"\n" +
  "                    labelClassName=\"text-center\" headerClassName=\"text-center\"\n" +
  "                    xpl:if=\"!pageModel.table?.noOperations\">\n" +
  "                <buttons j:list=\"true\">\n" +
  "                    <thisLib:GenActions actions=\"\u{24}{pageModel.rowActions}\" genScope=\"\u{24}{genScope}\"/>\n" +
  "                </buttons>\n" +
  "            </column>\n" +
  "        </columns>\n" +
  "    </crud>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_10
let xpl_text_10 : String = "<c:unit>\n" +
  "\n" +
  "    <c:script>\n" +
  "        import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "        import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "        import io.nop.xlang.xpl.xlib.XplLibHelper;\n" +
  "        import io.nop.xui.utils.XuiHelper;\n" +
  "\n" +
  "        let viewModel = ResourceComponentManager.instance().loadComponentModel(view);\n" +
  "        let formModel = viewModel.forms.getByKey(form);\n" +
  "        \u{24}.notNull(formModel,\"form:\"+form+',view='+view);\n" +
  "\n" +
  "        let objMeta = SchemaLoader.loadXMeta(formModel.objMeta || viewModel.objMeta);\n" +
  "        let controlLib = XplLibHelper.loadLib(viewModel.controlLib || '/nop/web/xlib/flux-control.xlib');\n" +
  "        let bizObjName = viewModel.bizObjName;\n" +
  "        let i18nRoot = objMeta['i18n:root'] || bizObjName;\n" +
  "\n" +
  "        let formSelection = XuiHelper.getFormSelection(formModel, objMeta);\n" +
  "    </c:script>\n" +
  "\n" +
  "    <form name=\"\u{24}{formModel.id}\" xpl:attrs=\"xpl('thisLib:FluxFormDefaultAttrs',formModel)\"  xpl:skipIf=\"skipForm\">\n" +
  "        <c:unit xpl:slot=\"default\" xpl:slotArgs=\"{formModel,formSelection,objMeta}\"/>\n" +
  "\n" +
  "        <thisLib:GenFormBody formModel=\"\u{24}{formModel}\" objMeta=\"\u{24}{objMeta}\"/>\n" +
  "    </form>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_11
let xpl_text_11 : String = "<c:unit>\n" +
  "\n" +
  "    <c:script>\n" +
  "        import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "        import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "        import io.nop.xlang.xpl.xlib.XplLibHelper;\n" +
  "        import io.nop.xui.utils.XuiHelper;\n" +
  "\n" +
  "        let viewModel = ResourceComponentManager.instance().loadComponentModel(view);\n" +
  "        let gridModel = viewModel.grids.getByKey(grid);\n" +
  "        \u{24}.notNull(gridModel,\"grid:\"+grid+\",view=\"+view);\n" +
  "\n" +
  "        let objMeta = SchemaLoader.loadXMeta(gridModel.objMeta || viewModel.objMeta);\n" +
  "        let controlLib = XplLibHelper.loadLib(viewModel.controlLib || '/nop/web/xlib/flux-control.xlib');\n" +
  "        let bizObjName = viewModel.bizObjName;\n" +
  "        let i18nRoot = objMeta?.['i18n:root'] || bizObjName;\n" +
  "\n" +
  "        let listSelection = XuiHelper.getListSelection(gridModel,objMeta);\n" +
  "        let pageSelection = 'total,page,items{ ' + listSelection +' }';\n" +
  "        const genScope = {listSelection,pageSelection};\n" +
  "        const ignoreCols = null;\n" +
  "    </c:script>\n" +
  "\n" +
  "    <thisLib:GenGridImpl gridModel=\"\u{24}{gridModel}\" objMeta=\"\u{24}{objMeta}\" genScope=\"\u{24}{genScope}\"/>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_12
let xpl_text_12 : String = "<c:unit>\n" +
  "\n" +
  "    <c:script>\n" +
  "        import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "        import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "        import io.nop.xlang.xpl.xlib.XplLibHelper;\n" +
  "\n" +
  "        let viewModel = ResourceComponentManager.instance().loadComponentModel(view);\n" +
  "        let pageModel = viewModel.pages.getByKey(page);\n" +
  "        \u{24}.notNull(pageModel,\"page:\"+page+',view='+view);\n" +
  "\n" +
  "        let objMeta = SchemaLoader.loadXMeta(viewModel.objMeta);\n" +
  "        let controlLib = XplLibHelper.loadLib(viewModel.controlLib || '/nop/web/xlib/flux-control.xlib');\n" +
  "        let bizObjName = viewModel.bizObjName;\n" +
  "        let i18nRoot = objMeta?.['i18n:root'] || bizObjName;\n" +
  "    </c:script>\n" +
  "\n" +
  "    <c:choose>\n" +
  "        <when test=\"\u{24}{pageModel.type == 'crud'}\">\n" +
  "            <c:include src=\"page_crud.xpl\"/>\n" +
  "        </when>\n" +
  "        <when test=\"\u{24}{pageModel.type == 'picker'}\">\n" +
  "            <c:include src=\"page_picker.xpl\"/>\n" +
  "        </when>\n" +
  "        <when test=\"\u{24}{pageModel.type == 'simple'}\">\n" +
  "            <c:include src=\"page_simple.xpl\"/>\n" +
  "        </when>\n" +
  "        <when test=\"\u{24}{pageModel.type == 'tabs'}\">\n" +
  "            <c:include src=\"page_tabs.xpl\"/>\n" +
  "        </when>\n" +
  "        <when test=\"\u{24}{pageModel.type == 'wizard'}\">\n" +
  "            <c:include src=\"page_wizard.xpl\"/>\n" +
  "        </when>\n" +
  "        <when test=\"\u{24}{pageModel.type == 'group'}\">\n" +
  "            <c:include src=\"page_group.xpl\"/>\n" +
  "        </when>\n" +
  "        <when test=\"\u{24}{pageModel.type == 'complex'}\">\n" +
  "            <c:include src=\"page_complex.xpl\"/>\n" +
  "        </when>\n" +
  "        <when test=\"\u{24}{pageModel.type == 'embed'}\">\n" +
  "            <c:include src=\"page_embed.xpl\"/>\n" +
  "        </when>\n" +
  "        <otherwise>\n" +
  "            <thisLib:GenPageDefault />\n" +
  "        </otherwise>\n" +
  "    </c:choose>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_13
let xpl_text_13 : String = "<c:script>\n" +
  "    import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "    import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "    import io.nop.xlang.xpl.xlib.XplLibHelper;\n" +
  "    import io.nop.xui.utils.XuiHelper;\n" +
  "    import io.nop.core.resource.ResourceHelper;\n" +
  "\n" +
  "    let viewModel = ResourceComponentManager.instance().loadComponentModel(ResourceHelper.getStdPath(view));\n" +
  "    let gridModel = viewModel.grids.getByKey(grid);\n" +
  "    \u{24}.notNull(gridModel,\"grid:\"+grid+\",view=\"+view);\n" +
  "\n" +
  "    let objMeta = SchemaLoader.loadXMeta(gridModel.objMeta || viewModel.objMeta);\n" +
  "    let controlLib = XplLibHelper.loadLib(viewModel.controlLib || '/nop/web/xlib/flux-control.xlib');\n" +
  "    let bizObjName = viewModel.bizObjName;\n" +
  "    let i18nRoot = objMeta?.['i18n:root'] || bizObjName;\n" +
  "\n" +
  "\n" +
  "    let listSelection = XuiHelper.getListSelection(gridModel,objMeta);\n" +
  "    let pageSelection = 'total,page,items{ ' + listSelection +' }';\n" +
  "\n" +
  "    const genScope = {listSelection,pageSelection}\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_14
let xpl_text_14 : String = "<c:unit xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\" xmlns:j=\"j\">\n" +
  "    <page xpl:attrs=\"xpl('thisLib:FluxPageDefaultAttrs',pageModel)\">\n" +
  "        <initApi xpl:attrs=\"xpl('thisLib:NormalizeApi',pageModel.initApi,{})\" xpl:if=\"pageModel.initApi\"/>\n" +
  "\n" +
  "        <header j:list=\"true\" xpl:if=\"pageModel.header?.body?.size() > 0\">\n" +
  "            <c:for var=\"containerModel\" items=\"\u{24}{pageModel.header.body}\">\n" +
  "                <thisLib:GenContainerModel containerModel=\"\u{24}{containerModel}\"/>\n" +
  "            </c:for>\n" +
  "        </header>\n" +
  "        <footer j:list=\"true\" xpl:if=\"pageModel.footer?.body?.size() > 0\">\n" +
  "            <c:for var=\"containerModel\" items=\"\u{24}{pageModel.footer.body}\">\n" +
  "                <thisLib:GenContainerModel containerModel=\"\u{24}{containerModel}\"/>\n" +
  "            </c:for>\n" +
  "        </footer>\n" +
  "        <aside j:list=\"true\" xpl:if=\"pageModel.aside?.body?.size() > 0\">\n" +
  "            <c:for var=\"containerModel\" items=\"\u{24}{pageModel.aside.body}\">\n" +
  "                <thisLib:GenContainerModel containerModel=\"\u{24}{containerModel}\"/>\n" +
  "            </c:for>\n" +
  "        </aside>\n" +
  "        <body j:list=\"true\" xpl:if=\"pageModel.body?.body?.size() > 0\">\n" +
  "            <c:for var=\"containerModel\" items=\"\u{24}{pageModel.body.body}\">\n" +
  "                <thisLib:GenContainerModel containerModel=\"\u{24}{containerModel}\"/>\n" +
  "            </c:for>\n" +
  "        </body>\n" +
  "    </page>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_15
let xpl_text_15 : String = "<c:unit xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\" xmlns:j=\"j\">\n" +
  "    <page xpl:attrs=\"xpl('thisLib:FluxPageDefaultAttrs',pageModel)\">\n" +
  "\n" +
  "        <c:unit>\n" +
  "            <c:script><![CDATA[\n" +
  "                 import io.nop.xui.utils.XuiHelper;\n" +
  "\n" +
  "                 let formModel = viewModel.forms.getByKey(pageModel.asideFilterForm);\n" +
  "                 const genScope = { formSelection: XuiHelper.getFormSelection(formModel,objMeta) }\n" +
  "            ]]></c:script>\n" +
  "\n" +
  "            <aside xpl:if=\"formModel\" j:list=\"true\">\n" +
  "                <form target=\"\u{24}{pageModel.table.name || 'crud-grid'}\"\n" +
  "                      xpl:attrs=\"xpl('thisLib:FluxFormDefaultAttrs',formModel)\" name=\"aside\">\n" +
  "                    <data xpl:attrs=\"formModel.data\"/>\n" +
  "                    <initApi xpl:attrs=\"xpl('thisLib:NormalizeApi',formModel.initApi,genScope)\" xpl:if=\"formModel.initApi\"/>\n" +
  "                    <api xpl:attrs=\"xpl('thisLib:NormalizeApi',formModel.api,genScope)\" xpl:if=\"formModel.api\"/>\n" +
  "                    <thisLib:GenFormBody formModel=\"\u{24}{formModel}\" objMeta=\"\u{24}{objMeta}\"/>\n" +
  "                </form>\n" +
  "            </aside>\n" +
  "        </c:unit>\n" +
  "\n" +
  "        <initApi xpl:attrs=\"xpl('thisLib:NormalizeApi',pageModel.initApi,{})\" xpl:if=\"pageModel.initApi\"/>\n" +
  "\n" +
  "        <body>\n" +
  "            <c:include src=\"grid_crud.xpl\"/>\n" +
  "        </body>\n" +
  "\n" +
  "    </page>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_16
let xpl_text_16 : String = "<c:unit xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\" xmlns:j=\"j\">\n" +
  "    <!--\n" +
  "    embed 页面类型渲染：按 pageModel.path 加载外部 view.xml / page.yaml 的页面或网格，\n" +
  "    再经 WebPageHelper.applyViewOverride（Io.nop.core.lang.json.delta.JsonMerger delta 合并语义）\n" +
  "    应用 pageModel.override——map 按 key 合并（! 前缀强制覆盖）、list 按唯一键(id/name)合并、\n" +
  "    无唯一键整段替换。override 为 null/空时基础输出不变。\n" +
  "    未配置 path 或 page/grid 引用时显式抛错（不静默 noop）。宿主 view 不重复 objMeta/controlLib，\n" +
  "    由 path 指向的外部 view 自载。\n" +
  "    -->\n" +
  "    <c:script>\n" +
  "        import io.nop.web.page.WebPageHelper;\n" +
  "        import io.nop.core.resource.ResourceHelper;\n" +
  "\n" +
  "        let path = pageModel.path;\n" +
  "        let base = null;\n" +
  "    </c:script>\n" +
  "\n" +
  "    <c:choose>\n" +
  "        <when test=\"\u{24}{!path}\">\n" +
  "            <c:throw errorCode=\"nop.err.web.embed-page-path-required\"\n" +
  "                     params=\"\u{24}{{pageName: pageModel.name}}\"/>\n" +
  "        </when>\n" +
  "        <when test=\"\u{24}{path.endsWith('.view.xml')}\">\n" +
  "            <c:choose>\n" +
  "                <when test=\"\u{24}{pageModel.page}\">\n" +
  "                    <c:collect outputMode=\"xjson\" xpl:return=\"base\">\n" +
  "                        <thisLib:GenPage view=\"\u{24}{path}\" page=\"\u{24}{pageModel.page}\"/>\n" +
  "                    </c:collect>\n" +
  "                </when>\n" +
  "                <when test=\"\u{24}{pageModel.grid}\">\n" +
  "                    <thisLib:GenTable view=\"\u{24}{path}\" grid=\"\u{24}{pageModel.grid}\" xpl:return=\"base\"/>\n" +
  "                </when>\n" +
  "                <otherwise>\n" +
  "                    <c:throw errorCode=\"nop.err.web.embed-page-ref-required\"\n" +
  "                             params=\"\u{24}{{pageName: pageModel.name, path: path}}\"/>\n" +
  "                </otherwise>\n" +
  "            </c:choose>\n" +
  "        </when>\n" +
  "        <otherwise>\n" +
  "            <c:script>\n" +
  "                let loadPath = path;\n" +
  "                // Flux 模式下 page.yaml 优先回退到同目录同名 flux.yaml\n" +
  "                let fluxPath = WebPageHelper.toFluxPagePath(path);\n" +
  "                if (fluxPath &amp;&amp; ResourceHelper.resolve(fluxPath).exists()) {\n" +
  "                    loadPath = fluxPath;\n" +
  "                }\n" +
  "                base = WebPageHelper.internalLoadPage(loadPath);\n" +
  "            </c:script>\n" +
  "        </otherwise>\n" +
  "    </c:choose>\n" +
  "\n" +
  "    <c:script>\n" +
  "        let result = WebPageHelper.applyViewOverride(base, pageModel.override);\n" +
  "    </c:script>\n" +
  "    <_ xpl:attrs=\"result\"/>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_17
let xpl_text_17 : String = "<c:unit xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\" xmlns:j=\"j\">\n" +
  "    <page name=\"\u{24}{pageModel.name}\">\n" +
  "        <body>\n" +
  "            <c:script>\n" +
  "                const containerModel = pageModel;\n" +
  "            </c:script>\n" +
  "            <c:include src=\"container_group.xpl\"/>\n" +
  "        </body>\n" +
  "    </page>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_18
let xpl_text_18 : String = "<c:unit xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\">\n" +
  "    <picker valueField=\"id\" labelField=\"\u{24}{objMeta?.displayProp || 'id'}\">\n" +
  "        <c:include src=\"grid_crud.xpl\"/>\n" +
  "    </picker>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_19
let xpl_text_19 : String = "<c:unit xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\" xmlns:j=\"j\">\n" +
  "    <c:script><![CDATA[\n" +
  "        import io.nop.xui.utils.XuiHelper;\n" +
  "        const formModel = viewModel.forms.getByKey(pageModel.form);\n" +
  "        \u{24}.notNull(formModel,\"form=\"+pageModel.form+\",view=\"+viewModel.resourcePath());\n" +
  "\n" +
  "        const formSelection = XuiHelper.getFormSelection(formModel,objMeta);\n" +
  "        const formProps =  XuiHelper.getFormProps(formModel,objMeta);\n" +
  "\n" +
  "        let formData = {}\n" +
  "        formProps.forEach(name=>{\n" +
  "            formData[name] = '\u{24}' + '{' + name + '}';\n" +
  "        })\n" +
  "\n" +
  "        const api = pageModel.api || formModel.api;\n" +
  "\n" +
  "        const genScope = {formSelection,formProps,formData}\n" +
  "\n" +
  "        // flux form 用 submitAction 提交（非 AMIS 的 api）。把 page/form 的 api 转成 flux ActionSchema，\n" +
  "        // 这样缺省 submit 按钮（submitForm action）才能正确触发提交。\n" +
  "        let submitAction = null;\n" +
  "        if(api != null){\n" +
  "            const _n = xpl('thisLib:NormalizeApi', api, genScope);\n" +
  "            if(_n != null){\n" +
  "                // data 语义：withFormData 时显式映射表单字段（genScope.formData）；\n" +
  "                // 未指定 data 时走 includeScope 机制（运行时从 scope 收集数据）。\n" +
  "                // \u{24}form 等运行时内部状态由 host 侧 removeSpecialKeys 顶层过滤。\n" +
  "                submitAction = { action:'ajax', args: _.filterNull({url:_n.url, method: api.method || 'post', data: _n.data, includeScope: _n.includeScope, selection: _n.selection}) };\n" +
  "            }\n" +
  "        }\n" +
  "\n" +
  "        // flux 前端不会像 AMIS 那样为空 actions 的 dialog 隐式渲染 submit/cancel 按钮。\n" +
  "        // 当 form 没有显式 actions 且未设 noActions 时，补充缺省的提交、取消两个按钮。\n" +
  "        // 没有 submitAction 时为纯查看模式，submit 按钮只关闭 dialog。\n" +
  "        // 提交后的关闭由 dialog 的 closeOnSubmit（LoadPage 默认 true）在 runtime 统一处理\n" +
  "        // （Enter 提交与按钮提交都走 form submit → surface submit:success hook → 自动关闭），\n" +
  "        // 因此提交按钮不需要再显式 then closeSurface。\n" +
  "        const _submitLabel = formModel.submitText != null ? formModel.submitText : ('@i18n:common.confirm').\u{24}i18n('确认');\n" +
  "        const _cancelLabel = ('@i18n:common.cancel').\u{24}i18n('取消');\n" +
  "        const _hasSubmitAction = submitAction != null;\n" +
  "        const defaultFormActions = [\n" +
  "            { id:'_default_cancel', label: _cancelLabel, actionType:'close' },\n" +
  "            { id:'_default_submit', label: _submitLabel, level:'primary',\n" +
  "              onClick: _hasSubmitAction\n" +
  "                ? { action:'submitForm' }\n" +
  "                : { action:'closeSurface' } }\n" +
  "        ];\n" +
  "\n" +
  "        // flux 用 refreshNearest 沿 scope 链向上刷新最近的 CRUD/data-source（不需要知道 targetId）。\n" +
  "\n" +
  "        let loadAction = null;\n" +
  "        const initApi = pageModel.initApi || formModel.initApi;\n" +
  "        if(initApi != null){\n" +
  "            const _n = xpl('thisLib:NormalizeApi', initApi, genScope);\n" +
  "            if(_n != null){\n" +
  "                // 保持 URL 中的 {@...} 模板不被求值（id 来自父 scope 的行数据，不在 genScope 中），\n" +
  "                // NormalizeApi 求值过的 url 会丢失行级模板变量，直接用 initApi 的原始 url\n" +
  "                const rawUrl = initApi.url;\n" +
  "                // 与 submitAction 相同：data/includeScope 语义由 NormalizeApi 决定，\n" +
  "                // \u{24}form 等运行时状态由 host 侧 removeSpecialKeys 顶层过滤\n" +
  "                loadAction = { action:'ajax', args: _.filterNull({url: rawUrl, method: initApi.method || 'post', data: _n.data, includeScope: _n.includeScope, selection: _n.selection}) };\n" +
  "            }\n" +
  "        }\n" +
  "\n" +
  "    ]]></c:script>\n" +
  "\n" +
  "    <page name=\"\u{24}{pageModel.name}\" size=\"\u{24}{formModel.size || xpl('thisLib:GetFormDefaultSize',formModel)}\"\n" +
  "        data=\"\u{24}{pageModel.data}\">\n" +
  "        <title>\u{24}{ ('@i18n:'+i18nRoot+'.forms.'+formModel.id+'.\u{24}title').\u{24}i18n(formModel.title)}</title>\n" +
  "\n" +
  "        <body>\n" +
  "            <!-- 新增/修改简单页表单缺省 label 上置（vertical）；查询表单仍为水平。layoutMode 可覆盖。 -->\n" +
  "            <form name=\"\u{24}{formModel.id}\" id=\"\u{24}{formModel.id}\" mode=\"\u{24}{formModel.layoutMode || (formModel.editMode === 'query' ? 'horizontal' : 'vertical')}\"\n" +
  "                  panelClassName=\"\u{24}{pageModel.panelClassName || formModel.panelClassName}\"\n" +
  "                  redirect=\"\u{24}{pageModel.redirect || formModel.redirect}\"\n" +
  "                  resetAfterSubmit=\"\u{24}{pageModel.resetAfterSubmit ?? pageModel.resetAfterSubmit}\"\n" +
  "                  reload=\"\u{24}{pageModel.reload || formModel.reload}\"\n" +
  "                  submitScope=\"surface\"\n" +
  "                  xpl:attrs=\"xpl('thisLib:FluxFormDefaultAttrs',formModel)\">\n" +
  "                <data xpl:attrs=\"formModel.data\" xpl:if=\"formModel.data\"/>\n" +
  "\n" +
  "                <loadAction xpl:if=\"loadAction\" xpl:attrs=\"loadAction\"/>\n" +
  "                <submitAction xpl:attrs=\"submitAction\" xpl:if=\"submitAction\"/>\n" +
  "                <onSubmitSuccess j:list=\"true\" xpl:if=\"submitAction\">\n" +
  "                    <action action=\"refreshNearest\"/>\n" +
  "                </onSubmitSuccess>\n" +
  "\n" +
  "                <messages xpl:attrs=\"{...pageModel.messages,...formModel.messages}\" />\n" +
  "\n" +
  "                <asyncApi xpl:attrs=\"xpl('thisLib:NormalizeApi',formModel.asyncApi,genScope)\"\n" +
  "                          xpl:if=\"formModel.asyncApi\"/>\n" +
  "                <initAsyncApi xpl:attrs=\"xpl('thisLib:NormalizeApi',formModel.initAsyncApi,genScope)\"\n" +
  "                              xpl:if=\"formModel.initAsyncApi\"/>\n" +
  "\n" +
  "                <thisLib:GenFormBody formModel=\"\u{24}{formModel}\" objMeta=\"\u{24}{objMeta}\"/>\n" +
  "\n" +
  "                <actions j:list=\"true\" xpl:if=\"pageModel.useFormActions and pageModel.actions.size() > 0\">\n" +
  "                    <thisLib:GenActions actions=\"\u{24}{pageModel.actions}\" genScope=\"\u{24}{genScope}\"/>\n" +
  "                </actions>\n" +
  "            </form>\n" +
  "        </body>\n" +
  "\n" +
  "        <actions j:list=\"true\" xpl:if=\"!pageModel.noActions and !pageModel.useFormActions and pageModel.actions?.size() > 0\">\n" +
  "            <thisLib:GenActions actions=\"\u{24}{pageModel.actions}\" genScope=\"\u{24}{genScope}\"/>\n" +
  "        </actions>\n" +
  "\n" +
  "        <actions j:list=\"true\" xpl:if=\"!pageModel.noActions and !pageModel.useFormActions and !(pageModel.actions?.size() > 0)\">\n" +
  "            <thisLib:GenActions actions=\"\u{24}{defaultFormActions}\" genScope=\"\u{24}{genScope}\"/>\n" +
  "        </actions>\n" +
  "\n" +
  "        <actions j:list=\"true\" xpl:if=\"pageModel.noActions\" />\n" +
  "    </page>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_20
let xpl_text_20 : String = "<c:unit xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\" xmlns:j=\"j\">\n" +
  "    <page xpl:attrs=\"xpl('thisLib:FluxPageDefaultAttrs',pageModel)\">\n" +
  "        <initApi xpl:attrs=\"xpl('thisLib:NormalizeApi',pageModel.initApi,{})\" xpl:if=\"pageModel.initApi\"/>\n" +
  "\n" +
  "        <body>\n" +
  "            <c:script>\n" +
  "                const containerModel = pageModel;\n" +
  "            </c:script>\n" +
  "            <c:include src=\"container_tabs.xpl\"/>\n" +
  "        </body>\n" +
  "    </page>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_21
let xpl_text_21 : String = "<c:unit xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\" xmlns:j=\"j\">\n" +
  "    <page name=\"\u{24}{pageModel.name}\">\n" +
  "        <initApi xpl:attrs=\"xpl('thisLib:NormalizeApi',pageModel.initApi,{})\" xpl:if=\"pageModel.initApi\"/>\n" +
  "\n" +
  "        <body>\n" +
  "            <c:script>\n" +
  "                const containerModel = pageModel;\n" +
  "            </c:script>\n" +
  "            <c:include src=\"container_wizard.xpl\"/>\n" +
  "        </body>\n" +
  "    </page>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_22
let xpl_text_22 : String = "<c:unit xpl:outputMode=\"xjson\" xmlns:j=\"j\">\n" +
  "    <group direction=\"vertical\">\n" +
  "        <body>\n" +
  "            <input-number name=\"fatalSeverity\" label=\"@i18n:common.validatorFatalSeverity|致命级别\"/>\n" +
  "            <input-table name=\"checks\" label=\"@i18n:common.validatorCheck|验证规则\"\n" +
  "                         needConfirm=\"@:false\" addable=\"@:true\" removable=\"@:true\" draggable=\"@:true\">\n" +
  "                <columns j:list=\"true\">\n" +
  "                    <input-text name=\"id\" label=\"ID\"/>\n" +
  "                    <input-text name=\"errorCode\" label=\"@i18n:common.errorCode|错误码\"/>\n" +
  "                    <input-text name=\"errorDescription\" label=\"@i18n:common.errorDescription|错误描述\"/>\n" +
  "                    <input-text name=\"errorParams\" label=\"@i18n:common.errorParams|错误参数\"/>\n" +
  "                    <condition-builder name=\"condition\" embed=\"@:false\"\n" +
  "                                       title=\"@i18n:common.conditionConfig|条件配置\">\n" +
  "                        <c:script>\n" +
  "                            import io.nop.web.page.condition.ConditionSchemaHelper;\n" +
  "                            import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "\n" +
  "                            const objMeta = SchemaLoader.loadXMeta(metaPath);\n" +
  "                            const fields = ConditionSchemaHelper.schemaToFields(null, objMeta);\n" +
  "                        </c:script>\n" +
  "                        <fields>\u{24}{fields}</fields>\n" +
  "                    </condition-builder>\n" +
  "                </columns>\n" +
  "            </input-table>\n" +
  "        </body>\n" +
  "    </group>\n" +
  "</c:unit>"

///|
///文本常量 xpl_text_23
let xpl_text_23 : String = "<c:unit>\n" +
  "    <c:script><![CDATA[\n" +
  "        import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "\n" +
  "        const objMeta = SchemaLoader.loadXMeta(path);\n" +
  "\n" +
  "        function gen_view_grids(propMeta, schema, paths){\n" +
  "           if(schema.objSchema){\n" +
  "              for(let prop of schema.props){\n" +
  "                paths.push(prop.name);\n" +
  "                gen_view_grids(prop, prop.schema,paths)\n" +
  "                paths.pop()\n" +
  "              }\n" +
  "           }else if(schema.listSchema){\n" +
  "              xpl('thisLib:GenGrid', {schema: schema.itemSchema, gridId: paths.join('/') })\n" +
  "              paths.push(propMeta.childName || propMeta.name + '-item');\n" +
  "              gen_view_grids(propMeta, schema.itemSchema,paths)\n" +
  "              paths.pop()\n" +
  "           }\n" +
  "        }\n" +
  "\n" +
  "        function gen_view_forms(propMeta, schema, paths){\n" +
  "           if(schema.objSchema){\n" +
  "              xpl('thisLib:GenForm', {schema: schema, formId: paths.join('/') || schema.xmlName || 'main' })\n" +
  "              for(let prop of schema.props){\n" +
  "                paths.push(prop.name);\n" +
  "                gen_view_forms(prop, prop.schema,paths)\n" +
  "                paths.pop()\n" +
  "              }\n" +
  "           }else if(schema.listSchema){\n" +
  "              paths.push(propMeta.childName || propMeta.name + '-item');\n" +
  "              gen_view_forms(propMeta, schema.itemSchema,paths)\n" +
  "              paths.pop()\n" +
  "           }\n" +
  "        }\n" +
  "\n" +
  "    ]]></c:script>\n" +
  "\n" +
  "    <view>\n" +
  "        <grids>\n" +
  "            <c:script>\n" +
  "                gen_view_grids(null, objMeta,[])\n" +
  "            </c:script>\n" +
  "        </grids>\n" +
  "\n" +
  "        <forms>\n" +
  "            <c:script>\n" +
  "                gen_view_forms(null,objMeta,[])\n" +
  "            </c:script>\n" +
  "        </forms>\n" +
  "    </view>\n" +
  "</c:unit>"

///|
///文本常量 xpl_text_24
let xpl_text_24 : String = "<c:unit xmlns:j=\"j\" xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\">\n" +
  "    <c:script><![CDATA[\n" +
  "        import io.nop.xui.utils.XuiHelper;\n" +
  "\n" +
  "        let filterForm = viewModel.forms.getByKey(pageModel.filterForm);\n" +
  "        let gridModel = viewModel.grids.getByKey(pageModel.grid);\n" +
  "        \u{24}.notNull(gridModel,\"grid:\"+pageModel.grid);\n" +
  "\n" +
  "        let listSelection = XuiHelper.getListSelection(gridModel,objMeta);\n" +
  "        let pageSelection = 'total,page,items{ ' + listSelection +' }';\n" +
  "\n" +
  "        const genScope = {listSelection,pageSelection,fixedProps: fixedProps.\u{24}toCsvSet()}\n" +
  "        let gridApi = pageModel.table.api || gridModel.api\n" +
  "\n" +
  "        \u{24}.notNull(gridApi.url,\"pageModel.table.api.url is null, page:\"+pageModel.name+',view='+viewModel.resourcePath());\n" +
  "        gridApi = { ...gridApi, url : XuiHelper.appendFilterProps(gridApi.url,fixedProps)}\n" +
  "\n" +
  "        let filter = gridModel.filter;\n" +
  "    ]]></c:script>\n" +
  "\n" +
  "    <c:if test=\"\u{24}{pageModel.type == 'picker'}\">\n" +
  "       <!-- 兼容6.8.0, 6.13.0开始已经改成modalSize -->\n" +
  "        <size>\u{24}{pageModel.size || 'lg'}</size>\n" +
  "        <modalSize>\u{24}{pageModel.size || 'lg'}</modalSize>\n" +
  "        <!--\n" +
  "        amis的picker控件要求source同时提供获取初始值和查询列表的功能，而没有使用pickerSchema中定义的api\n" +
  "        -->\n" +
  "        <source xpl:attrs=\"xpl('thisLib:NormalizeApi',gridApi,genScope)\" valueField=\"id\"\n" +
  "                labelField=\"\u{24}{objMeta?.displayProp}\" filter=\"\u{24}{filter?.toJsonObject()}\"/>\n" +
  "    </c:if>\n" +
  "\n" +
  "    <!--\n" +
  "    @keepItemSelectionOnPageChange 默认分页、搜素后，用户选择条目会被清空，配置keepItemSelectionOnPageChange属性后会保留用户选择，可以实现跨页面批量操作\n" +
  "    @checkOnItemClick 支持点击一行的触发选中状态切换\n" +
  "    @syncLocation 默认 CRUD 会将过滤条件参数同步至浏览器地址栏中，比如搜索条件、当前页数，这也做的目的是刷新页面的时候还能进入之前的分页。\n" +
  "            但也会导致地址栏中的参数数据合并到顶层的数据链中\n" +
  "    -->\n" +
  "    <crud xpl:is=\"\u{24}{pageModel.type == 'picker'? 'pickerSchema': 'crud'}\" name=\"\u{24}{pageModel.table.name || 'crud-grid'}\"\n" +
  "          xpl:attrs=\"xpl('thisLib:GridDefaultAttrs', gridModel)\" autoFillHeight=\"\u{24}{pageModel.table.autoFillHeight}\"\n" +
  "          syncLocation=\"@:false\" pickerMode=\"\u{24}{pageModel.table.pickerMode}\" defaultParams=\"\u{24}{pageModel.defaultParams}\"\n" +
  "          maxItemSelectionLength=\"\u{24}{pageModel.table.maxItemSelectionLength}\"\n" +
  "          multiple=\"\u{24}{pageModel.table.multiple ?? gridModel.multiple}\" footable=\"\u{24}{gridModel.containsBreakpoint()}\"\n" +
  "    >\n" +
  "\n" +
  "        <bulkActions j:list=\"true\">\n" +
  "            <thisLib:GenActions actions=\"\u{24}{pageModel.listActions?.filter(a=>a.batch)}\" genScope=\"\u{24}{genScope}\"/>\n" +
  "        </bulkActions>\n" +
  "\n" +
  "        <itemActions j:list=\"true\" xpl:if=\"!pageModel.itemActions?.empty\">\n" +
  "            <thisLib:GenActions actions=\"\u{24}{pageModel.itemActions}\" genScope=\"\u{24}{genScope}\"/>\n" +
  "        </itemActions>\n" +
  "\n" +
  "        <headerToolbar j:list=\"true\">\n" +
  "            <filter-toggler id=\"filter-toggler\"/>\n" +
  "            <thisLib:GenActions actions=\"\u{24}{pageModel.listActions?.filter(a=>!a.batch)}\" genScope=\"\u{24}{genScope}\"/>\n" +
  "            <bulkActions id=\"bulkActions\"/>\n" +
  "            <columns-toggler align=\"right\" id=\"columns-toggler\"/>\n" +
  "            <reload align=\"right\" id=\"reload\" />\n" +
  "            <!--                <pagination align=\"right\"/>-->\n" +
  "        </headerToolbar>\n" +
  "\n" +
  "        <footerToolbar j:list=\"true\" xpl:if=\"pageModel.table?.pager != 'none' \">\n" +
  "            <statistics id=\"statistics\"/>\n" +
  "            <switch-per-page id=\"switch-per-page\"/>\n" +
  "            <pagination id=\"pagination\"/>\n" +
  "        </footerToolbar>\n" +
  "\n" +
  "        <api xpl:attrs=\"xpl('thisLib:NormalizeApi',gridApi,genScope)\" filter=\"\u{24}{filter?.toJsonObject()}\"/>\n" +
  "\n" +
  "        <saveOrderApi\n" +
  "                xpl:attrs=\"xpl('thisLib:NormalizeApi',pageModel.table?.saveOrderApi || gridModel.saveOrderApi,genScope)\"\n" +
  "                xpl:if=\"pageModel.table?.saveOrderApi || gridModel.saveOrderApi\"/>\n" +
  "\n" +
  "        <c:if test=\"\u{24}{objMeta?.displayProp}\">\n" +
  "            <labelTpl>\u{24}{'\u{24}'}{\u{24}{objMeta.displayProp}}</labelTpl>\n" +
  "        </c:if>\n" +
  "\n" +
  "        <filter xpl:if=\"filterForm and !pageModel.autoGenerateFilter\" id=\"crud-filter\"\n" +
  "                xpl:attrs=\"xpl('thisLib:FormDefaultAttrs',filterForm)\" mode=\"\u{24}{filterForm.layoutMode || 'horizontal'}\">\n" +
  "            <data xpl:attrs=\"filterForm.data\" xpl:if=\"filterForm.data\"/>\n" +
  "            <thisLib:GenFormBody formModel=\"\u{24}{filterForm}\" objMeta=\"\u{24}{objMeta}\"/>\n" +
  "            <actions j:list=\"true\">\n" +
  "                <reset label=\"@i18n:common.reset\" id=\"reset-button\"/>\n" +
  "                <submit label=\"@i18n:common.query\" level=\"primary\" id=\"submit-button\"/>\n" +
  "            </actions>\n" +
  "        </filter>\n" +
  "\n" +
  "        <thisLib:AutoGenerateFilter pageModel=\"\u{24}{pageModel}\"/>\n" +
  "\n" +
  "        <columns j:list=\"true\">\n" +
  "            <thisLib:GenGridCols gridModel=\"\u{24}{gridModel}\" objMeta=\"\u{24}{objMeta}\" ignoreCols=\"\u{24}{genScope.ignoreCols}\"\n" +
  "                                 filterForm=\"\u{24}{pageModel.autoGenerateFilter ? filterForm:null}\"/>\n" +
  "            <operation label=\"@i18n:common.operation\" id=\"operation\" width=\"\u{24}{pageModel.table?.operationSize || 140}\"\n" +
  "                       toggled=\"@:true\" fixed=\"right\" labelClassName=\"text-center\"\n" +
  "                       xpl:if=\"!pageModel.table?.noOperations\">\n" +
  "                <buttons j:list=\"true\">\n" +
  "                    <thisLib:GenActions actions=\"\u{24}{pageModel.rowActions}\" genScope=\"\u{24}{genScope}\"/>\n" +
  "                </buttons>\n" +
  "            </operation>\n" +
  "        </columns>\n" +
  "\n" +
  "        <itemAction xpl:attrs=\"xpl('thisLib:NormalizeAction',pageModel.itemAction,genScope)\"\n" +
  "                    xpl:if=\"pageModel.itemAction\"/>\n" +
  "    </crud>\n" +
  "</c:unit>"

///|
///文本常量 xpl_text_25
let xpl_text_25 : String = "<c:unit>\n" +
  "\n" +
  "    <c:script>\n" +
  "        import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "        import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "        import io.nop.xlang.xpl.xlib.XplLibHelper;\n" +
  "        import io.nop.xui.utils.XuiHelper;\n" +
  "\n" +
  "        let viewModel = ResourceComponentManager.instance().loadComponentModel(view);\n" +
  "        let formModel = viewModel.forms.getByKey(form);\n" +
  "        \u{24}.notNull(formModel,\"form:\"+form+',view='+view);\n" +
  "\n" +
  "        let objMeta = SchemaLoader.loadXMeta(formModel.objMeta || viewModel.objMeta);\n" +
  "        let controlLib = XplLibHelper.loadLib(viewModel.controlLib || '/nop/web/xlib/control.xlib');\n" +
  "        let bizObjName = viewModel.bizObjName;\n" +
  "        let i18nRoot = objMeta['i18n:root'] || bizObjName;\n" +
  "\n" +
  "        let formSelection = XuiHelper.getFormSelection(formModel, objMeta);\n" +
  "    </c:script>\n" +
  "\n" +
  "    <form name=\"\u{24}{formModel.id}\" xpl:attrs=\"xpl('thisLib:FormDefaultAttrs',formModel)\"  xpl:skipIf=\"skipForm\">\n" +
  "        <c:unit xpl:slot=\"default\" xpl:slotArgs=\"{formModel,formSelection,objMeta}\"/>\n" +
  "\n" +
  "        <thisLib:GenFormBody formModel=\"\u{24}{formModel}\" objMeta=\"\u{24}{objMeta}\"/>\n" +
  "    </form>\n" +
  "</c:unit>"

///|
///文本常量 xpl_text_26
let xpl_text_26 : String = "<c:unit>\n" +
  "    <c:include src=\"init_grid_gen_scope.xpl\" />\n" +
  "\n" +
  "    <thisLib:GenGridImpl gridModel=\"\u{24}{gridModel}\" objMeta=\"\u{24}{objMeta}\" genScope=\"\u{24}{genScope}\" i18nRoot=\"\u{24}{i18nRoot}\"/>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_27
let xpl_text_27 : String = "<c:unit>\n" +
  "\n" +
  "    <c:script>\n" +
  "        import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "        import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "        import io.nop.xlang.xpl.xlib.XplLibHelper;\n" +
  "\n" +
  "        let viewModel = ResourceComponentManager.instance().loadComponentModel(view);\n" +
  "        let pageModel = viewModel.pages.getByKey(page);\n" +
  "        \u{24}.notNull(pageModel,\"page:\"+page+',view='+view);\n" +
  "\n" +
  "        let objMeta = SchemaLoader.loadXMeta(viewModel.objMeta);\n" +
  "        let controlLib = XplLibHelper.loadLib(viewModel.controlLib || '/nop/web/xlib/control.xlib');\n" +
  "        let bizObjName = viewModel.bizObjName;\n" +
  "        let i18nRoot = objMeta?.['i18n:root'] || bizObjName;\n" +
  "    </c:script>\n" +
  "\n" +
  "    <c:choose>\n" +
  "        <when test=\"\u{24}{pageModel.type == 'crud'}\">\n" +
  "            <c:include src=\"page_crud.xpl\"/>\n" +
  "        </when>\n" +
  "        <when test=\"\u{24}{pageModel.type == 'picker'}\">\n" +
  "            <c:include src=\"page_picker.xpl\"/>\n" +
  "        </when>\n" +
  "        <when test=\"\u{24}{pageModel.type == 'simple'}\">\n" +
  "            <c:include src=\"page_simple.xpl\"/>\n" +
  "        </when>\n" +
  "        <when test=\"\u{24}{pageModel.type == 'tabs'}\">\n" +
  "            <c:include src=\"page_tabs.xpl\"/>\n" +
  "        </when>\n" +
  "        <otherwise>\n" +
  "            <thisLib:GenPageDefault />\n" +
  "        </otherwise>\n" +
  "    </c:choose>\n" +
  "</c:unit>"

///|
///文本常量 xpl_text_28
let xpl_text_28 : String = "<c:unit xmlns:c=\"c\" xmlns:xpl=\"xpl\">\n" +
  "    <c:script>\n" +
  "        let renderMode = \u{24}config.var('nop.web.render-mode', 'amis');\n" +
  "    </c:script>\n" +
  "    <c:if test=\"\u{24}{renderMode == 'flux'}\">\n" +
  "        <c:print>\n" +
  "            <lib>\n" +
  "                <tags>\n" +
  "                    <GenPage x:override=\"replace\" outputMode=\"xjson\">\n" +
  "                        <attr name=\"view\" mandatory=\"true\" type=\"String\" stdDomain=\"v-path\"/>\n" +
  "                        <attr name=\"page\" mandatory=\"true\" type=\"String\"/>\n" +
  "                        <attr name=\"forPicker\" type=\"Boolean\" optional=\"true\"/>\n" +
  "                        <attr name=\"fixedProps\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "                        <source>\n" +
  "                            <flux-web:GenPage view=\"\u{24}{view}\" page=\"\u{24}{page}\"\n" +
  "                                              xpl:lib=\"/nop/web/xlib/flux-web.xlib\"/>\n" +
  "                        </source>\n" +
  "                    </GenPage>\n" +
  "\n" +
  "                    <GenForm x:override=\"replace\" outputMode=\"xjson\">\n" +
  "                        <attr name=\"view\" mandatory=\"true\" type=\"String\" stdDomain=\"v-path\"/>\n" +
  "                        <attr name=\"form\" mandatory=\"true\" type=\"string\"/>\n" +
  "                        <attr name=\"skipForm\" optional=\"true\" type=\"boolean\"/>\n" +
  "                        <attr name=\"fixedProps\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "                        <slot name=\"default\" outputMode=\"xjson\">\n" +
  "                            <arg name=\"objMeta\"/>\n" +
  "                            <arg name=\"formModel\"/>\n" +
  "                            <arg name=\"formSelection\"/>\n" +
  "                        </slot>\n" +
  "                        <source>\n" +
  "                            <flux-web:GenForm view=\"\u{24}{view}\" form=\"\u{24}{form}\"\n" +
  "                                              xpl:lib=\"/nop/web/xlib/flux-web.xlib\"/>\n" +
  "                        </source>\n" +
  "                    </GenForm>\n" +
  "\n" +
  "                    <GenGrid x:override=\"replace\" outputMode=\"xjson\">\n" +
  "                        <attr name=\"view\" mandatory=\"true\" type=\"String\" stdDomain=\"v-path\"/>\n" +
  "                        <attr name=\"grid\" mandatory=\"true\" type=\"string\"/>\n" +
  "                        <attr name=\"fixedProps\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "                        <source>\n" +
  "                            <flux-web:GenGrid view=\"\u{24}{view}\" grid=\"\u{24}{grid}\"\n" +
  "                                              xpl:lib=\"/nop/web/xlib/flux-web.xlib\"/>\n" +
  "                        </source>\n" +
  "                    </GenGrid>\n" +
  "\n" +
  "                    <GenInputTable x:override=\"replace\">\n" +
  "                        <attr name=\"view\" mandatory=\"true\"/>\n" +
  "                        <attr name=\"grid\" mandatory=\"true\"/>\n" +
  "                        <attr name=\"editMode\" optional=\"true\"/>\n" +
  "                        <attr name=\"removable\" optional=\"true\"/>\n" +
  "                        <attr name=\"addable\" optional=\"true\"/>\n" +
  "                        <attr name=\"editable\" optional=\"true\"/>\n" +
  "                        <source>\n" +
  "                            <flux-web:GenInputTable view=\"\u{24}{view}\" grid=\"\u{24}{grid}\"\n" +
  "                                                    xpl:lib=\"/nop/web/xlib/flux-web.xlib\"/>\n" +
  "                        </source>\n" +
  "                    </GenInputTable>\n" +
  "\n" +
  "                    <GenTable x:override=\"replace\">\n" +
  "                        <attr name=\"view\" mandatory=\"true\"/>\n" +
  "                        <attr name=\"grid\" mandatory=\"true\"/>\n" +
  "                        <attr name=\"editMode\" optional=\"true\"/>\n" +
  "                        <source>\n" +
  "                            <flux-web:GenTable view=\"\u{24}{view}\" grid=\"\u{24}{grid}\"\n" +
  "                                               xpl:lib=\"/nop/web/xlib/flux-web.xlib\"/>\n" +
  "                        </source>\n" +
  "                    </GenTable>\n" +
  "                </tags>\n" +
  "            </lib>\n" +
  "        </c:print>\n" +
  "    </c:if>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_29
let xpl_text_29 : String = "<c:script>\n" +
  "    import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "    import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "    import io.nop.xlang.xpl.xlib.XplLibHelper;\n" +
  "    import io.nop.xui.utils.XuiHelper;\n" +
  "    import io.nop.core.resource.ResourceHelper;\n" +
  "\n" +
  "    let viewModel = ResourceComponentManager.instance().loadComponentModel(ResourceHelper.getStdPath(view));\n" +
  "    let gridModel = viewModel.grids.getByKey(grid);\n" +
  "    \u{24}.notNull(gridModel,\"grid:\"+grid+\",view=\"+view);\n" +
  "\n" +
  "    let objMeta = SchemaLoader.loadXMeta(gridModel.objMeta || viewModel.objMeta);\n" +
  "    let controlLib = XplLibHelper.loadLib(viewModel.controlLib || '/nop/web/xlib/control.xlib');\n" +
  "    let bizObjName = viewModel.bizObjName;\n" +
  "    let i18nRoot = objMeta?.['i18n:root'] || bizObjName;\n" +
  "\n" +
  "\n" +
  "    let listSelection = XuiHelper.getListSelection(gridModel,objMeta);\n" +
  "    let pageSelection = 'total,page,items{ ' + listSelection +' }';\n" +
  "\n" +
  "    const genScope = {listSelection,pageSelection}\n" +
  "</c:script>"

///|
///文本常量 xpl_text_30
let xpl_text_30 : String = "<page xpl:attrs=\"xpl('thisLib:PageDefaultAttrs',pageModel)\" >\n" +
  "\n" +
  "    <c:unit>\n" +
  "        <c:script><![CDATA[\n" +
  "             import io.nop.xui.utils.XuiHelper;\n" +
  "\n" +
  "             let formModel = viewModel.forms.getByKey(pageModel.asideFilterForm);\n" +
  "             const genScope = { formSelection: XuiHelper.getFormSelection(formModel,objMeta) }\n" +
  "        ]]></c:script>\n" +
  "\n" +
  "        <aside xpl:if=\"formModel\" j:list=\"true\">\n" +
  "            <form wrapWithPanel=\"@:false\" target=\"\u{24}{pageModel.table.name || 'crud-grid'}\"\n" +
  "                  xpl:attrs=\"xpl('thisLib:FormDefaultAttrs',formModel)\" name=\"aside\">\n" +
  "                <data xpl:attrs=\"formModel.data\"/>\n" +
  "                <initApi xpl:attrs=\"xpl('thisLib:NormalizeApi',formModel.initApi,genScope)\" xpl:if=\"formModel.initApi\"/>\n" +
  "                <api xpl:attrs=\"xpl('thisLib:NormalizeApi',formModel.api,genScope)\" xpl:if=\"formModel.api\"/>\n" +
  "                <thisLib:GenFormBody formModel=\"\u{24}{formModel}\" objMeta=\"\u{24}{objMeta}\"/>\n" +
  "            </form>\n" +
  "        </aside>\n" +
  "\n" +
  "    </c:unit>\n" +
  "\n" +
  "    <initApi xpl:attrs=\"xpl('thisLib:NormalizeApi',pageModel.initApi,{})\" xpl:if=\"pageModel.initApi\"/>\n" +
  "\n" +
  "    <body>\n" +
  "        <c:include src=\"grid_crud.xpl\"/>\n" +
  "    </body>\n" +
  "\n" +
  "</page>"

///|
///文本常量 xpl_text_31
let xpl_text_31 : String = "<picker valueField=\"id\" labelField=\"\u{24}{objMeta?.displayProp || 'id'}\">\n" +
  "    <c:include src=\"grid_crud.xpl\"/>\n" +
  "</picker>"

///|
///文本常量 xpl_text_32
let xpl_text_32 : String = "<c:unit xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xpl=\"xpl\" xmlns:j=\"j\">\n" +
  "    <c:script><![CDATA[\n" +
  "        import io.nop.xui.utils.XuiHelper;\n" +
  "        const formModel = viewModel.forms.getByKey(pageModel.form);\n" +
  "        \u{24}.notNull(formModel,\"form=\"+pageModel.form+\",view=\"+viewModel.resourcePath());\n" +
  "\n" +
  "        const formSelection = XuiHelper.getFormSelection(formModel,objMeta);\n" +
  "        const formProps =  XuiHelper.getFormProps(formModel,objMeta);\n" +
  "\n" +
  "        let formData = {}\n" +
  "        formProps.forEach(name=>{\n" +
  "            formData[name] = '\u{24}' + name;\n" +
  "        })\n" +
  "\n" +
  "        const api = pageModel.api || formModel.api;\n" +
  "\n" +
  "        const genScope = {formSelection,formProps,formData}\n" +
  "\n" +
  "    ]]></c:script>\n" +
  "\n" +
  "    <page name=\"\u{24}{pageModel.name}\" size=\"\u{24}{formModel.size || xpl('thisLib:GetFormDefaultSize',formModel)}\"\n" +
  "        data=\"\u{24}{pageModel.data}\">\n" +
  "        <title>\u{24}{ ('@i18n:'+i18nRoot+'.forms.'+formModel.id+'.\u{24}title').\u{24}i18n(formModel.title)}</title>\n" +
  "\n" +
  "        <body>\n" +
  "            <form name=\"\u{24}{formModel.id}\" mode=\"\u{24}{formModel.layoutMode || 'horizontal'}\"\n" +
  "                  panelClassName=\"\u{24}{pageModel.panelClassName || formModel.panelClassName}\"\n" +
  "                  redirect=\"\u{24}{pageModel.redirect || formModel.redirect}\"\n" +
  "                  resetAfterSubmit=\"\u{24}{pageModel.resetAfterSubmit ?? pageModel.resetAfterSubmit}\"\n" +
  "                  reload=\"\u{24}{pageModel.reload || formModel.reload}\"\n" +
  "                  xpl:attrs=\"xpl('thisLib:FormDefaultAttrs',formModel)\">\n" +
  "                <data xpl:attrs=\"formModel.data\" xpl:if=\"formModel.data\"/>\n" +
  "\n" +
  "                <initApi xpl:attrs=\"xpl('thisLib:NormalizeApi',pageModel.initApi || formModel.initApi,genScope)\"\n" +
  "                         xpl:if=\"pageModel.initApi || formModel.initApi\"/>\n" +
  "                <api xpl:attrs=\"xpl('thisLib:NormalizeApi',api,genScope)\" xpl:if=\"api\"/>\n" +
  "\n" +
  "                <messages xpl:attrs=\"{...pageModel.messages,...formModel.messages}\" />\n" +
  "\n" +
  "                <asyncApi xpl:attrs=\"xpl('thisLib:NormalizeApi',formModel.asyncApi,genScope)\"\n" +
  "                          xpl:if=\"formModel.asyncApi\"/>\n" +
  "                <initAsyncApi xpl:attrs=\"xpl('thisLib:NormalizeApi',formModel.initAsyncApi,genScope)\"\n" +
  "                              xpl:if=\"formModel.initAsyncApi\" objMeta=\"\u{24}{objMeta}\"/>\n" +
  "\n" +
  "                <thisLib:GenFormBody formModel=\"\u{24}{formModel}\" objMeta=\"\u{24}{objMeta}\"/>\n" +
  "\n" +
  "                <actions j:list=\"true\" xpl:if=\"pageModel.useFormActions and pageModel.actions.size() > 0\">\n" +
  "                    <thisLib:GenActions actions=\"\u{24}{pageModel.actions}\" genScope=\"\u{24}{genScope}\"/>\n" +
  "                </actions>\n" +
  "            </form>\n" +
  "        </body>\n" +
  "\n" +
  "        <actions j:list=\"true\" xpl:if=\"!pageModel.noActions and !pageModel.useFormActions and pageModel.actions?.size() > 0\">\n" +
  "            <thisLib:GenActions actions=\"\u{24}{pageModel.actions}\" genScope=\"\u{24}{genScope}\"/>\n" +
  "        </actions>\n" +
  "\n" +
  "        <actions j:list=\"true\" xpl:if=\"pageModel.noActions\" />\n" +
  "    </page>\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_33
let xpl_text_33 : String = "<page xpl:attrs=\"xpl('thisLib:PageDefaultAttrs',pageModel)\">\n" +
  "    <initApi xpl:attrs=\"xpl('thisLib:NormalizeApi',pageModel.initApi,{})\" xpl:if=\"pageModel.initApi\"/>\n" +
  "\n" +
  "    <body>\n" +
  "        <tabs xpl:attrs=\"xpl('thisLib:TabsDefaultAttrs',pageModel)\">\n" +
  "            <tabs j:list=\"true\">\n" +
  "                <c:for var=\"tabModel\" items=\"\u{24}{pageModel.tabs}\">\n" +
  "                    <_ xpl:attrs=\"xpl('thisLib:TabDefaultAttrs',tabModel)\">\n" +
  "                        <body xpl:attrs=\"xpl('thisLib:LoadPage',tabModel.page || tabModel.name)\"/>\n" +
  "                    </_>\n" +
  "                </c:for>\n" +
  "            </tabs>\n" +
  "        </tabs>\n" +
  "    </body>\n" +
  "</page>"

///|
///文本常量 xpl_text_34
let xpl_text_34 : String = "<wizard xpl:attrs=\"xpl('thisLib:WizardDefaultAttrs',pageModel)\">\n" +
  "    <api xpl:attrs=\"xpl('thisLib:NormalizeApi',pageModel.api,{})\" xpl:if=\"pageModel.api\"/>\n" +
  "\n" +
  "    <initApi xpl:attrs=\"xpl('thisLib:NormalizeApi',pageModel.initApi,{})\" xpl:if=\"pageModel.initApi\"/>\n" +
  "\n" +
  "\n" +
  "    <steps j:list=\"true\">\n" +
  "        <c:for var=\"stepModel\" items=\"\u{24}{pageModel.steps}\">\n" +
  "            <c:script>\n" +
  "                const pageData =  xpl('thisLib:LoadPage',stepModel.page, null);\n" +
  "                pageData.title = stepModel.title\n" +
  "                pageData.type = 'step'\n" +
  "                \u{24}out.appendChild(location(),\"_\",pageData)\n" +
  "            </c:script>\n" +
  "        </c:for>\n" +
  "    </steps>\n" +
  "</wizard>"

///|
///文本常量 xpl_text_35
let xpl_text_35 : String = "<page>\n" +
  "    <title>x</title>\n" +
  "\n" +
  "    <body>\n" +
  "        <c:script>\n" +
  "            let updateProps = [\"a\",\"b\"]\n" +
  "            let visible = null;\n" +
  "        </c:script>\n" +
  "        <form x:extends=\"form.yaml\" name=\"frm\">\n" +
  "            <visibleOn>\u{24}{visible}</visibleOn>\n" +
  "            <api url=\"@mutation:test/id?id=\u{24}{'\u{24}'}{id}\">\n" +
  "                <data>\n" +
  "                    <c:for var=\"prop\" items=\"\u{24}{updateProps}\">\n" +
  "                        <_ j:key=\"\u{24}{prop}\">\u{24}{'\u{24}'}{\u{24}{prop}}</_>\n" +
  "                    </c:for>\n" +
  "                </data>\n" +
  "            </api>\n" +
  "            <body>\n" +
  "                <button x:id=\"a\" label=\"B2\"/>\n" +
  "            </body>\n" +
  "        </form>\n" +
  "    </body>\n" +
  "</page>"

///|
///文本常量 xpl_text_36
let xpl_text_36 : String = "<c:unit xpl:outputMode=\"text\">package \u{24}{objMeta.packageName}._gen;\n" +
  "\n" +
  "    import io.nop.core.resource.component.AbstractComponentModel;\n" +
  "\n" +
  "    public class \u{24}{schema.simpleClassName} extends AbstractComponentModel{\n" +
  "    <c:for var=\"prop\" items=\"\u{24}{schema.props}\">\n" +
  "        <c:choose>\n" +
  "            <when test=\"\u{24}{prop.schema.simpleSet}\">\n" +
  "\n" +
  "            </when>\n" +
  "            <when test=\"\u{24}{prop.schema.simpleValue}\">\n" +
  "                private \u{24}{prop.schema.type} _\u{24}{prop.name};\n" +
  "\n" +
  "                <c:if test=\"\u{24}{prop.description}\">\n" +
  "                    /**\n" +
  "                    * \u{24}{prop.description.\u{24}replace('*/','* /')}\n" +
  "                    */\n" +
  "                </c:if>\n" +
  "                public \u{24}{prop.schema.type} \u{24}{prop.methodGetName}(){\n" +
  "                return _\u{24}{prop.name};\n" +
  "                }\n" +
  "\n" +
  "                public void \u{24}{prop.methodSetName}(\u{24}{prop.schema.type} value){\n" +
  "                checkAllowChange();\n" +
  "                this._\u{24}{prop.name} = value;\n" +
  "                }\n" +
  "            </when>\n" +
  "            <when test=\"\u{24}{prop}\">\n" +
  "\n" +
  "            </when>\n" +
  "        </c:choose>\n" +
  "    </c:for>\n" +
  "    }\n" +
  "</c:unit>"

///|
///文本常量 xpl_text_37
let xpl_text_37 : String = "<c:script>\n" +
  "    let total = 0;\n" +
  "    let i = 1;\n" +
  "    while (i &lt;= 5) {\n" +
  "        total += i;\n" +
  "        i++;\n" +
  "    }\n" +
  "    total * 2\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_38
let xpl_text_38 : String = "<c:script>\n" +
  "let [a, ...rest] = [1, 2, 3];\n" +
  "a + rest.length\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_39
let xpl_text_39 : String = "<c:script>\n" +
  "let {x, y, ...rest} = {x: 1, y: 2, z: 3};\n" +
  "x + y + rest.z\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_40
let xpl_text_40 : String = "<c:script>\n" +
  "'abc'.\u{24}('p')\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_41
let xpl_text_41 : String = "<c:script>\n" +
  "'abc'.\u{24}toInt()\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_42
let xpl_text_42 : String = "<c:script>\n" +
  "let m = {a: 1};\n" +
  "m.b.c\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_43
let xpl_text_43 : String = "<c:script>\n" +
  "\u{24}Math.abs(-3)\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_44
let xpl_text_44 : String = "<c:script>\n" +
  "[1, ...[2, 3]].length\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_45
let xpl_text_45 : String = "<c:script>\n" +
  "let m = {a: 1, b: 2};\n" +
  "m.a + m['b']\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_46
let xpl_text_46 : String = "<c:script>\n" +
  "let m = {a: 1};\n" +
  "m.a = 5;\n" +
  "m.a += 10;\n" +
  "m['a'] *= 2;\n" +
  "m.a\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_47
let xpl_text_47 : String = "<c:script>\n" +
  "(\u{24}scope.x == null) || (\u{24}scope.x != null)\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_48
let xpl_text_48 : String = "<c:script>\n" +
  "import java.lang.StringBuilder;\n" +
  "new StringBuilder(16).length()\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_49
let xpl_text_49 : String = "<c:script>\n" +
  "'a' in {a: 1}\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_50
let xpl_text_50 : String = "<c:script>\n" +
  "-(4) + ~3 + (7 % 3) + (null ?? 5)\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_51
let xpl_text_51 : String = "<c:script>\n" +
  "\u{24}scope.n = \u{24}scope.n + 2;\n" +
  "\u{24}scope.n\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_52
let xpl_text_52 : String = "<c:script>\n" +
  "\u{24}scope.x * 2 + \u{24}scope.x\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_53
let xpl_text_53 : String = "<c:script>\n" +
  "\u{24}scope.n += 3;\n" +
  "\u{24}scope.n\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_54
let xpl_text_54 : String = "<c:script>\n" +
  "let a = 6;\n" +
  "a++;\n" +
  "a--;\n" +
  "a += 3;\n" +
  "a *= 2;\n" +
  "a\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_55
let xpl_text_55 : String = "<c:script>\n" +
  "'12'.\u{24}toInt() + 1\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_56
let xpl_text_56 : String = "<c:script>\n" +
  "import java.util.Date;\n" +
  "\u{24}scope.d instanceof Date\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_57
let xpl_text_57 : String = "<c:script>\n" + "typeof 3\n" + "</c:script>\n" + ""

///|
///文本常量 xpl_text_58
let xpl_text_58 : String = "<c:script>\n" +
  "let s=0; for(let i=0;i&lt;5;i++){ if(i==2) continue; if(i==4) break; s=s+i }; s\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_59
let xpl_text_59 : String = "<c:script>\n" +
  "let s=''; for(let k in {a:1,b:2}){ s=s+k }; s\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_60
let xpl_text_60 : String = "<c:script>\n" +
  "let i=0; let s=0; while(i&lt;4){ s=s+i; i++ }; do { s=s+100; i++ } while(i&lt;1); s\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_61
let xpl_text_61 : String = "<c:script>\n" +
  "let x=2; let r=0; switch(x){case 1: {r=10} case 2: {r=20} default: {r=30}}; r\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_62
let xpl_text_62 : String = "<c:script>\n" +
  "function f(){ return 'x'.charAt(9) } f()\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_63
let xpl_text_63 : String = "<c:script>\n" +
  "throw 'boom'\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_64
let xpl_text_64 : String = "<c:script>\n" +
  "let f = x => x + 8; f(1)\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_65
let xpl_text_65 : String = "<c:script>\n" +
  "let x = 1; let inc = () => { x = x + 1 }; inc(); inc(); x\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_66
let xpl_text_66 : String = "<c:script>\n" +
  "function f(a){return a*2} f(1)+f(2)\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_67
let xpl_text_67 : String = "<c:collect outputMode='node'><a x='1'>t</a></c:collect>\n" +
  ""

///|
///文本常量 xpl_text_68
let xpl_text_68 : String = "<c:collect outputMode='sql'>select \u{24}{1}</c:collect>\n" +
  ""

///|
///文本常量 xpl_text_69
let xpl_text_69 : String = "<c:collect outputMode='text'>a\u{24}{1+2}c</c:collect>\n" +
  ""

///|
///文本常量 xpl_text_70
let xpl_text_70 : String = "<a x='1'/>\n" + ""

///|
///文本常量 xpl_text_71
let xpl_text_71 : String = "<a x='1'><b>t</b></a>\n" + ""

///|
///文本常量 xpl_text_72
let xpl_text_72 : String = "<c:for var='v' items='\u{24}{[1,2]}'>a\u{24}{v}</c:for>\n" +
  ""

///|
///文本常量 xpl_text_73
let xpl_text_73 : String = "<div a='1' xpl:attrs='cnt'>x</div>\n" + ""

///|
///文本常量 xpl_text_74
let xpl_text_74 : String = "<div a='1' b='\u{24}{2+3}'>x</div>\n" + ""

///|
///文本常量 xpl_text_75
let xpl_text_75 : String = "<c:script>\n" + "1 + 2 * 3\n" + "</c:script>\n" + ""

///|
///文本常量 xpl_text_76
let xpl_text_76 : String = "<c:script>\n" +
  "'a' + 'b' + '!'\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_77
let xpl_text_77 : String = "<c:script>\n" +
  "let a = 3;\n" +
  "a > 2 &amp;&amp; 'v' + a == 'v3'\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_78
let xpl_text_78 : String = "<c:script>\n" + "2 &lt; 3\n" + "</c:script>\n" + ""

///|
///文本常量 xpl_text_79
let xpl_text_79 : String = "<c:script>\n" +
  "'x'.charAt(9)\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_80
let xpl_text_80 : String = "<c:script>\n" + "3\n" + "</c:script>\n" + ""

///|
///文本常量 xpl_text_81
let xpl_text_81 : String = "<c:script>\n" + "'xlang'\n" + "</c:script>\n" + ""

///|
///文本常量 xpl_text_82
let xpl_text_82 : String = "<c:script>\n" +
  "true &amp;&amp; 1 &lt; 2 || false\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_83
let xpl_text_83 : String = "<c:script>\n" +
  "'hello'.toUpperCase()\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_84
let xpl_text_84 : String = "<c:script>\n" +
  "assign('result', 1 + 2)\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_85
let xpl_text_85 : String = "<c:script>\n" +
  "let x = 5;\n" +
  "x * 2 + 1\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_86
let xpl_text_86 : String = "<c:script>\n" +
  "    throw 'e2e-boom'\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_87
let xpl_text_87 : String = "<c:script>\n" +
  "    let a = 3;\n" +
  "    let b = 4;\n" +
  "    a * b + 1\n" +
  "</c:script>\n" +
  ""

///|
///文本常量 xpl_text_88
let xpl_text_88 : String = "<c:unit>\n" +
  "    <c:script>let name = 'xlang';</c:script>\n" +
  "    hello \u{24}{name}! value=\u{24}{6 * 7} end\n" +
  "</c:unit>\n" +
  ""

///|
///文本常量 xpl_text_89
let xpl_text_89 : String = "<c:script>\n" +
  "    import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "    let includedVar = 1;\n" +
  "</c:script>"

///|
///文本常量 xpl_text_90
let xpl_text_90 : String = "<c:unit>\n" + "    <div/>\n" + "</c:unit>"

///|
///文本常量 xpl_text_91
let xpl_text_91 : String = "<workflow>\n" +
  "    <c:script><![CDATA[\n" +
  "        const startNode = flow.startNode;\n" +
  "        const nodes = [];\n" +
  "        function collect_node(node){\n" +
  "           nodes.push(node);\n" +
  "           if(node.childNode){\n" +
  "              collect_node(node.childNode);\n" +
  "           }else if(node.conditionNodes){\n" +
  "              node.conditionNodes.forEach(n => {\n" +
  "                 if(n.childNode)\n" +
  "                    collect_node(n.childNode);\n" +
  "              });\n" +
  "           }\n" +
  "        }\n" +
  "        collect_node(startNode);\n" +
  "    ]]></c:script>\n" +
  "\n" +
  "    <steps>\n" +
  "        <c:for var=\"node\" items=\"\u{24}{nodes}\">\n" +
  "            <step name=\"\u{24}{node.name}\" displayName=\"\u{24}{node.displayName}\" specialType=\"\u{24}{node.nodeKind}\">\n" +
  "\n" +
  "            </step>\n" +
  "        </c:for>\n" +
  "    </steps>\n" +
  "</workflow>"

///|
///文本常量 xpl_text_92
let xpl_text_92 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "    <c:script><![CDATA[\n" +
  "        import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "\n" +
  "        const model = ResourceComponentManager.instance().loadComponentModel(modelPath);\n" +
  "\n" +
  "        function normalizeName(name){\n" +
  "            return name.\u{24}replace('-','_').\u{24}replace('.','_')\n" +
  "        }\n" +
  "    ]]></c:script>\n" +
  "\n" +
  "    import {createElement as h, Fragment} from 'react'\n" +
  "\n" +
  "    <c:for var=\"importModel\" items=\"\u{24}{model.imports}\">\n" +
  "        import { \u{24}{importModel.name} as \u{24}{importModel.as} } from '\u{24}{importModel.from}';\n" +
  "    </c:for>\n" +
  "\n" +
  "    <c:for var=\"nodeModel\" items=\"\u{24}{model.nodes}\">\n" +
  "        <c:if test=\"\u{24}{nodeModel.template}\">\n" +
  "            function Node_\u{24}{normalizeName(nodeModel.name)}(props){\n" +
  "                const {node, material, parent, index,t,editable} = props;\n" +
  "                <c:script>\n" +
  "                    import io.nop.xui.vue.VueTemplateHelper;\n" +
  "\n" +
  "                    const tplNode = nodeModel.template;\n" +
  "                </c:script>\n" +
  "               return \u{24}{tplNode.toReact()}\n" +
  "            }\n" +
  "        </c:if>\n" +
  "    </c:for>\n" +
  "\n" +
  "    <c:for var=\"nodeModel\" items=\"\u{24}{model.nodes}\">\n" +
  "        <c:if test=\"\u{24}{!nodeModel.template and nodeModel.base}\">\n" +
  "            const Node_\u{24}{normalizeName(nodeModel.name)} = Node_\u{24}{normalizeName(nodeModel.base)}\n" +
  "        </c:if>\n" +
  "    </c:for>\n" +
  "\n" +
  "    const NODE_COMPONENTS = {\n" +
  "        <c:for var=\"nodeModel\" items=\"\u{24}{model.nodes}\">\n" +
  "        <c:if test=\"\u{24}{nodeModel.template or nodeModel.base}\">\n" +
  "            \"\u{24}{normalizeName(nodeModel.name)}\": Node_\u{24}{normalizeName(nodeModel.name)},\n" +
  "        </c:if>\n" +
  "    </c:for>\n" +
  "    }\n" +
  "</c:unit>"

///|
///文本常量 xpl_text_93
let xpl_text_93 : String = "<c:unit>\n" +
  "    <c:script><![CDATA[\n" +
  "        import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "        import io.nop.xlang.xpl.xlib.XplLibHelper;\n" +
  "\n" +
  "        const model = ResourceComponentManager.instance().loadComponentModel(modelPath);\n" +
  "        let controlLib = XplLibHelper.loadLib('/nop/web/xlib/control.xlib');\n" +
  "        let bizObjName = 'NopWfDefinition'\n" +
  "        let i18nRoot = bizObjName\n" +
  "        let fixedProps = null;\n" +
  "    ]]></c:script>\n" +
  "    <c:import from=\"/nop/web/xlib/web.xlib\" />\n" +
  "\n" +
  "    <page title=\"@i18n:common.flowDesigner\" bodyClassName=\"flex overflow-auto\">\n" +
  "        <body>\n" +
  "            <nop-flow-editor name=\"dingflow-editor\" componentLib=\"/nop/wf/designer/dingflow.lib.js\" enabled=\"@:true\">\n" +
  "                <flowEditorSchema>\n" +
  "                    <editForms>\n" +
  "                        <c:for var=\"form\" items=\"\u{24}{model.forms}\" >\n" +
  "                            <form name=\"editForm-\u{24}{form.id}\" j:key=\"\u{24}{form.id}\"  panelClassName=\"nop-full\"\n" +
  "                                  preventEnterSubmit=\"@:true\">\n" +
  "                                <web:GenFormBody formModel=\"\u{24}{form}\" objMeta=\"\u{24}{null}\" />\n" +
  "                            </form>\n" +
  "                        </c:for>\n" +
  "                    </editForms>\n" +
  "                </flowEditorSchema>\n" +
  "\n" +
  "                <body>\n" +
  "                    <nop-flow-editor-canvas />\n" +
  "                </body>\n" +
  "            </nop-flow-editor>\n" +
  "        </body>\n" +
  "    </page>\n" +
  "</c:unit>"

///|
///文本常量 xpl_text_94
let xpl_text_94 : String = "<c:unit xpl:outputMode=\"text\">\n" +
  "\n" +
  "</c:unit>"

///|
/// `xpl` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn xpl_corpus_items() -> Array[XplCorpusItem] {
  [
    {
      path: "nop-frontend-support/nop-web-page/src/main/resources/_vfs/nop/web/xlib/ofd-gen/impl_GenerateCss.xpl",
      rel_path: "nop/web/xlib/ofd-gen/impl_GenerateCss.xpl",
      sha256: "19c604576a117d36fa3900ed56faf0e5469d28939369fdfcb16f095316d425df",
      text: xpl_text_0,
    },
    {
      path: "nop-frontend-support/nop-web-page/src/main/resources/_vfs/nop/web/xlib/ofd-gen/impl_GenerateForm.xpl",
      rel_path: "nop/web/xlib/ofd-gen/impl_GenerateForm.xpl",
      sha256: "13d181c799faa61ee287304fd560c558e48bf2039c54676071baa0706aef72bb",
      text: xpl_text_1,
    },
    {
      path: "nop-frontend-support/nop-web-page/src/main/resources/_vfs/nop/web/xlib/ofd-gen/impl_GenerateJs.xpl",
      rel_path: "nop/web/xlib/ofd-gen/impl_GenerateJs.xpl",
      sha256: "bc4cec6ac216c84ddc264c4c35d1ba5e201acdf71917f3bb937c5137a9a13d2d",
      text: xpl_text_2,
    },
    {
      path: "nop-frontend-support/nop-web-page/src/main/resources/_vfs/nop/web/xlib/ofd-gen/impl_GenerateSchema.xpl",
      rel_path: "nop/web/xlib/ofd-gen/impl_GenerateSchema.xpl",
      sha256: "13d181c799faa61ee287304fd560c558e48bf2039c54676071baa0706aef72bb",
      text: xpl_text_3,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/container_crud.xpl",
      rel_path: "nop/web/xlib/flux-web/container_crud.xpl",
      sha256: "4a91760b899cec4fdcbf8c229d92281cad86a80bf53d95d428fafc1e40395bb9",
      text: xpl_text_4,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/container_group.xpl",
      rel_path: "nop/web/xlib/flux-web/container_group.xpl",
      sha256: "777def83858da40e03fcabfa9bf9ad6496a7db24607ded4efd9b5129f2fcda47",
      text: xpl_text_5,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/container_simple.xpl",
      rel_path: "nop/web/xlib/flux-web/container_simple.xpl",
      sha256: "48f6a3ac34bfe6d482787a35c9d494102bffaf240792779a0c5ee75fbb7dcf17",
      text: xpl_text_6,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/container_tabs.xpl",
      rel_path: "nop/web/xlib/flux-web/container_tabs.xpl",
      sha256: "76ed102df7dceba06dceb9627b407a6a25f581d0eaf32db3509bdbbc91d3596b",
      text: xpl_text_7,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/container_wizard.xpl",
      rel_path: "nop/web/xlib/flux-web/container_wizard.xpl",
      sha256: "e56ac4ecb8c4434d596fea2b0427a54c68388c94e1137b5e269a7c58fde8782c",
      text: xpl_text_8,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/grid_crud.xpl",
      rel_path: "nop/web/xlib/flux-web/grid_crud.xpl",
      sha256: "f2c3a501627cfe56ec7bd001f99af3d470af0b18308407d116ec7125b60f9ae6",
      text: xpl_text_9,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/impl_GenForm.xpl",
      rel_path: "nop/web/xlib/flux-web/impl_GenForm.xpl",
      sha256: "2388d221e707ed82afa11219def078d2141104fcaff7d54b1d455794a4be3b74",
      text: xpl_text_10,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/impl_GenGrid.xpl",
      rel_path: "nop/web/xlib/flux-web/impl_GenGrid.xpl",
      sha256: "3068bffc804a7528f411f1e224b2c71a18d4f01bb8d24a7413f053f0c998b630",
      text: xpl_text_11,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/impl_GenPage.xpl",
      rel_path: "nop/web/xlib/flux-web/impl_GenPage.xpl",
      sha256: "7e085e90f309948af1c1c24f7d66584001b0bfd2a1e4843adb61b480fc595e17",
      text: xpl_text_12,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/init_grid_gen_scope.xpl",
      rel_path: "nop/web/xlib/flux-web/init_grid_gen_scope.xpl",
      sha256: "23ecaf53c47aac34eb744c563f82af59aababdc5938251f2ccd41c25fbc7c8fa",
      text: xpl_text_13,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/page_complex.xpl",
      rel_path: "nop/web/xlib/flux-web/page_complex.xpl",
      sha256: "4688914f1c7c1ff25de7a35817bfb1aa9c7facf271065052450a23acfb9f0379",
      text: xpl_text_14,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/page_crud.xpl",
      rel_path: "nop/web/xlib/flux-web/page_crud.xpl",
      sha256: "4f855483a150ec6ce56228add08654e8087453682f5f27462a02d3d5d0a62c46",
      text: xpl_text_15,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/page_embed.xpl",
      rel_path: "nop/web/xlib/flux-web/page_embed.xpl",
      sha256: "742076a3304be19d4a28d5c8212912d962717488a1e063fbe0db7daddc6f67e3",
      text: xpl_text_16,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/page_group.xpl",
      rel_path: "nop/web/xlib/flux-web/page_group.xpl",
      sha256: "d2808d2ab7ffa7aefe500366bf32434b067e1a06ca71ac3cc33275437d88081c",
      text: xpl_text_17,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/page_picker.xpl",
      rel_path: "nop/web/xlib/flux-web/page_picker.xpl",
      sha256: "c9c4a4ae2e13e9b7cb89206e6a93d979d740ba714bc8df8a736e8f9a0ed87d06",
      text: xpl_text_18,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/page_simple.xpl",
      rel_path: "nop/web/xlib/flux-web/page_simple.xpl",
      sha256: "1e143c542aa5d70131c0f0e78462a361bf26957675a58927ea886d598acfc861",
      text: xpl_text_19,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/page_tabs.xpl",
      rel_path: "nop/web/xlib/flux-web/page_tabs.xpl",
      sha256: "fda6163c936163f7031fea9aa91024d2c0d3de9da7ec4c75c4f64668854cb1f8",
      text: xpl_text_20,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web/page_wizard.xpl",
      rel_path: "nop/web/xlib/flux-web/page_wizard.xpl",
      sha256: "49665ca02f5afa8c2ebc29bc2cae595b16df5b27e7b91f78f6fe112163c6c084",
      text: xpl_text_21,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/std/impl_GenValidator.xpl",
      rel_path: "nop/web/xlib/std/impl_GenValidator.xpl",
      sha256: "b7d49e149ad51f228546133662d690fa0488ec124685a94b2bb33056132e9416",
      text: xpl_text_22,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/view-gen/impl_GenFromMeta.xpl",
      rel_path: "nop/web/xlib/view-gen/impl_GenFromMeta.xpl",
      sha256: "6ccda6c6b99cc0bf273a60ecbb53c11417d04496b7e0a87ba70981e6a92552ec",
      text: xpl_text_23,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/web/grid_crud.xpl",
      rel_path: "nop/web/xlib/web/grid_crud.xpl",
      sha256: "06b1c409da0860d571b49f789ba27ea384a807674984476e5df624821114a800",
      text: xpl_text_24,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/web/impl_GenForm.xpl",
      rel_path: "nop/web/xlib/web/impl_GenForm.xpl",
      sha256: "74f84dff5f2b6f432370becd72d0eaeb51c3b89a239bfa6196a4f6fee6ec0a9a",
      text: xpl_text_25,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/web/impl_GenGrid.xpl",
      rel_path: "nop/web/xlib/web/impl_GenGrid.xpl",
      sha256: "8cc8ed97c84c7857aab38bd590b706624df992b649f14d5e691f9af7a68d8f32",
      text: xpl_text_26,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/web/impl_GenPage.xpl",
      rel_path: "nop/web/xlib/web/impl_GenPage.xpl",
      sha256: "2f1314d69c072ed0bd2bed1709ee1489cc9df67a78ef8b75b25486d9ff9e5ef5",
      text: xpl_text_27,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/web/impl_flux_mode.xpl",
      rel_path: "nop/web/xlib/web/impl_flux_mode.xpl",
      sha256: "380d52bde5439fa5ed0889a48220bd05c747bfb54ae66c40041019eef9738124",
      text: xpl_text_28,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/web/init_grid_gen_scope.xpl",
      rel_path: "nop/web/xlib/web/init_grid_gen_scope.xpl",
      sha256: "2cc177fd09b3fd728e5f2006113340a05c1a3ff16e7f70a46986db18a95b1754",
      text: xpl_text_29,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/web/page_crud.xpl",
      rel_path: "nop/web/xlib/web/page_crud.xpl",
      sha256: "4b4ed7b8040d99d530a6041a5cbbe565f5bb45466385d188e14d726d8563d7b4",
      text: xpl_text_30,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/web/page_picker.xpl",
      rel_path: "nop/web/xlib/web/page_picker.xpl",
      sha256: "bf2e32672d54911970796ad09bad436eccb9c38a43584880e3fc8f5f94b552d7",
      text: xpl_text_31,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/web/page_simple.xpl",
      rel_path: "nop/web/xlib/web/page_simple.xpl",
      sha256: "996136f258323e371d4ee85bbbb5276243974aade90900a8065a937698446d72",
      text: xpl_text_32,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/web/page_tabs.xpl",
      rel_path: "nop/web/xlib/web/page_tabs.xpl",
      sha256: "498d9751a6646f510807d4415b2e98c9b05a638f3d671f58c5d5574b1685655c",
      text: xpl_text_33,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/web/page_wizard.xpl",
      rel_path: "nop/web/xlib/web/page_wizard.xpl",
      sha256: "96e587177a776c0ccfdd4aa4dd57531561231df51bc113751dc4a44ddab5f8e4",
      text: xpl_text_34,
    },
    {
      path: "nop-frontend-support/nop-web/src/test/resources/_vfs/nop/test/pages/gen-page.xpl",
      rel_path: "nop/test/pages/gen-page.xpl",
      sha256: "85267a2fdd441764219d5e3905ef2a8e66c2f73c19b61963c4fb23ba89f908a4",
      text: xpl_text_35,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/xdsl/@lib/GenSchemaClass/impl_GenSchemaClass.xpl",
      rel_path: "nop/templates/xdsl/@lib/GenSchemaClass/impl_GenSchemaClass.xpl",
      sha256: "edbfe523d55e6f00becf0755a4a5933a7ec4d3f563c0071a73f1018307798469",
      text: xpl_text_36,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/control.xpl",
      rel_path: "test/xlang/e2e/control.xpl",
      sha256: "fc2d772c7749955c09a1b8c4835b6b01fd173e1b59bd4872d055fd6b68858629",
      text: xpl_text_37,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/binding-array.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/binding-array.xpl",
      sha256: "3467d03467d13d9f326267e0c242be12aa5f1b8b31e56dace3fad21de0d4350c",
      text: xpl_text_38,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/binding-object.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/binding-object.xpl",
      sha256: "320314463e80954b2df19d2cbaff7c896705ad6a8d906e1d12504a920e8caea4",
      text: xpl_text_39,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/debug-call.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/debug-call.xpl",
      sha256: "13ab22f834c683c4e45c480e52c9f5f79a3ae75d2b3604a2606e41a60e8989a2",
      text: xpl_text_40,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/exception-convert.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/exception-convert.xpl",
      sha256: "ace4446d84d2514331a13e8c625ad7f54e7ec951d99f8a6b6bb8778d87f6fdcd",
      text: xpl_text_41,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/exception-prop.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/exception-prop.xpl",
      sha256: "3d62fdd59bd8f8fe8fa5eb1005bb4ab2be66a864227f22d1f7dabc17cf1b7d80",
      text: xpl_text_42,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/global-var.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/global-var.xpl",
      sha256: "9a69eef82db12c1ed09b65493b399d08833eb540e704334718253ca7386193a8",
      text: xpl_text_43,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/list-spread.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/list-spread.xpl",
      sha256: "f1f72d570ab928ee77f0d0b17c3864825dbdeac5eb39d15c53edd6131f1a8752",
      text: xpl_text_44,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/map-access.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/map-access.xpl",
      sha256: "08d18cee865c4b8641e97b2e94c7f5ea5deae94fd2ddf0491c7232f5b3cd99dd",
      text: xpl_text_45,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/map-write.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/map-write.xpl",
      sha256: "ca1c63a4c68a643328a4de6aff45b59b143926f1569421087a92953e201dfe8b",
      text: xpl_text_46,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/null-checks.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/null-checks.xpl",
      sha256: "82e7c0969e78c3d87dae99ba78b7274ce35de74587ef58bc24f8369269da1d1d",
      text: xpl_text_47,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/obj-new.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/obj-new.xpl",
      sha256: "3f75cd1b5407297bb46a3145411c6f90f5f26ad1c3ab8cb8791f72fe4aa86649",
      text: xpl_text_48,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/prop-in.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/prop-in.xpl",
      sha256: "af81a79a49b483ebb91a76857c4e0c246e5f721da3de6d8e3d4a29b5870f2887",
      text: xpl_text_49,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/residual-ops.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/residual-ops.xpl",
      sha256: "911d9efa5b565d3a9bb33d310ed686d0067968e2f06ad77f260101f5bd136361",
      text: xpl_text_50,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/scope-assign.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/scope-assign.xpl",
      sha256: "1abb5bb5085695ee2bfbed1023e6f07a6083c4550a44af895055a51913b26e54",
      text: xpl_text_51,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/scope-chain.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/scope-chain.xpl",
      sha256: "ae8a8a716668a1ed51154145904bd0508bd99218c578b660bdf176e3582aedbe",
      text: xpl_text_52,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/scope-self-assign.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/scope-self-assign.xpl",
      sha256: "a3165d88ced944ecef425e3c463aad354cc77ce171bfaf5bd29769124eed8d7a",
      text: xpl_text_53,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/slot-write.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/slot-write.xpl",
      sha256: "2914caf8d5092f7a3eaa7b9d18d7c3260e50ceb442b9724c0ab83e2108879706",
      text: xpl_text_54,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/type-convert.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/type-convert.xpl",
      sha256: "aa3dd098f9e8b0481b195e6102a07096243d3cce9d989afd50d6c326bf1f39e8",
      text: xpl_text_55,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/type-instanceof.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/type-instanceof.xpl",
      sha256: "5cb449033270acd0a494bb0ba45bcf359b50e3a7332ac4bd7fe339603f5bc1b0",
      text: xpl_text_56,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-a/typeof.xpl",
      rel_path: "test/xlang/e2e/corpus/static-a/typeof.xpl",
      sha256: "763c3e5b3356819e61181ff124157802f00f583d14f92a083e6c31d6906cfc28",
      text: xpl_text_57,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/ctrl-for-break-continue.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/ctrl-for-break-continue.xpl",
      sha256: "8067b042f22e68ef98c501cd7c9b006e15a361b0331030176e2e2569f05f0766",
      text: xpl_text_58,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/ctrl-forin.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/ctrl-forin.xpl",
      sha256: "0546bb05b8571ea1ae0d5bc4ffabc94d8a2773626d31878755d419daaf79c537",
      text: xpl_text_59,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/ctrl-loops.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/ctrl-loops.xpl",
      sha256: "7b2995ea5e0d98fae499e097191defebd233d70edf409db59e6a792da63bde69",
      text: xpl_text_60,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/ctrl-switch.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/ctrl-switch.xpl",
      sha256: "52ae2881f8e450a477664b64569878c4783f28fc41cf985dd5a2c9ae5e346f38",
      text: xpl_text_61,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/exception-fn-throw.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/exception-fn-throw.xpl",
      sha256: "78b77f53925c78618e0376eb50f98db6a0a05c255a8d8248093fa704479a872c",
      text: xpl_text_62,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/exception-throw.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/exception-throw.xpl",
      sha256: "424095c7eb178e138302f12f9d83c301a9a225e2f24e10ff06beebbadfcaafa1",
      text: xpl_text_63,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/fn-arrow-call.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/fn-arrow-call.xpl",
      sha256: "74aff243192b878bde5646721ddb77cdcacfd427317131f8f69c694dff5b8b9f",
      text: xpl_text_64,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/fn-closure-cell.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/fn-closure-cell.xpl",
      sha256: "388da1778ca3c9209425f8383422ae709fbd98b35a15d5f8028d68a4cf556898",
      text: xpl_text_65,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/fn-local-call.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/fn-local-call.xpl",
      sha256: "52c4fee6ceb8776963ece843a54f42d0944aa6f85cd832d8ec5a19bc0f846eb7",
      text: xpl_text_66,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/tpl-collect-node.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/tpl-collect-node.xpl",
      sha256: "3d48d61076ed6c9b815c34360e0e4893563bbe122aa4825f1f692cbb0542c28d",
      text: xpl_text_67,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/tpl-collect-sql.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/tpl-collect-sql.xpl",
      sha256: "bbdae92849e6784806a5c009fc68a3f305a368f8d378d0850c62dcba742bf837",
      text: xpl_text_68,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/tpl-collect-text.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/tpl-collect-text.xpl",
      sha256: "4697cf72145d37500a97cd0ced7f07cf5ebb954035ddf1c0acd256cd59630646",
      text: xpl_text_69,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/tpl-node-simple.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/tpl-node-simple.xpl",
      sha256: "3bf8903656ca7f309c06cd7ee881585791867bc2568eb7c3ede8ff6616702e0e",
      text: xpl_text_70,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/tpl-node.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/tpl-node.xpl",
      sha256: "0e0275131959270c85053431dbd8db64e0ae9e4f0a8fd962d1c99b349c9a8703",
      text: xpl_text_71,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/tpl-text.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/tpl-text.xpl",
      sha256: "99585c11cbef8ad2cf7380fd6138a1e18df3a99322b2d7f317e0000b28e4039f",
      text: xpl_text_72,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/tpl-xml-extattrs.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/tpl-xml-extattrs.xpl",
      sha256: "e449e22716ded2f2aaebf91cfdd718732e23e89b26914036006f92917d7213ad",
      text: xpl_text_73,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static-b/tpl-xml.xpl",
      rel_path: "test/xlang/e2e/corpus/static-b/tpl-xml.xpl",
      sha256: "a81d3907e567f3dca9a52f7806e6f2ef499807b41ce21df79ee2cc01f50d5f8c",
      text: xpl_text_74,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static/arith-plus.xpl",
      rel_path: "test/xlang/e2e/corpus/static/arith-plus.xpl",
      sha256: "a8f29dc55895e1424ed75e44c5e8caf31d85faf358392dd1a9645881a1c94d80",
      text: xpl_text_75,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static/arith-string-concat.xpl",
      rel_path: "test/xlang/e2e/corpus/static/arith-string-concat.xpl",
      sha256: "5d57311f5273a4f46d248ee060a5a6a71516bc7e04481774853f1e6b424f2cab",
      text: xpl_text_76,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static/combo.xpl",
      rel_path: "test/xlang/e2e/corpus/static/combo.xpl",
      sha256: "abf9f72252e0e1cb54791fe1755c19c65c76905ee073301056c29452628d0f90",
      text: xpl_text_77,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static/compare-lt.xpl",
      rel_path: "test/xlang/e2e/corpus/static/compare-lt.xpl",
      sha256: "c34e2067584dbee132511ac505f6009cf28d17a71bb629d8416dd2eefed003b5",
      text: xpl_text_78,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static/exception-method.xpl",
      rel_path: "test/xlang/e2e/corpus/static/exception-method.xpl",
      sha256: "dbb7e6a1812b495ef59a9dc4509353de0f73309bdad9f14ff8019fbad9e4a5a2",
      text: xpl_text_79,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static/literal-int.xpl",
      rel_path: "test/xlang/e2e/corpus/static/literal-int.xpl",
      sha256: "4acd4dda4efa25e7aff559320f8c013d76c1f726a196f21217204d09f57f029c",
      text: xpl_text_80,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static/literal-string.xpl",
      rel_path: "test/xlang/e2e/corpus/static/literal-string.xpl",
      sha256: "5b71ccd1318145f2a6a12ab235b861fb1f94aebe56c41f0a04f38c34ba9109b3",
      text: xpl_text_81,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static/logic-and-or.xpl",
      rel_path: "test/xlang/e2e/corpus/static/logic-and-or.xpl",
      sha256: "b64b813b308ba241eb42995a8cd2eb7d755d4ee261dbb42b65d3735b80bf3121",
      text: xpl_text_82,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static/method-instance.xpl",
      rel_path: "test/xlang/e2e/corpus/static/method-instance.xpl",
      sha256: "11baee87d74924f8b8ba9c782bd06ac96712b5981f8f1c0a582154c70d613b13",
      text: xpl_text_83,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static/method-static-side-effect.xpl",
      rel_path: "test/xlang/e2e/corpus/static/method-static-side-effect.xpl",
      sha256: "ade9696952fcec0b0617867ddc28d32bb8154dd61b45d86585283a6f661a3389",
      text: xpl_text_84,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/corpus/static/slot-identifier.xpl",
      rel_path: "test/xlang/e2e/corpus/static/slot-identifier.xpl",
      sha256: "ec2b2ee82f9845956533428e649e3ab778ddfb9b0de126b4e848acd8d1f9072a",
      text: xpl_text_85,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/exception.xpl",
      rel_path: "test/xlang/e2e/exception.xpl",
      sha256: "b96972b2f1eae1931f8774aaef5adc129c8602bac18ed9b6ced391f5f6f26339",
      text: xpl_text_86,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/expr.xpl",
      rel_path: "test/xlang/e2e/expr.xpl",
      sha256: "7867a08db4712b9cb9fc287130f310446234f55cfded6c9c7fc396db7a24e445",
      text: xpl_text_87,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/template.xpl",
      rel_path: "test/xlang/e2e/template.xpl",
      sha256: "bb052c29b22cd3c0876fbb7f1e1c7efa5b7e7c4fb439cd77a5eeddceac14aeb3",
      text: xpl_text_88,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/script.xpl",
      rel_path: "test/script.xpl",
      sha256: "97111c8148748fdb53e1e8cd453300aa46926d18b5f469d81c2dc4452bd775eb",
      text: xpl_text_89,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/test.xpl",
      rel_path: "test/test.xpl",
      sha256: "34ac0f862c387a10eb386946d6b0211ffe10015921dfc9a5502d9c1b9c0f6f7e",
      text: xpl_text_90,
    },
    {
      path: "nop-wf/nop-wf-core/src/main/resources/_vfs/nop/wf/xlib/dingflow-tran/impl_GenWorkflow.xpl",
      rel_path: "nop/wf/xlib/dingflow-tran/impl_GenWorkflow.xpl",
      sha256: "0caf59d8836267ef5384b04d11920ad18552cffff6587d7d85b25de71f0fa2a0",
      text: xpl_text_91,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/xlib/dingflow-gen/impl_GenComponents.xpl",
      rel_path: "nop/wf/xlib/dingflow-gen/impl_GenComponents.xpl",
      sha256: "ef8c867d0f6eabdf435f08c7d1f0a44f5e02fd57c928dea8060f5fe004e7cd30",
      text: xpl_text_92,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/xlib/dingflow-gen/impl_GenFlowEditorPage.xpl",
      rel_path: "nop/wf/xlib/dingflow-gen/impl_GenFlowEditorPage.xpl",
      sha256: "4e594d39c142aed3e95210267beb9a59cf4069c5a4261d4f7285b835b83a8ba7",
      text: xpl_text_93,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/xlib/dingflow-gen/impl_GenFlowEditorSchema.xpl",
      rel_path: "nop/wf/xlib/dingflow-gen/impl_GenFlowEditorSchema.xpl",
      sha256: "2663f8855287594381a2d70b48f670d3a5bcd1eee66b8d85ee88835980a0a7de",
      text: xpl_text_94,
    },
  ]
}

///|
/// inventory `xpl` family 全量 item 数（total = src + build）。
pub const EXPECTED_XPL_COUNT : Int32 = 190

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_XPL_SRC_COUNT : Int32 = 95

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_XPL_BUILD_COUNT : Int32 = 95
