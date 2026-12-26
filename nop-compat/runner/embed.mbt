/// nop-compat runner core — embed-table loading + validation (owner §7).
///
/// The embed doctrine: to avoid runtime filesystem access on wasm/js, the
/// suite corpus is compiled into a generated table (`EmbedTable`, emitted by
/// `nop-compat/tools/embed-suite.mjs`). The table carries the suiteDigest
/// and per-case IDs; the runner validates the internal consistency of the
/// table before trusting it — a mismatch is a runner error report, never a
/// silent pass. Generated tables are never hand-edited.

///|
pub(all) struct EmbedFile {
  path : String
  content : String
}

///|
pub(all) struct EmbedTable {
  suite_digest : String
  case_ids : Array[String]
  files : Array[EmbedFile]
}

///|
/// Validate a generated embed table:
/// - suiteDigest must be 64 lowercase hex chars;
/// - case ids must match the frozen id shape and be unique;
/// - file paths must be safe suite-relative paths, unique and in
///   lexicographic order (the deterministic generator order);
/// - every declared case id must have its `cases/<surface>/<feature>/
///   <scenario>/case.json` present in the table.
/// Any violation is Err — callers turn it into an `error` report.

///|
/// Codepoint-lexicographic string order (the deterministic generator order
/// for embed tables; MoonBit's built-in String comparison is not byte order).
fn lex_less(a : String, b : String) -> Bool {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  for i in 0..<n {
    let ca = match a.get_char(i) {
      Some(c) => c.to_int()
      None => 0
    }
    let cb = match b.get_char(i) {
      Some(c) => c.to_int()
      None => 0
    }
    if ca < cb {
      return true
    }
    if ca > cb {
      return false
    }
  }
  a.length() < b.length()
}

///|
pub fn validate_embed_table(table : EmbedTable) -> Result[Unit, String] {
  if !valid_hex64(table.suite_digest) {
    return Err(
      "embed table suiteDigest '\{table.suite_digest}' must be 64 lowercase hex characters",
    )
  }
  let seen_ids : Array[String] = []
  for id in table.case_ids {
    if contains_string(seen_ids, id) {
      return Err("embed table declares duplicate case id '\{id}'")
    }
    match decompose_case_id(id) {
      Ok((surface, feature, scenario)) => {
        seen_ids.push(id)
        let manifest_path = "cases/\{surface}/\{feature}/\{scenario}/case.json"
        let mut found = false
        for f in table.files {
          if f.path == manifest_path {
            found = true
            break
          }
        }
        if !found {
          return Err(
            "embed table has no '\{manifest_path}' for declared case id '\{id}'",
          )
        }
      }
      Err(e) => return Err("embed table case id: \{e}")
    }
  }
  let mut prev : String? = None
  for i, f in table.files {
    if !safe_rel_path(f.path) {
      return Err(
        "embed table file path '\{f.path}' is not a safe suite-relative path",
      )
    }
    match prev {
      Some(p) =>
        if !lex_less(p, f.path) {
          return Err(
            "embed table files[\{i}] path '\{f.path}' breaks the deterministic lexicographic order (previous '\{p}')",
          )
        }
      None => ()
    }
    prev = Some(f.path)
  }
  let seen_paths : Array[String] = []
  for f in table.files {
    if contains_string(seen_paths, f.path) {
      return Err("embed table has duplicate file path '\{f.path}'")
    }
    seen_paths.push(f.path)
  }
  Ok(())
}

///|
/// Read one suite file from an embed table through the shared FsReader
/// interface (the embed-mode entry point used by step execution).
pub fn embed_read(table : EmbedTable, path : String) -> Result[String, String] {
  FsReader::read_file(embed_reader_of(table), path)
}
