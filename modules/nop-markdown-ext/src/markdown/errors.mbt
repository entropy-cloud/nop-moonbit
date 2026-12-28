// MarkdownError face (INV-MD7). The portable upstream face has no failure
// path: normalizeMathNode PRESERVES an unpaired '$' (upstream fix comments
// L180/L188) rather than raising. EFenceOverIndent is the typed-rejection
// projection of MathBlockParser.Factory.tryStart's
// indent >= Parsing.CODE_BLOCK_INDENT guard (upstream returns
// BlockStart.none() — a non-start, modeled as a typed rejection so callers
// can distinguish "guarded out" from "not a fence").

///|
#derive(Eq, Debug)
pub enum MarkdownError {
  EFenceOverIndent
}
