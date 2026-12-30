/// inventory `asset-properties` family 全量语料（2 items = src 1 +
/// 构建副本 1（registered carrier，parity WI3 裁决口径：登记不加载）。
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
pub(all) struct PropertiesCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 properties_text_0
let properties_text_0 : String = "Args=--enable-http \\\n" +
  "--enable-https \\\n" +
  "--enable-all-security-services \\\n" +
  "-H:-CheckToolchain \\\n" +
  "-H:+AllowDeprecatedBuilderClassesOnImageClasspath \\\n" +
  "-H:EnableURLProtocols=http,https \\\n" +
  "-H:ReflectionConfigurationResources=\u{24}{.}/reflect-config.json \\\n" +
  "-H:JNIConfigurationResources=\u{24}{.}/jni-config.json \\\n" +
  "-H:ResourceConfigurationResources=\u{24}{.}/resource-config.json \\\n" +
  "--trace-object-instantiation=java.security.SecureRandom\n" +
  ""

///|
/// `asset-properties` family 全量 src 文本项表（pin 顺序 = inventory 顺序）。
pub fn properties_corpus_items() -> Array[PropertiesCorpusItem] {
  [
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/orm/{appName}-app/src/main/resources/META-INF/native-image/{mavenGroupId}/{mavenArtifactId}-app/native-image.properties",
      rel_path: "nop/templates/orm/{appName}-app/src/main/resources/META-INF/native-image/{mavenGroupId}/{mavenArtifactId}-app/native-image.properties",
      sha256: "6431329832e97dbc2cd143ab56b5080c62e2a30be871be26b30ff8701424726c",
      text: properties_text_0,
    },
  ]
}

///|
/// inventory `asset-properties` family 全量 item 数（total = src + build）。
pub const EXPECTED_PROPERTIES_COUNT : Int32 = 2

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_PROPERTIES_SRC_COUNT : Int32 = 1

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_PROPERTIES_BUILD_COUNT : Int32 = 1
