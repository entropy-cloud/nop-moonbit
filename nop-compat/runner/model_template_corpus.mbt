/// nop-compat runner — WI15 template/gen/script eight-family load-face
/// wrappers (plan
/// docs/plans/nop-model-compat/2026-12-31-12500-wi15-model-template-gen-script-families-plan.md).
///
/// 外部可观察加载/解析面包装（WI14 model_config_corpus.mbt 先例形）：底座复用
/// 不重写，零生产代码改动（additive wbtest 消费）：
/// - xpl 族 = 既有真实加载器 entropy-cloud/nop-xpl/parse parse_model_text
///   （XplError fail-closed；OQ2 采样后钉定：xtask 6 项 src 均为 `<c:unit>` /
///   `<c:script>` 形 XPL 文档，同面消费）。
/// - xlib 族 = 既有真实加载器 entropy-cloud/nop-xpl/parse parse_xlib_text
///   （XplError fail-closed）。
/// - xgen / xrun 族 = 既有模板目录渲染面 entropy-cloud/nop-xpl/gen
///   render_gen_dir（OQ1 预裁 render 产物对账形态：模板 sha256 由语料生成器
///   钉定 + 产物 count/形态守卫；单文件目录 + 根作用域最小真实面）。
///   `.xrun` 非空产物 = not-allow-output 显式拒绝 [V]（GXrunOutput）。
/// - flux / prompt 族 = entropy-cloud/nop-serialization/yaml yaml_to_value
///   声明子集良构解析（YamlError fail-closed；复用 model_config_corpus.mbt
///   yaml_corpus_value 包装，不重写）。OQ3：yaml 方言负锚 = 唯一 carrier
///   子集（WI14 OQ5 先例）。
/// - xjs 族：无专用加载器（端口内零 JS 解析底座），外部可观察文本面 =
///   verbatim 嵌入 + sha256 保真 + 良构形状分布锚（见 wbtest 执行期实测锚；
///   OQ2 采样钉定：全 231 src 件 `.lib.xjs` 非空，225 件含 `@x:gen-extends`
///   生成标记）。xjs 求值/执行语义 OUT → nop-dsl-compat WI8（不回吞）。
///
/// OUT 边界（计划 Phase 1/2 Decision 钉死）：xpl 模板/表达式求值面 = 内核/dsl
/// 既有承载；xjs/xrun `eval` 语义归 nop-dsl-compat WI8——本面只承载良构解析
/// / 声明面 / 渲染产物形，零求值运行时消费。
/// 构建副本（xpl 95 / xgen 140 / xlib 85 / xjs 230 / xrun 31 / xtask 3 /
/// flux 14 / prompt 74）= registered carrier parity-wi4：只登记计数
/// （EXPECTED_*_BUILD_COUNT + 处置表行三方恒等），不做加载断言。
/// 放非测试文件以承载 moon.pkg 依赖（runner 测试铁律不变：测试本体零宿主
/// 读取，语料生成归 tools/gen-model-xml-corpus.mjs）。

///|
/// xpl 族真实加载器入口包装：XplError → None（fail-closed）。
pub fn xpl_corpus_model(text : String) -> @xplast.XplModel? {
  let model = @parse.parse_model_text(text~) catch { _ => return None }
  Some(model)
}

///|
/// xlib 族真实加载器入口包装：XplError → None（fail-closed）。
pub fn xlib_corpus_lib(text : String) -> @parse.TagLib? {
  let lib = @parse.parse_xlib_text(text~) catch { _ => return None }
  Some(lib)
}

///|
/// gen 通道渲染面单文件探针结果（OQ1 render 产物对账形态：产物 count +
/// 错误归类外部可观察）。
#derive(Eq, Debug)
pub(all) struct GenCorpusRender {
  /// 模板文件名（目录内名）。
  file : String
  /// 渲染成功（Ok 通道）。
  ok : Bool
  /// 错误归类：ok 时为 ""；否则 "syntax" / "unsupported-tag" / "eval" /
  /// "slot" / "include" / "gxrun-output"。
  err_kind : String
  /// 产物条数（Ok 通道 = outputs.length()；Err 通道 = 0）。
  output_count : Int32
  /// 逐字节复制件条数（Ok 通道；单文件面 = 非模板时 1，模板时 0）。
  copied_count : Int32
}

///|
fn gen_corpus_err_kind(e : @xplgen.GenError) -> String {
  match e {
    @xplgen.GTemplate(_, @parse.XplError::PSyntax(_)) => "syntax"
    @xplgen.GTemplate(_, @parse.XplError::PUnsupportedTag(_)) =>
      "unsupported-tag"
    @xplgen.GTemplate(_, @parse.XplError::PEval(_)) => "eval"
    @xplgen.GTemplate(_, @parse.XplError::PSlot(_)) => "slot"
    @xplgen.GInclude(_, _) => "include"
    @xplgen.GXrunOutput(_) => "gxrun-output"
  }
}

///|
fn gen_corpus_render_one(name : String, text : String) -> GenCorpusRender {
  let files : Map[String, String] = Map::from_array([(name, text)])
  let scope = @xplexec.Scope::root()
  match @xplgen.render_gen_dir(files, scope) {
    Ok(outputs) => {
      let mut copied = 0
      for o in outputs {
        if o.copied {
          copied = copied + 1
        }
      }
      {
        file: name,
        ok: true,
        err_kind: "",
        output_count: outputs.length(),
        copied_count: copied,
      }
    }
    Err((_, e)) =>
      {
        file: name,
        ok: false,
        err_kind: gen_corpus_err_kind(e),
        output_count: 0,
        copied_count: 0,
      }
  }
}

///|
/// xgen 族模板目录渲染面探针（单 `.xgen` 文件目录 + 根作用域；GenError
/// 归类外部可观察，不降级 skip）。
pub fn xgen_corpus_render(text : String) -> GenCorpusRender {
  gen_corpus_render_one("tpl.xgen", text)
}

///|
/// xrun 族模板目录渲染面探针（单 `.xrun` 文件目录 + 根作用域；`.xrun` 非空
/// 产物 = not-allow-output 显式拒绝 [V] → err_kind "gxrun-output"）。
pub fn xrun_corpus_render(text : String) -> GenCorpusRender {
  gen_corpus_render_one("tpl.xrun", text)
}
