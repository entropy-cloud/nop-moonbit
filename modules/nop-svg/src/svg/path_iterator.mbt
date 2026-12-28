// ISVGPathIterator (upstream model/ISVGPathIterator.java, 104L) projected as
// a callback-closure trait. Upstream deliberately does NOT extend
// java.awt.geom.PathIterator (L30 javadoc) — the port keeps that decision:
// the SEG_* constants mirror PathIterator values, SEG_ARCTO = 4321, and the
// iterator face is a plain trait (no AWT binding).

///|
pub const SEG_MOVETO = 0

///|
pub const SEG_LINETO = 1

///|
pub const SEG_QUADTO = 2

///|
pub const SEG_CUBICTO = 3

///|
pub const SEG_CLOSE = 4

///|
pub const SEG_ARCTO = 4321

///|
pub const WIND_EVEN_ODD = 0

///|
pub const WIND_NON_ZERO = 1

///|
/// ISVGPathIterator face: currentSegment(coords) writes the segment
/// parameters into the caller array (arcto needs length >= 7) and returns the
/// segment type.
pub(open) trait SvgPathIterator {
  fn get_winding_rule(self : Self) -> Int32
  fn is_done(self : Self) -> Bool
  fn next(self : Self) -> Unit
  fn current_segment(self : Self, coords : Array[Double]) -> Int32
}

///|
/// Iterator over SvgPathData (GeneralPath winding = WIND_NON_ZERO).
pub struct PathDataIterator {
  segs : Array[PathSeg]
  mut idx : Int32
  /// last moveto point (fill for the CLOSE segment coords).
  mut mx : Double
  mut my : Double
}

///|
pub fn PathDataIterator::make(data : SvgPathData) -> PathDataIterator {
  { segs: data.segs(), idx: 0, mx: 0.0, my: 0.0, }
}

///|
pub impl SvgPathIterator for PathDataIterator with fn get_winding_rule(_self) {
  WIND_NON_ZERO
}

///|
pub impl SvgPathIterator for PathDataIterator with fn is_done(self) {
  self.idx >= self.segs.length()
}

///|
pub impl SvgPathIterator for PathDataIterator with fn next(self) {
  self.idx = self.idx + 1
}

///|
pub impl SvgPathIterator for PathDataIterator with fn current_segment(
  self,
  coords,
) {
  let seg = self.segs[self.idx]
  coords.clear()
  match seg {
    MoveTo(x~, y~) => {
      self.mx = x
      self.my = y
      coords.push(x)
      coords.push(y)
      SEG_MOVETO
    }
    LineTo(x~, y~) => {
      coords.push(x)
      coords.push(y)
      SEG_LINETO
    }
    QuadTo(x1~, y1~, x~, y~) => {
      coords.push(x1)
      coords.push(y1)
      coords.push(x)
      coords.push(y)
      SEG_QUADTO
    }
    CubicTo(x1~, y1~, x2~, y2~, x~, y~) => {
      coords.push(x1)
      coords.push(y1)
      coords.push(x2)
      coords.push(y2)
      coords.push(x)
      coords.push(y)
      SEG_CUBICTO
    }
    ArcTo(rx~, ry~, angle~, large_arc~, sweep~, x~, y~) => {
      coords.push(rx)
      coords.push(ry)
      coords.push(angle)
      coords.push(if large_arc { 1.0 } else { 0.0 })
      coords.push(if sweep { 1.0 } else { 0.0 })
      coords.push(x)
      coords.push(y)
      SEG_ARCTO
    }
    Close => {
      coords.push(self.mx)
      coords.push(self.my)
      SEG_CLOSE
    }
  }
}

///|
/// Collect every segment through the iterator face (callback closure
/// collection — the roundtrip test path).
pub fn collect_segments(
  it : &SvgPathIterator,
  visit : (Int32, Array[Double]) -> Unit,
) -> Unit {
  let coords : Array[Double] = []
  while !it.is_done() {
    let seg = it.current_segment(coords)
    visit(seg, coords)
    it.next()
  }
}

///|
/// SVGPath.toSVGString form rebuilt from path data (M x,y L x,y Q ... C ...
/// A rx ry ang laf sf x y Z; the ISVGPathIterator SEG_ARCTO 7-value form).
pub fn SvgPathData::to_svg_string(self : SvgPathData) -> String {
  let mut buf = ""
  for seg in self.segs() {
    match seg {
      MoveTo(x~, y~) => buf = buf + "M" + x.to_string() + "," + y.to_string()
      LineTo(x~, y~) => buf = buf + "L" + x.to_string() + "," + y.to_string()
      QuadTo(x1~, y1~, x~, y~) =>
        buf = buf +
          "Q" +
          x1.to_string() +
          "," +
          y1.to_string() +
          " " +
          x.to_string() +
          "," +
          y.to_string()
      CubicTo(x1~, y1~, x2~, y2~, x~, y~) =>
        buf = buf +
          "C" +
          x1.to_string() +
          "," +
          y1.to_string() +
          " " +
          x2.to_string() +
          "," +
          y2.to_string() +
          " " +
          x.to_string() +
          "," +
          y.to_string()
      ArcTo(rx~, ry~, angle~, large_arc~, sweep~, x~, y~) =>
        // SVG A command takes exactly 7 parameters (upstream toSVGString).
        buf = buf +
          "A" +
          rx.to_string() +
          " " +
          ry.to_string() +
          " " +
          angle.to_string() +
          " " +
          (if large_arc { 1.0 } else { 0.0 }).to_string() +
          " " +
          (if sweep { 1.0 } else { 0.0 }).to_string() +
          " " +
          x.to_string() +
          " " +
          y.to_string()
      Close => buf = buf + "Z"
    }
  }
  buf
}
