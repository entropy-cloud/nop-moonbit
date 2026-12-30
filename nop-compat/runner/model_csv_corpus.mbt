/// inventory `asset-csv` family 全量语料（10 items = src 5 +
/// 构建副本 5（registered carrier，parity WI3 裁决口径：登记不加载）。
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
pub(all) struct CsvCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 csv_text_0
let csv_text_0 : String = "SID,NAME,PARENT_ID,UNIT,VALUE\n" +
  "idx-01,Index A,,cnt,10\n" +
  "idx-02,Index B,idx-01,cnt,20\n" +
  ""

///|
///文本常量 csv_text_1
let csv_text_1 : String = "COLLEGE_ID,COLLEGE_NAME,NONEXISTENT_COLUMN\n" +
  "csv-col-01,College A,some value\n" +
  ""

///|
///文本常量 csv_text_2
let csv_text_2 : String = "COLLEGE_ID,COLLEGE_NAME,SHORT_NAME,INTRO\n" + ""

///|
///文本常量 csv_text_3
let csv_text_3 : String = "COLLEGE_ID,COLLEGE_NAME,SHORT_NAME,INTRO\n" +
  "npe-col-01,Patched Session College,np-01,loaded before ormTemplate fully wired"

///|
///文本常量 csv_text_4
let csv_text_4 : String = "COLLEGE_ID,COLLEGE_NAME,SHORT_NAME,INTRO\n" +
  "csv-col-01,CSV College A,CSV-A,Loaded from CSV\n" +
  "csv-col-02,CSV College B,CSV-B,Another CSV row\n" +
  ""

///|
/// `asset-csv` family 全量 src 文本项表（pin 顺序 = inventory 顺序）。
pub fn csv_corpus_items() -> Array[CsvCorpusItem] {
  [
    {
      path: "nop-persistence/nop-orm-geo/src/test/resources/_vfs/_test-init-data/test_index.csv",
      rel_path: "_test-init-data/test_index.csv",
      sha256: "500baa0e246f3e0c1ce83e47b120264919fdfe09d8996d457f6d841550ada959",
      text: csv_text_0,
    },
    {
      path: "nop-persistence/nop-orm/src/test/resources/_vfs/_test-init-data-bad/sims_college.csv",
      rel_path: "_test-init-data-bad/sims_college.csv",
      sha256: "961f87194cf91a1488434f9e9eca3663d57b6cd7e2f90861790117d876f442df",
      text: csv_text_1,
    },
    {
      path: "nop-persistence/nop-orm/src/test/resources/_vfs/_test-init-data-empty/sims_college.csv",
      rel_path: "_test-init-data-empty/sims_college.csv",
      sha256: "e2422a1f9ce50600b905c370b851dcde94cd448db9091fb51e0aa93cea905aaf",
      text: csv_text_2,
    },
    {
      path: "nop-persistence/nop-orm/src/test/resources/_vfs/_test-init-data-npe/sims_college.csv",
      rel_path: "_test-init-data-npe/sims_college.csv",
      sha256: "6043738007fa498650049953d0b215255195063a6d4fafd7bac1c9c50f364de8",
      text: csv_text_3,
    },
    {
      path: "nop-persistence/nop-orm/src/test/resources/_vfs/_test-init-data/sims_college.csv",
      rel_path: "_test-init-data/sims_college.csv",
      sha256: "a035fe1cabb6fc338e3cf7e05101177b2417b4b590fd17071ca6122234865a15",
      text: csv_text_4,
    },
  ]
}

///|
/// inventory `asset-csv` family 全量 item 数（total = src + build）。
pub const EXPECTED_CSV_COUNT : Int32 = 10

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_CSV_SRC_COUNT : Int32 = 5

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_CSV_BUILD_COUNT : Int32 = 5
