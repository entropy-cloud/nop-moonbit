/// view / xml-model 语料加载底座入口（WI6 Phase 1）：良构 XML 解析包装。
/// 底座=已交付 entropy-cloud/nop-serialization/xml（XNode 良构解析，复用不
/// 重写）；XmlError → None（fail-closed，不降级 skip）。供 wbtest 全量加载面
/// 使用；放非测试文件以承载 moon.pkg 的 xml 依赖（runner 测试铁律不变：测试
/// 本体零宿主读取，语料生成归 tools/gen-model-xml-corpus.mjs）。

///|
/// 良构解析入口包装：XmlError → None（fail-closed）。
pub fn xml_corpus_root(text : String) -> @xml.XElem? {
  let root : @xml.XNode = @xml.xnode_from_text(text~) catch {
    @xml.XmlError::XmlSyntax(_, _, _) => return None
    @xml.XmlError::XmlUnsupported(_, _, _) => return None
  }
  match root {
    @xml.Elem(e) => Some(e)
    @xml.Text(_) => None
  }
}
