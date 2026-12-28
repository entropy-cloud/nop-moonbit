/// nop-compat runner core — builtin-model inventory family harness (WI1, model-compat).
///
/// Parse + validate the pinned 49-family disposition table carried by
/// `model_inventory_text()` (model_inventory_data.mbt) and expose the typed
/// reconciliation face required by plan Closed Adjudication ③④⑤:
/// - `parse_model_inventory` re-derives the rows from the embedded JSON and
///   enforces every invariant (frozen class vocabulary, per-family and global
///   count closure, out-of-scope carrier rules, deterministic order).
/// - `classify_family` is fail-closed (adjudication ⑤): a family value outside
///   the pinned 49-family enumeration returns a typed Err — never a silent
///   omission.
/// - `model_inventory_check` runs the full embedded reconciliation and is the
///   guard entry consumed by the ci-report runner-test chain.
///
/// Zero host reads, zero suite-mirror writes (read-only mirror); all numbers
/// are cold-start pinned values from the adjudication, re-verified by the
/// guard tests.

///|
/// Disposition class of one builtin-model family (adjudication ③, closed
/// vocabulary): full-load (加载校验) | eval (求值) | generate (生成投影) |
/// out-of-scope-carrier (范围外登记 carrier，§6 前端排除).
pub fn model_class_vocabulary() -> Array[String] {
  ["full-load", "eval", "generate", "out-of-scope-carrier"]
}

///|
/// One pinned family row: cold-start counted item split (src-first source vs
/// pin-era build copy), disposition classes, owning capability roadmap and —
/// for out-of-scope rows only — the registered carrier id.
pub(all) struct ModelFamilyRow {
  family : String
  total : Int32
  /// src-first source items (no `target` / `_tmp` path segment) — the
  /// nopDir-checkable subset eligible for hash recomputation.
  src : Int32
  /// Pin-era build-copy items (`target`/`_tmp` segments) — registered
  /// carriers (parity WI3 adjudication, carrier parity-wi4), never
  /// hash-recomputed here.
  build : Int32
  classes : Array[String]
  owner : String
  /// Mandatory iff classes == [out-of-scope-carrier], forbidden otherwise.
  carrier : String
}

///|
pub(all) struct ModelInventory {
  schema : String
  pinned_commit : String
  inventory_path : String
  nop_dir : String
  declared_families : Int32
  declared_items : Int32
  declared_src : Int32
  declared_build : Int32
  declared_orm : Int32
  rows : Array[ModelFamilyRow]
}

///|
fn mi_field(
  where_ : String,
  obj : Map[String, Json],
  key : String,
) -> Result[String, String] {
  match obj.get(key) {
    Some(Json::String(s)) => Ok(s)
    Some(_) => Err("\{where_}.\{key}: must be a string")
    None => Err("\{where_}: missing field '\{key}'")
  }
}

///|
fn mi_int(
  where_ : String,
  obj : Map[String, Json],
  key : String,
) -> Result[Int32, String] {
  match obj.get(key) {
    Some(Json::Number(d, ..)) => {
      let n = d.to_int()
      if n.to_double() == d {
        Ok(n)
      } else {
        Err("\{where_}.\{key}: must be an integer")
      }
    }
    Some(_) => Err("\{where_}.\{key}: must be a number")
    None => Err("\{where_}: missing field '\{key}'")
  }
}

///|
fn mi_array(
  where_ : String,
  obj : Map[String, Json],
  key : String,
) -> Result[Array[Json], String] {
  match obj.get(key) {
    Some(Json::Array(items)) => Ok(items)
    Some(_) => Err("\{where_}.\{key}: must be an array")
    None => Err("\{where_}: missing field '\{key}'")
  }
}

///|
fn mi_string_array(
  where_ : String,
  obj : Map[String, Json],
  key : String,
) -> Result[Array[String], String] {
  let items = match mi_array(where_, obj, key) {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let out : Array[String] = []
  for i, item in items {
    match item {
      Json::String(s) => out.push(s)
      _ => return Err("\{where_}.\{key}[\{i}]: must be a string")
    }
  }
  Ok(out)
}

///|
/// Parse + validate the embedded 49-family table. Every failure is a typed
/// Err; nothing panics, nothing is silently omitted.
pub fn parse_model_inventory(text : String) -> Result[ModelInventory, String] {
  let root : Json = @json.parse(text, preserve_number_repr=true) catch {
    e => return Err("model-inventory: invalid JSON (\{e})")
  }
  let obj = match as_obj("model-inventory", root) {
    Ok(m) => m
    Err(e) => return Err(e)
  }
  let schema = match mi_field("model-inventory", obj, "schema") {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  if schema != "nop-compat-model-inventory/1" {
    return Err(
      "model-inventory.schema: must be nop-compat-model-inventory/1, found '\{schema}'",
    )
  }
  let pinned_commit = match mi_field("model-inventory", obj, "pinnedCommit") {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let inventory_path = match mi_field("model-inventory", obj, "inventoryPath") {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let nop_dir = match mi_field("model-inventory", obj, "nopDir") {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let declared = match obj.get("declared") {
    Some(v) =>
      match as_obj("model-inventory.declared", v) {
        Ok(m) => m
        Err(e) => return Err(e)
      }
    None => return Err("model-inventory: missing field 'declared'")
  }
  let declared_families = match
    mi_int("model-inventory.declared", declared, "families") {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let declared_items = match
    mi_int("model-inventory.declared", declared, "items") {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let declared_src = match mi_int("model-inventory.declared", declared, "src") {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let declared_build = match
    mi_int("model-inventory.declared", declared, "build") {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let declared_orm = match mi_int("model-inventory.declared", declared, "orm") {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  let vocab = model_class_vocabulary()
  let rows_json = match mi_array("model-inventory", obj, "rows") {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  if rows_json.length() != declared_families {
    return Err(
      "model-inventory.rows: expected exactly \{declared_families} family rows, found \{rows_json.length()}",
    )
  }
  let rows : Array[ModelFamilyRow] = []
  let mut sum_total = 0
  let mut sum_src = 0
  let mut sum_build = 0
  let mut prev_family = ""
  for i, item in rows_json {
    let where_ = "model-inventory.rows[\{i}]"
    let robj = match as_obj(where_, item) {
      Ok(m) => m
      Err(e) => return Err(e)
    }
    let family = match mi_field(where_, robj, "family") {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    let total = match mi_int(where_, robj, "total") {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    let src = match mi_int(where_, robj, "src") {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    let build = match mi_int(where_, robj, "build") {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    let classes = match mi_string_array(where_, robj, "classes") {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    let owner = match mi_field(where_, robj, "owner") {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    let carrier = match mi_field(where_, robj, "carrier") {
      Ok(v) => v
      Err(e) => return Err(e)
    }
    if !mi_string_lt(prev_family, family) {
      return Err(
        "\{where_}.family '\{family}': rows must be unique and lexicographically ordered",
      )
    }
    prev_family = family
    if total != src + build {
      return Err(
        "\{where_}: total \{total} must equal src \{src} + build \{build}",
      )
    }
    if classes.is_empty() {
      return Err(
        "\{where_}.classes: at least one disposition class is required",
      )
    }
    for j, c in classes {
      if !vocab.contains(c) {
        return Err(
          "\{where_}.classes[\{j}]: '\{c}' is outside the frozen vocabulary full-load | eval | generate | out-of-scope-carrier",
        )
      }
      let mut seen = 0
      for c2 in classes {
        if c2 == c {
          seen += 1
        }
      }
      if seen != 1 {
        return Err("\{where_}.classes: duplicate class '\{c}'")
      }
    }
    let is_out_of_scope = classes.contains("out-of-scope-carrier")
    if is_out_of_scope {
      if classes.length() != 1 {
        return Err(
          "\{where_}: out-of-scope-carrier must be the only class (no full-load/eval/generate mixing)",
        )
      }
      if carrier == "" {
        return Err("\{where_}: out-of-scope-carrier row requires a carrier id")
      }
    } else if carrier != "" {
      return Err(
        "\{where_}: carrier id is only allowed on out-of-scope-carrier rows",
      )
    }
    if owner == "" {
      return Err(
        "\{where_}.owner: every family must name its owning roadmap work item",
      )
    }
    sum_total += total
    sum_src += src
    sum_build += build
    rows.push({ family, total, src, build, classes, owner, carrier, })
  }
  if sum_total != declared_items {
    return Err(
      "model-inventory: rows sum to \{sum_total} items, declared \{declared_items}",
    )
  }
  if sum_src != declared_src {
    return Err(
      "model-inventory: rows sum to \{sum_src} src items, declared \{declared_src}",
    )
  }
  if sum_build != declared_build {
    return Err(
      "model-inventory: rows sum to \{sum_build} build items, declared \{declared_build}",
    )
  }
  let orm_row = match lookup_family_row(rows, "orm") {
    Some(r) => r
    None => return Err("model-inventory: mandatory 'orm' family row missing")
  }
  if orm_row.total != declared_orm {
    return Err(
      "model-inventory: orm family total \{orm_row.total} must equal the corpus floor \{declared_orm} (check-inventory.mjs EXPECTED_ORM_COUNT)",
    )
  }
  Ok({
    schema,
    pinned_commit,
    inventory_path,
    nop_dir,
    declared_families,
    declared_items,
    declared_src,
    declared_build,
    declared_orm,
    rows,
  })
}

///|
/// Charwise lexicographic less-than (platform String relational comparison is
/// not lexicographic across toolchains — lesson-14 canonical-order discipline:
/// keep the contract ordering package-internal and explicit).
fn mi_string_lt(a : String, b : String) -> Bool {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  for i in 0..<n {
    let ca = match a.get_char(i) {
      Some(c) => c
      None => return false
    }
    let cb = match b.get_char(i) {
      Some(c) => c
      None => return false
    }
    if ca != cb {
      return ca < cb
    }
  }
  a.length() < b.length()
}

///|
fn lookup_family_row(
  rows : Array[ModelFamilyRow],
  family : String,
) -> ModelFamilyRow? {
  for r in rows {
    if r.family == family {
      return Some(r)
    }
  }
  None
}

///|
/// The embedded, validated table.
pub fn model_inventory_record() -> Result[ModelInventory, String] {
  parse_model_inventory(model_inventory_text())
}

///|
/// Fail-closed family lookup (adjudication ⑤): any family value outside the
/// pinned 49-family enumeration is a typed Err, never a silent omission.
pub fn classify_family(family : String) -> Result[ModelFamilyRow, String] {
  let inv = match model_inventory_record() {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  match lookup_family_row(inv.rows, family) {
    Some(r) => Ok(r)
    None =>
      Err(
        "model-inventory: unknown family '\{family}' — outside the pinned 49-family enumeration (fail-closed)",
      )
  }
}

///|
/// Full embedded reconciliation: parse + every structural invariant. Used by
/// the guard tests and reported through the ci-report chain.
pub fn model_inventory_check() -> Result[Unit, String] {
  let inv = match model_inventory_record() {
    Ok(v) => v
    Err(e) => return Err(e)
  }
  if inv.rows.length() != 49 {
    return Err("model-inventory: expected the pinned 49 families")
  }
  Ok(())
}
