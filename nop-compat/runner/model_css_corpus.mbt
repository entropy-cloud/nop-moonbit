/// inventory `asset-css` family 全量语料（4 items = src 2 +
/// 构建副本 2（registered carrier，parity WI3 裁决口径：登记不加载）。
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
pub(all) struct CssCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 css_text_0
let css_text_0 : String = "tr\n" +
  "	{mso-height-source:auto;\n" +
  "	mso-ruby-visibility:none;}\n" +
  "col\n" +
  "	{mso-width-source:auto;\n" +
  "	mso-ruby-visibility:none;}\n" +
  "br\n" +
  "	{mso-data-placement:same-cell;}\n" +
  "ruby\n" +
  "	{ruby-align:left;}\n" +
  ".style0\n" +
  "	{mso-number-format:General;\n" +
  "	text-align:general;\n" +
  "	vertical-align:middle;\n" +
  "	white-space:nowrap;\n" +
  "	mso-rotate:0;\n" +
  "	mso-background-source:auto;\n" +
  "	mso-pattern:auto;\n" +
  "	color:black;\n" +
  "	font-size:11.0pt;\n" +
  "	font-weight:400;\n" +
  "	font-style:normal;\n" +
  "	text-decoration:none;\n" +
  "	font-family:����;\n" +
  "	mso-generic-font-family:auto;\n" +
  "	mso-font-charset:134;\n" +
  "	border:none;\n" +
  "	mso-protection:locked visible;\n" +
  "	mso-style-name:����;\n" +
  "	mso-style-id:0;}\n" +
  ".style16\n" +
  "	{color:#0563C1;\n" +
  "	font-size:11.0pt;\n" +
  "	font-weight:400;\n" +
  "	font-style:normal;\n" +
  "	text-decoration:underline;\n" +
  "	text-underline-style:single;\n" +
  "	font-family:����;\n" +
  "	mso-generic-font-family:auto;\n" +
  "	mso-font-charset:134;\n" +
  "	mso-style-name:������;\n" +
  "	mso-style-id:8;}\n" +
  "a:link\n" +
  "	{color:#0563C1;\n" +
  "	font-size:11.0pt;\n" +
  "	font-weight:400;\n" +
  "	font-style:normal;\n" +
  "	text-decoration:underline;\n" +
  "	text-underline-style:single;\n" +
  "	font-family:����;\n" +
  "	mso-generic-font-family:auto;\n" +
  "	mso-font-charset:134;}\n" +
  "a:visited\n" +
  "	{color:#954F72;\n" +
  "	font-size:11.0pt;\n" +
  "	font-weight:400;\n" +
  "	font-style:normal;\n" +
  "	text-decoration:underline;\n" +
  "	text-underline-style:single;\n" +
  "	font-family:����;\n" +
  "	mso-generic-font-family:auto;\n" +
  "	mso-font-charset:134;}\n" +
  "td\n" +
  "	{mso-style-parent:style0;\n" +
  "	padding-top:1px;\n" +
  "	padding-right:1px;\n" +
  "	padding-left:1px;\n" +
  "	mso-ignore:padding;\n" +
  "	color:black;\n" +
  "	font-size:11.0pt;\n" +
  "	font-weight:400;\n" +
  "	font-style:normal;\n" +
  "	text-decoration:none;\n" +
  "	font-family:����;\n" +
  "	mso-generic-font-family:auto;\n" +
  "	mso-font-charset:134;\n" +
  "	mso-number-format:General;\n" +
  "	text-align:general;\n" +
  "	vertical-align:middle;\n" +
  "	border:none;\n" +
  "	mso-background-source:auto;\n" +
  "	mso-pattern:auto;\n" +
  "	mso-protection:locked visible;\n" +
  "	white-space:nowrap;\n" +
  "	mso-rotate:0;}\n" +
  ".xl65\n" +
  "	{mso-style-parent:style0;\n" +
  "	border:.5pt solid windowtext;}\n" +
  ".xl66\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border:.5pt solid windowtext;\n" +
  "	background:#9BC2E6;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl67\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:.5pt solid windowtext;\n" +
  "	background:white;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl68\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:.5pt solid windowtext;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:white;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl69\n" +
  "	{mso-style-parent:style0;\n" +
  "	border:.5pt solid windowtext;\n" +
  "	background:#9BC2E6;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl70\n" +
  "	{mso-style-parent:style16;\n" +
  "	color:#0563C1;\n" +
  "	text-decoration:underline;\n" +
  "	text-underline-style:single;\n" +
  "	border:.5pt solid windowtext;}\n" +
  ".xl71\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border:.5pt solid windowtext;}\n" +
  ".xl72\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border:.5pt solid windowtext;\n" +
  "	background:white;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl73\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:left;\n" +
  "	border:.5pt solid windowtext;}\n" +
  ".xl74\n" +
  "	{mso-style-parent:style0;\n" +
  "	background:#9BC2E6;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl75\n" +
  "	{mso-style-parent:style0;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:.5pt solid windowtext;\n" +
  "	border-bottom:none;\n" +
  "	border-left:.5pt solid windowtext;\n" +
  "	background:#9BC2E6;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl76\n" +
  "	{mso-style-parent:style0;\n" +
  "	border:.5pt solid windowtext;\n" +
  "	background:#BDD7EE;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl77\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:left;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:.5pt solid windowtext;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:white;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl78\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:left;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:.5pt solid windowtext;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;}\n" +
  ".xl79\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:.5pt solid windowtext;\n" +
  "	background:#BDD7EE;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl80\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:.5pt solid windowtext;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:#BDD7EE;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl81\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:#9BC2E6;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl82\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;}\n" +
  ".xl83\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:.5pt solid windowtext;\n" +
  "	background:#FFF2CC;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl84\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:#FFF2CC;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl85\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:.5pt solid windowtext;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:#FFF2CC;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl86\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:white;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl87\n" +
  "	{mso-style-parent:style0;\n" +
  "	color:#DDEBF7;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:.5pt solid windowtext;\n" +
  "	background:white;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl88\n" +
  "	{mso-style-parent:style0;\n" +
  "	color:#DDEBF7;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:.5pt solid windowtext;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:white;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl89\n" +
  "	{mso-style-parent:style0;\n" +
  "	color:#DDEBF7;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:white;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl90\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:#BDD7EE;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl91\n" +
  "	{mso-style-parent:style0;\n" +
  "	color:#DDEBF7;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:.5pt solid windowtext;\n" +
  "	background:#BDD7EE;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl92\n" +
  "	{mso-style-parent:style0;\n" +
  "	color:#DDEBF7;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:.5pt solid windowtext;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:#BDD7EE;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl93\n" +
  "	{mso-style-parent:style0;\n" +
  "	color:#DDEBF7;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:#BDD7EE;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl94\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:left;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:.5pt solid windowtext;}\n" +
  ".xl95\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:left;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;}\n" +
  ".xl96\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:.5pt solid windowtext;\n" +
  "	background:#9BC2E6;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl97\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:.5pt solid windowtext;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:#9BC2E6;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl98\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:.5pt solid windowtext;}\n" +
  ".xl99\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;}\n" +
  ".xl100\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:.5pt solid windowtext;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;}\n" +
  ".xl101\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border:.5pt solid windowtext;\n" +
  "	background:#E2EFDA;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl102\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:.5pt solid windowtext;\n" +
  "	background:#E2EFDA;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl103\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:#E2EFDA;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl104\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:.5pt solid windowtext;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:#E2EFDA;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl105\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:.5pt solid windowtext;\n" +
  "	border-bottom:none;\n" +
  "	border-left:.5pt solid windowtext;\n" +
  "	background:#D9E1F2;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl106\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:center;\n" +
  "	border-top:none;\n" +
  "	border-right:.5pt solid windowtext;\n" +
  "	border-bottom:none;\n" +
  "	border-left:.5pt solid windowtext;\n" +
  "	background:#D9E1F2;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl107\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:left;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:.5pt solid windowtext;\n" +
  "	background:white;\n" +
  "	mso-pattern:black none;}\n" +
  ".xl108\n" +
  "	{mso-style-parent:style0;\n" +
  "	text-align:left;\n" +
  "	border-top:.5pt solid windowtext;\n" +
  "	border-right:none;\n" +
  "	border-bottom:.5pt solid windowtext;\n" +
  "	border-left:none;\n" +
  "	background:white;\n" +
  "	mso-pattern:black none;}\n" +
  ""

///|
///文本常量 css_text_1
let css_text_1 : String = ".start-node, .end-node {\n" +
  "  height: 64px;\n" +
  "  width: 64px;\n" +
  "  border-radius: 50%;\n" +
  "  line-height: 64px;\n" +
  "  color: #fff;\n" +
  "  text-align: center;\n" +
  "}\n" +
  "\n" +
  ".start-node {\n" +
  "  background-color: #338aff;\n" +
  "}\n" +
  "\n" +
  ".end-node {\n" +
  "  background-color: #666;\n" +
  "}\n" +
  "\n" +
  ".other-node, .condition-node {\n" +
  "  width: 224px;\n" +
  "  border-radius: 4px;\n" +
  "  color: #666;\n" +
  "  background: #fff;\n" +
  "  box-shadow: 0 0 8px rgba(0, 0, 0, 0.08);\n" +
  "}\n" +
  "\n" +
  ".other-node {\n" +
  "  height: 118px;\n" +
  "  padding: 16px;\n" +
  "  display: flex;\n" +
  "  flex-direction: column;\n" +
  "}\n" +
  "\n" +
  ".condition-node {\n" +
  "  height: 44px;\n" +
  "  padding: 12px 16px;\n" +
  "}\n" +
  "\n" +
  ".nop-flow-builder{\n" +
  "  width: 100%;\n" +
  "  height: 100%;\n" +
  "}\n" +
  "\n" +
  ".ant-popover-inner-content {\n" +
  "  white-space: nowrap;\n" +
  "}"

///|
/// `asset-css` family 全量 src 文本项表（pin 顺序 = inventory 顺序）。
pub fn css_corpus_items() -> Array[CssCorpusItem] {
  [
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/orm/test-template.orm.files/stylesheet.css",
      rel_path: "nop/report/orm/test-template.orm.files/stylesheet.css",
      sha256: "5aebbeaee8c09bd211e01c72e8f8447ebdf3431cf68a07a0ac4d6bf860c0f753",
      text: css_text_0,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfDefinition/ofd-models.lib.css",
      rel_path: "nop/wf/pages/NopWfDefinition/ofd-models.lib.css",
      sha256: "990fdc696f9e82fbcfd8cd12346d65b01388fca07c17559ca12f0930341248d7",
      text: css_text_1,
    },
  ]
}

///|
/// inventory `asset-css` family 全量 item 数（total = src + build）。
pub const EXPECTED_CSS_COUNT : Int32 = 4

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_CSS_SRC_COUNT : Int32 = 2

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_CSS_BUILD_COUNT : Int32 = 2
