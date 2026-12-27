// exec 包测试：各 Segment 求值语义 + 列表传播（绑定约束③）+ null 短路 +
// DeepScan/Filter + 正则子集 + value_display。

///|
/// Map 字面量构建 helper（`{ "k": v, ... }` 语法包装，保插入序测试断言）。
fn m(entries : Array[(String, @value.Value)]) -> @value.Value {
  let map : Map[String, @value.Value] = Map([], capacity=16)
  for e in entries {
    map.set(e.0, e.1)
  }
  @value.VMap(map)
}

///|
let tree : @value.Value = {
  let items : Array[@value.Value] = [
    m([
      ("x", @value.VStr("v")),
      ("n", @value.VInt(1)),
      ("s", @value.VStr("abc")),
    ]),
    m([
      ("x", @value.VStr("w")),
      ("n", @value.VInt(5)),
      ("s", @value.VStr("xbc")),
    ]),
    m([
      ("x", @value.VStr("v")),
      ("n", @value.VInt(10)),
      ("s", @value.VStr("zzz")),
    ]),
    m([("x", @value.VNull), ("n", @value.VInt(20)), ("s", @value.VStr("qqq"))]),
  ]
  m([
    ("a", @value.VInt(1)),
    ("items", @value.VList(items)),
    (
      "list2",
      @value.VList([
        @value.VInt(10),
        @value.VInt(20),
        @value.VInt(30),
        @value.VInt(40),
      ]),
    ),
    (
      "nested",
      m([("deep", m([("x", @value.VStr("v")), ("name", @value.VStr("root"))]))]),
    ),
    ("name", @value.VStr("top")),
  ])
}

///|
fn hits(expr : String) -> Array[@value.Value] raise @segment.ParseIssue {
  @exec.execute_all(@segment.optimize(@segment.parse(expr)), tree)
}

///|
fn hit_count(expr : String) -> Int32 raise @segment.ParseIssue {
  hits(expr).length()
}

///|
test "INV-J5 根与属性：$ 返回根本体；缺属性 null 短路 → 空匹配集" {
  assert_eq(@exec.execute_all([], tree), [tree])
  assert_eq(hits("$.name"), [@value.VStr("top")])
  // 缺属性 → null 短路 → executeAll 空（上游实态）
  assert_eq(hits("$.missing"), [])
  assert_eq(hits("$.a.missing.deep"), [])
}

///|
test "INV-J5 下标：负索引 = size+i；越界 null（INV-J5 ArrayIndex）" {
  assert_eq(hits("$.list2[0]"), [@value.VInt(10)])
  assert_eq(hits("$.list2[-1]"), [@value.VInt(40)])
  assert_eq(hits("$.list2[-4]"), [@value.VInt(10)])
  assert_eq(hits("$.list2[4]"), [])
  assert_eq(hits("$.list2[-5]"), [])
  // 非数组容器 → null
  assert_eq(hits("$.a[0]"), [])
}

///|
test "INV-J5 冒号切片：开放端/负端/clamp（绑定约束①）" {
  assert_eq(hits("$.list2[1:3]"), [@value.VInt(20), @value.VInt(30)])
  assert_eq(hits("$.list2[1:]"), [
    @value.VInt(20),
    @value.VInt(30),
    @value.VInt(40),
  ])
  assert_eq(hits("$.list2[:-1]"), [
    @value.VInt(10),
    @value.VInt(20),
    @value.VInt(30),
  ])
  assert_eq(hits("$.list2[-2:-1]"), [@value.VInt(30)])
  assert_eq(hits("$.list2[2:99]"), [@value.VInt(30), @value.VInt(40)])
  assert_eq(hits("$.list2[-99:2]"), [@value.VInt(10), @value.VInt(20)])
  assert_eq(hits("$.list2[3:1]"), [])
  // 非数组 → null
  assert_eq(hits("$.a[1:]"), [])
}

///|
test "INV-J5 通配：数组全元素 / 对象全值 / 标量 null" {
  assert_eq(hits("$.list2[*]"), [
    @value.VInt(10),
    @value.VInt(20),
    @value.VInt(30),
    @value.VInt(40),
  ])
  assert_eq(hits("$.list2[]"), [
    @value.VInt(10),
    @value.VInt(20),
    @value.VInt(30),
    @value.VInt(40),
  ])
  // 对象 → 全部值（插入序）
  assert_eq(hits("$.nested.*"), [
    m([("x", @value.VStr("v")), ("name", @value.VStr("root"))]),
  ])
  // 标量 → null
  assert_eq(hits("$.a[*]"), [])
}

///|
test "INV-J5 列表传播：Property 展平逐元素 + null 跳过（绑定约束③）" {
  // 融合链对当前对象整体求值：items 是列表、列表无命名属性 → null 短路
  // （上游 FusedPropertySegment.eval 在 List 上 getProperty 落 null 实态）
  assert_eq(hits("$.items.x"), [])
  // 通配展开列表后，融合段逐元素展平取 x（x 为 VNull 的元素被跳过）
  assert_eq(hits("$.items[*].x"), [
    @value.VStr("v"),
    @value.VStr("w"),
    @value.VStr("v"),
  ])
  // 通配展开 + 融合段逐元素 + 再下标：非 Property 段作用于列表本体
  assert_eq(hits("$.items[*].n[1]"), [@value.VInt(5)])
  // 展平后属性缺失 → 短路
  assert_eq(hits("$.items[*].n[1].foo"), [])
  // 缺属性元素全部跳过 → 空集
  assert_eq(hits("$.items[*].missing"), [])
}

///|
test "INV-J5 单段快速路径：无传播（$.items 本体 vs $.items.x 展平）" {
  // 上游 segments.size()==1 快速路径：Property 直接取属性、不展平
  match @exec.execute(@segment.optimize(@segment.parse("$.items")), tree) {
    Some(@exec.One(@value.VList(items))) => assert_eq(items.length(), 4)
    _ => abort("expected single-segment fast path to return list body")
  }
  // 融合链对当前对象整体求值：items（列表）无命名属性 → null 短路
  // （上游 FusedPropertySegment.eval 实态；列表值经通配展开后再逐元素取）
  assert_eq(
    @exec.execute(@segment.optimize(@segment.parse("$.items.n")), tree),
    None,
  )
  assert_eq(hits("$.items[*].n"), [
    @value.VInt(1),
    @value.VInt(5),
    @value.VInt(10),
    @value.VInt(20),
  ])
}

///|
test "INV-J5 FusedProperty：连续属性融合段 = Property 传播（绑定约束④）" {
  assert_eq(hits("$.nested.deep.x"), [@value.VStr("v")])
  assert_eq(
    @exec.execute(@segment.optimize(@segment.parse("$.nested.deep.name")), tree),
    Some(@exec.One(@value.VStr("root"))),
  )
  // 融合链中途 null 短路
  assert_eq(
    @exec.execute(@segment.optimize(@segment.parse("$.nested.missing.x")), tree),
    None,
  )
}

///|
test "INV-J5 null 短路：链上任何 null 中断整链" {
  assert_eq(
    @exec.execute(@segment.optimize(@segment.parse("$.missing[*]")), tree),
    None,
  )
  assert_eq(
    @exec.execute(@segment.optimize(@segment.parse("$.a.x[*]")), tree),
    None,
  )
  // 链中 null 短路优先于 DeepScan（上游 current == null → return null）
  assert_eq(
    @exec.execute(@segment.optimize(@segment.parse("$.missing..name")), tree),
    None,
  )
  // DeepScan 对 null 起点（root 面）不短路 → 空列表（上游 deepScan(null) 实态）
  assert_eq(
    @exec.execute(
      [@segment.Root, @segment.DeepScan(Some("name"))],
      @value.VNull,
    ),
    Some(@exec.Many([])),
  )
}

///|
test "INV-J6 深扫：命名扫描（先自身后子树、递归嵌套）" {
  let found = hits("$..name")
  assert_eq(found.length(), 2)
  // 先收集顶层自身命中（name: "top"），再递归 nested.deep.name: "root"
  assert_eq(found[0], @value.VStr("top"))
  assert_eq(found[1], @value.VStr("root"))
  assert_eq(hits("$.nested..x"), [@value.VStr("v")])
  // 数组内递归（4 个元素各自的 s）
  assert_eq(hit_count("$.items..s"), 4)
}

///|
test "INV-J6 深扫：scan-all（None 名，绑定约束②钉定语义）" {
  // scan-all 收集子树全部非空值含自身；VNull 跳过
  let small : @value.Value = m([
    ("a", @value.VInt(1)),
    ("b", @value.VList([@value.VStr("x")])),
  ])
  let got = @exec.execute_all([@segment.Root, @segment.DeepScan(None)], small)
  // 自身(map) + a + b(list) + "x"
  assert_eq(got.length(), 4)
  assert_eq(got[0], small)
  assert_eq(got[1], @value.VInt(1))
  assert_eq(got[2], @value.VList([@value.VStr("x")]))
  assert_eq(got[3], @value.VStr("x"))
  // VNull 值不收集
  let with_null : @value.Value = m([("a", @value.VNull), ("b", @value.VInt(2))])
  assert_eq(
    @exec.execute_all([@segment.Root, @segment.DeepScan(None)], with_null),
    [with_null, @value.VInt(2)],
  )
  // null 短路：VNull 起点空集（上游 deepScan(null) 实态）
  assert_eq(
    @exec.execute_all([@segment.Root, @segment.DeepScan(None)], @value.VNull),
    [],
  )
}

///|
test "INV-J7 过滤：比较 op 六面（数值 Double / string 字典序）" {
  assert_eq(hit_count("$.items[?(@.x == 'v')]"), 2)
  assert_eq(hit_count("$.items[?(@.x != 'v')]"), 2)
  // != 对缺失属性亦真（上游 null 面 + 非空 expected）
  assert_eq(hit_count("$.items[?(@.missing != 'v')]"), 4)
  assert_eq(hit_count("$.items[?(@.n > 4)]"), 3)
  assert_eq(hit_count("$.items[?(@.n >= 5)]"), 3)
  assert_eq(hit_count("$.items[?(@.n < 5)]"), 1)
  assert_eq(hit_count("$.items[?(@.n <= 1)]"), 1)
  // string 字典序：仅 'abc' < 'b'（'q' > 'b'）
  assert_eq(hit_count("$.items[?(@.s < 'b')]"), 1)
  // 不可比（string vs number）→ 仅 NE 真
  assert_eq(hit_count("$.items[?(@.s != 5)]"), 4)
  assert_eq(hit_count("$.items[?(@.s == 5)]"), 0)
  // 保留命中元素本体
  assert_eq(hits("$.items[?(@.n == 10)]"), [
    m([
      ("x", @value.VStr("v")),
      ("n", @value.VInt(10)),
      ("s", @value.VStr("zzz")),
    ]),
  ])
}

///|
test "INV-J7 过滤：正则子集（字面包含/前缀/后缀；降级面 .parse 期已拒）" {
  // 字面包含（上游 find() 实态）：含 'b' 的 abc、xbc
  assert_eq(hit_count("$.items[?(@.s =~ 'b')]"), 2)
  assert_eq(hit_count("$.items[?(@.s =~ '^ab')]"), 1)
  assert_eq(hit_count("$.items[?(@.s =~ 'bc$')]"), 2)
  assert_eq(hit_count("$.items[?(@.s =~ '^zzz$')]"), 1)
  // 缺失属性 → false
  assert_eq(hit_count("$.items[?(@.missing =~ 'b')]"), 0)
  // .regex_subset_find 直测
  assert_true(@exec.regex_subset_find("^ab", "abc"))
  assert_false(@exec.regex_subset_find("^ab", "xab"))
  assert_true(@exec.regex_subset_find("bc$", "abc"))
  assert_false(@exec.regex_subset_find("bc$", "bcd"))
  assert_true(@exec.regex_subset_find("b", "abc"))
  assert_true(@exec.regex_subset_find("^ab$", "ab"))
}

///|
test "INV-J7 过滤：逻辑 && / ||" {
  assert_eq(hit_count("$.items[?(@.x == 'v' && @.n > 4)]"), 1)
  assert_eq(hit_count("$.items[?(@.x == 'v' || @.n > 15)]"), 3)
  assert_eq(hit_count("$.items[?(@.x == 'q' || @.n == 1 || @.s =~ 'z')]"), 2)
  // 谓词作用于非数组 → null
  assert_eq(hits("$.a[?(@.x = 1)]"), [])
}

///|
test "INV-J5 组合管线：切片/通配/深扫/谓词串联" {
  assert_eq(hits("$.list2[1:3][0]"), [@value.VInt(20)])
  assert_eq(hit_count("$.items[*].n"), 4)
  assert_eq(hits("$.items[?(@.x == 'v')].s"), [
    @value.VStr("abc"),
    @value.VStr("zzz"),
  ])
  // 深扫 scan-all 后接谓词：谓词逐元素作用于收集集（含容器）；
  // `..[?(...)]` 上游 parseBracketDeepScan 无 '?' 分支（报错面），经手工
  // 段序列承载 scan-all→谓词组合语义
  assert_eq(
    @exec.execute_all(
      [
        @segment.Root,
        @segment.DeepScan(None),
        @segment.FilterPredicate(
          @segment.FCmp("name", @segment.CEq, @segment.FStr("root")),
        ),
      ],
      tree,
    ),
    [m([("x", @value.VStr("v")), ("name", @value.VStr("root"))])],
  )
  // 端到端：items 里 x=='v' 的 n 值
  assert_eq(hits("$.items[?(@.x = 'v')].n"), [@value.VInt(1), @value.VInt(10)])
}

///|
test "INV-J7 .value_display：标量/容器显示面" {
  assert_eq(@exec.value_display(@value.VStr("s")), "s")
  assert_eq(@exec.value_display(@value.VInt(42)), "42")
  assert_eq(@exec.value_display(@value.VBool(true)), "true")
  assert_eq(@exec.value_display(@value.VNull), "null")
  let d = @value.dec_parse("1.5").unwrap()
  assert_eq(@exec.value_display(@value.VDec(d)), "1.5")
  // 容器走 JSON 文本
  assert_eq(@exec.value_display(@value.VList([@value.VInt(1)])), "[1]")
}
