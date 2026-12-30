/// inventory `asset-txt` family 全量语料（20 items = src 10 +
/// 构建副本 10（registered carrier，parity WI3 裁决口径：登记不加载）。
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
pub(all) struct TxtCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 txt_text_0
let txt_text_0 : String = "Static test resource for SkillExecutorVfsTest: this directory is mounted at\n" +
  "VFS path /nop/skills/sample-analysis/ during tests, proving that\n" +
  "SkillExecutor.list/load read skills from the real VFS.\n" +
  ""

///|
///文本常量 txt_text_1
let txt_text_1 : String = "0123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "1123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "2123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "3123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "4123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "5123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "6123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "7123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "8123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "9123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "0123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "1123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "2123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "3123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "4123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "5123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "6123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "7123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "8123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  "9123456789012345678901234567890123456789012345678901234567890123456789012345678901234567890123456789\n" +
  ""

///|
///文本常量 txt_text_2
let txt_text_2 : String = " 123456789\n" + "TRAILER             "

///|
///文本常量 txt_text_3
let txt_text_3 : String = "other"

///|
///文本常量 txt_text_4
let txt_text_4 : String = "data"

///|
///文本常量 txt_text_5
let txt_text_5 : String = "abc"

///|
///文本常量 txt_text_6
let txt_text_6 : String = "a"

///|
///文本常量 txt_text_7
let txt_text_7 : String = "b"

///|
///文本常量 txt_text_8
let txt_text_8 : String = "This is not a Java fixture; the runner must report it instead of ignoring it.\n" +
  ""

///|
///文本常量 txt_text_9
let txt_text_9 : String = "A file at suite level (where only <rule-name> directories belong) must fail the scan instead of being ignored.\n" +
  ""

///|
/// `asset-txt` family 全量 src 文本项表（pin 顺序 = inventory 顺序）。
pub fn txt_corpus_items() -> Array[TxtCorpusItem] {
  [
    {
      path: "nop-ai/nop-ai-toolkit/src/test/resources/_vfs/nop/skills/sample-analysis/README.txt",
      rel_path: "nop/skills/sample-analysis/README.txt",
      sha256: "51dd28b1dc08f81e601fd5a4341bdae2f3104dee4051a2e907af16784ee29d22",
      text: txt_text_0,
    },
    {
      path: "nop-dev-tools/nop-actuator/src/test/resources/_vfs/nop/actuator/test/long-text.txt",
      rel_path: "nop/actuator/test/long-text.txt",
      sha256: "fc6a6b510efa214e93f6c09b186e877808edfaffa2e3d4357fd32d571d7cb944",
      text: txt_text_1,
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test.txt",
      rel_path: "test/record/test.txt",
      sha256: "e68d53979205704188b7f4ac75ea1c4d7379fb8e7bbc382171fcf91a697e7cb2",
      text: txt_text_2,
    },
    {
      path: "nop-kernel/nop-codegen/src/test/resources/_vfs/test/tpls/other/other.txt",
      rel_path: "test/tpls/other/other.txt",
      sha256: "d9298a10d1b0735837dc4bd85dac641b0f3cef27a47e5d53a54f2f3f5b2fcffa",
      text: txt_text_3,
    },
    {
      path: "nop-kernel/nop-codegen/src/test/resources/_vfs/test/tpls/{child}/{enabled}/_gen/data.txt",
      rel_path: "test/tpls/{child}/{enabled}/_gen/data.txt",
      sha256: "3a6eb0790f39ac87c94f3856b2dd2c5d110e6811602261a9a923d3bb23adc8b7",
      text: txt_text_4,
    },
    {
      path: "nop-kernel/nop-core/src/test/resources/_vfs/_tenant/2/test.txt",
      rel_path: "_tenant/2/test.txt",
      sha256: "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad",
      text: txt_text_5,
    },
    {
      path: "nop-kernel/nop-core/src/test/resources/_vfs/my.txt",
      rel_path: "my.txt",
      sha256: "ca978112ca1bbdcafac231b39a23dc4da786eff8147c4e72b9807785afee48bb",
      text: txt_text_6,
    },
    {
      path: "nop-kernel/nop-core/src/test/resources/sub/_vfs/my.txt",
      rel_path: "my.txt",
      sha256: "3e23e8160039594a33894f6564e1b1348bbd7a0088d42c4acb73eeaed59c009d",
      text: txt_text_7,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/stray-file/valid/notes.txt",
      rel_path: "test/lint/broken-suites/demo/stray-file/valid/notes.txt",
      sha256: "0c3e2e0cfe28b63ca6bd7ce8c6a953e1b83777c62965c292bc23839d5ddb3057",
      text: txt_text_8,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/stray-level/stray.txt",
      rel_path: "test/lint/broken-suites/stray-level/stray.txt",
      sha256: "64fde9af83506ca7684ef23e72b2eea56687dcbd7e0dc8238011eb1f29b5bfa6",
      text: txt_text_9,
    },
  ]
}

///|
/// inventory `asset-txt` family 全量 item 数（total = src + build）。
pub const EXPECTED_TXT_COUNT : Int32 = 20

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_TXT_SRC_COUNT : Int32 = 10

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_TXT_BUILD_COUNT : Int32 = 10
