// SVG-spec elliptical arc endpoint -> center parameter conversion: upstream
// model/SVGPath.java computeArc L162 (SVGPath arcTo L117 guards included).
// The Arc2D/AffineTransform rendering is host; the pure parameter math is the
// portable face (Closed Adjudication (a)).

///|
/// Center-parameterization result of computeArc (degrees, upstream form).
pub struct ArcCenterForm {
  /// ellipse center (already rotated back into user space).
  cx : Double
  cy : Double
  /// radii after the radii-too-small scaling guard.
  rx : Double
  ry : Double
  /// start angle (degrees, upstream arc.start negated form NOT applied —
  /// these are the raw angleStart/angleExtent values).
  angle_start : Double
  angle_extent : Double
}

///|
/// SVGPath.arcTo L117 degenerate guards: zero radii -> straight line to the
/// endpoint; identical endpoints -> segment omitted entirely.
pub fn arc_to_guards(
  rx : Double,
  ry : Double,
  x0 : Double,
  y0 : Double,
  x : Double,
  y : Double,
) -> ArcToDisposition {
  if rx == 0.0 || ry == 0.0 {
    return DegenerateLine
  }
  if x0 == x && y0 == y {
    return Omitted
  }
  FullArc
}

///|
pub enum ArcToDisposition {
  /// zero radii -> lineTo(x, y).
  DegenerateLine
  /// identical endpoints -> omit the segment entirely.
  Omitted
  /// compute the center form.
  FullArc
}

///|
/// SVGPath.computeArc L162 — SVG specification notes conversion.
pub fn compute_arc(
  x0 : Double,
  y0 : Double,
  rx0 : Double,
  ry0 : Double,
  angle_degrees : Double,
  large_arc_flag : Bool,
  sweep_flag : Bool,
  x : Double,
  y : Double,
) -> ArcCenterForm {
  // Compute the half distance between the current and the final point.
  let dx2 = (x0 - x) / 2.0
  let dy2 = (y0 - y) / 2.0
  // Convert angle from degrees to radians (mod 360 first, upstream L172).
  let angle = drem(angle_degrees, 360.0) * @math.PI / 180.0
  let cos_angle = @math.cos(angle)
  let sin_angle = @math.sin(angle)
  // Step 1: Compute (x1, y1).
  let x1 = cos_angle * dx2 + sin_angle * dy2
  let y1 = -sin_angle * dx2 + cos_angle * dy2
  // Ensure radii are large enough.
  let mut rx = rx0.abs()
  let mut ry = ry0.abs()
  let mut prx = rx * rx
  let mut pry = ry * ry
  let px1 = x1 * x1
  let py1 = y1 * y1
  let radii_check = px1 / prx + py1 / pry
  if radii_check > 1.0 {
    rx = radii_check.sqrt() * rx
    ry = radii_check.sqrt() * ry
    prx = rx * rx
    pry = ry * ry
  }
  // Step 2: Compute (cx1, cy1).
  let mut sign = if large_arc_flag == sweep_flag { -1.0 } else { 1.0 }
  let mut sq = (prx * pry - prx * py1 - pry * px1) / (prx * py1 + pry * px1)
  sq = if sq < 0.0 { 0.0 } else { sq }
  let coef = sign * sq.sqrt()
  let cx1 = coef * (rx * y1 / ry)
  let cy1 = coef * -(ry * x1 / rx)
  // Step 3: Compute (cx, cy) from (cx1, cy1).
  let sx2 = (x0 + x) / 2.0
  let sy2 = (y0 + y) / 2.0
  let cx = sx2 + (cos_angle * cx1 - sin_angle * cy1)
  let cy = sy2 + (sin_angle * cx1 + cos_angle * cy1)
  // Step 4: Compute angleStart (angle1) and angleExtent (dangle).
  let ux = (x1 - cx1) / rx
  let uy = (y1 - cy1) / ry
  let vx = (-x1 - cx1) / rx
  let vy = (-y1 - cy1) / ry
  let mut p = 0.0
  let mut n = 0.0
  // Compute the angle start.
  n = (ux * ux + uy * uy).sqrt()
  p = ux
  sign = if uy < 0.0 { -1.0 } else { 1.0 }
  let mut angle_start = sign * @math.acos(p / n) * 180.0 / @math.PI
  // Compute the angle extent.
  n = ((ux * ux + uy * uy) * (vx * vx + vy * vy)).sqrt()
  p = ux * vx + uy * vy
  sign = if ux * vy - uy * vx < 0.0 { -1.0 } else { 1.0 }
  let mut angle_extent = sign * @math.acos(p / n) * 180.0 / @math.PI
  if !sweep_flag && angle_extent > 0.0 {
    angle_extent = angle_extent - 360.0
  } else if sweep_flag && angle_extent < 0.0 {
    angle_extent = angle_extent + 360.0
  }
  angle_extent = drem(angle_extent, 360.0)
  angle_start = drem(angle_start, 360.0)
  { cx, cy, rx, ry, angle_start, angle_extent, }
}

///|
/// Java double remainder (sign of the dividend) — MoonBit lacks `%` on Double.
fn drem(a : Double, b : Double) -> Double {
  a - b * (a / b).to_int().to_double()
}
