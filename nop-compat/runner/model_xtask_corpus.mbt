/// inventory `xtask` family 全量语料（6 items = src 3 +
/// 构建副本 3（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-xml-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；逐 item 从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_xml_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// MoonBit 测试面无文件系统：live-load 由生成器读取并 verbatim 嵌入
/// （本工具链无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct XtaskCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 xtask_text_0
let xtask_text_0 : String = "<c:script>3 + 3</c:script>\n" + ""

///|
///文本常量 xtask_text_1
let xtask_text_1 : String = "<c:unit/>\n" + ""

///|
///文本常量 xtask_text_2
let xtask_text_2 : String = "<c:unit>\n" +
  "    <c:include src=\"classpath:_vfs/test/tasks/b.xpl\"/>\n" +
  "    <c:script>\n" +
  "        import io.nop.core.resource.ResourceHelper;\n" +
  "        import io.nop.core.resource.VirtualFileSystem;\n" +
  "\n" +
  "        let resource = VirtualFileSystem.instance().getResource(\"classpath:_vfs/test/tasks/result.txt\");\n" +
  "        let t = now();\n" +
  "        ResourceHelper.writeText(resource,t);\n" +
  "        t\n" +
  "    </c:script>\n" +
  "</c:unit>"

///|
/// `xtask` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn xtask_corpus_items() -> Array[XtaskCorpusItem] {
  [
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/negatives/task.xtask",
      rel_path: "test/xlang/e2e/negatives/task.xtask",
      sha256: "672bda334e37117f113c24b8bc80cad070473e0ce396e50e07557022d4fb5f7b",
      text: xtask_text_0,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/empty-task.xtask",
      rel_path: "test/empty-task.xtask",
      sha256: "7e42a3ac07ced93dbbf84d047233964e66e5198b7de830c9f67109e44621f32d",
      text: xtask_text_1,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/tasks/a.xtask",
      rel_path: "test/tasks/a.xtask",
      sha256: "4f3c61b045596a3dfc85b86824ca591aa277e7d68726244197ffd01401182cca",
      text: xtask_text_2,
    },
  ]
}

///|
/// inventory `xtask` family 全量 item 数（total = src + build）。
pub const EXPECTED_XTASK_COUNT : Int32 = 6

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_XTASK_SRC_COUNT : Int32 = 3

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_XTASK_BUILD_COUNT : Int32 = 3
