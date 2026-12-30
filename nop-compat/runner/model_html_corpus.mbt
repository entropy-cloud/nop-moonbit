/// inventory `asset-html` family 全量语料（12 items = src 6 +
/// 构建副本 6（registered carrier，parity WI3 裁决口径：登记不加载）。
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
pub(all) struct HtmlCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
/// 二进制项登记向量（sha256 + byte_len + magic4；登记不加载，live-disk
/// 守卫承载字节保真——WI17 OQ4 二进制面裁定）。
#derive(Eq, Debug)
pub(all) struct HtmlBinaryCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  byte_len : Int32
  magic4 : String
}

///|
/// `asset-html` family 全量 src 文本项表（pin 顺序 = inventory 顺序）。
pub fn html_corpus_items() -> Array[HtmlCorpusItem] {
  []
}

///|
/// `asset-html` family 全量 src 二进制项登记向量表（pin 顺序）。
pub fn html_binary_corpus_items() -> Array[HtmlBinaryCorpusItem] {
  [
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/orm/test-template.orm.files/sheet001.htm",
      rel_path: "nop/report/orm/test-template.orm.files/sheet001.htm",
      sha256: "70d59b47eac72eaa8f9e48dce022a089ba6b828169dbbaa53e61a11270cbcaab",
      byte_len: 5100,
      magic4: "3c68746d",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/orm/test-template.orm.files/sheet002.htm",
      rel_path: "nop/report/orm/test-template.orm.files/sheet002.htm",
      sha256: "a21038e60acc4dfe95477ee1b2a58ed17eec3e2b76fa9243f73e9907eb913e27",
      byte_len: 6200,
      magic4: "3c68746d",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/orm/test-template.orm.files/sheet003.htm",
      rel_path: "nop/report/orm/test-template.orm.files/sheet003.htm",
      sha256: "63467403ce6dd878ada988349562c538b77b78c6b67c84e947d25051ccba1d44",
      byte_len: 15387,
      magic4: "3c68746d",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/orm/test-template.orm.files/sheet004.htm",
      rel_path: "nop/report/orm/test-template.orm.files/sheet004.htm",
      sha256: "40fff14bbc47f2fd67d7f846a230de6cd1c3c9d4f99a6dce64fae5d0918ffb24",
      byte_len: 40551,
      magic4: "3c68746d",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/orm/test-template.orm.files/tabstrip.htm",
      rel_path: "nop/report/orm/test-template.orm.files/tabstrip.htm",
      sha256: "93ecb585f653712a162265e6293facf5f76d73c8f3cf474f93cb1985b351abaf",
      byte_len: 1313,
      magic4: "3c68746d",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/orm/test-template.orm.htm",
      rel_path: "nop/report/orm/test-template.orm.htm",
      sha256: "7cf1aa8bb1d4798787db0f3e166052e6ac6877baba44f74b7441b5be5a5c51a5",
      byte_len: 10301,
      magic4: "3c68746d",
    },
  ]
}

///|
/// inventory `asset-html` family 全量 item 数（total = src + build）。
pub const EXPECTED_HTML_COUNT : Int32 = 12

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_HTML_SRC_COUNT : Int32 = 6

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_HTML_BUILD_COUNT : Int32 = 6
