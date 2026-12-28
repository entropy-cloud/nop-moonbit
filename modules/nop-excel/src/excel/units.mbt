// Unit-conversion face (Closed Adjudication (a)): EMU/pixel/point
// conversions only — the 299-line upstream UnitsHelper.java is NOT carried
// whole (adjudication: 仅取单位换算子集). Upstream citation
// (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2, HEAD ancestor):
// nop-format/nop-excel/src/main/java/io/nop/excel/util/UnitsHelper.java
// L46-48 constants, L68/L70 character widths, L97 pointsToEMU
// (rint(12700*points)), L107 pixelToEMU (x9525), L117 emuToPoints
// (emu/12700.0).

///|
/// Upstream UnitsHelper.EMU_PER_PIXEL = 9525 (L46).
pub const EMU_PER_PIXEL : Int32 = 9525

///|
/// Upstream UnitsHelper.EMU_PER_POINT = 12700 (L47).
pub const EMU_PER_POINT : Int32 = 12700

///|
/// Upstream UnitsHelper.EMU_PER_CENTIMETER = 360000 (L48).
pub const EMU_PER_CENTIMETER : Int32 = 360000

///|
/// Upstream UnitsHelper.DEFAULT_CHARACTER_WIDTH = 7.0017 px (L68).
pub const DEFAULT_CHARACTER_WIDTH : Double = 7.0017

///|
/// Upstream UnitsHelper.DEFAULT_CHARACTER_WIDTH_IN_PT = 6.5 (L70).
pub const DEFAULT_CHARACTER_WIDTH_IN_PT : Double = 6.5

///|
/// Upstream UnitsHelper.pointsToEMU (L97-99): (int) rint(EMU_PER_POINT *
/// points).
pub fn points_to_emu(points : Double) -> Int32 {
  let v = EMU_PER_POINT.to_double() * points
  // Math.rint projection: round-half-to-even
  rint(v).to_int()
}

///|
/// Upstream UnitsHelper.pixelToEMU (L107-109): pixels * EMU_PER_PIXEL.
pub fn pixel_to_emu(pixels : Int32) -> Int32 {
  pixels * EMU_PER_PIXEL
}

///|
/// Upstream UnitsHelper.emuToPoints (L117-119): emu / EMU_PER_POINT.
pub fn emu_to_points(emu : Int32) -> Double {
  emu.to_double() / EMU_PER_POINT.to_double()
}

///|
/// Math.rint projection: IEEE round-half-to-even.
fn rint(v : Double) -> Double {
  let f = v.floor()
  let diff = v - f
  if diff > 0.5 {
    f + 1.0
  } else if diff < 0.5 {
    f
  } else {
    // half: choose the even neighbor
    let fl = f.to_int()
    if fl % 2 == 0 {
      f
    } else {
      f + 1.0
    }
  }
}
