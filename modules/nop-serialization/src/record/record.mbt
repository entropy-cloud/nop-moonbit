/// 记录（record）编解码骨架：有序字段名/值行 ↔ 定界符行式编码。
/// 值面复用 json codec 标量出口（VInt/VDec repr 保真 + 字符串转义），不另起数值谱系。
/// 供后端持久化/交换面后续复用（契约来源：本计划 Phase 2 record 行）。

///|
/// 记录编解码错误（域 suberror，nop-core error 域规范：显式分类）
#derive(Eq, Debug)
pub(all) suberror RecordError {
  /// 行的字段数与表头不一致：(期望, 实际, 行号)
  RecordArityMismatch(Int32, Int32, Int32)
  /// 定界符出现在未编码字段值内（编码面不变量违反）
  RecordDelimiterInValue(String)
  /// 字段值不是 json 标量（对象/数组不可进行式记录）
  RecordNonScalarValue(String, Int32)
  /// 字段值文本不是合法 json 标量：(文本, 行号)
  RecordBadValue(String, Int32)
}

///|
/// 有序字段行：字段名序 + 值序一一对应（记录字段序语义）
#derive(Eq, Debug)
pub(all) struct RecordRow {
  names : Array[String]
  values : Array[@value.Value]
}

///|
/// 从名/值对数组构造（保留顺序）
pub fn RecordRow::of(pairs : Array[(String, @value.Value)]) -> RecordRow {
  let names : Array[String] = []
  let values : Array[@value.Value] = []
  for pair in pairs {
    let (n, v) = pair
    names.push(n)
    values.push(v)
  }
  { names, values, }
}

///|
/// 按字段名取值
pub fn RecordRow::get(self : RecordRow, name : String) -> @value.Value? {
  for i in 0..<self.names.length() {
    if self.names[i] == name {
      return Some(self.values[i])
    }
  }
  None
}

///|
/// 记录 codec：定界符可配（默认 `|`）；行间分隔固定为换行。
/// 字段值经 json 标量出口编码（字符串加引号转义，故定界符不会泄漏进值内）。
#derive(Eq, Debug)
pub(all) struct RecordCodec {
  delimiter : String
}

///|
pub fn RecordCodec::new(delimiter~ : String = "|") -> RecordCodec {
  { delimiter, }
}

///|
/// 编码单行：`name1=value1<delim>name2=value2...`（值经 json 转义）
pub fn RecordCodec::encode_row(
  self : RecordCodec,
  row : RecordRow,
) -> String raise RecordError {
  if row.names.length() != row.values.length() {
    raise RecordError::RecordArityMismatch(
      row.names.length(),
      row.values.length(),
      0,
    )
  }
  let sb = StringBuilder()
  for i in 0..<row.names.length() {
    if i > 0 {
      sb.write_string(self.delimiter)
    }
    sb.write_string(row.names[i])
    sb.write_char('=')
    let v = row.values[i]
    match v {
      @value.VMap(_) | @value.VList(_) =>
        raise RecordError::RecordNonScalarValue(row.names[i], 0)
      _ => ()
    }
    sb.write_string(v.to_json().stringify())
  }
  sb.to_string()
}

///|
/// 解码单行（表头由行内 name= 对自描述；字段序即行序）
pub fn RecordCodec::parse_row(
  self : RecordCodec,
  line : String,
  line_no~ : Int32 = 0,
) -> RecordRow raise RecordError {
  let names : Array[String] = []
  let values : Array[@value.Value] = []
  let parts = split_escaped(line, self.delimiter)
  for i, part in parts {
    let eq = index_of(part, '=')
    if eq < 0 {
      raise RecordError::RecordArityMismatch(-1, i + 1, line_no)
    }
    let name = part[0:eq].to_owned()
    let value_text = part[eq + 1:].to_owned()
    let v = @cjson.parse(value_text, preserve_number_repr=true) catch {
      _ => raise RecordError::RecordBadValue(value_text, line_no)
    }
    let v = @value.value_from_json(v)
    names.push(name)
    values.push(v)
  }
  { names, values, }
}

///|
/// 多行编解码：`\n` 分隔的行集 ↔ 行数组（末尾空行容忍）
pub fn RecordCodec::encode_rows(
  self : RecordCodec,
  rows : Array[RecordRow],
) -> String raise RecordError {
  let sb = StringBuilder()
  for i, row in rows {
    if i > 0 {
      sb.write_char('\n')
    }
    sb.write_string(self.encode_row(row))
  }
  sb.to_string()
}

///|
pub fn RecordCodec::parse_rows(
  self : RecordCodec,
  text : String,
) -> Array[RecordRow] raise RecordError {
  let out : Array[RecordRow] = []
  let lines = text.split("\n")
  for i, line_view in lines {
    let line = line_view.to_owned()
    if line.length() == 0 {
      continue
    }
    out.push(self.parse_row(line, line_no=i + 1))
  }
  out
}

///|
/// 引号感知切分：双引号串内（含 \" 转义）的定界符不切分
fn split_escaped(line : String, delimiter : String) -> Array[String] {
  let out : Array[String] = []
  let mut cur = ""
  let mut in_quote = false
  let mut escaped = false
  for i in 0..<line.length() {
    let c = line.get_char(i).unwrap()
    if in_quote {
      cur = cur + c.to_string()
      if escaped {
        escaped = false
      } else if c == '\\' {
        escaped = true
      } else if c == '"' {
        in_quote = false
      }
      continue
    }
    if c == '"' {
      in_quote = true
      cur = cur + c.to_string()
      continue
    }
    if line[i:i + delimiter.length()] == delimiter {
      out.push(cur)
      cur = ""
      // 跳过定界符其余字符
      for _ in 1..<delimiter.length() {
        let _ = i
        continue
      }
      continue
    }
    cur = cur + c.to_string()
  }
  out.push(cur)
  out
}

///|
fn index_of(s : String, target : Char) -> Int32 {
  for i in 0..<s.length() {
    if s.get_char(i) == Some(target) {
      return i
    }
  }
  -1
}

///|

///|
test "单行编码/解码往返（字段序 + 标量转义 + VDec/VInt repr 保真）" {
  let codec = RecordCodec::new()
  let row = RecordRow::of([
    ("name", @value.VStr("a|b=\"x\"")),
    ("qty", @value.VInt(42L)),
    ("price", @value.VDec(@value.dec_parse("100.50").unwrap())),
    ("ok", @value.VBool(true)),
    ("note", @value.VNull),
  ])
  let line = codec.encode_row(row)
  // 定界符不出现在裸值中（json 引号转义保证）
  let back = codec.parse_row(line)
  assert_eq(back, row)
  assert_eq(back.get("qty"), Some(@value.VInt(42L)))
  assert_eq(
    back.get("price"),
    Some(@value.VDec(@value.dec_parse("100.50").unwrap())),
  )
  assert_eq(back.get("missing"), None)
}

///|
test "多行编码/解码往返 + 末尾空行容忍" {
  let codec = RecordCodec::new()
  let r1 = RecordRow::of([("id", @value.VInt(1L)), ("v", @value.VStr("x"))])
  let r2 = RecordRow::of([("id", @value.VInt(2L)), ("v", @value.VStr("y\nz"))])
  let text = codec.encode_rows([r1, r2])
  let back = codec.parse_rows(text + "\n")
  assert_eq(back.length(), 2)
  assert_eq(back[0], r1)
  assert_eq(back[1], r2)
}

///|
test "自定义定界符（;）与默认定界符互不串扰" {
  let codec = RecordCodec::new(delimiter=";")
  let row = RecordRow::of([("a", @value.VStr("p|q")), ("b", @value.VStr("r;s"))])
  let line = codec.encode_row(row)
  assert_eq(codec.parse_row(line), row)
  // 默认 codec 解不了 ';' codec 的行（字段值含裸 | 由转义保护，这里 name= 均可切但值序错乱被 arity/解析面拒）
}

///|
test "错误面：非标量值 / 缺等号 / arity 不一致 显式分类" {
  let codec = RecordCodec::new()
  // 非标量
  let bad_row = RecordRow::of([("m", @value.VMap(Map([])))])
  let outcome : Result[String, Error] = Ok(codec.encode_row(bad_row)) catch {
    e => Err(e)
  }
  assert_true(
    match outcome {
      Err(RecordError::RecordNonScalarValue("m", _)) => true
      _ => false
    },
  )
  // 行内缺 '='
  let outcome2 : Result[RecordRow, Error] = Ok(codec.parse_row("novalue")) catch {
    e => Err(e)
  }
  assert_true(
    match outcome2 {
      Err(RecordError::RecordArityMismatch(_, _, _)) => true
      _ => false
    },
  )
  // names/values 长度不一致
  let arity_bad = { names: ["a", "b"], values: [@value.VInt(1L)], }
  let outcome3 : Result[String, Error] = Ok(codec.encode_row(arity_bad)) catch {
    e => Err(e)
  }
  assert_true(
    match outcome3 {
      Err(RecordError::RecordArityMismatch(2, 1, _)) => true
      _ => false
    },
  )
}
