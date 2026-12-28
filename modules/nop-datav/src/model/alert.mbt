/// AlertThresholdComparator pure semantics (upstream
/// nop-datav-service/src/main/java/io/nop/datav/service/alert/
/// AlertThresholdComparator.java @5b0e96ca, stateless pure function).
/// BigDecimal compareTo -> consistent Int64/Double numeric projection:
/// values arrive as AlertNum (Int64 from integral measure values, Double
/// from decimal ones); both sides are projected to Double for the compare
/// (exact for Int64 within 2^53 — registered degradation). Error triple:
/// null value/threshold -> EValueRequired; between with null threshold2 ->
/// EInvalidThreshold; unknown operator -> EUnsupportedOperator (explicit
/// fail, no silent default).

///|
pub(all) enum AlertNum {
  AInt(Int64)
  ADec(Double)
}

///|
pub fn AlertNum::to_dec(self : AlertNum) -> Double {
  match self {
    AInt(v) => v.to_double()
    ADec(v) => v
  }
}

///|
fn num_cmp(a : AlertNum, b : AlertNum) -> Int32 {
  let x = a.to_dec()
  let y = b.to_dec()
  if x < y {
    -1
  } else if x > y {
    1
  } else {
    0
  }
}

/// operator dict values (dict datav/alert-operator), verbatim.

///|
pub const ALERT_OP_GT : String = "gt"

///|
pub const ALERT_OP_GTE : String = "gte"

///|
pub const ALERT_OP_LT : String = "lt"

///|
pub const ALERT_OP_LTE : String = "lte"

///|
pub const ALERT_OP_EQ : String = "eq"

///|
pub const ALERT_OP_NEQ : String = "neq"

///|
pub const ALERT_OP_BETWEEN : String = "between"

///|
fn ascii_lower(s : String) -> String {
  let buf = StringBuilder()
  for ch in s {
    let code = ch.to_int()
    if code >= 0x41 && code <= 0x5A {
      buf.write_char(Int32::unsafe_to_char(code + 0x20))
    } else {
      buf.write_char(ch)
    }
  }
  buf.to_string()
}

///|
pub fn is_known_alert_operator(operator : String) -> Bool {
  match ascii_lower(operator) {
    "gt" | "gte" | "lt" | "lte" | "eq" | "neq" | "between" => true
    _ => false
  }
}

/// Compare whether `value` satisfies the threshold condition.
/// operator is case-insensitive (upstream toLowerCase). between uses the
/// CLOSED interval [threshold, threshold2] (compareTo >= 0 && <= 0).

///|
pub fn compare_alert_threshold(
  value : AlertNum?,
  operator : String,
  threshold : AlertNum?,
  threshold2 : AlertNum?,
) -> Bool raise DataError {
  let v = match value {
    Some(v) => v
    None => raise EValueRequired("currentValue is null")
  }
  let t = match threshold {
    Some(t) => t
    None => raise EValueRequired("thresholdValue is null")
  }
  let op = ascii_lower(operator)
  match op {
    "gt" => num_cmp(v, t) > 0
    "gte" => num_cmp(v, t) >= 0
    "lt" => num_cmp(v, t) < 0
    "lte" => num_cmp(v, t) <= 0
    "eq" => num_cmp(v, t) == 0
    "neq" => num_cmp(v, t) != 0
    "between" => {
      let t2 = match threshold2 {
        Some(t2) => t2
        None =>
          raise EInvalidThreshold(
            "operator=between requires thresholdValue2 (got null)",
          )
      }
      num_cmp(v, t) >= 0 && num_cmp(v, t2) <= 0
    }
    _ => raise EUnsupportedOperator("unknown operator: \{operator}")
  }
}
