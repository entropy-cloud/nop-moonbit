/// dataset 包测试：ArrayDataSet eager 面、limit/transform/cache 算子
/// （探针出处注记见 INV-D1 / 包 README）。

///|

///|
fn build_ds() -> @dataset.ArrayDataSet {
  let meta = @meta.DataSetMeta::build([
    @meta.FieldMeta::of("id", @meta.TInt),
    @meta.FieldMeta::of("name", @meta.TString),
  ])
  @dataset.ArrayDataSet::of_values(meta, [
    [@value.VInt(1L), @value.VStr("a")],
    [@value.VInt(2L), @value.VStr("b")],
    [@value.VInt(3L), @value.VStr("c")],
  ])
}

///|
test "ArrayDataSet：meta + 行数 + 按索引取行（eager 面）" {
  let ds = build_ds()
  let d : &@dataset.DataSet = ds
  assert_eq(@dataset.DataSet::meta(d), build_ds().meta)
  assert_eq(@dataset.DataSet::row_count(d), 3)
  assert_eq(@dataset.DataSet::row_at(d, 1).field_values(), [
    @value.VInt(2L),
    @value.VStr("b"),
  ])
  // 行 detached（裁决③：eager 全 detached）
  assert_eq(@row.Row::is_detached(@dataset.DataSet::row_at(d, 0)), true)
}

///|

///|
test "to_arrays：readAll 面（eager 物化）" {
  let ds : &@dataset.DataSet = build_ds()
  assert_eq(@dataset.to_arrays(ds).length(), 3)
  assert_eq(@dataset.to_arrays(ds)[2], [@value.VInt(3L), @value.VStr("c")])
}

///|
test "limit：maxCount 上限（探针 impl/LimitDataSet.java）" {
  let ds : &@dataset.DataSet = build_ds()
  let l = @dataset.limit(ds, 2)
  assert_eq(@dataset.DataSet::row_count(l), 2)
  assert_eq(@dataset.DataSet::meta(l), build_ds().meta)
  assert_eq(@dataset.DataSet::row_at(l, 1).field_values(), [
    @value.VInt(2L),
    @value.VStr("b"),
  ])
  // 上限 ≥ 行数：全量
  assert_eq(@dataset.DataSet::row_count(@dataset.limit(ds, 99)), 3)
}

///|
test "LimitDataSet::limit 折叠：只收窄不放宽（探针 LimitDataSet.limit 单调语义）" {
  let ds : &@dataset.DataSet = build_ds()
  let l = @dataset.limit(ds, 2)
  assert_eq(l.limit(5).max_count, 2)
  assert_eq(l.limit(1).max_count, 1)
}

///|
test "transform：行级变换 + meta 换面（探针 impl/TransformedDataSet.java）" {
  let ds : &@dataset.DataSet = build_ds()
  // 投影式变换：取首列（meta 同步投影）
  let src_meta = build_ds().meta
  let projected = src_meta.project(["id"])
  let t = @dataset.transform(
    ds,
    fn(r) { @row.ArrayRow::of([r.field_values()[0]]) },
    meta=projected,
  )
  assert_eq(@dataset.DataSet::row_count(t), 3)
  assert_eq(@dataset.DataSet::meta(t).field_count(), 1)
  assert_eq(@dataset.DataSet::row_at(t, 0).field_values(), [@value.VInt(1L)])
  // meta 缺省透传源 meta（TransformedDataSet 构造三元形态）
  let t2 = @dataset.transform(ds, fn(r) { @row.ArrayRow::of(r.field_values()) })
  assert_eq(@dataset.DataSet::meta(t2), build_ds().meta)
}

///|
test "cache_to_array：物化 + 行 detached（探针 impl/DataSetCacheData.java；裁决③）" {
  let ds : &@dataset.DataSet = @dataset.limit(build_ds(), 2)
  let cached = @dataset.cache_to_array(ds)
  assert_eq(@dataset.DataSet::row_count(cached), 2)
  assert_eq(@dataset.DataSet::meta(cached), build_ds().meta)
  assert_eq(@dataset.DataSet::row_at(cached, 1).field_values(), [
    @value.VInt(2L),
    @value.VStr("b"),
  ])
  assert_eq(@row.Row::is_detached(@dataset.DataSet::row_at(cached, 0)), true)
}

///|
struct ConstDs {
  m : @meta.DataSetMeta
}

///|
pub impl @dataset.DataSet for ConstDs with fn meta(self) -> @meta.DataSetMeta {
  self.m
}

///|
pub impl @dataset.DataSet for ConstDs with fn row_count(_self) -> Int32 {
  1
}

///|
pub impl @dataset.DataSet for ConstDs with fn row_at(_self, _index) -> &@row.Row {
  @row.SingleColumnRow::of(@value.VBool(true))
}

///|
test "DataSet trait pub(open)：测试内本地数据集可 impl（跨包 impl 工具链约束复钉）" {
  let m = @meta.DataSetMeta::build([@meta.FieldMeta::of("c", @meta.TBool)])
  let d : ConstDs = ConstDs::{ m, }
  assert_eq(@dataset.DataSet::row_count(d), 1)
  assert_eq(@dataset.DataSet::row_at(d, 0).field_values(), [@value.VBool(true)])
}
