/// Field apply — the pure projection of impl/ModelBasedRecordMapping.java
/// mapField0 ordering + RecordMappingTool.getProcessedFromValue subset:
///   when guard -> from/computeExpr value acquisition -> defaultValue ->
///   valueExpr transform -> valueMapper -> StdDataType convert ->
///   ignoreWhenEmpty / mandatory guards -> target set (name + alias set) or
///   varName context write.
/// Sub-mapping references (mapping / itemMapping resolved traversal via
/// RecordMappingTool) = host orchestration: fail closed with ESubMappingHost.

///|
/// Map a single field from `source` into `target` (or the `ctx` scope when
/// varName is set). Evaluators are injected first-class (the delivered
/// nop-xlang evaluator face); expression compile/loading = host.
pub fn FieldMapping::apply_field(
  self : FieldMapping,
  source : Map[String, @m.Value],
  target : Map[String, @m.Value],
  ctx : Map[String, @m.Value],
) -> Unit raise MappingError {
  // mapField0 branch 1: mapping ref -> mapObjectField traversal = host
  if self.mapping is Some(_) {
    raise MappingError::ESubMappingHost(self.name)
  }
  // when guard (IEvalFunction, adjudication (c)) — falsy skips the field
  match self.when {
    Some(w) => if !(w.call)(source, @m.VNull).is_truthy() { return }
    None => ()
  }
  // 1. acquire the value: computeExpr (dynamic) or from (prop path)
  let mut value : @m.Value = match self.compute_expr {
    Some(ce) => (ce.call)(source, @m.VNull)
    None =>
      match self.from {
        Some(from) =>
          match get_prop_path(source, from) {
            Some(v) => v
            None => @m.VNull
          }
        None => @m.VNull
      }
  }
  // 2. defaultValue on empty
  if value.is_empty() {
    match self.default_value {
      Some(d) => value = d
      None => ()
    }
  }
  // 3. valueExpr transform
  match self.value_expr {
    Some(ve) => value = (ve.call)(source, value)
    None => ()
  }
  // 4. IValueMapper step
  match self.value_mapper {
    Some(mapper) => value = (mapper.map_fn)(value)
    None => ()
  }
  // 5. StdDataType convert (text-deserializer matrix projection)
  if self.data_type is Some(_) {
    value = std_convert(self.name, value, self.data_type)
  }
  // 6. ignoreWhenEmpty guard
  if self.ignore_when_empty && value.is_empty() {
    return
  }
  // 7. mandatory guard (ERR_RECORD_FIELD_IS_MANDATORY)
  if self.mandatory && value.is_empty() {
    raise MappingError::EFieldMandatory(self.name)
  }
  // 8. write: varName -> scope context, otherwise target prop + alias set
  match self.var_name {
    Some(var_name) => ctx.set(var_name, value)
    None => {
      target.set(self.name, value)
      for al in self.aliases {
        target.set(al, value)
      }
    }
  }
}

///|
/// Apply an ordered field list (mapObject field iteration order = declaration
/// order; first failure raises and stops the sequence — fail-fast like the
/// upstream executor loop).
pub fn apply_fields(
  fields : Array[FieldMapping],
  source : Map[String, @m.Value],
  target : Map[String, @m.Value],
  ctx : Map[String, @m.Value],
) -> Unit raise MappingError {
  for field in fields {
    field.apply_field(source, target, ctx)
  }
}
