/// agg 包测试：钉定语义逐项（裁决④）+ 端到端（建表→投影→过滤式变换→
/// 聚合→排序断言）。

///|
fn build_meta() -> @meta.DataSetMeta {
  @meta.DataSetMeta::build([
    @meta.FieldMeta::of("id", @meta.TInt),
    @meta.FieldMeta::of("amount", @meta.TDecimal),
    @meta.FieldMeta::of("name", @meta.TString),
    @meta.FieldMeta::of("flag", @meta.TBool),
  ])
}

///|
fn row6(vals : Array[@value.Value]) -> &@row.Row {
  @row.ArrayRow::of(vals)
}

///|
test "count：非空计数；count_all = 行数（SQL COUNT(col) 面）" {
  let rows = [
    row6([@value.VInt(1L), @value.VNull]),
    row6([@value.VInt(2L), @value.VStr("x")]),
    row6([@value.VInt(3L), @value.VNull]),
  ]
  assert_eq(@agg.count(rows, 1), 1)
  assert_eq(@agg.count(rows, 0), 3)
  assert_eq(@agg.count([], 0), 0)
}

///|
test "sum：全 Int → VInt（VNull 跳过）" {
  let rows = [
    row6([@value.VInt(1L)]),
    row6([@value.VNull]),
    row6([@value.VInt(2L)]),
  ]
  assert_eq(@agg.sum(rows, 0), Some(@value.VInt(3L)))
}

///|
test "sum：混合 Int/Dec 升 VDec（promote/to_dec；dec_add）" {
  let rows = [
    row6([@value.VInt(1L)]),
    row6([@value.VDec(@value.Dec::{ unscaled: 25L, scale: 1, })]),
  ]
  assert_eq(
    @agg.sum(rows, 0),
    Some(@value.VDec(@value.Dec::{ unscaled: 35L, scale: 1, })),
  )
}

///|
test "sum：空集/全空 None；非数值 raise NonNumericAggregate" {
  assert_eq(@agg.sum([], 0), None)
  let allnull = [row6([@value.VNull]), row6([@value.VNull])]
  assert_eq(@agg.sum(allnull, 0), None)
  let bad = [row6([@value.VInt(1L)]), row6([@value.VStr("z")])]
  let err = try {
    let _ = @agg.sum(bad, 0)
    None
  } catch {
    e => Some(e)
  }
  assert_eq(
    err,
    Some(
      @meta.DataSetError::NonNumericAggregate(
        "non-numeric value in aggregate at column 0",
      ),
    ),
  )
}

///|
test "min/max：VNull 跳过、空集 None、同型比较（Int/Dec/Str）" {
  let rows = [
    row6([@value.VInt(3L)]),
    row6([@value.VNull]),
    row6([@value.VInt(1L)]),
    row6([@value.VInt(2L)]),
  ]
  assert_eq(@agg.min(rows, 0), Some(@value.VInt(1L)))
  assert_eq(@agg.max(rows, 0), Some(@value.VInt(3L)))
  let decs = [
    row6([@value.VDec(@value.Dec::{ unscaled: 15L, scale: 1, })]),
    row6([@value.VDec(@value.Dec::{ unscaled: 2L, scale: 0, })]),
  ]
  assert_eq(
    @agg.min(decs, 0),
    Some(@value.VDec(@value.Dec::{ unscaled: 15L, scale: 1, })),
  )
  let strs = [row6([@value.VStr("b")]), row6([@value.VStr("a")])]
  assert_eq(@agg.min(strs, 0), Some(@value.VStr("a")))
  assert_eq(@agg.max(strs, 0), Some(@value.VStr("b")))
  assert_eq(@agg.min([], 0), None)
  assert_eq(@agg.max([row6([@value.VNull])], 0), None)
}

///|
test "min/max 跨型：Int vs Dec raise IncomparableColumns（裁决④同规则）" {
  let rows = [
    row6([@value.VInt(1L)]),
    row6([@value.VDec(@value.Dec::{ unscaled: 1L, scale: 0, })]),
  ]
  let err = try {
    let _ = @agg.min(rows, 0)
    None
  } catch {
    e => Some(e)
  }
  assert_eq(
    err,
    Some(
      @meta.DataSetError::IncomparableColumns(
        "incomparable column types at column 0 for sort/agg",
      ),
    ),
  )
}

///|
test "avg：恒 dec_div 固定 scale=4；Int 列同走 to_dec（裁决④）" {
  // [2, 3] → 5/2 = 2.5 → unscaled 25000 scale 4
  let rows = [row6([@value.VInt(2L)]), row6([@value.VInt(3L)])]
  assert_eq(
    @agg.avg(rows, 0),
    Some(@value.Dec::{ unscaled: 25000L, scale: 4, }),
  )
  // 分母 = 非空计数：VNull 不计入
  let with_null = [
    row6([@value.VInt(2L)]),
    row6([@value.VNull]),
    row6([@value.VInt(4L)]),
  ]
  assert_eq(
    @agg.avg(with_null, 0),
    Some(@value.Dec::{ unscaled: 30000L, scale: 4, }),
  )
  // Dec 列
  let decs = [
    row6([@value.VDec(@value.Dec::{ unscaled: 10L, scale: 0, })]),
    row6([@value.VDec(@value.Dec::{ unscaled: 5L, scale: 0, })]),
  ]
  assert_eq(
    @agg.avg(decs, 0),
    Some(@value.Dec::{ unscaled: 75000L, scale: 4, }),
  )
  // HALF_UP：1/3 → 0.3333（和 1、分母 3）
  let one_of_three = [
    row6([@value.VInt(1L)]),
    row6([@value.VInt(0L)]),
    row6([@value.VInt(0L)]),
  ]
  assert_eq(
    @agg.avg(one_of_three, 0),
    Some(@value.Dec::{ unscaled: 3333L, scale: 4, }),
  )
}

///|
test "avg：空组/全空 None" {
  assert_eq(@agg.avg([], 0), None)
  assert_eq(@agg.avg([row6([@value.VNull])], 0), None)
}

///|
test "groupBy：value_eq 键相等（VInt(1) 与 VDec(1.0) 同组——跨型数值归组）" {
  let rows = [
    row6([@value.VInt(1L), @value.VStr("a")]),
    row6([
      @value.VDec(@value.Dec::{ unscaled: 10L, scale: 1, }),
      @value.VStr("b"),
    ]),
    row6([@value.VInt(2L), @value.VStr("c")]),
    row6([@value.VNull, @value.VStr("d")]),
    row6([@value.VNull, @value.VStr("e")]),
  ]
  let groups = @agg.group_by(rows, [0])
  assert_eq(groups.length(), 3)
  // 首现序：组1 = VInt(1)+VDec(1.0)；组2 = VInt(2)；组3 = VNull×2
  assert_eq(groups[0].rows.length(), 2)
  assert_eq(groups[0].rows[0].field_values()[1], @value.VStr("a"))
  assert_eq(groups[0].rows[1].field_values()[1], @value.VStr("b"))
  assert_eq(groups[1].rows.length(), 1)
  assert_eq(groups[2].rows.length(), 2)
  assert_eq(groups[2].key[0], @value.VNull)
}

///|
test "sort_rows：单列 asc/desc 同型（Int/Str）" {
  let rows = [
    row6([@value.VInt(3L), @value.VStr("c")]),
    row6([@value.VInt(1L), @value.VStr("a")]),
    row6([@value.VInt(2L), @value.VStr("b")]),
  ]
  let sorted = @agg.sort_rows(rows, [@agg.asc(0)])
  assert_eq(sorted[0].field_values()[0], @value.VInt(1L))
  assert_eq(sorted[2].field_values()[0], @value.VInt(3L))
  let desc = @agg.sort_rows(rows, [@agg.desc(1)])
  assert_eq(desc[0].field_values()[1], @value.VStr("c"))
  assert_eq(desc[2].field_values()[1], @value.VStr("a"))
}

///|
test "sort_rows：多列逐键 + 稳定性（同键保持输入序）" {
  let rows = [
    row6([@value.VInt(1L), @value.VStr("b"), @value.VInt(2L)]),
    row6([@value.VInt(1L), @value.VStr("a"), @value.VInt(9L)]),
    row6([@value.VInt(0L), @value.VStr("z"), @value.VInt(0L)]),
  ]
  let sorted = @agg.sort_rows(rows, [@agg.asc(0), @agg.desc(1)])
  assert_eq(sorted[0].field_values()[1], @value.VStr("z"))
  assert_eq(sorted[1].field_values()[1], @value.VStr("b"))
  assert_eq(sorted[2].field_values()[1], @value.VStr("a"))
}

///|
test "sort_rows：VNull 位序 = asc 首位 / desc 末位（本地裁决）" {
  let rows = [
    row6([@value.VInt(2L)]),
    row6([@value.VNull]),
    row6([@value.VInt(1L)]),
  ]
  let asc = @agg.sort_rows(rows, [@agg.asc(0)])
  assert_eq(asc[0].field_values()[0], @value.VNull)
  let desc = @agg.sort_rows(rows, [@agg.desc(0)])
  assert_eq(desc[2].field_values()[0], @value.VNull)
}

///|
test "sort_rows：跨型 Int vs Dec raise IncomparableColumns（裁决④）" {
  let rows = [
    row6([@value.VInt(1L)]),
    row6([@value.VDec(@value.Dec::{ unscaled: 2L, scale: 0, })]),
  ]
  let err = try {
    let _ = @agg.sort_rows(rows, [@agg.asc(0)])
    None
  } catch {
    e => Some(e)
  }
  assert_eq(
    err,
    Some(
      @meta.DataSetError::IncomparableColumns(
        "incomparable column types at column 0 for sort/agg",
      ),
    ),
  )
}

///|
test "端到端：建表→投影→过滤式变换→聚合→排序断言" {
  let ds : &@dataset.DataSet = @dataset.ArrayDataSet::of_values(build_meta(), [
    [
      @value.VInt(1L),
      @value.VDec(@value.Dec::{ unscaled: 10L, scale: 0, }),
      @value.VStr("a"),
      @value.VBool(true),
    ],
    [
      @value.VInt(2L),
      @value.VDec(@value.Dec::{ unscaled: 20L, scale: 0, }),
      @value.VStr("b"),
      @value.VBool(false),
    ],
    [
      @value.VInt(3L),
      @value.VDec(@value.Dec::{ unscaled: 30L, scale: 0, }),
      @value.VStr("c"),
      @value.VBool(true),
    ],
    [@value.VInt(4L), @value.VNull, @value.VStr("d"), @value.VBool(true)],
  ])
  // 投影：id + amount
  let projected_meta = build_meta().project(["id", "amount"])
  let projected = @dataset.transform(
    ds,
    fn(r) {
      let vs = r.field_values()
      @row.ArrayRow::of([vs[0], vs[1]])
    },
    meta=projected_meta,
  )
  // 限量 + 物化（detach 降级面）
  let cached = @dataset.cache_to_array(@dataset.limit(projected, 4))
  assert_eq(@dataset.DataSet::row_count(cached), 4)
  let rows : Array[&@row.Row] = []
  for i in 0..<@dataset.DataSet::row_count(cached) {
    rows.push(@dataset.DataSet::row_at(cached, i))
  }
  // 聚合：amount sum（VNull 跳过）= 60；avg = 20（分母 3）；count = 3
  assert_eq(
    @agg.sum(rows, 1),
    Some(@value.VDec(@value.Dec::{ unscaled: 60L, scale: 0, })),
  )
  assert_eq(
    @agg.avg(rows, 1),
    Some(@value.Dec::{ unscaled: 200000L, scale: 4, }),
  )
  assert_eq(@agg.count(rows, 1), 3)
  assert_eq(
    @agg.min(rows, 1),
    Some(@value.VDec(@value.Dec::{ unscaled: 10L, scale: 0, })),
  )
  assert_eq(
    @agg.max(rows, 1),
    Some(@value.VDec(@value.Dec::{ unscaled: 30L, scale: 0, })),
  )
  // groupBy（全部不同 id → 4 组）+ 排序 desc by id
  assert_eq(@agg.group_by(rows, [0]).length(), 4)
  let sorted = @agg.sort_rows(rows, [@agg.desc(0)])
  assert_eq(sorted[0].field_values()[0], @value.VInt(4L))
  assert_eq(sorted[3].field_values()[0], @value.VInt(1L))
}
