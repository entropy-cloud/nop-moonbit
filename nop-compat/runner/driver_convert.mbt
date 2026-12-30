/// nop-compat runner — `cli:convert` adapter (WI9): the `cli.convert`
/// convert-channel face over the `nop-record/src/convert` +
/// `nop-datav/src/dict` execution faces (frozen driver contract
/// `nop-compat/suite/drivers/cli/convert.md`, suite v1.1.0).
///
/// Landing-layer decision (WI9 Phase-2 first day, coordinator rulings +
/// owner doc §8): the convert-channel semantics (ordered XML parse,
/// lexeme-faithful YAML/XML emission, GenReverseMappings post-extends
/// face, scoped YAML subset, dict emit, fileType registry, the literal
/// FQCN unsupported-transformation reject) land in the family modules —
/// a runner-side copy would be a second semantics implementation. THIS
/// file is the thin adapter shell: request shaping (entry file from
/// request.files / params.entry, params.to), family routing
/// (dict.yaml → nop-datav dict face, else nop-record convert face), and
/// the frozen `{exitCode, errorMessage, errorCodes, outputs}` envelope
/// (driver §b, outputs sorted by file, `sha256` over UTF-8 bytes via the
/// runner-core `sha256_hex` reuse; binary-output `text: null` contract
/// reserved — no binary face exists in the frozen family). Comparison
/// semantics are REUSED from the runner core (`json_normalized_excluding`
/// via the execution loop) — no comparator is reimplemented here.
///
/// D-17 error mapping (owner doc §8.3): the ONLY pinned error text is the
/// literal FQCN line `java.lang.IllegalArgumentException: unsupported
/// transformation from <from> to <to>` — external-observable envelope
/// parity, NOT a Java exception semantics claim. Parse failures outside
/// the pinned reject face emit exit 1 + errorMessage null + errorCodes []
/// (deterministic MoonBit-side reject; never an invented FQCN) [U].
/// cli surface stays not-run(missing-capability): convert is executable
/// via this adapter; db-migration (173 cases) belongs to the
/// nop-db-schema-compat carrier — support-matrix.json cli note carries
/// the WI9 wording.
///
/// Evidence grades: `[V]` = frozen 4-case family byte-exact (owner doc
/// §8.1); `[S]` = Nop source anchors (KernelCliConvertCommand /
/// StringHelper.fileType / register-model.xml / CollectXmlHandler /
/// record-mapping-gen.xlib / dict.register-model.xml); `[U]` = unverified.

///|
/// The `cli:convert` adapter (a declared suite contract — registerable
/// per INV-WI1-R1).
pub(all) struct ConvertDriver {}

///|
pub fn convert_driver() -> ConvertDriver {
  ConvertDriver::{ }
}

///|
fn string_ends_with_convert(s : String, suffix : String) -> Bool {
  s.length() >= suffix.length() &&
  s[s.length() - suffix.length():s.length()].to_owned() == suffix
}

///|
/// Resolve the entry file: `params.entry` (explicit contract form) or the
/// single entry in request.files (the frozen case shape — one input file
/// per convert step). Ambiguity is a typed Err, never a silent pick.
fn resolve_entry(request : DriverRequest) -> Result[(String, String), String] {
  match resolve_pointer(request.params, "/entry") {
    Ok(Found(Json::String(entry))) =>
      match request.files.get(entry) {
        Some(text) => return Ok((entry, text))
        None => {
          for k, v in request.files {
            if string_ends_with_convert(k, "/" + entry) {
              return Ok((k, v))
            }
          }
          return Err("cli.convert: request has no content for entry '\{entry}'")
        }
      }
    Ok(Found(Json::Null)) => ()
    Ok(Found(_)) => return Err("cli.convert: params.entry must be a string")
    _ => ()
  }
  if request.files.length() == 1 {
    for k, v in request.files {
      return Ok((k, v))
    }
  }
  Err(
    "cli.convert: entry file is ambiguous — declare params.entry or pass exactly one input file",
  )
}

///|
/// Frozen contract envelope (driver §b): `{exitCode, errorMessage,
/// errorCodes, outputs:[{file, sha256, text}]}`.
fn convert_envelope(
  exit_code : Int32,
  error_message : String?,
  outputs : Array[(String, String)],
) -> Json {
  let obj : Map[String, Json] = Map([])
  obj.set("exitCode", Json::number(exit_code.to_double()))
  match error_message {
    Some(m) => obj.set("errorMessage", Json::string(m))
    None => obj.set("errorMessage", Json::null())
  }
  // errorCodes: the convert channel pins nop.err.* codes only via
  // error-code checks; the frozen family carries none — empty array
  // (fail-loud classes never emit an invented code).
  obj.set("errorCodes", Json::array([]))
  let sorted : Array[(String, String)] = []
  for o in outputs {
    sorted.push(o)
  }
  // outputs sorted by target-relative path (driver §b)
  for i in 0..<sorted.length() {
    for j in 0..<(sorted.length() - 1 - i) {
      if sorted[j].0 > sorted[j + 1].0 {
        let tmp = sorted[j]
        sorted[j] = sorted[j + 1]
        sorted[j + 1] = tmp
      }
    }
  }
  let outs : Array[Json] = []
  for o in sorted {
    let entry : Map[String, Json] = Map([])
    entry.set("file", Json::string(o.0))
    entry.set("sha256", Json::string(sha256_hex(o.1)))
    entry.set("text", Json::string(o.1))
    outs.push(Json::object(entry))
  }
  obj.set("outputs", Json::array(outs))
  Json::object(obj)
}

///|
impl Driver for ConvertDriver with fn supports(
  _self : ConvertDriver,
  surface : String,
  feature : String,
  action : String,
) -> Bool {
  surface == "cli" && feature == "convert" && action == "cli.convert"
}

///|
impl Driver for ConvertDriver with fn execute(
  _self : ConvertDriver,
  request : DriverRequest,
) -> Result[DriverOutput, String] {
  let to = match resolve_pointer(request.params, "/to") {
    Ok(Found(Json::String(s))) => s
    Ok(Found(_)) => return Err("cli.convert: params.to must be a string")
    _ =>
      return Err("cli.convert: params.to is required by the convert contract")
  }
  let (entry, input) = match resolve_entry(request) {
    Ok(r) => r
    Err(e) => return Err(e)
  }
  let from_type = @recordconvert.convert_file_type(entry)
  // family routing (first-day landing adjudication): the dict family is
  // nop-datav's face, everything else (record-mappings/xdef) is
  // nop-record's — neither module imports the other.
  if from_type == "dict.yaml" {
    let dict_out : Result[String, ConvertDriverError] = Ok(
      run_dict_convert(entry, input, to),
    ) catch {
      e => Err(e)
    }
    match dict_out {
      Ok(text) =>
        return Ok(DriverOutput::{
          status: Some(0),
          body: convert_envelope(0, None, [(to, text)]),
          raw: None,
        })
      Err(RDict(@datadict.DUnsupportedTransformation(from, to_t))) =>
        return Ok(DriverOutput::{
          status: Some(1),
          body: convert_envelope(
            1,
            Some(@recordconvert.unsupported_transformation_message(from, to_t)),
            [],
          ),
          raw: None,
        })
      Err(_) =>
        return Ok(DriverOutput::{
          status: Some(1),
          body: convert_envelope(1, None, []),
          raw: None,
        })
    }
  }
  let rec_out : Result[@recordconvert.ConvertSuccess, ConvertDriverError] = Ok(
    run_record_convert(entry, input, to),
  ) catch {
    e => Err(e)
  }
  match rec_out {
    Ok(out) =>
      Ok(DriverOutput::{
        status: Some(0),
        body: convert_envelope(0, None, [(out.file, out.text)]),
        raw: None,
      })
    Err(RConvert(@recordconvert.CUnsupportedTransformation(from, to_t))) =>
      Ok(DriverOutput::{
        status: Some(1),
        body: convert_envelope(
          1,
          Some(@recordconvert.unsupported_transformation_message(from, to_t)),
          [],
        ),
        raw: None,
      })
    Err(_) =>
      Ok(DriverOutput::{
        status: Some(1),
        body: convert_envelope(1, None, []),
        raw: None,
      })
  }
}

///|
/// Raising-block capture (moonc removed `try?`): run a raising closure
/// and yield the error if any.
pub(all) suberror ConvertDriverError {
  DDriverError(String)
  RDict(@datadict.DictError)
  RConvert(@recordconvert.ConvertError)
}

///|
fn run_dict_convert(
  entry : String,
  input : String,
  to : String,
) -> String raise ConvertDriverError {
  @datadict.dict_convert_entry(entry, input, to) catch {
    e => raise RDict(e)
  }
}

///|
fn run_record_convert(
  entry : String,
  input : String,
  to : String,
) -> @recordconvert.ConvertSuccess raise ConvertDriverError {
  @recordconvert.convert_entry(entry, input, to) catch {
    e => raise RConvert(e)
  }
}
