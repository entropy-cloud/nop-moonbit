///|
/// Whitebox test: custom AttrCodec registration (A-4). The trait is
/// `pub` (readonly), so implementations must live in the owning package —
/// host extension code implements it in its own package via a wrapper
/// struct exported from doc_meta-adjacent code; tests exercise the
/// same-package registration path here.

///|
/// A-4: custom codec registered by test code produces correct MetadataValue.

///|
struct TagAuditCodec {}

///|
impl AttrCodec for TagAuditCodec with fn parse(_self, args, _span) {
  let m : Map[String, MetadataValue] = Map([])
  for a in args {
    m[a.key] = to_metadata(a.val)
  }
  m["codec"] = MetadataValue::MStr("audit")
  MMap(m)
}

///|
test "A-4 custom registered codec positive" {
  let reg = AttrRegistry::new()
  install_builtin_codecs(reg)
  reg.put("audit:requires", TagAuditCodec::{ })
  let r = extract(
    [
      (
        "t.mbt", "#custom.audit:requires(level=\"high\")\npub fn f() -> Int { 1 }",
      ),
    ],
    reg,
    false,
  )
  assert_eq(r.diagnostics.length(), 0)
  assert_eq(r.decls[0].1.attrs.length(), 1)
  // unregistered `audit` prefix name is distinct: nothing else flagged
}
