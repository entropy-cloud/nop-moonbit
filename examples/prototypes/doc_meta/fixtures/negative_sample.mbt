/// docmeta fixtures — negative sample (diagnostics demo).
/// This file intentionally produces structured diagnostics:
/// EUnknownTag (self-made @tag), EOrphanDoc, ESignatureMismatch,
/// and EBadAttr (reflect on a non-pub member).
///|
/// This doc block floats: the first non-comment token after the blank
/// line is not a declaration head, so it is an orphan doc.

orphan_marker + 1

///|
/// Hidden state must not be reflected (pub-only violation).
#custom.reflect(granularity="props")
priv struct HiddenState {
  secret : String
}

///|
/// Uses a self-made narrative tag and a mismatched @param name.
///
/// @mood happy
/// @param wrongname 不存在于签名中的参数名
pub fn report(level : Int) -> Int {
  level
}
