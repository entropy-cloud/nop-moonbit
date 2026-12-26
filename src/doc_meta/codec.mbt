///|
/// AttrCodec trait + AttrRegistry (INV-D4: explicit registration replaces
/// reflection). Trait objects are `&AttrCodec`; calls are qualified
/// `AttrCodec::parse(...)` (toolchain probe _tmp/docmeta_probe).

///|
pub trait AttrCodec {
  fn parse(Self, Array[@doc_ast.AttrArg], @doc_lexer.Span) -> MetadataValue raise DocMetaError
}

///|
pub struct AttrRegistry {
  codecs : Map[String, &AttrCodec]
}

///|
pub fn AttrRegistry::new() -> AttrRegistry {
  { codecs: Map([]), }
}

///|
pub fn AttrRegistry::put(
  self : AttrRegistry,
  name : String,
  codec : &AttrCodec,
) -> Unit {
  self.codecs[name] = codec
}

///|
pub fn AttrRegistry::get(self : AttrRegistry, name : String) -> &AttrCodec? {
  self.codecs.get(name)
}

///|
/// Install the builtin codecs shipped with the extractor.

///|
pub fn install_builtin_codecs(reg : AttrRegistry) -> Unit {
  reg.put("feature", FeatureCodec::{ })
  reg.put("reflect", ReflectCodec::{ })
}

///|
/// Builtin codec `#custom.feature` → MMap{ id, owner?, since?, notes? };
/// `id` is required; unknown keys are rejected (EBadAttr).

///|
pub(all) struct FeatureCodec {}

///|
impl AttrCodec for FeatureCodec with fn parse(_self, args, span) {
  let m : Map[String, MetadataValue] = Map([])
  for a in args {
    let known = a.key == "id" ||
      a.key == "owner" ||
      a.key == "since" ||
      a.key == "notes"
    if !known {
      raise EBadAttr(
        name="feature",
        span~,
        reason="unknown key `\{a.key}` (allowed: id, owner, since, notes)",
      )
    }
    m[a.key] = to_metadata(a.val)
  }
  match m.get("id") {
    Some(MStr(_)) => ()
    _ =>
      raise EBadAttr(
        name="feature",
        span~,
        reason="required key `id` missing or not a string",
      )
  }
  MMap(m)
}

///|
/// Builtin codec `#custom.reflect` → MMap{ granularity, members? }.
/// Schema subset is hardcoded (spec §4.2): granularity ∈ props | full;
/// under props, `access` may only be `read`; write/read_write, methods,
/// constructor/inject, functions parameters are outside the attribute
/// grammar and rejected with EBadAttr.

///|
pub(all) struct ReflectCodec {}

///|
impl AttrCodec for ReflectCodec with fn parse(_self, args, span) {
  let m : Map[String, MetadataValue] = Map([])
  let mut granularity = ""
  for a in args {
    let known = a.key == "granularity" ||
      a.key == "members" ||
      a.key == "access"
    if !known {
      raise EBadAttr(
        name="reflect",
        span~,
        reason="key `\{a.key}` is outside the reflect attribute subset (granularity, members, access)",
      )
    }
    if a.key == "granularity" {
      match to_metadata(a.val) {
        MStr(g) =>
          if g == "props" || g == "full" {
            granularity = g
          } else {
            raise EBadAttr(
              name="reflect",
              span~,
              reason="granularity must be props|full, got `\{g}`",
            )
          }
        _ =>
          raise EBadAttr(
            name="reflect",
            span~,
            reason="granularity must be a string",
          )
      }
    }
    m[a.key] = to_metadata(a.val)
  }
  if granularity == "" {
    raise EBadAttr(
      name="reflect",
      span~,
      reason="required key `granularity` (props|full) missing",
    )
  }
  match m.get("access") {
    Some(MStr(ac)) => {
      if granularity != "props" {
        raise EBadAttr(
          name="reflect",
          span~,
          reason="access is only valid under granularity=props",
        )
      }
      if ac != "read" {
        raise EBadAttr(
          name="reflect",
          span~,
          reason="props access only supports read, got `\{ac}` (write/read_write stay in reflect yaml)",
        )
      }
    }
    Some(_) =>
      raise EBadAttr(
        name="reflect",
        span~,
        reason="access must be the string read",
      )
    None => ()
  }
  MMap(m)
}
