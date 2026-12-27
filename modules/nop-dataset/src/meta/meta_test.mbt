///|
/// 测试捕获值（工具链 `try?` 已移除——WI3 偏差③事实族；自定义枚举承载
/// 受检错误捕获面，绕开 `Result` 返回 lint `result_error_return` 的 API 形态）。
#derive(Eq, Debug)
enum Att[T] {
  AOk(T)
  AErr(@meta.DataSetError)
}

///|
/// 测试工具：受检错误捕获为 Att 值。
fn[T] attempt(f : () -> T raise @meta.DataSetError) -> Att[T] {
  AOk(f()) catch {
    e => AErr(e)
  }
}

/// meta 包测试：类型标签子集降级（裁决②）、首注册胜索引、project/rename
/// 变换（探针出处见各测试注记与 INV-M1 / 包 README）。

///|
test "@meta.StdType tag 往返 = StdDataType 名空间子集（探针 StdDataType.java）" {
  assert_eq(@meta.TBool.tag(), "boolean")
  assert_eq(@meta.TInt.tag(), "int")
  assert_eq(@meta.TLong.tag(), "long")
  assert_eq(@meta.TDouble.tag(), "double")
  assert_eq(@meta.TDecimal.tag(), "decimal")
  assert_eq(@meta.TString.tag(), "string")
  for
    t in [
      @meta.TBool,
      @meta.TInt,
      @meta.TLong,
      @meta.TDouble,
      @meta.TDecimal,
      @meta.TString,
    ] {
    assert_eq(@meta.std_type_from_tag(t.tag()), Some(t))
  }
}

///|
test "子集外标签显式 @meta.UnsupportedFieldType 降级（裁决②；bigint/float/date 等）" {
  for
    tag in [
      "bigint", "float", "byte", "short", "date", "timestamp", "binary", "any", "null",
      "",
    ] {
    assert_eq(@meta.std_type_from_tag(tag), None)
    let r = attempt(() => @meta.FieldMeta::from_tag("c", tag))
    assert_eq(r, AErr(@meta.DataSetError::unsupported_field_type(tag)))
  }
}

///|
test "field_meta_from_tag 子集内构造 + of 直构等价" {
  assert_eq(
    attempt(() => @meta.FieldMeta::from_tag("amount", "decimal")),
    AOk(@meta.FieldMeta::of("amount", @meta.TDecimal)),
  )
  assert_eq(
    attempt(() => @meta.FieldMeta::from_tag("flag", "boolean")),
    AOk(@meta.FieldMeta::of("flag", @meta.TBool)),
  )
}

///|
test "field_index 未知列 raise @meta.UnknownColumn（探针 BaseDataSetMeta.getFieldIndex 抛错面）" {
  let m = @meta.DataSetMeta::build([
    @meta.FieldMeta::of("id", @meta.TInt),
    @meta.FieldMeta::of("name", @meta.TString),
  ])
  assert_eq(m.field_index("id"), 0)
  assert_eq(m.field_index("name"), 1)
  assert_eq(
    attempt(() => m.field_index("nope")),
    AErr(@meta.DataSetError::unknown_column("nope")),
  )
}

///|
test "has_field 命中/未命中（hasField 面）" {
  let m = @meta.DataSetMeta::build([@meta.FieldMeta::of("id", @meta.TInt)])
  assert_eq(m.has_field("id"), true)
  assert_eq(m.has_field("id2"), false)
}

///|
test "case_insensitive 索引：大小写折叠命中（探针 CollectionHelper.newCaseInsensitiveMap 面）" {
  let m = @meta.DataSetMeta::build(
    [
      @meta.FieldMeta::of("Id", @meta.TInt),
      @meta.FieldMeta::of("NAME", @meta.TString),
    ],
    case_insensitive=true,
  )
  assert_eq(m.field_index("id"), 0)
  assert_eq(m.field_index("iD"), 0)
  assert_eq(m.field_index("name"), 1)
  assert_eq(m.has_field("Name"), true)
  // 原名本身也命中
  assert_eq(m.field_index("NAME"), 1)
}

///|
test "case_sensitive 默认：大小写不折叠" {
  let m = @meta.DataSetMeta::build([@meta.FieldMeta::of("Id", @meta.TInt)])
  assert_eq(m.has_field("id"), false)
  assert_eq(
    attempt(() => m.field_index("id")),
    AErr(@meta.DataSetError::unknown_column("id")),
  )
}

///|
test "重复列名首注册胜（裁决②；探针 BaseDataSetMeta putIfAbsent）" {
  let m = @meta.DataSetMeta::build([
    @meta.FieldMeta::of("dup", @meta.TInt),
    @meta.FieldMeta::of("dup", @meta.TString),
    @meta.FieldMeta::of("tail", @meta.TBool),
  ])
  // 列序不受影响：全列保留
  assert_eq(m.field_count(), 3)
  // 首注册胜：索引指向下标 0
  assert_eq(m.field_index("dup"), 0)
  assert_eq(m.std_type(m.field_index("dup")), @meta.TInt)
  assert_eq(m.field_index("tail"), 2)
}

///|
test "case_insensitive 重复名首注册胜（大小写折叠同规则）" {
  let m = @meta.DataSetMeta::build(
    [
      @meta.FieldMeta::of("Dup", @meta.TInt),
      @meta.FieldMeta::of("dup", @meta.TString),
    ],
    case_insensitive=true,
  )
  assert_eq(m.field_count(), 2)
  assert_eq(m.field_index("dup"), 0)
  assert_eq(m.field_index("DUP"), 0)
  assert_eq(m.std_type(m.field_index("dup")), @meta.TInt)
}

///|
test "project 投影：序为列出序、只含列出字段（探针 ProjectDataSetMeta）" {
  let m = @meta.DataSetMeta::build([
    @meta.FieldMeta::of("a", @meta.TInt),
    @meta.FieldMeta::of("b", @meta.TDecimal),
    @meta.FieldMeta::of("c", @meta.TString),
  ])
  let p = m.project(["c", "a"])
  assert_eq(p.field_count(), 2)
  assert_eq(p.field_name(0), "c")
  assert_eq(p.field_name(1), "a")
  assert_eq(p.std_type(0), @meta.TString)
  // field_index 返回投影内下标（探针 ArrayHelper.indexOf(fieldIndexes,…) 面）
  assert_eq(p.field_index("a"), 1)
  // 被投影掉的列不存在（探针 hasField 不委托源 meta 的裁决面）
  assert_eq(p.has_field("b"), false)
  assert_eq(
    attempt(() => p.field_index("b")),
    AErr(@meta.DataSetError::unknown_column("b")),
  )
  assert_eq(
    attempt(() => m.project(["b", "zz"])),
    AErr(@meta.DataSetError::unknown_column("zz")),
  )
}

///|
test "project 继承 case_insensitive（探针 isCaseInsensitive 透传面）" {
  let m = @meta.DataSetMeta::build(
    [
      @meta.FieldMeta::of("A", @meta.TInt),
      @meta.FieldMeta::of("B", @meta.TString),
    ],
    case_insensitive=true,
  )
  let p = m.project(["B"])
  assert_eq(p.case_insensitive, true)
  assert_eq(p.has_field("b"), true)
}

///|
test "rename：源序原位改名（MoonBit 侧扩展裁决，INV-M1）" {
  let m = @meta.DataSetMeta::build([
    @meta.FieldMeta::of("a", @meta.TInt),
    @meta.FieldMeta::of("b", @meta.TDecimal),
    @meta.FieldMeta::of("c", @meta.TString),
  ])
  let r = m.rename([("b2", "b"), ("a2", "a")])
  // 源序：a2 b2 c（非 pairs 传入序、非上游 LinkedHashMap 序）
  assert_eq(
    (r.field_name(0), r.field_name(1), r.field_name(2)),
    ("a2", "b2", "c"),
  )
  assert_eq(r.std_type(0), @meta.TInt)
  assert_eq(r.std_type(1), @meta.TDecimal)
  // 旧名消失
  assert_eq(r.has_field("a"), false)
  assert_eq(
    attempt(() => m.rename([("x", "zz")])),
    AErr(@meta.DataSetError::unknown_column("zz")),
  )
}

///|
test "@meta.DataSetError 域 suberror 可判别（域面与 nop-cache CacheError 先例一致）" {
  let e : @meta.DataSetError = @meta.DataSetError::unknown_column("z")
  let msg = match e {
    @meta.UnknownColumn(m) => m
    @meta.UnsupportedFieldType(m) => m
    @meta.IncomparableColumns(m) => m
    @meta.NonNumericAggregate(m) => m
  }
  assert_eq(msg, "unknown column: z")
}
