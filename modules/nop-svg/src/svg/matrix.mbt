// SVGTransform math core (upstream model/SVGTransform.java, 306L) as a
// package-native 2x3 Matrix value. AWT AffineTransform is the upstream
// carrier face (L27/L52) = host projection (Closed Adjudication (a)); the
// math below mirrors AWT semantics: column-vector form
//   x' = a*x + c*y + e
//   y' = b*x + d*y + f
// and AffineTransform.concatenate(Tx) composition — the appended matrix is
// applied FIRST, then the accumulated one (Java: Tx' = this * Tx). The SVG
// transform list applies matrices left-to-right in attribute order, which is
// exactly repeated concatenate() during parse (SVGTransform handler methods
// L96-L155).

///|
/// 2x3 affine matrix [a c e; b d f] (SVG matrix(a,b,c,d,e,f) argument order).
pub struct Matrix {
  a : Double
  b : Double
  c : Double
  d : Double
  e : Double
  f : Double
}

///|
pub fn Matrix::identity() -> Matrix {
  { a: 1.0, b: 0.0, c: 0.0, d: 1.0, e: 0.0, f: 0.0, }
}

///|
pub fn Matrix::make(
  a : Double,
  b : Double,
  c : Double,
  d : Double,
  e : Double,
  f : Double,
) -> Matrix {
  { a, b, c, d, e, f, }
}

///|
/// AffineTransform matrix product: self ∘ other (other applied first).
pub fn Matrix::multiply(self : Matrix, other : Matrix) -> Matrix {
  {
    a: self.a * other.a + self.c * other.b,
    b: self.b * other.a + self.d * other.b,
    c: self.a * other.c + self.c * other.d,
    d: self.b * other.c + self.d * other.d,
    e: self.a * other.e + self.c * other.f + self.e,
    f: self.b * other.e + self.d * other.f + self.f,
  }
}

///|
/// AWT concatenate semantics (SVGTransform.matrix L96 multiply / general op).
pub fn Matrix::concatenate(self : Matrix, other : Matrix) -> Matrix {
  Matrix::multiply(self, other)
}

///|
/// AWT translate(tx, ty) = concatenate(T) — the translation applies first.
pub fn Matrix::translate(self : Matrix, tx : Double, ty : Double) -> Matrix {
  self.concatenate(Matrix::make(1.0, 0.0, 0.0, 1.0, tx, ty))
}

///|
/// AWT getRotateInstance(theta) — theta in RADIANS; [cos sin -sin cos 0 0].
pub fn Matrix::rotate_radians(self : Matrix, theta : Double) -> Matrix {
  let cos = @math.cos(theta)
  let sin = @math.sin(theta)
  self.concatenate(Matrix::make(cos, sin, -sin, cos, 0.0, 0.0))
}

///|
/// SVGTransform.rotate(theta) L108: SVG degrees -> Math.toRadians.
pub fn Matrix::rotate(self : Matrix, theta_degrees : Double) -> Matrix {
  self.rotate_radians(theta_degrees * @math.PI / 180.0)
}

///|
/// SVGTransform.rotate(theta, cx, cy): getRotateInstance(rad, cx, cy) =
/// T(cx,cy) ∘ R ∘ T(-cx,-cy); concatenation applies it first.
pub fn Matrix::rotate_about(
  self : Matrix,
  theta_degrees : Double,
  cx : Double,
  cy : Double,
) -> Matrix {
  let rad = theta_degrees * @math.PI / 180.0
  let m = self.translate(cx, cy)
  let m = m.rotate_radians(rad)
  let m = m.translate(-cx, -cy)
  m
}

///|
/// AWT scale(sx, sy) = concatenate(S) — the scale applies first.
pub fn Matrix::scale(self : Matrix, sx : Double, sy : Double) -> Matrix {
  self.concatenate(Matrix::make(sx, 0.0, 0.0, sy, 0.0, 0.0))
}

///|
/// AWT getShearInstance(shearX, 0) — skewX: x' = x + tan(rad)*y.
pub fn Matrix::skew_x(self : Matrix, skx_degrees : Double) -> Matrix {
  let t = @math.tan(skx_degrees * @math.PI / 180.0)
  self.concatenate(Matrix::make(1.0, 0.0, t, 1.0, 0.0, 0.0))
}

///|
/// AWT getShearInstance(0, shearY) — skewY: y' = tan(rad)*x + y.
pub fn Matrix::skew_y(self : Matrix, sky_degrees : Double) -> Matrix {
  let t = @math.tan(sky_degrees * @math.PI / 180.0)
  self.concatenate(Matrix::make(1.0, t, 0.0, 1.0, 0.0, 0.0))
}

///|
/// SVGTransform.flipX: concatenate([-1 0 0 1 0 0]).
pub fn Matrix::flip_x(self : Matrix) -> Matrix {
  self.concatenate(Matrix::make(-1.0, 0.0, 0.0, 1.0, 0.0, 0.0))
}

///|
/// SVGTransform.flipY: concatenate([1 0 0 -1 0 0]).
pub fn Matrix::flip_y(self : Matrix) -> Matrix {
  self.concatenate(Matrix::make(1.0, 0.0, 0.0, -1.0, 0.0, 0.0))
}

///|
/// SVGTransform.rotateFromVector: affineTransform.rotate(atan2(y, x))
/// (radians; upstream Guard.checkArgument(x != 0 || y != 0) guard mirrored).
pub fn Matrix::rotate_from_vector(
  self : Matrix,
  x : Double,
  y : Double,
) -> Matrix raise SvgError {
  if x == 0.0 && y == 0.0 {
    raise EMatrixInvertFail
  }
  self.rotate_radians(@math.atan2(y, x))
}

///|
/// Transform a point (column-vector form).
pub fn Matrix::transform_point(
  self : Matrix,
  x : Double,
  y : Double,
) -> (Double, Double) {
  (self.a * x + self.c * y + self.e, self.b * x + self.d * y + self.f)
}

///|
/// AffineTransform.invert determinant formula; det == 0 ->
/// ERR_SVG_MATRIX_INVERT_FAIL (SVGTransform.invert L166 NopException mirror).
pub fn Matrix::invert(self : Matrix) -> Matrix raise SvgError {
  let det = self.a * self.d - self.b * self.c
  if det == 0.0 {
    raise EMatrixInvertFail
  }
  {
    a: self.d / det,
    b: -self.b / det,
    c: -self.c / det,
    d: self.a / det,
    e: (self.c * self.f - self.d * self.e) / det,
    f: (self.b * self.e - self.a * self.f) / det,
  }
}
