// Tabula geometry primitives (Closed Adjudication (a), tabula 几何基元仅几何).
// Upstream citation (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2, HEAD
// ancestor, verified via `git merge-base --is-ancestor` this execution):
// nop-format/nop-pdf/src/main/java/io/nop/pdf/tabula/{Rectangle,Ruling,
// PageDims,Pair,QuickSort,CohenSutherlandClipping}.java — projected to
// immutable-value/functional MoonBit shapes; extraction runtime (detectors/,
// extractors/, ObjectExtractor*, TextStripper, TabulaHelper) and
// RectangleSpatialIndex (JTS STRtree) = host (Closed Adjudication (b)).

///|
/// Java \s charset ([ \t\n\x0B\f\r]) used across the ported regex mirrors.
pub fn is_java_space(c : Char) -> Bool {
  c == ' ' ||
  c == '\t' ||
  c == '\n' ||
  c == '\u{0B}' ||
  c == '\u{0C}' ||
  c == '\r'
}

///|
/// Upstream tabula/Utils.java L30 within(first, second, variance).
pub fn within(first : Double, second : Double, variance : Double) -> Bool {
  second < first + variance && second > first - variance
}

///|
/// Upstream tabula/Utils.java L45 feq (EPSILON 0.01, Utils.java L42).
pub const EPSILON : Double = 0.01

///|
pub fn feq(f1 : Double, f2 : Double) -> Bool {
  (f1 - f2).abs() < EPSILON
}

///|
/// Upstream tabula/Rectangle.java (Rectangle2D.Float carrier): functional
/// projection — upstream mutator surface (setTop/setLeft/setRight/setBottom/
/// merge L105) becomes value-returning functions (README degradation table).
#derive(Eq, Debug)
pub(all) struct Rectangle {
  top : Double
  left : Double
  width : Double
  height : Double
}

///|
pub fn Rectangle::new(
  top : Double,
  left : Double,
  width : Double,
  height : Double,
) -> Rectangle {
  { top, left, width, height, }
}

///|
/// Upstream Rectangle.java L110/L127/L119/L136 (getTop/getLeft/getRight/getBottom).
pub fn Rectangle::get_top(self : Rectangle) -> Double {
  self.top
}

///|
pub fn Rectangle::get_left(self : Rectangle) -> Double {
  self.left
}

///|
pub fn Rectangle::get_right(self : Rectangle) -> Double {
  self.left + self.width
}

///|
pub fn Rectangle::get_bottom(self : Rectangle) -> Double {
  self.top + self.height
}

///|
/// Upstream Rectangle.java L53 getArea.
pub fn Rectangle::get_area(self : Rectangle) -> Double {
  self.width * self.height
}

///|
/// java.awt.geom.Rectangle2D.isEmpty semantics used by HorzLineDetector
/// (w <= 0 || h <= 0).
pub fn Rectangle::is_empty(self : Rectangle) -> Bool {
  self.width <= 0.0 || self.height <= 0.0
}

///|
/// Upstream Rectangle.java L57 verticalOverlap.
pub fn Rectangle::vertical_overlap(
  self : Rectangle,
  other : Rectangle,
) -> Double {
  let lo = fmin(self.get_bottom(), other.get_bottom())
  let hi = fmax(self.get_top(), other.get_top())
  fmax(lo - hi, 0.0)
}

///|
/// Upstream Rectangle.java L61 verticallyOverlaps.
pub fn Rectangle::vertically_overlaps(
  self : Rectangle,
  other : Rectangle,
) -> Bool {
  self.vertical_overlap(other) > 0.0
}

///|
/// Upstream Rectangle.java L65 horizontalOverlap.
pub fn Rectangle::horizontal_overlap(
  self : Rectangle,
  other : Rectangle,
) -> Double {
  let lo = fmin(self.get_right(), other.get_right())
  let hi = fmax(self.get_left(), other.get_left())
  fmax(lo - hi, 0.0)
}

///|
/// Upstream Rectangle.java L69 horizontallyOverlaps.
pub fn Rectangle::horizontally_overlaps(
  self : Rectangle,
  other : Rectangle,
) -> Bool {
  self.horizontal_overlap(other) > 0.0
}

///|
/// Upstream Rectangle.java L73 verticalOverlapRatio (four-branch cascade).
pub fn Rectangle::vertical_overlap_ratio(
  self : Rectangle,
  other : Rectangle,
) -> Double {
  let rv = 0.0
  let delta = fmin(
    self.get_bottom() - self.get_top(),
    other.get_bottom() - other.get_top(),
  )
  if other.get_top() <= self.get_top() &&
    self.get_top() <= other.get_bottom() &&
    other.get_bottom() <= self.get_bottom() {
    (other.get_bottom() - self.get_top()) / delta
  } else if self.get_top() <= other.get_top() &&
    other.get_top() <= self.get_bottom() &&
    self.get_bottom() <= other.get_bottom() {
    (self.get_bottom() - other.get_top()) / delta
  } else if self.get_top() <= other.get_top() &&
    other.get_top() <= other.get_bottom() &&
    other.get_bottom() <= self.get_bottom() {
    (other.get_bottom() - other.get_top()) / delta
  } else if other.get_top() <= self.get_top() &&
    self.get_top() <= self.get_bottom() &&
    self.get_bottom() <= other.get_bottom() {
    (self.get_bottom() - self.get_top()) / delta
  } else {
    rv
  }
}

///|
/// Upstream Rectangle.java L94 overlapRatio (intersection/union area).
pub fn Rectangle::overlap_ratio(self : Rectangle, other : Rectangle) -> Double {
  let iw = fmax(
    fmin(self.get_right(), other.get_right()) -
    fmax(self.get_left(), other.get_left()),
    0.0,
  )
  let ih = fmax(
    fmin(self.get_bottom(), other.get_bottom()) -
    fmax(self.get_top(), other.get_top()),
    0.0,
  )
  let ia = fmax(iw * ih, 0.0)
  let ua = self.get_area() + other.get_area() - ia
  ia / ua
}

///|
/// java.awt.geom.Rectangle2D.intersects (closed-face geometry predicate).
pub fn Rectangle::intersects(self : Rectangle, other : Rectangle) -> Bool {
  let iw = fmin(self.get_right(), other.get_right()) -
    fmax(self.get_left(), other.get_left())
  let ih = fmin(self.get_bottom(), other.get_bottom()) -
    fmax(self.get_top(), other.get_top())
  iw > 0.0 && ih > 0.0
}

///|
/// Upstream Rectangle.java L105 merge → union value projection.
pub fn Rectangle::merge(self : Rectangle, other : Rectangle) -> Rectangle {
  Rectangle::bounding_box_of([self, other])
}

///|
/// Upstream Rectangle.java L163 boundingBoxOf (note: upstream seeds
/// maxima with Float.MIN_VALUE ≈ 0 — mirrored literally; empty input yields
/// a degenerate rect anchored at (0,0) instead of Java's undefined values).
pub fn Rectangle::bounding_box_of(rects : Array[Rectangle]) -> Rectangle {
  let mut minx = 1.0e308
  let mut miny = 1.0e308
  let mut maxx = 0.0
  let mut maxy = 0.0
  for r in rects {
    minx = fmin(r.get_left(), minx)
    miny = fmin(r.get_top(), miny)
    maxx = fmax(r.get_right(), maxx)
    maxy = fmax(r.get_bottom(), maxy)
  }
  Rectangle::new(miny, minx, maxx - minx, maxy - miny)
}

///|
/// Upstream Rectangle.java L19 ILL_DEFINED_ORDER (VERTICAL_COMPARISON_THRESHOLD
/// L32 = 0.4; isLtrDominant L49 = 0 → x-compare branch always taken).
pub const VERTICAL_COMPARISON_THRESHOLD : Double = 0.4

///|
pub fn Rectangle::ill_defined_compare(o1 : Rectangle, o2 : Rectangle) -> Int32 {
  if o1.vertical_overlap(o2) > VERTICAL_COMPARISON_THRESHOLD {
    // upstream isLtrDominant() == -1 is unreachable (L49 returns 0) — the
    // Double.compare(x) branch is the live one.
    o1.get_left().compare(o2.get_left())
  } else {
    o1.get_bottom().compare(o2.get_bottom())
  }
}

///|
/// Upstream tabula/PageDims.java (immutable carrier, verbatim face).
#derive(Eq, Debug)
pub(all) struct PageDims {
  top : Double
  left : Double
  width : Double
  height : Double
}

///|
/// Upstream PageDims.java L16 of(...).
pub fn PageDims::of(
  top : Double,
  left : Double,
  width : Double,
  height : Double,
) -> PageDims {
  { top, left, width, height, }
}

///|
pub fn PageDims::get_top(self : PageDims) -> Double {
  self.top
}

///|
pub fn PageDims::get_left(self : PageDims) -> Double {
  self.left
}

///|
pub fn PageDims::get_width(self : PageDims) -> Double {
  self.width
}

///|
pub fn PageDims::get_height(self : PageDims) -> Double {
  self.height
}

///|
/// Upstream tabula/Pair.java (generic carrier face).
pub(all) struct Pair[L, R] {
  left : L
  right : R
}

///|
pub fn[L, R] Pair::of(left : L, right : R) -> Pair[L, R] {
  { left, right, }
}

///|
/// Upstream tabula/Ruling.java (Line2D.Float carrier): normalized
/// almost-horizontal/almost-vertical rulings.
#derive(Eq, Debug)
pub(all) struct Ruling {
  x1 : Double
  y1 : Double
  x2 : Double
  y2 : Double
}

///|
/// Upstream Ruling.java L18/L19 expand amounts.
pub const PERPENDICULAR_PIXEL_EXPAND_AMOUNT : Double = 2.0

///|
pub const COLINEAR_OR_PARALLEL_PIXEL_EXPAND_AMOUNT : Double = 1.0

///|
/// Upstream Ruling.java L22/L26 constructor + normalize() L34.
pub fn Ruling::new(
  x1 : Double,
  y1 : Double,
  x2 : Double,
  y2 : Double,
) -> Ruling {
  let r = { x1, y1, x2, y2, }
  r.normalize()
}

///|
/// Upstream Ruling.java L34 normalize: within(angle,0,1)||within(angle,180,1)
/// → horizontal snap; within(angle,90,1)||within(angle,270,1) → vertical snap.
pub fn Ruling::normalize(self : Ruling) -> Ruling {
  let angle = self.get_angle()
  if within(angle, 0.0, 1.0) || within(angle, 180.0, 1.0) {
    { ..self, y2: self.y1, }
  } else if within(angle, 90.0, 1.0) || within(angle, 270.0, 1.0) {
    { ..self, x2: self.x1, }
  } else {
    self
  }
}

///|
/// Upstream Ruling.java L175 length.
pub fn Ruling::length(self : Ruling) -> Double {
  ((self.x1 - self.x2) * (self.x1 - self.x2) +
  (self.y1 - self.y2) * (self.y1 - self.y2)).sqrt()
}

///|
/// Upstream Ruling.java L271 getAngle (degrees, 0..360).
pub fn Ruling::get_angle(self : Ruling) -> Double {
  let mut angle = @math.atan2(self.y2 - self.y1, self.x2 - self.x1) *
    180.0 /
    @math.PI
  if angle < 0.0 {
    angle += 360.0
  }
  angle
}

///|
/// Upstream Ruling.java L45 vertical.
pub fn Ruling::vertical(self : Ruling) -> Bool {
  self.length() > 0.0 && feq(self.x1, self.x2)
}

///|
/// Upstream Ruling.java L49 horizontal.
pub fn Ruling::horizontal(self : Ruling) -> Bool {
  self.length() > 0.0 && feq(self.y1, self.y2)
}

///|
/// Upstream Ruling.java L53 oblique.
pub fn Ruling::oblique(self : Ruling) -> Bool {
  !(self.vertical() || self.horizontal())
}

///|
/// Upstream Ruling.java L231/L239/L247/L255 getTop/getLeft/getBottom/getRight.
pub fn Ruling::get_top(self : Ruling) -> Double {
  self.y1
}

///|
pub fn Ruling::get_left(self : Ruling) -> Double {
  self.x1
}

///|
pub fn Ruling::get_bottom(self : Ruling) -> Double {
  self.y2
}

///|
pub fn Ruling::get_right(self : Ruling) -> Double {
  self.x2
}

///|
/// Upstream Ruling.java L60 getPosition (oblique → typed failure projection;
/// upstream throws UnsupportedOperationException).
pub fn Ruling::get_position(self : Ruling) -> Result[Double, String] {
  if self.oblique() {
    Err("oblique")
  } else if self.vertical() {
    Ok(self.get_left())
  } else {
    Ok(self.get_top())
  }
}

///|
/// Upstream Ruling.java L81 getStart.
pub fn Ruling::get_start(self : Ruling) -> Result[Double, String] {
  if self.oblique() {
    Err("oblique")
  } else if self.vertical() {
    Ok(self.get_top())
  } else {
    Ok(self.get_left())
  }
}

///|
/// Upstream Ruling.java L100 getEnd.
pub fn Ruling::get_end(self : Ruling) -> Result[Double, String] {
  if self.oblique() {
    Err("oblique")
  } else if self.vertical() {
    Ok(self.get_bottom())
  } else {
    Ok(self.get_right())
  }
}

///|
/// Upstream Ruling.java L191 expand (start/end ± amount; oblique → Err).
pub fn Ruling::expand(self : Ruling, amount : Double) -> Result[Ruling, String] {
  let start = self.get_start()
  let end = self.get_end()
  match (start, end) {
    (Ok(s), Ok(e)) => {
      let s2 = s - amount
      let e2 = e + amount
      if self.vertical() {
        Ok({ ..self, y1: s2, y2: e2, })
      } else {
        Ok({ ..self, x1: s2, x2: e2, })
      }
    }
    _ => Err("oblique")
  }
}

///|
/// Upstream Ruling.java L135 perpendicularTo (xor of orientations).
pub fn Ruling::perpendicular_to(self : Ruling, other : Ruling) -> Bool {
  self.vertical() == other.horizontal()
}

///|
/// Line2D.linesIntersect projection (cross-product orientation test with
/// on-segment boundary inclusion, Java default).
pub fn lines_intersect(
  x1 : Double,
  y1 : Double,
  x2 : Double,
  y2 : Double,
  x3 : Double,
  y3 : Double,
  x4 : Double,
  y4 : Double,
) -> Bool {
  let d1 = cross(x1, y1, x2, y2, x3, y3)
  let d2 = cross(x1, y1, x2, y2, x4, y4)
  let d3 = cross(x3, y3, x4, y4, x1, y1)
  let d4 = cross(x3, y3, x4, y4, x2, y2)
  if ((d1 > 0.0 && d2 < 0.0) || (d1 < 0.0 && d2 > 0.0)) &&
    ((d3 > 0.0 && d4 < 0.0) || (d3 < 0.0 && d4 > 0.0)) {
    return true
  }
  (d1 == 0.0 && on_segment(x1, y1, x2, y2, x3, y3)) ||
  (d2 == 0.0 && on_segment(x1, y1, x2, y2, x4, y4)) ||
  (d3 == 0.0 && on_segment(x3, y3, x4, y4, x1, y1)) ||
  (d4 == 0.0 && on_segment(x3, y3, x4, y4, x2, y2))
}

///|
fn cross(
  x1 : Double,
  y1 : Double,
  x2 : Double,
  y2 : Double,
  x3 : Double,
  y3 : Double,
) -> Double {
  (x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1)
}

///|
fn on_segment(
  x1 : Double,
  y1 : Double,
  x2 : Double,
  y2 : Double,
  x3 : Double,
  y3 : Double,
) -> Bool {
  x3 <= fmax(x1, x2) &&
  x3 >= fmin(x1, x2) &&
  y3 <= fmax(y1, y2) &&
  y3 >= fmin(y1, y2)
}

///|
/// Upstream Ruling.java L157 nearlyIntersects (intersectsLine → expand probe).
pub fn Ruling::nearly_intersects(self : Ruling, another : Ruling) -> Bool {
  if lines_intersect(
      self.x1,
      self.y1,
      self.x2,
      self.y2,
      another.x1,
      another.y1,
      another.x2,
      another.y2,
    ) {
    return true
  }
  let rv = if self.perpendicular_to(another) {
    match self.expand(PERPENDICULAR_PIXEL_EXPAND_AMOUNT) {
      Ok(e) =>
        lines_intersect(
          e.x1,
          e.y1,
          e.x2,
          e.y2,
          another.x1,
          another.y1,
          another.x2,
          another.y2,
        )
      Err(_) => false
    }
  } else {
    match
      (
        self.expand(COLINEAR_OR_PARALLEL_PIXEL_EXPAND_AMOUNT),
        another.expand(COLINEAR_OR_PARALLEL_PIXEL_EXPAND_AMOUNT),
      ) {
      (Ok(e1), Ok(e2)) =>
        lines_intersect(e1.x1, e1.y1, e1.x2, e1.y2, e2.x1, e2.y1, e2.x2, e2.y2)
      _ => false
    }
  }
  rv
}

///|
/// Upstream Ruling.java L139 colinear(point) (bbox containment form).
pub fn Ruling::colinear(self : Ruling, px : Double, py : Double) -> Bool {
  px >= self.x1 && px <= self.x2 && py >= self.y1 && py <= self.y2
}

///|
/// Upstream Ruling.java L179 intersect(clip) via CohenSutherlandClipping:
/// clipped → new ruling, unclipped → self.
pub fn Ruling::intersect(self : Ruling, clip : Rectangle) -> Ruling {
  let c = CohenSutherlandClipping::new(clip)
  match c.clip(self.x1, self.y1, self.x2, self.y2) {
    Some((x1, y1, x2, y2)) => { x1, y1, x2, y2, }
    None => self
  }
}

///|
/// Upstream Ruling.java L292 cropRulingsToArea.
pub fn crop_rulings_to_area(
  rulings : Array[Ruling],
  area : Rectangle,
) -> Array[Ruling] {
  let rv : Array[Ruling] = []
  for r in rulings {
    if ruling_intersects_rect(r, area) {
      rv.push(r.intersect(area))
    }
  }
  rv
}

///|
/// Ruling ∩ Rectangle predicate (segment vs rect bbox via clipping).
fn ruling_intersects_rect(r : Ruling, area : Rectangle) -> Bool {
  // a segment intersects the rect iff its clip keeps a segment whose length
  // is > 0 — a fully-outside segment clips to false
  let c = CohenSutherlandClipping::new(area)
  c.clip(r.x1, r.y1, r.x2, r.y2) is Some(_)
}

///|
/// Upstream tabula/QuickSort.java (Apache PDFBox-licensed iterative
/// quicksort, L41 natural-order sort / L48 comparator sort — L59 quicksort
/// explicit-stack + L79 partition with middle pivot and end-1 swap).
pub fn[T] quicksort(list : Array[T], cmp : (T, T) -> Int32) -> Unit {
  let stack : Array[Int32] = []
  stack.push(0)
  stack.push(list.length())
  while stack.length() > 0 {
    let right = stack.pop().unwrap()
    let left = stack.pop().unwrap()
    if right - left < 2 {
      continue
    }
    let p = left + (right - left) / 2
    let p2 = partition(list, cmp, p, left, right)
    stack.push(p2 + 1)
    stack.push(right)
    stack.push(left)
    stack.push(p2)
  }
}

///|
fn[T] partition(
  list : Array[T],
  cmp : (T, T) -> Int32,
  p : Int32,
  start : Int32,
  end : Int32,
) -> Int32 {
  let mut l = start
  let mut h = end - 2
  let piv = list[p]
  swap(list, p, end - 1)
  while l < h {
    if cmp(list[l], piv) <= 0 {
      l += 1
    } else if cmp(piv, list[h]) <= 0 {
      h -= 1
    } else {
      swap(list, l, h)
    }
  }
  let mut idx = h
  if cmp(list[h], piv) < 0 {
    idx += 1
  }
  swap(list, end - 1, idx)
  idx
}

///|
fn[T] swap(list : Array[T], i : Int32, j : Int32) -> Unit {
  let tmp = list[i]
  list[i] = list[j]
  list[j] = tmp
}

///|
/// Upstream tabula/CohenSutherlandClipping.java (Intevation GmbH, LGPL,
/// line-vs-rectangle Cohen–Sutherland clip; L21 constructor / L39 clip).
pub(all) struct CohenSutherlandClipping {
  priv x_min : Double
  priv y_min : Double
  priv x_max : Double
  priv y_max : Double
}

///|
/// Upstream CohenSutherlandClipping.java L28-31 region codes.
const CS_INSIDE : Int32 = 0

///|
const CS_LEFT : Int32 = 1

///|
const CS_RIGHT : Int32 = 2

///|
const CS_BOTTOM : Int32 = 4

///|
const CS_TOP : Int32 = 8

///|
/// Upstream CohenSutherlandClipping.java L34 MINIMUM_DELTA.
const CS_MINIMUM_DELTA : Double = 0.01

///|
/// Upstream CohenSutherlandClipping.java L45 constructor with clip window.
pub fn CohenSutherlandClipping::new(
  clip_window : Rectangle,
) -> CohenSutherlandClipping {
  let x_min = clip_window.get_left()
  {
    x_min,
    y_min: clip_window.get_top(),
    x_max: x_min + clip_window.width,
    y_max: clip_window.get_top() + clip_window.height,
  }
}

///|
/// Upstream CohenSutherlandClipping.java L114 delta (MINIMUM_DELTA guard).
fn cs_delta(value1 : Double, value2 : Double) -> Double {
  if (value1 - value2).abs() < CS_MINIMUM_DELTA {
    0.0
  } else {
    value1 - value2
  }
}

///|
/// Upstream CohenSutherlandClipping.java L127 Point.setPositionAndRegion.
fn cs_region(x : Double, y : Double, c : CohenSutherlandClipping) -> Int32 {
  let mut region = if x < c.x_min {
    CS_LEFT
  } else if x > c.x_max {
    CS_RIGHT
  } else {
    CS_INSIDE
  }
  if y < c.y_min {
    region = region | CS_BOTTOM
  } else if y > c.y_max {
    region = region | CS_TOP
  }
  region
}

///|
/// Upstream CohenSutherlandClipping.java L68 clip: returns None when the
/// line is totally outside; Some((x1,y1,x2,y2)) carries the clipped line
/// (in-place `line.setLine` projected to a returned tuple).
pub fn CohenSutherlandClipping::clip(
  self : CohenSutherlandClipping,
  x1 : Double,
  y1 : Double,
  x2 : Double,
  y2 : Double,
) -> (Double, Double, Double, Double)? {
  let mut px1 = x1
  let mut py1 = y1
  let mut px2 = x2
  let mut py2 = y2
  let mut r1 = cs_region(px1, py1, self)
  let mut r2 = cs_region(px2, py2, self)
  let line_is_vertical = px1 == px2
  let line_slope = if line_is_vertical {
    0.0
  } else {
    (py2 - py1) / (px2 - px1)
  }
  while r1 != CS_INSIDE || r2 != CS_INSIDE {
    if (r1 & r2) != 0 {
      return None
    }
    let out_region = if r1 == CS_INSIDE { r2 } else { r1 }
    let mut ox = 0.0
    let mut oy = 0.0
    if (out_region & CS_LEFT) != 0 {
      ox = self.x_min
      oy = cs_delta(ox, px1) * line_slope + py1
    } else if (out_region & CS_RIGHT) != 0 {
      ox = self.x_max
      oy = cs_delta(ox, px1) * line_slope + py1
    } else if (out_region & CS_BOTTOM) != 0 {
      oy = self.y_min
      ox = if line_is_vertical {
        px1
      } else {
        cs_delta(oy, py1) / line_slope + px1
      }
    } else if (out_region & CS_TOP) != 0 {
      oy = self.y_max
      ox = if line_is_vertical {
        px1
      } else {
        cs_delta(oy, py1) / line_slope + px1
      }
    }
    // Java semantics: the comparison uses the STALE region carried on the
    // scratch outsidePoint (only setPositionAndRegion recomputes regions), so
    // the boundary point replaces the point whose region was probed.
    if out_region == r1 {
      px1 = ox
      py1 = oy
      r1 = cs_region(ox, oy, self)
    } else {
      px2 = ox
      py2 = oy
      r2 = cs_region(ox, oy, self)
    }
  }
  Some((px1, py1, px2, py2))
}

///|
/// String → Array[Char] helper (parse face; MoonBit String is UTF-16-free
/// here — iteration yields code points).
pub fn chars_of(s : String) -> Array[Char] {
  let cs : Array[Char] = []
  for ch in s {
    cs.push(ch)
  }
  cs
}

///|
/// Array[Char][i..j) → String.
pub fn string_from_chars(cs : Array[Char], i : Int32, j : Int32) -> String {
  let buf = StringBuilder()
  let mut k = i
  while k < j {
    buf.write_char(cs[k])
    k += 1
  }
  buf.to_string()
}

///|
pub fn fmin(a : Double, b : Double) -> Double {
  if a < b {
    a
  } else {
    b
  }
}

///|
pub fn fmax(a : Double, b : Double) -> Double {
  if a > b {
    a
  } else {
    b
  }
}

///|
pub fn imin(a : Int32, b : Int32) -> Int32 {
  if a < b {
    a
  } else {
    b
  }
}

///|
pub fn imax(a : Int32, b : Int32) -> Int32 {
  if a > b {
    a
  } else {
    b
  }
}
