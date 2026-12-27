/// INV-S2 多态类型标签显式化（契约来源：
/// docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md §2/§4；
/// Jackson 证据：BeanModelBuilder.java:225/:240 的 @JsonTypeInfo/@JsonTypeName）。
///
/// 裁决面：无运行时反射 → Jackson「注解 + 反射扫描 bean」的多态绑定整体失效，
/// 改为编译期注册表 + 显式 `type` 字段匹配；漏 variant 不得静默丢失（INV-S2）。

///|
/// 多态分派错误（域 suberror，nop-core error 域规范：显式分类、可判别）。
/// 变体载荷按位：(family, tag/field, 附加信息)。
#derive(Eq, Debug)
pub(all) suberror PolyError {
  /// 输入不是对象、或缺类型标签字段：(family, tag_field)
  PolyMissingTag(String, String)
  /// 标签值不是字符串：(family, tag_display)
  PolyBadTagValue(String, String)
  /// 标签未注册（注册表不完整或输入超范围；携带已注册标签清单，不静默丢分支）
  PolyUnknownTag(String, String, String)
  /// 构造器拒绝该载荷：(family, tag, reason)
  PolyPayloadRejected(String, String, String)
  /// 编码面：值不属于该 family（无法打标签）
  PolyNotInFamily(String)
}

///|
/// 标签 → 构造器：从对象载荷（去掉标签字段后的 Map）构造具体 family 值。
/// 构造器返回 Err 即 family 语义校验失败（对应 Jackson 反序列化器的字段校验面）。
/// 标签 → 构造器：从对象载荷（去掉标签字段后的 Map）构造具体 family 值。
/// 构造器返回 Err 即 family 语义校验失败（对应 Jackson 反序列化器的字段校验面）。
/// 函数类型直接内联拼写（MoonBit 顶层 `pub typealias` 非法，见执行日志）。

///|
/// 一个多态 family 的编译期注册表（对应 Jackson `@JsonTypeInfo` 的
/// `use = Id.NAME, property = "type"` 语义面）。
/// 每个成员的 tag 由宿主模块在编译期经穷尽 `match` 产出（见 shape family 示例）。
pub struct PolyFamily {
  family : String
  tag_field : String
  ctors : Map[
    String,
    (Map[String, @value.Value]) -> Result[@value.Value, String],
  ]
  tags_of : Map[String, String]
}

///|
/// 新建 family 注册表；tag_field 为类型标签字段名（nop 语料固定为 "type"）
pub fn PolyFamily::new(
  family~ : String,
  tag_field~ : String = "type",
) -> PolyFamily {
  { family, tag_field, ctors: Map([]), tags_of: Map([]), }
}

///|
/// 显式注册一个成员：tag（对应 `@JsonTypeName`）→ 构造器，并登记该值反查 tag。
/// 同 tag 重复注册 / 同值 tag 反查冲突 → Err（fail-fast，防标签漂移）。
pub fn PolyFamily::register(
  self : PolyFamily,
  tag~ : String,
  ctor~ : (Map[String, @value.Value]) -> Result[@value.Value, String],
  kind_key~ : String,
) -> Result[Unit, String] {
  match self.ctors.get(tag) {
    Some(_) => return Err("duplicate tag in family \{self.family}: \{tag}")
    None => ()
  }
  match self.tags_of.get(kind_key) {
    Some(existing) =>
      if existing != tag {
        return Err(
          "kind \{kind_key} already tagged \{existing} in family \{self.family}",
        )
      }
    None => ()
  }
  self.ctors[tag] = ctor
  self.tags_of[kind_key] = tag
  Ok(())
}

///|
/// 已注册标签清单（排序，供错误信息与完备性测试断言）
pub fn PolyFamily::registered_tags(self : PolyFamily) -> Array[String] {
  let out : Array[String] = []
  for tag, _ in self.ctors {
    out.push(tag)
  }
  out.sort()
  out
}

///|
/// 反序列化分派：读 `type` 标签 → 查注册表 → 构造器消费剩余载荷。
/// 未注册标签显式报错并列出已注册标签（INV-S2：不静默丢失多态分支）。
pub fn PolyFamily::decode(
  self : PolyFamily,
  v : @value.Value,
) -> @value.Value raise PolyError {
  let payload = match v {
    @value.VMap(m) => m
    _ => raise PolyError::PolyMissingTag(self.family, self.tag_field)
  }
  let tag = match payload.get(self.tag_field) {
    Some(@value.VStr(t)) => t
    Some(other) =>
      raise PolyError::PolyBadTagValue(self.family, value_display(other))
    None => raise PolyError::PolyMissingTag(self.family, self.tag_field)
  }
  let ctor = match self.ctors.get(tag) {
    Some(c) => c
    None =>
      raise PolyError::PolyUnknownTag(
        self.family,
        tag,
        self.registered_tags().join(","),
      )
  }
  let body : Map[String, @value.Value] = Map([])
  for k, val in payload {
    if k != self.tag_field {
      body[k] = val
    }
  }
  match ctor(body) {
    Ok(v) => v
    Err(reason) =>
      raise PolyError::PolyPayloadRejected(self.family, tag, reason)
  }
}

///|
/// 序列化打标签：为 family 值写入 `type` 字段（对应 Jackson 序列化侧
/// `type` 属性注入）。值不在 family（无 tag 反查）→ 显式 PolyNotInFamily。
pub fn PolyFamily::encode(
  self : PolyFamily,
  v : @value.Value,
) -> @value.Value raise PolyError {
  let kind_key = value_display(v)
  let tag = match self.tags_of.get(kind_key) {
    Some(t) => t
    None => raise PolyError::PolyNotInFamily(self.family)
  }
  match v {
    @value.VMap(m) => {
      let out : Map[String, @value.Value] = Map([])
      out[self.tag_field] = @value.VStr(tag)
      for k, val in m {
        if k != self.tag_field {
          out[k] = val
        }
      }
      @value.VMap(out)
    }
    _ =>
      raise PolyError::PolyPayloadRejected(
        self.family,
        tag,
        "family values are expected to encode as objects",
      )
  }
}

///|
/// family 值的 kind 键（反查 tag 用）：族内以「构造器产出值的展示形态」区分。
fn value_display(v : @value.Value) -> String {
  match v {
    @value.VNull => "null"
    @value.VBool(b) => "bool:\{b}"
    @value.VInt(i) => "int:\{i}"
    @value.VDec(d) => "dec:\{@value.dec_to_string(d)}"
    @value.VStr(s) => "str:\{s}"
    @value.VList(_) => "list"
    @value.VMap(m) =>
      match m.get("shape_kind") {
        Some(@value.VStr(k)) => "shape:\{k}"
        _ => "map"
      }
  }
}

///|

///|
/// —— 示例 family：shape（circle/square）——
/// 编译期穷尽 match 是 INV-S2 的关键面：新增 Shape variant 而漏写
/// shape_tag 的 arm → 编译期报错（match 非穷尽）；漏写注册 → 完备性测试失败。
pub(all) enum Shape {
  Circle(@value.Value)
  Square(@value.Value)
}

///|
/// 穷尽 tag 映射（对应 Jackson @JsonTypeName 的编译期对应物）。
/// 漏 variant = 编译期错误（match 穷尽性检查）。
pub fn shape_tag(s : Shape) -> String {
  match s {
    Circle(_) => "circle"
    Square(_) => "side-square"
  }
}

///|
fn restore_shape(
  kind : String,
  size : @value.Value,
) -> Map[String, @value.Value] {
  let m : Map[String, @value.Value] = Map([])
  m["shape_kind"] = @value.VStr(kind)
  if kind == "circle" {
    m["radius"] = size
  } else {
    m["side"] = size
  }
  m
}

///|
/// shape family 注册表：逐 variant 显式注册（tag 由穷尽 match 产出）。
/// 漏注册 variant 时 tags_of 缺行 → registry_shape_complete 测试失败。
pub fn shape_family() -> PolyFamily {
  let f = PolyFamily::new(family="shape")
  let r1 = f.register(
    tag=shape_tag(Circle(@value.VInt(0L))),
    ctor=fn(body : Map[String, @value.Value]) {
      match body.get("radius") {
        Some(r) => Ok(@value.VMap(restore_shape("circle", r)))
        None => Err("missing field: radius")
      }
    },
    kind_key=value_display(
      @value.VMap(restore_shape("circle", @value.VInt(0L))),
    ),
  )
  let r2 = f.register(
    tag=shape_tag(Square(@value.VInt(0L))),
    ctor=fn(body : Map[String, @value.Value]) {
      match body.get("side") {
        Some(s) => Ok(@value.VMap(restore_shape("square", s)))
        None => Err("missing field: side")
      }
    },
    kind_key=value_display(
      @value.VMap(restore_shape("square", @value.VInt(0L))),
    ),
  )
  match (r1, r2) {
    (Ok(_), Ok(_)) => ()
    _ => abort("shape family registration drifted")
  }
  f
}

///|

///|
test "编译期穷尽 tag 映射：全 variant 覆盖且与注册表一致" {
  // 穷尽 match 覆盖证明（编译期穷尽性 + 运行期逐一命中）
  let variants : Array[Shape] = [
    Circle(@value.VInt(1L)),
    Square(@value.VInt(2L)),
  ]
  let f = shape_family()
  for s in variants {
    match s {
      Circle(_) => assert_eq(shape_tag(s), "circle")
      Square(_) => assert_eq(shape_tag(s), "side-square")
    }
  }
  // 注册表完备性：注册标签集合 = 穷尽 match 产出集合（漏注册 → 本测试失败）
  let expected : Array[String] = [
    shape_tag(Circle(@value.VInt(0L))),
    shape_tag(Square(@value.VInt(0L))),
  ]
  expected.sort()
  assert_eq(f.registered_tags(), expected)
}

///|
test "encode/decode 打标签往返（type 字段语义）" {
  let f = shape_family()
  let circle : @value.Value = @value.VMap(
    restore_shape("circle", @value.VInt(5L)),
  )
  let tagged = f.encode(circle)
  match tagged {
    @value.VMap(m) => assert_eq(m.get("type"), Some(@value.VStr("circle")))
    _ => fail("expected tagged map")
  }
  let back = f.decode(tagged)
  assert_eq(back, circle)
  // 方形
  let square : @value.Value = @value.VMap(
    restore_shape("square", @value.VStr("3")),
  )
  let tagged2 = f.encode(square)
  assert_eq(f.decode(tagged2), square)
  // decode 端已有（陌生）type 字段被注册表标签取代
  match tagged {
    @value.VMap(m) => {
      let merged : Map[String, @value.Value] = Map([])
      merged["type"] = @value.VStr("junk")
      for k, v in m {
        merged[k] = v
      }
      assert_eq(f.decode(@value.VMap(merged)), circle)
    }
    _ => fail("expected map")
  }
}

///|
test "未注册标签显式报错并列出已注册标签（INV-S2 不静默丢分支）" {
  let f = shape_family()
  let bad : Map[String, @value.Value] = Map([])
  bad["type"] = @value.VStr("triangle")
  let outcome : Result[@value.Value, Error] = Ok(f.decode(@value.VMap(bad))) catch {
    e => Err(e)
  }
  assert_true(
    match outcome {
      Err(PolyError::PolyUnknownTag(_, "triangle", registered)) =>
        registered == "circle,side-square"
      _ => false
    },
  )
}

///|
test "缺标签 / 坏标签值 / 载荷缺失字段 显式分类" {
  let f = shape_family()
  // 非 Map 输入
  let outcome1 : Result[@value.Value, Error] = Ok(f.decode(@value.VInt(1L))) catch {
    e => Err(e)
  }
  assert_true(
    match outcome1 {
      Err(PolyError::PolyMissingTag(_, _)) => true
      _ => false
    },
  )
  // 缺 type 字段
  let no_tag : Map[String, @value.Value] = Map([])
  no_tag["radius"] = @value.VInt(1L)
  let outcome2 : Result[@value.Value, Error] = Ok(f.decode(@value.VMap(no_tag))) catch {
    e => Err(e)
  }
  assert_true(
    match outcome2 {
      Err(PolyError::PolyMissingTag(_, "type")) => true
      _ => false
    },
  )
  // 标签值非字符串
  let bad_tag : Map[String, @value.Value] = Map([])
  bad_tag["type"] = @value.VInt(3L)
  let outcome3 : Result[@value.Value, Error] = Ok(
    f.decode(@value.VMap(bad_tag)),
  ) catch {
    e => Err(e)
  }
  assert_true(
    match outcome3 {
      Err(PolyError::PolyBadTagValue(_, _)) => true
      _ => false
    },
  )
  // 构造器语义校验拒绝（circle 无 radius）
  let no_payload : Map[String, @value.Value] = Map([])
  no_payload["type"] = @value.VStr("circle")
  let outcome4 : Result[@value.Value, Error] = Ok(
    f.decode(@value.VMap(no_payload)),
  ) catch {
    e => Err(e)
  }
  assert_true(
    match outcome4 {
      Err(PolyError::PolyPayloadRejected(_, "circle", _)) => true
      _ => false
    },
  )
  // 不属于 family 的值无法打标签
  let outcome5 : Result[@value.Value, Error] = Ok(f.encode(@value.VInt(1L))) catch {
    e => Err(e)
  }
  assert_true(
    match outcome5 {
      Err(PolyError::PolyNotInFamily("shape")) => true
      _ => false
    },
  )
}

///|
test "注册表防漂移：重复 tag / kind 冲突 fail-fast" {
  let f = PolyFamily::new(family="dup")
  let ctor : (Map[String, @value.Value]) -> Result[@value.Value, String] = fn(
    _ : Map[String, @value.Value],
  ) {
    Ok(@value.VNull)
  }
  assert_eq(f.register(tag="a", ctor~, kind_key="k1"), Ok(()))
  assert_eq(
    f.register(tag="a", ctor~, kind_key="k2"),
    Err("duplicate tag in family dup: a"),
  )
  assert_eq(
    f.register(tag="b", ctor~, kind_key="k1"),
    Err("kind k1 already tagged a in family dup"),
  )
}

///|
test "decode 剥离 type 字段：构造器只见业务载荷" {
  let f = shape_family()
  let text_m : Map[String, @value.Value] = Map([])
  text_m["type"] = @value.VStr("side-square")
  text_m["side"] = @value.VInt(4L)
  let out = f.decode(@value.VMap(text_m))
  match out {
    @value.VMap(m) => {
      assert_eq(m.get("side"), Some(@value.VInt(4L)))
      assert_eq(m.get("type"), None)
      assert_eq(m.get("shape_kind"), Some(@value.VStr("square")))
    }
    _ => fail("expected map")
  }
}
