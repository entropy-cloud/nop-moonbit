/// tabular/：表格数据面（RFC4180 CSV 解析 + 闭合集类型推断 + 结果集模型）。
/// derivation 申报：上游 nop-duckdb 无任何 Java 侧 CSV 解析实现（read_csv_auto 为
/// 宿主引擎函数，readExternal 仅组装语句引用形）；本包 = roadmap WI3 行综合面。
/// 上游锚仅落在语句引用形（见 sqlgen/ 包）；Parquet 解析 = 评审 REQUIRED ① 显式降级
/// （宿主引擎 read_parquet 域，本包不涉及）。
/// INV-T1：CSV 面 = RFC4180 完整（引号包裹/"" 转义/内嵌逗号·引号·换行/CRLF·LF 记录
///   分隔/表头可选/尾随换行不产空记录）；空白语义钉定 = 字段逐字保留不裁剪。
/// INV-T2：类型推断闭合集 = string/int/float/bool/null，禁自扩；歧义（列内混合类型）
///   归 string（TText）。
/// INV-T3：纯文本/内存计算零 IO、零宿主依赖（四后端可用）。

///|
/// CSV 解析有限错误枚举（综合面）。
pub(all) enum ParseError {
  /// 引号字段未闭合（携带记录起始行号，从 1 计）
  EUnterminatedQuote(Int32)
  /// 记录列数不一致（首记录列数, 违规记录列数, 违规记录行号从 1 计）
  EColumnCountMismatch(Int32, Int32, Int32)
  /// 引号关闭后出现非法尾随字符（携带说明文本）
  EInvalidAfterQuote(String)
  /// 未归类输入错误（携带说明文本；兜底）
  EUnknown(String)
}

///|
/// 错误消息（英文）。
pub fn ParseError::message(self : ParseError) -> String {
  match self {
    EUnterminatedQuote(row) =>
      "unterminated quoted field starting at record " + row.to_string()
    EColumnCountMismatch(expected, actual, row) =>
      "record " +
      row.to_string() +
      " has " +
      actual.to_string() +
      " fields, expected " +
      expected.to_string()
    EInvalidAfterQuote(reason) => reason
    EUnknown(reason) => reason
  }
}

///|
/// CSV 解析配置：header=true 时首记录作列名（表头可选，INV-T1）。
pub(all) struct CsvConfig {
  header : Bool
}

///|
/// 默认配置：无表头。
pub fn CsvConfig::default() -> CsvConfig {
  { header: false, }
}

///|
/// 表头配置。
pub fn CsvConfig::with_header() -> CsvConfig {
  { header: true, }
}

///|
/// 单元格值（INV-T2 闭合集；VNull = 空字段）。
#derive(Eq, @debug.Debug)
pub(all) enum CsvValue {
  VNull
  VBool(Bool)
  VInt(Int64)
  VFloat(Double)
  VText(String)
}

///|
/// 列类型（INV-T2 闭合集投影；任何列恒容忍 VNull 空值面）。
#derive(Eq, @debug.Debug)
pub(all) enum ColumnType {
  TText
  TInteger
  TFloat
  TBool
}

///|
/// 类型名（schema 报告用，英文小写）。
pub fn ColumnType::name(self : ColumnType) -> String {
  match self {
    TText => "text"
    TInteger => "integer"
    TFloat => "float"
    TBool => "bool"
  }
}

///|
/// 列 schema：列名 + 推断类型。
pub(all) struct ColumnSchema {
  name : String
  mut ctype : ColumnType
}

///|
/// 结果集模型：列 schema + 行批存储 + 行/列双批访问 + 空值面（INV-T3 纯内存）。
pub(all) struct ResultSet {
  schema : FixedArray[ColumnSchema]
  rows : FixedArray[FixedArray[CsvValue]]
}

///|
/// 行数。
pub fn ResultSet::row_count(self : ResultSet) -> Int32 {
  self.rows.length()
}

///|
/// 列数。
pub fn ResultSet::column_count(self : ResultSet) -> Int32 {
  self.schema.length()
}

///|
/// 列名（j 越界返回空串）。
pub fn ResultSet::column_name(self : ResultSet, j : Int32) -> String {
  if j < 0 || j >= self.schema.length() {
    return ""
  }
  self.schema[j].name
}

///|
/// 列类型（j 越界返回 TText）。
pub fn ResultSet::column_type(self : ResultSet, j : Int32) -> ColumnType {
  if j < 0 || j >= self.schema.length() {
    return TText
  }
  self.schema[j].ctype
}

///|
/// 行批访问：第 i 行的字段值（i 越界返回空批）。
pub fn ResultSet::row(self : ResultSet, i : Int32) -> FixedArray[CsvValue] {
  if i < 0 || i >= self.rows.length() {
    return FixedArray::make(0, VNull)
  }
  self.rows[i]
}

///|
/// 列批访问：第 j 列的值纵向切片（i 越界跳过 → 结果长度 < row_count）。
pub fn ResultSet::column(self : ResultSet, j : Int32) -> FixedArray[CsvValue] {
  let out : FixedArray[CsvValue] = FixedArray::make(self.rows.length(), VNull)
  let mut n = 0
  for i in 0..<self.rows.length() {
    let r = self.rows[i]
    if j >= 0 && j < r.length() {
      out[n] = r[j]
      n = n + 1
    }
  }
  let trimmed : FixedArray[CsvValue] = FixedArray::make(n, VNull)
  for k in 0..<n {
    trimmed[k] = out[k]
  }
  trimmed
}

///|
/// 单元格访问（i/j 任一越界返回 VNull）。
pub fn ResultSet::cell(self : ResultSet, i : Int32, j : Int32) -> CsvValue {
  if i < 0 || i >= self.rows.length() {
    return VNull
  }
  let r = self.rows[i]
  if j < 0 || j >= r.length() {
    return VNull
  }
  r[j]
}

///|
/// 空值面谓词。
pub fn is_null(value : CsvValue) -> Bool {
  match value {
    VNull => true
    _ => false
  }
}

///|
/// 空值面谓词：非空。
pub fn is_present(value : CsvValue) -> Bool {
  !is_null(value)
}

///|
/// RFC4180 记录级解析：文本 → 记录数组（字段为逐字保留的原始文本）。
/// 语义（INV-T1）：引号字段内 "" 为字面引号、可内嵌逗号/引号/CRLF·LF·CR；
/// 记录分隔 = CRLF / LF / CR；尾随换行不产生空记录；未加引号字段逐字保留空白。
pub fn parse_records(text : String) -> Result[Array[Array[String]], ParseError] {
  let chars : Array[Char] = []
  for ch in text {
    chars.push(ch)
  }
  let n = chars.length()
  let rows : Array[Array[String]] = []
  let cur_field = StringBuilder()
  let mut cur_row : Array[String] = []
  let mut dirty = false // 本记录已见任何字段边界或内容
  let mut quoted = false
  let mut i = 0
  let mut row_no = 1
  while i < n {
    let c = chars[i]
    if quoted {
      if c == '"' {
        if i + 1 < n && chars[i + 1] == '"' {
          cur_field.write_char('"')
          i = i + 2
        } else {
          quoted = false
          i = i + 1
        }
      } else {
        cur_field.write_char(c)
        i = i + 1
      }
    } else if c == '"' {
      // 引号仅允许出现在字段起始；出现在未加引号内容之后 = 非法
      if dirty && cur_field.to_string().length() > 0 {
        return Err(
          EInvalidAfterQuote(
            "unexpected quote inside unquoted field at record " +
            row_no.to_string(),
          ),
        )
      }
      quoted = true
      dirty = true
      i = i + 1
    } else if c == ',' {
      cur_row.push(cur_field.to_string())
      cur_field.reset()
      dirty = true
      i = i + 1
    } else if c == '\r' || c == '\n' {
      if dirty {
        cur_row.push(cur_field.to_string())
        rows.push(cur_row)
      }
      cur_field.reset()
      cur_row = []
      dirty = false
      row_no = row_no + 1
      if c == '\r' && i + 1 < n && chars[i + 1] == '\n' {
        i = i + 2
      } else {
        i = i + 1
      }
    } else {
      cur_field.write_char(c)
      dirty = true
      i = i + 1
    }
  }
  if quoted {
    return Err(EUnterminatedQuote(row_no))
  }
  if dirty {
    cur_row.push(cur_field.to_string())
    rows.push(cur_row)
  }
  Ok(rows)
}

///|
/// 字符数组快照（解析辅助）。
fn chars_of(s : String) -> Array[Char] {
  let chars : Array[Char] = []
  for ch in s {
    chars.push(ch)
  }
  chars
}

///|
/// Int64 十进制解析（闭合集推断内部用）：可选 +/- 前缀 + 纯数字；溢出/非法返回 None。
fn parse_int64(s : String) -> Int64? {
  let chars = chars_of(s)
  let n = chars.length()
  if n == 0 {
    return None
  }
  let mut negative = false
  let mut i = 0
  if chars[0] == '+' {
    i = 1
  } else if chars[0] == '-' {
    negative = true
    i = 1
  }
  if i >= n {
    return None
  }
  let mut acc : Int64 = 0L
  while i < n {
    let c = chars[i]
    if c < '0' || c > '9' {
      return None
    }
    let digit = (c.to_int() - 48).to_int64()
    // 溢出守卫：acc > (Int64 max - digit) / 10 即溢出
    if acc > (9223372036854775807L - digit) / 10L {
      return None
    }
    acc = acc * 10L + digit
    i = i + 1
  }
  if negative {
    acc = -acc
  }
  Some(acc)
}

///|
/// Double 十进制解析（闭合集推断内部用）：[sign] digits [. digits] [ (e|E) [sign] digits ]。
/// 非法/无数值返回 None（确定性逐位累加，测试向量自钉）。
fn parse_double(s : String) -> Double? {
  let chars = chars_of(s)
  let n = chars.length()
  if n == 0 {
    return None
  }
  let mut i = 0
  let mut negative = false
  if chars[0] == '+' {
    i = 1
  } else if chars[0] == '-' {
    negative = true
    i = 1
  }
  let mut mantissa : Double = 0.0
  let mut scale : Double = 1.0
  let mut seen_digit = false
  let mut seen_point = false
  while i < n {
    let c = chars[i]
    if c >= '0' && c <= '9' {
      mantissa = mantissa * 10.0 + (c.to_int() - 48).to_double()
      if seen_point {
        scale = scale * 10.0
      }
      seen_digit = true
    } else if c == '.' && !seen_point {
      seen_point = true
    } else {
      break
    }
    i = i + 1
  }
  if !seen_digit {
    return None
  }
  let mut value = mantissa / scale
  if i < n && (chars[i] == 'e' || chars[i] == 'E') {
    i = i + 1
    let mut exp_negative = false
    if i < n && chars[i] == '+' {
      i = i + 1
    } else if i < n && chars[i] == '-' {
      exp_negative = true
      i = i + 1
    }
    let mut exp = 0
    let mut exp_digits = 0
    while i < n {
      let c = chars[i]
      if c < '0' || c > '9' {
        return None
      }
      exp = exp * 10 + (c.to_int() - 48)
      exp_digits = exp_digits + 1
      i = i + 1
    }
    if exp_digits == 0 {
      return None
    }
    let mut k = 0
    while k < exp {
      if exp_negative {
        value = value / 10.0
      } else {
        value = value * 10.0
      }
      k = k + 1
    }
  }
  if i != n {
    return None
  }
  if negative {
    value = -value
  }
  Some(value)
}

///|
/// 单元格类型推断（INV-T2 闭合集）："" → VNull；true/false → VBool；可选符号纯数字
/// → VInt；含 '.' 或 e/E 的十进制数 → VFloat；其余 → VText。
pub fn infer_cell(raw : String) -> CsvValue {
  if raw.length() == 0 {
    return VNull
  }
  if raw == "true" {
    return VBool(true)
  }
  if raw == "false" {
    return VBool(false)
  }
  match parse_int64(raw) {
    Some(v) => return VInt(v)
    None => ()
  }
  match parse_double(raw) {
    Some(v) => return VFloat(v)
    None => ()
  }
  VText(raw)
}

///|
/// 列类型推断：非空值类型全同 → 该类型；空列/混合（歧义）→ TText（string）。
pub fn infer_column_type(values : FixedArray[CsvValue]) -> ColumnType {
  let mut seen : ColumnType? = None
  for v in values {
    let t = match v {
      VNull => continue
      VBool(_) => TBool
      VInt(_) => TInteger
      VFloat(_) => TFloat
      VText(_) => TText
    }
    match seen {
      None => seen = Some(t)
      Some(prev) => if prev != t { return TText }
    }
  }
  match seen {
    Some(t) => t
    None => TText
  }
}

///|
/// 字段 CSV 输出渲染：含逗号/引号/CR/LF 的字段加引号包裹，内嵌引号翻倍（RFC4180
/// 写出形）；其余逐字。
pub fn render_field(raw : String) -> String {
  let mut need_quote = false
  for ch in raw {
    if ch == ',' || ch == '"' || ch == '\r' || ch == '\n' {
      need_quote = true
    }
  }
  if !need_quote {
    return raw
  }
  let sb = StringBuilder()
  sb.write_char('"')
  for ch in raw {
    if ch == '"' {
      sb.write_char('"')
    }
    sb.write_char(ch)
  }
  sb.write_char('"')
  sb.to_string()
}

///|
/// 结果集 → CSV 文本（RFC4180 写出形；header=true 时首行为列名；VNull 输出空字段）。
pub fn result_set_to_csv(self : ResultSet, with_header : Bool) -> String {
  let sb = StringBuilder()
  if with_header && self.schema.length() > 0 {
    for j in 0..<self.schema.length() {
      if j > 0 {
        sb.write_char(',')
      }
      sb.write_string(render_field(self.schema[j].name))
    }
    sb.write_char('\n')
  }
  for i in 0..<self.rows.length() {
    let r = self.rows[i]
    for j in 0..<r.length() {
      if j > 0 {
        sb.write_char(',')
      }
      sb.write_string(render_field(csv_value_to_text(r[j])))
    }
    sb.write_char('\n')
  }
  sb.to_string()
}

///|
/// 单元格 → 文本（写出形；VNull → ""，VBool → true/false，VText 逐字）。
pub fn csv_value_to_text(value : CsvValue) -> String {
  match value {
    VNull => ""
    VBool(b) => if b { "true" } else { "false" }
    VInt(i) => i.to_string()
    VFloat(d) => d.to_string()
    VText(s) => s
  }
}

///|
/// CSV 文本 → 结果集（解析 + 表头处理 + 列数一致性检查 + 闭合集类型推断）。
/// 空文本 → 零列零行结果集（INV-T1 空文件面）。
pub fn parse_csv(
  text : String,
  config : CsvConfig,
) -> Result[ResultSet, ParseError] {
  let records = match parse_records(text) {
    Ok(r) => r
    Err(e) => return Err(e)
  }
  if records.length() == 0 {
    return Ok(ResultSet::empty())
  }
  let expected = records[0].length()
  let mut field_start = 1
  let mut name_row = 0
  let mut data_start = 0
  if config.header {
    name_row = 0
    data_start = 1
    field_start = 1
  }
  // 列数一致性（首记录为基准）
  for idx in data_start..<records.length() {
    let row = records[idx]
    if row.length() != expected {
      return Err(
        EColumnCountMismatch(expected, row.length(), idx + field_start),
      )
    }
  }
  // 列名
  let schema : FixedArray[ColumnSchema] = FixedArray::make(expected, {
    name: "",
    ctype: TText,
  })
  for j in 0..<expected {
    let name = if config.header {
      records[name_row][j]
    } else {
      default_column_name(j)
    }
    schema[j] = { name, ctype: TText, }
  }
  // 数据行 + 类型推断
  let rows : Array[FixedArray[CsvValue]] = []
  for idx in data_start..<records.length() {
    let raw = records[idx]
    let values : FixedArray[CsvValue] = FixedArray::make(expected, VNull)
    for j in 0..<expected {
      values[j] = infer_cell(raw[j])
    }
    rows.push(values)
  }
  let row_batch : FixedArray[FixedArray[CsvValue]] = FixedArray::make(
    rows.length(),
    FixedArray::make(expected, VNull),
  )
  for i in 0..<rows.length() {
    row_batch[i] = rows[i]
  }
  let tmp = {
    schema: FixedArray::make(0, { name: "", ctype: TText, }),
    rows: row_batch,
  }
  for j in 0..<expected {
    schema[j].ctype = infer_column_type(tmp.column(j))
  }
  Ok({ schema, rows: row_batch, })
}

///|
/// 默认列名（无表头时）：`c1`/`c2`/…（1 基）。
pub fn default_column_name(j : Int32) -> String {
  "c" + (j + 1).to_string()
}

///|
/// 空结果集。
pub fn ResultSet::empty() -> ResultSet {
  {
    schema: FixedArray::make(0, { name: "", ctype: TText, }),
    rows: FixedArray::make(0, FixedArray::make(0, VNull)),
  }
}

///|
/// 行批构造：从 schema + 行批组装结果集。
pub fn result_set_of(
  schema : FixedArray[ColumnSchema],
  rows : FixedArray[FixedArray[CsvValue]],
) -> ResultSet {
  { schema, rows, }
}
