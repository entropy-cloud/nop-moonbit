/// nop-compat runner — WI14 resource/config six-family load-face wrappers
/// (plan docs/plans/nop-model-compat/2026-12-31-11800-wi14-model-resource-config-families-plan.md).
///
/// 外部可观察加载/解析面包装（WI6 model_xml_corpus.mbt 先例形）：底座复用不
/// 重写——dict 族 = 既有真实加载器 entropy-cloud/nop-datav/dict
/// （dict_model_from_yaml，DictError fail-closed）；yaml/yml 族 =
/// entropy-cloud/nop-serialization/yaml（yaml_to_value，YamlError
/// fail-closed）；json 族 = entropy-cloud/nop-serialization/json
/// （value_from_json_text，JsonCodecError fail-closed）；beans 族 =
/// 既有 xml_corpus_root 良构解析。域错误 → None（fail-closed，不降级
/// skip）。放非测试文件以承载 moon.pkg 依赖（runner 测试铁律不变：测试本体
/// 零宿主读取，语料生成归 tools/gen-model-xml-corpus.mjs）。
///
/// OUT 边界（计划 Phase 2 Decision 钉死）：IoC 配置加载/装配/求值语义归
/// nop-service-runtime-compat WI1——本面只承载语法良构解析 + 顶层结构可挂载
/// 外部可观察结果，零 IoC 运行时消费。

///|
/// dict 族真实加载器入口包装：DictError → None（fail-closed）。
pub fn dict_corpus_model(text : String) -> @datadict.DictModel? {
  let model = @datadict.dict_model_from_yaml(text) catch { _ => return None }
  Some(model)
}

///|
/// yaml/yml 族语法良构解析入口包装：YamlError → None（fail-closed）。
pub fn yaml_corpus_value(text : String) -> @vae.Value? {
  let v = @yaml.yaml_to_value(text~) catch { _ => return None }
  Some(v)
}

///|
/// json 族语法良构解析入口包装：JsonCodecError → None（fail-closed）。
pub fn json_corpus_value(text : String) -> @vae.Value? {
  let v = @nsjson.value_from_json_text(text~) catch { _ => return None }
  Some(v)
}
