/// inventory `xbiz` family 全量语料（912 items = 456 唯一 relPath × src/target
/// 双路径 1:1 成对，20 上游 module）。nopDir=../nop-entropy-wt/nop-entropy-master
/// （READ-ONLY，pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2，HEAD 7ade1ff65c 祖先
/// 亲验）；逐 item 从 nopDir live 文件原样嵌入（零抽样 §4.5），sha256 与
/// nop-compat/suite/inventories/nop-builtin-models.json 逐位合验（见 bizmodel_wbtest
/// 与 nop-compat/tools/check-xbiz-closure.mjs live-disk 守卫）。MoonBit 测试面无
/// 文件系统：live-load 在执行期由执行者读取并 verbatim 嵌入（本工具链无块字符串
/// 语法，逐行转义拼接承载），哈希守卫承载保真；同 sha 的 src/build 双路径共享同一
/// 文本常量（配对背书=同 sha 判等）。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct CorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|

///|
///文本常量 xbiz_text_0
let xbiz_text_0 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiChannelSession.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_1
let xbiz_text_1 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiChannelSession\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_2
let xbiz_text_2 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiChatRequest.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_3
let xbiz_text_3 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiChatRequest\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_4
let xbiz_text_4 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiChatResponse.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_5
let xbiz_text_5 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiChatResponse\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_6
let xbiz_text_6 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiEvent.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_7
let xbiz_text_7 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiEvent\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_8
let xbiz_text_8 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiGatewayToken.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_9
let xbiz_text_9 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiGatewayToken\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_10
let xbiz_text_10 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiGenFile.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_11
let xbiz_text_11 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiGenFile\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_12
let xbiz_text_12 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiGenFileHistory.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_13
let xbiz_text_13 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiGenFileHistory\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_14
let xbiz_text_14 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiKnowledge.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_15
let xbiz_text_15 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiKnowledge\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_16
let xbiz_text_16 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiModel.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_17
let xbiz_text_17 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiModel\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_18
let xbiz_text_18 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiProject.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_19
let xbiz_text_19 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiProject\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_20
let xbiz_text_20 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiProjectConfig.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_21
let xbiz_text_21 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiProjectConfig\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_22
let xbiz_text_22 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiProjectRule.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_23
let xbiz_text_23 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiProjectRule\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_24
let xbiz_text_24 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiPromptTemplate.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_25
let xbiz_text_25 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiPromptTemplate\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_26
let xbiz_text_26 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiPromptTemplateHistory.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_27
let xbiz_text_27 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiPromptTemplateHistory\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_28
let xbiz_text_28 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiQuotaWallet.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_29
let xbiz_text_29 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiQuotaWallet\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_30
let xbiz_text_30 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiRequirement.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_31
let xbiz_text_31 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiRequirement\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_32
let xbiz_text_32 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiRequirementHistory.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_33
let xbiz_text_33 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiRequirementHistory\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_34
let xbiz_text_34 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiSession.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_35
let xbiz_text_35 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiSession\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_36
let xbiz_text_36 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiSessionContext.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_37
let xbiz_text_37 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiSessionContext\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_38
let xbiz_text_38 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiSessionInput.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_39
let xbiz_text_39 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiSessionInput\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_40
let xbiz_text_40 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiSessionMessage.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_41
let xbiz_text_41 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiSessionMessage\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_42
let xbiz_text_42 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiTestCase.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_43
let xbiz_text_43 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiTestCase\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_44
let xbiz_text_44 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiTestResult.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_45
let xbiz_text_45 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiTestResult\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_46
let xbiz_text_46 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiTodo.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_47
let xbiz_text_47 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiTodo\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_48
let xbiz_text_48 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiUsageAggregate.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_49
let xbiz_text_49 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiUsageAggregate\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_50
let xbiz_text_50 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAiUserAccount.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_51
let xbiz_text_51 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.ai.dao.entity.NopAiUserAccount\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_52
let xbiz_text_52 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthDept.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_53
let xbiz_text_53 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthDept\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_54
let xbiz_text_54 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthEmailCode.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_55
let xbiz_text_55 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthEmailCode\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_56
let xbiz_text_56 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthExtLogin.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_57
let xbiz_text_57 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthExtLogin\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_58
let xbiz_text_58 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthGroup.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_59
let xbiz_text_59 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthGroup\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_60
let xbiz_text_60 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthGroupDept.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_61
let xbiz_text_61 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthGroupDept\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_62
let xbiz_text_62 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthGroupUser.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_63
let xbiz_text_63 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthGroupUser\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_64
let xbiz_text_64 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthLoginAttempt.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_65
let xbiz_text_65 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthLoginAttempt\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_66
let xbiz_text_66 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthMfaChallenge.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_67
let xbiz_text_67 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthMfaChallenge\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_68
let xbiz_text_68 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthMfaCredential.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_69
let xbiz_text_69 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthMfaCredential\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_70
let xbiz_text_70 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthMfaRecoveryCode.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_71
let xbiz_text_71 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthMfaRecoveryCode\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_72
let xbiz_text_72 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthMfaSetting.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_73
let xbiz_text_73 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthMfaSetting\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_74
let xbiz_text_74 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthMfaTrustedDevice.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_75
let xbiz_text_75 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthMfaTrustedDevice\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_76
let xbiz_text_76 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthOpLog.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_77
let xbiz_text_77 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthOpLog\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_78
let xbiz_text_78 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthPosition.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_79
let xbiz_text_79 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthPosition\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_80
let xbiz_text_80 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthRateLimitCounter.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_81
let xbiz_text_81 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthRateLimitCounter\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_82
let xbiz_text_82 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthResource.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_83
let xbiz_text_83 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthResource\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_84
let xbiz_text_84 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthRole.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_85
let xbiz_text_85 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthRole\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_86
let xbiz_text_86 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthRoleDataAuth.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_87
let xbiz_text_87 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthRoleDataAuth\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_88
let xbiz_text_88 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthRoleMfaPolicy.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_89
let xbiz_text_89 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthRoleMfaPolicy\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_90
let xbiz_text_90 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthRoleResource.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_91
let xbiz_text_91 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthRoleResource\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_92
let xbiz_text_92 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthSession.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_93
let xbiz_text_93 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthSession\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_94
let xbiz_text_94 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthSite.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_95
let xbiz_text_95 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthSite\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_96
let xbiz_text_96 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthSmsCode.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_97
let xbiz_text_97 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthSmsCode\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_98
let xbiz_text_98 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthTenant.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_99
let xbiz_text_99 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthTenant\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_100
let xbiz_text_100 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     x:extends=\"_NopAuthUser.xbiz\" xmlns:bo=\"bo\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <query name=\"active_findPage\" x:prototype=\"findPage\">\n" +
  "            <auth permissions=\"NopAuthUser:query|NopAuthUser:findPage\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:import class=\"io.nop.auth.api.AuthApiConstants\" />\n" +
  "\n" +
  "                <bo:DoFindPage query=\"${query}\" selection=\"${selection}\" xpl:lib=\"/nop/biz/xlib/bo.xlib\">\n" +
  "                    <filter>\n" +
  "                        <eq name=\"status\" value=\"${AuthApiConstants.USER_STATUS_ACTIVE}\" />\n" +
  "                    </filter>\n" +
  "                </bo:DoFindPage>\n" +
  "            </source>\n" +
  "        </query>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_101
let xbiz_text_101 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"NopAuthUser.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_102
let xbiz_text_102 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthUser\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_103
let xbiz_text_103 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthUserRole.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_104
let xbiz_text_104 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthUserRole\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_105
let xbiz_text_105 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopAuthUserSubstitution.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_106
let xbiz_text_106 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.auth.dao.entity.NopAuthUserSubstitution\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_107
let xbiz_text_107 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:extends=\"super\" x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:xpl=\"xpl\" xmlns:bo=\"bo\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <mutation name=\"addRoleUsers\">\n" +
  "            <auth roles=\"admin\" />\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_108
let xbiz_text_108 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:extends=\"super\" x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:xpl=\"xpl\" xmlns:bo=\"bo\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <query name=\"findList\">\n" +
  "            <auth roles=\"user\" />\n" +
  "        </query>\n" +
  "\n" +
  "        <mutation name=\"update\">\n" +
  "            <auth roles=\"user\" />\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_109
let xbiz_text_109 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:extends=\"super\" x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:xpl=\"xpl\" xmlns:bo=\"bo\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <query name=\"findFirst\">\n" +
  "           <auth roles=\"user\" />\n" +
  "        </query>\n" +
  "\n" +
  "        <query name=\"findPage\">\n" +
  "        </query>\n" +
  "\n" +
  "        <query name=\"my_findPage\">\n" +
  "            <arg name=\"query\" type=\"io.nop.api.core.beans.query.QueryBean\" />\n" +
  "\n" +
  "            <arg name=\"selection\" type=\"io.nop.api.core.beans.FieldSelectionBean\" kind=\"FieldSelection\"/>\n" +
  "\n" +
  "            <arg name=\"svcCtx\" type=\"io.nop.core.context.IServiceContext\" kind=\"ServiceContext\" />\n" +
  "\n" +
  "            <return type=\"PageBean&lt;io.nop.auth.dao.entity.NopAuthUser>\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <bo:DoFindPage query=\"${query}\" selection=\"${selection}\" xpl:lib=\"/nop/biz/xlib/bo.xlib\">\n" +
  "                    <filter>\n" +
  "                        <eq name=\"status\" value=\"2\"/>\n" +
  "                    </filter>\n" +
  "                </bo:DoFindPage>\n" +
  "            </source>\n" +
  "        </query>\n" +
  "\n" +
  "        <query name=\"testDynamicItem\">\n" +
  "            <arg name=\"id\" type=\"String\" />\n" +
  "            <return>\n" +
  "                <schema x:extends=\"ItemSchema.schema.xml\" />\n" +
  "            </return>\n" +
  "\n" +
  "            <source>\n" +
  "               import io.nop.auth.service.biz.ItemData;\n" +
  "\n" +
  "               const ret = new ItemData();\n" +
  "               ret.name = \"a\";\n" +
  "               ret.rows = [];\n" +
  "               return ret;\n" +
  "            </source>\n" +
  "        </query>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_110
let xbiz_text_110 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     graphql:base=\"crud\" xmlns:graphql=\"graphql\"\n" +
  "     x:extends=\"_NopAuthUser.xbiz\" xmlns:bo=\"bo\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <query name=\"active_findPage2\" x:prototype=\"findPage\">\n" +
  "\n" +
  "            <source>\n" +
  "                <c:import class=\"io.nop.auth.api.AuthApiConstants\" />\n" +
  "\n" +
  "                <bo:DoFindPage query=\"${query}\" selection=\"${selection}\" xpl:lib=\"/nop/biz/xlib/bo.xlib\">\n" +
  "                    <filter>\n" +
  "                        <eq name=\"status\" value=\"${AuthApiConstants.USER_STATUS_ACTIVE}\" />\n" +
  "                    </filter>\n" +
  "                </bo:DoFindPage>\n" +
  "            </source>\n" +
  "        </query>\n" +
  "\n" +
  "        <query name=\"test\">\n" +
  "            <return type=\"io.nop.auth.dao.entity.NopAuthUser\" />\n" +
  "            <source>\n" +
  "                return null;\n" +
  "            </source>\n" +
  "        </query>\n" +
  "\n" +
  "        <query name=\"initData\">\n" +
  "            <arg name=\"svcCtx\" kind=\"ServiceContext\" />\n" +
  "\n" +
  "            <return graphql:type=\"NopAuthUser\" />\n" +
  "\n" +
  "            <source>\n" +
  "                const daoProvider = inject('nopDaoProvider');\n" +
  "                const dao = daoProvider.dao('NopAuthUser');\n" +
  "                const mappingDao = daoProvider.dao('NopAuthUserRole');\n" +
  "\n" +
  "                const entity = dao.newEntity();\n" +
  "                entity.userId = '3';\n" +
  "                entity.userName = 'test';\n" +
  "                const mapping = mappingDao.newEntity();\n" +
  "                mapping.setRoleId('admin');\n" +
  "                entity.roleMappings.add(mapping);\n" +
  "                return entity;\n" +
  "            </source>\n" +
  "        </query>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_111
let xbiz_text_111 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopOauthAuthorization.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_112
let xbiz_text_112 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.oauth.dao.entity.NopOauthAuthorization\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_113
let xbiz_text_113 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopOauthAuthorizationConsent.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_114
let xbiz_text_114 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.oauth.dao.entity.NopOauthAuthorizationConsent\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_115
let xbiz_text_115 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopOauthRegisteredClient.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_116
let xbiz_text_116 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.oauth.dao.entity.NopOauthRegisteredClient\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_117
let xbiz_text_117 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopBatchFile.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_118
let xbiz_text_118 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.batch.dao.entity.NopBatchFile\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_119
let xbiz_text_119 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopBatchRecordResult.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_120
let xbiz_text_120 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.batch.dao.entity.NopBatchRecordResult\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_121
let xbiz_text_121 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopBatchTask.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_122
let xbiz_text_122 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.batch.dao.entity.NopBatchTask\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_123
let xbiz_text_123 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopBatchTaskVar.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_124
let xbiz_text_124 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.batch.dao.entity.NopBatchTaskVar\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_125
let xbiz_text_125 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeAnnotationUsage.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_126
let xbiz_text_126 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeAnnotationUsage\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_127
let xbiz_text_127 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeCall.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_128
let xbiz_text_128 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeCall\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_129
let xbiz_text_129 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeDataFlow.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_130
let xbiz_text_130 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeDataFlow\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_131
let xbiz_text_131 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeDependency.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_132
let xbiz_text_132 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeDependency\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_133
let xbiz_text_133 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeFile.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_134
let xbiz_text_134 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeFile\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_135
let xbiz_text_135 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeFlow.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_136
let xbiz_text_136 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeFlow\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_137
let xbiz_text_137 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeFlowMembership.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_138
let xbiz_text_138 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeFlowMembership\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_139
let xbiz_text_139 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeGraphMetric.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_140
let xbiz_text_140 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeGraphMetric\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_141
let xbiz_text_141 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeIndex.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_142
let xbiz_text_142 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeIndex\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_143
let xbiz_text_143 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeInheritance.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_144
let xbiz_text_144 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeInheritance\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_145
let xbiz_text_145 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeSemanticEdge.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_146
let xbiz_text_146 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeSemanticEdge\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_147
let xbiz_text_147 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeShardLedger.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_148
let xbiz_text_148 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeShardLedger\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_149
let xbiz_text_149 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeSymbol.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_150
let xbiz_text_150 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeSymbol\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_151
let xbiz_text_151 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeSymbolAlias.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_152
let xbiz_text_152 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeSymbolAlias\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_153
let xbiz_text_153 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeUnresolvedRef.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_154
let xbiz_text_154 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeUnresolvedRef\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_155
let xbiz_text_155 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCodeUsage.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_156
let xbiz_text_156 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopCodeUsage\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_157
let xbiz_text_157 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopResourceDependency.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_158
let xbiz_text_158 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.code.dao.entity.NopResourceDependency\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_159
let xbiz_text_159 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCredential.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_160
let xbiz_text_160 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.credential.dao.entity.NopCredential\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_161
let xbiz_text_161 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCredentialAuth.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_162
let xbiz_text_162 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.credential.dao.entity.NopCredentialAuth\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_163
let xbiz_text_163 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCredentialOauthState.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_164
let xbiz_text_164 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.credential.dao.entity.NopCredentialOauthState\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_165
let xbiz_text_165 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopCredentialUsage.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_166
let xbiz_text_166 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.credential.dao.entity.NopCredentialUsage\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_167
let xbiz_text_167 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavAlertRule.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_168
let xbiz_text_168 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavAlertRule\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_169
let xbiz_text_169 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavAlertState.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_170
let xbiz_text_170 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavAlertState\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_171
let xbiz_text_171 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavChatMessage.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_172
let xbiz_text_172 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavChatMessage\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_173
let xbiz_text_173 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavChatSession.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_174
let xbiz_text_174 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavChatSession\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_175
let xbiz_text_175 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavDashboard.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_176
let xbiz_text_176 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavDashboard\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_177
let xbiz_text_177 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavDashboardShare.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_178
let xbiz_text_178 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavDashboardShare\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_179
let xbiz_text_179 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavDashboardSnapshot.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_180
let xbiz_text_180 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavDashboardSnapshot\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_181
let xbiz_text_181 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavDashboardTab.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_182
let xbiz_text_182 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavDashboardTab\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_183
let xbiz_text_183 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavDatasetRef.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_184
let xbiz_text_184 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavDatasetRef\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_185
let xbiz_text_185 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavExportTask.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_186
let xbiz_text_186 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavExportTask\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_187
let xbiz_text_187 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavFilterState.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_188
let xbiz_text_188 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavFilterState\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_189
let xbiz_text_189 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavPanel.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_190
let xbiz_text_190 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavPanel\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_191
let xbiz_text_191 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavReportDelivery.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_192
let xbiz_text_192 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavReportDelivery\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_193
let xbiz_text_193 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavReportTask.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_194
let xbiz_text_194 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavReportTask\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_195
let xbiz_text_195 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavScreen.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_196
let xbiz_text_196 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavScreen\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_197
let xbiz_text_197 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavScreenSnapshot.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_198
let xbiz_text_198 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavScreenSnapshot\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_199
let xbiz_text_199 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavScreenWidget.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_200
let xbiz_text_200 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.datav.dao.entity.NopDatavScreenWidget\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_201
let xbiz_text_201 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_Cargo.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_202
let xbiz_text_202 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"app.demo.ddd.entity.Cargo\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_203
let xbiz_text_203 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_CarrierMovement.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_204
let xbiz_text_204 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"app.demo.ddd.entity.CarrierMovement\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_205
let xbiz_text_205 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_HandlingEvent.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_206
let xbiz_text_206 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"app.demo.ddd.entity.HandlingEvent\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_207
let xbiz_text_207 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_Leg.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_208
let xbiz_text_208 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"app.demo.ddd.entity.Leg\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_209
let xbiz_text_209 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_Location.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_210
let xbiz_text_210 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"app.demo.ddd.entity.Location\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_211
let xbiz_text_211 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_Voyage.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_212
let xbiz_text_212 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"app.demo.ddd.entity.Voyage\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_213
let xbiz_text_213 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xmlns:bo=\"bo\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <query name=\"myMethod\" >\n" +
  "            <arg name=\"msg\" type=\"String\" mandatory=\"false\" />\n" +
  "            <return type=\"String\" />\n" +
  "\n" +
  "            <source>\n" +
  "                return \"hello:\" + msg;\n" +
  "            </source>\n" +
  "        </query>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_214
let xbiz_text_214 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:biz=\"biz\" xmlns:c=\"c\" xmlns:xpl=\"xpl\" xmlns:task=\"task\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:TaskFlowSupport xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions>\n" +
  "        <query name=\"testValidate2\">\n" +
  "            <arg name=\"orderId\" mandatory=\"true\">\n" +
  "                <schema type=\"String\"/>\n" +
  "            </arg>\n" +
  "\n" +
  "            <arg name=\"materialId\" mandatory=\"true\">\n" +
  "                <schema type=\"String\"/>\n" +
  "            </arg>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.demo.biz.DemoBizModel;\n" +
  "\n" +
  "                    let demoBizModel = inject(DemoBizModel);\n" +
  "                    let entity = demoBizModel.loadProcessCard(orderId,materialId);\n" +
  "                    let firstMaterial = { materialId: \"2\" }\n" +
  "                </c:script>\n" +
  "\n" +
  "                <!--\n" +
  "                validator的结构由/nop/schema/validator.xdef元模型定义。过滤条件格式由/nop/schema/query/filter.xdef定义\n" +
  "                -->\n" +
  "                <biz:Validator xpl:lib=\"/nop/core/xlib/biz.xlib\" fatalSeverity=\"100\"\n" +
  "                               obj=\"${{entity,firstProductionOrder:entity.productionOrder,firstMaterial}}\">\n" +
  "                    <!--\n" +
  "                    扫码限制:\n" +
  "                    1.只有流程卡上流程卡模式字段为流转码”的流程卡才能扫入。不然提示扫入的码不是流转码!\n" +
  "                    2.流程卡当前数量>0的流程卡才能扫入，不然提示流转码数量不足!”\n" +
  "                    3.判断流程卡上的生产订单是否已关闭，如果已关闭，则不允许扫入，提示\"当前订单已关闭!\n" +
  "                    4.判断扫入的流转码生产订单与第一个是不是一致，不是的话提示扫入的流转码生产订单不一致!\n" +
  "                    5.判断扫入的流程卡物料与第一个是不是一致，不是的话提示扫入的流转码物料不一致”\n" +
  "                    -->\n" +
  "                    <check id=\"checkTransferCode\" errorCode=\"test.not-transfer-code\"\n" +
  "                           errorDescription=\"扫入的码不是流转码\">\n" +
  "                        <eq name=\"entity.flowMode\" value=\"1\"/>\n" +
  "                    </check>\n" +
  "\n" +
  "                    <check id=\"checkQuantity\" errorCode=\"test.insufficient-quantity\" errorDescription=\"流转码数量不足\">\n" +
  "                        <gt name=\"entity.quantity\" value=\"0\"/>\n" +
  "                    </check>\n" +
  "\n" +
  "                    <check id=\"checkProductionOrderOpen\" errorCode=\"test.production-order-closed\"\n" +
  "                           errorDescription=\"当前订单已关闭\">\n" +
  "                        <isFalse name=\"entity.productionOrder.closed\"/>\n" +
  "                    </check>\n" +
  "\n" +
  "                    <check id=\"checkProductionOrderConsistent\" errorCode=\"test.inconsistent-production-order\"\n" +
  "                           errorDescription=\"扫入的流转码与生产订单不一致\">\n" +
  "                        <eq name=\"entity.productionOrder\" valueName=\"firstProductionOrder\"/>\n" +
  "                    </check>\n" +
  "\n" +
  "                    <check id=\"checkMaterial\" errorCode=\"test.inconsistent-material\"\n" +
  "                           errorDescription=\"扫入的流转码物料不一致\" severity=\"100\">\n" +
  "                        <eq name=\"entity.materialId\" valueName=\"firstMaterial.materialId\"/>\n" +
  "                    </check>\n" +
  "\n" +
  "                </biz:Validator>\n" +
  "\n" +
  "                <c:script>\n" +
  "                    return \"Valid\";\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </query>\n" +
  "\n" +
  "        <query name=\"testValidate3\">\n" +
  "            <arg name=\"orderId\" mandatory=\"true\">\n" +
  "                <schema type=\"String\"/>\n" +
  "            </arg>\n" +
  "\n" +
  "            <arg name=\"materialId\" mandatory=\"true\">\n" +
  "                <schema type=\"String\"/>\n" +
  "            </arg>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.demo.biz.DemoBizModel;\n" +
  "\n" +
  "                    let demoBizModel = inject(DemoBizModel);\n" +
  "                    let entity = demoBizModel.loadProcessCard(orderId,materialId);\n" +
  "                    let firstMaterial = { materialId: \"2\" }\n" +
  "                </c:script>\n" +
  "\n" +
  "                <biz:RunValidator xpl:lib=\"/nop/core/xlib/biz.xlib\"\n" +
  "                                  validatorPath=\"/nop/demo/validator/process-card.validator.xml\"\n" +
  "                                  obj=\"${{entity,firstProductionOrder:entity.productionOrder,firstMaterial}}\"/>\n" +
  "                <c:script>\n" +
  "                    return \"Valid\";\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </query>\n" +
  "\n" +
  "        <mutation name=\"callTask\" task:name=\"test/DemoTask\"/>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_215
let xbiz_text_215 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\"\n" +
  "     graphql:base=\"crud\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"e2e.RecChild\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>\n" +
  ""

///|
///文本常量 xbiz_text_216
let xbiz_text_216 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\"\n" +
  "     graphql:base=\"crud\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"e2e.RecMaster\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>\n" +
  ""

///|
///文本常量 xbiz_text_217
let xbiz_text_217 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynApp.xbiz\"\n" +
  ">\n" +
  "\n" +
  "    <actions>\n" +
  "\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_218
let xbiz_text_218 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynApp\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_219
let xbiz_text_219 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynAppModule.xbiz\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <actions>\n" +
  "\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_220
let xbiz_text_220 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynAppModule\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_221
let xbiz_text_221 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynDomain.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_222
let xbiz_text_222 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynDomain\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_223
let xbiz_text_223 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynEntity.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_224
let xbiz_text_224 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynEntity\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_225
let xbiz_text_225 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynEntityMeta.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_226
let xbiz_text_226 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynEntityMeta\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_227
let xbiz_text_227 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynEntityRelation.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_228
let xbiz_text_228 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynEntityRelation\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_229
let xbiz_text_229 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynEntityRelationMeta.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_230
let xbiz_text_230 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynEntityRelationMeta\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_231
let xbiz_text_231 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynFile.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_232
let xbiz_text_232 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynFile\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_233
let xbiz_text_233 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynFunctionMeta.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_234
let xbiz_text_234 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynFunctionMeta\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_235
let xbiz_text_235 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynModule.xbiz\"\n" +
  "    xmlns:c=\"c\" xmlns:xpl=\"xpl\" xmlns:bo=\"bo\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <query name=\"active_findPage\" x:prototype=\"findPage\">\n" +
  "            <auth permissions=\"NopDynModule:query|NopDynModule:findPage\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:import class=\"io.nop.dyn.dao.NopDynDaoConstants\"/>\n" +
  "\n" +
  "                <bo:DoFindPage query=\"${query}\" selection=\"${selection}\" xpl:lib=\"/nop/biz/xlib/bo.xlib\">\n" +
  "                    <filter>\n" +
  "                        <eq name=\"status\" value=\"${NopDynDaoConstants.MODULE_STATUS_PUBLISHED}\"/>\n" +
  "                    </filter>\n" +
  "                </bo:DoFindPage>\n" +
  "            </source>\n" +
  "        </query>\n" +
  "\n" +
  "        <mutation name=\"publish\" displayName=\"发布\">\n" +
  "            <auth roles=\"admin\" permissions=\"NopDynModule:publish\"/>\n" +
  "            <arg name=\"ids\" type=\"Set&lt;String>\"/>\n" +
  "            <arg name=\"svcCtx\" kind=\"ServiceContext\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.dyn.dao.NopDynDaoConstants;\n" +
  "                    const codeGen = inject('nopDynCodeGen');\n" +
  "                    const entityList = thisObj.invoke(\"batchGet\",{ids},null, svcCtx);\n" +
  "\n" +
  "                    entityList.forEach(entity=>{\n" +
  "                        codeGen.generateForModule(entity);\n" +
  "                        entity.status = NopDynDaoConstants.APP_STATUS_PUBLISHED;\n" +
  "                    });\n" +
  "                    codeGen.reloadModel();\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </mutation>\n" +
  "\n" +
  "        <mutation name=\"unpublish\" displayName=\"取消发布\">\n" +
  "            <auth roles=\"admin\" permissions=\"NopDynModule:unpublish\"/>\n" +
  "            <arg name=\"id\" type=\"String\"/>\n" +
  "            <arg name=\"svcCtx\" kind=\"ServiceContext\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.dyn.dao.NopDynDaoConstants;\n" +
  "                    const codeGen = inject('nopDynCodeGen');\n" +
  "                    const entity = thisObj.invoke(\"get\",{id},null, svcCtx);\n" +
  "\n" +
  "                    codeGen.removeDynModule(entity.nopModuleId);\n" +
  "                    codeGen.reloadModel();\n" +
  "                    entity.status = NopDynDaoConstants.APP_STATUS_UNPUBLISHED;\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_236
let xbiz_text_236 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynModule\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_237
let xbiz_text_237 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynModuleDep.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_238
let xbiz_text_238 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynModuleDep\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_239
let xbiz_text_239 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynPage.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_240
let xbiz_text_240 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynPage\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_241
let xbiz_text_241 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynPatch.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_242
let xbiz_text_242 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynPatch\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_243
let xbiz_text_243 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynPatchFile.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_244
let xbiz_text_244 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynPatchFile\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_245
let xbiz_text_245 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynPropMeta.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_246
let xbiz_text_246 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynPropMeta\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_247
let xbiz_text_247 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDynSql.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_248
let xbiz_text_248 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.dyn.dao.entity.NopDynSql\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_249
let xbiz_text_249 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopFileRecord.xbiz\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <mutation name=\"save\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"update\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"delete\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"saveAll\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"deleteAll\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_250
let xbiz_text_250 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.file.dao.entity.NopFileRecord\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_251
let xbiz_text_251 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopJobFire.xbiz\">\n" +
  "    <actions>\n" +
  "        <mutation name=\"rerunFire\">\n" +
  "            <auth roles=\"admin\" permissions=\"NopJobFire:rerunFire\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"cancelFire\">\n" +
  "            <auth roles=\"admin\" permissions=\"NopJobFire:cancelFire\"/>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_252
let xbiz_text_252 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.job.dao.entity.NopJobFire\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_253
let xbiz_text_253 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopJobSchedule.xbiz\">\n" +
  "    <actions>\n" +
  "        <mutation name=\"enableSchedule\">\n" +
  "            <auth roles=\"admin\" permissions=\"NopJobSchedule:enableSchedule\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"disableSchedule\">\n" +
  "            <auth roles=\"admin\" permissions=\"NopJobSchedule:disableSchedule\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"pauseSchedule\">\n" +
  "            <auth roles=\"admin\" permissions=\"NopJobSchedule:pauseSchedule\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"resumeSchedule\">\n" +
  "            <auth roles=\"admin\" permissions=\"NopJobSchedule:resumeSchedule\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"archiveSchedule\">\n" +
  "            <auth roles=\"admin\" permissions=\"NopJobSchedule:archiveSchedule\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"triggerNow\">\n" +
  "            <auth roles=\"admin\" permissions=\"NopJobSchedule:triggerNow\"/>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_254
let xbiz_text_254 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.job.dao.entity.NopJobSchedule\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_255
let xbiz_text_255 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopJobTask.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_256
let xbiz_text_256 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.job.dao.entity.NopJobTask\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_257
let xbiz_text_257 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopJobTaskLog.xbiz\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <!-- F-WF-03-1：worker→coordinator 日志上报原先无鉴权（任意登录用户可向\n" +
  "             任意 taskId 注入伪造日志）。与同模块 NopJobSchedule 家族一致加 admin 门；\n" +
  "             worker 侧应使用服务账号（admin 角色或专用授权）调用。 -->\n" +
  "        <mutation name=\"reportTaskLog\">\n" +
  "            <auth roles=\"admin\" permissions=\"NopJobTaskLog:reportTaskLog\"/>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_258
let xbiz_text_258 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.job.dao.entity.NopJobTaskLog\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_259
let xbiz_text_259 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaBusinessDomain.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_260
let xbiz_text_260 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaBusinessDomain\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_261
let xbiz_text_261 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaCatalog.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_262
let xbiz_text_262 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaCatalog\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_263
let xbiz_text_263 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaClassification.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_264
let xbiz_text_264 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaClassification\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_265
let xbiz_text_265 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\"\n" +
  "     x:extends=\"_NopMetaDataContract.xbiz, /nop/wf/base/approval-support.xbiz\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <mutation name=\"approve\" displayName=\"通过\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "            <arg name=\"id\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <arg name=\"svcCtx\" kind=\"ServiceContext\"/>\n" +
  "            <return>\n" +
  "                <schema bizObjName=\"THIS_OBJ\"/>\n" +
  "            </return>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.wf.core.support.ApprovalFlowHelper;\n" +
  "\n" +
  "                    const entity = thisObj.invoke(\"requireEntity\", {id}, null, svcCtx);\n" +
  "                    // P1-3.1-001（plan 2379）：本地覆盖动作同步 base 的活跃审批流 gate（引擎回调放行）\n" +
  "                    ApprovalFlowHelper.checkApprovalFlowLocked(inject('nopWorkflowManager'), thisObj.objMeta['wf:wfName'],\n" +
  "                        entity, svcCtx, true);\n" +
  "                    const approveStatus = entity.approveStatus;\n" +
  "                    if (approveStatus !== 'SUBMITTED') {\n" +
  "                        throw new NopScriptError(\"nop.err.metadata.contract-invalid-transition\")\n" +
  "                            .param(\"contractId\", id)\n" +
  "                            .param(\"currentStatus\", approveStatus)\n" +
  "                            .param(\"expectedStatus\", \"SUBMITTED\");\n" +
  "                    }\n" +
  "                    entity.approveStatus = 'APPROVED';\n" +
  "                    entity.approvedBy = svcCtx.getUserId();\n" +
  "                    entity.approvedAt = now();\n" +
  "                    // 状态生命周期：DRAFT→ACTIVE→DEPRECATED→RETIRED（保留层 XPL 为单一事实源，参照原 Java 实现语义）\n" +
  "                    const status = entity.status;\n" +
  "                    if (status === 'DRAFT') {\n" +
  "                        entity.status = 'ACTIVE';\n" +
  "                    } else if (status === 'ACTIVE') {\n" +
  "                        entity.status = 'DEPRECATED';\n" +
  "                    } else if (status === 'DEPRECATED') {\n" +
  "                        entity.status = 'RETIRED';\n" +
  "                    }\n" +
  "                    return entity;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </mutation>\n" +
  "\n" +
  "        <mutation name=\"reject\" displayName=\"驳回\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "            <arg name=\"id\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <arg name=\"svcCtx\" kind=\"ServiceContext\"/>\n" +
  "            <return>\n" +
  "                <schema bizObjName=\"THIS_OBJ\"/>\n" +
  "            </return>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.wf.core.support.ApprovalFlowHelper;\n" +
  "\n" +
  "                    const entity = thisObj.invoke(\"requireEntity\", {id}, null, svcCtx);\n" +
  "                    // P1-3.1-001（plan 2379）：本地覆盖动作同步 base 的活跃审批流 gate（引擎回调放行）\n" +
  "                    ApprovalFlowHelper.checkApprovalFlowLocked(inject('nopWorkflowManager'), thisObj.objMeta['wf:wfName'],\n" +
  "                        entity, svcCtx, true);\n" +
  "                    const approveStatus = entity.approveStatus;\n" +
  "                    if (approveStatus !== 'SUBMITTED') {\n" +
  "                        throw new NopScriptError(\"nop.err.metadata.contract-invalid-transition\")\n" +
  "                            .param(\"contractId\", id)\n" +
  "                            .param(\"currentStatus\", approveStatus)\n" +
  "                            .param(\"expectedStatus\", \"SUBMITTED\");\n" +
  "                    }\n" +
  "                    entity.approveStatus = 'REJECTED';\n" +
  "                    entity.approvedBy = svcCtx.getUserId();\n" +
  "                    entity.approvedAt = now();\n" +
  "                    entity.status = 'DRAFT';\n" +
  "                    const remark = entity.remark;\n" +
  "                    entity.remark = 'Rejected: ' + (remark != null ? remark : 'No reason provided');\n" +
  "                    return entity;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>\n" +
  ""

///|
///文本常量 xbiz_text_266
let xbiz_text_266 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\"\n" +
  "     x:extends=\"/nop/wf/base/approval-support.xbiz\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaDataContract\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_267
let xbiz_text_267 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaDataProduct.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_268
let xbiz_text_268 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaDataProduct\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_269
let xbiz_text_269 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaDataSource.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_270
let xbiz_text_270 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaDataSource\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_271
let xbiz_text_271 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaDict.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_272
let xbiz_text_272 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaDict\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_273
let xbiz_text_273 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaDictItem.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_274
let xbiz_text_274 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaDictItem\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_275
let xbiz_text_275 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaDomain.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_276
let xbiz_text_276 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaDomain\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_277
let xbiz_text_277 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaEntity.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_278
let xbiz_text_278 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaEntity\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_279
let xbiz_text_279 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaEntityDimension.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_280
let xbiz_text_280 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaEntityDimension\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_281
let xbiz_text_281 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaEntityField.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_282
let xbiz_text_282 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaEntityField\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_283
let xbiz_text_283 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaEntityFilter.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_284
let xbiz_text_284 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaEntityFilter\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_285
let xbiz_text_285 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaEntityIndex.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_286
let xbiz_text_286 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaEntityIndex\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_287
let xbiz_text_287 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaEntityJoin.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_288
let xbiz_text_288 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaEntityJoin\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_289
let xbiz_text_289 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaEntityMeasure.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_290
let xbiz_text_290 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaEntityMeasure\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_291
let xbiz_text_291 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaEntityMethod.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>\n" +
  ""

///|
///文本常量 xbiz_text_292
let xbiz_text_292 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaEntityMethod\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_293
let xbiz_text_293 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaEntityRelation.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_294
let xbiz_text_294 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaEntityRelation\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_295
let xbiz_text_295 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaEntityUniqueKey.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_296
let xbiz_text_296 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaEntityUniqueKey\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_297
let xbiz_text_297 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaGlossary.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_298
let xbiz_text_298 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaGlossary\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_299
let xbiz_text_299 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaGlossaryTerm.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_300
let xbiz_text_300 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaGlossaryTerm\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_301
let xbiz_text_301 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaLineageEdge.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_302
let xbiz_text_302 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaLineageEdge\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_303
let xbiz_text_303 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaManifest.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_304
let xbiz_text_304 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaManifest\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_305
let xbiz_text_305 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaMethodArg.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>\n" +
  ""

///|
///文本常量 xbiz_text_306
let xbiz_text_306 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaMethodArg\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_307
let xbiz_text_307 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaModelChangedEvent.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_308
let xbiz_text_308 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaModelChangedEvent\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_309
let xbiz_text_309 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaModule.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_310
let xbiz_text_310 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaModule\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_311
let xbiz_text_311 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaOrmModel.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_312
let xbiz_text_312 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaOrmModel\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_313
let xbiz_text_313 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaPipeline.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_314
let xbiz_text_314 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaPipeline\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_315
let xbiz_text_315 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaProfilingResult.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_316
let xbiz_text_316 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaProfilingResult\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_317
let xbiz_text_317 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaProfilingRule.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_318
let xbiz_text_318 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaProfilingRule\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_319
let xbiz_text_319 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaQualityCheckpoint.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_320
let xbiz_text_320 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaQualityCheckpoint\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_321
let xbiz_text_321 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaQualityResult.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_322
let xbiz_text_322 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaQualityResult\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_323
let xbiz_text_323 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaQualityRule.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_324
let xbiz_text_324 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaQualityRule\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_325
let xbiz_text_325 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaQualityScore.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_326
let xbiz_text_326 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaQualityScore\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_327
let xbiz_text_327 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaReconciliationConfig.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_328
let xbiz_text_328 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaReconciliationConfig\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_329
let xbiz_text_329 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaReconciliationEntity.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_330
let xbiz_text_330 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaReconciliationEntity\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_331
let xbiz_text_331 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaReconciliationResult.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_332
let xbiz_text_332 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaReconciliationResult\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_333
let xbiz_text_333 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaSemanticType.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_334
let xbiz_text_334 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaSemanticType\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_335
let xbiz_text_335 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopMetaTag.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_336
let xbiz_text_336 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaTag\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_337
let xbiz_text_337 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\"\n" +
  "     x:extends=\"_NopMetaTagLabel.xbiz, /nop/wf/base/approval-support.xbiz\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <mutation name=\"approve\" displayName=\"通过\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "            <arg name=\"id\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <arg name=\"svcCtx\" kind=\"ServiceContext\"/>\n" +
  "            <return>\n" +
  "                <schema bizObjName=\"THIS_OBJ\"/>\n" +
  "            </return>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.wf.core.support.ApprovalFlowHelper;\n" +
  "\n" +
  "                    const entity = thisObj.invoke(\"requireEntity\", {id}, null, svcCtx);\n" +
  "                    // P1-3.1-001（plan 2379）：本地覆盖动作同步 base 的活跃审批流 gate（引擎回调放行）\n" +
  "                    ApprovalFlowHelper.checkApprovalFlowLocked(inject('nopWorkflowManager'), thisObj.objMeta['wf:wfName'],\n" +
  "                        entity, svcCtx, true);\n" +
  "                    entity.approveStatus = 'APPROVED';\n" +
  "                    entity.state = 'Confirmed';\n" +
  "                    entity.approvedBy = svcCtx.getUserId();\n" +
  "                    entity.approvedAt = now();\n" +
  "                    return entity;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </mutation>\n" +
  "\n" +
  "        <mutation name=\"reject\" displayName=\"驳回\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "            <arg name=\"id\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <arg name=\"svcCtx\" kind=\"ServiceContext\"/>\n" +
  "            <return>\n" +
  "                <schema bizObjName=\"THIS_OBJ\"/>\n" +
  "            </return>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.wf.core.support.ApprovalFlowHelper;\n" +
  "\n" +
  "                    const entity = thisObj.invoke(\"requireEntity\", {id}, null, svcCtx);\n" +
  "                    // P1-3.1-001（plan 2379）：本地覆盖动作同步 base 的活跃审批流 gate（引擎回调放行）\n" +
  "                    ApprovalFlowHelper.checkApprovalFlowLocked(inject('nopWorkflowManager'), thisObj.objMeta['wf:wfName'],\n" +
  "                        entity, svcCtx, true);\n" +
  "                    entity.approveStatus = 'REJECTED';\n" +
  "                    entity.approvedBy = svcCtx.getUserId();\n" +
  "                    entity.approvedAt = now();\n" +
  "                    const remark = entity.remark;\n" +
  "                    entity.remark = 'Rejected: ' + (remark != null ? remark : 'No reason provided');\n" +
  "                    return entity;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>\n" +
  ""

///|
///文本常量 xbiz_text_338
let xbiz_text_338 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\"\n" +
  "     x:extends=\"/nop/wf/base/approval-support.xbiz\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.metadata.dao.entity.NopMetaTagLabel\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_339
let xbiz_text_339 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:extends=\"super\" x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <!-- P2-24 接线测试（plan 2026-08-16-0226-3 Phase 3）：defaultPrepareSave 的 xbiz 覆盖——\n" +
  "         经 delta 层对本模块全部测试生效；副作用写 remark 列（既有评分断言不依赖该列）。\n" +
  "         证明 computeQualityScore 链路的 doSave(prepareSave=this::invokeDefaultPrepareSave)\n" +
  "         经 getThisObj() 容器分发真实到达本覆盖（非直调 Java 私有方法）。 -->\n" +
  "    <actions>\n" +
  "        <action name=\"defaultPrepareSave\">\n" +
  "            <arg name=\"entityData\" type=\"io.nop.biz.crud.EntityData\"/>\n" +
  "            <arg name=\"svcCtx\" kind=\"ServiceContext\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    entityData.entity.remark = 'defaultPrepareSave-invoked';\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </action>\n" +
  "    </actions>\n" +
  "</biz>\n" +
  ""

///|
///文本常量 xbiz_text_340
let xbiz_text_340 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopReportDataset.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_341
let xbiz_text_341 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.report.dao.entity.NopReportDataset\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_342
let xbiz_text_342 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopReportDatasetAuth.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_343
let xbiz_text_343 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.report.dao.entity.NopReportDatasetAuth\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_344
let xbiz_text_344 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopReportDatasetRef.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_345
let xbiz_text_345 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.report.dao.entity.NopReportDatasetRef\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_346
let xbiz_text_346 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopReportDatasource.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_347
let xbiz_text_347 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.report.dao.entity.NopReportDatasource\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_348
let xbiz_text_348 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopReportDatasourceAuth.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_349
let xbiz_text_349 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.report.dao.entity.NopReportDatasourceAuth\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_350
let xbiz_text_350 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopReportDefinition.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_351
let xbiz_text_351 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.report.dao.entity.NopReportDefinition\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_352
let xbiz_text_352 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopReportDefinitionAuth.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_353
let xbiz_text_353 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.report.dao.entity.NopReportDefinitionAuth\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_354
let xbiz_text_354 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopReportResultFile.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_355
let xbiz_text_355 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.report.dao.entity.NopReportResultFile\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_356
let xbiz_text_356 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopReportSubDataset.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_357
let xbiz_text_357 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.report.dao.entity.NopReportSubDataset\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_358
let xbiz_text_358 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopRetryAttempt.xbiz\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <mutation name=\"save\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"update\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"delete\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"saveAll\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"deleteAll\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_359
let xbiz_text_359 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.retry.dao.entity.NopRetryAttempt\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_360
let xbiz_text_360 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopRetryDeadLetter.xbiz\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <mutation name=\"save\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"update\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"delete\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"saveAll\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"deleteAll\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_361
let xbiz_text_361 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.retry.dao.entity.NopRetryDeadLetter\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_362
let xbiz_text_362 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopRetryPolicy.xbiz\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <mutation name=\"save\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"update\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"delete\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"saveAll\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"deleteAll\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_363
let xbiz_text_363 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.retry.dao.entity.NopRetryPolicy\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_364
let xbiz_text_364 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopRetryRecord.xbiz\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <mutation name=\"save\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"update\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"delete\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"saveAll\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"deleteAll\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_365
let xbiz_text_365 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.retry.dao.entity.NopRetryRecord\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_366
let xbiz_text_366 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopRuleDefinition.xbiz\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <query name=\"getOutputFieldsEditSchema\">\n" +
  "           <auth permissions=\"NopRuleDefinition:query|NopRuleDefinition:getOutputFields\"/>\n" +
  "           <arg name=\"ruleId\" mandatory=\"true\" type=\"String\" />\n" +
  "           <arg name=\"selection\" kind=\"FieldSelection\"/>\n" +
  "           <arg name=\"svcCtx\" kind=\"ServiceContext\" />\n" +
  "\n" +
  "           <return type=\"Map\" />\n" +
  "\n" +
  "           <source>\n" +
  "              <c:script>\n" +
  "                const options = thisObj.invoke(\"getOutputFields\",{ruleId},selection,svcCtx).options;\n" +
  "\n" +
  "                return {\n" +
  "                           \"name\": \"outputsMap\",\n" +
  "                           \"label\": \"输出值\",\n" +
  "                           \"clearValueOnHidden\": false,\n" +
  "                           \"type\": \"input-kv\",\n" +
  "                           \"keySchema\": {\n" +
  "                             \"type\": \"select\",\n" +
  "                             \"options\": options,\n" +
  "                           },\n" +
  "                           \"valueSchema\": {\n" +
  "                             \"type\": \"textarea\",\n" +
  "                             \"size\": \"sm\"\n" +
  "                           }\n" +
  "                        }\n" +
  "              </c:script>\n" +
  "           </source>\n" +
  "        </query>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_367
let xbiz_text_367 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.rule.dao.entity.NopRuleDefinition\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_368
let xbiz_text_368 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopRuleLog.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_369
let xbiz_text_369 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.rule.dao.entity.NopRuleLog\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_370
let xbiz_text_370 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopRuleNode.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_371
let xbiz_text_371 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.rule.dao.entity.NopRuleNode\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_372
let xbiz_text_372 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopRuleRole.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_373
let xbiz_text_373 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.rule.dao.entity.NopRuleRole\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_374
let xbiz_text_374 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:feature=\"feature\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <query name=\"getDict\" feature:on=\"nop.biz.use-dict-service\">\n" +
  "            <arg name=\"dictName\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <arg name=\"svcCtx\" kind=\"ServiceContext\"/>\n" +
  "\n" +
  "            <return type=\"io.nop.api.core.beans.DictBean\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const dictServiceName = $config.var('nop.biz.dict-service.name','nop-sys-service')\n" +
  "                </c:script>\n" +
  "                <rpc:invoke serviceName=\"${dictServiceName}\" serviceMethod=\"DictProvider__getDict\"\n" +
  "                            data=\"${ {dictName}}\" cancelToken=\"${svcCtx}\"/>\n" +
  "            </source>\n" +
  "        </query>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_375
let xbiz_text_375 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" >\n" +
  "\n" +
  "    <actions>\n" +
  "      <mutation name=\"approve\">\n" +
  "         <arg name=\"id\">\n" +
  "            <schema type=\"String\" />\n" +
  "         </arg>\n" +
  "\n" +
  "          <auth roles=\"user\" />\n" +
  "\n" +
  "         <return>\n" +
  "           <schema bizObjName=\"THIS_OBJ\" />\n" +
  "         </return>\n" +
  "\n" +
  "         <source>\n" +
  "            let entity = thisObj.get({id});\n" +
  "            entity.status = 'default';\n" +
  "            thisObj.triggerStateChange(entity,'approve',svcCtx);\n" +
  "            entity\n" +
  "         </source>\n" +
  "      </mutation>\n" +
  "    </actions>\n" +
  "\n" +
  "    <state-machine initial=\"default\" stateProp=\"status\">\n" +
  "       <state id=\"default\">\n" +
  "          <transition id=\"approve\" event=\"approve\" target=\"approved\">\n" +
  "            <invoke>\n" +
  "               <c:log info=\"approve executed\" />\n" +
  "            </invoke>\n" +
  "          </transition>\n" +
  "       </state>\n" +
  "\n" +
  "       <state id=\"approved\" final=\"true\">\n" +
  "       </state>\n" +
  "    </state-machine>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_376
let xbiz_text_376 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\"\n" +
  "     graphql:base=\"crud\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"test.TestIndex\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions>\n" +
  "        <!-- plan 371：无 schema bizObjName 声明的手写 Map 动作——保持 Map 标量（对照场景） -->\n" +
  "        <mutation name=\"customPatch\">\n" +
  "            <arg name=\"data\" type=\"Map&lt;String,Object>\"/>\n" +
  "            <arg name=\"svcCtx\" type=\"io.nop.core.context.IServiceContext\" kind=\"ServiceContext\"/>\n" +
  "            <return type=\"void\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    // 语义占位：仅用于验证 SDL 中未声明 bizObjName 的 Map arg 保持标量\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>\n" +
  ""

///|
///文本常量 xbiz_text_377
let xbiz_text_377 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <loader name=\"authedField\">\n" +
  "            <auth roles=\"admin\" permissions=\"TestLoaderAuth:authedField\"/>\n" +
  "            <return graphql:type=\"String\"/>\n" +
  "            <source>return 'ok'</source>\n" +
  "        </loader>\n" +
  "\n" +
  "        <loader name=\"openField\">\n" +
  "            <return graphql:type=\"String\"/>\n" +
  "            <source>return 'ok'</source>\n" +
  "        </loader>\n" +
  "    </loaders>\n" +
  "</biz>\n" +
  ""

///|
///文本常量 xbiz_text_378
let xbiz_text_378 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysBroadcastEvent.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_379
let xbiz_text_379 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysBroadcastEvent\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_380
let xbiz_text_380 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysChangeLog.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_381
let xbiz_text_381 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysChangeLog\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_382
let xbiz_text_382 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysCheckerRecord.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_383
let xbiz_text_383 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysCheckerRecord\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_384
let xbiz_text_384 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysClusterLeader.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_385
let xbiz_text_385 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysClusterLeader\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_386
let xbiz_text_386 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysCodeRule.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_387
let xbiz_text_387 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysCodeRule\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_388
let xbiz_text_388 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysCompactExtField.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_389
let xbiz_text_389 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysCompactExtField\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_390
let xbiz_text_390 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysDict.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_391
let xbiz_text_391 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysDict\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_392
let xbiz_text_392 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysDictOption.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_393
let xbiz_text_393 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysDictOption\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_394
let xbiz_text_394 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysEvent.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_395
let xbiz_text_395 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysEvent\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_396
let xbiz_text_396 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysExtField.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_397
let xbiz_text_397 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysExtField\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_398
let xbiz_text_398 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysI18n.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_399
let xbiz_text_399 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysI18n\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_400
let xbiz_text_400 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysLock.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_401
let xbiz_text_401 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysLock\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_402
let xbiz_text_402 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysNoticeTemplate.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_403
let xbiz_text_403 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysNoticeTemplate\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_404
let xbiz_text_404 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysObjTag.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_405
let xbiz_text_405 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysObjTag\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_406
let xbiz_text_406 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysSequence.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_407
let xbiz_text_407 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysSequence\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_408
let xbiz_text_408 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysServiceInstance.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_409
let xbiz_text_409 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysServiceInstance\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_410
let xbiz_text_410 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysTag.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_411
let xbiz_text_411 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysTag\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_412
let xbiz_text_412 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysUserVariable.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_413
let xbiz_text_413 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysUserVariable\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_414
let xbiz_text_414 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopSysVariable.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_415
let xbiz_text_415 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.sys.dao.entity.NopSysVariable\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_416
let xbiz_text_416 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopTaskDefinition.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_417
let xbiz_text_417 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.task.dao.entity.NopTaskDefinition\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_418
let xbiz_text_418 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopTaskDefinitionAuth.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_419
let xbiz_text_419 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.task.dao.entity.NopTaskDefinitionAuth\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_420
let xbiz_text_420 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopTaskInstance.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_421
let xbiz_text_421 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.task.dao.entity.NopTaskInstance\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_422
let xbiz_text_422 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopTaskStepInstance.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_423
let xbiz_text_423 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.task.dao.entity.NopTaskStepInstance\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_424
let xbiz_text_424 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopTccBranchRecord.xbiz\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <mutation name=\"save\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"update\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"delete\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"saveAll\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"deleteAll\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_425
let xbiz_text_425 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.tcc.dao.entity.NopTccBranchRecord\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_426
let xbiz_text_426 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopTccRecord.xbiz\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <mutation name=\"save\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"update\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"delete\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"saveAll\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"deleteAll\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_427
let xbiz_text_427 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.tcc.dao.entity.NopTccRecord\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_428
let xbiz_text_428 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:c=\"c\" xmlns:bo=\"bo\">\n" +
  "\n" +
  "    <actions>\n" +
  "        <mutation name=\"submitForApproval\" displayName=\"提交审批\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "            <arg name=\"id\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <arg name=\"svcCtx\" kind=\"ServiceContext\"/>\n" +
  "            <return>\n" +
  "                <schema bizObjName=\"THIS_OBJ\"/>\n" +
  "            </return>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.wf.core.support.ApprovalFlowHelper;\n" +
  "\n" +
  "                    const entity = thisObj.invoke(\"requireEntity\", {id}, null, svcCtx);\n" +
  "                    // P1-3.1-001（plan 2379）：绑定审批流未结束时禁止重提交（封死第二活跃实例/孤儿步骤）\n" +
  "                    ApprovalFlowHelper.checkApprovalFlowLocked(inject('nopWorkflowManager'), thisObj.objMeta['wf:wfName'],\n" +
  "                        entity, svcCtx, false);\n" +
  "                    const status = entity.approveStatus;\n" +
  "\n" +
  "                    if (status !== 'UNSUBMITTED' && status !== null && status !== 'REJECTED') {\n" +
  "                        throw new NopScriptError(\"nop.err.wf.approve.invalid-status\")\n" +
  "                            .param(\"bizObjName\", thisObj.bizObjName)\n" +
  "                            .param(\"bizObjId\", entity.id)\n" +
  "                            .param(\"action\", \"submitForApproval\")\n" +
  "                            .param(\"currentStatus\", status)\n" +
  "                            .param(\"expectedStatus\", \"UNSUBMITTED or REJECTED\");\n" +
  "                    }\n" +
  "\n" +
  "                    entity.approveStatus = 'SUBMITTED';\n" +
  "\n" +
  "                    const wfName = thisObj.objMeta['wf:wfName'];\n" +
  "                    if (wfName) {\n" +
  "                        const wfManager = inject('nopWorkflowManager');\n" +
  "                        const wf = wfManager.newWorkflow(wfName, null);\n" +
  "                        const args = {\n" +
  "                            bizObjName: thisObj.bizObjName,\n" +
  "                            bizObjId: entity.id\n" +
  "                        };\n" +
  "                        ApprovalFlowHelper.start(wf, args, svcCtx);\n" +
  "                    }\n" +
  "\n" +
  "                    return entity;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </mutation>\n" +
  "\n" +
  "        <mutation name=\"withdrawApproval\" displayName=\"撤回审批\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "            <arg name=\"id\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <arg name=\"svcCtx\" kind=\"ServiceContext\"/>\n" +
  "            <return>\n" +
  "                <schema bizObjName=\"THIS_OBJ\"/>\n" +
  "            </return>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.wf.core.support.ApprovalFlowHelper;\n" +
  "\n" +
  "                    const entity = thisObj.invoke(\"requireEntity\", {id}, null, svcCtx);\n" +
  "                    // P1-3.1-001（plan 2379）：撤销/反审核从不被引擎回调，活跃期无条件拒绝直调\n" +
  "                    ApprovalFlowHelper.checkApprovalFlowLocked(inject('nopWorkflowManager'), thisObj.objMeta['wf:wfName'],\n" +
  "                        entity, svcCtx, false);\n" +
  "                    const status = entity.approveStatus;\n" +
  "\n" +
  "                    if (status !== 'SUBMITTED') {\n" +
  "                        throw new NopScriptError(\"nop.err.wf.approve.invalid-status\")\n" +
  "                            .param(\"bizObjName\", thisObj.bizObjName)\n" +
  "                            .param(\"bizObjId\", entity.id)\n" +
  "                            .param(\"action\", \"withdrawApproval\")\n" +
  "                            .param(\"currentStatus\", status)\n" +
  "                            .param(\"expectedStatus\", \"SUBMITTED\");\n" +
  "                    }\n" +
  "\n" +
  "                    entity.approveStatus = 'UNSUBMITTED';\n" +
  "                    return entity;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </mutation>\n" +
  "\n" +
  "        <mutation name=\"approve\" displayName=\"通过\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "            <arg name=\"id\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <arg name=\"svcCtx\" kind=\"ServiceContext\"/>\n" +
  "            <return>\n" +
  "                <schema bizObjName=\"THIS_OBJ\"/>\n" +
  "            </return>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.wf.core.support.ApprovalFlowHelper;\n" +
  "\n" +
  "                    const entity = thisObj.invoke(\"requireEntity\", {id}, null, svcCtx);\n" +
  "                    // P1-3.1-001（plan 2379）：活跃审批流期间仅引擎回调通道（ATTR_WF_ENGINE_CALLBACK 标记）可落点；\n" +
  "                    // 受派人校验由引擎步骤动作 allowCallByUser 承担。非活跃（无绑定/已结束）直调窗口保持（DIRECT 模式）\n" +
  "                    ApprovalFlowHelper.checkApprovalFlowLocked(inject('nopWorkflowManager'), thisObj.objMeta['wf:wfName'],\n" +
  "                        entity, svcCtx, true);\n" +
  "                    const status = entity.approveStatus;\n" +
  "\n" +
  "                    if (status !== 'SUBMITTED') {\n" +
  "                        throw new NopScriptError(\"nop.err.wf.approve.invalid-status\")\n" +
  "                            .param(\"bizObjName\", thisObj.bizObjName)\n" +
  "                            .param(\"bizObjId\", entity.id)\n" +
  "                            .param(\"action\", \"approve\")\n" +
  "                            .param(\"currentStatus\", status)\n" +
  "                            .param(\"expectedStatus\", \"SUBMITTED\");\n" +
  "                    }\n" +
  "\n" +
  "                    entity.approveStatus = 'APPROVED';\n" +
  "                    entity.approvedBy = svcCtx.getUserId();\n" +
  "                    entity.approvedAt = now();\n" +
  "                    return entity;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </mutation>\n" +
  "\n" +
  "        <mutation name=\"reject\" displayName=\"驳回\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "            <arg name=\"id\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <arg name=\"svcCtx\" kind=\"ServiceContext\"/>\n" +
  "            <return>\n" +
  "                <schema bizObjName=\"THIS_OBJ\"/>\n" +
  "            </return>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.wf.core.support.ApprovalFlowHelper;\n" +
  "\n" +
  "                    const entity = thisObj.invoke(\"requireEntity\", {id}, null, svcCtx);\n" +
  "                    // P1-3.1-001（plan 2379）：活跃审批流期间仅引擎回调通道（ATTR_WF_ENGINE_CALLBACK 标记）可落点；\n" +
  "                    // 受派人校验由引擎步骤动作 allowCallByUser 承担。非活跃（无绑定/已结束）直调窗口保持（DIRECT 模式）\n" +
  "                    ApprovalFlowHelper.checkApprovalFlowLocked(inject('nopWorkflowManager'), thisObj.objMeta['wf:wfName'],\n" +
  "                        entity, svcCtx, true);\n" +
  "                    const status = entity.approveStatus;\n" +
  "\n" +
  "                    if (status !== 'SUBMITTED') {\n" +
  "                        throw new NopScriptError(\"nop.err.wf.approve.invalid-status\")\n" +
  "                            .param(\"bizObjName\", thisObj.bizObjName)\n" +
  "                            .param(\"bizObjId\", entity.id)\n" +
  "                            .param(\"action\", \"reject\")\n" +
  "                            .param(\"currentStatus\", status)\n" +
  "                            .param(\"expectedStatus\", \"SUBMITTED\");\n" +
  "                    }\n" +
  "\n" +
  "                    entity.approveStatus = 'REJECTED';\n" +
  "                    entity.approvedBy = svcCtx.getUserId();\n" +
  "                    entity.approvedAt = now();\n" +
  "                    return entity;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </mutation>\n" +
  "\n" +
  "        <mutation name=\"reverseApprove\" displayName=\"反审核\">\n" +
  "            <auth roles=\"admin\"/>\n" +
  "            <arg name=\"id\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <arg name=\"svcCtx\" kind=\"ServiceContext\"/>\n" +
  "            <return>\n" +
  "                <schema bizObjName=\"THIS_OBJ\"/>\n" +
  "            </return>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.wf.core.support.ApprovalFlowHelper;\n" +
  "\n" +
  "                    const entity = thisObj.invoke(\"requireEntity\", {id}, null, svcCtx);\n" +
  "                    // P1-3.1-001（plan 2379）：撤销/反审核从不被引擎回调，活跃期无条件拒绝直调\n" +
  "                    ApprovalFlowHelper.checkApprovalFlowLocked(inject('nopWorkflowManager'), thisObj.objMeta['wf:wfName'],\n" +
  "                        entity, svcCtx, false);\n" +
  "                    const status = entity.approveStatus;\n" +
  "\n" +
  "                    if (status !== 'APPROVED') {\n" +
  "                        throw new NopScriptError(\"nop.err.wf.approve.invalid-status\")\n" +
  "                            .param(\"bizObjName\", thisObj.bizObjName)\n" +
  "                            .param(\"bizObjId\", entity.id)\n" +
  "                            .param(\"action\", \"reverseApprove\")\n" +
  "                            .param(\"currentStatus\", status)\n" +
  "                            .param(\"expectedStatus\", \"APPROVED\");\n" +
  "                    }\n" +
  "\n" +
  "                    entity.approveStatus = 'SUBMITTED';\n" +
  "                    entity.approvedBy = null;\n" +
  "                    entity.approvedAt = null;\n" +
  "                    return entity;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "</biz>\n" +
  ""

///|
///文本常量 xbiz_text_429
let xbiz_text_429 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopWfAction.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_430
let xbiz_text_430 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.wf.dao.entity.NopWfAction\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_431
let xbiz_text_431 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopWfApprovableForm.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_432
let xbiz_text_432 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\"\n" +
  "     x:extends=\"/nop/wf/base/approval-support.xbiz\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.wf.dao.entity.NopWfApprovableForm\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_433
let xbiz_text_433 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopWfApprovableItem.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_434
let xbiz_text_434 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\"\n" +
  "     x:extends=\"/nop/wf/base/approval-support.xbiz\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.wf.dao.entity.NopWfApprovableItem\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_435
let xbiz_text_435 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopWfDefinition.xbiz\"\n" +
  "     xmlns:bo=\"bo\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <x:config>\n" +
  "        <c:import id=\"NopWfCoreConstants\" class=\"io.nop.wf.core.NopWfCoreConstants\"/>\n" +
  "    </x:config>\n" +
  "\n" +
  "    <actions>\n" +
  "        <mutation name=\"publish\" bo:triggerStateChange=\"true\">\n" +
  "            <auth roles=\"admin\" permissions=\"NopWfDefinition:publish\"/>\n" +
  "        </mutation>\n" +
  "        <mutation name=\"unpublish\" bo:triggerStateChange=\"true\">\n" +
  "            <auth roles=\"admin\" permissions=\"NopWfDefinition:unpublish\"/>\n" +
  "        </mutation>\n" +
  "    </actions>\n" +
  "\n" +
  "    <state-machine initial=\"unpublished\" stateProp=\"status\">\n" +
  "        <state id=\"unpublished\" stateValue=\"#{NopWfCoreConstants.WF_DEF_STATUS_UNPUBLISHED}\">\n" +
  "            <transition id=\"publish_published\" event=\"publish\" target=\"published\"/>\n" +
  "        </state>\n" +
  "\n" +
  "        <state id=\"published\" stateValue=\"#{NopWfCoreConstants.WF_DEF_STATUS_PUBLISHED}\">\n" +
  "            <on-entry>\n" +
  "\n" +
  "            </on-entry>\n" +
  "            <transition id=\"unpublish_unpublished\" event=\"unpublish\" target=\"unpublished\"/>\n" +
  "        </state>\n" +
  "\n" +
  "    </state-machine>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_436
let xbiz_text_436 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.wf.dao.entity.NopWfDefinition\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_437
let xbiz_text_437 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopWfDefinitionAuth.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_438
let xbiz_text_438 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.wf.dao.entity.NopWfDefinitionAuth\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_439
let xbiz_text_439 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopWfInstance.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_440
let xbiz_text_440 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.wf.dao.entity.NopWfInstance\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_441
let xbiz_text_441 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopWfLog.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_442
let xbiz_text_442 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.wf.dao.entity.NopWfLog\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_443
let xbiz_text_443 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopWfOutput.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_444
let xbiz_text_444 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.wf.dao.entity.NopWfOutput\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_445
let xbiz_text_445 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopWfStatusHistory.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_446
let xbiz_text_446 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.wf.dao.entity.NopWfStatusHistory\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_447
let xbiz_text_447 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopWfStepInstance.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_448
let xbiz_text_448 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.wf.dao.entity.NopWfStepInstance\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_449
let xbiz_text_449 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopWfStepInstanceLink.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_450
let xbiz_text_450 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.wf.dao.entity.NopWfStepInstanceLink\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_451
let xbiz_text_451 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopWfVar.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_452
let xbiz_text_452 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.wf.dao.entity.NopWfVar\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_453
let xbiz_text_453 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopWfWork.xbiz\">\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
///文本常量 xbiz_text_454
let xbiz_text_454 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xpl=\"xpl\" xmlns:biz-gen=\"biz-gen\">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <biz-gen:DefaultBizGenExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\" forEntity=\"true\"\n" +
  "                                      entityName=\"io.nop.wf.dao.entity.NopWfWork\"/>\n" +
  "    </x:gen-extends>\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <biz-gen:DefaultBizPostExtends xpl:lib=\"/nop/core/xlib/biz-gen.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <actions/>\n" +
  "</biz>"

///|
/// 全 912 item（inventory 顺序；456 唯一 relPath 恰 src+build 两 path item 成对）。
pub fn biz_corpus_items() -> Array[CorpusItem] {
  [
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiChannelSession/NopAiChannelSession.xbiz",
      rel_path: "nop/ai/model/NopAiChannelSession/NopAiChannelSession.xbiz",
      sha256: "4203a733d332138872744555d8bc7ba0d187945eff46b33e8ff4e817825343be",
      text: xbiz_text_0,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiChannelSession/_NopAiChannelSession.xbiz",
      rel_path: "nop/ai/model/NopAiChannelSession/_NopAiChannelSession.xbiz",
      sha256: "76aebcd238d800183a5185d1d881db4ba851eb528c90f9269ab681fe19f4f0b2",
      text: xbiz_text_1,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiChatRequest/NopAiChatRequest.xbiz",
      rel_path: "nop/ai/model/NopAiChatRequest/NopAiChatRequest.xbiz",
      sha256: "0f05604f34720c7373fb060a4d397222fe34fe6f398e4a1f54818a76e49e8222",
      text: xbiz_text_2,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiChatRequest/_NopAiChatRequest.xbiz",
      rel_path: "nop/ai/model/NopAiChatRequest/_NopAiChatRequest.xbiz",
      sha256: "c19117a4df0be32737d4cbb16c3dc43cb77bfcb91c585666e2f877fb673b3ba2",
      text: xbiz_text_3,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiChatResponse/NopAiChatResponse.xbiz",
      rel_path: "nop/ai/model/NopAiChatResponse/NopAiChatResponse.xbiz",
      sha256: "8ff7267a920fdcb22a0df2145e12a31693c3b927f7f93417db8cb3da35dbc837",
      text: xbiz_text_4,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiChatResponse/_NopAiChatResponse.xbiz",
      rel_path: "nop/ai/model/NopAiChatResponse/_NopAiChatResponse.xbiz",
      sha256: "7c2c5685ee80dc6f54d41ae92d4a094f5825a81c444969fe6ea5955cba25ce10",
      text: xbiz_text_5,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiEvent/NopAiEvent.xbiz",
      rel_path: "nop/ai/model/NopAiEvent/NopAiEvent.xbiz",
      sha256: "8be89bb95c88f9b3872a96f3a19b195a0796c350e5e82c460299b1aad5c4dc10",
      text: xbiz_text_6,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiEvent/_NopAiEvent.xbiz",
      rel_path: "nop/ai/model/NopAiEvent/_NopAiEvent.xbiz",
      sha256: "637923bed89ac4296ca58e8b5633b4199886db2d97819cc392d23f0257677d01",
      text: xbiz_text_7,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiGatewayToken/NopAiGatewayToken.xbiz",
      rel_path: "nop/ai/model/NopAiGatewayToken/NopAiGatewayToken.xbiz",
      sha256: "67020b49e4952313792593a832128edd4fcc6c7cdc666da5141a0e102f0e40c5",
      text: xbiz_text_8,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiGatewayToken/_NopAiGatewayToken.xbiz",
      rel_path: "nop/ai/model/NopAiGatewayToken/_NopAiGatewayToken.xbiz",
      sha256: "4ee9aeb08739ec00fc35008128a67b57c3b1d339d890a1fd44a2c7984d15fe3f",
      text: xbiz_text_9,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiGenFile/NopAiGenFile.xbiz",
      rel_path: "nop/ai/model/NopAiGenFile/NopAiGenFile.xbiz",
      sha256: "008ad0c8623d68576119fe742484299a601dce89c814368bebe28734e1a96468",
      text: xbiz_text_10,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiGenFile/_NopAiGenFile.xbiz",
      rel_path: "nop/ai/model/NopAiGenFile/_NopAiGenFile.xbiz",
      sha256: "1812b697c8a29ce28ccd679a756f1dd864746290f4abdb3d494fc717d2c32088",
      text: xbiz_text_11,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiGenFileHistory/NopAiGenFileHistory.xbiz",
      rel_path: "nop/ai/model/NopAiGenFileHistory/NopAiGenFileHistory.xbiz",
      sha256: "9959724c0638d07ed33af7504f2526a8b2615e84904ff0e8742b7a7ccec61d37",
      text: xbiz_text_12,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiGenFileHistory/_NopAiGenFileHistory.xbiz",
      rel_path: "nop/ai/model/NopAiGenFileHistory/_NopAiGenFileHistory.xbiz",
      sha256: "6903eb0748ce65f8c4858528bd7cbe9864f70575c662012666189c9ffc23c719",
      text: xbiz_text_13,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiKnowledge/NopAiKnowledge.xbiz",
      rel_path: "nop/ai/model/NopAiKnowledge/NopAiKnowledge.xbiz",
      sha256: "7abb83d1ce6f002e4e362243a01838868e421d1669c095f8ff9d28684a7184fb",
      text: xbiz_text_14,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiKnowledge/_NopAiKnowledge.xbiz",
      rel_path: "nop/ai/model/NopAiKnowledge/_NopAiKnowledge.xbiz",
      sha256: "7207d22a75ed3a43a3552d553fd46578316b13ebc894ed81b516584520f9e45d",
      text: xbiz_text_15,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiModel/NopAiModel.xbiz",
      rel_path: "nop/ai/model/NopAiModel/NopAiModel.xbiz",
      sha256: "753a0404017b64d7a1097b1591a423644d9ef362feb26aad733f7da81f4e2846",
      text: xbiz_text_16,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiModel/_NopAiModel.xbiz",
      rel_path: "nop/ai/model/NopAiModel/_NopAiModel.xbiz",
      sha256: "e6fe780fe65c907f7b1a2f5340345e970f2c46f65fdc3519974c55d5e0c273dc",
      text: xbiz_text_17,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiProject/NopAiProject.xbiz",
      rel_path: "nop/ai/model/NopAiProject/NopAiProject.xbiz",
      sha256: "1d0dd13c9fa642d0c66b609ade9c0aaf6126476147939681db722ab379c4558e",
      text: xbiz_text_18,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiProject/_NopAiProject.xbiz",
      rel_path: "nop/ai/model/NopAiProject/_NopAiProject.xbiz",
      sha256: "39f1e0d76cdacdf63d3ee1a7e3fa47c71a6abc9172f68aa33049fb82a3bef63f",
      text: xbiz_text_19,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiProjectConfig/NopAiProjectConfig.xbiz",
      rel_path: "nop/ai/model/NopAiProjectConfig/NopAiProjectConfig.xbiz",
      sha256: "9ec28a4a983b00b901d1072277820f9591ae3e4ac7293c7c93b92dcaf93ff421",
      text: xbiz_text_20,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiProjectConfig/_NopAiProjectConfig.xbiz",
      rel_path: "nop/ai/model/NopAiProjectConfig/_NopAiProjectConfig.xbiz",
      sha256: "a452d2d848188db3ed029ec440cb95b3d4215c859fa1559d9fa6063bf6237e55",
      text: xbiz_text_21,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiProjectRule/NopAiProjectRule.xbiz",
      rel_path: "nop/ai/model/NopAiProjectRule/NopAiProjectRule.xbiz",
      sha256: "82bbeff7a83d2400d7de72e84387b115d5f6905818c756e7f09c60968a39cfaa",
      text: xbiz_text_22,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiProjectRule/_NopAiProjectRule.xbiz",
      rel_path: "nop/ai/model/NopAiProjectRule/_NopAiProjectRule.xbiz",
      sha256: "1be6554e74c98952b1a6687b06470b6ce439d429e87a597224087518f34827f4",
      text: xbiz_text_23,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiPromptTemplate/NopAiPromptTemplate.xbiz",
      rel_path: "nop/ai/model/NopAiPromptTemplate/NopAiPromptTemplate.xbiz",
      sha256: "fa93f1bed89bc02c519a267f63c0d5112dcbc5b557048cba29359fcc61c00cdb",
      text: xbiz_text_24,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiPromptTemplate/_NopAiPromptTemplate.xbiz",
      rel_path: "nop/ai/model/NopAiPromptTemplate/_NopAiPromptTemplate.xbiz",
      sha256: "ce89eafe94bd02369d1957f52e29bbf4ef09f5cf258b69d96a435596d14f76cd",
      text: xbiz_text_25,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiPromptTemplateHistory/NopAiPromptTemplateHistory.xbiz",
      rel_path: "nop/ai/model/NopAiPromptTemplateHistory/NopAiPromptTemplateHistory.xbiz",
      sha256: "2f2b6b718b557c6baf22b9b143f7a2a5af603b154687bc7709aae907e71adab3",
      text: xbiz_text_26,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiPromptTemplateHistory/_NopAiPromptTemplateHistory.xbiz",
      rel_path: "nop/ai/model/NopAiPromptTemplateHistory/_NopAiPromptTemplateHistory.xbiz",
      sha256: "8e659507db899590ab27913a9131668855a5cbf0cec10eab940f6e4a7bcaf476",
      text: xbiz_text_27,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiQuotaWallet/NopAiQuotaWallet.xbiz",
      rel_path: "nop/ai/model/NopAiQuotaWallet/NopAiQuotaWallet.xbiz",
      sha256: "c91610953a0af0871dfbd616cd2608b459a8f2ac7489ac62c9496a4a1061aa11",
      text: xbiz_text_28,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiQuotaWallet/_NopAiQuotaWallet.xbiz",
      rel_path: "nop/ai/model/NopAiQuotaWallet/_NopAiQuotaWallet.xbiz",
      sha256: "0c741a4b565c4d045edb2f94ec6ed6dbb0d8f108102019f643649e72c595f8c2",
      text: xbiz_text_29,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiRequirement/NopAiRequirement.xbiz",
      rel_path: "nop/ai/model/NopAiRequirement/NopAiRequirement.xbiz",
      sha256: "5d85959aecd87d08cec3335cc92aa4fc32580ff95264b5515be0eab8efac7fb8",
      text: xbiz_text_30,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiRequirement/_NopAiRequirement.xbiz",
      rel_path: "nop/ai/model/NopAiRequirement/_NopAiRequirement.xbiz",
      sha256: "b0c4f05583144ea6c236023ac292cb5f61e03ce4ab85b4712291841e0af189ca",
      text: xbiz_text_31,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiRequirementHistory/NopAiRequirementHistory.xbiz",
      rel_path: "nop/ai/model/NopAiRequirementHistory/NopAiRequirementHistory.xbiz",
      sha256: "c1d6ad6113a1e884aaf3b60c30bb90699ee179cb02fcbff0a7966981d077c0d2",
      text: xbiz_text_32,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiRequirementHistory/_NopAiRequirementHistory.xbiz",
      rel_path: "nop/ai/model/NopAiRequirementHistory/_NopAiRequirementHistory.xbiz",
      sha256: "9fe712dec176e406a8f42f470cd59f28107be6afdc1de67a67aed0b9a4589227",
      text: xbiz_text_33,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiSession/NopAiSession.xbiz",
      rel_path: "nop/ai/model/NopAiSession/NopAiSession.xbiz",
      sha256: "27d146993e5af2dd76d77a488e845923e8bdc26b206699bc85713e99fafb93cf",
      text: xbiz_text_34,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiSession/_NopAiSession.xbiz",
      rel_path: "nop/ai/model/NopAiSession/_NopAiSession.xbiz",
      sha256: "75e5033a1c73f4a99f0fb446e000a20c3cb6cdb98326590fb5558d585fe57726",
      text: xbiz_text_35,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiSessionContext/NopAiSessionContext.xbiz",
      rel_path: "nop/ai/model/NopAiSessionContext/NopAiSessionContext.xbiz",
      sha256: "cd6967724ffe6dece1756e5bf3d8f03cfaf29ad11fa6be4c67682649d0742574",
      text: xbiz_text_36,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiSessionContext/_NopAiSessionContext.xbiz",
      rel_path: "nop/ai/model/NopAiSessionContext/_NopAiSessionContext.xbiz",
      sha256: "eb2be2e611aca98d7c3b8952eafb3ed9359ecf9387763c253f6b79db894fe337",
      text: xbiz_text_37,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiSessionInput/NopAiSessionInput.xbiz",
      rel_path: "nop/ai/model/NopAiSessionInput/NopAiSessionInput.xbiz",
      sha256: "ea620a30b11262231f7d0911d22daedfc06803b4672f9a67a0284f46fc0d89d4",
      text: xbiz_text_38,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiSessionInput/_NopAiSessionInput.xbiz",
      rel_path: "nop/ai/model/NopAiSessionInput/_NopAiSessionInput.xbiz",
      sha256: "837194adffb75e9d36d6f78766d3a49beaec56fa302803463340eb514327497a",
      text: xbiz_text_39,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiSessionMessage/NopAiSessionMessage.xbiz",
      rel_path: "nop/ai/model/NopAiSessionMessage/NopAiSessionMessage.xbiz",
      sha256: "df606636083c1a1b84877e4f0827e301e17445ada347b8bc76925ae26da76369",
      text: xbiz_text_40,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiSessionMessage/_NopAiSessionMessage.xbiz",
      rel_path: "nop/ai/model/NopAiSessionMessage/_NopAiSessionMessage.xbiz",
      sha256: "09dca9c6ced7a03e8c794e0c9ed45db461185c86786c930e363add4a8a942cf3",
      text: xbiz_text_41,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiTestCase/NopAiTestCase.xbiz",
      rel_path: "nop/ai/model/NopAiTestCase/NopAiTestCase.xbiz",
      sha256: "95d6dd53b3e5f474127295fec374e18c32f859aa2eb392ad08c6724d93eca36d",
      text: xbiz_text_42,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiTestCase/_NopAiTestCase.xbiz",
      rel_path: "nop/ai/model/NopAiTestCase/_NopAiTestCase.xbiz",
      sha256: "347b8162cfad602ce01b949539511cfe9b2d7b98a9b75f9889387b20c4b4b8a8",
      text: xbiz_text_43,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiTestResult/NopAiTestResult.xbiz",
      rel_path: "nop/ai/model/NopAiTestResult/NopAiTestResult.xbiz",
      sha256: "eeaa69e80fcc2ae475d2d58042ebe7eb4205a119f2fc406bfaa643cb550141bd",
      text: xbiz_text_44,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiTestResult/_NopAiTestResult.xbiz",
      rel_path: "nop/ai/model/NopAiTestResult/_NopAiTestResult.xbiz",
      sha256: "7b6965fe54c4e60398ce818a20d7dddfafc3a1b269c1840ffc3c11f9aa5dd909",
      text: xbiz_text_45,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiTodo/NopAiTodo.xbiz",
      rel_path: "nop/ai/model/NopAiTodo/NopAiTodo.xbiz",
      sha256: "4d6abc91cafcc24526949d8518352ba959b42cd7ea316746627fcf3b6cd18d5f",
      text: xbiz_text_46,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiTodo/_NopAiTodo.xbiz",
      rel_path: "nop/ai/model/NopAiTodo/_NopAiTodo.xbiz",
      sha256: "1652709364f4468c1433da70114e7463a8d85bfa9f438d88f5ce111d39bfbe9c",
      text: xbiz_text_47,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiUsageAggregate/NopAiUsageAggregate.xbiz",
      rel_path: "nop/ai/model/NopAiUsageAggregate/NopAiUsageAggregate.xbiz",
      sha256: "06a7dce9755ee8aa373824259e6be36902c04d5b31c4800a604b4a1bb290d102",
      text: xbiz_text_48,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiUsageAggregate/_NopAiUsageAggregate.xbiz",
      rel_path: "nop/ai/model/NopAiUsageAggregate/_NopAiUsageAggregate.xbiz",
      sha256: "f3dc22caa1f7307479aabd6a201ad092f1952523efda0a32efa616e467722529",
      text: xbiz_text_49,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiUserAccount/NopAiUserAccount.xbiz",
      rel_path: "nop/ai/model/NopAiUserAccount/NopAiUserAccount.xbiz",
      sha256: "4393a674f53c3d9a748276f1c414a4d974865aabba149d29f9fa68293841dcb4",
      text: xbiz_text_50,
    },
    {
      path: "nop-ai/nop-ai-service/src/main/resources/_vfs/nop/ai/model/NopAiUserAccount/_NopAiUserAccount.xbiz",
      rel_path: "nop/ai/model/NopAiUserAccount/_NopAiUserAccount.xbiz",
      sha256: "b85e79feb63105713e3d237b7565646d046bc9132d92fa5ace83417c04393165",
      text: xbiz_text_51,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiChannelSession/NopAiChannelSession.xbiz",
      rel_path: "nop/ai/model/NopAiChannelSession/NopAiChannelSession.xbiz",
      sha256: "4203a733d332138872744555d8bc7ba0d187945eff46b33e8ff4e817825343be",
      text: xbiz_text_0,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiChannelSession/_NopAiChannelSession.xbiz",
      rel_path: "nop/ai/model/NopAiChannelSession/_NopAiChannelSession.xbiz",
      sha256: "76aebcd238d800183a5185d1d881db4ba851eb528c90f9269ab681fe19f4f0b2",
      text: xbiz_text_1,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiChatRequest/NopAiChatRequest.xbiz",
      rel_path: "nop/ai/model/NopAiChatRequest/NopAiChatRequest.xbiz",
      sha256: "0f05604f34720c7373fb060a4d397222fe34fe6f398e4a1f54818a76e49e8222",
      text: xbiz_text_2,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiChatRequest/_NopAiChatRequest.xbiz",
      rel_path: "nop/ai/model/NopAiChatRequest/_NopAiChatRequest.xbiz",
      sha256: "c19117a4df0be32737d4cbb16c3dc43cb77bfcb91c585666e2f877fb673b3ba2",
      text: xbiz_text_3,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiChatResponse/NopAiChatResponse.xbiz",
      rel_path: "nop/ai/model/NopAiChatResponse/NopAiChatResponse.xbiz",
      sha256: "8ff7267a920fdcb22a0df2145e12a31693c3b927f7f93417db8cb3da35dbc837",
      text: xbiz_text_4,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiChatResponse/_NopAiChatResponse.xbiz",
      rel_path: "nop/ai/model/NopAiChatResponse/_NopAiChatResponse.xbiz",
      sha256: "7c2c5685ee80dc6f54d41ae92d4a094f5825a81c444969fe6ea5955cba25ce10",
      text: xbiz_text_5,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiEvent/NopAiEvent.xbiz",
      rel_path: "nop/ai/model/NopAiEvent/NopAiEvent.xbiz",
      sha256: "8be89bb95c88f9b3872a96f3a19b195a0796c350e5e82c460299b1aad5c4dc10",
      text: xbiz_text_6,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiEvent/_NopAiEvent.xbiz",
      rel_path: "nop/ai/model/NopAiEvent/_NopAiEvent.xbiz",
      sha256: "637923bed89ac4296ca58e8b5633b4199886db2d97819cc392d23f0257677d01",
      text: xbiz_text_7,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiGatewayToken/NopAiGatewayToken.xbiz",
      rel_path: "nop/ai/model/NopAiGatewayToken/NopAiGatewayToken.xbiz",
      sha256: "67020b49e4952313792593a832128edd4fcc6c7cdc666da5141a0e102f0e40c5",
      text: xbiz_text_8,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiGatewayToken/_NopAiGatewayToken.xbiz",
      rel_path: "nop/ai/model/NopAiGatewayToken/_NopAiGatewayToken.xbiz",
      sha256: "4ee9aeb08739ec00fc35008128a67b57c3b1d339d890a1fd44a2c7984d15fe3f",
      text: xbiz_text_9,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiGenFile/NopAiGenFile.xbiz",
      rel_path: "nop/ai/model/NopAiGenFile/NopAiGenFile.xbiz",
      sha256: "008ad0c8623d68576119fe742484299a601dce89c814368bebe28734e1a96468",
      text: xbiz_text_10,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiGenFile/_NopAiGenFile.xbiz",
      rel_path: "nop/ai/model/NopAiGenFile/_NopAiGenFile.xbiz",
      sha256: "1812b697c8a29ce28ccd679a756f1dd864746290f4abdb3d494fc717d2c32088",
      text: xbiz_text_11,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiGenFileHistory/NopAiGenFileHistory.xbiz",
      rel_path: "nop/ai/model/NopAiGenFileHistory/NopAiGenFileHistory.xbiz",
      sha256: "9959724c0638d07ed33af7504f2526a8b2615e84904ff0e8742b7a7ccec61d37",
      text: xbiz_text_12,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiGenFileHistory/_NopAiGenFileHistory.xbiz",
      rel_path: "nop/ai/model/NopAiGenFileHistory/_NopAiGenFileHistory.xbiz",
      sha256: "6903eb0748ce65f8c4858528bd7cbe9864f70575c662012666189c9ffc23c719",
      text: xbiz_text_13,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiKnowledge/NopAiKnowledge.xbiz",
      rel_path: "nop/ai/model/NopAiKnowledge/NopAiKnowledge.xbiz",
      sha256: "7abb83d1ce6f002e4e362243a01838868e421d1669c095f8ff9d28684a7184fb",
      text: xbiz_text_14,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiKnowledge/_NopAiKnowledge.xbiz",
      rel_path: "nop/ai/model/NopAiKnowledge/_NopAiKnowledge.xbiz",
      sha256: "7207d22a75ed3a43a3552d553fd46578316b13ebc894ed81b516584520f9e45d",
      text: xbiz_text_15,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiModel/NopAiModel.xbiz",
      rel_path: "nop/ai/model/NopAiModel/NopAiModel.xbiz",
      sha256: "753a0404017b64d7a1097b1591a423644d9ef362feb26aad733f7da81f4e2846",
      text: xbiz_text_16,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiModel/_NopAiModel.xbiz",
      rel_path: "nop/ai/model/NopAiModel/_NopAiModel.xbiz",
      sha256: "e6fe780fe65c907f7b1a2f5340345e970f2c46f65fdc3519974c55d5e0c273dc",
      text: xbiz_text_17,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiProject/NopAiProject.xbiz",
      rel_path: "nop/ai/model/NopAiProject/NopAiProject.xbiz",
      sha256: "1d0dd13c9fa642d0c66b609ade9c0aaf6126476147939681db722ab379c4558e",
      text: xbiz_text_18,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiProject/_NopAiProject.xbiz",
      rel_path: "nop/ai/model/NopAiProject/_NopAiProject.xbiz",
      sha256: "39f1e0d76cdacdf63d3ee1a7e3fa47c71a6abc9172f68aa33049fb82a3bef63f",
      text: xbiz_text_19,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiProjectConfig/NopAiProjectConfig.xbiz",
      rel_path: "nop/ai/model/NopAiProjectConfig/NopAiProjectConfig.xbiz",
      sha256: "9ec28a4a983b00b901d1072277820f9591ae3e4ac7293c7c93b92dcaf93ff421",
      text: xbiz_text_20,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiProjectConfig/_NopAiProjectConfig.xbiz",
      rel_path: "nop/ai/model/NopAiProjectConfig/_NopAiProjectConfig.xbiz",
      sha256: "a452d2d848188db3ed029ec440cb95b3d4215c859fa1559d9fa6063bf6237e55",
      text: xbiz_text_21,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiProjectRule/NopAiProjectRule.xbiz",
      rel_path: "nop/ai/model/NopAiProjectRule/NopAiProjectRule.xbiz",
      sha256: "82bbeff7a83d2400d7de72e84387b115d5f6905818c756e7f09c60968a39cfaa",
      text: xbiz_text_22,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiProjectRule/_NopAiProjectRule.xbiz",
      rel_path: "nop/ai/model/NopAiProjectRule/_NopAiProjectRule.xbiz",
      sha256: "1be6554e74c98952b1a6687b06470b6ce439d429e87a597224087518f34827f4",
      text: xbiz_text_23,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiPromptTemplate/NopAiPromptTemplate.xbiz",
      rel_path: "nop/ai/model/NopAiPromptTemplate/NopAiPromptTemplate.xbiz",
      sha256: "fa93f1bed89bc02c519a267f63c0d5112dcbc5b557048cba29359fcc61c00cdb",
      text: xbiz_text_24,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiPromptTemplate/_NopAiPromptTemplate.xbiz",
      rel_path: "nop/ai/model/NopAiPromptTemplate/_NopAiPromptTemplate.xbiz",
      sha256: "ce89eafe94bd02369d1957f52e29bbf4ef09f5cf258b69d96a435596d14f76cd",
      text: xbiz_text_25,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiPromptTemplateHistory/NopAiPromptTemplateHistory.xbiz",
      rel_path: "nop/ai/model/NopAiPromptTemplateHistory/NopAiPromptTemplateHistory.xbiz",
      sha256: "2f2b6b718b557c6baf22b9b143f7a2a5af603b154687bc7709aae907e71adab3",
      text: xbiz_text_26,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiPromptTemplateHistory/_NopAiPromptTemplateHistory.xbiz",
      rel_path: "nop/ai/model/NopAiPromptTemplateHistory/_NopAiPromptTemplateHistory.xbiz",
      sha256: "8e659507db899590ab27913a9131668855a5cbf0cec10eab940f6e4a7bcaf476",
      text: xbiz_text_27,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiQuotaWallet/NopAiQuotaWallet.xbiz",
      rel_path: "nop/ai/model/NopAiQuotaWallet/NopAiQuotaWallet.xbiz",
      sha256: "c91610953a0af0871dfbd616cd2608b459a8f2ac7489ac62c9496a4a1061aa11",
      text: xbiz_text_28,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiQuotaWallet/_NopAiQuotaWallet.xbiz",
      rel_path: "nop/ai/model/NopAiQuotaWallet/_NopAiQuotaWallet.xbiz",
      sha256: "0c741a4b565c4d045edb2f94ec6ed6dbb0d8f108102019f643649e72c595f8c2",
      text: xbiz_text_29,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiRequirement/NopAiRequirement.xbiz",
      rel_path: "nop/ai/model/NopAiRequirement/NopAiRequirement.xbiz",
      sha256: "5d85959aecd87d08cec3335cc92aa4fc32580ff95264b5515be0eab8efac7fb8",
      text: xbiz_text_30,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiRequirement/_NopAiRequirement.xbiz",
      rel_path: "nop/ai/model/NopAiRequirement/_NopAiRequirement.xbiz",
      sha256: "b0c4f05583144ea6c236023ac292cb5f61e03ce4ab85b4712291841e0af189ca",
      text: xbiz_text_31,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiRequirementHistory/NopAiRequirementHistory.xbiz",
      rel_path: "nop/ai/model/NopAiRequirementHistory/NopAiRequirementHistory.xbiz",
      sha256: "c1d6ad6113a1e884aaf3b60c30bb90699ee179cb02fcbff0a7966981d077c0d2",
      text: xbiz_text_32,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiRequirementHistory/_NopAiRequirementHistory.xbiz",
      rel_path: "nop/ai/model/NopAiRequirementHistory/_NopAiRequirementHistory.xbiz",
      sha256: "9fe712dec176e406a8f42f470cd59f28107be6afdc1de67a67aed0b9a4589227",
      text: xbiz_text_33,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiSession/NopAiSession.xbiz",
      rel_path: "nop/ai/model/NopAiSession/NopAiSession.xbiz",
      sha256: "27d146993e5af2dd76d77a488e845923e8bdc26b206699bc85713e99fafb93cf",
      text: xbiz_text_34,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiSession/_NopAiSession.xbiz",
      rel_path: "nop/ai/model/NopAiSession/_NopAiSession.xbiz",
      sha256: "75e5033a1c73f4a99f0fb446e000a20c3cb6cdb98326590fb5558d585fe57726",
      text: xbiz_text_35,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiSessionContext/NopAiSessionContext.xbiz",
      rel_path: "nop/ai/model/NopAiSessionContext/NopAiSessionContext.xbiz",
      sha256: "cd6967724ffe6dece1756e5bf3d8f03cfaf29ad11fa6be4c67682649d0742574",
      text: xbiz_text_36,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiSessionContext/_NopAiSessionContext.xbiz",
      rel_path: "nop/ai/model/NopAiSessionContext/_NopAiSessionContext.xbiz",
      sha256: "eb2be2e611aca98d7c3b8952eafb3ed9359ecf9387763c253f6b79db894fe337",
      text: xbiz_text_37,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiSessionInput/NopAiSessionInput.xbiz",
      rel_path: "nop/ai/model/NopAiSessionInput/NopAiSessionInput.xbiz",
      sha256: "ea620a30b11262231f7d0911d22daedfc06803b4672f9a67a0284f46fc0d89d4",
      text: xbiz_text_38,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiSessionInput/_NopAiSessionInput.xbiz",
      rel_path: "nop/ai/model/NopAiSessionInput/_NopAiSessionInput.xbiz",
      sha256: "837194adffb75e9d36d6f78766d3a49beaec56fa302803463340eb514327497a",
      text: xbiz_text_39,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiSessionMessage/NopAiSessionMessage.xbiz",
      rel_path: "nop/ai/model/NopAiSessionMessage/NopAiSessionMessage.xbiz",
      sha256: "df606636083c1a1b84877e4f0827e301e17445ada347b8bc76925ae26da76369",
      text: xbiz_text_40,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiSessionMessage/_NopAiSessionMessage.xbiz",
      rel_path: "nop/ai/model/NopAiSessionMessage/_NopAiSessionMessage.xbiz",
      sha256: "09dca9c6ced7a03e8c794e0c9ed45db461185c86786c930e363add4a8a942cf3",
      text: xbiz_text_41,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiTestCase/NopAiTestCase.xbiz",
      rel_path: "nop/ai/model/NopAiTestCase/NopAiTestCase.xbiz",
      sha256: "95d6dd53b3e5f474127295fec374e18c32f859aa2eb392ad08c6724d93eca36d",
      text: xbiz_text_42,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiTestCase/_NopAiTestCase.xbiz",
      rel_path: "nop/ai/model/NopAiTestCase/_NopAiTestCase.xbiz",
      sha256: "347b8162cfad602ce01b949539511cfe9b2d7b98a9b75f9889387b20c4b4b8a8",
      text: xbiz_text_43,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiTestResult/NopAiTestResult.xbiz",
      rel_path: "nop/ai/model/NopAiTestResult/NopAiTestResult.xbiz",
      sha256: "eeaa69e80fcc2ae475d2d58042ebe7eb4205a119f2fc406bfaa643cb550141bd",
      text: xbiz_text_44,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiTestResult/_NopAiTestResult.xbiz",
      rel_path: "nop/ai/model/NopAiTestResult/_NopAiTestResult.xbiz",
      sha256: "7b6965fe54c4e60398ce818a20d7dddfafc3a1b269c1840ffc3c11f9aa5dd909",
      text: xbiz_text_45,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiTodo/NopAiTodo.xbiz",
      rel_path: "nop/ai/model/NopAiTodo/NopAiTodo.xbiz",
      sha256: "4d6abc91cafcc24526949d8518352ba959b42cd7ea316746627fcf3b6cd18d5f",
      text: xbiz_text_46,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiTodo/_NopAiTodo.xbiz",
      rel_path: "nop/ai/model/NopAiTodo/_NopAiTodo.xbiz",
      sha256: "1652709364f4468c1433da70114e7463a8d85bfa9f438d88f5ce111d39bfbe9c",
      text: xbiz_text_47,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiUsageAggregate/NopAiUsageAggregate.xbiz",
      rel_path: "nop/ai/model/NopAiUsageAggregate/NopAiUsageAggregate.xbiz",
      sha256: "06a7dce9755ee8aa373824259e6be36902c04d5b31c4800a604b4a1bb290d102",
      text: xbiz_text_48,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiUsageAggregate/_NopAiUsageAggregate.xbiz",
      rel_path: "nop/ai/model/NopAiUsageAggregate/_NopAiUsageAggregate.xbiz",
      sha256: "f3dc22caa1f7307479aabd6a201ad092f1952523efda0a32efa616e467722529",
      text: xbiz_text_49,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiUserAccount/NopAiUserAccount.xbiz",
      rel_path: "nop/ai/model/NopAiUserAccount/NopAiUserAccount.xbiz",
      sha256: "4393a674f53c3d9a748276f1c414a4d974865aabba149d29f9fa68293841dcb4",
      text: xbiz_text_50,
    },
    {
      path: "nop-ai/nop-ai-service/target/classes/_vfs/nop/ai/model/NopAiUserAccount/_NopAiUserAccount.xbiz",
      rel_path: "nop/ai/model/NopAiUserAccount/_NopAiUserAccount.xbiz",
      sha256: "b85e79feb63105713e3d237b7565646d046bc9132d92fa5ace83417c04393165",
      text: xbiz_text_51,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthDept/NopAuthDept.xbiz",
      rel_path: "nop/auth/model/NopAuthDept/NopAuthDept.xbiz",
      sha256: "604b947057f90e6a91866ece6b1378a00d7a0de080c3a42ee92081e4ab69fc08",
      text: xbiz_text_52,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthDept/_NopAuthDept.xbiz",
      rel_path: "nop/auth/model/NopAuthDept/_NopAuthDept.xbiz",
      sha256: "1d6c73ecc734e24a8b6893f53897549488b11f872ca2f868caf57b86f164edba",
      text: xbiz_text_53,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthEmailCode/NopAuthEmailCode.xbiz",
      rel_path: "nop/auth/model/NopAuthEmailCode/NopAuthEmailCode.xbiz",
      sha256: "2c5104ddd8e99c5a26a935958275d33513f92211a05a712bcdc1026ab6355f99",
      text: xbiz_text_54,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthEmailCode/_NopAuthEmailCode.xbiz",
      rel_path: "nop/auth/model/NopAuthEmailCode/_NopAuthEmailCode.xbiz",
      sha256: "e397a723a6b4fccd583af5a186547d2156b4b03ec86757c7b444a3ca9c103551",
      text: xbiz_text_55,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthExtLogin/NopAuthExtLogin.xbiz",
      rel_path: "nop/auth/model/NopAuthExtLogin/NopAuthExtLogin.xbiz",
      sha256: "5813d3e793932fefe86ac11abf6fadac0c3daa46fa9f998273f22ad60c3be514",
      text: xbiz_text_56,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthExtLogin/_NopAuthExtLogin.xbiz",
      rel_path: "nop/auth/model/NopAuthExtLogin/_NopAuthExtLogin.xbiz",
      sha256: "1b5d3576be5763a8d648b5a26fdc3f449382c9b26c9f80d9126ca8fe64689e97",
      text: xbiz_text_57,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthGroup/NopAuthGroup.xbiz",
      rel_path: "nop/auth/model/NopAuthGroup/NopAuthGroup.xbiz",
      sha256: "05744ef3b9c8b335308e501a58e389579ff8d7063fb3f5b8580a537dc9b88dae",
      text: xbiz_text_58,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthGroup/_NopAuthGroup.xbiz",
      rel_path: "nop/auth/model/NopAuthGroup/_NopAuthGroup.xbiz",
      sha256: "e284fd76df27470d5b8ca5467d9bd254f3d0f0094b4f2758a3e59a7d0063976a",
      text: xbiz_text_59,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthGroupDept/NopAuthGroupDept.xbiz",
      rel_path: "nop/auth/model/NopAuthGroupDept/NopAuthGroupDept.xbiz",
      sha256: "62ca40cb428c520ab54277cd1aa83001b6ed797f21878b081da8a7bd546f6853",
      text: xbiz_text_60,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthGroupDept/_NopAuthGroupDept.xbiz",
      rel_path: "nop/auth/model/NopAuthGroupDept/_NopAuthGroupDept.xbiz",
      sha256: "f9146d15c776c216b0281c930b2c46005056ec42a98466ab52b5afb926b20a49",
      text: xbiz_text_61,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthGroupUser/NopAuthGroupUser.xbiz",
      rel_path: "nop/auth/model/NopAuthGroupUser/NopAuthGroupUser.xbiz",
      sha256: "1ed609e4b940f4dccc1f9dbaf9c27e551c31c38b9f2ebc5dbfa96e39acf96d08",
      text: xbiz_text_62,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthGroupUser/_NopAuthGroupUser.xbiz",
      rel_path: "nop/auth/model/NopAuthGroupUser/_NopAuthGroupUser.xbiz",
      sha256: "369e4de6f4eecefc5fa969ce44116e17cd306bb9c62d78bb5f84debe74e100c6",
      text: xbiz_text_63,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthLoginAttempt/NopAuthLoginAttempt.xbiz",
      rel_path: "nop/auth/model/NopAuthLoginAttempt/NopAuthLoginAttempt.xbiz",
      sha256: "2383ddf7784fa3467b01134b8db56c12ab9284b8b815f57ad9d35bec63fe15c2",
      text: xbiz_text_64,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthLoginAttempt/_NopAuthLoginAttempt.xbiz",
      rel_path: "nop/auth/model/NopAuthLoginAttempt/_NopAuthLoginAttempt.xbiz",
      sha256: "5839c50a58587d477ecb07fb1b0c0897c5dc7a15b05ed9474a483609a8c8b31e",
      text: xbiz_text_65,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthMfaChallenge/NopAuthMfaChallenge.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaChallenge/NopAuthMfaChallenge.xbiz",
      sha256: "c94127bf6cbcb3db65318bf669153898932a8d95d946a092b9c70b81d449b634",
      text: xbiz_text_66,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthMfaChallenge/_NopAuthMfaChallenge.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaChallenge/_NopAuthMfaChallenge.xbiz",
      sha256: "5ebaa4d029b0451a24aaeb8389ff5e431ecdf7f7601ba02b3cb932e0cc617c95",
      text: xbiz_text_67,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthMfaCredential/NopAuthMfaCredential.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaCredential/NopAuthMfaCredential.xbiz",
      sha256: "1e6737de1fd1ba9e5b8a24d38ba38a1558ebeec9d458c77aa262e5d412c30c23",
      text: xbiz_text_68,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthMfaCredential/_NopAuthMfaCredential.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaCredential/_NopAuthMfaCredential.xbiz",
      sha256: "fd12ff402e0786021aa6eaaa6159a46c62f9af02ce4f04132a0ab0e5a82181d8",
      text: xbiz_text_69,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthMfaRecoveryCode/NopAuthMfaRecoveryCode.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaRecoveryCode/NopAuthMfaRecoveryCode.xbiz",
      sha256: "ab6a8971d9bb526e0869f9965585e40c788037f72fc108a83129e037fc5cfd15",
      text: xbiz_text_70,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthMfaRecoveryCode/_NopAuthMfaRecoveryCode.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaRecoveryCode/_NopAuthMfaRecoveryCode.xbiz",
      sha256: "bbc3cc6e963133c2646e1d771b9d6f76ac06b1e25c59510e0cc272e63bc8a98a",
      text: xbiz_text_71,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthMfaSetting/NopAuthMfaSetting.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaSetting/NopAuthMfaSetting.xbiz",
      sha256: "dd527dd47ad630f17b38f0b0268914ece87dbeca8d90d97300ae74eb68383b3e",
      text: xbiz_text_72,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthMfaSetting/_NopAuthMfaSetting.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaSetting/_NopAuthMfaSetting.xbiz",
      sha256: "17740cdb6128187ba07e8f009b051edc79637a41e25aebf01f2574f992745ec7",
      text: xbiz_text_73,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthMfaTrustedDevice/NopAuthMfaTrustedDevice.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaTrustedDevice/NopAuthMfaTrustedDevice.xbiz",
      sha256: "ee1349160d95d02ec885fb3af2dc41d363888788224606ba5d44fadc945274c0",
      text: xbiz_text_74,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthMfaTrustedDevice/_NopAuthMfaTrustedDevice.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaTrustedDevice/_NopAuthMfaTrustedDevice.xbiz",
      sha256: "bfde69ef06a2d0a9af3ca0aaf21e555cd1f3b20e5a1a4eeba981d34e31b68036",
      text: xbiz_text_75,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthOpLog/NopAuthOpLog.xbiz",
      rel_path: "nop/auth/model/NopAuthOpLog/NopAuthOpLog.xbiz",
      sha256: "9425779aecad3b6e47f658b05ee8482bf11a367bdecd804027fb37e92635f44c",
      text: xbiz_text_76,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthOpLog/_NopAuthOpLog.xbiz",
      rel_path: "nop/auth/model/NopAuthOpLog/_NopAuthOpLog.xbiz",
      sha256: "2b95faca0e6c0e6bc9354ac05a82c4b4b1e5dd7261ae6bbd43a4249157523426",
      text: xbiz_text_77,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthPosition/NopAuthPosition.xbiz",
      rel_path: "nop/auth/model/NopAuthPosition/NopAuthPosition.xbiz",
      sha256: "1dac999c7573a88f7b2aea62dd4fb47ab14004a5f7bd22c9c19d178146a781b3",
      text: xbiz_text_78,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthPosition/_NopAuthPosition.xbiz",
      rel_path: "nop/auth/model/NopAuthPosition/_NopAuthPosition.xbiz",
      sha256: "28e87727eedf3fe3d8e120ec284b57bbdc1dbda1f02dd1b380a58b13718b1d30",
      text: xbiz_text_79,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthRateLimitCounter/NopAuthRateLimitCounter.xbiz",
      rel_path: "nop/auth/model/NopAuthRateLimitCounter/NopAuthRateLimitCounter.xbiz",
      sha256: "8499ac89c3f3424451864f21b7a7b4fd035d3cd84d3bc7179dff50b6b5d26b74",
      text: xbiz_text_80,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthRateLimitCounter/_NopAuthRateLimitCounter.xbiz",
      rel_path: "nop/auth/model/NopAuthRateLimitCounter/_NopAuthRateLimitCounter.xbiz",
      sha256: "28f04f16a8b4c48b61d812cfd64f3dfbfe86954b11bbdf63ba9d54d96660b390",
      text: xbiz_text_81,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthResource/NopAuthResource.xbiz",
      rel_path: "nop/auth/model/NopAuthResource/NopAuthResource.xbiz",
      sha256: "5b0264707373e388ff8aa35fef2abe2d0d6b42a31e2e048ce189954c6a4e6c99",
      text: xbiz_text_82,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthResource/_NopAuthResource.xbiz",
      rel_path: "nop/auth/model/NopAuthResource/_NopAuthResource.xbiz",
      sha256: "fc0a55715c79aaed75feb5f1f6ce73862c5e703e5e100d04de7f5e5648acf8b3",
      text: xbiz_text_83,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthRole/NopAuthRole.xbiz",
      rel_path: "nop/auth/model/NopAuthRole/NopAuthRole.xbiz",
      sha256: "161246e258912a955e9a83ff5217755b0f4ac16ba3f86b8dbcb6c1c181e3d98c",
      text: xbiz_text_84,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthRole/_NopAuthRole.xbiz",
      rel_path: "nop/auth/model/NopAuthRole/_NopAuthRole.xbiz",
      sha256: "7698457a2c7b30d332984240b0ceb142939d9d2a89a8daa99d6a1f4ba8e6736b",
      text: xbiz_text_85,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthRoleDataAuth/NopAuthRoleDataAuth.xbiz",
      rel_path: "nop/auth/model/NopAuthRoleDataAuth/NopAuthRoleDataAuth.xbiz",
      sha256: "22a22bb476bdb160720d1c141c64238fa8b9bab549f4617d3d30f2adbc845bd7",
      text: xbiz_text_86,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthRoleDataAuth/_NopAuthRoleDataAuth.xbiz",
      rel_path: "nop/auth/model/NopAuthRoleDataAuth/_NopAuthRoleDataAuth.xbiz",
      sha256: "880b06188d4c7449a85f54a50a0246c88425225d82f25ddc5bdbf21294b757b8",
      text: xbiz_text_87,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthRoleMfaPolicy/NopAuthRoleMfaPolicy.xbiz",
      rel_path: "nop/auth/model/NopAuthRoleMfaPolicy/NopAuthRoleMfaPolicy.xbiz",
      sha256: "88ac2f888f70d90d0382bc322e313c4092410e5983ade7e506ce69dec11f959a",
      text: xbiz_text_88,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthRoleMfaPolicy/_NopAuthRoleMfaPolicy.xbiz",
      rel_path: "nop/auth/model/NopAuthRoleMfaPolicy/_NopAuthRoleMfaPolicy.xbiz",
      sha256: "33a5c858a2cbf2eac0f44d45d96c61d69d4c4337dde574710b6c4224ed45d3ff",
      text: xbiz_text_89,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthRoleResource/NopAuthRoleResource.xbiz",
      rel_path: "nop/auth/model/NopAuthRoleResource/NopAuthRoleResource.xbiz",
      sha256: "5262aa1bc269457a215b1ce2caa12f16d7c23c2d842f8a6e206b212f893d02be",
      text: xbiz_text_90,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthRoleResource/_NopAuthRoleResource.xbiz",
      rel_path: "nop/auth/model/NopAuthRoleResource/_NopAuthRoleResource.xbiz",
      sha256: "354a6264ea56c066380b401b4b94ebb8c0c466e8cd4556161430274fd641b441",
      text: xbiz_text_91,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthSession/NopAuthSession.xbiz",
      rel_path: "nop/auth/model/NopAuthSession/NopAuthSession.xbiz",
      sha256: "b68301160d123433336163df88e57ba10d53431a6e8a1a22b11547c957fd9324",
      text: xbiz_text_92,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthSession/_NopAuthSession.xbiz",
      rel_path: "nop/auth/model/NopAuthSession/_NopAuthSession.xbiz",
      sha256: "d29a8b0e24c0c3ef3de6a9e4c21b9eaaa1f21465e28f314467d7de6248474325",
      text: xbiz_text_93,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthSite/NopAuthSite.xbiz",
      rel_path: "nop/auth/model/NopAuthSite/NopAuthSite.xbiz",
      sha256: "3ecda50371c7d2e58c9f444ec2a629cad4cde54adb98a9980093d981a8d92b80",
      text: xbiz_text_94,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthSite/_NopAuthSite.xbiz",
      rel_path: "nop/auth/model/NopAuthSite/_NopAuthSite.xbiz",
      sha256: "9a3c7091ff8ee37fee4bed0173939e6c4864b1f380d57bc2470074e06c24487a",
      text: xbiz_text_95,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthSmsCode/NopAuthSmsCode.xbiz",
      rel_path: "nop/auth/model/NopAuthSmsCode/NopAuthSmsCode.xbiz",
      sha256: "7621d702dc2f311371d69bfe69a6f5bda0d32a2951c4fda8dea6b7b9fa07e8fd",
      text: xbiz_text_96,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthSmsCode/_NopAuthSmsCode.xbiz",
      rel_path: "nop/auth/model/NopAuthSmsCode/_NopAuthSmsCode.xbiz",
      sha256: "2bc3e82cd0039a773365bf7071f5fc3a813289e9c4438b2d9f2d2f2140abf0ba",
      text: xbiz_text_97,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthTenant/NopAuthTenant.xbiz",
      rel_path: "nop/auth/model/NopAuthTenant/NopAuthTenant.xbiz",
      sha256: "b1bf6203f4aa20a52eb47f91b63e1397da83827aa4e1ee206e23a9b43fe007b8",
      text: xbiz_text_98,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthTenant/_NopAuthTenant.xbiz",
      rel_path: "nop/auth/model/NopAuthTenant/_NopAuthTenant.xbiz",
      sha256: "2cf682677a7840aaa26572c7859f8a03b528262ddb8f6d2cbd8cb5cea1414af5",
      text: xbiz_text_99,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthUser/NopAuthUser.xbiz",
      rel_path: "nop/auth/model/NopAuthUser/NopAuthUser.xbiz",
      sha256: "72395b942047f60127c0ba99b5cbe69fe5ea5363dbb5be253afc331faceee370",
      text: xbiz_text_100,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthUser/NopAuthUser_tenant.xbiz",
      rel_path: "nop/auth/model/NopAuthUser/NopAuthUser_tenant.xbiz",
      sha256: "3ceb36db448d15f0aa73de59add42cb533bff94cac01c38504615d4c8787ebe6",
      text: xbiz_text_101,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthUser/_NopAuthUser.xbiz",
      rel_path: "nop/auth/model/NopAuthUser/_NopAuthUser.xbiz",
      sha256: "260aa97fc7f066477f5ec0cbf2c575500cb6a148cf5be3aa3133f7b051b178da",
      text: xbiz_text_102,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthUserRole/NopAuthUserRole.xbiz",
      rel_path: "nop/auth/model/NopAuthUserRole/NopAuthUserRole.xbiz",
      sha256: "bce7ed2aba1a30aa134db1d80d0d5db317572d8b683f1b87fad6d1af6a108874",
      text: xbiz_text_103,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthUserRole/_NopAuthUserRole.xbiz",
      rel_path: "nop/auth/model/NopAuthUserRole/_NopAuthUserRole.xbiz",
      sha256: "017e6bea44d5c127bc4bf743c7fd4e5e2ed113a901aacb65545a349e8d8aaf66",
      text: xbiz_text_104,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthUserSubstitution/NopAuthUserSubstitution.xbiz",
      rel_path: "nop/auth/model/NopAuthUserSubstitution/NopAuthUserSubstitution.xbiz",
      sha256: "6bbc09b5970f81d644a8b518056b53e340ec64d165bf2d085e5e41aba87592be",
      text: xbiz_text_105,
    },
    {
      path: "nop-auth/nop-auth-service/src/main/resources/_vfs/nop/auth/model/NopAuthUserSubstitution/_NopAuthUserSubstitution.xbiz",
      rel_path: "nop/auth/model/NopAuthUserSubstitution/_NopAuthUserSubstitution.xbiz",
      sha256: "53641f17fb9615609047c3afbd77c1c575550aa0fec8e9d2e3d41a8b98203eb3",
      text: xbiz_text_106,
    },
    {
      path: "nop-auth/nop-auth-service/src/test/resources/_vfs/_delta/default/nop/auth/model/NopAuthRole/NopAuthRole.xbiz",
      rel_path: "_delta/default/nop/auth/model/NopAuthRole/NopAuthRole.xbiz",
      sha256: "860a93f4155ce9bfc53c48043df98b0e4fc99fc2c29bcc769a436eb923166aa9",
      text: xbiz_text_107,
    },
    {
      path: "nop-auth/nop-auth-service/src/test/resources/_vfs/_delta/default/nop/auth/model/NopAuthSite/NopAuthSite.xbiz",
      rel_path: "_delta/default/nop/auth/model/NopAuthSite/NopAuthSite.xbiz",
      sha256: "3f8398e57d3e92a3baceabe78e1b068e4ef2b2457be17308b87564cd55f18b76",
      text: xbiz_text_108,
    },
    {
      path: "nop-auth/nop-auth-service/src/test/resources/_vfs/_delta/default/nop/auth/model/NopAuthUser/NopAuthUser.xbiz",
      rel_path: "_delta/default/nop/auth/model/NopAuthUser/NopAuthUser.xbiz",
      sha256: "596e470c9bef76d8ad8b7fdc4b85158bdb80d747be71859552f586c49ebe20f0",
      text: xbiz_text_109,
    },
    {
      path: "nop-auth/nop-auth-service/src/test/resources/_vfs/nop/auth/model/NopAuthUser/NopAuthUserEx.xbiz",
      rel_path: "nop/auth/model/NopAuthUser/NopAuthUserEx.xbiz",
      sha256: "64c47985b744b8ed7761d664487930e16e29a921881afb28cd2424b3cd58d7d8",
      text: xbiz_text_110,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthDept/NopAuthDept.xbiz",
      rel_path: "nop/auth/model/NopAuthDept/NopAuthDept.xbiz",
      sha256: "604b947057f90e6a91866ece6b1378a00d7a0de080c3a42ee92081e4ab69fc08",
      text: xbiz_text_52,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthDept/_NopAuthDept.xbiz",
      rel_path: "nop/auth/model/NopAuthDept/_NopAuthDept.xbiz",
      sha256: "1d6c73ecc734e24a8b6893f53897549488b11f872ca2f868caf57b86f164edba",
      text: xbiz_text_53,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthEmailCode/NopAuthEmailCode.xbiz",
      rel_path: "nop/auth/model/NopAuthEmailCode/NopAuthEmailCode.xbiz",
      sha256: "2c5104ddd8e99c5a26a935958275d33513f92211a05a712bcdc1026ab6355f99",
      text: xbiz_text_54,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthEmailCode/_NopAuthEmailCode.xbiz",
      rel_path: "nop/auth/model/NopAuthEmailCode/_NopAuthEmailCode.xbiz",
      sha256: "e397a723a6b4fccd583af5a186547d2156b4b03ec86757c7b444a3ca9c103551",
      text: xbiz_text_55,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthExtLogin/NopAuthExtLogin.xbiz",
      rel_path: "nop/auth/model/NopAuthExtLogin/NopAuthExtLogin.xbiz",
      sha256: "5813d3e793932fefe86ac11abf6fadac0c3daa46fa9f998273f22ad60c3be514",
      text: xbiz_text_56,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthExtLogin/_NopAuthExtLogin.xbiz",
      rel_path: "nop/auth/model/NopAuthExtLogin/_NopAuthExtLogin.xbiz",
      sha256: "1b5d3576be5763a8d648b5a26fdc3f449382c9b26c9f80d9126ca8fe64689e97",
      text: xbiz_text_57,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthGroup/NopAuthGroup.xbiz",
      rel_path: "nop/auth/model/NopAuthGroup/NopAuthGroup.xbiz",
      sha256: "05744ef3b9c8b335308e501a58e389579ff8d7063fb3f5b8580a537dc9b88dae",
      text: xbiz_text_58,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthGroup/_NopAuthGroup.xbiz",
      rel_path: "nop/auth/model/NopAuthGroup/_NopAuthGroup.xbiz",
      sha256: "e284fd76df27470d5b8ca5467d9bd254f3d0f0094b4f2758a3e59a7d0063976a",
      text: xbiz_text_59,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthGroupDept/NopAuthGroupDept.xbiz",
      rel_path: "nop/auth/model/NopAuthGroupDept/NopAuthGroupDept.xbiz",
      sha256: "62ca40cb428c520ab54277cd1aa83001b6ed797f21878b081da8a7bd546f6853",
      text: xbiz_text_60,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthGroupDept/_NopAuthGroupDept.xbiz",
      rel_path: "nop/auth/model/NopAuthGroupDept/_NopAuthGroupDept.xbiz",
      sha256: "f9146d15c776c216b0281c930b2c46005056ec42a98466ab52b5afb926b20a49",
      text: xbiz_text_61,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthGroupUser/NopAuthGroupUser.xbiz",
      rel_path: "nop/auth/model/NopAuthGroupUser/NopAuthGroupUser.xbiz",
      sha256: "1ed609e4b940f4dccc1f9dbaf9c27e551c31c38b9f2ebc5dbfa96e39acf96d08",
      text: xbiz_text_62,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthGroupUser/_NopAuthGroupUser.xbiz",
      rel_path: "nop/auth/model/NopAuthGroupUser/_NopAuthGroupUser.xbiz",
      sha256: "369e4de6f4eecefc5fa969ce44116e17cd306bb9c62d78bb5f84debe74e100c6",
      text: xbiz_text_63,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthLoginAttempt/NopAuthLoginAttempt.xbiz",
      rel_path: "nop/auth/model/NopAuthLoginAttempt/NopAuthLoginAttempt.xbiz",
      sha256: "2383ddf7784fa3467b01134b8db56c12ab9284b8b815f57ad9d35bec63fe15c2",
      text: xbiz_text_64,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthLoginAttempt/_NopAuthLoginAttempt.xbiz",
      rel_path: "nop/auth/model/NopAuthLoginAttempt/_NopAuthLoginAttempt.xbiz",
      sha256: "5839c50a58587d477ecb07fb1b0c0897c5dc7a15b05ed9474a483609a8c8b31e",
      text: xbiz_text_65,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthMfaChallenge/NopAuthMfaChallenge.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaChallenge/NopAuthMfaChallenge.xbiz",
      sha256: "c94127bf6cbcb3db65318bf669153898932a8d95d946a092b9c70b81d449b634",
      text: xbiz_text_66,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthMfaChallenge/_NopAuthMfaChallenge.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaChallenge/_NopAuthMfaChallenge.xbiz",
      sha256: "5ebaa4d029b0451a24aaeb8389ff5e431ecdf7f7601ba02b3cb932e0cc617c95",
      text: xbiz_text_67,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthMfaCredential/NopAuthMfaCredential.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaCredential/NopAuthMfaCredential.xbiz",
      sha256: "1e6737de1fd1ba9e5b8a24d38ba38a1558ebeec9d458c77aa262e5d412c30c23",
      text: xbiz_text_68,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthMfaCredential/_NopAuthMfaCredential.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaCredential/_NopAuthMfaCredential.xbiz",
      sha256: "fd12ff402e0786021aa6eaaa6159a46c62f9af02ce4f04132a0ab0e5a82181d8",
      text: xbiz_text_69,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthMfaRecoveryCode/NopAuthMfaRecoveryCode.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaRecoveryCode/NopAuthMfaRecoveryCode.xbiz",
      sha256: "ab6a8971d9bb526e0869f9965585e40c788037f72fc108a83129e037fc5cfd15",
      text: xbiz_text_70,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthMfaRecoveryCode/_NopAuthMfaRecoveryCode.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaRecoveryCode/_NopAuthMfaRecoveryCode.xbiz",
      sha256: "bbc3cc6e963133c2646e1d771b9d6f76ac06b1e25c59510e0cc272e63bc8a98a",
      text: xbiz_text_71,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthMfaSetting/NopAuthMfaSetting.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaSetting/NopAuthMfaSetting.xbiz",
      sha256: "dd527dd47ad630f17b38f0b0268914ece87dbeca8d90d97300ae74eb68383b3e",
      text: xbiz_text_72,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthMfaSetting/_NopAuthMfaSetting.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaSetting/_NopAuthMfaSetting.xbiz",
      sha256: "17740cdb6128187ba07e8f009b051edc79637a41e25aebf01f2574f992745ec7",
      text: xbiz_text_73,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthMfaTrustedDevice/NopAuthMfaTrustedDevice.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaTrustedDevice/NopAuthMfaTrustedDevice.xbiz",
      sha256: "ee1349160d95d02ec885fb3af2dc41d363888788224606ba5d44fadc945274c0",
      text: xbiz_text_74,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthMfaTrustedDevice/_NopAuthMfaTrustedDevice.xbiz",
      rel_path: "nop/auth/model/NopAuthMfaTrustedDevice/_NopAuthMfaTrustedDevice.xbiz",
      sha256: "bfde69ef06a2d0a9af3ca0aaf21e555cd1f3b20e5a1a4eeba981d34e31b68036",
      text: xbiz_text_75,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthOpLog/NopAuthOpLog.xbiz",
      rel_path: "nop/auth/model/NopAuthOpLog/NopAuthOpLog.xbiz",
      sha256: "9425779aecad3b6e47f658b05ee8482bf11a367bdecd804027fb37e92635f44c",
      text: xbiz_text_76,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthOpLog/_NopAuthOpLog.xbiz",
      rel_path: "nop/auth/model/NopAuthOpLog/_NopAuthOpLog.xbiz",
      sha256: "2b95faca0e6c0e6bc9354ac05a82c4b4b1e5dd7261ae6bbd43a4249157523426",
      text: xbiz_text_77,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthPosition/NopAuthPosition.xbiz",
      rel_path: "nop/auth/model/NopAuthPosition/NopAuthPosition.xbiz",
      sha256: "1dac999c7573a88f7b2aea62dd4fb47ab14004a5f7bd22c9c19d178146a781b3",
      text: xbiz_text_78,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthPosition/_NopAuthPosition.xbiz",
      rel_path: "nop/auth/model/NopAuthPosition/_NopAuthPosition.xbiz",
      sha256: "28e87727eedf3fe3d8e120ec284b57bbdc1dbda1f02dd1b380a58b13718b1d30",
      text: xbiz_text_79,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthRateLimitCounter/NopAuthRateLimitCounter.xbiz",
      rel_path: "nop/auth/model/NopAuthRateLimitCounter/NopAuthRateLimitCounter.xbiz",
      sha256: "8499ac89c3f3424451864f21b7a7b4fd035d3cd84d3bc7179dff50b6b5d26b74",
      text: xbiz_text_80,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthRateLimitCounter/_NopAuthRateLimitCounter.xbiz",
      rel_path: "nop/auth/model/NopAuthRateLimitCounter/_NopAuthRateLimitCounter.xbiz",
      sha256: "28f04f16a8b4c48b61d812cfd64f3dfbfe86954b11bbdf63ba9d54d96660b390",
      text: xbiz_text_81,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthResource/NopAuthResource.xbiz",
      rel_path: "nop/auth/model/NopAuthResource/NopAuthResource.xbiz",
      sha256: "5b0264707373e388ff8aa35fef2abe2d0d6b42a31e2e048ce189954c6a4e6c99",
      text: xbiz_text_82,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthResource/_NopAuthResource.xbiz",
      rel_path: "nop/auth/model/NopAuthResource/_NopAuthResource.xbiz",
      sha256: "fc0a55715c79aaed75feb5f1f6ce73862c5e703e5e100d04de7f5e5648acf8b3",
      text: xbiz_text_83,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthRole/NopAuthRole.xbiz",
      rel_path: "nop/auth/model/NopAuthRole/NopAuthRole.xbiz",
      sha256: "161246e258912a955e9a83ff5217755b0f4ac16ba3f86b8dbcb6c1c181e3d98c",
      text: xbiz_text_84,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthRole/_NopAuthRole.xbiz",
      rel_path: "nop/auth/model/NopAuthRole/_NopAuthRole.xbiz",
      sha256: "7698457a2c7b30d332984240b0ceb142939d9d2a89a8daa99d6a1f4ba8e6736b",
      text: xbiz_text_85,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthRoleDataAuth/NopAuthRoleDataAuth.xbiz",
      rel_path: "nop/auth/model/NopAuthRoleDataAuth/NopAuthRoleDataAuth.xbiz",
      sha256: "22a22bb476bdb160720d1c141c64238fa8b9bab549f4617d3d30f2adbc845bd7",
      text: xbiz_text_86,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthRoleDataAuth/_NopAuthRoleDataAuth.xbiz",
      rel_path: "nop/auth/model/NopAuthRoleDataAuth/_NopAuthRoleDataAuth.xbiz",
      sha256: "880b06188d4c7449a85f54a50a0246c88425225d82f25ddc5bdbf21294b757b8",
      text: xbiz_text_87,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthRoleMfaPolicy/NopAuthRoleMfaPolicy.xbiz",
      rel_path: "nop/auth/model/NopAuthRoleMfaPolicy/NopAuthRoleMfaPolicy.xbiz",
      sha256: "88ac2f888f70d90d0382bc322e313c4092410e5983ade7e506ce69dec11f959a",
      text: xbiz_text_88,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthRoleMfaPolicy/_NopAuthRoleMfaPolicy.xbiz",
      rel_path: "nop/auth/model/NopAuthRoleMfaPolicy/_NopAuthRoleMfaPolicy.xbiz",
      sha256: "33a5c858a2cbf2eac0f44d45d96c61d69d4c4337dde574710b6c4224ed45d3ff",
      text: xbiz_text_89,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthRoleResource/NopAuthRoleResource.xbiz",
      rel_path: "nop/auth/model/NopAuthRoleResource/NopAuthRoleResource.xbiz",
      sha256: "5262aa1bc269457a215b1ce2caa12f16d7c23c2d842f8a6e206b212f893d02be",
      text: xbiz_text_90,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthRoleResource/_NopAuthRoleResource.xbiz",
      rel_path: "nop/auth/model/NopAuthRoleResource/_NopAuthRoleResource.xbiz",
      sha256: "354a6264ea56c066380b401b4b94ebb8c0c466e8cd4556161430274fd641b441",
      text: xbiz_text_91,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthSession/NopAuthSession.xbiz",
      rel_path: "nop/auth/model/NopAuthSession/NopAuthSession.xbiz",
      sha256: "b68301160d123433336163df88e57ba10d53431a6e8a1a22b11547c957fd9324",
      text: xbiz_text_92,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthSession/_NopAuthSession.xbiz",
      rel_path: "nop/auth/model/NopAuthSession/_NopAuthSession.xbiz",
      sha256: "d29a8b0e24c0c3ef3de6a9e4c21b9eaaa1f21465e28f314467d7de6248474325",
      text: xbiz_text_93,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthSite/NopAuthSite.xbiz",
      rel_path: "nop/auth/model/NopAuthSite/NopAuthSite.xbiz",
      sha256: "3ecda50371c7d2e58c9f444ec2a629cad4cde54adb98a9980093d981a8d92b80",
      text: xbiz_text_94,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthSite/_NopAuthSite.xbiz",
      rel_path: "nop/auth/model/NopAuthSite/_NopAuthSite.xbiz",
      sha256: "9a3c7091ff8ee37fee4bed0173939e6c4864b1f380d57bc2470074e06c24487a",
      text: xbiz_text_95,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthSmsCode/NopAuthSmsCode.xbiz",
      rel_path: "nop/auth/model/NopAuthSmsCode/NopAuthSmsCode.xbiz",
      sha256: "7621d702dc2f311371d69bfe69a6f5bda0d32a2951c4fda8dea6b7b9fa07e8fd",
      text: xbiz_text_96,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthSmsCode/_NopAuthSmsCode.xbiz",
      rel_path: "nop/auth/model/NopAuthSmsCode/_NopAuthSmsCode.xbiz",
      sha256: "2bc3e82cd0039a773365bf7071f5fc3a813289e9c4438b2d9f2d2f2140abf0ba",
      text: xbiz_text_97,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthTenant/NopAuthTenant.xbiz",
      rel_path: "nop/auth/model/NopAuthTenant/NopAuthTenant.xbiz",
      sha256: "b1bf6203f4aa20a52eb47f91b63e1397da83827aa4e1ee206e23a9b43fe007b8",
      text: xbiz_text_98,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthTenant/_NopAuthTenant.xbiz",
      rel_path: "nop/auth/model/NopAuthTenant/_NopAuthTenant.xbiz",
      sha256: "2cf682677a7840aaa26572c7859f8a03b528262ddb8f6d2cbd8cb5cea1414af5",
      text: xbiz_text_99,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthUser/NopAuthUser.xbiz",
      rel_path: "nop/auth/model/NopAuthUser/NopAuthUser.xbiz",
      sha256: "72395b942047f60127c0ba99b5cbe69fe5ea5363dbb5be253afc331faceee370",
      text: xbiz_text_100,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthUser/NopAuthUser_tenant.xbiz",
      rel_path: "nop/auth/model/NopAuthUser/NopAuthUser_tenant.xbiz",
      sha256: "3ceb36db448d15f0aa73de59add42cb533bff94cac01c38504615d4c8787ebe6",
      text: xbiz_text_101,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthUser/_NopAuthUser.xbiz",
      rel_path: "nop/auth/model/NopAuthUser/_NopAuthUser.xbiz",
      sha256: "260aa97fc7f066477f5ec0cbf2c575500cb6a148cf5be3aa3133f7b051b178da",
      text: xbiz_text_102,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthUserRole/NopAuthUserRole.xbiz",
      rel_path: "nop/auth/model/NopAuthUserRole/NopAuthUserRole.xbiz",
      sha256: "bce7ed2aba1a30aa134db1d80d0d5db317572d8b683f1b87fad6d1af6a108874",
      text: xbiz_text_103,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthUserRole/_NopAuthUserRole.xbiz",
      rel_path: "nop/auth/model/NopAuthUserRole/_NopAuthUserRole.xbiz",
      sha256: "017e6bea44d5c127bc4bf743c7fd4e5e2ed113a901aacb65545a349e8d8aaf66",
      text: xbiz_text_104,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthUserSubstitution/NopAuthUserSubstitution.xbiz",
      rel_path: "nop/auth/model/NopAuthUserSubstitution/NopAuthUserSubstitution.xbiz",
      sha256: "6bbc09b5970f81d644a8b518056b53e340ec64d165bf2d085e5e41aba87592be",
      text: xbiz_text_105,
    },
    {
      path: "nop-auth/nop-auth-service/target/classes/_vfs/nop/auth/model/NopAuthUserSubstitution/_NopAuthUserSubstitution.xbiz",
      rel_path: "nop/auth/model/NopAuthUserSubstitution/_NopAuthUserSubstitution.xbiz",
      sha256: "53641f17fb9615609047c3afbd77c1c575550aa0fec8e9d2e3d41a8b98203eb3",
      text: xbiz_text_106,
    },
    {
      path: "nop-auth/nop-auth-service/target/test-classes/_vfs/_delta/default/nop/auth/model/NopAuthRole/NopAuthRole.xbiz",
      rel_path: "_delta/default/nop/auth/model/NopAuthRole/NopAuthRole.xbiz",
      sha256: "860a93f4155ce9bfc53c48043df98b0e4fc99fc2c29bcc769a436eb923166aa9",
      text: xbiz_text_107,
    },
    {
      path: "nop-auth/nop-auth-service/target/test-classes/_vfs/_delta/default/nop/auth/model/NopAuthSite/NopAuthSite.xbiz",
      rel_path: "_delta/default/nop/auth/model/NopAuthSite/NopAuthSite.xbiz",
      sha256: "3f8398e57d3e92a3baceabe78e1b068e4ef2b2457be17308b87564cd55f18b76",
      text: xbiz_text_108,
    },
    {
      path: "nop-auth/nop-auth-service/target/test-classes/_vfs/_delta/default/nop/auth/model/NopAuthUser/NopAuthUser.xbiz",
      rel_path: "_delta/default/nop/auth/model/NopAuthUser/NopAuthUser.xbiz",
      sha256: "596e470c9bef76d8ad8b7fdc4b85158bdb80d747be71859552f586c49ebe20f0",
      text: xbiz_text_109,
    },
    {
      path: "nop-auth/nop-auth-service/target/test-classes/_vfs/nop/auth/model/NopAuthUser/NopAuthUserEx.xbiz",
      rel_path: "nop/auth/model/NopAuthUser/NopAuthUserEx.xbiz",
      sha256: "64c47985b744b8ed7761d664487930e16e29a921881afb28cd2424b3cd58d7d8",
      text: xbiz_text_110,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/src/main/resources/_vfs/nop/oauth/model/NopOauthAuthorization/NopOauthAuthorization.xbiz",
      rel_path: "nop/oauth/model/NopOauthAuthorization/NopOauthAuthorization.xbiz",
      sha256: "79ac6d18b089d8d5ca9445b416291875e0ba790b1e89f7a8f23c85a73e71ed5c",
      text: xbiz_text_111,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/src/main/resources/_vfs/nop/oauth/model/NopOauthAuthorization/_NopOauthAuthorization.xbiz",
      rel_path: "nop/oauth/model/NopOauthAuthorization/_NopOauthAuthorization.xbiz",
      sha256: "45ade2dc0b1e56fd25981696a647589aadcb70fa1762496d46372c6e230f5bfd",
      text: xbiz_text_112,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/src/main/resources/_vfs/nop/oauth/model/NopOauthAuthorizationConsent/NopOauthAuthorizationConsent.xbiz",
      rel_path: "nop/oauth/model/NopOauthAuthorizationConsent/NopOauthAuthorizationConsent.xbiz",
      sha256: "f5d98d271ad09873aa60f2f153cc4989046eaf9729c8093347c15a939f01a5a7",
      text: xbiz_text_113,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/src/main/resources/_vfs/nop/oauth/model/NopOauthAuthorizationConsent/_NopOauthAuthorizationConsent.xbiz",
      rel_path: "nop/oauth/model/NopOauthAuthorizationConsent/_NopOauthAuthorizationConsent.xbiz",
      sha256: "b1dddc8c89ed5941cc0d3b530903e1c0d6ad50118dcfc1c54851820ea0948331",
      text: xbiz_text_114,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/src/main/resources/_vfs/nop/oauth/model/NopOauthRegisteredClient/NopOauthRegisteredClient.xbiz",
      rel_path: "nop/oauth/model/NopOauthRegisteredClient/NopOauthRegisteredClient.xbiz",
      sha256: "172d8e11aa6d5e20a0046864f7a4d9e41d2571d865370b914b7e1f1bea627c32",
      text: xbiz_text_115,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/src/main/resources/_vfs/nop/oauth/model/NopOauthRegisteredClient/_NopOauthRegisteredClient.xbiz",
      rel_path: "nop/oauth/model/NopOauthRegisteredClient/_NopOauthRegisteredClient.xbiz",
      sha256: "1801fcd617bd34bc06f084b83220fb32b2e2005ecf2415b18def40193a713e92",
      text: xbiz_text_116,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/target/classes/_vfs/nop/oauth/model/NopOauthAuthorization/NopOauthAuthorization.xbiz",
      rel_path: "nop/oauth/model/NopOauthAuthorization/NopOauthAuthorization.xbiz",
      sha256: "79ac6d18b089d8d5ca9445b416291875e0ba790b1e89f7a8f23c85a73e71ed5c",
      text: xbiz_text_111,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/target/classes/_vfs/nop/oauth/model/NopOauthAuthorization/_NopOauthAuthorization.xbiz",
      rel_path: "nop/oauth/model/NopOauthAuthorization/_NopOauthAuthorization.xbiz",
      sha256: "45ade2dc0b1e56fd25981696a647589aadcb70fa1762496d46372c6e230f5bfd",
      text: xbiz_text_112,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/target/classes/_vfs/nop/oauth/model/NopOauthAuthorizationConsent/NopOauthAuthorizationConsent.xbiz",
      rel_path: "nop/oauth/model/NopOauthAuthorizationConsent/NopOauthAuthorizationConsent.xbiz",
      sha256: "f5d98d271ad09873aa60f2f153cc4989046eaf9729c8093347c15a939f01a5a7",
      text: xbiz_text_113,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/target/classes/_vfs/nop/oauth/model/NopOauthAuthorizationConsent/_NopOauthAuthorizationConsent.xbiz",
      rel_path: "nop/oauth/model/NopOauthAuthorizationConsent/_NopOauthAuthorizationConsent.xbiz",
      sha256: "b1dddc8c89ed5941cc0d3b530903e1c0d6ad50118dcfc1c54851820ea0948331",
      text: xbiz_text_114,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/target/classes/_vfs/nop/oauth/model/NopOauthRegisteredClient/NopOauthRegisteredClient.xbiz",
      rel_path: "nop/oauth/model/NopOauthRegisteredClient/NopOauthRegisteredClient.xbiz",
      sha256: "172d8e11aa6d5e20a0046864f7a4d9e41d2571d865370b914b7e1f1bea627c32",
      text: xbiz_text_115,
    },
    {
      path: "nop-auth/nop-oauth/nop-oauth-service/target/classes/_vfs/nop/oauth/model/NopOauthRegisteredClient/_NopOauthRegisteredClient.xbiz",
      rel_path: "nop/oauth/model/NopOauthRegisteredClient/_NopOauthRegisteredClient.xbiz",
      sha256: "1801fcd617bd34bc06f084b83220fb32b2e2005ecf2415b18def40193a713e92",
      text: xbiz_text_116,
    },
    {
      path: "nop-batch/nop-batch-service/src/main/resources/_vfs/nop/batch/model/NopBatchFile/NopBatchFile.xbiz",
      rel_path: "nop/batch/model/NopBatchFile/NopBatchFile.xbiz",
      sha256: "52236f3c7b6f38d5c620f3836ed7be5b634693bd5ab01c9a7faee1bbf36a022e",
      text: xbiz_text_117,
    },
    {
      path: "nop-batch/nop-batch-service/src/main/resources/_vfs/nop/batch/model/NopBatchFile/_NopBatchFile.xbiz",
      rel_path: "nop/batch/model/NopBatchFile/_NopBatchFile.xbiz",
      sha256: "ec9a0211c90553617c243fbd3ceda28840b8c8d1e3cc0710cac60d15418168ad",
      text: xbiz_text_118,
    },
    {
      path: "nop-batch/nop-batch-service/src/main/resources/_vfs/nop/batch/model/NopBatchRecordResult/NopBatchRecordResult.xbiz",
      rel_path: "nop/batch/model/NopBatchRecordResult/NopBatchRecordResult.xbiz",
      sha256: "00131fc000f9427b1b98d98b64cbd8eaefbb6334ae2b07ea42eed69b1693cced",
      text: xbiz_text_119,
    },
    {
      path: "nop-batch/nop-batch-service/src/main/resources/_vfs/nop/batch/model/NopBatchRecordResult/_NopBatchRecordResult.xbiz",
      rel_path: "nop/batch/model/NopBatchRecordResult/_NopBatchRecordResult.xbiz",
      sha256: "8e0aa0f874e2d448670fc3f2358c2b23928eee3e305d8e23c77c1ffa6984e4e2",
      text: xbiz_text_120,
    },
    {
      path: "nop-batch/nop-batch-service/src/main/resources/_vfs/nop/batch/model/NopBatchTask/NopBatchTask.xbiz",
      rel_path: "nop/batch/model/NopBatchTask/NopBatchTask.xbiz",
      sha256: "f24ed550c66b4299e872425f7822021317d6a5e9391b6f91c05ae6d5b39ec873",
      text: xbiz_text_121,
    },
    {
      path: "nop-batch/nop-batch-service/src/main/resources/_vfs/nop/batch/model/NopBatchTask/_NopBatchTask.xbiz",
      rel_path: "nop/batch/model/NopBatchTask/_NopBatchTask.xbiz",
      sha256: "e128a81a0cb6a317f84f3508de31ce7bcf6450602a7b4469d66d67b7cd08868f",
      text: xbiz_text_122,
    },
    {
      path: "nop-batch/nop-batch-service/src/main/resources/_vfs/nop/batch/model/NopBatchTaskVar/NopBatchTaskVar.xbiz",
      rel_path: "nop/batch/model/NopBatchTaskVar/NopBatchTaskVar.xbiz",
      sha256: "a88830170994a9ca1ef0e2c21b1587fdd25c3fa333a556e82e512d6624306776",
      text: xbiz_text_123,
    },
    {
      path: "nop-batch/nop-batch-service/src/main/resources/_vfs/nop/batch/model/NopBatchTaskVar/_NopBatchTaskVar.xbiz",
      rel_path: "nop/batch/model/NopBatchTaskVar/_NopBatchTaskVar.xbiz",
      sha256: "f9d51d1d6d16c81ea5fb43c1f42fac2ba93abe0a1092e6675bab89992e811b89",
      text: xbiz_text_124,
    },
    {
      path: "nop-batch/nop-batch-service/target/classes/_vfs/nop/batch/model/NopBatchFile/NopBatchFile.xbiz",
      rel_path: "nop/batch/model/NopBatchFile/NopBatchFile.xbiz",
      sha256: "52236f3c7b6f38d5c620f3836ed7be5b634693bd5ab01c9a7faee1bbf36a022e",
      text: xbiz_text_117,
    },
    {
      path: "nop-batch/nop-batch-service/target/classes/_vfs/nop/batch/model/NopBatchFile/_NopBatchFile.xbiz",
      rel_path: "nop/batch/model/NopBatchFile/_NopBatchFile.xbiz",
      sha256: "ec9a0211c90553617c243fbd3ceda28840b8c8d1e3cc0710cac60d15418168ad",
      text: xbiz_text_118,
    },
    {
      path: "nop-batch/nop-batch-service/target/classes/_vfs/nop/batch/model/NopBatchRecordResult/NopBatchRecordResult.xbiz",
      rel_path: "nop/batch/model/NopBatchRecordResult/NopBatchRecordResult.xbiz",
      sha256: "00131fc000f9427b1b98d98b64cbd8eaefbb6334ae2b07ea42eed69b1693cced",
      text: xbiz_text_119,
    },
    {
      path: "nop-batch/nop-batch-service/target/classes/_vfs/nop/batch/model/NopBatchRecordResult/_NopBatchRecordResult.xbiz",
      rel_path: "nop/batch/model/NopBatchRecordResult/_NopBatchRecordResult.xbiz",
      sha256: "8e0aa0f874e2d448670fc3f2358c2b23928eee3e305d8e23c77c1ffa6984e4e2",
      text: xbiz_text_120,
    },
    {
      path: "nop-batch/nop-batch-service/target/classes/_vfs/nop/batch/model/NopBatchTask/NopBatchTask.xbiz",
      rel_path: "nop/batch/model/NopBatchTask/NopBatchTask.xbiz",
      sha256: "f24ed550c66b4299e872425f7822021317d6a5e9391b6f91c05ae6d5b39ec873",
      text: xbiz_text_121,
    },
    {
      path: "nop-batch/nop-batch-service/target/classes/_vfs/nop/batch/model/NopBatchTask/_NopBatchTask.xbiz",
      rel_path: "nop/batch/model/NopBatchTask/_NopBatchTask.xbiz",
      sha256: "e128a81a0cb6a317f84f3508de31ce7bcf6450602a7b4469d66d67b7cd08868f",
      text: xbiz_text_122,
    },
    {
      path: "nop-batch/nop-batch-service/target/classes/_vfs/nop/batch/model/NopBatchTaskVar/NopBatchTaskVar.xbiz",
      rel_path: "nop/batch/model/NopBatchTaskVar/NopBatchTaskVar.xbiz",
      sha256: "a88830170994a9ca1ef0e2c21b1587fdd25c3fa333a556e82e512d6624306776",
      text: xbiz_text_123,
    },
    {
      path: "nop-batch/nop-batch-service/target/classes/_vfs/nop/batch/model/NopBatchTaskVar/_NopBatchTaskVar.xbiz",
      rel_path: "nop/batch/model/NopBatchTaskVar/_NopBatchTaskVar.xbiz",
      sha256: "f9d51d1d6d16c81ea5fb43c1f42fac2ba93abe0a1092e6675bab89992e811b89",
      text: xbiz_text_124,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeAnnotationUsage/NopCodeAnnotationUsage.xbiz",
      rel_path: "nop/code/model/NopCodeAnnotationUsage/NopCodeAnnotationUsage.xbiz",
      sha256: "2d2b9bf8e3994f966ecfaf52eb55b0bb079321fa4c2714575db5ebf459659d64",
      text: xbiz_text_125,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeAnnotationUsage/_NopCodeAnnotationUsage.xbiz",
      rel_path: "nop/code/model/NopCodeAnnotationUsage/_NopCodeAnnotationUsage.xbiz",
      sha256: "6967d1938ea16603e176a97eeee0576af52866257218515d643ef033427e8583",
      text: xbiz_text_126,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeCall/NopCodeCall.xbiz",
      rel_path: "nop/code/model/NopCodeCall/NopCodeCall.xbiz",
      sha256: "a52d940e1bd36a48166d9d3892e1a7ff31567c16fc4e80ee92dcb28ded919154",
      text: xbiz_text_127,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeCall/_NopCodeCall.xbiz",
      rel_path: "nop/code/model/NopCodeCall/_NopCodeCall.xbiz",
      sha256: "c047bab5b42a8f085ad171b79ba4ecac7a55690b65026bb9789598332f2f48e5",
      text: xbiz_text_128,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeDataFlow/NopCodeDataFlow.xbiz",
      rel_path: "nop/code/model/NopCodeDataFlow/NopCodeDataFlow.xbiz",
      sha256: "294ce6666783521e960927e8a757fbb039009c3017708316a1d593a678bc1280",
      text: xbiz_text_129,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeDataFlow/_NopCodeDataFlow.xbiz",
      rel_path: "nop/code/model/NopCodeDataFlow/_NopCodeDataFlow.xbiz",
      sha256: "896a48c0c823f3023ced2816a3eb325bdfc77bd5f9abc438ee0df5cc98bae60e",
      text: xbiz_text_130,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeDependency/NopCodeDependency.xbiz",
      rel_path: "nop/code/model/NopCodeDependency/NopCodeDependency.xbiz",
      sha256: "ff145269364f5c701e6da6ed3c2b6544198aaaacd6ef9abb6f77db6cb605c2cb",
      text: xbiz_text_131,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeDependency/_NopCodeDependency.xbiz",
      rel_path: "nop/code/model/NopCodeDependency/_NopCodeDependency.xbiz",
      sha256: "3226d8304384ce10e9293c325cd422e2d76e234a9dc41dc1b7f062bebdc76668",
      text: xbiz_text_132,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeFile/NopCodeFile.xbiz",
      rel_path: "nop/code/model/NopCodeFile/NopCodeFile.xbiz",
      sha256: "11fb264fbf9b6a3176e7f1c03b6a934fbaa98e74aac1a28ce8cfbcfd8a6d0ad7",
      text: xbiz_text_133,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeFile/_NopCodeFile.xbiz",
      rel_path: "nop/code/model/NopCodeFile/_NopCodeFile.xbiz",
      sha256: "5cc774fc279d990e6d1ef5606a9b03df59d8bddffc61ab2efb5b88059feeeb46",
      text: xbiz_text_134,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeFlow/NopCodeFlow.xbiz",
      rel_path: "nop/code/model/NopCodeFlow/NopCodeFlow.xbiz",
      sha256: "3af303c4b9c1d708b5ede7de139045ecb345254d795758a484a1a5d953f8dff3",
      text: xbiz_text_135,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeFlow/_NopCodeFlow.xbiz",
      rel_path: "nop/code/model/NopCodeFlow/_NopCodeFlow.xbiz",
      sha256: "c3cfdb7ce08322f4eff327d12591dce80088c136bbeb9f8ae8bd7ac113841146",
      text: xbiz_text_136,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeFlowMembership/NopCodeFlowMembership.xbiz",
      rel_path: "nop/code/model/NopCodeFlowMembership/NopCodeFlowMembership.xbiz",
      sha256: "e8817e5787ab66b1d89c0c5ddc800c18efd6cf72f17dc595c46cdcfeab27b9a5",
      text: xbiz_text_137,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeFlowMembership/_NopCodeFlowMembership.xbiz",
      rel_path: "nop/code/model/NopCodeFlowMembership/_NopCodeFlowMembership.xbiz",
      sha256: "8e98a6d861f6dd4b0980866dbbf362d9bb6aff1daa301de99206914673b2bfd1",
      text: xbiz_text_138,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeGraphMetric/NopCodeGraphMetric.xbiz",
      rel_path: "nop/code/model/NopCodeGraphMetric/NopCodeGraphMetric.xbiz",
      sha256: "83d96867e76a45d79bef98d5ad4dc50e4afe42a96d328743b12e63038ae4d7af",
      text: xbiz_text_139,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeGraphMetric/_NopCodeGraphMetric.xbiz",
      rel_path: "nop/code/model/NopCodeGraphMetric/_NopCodeGraphMetric.xbiz",
      sha256: "24df2ed471f103a86ecfc34201480b07ac7eabf45d9c78aa23ae7d8e1381f2fa",
      text: xbiz_text_140,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeIndex/NopCodeIndex.xbiz",
      rel_path: "nop/code/model/NopCodeIndex/NopCodeIndex.xbiz",
      sha256: "2e088217acf8250e2e66e6264c6b0611cadf9af1ad4f68aa6cd8cdb8b7f8d181",
      text: xbiz_text_141,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeIndex/_NopCodeIndex.xbiz",
      rel_path: "nop/code/model/NopCodeIndex/_NopCodeIndex.xbiz",
      sha256: "4fccedaf28fc4e43a56467a31ade13749e0595c087ae222f4a69a2e608526468",
      text: xbiz_text_142,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeInheritance/NopCodeInheritance.xbiz",
      rel_path: "nop/code/model/NopCodeInheritance/NopCodeInheritance.xbiz",
      sha256: "97e20760ca6ef38ab1b8d61d5b570783066b6bb68e4a758b0a990ff9a9c0fae7",
      text: xbiz_text_143,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeInheritance/_NopCodeInheritance.xbiz",
      rel_path: "nop/code/model/NopCodeInheritance/_NopCodeInheritance.xbiz",
      sha256: "af8d7770f0f8c709a75b1cebfed6c87da42fff87729afd8663326d7fa32f5258",
      text: xbiz_text_144,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeSemanticEdge/NopCodeSemanticEdge.xbiz",
      rel_path: "nop/code/model/NopCodeSemanticEdge/NopCodeSemanticEdge.xbiz",
      sha256: "50a615d80c892da43b17fe3f13b1679e70c06a473f9fb8d47426bc1b40a9965e",
      text: xbiz_text_145,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeSemanticEdge/_NopCodeSemanticEdge.xbiz",
      rel_path: "nop/code/model/NopCodeSemanticEdge/_NopCodeSemanticEdge.xbiz",
      sha256: "9b2733f38d356a6c3edf8d95233849f1e8937a0ebc5ccd785fb4636236ba13cf",
      text: xbiz_text_146,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeShardLedger/NopCodeShardLedger.xbiz",
      rel_path: "nop/code/model/NopCodeShardLedger/NopCodeShardLedger.xbiz",
      sha256: "3ef3434f7d10414a2cc6fcb364b4d6428a978b03fe429188e74c3b22c1149d28",
      text: xbiz_text_147,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeShardLedger/_NopCodeShardLedger.xbiz",
      rel_path: "nop/code/model/NopCodeShardLedger/_NopCodeShardLedger.xbiz",
      sha256: "69bd0387d881d0f4fbe826f8a3ecc972ca4d07e4a7af800392a92198aebb65db",
      text: xbiz_text_148,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeSymbol/NopCodeSymbol.xbiz",
      rel_path: "nop/code/model/NopCodeSymbol/NopCodeSymbol.xbiz",
      sha256: "399c301976b6d791f9928f1f0629c3b5428cf41667332d42b9b4becd69ced277",
      text: xbiz_text_149,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeSymbol/_NopCodeSymbol.xbiz",
      rel_path: "nop/code/model/NopCodeSymbol/_NopCodeSymbol.xbiz",
      sha256: "67981065eab17ce00476675b33776ad6b1951ea4d756f66a7fa4ebdd54f5cab1",
      text: xbiz_text_150,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeSymbolAlias/NopCodeSymbolAlias.xbiz",
      rel_path: "nop/code/model/NopCodeSymbolAlias/NopCodeSymbolAlias.xbiz",
      sha256: "67064b03b58b4c7a095410fad65d8ebc5e608a5e640631c25070d33a6c76e1f5",
      text: xbiz_text_151,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeSymbolAlias/_NopCodeSymbolAlias.xbiz",
      rel_path: "nop/code/model/NopCodeSymbolAlias/_NopCodeSymbolAlias.xbiz",
      sha256: "9a8d0f66dce4b3382d55380c322a31c1c4a51c30d74196315b3d5d3717f4dbcd",
      text: xbiz_text_152,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeUnresolvedRef/NopCodeUnresolvedRef.xbiz",
      rel_path: "nop/code/model/NopCodeUnresolvedRef/NopCodeUnresolvedRef.xbiz",
      sha256: "14ce711a2838f54b84f97e87b7f1b5d947d308e0e5c826452da5462377632640",
      text: xbiz_text_153,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeUnresolvedRef/_NopCodeUnresolvedRef.xbiz",
      rel_path: "nop/code/model/NopCodeUnresolvedRef/_NopCodeUnresolvedRef.xbiz",
      sha256: "e8d093eeedbcc7d1b3e195408904db3666e26e91e5d3a950df27e9db898c95c4",
      text: xbiz_text_154,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeUsage/NopCodeUsage.xbiz",
      rel_path: "nop/code/model/NopCodeUsage/NopCodeUsage.xbiz",
      sha256: "2d0d9cc9428a41f27458bd9a3b086d4991e588a18d028ef311a0c4780474fe8a",
      text: xbiz_text_155,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopCodeUsage/_NopCodeUsage.xbiz",
      rel_path: "nop/code/model/NopCodeUsage/_NopCodeUsage.xbiz",
      sha256: "7dcb3db12d5e8ac355a6949f0e82840cf841cbaca7f49fa33b58b01bdefd8c01",
      text: xbiz_text_156,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopResourceDependency/NopResourceDependency.xbiz",
      rel_path: "nop/code/model/NopResourceDependency/NopResourceDependency.xbiz",
      sha256: "0a981d87ef9745edbfc6dec55bfc8261cb667da89ed22f32957c92b4f4d172ce",
      text: xbiz_text_157,
    },
    {
      path: "nop-code/nop-code-service/src/main/resources/_vfs/nop/code/model/NopResourceDependency/_NopResourceDependency.xbiz",
      rel_path: "nop/code/model/NopResourceDependency/_NopResourceDependency.xbiz",
      sha256: "8f5dc1f99b939f88e4aa4197728ada619306a1ed5378d86cf85cb687ba59dbe1",
      text: xbiz_text_158,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeAnnotationUsage/NopCodeAnnotationUsage.xbiz",
      rel_path: "nop/code/model/NopCodeAnnotationUsage/NopCodeAnnotationUsage.xbiz",
      sha256: "2d2b9bf8e3994f966ecfaf52eb55b0bb079321fa4c2714575db5ebf459659d64",
      text: xbiz_text_125,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeAnnotationUsage/_NopCodeAnnotationUsage.xbiz",
      rel_path: "nop/code/model/NopCodeAnnotationUsage/_NopCodeAnnotationUsage.xbiz",
      sha256: "6967d1938ea16603e176a97eeee0576af52866257218515d643ef033427e8583",
      text: xbiz_text_126,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeCall/NopCodeCall.xbiz",
      rel_path: "nop/code/model/NopCodeCall/NopCodeCall.xbiz",
      sha256: "a52d940e1bd36a48166d9d3892e1a7ff31567c16fc4e80ee92dcb28ded919154",
      text: xbiz_text_127,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeCall/_NopCodeCall.xbiz",
      rel_path: "nop/code/model/NopCodeCall/_NopCodeCall.xbiz",
      sha256: "c047bab5b42a8f085ad171b79ba4ecac7a55690b65026bb9789598332f2f48e5",
      text: xbiz_text_128,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeDataFlow/NopCodeDataFlow.xbiz",
      rel_path: "nop/code/model/NopCodeDataFlow/NopCodeDataFlow.xbiz",
      sha256: "294ce6666783521e960927e8a757fbb039009c3017708316a1d593a678bc1280",
      text: xbiz_text_129,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeDataFlow/_NopCodeDataFlow.xbiz",
      rel_path: "nop/code/model/NopCodeDataFlow/_NopCodeDataFlow.xbiz",
      sha256: "896a48c0c823f3023ced2816a3eb325bdfc77bd5f9abc438ee0df5cc98bae60e",
      text: xbiz_text_130,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeDependency/NopCodeDependency.xbiz",
      rel_path: "nop/code/model/NopCodeDependency/NopCodeDependency.xbiz",
      sha256: "ff145269364f5c701e6da6ed3c2b6544198aaaacd6ef9abb6f77db6cb605c2cb",
      text: xbiz_text_131,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeDependency/_NopCodeDependency.xbiz",
      rel_path: "nop/code/model/NopCodeDependency/_NopCodeDependency.xbiz",
      sha256: "3226d8304384ce10e9293c325cd422e2d76e234a9dc41dc1b7f062bebdc76668",
      text: xbiz_text_132,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeFile/NopCodeFile.xbiz",
      rel_path: "nop/code/model/NopCodeFile/NopCodeFile.xbiz",
      sha256: "11fb264fbf9b6a3176e7f1c03b6a934fbaa98e74aac1a28ce8cfbcfd8a6d0ad7",
      text: xbiz_text_133,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeFile/_NopCodeFile.xbiz",
      rel_path: "nop/code/model/NopCodeFile/_NopCodeFile.xbiz",
      sha256: "5cc774fc279d990e6d1ef5606a9b03df59d8bddffc61ab2efb5b88059feeeb46",
      text: xbiz_text_134,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeFlow/NopCodeFlow.xbiz",
      rel_path: "nop/code/model/NopCodeFlow/NopCodeFlow.xbiz",
      sha256: "3af303c4b9c1d708b5ede7de139045ecb345254d795758a484a1a5d953f8dff3",
      text: xbiz_text_135,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeFlow/_NopCodeFlow.xbiz",
      rel_path: "nop/code/model/NopCodeFlow/_NopCodeFlow.xbiz",
      sha256: "c3cfdb7ce08322f4eff327d12591dce80088c136bbeb9f8ae8bd7ac113841146",
      text: xbiz_text_136,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeFlowMembership/NopCodeFlowMembership.xbiz",
      rel_path: "nop/code/model/NopCodeFlowMembership/NopCodeFlowMembership.xbiz",
      sha256: "e8817e5787ab66b1d89c0c5ddc800c18efd6cf72f17dc595c46cdcfeab27b9a5",
      text: xbiz_text_137,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeFlowMembership/_NopCodeFlowMembership.xbiz",
      rel_path: "nop/code/model/NopCodeFlowMembership/_NopCodeFlowMembership.xbiz",
      sha256: "8e98a6d861f6dd4b0980866dbbf362d9bb6aff1daa301de99206914673b2bfd1",
      text: xbiz_text_138,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeGraphMetric/NopCodeGraphMetric.xbiz",
      rel_path: "nop/code/model/NopCodeGraphMetric/NopCodeGraphMetric.xbiz",
      sha256: "83d96867e76a45d79bef98d5ad4dc50e4afe42a96d328743b12e63038ae4d7af",
      text: xbiz_text_139,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeGraphMetric/_NopCodeGraphMetric.xbiz",
      rel_path: "nop/code/model/NopCodeGraphMetric/_NopCodeGraphMetric.xbiz",
      sha256: "24df2ed471f103a86ecfc34201480b07ac7eabf45d9c78aa23ae7d8e1381f2fa",
      text: xbiz_text_140,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeIndex/NopCodeIndex.xbiz",
      rel_path: "nop/code/model/NopCodeIndex/NopCodeIndex.xbiz",
      sha256: "2e088217acf8250e2e66e6264c6b0611cadf9af1ad4f68aa6cd8cdb8b7f8d181",
      text: xbiz_text_141,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeIndex/_NopCodeIndex.xbiz",
      rel_path: "nop/code/model/NopCodeIndex/_NopCodeIndex.xbiz",
      sha256: "4fccedaf28fc4e43a56467a31ade13749e0595c087ae222f4a69a2e608526468",
      text: xbiz_text_142,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeInheritance/NopCodeInheritance.xbiz",
      rel_path: "nop/code/model/NopCodeInheritance/NopCodeInheritance.xbiz",
      sha256: "97e20760ca6ef38ab1b8d61d5b570783066b6bb68e4a758b0a990ff9a9c0fae7",
      text: xbiz_text_143,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeInheritance/_NopCodeInheritance.xbiz",
      rel_path: "nop/code/model/NopCodeInheritance/_NopCodeInheritance.xbiz",
      sha256: "af8d7770f0f8c709a75b1cebfed6c87da42fff87729afd8663326d7fa32f5258",
      text: xbiz_text_144,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeSemanticEdge/NopCodeSemanticEdge.xbiz",
      rel_path: "nop/code/model/NopCodeSemanticEdge/NopCodeSemanticEdge.xbiz",
      sha256: "50a615d80c892da43b17fe3f13b1679e70c06a473f9fb8d47426bc1b40a9965e",
      text: xbiz_text_145,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeSemanticEdge/_NopCodeSemanticEdge.xbiz",
      rel_path: "nop/code/model/NopCodeSemanticEdge/_NopCodeSemanticEdge.xbiz",
      sha256: "9b2733f38d356a6c3edf8d95233849f1e8937a0ebc5ccd785fb4636236ba13cf",
      text: xbiz_text_146,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeShardLedger/NopCodeShardLedger.xbiz",
      rel_path: "nop/code/model/NopCodeShardLedger/NopCodeShardLedger.xbiz",
      sha256: "3ef3434f7d10414a2cc6fcb364b4d6428a978b03fe429188e74c3b22c1149d28",
      text: xbiz_text_147,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeShardLedger/_NopCodeShardLedger.xbiz",
      rel_path: "nop/code/model/NopCodeShardLedger/_NopCodeShardLedger.xbiz",
      sha256: "69bd0387d881d0f4fbe826f8a3ecc972ca4d07e4a7af800392a92198aebb65db",
      text: xbiz_text_148,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeSymbol/NopCodeSymbol.xbiz",
      rel_path: "nop/code/model/NopCodeSymbol/NopCodeSymbol.xbiz",
      sha256: "399c301976b6d791f9928f1f0629c3b5428cf41667332d42b9b4becd69ced277",
      text: xbiz_text_149,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeSymbol/_NopCodeSymbol.xbiz",
      rel_path: "nop/code/model/NopCodeSymbol/_NopCodeSymbol.xbiz",
      sha256: "67981065eab17ce00476675b33776ad6b1951ea4d756f66a7fa4ebdd54f5cab1",
      text: xbiz_text_150,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeSymbolAlias/NopCodeSymbolAlias.xbiz",
      rel_path: "nop/code/model/NopCodeSymbolAlias/NopCodeSymbolAlias.xbiz",
      sha256: "67064b03b58b4c7a095410fad65d8ebc5e608a5e640631c25070d33a6c76e1f5",
      text: xbiz_text_151,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeSymbolAlias/_NopCodeSymbolAlias.xbiz",
      rel_path: "nop/code/model/NopCodeSymbolAlias/_NopCodeSymbolAlias.xbiz",
      sha256: "9a8d0f66dce4b3382d55380c322a31c1c4a51c30d74196315b3d5d3717f4dbcd",
      text: xbiz_text_152,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeUnresolvedRef/NopCodeUnresolvedRef.xbiz",
      rel_path: "nop/code/model/NopCodeUnresolvedRef/NopCodeUnresolvedRef.xbiz",
      sha256: "14ce711a2838f54b84f97e87b7f1b5d947d308e0e5c826452da5462377632640",
      text: xbiz_text_153,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeUnresolvedRef/_NopCodeUnresolvedRef.xbiz",
      rel_path: "nop/code/model/NopCodeUnresolvedRef/_NopCodeUnresolvedRef.xbiz",
      sha256: "e8d093eeedbcc7d1b3e195408904db3666e26e91e5d3a950df27e9db898c95c4",
      text: xbiz_text_154,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeUsage/NopCodeUsage.xbiz",
      rel_path: "nop/code/model/NopCodeUsage/NopCodeUsage.xbiz",
      sha256: "2d0d9cc9428a41f27458bd9a3b086d4991e588a18d028ef311a0c4780474fe8a",
      text: xbiz_text_155,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopCodeUsage/_NopCodeUsage.xbiz",
      rel_path: "nop/code/model/NopCodeUsage/_NopCodeUsage.xbiz",
      sha256: "7dcb3db12d5e8ac355a6949f0e82840cf841cbaca7f49fa33b58b01bdefd8c01",
      text: xbiz_text_156,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopResourceDependency/NopResourceDependency.xbiz",
      rel_path: "nop/code/model/NopResourceDependency/NopResourceDependency.xbiz",
      sha256: "0a981d87ef9745edbfc6dec55bfc8261cb667da89ed22f32957c92b4f4d172ce",
      text: xbiz_text_157,
    },
    {
      path: "nop-code/nop-code-service/target/classes/_vfs/nop/code/model/NopResourceDependency/_NopResourceDependency.xbiz",
      rel_path: "nop/code/model/NopResourceDependency/_NopResourceDependency.xbiz",
      sha256: "8f5dc1f99b939f88e4aa4197728ada619306a1ed5378d86cf85cb687ba59dbe1",
      text: xbiz_text_158,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/model/NopCredential/NopCredential.xbiz",
      rel_path: "nop/credential/model/NopCredential/NopCredential.xbiz",
      sha256: "0cea249b1eef92aa4c963607f4eb6f87d99bc4ff0de3c7bd661d14be7d537d7a",
      text: xbiz_text_159,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/model/NopCredential/_NopCredential.xbiz",
      rel_path: "nop/credential/model/NopCredential/_NopCredential.xbiz",
      sha256: "3e547c7425370383f2b117b7797eb2a958a36c47f9d5a07b10d0033ce9712fb1",
      text: xbiz_text_160,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/model/NopCredentialAuth/NopCredentialAuth.xbiz",
      rel_path: "nop/credential/model/NopCredentialAuth/NopCredentialAuth.xbiz",
      sha256: "01b1728008ce74a72b0e5cae146916ef4daa5550eb2e2b04d835477966afa13c",
      text: xbiz_text_161,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/model/NopCredentialAuth/_NopCredentialAuth.xbiz",
      rel_path: "nop/credential/model/NopCredentialAuth/_NopCredentialAuth.xbiz",
      sha256: "aef4465cd9b50aa233bcca8b86394288c54074dbc3afa4cf82129774f9bd975f",
      text: xbiz_text_162,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/model/NopCredentialOauthState/NopCredentialOauthState.xbiz",
      rel_path: "nop/credential/model/NopCredentialOauthState/NopCredentialOauthState.xbiz",
      sha256: "18eca58bbcd9c2f5047c6f8efe1dc92c0ff043b70dea7be00c29aaad857467b9",
      text: xbiz_text_163,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/model/NopCredentialOauthState/_NopCredentialOauthState.xbiz",
      rel_path: "nop/credential/model/NopCredentialOauthState/_NopCredentialOauthState.xbiz",
      sha256: "53f0fc556a5c991b8e5d88d0e51de18cac2930d876c073af0864ba38d0694c40",
      text: xbiz_text_164,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/model/NopCredentialUsage/NopCredentialUsage.xbiz",
      rel_path: "nop/credential/model/NopCredentialUsage/NopCredentialUsage.xbiz",
      sha256: "54d33b9384f8c3bff938867ee94096043ad79f4d03b06584b3e00028e11464f6",
      text: xbiz_text_165,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/credential/model/NopCredentialUsage/_NopCredentialUsage.xbiz",
      rel_path: "nop/credential/model/NopCredentialUsage/_NopCredentialUsage.xbiz",
      sha256: "409f27218fabb3f0902c738c8d742a673ede0a2b2dc8287ccfcb79b954460aa1",
      text: xbiz_text_166,
    },
    {
      path: "nop-credential/nop-credential-service/target/classes/_vfs/nop/credential/model/NopCredential/NopCredential.xbiz",
      rel_path: "nop/credential/model/NopCredential/NopCredential.xbiz",
      sha256: "0cea249b1eef92aa4c963607f4eb6f87d99bc4ff0de3c7bd661d14be7d537d7a",
      text: xbiz_text_159,
    },
    {
      path: "nop-credential/nop-credential-service/target/classes/_vfs/nop/credential/model/NopCredential/_NopCredential.xbiz",
      rel_path: "nop/credential/model/NopCredential/_NopCredential.xbiz",
      sha256: "3e547c7425370383f2b117b7797eb2a958a36c47f9d5a07b10d0033ce9712fb1",
      text: xbiz_text_160,
    },
    {
      path: "nop-credential/nop-credential-service/target/classes/_vfs/nop/credential/model/NopCredentialAuth/NopCredentialAuth.xbiz",
      rel_path: "nop/credential/model/NopCredentialAuth/NopCredentialAuth.xbiz",
      sha256: "01b1728008ce74a72b0e5cae146916ef4daa5550eb2e2b04d835477966afa13c",
      text: xbiz_text_161,
    },
    {
      path: "nop-credential/nop-credential-service/target/classes/_vfs/nop/credential/model/NopCredentialAuth/_NopCredentialAuth.xbiz",
      rel_path: "nop/credential/model/NopCredentialAuth/_NopCredentialAuth.xbiz",
      sha256: "aef4465cd9b50aa233bcca8b86394288c54074dbc3afa4cf82129774f9bd975f",
      text: xbiz_text_162,
    },
    {
      path: "nop-credential/nop-credential-service/target/classes/_vfs/nop/credential/model/NopCredentialOauthState/NopCredentialOauthState.xbiz",
      rel_path: "nop/credential/model/NopCredentialOauthState/NopCredentialOauthState.xbiz",
      sha256: "18eca58bbcd9c2f5047c6f8efe1dc92c0ff043b70dea7be00c29aaad857467b9",
      text: xbiz_text_163,
    },
    {
      path: "nop-credential/nop-credential-service/target/classes/_vfs/nop/credential/model/NopCredentialOauthState/_NopCredentialOauthState.xbiz",
      rel_path: "nop/credential/model/NopCredentialOauthState/_NopCredentialOauthState.xbiz",
      sha256: "53f0fc556a5c991b8e5d88d0e51de18cac2930d876c073af0864ba38d0694c40",
      text: xbiz_text_164,
    },
    {
      path: "nop-credential/nop-credential-service/target/classes/_vfs/nop/credential/model/NopCredentialUsage/NopCredentialUsage.xbiz",
      rel_path: "nop/credential/model/NopCredentialUsage/NopCredentialUsage.xbiz",
      sha256: "54d33b9384f8c3bff938867ee94096043ad79f4d03b06584b3e00028e11464f6",
      text: xbiz_text_165,
    },
    {
      path: "nop-credential/nop-credential-service/target/classes/_vfs/nop/credential/model/NopCredentialUsage/_NopCredentialUsage.xbiz",
      rel_path: "nop/credential/model/NopCredentialUsage/_NopCredentialUsage.xbiz",
      sha256: "409f27218fabb3f0902c738c8d742a673ede0a2b2dc8287ccfcb79b954460aa1",
      text: xbiz_text_166,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavAlertRule/NopDatavAlertRule.xbiz",
      rel_path: "nop/datav/model/NopDatavAlertRule/NopDatavAlertRule.xbiz",
      sha256: "01182105ba46efef77472a56f6885c3e6c4f2eccead9ba290ffbd6d20f8f0698",
      text: xbiz_text_167,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavAlertRule/_NopDatavAlertRule.xbiz",
      rel_path: "nop/datav/model/NopDatavAlertRule/_NopDatavAlertRule.xbiz",
      sha256: "958ab6b6ff9e334a335cbe47a93e13d9e5dd4cfab6264662f152efcbe2c9b481",
      text: xbiz_text_168,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavAlertState/NopDatavAlertState.xbiz",
      rel_path: "nop/datav/model/NopDatavAlertState/NopDatavAlertState.xbiz",
      sha256: "b830714ec31f622a23738128ec982eee3ea11bbba1bd7487f99a94160f091ef6",
      text: xbiz_text_169,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavAlertState/_NopDatavAlertState.xbiz",
      rel_path: "nop/datav/model/NopDatavAlertState/_NopDatavAlertState.xbiz",
      sha256: "41a3c5e174a655b9132b02ea57053a622c5e982ea59adc25765efa761e8e6452",
      text: xbiz_text_170,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavChatMessage/NopDatavChatMessage.xbiz",
      rel_path: "nop/datav/model/NopDatavChatMessage/NopDatavChatMessage.xbiz",
      sha256: "463dd3775ebc553d96a3879506ab9094ec0855a15be63bf10e1442c3632db722",
      text: xbiz_text_171,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavChatMessage/_NopDatavChatMessage.xbiz",
      rel_path: "nop/datav/model/NopDatavChatMessage/_NopDatavChatMessage.xbiz",
      sha256: "4f850ed1eeee660da349f8bd4c128fadf5b8378eb99a29fe29beb843720c5262",
      text: xbiz_text_172,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavChatSession/NopDatavChatSession.xbiz",
      rel_path: "nop/datav/model/NopDatavChatSession/NopDatavChatSession.xbiz",
      sha256: "29069491a1fbfdbf387238f619627d1a1a09468e42446c0127ec1865556d3784",
      text: xbiz_text_173,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavChatSession/_NopDatavChatSession.xbiz",
      rel_path: "nop/datav/model/NopDatavChatSession/_NopDatavChatSession.xbiz",
      sha256: "0b37373d2b620d1e081def47426dd5c9e7c0ecf33142fcccacbf04306c62feb2",
      text: xbiz_text_174,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavDashboard/NopDatavDashboard.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboard/NopDatavDashboard.xbiz",
      sha256: "8cf07c1101dc709d814fdba65d9adcf0411547eea822e686754be6283105cd83",
      text: xbiz_text_175,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavDashboard/_NopDatavDashboard.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboard/_NopDatavDashboard.xbiz",
      sha256: "f8b32e091872c1a6683a4eb1b722a52072bc644cfb836835636481edf3c224e1",
      text: xbiz_text_176,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavDashboardShare/NopDatavDashboardShare.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboardShare/NopDatavDashboardShare.xbiz",
      sha256: "d1a622b72f84652b44ab68a346c3cdc44d762b4de0541606be81d398c51e81aa",
      text: xbiz_text_177,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavDashboardShare/_NopDatavDashboardShare.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboardShare/_NopDatavDashboardShare.xbiz",
      sha256: "d79709ad374a2a3cff097160cb9c53fe953290fca3963bfa4df41266742b8958",
      text: xbiz_text_178,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavDashboardSnapshot/NopDatavDashboardSnapshot.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboardSnapshot/NopDatavDashboardSnapshot.xbiz",
      sha256: "e929046cde7de160803e1886f1c4ac64e6681d19942b3583fa83e31841718c85",
      text: xbiz_text_179,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavDashboardSnapshot/_NopDatavDashboardSnapshot.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboardSnapshot/_NopDatavDashboardSnapshot.xbiz",
      sha256: "87cd324aa1ca188d788c5966239005c2f9d6f1298c7cef1baa1f5478778cf102",
      text: xbiz_text_180,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavDashboardTab/NopDatavDashboardTab.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboardTab/NopDatavDashboardTab.xbiz",
      sha256: "2b100837cd7e007254e950c0ff17bfd0363701bbccb7450c9f8ddb90347c42b0",
      text: xbiz_text_181,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavDashboardTab/_NopDatavDashboardTab.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboardTab/_NopDatavDashboardTab.xbiz",
      sha256: "b94a408227bec4e2071d7b69e0e0fd58f44457a0daa5d87fadf4ed8cd9327e17",
      text: xbiz_text_182,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavDatasetRef/NopDatavDatasetRef.xbiz",
      rel_path: "nop/datav/model/NopDatavDatasetRef/NopDatavDatasetRef.xbiz",
      sha256: "6e0a10132edb08ff82bfe1323a6e9b38a49aeb67b703a843d6b0e3f5640f1de2",
      text: xbiz_text_183,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavDatasetRef/_NopDatavDatasetRef.xbiz",
      rel_path: "nop/datav/model/NopDatavDatasetRef/_NopDatavDatasetRef.xbiz",
      sha256: "1cdbbcb51c56854484ac2c283104b5818c972561bbe6b8aeaf9d43dd08251426",
      text: xbiz_text_184,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavExportTask/NopDatavExportTask.xbiz",
      rel_path: "nop/datav/model/NopDatavExportTask/NopDatavExportTask.xbiz",
      sha256: "7d4a0504a2814155ffb25ba7d1627628f835678ee00856e24c946eeb033d8f40",
      text: xbiz_text_185,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavExportTask/_NopDatavExportTask.xbiz",
      rel_path: "nop/datav/model/NopDatavExportTask/_NopDatavExportTask.xbiz",
      sha256: "9bbf28be7b89dff1a8d28070057b89921f35f80f0016dea70affec5a324f1cba",
      text: xbiz_text_186,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavFilterState/NopDatavFilterState.xbiz",
      rel_path: "nop/datav/model/NopDatavFilterState/NopDatavFilterState.xbiz",
      sha256: "3db885bf5a7ad311a17328513805076f8c90c77b93f80924574e6063b4cf8e0d",
      text: xbiz_text_187,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavFilterState/_NopDatavFilterState.xbiz",
      rel_path: "nop/datav/model/NopDatavFilterState/_NopDatavFilterState.xbiz",
      sha256: "b97f8cc22058d2e7e021ae2cfcc3e816ba721d1fce9673f3c6e661daaa02ca21",
      text: xbiz_text_188,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavPanel/NopDatavPanel.xbiz",
      rel_path: "nop/datav/model/NopDatavPanel/NopDatavPanel.xbiz",
      sha256: "6411a78b94e94c8b9a6dee06a21703aae7609caed20b2ece4c464b657ddc1191",
      text: xbiz_text_189,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavPanel/_NopDatavPanel.xbiz",
      rel_path: "nop/datav/model/NopDatavPanel/_NopDatavPanel.xbiz",
      sha256: "e1a0d810f83dfac602579c0f2d7e20b57b653c5c4ad416181bbbd09876ca216e",
      text: xbiz_text_190,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavReportDelivery/NopDatavReportDelivery.xbiz",
      rel_path: "nop/datav/model/NopDatavReportDelivery/NopDatavReportDelivery.xbiz",
      sha256: "dffc89fa2b8e610327e81a1ca2a3b2cd9ecbf52a9268c6169da202beea3ca2ae",
      text: xbiz_text_191,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavReportDelivery/_NopDatavReportDelivery.xbiz",
      rel_path: "nop/datav/model/NopDatavReportDelivery/_NopDatavReportDelivery.xbiz",
      sha256: "9b7bb3a1e972364eedeba6dc2e7d607c7b8ebf42725bde2e151e2e90322796a4",
      text: xbiz_text_192,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavReportTask/NopDatavReportTask.xbiz",
      rel_path: "nop/datav/model/NopDatavReportTask/NopDatavReportTask.xbiz",
      sha256: "ab920192d760e666c092668fbc77c42c08f7dcfc44f25a4b3e80561efb1f714d",
      text: xbiz_text_193,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavReportTask/_NopDatavReportTask.xbiz",
      rel_path: "nop/datav/model/NopDatavReportTask/_NopDatavReportTask.xbiz",
      sha256: "e8240aae03de12830559a9ce3254abdd5f1f0d953d2c3bd4556d44b080018791",
      text: xbiz_text_194,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavScreen/NopDatavScreen.xbiz",
      rel_path: "nop/datav/model/NopDatavScreen/NopDatavScreen.xbiz",
      sha256: "9f31629696cf793e4519fbfa3d3e70bde20666918e7474c8971e176b5de541ca",
      text: xbiz_text_195,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavScreen/_NopDatavScreen.xbiz",
      rel_path: "nop/datav/model/NopDatavScreen/_NopDatavScreen.xbiz",
      sha256: "d6b5e84a611db1c26e3a43fc91ea278e8853b3a11569eba055ee31d9623ee1ea",
      text: xbiz_text_196,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavScreenSnapshot/NopDatavScreenSnapshot.xbiz",
      rel_path: "nop/datav/model/NopDatavScreenSnapshot/NopDatavScreenSnapshot.xbiz",
      sha256: "4b0b3649c9f9fd248966f3827652dd60474cf822973c7fda21290e4f43a34f45",
      text: xbiz_text_197,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavScreenSnapshot/_NopDatavScreenSnapshot.xbiz",
      rel_path: "nop/datav/model/NopDatavScreenSnapshot/_NopDatavScreenSnapshot.xbiz",
      sha256: "8593507bca000dc317e94a25cf5c641c5419d8da80bd499ceeefdb4bcb220ea4",
      text: xbiz_text_198,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavScreenWidget/NopDatavScreenWidget.xbiz",
      rel_path: "nop/datav/model/NopDatavScreenWidget/NopDatavScreenWidget.xbiz",
      sha256: "43ce6257335cf6fd9e1a9df3421ed68a785a22566c6b844e44be51b9b1f6cd68",
      text: xbiz_text_199,
    },
    {
      path: "nop-datav/nop-datav-service/src/main/resources/_vfs/nop/datav/model/NopDatavScreenWidget/_NopDatavScreenWidget.xbiz",
      rel_path: "nop/datav/model/NopDatavScreenWidget/_NopDatavScreenWidget.xbiz",
      sha256: "7c9d56bc1622b5159bfbc6fddd4d75bf4eee18aad65a4b6379091b400fc8567b",
      text: xbiz_text_200,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavAlertRule/NopDatavAlertRule.xbiz",
      rel_path: "nop/datav/model/NopDatavAlertRule/NopDatavAlertRule.xbiz",
      sha256: "01182105ba46efef77472a56f6885c3e6c4f2eccead9ba290ffbd6d20f8f0698",
      text: xbiz_text_167,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavAlertRule/_NopDatavAlertRule.xbiz",
      rel_path: "nop/datav/model/NopDatavAlertRule/_NopDatavAlertRule.xbiz",
      sha256: "958ab6b6ff9e334a335cbe47a93e13d9e5dd4cfab6264662f152efcbe2c9b481",
      text: xbiz_text_168,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavAlertState/NopDatavAlertState.xbiz",
      rel_path: "nop/datav/model/NopDatavAlertState/NopDatavAlertState.xbiz",
      sha256: "b830714ec31f622a23738128ec982eee3ea11bbba1bd7487f99a94160f091ef6",
      text: xbiz_text_169,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavAlertState/_NopDatavAlertState.xbiz",
      rel_path: "nop/datav/model/NopDatavAlertState/_NopDatavAlertState.xbiz",
      sha256: "41a3c5e174a655b9132b02ea57053a622c5e982ea59adc25765efa761e8e6452",
      text: xbiz_text_170,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavChatMessage/NopDatavChatMessage.xbiz",
      rel_path: "nop/datav/model/NopDatavChatMessage/NopDatavChatMessage.xbiz",
      sha256: "463dd3775ebc553d96a3879506ab9094ec0855a15be63bf10e1442c3632db722",
      text: xbiz_text_171,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavChatMessage/_NopDatavChatMessage.xbiz",
      rel_path: "nop/datav/model/NopDatavChatMessage/_NopDatavChatMessage.xbiz",
      sha256: "4f850ed1eeee660da349f8bd4c128fadf5b8378eb99a29fe29beb843720c5262",
      text: xbiz_text_172,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavChatSession/NopDatavChatSession.xbiz",
      rel_path: "nop/datav/model/NopDatavChatSession/NopDatavChatSession.xbiz",
      sha256: "29069491a1fbfdbf387238f619627d1a1a09468e42446c0127ec1865556d3784",
      text: xbiz_text_173,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavChatSession/_NopDatavChatSession.xbiz",
      rel_path: "nop/datav/model/NopDatavChatSession/_NopDatavChatSession.xbiz",
      sha256: "0b37373d2b620d1e081def47426dd5c9e7c0ecf33142fcccacbf04306c62feb2",
      text: xbiz_text_174,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavDashboard/NopDatavDashboard.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboard/NopDatavDashboard.xbiz",
      sha256: "8cf07c1101dc709d814fdba65d9adcf0411547eea822e686754be6283105cd83",
      text: xbiz_text_175,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavDashboard/_NopDatavDashboard.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboard/_NopDatavDashboard.xbiz",
      sha256: "f8b32e091872c1a6683a4eb1b722a52072bc644cfb836835636481edf3c224e1",
      text: xbiz_text_176,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavDashboardShare/NopDatavDashboardShare.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboardShare/NopDatavDashboardShare.xbiz",
      sha256: "d1a622b72f84652b44ab68a346c3cdc44d762b4de0541606be81d398c51e81aa",
      text: xbiz_text_177,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavDashboardShare/_NopDatavDashboardShare.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboardShare/_NopDatavDashboardShare.xbiz",
      sha256: "d79709ad374a2a3cff097160cb9c53fe953290fca3963bfa4df41266742b8958",
      text: xbiz_text_178,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavDashboardSnapshot/NopDatavDashboardSnapshot.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboardSnapshot/NopDatavDashboardSnapshot.xbiz",
      sha256: "e929046cde7de160803e1886f1c4ac64e6681d19942b3583fa83e31841718c85",
      text: xbiz_text_179,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavDashboardSnapshot/_NopDatavDashboardSnapshot.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboardSnapshot/_NopDatavDashboardSnapshot.xbiz",
      sha256: "87cd324aa1ca188d788c5966239005c2f9d6f1298c7cef1baa1f5478778cf102",
      text: xbiz_text_180,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavDashboardTab/NopDatavDashboardTab.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboardTab/NopDatavDashboardTab.xbiz",
      sha256: "2b100837cd7e007254e950c0ff17bfd0363701bbccb7450c9f8ddb90347c42b0",
      text: xbiz_text_181,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavDashboardTab/_NopDatavDashboardTab.xbiz",
      rel_path: "nop/datav/model/NopDatavDashboardTab/_NopDatavDashboardTab.xbiz",
      sha256: "b94a408227bec4e2071d7b69e0e0fd58f44457a0daa5d87fadf4ed8cd9327e17",
      text: xbiz_text_182,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavDatasetRef/NopDatavDatasetRef.xbiz",
      rel_path: "nop/datav/model/NopDatavDatasetRef/NopDatavDatasetRef.xbiz",
      sha256: "6e0a10132edb08ff82bfe1323a6e9b38a49aeb67b703a843d6b0e3f5640f1de2",
      text: xbiz_text_183,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavDatasetRef/_NopDatavDatasetRef.xbiz",
      rel_path: "nop/datav/model/NopDatavDatasetRef/_NopDatavDatasetRef.xbiz",
      sha256: "1cdbbcb51c56854484ac2c283104b5818c972561bbe6b8aeaf9d43dd08251426",
      text: xbiz_text_184,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavExportTask/NopDatavExportTask.xbiz",
      rel_path: "nop/datav/model/NopDatavExportTask/NopDatavExportTask.xbiz",
      sha256: "7d4a0504a2814155ffb25ba7d1627628f835678ee00856e24c946eeb033d8f40",
      text: xbiz_text_185,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavExportTask/_NopDatavExportTask.xbiz",
      rel_path: "nop/datav/model/NopDatavExportTask/_NopDatavExportTask.xbiz",
      sha256: "9bbf28be7b89dff1a8d28070057b89921f35f80f0016dea70affec5a324f1cba",
      text: xbiz_text_186,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavFilterState/NopDatavFilterState.xbiz",
      rel_path: "nop/datav/model/NopDatavFilterState/NopDatavFilterState.xbiz",
      sha256: "3db885bf5a7ad311a17328513805076f8c90c77b93f80924574e6063b4cf8e0d",
      text: xbiz_text_187,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavFilterState/_NopDatavFilterState.xbiz",
      rel_path: "nop/datav/model/NopDatavFilterState/_NopDatavFilterState.xbiz",
      sha256: "b97f8cc22058d2e7e021ae2cfcc3e816ba721d1fce9673f3c6e661daaa02ca21",
      text: xbiz_text_188,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavPanel/NopDatavPanel.xbiz",
      rel_path: "nop/datav/model/NopDatavPanel/NopDatavPanel.xbiz",
      sha256: "6411a78b94e94c8b9a6dee06a21703aae7609caed20b2ece4c464b657ddc1191",
      text: xbiz_text_189,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavPanel/_NopDatavPanel.xbiz",
      rel_path: "nop/datav/model/NopDatavPanel/_NopDatavPanel.xbiz",
      sha256: "e1a0d810f83dfac602579c0f2d7e20b57b653c5c4ad416181bbbd09876ca216e",
      text: xbiz_text_190,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavReportDelivery/NopDatavReportDelivery.xbiz",
      rel_path: "nop/datav/model/NopDatavReportDelivery/NopDatavReportDelivery.xbiz",
      sha256: "dffc89fa2b8e610327e81a1ca2a3b2cd9ecbf52a9268c6169da202beea3ca2ae",
      text: xbiz_text_191,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavReportDelivery/_NopDatavReportDelivery.xbiz",
      rel_path: "nop/datav/model/NopDatavReportDelivery/_NopDatavReportDelivery.xbiz",
      sha256: "9b7bb3a1e972364eedeba6dc2e7d607c7b8ebf42725bde2e151e2e90322796a4",
      text: xbiz_text_192,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavReportTask/NopDatavReportTask.xbiz",
      rel_path: "nop/datav/model/NopDatavReportTask/NopDatavReportTask.xbiz",
      sha256: "ab920192d760e666c092668fbc77c42c08f7dcfc44f25a4b3e80561efb1f714d",
      text: xbiz_text_193,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavReportTask/_NopDatavReportTask.xbiz",
      rel_path: "nop/datav/model/NopDatavReportTask/_NopDatavReportTask.xbiz",
      sha256: "e8240aae03de12830559a9ce3254abdd5f1f0d953d2c3bd4556d44b080018791",
      text: xbiz_text_194,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavScreen/NopDatavScreen.xbiz",
      rel_path: "nop/datav/model/NopDatavScreen/NopDatavScreen.xbiz",
      sha256: "9f31629696cf793e4519fbfa3d3e70bde20666918e7474c8971e176b5de541ca",
      text: xbiz_text_195,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavScreen/_NopDatavScreen.xbiz",
      rel_path: "nop/datav/model/NopDatavScreen/_NopDatavScreen.xbiz",
      sha256: "d6b5e84a611db1c26e3a43fc91ea278e8853b3a11569eba055ee31d9623ee1ea",
      text: xbiz_text_196,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavScreenSnapshot/NopDatavScreenSnapshot.xbiz",
      rel_path: "nop/datav/model/NopDatavScreenSnapshot/NopDatavScreenSnapshot.xbiz",
      sha256: "4b0b3649c9f9fd248966f3827652dd60474cf822973c7fda21290e4f43a34f45",
      text: xbiz_text_197,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavScreenSnapshot/_NopDatavScreenSnapshot.xbiz",
      rel_path: "nop/datav/model/NopDatavScreenSnapshot/_NopDatavScreenSnapshot.xbiz",
      sha256: "8593507bca000dc317e94a25cf5c641c5419d8da80bd499ceeefdb4bcb220ea4",
      text: xbiz_text_198,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavScreenWidget/NopDatavScreenWidget.xbiz",
      rel_path: "nop/datav/model/NopDatavScreenWidget/NopDatavScreenWidget.xbiz",
      sha256: "43ce6257335cf6fd9e1a9df3421ed68a785a22566c6b844e44be51b9b1f6cd68",
      text: xbiz_text_199,
    },
    {
      path: "nop-datav/nop-datav-service/target/classes/_vfs/nop/datav/model/NopDatavScreenWidget/_NopDatavScreenWidget.xbiz",
      rel_path: "nop/datav/model/NopDatavScreenWidget/_NopDatavScreenWidget.xbiz",
      sha256: "7c9d56bc1622b5159bfbc6fddd4d75bf4eee18aad65a4b6379091b400fc8567b",
      text: xbiz_text_200,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/model/Cargo/Cargo.xbiz",
      rel_path: "demo/ddd/model/Cargo/Cargo.xbiz",
      sha256: "ec44f9d5e67f346b632447e20c19d8cfb438af86ac5b0cd5d819e2d44f2be744",
      text: xbiz_text_201,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/model/Cargo/_Cargo.xbiz",
      rel_path: "demo/ddd/model/Cargo/_Cargo.xbiz",
      sha256: "c38a3d5adea03fd49e3e74794dc7e717c4db69ff156552bdc3e1d1e2b7bfa64a",
      text: xbiz_text_202,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/model/CarrierMovement/CarrierMovement.xbiz",
      rel_path: "demo/ddd/model/CarrierMovement/CarrierMovement.xbiz",
      sha256: "cce4da462d7fde7de5c3681772bca758fa48f1e2d58b948a227f120b6f245f35",
      text: xbiz_text_203,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/model/CarrierMovement/_CarrierMovement.xbiz",
      rel_path: "demo/ddd/model/CarrierMovement/_CarrierMovement.xbiz",
      sha256: "4c272eda1e2f9b6121e35e6e2ecf950938013f19e2902c16e969c6b9bad05b73",
      text: xbiz_text_204,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/model/HandlingEvent/HandlingEvent.xbiz",
      rel_path: "demo/ddd/model/HandlingEvent/HandlingEvent.xbiz",
      sha256: "45a803b55e182bac763f8a7df92066b8f41adcbce83f9506bd0cd4ca9aa7004d",
      text: xbiz_text_205,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/model/HandlingEvent/_HandlingEvent.xbiz",
      rel_path: "demo/ddd/model/HandlingEvent/_HandlingEvent.xbiz",
      sha256: "c368f61059f7635c63da40a45eae66619afdf472c9fd41d79401367243ec57f8",
      text: xbiz_text_206,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/model/Leg/Leg.xbiz",
      rel_path: "demo/ddd/model/Leg/Leg.xbiz",
      sha256: "a35c3cb69e0041e247e3fd30ac49f0b2161f53597019070738cd9a64ec9fc9c3",
      text: xbiz_text_207,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/model/Leg/_Leg.xbiz",
      rel_path: "demo/ddd/model/Leg/_Leg.xbiz",
      sha256: "459f29e50d0abb921f2d6781e1fff6ffcbb95257140ddd7907be24729c0f3c2b",
      text: xbiz_text_208,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/model/Location/Location.xbiz",
      rel_path: "demo/ddd/model/Location/Location.xbiz",
      sha256: "bf198602d63568fb1c1c9264c85aacb6abf53dd418ee6b3495365f4e618eeaa8",
      text: xbiz_text_209,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/model/Location/_Location.xbiz",
      rel_path: "demo/ddd/model/Location/_Location.xbiz",
      sha256: "f3f146b851253bcc3bc8b2daaeb3f81a7a85d98fb9bbdaaf716b1840d515170e",
      text: xbiz_text_210,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/model/Voyage/Voyage.xbiz",
      rel_path: "demo/ddd/model/Voyage/Voyage.xbiz",
      sha256: "23390bb9f88e895bc31729f8498ca9c2864025c843b301d0cce614559c9d2c37",
      text: xbiz_text_211,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/src/main/resources/_vfs/demo/ddd/model/Voyage/_Voyage.xbiz",
      rel_path: "demo/ddd/model/Voyage/_Voyage.xbiz",
      sha256: "14799cef52c85bcc67193be10d1df0cc18504ca3614d5840ad79ce49993e5664",
      text: xbiz_text_212,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/target/classes/_vfs/demo/ddd/model/Cargo/Cargo.xbiz",
      rel_path: "demo/ddd/model/Cargo/Cargo.xbiz",
      sha256: "ec44f9d5e67f346b632447e20c19d8cfb438af86ac5b0cd5d819e2d44f2be744",
      text: xbiz_text_201,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/target/classes/_vfs/demo/ddd/model/Cargo/_Cargo.xbiz",
      rel_path: "demo/ddd/model/Cargo/_Cargo.xbiz",
      sha256: "c38a3d5adea03fd49e3e74794dc7e717c4db69ff156552bdc3e1d1e2b7bfa64a",
      text: xbiz_text_202,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/target/classes/_vfs/demo/ddd/model/CarrierMovement/CarrierMovement.xbiz",
      rel_path: "demo/ddd/model/CarrierMovement/CarrierMovement.xbiz",
      sha256: "cce4da462d7fde7de5c3681772bca758fa48f1e2d58b948a227f120b6f245f35",
      text: xbiz_text_203,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/target/classes/_vfs/demo/ddd/model/CarrierMovement/_CarrierMovement.xbiz",
      rel_path: "demo/ddd/model/CarrierMovement/_CarrierMovement.xbiz",
      sha256: "4c272eda1e2f9b6121e35e6e2ecf950938013f19e2902c16e969c6b9bad05b73",
      text: xbiz_text_204,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/target/classes/_vfs/demo/ddd/model/HandlingEvent/HandlingEvent.xbiz",
      rel_path: "demo/ddd/model/HandlingEvent/HandlingEvent.xbiz",
      sha256: "45a803b55e182bac763f8a7df92066b8f41adcbce83f9506bd0cd4ca9aa7004d",
      text: xbiz_text_205,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/target/classes/_vfs/demo/ddd/model/HandlingEvent/_HandlingEvent.xbiz",
      rel_path: "demo/ddd/model/HandlingEvent/_HandlingEvent.xbiz",
      sha256: "c368f61059f7635c63da40a45eae66619afdf472c9fd41d79401367243ec57f8",
      text: xbiz_text_206,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/target/classes/_vfs/demo/ddd/model/Leg/Leg.xbiz",
      rel_path: "demo/ddd/model/Leg/Leg.xbiz",
      sha256: "a35c3cb69e0041e247e3fd30ac49f0b2161f53597019070738cd9a64ec9fc9c3",
      text: xbiz_text_207,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/target/classes/_vfs/demo/ddd/model/Leg/_Leg.xbiz",
      rel_path: "demo/ddd/model/Leg/_Leg.xbiz",
      sha256: "459f29e50d0abb921f2d6781e1fff6ffcbb95257140ddd7907be24729c0f3c2b",
      text: xbiz_text_208,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/target/classes/_vfs/demo/ddd/model/Location/Location.xbiz",
      rel_path: "demo/ddd/model/Location/Location.xbiz",
      sha256: "bf198602d63568fb1c1c9264c85aacb6abf53dd418ee6b3495365f4e618eeaa8",
      text: xbiz_text_209,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/target/classes/_vfs/demo/ddd/model/Location/_Location.xbiz",
      rel_path: "demo/ddd/model/Location/_Location.xbiz",
      sha256: "f3f146b851253bcc3bc8b2daaeb3f81a7a85d98fb9bbdaaf716b1840d515170e",
      text: xbiz_text_210,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/target/classes/_vfs/demo/ddd/model/Voyage/Voyage.xbiz",
      rel_path: "demo/ddd/model/Voyage/Voyage.xbiz",
      sha256: "23390bb9f88e895bc31729f8498ca9c2864025c843b301d0cce614559c9d2c37",
      text: xbiz_text_211,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-service/target/classes/_vfs/demo/ddd/model/Voyage/_Voyage.xbiz",
      rel_path: "demo/ddd/model/Voyage/_Voyage.xbiz",
      sha256: "14799cef52c85bcc67193be10d1df0cc18504ca3614d5840ad79ce49993e5664",
      text: xbiz_text_212,
    },
    {
      path: "nop-demo/nop-delta-demo/src/main/resources/_vfs/_delta/default/nop/auth/model/LoginApi/LoginApi.xbiz",
      rel_path: "_delta/default/nop/auth/model/LoginApi/LoginApi.xbiz",
      sha256: "1c4a2c9405c013b293fa4aff1f5a82b559f43de5b6728f9055179773ee9c90fa",
      text: xbiz_text_213,
    },
    {
      path: "nop-demo/nop-delta-demo/target/classes/_vfs/_delta/default/nop/auth/model/LoginApi/LoginApi.xbiz",
      rel_path: "_delta/default/nop/auth/model/LoginApi/LoginApi.xbiz",
      sha256: "1c4a2c9405c013b293fa4aff1f5a82b559f43de5b6728f9055179773ee9c90fa",
      text: xbiz_text_213,
    },
    {
      path: "nop-demo/nop-quarkus-demo/src/main/resources/_vfs/nop/demo/model/Demo/Demo.xbiz",
      rel_path: "nop/demo/model/Demo/Demo.xbiz",
      sha256: "40e56ef88873351a0d80854b4815ad4418917d0e83acc7d535888562550b4eb0",
      text: xbiz_text_214,
    },
    {
      path: "nop-demo/nop-quarkus-demo/target/classes/_vfs/nop/demo/model/Demo/Demo.xbiz",
      rel_path: "nop/demo/model/Demo/Demo.xbiz",
      sha256: "40e56ef88873351a0d80854b4815ad4418917d0e83acc7d535888562550b4eb0",
      text: xbiz_text_214,
    },
    {
      path: "nop-dev-tools/nop-devtools-recorder/src/test/resources/_vfs/nop/e2e/model/RecChild/RecChild.xbiz",
      rel_path: "nop/e2e/model/RecChild/RecChild.xbiz",
      sha256: "62627da0f0a364023d63bf0393eed9446a049b1615de383441917ffa92cfec5a",
      text: xbiz_text_215,
    },
    {
      path: "nop-dev-tools/nop-devtools-recorder/src/test/resources/_vfs/nop/e2e/model/RecMaster/RecMaster.xbiz",
      rel_path: "nop/e2e/model/RecMaster/RecMaster.xbiz",
      sha256: "33d11bf2b70c1517da6737fb7c078fb3f39c18df2a8bf37400cd68c9ec5d1a07",
      text: xbiz_text_216,
    },
    {
      path: "nop-dev-tools/nop-devtools-recorder/target/test-classes/_vfs/nop/e2e/model/RecChild/RecChild.xbiz",
      rel_path: "nop/e2e/model/RecChild/RecChild.xbiz",
      sha256: "62627da0f0a364023d63bf0393eed9446a049b1615de383441917ffa92cfec5a",
      text: xbiz_text_215,
    },
    {
      path: "nop-dev-tools/nop-devtools-recorder/target/test-classes/_vfs/nop/e2e/model/RecMaster/RecMaster.xbiz",
      rel_path: "nop/e2e/model/RecMaster/RecMaster.xbiz",
      sha256: "33d11bf2b70c1517da6737fb7c078fb3f39c18df2a8bf37400cd68c9ec5d1a07",
      text: xbiz_text_216,
    },
    {
      path: "nop-dev-tools/nop-maven-shaded-plugin/src/test/resources/_vfs/nop/auth/model/test.xbiz",
      rel_path: "nop/auth/model/test.xbiz",
      sha256: "e284fd76df27470d5b8ca5467d9bd254f3d0f0094b4f2758a3e59a7d0063976a",
      text: xbiz_text_59,
    },
    {
      path: "nop-dev-tools/nop-maven-shaded-plugin/target/test-classes/_vfs/nop/auth/model/test.xbiz",
      rel_path: "nop/auth/model/test.xbiz",
      sha256: "e284fd76df27470d5b8ca5467d9bd254f3d0f0094b4f2758a3e59a7d0063976a",
      text: xbiz_text_59,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynApp/NopDynApp.xbiz",
      rel_path: "nop/dyn/model/NopDynApp/NopDynApp.xbiz",
      sha256: "e1a34a489f5d2a2c8c1c6086677d317fa4b43fc5b52d222a2db3017121603c56",
      text: xbiz_text_217,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynApp/_NopDynApp.xbiz",
      rel_path: "nop/dyn/model/NopDynApp/_NopDynApp.xbiz",
      sha256: "8602f6ef999964e00035a91490d48bf4500b61989c31f7924b89e2b3d58b3382",
      text: xbiz_text_218,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynAppModule/NopDynAppModule.xbiz",
      rel_path: "nop/dyn/model/NopDynAppModule/NopDynAppModule.xbiz",
      sha256: "0dca7d8143c73abc04851d8a7cd2202f3862a432f718eeae6274c1a50fa19721",
      text: xbiz_text_219,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynAppModule/_NopDynAppModule.xbiz",
      rel_path: "nop/dyn/model/NopDynAppModule/_NopDynAppModule.xbiz",
      sha256: "5a6a6d643d2f7733458a92f534738c9c94cef4f2dbf8e69e1bd52ff385702a8f",
      text: xbiz_text_220,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynDomain/NopDynDomain.xbiz",
      rel_path: "nop/dyn/model/NopDynDomain/NopDynDomain.xbiz",
      sha256: "918dcda9de50fdba51fc1caeb8d7d8060b42b04ccda988e59441734f5d954630",
      text: xbiz_text_221,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynDomain/_NopDynDomain.xbiz",
      rel_path: "nop/dyn/model/NopDynDomain/_NopDynDomain.xbiz",
      sha256: "5ab537548481360f6ce124c521e0ca367a980e6d20b88fab76b82d7827d19594",
      text: xbiz_text_222,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynEntity/NopDynEntity.xbiz",
      rel_path: "nop/dyn/model/NopDynEntity/NopDynEntity.xbiz",
      sha256: "00702613fdaee1604e0b9da434d0af4138b15598c927cedd5c0679eaec25bc84",
      text: xbiz_text_223,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynEntity/_NopDynEntity.xbiz",
      rel_path: "nop/dyn/model/NopDynEntity/_NopDynEntity.xbiz",
      sha256: "c50561a77d6757286a3791d79728b87a02f9d9d966b4d41a767c0d251fb1a24f",
      text: xbiz_text_224,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynEntityMeta/NopDynEntityMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynEntityMeta/NopDynEntityMeta.xbiz",
      sha256: "950e56bd916f6d65d9b631660323c039ff5deb247738ad6516220b3a753fe34c",
      text: xbiz_text_225,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynEntityMeta/_NopDynEntityMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynEntityMeta/_NopDynEntityMeta.xbiz",
      sha256: "8808f9f1d5bcffc734dbc2b5920b83aab217d2c23f8fdf3b481c13d0249930ac",
      text: xbiz_text_226,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynEntityRelation/NopDynEntityRelation.xbiz",
      rel_path: "nop/dyn/model/NopDynEntityRelation/NopDynEntityRelation.xbiz",
      sha256: "b44281de64d6aeeaec4ec713aa9718c1d38bc0cad9234aa18ec5a987634e64a3",
      text: xbiz_text_227,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynEntityRelation/_NopDynEntityRelation.xbiz",
      rel_path: "nop/dyn/model/NopDynEntityRelation/_NopDynEntityRelation.xbiz",
      sha256: "bbd2d525191a85e47b2f100e5ba94604d85b0ca8fced6be994f908e2effd156a",
      text: xbiz_text_228,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynEntityRelationMeta/NopDynEntityRelationMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynEntityRelationMeta/NopDynEntityRelationMeta.xbiz",
      sha256: "9d2917ed9c176847bb6b1329a4d9208f9e994fde8f94504f05eb9edc171003e0",
      text: xbiz_text_229,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynEntityRelationMeta/_NopDynEntityRelationMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynEntityRelationMeta/_NopDynEntityRelationMeta.xbiz",
      sha256: "899c31813bf752db892ec719c816c79a81d811d41b7a3b7501543e6e27a263c9",
      text: xbiz_text_230,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynFile/NopDynFile.xbiz",
      rel_path: "nop/dyn/model/NopDynFile/NopDynFile.xbiz",
      sha256: "b9461cd4796aaba853d74575f674dc36adf97cfe55bd8edf0299a00f913cc275",
      text: xbiz_text_231,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynFile/_NopDynFile.xbiz",
      rel_path: "nop/dyn/model/NopDynFile/_NopDynFile.xbiz",
      sha256: "9ac97b81a473d895df230ab7f5f14417d7cf72de2e2f32672be977cee6f1c6a4",
      text: xbiz_text_232,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynFunctionMeta/NopDynFunctionMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynFunctionMeta/NopDynFunctionMeta.xbiz",
      sha256: "dc3880db374ba689126244944b9121aac2bab2775841bbee3212960806c2e3d5",
      text: xbiz_text_233,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynFunctionMeta/_NopDynFunctionMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynFunctionMeta/_NopDynFunctionMeta.xbiz",
      sha256: "256dee264fd28b5711aa9910fb919a75149a99d19067105b817d40aa3dc45d51",
      text: xbiz_text_234,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynModule/NopDynModule.xbiz",
      rel_path: "nop/dyn/model/NopDynModule/NopDynModule.xbiz",
      sha256: "e87976e32673f477966e3b8b127ca21082c993b9971d44d6a5beaf6a4e5481dc",
      text: xbiz_text_235,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynModule/_NopDynModule.xbiz",
      rel_path: "nop/dyn/model/NopDynModule/_NopDynModule.xbiz",
      sha256: "1c98b42d5dc50a8f027b5d03b2f8e32737ac7be81c8f2ef23e13e3fe024222e5",
      text: xbiz_text_236,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynModuleDep/NopDynModuleDep.xbiz",
      rel_path: "nop/dyn/model/NopDynModuleDep/NopDynModuleDep.xbiz",
      sha256: "4f8dbac7d2bbac48baa5142de4d14b23da58c08e9afa8f7aa76594f52ec44783",
      text: xbiz_text_237,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynModuleDep/_NopDynModuleDep.xbiz",
      rel_path: "nop/dyn/model/NopDynModuleDep/_NopDynModuleDep.xbiz",
      sha256: "7cf5d39ca7a4aab235090529ff7f0456b9a846ffe1f1d5c866b6768a6e995076",
      text: xbiz_text_238,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynPage/NopDynPage.xbiz",
      rel_path: "nop/dyn/model/NopDynPage/NopDynPage.xbiz",
      sha256: "5340d281f54ecfdb743a720fe6815839576a00e9faf598fad5bf9de5d1fd7f5e",
      text: xbiz_text_239,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynPage/_NopDynPage.xbiz",
      rel_path: "nop/dyn/model/NopDynPage/_NopDynPage.xbiz",
      sha256: "ab6390f0314352b301228d8eb03d34e98b20f56430973cac6e06d99625826790",
      text: xbiz_text_240,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynPatch/NopDynPatch.xbiz",
      rel_path: "nop/dyn/model/NopDynPatch/NopDynPatch.xbiz",
      sha256: "49ec155925ae9d1325cad9cc49060cbafa4c2ee7b5d3b7c55fd37f1064bf5b6b",
      text: xbiz_text_241,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynPatch/_NopDynPatch.xbiz",
      rel_path: "nop/dyn/model/NopDynPatch/_NopDynPatch.xbiz",
      sha256: "e0132559ae5a26d6c6a7505f4be059ce75bd5734fbe90e6c3eec4c877d006c60",
      text: xbiz_text_242,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynPatchFile/NopDynPatchFile.xbiz",
      rel_path: "nop/dyn/model/NopDynPatchFile/NopDynPatchFile.xbiz",
      sha256: "049638b93ca5bd7bce9d214073ae2e8ff11c7ad14fc0f58acc0022eb5afbbd50",
      text: xbiz_text_243,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynPatchFile/_NopDynPatchFile.xbiz",
      rel_path: "nop/dyn/model/NopDynPatchFile/_NopDynPatchFile.xbiz",
      sha256: "ff2070426734ba888fd204667473559f1a7feaeca72ea57f13c33b280cc29165",
      text: xbiz_text_244,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynPropMeta/NopDynPropMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynPropMeta/NopDynPropMeta.xbiz",
      sha256: "ec19e1e3f307cd1a94ac400fa03d32bff91ba096f30476da82b434c5cb161e7e",
      text: xbiz_text_245,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynPropMeta/_NopDynPropMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynPropMeta/_NopDynPropMeta.xbiz",
      sha256: "a377c8f1f26c85d01bc93882e74803ec4ccf92c80a266fd9a7414f2ff68505fb",
      text: xbiz_text_246,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynSql/NopDynSql.xbiz",
      rel_path: "nop/dyn/model/NopDynSql/NopDynSql.xbiz",
      sha256: "98391f0072234f921b84a229406a7310de41bb2a9ce9e22f3b13d3c32e33bdcd",
      text: xbiz_text_247,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/main/resources/_vfs/nop/dyn/model/NopDynSql/_NopDynSql.xbiz",
      rel_path: "nop/dyn/model/NopDynSql/_NopDynSql.xbiz",
      sha256: "fcbb4e8522abae9a176769921f7e63bca99fd494f788b828d15a65885d257ca7",
      text: xbiz_text_248,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynApp/NopDynApp.xbiz",
      rel_path: "nop/dyn/model/NopDynApp/NopDynApp.xbiz",
      sha256: "e1a34a489f5d2a2c8c1c6086677d317fa4b43fc5b52d222a2db3017121603c56",
      text: xbiz_text_217,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynApp/_NopDynApp.xbiz",
      rel_path: "nop/dyn/model/NopDynApp/_NopDynApp.xbiz",
      sha256: "8602f6ef999964e00035a91490d48bf4500b61989c31f7924b89e2b3d58b3382",
      text: xbiz_text_218,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynAppModule/NopDynAppModule.xbiz",
      rel_path: "nop/dyn/model/NopDynAppModule/NopDynAppModule.xbiz",
      sha256: "0dca7d8143c73abc04851d8a7cd2202f3862a432f718eeae6274c1a50fa19721",
      text: xbiz_text_219,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynAppModule/_NopDynAppModule.xbiz",
      rel_path: "nop/dyn/model/NopDynAppModule/_NopDynAppModule.xbiz",
      sha256: "5a6a6d643d2f7733458a92f534738c9c94cef4f2dbf8e69e1bd52ff385702a8f",
      text: xbiz_text_220,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynDomain/NopDynDomain.xbiz",
      rel_path: "nop/dyn/model/NopDynDomain/NopDynDomain.xbiz",
      sha256: "918dcda9de50fdba51fc1caeb8d7d8060b42b04ccda988e59441734f5d954630",
      text: xbiz_text_221,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynDomain/_NopDynDomain.xbiz",
      rel_path: "nop/dyn/model/NopDynDomain/_NopDynDomain.xbiz",
      sha256: "5ab537548481360f6ce124c521e0ca367a980e6d20b88fab76b82d7827d19594",
      text: xbiz_text_222,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynEntity/NopDynEntity.xbiz",
      rel_path: "nop/dyn/model/NopDynEntity/NopDynEntity.xbiz",
      sha256: "00702613fdaee1604e0b9da434d0af4138b15598c927cedd5c0679eaec25bc84",
      text: xbiz_text_223,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynEntity/_NopDynEntity.xbiz",
      rel_path: "nop/dyn/model/NopDynEntity/_NopDynEntity.xbiz",
      sha256: "c50561a77d6757286a3791d79728b87a02f9d9d966b4d41a767c0d251fb1a24f",
      text: xbiz_text_224,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynEntityMeta/NopDynEntityMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynEntityMeta/NopDynEntityMeta.xbiz",
      sha256: "950e56bd916f6d65d9b631660323c039ff5deb247738ad6516220b3a753fe34c",
      text: xbiz_text_225,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynEntityMeta/_NopDynEntityMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynEntityMeta/_NopDynEntityMeta.xbiz",
      sha256: "8808f9f1d5bcffc734dbc2b5920b83aab217d2c23f8fdf3b481c13d0249930ac",
      text: xbiz_text_226,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynEntityRelation/NopDynEntityRelation.xbiz",
      rel_path: "nop/dyn/model/NopDynEntityRelation/NopDynEntityRelation.xbiz",
      sha256: "b44281de64d6aeeaec4ec713aa9718c1d38bc0cad9234aa18ec5a987634e64a3",
      text: xbiz_text_227,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynEntityRelation/_NopDynEntityRelation.xbiz",
      rel_path: "nop/dyn/model/NopDynEntityRelation/_NopDynEntityRelation.xbiz",
      sha256: "bbd2d525191a85e47b2f100e5ba94604d85b0ca8fced6be994f908e2effd156a",
      text: xbiz_text_228,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynEntityRelationMeta/NopDynEntityRelationMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynEntityRelationMeta/NopDynEntityRelationMeta.xbiz",
      sha256: "9d2917ed9c176847bb6b1329a4d9208f9e994fde8f94504f05eb9edc171003e0",
      text: xbiz_text_229,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynEntityRelationMeta/_NopDynEntityRelationMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynEntityRelationMeta/_NopDynEntityRelationMeta.xbiz",
      sha256: "899c31813bf752db892ec719c816c79a81d811d41b7a3b7501543e6e27a263c9",
      text: xbiz_text_230,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynFile/NopDynFile.xbiz",
      rel_path: "nop/dyn/model/NopDynFile/NopDynFile.xbiz",
      sha256: "b9461cd4796aaba853d74575f674dc36adf97cfe55bd8edf0299a00f913cc275",
      text: xbiz_text_231,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynFile/_NopDynFile.xbiz",
      rel_path: "nop/dyn/model/NopDynFile/_NopDynFile.xbiz",
      sha256: "9ac97b81a473d895df230ab7f5f14417d7cf72de2e2f32672be977cee6f1c6a4",
      text: xbiz_text_232,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynFunctionMeta/NopDynFunctionMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynFunctionMeta/NopDynFunctionMeta.xbiz",
      sha256: "dc3880db374ba689126244944b9121aac2bab2775841bbee3212960806c2e3d5",
      text: xbiz_text_233,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynFunctionMeta/_NopDynFunctionMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynFunctionMeta/_NopDynFunctionMeta.xbiz",
      sha256: "256dee264fd28b5711aa9910fb919a75149a99d19067105b817d40aa3dc45d51",
      text: xbiz_text_234,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynModule/NopDynModule.xbiz",
      rel_path: "nop/dyn/model/NopDynModule/NopDynModule.xbiz",
      sha256: "e87976e32673f477966e3b8b127ca21082c993b9971d44d6a5beaf6a4e5481dc",
      text: xbiz_text_235,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynModule/_NopDynModule.xbiz",
      rel_path: "nop/dyn/model/NopDynModule/_NopDynModule.xbiz",
      sha256: "1c98b42d5dc50a8f027b5d03b2f8e32737ac7be81c8f2ef23e13e3fe024222e5",
      text: xbiz_text_236,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynModuleDep/NopDynModuleDep.xbiz",
      rel_path: "nop/dyn/model/NopDynModuleDep/NopDynModuleDep.xbiz",
      sha256: "4f8dbac7d2bbac48baa5142de4d14b23da58c08e9afa8f7aa76594f52ec44783",
      text: xbiz_text_237,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynModuleDep/_NopDynModuleDep.xbiz",
      rel_path: "nop/dyn/model/NopDynModuleDep/_NopDynModuleDep.xbiz",
      sha256: "7cf5d39ca7a4aab235090529ff7f0456b9a846ffe1f1d5c866b6768a6e995076",
      text: xbiz_text_238,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynPage/NopDynPage.xbiz",
      rel_path: "nop/dyn/model/NopDynPage/NopDynPage.xbiz",
      sha256: "5340d281f54ecfdb743a720fe6815839576a00e9faf598fad5bf9de5d1fd7f5e",
      text: xbiz_text_239,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynPage/_NopDynPage.xbiz",
      rel_path: "nop/dyn/model/NopDynPage/_NopDynPage.xbiz",
      sha256: "ab6390f0314352b301228d8eb03d34e98b20f56430973cac6e06d99625826790",
      text: xbiz_text_240,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynPatch/NopDynPatch.xbiz",
      rel_path: "nop/dyn/model/NopDynPatch/NopDynPatch.xbiz",
      sha256: "49ec155925ae9d1325cad9cc49060cbafa4c2ee7b5d3b7c55fd37f1064bf5b6b",
      text: xbiz_text_241,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynPatch/_NopDynPatch.xbiz",
      rel_path: "nop/dyn/model/NopDynPatch/_NopDynPatch.xbiz",
      sha256: "e0132559ae5a26d6c6a7505f4be059ce75bd5734fbe90e6c3eec4c877d006c60",
      text: xbiz_text_242,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynPatchFile/NopDynPatchFile.xbiz",
      rel_path: "nop/dyn/model/NopDynPatchFile/NopDynPatchFile.xbiz",
      sha256: "049638b93ca5bd7bce9d214073ae2e8ff11c7ad14fc0f58acc0022eb5afbbd50",
      text: xbiz_text_243,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynPatchFile/_NopDynPatchFile.xbiz",
      rel_path: "nop/dyn/model/NopDynPatchFile/_NopDynPatchFile.xbiz",
      sha256: "ff2070426734ba888fd204667473559f1a7feaeca72ea57f13c33b280cc29165",
      text: xbiz_text_244,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynPropMeta/NopDynPropMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynPropMeta/NopDynPropMeta.xbiz",
      sha256: "ec19e1e3f307cd1a94ac400fa03d32bff91ba096f30476da82b434c5cb161e7e",
      text: xbiz_text_245,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynPropMeta/_NopDynPropMeta.xbiz",
      rel_path: "nop/dyn/model/NopDynPropMeta/_NopDynPropMeta.xbiz",
      sha256: "a377c8f1f26c85d01bc93882e74803ec4ccf92c80a266fd9a7414f2ff68505fb",
      text: xbiz_text_246,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynSql/NopDynSql.xbiz",
      rel_path: "nop/dyn/model/NopDynSql/NopDynSql.xbiz",
      sha256: "98391f0072234f921b84a229406a7310de41bb2a9ce9e22f3b13d3c32e33bdcd",
      text: xbiz_text_247,
    },
    {
      path: "nop-dyn/nop-dyn-service/target/classes/_vfs/nop/dyn/model/NopDynSql/_NopDynSql.xbiz",
      rel_path: "nop/dyn/model/NopDynSql/_NopDynSql.xbiz",
      sha256: "fcbb4e8522abae9a176769921f7e63bca99fd494f788b828d15a65885d257ca7",
      text: xbiz_text_248,
    },
    {
      path: "nop-file/nop-file-service/src/main/resources/_vfs/nop/file/model/NopFileRecord/NopFileRecord.xbiz",
      rel_path: "nop/file/model/NopFileRecord/NopFileRecord.xbiz",
      sha256: "d911ccc25fc4eb8cdbbf9b0e28189c0fcf306f7d5a5f3559393101155df4a444",
      text: xbiz_text_249,
    },
    {
      path: "nop-file/nop-file-service/src/main/resources/_vfs/nop/file/model/NopFileRecord/_NopFileRecord.xbiz",
      rel_path: "nop/file/model/NopFileRecord/_NopFileRecord.xbiz",
      sha256: "4dbb208802e5b0807508ff19832e3f84be018eb179459c949374445ad55630c4",
      text: xbiz_text_250,
    },
    {
      path: "nop-file/nop-file-service/target/classes/_vfs/nop/file/model/NopFileRecord/NopFileRecord.xbiz",
      rel_path: "nop/file/model/NopFileRecord/NopFileRecord.xbiz",
      sha256: "d911ccc25fc4eb8cdbbf9b0e28189c0fcf306f7d5a5f3559393101155df4a444",
      text: xbiz_text_249,
    },
    {
      path: "nop-file/nop-file-service/target/classes/_vfs/nop/file/model/NopFileRecord/_NopFileRecord.xbiz",
      rel_path: "nop/file/model/NopFileRecord/_NopFileRecord.xbiz",
      sha256: "4dbb208802e5b0807508ff19832e3f84be018eb179459c949374445ad55630c4",
      text: xbiz_text_250,
    },
    {
      path: "nop-job/nop-job-service/src/main/resources/_vfs/nop/job/model/NopJobFire/NopJobFire.xbiz",
      rel_path: "nop/job/model/NopJobFire/NopJobFire.xbiz",
      sha256: "8b38425c14f5ceae2e6ca062439ed52bef714f6825364e83531360cf253fe516",
      text: xbiz_text_251,
    },
    {
      path: "nop-job/nop-job-service/src/main/resources/_vfs/nop/job/model/NopJobFire/_NopJobFire.xbiz",
      rel_path: "nop/job/model/NopJobFire/_NopJobFire.xbiz",
      sha256: "e7267056c137ada68b4480fb018f7781ee7d92677ab2dcfec2343f73702bdb1e",
      text: xbiz_text_252,
    },
    {
      path: "nop-job/nop-job-service/src/main/resources/_vfs/nop/job/model/NopJobSchedule/NopJobSchedule.xbiz",
      rel_path: "nop/job/model/NopJobSchedule/NopJobSchedule.xbiz",
      sha256: "10d048a2468724e8433a22ddb3e170eb3c532ff4220c922c4bd7606633451a3f",
      text: xbiz_text_253,
    },
    {
      path: "nop-job/nop-job-service/src/main/resources/_vfs/nop/job/model/NopJobSchedule/_NopJobSchedule.xbiz",
      rel_path: "nop/job/model/NopJobSchedule/_NopJobSchedule.xbiz",
      sha256: "a8e166b774a38f9c553e716cd2696d95ba0c4005ac1414b1e4605c00d1e8496d",
      text: xbiz_text_254,
    },
    {
      path: "nop-job/nop-job-service/src/main/resources/_vfs/nop/job/model/NopJobTask/NopJobTask.xbiz",
      rel_path: "nop/job/model/NopJobTask/NopJobTask.xbiz",
      sha256: "1f1d4060269c4de1ee41af1b230ef937143416e4643c993c5a8910141ad84c01",
      text: xbiz_text_255,
    },
    {
      path: "nop-job/nop-job-service/src/main/resources/_vfs/nop/job/model/NopJobTask/_NopJobTask.xbiz",
      rel_path: "nop/job/model/NopJobTask/_NopJobTask.xbiz",
      sha256: "eaf6aefa4cee08a06ecff5bc4a0d3790529baeda45e75e69935aec3d2ccf27f8",
      text: xbiz_text_256,
    },
    {
      path: "nop-job/nop-job-service/src/main/resources/_vfs/nop/job/model/NopJobTaskLog/NopJobTaskLog.xbiz",
      rel_path: "nop/job/model/NopJobTaskLog/NopJobTaskLog.xbiz",
      sha256: "b8e26624780bba11add610f10b2d8b61bc638fed9c51e20c9545fd8524a34443",
      text: xbiz_text_257,
    },
    {
      path: "nop-job/nop-job-service/src/main/resources/_vfs/nop/job/model/NopJobTaskLog/_NopJobTaskLog.xbiz",
      rel_path: "nop/job/model/NopJobTaskLog/_NopJobTaskLog.xbiz",
      sha256: "bbe9223c089af989e473ee0afd81f477a8bf3f47aec6fecf71aa0e151f9f02b1",
      text: xbiz_text_258,
    },
    {
      path: "nop-job/nop-job-service/target/classes/_vfs/nop/job/model/NopJobFire/NopJobFire.xbiz",
      rel_path: "nop/job/model/NopJobFire/NopJobFire.xbiz",
      sha256: "8b38425c14f5ceae2e6ca062439ed52bef714f6825364e83531360cf253fe516",
      text: xbiz_text_251,
    },
    {
      path: "nop-job/nop-job-service/target/classes/_vfs/nop/job/model/NopJobFire/_NopJobFire.xbiz",
      rel_path: "nop/job/model/NopJobFire/_NopJobFire.xbiz",
      sha256: "e7267056c137ada68b4480fb018f7781ee7d92677ab2dcfec2343f73702bdb1e",
      text: xbiz_text_252,
    },
    {
      path: "nop-job/nop-job-service/target/classes/_vfs/nop/job/model/NopJobSchedule/NopJobSchedule.xbiz",
      rel_path: "nop/job/model/NopJobSchedule/NopJobSchedule.xbiz",
      sha256: "10d048a2468724e8433a22ddb3e170eb3c532ff4220c922c4bd7606633451a3f",
      text: xbiz_text_253,
    },
    {
      path: "nop-job/nop-job-service/target/classes/_vfs/nop/job/model/NopJobSchedule/_NopJobSchedule.xbiz",
      rel_path: "nop/job/model/NopJobSchedule/_NopJobSchedule.xbiz",
      sha256: "a8e166b774a38f9c553e716cd2696d95ba0c4005ac1414b1e4605c00d1e8496d",
      text: xbiz_text_254,
    },
    {
      path: "nop-job/nop-job-service/target/classes/_vfs/nop/job/model/NopJobTask/NopJobTask.xbiz",
      rel_path: "nop/job/model/NopJobTask/NopJobTask.xbiz",
      sha256: "1f1d4060269c4de1ee41af1b230ef937143416e4643c993c5a8910141ad84c01",
      text: xbiz_text_255,
    },
    {
      path: "nop-job/nop-job-service/target/classes/_vfs/nop/job/model/NopJobTask/_NopJobTask.xbiz",
      rel_path: "nop/job/model/NopJobTask/_NopJobTask.xbiz",
      sha256: "eaf6aefa4cee08a06ecff5bc4a0d3790529baeda45e75e69935aec3d2ccf27f8",
      text: xbiz_text_256,
    },
    {
      path: "nop-job/nop-job-service/target/classes/_vfs/nop/job/model/NopJobTaskLog/NopJobTaskLog.xbiz",
      rel_path: "nop/job/model/NopJobTaskLog/NopJobTaskLog.xbiz",
      sha256: "b8e26624780bba11add610f10b2d8b61bc638fed9c51e20c9545fd8524a34443",
      text: xbiz_text_257,
    },
    {
      path: "nop-job/nop-job-service/target/classes/_vfs/nop/job/model/NopJobTaskLog/_NopJobTaskLog.xbiz",
      rel_path: "nop/job/model/NopJobTaskLog/_NopJobTaskLog.xbiz",
      sha256: "bbe9223c089af989e473ee0afd81f477a8bf3f47aec6fecf71aa0e151f9f02b1",
      text: xbiz_text_258,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaBusinessDomain/NopMetaBusinessDomain.xbiz",
      rel_path: "nop/metadata/model/NopMetaBusinessDomain/NopMetaBusinessDomain.xbiz",
      sha256: "aae9ca85a7762ee748cb513b514027b86f0b18056983c7c06c5dabe4e6569c4d",
      text: xbiz_text_259,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaBusinessDomain/_NopMetaBusinessDomain.xbiz",
      rel_path: "nop/metadata/model/NopMetaBusinessDomain/_NopMetaBusinessDomain.xbiz",
      sha256: "29b8d80dd23d1a895929f3fb59a02b8ba5d79f8bc42c1518c855529c8ae9e283",
      text: xbiz_text_260,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaCatalog/NopMetaCatalog.xbiz",
      rel_path: "nop/metadata/model/NopMetaCatalog/NopMetaCatalog.xbiz",
      sha256: "c36f901c838178b62a7dc36dbdea28f8735352326c8595adc97660cd0c8a5e18",
      text: xbiz_text_261,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaCatalog/_NopMetaCatalog.xbiz",
      rel_path: "nop/metadata/model/NopMetaCatalog/_NopMetaCatalog.xbiz",
      sha256: "06cec9e80f190cf52f37692738292d286629e7775dcaa37b8ae5004b955c5f8c",
      text: xbiz_text_262,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaClassification/NopMetaClassification.xbiz",
      rel_path: "nop/metadata/model/NopMetaClassification/NopMetaClassification.xbiz",
      sha256: "e051fa0bc1dc29400d3fd6da2eef0c65024b5ee9f495723476d7518e1def0cdb",
      text: xbiz_text_263,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaClassification/_NopMetaClassification.xbiz",
      rel_path: "nop/metadata/model/NopMetaClassification/_NopMetaClassification.xbiz",
      sha256: "a96e6ad52812951c0b7b8cc7d71eb03bba4b5d7d3d53c6a081e1994b5168c95d",
      text: xbiz_text_264,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaDataContract/NopMetaDataContract.xbiz",
      rel_path: "nop/metadata/model/NopMetaDataContract/NopMetaDataContract.xbiz",
      sha256: "78350e6bc5644c71223351599a8f95d6ebe7993422b8cecbc3e44ce4031ef2ae",
      text: xbiz_text_265,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaDataContract/_NopMetaDataContract.xbiz",
      rel_path: "nop/metadata/model/NopMetaDataContract/_NopMetaDataContract.xbiz",
      sha256: "91634b6a47c0178f74843f49dea527e556fce5cab97c3bfbb8f89c8b61ff5f21",
      text: xbiz_text_266,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaDataProduct/NopMetaDataProduct.xbiz",
      rel_path: "nop/metadata/model/NopMetaDataProduct/NopMetaDataProduct.xbiz",
      sha256: "6eec14708054cbc4be20ae3b0d9fda19eff75d32855f9669e386038dacec02d4",
      text: xbiz_text_267,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaDataProduct/_NopMetaDataProduct.xbiz",
      rel_path: "nop/metadata/model/NopMetaDataProduct/_NopMetaDataProduct.xbiz",
      sha256: "06321a2c2cdec5b0c2fd953e38ac769c0024f62459a2f2a01b22bf421548425a",
      text: xbiz_text_268,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaDataSource/NopMetaDataSource.xbiz",
      rel_path: "nop/metadata/model/NopMetaDataSource/NopMetaDataSource.xbiz",
      sha256: "c19c234c61d4626fb8eda9c025bb7bc295a4f9d80fe7f4099572ccb8efaa5f0a",
      text: xbiz_text_269,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaDataSource/_NopMetaDataSource.xbiz",
      rel_path: "nop/metadata/model/NopMetaDataSource/_NopMetaDataSource.xbiz",
      sha256: "d2c4e559074f87b9b71f7db76259e113212561d8864bab380ebf52738798cdd4",
      text: xbiz_text_270,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaDict/NopMetaDict.xbiz",
      rel_path: "nop/metadata/model/NopMetaDict/NopMetaDict.xbiz",
      sha256: "76946665dfb44bf74614f355b4164480d050fdbf48981180f6f4d647e6fe134e",
      text: xbiz_text_271,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaDict/_NopMetaDict.xbiz",
      rel_path: "nop/metadata/model/NopMetaDict/_NopMetaDict.xbiz",
      sha256: "929e49c223b617c44c902b5296435c1b40f21b445513c4f94bda4068cd8e1352",
      text: xbiz_text_272,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaDictItem/NopMetaDictItem.xbiz",
      rel_path: "nop/metadata/model/NopMetaDictItem/NopMetaDictItem.xbiz",
      sha256: "f72e56a8a12df295ffdd2560e7d6d96b77b358aa9befe8880ad1ac24db3d9a8e",
      text: xbiz_text_273,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaDictItem/_NopMetaDictItem.xbiz",
      rel_path: "nop/metadata/model/NopMetaDictItem/_NopMetaDictItem.xbiz",
      sha256: "64410b62a05b3772210e46d31c94e214fc82aaa6ef6b6ced07cf6734f9def69a",
      text: xbiz_text_274,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaDomain/NopMetaDomain.xbiz",
      rel_path: "nop/metadata/model/NopMetaDomain/NopMetaDomain.xbiz",
      sha256: "9c7d1fe6c047203dcad6af405d38aab0c93db09d25fe5373bbe907ce26811caa",
      text: xbiz_text_275,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaDomain/_NopMetaDomain.xbiz",
      rel_path: "nop/metadata/model/NopMetaDomain/_NopMetaDomain.xbiz",
      sha256: "df0a9d455ddec9ce2ed48d4d4542f5064207d08e229d2066aa3ae7a276bcac31",
      text: xbiz_text_276,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntity/NopMetaEntity.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntity/NopMetaEntity.xbiz",
      sha256: "b187ed3d5bd491e1ec70bb39695d331626b628232f51452660028844a0edbd9a",
      text: xbiz_text_277,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntity/_NopMetaEntity.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntity/_NopMetaEntity.xbiz",
      sha256: "c4980f4ed29a452625dd71c81ed2f2d6c036e171edaa56a1fb991057b8e08325",
      text: xbiz_text_278,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityDimension/NopMetaEntityDimension.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityDimension/NopMetaEntityDimension.xbiz",
      sha256: "138978847aa9348a8f438ae46d2107aa41284359f386885a13f5d7ab1a810368",
      text: xbiz_text_279,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityDimension/_NopMetaEntityDimension.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityDimension/_NopMetaEntityDimension.xbiz",
      sha256: "b3c9c41637a866d18e357a745dca900915cd1e1d3a2ac2fa95cc4da40074b36c",
      text: xbiz_text_280,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityField/NopMetaEntityField.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityField/NopMetaEntityField.xbiz",
      sha256: "23aad908579893fed85db794d8bc315793cf2d9fcd3cdb589fcba661647d2ce3",
      text: xbiz_text_281,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityField/_NopMetaEntityField.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityField/_NopMetaEntityField.xbiz",
      sha256: "75fdd9e79246ca7b45a9f8c28475493489ee6c9a9226239ebc17d2b6f6f5d4e7",
      text: xbiz_text_282,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityFilter/NopMetaEntityFilter.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityFilter/NopMetaEntityFilter.xbiz",
      sha256: "1ba1ccca2d4eb7d7bdd002d216fd8ac23a760e3a90ac546008a3ea615f751b43",
      text: xbiz_text_283,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityFilter/_NopMetaEntityFilter.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityFilter/_NopMetaEntityFilter.xbiz",
      sha256: "949e55f724f2ce3e4470b51ad38d872f62209dbbc2c49cffba2500f66280e5b2",
      text: xbiz_text_284,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityIndex/NopMetaEntityIndex.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityIndex/NopMetaEntityIndex.xbiz",
      sha256: "9bd0fbfad01787f4ebe9b92eceebf3e3a0d0045548b0e3b2de53ac533fc58e22",
      text: xbiz_text_285,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityIndex/_NopMetaEntityIndex.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityIndex/_NopMetaEntityIndex.xbiz",
      sha256: "907e186897280e020196f255c0e056b6f202b8b83e6d7047e0d99edddb3989a2",
      text: xbiz_text_286,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityJoin/NopMetaEntityJoin.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityJoin/NopMetaEntityJoin.xbiz",
      sha256: "98b2b4c558b6f8185bccc6d2192960600ced45bf88832ed691c6e37251b296d6",
      text: xbiz_text_287,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityJoin/_NopMetaEntityJoin.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityJoin/_NopMetaEntityJoin.xbiz",
      sha256: "7d0d75556392b04b3e0c661103d0ff4b221e6d7b9957a55b42ed44b11edc7a24",
      text: xbiz_text_288,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityMeasure/NopMetaEntityMeasure.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityMeasure/NopMetaEntityMeasure.xbiz",
      sha256: "3672c18c7d0c3280e9bde10d20d1d0af8ddad7a7776195631374f4c03ea6dd0d",
      text: xbiz_text_289,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityMeasure/_NopMetaEntityMeasure.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityMeasure/_NopMetaEntityMeasure.xbiz",
      sha256: "78e04b8568c353c3bf10f0291012f77469383eeb23125f136cba2e54a7fe6315",
      text: xbiz_text_290,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityMethod/NopMetaEntityMethod.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityMethod/NopMetaEntityMethod.xbiz",
      sha256: "6199c4ebf8f97a4a4fa4c986085afb09b778b35740ff9659337c465725ac1d8f",
      text: xbiz_text_291,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityMethod/_NopMetaEntityMethod.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityMethod/_NopMetaEntityMethod.xbiz",
      sha256: "99d2af959e3ea4b92ba62b1781f4fc22bf4fbc628b4fb85a1641ee794b7e1ef8",
      text: xbiz_text_292,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityRelation/NopMetaEntityRelation.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityRelation/NopMetaEntityRelation.xbiz",
      sha256: "e1b19e4c3eb8357f0e9ac9c0e252fe18f276486ea7fbde4aff04ff9183d11e96",
      text: xbiz_text_293,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityRelation/_NopMetaEntityRelation.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityRelation/_NopMetaEntityRelation.xbiz",
      sha256: "a803dd85c31f5fc5f9eeb9b9a73f640e8577559c101451548ceb0ab8a0829eb3",
      text: xbiz_text_294,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityUniqueKey/NopMetaEntityUniqueKey.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityUniqueKey/NopMetaEntityUniqueKey.xbiz",
      sha256: "5099610946e76b14b2f1bb3c9ebf04ef33435719b3b5185e62fb4a54898fdab4",
      text: xbiz_text_295,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaEntityUniqueKey/_NopMetaEntityUniqueKey.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityUniqueKey/_NopMetaEntityUniqueKey.xbiz",
      sha256: "36fe80bf51837cd3559085d13331f8ce0bda42b35d6be3e4d24ad7a419218d46",
      text: xbiz_text_296,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaGlossary/NopMetaGlossary.xbiz",
      rel_path: "nop/metadata/model/NopMetaGlossary/NopMetaGlossary.xbiz",
      sha256: "4f48c146186f1ff85bba98114857f0b04ae24c1151c4044cc4dc38163a8f5fd2",
      text: xbiz_text_297,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaGlossary/_NopMetaGlossary.xbiz",
      rel_path: "nop/metadata/model/NopMetaGlossary/_NopMetaGlossary.xbiz",
      sha256: "9ca5731fc0da06f2539802576a71e60f2bc8f9276b0be7ff857d942772dbee69",
      text: xbiz_text_298,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaGlossaryTerm/NopMetaGlossaryTerm.xbiz",
      rel_path: "nop/metadata/model/NopMetaGlossaryTerm/NopMetaGlossaryTerm.xbiz",
      sha256: "283f8c5dbe0fe6482b9bcbc631ddfd6b04533c8b2fcc205d031e0b177287596d",
      text: xbiz_text_299,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaGlossaryTerm/_NopMetaGlossaryTerm.xbiz",
      rel_path: "nop/metadata/model/NopMetaGlossaryTerm/_NopMetaGlossaryTerm.xbiz",
      sha256: "4d1aeb9e9289ab9b86d7f17e07344262914751a1eaa5d781cfc46f255a5ffcf3",
      text: xbiz_text_300,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaLineageEdge/NopMetaLineageEdge.xbiz",
      rel_path: "nop/metadata/model/NopMetaLineageEdge/NopMetaLineageEdge.xbiz",
      sha256: "902abd4de662ae7e580b76470cade880f55296d9c36e5b996e8470770cc322cf",
      text: xbiz_text_301,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaLineageEdge/_NopMetaLineageEdge.xbiz",
      rel_path: "nop/metadata/model/NopMetaLineageEdge/_NopMetaLineageEdge.xbiz",
      sha256: "a40d0ed0b3c526cb0b6bdb8ab07fa321029c4f309deb090f37d0c9ed4a6ac654",
      text: xbiz_text_302,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaManifest/NopMetaManifest.xbiz",
      rel_path: "nop/metadata/model/NopMetaManifest/NopMetaManifest.xbiz",
      sha256: "3c255c138d566b2cc1609cb8c002c7bdf4c4e72db46badcb4b5d138bd331e1ce",
      text: xbiz_text_303,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaManifest/_NopMetaManifest.xbiz",
      rel_path: "nop/metadata/model/NopMetaManifest/_NopMetaManifest.xbiz",
      sha256: "879960b3d237b1cca475551009286d42201a994e026720bbac39fffb0c9ab354",
      text: xbiz_text_304,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaMethodArg/NopMetaMethodArg.xbiz",
      rel_path: "nop/metadata/model/NopMetaMethodArg/NopMetaMethodArg.xbiz",
      sha256: "518dddac10b0a5af4f9f60fceb6b109dcf755de39542bff13cd91b5d5173ac3b",
      text: xbiz_text_305,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaMethodArg/_NopMetaMethodArg.xbiz",
      rel_path: "nop/metadata/model/NopMetaMethodArg/_NopMetaMethodArg.xbiz",
      sha256: "d85fa04fa2ecbe10c6ddb3ad6c751a57fe8d78952e3588f2aeeffab93177c4e4",
      text: xbiz_text_306,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaModelChangedEvent/NopMetaModelChangedEvent.xbiz",
      rel_path: "nop/metadata/model/NopMetaModelChangedEvent/NopMetaModelChangedEvent.xbiz",
      sha256: "a28a12210b08a0e399de31b9207838190b846d6326c82e7c360f3102abda3843",
      text: xbiz_text_307,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaModelChangedEvent/_NopMetaModelChangedEvent.xbiz",
      rel_path: "nop/metadata/model/NopMetaModelChangedEvent/_NopMetaModelChangedEvent.xbiz",
      sha256: "e0dd741811e94bc81f3c85d4653cbc29dc7ebeb28e87f7bff0345edece159274",
      text: xbiz_text_308,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaModule/NopMetaModule.xbiz",
      rel_path: "nop/metadata/model/NopMetaModule/NopMetaModule.xbiz",
      sha256: "b894a41949c5bf6e5b9fe5a884b64cf17984c69e63e75704ec43847db1a9866e",
      text: xbiz_text_309,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaModule/_NopMetaModule.xbiz",
      rel_path: "nop/metadata/model/NopMetaModule/_NopMetaModule.xbiz",
      sha256: "0d5327fea544dbc46d99a72042ac8acbbde06bba71995a7ed8c0621f424938b8",
      text: xbiz_text_310,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaOrmModel/NopMetaOrmModel.xbiz",
      rel_path: "nop/metadata/model/NopMetaOrmModel/NopMetaOrmModel.xbiz",
      sha256: "f2074f4ecb68f44f94d70b88635f1853630e2f318aa3927fd12eb33bcc15c4b9",
      text: xbiz_text_311,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaOrmModel/_NopMetaOrmModel.xbiz",
      rel_path: "nop/metadata/model/NopMetaOrmModel/_NopMetaOrmModel.xbiz",
      sha256: "a13f938e23c39c7cd631db922c242b8d378da0b084d5da4199f46845e24fb214",
      text: xbiz_text_312,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaPipeline/NopMetaPipeline.xbiz",
      rel_path: "nop/metadata/model/NopMetaPipeline/NopMetaPipeline.xbiz",
      sha256: "515a7676b7a0b4c41086267e4b9cb571a4afee254c19434188246835deb7564e",
      text: xbiz_text_313,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaPipeline/_NopMetaPipeline.xbiz",
      rel_path: "nop/metadata/model/NopMetaPipeline/_NopMetaPipeline.xbiz",
      sha256: "bb3e20d2de51027b1c3a7073cc252dce02fdc03f57a3de2ff7fba5977438846a",
      text: xbiz_text_314,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaProfilingResult/NopMetaProfilingResult.xbiz",
      rel_path: "nop/metadata/model/NopMetaProfilingResult/NopMetaProfilingResult.xbiz",
      sha256: "9009103b722962c97378f53ede59302e4fa6b5f518796feceb8c2109b3d6ce4f",
      text: xbiz_text_315,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaProfilingResult/_NopMetaProfilingResult.xbiz",
      rel_path: "nop/metadata/model/NopMetaProfilingResult/_NopMetaProfilingResult.xbiz",
      sha256: "a9cb2f2235d9d81182e4fc54876b82efbb7b7e50d91601bfefa65565aae072e8",
      text: xbiz_text_316,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaProfilingRule/NopMetaProfilingRule.xbiz",
      rel_path: "nop/metadata/model/NopMetaProfilingRule/NopMetaProfilingRule.xbiz",
      sha256: "2a700fae319c1abc699ff31e10c825790719bdba4045f045130ae95b142b444d",
      text: xbiz_text_317,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaProfilingRule/_NopMetaProfilingRule.xbiz",
      rel_path: "nop/metadata/model/NopMetaProfilingRule/_NopMetaProfilingRule.xbiz",
      sha256: "40c82127a93eb6a4f3afb9e82379a326128cdfc24dcf214bcb6ddcddbf25738a",
      text: xbiz_text_318,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaQualityCheckpoint/NopMetaQualityCheckpoint.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityCheckpoint/NopMetaQualityCheckpoint.xbiz",
      sha256: "5adfb1b151e82539bc9b74c5c8beb15937a2bfc20cf694b997871329576bedbe",
      text: xbiz_text_319,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaQualityCheckpoint/_NopMetaQualityCheckpoint.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityCheckpoint/_NopMetaQualityCheckpoint.xbiz",
      sha256: "914ed0a1fdac0980315b8eb2d7d484ed4a4853c26488971ed91a8a0c3d2e23d6",
      text: xbiz_text_320,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaQualityResult/NopMetaQualityResult.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityResult/NopMetaQualityResult.xbiz",
      sha256: "aea70c6e4ec31572a2df3bc945f04c4ae5e53cd6280e9a7fc62d2929eff60090",
      text: xbiz_text_321,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaQualityResult/_NopMetaQualityResult.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityResult/_NopMetaQualityResult.xbiz",
      sha256: "56263549a35686e6d69aa7539dc76e25089dfd3d4613e6c0e940572ea88ef94e",
      text: xbiz_text_322,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaQualityRule/NopMetaQualityRule.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityRule/NopMetaQualityRule.xbiz",
      sha256: "1aacde408693a271c845c6f8ac8c3667b0afe3b32af6445f799eb232ebfd305c",
      text: xbiz_text_323,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaQualityRule/_NopMetaQualityRule.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityRule/_NopMetaQualityRule.xbiz",
      sha256: "d9c1dd93fc6ff1b0352be76ef72cf5261b44fff47a7dfe40a230b57d66b72e67",
      text: xbiz_text_324,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaQualityScore/NopMetaQualityScore.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityScore/NopMetaQualityScore.xbiz",
      sha256: "1319e6f70bc85317f15f9c8f2e8364ed8440ae6d00870a0ca992d1c858a6baec",
      text: xbiz_text_325,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaQualityScore/_NopMetaQualityScore.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityScore/_NopMetaQualityScore.xbiz",
      sha256: "f59d2ceeb7ea69f5bbd9a7733e48e391622a3325ec8469b919cacd716c1d30ba",
      text: xbiz_text_326,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaReconciliationConfig/NopMetaReconciliationConfig.xbiz",
      rel_path: "nop/metadata/model/NopMetaReconciliationConfig/NopMetaReconciliationConfig.xbiz",
      sha256: "b899c16bdc747ffba42197a6eb97a38abb6fa386fe96c6077670f9bdcb6f223f",
      text: xbiz_text_327,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaReconciliationConfig/_NopMetaReconciliationConfig.xbiz",
      rel_path: "nop/metadata/model/NopMetaReconciliationConfig/_NopMetaReconciliationConfig.xbiz",
      sha256: "489ca2010e859072901cba3e87cdce9c29e45e61bfbb777aa44563645556edf4",
      text: xbiz_text_328,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaReconciliationEntity/NopMetaReconciliationEntity.xbiz",
      rel_path: "nop/metadata/model/NopMetaReconciliationEntity/NopMetaReconciliationEntity.xbiz",
      sha256: "7a01d499408dd1747763075673097f256b826e39eb2117dde0c182678f485c98",
      text: xbiz_text_329,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaReconciliationEntity/_NopMetaReconciliationEntity.xbiz",
      rel_path: "nop/metadata/model/NopMetaReconciliationEntity/_NopMetaReconciliationEntity.xbiz",
      sha256: "4adb428caaa26c9e17a9d81bf3743cd6121762528cd504d96dd25c11da920beb",
      text: xbiz_text_330,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaReconciliationResult/NopMetaReconciliationResult.xbiz",
      rel_path: "nop/metadata/model/NopMetaReconciliationResult/NopMetaReconciliationResult.xbiz",
      sha256: "af3d3624fdc6c9deff870f84b044fc03c77a45b9a02194f8fe40184fcae71f51",
      text: xbiz_text_331,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaReconciliationResult/_NopMetaReconciliationResult.xbiz",
      rel_path: "nop/metadata/model/NopMetaReconciliationResult/_NopMetaReconciliationResult.xbiz",
      sha256: "3fe29073b1c41119179068a203d0a027a52136c30501b28a6f1814229d41dc79",
      text: xbiz_text_332,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaSemanticType/NopMetaSemanticType.xbiz",
      rel_path: "nop/metadata/model/NopMetaSemanticType/NopMetaSemanticType.xbiz",
      sha256: "38bee6c5f3113474cb5b226dd79adda54fd56dfd49da7b52dee551ad7abf1cb3",
      text: xbiz_text_333,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaSemanticType/_NopMetaSemanticType.xbiz",
      rel_path: "nop/metadata/model/NopMetaSemanticType/_NopMetaSemanticType.xbiz",
      sha256: "2854a8d2f6accc678e10dcc340342fc3aecf187340a16beb384cc324ea239822",
      text: xbiz_text_334,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaTag/NopMetaTag.xbiz",
      rel_path: "nop/metadata/model/NopMetaTag/NopMetaTag.xbiz",
      sha256: "677b014a9c2996461d72dea9be4b0dac9e7b397e55fc4ab4612596c530e79554",
      text: xbiz_text_335,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaTag/_NopMetaTag.xbiz",
      rel_path: "nop/metadata/model/NopMetaTag/_NopMetaTag.xbiz",
      sha256: "642b02c00857e257b96a13aca22621a56859f66087f9c0a8e76f684b5e2dede9",
      text: xbiz_text_336,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaTagLabel/NopMetaTagLabel.xbiz",
      rel_path: "nop/metadata/model/NopMetaTagLabel/NopMetaTagLabel.xbiz",
      sha256: "98626607e87750796eff8c23b822f95014a21d1c825b1527616645d3ca552362",
      text: xbiz_text_337,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/main/resources/_vfs/nop/metadata/model/NopMetaTagLabel/_NopMetaTagLabel.xbiz",
      rel_path: "nop/metadata/model/NopMetaTagLabel/_NopMetaTagLabel.xbiz",
      sha256: "955e45b3777bb939fa5969be6c1d8f386dc5ae0c3f6bc8e20896dce742dc6c75",
      text: xbiz_text_338,
    },
    {
      path: "nop-metadata/nop-metadata-service/src/test/resources/_vfs/_delta/default/nop/metadata/model/NopMetaQualityScore/NopMetaQualityScore.xbiz",
      rel_path: "_delta/default/nop/metadata/model/NopMetaQualityScore/NopMetaQualityScore.xbiz",
      sha256: "e6cda676057cd0407af78b9e890c7199315babcccdb2aaac0647bfad1c3a6404",
      text: xbiz_text_339,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaBusinessDomain/NopMetaBusinessDomain.xbiz",
      rel_path: "nop/metadata/model/NopMetaBusinessDomain/NopMetaBusinessDomain.xbiz",
      sha256: "aae9ca85a7762ee748cb513b514027b86f0b18056983c7c06c5dabe4e6569c4d",
      text: xbiz_text_259,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaBusinessDomain/_NopMetaBusinessDomain.xbiz",
      rel_path: "nop/metadata/model/NopMetaBusinessDomain/_NopMetaBusinessDomain.xbiz",
      sha256: "29b8d80dd23d1a895929f3fb59a02b8ba5d79f8bc42c1518c855529c8ae9e283",
      text: xbiz_text_260,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaCatalog/NopMetaCatalog.xbiz",
      rel_path: "nop/metadata/model/NopMetaCatalog/NopMetaCatalog.xbiz",
      sha256: "c36f901c838178b62a7dc36dbdea28f8735352326c8595adc97660cd0c8a5e18",
      text: xbiz_text_261,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaCatalog/_NopMetaCatalog.xbiz",
      rel_path: "nop/metadata/model/NopMetaCatalog/_NopMetaCatalog.xbiz",
      sha256: "06cec9e80f190cf52f37692738292d286629e7775dcaa37b8ae5004b955c5f8c",
      text: xbiz_text_262,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaClassification/NopMetaClassification.xbiz",
      rel_path: "nop/metadata/model/NopMetaClassification/NopMetaClassification.xbiz",
      sha256: "e051fa0bc1dc29400d3fd6da2eef0c65024b5ee9f495723476d7518e1def0cdb",
      text: xbiz_text_263,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaClassification/_NopMetaClassification.xbiz",
      rel_path: "nop/metadata/model/NopMetaClassification/_NopMetaClassification.xbiz",
      sha256: "a96e6ad52812951c0b7b8cc7d71eb03bba4b5d7d3d53c6a081e1994b5168c95d",
      text: xbiz_text_264,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaDataContract/NopMetaDataContract.xbiz",
      rel_path: "nop/metadata/model/NopMetaDataContract/NopMetaDataContract.xbiz",
      sha256: "78350e6bc5644c71223351599a8f95d6ebe7993422b8cecbc3e44ce4031ef2ae",
      text: xbiz_text_265,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaDataContract/_NopMetaDataContract.xbiz",
      rel_path: "nop/metadata/model/NopMetaDataContract/_NopMetaDataContract.xbiz",
      sha256: "91634b6a47c0178f74843f49dea527e556fce5cab97c3bfbb8f89c8b61ff5f21",
      text: xbiz_text_266,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaDataProduct/NopMetaDataProduct.xbiz",
      rel_path: "nop/metadata/model/NopMetaDataProduct/NopMetaDataProduct.xbiz",
      sha256: "6eec14708054cbc4be20ae3b0d9fda19eff75d32855f9669e386038dacec02d4",
      text: xbiz_text_267,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaDataProduct/_NopMetaDataProduct.xbiz",
      rel_path: "nop/metadata/model/NopMetaDataProduct/_NopMetaDataProduct.xbiz",
      sha256: "06321a2c2cdec5b0c2fd953e38ac769c0024f62459a2f2a01b22bf421548425a",
      text: xbiz_text_268,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaDataSource/NopMetaDataSource.xbiz",
      rel_path: "nop/metadata/model/NopMetaDataSource/NopMetaDataSource.xbiz",
      sha256: "c19c234c61d4626fb8eda9c025bb7bc295a4f9d80fe7f4099572ccb8efaa5f0a",
      text: xbiz_text_269,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaDataSource/_NopMetaDataSource.xbiz",
      rel_path: "nop/metadata/model/NopMetaDataSource/_NopMetaDataSource.xbiz",
      sha256: "d2c4e559074f87b9b71f7db76259e113212561d8864bab380ebf52738798cdd4",
      text: xbiz_text_270,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaDict/NopMetaDict.xbiz",
      rel_path: "nop/metadata/model/NopMetaDict/NopMetaDict.xbiz",
      sha256: "76946665dfb44bf74614f355b4164480d050fdbf48981180f6f4d647e6fe134e",
      text: xbiz_text_271,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaDict/_NopMetaDict.xbiz",
      rel_path: "nop/metadata/model/NopMetaDict/_NopMetaDict.xbiz",
      sha256: "929e49c223b617c44c902b5296435c1b40f21b445513c4f94bda4068cd8e1352",
      text: xbiz_text_272,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaDictItem/NopMetaDictItem.xbiz",
      rel_path: "nop/metadata/model/NopMetaDictItem/NopMetaDictItem.xbiz",
      sha256: "f72e56a8a12df295ffdd2560e7d6d96b77b358aa9befe8880ad1ac24db3d9a8e",
      text: xbiz_text_273,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaDictItem/_NopMetaDictItem.xbiz",
      rel_path: "nop/metadata/model/NopMetaDictItem/_NopMetaDictItem.xbiz",
      sha256: "64410b62a05b3772210e46d31c94e214fc82aaa6ef6b6ced07cf6734f9def69a",
      text: xbiz_text_274,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaDomain/NopMetaDomain.xbiz",
      rel_path: "nop/metadata/model/NopMetaDomain/NopMetaDomain.xbiz",
      sha256: "9c7d1fe6c047203dcad6af405d38aab0c93db09d25fe5373bbe907ce26811caa",
      text: xbiz_text_275,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaDomain/_NopMetaDomain.xbiz",
      rel_path: "nop/metadata/model/NopMetaDomain/_NopMetaDomain.xbiz",
      sha256: "df0a9d455ddec9ce2ed48d4d4542f5064207d08e229d2066aa3ae7a276bcac31",
      text: xbiz_text_276,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntity/NopMetaEntity.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntity/NopMetaEntity.xbiz",
      sha256: "b187ed3d5bd491e1ec70bb39695d331626b628232f51452660028844a0edbd9a",
      text: xbiz_text_277,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntity/_NopMetaEntity.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntity/_NopMetaEntity.xbiz",
      sha256: "c4980f4ed29a452625dd71c81ed2f2d6c036e171edaa56a1fb991057b8e08325",
      text: xbiz_text_278,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityDimension/NopMetaEntityDimension.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityDimension/NopMetaEntityDimension.xbiz",
      sha256: "138978847aa9348a8f438ae46d2107aa41284359f386885a13f5d7ab1a810368",
      text: xbiz_text_279,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityDimension/_NopMetaEntityDimension.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityDimension/_NopMetaEntityDimension.xbiz",
      sha256: "b3c9c41637a866d18e357a745dca900915cd1e1d3a2ac2fa95cc4da40074b36c",
      text: xbiz_text_280,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityField/NopMetaEntityField.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityField/NopMetaEntityField.xbiz",
      sha256: "23aad908579893fed85db794d8bc315793cf2d9fcd3cdb589fcba661647d2ce3",
      text: xbiz_text_281,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityField/_NopMetaEntityField.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityField/_NopMetaEntityField.xbiz",
      sha256: "75fdd9e79246ca7b45a9f8c28475493489ee6c9a9226239ebc17d2b6f6f5d4e7",
      text: xbiz_text_282,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityFilter/NopMetaEntityFilter.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityFilter/NopMetaEntityFilter.xbiz",
      sha256: "1ba1ccca2d4eb7d7bdd002d216fd8ac23a760e3a90ac546008a3ea615f751b43",
      text: xbiz_text_283,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityFilter/_NopMetaEntityFilter.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityFilter/_NopMetaEntityFilter.xbiz",
      sha256: "949e55f724f2ce3e4470b51ad38d872f62209dbbc2c49cffba2500f66280e5b2",
      text: xbiz_text_284,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityIndex/NopMetaEntityIndex.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityIndex/NopMetaEntityIndex.xbiz",
      sha256: "9bd0fbfad01787f4ebe9b92eceebf3e3a0d0045548b0e3b2de53ac533fc58e22",
      text: xbiz_text_285,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityIndex/_NopMetaEntityIndex.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityIndex/_NopMetaEntityIndex.xbiz",
      sha256: "907e186897280e020196f255c0e056b6f202b8b83e6d7047e0d99edddb3989a2",
      text: xbiz_text_286,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityJoin/NopMetaEntityJoin.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityJoin/NopMetaEntityJoin.xbiz",
      sha256: "98b2b4c558b6f8185bccc6d2192960600ced45bf88832ed691c6e37251b296d6",
      text: xbiz_text_287,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityJoin/_NopMetaEntityJoin.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityJoin/_NopMetaEntityJoin.xbiz",
      sha256: "7d0d75556392b04b3e0c661103d0ff4b221e6d7b9957a55b42ed44b11edc7a24",
      text: xbiz_text_288,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityMeasure/NopMetaEntityMeasure.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityMeasure/NopMetaEntityMeasure.xbiz",
      sha256: "3672c18c7d0c3280e9bde10d20d1d0af8ddad7a7776195631374f4c03ea6dd0d",
      text: xbiz_text_289,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityMeasure/_NopMetaEntityMeasure.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityMeasure/_NopMetaEntityMeasure.xbiz",
      sha256: "78e04b8568c353c3bf10f0291012f77469383eeb23125f136cba2e54a7fe6315",
      text: xbiz_text_290,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityMethod/NopMetaEntityMethod.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityMethod/NopMetaEntityMethod.xbiz",
      sha256: "6199c4ebf8f97a4a4fa4c986085afb09b778b35740ff9659337c465725ac1d8f",
      text: xbiz_text_291,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityMethod/_NopMetaEntityMethod.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityMethod/_NopMetaEntityMethod.xbiz",
      sha256: "99d2af959e3ea4b92ba62b1781f4fc22bf4fbc628b4fb85a1641ee794b7e1ef8",
      text: xbiz_text_292,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityRelation/NopMetaEntityRelation.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityRelation/NopMetaEntityRelation.xbiz",
      sha256: "e1b19e4c3eb8357f0e9ac9c0e252fe18f276486ea7fbde4aff04ff9183d11e96",
      text: xbiz_text_293,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityRelation/_NopMetaEntityRelation.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityRelation/_NopMetaEntityRelation.xbiz",
      sha256: "a803dd85c31f5fc5f9eeb9b9a73f640e8577559c101451548ceb0ab8a0829eb3",
      text: xbiz_text_294,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityUniqueKey/NopMetaEntityUniqueKey.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityUniqueKey/NopMetaEntityUniqueKey.xbiz",
      sha256: "5099610946e76b14b2f1bb3c9ebf04ef33435719b3b5185e62fb4a54898fdab4",
      text: xbiz_text_295,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaEntityUniqueKey/_NopMetaEntityUniqueKey.xbiz",
      rel_path: "nop/metadata/model/NopMetaEntityUniqueKey/_NopMetaEntityUniqueKey.xbiz",
      sha256: "36fe80bf51837cd3559085d13331f8ce0bda42b35d6be3e4d24ad7a419218d46",
      text: xbiz_text_296,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaGlossary/NopMetaGlossary.xbiz",
      rel_path: "nop/metadata/model/NopMetaGlossary/NopMetaGlossary.xbiz",
      sha256: "4f48c146186f1ff85bba98114857f0b04ae24c1151c4044cc4dc38163a8f5fd2",
      text: xbiz_text_297,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaGlossary/_NopMetaGlossary.xbiz",
      rel_path: "nop/metadata/model/NopMetaGlossary/_NopMetaGlossary.xbiz",
      sha256: "9ca5731fc0da06f2539802576a71e60f2bc8f9276b0be7ff857d942772dbee69",
      text: xbiz_text_298,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaGlossaryTerm/NopMetaGlossaryTerm.xbiz",
      rel_path: "nop/metadata/model/NopMetaGlossaryTerm/NopMetaGlossaryTerm.xbiz",
      sha256: "283f8c5dbe0fe6482b9bcbc631ddfd6b04533c8b2fcc205d031e0b177287596d",
      text: xbiz_text_299,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaGlossaryTerm/_NopMetaGlossaryTerm.xbiz",
      rel_path: "nop/metadata/model/NopMetaGlossaryTerm/_NopMetaGlossaryTerm.xbiz",
      sha256: "4d1aeb9e9289ab9b86d7f17e07344262914751a1eaa5d781cfc46f255a5ffcf3",
      text: xbiz_text_300,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaLineageEdge/NopMetaLineageEdge.xbiz",
      rel_path: "nop/metadata/model/NopMetaLineageEdge/NopMetaLineageEdge.xbiz",
      sha256: "902abd4de662ae7e580b76470cade880f55296d9c36e5b996e8470770cc322cf",
      text: xbiz_text_301,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaLineageEdge/_NopMetaLineageEdge.xbiz",
      rel_path: "nop/metadata/model/NopMetaLineageEdge/_NopMetaLineageEdge.xbiz",
      sha256: "a40d0ed0b3c526cb0b6bdb8ab07fa321029c4f309deb090f37d0c9ed4a6ac654",
      text: xbiz_text_302,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaManifest/NopMetaManifest.xbiz",
      rel_path: "nop/metadata/model/NopMetaManifest/NopMetaManifest.xbiz",
      sha256: "3c255c138d566b2cc1609cb8c002c7bdf4c4e72db46badcb4b5d138bd331e1ce",
      text: xbiz_text_303,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaManifest/_NopMetaManifest.xbiz",
      rel_path: "nop/metadata/model/NopMetaManifest/_NopMetaManifest.xbiz",
      sha256: "879960b3d237b1cca475551009286d42201a994e026720bbac39fffb0c9ab354",
      text: xbiz_text_304,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaMethodArg/NopMetaMethodArg.xbiz",
      rel_path: "nop/metadata/model/NopMetaMethodArg/NopMetaMethodArg.xbiz",
      sha256: "518dddac10b0a5af4f9f60fceb6b109dcf755de39542bff13cd91b5d5173ac3b",
      text: xbiz_text_305,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaMethodArg/_NopMetaMethodArg.xbiz",
      rel_path: "nop/metadata/model/NopMetaMethodArg/_NopMetaMethodArg.xbiz",
      sha256: "d85fa04fa2ecbe10c6ddb3ad6c751a57fe8d78952e3588f2aeeffab93177c4e4",
      text: xbiz_text_306,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaModelChangedEvent/NopMetaModelChangedEvent.xbiz",
      rel_path: "nop/metadata/model/NopMetaModelChangedEvent/NopMetaModelChangedEvent.xbiz",
      sha256: "a28a12210b08a0e399de31b9207838190b846d6326c82e7c360f3102abda3843",
      text: xbiz_text_307,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaModelChangedEvent/_NopMetaModelChangedEvent.xbiz",
      rel_path: "nop/metadata/model/NopMetaModelChangedEvent/_NopMetaModelChangedEvent.xbiz",
      sha256: "e0dd741811e94bc81f3c85d4653cbc29dc7ebeb28e87f7bff0345edece159274",
      text: xbiz_text_308,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaModule/NopMetaModule.xbiz",
      rel_path: "nop/metadata/model/NopMetaModule/NopMetaModule.xbiz",
      sha256: "b894a41949c5bf6e5b9fe5a884b64cf17984c69e63e75704ec43847db1a9866e",
      text: xbiz_text_309,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaModule/_NopMetaModule.xbiz",
      rel_path: "nop/metadata/model/NopMetaModule/_NopMetaModule.xbiz",
      sha256: "0d5327fea544dbc46d99a72042ac8acbbde06bba71995a7ed8c0621f424938b8",
      text: xbiz_text_310,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaOrmModel/NopMetaOrmModel.xbiz",
      rel_path: "nop/metadata/model/NopMetaOrmModel/NopMetaOrmModel.xbiz",
      sha256: "f2074f4ecb68f44f94d70b88635f1853630e2f318aa3927fd12eb33bcc15c4b9",
      text: xbiz_text_311,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaOrmModel/_NopMetaOrmModel.xbiz",
      rel_path: "nop/metadata/model/NopMetaOrmModel/_NopMetaOrmModel.xbiz",
      sha256: "a13f938e23c39c7cd631db922c242b8d378da0b084d5da4199f46845e24fb214",
      text: xbiz_text_312,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaPipeline/NopMetaPipeline.xbiz",
      rel_path: "nop/metadata/model/NopMetaPipeline/NopMetaPipeline.xbiz",
      sha256: "515a7676b7a0b4c41086267e4b9cb571a4afee254c19434188246835deb7564e",
      text: xbiz_text_313,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaPipeline/_NopMetaPipeline.xbiz",
      rel_path: "nop/metadata/model/NopMetaPipeline/_NopMetaPipeline.xbiz",
      sha256: "bb3e20d2de51027b1c3a7073cc252dce02fdc03f57a3de2ff7fba5977438846a",
      text: xbiz_text_314,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaProfilingResult/NopMetaProfilingResult.xbiz",
      rel_path: "nop/metadata/model/NopMetaProfilingResult/NopMetaProfilingResult.xbiz",
      sha256: "9009103b722962c97378f53ede59302e4fa6b5f518796feceb8c2109b3d6ce4f",
      text: xbiz_text_315,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaProfilingResult/_NopMetaProfilingResult.xbiz",
      rel_path: "nop/metadata/model/NopMetaProfilingResult/_NopMetaProfilingResult.xbiz",
      sha256: "a9cb2f2235d9d81182e4fc54876b82efbb7b7e50d91601bfefa65565aae072e8",
      text: xbiz_text_316,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaProfilingRule/NopMetaProfilingRule.xbiz",
      rel_path: "nop/metadata/model/NopMetaProfilingRule/NopMetaProfilingRule.xbiz",
      sha256: "2a700fae319c1abc699ff31e10c825790719bdba4045f045130ae95b142b444d",
      text: xbiz_text_317,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaProfilingRule/_NopMetaProfilingRule.xbiz",
      rel_path: "nop/metadata/model/NopMetaProfilingRule/_NopMetaProfilingRule.xbiz",
      sha256: "40c82127a93eb6a4f3afb9e82379a326128cdfc24dcf214bcb6ddcddbf25738a",
      text: xbiz_text_318,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaQualityCheckpoint/NopMetaQualityCheckpoint.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityCheckpoint/NopMetaQualityCheckpoint.xbiz",
      sha256: "5adfb1b151e82539bc9b74c5c8beb15937a2bfc20cf694b997871329576bedbe",
      text: xbiz_text_319,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaQualityCheckpoint/_NopMetaQualityCheckpoint.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityCheckpoint/_NopMetaQualityCheckpoint.xbiz",
      sha256: "914ed0a1fdac0980315b8eb2d7d484ed4a4853c26488971ed91a8a0c3d2e23d6",
      text: xbiz_text_320,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaQualityResult/NopMetaQualityResult.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityResult/NopMetaQualityResult.xbiz",
      sha256: "aea70c6e4ec31572a2df3bc945f04c4ae5e53cd6280e9a7fc62d2929eff60090",
      text: xbiz_text_321,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaQualityResult/_NopMetaQualityResult.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityResult/_NopMetaQualityResult.xbiz",
      sha256: "56263549a35686e6d69aa7539dc76e25089dfd3d4613e6c0e940572ea88ef94e",
      text: xbiz_text_322,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaQualityRule/NopMetaQualityRule.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityRule/NopMetaQualityRule.xbiz",
      sha256: "1aacde408693a271c845c6f8ac8c3667b0afe3b32af6445f799eb232ebfd305c",
      text: xbiz_text_323,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaQualityRule/_NopMetaQualityRule.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityRule/_NopMetaQualityRule.xbiz",
      sha256: "d9c1dd93fc6ff1b0352be76ef72cf5261b44fff47a7dfe40a230b57d66b72e67",
      text: xbiz_text_324,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaQualityScore/NopMetaQualityScore.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityScore/NopMetaQualityScore.xbiz",
      sha256: "1319e6f70bc85317f15f9c8f2e8364ed8440ae6d00870a0ca992d1c858a6baec",
      text: xbiz_text_325,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaQualityScore/_NopMetaQualityScore.xbiz",
      rel_path: "nop/metadata/model/NopMetaQualityScore/_NopMetaQualityScore.xbiz",
      sha256: "f59d2ceeb7ea69f5bbd9a7733e48e391622a3325ec8469b919cacd716c1d30ba",
      text: xbiz_text_326,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaReconciliationConfig/NopMetaReconciliationConfig.xbiz",
      rel_path: "nop/metadata/model/NopMetaReconciliationConfig/NopMetaReconciliationConfig.xbiz",
      sha256: "b899c16bdc747ffba42197a6eb97a38abb6fa386fe96c6077670f9bdcb6f223f",
      text: xbiz_text_327,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaReconciliationConfig/_NopMetaReconciliationConfig.xbiz",
      rel_path: "nop/metadata/model/NopMetaReconciliationConfig/_NopMetaReconciliationConfig.xbiz",
      sha256: "489ca2010e859072901cba3e87cdce9c29e45e61bfbb777aa44563645556edf4",
      text: xbiz_text_328,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaReconciliationEntity/NopMetaReconciliationEntity.xbiz",
      rel_path: "nop/metadata/model/NopMetaReconciliationEntity/NopMetaReconciliationEntity.xbiz",
      sha256: "7a01d499408dd1747763075673097f256b826e39eb2117dde0c182678f485c98",
      text: xbiz_text_329,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaReconciliationEntity/_NopMetaReconciliationEntity.xbiz",
      rel_path: "nop/metadata/model/NopMetaReconciliationEntity/_NopMetaReconciliationEntity.xbiz",
      sha256: "4adb428caaa26c9e17a9d81bf3743cd6121762528cd504d96dd25c11da920beb",
      text: xbiz_text_330,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaReconciliationResult/NopMetaReconciliationResult.xbiz",
      rel_path: "nop/metadata/model/NopMetaReconciliationResult/NopMetaReconciliationResult.xbiz",
      sha256: "af3d3624fdc6c9deff870f84b044fc03c77a45b9a02194f8fe40184fcae71f51",
      text: xbiz_text_331,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaReconciliationResult/_NopMetaReconciliationResult.xbiz",
      rel_path: "nop/metadata/model/NopMetaReconciliationResult/_NopMetaReconciliationResult.xbiz",
      sha256: "3fe29073b1c41119179068a203d0a027a52136c30501b28a6f1814229d41dc79",
      text: xbiz_text_332,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaSemanticType/NopMetaSemanticType.xbiz",
      rel_path: "nop/metadata/model/NopMetaSemanticType/NopMetaSemanticType.xbiz",
      sha256: "38bee6c5f3113474cb5b226dd79adda54fd56dfd49da7b52dee551ad7abf1cb3",
      text: xbiz_text_333,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaSemanticType/_NopMetaSemanticType.xbiz",
      rel_path: "nop/metadata/model/NopMetaSemanticType/_NopMetaSemanticType.xbiz",
      sha256: "2854a8d2f6accc678e10dcc340342fc3aecf187340a16beb384cc324ea239822",
      text: xbiz_text_334,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaTag/NopMetaTag.xbiz",
      rel_path: "nop/metadata/model/NopMetaTag/NopMetaTag.xbiz",
      sha256: "677b014a9c2996461d72dea9be4b0dac9e7b397e55fc4ab4612596c530e79554",
      text: xbiz_text_335,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaTag/_NopMetaTag.xbiz",
      rel_path: "nop/metadata/model/NopMetaTag/_NopMetaTag.xbiz",
      sha256: "642b02c00857e257b96a13aca22621a56859f66087f9c0a8e76f684b5e2dede9",
      text: xbiz_text_336,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaTagLabel/NopMetaTagLabel.xbiz",
      rel_path: "nop/metadata/model/NopMetaTagLabel/NopMetaTagLabel.xbiz",
      sha256: "98626607e87750796eff8c23b822f95014a21d1c825b1527616645d3ca552362",
      text: xbiz_text_337,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/classes/_vfs/nop/metadata/model/NopMetaTagLabel/_NopMetaTagLabel.xbiz",
      rel_path: "nop/metadata/model/NopMetaTagLabel/_NopMetaTagLabel.xbiz",
      sha256: "955e45b3777bb939fa5969be6c1d8f386dc5ae0c3f6bc8e20896dce742dc6c75",
      text: xbiz_text_338,
    },
    {
      path: "nop-metadata/nop-metadata-service/target/test-classes/_vfs/_delta/default/nop/metadata/model/NopMetaQualityScore/NopMetaQualityScore.xbiz",
      rel_path: "_delta/default/nop/metadata/model/NopMetaQualityScore/NopMetaQualityScore.xbiz",
      sha256: "e6cda676057cd0407af78b9e890c7199315babcccdb2aaac0647bfad1c3a6404",
      text: xbiz_text_339,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportDataset/NopReportDataset.xbiz",
      rel_path: "nop/report/model/NopReportDataset/NopReportDataset.xbiz",
      sha256: "d2ac94d8264a24d1fe0cae171b93b9fa62ff660eb0fd1d1a38a1a0ecc889d850",
      text: xbiz_text_340,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportDataset/_NopReportDataset.xbiz",
      rel_path: "nop/report/model/NopReportDataset/_NopReportDataset.xbiz",
      sha256: "743e98891ac5898304f43add61399c0c4ae3fb530a9cab57612cf1494771f020",
      text: xbiz_text_341,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportDatasetAuth/NopReportDatasetAuth.xbiz",
      rel_path: "nop/report/model/NopReportDatasetAuth/NopReportDatasetAuth.xbiz",
      sha256: "7805fffc0ab73c50ca595585e296f50e91a235c142a137cccf1d66d46a24c85a",
      text: xbiz_text_342,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportDatasetAuth/_NopReportDatasetAuth.xbiz",
      rel_path: "nop/report/model/NopReportDatasetAuth/_NopReportDatasetAuth.xbiz",
      sha256: "7ed1c44ae80a824575b953bdda0c2b525c4a7b0e24255f80233db9900e5394a7",
      text: xbiz_text_343,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportDatasetRef/NopReportDatasetRef.xbiz",
      rel_path: "nop/report/model/NopReportDatasetRef/NopReportDatasetRef.xbiz",
      sha256: "e01232842668220591726b4f0be8fabfabfc2e6c3fb1ff86e56f7f3c36debb81",
      text: xbiz_text_344,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportDatasetRef/_NopReportDatasetRef.xbiz",
      rel_path: "nop/report/model/NopReportDatasetRef/_NopReportDatasetRef.xbiz",
      sha256: "803572e2a2b1986f27bc072be7b94dfe6dae7d9d5f30f4d3f2a452f284ea4607",
      text: xbiz_text_345,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportDatasource/NopReportDatasource.xbiz",
      rel_path: "nop/report/model/NopReportDatasource/NopReportDatasource.xbiz",
      sha256: "d6a5d228c623fd67f0fc640a0ad6a13a928a309dcd2f535c4367a7dc7ac56436",
      text: xbiz_text_346,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportDatasource/_NopReportDatasource.xbiz",
      rel_path: "nop/report/model/NopReportDatasource/_NopReportDatasource.xbiz",
      sha256: "8fe3dabae127570c5c36ec77873af5219339c98391f963efb01b541420fdf8a5",
      text: xbiz_text_347,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportDatasourceAuth/NopReportDatasourceAuth.xbiz",
      rel_path: "nop/report/model/NopReportDatasourceAuth/NopReportDatasourceAuth.xbiz",
      sha256: "ab9fe3205e20deaac7e5ccb9ba38d07985f384591d1b57bc56eab8f54b17eac7",
      text: xbiz_text_348,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportDatasourceAuth/_NopReportDatasourceAuth.xbiz",
      rel_path: "nop/report/model/NopReportDatasourceAuth/_NopReportDatasourceAuth.xbiz",
      sha256: "e0b361ab050188784445df6d84dbedb9b02f8cb7494458f2e1410201bf0cd7b1",
      text: xbiz_text_349,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportDefinition/NopReportDefinition.xbiz",
      rel_path: "nop/report/model/NopReportDefinition/NopReportDefinition.xbiz",
      sha256: "fe238873f2bd1169ab196c2c07f997ce01f18ee0cf0a0eddc2e593191b284f9b",
      text: xbiz_text_350,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportDefinition/_NopReportDefinition.xbiz",
      rel_path: "nop/report/model/NopReportDefinition/_NopReportDefinition.xbiz",
      sha256: "9c48dcf116a64734e917baeedd42c3b7370031b7767938f7f03093fed74d16c0",
      text: xbiz_text_351,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportDefinitionAuth/NopReportDefinitionAuth.xbiz",
      rel_path: "nop/report/model/NopReportDefinitionAuth/NopReportDefinitionAuth.xbiz",
      sha256: "8c7abd0de8830659b622e2155c01314a2df0c8b6bd404b049a49251f32d633e5",
      text: xbiz_text_352,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportDefinitionAuth/_NopReportDefinitionAuth.xbiz",
      rel_path: "nop/report/model/NopReportDefinitionAuth/_NopReportDefinitionAuth.xbiz",
      sha256: "25a6ce91c180cf347b82cd4f927b0668ea30694588453585075fb7d6c604722e",
      text: xbiz_text_353,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportResultFile/NopReportResultFile.xbiz",
      rel_path: "nop/report/model/NopReportResultFile/NopReportResultFile.xbiz",
      sha256: "0d859f3404bb4ef292fadc3f55cb87c917584a06d3865282cfab2be02c31fa1c",
      text: xbiz_text_354,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportResultFile/_NopReportResultFile.xbiz",
      rel_path: "nop/report/model/NopReportResultFile/_NopReportResultFile.xbiz",
      sha256: "9f2a7333630f1072bb954aa6942893b1edbf1ce1bdf1cee866bd3c5e6c1c3505",
      text: xbiz_text_355,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportSubDataset/NopReportSubDataset.xbiz",
      rel_path: "nop/report/model/NopReportSubDataset/NopReportSubDataset.xbiz",
      sha256: "e3fc8df60897c15d40ce19fcab858ea5625eecb9250bafa29258fda93d18e1bf",
      text: xbiz_text_356,
    },
    {
      path: "nop-report/nop-report-service/src/main/resources/_vfs/nop/report/model/NopReportSubDataset/_NopReportSubDataset.xbiz",
      rel_path: "nop/report/model/NopReportSubDataset/_NopReportSubDataset.xbiz",
      sha256: "c8b7c283a6c66f58dcb0460552b0f38556e4bcaf9a5736d203c70f0b84f16545",
      text: xbiz_text_357,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportDataset/NopReportDataset.xbiz",
      rel_path: "nop/report/model/NopReportDataset/NopReportDataset.xbiz",
      sha256: "d2ac94d8264a24d1fe0cae171b93b9fa62ff660eb0fd1d1a38a1a0ecc889d850",
      text: xbiz_text_340,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportDataset/_NopReportDataset.xbiz",
      rel_path: "nop/report/model/NopReportDataset/_NopReportDataset.xbiz",
      sha256: "743e98891ac5898304f43add61399c0c4ae3fb530a9cab57612cf1494771f020",
      text: xbiz_text_341,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportDatasetAuth/NopReportDatasetAuth.xbiz",
      rel_path: "nop/report/model/NopReportDatasetAuth/NopReportDatasetAuth.xbiz",
      sha256: "7805fffc0ab73c50ca595585e296f50e91a235c142a137cccf1d66d46a24c85a",
      text: xbiz_text_342,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportDatasetAuth/_NopReportDatasetAuth.xbiz",
      rel_path: "nop/report/model/NopReportDatasetAuth/_NopReportDatasetAuth.xbiz",
      sha256: "7ed1c44ae80a824575b953bdda0c2b525c4a7b0e24255f80233db9900e5394a7",
      text: xbiz_text_343,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportDatasetRef/NopReportDatasetRef.xbiz",
      rel_path: "nop/report/model/NopReportDatasetRef/NopReportDatasetRef.xbiz",
      sha256: "e01232842668220591726b4f0be8fabfabfc2e6c3fb1ff86e56f7f3c36debb81",
      text: xbiz_text_344,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportDatasetRef/_NopReportDatasetRef.xbiz",
      rel_path: "nop/report/model/NopReportDatasetRef/_NopReportDatasetRef.xbiz",
      sha256: "803572e2a2b1986f27bc072be7b94dfe6dae7d9d5f30f4d3f2a452f284ea4607",
      text: xbiz_text_345,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportDatasource/NopReportDatasource.xbiz",
      rel_path: "nop/report/model/NopReportDatasource/NopReportDatasource.xbiz",
      sha256: "d6a5d228c623fd67f0fc640a0ad6a13a928a309dcd2f535c4367a7dc7ac56436",
      text: xbiz_text_346,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportDatasource/_NopReportDatasource.xbiz",
      rel_path: "nop/report/model/NopReportDatasource/_NopReportDatasource.xbiz",
      sha256: "8fe3dabae127570c5c36ec77873af5219339c98391f963efb01b541420fdf8a5",
      text: xbiz_text_347,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportDatasourceAuth/NopReportDatasourceAuth.xbiz",
      rel_path: "nop/report/model/NopReportDatasourceAuth/NopReportDatasourceAuth.xbiz",
      sha256: "ab9fe3205e20deaac7e5ccb9ba38d07985f384591d1b57bc56eab8f54b17eac7",
      text: xbiz_text_348,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportDatasourceAuth/_NopReportDatasourceAuth.xbiz",
      rel_path: "nop/report/model/NopReportDatasourceAuth/_NopReportDatasourceAuth.xbiz",
      sha256: "e0b361ab050188784445df6d84dbedb9b02f8cb7494458f2e1410201bf0cd7b1",
      text: xbiz_text_349,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportDefinition/NopReportDefinition.xbiz",
      rel_path: "nop/report/model/NopReportDefinition/NopReportDefinition.xbiz",
      sha256: "fe238873f2bd1169ab196c2c07f997ce01f18ee0cf0a0eddc2e593191b284f9b",
      text: xbiz_text_350,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportDefinition/_NopReportDefinition.xbiz",
      rel_path: "nop/report/model/NopReportDefinition/_NopReportDefinition.xbiz",
      sha256: "9c48dcf116a64734e917baeedd42c3b7370031b7767938f7f03093fed74d16c0",
      text: xbiz_text_351,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportDefinitionAuth/NopReportDefinitionAuth.xbiz",
      rel_path: "nop/report/model/NopReportDefinitionAuth/NopReportDefinitionAuth.xbiz",
      sha256: "8c7abd0de8830659b622e2155c01314a2df0c8b6bd404b049a49251f32d633e5",
      text: xbiz_text_352,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportDefinitionAuth/_NopReportDefinitionAuth.xbiz",
      rel_path: "nop/report/model/NopReportDefinitionAuth/_NopReportDefinitionAuth.xbiz",
      sha256: "25a6ce91c180cf347b82cd4f927b0668ea30694588453585075fb7d6c604722e",
      text: xbiz_text_353,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportResultFile/NopReportResultFile.xbiz",
      rel_path: "nop/report/model/NopReportResultFile/NopReportResultFile.xbiz",
      sha256: "0d859f3404bb4ef292fadc3f55cb87c917584a06d3865282cfab2be02c31fa1c",
      text: xbiz_text_354,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportResultFile/_NopReportResultFile.xbiz",
      rel_path: "nop/report/model/NopReportResultFile/_NopReportResultFile.xbiz",
      sha256: "9f2a7333630f1072bb954aa6942893b1edbf1ce1bdf1cee866bd3c5e6c1c3505",
      text: xbiz_text_355,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportSubDataset/NopReportSubDataset.xbiz",
      rel_path: "nop/report/model/NopReportSubDataset/NopReportSubDataset.xbiz",
      sha256: "e3fc8df60897c15d40ce19fcab858ea5625eecb9250bafa29258fda93d18e1bf",
      text: xbiz_text_356,
    },
    {
      path: "nop-report/nop-report-service/target/classes/_vfs/nop/report/model/NopReportSubDataset/_NopReportSubDataset.xbiz",
      rel_path: "nop/report/model/NopReportSubDataset/_NopReportSubDataset.xbiz",
      sha256: "c8b7c283a6c66f58dcb0460552b0f38556e4bcaf9a5736d203c70f0b84f16545",
      text: xbiz_text_357,
    },
    {
      path: "nop-retry/nop-retry-service/src/main/resources/_vfs/nop/retry/model/NopRetryAttempt/NopRetryAttempt.xbiz",
      rel_path: "nop/retry/model/NopRetryAttempt/NopRetryAttempt.xbiz",
      sha256: "a351da3b93ab25e449216629894d7f4b7a06f9c25f5bffbbb0e136c42e20c82c",
      text: xbiz_text_358,
    },
    {
      path: "nop-retry/nop-retry-service/src/main/resources/_vfs/nop/retry/model/NopRetryAttempt/_NopRetryAttempt.xbiz",
      rel_path: "nop/retry/model/NopRetryAttempt/_NopRetryAttempt.xbiz",
      sha256: "0913c9886c7760fc06f20bfa5c49ba01b4bdf5f7676bd9059c095a9b457df586",
      text: xbiz_text_359,
    },
    {
      path: "nop-retry/nop-retry-service/src/main/resources/_vfs/nop/retry/model/NopRetryDeadLetter/NopRetryDeadLetter.xbiz",
      rel_path: "nop/retry/model/NopRetryDeadLetter/NopRetryDeadLetter.xbiz",
      sha256: "914d571ee0573910518936dff4e973434b170d3dbcd2bb2d2514f78b6c8a0f14",
      text: xbiz_text_360,
    },
    {
      path: "nop-retry/nop-retry-service/src/main/resources/_vfs/nop/retry/model/NopRetryDeadLetter/_NopRetryDeadLetter.xbiz",
      rel_path: "nop/retry/model/NopRetryDeadLetter/_NopRetryDeadLetter.xbiz",
      sha256: "3f8985cf9eeab7ec04dc76bbcbb3ef8c672317118af552733a9ff4ffbcf19527",
      text: xbiz_text_361,
    },
    {
      path: "nop-retry/nop-retry-service/src/main/resources/_vfs/nop/retry/model/NopRetryPolicy/NopRetryPolicy.xbiz",
      rel_path: "nop/retry/model/NopRetryPolicy/NopRetryPolicy.xbiz",
      sha256: "d16b4fd1784ba821fb228bbbbc3afb38099acf72bc8b9772b44d4414cc6e54fa",
      text: xbiz_text_362,
    },
    {
      path: "nop-retry/nop-retry-service/src/main/resources/_vfs/nop/retry/model/NopRetryPolicy/_NopRetryPolicy.xbiz",
      rel_path: "nop/retry/model/NopRetryPolicy/_NopRetryPolicy.xbiz",
      sha256: "ed49f15663e50be34fab5558794171ba007f5713585368185b8fd5b59b955def",
      text: xbiz_text_363,
    },
    {
      path: "nop-retry/nop-retry-service/src/main/resources/_vfs/nop/retry/model/NopRetryRecord/NopRetryRecord.xbiz",
      rel_path: "nop/retry/model/NopRetryRecord/NopRetryRecord.xbiz",
      sha256: "5a9b81def5a01ee9766b66d7745076eedd1b759de25290f445b6e6cc1374ccbb",
      text: xbiz_text_364,
    },
    {
      path: "nop-retry/nop-retry-service/src/main/resources/_vfs/nop/retry/model/NopRetryRecord/_NopRetryRecord.xbiz",
      rel_path: "nop/retry/model/NopRetryRecord/_NopRetryRecord.xbiz",
      sha256: "f50cf523d9e80865b22134599aeb8f3f49da0f7b263158ccbf147391b3fcc2e5",
      text: xbiz_text_365,
    },
    {
      path: "nop-retry/nop-retry-service/target/classes/_vfs/nop/retry/model/NopRetryAttempt/NopRetryAttempt.xbiz",
      rel_path: "nop/retry/model/NopRetryAttempt/NopRetryAttempt.xbiz",
      sha256: "a351da3b93ab25e449216629894d7f4b7a06f9c25f5bffbbb0e136c42e20c82c",
      text: xbiz_text_358,
    },
    {
      path: "nop-retry/nop-retry-service/target/classes/_vfs/nop/retry/model/NopRetryAttempt/_NopRetryAttempt.xbiz",
      rel_path: "nop/retry/model/NopRetryAttempt/_NopRetryAttempt.xbiz",
      sha256: "0913c9886c7760fc06f20bfa5c49ba01b4bdf5f7676bd9059c095a9b457df586",
      text: xbiz_text_359,
    },
    {
      path: "nop-retry/nop-retry-service/target/classes/_vfs/nop/retry/model/NopRetryDeadLetter/NopRetryDeadLetter.xbiz",
      rel_path: "nop/retry/model/NopRetryDeadLetter/NopRetryDeadLetter.xbiz",
      sha256: "914d571ee0573910518936dff4e973434b170d3dbcd2bb2d2514f78b6c8a0f14",
      text: xbiz_text_360,
    },
    {
      path: "nop-retry/nop-retry-service/target/classes/_vfs/nop/retry/model/NopRetryDeadLetter/_NopRetryDeadLetter.xbiz",
      rel_path: "nop/retry/model/NopRetryDeadLetter/_NopRetryDeadLetter.xbiz",
      sha256: "3f8985cf9eeab7ec04dc76bbcbb3ef8c672317118af552733a9ff4ffbcf19527",
      text: xbiz_text_361,
    },
    {
      path: "nop-retry/nop-retry-service/target/classes/_vfs/nop/retry/model/NopRetryPolicy/NopRetryPolicy.xbiz",
      rel_path: "nop/retry/model/NopRetryPolicy/NopRetryPolicy.xbiz",
      sha256: "d16b4fd1784ba821fb228bbbbc3afb38099acf72bc8b9772b44d4414cc6e54fa",
      text: xbiz_text_362,
    },
    {
      path: "nop-retry/nop-retry-service/target/classes/_vfs/nop/retry/model/NopRetryPolicy/_NopRetryPolicy.xbiz",
      rel_path: "nop/retry/model/NopRetryPolicy/_NopRetryPolicy.xbiz",
      sha256: "ed49f15663e50be34fab5558794171ba007f5713585368185b8fd5b59b955def",
      text: xbiz_text_363,
    },
    {
      path: "nop-retry/nop-retry-service/target/classes/_vfs/nop/retry/model/NopRetryRecord/NopRetryRecord.xbiz",
      rel_path: "nop/retry/model/NopRetryRecord/NopRetryRecord.xbiz",
      sha256: "5a9b81def5a01ee9766b66d7745076eedd1b759de25290f445b6e6cc1374ccbb",
      text: xbiz_text_364,
    },
    {
      path: "nop-retry/nop-retry-service/target/classes/_vfs/nop/retry/model/NopRetryRecord/_NopRetryRecord.xbiz",
      rel_path: "nop/retry/model/NopRetryRecord/_NopRetryRecord.xbiz",
      sha256: "f50cf523d9e80865b22134599aeb8f3f49da0f7b263158ccbf147391b3fcc2e5",
      text: xbiz_text_365,
    },
    {
      path: "nop-rule/nop-rule-service/src/main/resources/_vfs/nop/rule/model/NopRuleDefinition/NopRuleDefinition.xbiz",
      rel_path: "nop/rule/model/NopRuleDefinition/NopRuleDefinition.xbiz",
      sha256: "eb70b015e735caf59f4575b61d292ff4ce95a5ab91a7ecd5884306e7406f4b4c",
      text: xbiz_text_366,
    },
    {
      path: "nop-rule/nop-rule-service/src/main/resources/_vfs/nop/rule/model/NopRuleDefinition/_NopRuleDefinition.xbiz",
      rel_path: "nop/rule/model/NopRuleDefinition/_NopRuleDefinition.xbiz",
      sha256: "99acf43f8160c5c12e05774b0ac2bbfafd7ab42afe64465de69a6a7caf688928",
      text: xbiz_text_367,
    },
    {
      path: "nop-rule/nop-rule-service/src/main/resources/_vfs/nop/rule/model/NopRuleLog/NopRuleLog.xbiz",
      rel_path: "nop/rule/model/NopRuleLog/NopRuleLog.xbiz",
      sha256: "add5726adfe31015e5fcce0e6a4b8d236508bb35ee158051dcbf5e84b54abfad",
      text: xbiz_text_368,
    },
    {
      path: "nop-rule/nop-rule-service/src/main/resources/_vfs/nop/rule/model/NopRuleLog/_NopRuleLog.xbiz",
      rel_path: "nop/rule/model/NopRuleLog/_NopRuleLog.xbiz",
      sha256: "c36b228b2b8d0dcb868cfef1ac8c416963c4fcbec854ad57fd771606edc5ec58",
      text: xbiz_text_369,
    },
    {
      path: "nop-rule/nop-rule-service/src/main/resources/_vfs/nop/rule/model/NopRuleNode/NopRuleNode.xbiz",
      rel_path: "nop/rule/model/NopRuleNode/NopRuleNode.xbiz",
      sha256: "df8c4ca99a146bc940ab44025efef1644dab2ce308d2d5c79fd9cf773feb7e24",
      text: xbiz_text_370,
    },
    {
      path: "nop-rule/nop-rule-service/src/main/resources/_vfs/nop/rule/model/NopRuleNode/_NopRuleNode.xbiz",
      rel_path: "nop/rule/model/NopRuleNode/_NopRuleNode.xbiz",
      sha256: "a774d6cd2f9e4ab074991221b883f410fb1f1412fa0f0456c83a5719237e64d1",
      text: xbiz_text_371,
    },
    {
      path: "nop-rule/nop-rule-service/src/main/resources/_vfs/nop/rule/model/NopRuleRole/NopRuleRole.xbiz",
      rel_path: "nop/rule/model/NopRuleRole/NopRuleRole.xbiz",
      sha256: "8697ceb0a384b48c48aa97fb02e3fd74604b7d80466524561178f3e4dc498ffe",
      text: xbiz_text_372,
    },
    {
      path: "nop-rule/nop-rule-service/src/main/resources/_vfs/nop/rule/model/NopRuleRole/_NopRuleRole.xbiz",
      rel_path: "nop/rule/model/NopRuleRole/_NopRuleRole.xbiz",
      sha256: "248306c27dc073e2ca588075529d88e78b0252fa8b42c9fc168b77930682d9d9",
      text: xbiz_text_373,
    },
    {
      path: "nop-rule/nop-rule-service/target/classes/_vfs/nop/rule/model/NopRuleDefinition/NopRuleDefinition.xbiz",
      rel_path: "nop/rule/model/NopRuleDefinition/NopRuleDefinition.xbiz",
      sha256: "eb70b015e735caf59f4575b61d292ff4ce95a5ab91a7ecd5884306e7406f4b4c",
      text: xbiz_text_366,
    },
    {
      path: "nop-rule/nop-rule-service/target/classes/_vfs/nop/rule/model/NopRuleDefinition/_NopRuleDefinition.xbiz",
      rel_path: "nop/rule/model/NopRuleDefinition/_NopRuleDefinition.xbiz",
      sha256: "99acf43f8160c5c12e05774b0ac2bbfafd7ab42afe64465de69a6a7caf688928",
      text: xbiz_text_367,
    },
    {
      path: "nop-rule/nop-rule-service/target/classes/_vfs/nop/rule/model/NopRuleLog/NopRuleLog.xbiz",
      rel_path: "nop/rule/model/NopRuleLog/NopRuleLog.xbiz",
      sha256: "add5726adfe31015e5fcce0e6a4b8d236508bb35ee158051dcbf5e84b54abfad",
      text: xbiz_text_368,
    },
    {
      path: "nop-rule/nop-rule-service/target/classes/_vfs/nop/rule/model/NopRuleLog/_NopRuleLog.xbiz",
      rel_path: "nop/rule/model/NopRuleLog/_NopRuleLog.xbiz",
      sha256: "c36b228b2b8d0dcb868cfef1ac8c416963c4fcbec854ad57fd771606edc5ec58",
      text: xbiz_text_369,
    },
    {
      path: "nop-rule/nop-rule-service/target/classes/_vfs/nop/rule/model/NopRuleNode/NopRuleNode.xbiz",
      rel_path: "nop/rule/model/NopRuleNode/NopRuleNode.xbiz",
      sha256: "df8c4ca99a146bc940ab44025efef1644dab2ce308d2d5c79fd9cf773feb7e24",
      text: xbiz_text_370,
    },
    {
      path: "nop-rule/nop-rule-service/target/classes/_vfs/nop/rule/model/NopRuleNode/_NopRuleNode.xbiz",
      rel_path: "nop/rule/model/NopRuleNode/_NopRuleNode.xbiz",
      sha256: "a774d6cd2f9e4ab074991221b883f410fb1f1412fa0f0456c83a5719237e64d1",
      text: xbiz_text_371,
    },
    {
      path: "nop-rule/nop-rule-service/target/classes/_vfs/nop/rule/model/NopRuleRole/NopRuleRole.xbiz",
      rel_path: "nop/rule/model/NopRuleRole/NopRuleRole.xbiz",
      sha256: "8697ceb0a384b48c48aa97fb02e3fd74604b7d80466524561178f3e4dc498ffe",
      text: xbiz_text_372,
    },
    {
      path: "nop-rule/nop-rule-service/target/classes/_vfs/nop/rule/model/NopRuleRole/_NopRuleRole.xbiz",
      rel_path: "nop/rule/model/NopRuleRole/_NopRuleRole.xbiz",
      sha256: "248306c27dc073e2ca588075529d88e78b0252fa8b42c9fc168b77930682d9d9",
      text: xbiz_text_373,
    },
    {
      path: "nop-service-framework/nop-biz/src/main/resources/_vfs/nop/core/model/DictProvider/DictProvider.xbiz",
      rel_path: "nop/core/model/DictProvider/DictProvider.xbiz",
      sha256: "a8d21beb83c1fbcdeeef1a853b1cb3ed70dadb3f420caf827c30c6c1630815c1",
      text: xbiz_text_374,
    },
    {
      path: "nop-service-framework/nop-biz/src/test/resources/_vfs/nop/test/model/MyObject/MyObject.xbiz",
      rel_path: "nop/test/model/MyObject/MyObject.xbiz",
      sha256: "d581313096b3ab06a81d3fa801ae5c953849843e7055c27b120f784bffd56216",
      text: xbiz_text_375,
    },
    {
      path: "nop-service-framework/nop-biz/src/test/resources/_vfs/nop/test/model/TestIndex/TestIndex.xbiz",
      rel_path: "nop/test/model/TestIndex/TestIndex.xbiz",
      sha256: "7a5b460cb8388423e09994814cacc859a06e984cac5f1512adae2ef330364083",
      text: xbiz_text_376,
    },
    {
      path: "nop-service-framework/nop-biz/src/test/resources/_vfs/nop/test/model/TestLoaderAuth/TestLoaderAuth.xbiz",
      rel_path: "nop/test/model/TestLoaderAuth/TestLoaderAuth.xbiz",
      sha256: "d7c381f37a494a24400aaf3f527cd79f22b6eebc6b3115b3dd6c7e7f98e705c1",
      text: xbiz_text_377,
    },
    {
      path: "nop-service-framework/nop-biz/target/classes/_vfs/nop/core/model/DictProvider/DictProvider.xbiz",
      rel_path: "nop/core/model/DictProvider/DictProvider.xbiz",
      sha256: "a8d21beb83c1fbcdeeef1a853b1cb3ed70dadb3f420caf827c30c6c1630815c1",
      text: xbiz_text_374,
    },
    {
      path: "nop-service-framework/nop-biz/target/test-classes/_vfs/nop/test/model/MyObject/MyObject.xbiz",
      rel_path: "nop/test/model/MyObject/MyObject.xbiz",
      sha256: "d581313096b3ab06a81d3fa801ae5c953849843e7055c27b120f784bffd56216",
      text: xbiz_text_375,
    },
    {
      path: "nop-service-framework/nop-biz/target/test-classes/_vfs/nop/test/model/TestIndex/TestIndex.xbiz",
      rel_path: "nop/test/model/TestIndex/TestIndex.xbiz",
      sha256: "7a5b460cb8388423e09994814cacc859a06e984cac5f1512adae2ef330364083",
      text: xbiz_text_376,
    },
    {
      path: "nop-service-framework/nop-biz/target/test-classes/_vfs/nop/test/model/TestLoaderAuth/TestLoaderAuth.xbiz",
      rel_path: "nop/test/model/TestLoaderAuth/TestLoaderAuth.xbiz",
      sha256: "d7c381f37a494a24400aaf3f527cd79f22b6eebc6b3115b3dd6c7e7f98e705c1",
      text: xbiz_text_377,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysBroadcastEvent/NopSysBroadcastEvent.xbiz",
      rel_path: "nop/sys/model/NopSysBroadcastEvent/NopSysBroadcastEvent.xbiz",
      sha256: "611c606ef50b2638238f9a0e94eeb68bc3a4d694862f0d36b585903c893568ec",
      text: xbiz_text_378,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysBroadcastEvent/_NopSysBroadcastEvent.xbiz",
      rel_path: "nop/sys/model/NopSysBroadcastEvent/_NopSysBroadcastEvent.xbiz",
      sha256: "11fe71e35b44922b0ec6128b1b0661b921e74a41c514342763128256856be384",
      text: xbiz_text_379,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysChangeLog/NopSysChangeLog.xbiz",
      rel_path: "nop/sys/model/NopSysChangeLog/NopSysChangeLog.xbiz",
      sha256: "43e6c4938c956291141bbaed1341896119e0a230249921dcb132bfcdcf4f4d9f",
      text: xbiz_text_380,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysChangeLog/_NopSysChangeLog.xbiz",
      rel_path: "nop/sys/model/NopSysChangeLog/_NopSysChangeLog.xbiz",
      sha256: "99cea6bf3b88e5261cb9b0b136a6b7d59a2a09254f596d4ee80203376c333d7c",
      text: xbiz_text_381,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysCheckerRecord/NopSysCheckerRecord.xbiz",
      rel_path: "nop/sys/model/NopSysCheckerRecord/NopSysCheckerRecord.xbiz",
      sha256: "b8d2e3142ed1a79e550010be2247f32b47ecc46042fefbe3e2e64c16a5bb7e86",
      text: xbiz_text_382,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysCheckerRecord/_NopSysCheckerRecord.xbiz",
      rel_path: "nop/sys/model/NopSysCheckerRecord/_NopSysCheckerRecord.xbiz",
      sha256: "04dda66c5b316c28303bb9949fcb77278d653c3e6da21f04ecdcc5f6f4d10098",
      text: xbiz_text_383,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysClusterLeader/NopSysClusterLeader.xbiz",
      rel_path: "nop/sys/model/NopSysClusterLeader/NopSysClusterLeader.xbiz",
      sha256: "a4cda49107250c25156269e885e3b77762636ccff790d6de162e4234293d7205",
      text: xbiz_text_384,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysClusterLeader/_NopSysClusterLeader.xbiz",
      rel_path: "nop/sys/model/NopSysClusterLeader/_NopSysClusterLeader.xbiz",
      sha256: "6f3d8420b2ad64e99a91725a0a5181df44b71cab9b778ff873b75b043b45f94f",
      text: xbiz_text_385,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysCodeRule/NopSysCodeRule.xbiz",
      rel_path: "nop/sys/model/NopSysCodeRule/NopSysCodeRule.xbiz",
      sha256: "333bb17f1cdeca4a9e91ec7c9b03bbe5852a36f2930b402700a55a1385b1ec45",
      text: xbiz_text_386,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysCodeRule/_NopSysCodeRule.xbiz",
      rel_path: "nop/sys/model/NopSysCodeRule/_NopSysCodeRule.xbiz",
      sha256: "fe6cb20016ffc0147ac1873fb87e394a78ef74a6514c90e6be7fdcf013deff5e",
      text: xbiz_text_387,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysCompactExtField/NopSysCompactExtField.xbiz",
      rel_path: "nop/sys/model/NopSysCompactExtField/NopSysCompactExtField.xbiz",
      sha256: "14d43d381ef12dc87760bad1250f6463a474fbac8c0533a0d81c33d7312b58a6",
      text: xbiz_text_388,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysCompactExtField/_NopSysCompactExtField.xbiz",
      rel_path: "nop/sys/model/NopSysCompactExtField/_NopSysCompactExtField.xbiz",
      sha256: "daa8302686a6ba5e968a113ddbd3bed47190dfcc4394f9dd9d25e14cc923242d",
      text: xbiz_text_389,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysDict/NopSysDict.xbiz",
      rel_path: "nop/sys/model/NopSysDict/NopSysDict.xbiz",
      sha256: "d0adcedd8bf2558f286a4f8c5b1dce7b90b6dbbe16fcf44061da580f2ec16e24",
      text: xbiz_text_390,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysDict/_NopSysDict.xbiz",
      rel_path: "nop/sys/model/NopSysDict/_NopSysDict.xbiz",
      sha256: "e20a6cacc36c091c4073e34959314bfed2b4164764577fdfd033fde87c00b99d",
      text: xbiz_text_391,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysDictOption/NopSysDictOption.xbiz",
      rel_path: "nop/sys/model/NopSysDictOption/NopSysDictOption.xbiz",
      sha256: "3445d8d8f2a5e6551ff1c1652efe3ab89ff91a29e92ab4a9b46bb6571f9c81f5",
      text: xbiz_text_392,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysDictOption/_NopSysDictOption.xbiz",
      rel_path: "nop/sys/model/NopSysDictOption/_NopSysDictOption.xbiz",
      sha256: "955c4663f9743e6caf2b7570d788d48c31886fb29858ec5dde245d0dc03b4ed6",
      text: xbiz_text_393,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysEvent/NopSysEvent.xbiz",
      rel_path: "nop/sys/model/NopSysEvent/NopSysEvent.xbiz",
      sha256: "e66f0ff9da1d41b43c3d01933099dd93800ed4935a3ed462a4186b9f68935d4c",
      text: xbiz_text_394,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysEvent/_NopSysEvent.xbiz",
      rel_path: "nop/sys/model/NopSysEvent/_NopSysEvent.xbiz",
      sha256: "9a86a4dd46cdc0144d128d61715378ca0c75083d081b2d71e5bb644aea579790",
      text: xbiz_text_395,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysExtField/NopSysExtField.xbiz",
      rel_path: "nop/sys/model/NopSysExtField/NopSysExtField.xbiz",
      sha256: "ba1e54ef2fc5394c3590146e2539180d84fae0ae1de3476e78e27093bc6542e8",
      text: xbiz_text_396,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysExtField/_NopSysExtField.xbiz",
      rel_path: "nop/sys/model/NopSysExtField/_NopSysExtField.xbiz",
      sha256: "d80447d78a0421cdbb700bd0d5406441439c8e5f1d908a6b47bb7898045f0f40",
      text: xbiz_text_397,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysI18n/NopSysI18n.xbiz",
      rel_path: "nop/sys/model/NopSysI18n/NopSysI18n.xbiz",
      sha256: "7f71cf109f0b895a839220aba454cd5e9ecc7333421887df2f091c0bd70cb492",
      text: xbiz_text_398,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysI18n/_NopSysI18n.xbiz",
      rel_path: "nop/sys/model/NopSysI18n/_NopSysI18n.xbiz",
      sha256: "1349fbce907d8d5040df1a4848db195e532a60203aa9ae63ea609f9518bcc893",
      text: xbiz_text_399,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysLock/NopSysLock.xbiz",
      rel_path: "nop/sys/model/NopSysLock/NopSysLock.xbiz",
      sha256: "90d4405aa4313aad1dc30f002b51c8ac2e1bf58627e3b86d41f581ab1f1953f3",
      text: xbiz_text_400,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysLock/_NopSysLock.xbiz",
      rel_path: "nop/sys/model/NopSysLock/_NopSysLock.xbiz",
      sha256: "1e9a12669dca28d44fc395c89ce408c112929b167c75210356fb0b2bdcc8d639",
      text: xbiz_text_401,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysNoticeTemplate/NopSysNoticeTemplate.xbiz",
      rel_path: "nop/sys/model/NopSysNoticeTemplate/NopSysNoticeTemplate.xbiz",
      sha256: "769d2424dc8e6d3326dcc61c2e2f8c8a5aec4ec76dffde651ff8565599910a6c",
      text: xbiz_text_402,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysNoticeTemplate/_NopSysNoticeTemplate.xbiz",
      rel_path: "nop/sys/model/NopSysNoticeTemplate/_NopSysNoticeTemplate.xbiz",
      sha256: "d21829ff760ba76474ad7fc69c574616467a6a14f54216a8c18dc531a7bfb182",
      text: xbiz_text_403,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysObjTag/NopSysObjTag.xbiz",
      rel_path: "nop/sys/model/NopSysObjTag/NopSysObjTag.xbiz",
      sha256: "40eb63561d7c343bce3a5df0c029662acf2ed276c124c1bdb872c08bc3648068",
      text: xbiz_text_404,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysObjTag/_NopSysObjTag.xbiz",
      rel_path: "nop/sys/model/NopSysObjTag/_NopSysObjTag.xbiz",
      sha256: "461d7907e67fc35d8042851f8881ce60168260b44ac7ba6d54ccf3e85dd4eb4d",
      text: xbiz_text_405,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysSequence/NopSysSequence.xbiz",
      rel_path: "nop/sys/model/NopSysSequence/NopSysSequence.xbiz",
      sha256: "fe5dcf5aac654f93fc73feb523cc23262e75b304423e1a79a19dad9b8dadfdf5",
      text: xbiz_text_406,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysSequence/_NopSysSequence.xbiz",
      rel_path: "nop/sys/model/NopSysSequence/_NopSysSequence.xbiz",
      sha256: "110e71d39ae58b54e92c7338de3696d62677836a583b9952e48353b8a840636f",
      text: xbiz_text_407,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysServiceInstance/NopSysServiceInstance.xbiz",
      rel_path: "nop/sys/model/NopSysServiceInstance/NopSysServiceInstance.xbiz",
      sha256: "014cd98867949c2f712dcb4adc3970dd7a91215bfa474b977d58ec3d8526fa7b",
      text: xbiz_text_408,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysServiceInstance/_NopSysServiceInstance.xbiz",
      rel_path: "nop/sys/model/NopSysServiceInstance/_NopSysServiceInstance.xbiz",
      sha256: "f9b1750f37af10acfb224efd37f44549a6337123eb2161a9dd46bb023c6c372e",
      text: xbiz_text_409,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysTag/NopSysTag.xbiz",
      rel_path: "nop/sys/model/NopSysTag/NopSysTag.xbiz",
      sha256: "f66eb4a73f8a17e62065108d8e0ce712717136840b7f79239b4ff861766ff601",
      text: xbiz_text_410,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysTag/_NopSysTag.xbiz",
      rel_path: "nop/sys/model/NopSysTag/_NopSysTag.xbiz",
      sha256: "6a4eda675adb7398ee6d3a88f43a975e81ce1fff7614db6212422ae0fed49f07",
      text: xbiz_text_411,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysUserVariable/NopSysUserVariable.xbiz",
      rel_path: "nop/sys/model/NopSysUserVariable/NopSysUserVariable.xbiz",
      sha256: "550085224c521c89a6f936ac41b223773a3b6e5d5ce40f2a7453cb253788cf44",
      text: xbiz_text_412,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysUserVariable/_NopSysUserVariable.xbiz",
      rel_path: "nop/sys/model/NopSysUserVariable/_NopSysUserVariable.xbiz",
      sha256: "c05362e58e9055c54e96b5d5fce8344e63c8adfe75f240f1449679d8e495650e",
      text: xbiz_text_413,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysVariable/NopSysVariable.xbiz",
      rel_path: "nop/sys/model/NopSysVariable/NopSysVariable.xbiz",
      sha256: "b53c4e8d05a9241829ba60dfa5ccfee532c29b1e6f5c944809afeeb7a1612d42",
      text: xbiz_text_414,
    },
    {
      path: "nop-sys/nop-sys-service/src/main/resources/_vfs/nop/sys/model/NopSysVariable/_NopSysVariable.xbiz",
      rel_path: "nop/sys/model/NopSysVariable/_NopSysVariable.xbiz",
      sha256: "9e55a490ec34eaa724dbcfe199d93c7e42a51b5aee8264d772023099a7da3e4f",
      text: xbiz_text_415,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysBroadcastEvent/NopSysBroadcastEvent.xbiz",
      rel_path: "nop/sys/model/NopSysBroadcastEvent/NopSysBroadcastEvent.xbiz",
      sha256: "611c606ef50b2638238f9a0e94eeb68bc3a4d694862f0d36b585903c893568ec",
      text: xbiz_text_378,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysBroadcastEvent/_NopSysBroadcastEvent.xbiz",
      rel_path: "nop/sys/model/NopSysBroadcastEvent/_NopSysBroadcastEvent.xbiz",
      sha256: "11fe71e35b44922b0ec6128b1b0661b921e74a41c514342763128256856be384",
      text: xbiz_text_379,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysChangeLog/NopSysChangeLog.xbiz",
      rel_path: "nop/sys/model/NopSysChangeLog/NopSysChangeLog.xbiz",
      sha256: "43e6c4938c956291141bbaed1341896119e0a230249921dcb132bfcdcf4f4d9f",
      text: xbiz_text_380,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysChangeLog/_NopSysChangeLog.xbiz",
      rel_path: "nop/sys/model/NopSysChangeLog/_NopSysChangeLog.xbiz",
      sha256: "99cea6bf3b88e5261cb9b0b136a6b7d59a2a09254f596d4ee80203376c333d7c",
      text: xbiz_text_381,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysCheckerRecord/NopSysCheckerRecord.xbiz",
      rel_path: "nop/sys/model/NopSysCheckerRecord/NopSysCheckerRecord.xbiz",
      sha256: "b8d2e3142ed1a79e550010be2247f32b47ecc46042fefbe3e2e64c16a5bb7e86",
      text: xbiz_text_382,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysCheckerRecord/_NopSysCheckerRecord.xbiz",
      rel_path: "nop/sys/model/NopSysCheckerRecord/_NopSysCheckerRecord.xbiz",
      sha256: "04dda66c5b316c28303bb9949fcb77278d653c3e6da21f04ecdcc5f6f4d10098",
      text: xbiz_text_383,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysClusterLeader/NopSysClusterLeader.xbiz",
      rel_path: "nop/sys/model/NopSysClusterLeader/NopSysClusterLeader.xbiz",
      sha256: "a4cda49107250c25156269e885e3b77762636ccff790d6de162e4234293d7205",
      text: xbiz_text_384,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysClusterLeader/_NopSysClusterLeader.xbiz",
      rel_path: "nop/sys/model/NopSysClusterLeader/_NopSysClusterLeader.xbiz",
      sha256: "6f3d8420b2ad64e99a91725a0a5181df44b71cab9b778ff873b75b043b45f94f",
      text: xbiz_text_385,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysCodeRule/NopSysCodeRule.xbiz",
      rel_path: "nop/sys/model/NopSysCodeRule/NopSysCodeRule.xbiz",
      sha256: "333bb17f1cdeca4a9e91ec7c9b03bbe5852a36f2930b402700a55a1385b1ec45",
      text: xbiz_text_386,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysCodeRule/_NopSysCodeRule.xbiz",
      rel_path: "nop/sys/model/NopSysCodeRule/_NopSysCodeRule.xbiz",
      sha256: "fe6cb20016ffc0147ac1873fb87e394a78ef74a6514c90e6be7fdcf013deff5e",
      text: xbiz_text_387,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysCompactExtField/NopSysCompactExtField.xbiz",
      rel_path: "nop/sys/model/NopSysCompactExtField/NopSysCompactExtField.xbiz",
      sha256: "14d43d381ef12dc87760bad1250f6463a474fbac8c0533a0d81c33d7312b58a6",
      text: xbiz_text_388,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysCompactExtField/_NopSysCompactExtField.xbiz",
      rel_path: "nop/sys/model/NopSysCompactExtField/_NopSysCompactExtField.xbiz",
      sha256: "daa8302686a6ba5e968a113ddbd3bed47190dfcc4394f9dd9d25e14cc923242d",
      text: xbiz_text_389,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysDict/NopSysDict.xbiz",
      rel_path: "nop/sys/model/NopSysDict/NopSysDict.xbiz",
      sha256: "d0adcedd8bf2558f286a4f8c5b1dce7b90b6dbbe16fcf44061da580f2ec16e24",
      text: xbiz_text_390,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysDict/_NopSysDict.xbiz",
      rel_path: "nop/sys/model/NopSysDict/_NopSysDict.xbiz",
      sha256: "e20a6cacc36c091c4073e34959314bfed2b4164764577fdfd033fde87c00b99d",
      text: xbiz_text_391,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysDictOption/NopSysDictOption.xbiz",
      rel_path: "nop/sys/model/NopSysDictOption/NopSysDictOption.xbiz",
      sha256: "3445d8d8f2a5e6551ff1c1652efe3ab89ff91a29e92ab4a9b46bb6571f9c81f5",
      text: xbiz_text_392,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysDictOption/_NopSysDictOption.xbiz",
      rel_path: "nop/sys/model/NopSysDictOption/_NopSysDictOption.xbiz",
      sha256: "955c4663f9743e6caf2b7570d788d48c31886fb29858ec5dde245d0dc03b4ed6",
      text: xbiz_text_393,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysEvent/NopSysEvent.xbiz",
      rel_path: "nop/sys/model/NopSysEvent/NopSysEvent.xbiz",
      sha256: "e66f0ff9da1d41b43c3d01933099dd93800ed4935a3ed462a4186b9f68935d4c",
      text: xbiz_text_394,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysEvent/_NopSysEvent.xbiz",
      rel_path: "nop/sys/model/NopSysEvent/_NopSysEvent.xbiz",
      sha256: "9a86a4dd46cdc0144d128d61715378ca0c75083d081b2d71e5bb644aea579790",
      text: xbiz_text_395,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysExtField/NopSysExtField.xbiz",
      rel_path: "nop/sys/model/NopSysExtField/NopSysExtField.xbiz",
      sha256: "ba1e54ef2fc5394c3590146e2539180d84fae0ae1de3476e78e27093bc6542e8",
      text: xbiz_text_396,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysExtField/_NopSysExtField.xbiz",
      rel_path: "nop/sys/model/NopSysExtField/_NopSysExtField.xbiz",
      sha256: "d80447d78a0421cdbb700bd0d5406441439c8e5f1d908a6b47bb7898045f0f40",
      text: xbiz_text_397,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysI18n/NopSysI18n.xbiz",
      rel_path: "nop/sys/model/NopSysI18n/NopSysI18n.xbiz",
      sha256: "7f71cf109f0b895a839220aba454cd5e9ecc7333421887df2f091c0bd70cb492",
      text: xbiz_text_398,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysI18n/_NopSysI18n.xbiz",
      rel_path: "nop/sys/model/NopSysI18n/_NopSysI18n.xbiz",
      sha256: "1349fbce907d8d5040df1a4848db195e532a60203aa9ae63ea609f9518bcc893",
      text: xbiz_text_399,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysLock/NopSysLock.xbiz",
      rel_path: "nop/sys/model/NopSysLock/NopSysLock.xbiz",
      sha256: "90d4405aa4313aad1dc30f002b51c8ac2e1bf58627e3b86d41f581ab1f1953f3",
      text: xbiz_text_400,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysLock/_NopSysLock.xbiz",
      rel_path: "nop/sys/model/NopSysLock/_NopSysLock.xbiz",
      sha256: "1e9a12669dca28d44fc395c89ce408c112929b167c75210356fb0b2bdcc8d639",
      text: xbiz_text_401,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysNoticeTemplate/NopSysNoticeTemplate.xbiz",
      rel_path: "nop/sys/model/NopSysNoticeTemplate/NopSysNoticeTemplate.xbiz",
      sha256: "769d2424dc8e6d3326dcc61c2e2f8c8a5aec4ec76dffde651ff8565599910a6c",
      text: xbiz_text_402,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysNoticeTemplate/_NopSysNoticeTemplate.xbiz",
      rel_path: "nop/sys/model/NopSysNoticeTemplate/_NopSysNoticeTemplate.xbiz",
      sha256: "d21829ff760ba76474ad7fc69c574616467a6a14f54216a8c18dc531a7bfb182",
      text: xbiz_text_403,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysObjTag/NopSysObjTag.xbiz",
      rel_path: "nop/sys/model/NopSysObjTag/NopSysObjTag.xbiz",
      sha256: "40eb63561d7c343bce3a5df0c029662acf2ed276c124c1bdb872c08bc3648068",
      text: xbiz_text_404,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysObjTag/_NopSysObjTag.xbiz",
      rel_path: "nop/sys/model/NopSysObjTag/_NopSysObjTag.xbiz",
      sha256: "461d7907e67fc35d8042851f8881ce60168260b44ac7ba6d54ccf3e85dd4eb4d",
      text: xbiz_text_405,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysSequence/NopSysSequence.xbiz",
      rel_path: "nop/sys/model/NopSysSequence/NopSysSequence.xbiz",
      sha256: "fe5dcf5aac654f93fc73feb523cc23262e75b304423e1a79a19dad9b8dadfdf5",
      text: xbiz_text_406,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysSequence/_NopSysSequence.xbiz",
      rel_path: "nop/sys/model/NopSysSequence/_NopSysSequence.xbiz",
      sha256: "110e71d39ae58b54e92c7338de3696d62677836a583b9952e48353b8a840636f",
      text: xbiz_text_407,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysServiceInstance/NopSysServiceInstance.xbiz",
      rel_path: "nop/sys/model/NopSysServiceInstance/NopSysServiceInstance.xbiz",
      sha256: "014cd98867949c2f712dcb4adc3970dd7a91215bfa474b977d58ec3d8526fa7b",
      text: xbiz_text_408,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysServiceInstance/_NopSysServiceInstance.xbiz",
      rel_path: "nop/sys/model/NopSysServiceInstance/_NopSysServiceInstance.xbiz",
      sha256: "f9b1750f37af10acfb224efd37f44549a6337123eb2161a9dd46bb023c6c372e",
      text: xbiz_text_409,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysTag/NopSysTag.xbiz",
      rel_path: "nop/sys/model/NopSysTag/NopSysTag.xbiz",
      sha256: "f66eb4a73f8a17e62065108d8e0ce712717136840b7f79239b4ff861766ff601",
      text: xbiz_text_410,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysTag/_NopSysTag.xbiz",
      rel_path: "nop/sys/model/NopSysTag/_NopSysTag.xbiz",
      sha256: "6a4eda675adb7398ee6d3a88f43a975e81ce1fff7614db6212422ae0fed49f07",
      text: xbiz_text_411,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysUserVariable/NopSysUserVariable.xbiz",
      rel_path: "nop/sys/model/NopSysUserVariable/NopSysUserVariable.xbiz",
      sha256: "550085224c521c89a6f936ac41b223773a3b6e5d5ce40f2a7453cb253788cf44",
      text: xbiz_text_412,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysUserVariable/_NopSysUserVariable.xbiz",
      rel_path: "nop/sys/model/NopSysUserVariable/_NopSysUserVariable.xbiz",
      sha256: "c05362e58e9055c54e96b5d5fce8344e63c8adfe75f240f1449679d8e495650e",
      text: xbiz_text_413,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysVariable/NopSysVariable.xbiz",
      rel_path: "nop/sys/model/NopSysVariable/NopSysVariable.xbiz",
      sha256: "b53c4e8d05a9241829ba60dfa5ccfee532c29b1e6f5c944809afeeb7a1612d42",
      text: xbiz_text_414,
    },
    {
      path: "nop-sys/nop-sys-service/target/classes/_vfs/nop/sys/model/NopSysVariable/_NopSysVariable.xbiz",
      rel_path: "nop/sys/model/NopSysVariable/_NopSysVariable.xbiz",
      sha256: "9e55a490ec34eaa724dbcfe199d93c7e42a51b5aee8264d772023099a7da3e4f",
      text: xbiz_text_415,
    },
    {
      path: "nop-task/nop-task-service/src/main/resources/_vfs/nop/task/model/NopTaskDefinition/NopTaskDefinition.xbiz",
      rel_path: "nop/task/model/NopTaskDefinition/NopTaskDefinition.xbiz",
      sha256: "34f045129b9763a054929710687519c6df61761bc12638a7864c645b7fc93b28",
      text: xbiz_text_416,
    },
    {
      path: "nop-task/nop-task-service/src/main/resources/_vfs/nop/task/model/NopTaskDefinition/_NopTaskDefinition.xbiz",
      rel_path: "nop/task/model/NopTaskDefinition/_NopTaskDefinition.xbiz",
      sha256: "c8e0eebe7f7e1ae8819e9338ee7691aff3f7d7757ffca8bd22c2c68e549bbbe8",
      text: xbiz_text_417,
    },
    {
      path: "nop-task/nop-task-service/src/main/resources/_vfs/nop/task/model/NopTaskDefinitionAuth/NopTaskDefinitionAuth.xbiz",
      rel_path: "nop/task/model/NopTaskDefinitionAuth/NopTaskDefinitionAuth.xbiz",
      sha256: "4d67fdd3875d6110ca18a92f97ee289fd20ae3a7e6cb82f5d4cf2506a7d6c843",
      text: xbiz_text_418,
    },
    {
      path: "nop-task/nop-task-service/src/main/resources/_vfs/nop/task/model/NopTaskDefinitionAuth/_NopTaskDefinitionAuth.xbiz",
      rel_path: "nop/task/model/NopTaskDefinitionAuth/_NopTaskDefinitionAuth.xbiz",
      sha256: "c29e319c47154ae3fb5e0737d26a475deefcb6591ab2cda1ff560f5d31940fcf",
      text: xbiz_text_419,
    },
    {
      path: "nop-task/nop-task-service/src/main/resources/_vfs/nop/task/model/NopTaskInstance/NopTaskInstance.xbiz",
      rel_path: "nop/task/model/NopTaskInstance/NopTaskInstance.xbiz",
      sha256: "974b4f9ef3ceeabafa907f3dfd7168191ac3afaa36fbbe042a2b1302ed16243e",
      text: xbiz_text_420,
    },
    {
      path: "nop-task/nop-task-service/src/main/resources/_vfs/nop/task/model/NopTaskInstance/_NopTaskInstance.xbiz",
      rel_path: "nop/task/model/NopTaskInstance/_NopTaskInstance.xbiz",
      sha256: "45592b9c75040513693ed58695713f1d21f7af80001b70a9c691003a0a422506",
      text: xbiz_text_421,
    },
    {
      path: "nop-task/nop-task-service/src/main/resources/_vfs/nop/task/model/NopTaskStepInstance/NopTaskStepInstance.xbiz",
      rel_path: "nop/task/model/NopTaskStepInstance/NopTaskStepInstance.xbiz",
      sha256: "cc4567a96dd86c1ca7c181991e3fb92751ca0b99179c3e703acffd33089f64e5",
      text: xbiz_text_422,
    },
    {
      path: "nop-task/nop-task-service/src/main/resources/_vfs/nop/task/model/NopTaskStepInstance/_NopTaskStepInstance.xbiz",
      rel_path: "nop/task/model/NopTaskStepInstance/_NopTaskStepInstance.xbiz",
      sha256: "9fca73d90d71e90dc1819c16148ae9eaa90209a1c8e4bf22e9bb5f0b7bd802a2",
      text: xbiz_text_423,
    },
    {
      path: "nop-task/nop-task-service/target/classes/_vfs/nop/task/model/NopTaskDefinition/NopTaskDefinition.xbiz",
      rel_path: "nop/task/model/NopTaskDefinition/NopTaskDefinition.xbiz",
      sha256: "34f045129b9763a054929710687519c6df61761bc12638a7864c645b7fc93b28",
      text: xbiz_text_416,
    },
    {
      path: "nop-task/nop-task-service/target/classes/_vfs/nop/task/model/NopTaskDefinition/_NopTaskDefinition.xbiz",
      rel_path: "nop/task/model/NopTaskDefinition/_NopTaskDefinition.xbiz",
      sha256: "c8e0eebe7f7e1ae8819e9338ee7691aff3f7d7757ffca8bd22c2c68e549bbbe8",
      text: xbiz_text_417,
    },
    {
      path: "nop-task/nop-task-service/target/classes/_vfs/nop/task/model/NopTaskDefinitionAuth/NopTaskDefinitionAuth.xbiz",
      rel_path: "nop/task/model/NopTaskDefinitionAuth/NopTaskDefinitionAuth.xbiz",
      sha256: "4d67fdd3875d6110ca18a92f97ee289fd20ae3a7e6cb82f5d4cf2506a7d6c843",
      text: xbiz_text_418,
    },
    {
      path: "nop-task/nop-task-service/target/classes/_vfs/nop/task/model/NopTaskDefinitionAuth/_NopTaskDefinitionAuth.xbiz",
      rel_path: "nop/task/model/NopTaskDefinitionAuth/_NopTaskDefinitionAuth.xbiz",
      sha256: "c29e319c47154ae3fb5e0737d26a475deefcb6591ab2cda1ff560f5d31940fcf",
      text: xbiz_text_419,
    },
    {
      path: "nop-task/nop-task-service/target/classes/_vfs/nop/task/model/NopTaskInstance/NopTaskInstance.xbiz",
      rel_path: "nop/task/model/NopTaskInstance/NopTaskInstance.xbiz",
      sha256: "974b4f9ef3ceeabafa907f3dfd7168191ac3afaa36fbbe042a2b1302ed16243e",
      text: xbiz_text_420,
    },
    {
      path: "nop-task/nop-task-service/target/classes/_vfs/nop/task/model/NopTaskInstance/_NopTaskInstance.xbiz",
      rel_path: "nop/task/model/NopTaskInstance/_NopTaskInstance.xbiz",
      sha256: "45592b9c75040513693ed58695713f1d21f7af80001b70a9c691003a0a422506",
      text: xbiz_text_421,
    },
    {
      path: "nop-task/nop-task-service/target/classes/_vfs/nop/task/model/NopTaskStepInstance/NopTaskStepInstance.xbiz",
      rel_path: "nop/task/model/NopTaskStepInstance/NopTaskStepInstance.xbiz",
      sha256: "cc4567a96dd86c1ca7c181991e3fb92751ca0b99179c3e703acffd33089f64e5",
      text: xbiz_text_422,
    },
    {
      path: "nop-task/nop-task-service/target/classes/_vfs/nop/task/model/NopTaskStepInstance/_NopTaskStepInstance.xbiz",
      rel_path: "nop/task/model/NopTaskStepInstance/_NopTaskStepInstance.xbiz",
      sha256: "9fca73d90d71e90dc1819c16148ae9eaa90209a1c8e4bf22e9bb5f0b7bd802a2",
      text: xbiz_text_423,
    },
    {
      path: "nop-tcc/nop-tcc-service/src/main/resources/_vfs/nop/tcc/model/NopTccBranchRecord/NopTccBranchRecord.xbiz",
      rel_path: "nop/tcc/model/NopTccBranchRecord/NopTccBranchRecord.xbiz",
      sha256: "726bad22af818a154c2a3d18bdbd41920ffb4de88289d24028951beb817be113",
      text: xbiz_text_424,
    },
    {
      path: "nop-tcc/nop-tcc-service/src/main/resources/_vfs/nop/tcc/model/NopTccBranchRecord/_NopTccBranchRecord.xbiz",
      rel_path: "nop/tcc/model/NopTccBranchRecord/_NopTccBranchRecord.xbiz",
      sha256: "e1609eb16f389cad8a9d5fb777df6918f59b48e13d80a051aeb89b241fb249ed",
      text: xbiz_text_425,
    },
    {
      path: "nop-tcc/nop-tcc-service/src/main/resources/_vfs/nop/tcc/model/NopTccRecord/NopTccRecord.xbiz",
      rel_path: "nop/tcc/model/NopTccRecord/NopTccRecord.xbiz",
      sha256: "e7903589636f7c6265e2728f60b45c7b41b7a5d76cda21d835b59d3481d144d7",
      text: xbiz_text_426,
    },
    {
      path: "nop-tcc/nop-tcc-service/src/main/resources/_vfs/nop/tcc/model/NopTccRecord/_NopTccRecord.xbiz",
      rel_path: "nop/tcc/model/NopTccRecord/_NopTccRecord.xbiz",
      sha256: "6737766634b1f06277ec6a524deb993e0d43639bd8c215efb2adb3f5a5d08ed6",
      text: xbiz_text_427,
    },
    {
      path: "nop-tcc/nop-tcc-service/target/classes/_vfs/nop/tcc/model/NopTccBranchRecord/NopTccBranchRecord.xbiz",
      rel_path: "nop/tcc/model/NopTccBranchRecord/NopTccBranchRecord.xbiz",
      sha256: "726bad22af818a154c2a3d18bdbd41920ffb4de88289d24028951beb817be113",
      text: xbiz_text_424,
    },
    {
      path: "nop-tcc/nop-tcc-service/target/classes/_vfs/nop/tcc/model/NopTccBranchRecord/_NopTccBranchRecord.xbiz",
      rel_path: "nop/tcc/model/NopTccBranchRecord/_NopTccBranchRecord.xbiz",
      sha256: "e1609eb16f389cad8a9d5fb777df6918f59b48e13d80a051aeb89b241fb249ed",
      text: xbiz_text_425,
    },
    {
      path: "nop-tcc/nop-tcc-service/target/classes/_vfs/nop/tcc/model/NopTccRecord/NopTccRecord.xbiz",
      rel_path: "nop/tcc/model/NopTccRecord/NopTccRecord.xbiz",
      sha256: "e7903589636f7c6265e2728f60b45c7b41b7a5d76cda21d835b59d3481d144d7",
      text: xbiz_text_426,
    },
    {
      path: "nop-tcc/nop-tcc-service/target/classes/_vfs/nop/tcc/model/NopTccRecord/_NopTccRecord.xbiz",
      rel_path: "nop/tcc/model/NopTccRecord/_NopTccRecord.xbiz",
      sha256: "6737766634b1f06277ec6a524deb993e0d43639bd8c215efb2adb3f5a5d08ed6",
      text: xbiz_text_427,
    },
    {
      path: "nop-wf/nop-wf-core/src/main/resources/_vfs/nop/wf/base/approval-support.xbiz",
      rel_path: "nop/wf/base/approval-support.xbiz",
      sha256: "ba78fc2059c0079bf3e0af0758a33454fa350bed803937afc92d7c2625c75504",
      text: xbiz_text_428,
    },
    {
      path: "nop-wf/nop-wf-core/target/classes/_vfs/nop/wf/base/approval-support.xbiz",
      rel_path: "nop/wf/base/approval-support.xbiz",
      sha256: "ba78fc2059c0079bf3e0af0758a33454fa350bed803937afc92d7c2625c75504",
      text: xbiz_text_428,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfAction/NopWfAction.xbiz",
      rel_path: "nop/wf/model/NopWfAction/NopWfAction.xbiz",
      sha256: "42f4eaeae11521c70fb2b5f8b0299efcb2626888c8bfaa1a2cbb3b54358cd150",
      text: xbiz_text_429,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfAction/_NopWfAction.xbiz",
      rel_path: "nop/wf/model/NopWfAction/_NopWfAction.xbiz",
      sha256: "aa85bc6de67760d74648f0eb5c674f6ea02a2e1a7188fecf6d416b8fca40ce17",
      text: xbiz_text_430,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfApprovableForm/NopWfApprovableForm.xbiz",
      rel_path: "nop/wf/model/NopWfApprovableForm/NopWfApprovableForm.xbiz",
      sha256: "a8310bd53d54868692af88772b2edfdd2da45109425f89479f45294a215f5419",
      text: xbiz_text_431,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfApprovableForm/_NopWfApprovableForm.xbiz",
      rel_path: "nop/wf/model/NopWfApprovableForm/_NopWfApprovableForm.xbiz",
      sha256: "072e837d8f4eaae766959257c59a686879dd5377f231b01722b5387ccc3e5737",
      text: xbiz_text_432,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfApprovableItem/NopWfApprovableItem.xbiz",
      rel_path: "nop/wf/model/NopWfApprovableItem/NopWfApprovableItem.xbiz",
      sha256: "c893c926c967f2ddbde5220121c898a423e8e57ac964bf4bbdf7dea52993b2b5",
      text: xbiz_text_433,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfApprovableItem/_NopWfApprovableItem.xbiz",
      rel_path: "nop/wf/model/NopWfApprovableItem/_NopWfApprovableItem.xbiz",
      sha256: "72dc83a90b9add6fd63fcf19ac3a11d485612c19d3dd3ca477268924c2e76a6c",
      text: xbiz_text_434,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfDefinition/NopWfDefinition.xbiz",
      rel_path: "nop/wf/model/NopWfDefinition/NopWfDefinition.xbiz",
      sha256: "b0ef68426b28a6a855b0dd4d5c822d3f10d2a767e2e581a63935745240ed60cf",
      text: xbiz_text_435,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfDefinition/_NopWfDefinition.xbiz",
      rel_path: "nop/wf/model/NopWfDefinition/_NopWfDefinition.xbiz",
      sha256: "b96bdfeffcfa65ba2c542299230fa9253d4d068c17573a776cc49be9df796705",
      text: xbiz_text_436,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfDefinitionAuth/NopWfDefinitionAuth.xbiz",
      rel_path: "nop/wf/model/NopWfDefinitionAuth/NopWfDefinitionAuth.xbiz",
      sha256: "a7f165871540ecfa2d5b3886af89dbcd06a618ead8060bc50ccf25284f1ed2ea",
      text: xbiz_text_437,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfDefinitionAuth/_NopWfDefinitionAuth.xbiz",
      rel_path: "nop/wf/model/NopWfDefinitionAuth/_NopWfDefinitionAuth.xbiz",
      sha256: "236b2ed1c77a5303abc8b626dad5f978778e61beb264088b4366b5ddae62ed34",
      text: xbiz_text_438,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfInstance/NopWfInstance.xbiz",
      rel_path: "nop/wf/model/NopWfInstance/NopWfInstance.xbiz",
      sha256: "a309325b8f9db2c1fbd5932a2af2161e348e05f5a82294b2b33c203f3cad7226",
      text: xbiz_text_439,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfInstance/_NopWfInstance.xbiz",
      rel_path: "nop/wf/model/NopWfInstance/_NopWfInstance.xbiz",
      sha256: "c4f69794062d678ae7dbae79c17175c9d0748453130a83f2932890040edb0648",
      text: xbiz_text_440,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfLog/NopWfLog.xbiz",
      rel_path: "nop/wf/model/NopWfLog/NopWfLog.xbiz",
      sha256: "87071295047341574904dde99702fb40c07def3a6ddab5998ef02783bb49ef3f",
      text: xbiz_text_441,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfLog/_NopWfLog.xbiz",
      rel_path: "nop/wf/model/NopWfLog/_NopWfLog.xbiz",
      sha256: "656b339ad84e95414b49b34f329eeba6ba690c1789c9cdb13a305d8a93a5431b",
      text: xbiz_text_442,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfOutput/NopWfOutput.xbiz",
      rel_path: "nop/wf/model/NopWfOutput/NopWfOutput.xbiz",
      sha256: "c155d2afeb01180b4869764f87660d15fa520d35212d1fb5666ca90a3fa5fe72",
      text: xbiz_text_443,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfOutput/_NopWfOutput.xbiz",
      rel_path: "nop/wf/model/NopWfOutput/_NopWfOutput.xbiz",
      sha256: "29f94c84da212a402094a92f316f89d91ffa13dc860efaf8f2d8672fd6a80066",
      text: xbiz_text_444,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfStatusHistory/NopWfStatusHistory.xbiz",
      rel_path: "nop/wf/model/NopWfStatusHistory/NopWfStatusHistory.xbiz",
      sha256: "04bc41edf200c728ef4761f1f31683906d92f5af6a86056845ca45926c0c1c83",
      text: xbiz_text_445,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfStatusHistory/_NopWfStatusHistory.xbiz",
      rel_path: "nop/wf/model/NopWfStatusHistory/_NopWfStatusHistory.xbiz",
      sha256: "ff6872ac7b3ea266f543e866c67aa1292179cb591fb022dc3b886437442b1d46",
      text: xbiz_text_446,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfStepInstance/NopWfStepInstance.xbiz",
      rel_path: "nop/wf/model/NopWfStepInstance/NopWfStepInstance.xbiz",
      sha256: "7d1da875334aea46460d36c332cd55e692fca4e6160057ed83b1d0629d140a6c",
      text: xbiz_text_447,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfStepInstance/_NopWfStepInstance.xbiz",
      rel_path: "nop/wf/model/NopWfStepInstance/_NopWfStepInstance.xbiz",
      sha256: "b731d0bd6185103a8a2eafcf7b99639029db3275568e8c5f36cfcdab73dc0301",
      text: xbiz_text_448,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfStepInstanceLink/NopWfStepInstanceLink.xbiz",
      rel_path: "nop/wf/model/NopWfStepInstanceLink/NopWfStepInstanceLink.xbiz",
      sha256: "4664aa81aa7023b02ec1804c1da54e53be2a65a460dbddc7fd1f95231d32f1d2",
      text: xbiz_text_449,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfStepInstanceLink/_NopWfStepInstanceLink.xbiz",
      rel_path: "nop/wf/model/NopWfStepInstanceLink/_NopWfStepInstanceLink.xbiz",
      sha256: "3cb5824de5a61324b1c6e231d7bcf89fef2b142c9c4549924131cb59e584b92c",
      text: xbiz_text_450,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfVar/NopWfVar.xbiz",
      rel_path: "nop/wf/model/NopWfVar/NopWfVar.xbiz",
      sha256: "333a413deaf716ba248717f1b0cf2b0351cdf921630c112e3472a175f29e4eac",
      text: xbiz_text_451,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfVar/_NopWfVar.xbiz",
      rel_path: "nop/wf/model/NopWfVar/_NopWfVar.xbiz",
      sha256: "b7da65a0bdf9f0cb694970e55199cd90173ccb72a947bf44343249f890d01077",
      text: xbiz_text_452,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfWork/NopWfWork.xbiz",
      rel_path: "nop/wf/model/NopWfWork/NopWfWork.xbiz",
      sha256: "c1f1d46e9860a92ee1ff00b60a18637786ba23682ed10041fd7e942285b6d5f4",
      text: xbiz_text_453,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/model/NopWfWork/_NopWfWork.xbiz",
      rel_path: "nop/wf/model/NopWfWork/_NopWfWork.xbiz",
      sha256: "4a34ea092bf9f8618adeb791eccf5fa1f35212e241d001ee4b19f5e75f3d48d6",
      text: xbiz_text_454,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfAction/NopWfAction.xbiz",
      rel_path: "nop/wf/model/NopWfAction/NopWfAction.xbiz",
      sha256: "42f4eaeae11521c70fb2b5f8b0299efcb2626888c8bfaa1a2cbb3b54358cd150",
      text: xbiz_text_429,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfAction/_NopWfAction.xbiz",
      rel_path: "nop/wf/model/NopWfAction/_NopWfAction.xbiz",
      sha256: "aa85bc6de67760d74648f0eb5c674f6ea02a2e1a7188fecf6d416b8fca40ce17",
      text: xbiz_text_430,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfApprovableForm/NopWfApprovableForm.xbiz",
      rel_path: "nop/wf/model/NopWfApprovableForm/NopWfApprovableForm.xbiz",
      sha256: "a8310bd53d54868692af88772b2edfdd2da45109425f89479f45294a215f5419",
      text: xbiz_text_431,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfApprovableForm/_NopWfApprovableForm.xbiz",
      rel_path: "nop/wf/model/NopWfApprovableForm/_NopWfApprovableForm.xbiz",
      sha256: "072e837d8f4eaae766959257c59a686879dd5377f231b01722b5387ccc3e5737",
      text: xbiz_text_432,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfApprovableItem/NopWfApprovableItem.xbiz",
      rel_path: "nop/wf/model/NopWfApprovableItem/NopWfApprovableItem.xbiz",
      sha256: "c893c926c967f2ddbde5220121c898a423e8e57ac964bf4bbdf7dea52993b2b5",
      text: xbiz_text_433,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfApprovableItem/_NopWfApprovableItem.xbiz",
      rel_path: "nop/wf/model/NopWfApprovableItem/_NopWfApprovableItem.xbiz",
      sha256: "72dc83a90b9add6fd63fcf19ac3a11d485612c19d3dd3ca477268924c2e76a6c",
      text: xbiz_text_434,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfDefinition/NopWfDefinition.xbiz",
      rel_path: "nop/wf/model/NopWfDefinition/NopWfDefinition.xbiz",
      sha256: "b0ef68426b28a6a855b0dd4d5c822d3f10d2a767e2e581a63935745240ed60cf",
      text: xbiz_text_435,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfDefinition/_NopWfDefinition.xbiz",
      rel_path: "nop/wf/model/NopWfDefinition/_NopWfDefinition.xbiz",
      sha256: "b96bdfeffcfa65ba2c542299230fa9253d4d068c17573a776cc49be9df796705",
      text: xbiz_text_436,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfDefinitionAuth/NopWfDefinitionAuth.xbiz",
      rel_path: "nop/wf/model/NopWfDefinitionAuth/NopWfDefinitionAuth.xbiz",
      sha256: "a7f165871540ecfa2d5b3886af89dbcd06a618ead8060bc50ccf25284f1ed2ea",
      text: xbiz_text_437,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfDefinitionAuth/_NopWfDefinitionAuth.xbiz",
      rel_path: "nop/wf/model/NopWfDefinitionAuth/_NopWfDefinitionAuth.xbiz",
      sha256: "236b2ed1c77a5303abc8b626dad5f978778e61beb264088b4366b5ddae62ed34",
      text: xbiz_text_438,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfInstance/NopWfInstance.xbiz",
      rel_path: "nop/wf/model/NopWfInstance/NopWfInstance.xbiz",
      sha256: "a309325b8f9db2c1fbd5932a2af2161e348e05f5a82294b2b33c203f3cad7226",
      text: xbiz_text_439,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfInstance/_NopWfInstance.xbiz",
      rel_path: "nop/wf/model/NopWfInstance/_NopWfInstance.xbiz",
      sha256: "c4f69794062d678ae7dbae79c17175c9d0748453130a83f2932890040edb0648",
      text: xbiz_text_440,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfLog/NopWfLog.xbiz",
      rel_path: "nop/wf/model/NopWfLog/NopWfLog.xbiz",
      sha256: "87071295047341574904dde99702fb40c07def3a6ddab5998ef02783bb49ef3f",
      text: xbiz_text_441,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfLog/_NopWfLog.xbiz",
      rel_path: "nop/wf/model/NopWfLog/_NopWfLog.xbiz",
      sha256: "656b339ad84e95414b49b34f329eeba6ba690c1789c9cdb13a305d8a93a5431b",
      text: xbiz_text_442,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfOutput/NopWfOutput.xbiz",
      rel_path: "nop/wf/model/NopWfOutput/NopWfOutput.xbiz",
      sha256: "c155d2afeb01180b4869764f87660d15fa520d35212d1fb5666ca90a3fa5fe72",
      text: xbiz_text_443,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfOutput/_NopWfOutput.xbiz",
      rel_path: "nop/wf/model/NopWfOutput/_NopWfOutput.xbiz",
      sha256: "29f94c84da212a402094a92f316f89d91ffa13dc860efaf8f2d8672fd6a80066",
      text: xbiz_text_444,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfStatusHistory/NopWfStatusHistory.xbiz",
      rel_path: "nop/wf/model/NopWfStatusHistory/NopWfStatusHistory.xbiz",
      sha256: "04bc41edf200c728ef4761f1f31683906d92f5af6a86056845ca45926c0c1c83",
      text: xbiz_text_445,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfStatusHistory/_NopWfStatusHistory.xbiz",
      rel_path: "nop/wf/model/NopWfStatusHistory/_NopWfStatusHistory.xbiz",
      sha256: "ff6872ac7b3ea266f543e866c67aa1292179cb591fb022dc3b886437442b1d46",
      text: xbiz_text_446,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfStepInstance/NopWfStepInstance.xbiz",
      rel_path: "nop/wf/model/NopWfStepInstance/NopWfStepInstance.xbiz",
      sha256: "7d1da875334aea46460d36c332cd55e692fca4e6160057ed83b1d0629d140a6c",
      text: xbiz_text_447,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfStepInstance/_NopWfStepInstance.xbiz",
      rel_path: "nop/wf/model/NopWfStepInstance/_NopWfStepInstance.xbiz",
      sha256: "b731d0bd6185103a8a2eafcf7b99639029db3275568e8c5f36cfcdab73dc0301",
      text: xbiz_text_448,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfStepInstanceLink/NopWfStepInstanceLink.xbiz",
      rel_path: "nop/wf/model/NopWfStepInstanceLink/NopWfStepInstanceLink.xbiz",
      sha256: "4664aa81aa7023b02ec1804c1da54e53be2a65a460dbddc7fd1f95231d32f1d2",
      text: xbiz_text_449,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfStepInstanceLink/_NopWfStepInstanceLink.xbiz",
      rel_path: "nop/wf/model/NopWfStepInstanceLink/_NopWfStepInstanceLink.xbiz",
      sha256: "3cb5824de5a61324b1c6e231d7bcf89fef2b142c9c4549924131cb59e584b92c",
      text: xbiz_text_450,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfVar/NopWfVar.xbiz",
      rel_path: "nop/wf/model/NopWfVar/NopWfVar.xbiz",
      sha256: "333a413deaf716ba248717f1b0cf2b0351cdf921630c112e3472a175f29e4eac",
      text: xbiz_text_451,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfVar/_NopWfVar.xbiz",
      rel_path: "nop/wf/model/NopWfVar/_NopWfVar.xbiz",
      sha256: "b7da65a0bdf9f0cb694970e55199cd90173ccb72a947bf44343249f890d01077",
      text: xbiz_text_452,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfWork/NopWfWork.xbiz",
      rel_path: "nop/wf/model/NopWfWork/NopWfWork.xbiz",
      sha256: "c1f1d46e9860a92ee1ff00b60a18637786ba23682ed10041fd7e942285b6d5f4",
      text: xbiz_text_453,
    },
    {
      path: "nop-wf/nop-wf-service/target/classes/_vfs/nop/wf/model/NopWfWork/_NopWfWork.xbiz",
      rel_path: "nop/wf/model/NopWfWork/_NopWfWork.xbiz",
      sha256: "4a34ea092bf9f8618adeb791eccf5fa1f35212e241d001ee4b19f5e75f3d48d6",
      text: xbiz_text_454,
    },
  ]
}

///|
/// 唯一 relPath 数（family 口径：456，恰 1:1 src↔target 成对）。
pub const XBI_FAMILY_UNIQUE_REL_PATHS : Int32 = 456

///|
/// inventory `xbiz` family 全量 item 数（912/912 全量，零抽样）。
pub const XBI_FAMILY_ITEM_COUNT : Int32 = 912

///|
/// src 侧 item 数（445 src/main + 11 src/test）。
pub const XBI_FAMILY_SRC_COUNT : Int32 = 456

///|
/// build 侧 item 数（target/classes + target/test-classes 配对背书）。
pub const XBI_FAMILY_BUILD_COUNT : Int32 = 456
