/// INV-D1 dataset 包（上游探针：IDataSet.java / record/IRecordInput.java /
/// impl/LimitDataSet.java / impl/TransformedDataSet.java /
/// impl/DataSetCacheData.java，只读于 /Volumes/data2/app/nop-entropy-wt/
/// nop-entropy-master/nop-kernel/nop-dataset）：
///
/// - `DataSet` trait = IDataSet + IRecordInput 最小投影：meta + 行数 +
///   按索引取行（上游为流式 Iterator 面；索引访问 = eager 实现面）。
/// - **detach = eager 全 detached 降级**（Draft Review 裁决③）：上游
///   isDetached/detach 惰性流式面 → 本 module 所有实现行即建即 detached
///   （内存行，`Row::is_detached` 恒 true），无打开的游标可脱离。
/// - 变换算子对齐上游三层：`limit`（LimitDataSet——maxCount 上限收窄）、
///   `transform`（TransformedDataSet——行级函数 + 可换 meta）、
///   `cache_to_array`（DataSetCacheData——`meta + List<Object[]> records`
///   缓存形态的 eager 物化；上游 sql/range 持久化字段 = JDBC 宿主面降级，
///   仅取 meta + records 核心）。
/// - **MoonBit 侧扩展（非上游保真，README 声明）**：聚合/排序（src/agg）、
///   `to_array` 物化便捷面、limit 折叠（`limit(l)` 再收窄）为本地设计。
/// - 上游 IComplexDataSet/IRowMapper/record 子族 = Deferred（record-mapping
///   对接 WI，module README 降级表）。

///|
/// 数据集契约（IDataSet + IRecordInput 最小投影；`pub(open)` 跨包 impl
/// 工具链约束，WI2/WI3 先例）。
pub(open) trait DataSet {
  /// 数据集元数据（上游 IDataSet.getMeta 面）
  fn meta(Self) -> @meta.DataSetMeta

  /// 行数（eager 实现面；上游流式 getTotalCount=-1 未知 → 本 module 恒已知）
  fn row_count(Self) -> Int32

  /// 按索引取行（上游流式 next() 面的索引化投影）
  fn row_at(Self, index : Int32) -> &@row.Row
}

///|
/// 数据集行 → 值数组序列（readAll 面；eager 物化）
pub fn to_arrays(ds : &DataSet) -> Array[Array[@value.Value]] {
  let out : Array[Array[@value.Value]] = []
  for i in 0..<ds.row_count() {
    out.push(ds.row_at(i).field_values())
  }
  out
}

///|
/// 数组数据集（eager 内存实现；行即建即 detached——裁决③）。
#derive(Eq, Debug)
pub(all) struct ArrayDataSet {
  meta : @meta.DataSetMeta
  rows : Array[@row.ArrayRow]
}

///|
/// 由行数组构造
pub fn ArrayDataSet::of(
  meta : @meta.DataSetMeta,
  rows : Array[@row.ArrayRow],
) -> ArrayDataSet {
  ArrayDataSet::{ meta, rows, }
}

///|
/// 由值行构造（`meta + List<Object[]> records` 形态的直构面）
pub fn ArrayDataSet::of_values(
  meta : @meta.DataSetMeta,
  value_rows : Array[Array[@value.Value]],
) -> ArrayDataSet {
  ArrayDataSet::{
    meta,
    rows: value_rows.map(fn(row) { @row.ArrayRow::of(row) }),
  }
}

///|
pub impl DataSet for ArrayDataSet with fn meta(self) -> @meta.DataSetMeta {
  self.meta
}

///|
pub impl DataSet for ArrayDataSet with fn row_count(self) -> Int32 {
  self.rows.length()
}

///|
pub impl DataSet for ArrayDataSet with fn row_at(self, index) -> &@row.Row {
  self.rows[index]
}

///|
/// 限量数据集（探针 impl/LimitDataSet.java：maxCount 上限、meta 透传、
/// limit 收窄折叠——`this.maxCount <= maxCount ? this : new` 的折叠语义
/// 经 `LimitDataSet::limit` 表达）。
pub(all) struct LimitDataSet {
  input : &DataSet
  max_count : Int32
}

///|
/// 限量构造；max_count 取 min(源行数, 请求上限)（eager 投影面）
pub fn limit(ds : &DataSet, max_count : Int32) -> LimitDataSet {
  LimitDataSet::{
    input: ds,
    max_count: if max_count < ds.row_count() {
      max_count
    } else {
      ds.row_count()
    },
  }
}

///|
/// 再收窄折叠（对齐 LimitDataSet.limit：新上限 ≥ 当前上限 → 本身语义；
/// trait 对象无同一性面，eager 下以 max 单调表达）
pub fn LimitDataSet::limit(
  self : LimitDataSet,
  max_count : Int32,
) -> LimitDataSet {
  let m = if max_count < self.max_count { max_count } else { self.max_count }
  limit(self.input, m)
}

///|
pub impl DataSet for LimitDataSet with fn meta(self) -> @meta.DataSetMeta {
  self.input.meta()
}

///|
pub impl DataSet for LimitDataSet with fn row_count(self) -> Int32 {
  self.max_count
}

///|
pub impl DataSet for LimitDataSet with fn row_at(self, index) -> &@row.Row {
  self.input.row_at(index)
}

///|
/// 变换数据集（探针 impl/TransformedDataSet.java：源数据集 + 变换函数 +
/// （可换）meta 三元承载；行级变换即时应用）。
pub(all) struct TransformedDataSet {
  input : &DataSet
  meta : @meta.DataSetMeta
  transformer : (&@row.Row) -> @row.ArrayRow
}

///|
/// 变换构造（meta 默认透传源 meta）
pub fn transform(
  ds : &DataSet,
  transformer : (&@row.Row) -> @row.ArrayRow,
  meta? : @meta.DataSetMeta,
) -> TransformedDataSet {
  let m = match meta {
    Some(m) => m
    None => ds.meta()
  }
  TransformedDataSet::{ input: ds, meta: m, transformer, }
}

///|
pub impl DataSet for TransformedDataSet with fn meta(self) -> @meta.DataSetMeta {
  self.meta
}

///|
pub impl DataSet for TransformedDataSet with fn row_count(self) -> Int32 {
  self.input.row_count()
}

///|
pub impl DataSet for TransformedDataSet with fn row_at(self, index) -> &@row.Row {
  (self.transformer)(self.input.row_at(index))
}

///|
/// 缓存物化（探针 impl/DataSetCacheData.java：meta + records 缓存形态；
/// eager 遍历源数据集 → ArrayDataSet——detach 降级的显式入口，裁决③）。
pub fn cache_to_array(ds : &DataSet) -> ArrayDataSet {
  let rows : Array[@row.ArrayRow] = []
  for i in 0..<ds.row_count() {
    rows.push(@row.ArrayRow::of(ds.row_at(i).field_values()))
  }
  ArrayDataSet::{ meta: ds.meta(), rows, }
}
