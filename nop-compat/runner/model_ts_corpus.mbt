/// inventory `asset-ts` family 全量语料（14 items = src 7 +
/// 构建副本 7（registered carrier，parity WI3 裁决口径：登记不加载）。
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
pub(all) struct TsCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 ts_text_0
let ts_text_0 : String = "function boom(): never {\n" +
  "    throw \"boom\";\n" +
  "}\n" +
  ""

///|
///文本常量 ts_text_1
let ts_text_1 : String = "function boom(): never {\n" +
  "    throw new Error(\"boom\");\n" +
  "}\n" +
  ""

///|
///文本常量 ts_text_2
let ts_text_2 : String = "function boot(): void {\n" +
  "    console.log(\"booting\");\n" +
  "}\n" +
  "\n" +
  "boot();\n" +
  ""

///|
///文本常量 ts_text_3
let ts_text_3 : String = "function a(): void {\n" +
  "    console.log(\"a\");\n" +
  "}\n" +
  "\n" +
  "function b(): void {\n" +
  "    console.log(\"b\");\n" +
  "}\n" +
  "\n" +
  "a();\n" +
  "b();\n" +
  ""

///|
///文本常量 ts_text_4
let ts_text_4 : String = "interface Logger {\n" +
  "    info(message: string): void;\n" +
  "}\n" +
  "\n" +
  "const logger: Logger = {\n" +
  "    info(message: string): void {\n" +
  "        process.stdout.write(message);\n" +
  "    },\n" +
  "};\n" +
  "\n" +
  "export function announce(message: string): void {\n" +
  "    logger.info(message);\n" +
  "}\n" +
  ""

///|
///文本常量 ts_text_5
let ts_text_5 : String = "enum Color {\n" +
  "    Red,\n" +
  "    Green,\n" +
  "}\n" +
  "\n" +
  "const c: Color = Color.Red;\n" +
  ""

///|
///文本常量 ts_text_6
let ts_text_6 : String = "type Color = \"red\" | \"green\";\n" +
  "\n" +
  "const c: Color = \"red\";\n" +
  "\n" +
  "export function name(color: Color): string {\n" +
  "    return color;\n" +
  "}\n" +
  ""

///|
/// `asset-ts` family 全量 src 文本项表（pin 顺序 = inventory 顺序）。
pub fn ts_corpus_items() -> Array[TsCorpusItem] {
  [
    {
      path: "nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/l2-suites/no-string-throw/invalid/string-literal.ts",
      rel_path: "test/lint/l2-suites/no-string-throw/invalid/string-literal.ts",
      sha256: "5bce66da1bb8a72cc01e7ff6cf9b2c6eae99e9b8f16b27121e687b35ac63f173",
      text: ts_text_0,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/l2-suites/no-string-throw/valid/error-object.ts",
      rel_path: "test/lint/l2-suites/no-string-throw/valid/error-object.ts",
      sha256: "8b446b5d0ad9749d8e668623b305c83b9831352ef495c21c8e4bcd14879775fc",
      text: ts_text_1,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/suites/demo/ts-no-console/invalid/basic.ts",
      rel_path: "test/lint/suites/demo/ts-no-console/invalid/basic.ts",
      sha256: "9299576a6c63b7bcbc2fb6f9a7567f56de61dd62392001debfc2902303ba6296",
      text: ts_text_2,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/suites/demo/ts-no-console/invalid/multiple.ts",
      rel_path: "test/lint/suites/demo/ts-no-console/invalid/multiple.ts",
      sha256: "444aba630d919c7561ec42ce30c86354ae38746c437dc6151d839e57c42c0f0b",
      text: ts_text_3,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/suites/demo/ts-no-console/valid/clean.ts",
      rel_path: "test/lint/suites/demo/ts-no-console/valid/clean.ts",
      sha256: "3bda193e8f5fada6b77d2f5ce752309d3edce98b549987e161b3cefbd545e343",
      text: ts_text_4,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/suites/demo/ts-no-enum/invalid/basic.ts",
      rel_path: "test/lint/suites/demo/ts-no-enum/invalid/basic.ts",
      sha256: "4903e71c9c5447e36877056d32d9225111e0779f0798ebeca5f1e7908790e2a9",
      text: ts_text_5,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-js/src/test/resources/_vfs/test/lint/suites/demo/ts-no-enum/valid/clean.ts",
      rel_path: "test/lint/suites/demo/ts-no-enum/valid/clean.ts",
      sha256: "d644742cb0e747522f1eff434c7f25d45d1f6292f3060f68af8122003b6f27ee",
      text: ts_text_6,
    },
  ]
}

///|
/// inventory `asset-ts` family 全量 item 数（total = src + build）。
pub const EXPECTED_TS_COUNT : Int32 = 14

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_TS_SRC_COUNT : Int32 = 7

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_TS_BUILD_COUNT : Int32 = 7
