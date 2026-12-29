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
  // 1. acquire the value: computeExpr (dynamic), flattenFrom parse
  // (FlattenListProcessor via RecordMappingTool.getFromValue), or from
  // (prop path)
  let mut value : @m.Value = match self.compute_expr {
    Some(ce) => (ce.call)(source, @m.VNull)
    None =>
      if self.flatten_from {
        @m.VList(
          flatten_list_parse(self.from_or_name(), source).map(fn(row) {
            @m.VMap(row)
          }),
        )
      } else if self.from is Some(from) {
        match get_prop_path(source, from) {
          Some(v) => v
          None => @m.VNull
        }
      } else {
        @m.VNull
      }
  }
  // 1b. itemMapping branch (mapField0 branch 1): Map/List values map every
  // element through the injected resolved item mapping; other shapes raise
  // ERR_RECORD_FIELD_NOT_COLLECTION_TYPE; null raises only when mandatory.
  match self.item_mapping {
    Some(item_mapping) =>
      match value {
        @m.VNull =>
          if self.mandatory {
            raise MappingError::EFieldMandatory(self.name)
          } else {
            return
          }
        @m.VMap(entries) => {
          let kept : Array[(String, @m.Value)] = []
          for k, v in entries {
            if self.filter_item(v) {
              let to : Map[String, @m.Value] = Map([])
              match v {
                @m.VMap(src) => item_mapping.map_object(src, to, ctx)
                _ =>
                  raise MappingError::EFieldNotCollectionType(
                    self.name,
                    v.scalar_label(),
                  )
              }
              kept.push((k, @m.VMap(to)))
            }
          }
          let mapped : Map[String, @m.Value] = Map([])
          for pair in kept {
            mapped.set(pair.0, pair.1)
          }
          target.set(self.name, @m.VMap(mapped))
          return
        }
        @m.VList(items) => {
          let kept = self.filter_items(items)
          let mapped : Array[Map[String, @m.Value]] = []
          for item in kept {
            let to : Map[String, @m.Value] = Map([])
            match item {
              @m.VMap(src) => item_mapping.map_object(src, to, ctx)
              _ =>
                raise MappingError::EFieldNotCollectionType(
                  self.name,
                  item.scalar_label(),
                )
            }
            mapped.push(to)
          }
          if self.flatten_to {
            flatten_list_generate(self.from_or_name(), mapped, target)
          } else {
            let rows : Array[@m.Value] = []
            for row in mapped {
              rows.push(@m.VMap(row))
            }
            target.set(self.name, @m.VList(rows))
          }
          return
        }
        other =>
          raise MappingError::EFieldNotCollectionType(
            self.name,
            other.scalar_label(),
          )
      }
    None => ()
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
  // 8. write: flattenTo -> `{prefix}-{index}-{prop}` keys; varName -> scope
  // context; otherwise target prop + alias set
  if self.flatten_to {
    match value {
      @m.VList(items) => {
        let rows : Array[Map[String, @m.Value]] = []
        for item in items {
          match item {
            @m.VMap(row) => rows.push(row)
            _ => ()
          }
        }
        flatten_list_generate(self.from_or_name(), rows, target)
      }
      _ => ()
    }
  } else {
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
}

///|
/// from-or-name prefix (upstream getFromOrName: from, else the field name).
fn FieldMapping::from_or_name(self : FieldMapping) -> String {
  match self.from {
    Some(from) => from
    None => self.name
  }
}

///|
/// Single-item filter for the map-entry itemMapping path (itemFilterExpr
/// applied per entry, same predicate as filter_items).
fn FieldMapping::filter_item(
  self : FieldMapping,
  item : @m.Value,
) -> Bool raise MappingError {
  match self.item_filter_expr {
    None => true
    Some(f) => (f.call)(Map([]), item).is_truthy()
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
