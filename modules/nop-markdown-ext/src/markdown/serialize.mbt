// Serialize emission rules (INV-MD6), mirrored from MathNodeRenderer.java
// render L26-37 against the pin commit 5b0e96ca, as pure text emission over
// the MathNode/MathBlock literal holders (Closed Adjudication (a); base
// classes host — MathNode extends CustomNode, MathBlock extends CustomBlock,
// projected as plain structs with the same literal field semantics).

///|

///|
/// MathNode.java literal holder (CustomNode base = host).
pub struct MathNodeLit {
  mut literal : String
}

///|
pub fn MathNodeLit::new(literal : String) -> MathNodeLit {
  { literal, }
}

///|

///|
/// setLiteral (MathNode.java) — keeps the mut field live in main code.
pub fn MathNodeLit::set_literal(self : MathNodeLit, literal : String) -> Unit {
  self.literal = literal
}

///|

///|
/// MathBlock.java literal holder (CustomBlock base = host).
pub struct MathBlockLit {
  mut literal : String
}

///|
pub fn MathBlockLit::new(literal : String) -> MathBlockLit {
  { literal, }
}

///|

///|
/// setLiteral (MathBlock.java) — keeps the mut field live in main code.
pub fn MathBlockLit::set_literal(self : MathBlockLit, literal : String) -> Unit {
  self.literal = literal
}

///|

///| Emission ops mirroring the MarkdownWriter calls: raw("$$"); line();

///| raw(literal); raw("$$"); block() for a MathBlock; raw("$"); raw(literal);

///| raw("$") for a MathNode. The writer carrier (MarkdownWriter) is host

///| (Closed Adjudication (b)) — the ORDER and CONTENT of the emission is the

///|
/// portable face.
#derive(Eq, Debug)
pub enum Emit {
  Raw(String)
  Line
  Block
}

///|

///|
/// render(Node node) L26-31, MathBlock branch L27-32.
pub fn render_math_block_emission(block : MathBlockLit) -> Array[Emit] {
  [
    Emit::Raw("$$"),
    Emit::Line,
    Emit::Raw(block.literal),
    Emit::Raw("$$"),
    Emit::Block,
  ]
}

///|

///|
/// renderMathNode L34-37.
pub fn render_math_node_emission(node : MathNodeLit) -> Array[Emit] {
  [Emit::Raw("$"), Emit::Raw(node.literal), Emit::Raw("$")]
}

///|

///| Text projection of an emission sequence over the literal holder:

///| Line -> "\n", Block -> "\n\n" (writer.line()/writer.block() carrier

///| projection — degradation declared in the module README; the writer

///| itself is host). render_emission_text(roundtrip) is the pure-text view

///|
/// shared by both faces.
pub fn render_emission_text(ops : Array[Emit]) -> String {
  let buf = StringBuilder()
  for op in ops {
    match op {
      Emit::Raw(s) => buf.write_string(s)
      Emit::Line => buf.write_string("\n")
      Emit::Block => buf.write_string("\n\n")
    }
  }
  buf.to_string()
}

///|

///|
/// Convenience: MathBlock text emission — "$$\n<literal>\n$$\n\n".
pub fn render_math_block_text(block : MathBlockLit) -> String {
  render_emission_text(render_math_block_emission(block))
}

///|

///|
/// Convenience: MathNode text emission — "$<literal>$".
pub fn render_math_node_text(node : MathNodeLit) -> String {
  render_emission_text(render_math_node_emission(node))
}
