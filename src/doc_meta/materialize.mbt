///|
/// `#custom.reflect` delta materialization as a pure text model (spec §4.2).
/// Fail-fast conflicts (INV-R5 alignment): a baseline/duplicate key conflict
/// (same member key twice) and a first-delta-slot conflict (more than one
/// entry claiming the `after:`-less first delta position) both fail
/// generation with EBadAttr instead of emitting a file.

///|
pub(all) struct ReflectEntry {
  key : String
  granularity : String
  access : String?
  span : @doc_lexer.Span
  first_delta : Bool
}

///|
/// Render `<module>.docmeta.delta.reflect.yaml` text from reflect entries.
/// Pure function; the CLI shell only writes the returned string to disk.

///|
pub fn render_delta(
  module_name : String,
  entries : Array[ReflectEntry],
) -> String raise DocMetaError {
  // key conflict: same member key written twice
  let seen : Map[String, Unit] = Map([])
  for e in entries {
    if seen.contains(e.key) {
      raise EBadAttr(
        name="reflect",
        span=e.span,
        reason="key conflict: member `\{e.key}` materialized twice (same key only allowed once)",
      )
    }
    seen[e.key] = ()
  }
  // first-delta-slot conflict: first `after:`-less delta position is unique
  let mut first_claims = 0
  for e in entries {
    if e.first_delta {
      first_claims += 1
    }
  }
  if first_claims > 1 {
    let span : @doc_lexer.Span = if entries.length() > 1 {
      entries[1].span
    } else if entries.length() > 0 {
      entries[0].span
    } else {
      { start_line: 0, start_col: 0, end_line: 0, end_col: 0, }
    }
    raise EBadAttr(
      name="reflect",
      span~,
      reason="first-delta slot conflict: \{first_claims} entries claim the after:-less first delta position; write a hand delta with after: or drop the duplicate",
    )
  }
  let sb = StringBuilder()
  sb.write_string("# GENERATED — DO NOT EDIT\n")
  sb.write_string("# docmeta reflect delta for module \{module_name}\n")
  sb.write_string("module: \{module_name}\n")
  sb.write_string("delta:\n")
  for e in entries {
    sb.write_string("  - key: \{e.key}\n")
    sb.write_string("    granularity: \{e.granularity}\n")
    match e.access {
      Some(ac) => sb.write_string("    access: \{ac}\n")
      None => ()
    }
  }
  sb.to_string()
}

///|
/// Schema validation of a rendered delta (A-6: the yaml passes the extractor's
/// own schema check). Minimal structural check on the generated text model.

///|
pub fn validate_delta(text : String) -> Bool {
  text.has_prefix("# GENERATED — DO NOT EDIT") &&
  text.contains("module: ") &&
  text.contains("delta:")
}

///|
/// Feature inventory entry (A-6 stable-sorted stdout report).

///|
pub(all) struct FeatureEntry {
  path : String
  decl : String
  id : String
  owner : String
  since : String
  notes : String
}
