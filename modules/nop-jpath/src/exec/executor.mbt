/// INV-J5 执行器：段序列遍历 `@value.Value` 树（对齐上游 `JsonPathExecutor.java`
/// + 绑定约束③列表传播语义逐项钉定）：
/// - **Property 展平列表逐元素**：Property/FusedProperty（绑定约束④融合段
///   语义 = Property）遇到列表 → 逐元素取属性；元素结果为列表 → addAll
///   摊平（含 null 元素，上游 addAll 实态）；null 元素跳过；空列表原样返回。
/// - **非 Property 段直接作用于列表**：ArrayIndex/RangeSlice/WildCard/
///   FilterPredicate/DeepScan 对列表容器本体求值（上游 evalSegment
///   instanceof PropertySegment 分派实态）。
/// - **null 短路**：段产出 null（Java null ≡ 本包 VNull/缺属性）→ 整链
///   返回 None（上游 `current == null → return null`）；DeepScan 对 null
///   产出空列表不短路（上游 deepScan(null) 实态）。
/// - **单段快速路径**：单段管线直接求值不走列表传播包装（上游
///   segments.size() == 1 实态——故 `$.items` 单段返回列表本体，
///   `$.items.x` 双段才展平）。
/// - DeepScan（INV-J6）：递归子树，命名扫描 = 从 map 节点收集匹配键的
///   非空值（先自身后子树，上游 DeepScanSegment.deepScan 实态）；
///   scan-all（None 名，绑定约束②钉定语义）= 收集子树全部非空值
///   含自身（上游 null 名恒空表为怪癖，README 声明偏差）。
/// - Filter（INV-J7）：谓词对数组元素逐个求值（上游 FilterSegment）；
///   比较数值走 Double（上游 CompareFilter.doubleValue 实态）、
///   string 走字典序；不可比 → 仅 NE 真；正则 = 子集匹配
///   （字面包含/`^`前缀/`$`后缀，完整引擎降级）；缺失/null 属性仅 NE 真
///   （上游 CompareFilter null 面 + 非空 expected 实态）。

///|
/// 管线中间结果（上游 Object，可为列表或单值）。
#derive(Eq, Debug)
pub(all) enum Curr {
  One(@value.Value)
  Many(Array[@value.Value])
}

///|
/// 执行段序列（上游 `JsonPathExecutor.execute`）。段为空返回根；
/// 单段走快速路径；多段逐段求值，null 短路返回 None。
pub fn execute(segs : Array[@segment.Segment], root : @value.Value) -> Curr? {
  if segs.is_empty() {
    return Some(One(root))
  }
  // 单段快速路径：不走列表传播包装（上游实态）
  if segs.length() == 1 {
    return eval_single(segs[0], root)
  }
  let mut current : Curr? = Some(One(root))
  for seg in segs {
    match current {
      None => return None
      Some(c) => current = eval_segment(seg, root, c)
    }
  }
  current
}

///|
/// 执行并返回全部匹配（上游 `JsonPathExecutor.executeAll`）：
/// null → 空数组；单值 → 单元素数组；列表 → 元素数组。
pub fn execute_all(
  segs : Array[@segment.Segment],
  root : @value.Value,
) -> Array[@value.Value] {
  match execute(segs, root) {
    None => []
    Some(One(v)) => [v]
    Some(Many(items)) => items
  }
}

///|
/// 单段快速路径（无列表传播；上游 segments.size() == 1 实态）。
fn eval_single(seg : @segment.Segment, root : @value.Value) -> Curr? {
  match seg {
    @segment.Root => Some(One(root))
    @segment.Property(name) =>
      match raw_prop(root, name) {
        Some(x) => Some(One(x))
        None => None
      }
    _ =>
      match root {
        @value.VNull => None
        _ => seg_on_value(seg, root)
      }
  }
}

///|
/// 段求值 + 列表传播分派（绑定约束③；上游 evalSegment 实态）。
/// root 参数保留上游 eval(accessor, root, current) 三参形态面（本期谓词
/// 操作数仅 `@.prop`，root 未被读取——上游 Filter.apply 同样接收 root）。
fn eval_segment(
  seg : @segment.Segment,
  root : @value.Value,
  current : Curr,
) -> Curr? {
  match seg {
    // Root 段恒返回 root（上游 RootSegment.eval 实态；首段在多段循环中
    // 同样经 eval_segment 分派）
    @segment.Root => Some(One(root))
    // DeepScan 对 null 不短路（上游 deepScan(null) → 空列表实态）
    @segment.DeepScan(name) =>
      match current {
        One(VNull) => Some(Many([]))
        One(v) => Some(Many(deep_scan_value(v, name)))
        Many(items) => Some(Many(deep_scan_list(items, name)))
      }
    // 绑定约束④：FusedProperty 语义 = Property（列表展平传播；上游
    // FusedPropertySegment 未被 instanceof PropertySegment 命中、列表直通
    // 后 getProperty 落 null 的怪癖，按绑定约束③钉定为传播，README 声明偏差）
    @segment.Property(name) => prop_current(current, name)
    @segment.FusedProperty(names) => fused_current(current, names)
    _ =>
      match current {
        One(v) =>
          match v {
            // 上游：current 是 List 且段非 Property → 段直接作用列表本体
            @value.VList(items) => seg_on_list(seg, items)
            _ =>
              match v {
                @value.VNull => None
                _ => seg_on_value(seg, v)
              }
          }
        Many(items) => seg_on_list(seg, items)
      }
  }
}

///|
/// Property 的列表传播（绑定约束③：展平逐元素）。
/// 缺失/VNull 属性 → None（Java null ≡ VNull，null 短路）。
fn prop_current(current : Curr, name : String) -> Curr? {
  match current {
    One(@value.VList(items)) => Some(Many(prop_over(items, name)))
    One(v) =>
      match raw_prop(v, name) {
        Some(x) => Some(One(x))
        None => None
      }
    Many(items) => Some(Many(prop_over(items, name)))
  }
}

///|
/// FusedProperty 的列表传播（绑定约束③④）。
fn fused_current(current : Curr, names : Array[String]) -> Curr? {
  match current {
    One(@value.VList(items)) => Some(Many(fused_over(items, names)))
    One(v) =>
      match fused_walk(v, names) {
        Some(x) => Some(One(x))
        None => None
      }
    Many(items) => Some(Many(fused_over(items, names)))
  }
}

///|
fn prop_over(items : Array[@value.Value], name : String) -> Array[@value.Value] {
  // 空列表原样返回（上游实态）
  if items.is_empty() {
    return []
  }
  let out : Array[@value.Value] = []
  for item in items {
    match raw_prop(item, name) {
      None => continue
      Some(@value.VList(inner)) =>
        // addAll 摊平（含 null 元素，上游实态）
        for x in inner {
          out.push(x)
        }
      Some(x) => out.push(x)
    }
  }
  out
}

///|
fn fused_over(
  items : Array[@value.Value],
  names : Array[String],
) -> Array[@value.Value] {
  if items.is_empty() {
    return []
  }
  let out : Array[@value.Value] = []
  for item in items {
    match fused_walk(item, names) {
      None => continue
      Some(@value.VList(inner)) =>
        for x in inner {
          out.push(x)
        }
      Some(x) => out.push(x)
    }
  }
  out
}

///|
/// 连续属性链行走（上游 FusedPropertySegment.eval：null 即短路）。
fn fused_walk(v : @value.Value, names : Array[String]) -> @value.Value? {
  let mut current : @value.Value? = Some(v)
  for name in names {
    match current {
      None => return None
      Some(c) => current = raw_prop(c, name)
    }
  }
  current
}

///|
/// 属性读取（Java null ≡ VNull/缺属性）：仅 VMap 有命名属性；
/// 缺失或 VNull 值 → None。
fn raw_prop(v : @value.Value, name : String) -> @value.Value? {
  match v {
    @value.VMap(m) =>
      match m.get(name) {
        Some(@value.VNull) | None => None
        Some(x) => Some(x)
      }
    _ => None
  }
}

///|
/// 非 Property 段作用于列表容器本体（绑定约束③）。
fn seg_on_list(seg : @segment.Segment, items : Array[@value.Value]) -> Curr? {
  match seg {
    @segment.ArrayIndex(index, allow_negative) =>
      array_index(items, index, allow_negative)
    @segment.RangeSlice(start, end, end_open) =>
      Some(Many(array_slice(items, start, end, end_open)))
    @segment.WildCard => Some(Many(list_copy(items)))
    @segment.DeepScan(name) => Some(Many(deep_scan_list(items, name)))
    @segment.FilterPredicate(f) => {
      let out : Array[@value.Value] = []
      for item in items {
        if filter_apply(f, item) {
          out.push(item)
        }
      }
      Some(Many(out))
    }
    _ => None // Property/FusedProperty 不会到达（eval_segment 已分派）
  }
}

///|
/// 非 Property 段作用于单值。
fn seg_on_value(seg : @segment.Segment, v : @value.Value) -> Curr? {
  match seg {
    @segment.ArrayIndex(_, _) => None
    @segment.RangeSlice(_, _, _) => None
    @segment.FilterPredicate(_) => None
    @segment.WildCard =>
      match v {
        @value.VMap(m) => {
          let out : Array[@value.Value] = []
          for k in m.keys() {
            out.push(m.get(k).unwrap())
          }
          Some(Many(out))
        }
        _ => None
      }
    @segment.DeepScan(name) => Some(Many(deep_scan_value(v, name)))
    _ => None
  }
}

///|
/// 下标读取（上游 ArrayAccessSegment：负索引 = size + index，越界 null）。
fn array_index(
  items : Array[@value.Value],
  index : Int32,
  allow_negative : Bool,
) -> Curr? {
  let size = items.length()
  let actual = if index < 0 && allow_negative { size + index } else { index }
  if actual < 0 || actual >= size {
    return None
  }
  Some(One(items[actual]))
}

///|
/// 冒号切片（上游 RangeSegment：负端 = size + v，双向 clamp [0, size]；
/// end_open = MAX 哨兵 → size；null 元素保留）。
fn array_slice(
  items : Array[@value.Value],
  start : Int32,
  end : Int32,
  end_open : Bool,
) -> Array[@value.Value] {
  let size = items.length()
  let from = if start < 0 {
    let v = size + start
    if v < 0 {
      0
    } else {
      v
    }
  } else if start > size {
    size
  } else {
    start
  }
  let to = if end_open {
    size
  } else if end < 0 {
    let v = size + end
    if v < 0 {
      0
    } else {
      v
    }
  } else if end > size {
    size
  } else {
    end
  }
  let out : Array[@value.Value] = []
  for i in from..<to {
    out.push(items[i])
  }
  out
}

///|
fn list_copy(items : Array[@value.Value]) -> Array[@value.Value] {
  let out : Array[@value.Value] = []
  for v in items {
    out.push(v)
  }
  out
}

///|
/// 深扫：命名扫描（上游 DeepScanSegment：map 命中非空值先收集，再递归
/// map 值 / 数组元素）；scan-all（None 名，绑定约束②钉定语义）= 收集
/// 子树全部非空值含自身。VNull 节点跳过（null 短路 + 上游 deepScan(null)）。
fn deep_scan_value(v : @value.Value, name : String?) -> Array[@value.Value] {
  let out : Array[@value.Value] = []
  deep_scan_into(v, name, out)
  out
}

///|
fn deep_scan_list(
  items : Array[@value.Value],
  name : String?,
) -> Array[@value.Value] {
  let out : Array[@value.Value] = []
  for item in items {
    deep_scan_into(item, name, out)
  }
  out
}

///|
fn deep_scan_into(
  v : @value.Value,
  name : String?,
  out : Array[@value.Value],
) -> Unit {
  match v {
    @value.VNull => ()
    @value.VMap(m) => {
      match name {
        Some(n) =>
          match m.get(n) {
            Some(@value.VNull) | None => ()
            Some(x) => out.push(x)
          }
        None => out.push(v)
      }
      for k in m.keys() {
        deep_scan_into(m.get(k).unwrap(), name, out)
      }
    }
    @value.VList(items) => {
      match name {
        Some(_) => ()
        None => out.push(v)
      }
      for item in items {
        deep_scan_into(item, name, out)
      }
    }
    _ =>
      match name {
        Some(_) => ()
        None => out.push(v)
      }
  }
}

///|
/// 过滤谓词求值（上游 Filter.apply 族）。
pub fn filter_apply(f : @segment.Filter, item : @value.Value) -> Bool {
  match f {
    @segment.FCmp(prop, op, expected) =>
      cmp_apply(raw_prop(item, prop), op, expected)
    @segment.FRegex(prop, pattern) =>
      match raw_prop(item, prop) {
        None => false
        Some(actual) => regex_subset_find(pattern, value_display(actual))
      }
    @segment.FLogic(left, @segment.LAnd, right) =>
      filter_apply(left, item) && filter_apply(right, item)
    @segment.FLogic(left, @segment.LOr, right) =>
      filter_apply(left, item) || filter_apply(right, item)
  }
}

///|
/// 比较（上游 CompareFilter.apply：缺失/null 属性 + 非空 expected → 仅 NE 真；
/// 数值 doubleValue 比较、string 字典序比较；不可比 → 仅 NE 真）。
fn cmp_apply(
  actual : @value.Value?,
  op : @segment.CmpOp,
  expected : @segment.FilterValue,
) -> Bool {
  match actual {
    None => op == @segment.CNe
    Some(a) =>
      match compare_actual(a, expected) {
        Some(ord) =>
          match op {
            @segment.CEq => ord == 0
            @segment.CNe => ord != 0
            @segment.CGt => ord > 0
            @segment.CGe => ord >= 0
            @segment.CLt => ord < 0
            @segment.CLe => ord <= 0
          }
        None => op == @segment.CNe
      }
  }
}

///|
/// 可比性判定（数值↔FNum 走 Double；VStr↔FStr 走字典序；其余不可比）。
fn compare_actual(
  actual : @value.Value,
  expected : @segment.FilterValue,
) -> Int32? {
  match actual {
    @value.VInt(i) =>
      match expected {
        @segment.FNum(x) => Some(dcmp(i.to_double(), x))
        _ => None
      }
    @value.VDec(d) =>
      match expected {
        @segment.FNum(x) => Some(dcmp(dec_to_f64(d), x))
        _ => None
      }
    @value.VStr(s) =>
      match expected {
        @segment.FStr(e) => Some(string_compare(s, e))
        _ => None
      }
    _ => None
  }
}

///|
fn dcmp(a : Double, b : Double) -> Int32 {
  a.compare(b)
}

///|
/// Dec → Double（unscaled / 10^scale；对齐上游 doubleValue 比较实态）。
fn dec_to_f64(d : @value.Dec) -> Double {
  let mut divisor = 1.0
  for _ in 0..<d.scale {
    divisor = divisor * 10.0
  }
  d.unscaled.to_double() / divisor
}

///|
/// 字典序比较（上游 String.compareTo 语义；MoonBit `String::compare` 非纯
/// 字典序，实测按长度优先——以逐码元比较承载）。
fn string_compare(a : String, b : String) -> Int32 {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  for i in 0..<n {
    let ca = a.get_char(i).unwrap().to_int()
    let cb = b.get_char(i).unwrap().to_int()
    if ca != cb {
      return ca - cb
    }
  }
  a.length() - b.length()
}

///|
/// 正则子集匹配（降级声明：字面包含 / `^` 前缀锚 / `$` 后缀锚；元字符已在
/// parse 期拒绝；对齐上游 RegexFilter `find()` 包含语义）。
pub fn regex_subset_find(pattern : String, s : String) -> Bool {
  let mut anchored_start = false
  let mut anchored_end = false
  let mut body = pattern
  if body.length() > 0 && body.get_char(0).unwrap() == '^' {
    anchored_start = true
    body = drop_first(body)
  }
  if body.length() > 0 && body.get_char(body.length() - 1).unwrap() == '$' {
    anchored_end = true
    body = drop_last(body)
  }
  if anchored_start && anchored_end {
    // 全串等值（^..$ 两锚）
    return s == body
  }
  if anchored_start {
    // 前缀
    return string_starts_with(s, body)
  }
  if anchored_end {
    // 后缀
    return string_ends_with(s, body)
  }
  // 包含（上游 find() 实态）
  s.contains(body)
}

///|
fn string_starts_with(s : String, prefix : String) -> Bool {
  if s.length() < prefix.length() {
    return false
  }
  for i in 0..<prefix.length() {
    if s.get_char(i).unwrap() != prefix.get_char(i).unwrap() {
      return false
    }
  }
  true
}

///|
fn string_ends_with(s : String, suffix : String) -> Bool {
  if s.length() < suffix.length() {
    return false
  }
  let off = s.length() - suffix.length()
  for i in 0..<suffix.length() {
    if s.get_char(off + i).unwrap() != suffix.get_char(i).unwrap() {
      return false
    }
  }
  true
}

///|
/// 值显示文本（上游 RegexFilter `actual.toString()` 面；容器走 JSON 文本）。
pub fn value_display(v : @value.Value) -> String {
  match v {
    @value.VNull => "null"
    @value.VBool(b) => if b { "true" } else { "false" }
    @value.VInt(i) => i.to_string()
    @value.VDec(d) => @value.dec_to_string(d)
    @value.VStr(s) => s
    _ => v.to_json().stringify()
  }
}

///|
/// 去首字符（segment 包私有同名 helper 的本包副本——exec 不复用 segment
/// 私有面；`^`/`$` 锚剥离支撑）。
fn drop_first(s : String) -> String {
  let sb = StringBuilder()
  for i in 1..<s.length() {
    sb.write_char(s.get_char(i).unwrap())
  }
  sb.to_string()
}

///|
/// 去尾字符。
fn drop_last(s : String) -> String {
  let sb = StringBuilder()
  for i in 0..<(s.length() - 1) {
    sb.write_char(s.get_char(i).unwrap())
  }
  sb.to_string()
}
