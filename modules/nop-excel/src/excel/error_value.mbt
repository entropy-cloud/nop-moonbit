// ExcelErrorValue enum face (Closed Adjudication (a)). Upstream citation
// (pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2, HEAD ancestor):
// nop-format/nop-excel/src/main/java/io/nop/excel/model/constants/
// ExcelErrorValue.java — 8 values NULL/REF/DIV0/NUM/NA/NAME/VALUE/ERROR with
// exact display texts, getText, fromText map (null miss projected to None).

///|
/// Upstream ExcelErrorValue enum (L14-63) projected as a MoonBit enum with
/// the exact upstream display texts.
#derive(Eq, Debug)
pub enum ExcelErrorValue {
  EvNull // "#NULL!" — intersection of two areas that do not intersect
  EvRef // "#REF!" — invalid cell reference
  EvDiv0 // "#DIV/0!" — division by zero
  EvNum // "#NUM!" — domain/range error
  EvNa // "#N/A" — value not available
  EvName // "#NAME?" — undefined name
  EvValue // "#VALUE!" — incompatible type
  EvError // "#ERROR!" — generic error
}

///|
/// Upstream ExcelErrorValue.getText / toString (L75-82): exact texts.
pub fn ExcelErrorValue::get_text(self : ExcelErrorValue) -> String {
  match self {
    EvNull => "#NULL!"
    EvRef => "#REF!"
    EvDiv0 => "#DIV/0!"
    EvNum => "#NUM!"
    EvNa => "#N/A"
    EvName => "#NAME?"
    EvValue => "#VALUE!"
    EvError => "#ERROR!"
  }
}

///|
/// Upstream ExcelErrorValue.fromText (L91-98): unknown text -> None
/// (upstream null); null input -> None.
pub fn excel_error_value_from_text(text : String) -> ExcelErrorValue? {
  match text {
    "#NULL!" => Some(EvNull)
    "#REF!" => Some(EvRef)
    "#DIV/0!" => Some(EvDiv0)
    "#NUM!" => Some(EvNum)
    "#N/A" => Some(EvNa)
    "#NAME?" => Some(EvName)
    "#VALUE!" => Some(EvValue)
    "#ERROR!" => Some(EvError)
    _ => None
  }
}
