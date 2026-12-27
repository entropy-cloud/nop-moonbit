/// row 包测试：契约面（trait 实现三形态 + 按名取值 + to_map）、
/// SingleColumnRow 上游语义探针面（INV-R1）。trait 方法经
/// `@row.Row::` 限定调用（nop-vfs ResourceStore::read 先例）。

///|
/// 测试工具：受检错误捕获为 Att 值（工具链 `try?` 已移除——WI3 事实族；
/// 自定义枚举承载受检错误捕获面，绕开 `Result` 返回 lint 的 API 形态）。
#derive(Eq, Debug)
enum Att[T] {
  AOk(T)
  AErr(@meta.DataSetError)
}

///|
fn[T] attempt(f : () -> T raise @meta.DataSetError) -> Att[T] {
  AOk(f()) catch {
    e => AErr(e)
  }
}

///|
test "ArrayRow：按序取值/列数/值数组/detached（eager 全 detached 降级）" {
  let r = @row.ArrayRow::of([@value.VInt(1L), @value.VStr("x"), @value.VNull])
  assert_eq(@row.Row::get_index(r, 0), @value.VInt(1L))
  assert_eq(@row.Row::get_index(r, 2), @value.VNull)
  assert_eq(@row.Row::field_count(r), 3)
  assert_eq(@row.Row::field_values(r), [
    @value.VInt(1L),
    @value.VStr("x"),
    @value.VNull,
  ])
  assert_eq(@row.Row::is_detached(r), true)
}

///|
test "ArrayRow 越界 → VNull（上游 SingleColumnRow 越界面语义推广，INV-R1）" {
  let r = @row.ArrayRow::of([@value.VInt(1L)])
  assert_eq(@row.Row::get_index(r, 5), @value.VNull)
}

///|
test "SingleColumnRow：fieldCount=1、index≠0 → VNull（探针 impl/SingleColumnRow.java）" {
  let r = @row.SingleColumnRow::of(
    @value.VDec(@value.Dec::{ unscaled: 7L, scale: 0, }),
  )
  let d = @value.VDec(@value.Dec::{ unscaled: 7L, scale: 0, })
  assert_eq(@row.Row::get_index(r, 0), d)
  assert_eq(@row.Row::get_index(r, 1), @value.VNull)
  assert_eq(@row.Row::get_index(r, -1), @value.VNull)
  assert_eq(@row.Row::field_count(r), 1)
  assert_eq(@row.Row::field_values(r), [d])
  assert_eq(@row.Row::is_detached(r), true)
}

///|
test "get_by_name：经 meta 解析取值；未知列 raise UnknownColumn" {
  let meta = @meta.DataSetMeta::build([
    @meta.FieldMeta::of("id", @meta.TInt),
    @meta.FieldMeta::of("name", @meta.TString),
  ])
  let r = @row.ArrayRow::of([@value.VInt(42L), @value.VStr("n")])
  assert_eq(@row.get_by_name(r, meta, "id"), @value.VInt(42L))
  assert_eq(@row.get_by_name(r, meta, "name"), @value.VStr("n"))
  // 大小写敏感 meta 不折叠
  assert_eq(
    attempt(() => @row.get_by_name(r, meta, "ID")),
    AErr(@meta.DataSetError::unknown_column("ID")),
  )
  let single = @row.SingleColumnRow::of(@value.VBool(true))
  let m1 = @meta.DataSetMeta::build([@meta.FieldMeta::of("flag", @meta.TBool)])
  assert_eq(@row.get_by_name(single, m1, "flag"), @value.VBool(true))
}

///|
test "to_map：键 = meta 列名、值按列序（上游 IDataRow.toMap 面）" {
  let meta = @meta.DataSetMeta::build([
    @meta.FieldMeta::of("id", @meta.TInt),
    @meta.FieldMeta::of("name", @meta.TString),
  ])
  let r = @row.ArrayRow::of([@value.VInt(1L), @value.VStr("a")])
  let m = @row.to_map(r, meta)
  assert_eq(m.get("id"), Some(@value.VInt(1L)))
  assert_eq(m.get("name"), Some(@value.VStr("a")))
  assert_eq(m.get("other"), None)
}

///|
test "to_map：重复列名后写覆盖同键（本地裁决，INV-R1/README）" {
  let meta = @meta.DataSetMeta::build([
    @meta.FieldMeta::of("dup", @meta.TInt),
    @meta.FieldMeta::of("dup", @meta.TString),
  ])
  let r = @row.ArrayRow::of([@value.VInt(1L), @value.VStr("x")])
  let m = @row.to_map(r, meta)
  // 同名键写入两次，Map 后写胜——键数=1
  assert_eq(m.get("dup"), Some(@value.VStr("x")))
}

///|
struct ConstRow {
  v : @value.Value
}

///|
pub impl @row.Row for ConstRow with fn get_index(self, _index) -> @value.Value {
  self.v
}

///|
pub impl @row.Row for ConstRow with fn field_count(_self) -> Int32 {
  1
}

///|
pub impl @row.Row for ConstRow with fn field_values(self) -> Array[@value.Value] {
  [self.v]
}

///|
pub impl @row.Row for ConstRow with fn is_detached(_self) -> Bool {
  true
}

///|
test "Row trait pub(open)：测试内本地行类型可 impl（跨包 impl 工具链约束复钉）" {
  let meta = @meta.DataSetMeta::build([@meta.FieldMeta::of("c", @meta.TLong)])
  let r : ConstRow = ConstRow::{ v: @value.VInt(9L), }
  assert_eq(@row.get_by_name(r, meta, "c"), @value.VInt(9L))
  assert_eq(@row.to_map(r, meta).get("c"), Some(@value.VInt(9L)))
}
