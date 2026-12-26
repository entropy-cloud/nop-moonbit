/// W17 nop-postgres: 适配层离线单测（wbtest）。覆盖面：rewrite_placeholders
/// （含单引号字面量内 `?` 不重写）、DecText ToSql（format/accepts/to_sql
/// Text 编码）、NumericDec FromSql（Text 解析 + Binary 手工构造 wire 字节
/// 解码，字节布局沿 numeric_binary_to_dec 的实现知识）、box_value/box_args
/// （可离线装箱变体 + VList/VMap 拒绝）、double_to_dec2。
/// 离线不可测面（README + 计划如实记录，不算失败）：`@client.Row` 与
/// `@pgpool.GenericClient`/`Pool` 无法离线构造 → query_sqldesc/unbox_row/
/// exec_values/with_pool/with_client 的会话/行对象路径为示例级 live 面
/// （NOP_PG_LIVE_TESTS 门控，归 examples，WI18 归口）。
/// 调用口径：FromSql trait 方法带隐式 Self 面，wbtest 内以限定调用
/// `@client.FromSql::from_sql(...)` + 返回类型注解决 receiver；
/// ToSql 方法带显式 Self，直接 `@client.ToSql::method(receiver, ...)`。

///|
/// numeric(oid 1700) Type 构造走公开 `Type::unknown`（driver 无 numeric
/// 内建描述符；wbtest 亦不可对 read-only struct 做字面量构造）。
fn numeric_type() -> @client.Type {
  @client.Type::unknown(1700U, name="numeric")
}

///|
fn numeric_wire(
  ndigits : Int32,
  weight : Int32,
  sign : Int32,
  dscale : Int32,
  digits : Array[Int32],
) -> BytesView {
  let buf = @buffer.Buffer()
  fn put_u16(v : Int32) {
    buf.write_uint16_be(v.to_uint16())
  }

  put_u16(ndigits)
  put_u16(weight)
  put_u16(sign)
  put_u16(dscale)
  for d in digits {
    put_u16(d)
  }
  buf.to_bytes()[:]
}

///|

///|
test "rewrite_placeholders: ? becomes $1..$n in order" {
  assert_eq(rewrite_placeholders("SELECT 1"), "SELECT 1")
  assert_eq(rewrite_placeholders("a = ? AND b = ?"), "a = $1 AND b = $2")
  assert_eq(
    rewrite_placeholders("INSERT INTO t (x, y) VALUES (?, ?)"),
    "INSERT INTO t (x, y) VALUES ($1, $2)",
  )
  assert_eq(rewrite_placeholders(""), "")
}

///|
test "rewrite_placeholders: ? inside single-quoted literal NOT rewritten" {
  assert_eq(
    rewrite_placeholders("name = '?not a param?' AND id = ?"),
    "name = '?not a param?' AND id = $1",
  )
  assert_eq(rewrite_placeholders("'?' '?' ?"), "'?' '?' $1")
}

///|
test "DecText ToSql: Text wire format, accepts any type, encodes fixed-point text" {
  let t = numeric_type()
  let dt = DecText::{ value: @value.dec_parse("123.45").unwrap(), }
  assert_eq(@client.ToSql::format(dt, t), @client.WireFormat::Text)
  assert_eq(@client.ToSql::accepts(dt, @client.Type::text()), true)
  assert_eq(@client.ToSql::moonbit_type_name(dt), "DecText")
  let buf = @buffer.Buffer()
  ignore(@client.ToSql::to_sql(dt, t, buf))
  assert_eq(buf.to_bytes(), @utf8.encode("123.45"))
}

///|
test "NumericDec FromSql: Text wire parses decimal text" {
  let parsed : NumericDec = @client.FromSql::from_sql(
    numeric_type(),
    @client.WireFormat::Text,
    @utf8.encode("123.45")[:],
  )
  assert_eq(@value.dec_to_string(parsed.value), "123.45")
}

///|
test "NumericDec FromSql: bad numeric text raises PgAdapterError::Invalid" {
  let e_bad = @test.expect_error(() => {
    let _ignore : NumericDec = @client.FromSql::from_sql(
      numeric_type(),
      @client.WireFormat::Text,
      @utf8.encode("not-a-number")[:],
    )
  })
  assert_true(e_bad is PgAdapterError::Invalid(_))
}

///|
test "NumericDec FromSql: Binary wire decodes base-10000 digit groups" {
  let t = numeric_type()
  // 123.45: ndigits=2 weight=0 sign=0 dscale=2 digits=[123, 4500]
  let dec : NumericDec = @client.FromSql::from_sql(
    t,
    @client.WireFormat::Binary,
    numeric_wire(2, 0, 0, 2, [123, 4500]),
  )
  assert_eq(@value.dec_to_string(dec.value), "123.45")
  // -0.5: sign=0x4000, weight=-1 (0xFFFF), dscale=1, digits=[5000]
  let neg : NumericDec = @client.FromSql::from_sql(
    t,
    @client.WireFormat::Binary,
    numeric_wire(1, 65535, 0x4000, 1, [5000]),
  )
  assert_eq(@value.dec_to_string(neg.value), "-0.5")
  // 7 (integer, dscale=0): ndigits=1 weight=0 digits=[7]
  let int_ : NumericDec = @client.FromSql::from_sql(
    t,
    @client.WireFormat::Binary,
    numeric_wire(1, 0, 0, 0, [7]),
  )
  assert_eq(@value.dec_to_string(int_.value), "7")
}

///|
test "box_value: VNull/VBool/VInt/VStr/VDec box without raising" {
  let null_boxed = box_value(@value.VNull)
  let bool_boxed = box_value(@value.VBool(true))
  let int_boxed = box_value(@value.VInt(3))
  let str_boxed = box_value(@value.VStr("x"))
  let dec_boxed = box_value(@value.VDec(@value.dec_parse("1.50").unwrap()))
  assert_eq(@client.ToSql::moonbit_type_name(null_boxed), "Option")
  assert_eq(@client.ToSql::moonbit_type_name(bool_boxed), "Bool")
  assert_eq(@client.ToSql::moonbit_type_name(int_boxed), "Int64")
  assert_eq(@client.ToSql::moonbit_type_name(str_boxed), "String")
  assert_eq(@client.ToSql::moonbit_type_name(dec_boxed), "DecText")
}

///|
test "box_args: all variants box in order" {
  let boxed_args = box_args([
    @value.VNull,
    @value.VBool(false),
    @value.VInt(1),
    @value.VStr("s"),
    @value.VDec(@value.Dec::{ unscaled: 150L, scale: 2, }),
  ])
  assert_eq(boxed_args.length(), 5)
}

///|
test "box_value: VList/VMap boxing explicitly rejected (W3 §6.3 gaps ②③)" {
  let list_empty : Array[@value.Value] = []
  let e_list = @test.expect_error(() => box_value(@value.VList(list_empty)))
  assert_true(e_list is PgAdapterError::Invalid(_))
  let map_empty : Map[String, @value.Value] = Map([])
  let e = @test.expect_error(() => box_value(@value.VMap(map_empty)))
  assert_true(e is PgAdapterError::Invalid(_))
}

///|
test "double_to_dec2: round-half-up to scale 2" {
  assert_eq(@value.dec_to_string(double_to_dec2(19.99)), "19.99")
  assert_eq(@value.dec_to_string(double_to_dec2(1.235)), "1.24")
  assert_eq(@value.dec_to_string(double_to_dec2(-2.5)), "-2.50")
  assert_eq(@value.dec_to_string(double_to_dec2(0.0)), "0.00")
}
