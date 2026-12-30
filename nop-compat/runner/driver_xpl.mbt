/// nop-compat runner — `dsl:xpl` adapter (WI7): the `xpl.render` gen-channel
/// face over the `nop-xpl` module (frozen driver contract
/// `nop-compat/suite/drivers/dsl/xpl.md`, suite v1.1.0).
///
/// Landing-layer decision (WI7 Phase-2 first day, coordinator rulings 3/7):
/// the gen-channel semantics (template-dir loading, `.xgen`/`.xrun`
/// execution, byte-copy, `@` ignore, empty-output delete, c:include
/// resolution, html output-mode prolog) land in `modules/nop-xpl/src/gen`
/// (template semantics belong to the module face; a runner-side copy would
/// be a second semantics implementation). THIS file is the thin adapter
/// shell: request shaping (params.template / params.files / params.input /
/// params.pairs), scope injection (`-P` wins over `-i` — Nop probe
/// 2026-12-30 [V]), the frozen `{exitCode, errorCodes, outputs}` envelope
/// (driver §b) and the per-case error-code mapping rows of owner doc
/// §11.4 D-6 (ruling 6: a mapped code is emitted ONLY on its corresponding
/// real MoonBit failure class, never on success; each row anchors its
/// frozen case / probed reject face). Comparison semantics are REUSED from
/// the runner core (`json_normalized_excluding` via the execution loop) —
/// no comparator is reimplemented here.
///
/// Module dependency direction: nop-compat/runner → nop-xpl/gen (the
/// render face IS nop-xpl's; nop-xpl imports no nop-compat package).
///
/// Evidence grades: `[V]` = probed against the Nop oracle jar (2026-12-30,
/// all 4 frozen cases byte-exact against expected; owner doc §11.1);
/// `[S]` = Nop source anchor; `[U]` = unverified.
///
/// D-6 per-case mapping table (owner doc §11.4):
///   parse `PUnsupportedTag`                     -> nop.err.xlang.xpl.not-allow-unknown-tag
///      (frozen dsl:xpl#render-error-bad-template [V]; XLangErrors :473 [S])
///   eval `EBadCallTarget` (wrapped as PEval with the deterministic
///   "EBadCallTarget" prefix emitted by exec's XlangEvaluator)   -> nop.err.xlang.exec.scope-var-is-undefined
///      (frozen dsl:xpl#render-undefined-function [V]; XLangErrors :698 [S])
///   gen `.xrun` non-empty output                 -> nop.err.xlang.xpl.not-allow-output
///      (probed edges case [V] 2026-12-30)
///   every other failure class                    -> no code (fail-loud exit 1
///      + errorCodes [] [U]; the Nop code families were not probed — no
///      code is invented).

///|
/// The `dsl:xpl` adapter (a declared suite contract — registerable per
/// INV-WI1-R1).
pub(all) struct XplRenderDriver {}

///|
pub fn xpl_render_driver() -> XplRenderDriver {
  XplRenderDriver::{ }
}

///|
/// D-6a mapped observable code (frozen render-error-bad-template [V]).
pub fn xpl_err_not_allow_unknown_tag() -> String {
  "nop.err.xlang.xpl.not-allow-unknown-tag"
}

///|
/// D-6b mapped observable code (frozen render-undefined-function [V]).
pub fn xpl_err_scope_var_is_undefined() -> String {
  "nop.err.xlang.exec.scope-var-is-undefined"
}

///|
/// D-6c mapped observable code (probed `.xrun` text-output reject [V]).
pub fn xpl_err_not_allow_output() -> String {
  "nop.err.xlang.xpl.not-allow-output"
}

///|
fn string_has_prefix(s : String, prefix : String) -> Bool {
  s.length() >= prefix.length() && s[0:prefix.length()].to_owned() == prefix
}

///|
/// D-6 mapping (owner doc §11.4): GenError -> mapped observable code.
/// `None` = no mapped code (D-6d fail-loud; never an invented code).
fn mapped_error_code(e : @xplgen.GenError) -> String? {
  match e {
    @xplgen.GTemplate(_, @parse.XplError::PUnsupportedTag(_)) =>
      Some(xpl_err_not_allow_unknown_tag())
    @xplgen.GTemplate(_, @parse.XplError::PEval(msg)) =>
      if msg.contains("EBadCallTarget") {
        Some(xpl_err_scope_var_is_undefined())
      } else {
        None
      }
    @xplgen.GXrunOutput(_) => Some(xpl_err_not_allow_output())
    _ => None
  }
}

///|
/// Scope injection (`-i`/`-P` equivalent): `params.input` JSON object
/// entries first, then `params.pairs` string entries override (Nop
/// KernelCliGenCommand `-i` setLocalValues then `-P` setLocalValue —
/// later write wins; probe `who=from-pair` [V]). Non-object `input` is a
/// typed Err (request-shape gap), never a silent ignore.
fn build_scope_entries(
  params : Json,
) -> Result[Array[(String, @vae.Value)], String] {
  let entries : Array[(String, @vae.Value)] = []
  match resolve_pointer(params, "/input") {
    Ok(Found(Json::Object(m))) =>
      for k, v in m {
        entries.push((k, @vae.value_from_json(v)))
      }
    Ok(Found(Json::Null)) => ()
    Ok(Found(_)) => return Err("params.input must be a JSON object")
    _ => ()
  }
  match resolve_pointer(params, "/pairs") {
    Ok(Found(Json::Object(m))) =>
      for k, v in m {
        match v {
          Json::String(s) => entries.push((k, @vae.VStr(s)))
          _ => return Err("params.pairs values must be strings (gen -P form)")
        }
      }
    Ok(Found(Json::Null)) => ()
    Ok(Found(_)) => return Err("params.pairs must be a JSON object")
    _ => ()
  }
  Ok(entries)
}

///|
/// Frozen contract envelope (driver §b): `{exitCode, errorCodes, outputs}`
/// with outputs sorted by target-relative path (the gen face already walks
/// the template dir in lexicographic order) and `sha256` over the output
/// UTF-8 bytes (runner-core `sha256_hex` reuse — zero reimplementation).
pub fn xpl_render_envelope(
  failure : (@xplgen.GenError, String)?,
  outputs : Array[@xplgen.GenOutput],
  output_prefix : String,
) -> Json {
  let obj : Map[String, Json] = Map([])
  let codes : Array[Json] = []
  match failure {
    Some((e, _)) =>
      match mapped_error_code(e) {
        Some(c) => codes.push(Json::string(c))
        None => ()
      }
    None => ()
  }
  let outs : Array[Json] = []
  if failure is None {
    for o in outputs {
      let entry : Map[String, Json] = Map([])
      entry.set("file", Json::string("\{output_prefix}/\{o.file}"))
      entry.set("sha256", Json::string(sha256_hex(o.text)))
      entry.set("text", Json::string(o.text))
      outs.push(Json::object(entry))
    }
    obj.set("exitCode", Json::number(0.0))
  } else {
    // 失败形态：0 产物（冻结两个 reject case expected 面 [V]）。
    obj.set("exitCode", Json::number(1.0))
  }
  obj.set("errorCodes", Json::array(codes))
  obj.set("outputs", Json::array(outs))
  Json::object(obj)
}

///|
impl Driver for XplRenderDriver with fn supports(
  _self : XplRenderDriver,
  surface : String,
  feature : String,
  action : String,
) -> Bool {
  surface == "dsl" && feature == "xpl" && action == "xpl.render"
}

///|
impl Driver for XplRenderDriver with fn execute(
  _self : XplRenderDriver,
  request : DriverRequest,
) -> Result[DriverOutput, String] {
  // params.template: `<output-prefix>=/<tpl-dir>`（gen `-t` 形）；tpl-dir
  // 为 VFS 绝对路径形 `/tpl` → case 相对目录 `tpl`。
  let template = match resolve_pointer(request.params, "/template") {
    Ok(Found(Json::String(s))) => s
    Ok(Found(_)) => return Err("params.template must be a string")
    _ => return Err("params.template is required by the xpl.render contract")
  }
  let mut eq : Int32 = -1
  for i in 0..<template.length() {
    if eq < 0 && template.get_char(i) == Some('=') {
      eq = i
    }
  }
  if eq <= 0 {
    return Err("params.template must be '<prefix>=/<tpl-dir>'")
  }
  let prefix = template[0:eq].to_owned()
  let tpl_dir_abs = template[eq + 1:template.length()].to_owned()
  if !string_has_prefix(tpl_dir_abs, "/") {
    return Err("params.template dir must be a VFS-absolute path ('/...')")
  }
  let tpl_dir = tpl_dir_abs[1:tpl_dir_abs.length()].to_owned()
  let tpl_prefix = "\{tpl_dir}/"
  let tpl_files : Map[String, String] = Map([])
  match resolve_pointer(request.params, "/files") {
    Ok(Found(Json::Array(items))) =>
      for item in items {
        match item {
          Json::String(path) =>
            if string_has_prefix(path, tpl_prefix) {
              let key = path[tpl_prefix.length():path.length()].to_owned()
              let text = match request.files.get(path) {
                Some(t) => t
                None =>
                  return Err(
                    "xpl.render: request has no content for file '\{path}'",
                  )
              }
              tpl_files[key] = text
            }
          // 非 tpl 前缀文件（模型 entry 等）= gen 第一参数承载面（D-8：
          // codeGenModel 不注入），内容不入模板目录。
          _ => return Err("params.files must be an array of file path strings")
        }
      }
    Ok(Found(_)) => return Err("params.files must be an array")
    _ => return Err("params.files is required by the xpl.render contract")
  }
  let entries = match build_scope_entries(request.params) {
    Ok(es) => es
    Err(e) => return Err(e)
  }
  let scope = @xplexec.Scope::root(entries~)
  match @xplgen.render_gen_dir(tpl_files, scope) {
    Ok(outputs) =>
      Ok(DriverOutput::{
        status: Some(0),
        body: xpl_render_envelope(None, outputs, prefix),
        raw: None,
      })
    Err((_, e)) =>
      Ok(DriverOutput::{
        status: Some(1),
        body: xpl_render_envelope(Some((e, "")), [], prefix),
        raw: None,
      })
  }
}
