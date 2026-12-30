/// nop-compat runner — `dsl:xlang` adapter (WI6): the `.xrun` reject face
/// over the xpl loading channel (frozen driver contract
/// `nop-compat/suite/drivers/dsl/xlang.md`, suite v1.1.0).
///
/// Landing-layer decision (WI6 Phase-2 first day, coordinator ruling 3):
/// the reject face lands HERE, in the runner adapter layer, because
/// `xlang.validate` is the parity-WI1 adapter-dispatched driver action and
/// the execution loop (`adapter_exec.mbt`) already owns request reading,
/// comparison and envelope semantics (INV-WI1-E3 — this file reuses them,
/// it never reimplements a comparator). The XML scan reuses the existing
/// runner dependency `nop-serialization/xml` (same precedent as
/// `model_xml_corpus.mbt::xml_corpus_root`); the `nop-xpl` parse surface is
/// NOT wired because its `PUnsupportedTag` classification belongs to the
/// template-tag face, not the loading-channel validate face — no second
/// comparison/envelope implementation exists anywhere in this file.
///
/// Frozen contract envelope (both reject cases):
///   { "exitCode": 1, "files": [{ "file": <path>, "status": "FAIL" }],
///     "summary": "N of M file(s) failed." }
/// with the two deterministic error codes (mirrors `XLangErrors.java`,
/// Nop oracle @ cc59fa9ab0, probed 2026-12-30):
///   unknown root tag  -> nop.err.xlang.xpl.not-allow-unknown-tag
///   unknown tag attr  -> nop.err.xlang.xpl.unknown-tag-attr
///                        (allowedNames=[lang, args, returnType])
/// The envelope body never carries the error codes (frozen expected files
/// pin the exact shape; codes are asserted in the module contract vectors
/// on the verdict level). Legal `<c:script>` forms load-accept with
/// exitCode 0 (Nop probe: `[OK] good.xrun`, exit 0).
///
/// Evidence grades: `[V]` = probed against the Nop oracle jar (exit codes
/// captured 2026-12-30); `[S]` = Nop source anchor; `[U]` = unverified,
/// fail-loud without a claimed code (malformed XML: the Nop-side syntax
/// error code family was not probed — no code is invented here).
///
/// Capability boundary (unchanged): `xlang.evaluate` stays unsupported —
/// `supports` rejects it, so the execution loop maps it to
/// not-run(unsupported-backend); the support matrix keeps the
/// missing-capability note with gate=ISS-0054 (human approval pending).
/// This driver is a pure MoonBit loading capability; no Nop-side change.

///|
/// The frozen xrun loading-channel vocabulary (root tags) — the FULL
/// `InternalTagCompilers.java` `[S]` static-block registry (re-counted
/// against the Nop oracle @ cc59fa9ab0): 24 `c:*` tags (assign, ast,
/// break, check, choose, collect, continue, for, if, iif, import, include,
/// ignore, log, out, predicate, print, return, script, throw, try, unit,
/// var, while) plus 5 unconditional `macro:*` tags (var, gen, script, for,
/// if) = 29 entries — a root tag outside this table is the
/// not-allow-unknown-tag face. Root forms outside the probed corner
/// (c:script) accept without attribute adjudication — their per-tag
/// allowedNames were not probed (`[U]`).
pub fn xrun_root_tags() -> Array[String] {
  [
    "c:assign", "c:ast", "c:break", "c:check", "c:choose", "c:collect", "c:continue",
    "c:for", "c:iif", "c:if", "c:import", "c:include", "c:ignore", "c:log", "c:out",
    "c:predicate", "c:print", "c:return", "c:script", "c:throw", "c:try", "c:unit",
    "c:var", "c:while", "macro:for", "macro:gen", "macro:if", "macro:script", "macro:var",
  ]
}

///|
/// Frozen allowedNames for the `c:script` root. `[V]` Nop probe log
/// 「允许的属性为[lang, args, returnType]」 + `[S]` XplConstants
/// LANG_NAME/ARGS_NAME/RETURN_TYPE_NAME. `xmlns:*` declarations and
/// `xpl:*` control attributes are namespace/control vocabulary, not tag
/// attributes (probe: bad-attr.xrun carries xmlns:c/xmlns:x and fails only
/// on bogusAttr).
pub fn xrun_script_allowed_attrs() -> Array[String] {
  ["lang", "args", "returnType"]
}

///|
/// `[V]` deterministic reject-face error codes (XLangErrors.java anchors).
pub fn xrun_err_not_allow_unknown_tag() -> String {
  "nop.err.xlang.xpl.not-allow-unknown-tag"
}

///|
/// `[V]` second frozen reject-face error code (checks/README.md of
/// dsl:xlang#xrun-unknown-tag-attr-cli-gap).
pub fn xrun_err_unknown_tag_attr() -> String {
  "nop.err.xlang.xpl.unknown-tag-attr"
}

///|
fn string_starts_with(s : String, prefix : String) -> Bool {
  s.length() >= prefix.length() && s[0:prefix.length()] == prefix
}

///|
/// One per-file verdict. `error_code` is the deterministic `nop.err.*`
/// code for the probed reject faces; `None` on a FAIL = fail-loud whose
/// Nop-side code family was not probed (malformed XML — never an invented
/// code). `allowed_names` echoes the observed allowedNames text on the
/// unknown-tag-attr face.
pub(all) struct XrunFileVerdict {
  file : String
  ok : Bool
  error_code : String?
  allowed_names : String?
  detail : String?
}

///|
/// Adjudicate one `.xrun` file content (loading-channel validate semantics).
/// Well-formedness via `@xml.xnode_from_text`; root-tag and attribute
/// checks against the frozen vocabulary above.
pub fn xrun_validate_content(file : String, text : String) -> XrunFileVerdict {
  let root : @xml.XNode = @xml.xnode_from_text(text~) catch {
    e => {
      let why = match e {
        @xml.XmlError::XmlSyntax(msg, _, _) => msg
        @xml.XmlError::XmlUnsupported(msg, _, _) => msg
      }
      return {
        file,
        ok: false,
        error_code: None,
        allowed_names: None,
        detail: Some(
          "malformed xrun xml: \{why} [U: nop syntax-error code family unprobed]",
        ),
      }
    }
  }
  let tag = match root.tag() {
    Some(t) => t
    None =>
      return {
        file,
        ok: false,
        error_code: Some(xrun_err_not_allow_unknown_tag()),
        allowed_names: None,
        detail: Some("empty xrun document"),
      }
  }
  if !contains_string(xrun_root_tags(), tag) {
    return {
      file,
      ok: false,
      error_code: Some(xrun_err_not_allow_unknown_tag()),
      allowed_names: None,
      detail: Some("unknown root tag \{tag}"),
    }
  }
  if tag == "c:script" {
    match root.attrs() {
      Some(attrs) =>
        for name, _v in attrs {
          if string_starts_with(name, "xmlns") ||
            string_starts_with(name, "xpl:") {
            continue
          }
          if !contains_string(xrun_script_allowed_attrs(), name) {
            return {
              file,
              ok: false,
              error_code: Some(xrun_err_unknown_tag_attr()),
              allowed_names: Some("lang, args, returnType"),
              detail: Some("unknown attr \{name} on c:script"),
            }
          }
        }
      None => ()
    }
  }
  { file, ok: true, error_code: None, allowed_names: None, detail: None, }
}

///|
/// Frozen contract envelope builder: `{exitCode, files:[{file,status}],
/// summary}` — the exact shape pinned by both frozen expected files
/// (summary text form `N of M file(s) failed.` mirrors the probe record;
/// the acceptance form `All M file(s) passed.` is adapter-defined: no
/// frozen expected pins the pass summary).
pub fn xrun_validate_envelope(verdicts : Array[XrunFileVerdict]) -> Json {
  let mut failed = 0
  let files : Array[Json] = []
  for v in verdicts {
    if !v.ok {
      failed = failed + 1
    }
    let entry : Map[String, Json] = Map([])
    entry.set("file", Json::string(v.file))
    entry.set("status", Json::string(if v.ok { "OK" } else { "FAIL" }))
    files.push(Json::object(entry))
  }
  let obj : Map[String, Json] = Map([])
  obj.set("exitCode", Json::number(if failed > 0 { 1.0 } else { 0.0 }))
  obj.set("files", Json::array(files))
  let summary = if failed > 0 {
    "\{failed} of \{verdicts.length()} file(s) failed."
  } else {
    "All \{verdicts.length()} file(s) passed."
  }
  obj.set("summary", Json::string(summary))
  Json::object(obj)
}

///|
/// The `dsl:xlang` adapter (a declared suite contract — registerable per
/// INV-WI1-R1). `xlang.evaluate` is structurally unsupported (capability
/// note lives on the support-matrix surface entry, gate=ISS-0054).
pub(all) struct XrunValidateDriver {}

///|
pub fn xrun_validate_driver() -> XrunValidateDriver {
  XrunValidateDriver::{ }
}

///|
impl Driver for XrunValidateDriver with fn supports(
  _self : XrunValidateDriver,
  surface : String,
  feature : String,
  action : String,
) -> Bool {
  surface == "dsl" && feature == "xlang" && action == "xlang.validate"
}

///|
/// Execute the validate action over the files declared by `params.files`
/// (paths resolved against `DriverRequest.files`, which the execution loop
/// already read case-locally). An undeclared file path is a typed Err
/// (request-shape gap → not-run(host-unavailable) by the execution loop),
/// never a silent pass.
impl Driver for XrunValidateDriver with fn execute(
  _self : XrunValidateDriver,
  request : DriverRequest,
) -> Result[DriverOutput, String] {
  let listed : Array[String] = []
  match resolve_pointer(request.params, "/files") {
    Ok(Found(Json::Array(items))) =>
      for item in items {
        match item {
          Json::String(s) => listed.push(s)
          _ => return Err("params.files must be an array of file path strings")
        }
      }
    Ok(Found(_)) => return Err("params.files must be an array")
    _ => return Err("params.files is required by the xlang.validate contract")
  }
  let verdicts : Array[XrunFileVerdict] = []
  for path in listed {
    let text = match request.files.get(path) {
      Some(t) => t
      None =>
        return Err("xlang.validate: request has no content for file '\{path}'")
    }
    verdicts.push(xrun_validate_content(path, text))
  }
  Ok(DriverOutput::{
    status: None,
    body: xrun_validate_envelope(verdicts),
    raw: None,
  })
}
