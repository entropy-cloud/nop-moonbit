/// Record/table concept-face model (Closed Adjudication (a)) — upstream
/// nop-format/nop-record/src/main/java/io/nop/record/model/_gen/ meta class
/// field sets projected as structs. Upstream has NO named IRecord/ITable
/// interface (cold-start probe: 136 main java, model/_gen 14 classes); these
/// are the closed field sets of the key meta classes.

///|
/// StdDataType subset used by the text deserializer convert path
/// (ModelBasedTextRecordDeserializer.java:120-124 convertByStdDataType: null
/// / STRING / ANY pass through, others convert). Full 21-value upstream
/// enum (nop-kernel/nop-commons StdDataType.java) — the deserializer text
/// path only exercises this subset; wider values = declared degradation.
#derive(Eq, Debug)
pub(all) enum StdDataType {
  DTAny
  DTBoolean
  DTInt
  DTLong
  DTFloat
  DTDouble
  DTString
}

///|
/// IEvalFunction hook projection (injected first-class closure, Closed
/// Adjudication (c)): upstream _RecordFieldMeta.java:21-109 carries
/// afterRead/afterWrite/beforeRead/beforeWrite (IEvalFunction),
/// repeatCountExpr/repeatUntil/switchOnExpr (IEvalFunction) — the xlang
/// evaluator is injected here as a closure (scope, value) -> value; loading /
/// compiling the expression = host xlang.
pub(all) struct EvalHook {
  call : (Map[String, Value], Value) -> Value
}

///|
/// _RecordSimpleFieldMeta field face (closed field set): name / propName /
/// stdDataType / mandatory / defaultValue / virtual.
pub(all) struct RecordSimpleFieldMeta {
  name : String
  prop_name : String?
  std_data_type : StdDataType?
  mandatory : Bool
  default_value : Value?
  is_virtual : Bool
}

///|
/// RecordSimpleFieldMeta::new — all defaults (mandatory=false,
/// virtual=false, everything else None) mirroring the _gen defaults.
pub fn RecordSimpleFieldMeta::new(name : String) -> RecordSimpleFieldMeta {
  {
    name,
    prop_name: None,
    std_data_type: None,
    mandatory: false,
    default_value: None,
    is_virtual: false,
  }
}

///|
/// _RecordFieldMeta field face (closed field set): the simple-field set plus
/// switchOnField / switchOnRule / switchOnExpr / repeatUntil / repeatCountExpr
/// and the read/write IEvalFunction hooks (_RecordFieldMeta.java:21-109;
/// _switchOnRule :109 hangs the peek-match predicate face).
pub(all) struct RecordFieldMeta {
  simple : RecordSimpleFieldMeta
  switch_on_field : String?
  switch_on_rule : PeekMatchRule?
  switch_on_expr : EvalHook?
  repeat_until : EvalHook?
  repeat_count_expr : EvalHook?
  before_read : EvalHook?
  before_write : EvalHook?
  after_read : EvalHook?
  after_write : EvalHook?
}

///|
/// RecordFieldMeta::new — simple field + all hook/switch slots empty.
pub fn RecordFieldMeta::new(simple : RecordSimpleFieldMeta) -> RecordFieldMeta {
  {
    simple,
    switch_on_field: None,
    switch_on_rule: None,
    switch_on_expr: None,
    repeat_until: None,
    repeat_count_expr: None,
    before_read: None,
    before_write: None,
    after_read: None,
    after_write: None,
  }
}

///|
/// _RecordObjectMeta object face: named record object with its ordered field
/// list (upstream _RecordObjectMeta carries the record body field family;
/// nested file/body/pagination/import faces = declared degradation, README).
pub(all) struct RecordObjectMeta {
  name : String
  fields : Array[RecordFieldMeta]
}

///|
/// _RecordTypeMeta switch face projection: key -> record-object-type mapping
/// (_RecordFieldMeta.java:114 — 根据 switchOnField/switchOnRule 获取类型，
/// key 为 * 表示缺省映射).
pub(all) struct RecordTypeMeta {
  switch_field : String?
  type_map : Map[String, String]
}

///|
/// Resolve the record type key: "*" wildcard entry is the default mapping
/// when no explicit key matches.
pub fn RecordTypeMeta::resolve(self : RecordTypeMeta, key : String?) -> String? {
  match key {
    Some(k) =>
      match self.type_map.get(k) {
        Some(t) => Some(t)
        None => self.type_map.get("*")
      }
    None => self.type_map.get("*")
  }
}
