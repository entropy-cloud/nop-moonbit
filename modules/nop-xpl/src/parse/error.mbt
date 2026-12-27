///|
/// INV-P2 错误面（域 suberror——非上游 NopException 直移，错误码族 = 宿主
/// 面；三分类 + slot 面归一承载）。
#derive(Eq, Debug)
pub(all) suberror XplError {
  /// 语法面：XML 良构性 / 插值未闭合 / 表达式文本解析失败 / 标签属性校验。
  PSyntax(String)
  /// 不支持标签面：钉定内置面（Draft Review 约束③）之外的标签。
  PUnsupportedTag(String)
  /// 求值/执行面：表达式求值错误、循环目标非列表、step 为零等。
  PEval(String)
  /// slot 面：缺 slot 实现 / slotScope 名不匹配。
  PSlot(String)
}

///|
/// 错误文本归一面。
pub fn xpl_error_text(e : XplError) -> String {
  match e {
    PSyntax(m) => "xpl syntax error: " + m
    PUnsupportedTag(m) => "xpl unsupported tag: " + m
    PEval(m) => "xpl eval error: " + m
    PSlot(m) => "xpl slot error: " + m
  }
}

///|
/// Error 值域归一文本（XplError suberror 匹配；非本域错误原样 to_string）。
pub fn xpl_error_text_e(e : Error) -> String {
  match e {
    PSyntax(m) => "xpl syntax error: " + m
    PUnsupportedTag(m) => "xpl unsupported tag: " + m
    PEval(m) => "xpl eval error: " + m
    PSlot(m) => "xpl slot error: " + m
    _ => e.to_string()
  }
}

///|
fn xml_err_text(e : Error) -> String {
  "xml parse failed: " + e.to_string()
}
