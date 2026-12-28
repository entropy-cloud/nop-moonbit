/// Serialization port shapes (Closed Adjudication (a)) — concept projection
/// of upstream serialization/IModelBasedRecordInput.java and
/// serialization/IModelBasedRecordOutput.java. The concrete text/binary
/// deserializer/serializer mechanics (io/reader + io/writer adapters,
/// codec/) = host or WI24 per the adjudication exclusions; only the port
/// shape (contract) is projected.

///|
/// Input port: read one record field value (model-driven read).
pub trait ModelBasedRecordInput {
  fn read_field(Self, RecordSimpleFieldMeta) -> Value raise RecordError
}

///|
/// Output port: write one record field value (model-driven write).
pub trait ModelBasedRecordOutput {
  fn write_field(Self, RecordSimpleFieldMeta, Value) -> Unit raise RecordError
}

/// The concrete map-backed port implementations used by the tests live in
/// the package test file (toolchain: trait impls are pruned when unused in
/// the declaring package; the port shapes above are the portable face).
