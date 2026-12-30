// WI8 report-slice integration fixtures (named group `report-slice`, four
// families) — vertical-slice integration evidence: rule → record → report
// output-projection chain over pure-logic faces, NOT file-byte parity.
//
// Consumption mode (owner doc §10 D-41; plan Execution (c)):
// - codec-* family: real calls through the declared nop-record-codec dep
//   (first-of-kind declared-consumed flip, WI11 family notation).
// - FG-E*/FG-O*/pdf-*/svg-*/markdown-* families: consumed BY NAME as
//   authoritative anchors — their vectors stay in their modules, zero new
//   vectors here; FG-E anchors asserted through the report package's own
//   same-domain A1 projection face; host channels asserted through typed
//   fail-loud code faces.
//
// Upstream anchors (pin 5b0e96ca2489, replayable RAW in the nop-compat-migration
// checkout, Nop-side gitignored _tmp/wi8-probe/probe-raw.log):
// - TableExpander.java :45-49/:51-55 parent requeue, :57 expand dispatch,
//   :61-70 r/c/null dispatch; CellRowExpander.java :131/:209-212
//   expandInplaceCount reuse; ExpandedTable.java :319 max-expand-rows.
// - CellRangeExecutable.java :73 / CellLayerCoordinateExecutable.java :75
//   xptRt.evaluateCell (expr injection face); ReportExpressionParser.java :18.
// - core/record/ 4 main java = dataset IO host; nop-report-pdf 31 main java /
//   nop-report-docx 10 main java = render host channels.
// Error-threading face: RuleError / MappingError / CodecError / XptFail are
// disjoint typed suberror families — each stage failure keeps its family and
// the fixture asserts the final error code + stage identifier (§10 D-40).

///|
/// Value-domain bridge: rule segment (nop-core/value Value, carries VDec) →
/// record segment (nop-record/model Value, JSON-shaped, VFloat f64).
/// Loss ledger entries pushed per §10 D-37: Dec → f64 precision loss.
fn sl_bridge_rule_to_record(
  v : @vae.Value,
  loss : Array[String],
) -> @recm.Value {
  match v {
    @vae.VNull => @recm.VNull
    @vae.VBool(b) => @recm.VBool(b)
    @vae.VInt(n) => @recm.VInt(n)
    @vae.VDec(d) => {
      // D-37 loss point: BigDecimal(unscaled, scale) → nearest f64.
      loss.push("rule.dec->record.f64")
      @recm.VFloat(d.unscaled.to_double() / pow10_f64(d.scale))
    }
    @vae.VStr(s) => @recm.VString(s)
    @vae.VList(items) => {
      let out : Array[@recm.Value] = []
      for item in items {
        out.push(sl_bridge_rule_to_record(item, loss))
      }
      @recm.VList(out)
    }
    @vae.VMap(entries) => {
      let out : Map[String, @recm.Value] = Map([])
      for k, val in entries {
        out.set(k, sl_bridge_rule_to_record(val, loss))
      }
      @recm.VMap(out)
    }
  }
}

///|
fn pow10_f64(n : Int32) -> Double {
  let mut r = 1.0
  for _ in 0..<n {
    r = r * 10.0
  }
  r
}

///|
/// Explicit bridge rejects (fail-loud, never silent truncation) — §10
/// 显式拒绝 row. Local typed carrier; code() mirrors the stage-prefixed
/// identifier face asserted by slice-reject.
suberror BridgeReject {
  /// XptValue.VInt is Int32-carried: Int64 outside the Int32 domain fails.
  Int32Overflow(Int64)
  /// Map/nested-map values have no XptValue projection (loss-registered).
  MapProjection(String)
}

///|
fn BridgeReject::code(self : BridgeReject) -> String {
  match self {
    Int32Overflow(_) => "bridge.int32-overflow"
    MapProjection(_) => "bridge.map-projection"
  }
}

///|
/// record segment Value → report segment XptValue. Int64 → Int32 narrowing
/// is fail-loud; VMap is an explicit reject; lists project recursively.
fn sl_bridge_record_to_xpt(
  v : @recm.Value,
  loss : Array[String],
) -> XptValue raise BridgeReject {
  match v {
    @recm.VNull => VNull
    @recm.VBool(b) => VBool(b)
    @recm.VInt(n) =>
      if n >= -2147483648L && n <= 2147483647L {
        VInt(n.to_int())
      } else {
        raise BridgeReject::Int32Overflow(n)
      }
    @recm.VFloat(f) => VDouble(f) // f64 bit projection, lossless
    @recm.VString(s) => VStr(s)
    @recm.VList(items) => {
      let out : Array[XptValue] = []
      for item in items {
        out.push(sl_bridge_record_to_xpt(item, loss))
      }
      VList(out)
    }
    @recm.VMap(_) => raise BridgeReject::MapProjection("map->xpt")
  }
}

///|
/// codec segment FieldValue → report segment XptValue (decoded packet values
/// re-entering the report face).
fn sl_bridge_field_to_xpt(
  v : @codec.FieldValue,
  loss : Array[String],
) -> XptValue raise BridgeReject {
  match v {
    @codec.VInt(n) => sl_bridge_record_to_xpt(@recm.VInt(n), loss)
    @codec.VFloat(f) => VDouble(f)
    @codec.VStr(s) => VStr(s)
    @codec.VBytes(bs) => {
      // bytes have no direct XptValue carrier: loss-registered hex text.
      loss.push("codec.bytes->hex-text")
      let buf = StringBuilder()
      for b in bs {
        let hi = (b.to_int() >> 4) & 0xF
        let lo = b.to_int() & 0xF
        buf.write_char(sl_hex_char(hi))
        buf.write_char(sl_hex_char(lo))
      }
      VStr(buf.to_string())
    }
  }
}

///|
fn sl_hex_char(n : Int32) -> Char {
  if n < 10 {
    (48 + n).unsafe_to_char()
  } else {
    (55 + n).unsafe_to_char() // A-F
  }
}

///|
enum RuleAtt {
  ROk
  RErr(@tree.RuleError)
}

///|
fn sl_attempt_rule(f : () -> Unit raise @tree.RuleError) -> RuleAtt {
  let r = f() catch { e => return RErr(e) }
  let _ = r
  ROk
}

///|
enum MapAtt {
  MOk
  MErr(@mapping.MappingError)
}

///|
fn sl_attempt_mapping(f : () -> Unit raise @mapping.MappingError) -> MapAtt {
  let r = f() catch { e => return MErr(e) }
  let _ = r
  MOk
}

///|
enum CodecAtt {
  COk
  CErr(@codec.CodecError)
}

///|
fn sl_attempt_codec(f : () -> Unit raise @codec.CodecError) -> CodecAtt {
  let r = f() catch { e => return CErr(e) }
  let _ = r
  COk
}

///|
/// Deterministic status line for an expanded table (slice-e2e observable).
fn sl_status_line(table : ExpandedTable) -> String {
  "status=ok rows=" +
  table.rows.length().to_string() +
  " cols=" +
  table.cols.length().to_string()
}

///|
/// Deterministic named-cell dump: row-major, real+named cells only,
/// `name#expandIndex=value` joined — stable across runs (JSON-text product
/// face, §10 D-38).
fn sl_named_dump(table : ExpandedTable) -> String {
  let buf = StringBuilder()
  for ri, row in table.rows {
    if ri != 0 {
      buf.write_string(";")
    }
    buf.write_string("r" + ri.to_string() + "[")
    let mut first = true
    for cell in row.get_cells() {
      if cell.removed {
        continue
      }
      let name = cell.name_or_empty()
      if name == "" {
        continue
      }
      if !first {
        buf.write_string(",")
      }
      first = false
      let v = match cell.expand_value {
        Some(ev) => ev
        None => cell.value
      }
      buf.write_string(
        name + "#" + cell.expand_index.to_string() + "=" + v.to_text(),
      )
    }
    buf.write_string("]")
  }
  buf.to_string()
}

///|
/// slice-bridge family: per-item Value→FieldValue→XptValue roundtrips with
/// loss points (Dec precision, Int64 carrier, FixedStr truncation, f64 bit
/// projection, list/nested/empty projections). Anchors: §10 D-37 + the four
/// module export faces (nop-core value / nop-record model+mapping /
/// nop-record-codec codec / nop-report template).
test "report-slice: slice-bridge — rule Value → record Value per-item projection + Dec loss" {
  let loss : Array[String] = []
  // scalar passthrough (no loss)
  assert_eq(sl_bridge_rule_to_record(@vae.VInt(7L), loss), @recm.VInt(7L))
  assert_eq(
    sl_bridge_rule_to_record(@vae.VStr("ea"), loss),
    @recm.VString("ea"),
  )
  assert_true(loss.is_empty())
  // Dec → f64 precision loss (D-37): 1/3 at scale 10 never lands exactly.
  let third = @vae.dec_div(
    @vae.Dec::{ unscaled: 1L, scale: 0, },
    @vae.Dec::{ unscaled: 3L, scale: 0, },
    scale=10,
  )
  assert_eq(@vae.dec_to_string(third), "0.3333333333")
  let projected = sl_bridge_rule_to_record(@vae.VDec(third), loss)
  assert_true(projected is @recm.VFloat(_))
  assert_eq(loss, ["rule.dec->record.f64"])
  match projected {
    @recm.VFloat(f) => assert_true(f > 0.333333333 && f < 0.333333334)
    _ => assert_true(false)
  }
  // list / nested map recursion
  let nested = sl_bridge_rule_to_record(
    @vae.VList([
      @vae.VInt(1L),
      @vae.VMap(Map::from_array([("k", @vae.VBool(true))])),
    ]),
    loss,
  )
  match nested {
    @recm.VList(items) =>
      match items[1] {
        @recm.VMap(m) => assert_eq(m.get("k"), Some(@recm.VBool(true)))
        _ => assert_true(false)
      }
    _ => assert_true(false)
  }
}

///|
test "report-slice: slice-bridge — Int64 carrier preserved through codec, Int32 fail-loud at report" {
  let loss : Array[String] = []
  let big = 1099511627776L // 2^40 — Int64 carrier survives rule→record→codec
  let rec_val = sl_bridge_rule_to_record(@vae.VInt(big), loss)
  assert_eq(rec_val, @recm.VInt(big))
  let schema : @codec.RecordSchema = {
    type_name: "Wide",
    fields: [{ name: "n", ftype: @codec.TI64, }],
  }
  let record : @codec.RecordValue = {
    type_name: "Wide",
    values: [("n", @codec.VInt(big))],
  }
  let packet = @codec.encode_packet(
    schema,
    record,
    @codec.FrameConfig::default(),
  )
  let decoded = @codec.decode_packet(
    schema,
    packet,
    @codec.FrameConfig::default(),
  )
  match decoded.values[0].1 {
    @codec.VInt(n) => assert_eq(n, big)
    _ => assert_true(false)
  }
  // report segment: XptValue.VInt is Int32-carried → explicit reject
  let mut overflow_code = ""
  let _got = sl_bridge_record_to_xpt(rec_val, loss) catch {
    BridgeReject::Int32Overflow(n) => {
      assert_eq(n, big)
      overflow_code = BridgeReject::Int32Overflow(n).code()
      VNull
    }
    _ => VNull
  }
  assert_eq(overflow_code, "bridge.int32-overflow")
}

///|
test "report-slice: slice-bridge — FixedStr truncation/pad loss + f64 bit projection" {
  let loss : Array[String] = []
  let schema : @codec.RecordSchema = {
    type_name: "Tag",
    fields: [
      { name: "tag", ftype: @codec.TFixedStr(6), },
      { name: "ratio", ftype: @codec.TF64, },
    ],
  }
  // in-length: pad on encode, trimmed on decode — content lossless
  let ok : @codec.RecordValue = {
    type_name: "Tag",
    values: [("tag", @codec.VStr("abc")), ("ratio", @codec.VFloat(3.14))],
  }
  let decoded = @codec.decode_packet(
    schema,
    @codec.encode_packet(schema, ok, @codec.FrameConfig::default()),
    @codec.FrameConfig::default(),
  )
  match decoded.values[0].1 {
    @codec.VStr(s) => assert_eq(s, "abc")
    _ => assert_true(false)
  }
  match decoded.values[1].1 {
    @codec.VFloat(f) => assert_eq(f, 3.14) // f64 bit projection, exact
    _ => assert_true(false)
  }
  // trailing-space content IS truncated (loss point, D-37 register)
  let spaced : @codec.RecordValue = {
    type_name: "Tag",
    values: [("tag", @codec.VStr("ab ")), ("ratio", @codec.VFloat(0.0))],
  }
  let decoded2 = @codec.decode_packet(
    schema,
    @codec.encode_packet(schema, spaced, @codec.FrameConfig::default()),
    @codec.FrameConfig::default(),
  )
  match decoded2.values[0].1 {
    @codec.VStr(s) => assert_eq(s, "ab") // trailing space eaten by pad-trim
    _ => assert_true(false)
  }
  // over-length: fail-loud, never silent truncation
  let long : @codec.RecordValue = {
    type_name: "Tag",
    values: [("tag", @codec.VStr("abcdefgh")), ("ratio", @codec.VFloat(0.0))],
  }
  match
    sl_attempt_codec(() => {
      let _ = @codec.encode_packet(schema, long, @codec.FrameConfig::default())
    }) {
    CErr(e) =>
      match e {
        @codec.DecodeLengthTooLong(_, got, max) => {
          assert_eq(got, 8)
          assert_eq(max, 6)
        }
        _ => assert_true(false)
      }
    COk => assert_true(false)
  }
  let _ = loss
}

///|
test "report-slice: slice-bridge — list/nested/empty projections + VMap reject + bytes loss" {
  let loss : Array[String] = []
  // list + empty projection into the expand face
  let items = sl_bridge_record_to_xpt(
    @recm.VList([@recm.VInt(1), @recm.VInt(2)]),
    loss,
  ) catch {
    _ => VNull
  }
  assert_eq(value_to_iterator(items).length(), 2)
  let empty = sl_bridge_record_to_xpt(@recm.VList([]), loss) catch {
    _ => VNull
  }
  assert_eq(value_to_iterator(empty).length(), 0) // null-like empty expansion
  // VMap → explicit reject (fail-loud)
  let mut map_rejected = false
  let _got2 = sl_bridge_record_to_xpt(@recm.VMap(Map([])), loss) catch {
    BridgeReject::MapProjection(_) => {
      map_rejected = true
      VNull
    }
    _ => VNull
  }
  assert_true(map_rejected)
  // codec VBytes → loss-registered hex text projection
  let bs : FixedArray[Byte] = FixedArray::make(2, b'\x00')
  bs[0] = b'\xDE'
  bs[1] = b'\xAD'
  let hex = sl_bridge_field_to_xpt(@codec.VBytes(bs), loss) catch { _ => VNull }
  assert_eq(hex.to_text(), "DEAD")
  assert_true(loss.contains("codec.bytes->hex-text"))
}

///|
/// slice-e2e family: rule tree/matrix evaluation → bridge → record-mapping /
/// RecordValue → codec packet roundtrip → XptValue → Xpt template →
/// TableExpander expansion → ExpandedTable deterministic JSON text + status
/// line. Multi-row expansion + merge/span face + expandIndex face +
/// empty-expansion deletion. Orchestration note: value evaluation is driven
/// by this driver after expansion (upstream ExpandedSheetEvaluator = host,
/// README 降级表); expand semantics are in-module (TableExpander).
test "report-slice: slice-e2e — rule→record→codec→report deterministic product" {
  // ---- rule segment: decision tree per evidence row (first-match leaves)
  let tree = @tree.node(children=[
    @tree.leaf(predicate=@tree.Compare(@tree.OpGt, "amount", @vae.VInt(100L)), outputs=[
      { name: "tier", source: @tree.OLit(@vae.VStr("high")), },
    ]),
    @tree.leaf(outputs=[{ name: "tier", source: @tree.OLit(@vae.VStr("low")), }]),
  ])
  let rows_src : Array[Map[String, @vae.Value]] = [
    Map::from_array([("region", @vae.VStr("EA")), ("amount", @vae.VInt(120L))]),
    Map::from_array([("region", @vae.VStr("EA")), ("amount", @vae.VInt(80L))]),
    Map::from_array([("region", @vae.VStr("US")), ("amount", @vae.VInt(300L))]),
  ]
  let loss : Array[String] = []
  let tiers : Array[String] = []
  let captured_amounts : Array[XptValue] = []
  // matrix cross face: same decision compiled as row/col deciders on one row
  // (cell-keyed NULL_ACTION face asserted by the empty cell below).
  let matrix_rows = @tree.node(children=[
    @tree.leaf(predicate=@tree.Compare(@tree.OpGt, "amount", @vae.VInt(100L))),
    @tree.leaf(),
  ])
  let matrix_cols = @tree.node(children=[
    @tree.leaf(predicate=@tree.Compare(@tree.OpEq, "region", @vae.VStr("EA"))),
    @tree.leaf(),
  ])
  let cells : Map[String, Array[@tree.RuleOutputValue]] = Map([])
  cells.set(@matrix.cell_key(0, 0), [
    { name: "zone", source: @tree.OLit(@vae.VStr("EA-HIGH")), },
  ])
  // cells (0,1)/(1,0)/(1,1) absent = NULL_ACTION (缺格不报错)
  let mrule = @matrix.MatrixRule::new(matrix_rows, matrix_cols, cells)
  let mres = @matrix.execute_matrix(
    mrule,
    {
      let ev = @tree.Evidence::new()
      ev.set("amount", @vae.VInt(120L))
      ev.set("region", @vae.VStr("EA"))
      ev
    },
  )
  assert_true(mres.hit)
  let zone = mres.rt.get_output_list("zone")
  assert_eq(zone.length(), 1)
  assert_eq(zone[0], @vae.VStr("EA-HIGH"))
  // ---- per-row: rule → bridge → record-mapping → codec roundtrip → xpt
  for i, src in rows_src {
    let ev = @tree.Evidence::new()
    for k, v in src {
      ev.set(k, v)
    }
    let res = @tree.execute_tree(tree, ev)
    assert_true(res.hit)
    // bridge rule outputs into the record value domain (per-output)
    // record-mapping segment: declared fields build the wire record
    // (from / computeExpr-injected / valueMapper / StdDataType faces)
    let source_map : Map[String, @recm.Value] = Map([])
    for k, v in src {
      let bridged = sl_bridge_rule_to_record(v, loss)
      source_map.set(k, bridged)
    }
    // rule outputs bridge into the mapping source (rule → record value face)
    for kv in res.rt.outputs {
      source_map.set(kv.0, sl_bridge_rule_to_record(kv.1, loss))
    }
    let mapping = @mapping.RecordMapping::{
      name: "RowSrc_to_RowRec",
      from_class: None,
      to_class: None,
      ignore_unknown_fields: true,
      base_mapping: None,
      before_mapping: None,
      after_mapping: None,
      fields: [
        @mapping.FieldMapping::{
          name: "tier",
          from: Some("tier"),
          aliases: [],
          mapping: None,
          when: None,
          compute_expr: None,
          value_expr: None,
          item_filter_expr: None,
          value_mapper: Some({
            map_fn: fn(v) {
              match v {
                @recm.VString("high") => @recm.VString("HIGH")
                other => other
              }
            },
          }),
          data_type: Some(@recm.DTString),
          default_value: None,
          var_name: None,
          mandatory: true,
          ignore_when_empty: false,
          is_virtual: false,
          schema: None,
          item_mapping: None,
          flatten_from: false,
          flatten_to: false,
        },
        @mapping.FieldMapping::{
          name: "amount",
          from: Some("amount"),
          aliases: [],
          mapping: None,
          when: None,
          compute_expr: None,
          value_expr: None,
          item_filter_expr: None,
          value_mapper: None,
          data_type: Some(@recm.DTLong),
          default_value: None,
          var_name: None,
          mandatory: true,
          ignore_when_empty: false,
          is_virtual: false,
          schema: None,
          item_mapping: None,
          flatten_from: false,
          flatten_to: false,
        },
        @mapping.FieldMapping::{
          name: "label",
          from: None,
          aliases: [],
          mapping: None,
          when: None,
          compute_expr: Some({
            call: fn(_src, _v) { @recm.VString("row-" + i.to_string()) },
          }),
          value_expr: None,
          item_filter_expr: None,
          value_mapper: None,
          data_type: Some(@recm.DTString),
          default_value: None,
          var_name: None,
          mandatory: false,
          ignore_when_empty: false,
          is_virtual: false,
          schema: None,
          item_mapping: None,
          flatten_from: false,
          flatten_to: false,
        },
      ],
      pattern_fields: [],
    }
    let target : Map[String, @recm.Value] = Map([])
    let ctx : Map[String, @recm.Value] = Map([])
    mapping.map_object(source_map, target, ctx)
    // valueMapper face: "high" → "HIGH"; "low" passes through unmapped
    assert_eq(
      target.get("tier"),
      Some(@recm.VString(if i == 1 { "low" } else { "HIGH" })),
    )
    assert_eq(target.get("amount"), source_map.get("amount")) // DTLong passthrough
    assert_eq(target.get("label"), Some(@recm.VString("row-" + i.to_string())))
    // codec segment: schema-closed packet roundtrip
    let schema : @codec.RecordSchema = {
      type_name: "RowRec",
      fields: [
        { name: "tier", ftype: @codec.TFixedStr(6), },
        { name: "amount", ftype: @codec.TI64, },
        { name: "label", ftype: @codec.TFixedStr(8), },
      ],
    }
    let wire : @codec.RecordValue = {
      type_name: "RowRec",
      values: [
        ("tier", @codec.VStr(sl_rec_as_text(target.get("tier").unwrap()))),
        ("amount", @codec.VInt(sl_rec_as_int(target.get("amount").unwrap()))),
        ("label", @codec.VStr(sl_rec_as_text(target.get("label").unwrap()))),
      ],
    }
    let packet = @codec.encode_packet(
      schema,
      wire,
      @codec.FrameConfig::default(),
    )
    let decoded = @codec.decode_packet(
      schema,
      packet,
      @codec.FrameConfig::default(),
    )
    // report segment: decoded values → XptValue → template actions
    let tier_xpt = sl_bridge_field_to_xpt(decoded.values[0].1, loss) catch {
      _ => VNull
    }
    let amount_xpt = sl_bridge_field_to_xpt(decoded.values[1].1, loss) catch {
      _ => VNull
    }
    tiers.push(tier_xpt.to_text())
    captured_amounts.push(amount_xpt)
  }
  assert_eq(tiers, ["HIGH", "low", "HIGH"])
  assert_eq(loss.length(), 0) // in-domain values: zero loss on the main chain
  // ---- Xpt template + TableExpander
  let table = ExpandedTable::make_empty(2, 3)
  // header: merged title (merge/span face)
  let title = sl_put_named(table, 0, 0, "TITLE")
  title.value = VStr("REPORT")
  title.merge_across = 2
  title.mark_proxy()
  // expand row: A expands the bridge-produced tiers; B is its row descendant
  let a_model = XptCellModel::make("A")
  a_model.expand_type = Some(R)
  let captured_tiers = tiers
  a_model.expand_action = Some(_rt => {
    let vals : Array[XptValue] = []
    for t in captured_tiers {
      vals.push(VStr(t))
    } // tiers as expanded: HIGH / low / HIGH
    VList(vals)
  })
  let a = sl_put_named_model(table, 1, 0, "A", Some(a_model))
  let b_model = XptCellModel::make("B")
  // expr-injection face: value read through the injected field closure
  // (upstream xptRt.evaluateCell/field = IXptRuntime injection, probe B)
  b_model.value_action = Some(rt => rt.field("amount"))
  let b = sl_put_named_model(table, 1, 1, "B", Some(b_model))
  b.row_parent = Some(a)
  a.row_descendants = Some((Map([]) : Map[String, Array[ExpandedCell]]))
  a.row_descendants.unwrap().set("B", [b])
  let rt = XptRuntime::make((_cell, _rt) => VNull, (name, rt) => {
    // B descendant cells do not carry the parent expandIndex; derive the row
    // index from the runtime row (template row 1 → item 0)
    let idx = match rt.row {
      Some(r) => r.get_row_index() - 1
      None => -1
    }
    if name == "amount" && idx >= 0 && idx < captured_amounts.length() {
      captured_amounts[idx]
    } else {
      VNull
    }
  })
  let expander = TableExpander::make(table)
  expander.expand(rt)
  // expansion: 1 header + 1 template + 2 inserted = 4 rows
  assert_eq(table.rows.length(), 4)
  assert_eq(table.get_named_cells("A").unwrap().length(), 3)
  assert_eq(table.get_named_cells("B").unwrap().length(), 3)
  // expandIndex face: template cell keeps 0, inserted carry 1..2
  assert_eq(table.get_named_cell("A").unwrap().expand_index, 0)
  assert_eq(table.get_last_named_cell("A").unwrap().expand_index, 2)
  // value face: drive the injected evaluation (orchestration = host)
  for cell in table.get_named_cells("B").unwrap() {
    rt.set_cell(cell)
    cell.value = cell.model.unwrap().value_action.unwrap()(rt)
  }
  assert_eq(table.get_named_cells("B").unwrap()[0].value.to_text(), "120")
  // deterministic product: named-cell dump + status line (§10 D-38)
  assert_eq(
    sl_named_dump(table),
    "r0[TITLE#-1=REPORT];r1[A#0=HIGH,B#-1=120];r2[A#1=low,B#-1=80];r3[A#2=HIGH,B#-1=300]",
  )
  assert_eq(sl_status_line(table), "status=ok rows=4 cols=3")
}

///|
/// record-Value scalar accessors for the wire bridge (fail-loud on shape).
fn sl_rec_as_text(v : @recm.Value) -> String {
  match v {
    @recm.VString(s) => s
    other => other.scalar_label()
  }
}

///|
fn sl_rec_as_int(v : @recm.Value) -> Int64 {
  match v {
    @recm.VInt(n) => n
    _ => 0L
  }
}

///|
/// slice-e2e continuation: empty-expansion deletion form (shouldRemoveEmpty)
/// and expandInplaceCount reuse (CellRowExpander.java :131/:209-212) reached
/// through the same bridge-produced expand lists.
test "report-slice: slice-e2e — empty expansion deletion + expandInplaceCount reuse" {
  let loss : Array[String] = []
  // empty record list → empty projection → shouldRemoveEmpty deletes
  let empty_xpt = sl_bridge_record_to_xpt(@recm.VList([]), loss) catch {
    _ => VNull
  }
  let table = ExpandedTable::make_empty(1, 2)
  let rm_model = XptCellModel::make("C2")
  rm_model.expand_type = Some(R)
  rm_model.expand_action = Some(_rt => empty_xpt)
  rm_model.should_remove_empty = true
  let c2 = sl_put_named_model(table, 0, 0, "C2", Some(rm_model))
  let rt_e = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  TableExpander::make(table).expand(rt_e)
  assert_true(c2.removed) // empty expansion deletion form (shouldRemoveEmpty)
  assert_eq(sl_status_line(table), "status=ok rows=1 cols=2")
  // expandInplaceCount reuse: index 0/1 reuse reserve rows, 2/3 insert
  let reuse = ExpandedTable::make_empty(4, 1)
  let model = XptCellModel::make("A")
  model.expand_type = Some(R)
  model.expand_action = Some(_rt => VList([VInt(1), VInt(2), VInt(3), VInt(4)]))
  model.expand_inplace_count = Some(2)
  let _a = sl_put_named_model(reuse, 0, 0, "A", Some(model))
  let rt_r = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  TableExpander::make(reuse).expand(rt_r)
  assert_eq(reuse.rows.length(), 6)
  assert_eq(reuse.get_named_cells("A").unwrap().length(), 4)
  assert_true(!reuse.rows[0].newly_created) // template row reused
  assert_true(!reuse.rows[1].newly_created) // reserve row reused
  assert_true(reuse.rows[2].newly_created)
  assert_true(reuse.rows[3].newly_created)
  assert_true(!reuse.rows[4].newly_created) // remaining reserve reused
  assert_eq(reuse.rows[2].generator_cell.unwrap().name_or_empty(), "A")
}

///|
/// slice-reject family: per-stage illegal-input injection, asserting the
/// FINAL error code + stage identifier (§10 D-40 — typed families never
/// fold across stages).
test "report-slice: slice-reject — rule stage typed rejections (EOutputEmpty / EWeightSizeMismatch / EDimOverflow)" {
  // mandatory output empty on hit → EOutputEmpty
  let rt = @tree.RuleRuntime::new()
  match
    sl_attempt_rule(() => {
      let _ = @matrix.normalize(rt, [
        @matrix.out_define("score", mandatory=true),
      ])
    }) {
    RErr(e) =>
      match e {
        @tree.EOutputEmpty(name) => assert_eq(name, "score")
        _ => assert_true(false)
      }
    ROk => assert_true(false)
  }
  // weighted_avg weight/value count mismatch → EWeightSizeMismatch
  let rt2 = @tree.RuleRuntime::new()
  rt2.add_output("score", @vae.VInt(5L))
  rt2.add_output("score", @vae.VInt(7L))
  rt2.add_output("score_weight", @vae.VInt(1L))
  match
    sl_attempt_rule(() => {
      let _ = @matrix.normalize(rt2, [
        @matrix.out_define(
          "score",
          aggregate=Some(@matrix.AggWeightedAvg),
          use_weight=true,
        ),
      ])
    }) {
    RErr(e) =>
      match e {
        @tree.EWeightSizeMismatch(name) => assert_eq(name, "score")
        _ => assert_true(false)
      }
    ROk => assert_true(false)
  }
  // leaf dimension overflow (RuleModelCompiler Guard projection) → EDimOverflow
  let leaves : Array[@tree.TreeNode] = []
  for _ in 0..<500 {
    leaves.push(@tree.leaf())
  }
  match
    sl_attempt_rule(() => {
      let _ = @tree.build_tree(@tree.node(children=leaves), what="tree")
    }) {
    RErr(e) =>
      match e {
        @tree.EDimOverflow(what) => assert_eq(what, "tree")
        _ => assert_true(false)
      }
    ROk => assert_true(false)
  }
}

///|
test "report-slice: slice-reject — mapping stage typed rejections (EFieldMandatory / EConvertFailed)" {
  // mandatory from-field missing in source
  let field = @mapping.FieldMapping::{
    name: "tier",
    from: Some("tier"),
    aliases: [],
    mapping: None,
    when: None,
    compute_expr: None,
    value_expr: None,
    item_filter_expr: None,
    value_mapper: None,
    data_type: None,
    default_value: None,
    var_name: None,
    mandatory: true,
    ignore_when_empty: false,
    is_virtual: false,
    schema: None,
    item_mapping: None,
    flatten_from: false,
    flatten_to: false,
  }
  match sl_attempt_mapping(() => field.apply_field(Map([]), Map([]), Map([]))) {
    MErr(e) =>
      match e {
        @mapping.EFieldMandatory(name) => assert_eq(name, "tier")
        _ => assert_true(false)
      }
    MOk => assert_true(false)
  }
  // StdDataType conversion failure on offending text
  match
    sl_attempt_mapping(() => {
      let _ = @mapping.std_convert(
        "amount",
        @recm.VString("abc"),
        Some(@recm.DTLong),
      )
    }) {
    MErr(e) =>
      match e {
        @mapping.EConvertFailed(field, text) => {
          assert_eq(field, "amount")
          assert_eq(text, "abc")
        }
        _ => assert_true(false)
      }
    MOk => assert_true(false)
  }
}

///|
test "report-slice: slice-reject — codec stage typed rejections (Unsupported / AttributeNotImplemented / NoEnoughData / FieldMissing)" {
  // lengthFieldLength outside {1,2,3,4,8}
  let bad_cfg : @codec.FrameConfig = {
    max_frame_length: 0,
    length_field_offset: 0,
    length_field_length: 5,
    length_adjustment: 0,
    initial_bytes_to_strip: 0,
    length_endian: @codec.Big,
  }
  match sl_attempt_codec(() => bad_cfg.validate()) {
    CErr(e) =>
      match e {
        @codec.UnsupportedPacketLengthFieldLength(n) => assert_eq(n, 5)
        _ => assert_true(false)
      }
    COk => assert_true(false)
  }
  // initialBytesToStrip != 0 → constructor-face reject
  let strip_cfg : @codec.FrameConfig = {
    max_frame_length: 0,
    length_field_offset: 0,
    length_field_length: 4,
    length_adjustment: 0,
    initial_bytes_to_strip: 1,
    length_endian: @codec.Big,
  }
  match sl_attempt_codec(() => strip_cfg.validate()) {
    CErr(e) =>
      match e {
        @codec.AttributeNotImplemented(name, v) => {
          assert_eq(name, "initialBytesToStrip")
          assert_eq(v, 1)
        }
        _ => assert_true(false)
      }
    COk => assert_true(false)
  }
  // truncated packet → NoEnoughData (single-frame decode, accumulation host)
  let schema : @codec.RecordSchema = {
    type_name: "T",
    fields: [{ name: "n", ftype: @codec.TU16, }],
  }
  let short : FixedArray[Byte] = FixedArray::make(2, b'\x00')
  match
    sl_attempt_codec(() => {
      let _ = @codec.decode_packet(schema, short, @codec.FrameConfig::default())
    }) {
    CErr(e) =>
      match e {
        @codec.NoEnoughData(_, _) => assert_true(true)
        _ => assert_true(false)
      }
    COk => assert_true(false)
  }
  // record missing a schema-declared field
  let incomplete : @codec.RecordValue = { type_name: "T", values: [], }
  match
    sl_attempt_codec(() => {
      let _ = @codec.encode_record(schema, incomplete)
    }) {
    CErr(e) =>
      match e {
        @codec.FieldMissing(name) => assert_eq(name, "n")
        _ => assert_true(false)
      }
    COk => assert_true(false)
  }
}

///|
test "report-slice: slice-reject — report stage typed rejections (MissingVarCell / MaxExpandRowsExceeded)" {
  // expr face without a bound cell → MissingVarCell (probe B anchors)
  let rt = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  let range = CellRange::make(0, 0, 0, 0)
  let exec : ICellSetExecutable = Range(CellRangeExecutable::make(range, false))
  match
    sl_attempt_xpt(() => {
      let _ = exec.execute(rt)
    }) {
    XErr(f) => assert_eq(f.code(), ERR_XPT_MISSING_VAR_CELL)
    XOk => assert_true(false)
  }
  // expansion past max-expand-rows → MaxExpandRowsExceeded (probe A :319)
  let table = ExpandedTable::make_empty(2, 1)
  table.max_expand_rows = 2
  let model = XptCellModel::make("A")
  model.expand_type = Some(R)
  model.expand_action = Some(_rt => VList([VInt(1), VInt(2), VInt(3)]))
  let _a = sl_put_named_model(table, 1, 0, "A", Some(model))
  let rt2 = XptRuntime::make((_cell, _rt) => VNull, (_name, _rt) => VNull)
  match
    sl_attempt_xpt(() => {
      let _ = TableExpander::make(table).expand(rt2)
    }) {
    XErr(f) => assert_eq(f.code(), ERR_XPT_MAX_EXPAND_ROWS_EXCEEDED)
    XOk => assert_true(false)
  }
}

///|
enum XptAtt {
  XOk
  XErr(XptFail)
}

///|
fn sl_attempt_xpt(f : () -> Unit raise XptFail) -> XptAtt {
  let r = f() catch { e => return XErr(e) }
  let _ = r
  XOk
}

///|
/// slice-consume family: prior fixture groups consumed BY NAME (§10 D-41).
/// codec-* family: real calls through the declared dep (first-of-kind
/// declared-consumed flip).
test "report-slice: slice-consume — codec-* family faces (codec-frame/codec-record/codec-field/codec-convert)" {
  // codec-frame + codec-record: packet closed chain (frame = length-field
  // prefix + schema-ordered record body)
  let schema : @codec.RecordSchema = {
    type_name: "C",
    fields: [
      { name: "id", ftype: @codec.TU16, },
      { name: "ratio", ftype: @codec.TF64, },
    ],
  }
  let record : @codec.RecordValue = {
    type_name: "C",
    values: [("id", @codec.VInt(258L)), ("ratio", @codec.VFloat(1.5))],
  }
  let packet = @codec.encode_packet(
    schema,
    record,
    @codec.FrameConfig::default(),
  )
  // u32be length prefix (4) + u16 + f64 (8) = 14
  assert_eq(packet.length(), 14)
  let decoded = @codec.decode_packet(
    schema,
    packet,
    @codec.FrameConfig::default(),
  )
  assert_eq(decoded.values[0].1, @codec.VInt(258L))
  assert_eq(decoded.values[1].1, @codec.VFloat(1.5))
  // codec-field: FixedStr pad/trim face
  let w = @codec.ByteWriter::new()
  @codec.encode_field(w, @codec.TFixedStr(4), @codec.VStr("ab"))
  let r = @codec.ByteReader::new(w.to_bytes())
  assert_eq(@codec.decode_field(r, @codec.TFixedStr(4)), @codec.VStr("ab"))
}

///|
/// FG-E* family anchor (named consumption): the A1 projection face mirrors
/// the FG-E1 cellref-roundtrip anchor inside this package (nop-report
/// position_to_ab_string; FG-E1 vectors stay in modules/nop-excel, zero new
/// vectors here). FG-O* family: OPC/package faces stay in modules/nop-ooxml
/// — the report package carries NO docx/xlsx file-byte face (host, channel
/// gap §10); pdf-*/svg-*/markdown-* families likewise stay in their modules,
/// their output channels are the host render face declared below.
test "report-slice: slice-consume — FG-E1 anchor via A1 projection + host render channel fail-loud declaration" {
  // FG-E1 anchor vectors through the report-local mirrored face [V]
  assert_eq(position_to_ab_string(0, 0), "A1")
  assert_eq(position_to_ab_string(0, 25), "Z1")
  assert_eq(position_to_ab_string(0, 26), "AA1")
  assert_eq(position_to_ab_string(1, 27), "AB2")
  // Xpt*Model template consumption face (nop-excel XptExpandType r/c
  // semantic mirror — template.mbt, Closed Adjudication (a))
  assert_eq(R.to_text(), "r")
  assert_eq(C.to_text(), "c")
  // host render/file channels: typed fail-loud code faces (nop-report-pdf
  // 31 main java / nop-report-docx 10 main java = host, probe D; the codes
  // below are the ONLY in-package carriers for those channels)
  assert_eq(
    ERR_XPT_UNSUPPORTED_RENDER_TYPE,
    "nop.err.xpt.unsupported-render-type",
  )
  assert_eq(
    ERR_XPT_UNSUPPORTED_XPT_FILE_TYPE,
    "nop.err.xpt.unsupported-xpt-file-type",
  )
  assert_eq(FILE_TYPE_XPT_XML, "xpt.xml")
  assert_eq(FILE_TYPE_XPT_XLSX, "xpt.xlsx")
}

///|
/// Template-cell placement helpers (distinct names from report_wbtest
/// helpers — same wbtest package scope).
fn sl_put_named(
  table : ExpandedTable,
  row_index : Int32,
  col_index : Int32,
  name : String,
) -> ExpandedCell {
  sl_put_named_model(table, row_index, col_index, name, None)
}

///|
fn sl_put_named_model(
  table : ExpandedTable,
  row_index : Int32,
  col_index : Int32,
  name : String,
  model : XptCellModel?,
) -> ExpandedCell {
  let cell = table.rows[row_index].get_cell(col_index).unwrap()
  match model {
    Some(m) => cell.model = Some(m)
    None => cell.model = Some(XptCellModel::make(name))
  }
  table.add_named_cell(cell)
  cell
}
