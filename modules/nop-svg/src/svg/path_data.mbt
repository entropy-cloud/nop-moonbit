// Minimal SVGPathData struct + PathDataBuilder collector — the SVGPath
// construction semantics reaching MoonBit via the parser face (upstream
// model/SVGPath.java AWT Shape facade itself is host with ZERO transcription,
// Closed Adjudication (b); the collector mirrors parse/AWTPathProducer.java
// current/center point tracking L45-175 — the producer's java.awt.geom body
// is host, its event contract is the portable face).

///|
/// Emitted path segments in absolute form (SVGPath values layout: each
/// segment stores its parameters; ArcTo keeps the raw SVG arc parameters
/// [rx, ry, angle, largeArcFlag, sweepFlag, x, y] as upstream SEG_ARCTO).
pub enum PathSeg {
  MoveTo(x~ : Double, y~ : Double)
  LineTo(x~ : Double, y~ : Double)
  QuadTo(x1~ : Double, y1~ : Double, x~ : Double, y~ : Double)
  CubicTo(
    x1~ : Double,
    y1~ : Double,
    x2~ : Double,
    y2~ : Double,
    x~ : Double,
    y~ : Double,
  )
  ArcTo(
    rx~ : Double,
    ry~ : Double,
    angle~ : Double,
    large_arc~ : Bool,
    sweep~ : Bool,
    x~ : Double,
    y~ : Double,
  )
  Close
}

///|
/// Absolute-form path data produced by parsing a `d` attribute.
pub struct SvgPathData {
  segs : Array[PathSeg]
  /// current point after the last segment (SVGPath.getCurrentPoint cx/cy).
  current_x : Double
  current_y : Double
}

///|
pub fn SvgPathData::segs(self : SvgPathData) -> Array[PathSeg] {
  self.segs
}

///|
pub fn SvgPathData::current_point(self : SvgPathData) -> (Double, Double) {
  (self.current_x, self.current_y)
}

///|
/// AWTPathProducer mirror: tracks the current point (relative deltas
/// accumulate) and the last control/center point (smooth-curve reflection
/// `cur*2 - center`), as upstream fields currentX/currentY/xCenter/yCenter.
pub struct PathDataBuilder {
  mut current_x : Double
  mut current_y : Double
  mut x_center : Double
  mut y_center : Double
  mut mx : Double
  mut my : Double
  segs : Array[PathSeg]
}

///|
pub fn PathDataBuilder::make() -> PathDataBuilder {
  {
    current_x: 0.0,
    current_y: 0.0,
    x_center: 0.0,
    y_center: 0.0,
    mx: 0.0,
    my: 0.0,
    segs: [],
  }
}

///|
pub fn PathDataBuilder::build(self : PathDataBuilder) -> SvgPathData {
  { segs: self.segs, current_x: self.current_x, current_y: self.current_y, }
}

///|
/// AWTPathProducer.startPath: nothing to reset (fresh builder per parse).
/// movetoAbs L100: path.moveTo(xCenter = currentX = x, yCenter = y).
pub fn PathDataBuilder::moveto_abs(
  self : PathDataBuilder,
  x : Double,
  y : Double,
) -> Unit {
  self.current_x = x
  self.current_y = y
  self.x_center = x
  self.y_center = y
  self.mx = x
  self.my = y
  self.segs.push(MoveTo(x~, y~))
}

///|
/// movetoRel L92: relative from the current point.
pub fn PathDataBuilder::moveto_rel(
  self : PathDataBuilder,
  x : Double,
  y : Double,
) -> Unit {
  self.moveto_abs(self.current_x + x, self.current_y + y)
}

///|
/// linetoRel L107.
pub fn PathDataBuilder::lineto_rel(
  self : PathDataBuilder,
  x : Double,
  y : Double,
) -> Unit {
  self.current_x = self.current_x + x
  self.current_y = self.current_y + y
  self.x_center = self.current_x
  self.y_center = self.current_y
  self.segs.push(LineTo(x=self.current_x, y=self.current_y))
}

///|
/// linetoAbs L112.
pub fn PathDataBuilder::lineto_abs(
  self : PathDataBuilder,
  x : Double,
  y : Double,
) -> Unit {
  self.current_x = x
  self.current_y = y
  self.x_center = x
  self.y_center = y
  self.segs.push(LineTo(x~, y~))
}

///|
/// linetoHorizontalRel L117: x moves, y stays.
pub fn PathDataBuilder::lineto_horizontal_rel(
  self : PathDataBuilder,
  x : Double,
) -> Unit {
  self.current_x = self.current_x + x
  self.x_center = self.current_x
  self.y_center = self.current_y
  self.segs.push(LineTo(x=self.current_x, y=self.current_y))
}

///|
/// linetoHorizontalAbs L122.
pub fn PathDataBuilder::lineto_horizontal_abs(
  self : PathDataBuilder,
  x : Double,
) -> Unit {
  self.current_x = x
  self.x_center = x
  self.y_center = self.current_y
  self.segs.push(LineTo(x~, y=self.current_y))
}

///|
/// linetoVerticalRel L127: y moves, x stays.
pub fn PathDataBuilder::lineto_vertical_rel(
  self : PathDataBuilder,
  y : Double,
) -> Unit {
  self.current_y = self.current_y + y
  self.x_center = self.current_x
  self.y_center = self.current_y
  self.segs.push(LineTo(x=self.current_x, y=self.current_y))
}

///|
/// linetoVerticalAbs L132.
pub fn PathDataBuilder::lineto_vertical_abs(
  self : PathDataBuilder,
  y : Double,
) -> Unit {
  self.current_y = y
  self.x_center = self.current_x
  self.y_center = y
  self.segs.push(LineTo(x=self.current_x, y~))
}

///|
/// curvetoCubicRel L137: all three points relative to the current point.
pub fn PathDataBuilder::curveto_cubic_rel(
  self : PathDataBuilder,
  x1 : Double,
  y1 : Double,
  x2 : Double,
  y2 : Double,
  x : Double,
  y : Double,
) -> Unit {
  let a1x = self.current_x + x1
  let a1y = self.current_y + y1
  let a2x = self.current_x + x2
  let a2y = self.current_y + y2
  self.current_x = self.current_x + x
  self.current_y = self.current_y + y
  self.x_center = a2x
  self.y_center = a2y
  self.segs.push(
    CubicTo(x1=a1x, y1=a1y, x2=a2x, y2=a2y, x=self.current_x, y=self.current_y),
  )
}

///|
/// curvetoCubicAbs L147.
pub fn PathDataBuilder::curveto_cubic_abs(
  self : PathDataBuilder,
  x1 : Double,
  y1 : Double,
  x2 : Double,
  y2 : Double,
  x : Double,
  y : Double,
) -> Unit {
  self.current_x = x
  self.current_y = y
  self.x_center = x2
  self.y_center = y2
  self.segs.push(CubicTo(x1~, y1~, x2~, y2~, x~, y~))
}

///|
/// curvetoCubicSmoothRel L157: first control = cur*2 - center.
pub fn PathDataBuilder::curveto_cubic_smooth_rel(
  self : PathDataBuilder,
  x2 : Double,
  y2 : Double,
  x : Double,
  y : Double,
) -> Unit {
  let c1x = self.current_x * 2.0 - self.x_center
  let c1y = self.current_y * 2.0 - self.y_center
  let a2x = self.current_x + x2
  let a2y = self.current_y + y2
  self.current_x = self.current_x + x
  self.current_y = self.current_y + y
  self.x_center = a2x
  self.y_center = a2y
  self.segs.push(
    CubicTo(x1=c1x, y1=c1y, x2=a2x, y2=a2y, x=self.current_x, y=self.current_y),
  )
}

///|
/// curvetoCubicSmoothAbs L166.
pub fn PathDataBuilder::curveto_cubic_smooth_abs(
  self : PathDataBuilder,
  x2 : Double,
  y2 : Double,
  x : Double,
  y : Double,
) -> Unit {
  let c1x = self.current_x * 2.0 - self.x_center
  let c1y = self.current_y * 2.0 - self.y_center
  self.current_x = x
  self.current_y = y
  self.x_center = x2
  self.y_center = y2
  self.segs.push(CubicTo(x1=c1x, y1=c1y, x2~, y2~, x~, y~))
}

///|
/// curvetoQuadraticRel L176.
pub fn PathDataBuilder::curveto_quadratic_rel(
  self : PathDataBuilder,
  x1 : Double,
  y1 : Double,
  x : Double,
  y : Double,
) -> Unit {
  let cx = self.current_x + x1
  let cy = self.current_y + y1
  self.current_x = self.current_x + x
  self.current_y = self.current_y + y
  self.x_center = cx
  self.y_center = cy
  self.segs.push(QuadTo(x1=cx, y1=cy, x=self.current_x, y=self.current_y))
}

///|
/// curvetoQuadraticAbs L184.
pub fn PathDataBuilder::curveto_quadratic_abs(
  self : PathDataBuilder,
  x1 : Double,
  y1 : Double,
  x : Double,
  y : Double,
) -> Unit {
  self.current_x = x
  self.current_y = y
  self.x_center = x1
  self.y_center = y1
  self.segs.push(QuadTo(x1~, y1~, x~, y~))
}

///|
/// curvetoQuadraticSmoothRel L193: control = cur*2 - center.
pub fn PathDataBuilder::curveto_quadratic_smooth_rel(
  self : PathDataBuilder,
  x : Double,
  y : Double,
) -> Unit {
  let cx = self.current_x * 2.0 - self.x_center
  let cy = self.current_y * 2.0 - self.y_center
  self.current_x = self.current_x + x
  self.current_y = self.current_y + y
  self.x_center = cx
  self.y_center = cy
  self.segs.push(QuadTo(x1=cx, y1=cy, x=self.current_x, y=self.current_y))
}

///|
/// curvetoQuadraticSmoothAbs L202.
pub fn PathDataBuilder::curveto_quadratic_smooth_abs(
  self : PathDataBuilder,
  x : Double,
  y : Double,
) -> Unit {
  let cx = self.current_x * 2.0 - self.x_center
  let cy = self.current_y * 2.0 - self.y_center
  self.current_x = x
  self.current_y = y
  self.x_center = cx
  self.y_center = cy
  self.segs.push(QuadTo(x1=cx, y1=cy, x~, y~))
}

///|
/// AWTPathProducer.closePath L105: after close the current point is the last
/// moveto (AWT GeneralPath semantics — path.getCurrentPoint() post-close).
pub fn PathDataBuilder::close_path(self : PathDataBuilder) -> Unit {
  self.segs.push(Close)
  // upstream AWTPathProducer.closePath updates only the current point
  // (xCenter/yCenter keep the stale control point — mirrored).
  self.current_x = self.mx
  self.current_y = self.my
}
