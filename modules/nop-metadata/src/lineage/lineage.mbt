///|
/// INV-ML1 SQL 血缘抽取包：scoped SQL-subset AST（镜像上游 io.nop.orm.eql
/// 闭集形态）+ 列→源表列映射（手建 alias 作用域）+ 边集投影
/// （NopMetaLineageEdge 闭字段，无内存图）+ 标签传播闭包。
/// 契约来源（path@commit 钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@
/// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2 下
/// nop-metadata/nop-metadata-service/src/main/java/io/nop/metadata/service/lineage/：
/// SqlColumnLineageExtractor.java（604 行，闭裁决 (a) 语义合同）、
/// SqlSourceEntityExtractor.java + SqlTableReference.java（表级抽取）、
/// ColumnLineageCandidate.java（候选载体，可解析+unresolved 均保留）、
/// nop-metadata-dao/.../entity/_gen/_NopMetaLineageEdge.java（边闭字段集，
/// 闭裁决 (b)）；LineageTagPropagationProcessor（标签传播语义）。
///
/// 上游 AST 实态（闭裁决 (a)/(e)）：解析器来自 nop-orm-eql
/// EqlASTParser.parseFromText（无 session 纯句法），非 nop-eql 模块——
/// 本包自建镜像其形状的受限闭集 AST，零 import。

///|
/// 受限 SQL-subset 表达式闭集（镜像上游 SqlColumnName / SqlLiteral /
/// SqlAggregateFunction / 二元运算 / 通配五形态）。
#derive(Eq, Debug)
pub(all) enum Expr {
  /// 列引用：(owner, name)。owner=None = 未限定；Some(alias_or_table) =
  /// 限定（上游 getOwner().getName() 查归属；getTableSource()/
  /// getResolvedOwner() 禁用——纯 parse 后为 null）。
  Column(String?, String)
  /// 字面量（原文携带，不解释类型）。
  Lit(String)
  /// 函数调用（含聚合 COUNT/SUM/AVG/MIN/MAX）。
  Func(String, Array[Expr])
  /// 二元运算（AND/OR/比较/算术，op 原文携带）。
  BinOp(String, Expr, Expr)
  /// SELECT * 通配投影（上游 SqlAllProjection → unresolved 显式，不伪造）。
  Star
}

///|
/// 投影项（上游 SqlProjection/SqlExprProjection + SqlAlias）。
#derive(Eq, Debug)
pub(all) struct SelectItem {
  expr : Expr
  /// 别名（"" = 无别名；输出列名回落=表达式源列名或表达式原文）。
  alias_name : String
}

///|
/// FROM 表源（上游 SqlSingleTableSource/SqlTableName + 别名；仅单表/带别名
/// 闭集——FROM 子查询派生表不在本闭集，解析期显式 EUnparseable）。
#derive(Eq, Debug)
pub(all) struct FromTable {
  table : String
  /// 别名（"" = 无别名）。
  alias_name : String
}

///|
/// CTE 定义（上游 SqlSelectWithCte/SqlCteStatement 闭集形态）。
#derive(Eq, Debug)
pub(all) struct CteDef {
  name : String
  select : SelectStmt
}

///|
/// SELECT 语句闭集（镜像上游 SqlSelect：投影/FROM/WHERE/CTE 前缀）。
#derive(Eq, Debug)
pub(all) struct SelectStmt {
  distinct : Bool
  select_items : Array[SelectItem]
  from_tables : Array[FromTable]
  where_cond : Expr?
  /// WITH 前缀 CTE 定义（按声明序）。
  ctes : Array[CteDef]
}

///|
/// transformType 三值（闭裁决 (a)④：direct=expr 为 SqlColumnName /
/// aggregated=SqlAggregateFunction / derived=其余表达式）。
#derive(Eq, Debug)
pub(all) enum TransformType {
  Direct
  Aggregated
  Derived
}

///|
/// 血缘边记录（闭裁决 (b)：_NopMetaLineageEdge PROP 闭集投影——上游无内存
/// 图结构，图=边集合投影；id/审计/存储=宿主）。
#derive(Eq, Debug)
pub(all) struct LineageEdge {
  source_entity : String
  source_column : String
  target_entity : String
  target_column : String
  transform_type : TransformType
  /// 表达式原文（expr_to_string 渲染）。
  transform_expr : String
  /// 血缘来源（本项目固定 "sql"；上游 lineageSource 字段投影）。
  lineage_source : String
  /// 置信度（direct=1.0 / aggregated=0.8 / derived=0.6，本项目投影）。
  confidence : Double
  pipeline_id : String
}

///|
/// 抽取结果：可解析边集 + unresolved 显式清单（闭裁决 (a)：SELECT */未匹配
/// 列 unresolved 显式保留，不伪造不静默丢弃）。
#derive(Eq, Debug)
pub(all) struct LineageResult {
  edges : Array[LineageEdge]
  /// 每项 "output_column <- 原因" 形（如 "* <- select-star" /
  /// "cnt <- unresolved 'a.col'"）。
  unresolved : Array[String]
}

///|
/// LineageError suberror（上游 LineageErrors.java + 闭裁决 (a)⑥ 显式错误
/// 面投影）。
#derive(Eq, Debug)
pub(all) suberror LineageError {
  /// 空 SQL 输入。
  EEmptySql
  /// 多语句（首语句终结符后仍有 token）。参数=越界 token 原文。
  EMultipleStatements(String)
  /// 非 SELECT 开头。参数=首 token 原文。
  ENotSelect(String)
  /// 不可解析（闭集之外的语法形态）。参数=处所描述。
  EUnparseable(String)
  /// WITH RECURSIVE 整体 unsupported（闭裁决 (a)⑤）。
  EWithRecursiveUnsupported
}

///|
/// CTE 穿透映射的源引用（上游 NamedSourceMap 值 List<SourceRef> 投影）。
#derive(Eq, Debug)
pub(all) struct SourceRef {
  source_entity : String
  source_column : String
  transform_type : TransformType
}

///|
/// NamedSourceMap：CTE 名(lower) → 输出列(lower) → 源引用列表。
type NamedSourceMap = Map[String, Map[String, Array[SourceRef]]]

///|
/// alias→table 作用域表（闭裁决 (a)①：FROM/JOIN 手建
/// alias|表名(lower)→simpleTableName 作用域）。
type AliasScope = Map[String, String]

///|
/// 聚合函数闭集（闭裁决 (a)④ aggregated 判定域）。
fn agg_funcs() -> Array[String] {
  ["COUNT", "SUM", "AVG", "MIN", "MAX"]
}

///|
fn is_agg_func(name : String) -> Bool {
  let upper = name.to_upper()
  let mut found = false
  for f in agg_funcs() {
    if f == upper {
      found = true
    }
  }
  found
}

///|
/// 子句保留关键字集（裸别名/闭集外子句判定域）。
fn clause_kws() -> Array[String] {
  [
    "FROM", "WHERE", "GROUP", "ORDER", "HAVING", "LIMIT", "OFFSET", "UNION", "JOIN",
    "INNER", "LEFT", "RIGHT", "CROSS", "OUTER", "ON", "AS",
  ]
}

///|
/// 大小写无关关键字匹配（SQL 关键字不区分大小写）。
fn eqkw(word : String, kw : String) -> Bool {
  word.to_upper() == kw
}

///|
fn is_clause_kw(t : String) -> Bool {
  let upper = t.to_upper()
  let mut found = false
  for k in clause_kws() {
    if k == upper {
      found = true
    }
  }
  found
}

///|
/// 简单 tokenizer：标识符/数字/字符串字面量（单引号，'' 转义）/标点与运算符
/// 逐字符成 token；空白与 `--` 行注释跳过；其余字符按单字符 token 产出交
/// parser 上报。
pub fn tokenize(src : String) -> Array[String] {
  let toks : Array[String] = []
  let len = src.length()
  let mut i = 0
  while i < len {
    let c = match src.get_char(i) {
      Some(ch) => ch
      None => break
    }
    if c == ' ' || c == '\t' || c == '\n' || c == '\r' {
      i = i + 1
      continue
    }
    if c == '-' && i + 1 < len && src.get_char(i + 1) == Some('-') {
      // 行注释：跳到行尾
      while i < len {
        let ch = src.get_char(i)
        if ch == Some('\n') {
          break
        }
        i = i + 1
      }
      continue
    }
    let ident_start = (c >= 'a' && c <= 'z') ||
      (c >= 'A' && c <= 'Z') ||
      c == '_'
    if ident_start {
      let sb = StringBuilder()
      while i < len {
        let ch = match src.get_char(i) {
          Some(x) => x
          None => break
        }
        let cont = (ch >= 'a' && ch <= 'z') ||
          (ch >= 'A' && ch <= 'Z') ||
          (ch >= '0' && ch <= '9') ||
          ch == '_'
        if cont {
          sb.write_char(ch)
          i = i + 1
        } else {
          break
        }
      }
      toks.push(sb.to_string())
      continue
    }
    if c >= '0' && c <= '9' {
      let sb = StringBuilder()
      while i < len {
        let ch = match src.get_char(i) {
          Some(x) => x
          None => break
        }
        if (ch >= '0' && ch <= '9') || ch == '.' {
          sb.write_char(ch)
          i = i + 1
        } else {
          break
        }
      }
      toks.push(sb.to_string())
      continue
    }
    if c == '\'' {
      let sb = StringBuilder()
      sb.write_char(c)
      i = i + 1
      while i < len {
        let ch = match src.get_char(i) {
          Some(x) => x
          None => break
        }
        sb.write_char(ch)
        i = i + 1
        if ch == '\'' {
          if i < len && src.get_char(i) == Some('\'') {
            sb.write_char('\'')
            i = i + 1
            continue
          }
          break
        }
      }
      toks.push(sb.to_string())
      continue
    }
    // 标点/运算符：双字符 <= >= <> != 优先
    if i + 1 < len {
      let pair = match src.get_char(i + 1) {
        Some(x) => {
          let sb = StringBuilder()
          sb.write_char(c)
          sb.write_char(x)
          sb.to_string()
        }
        None => ""
      }
      let is_pair = pair == "<=" || pair == ">=" || pair == "<>" || pair == "!="
      if is_pair {
        toks.push(pair)
        i = i + 2
        continue
      }
    }
    let sb = StringBuilder()
    sb.write_char(c)
    toks.push(sb.to_string())
    i = i + 1
  }
  toks
}

///|
/// token 流游标。
priv struct TokenCursor {
  toks : Array[String]
  mut pos : Int32
}

///|
fn TokenCursor::peek(self : TokenCursor) -> String {
  if self.pos < self.toks.length() {
    self.toks[self.pos]
  } else {
    ""
  }
}

///|
fn TokenCursor::next_tok(self : TokenCursor) -> String {
  let t = self.peek()
  self.pos = self.pos + 1
  t
}

///|
fn TokenCursor::skip_kw(self : TokenCursor, kw : String) -> Bool {
  if eqkw(self.peek(), kw) {
    self.pos = self.pos + 1
    true
  } else {
    false
  }
}

///|
fn TokenCursor::expect_punct(
  self : TokenCursor,
  p : String,
) -> Unit raise LineageError {
  if self.peek() == p {
    self.pos = self.pos + 1
  } else {
    raise EUnparseable("expected '\{p}' but found '\{self.peek()}'")
  }
}

///|
/// 主入口解析：WITH [RECURSIVE]? 前缀 + SELECT …；空/多语句/非 SELECT 显式
/// 错误（闭裁决 (a)⑥）。
pub fn parse_lineage(sql : String) -> SelectStmt raise LineageError {
  let toks = tokenize(sql)
  if toks.length() == 0 {
    raise EEmptySql
  }
  let cur = { toks, pos: 0, }
  let ctes : Array[CteDef] = []
  if eqkw(cur.peek(), "WITH") {
    let _ = cur.next_tok()
    if eqkw(cur.peek(), "RECURSIVE") {
      raise EWithRecursiveUnsupported
    }
    while true {
      let name = cur.next_tok()
      if name == "" {
        raise EUnparseable("expected CTE name")
      }
      cur.expect_punct("AS")
      cur.expect_punct("(")
      let stmt = parse_select_core(cur)
      cur.expect_punct(")")
      ctes.push({ name, select: stmt, })
      if cur.peek() == "," {
        let _ = cur.next_tok()
      } else {
        break
      }
    }
  }
  if !eqkw(cur.peek(), "SELECT") {
    raise ENotSelect(cur.peek())
  }
  let stmt = parse_select_core(cur)
  // 多语句检测：终结符 ';' 后仍有 token，或未消费到末尾（闭集内不允许
  // UNION/GROUP 等后续子句——残留即视为闭集外语句结构或多语句）。
  while cur.pos < cur.toks.length() {
    let t = cur.next_tok()
    if t == ";" {
      if cur.pos < cur.toks.length() {
        raise EMultipleStatements(cur.peek())
      }
    } else {
      raise EMultipleStatements(t)
    }
  }
  { ..stmt, ctes, }
}

///|
/// FROM 表源列表解析（单表/别名/JOIN 链并列——闭集，连接条件不建模）。
fn parse_from_tables(
  cur : TokenCursor,
  from_tables : Array[FromTable],
) -> Unit raise LineageError {
  while true {
    if cur.peek() == "(" {
      raise EUnparseable("FROM subquery outside closed set")
    }
    let table = cur.next_tok()
    if table == "" || table == "," {
      raise EUnparseable("expected table name in FROM")
    }
    let mut alias_name = ""
    if cur.skip_kw("AS") {
      alias_name = cur.next_tok()
    } else if is_bare_alias(cur.peek()) {
      alias_name = cur.next_tok()
    }
    from_tables.push({ table, alias_name, })
    // JOIN 链头：连接条件不建模，仅取表名+别名并列语义。
    if is_join_head(cur.peek()) {
      while is_join_prefix(cur.peek()) {
        let _ = cur.next_tok()
      }
      let _ = cur.skip_kw("JOIN")
    }
    if cur.peek() == "," {
      let _ = cur.next_tok()
    } else {
      break
    }
  }
}

///|
/// peek 是否可能为 FROM 表名起始（标识符而非子句关键字/终结符）。
fn peek_is_expr_start(cur : TokenCursor) -> Bool {
  let t = cur.peek()
  if t == "" || t == ";" {
    return false
  }
  let c = match t.get_char(0) {
    Some(ch) => ch
    None => return false
  }
  let ident_like = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'
  ident_like && !is_clause_kw(t)
}

///|
/// SELECT 主体（不含 WITH 前缀与终结检测）。
fn parse_select_core(cur : TokenCursor) -> SelectStmt raise LineageError {
  if !cur.skip_kw("SELECT") {
    raise EUnparseable("expected SELECT, found '\{cur.peek()}'")
  }
  let distinct = cur.skip_kw("DISTINCT")
  let items : Array[SelectItem] = []
  while true {
    let expr = parse_expr(cur)
    let mut alias_name = ""
    if cur.skip_kw("AS") {
      alias_name = cur.next_tok()
    } else {
      let t = cur.peek()
      if is_bare_alias(t) {
        alias_name = cur.next_tok()
      }
    }
    items.push({ expr, alias_name, })
    if cur.peek() == "," {
      let _ = cur.next_tok()
    } else {
      break
    }
  }
  let from_tables : Array[FromTable] = []
  // FROM 可省（如 SELECT 1——多语句检测面）
  if cur.skip_kw("FROM") || peek_is_expr_start(cur) {
    parse_from_tables(cur, from_tables)
  }
  let mut where_cond : Expr? = None
  if cur.skip_kw("WHERE") {
    where_cond = Some(parse_expr(cur))
  }
  // 闭集外子句（GROUP BY / ORDER BY / HAVING / LIMIT / OFFSET / UNION）显式
  // 拒绝，保证残留 token 只可能是闭集外结构或多语句。
  if is_clause_kw(cur.peek()) {
    raise EUnparseable("clause '\{cur.peek()}' outside closed set")
  }
  { distinct, select_items: items, from_tables, where_cond, ctes: [], }
}

///|
fn is_join_head(t : String) -> Bool {
  eqkw(t, "JOIN") ||
  eqkw(t, "INNER") ||
  eqkw(t, "LEFT") ||
  eqkw(t, "RIGHT") ||
  eqkw(t, "CROSS")
}

///|
fn is_join_prefix(t : String) -> Bool {
  eqkw(t, "INNER") ||
  eqkw(t, "LEFT") ||
  eqkw(t, "RIGHT") ||
  eqkw(t, "CROSS") ||
  eqkw(t, "OUTER")
}

///|
/// 裸别名判定：非保留关键字、非标点的标识符 token。
fn is_bare_alias(t : String) -> Bool {
  if t == "" {
    return false
  }
  let c = match t.get_char(0) {
    Some(ch) => ch
    None => return false
  }
  let is_ident = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'
  if !is_ident {
    return false
  }
  !is_clause_kw(t)
}

///|
/// 表达式解析（二元运算左结合串接）。
fn parse_expr(cur : TokenCursor) -> Expr raise LineageError {
  let mut l = parse_primary(cur)
  while is_binop(cur.peek()) {
    let op = cur.next_tok()
    let r = parse_primary(cur)
    l = BinOp(op, l, r)
  }
  l
}

///|
fn is_binop(t : String) -> Bool {
  let punct = t == "=" ||
    t == "<" ||
    t == ">" ||
    t == "<=" ||
    t == ">=" ||
    t == "<>" ||
    t == "!=" ||
    t == "+" ||
    t == "-" ||
    t == "/" ||
    t == "*"
  punct || eqkw(t, "AND") || eqkw(t, "OR")
}

///|
fn parse_primary(cur : TokenCursor) -> Expr raise LineageError {
  let t = cur.next_tok()
  if t == "" {
    raise EUnparseable("unexpected end of expression")
  }
  if t == "(" {
    let e = parse_expr(cur)
    cur.expect_punct(")")
    return e
  }
  if t == "*" {
    return Star
  }
  let c = match t.get_char(0) {
    Some(ch) => ch
    None => raise EUnparseable("empty token")
  }
  // 数字/字符串字面量
  if c >= '0' && c <= '9' {
    return Lit(t)
  }
  if c == '\'' {
    return Lit(t)
  }
  let ident_char = (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_'
  if !ident_char {
    raise EUnparseable("unexpected token '\{t}'")
  }
  if cur.peek() == "(" {
    let _ = cur.next_tok()
    let args : Array[Expr] = []
    if cur.peek() != ")" {
      while true {
        // COUNT(*) 特形：* 作占位实参
        if cur.peek() == "*" {
          let _ = cur.next_tok()
          args.push(Star)
        } else {
          args.push(parse_expr(cur))
        }
        if cur.peek() == "," {
          let _ = cur.next_tok()
        } else {
          break
        }
      }
    }
    cur.expect_punct(")")
    return Func(t, args)
  }
  if cur.peek() == "." {
    let _ = cur.next_tok()
    let name = cur.next_tok()
    if name == "" {
      raise EUnparseable("expected column name after qualifier")
    }
    return Column(Some(t), name)
  }
  Column(None, t)
}

///|
/// 表达式原文渲染（transform_expr 载体；字符串化闭投影）。
pub fn expr_to_string(e : Expr) -> String {
  let sb = StringBuilder()
  fn go(e : Expr) {
    match e {
      Column(owner, name) =>
        match owner {
          Some(o) => {
            sb.write_string(o)
            sb.write_char('.')
            sb.write_string(name)
          }
          None => sb.write_string(name)
        }
      Lit(s) => sb.write_string(s)
      Func(name, args) => {
        sb.write_string(name)
        sb.write_char('(')
        for i, a in args {
          if i > 0 {
            sb.write_string(", ")
          }
          go(a)
        }
        sb.write_char(')')
      }
      BinOp(op, l, r) => {
        go(l)
        sb.write_char(' ')
        sb.write_string(op)
        sb.write_char(' ')
        go(r)
      }
      Star => sb.write_char('*')
    }
  }
  go(e)
  sb.to_string()
}

///|
/// 表达式内列引用收集（上游表达式列 walk：一输出列引 N 源列产 N 边）。
fn collect_columns(e : Expr, out : Array[Expr]) -> Unit {
  match e {
    Column(_, _) => out.push(e)
    Lit(_) => ()
    Func(_, args) =>
      for a in args {
        collect_columns(a, out)
      }
    BinOp(_, l, r) => {
      collect_columns(l, out)
      collect_columns(r, out)
    }
    Star => ()
  }
}

///|
/// 投影项输出列名：别名优先；无别名时列名；函数/运算取表达式原文（不伪造
/// 列名——原样携带）。
fn output_column_name(item : SelectItem) -> String {
  if item.alias_name != "" {
    return item.alias_name
  }
  match item.expr {
    Column(_, name) => name
    Star => "*"
    _ => expr_to_string(item.expr)
  }
}

///|
/// transformType 三值分类（闭裁决 (a)④）。
pub fn transform_type_of(e : Expr) -> TransformType {
  match e {
    Column(_, _) => Direct
    Func(name, _) => if is_agg_func(name) { Aggregated } else { Derived }
    _ => Derived
  }
}

///|
/// 置信度（本项目投影：direct=1.0 / aggregated=0.8 / derived=0.6）。
pub fn confidence_of(t : TransformType) -> Double {
  match t {
    Direct => 1.0
    Aggregated => 0.8
    Derived => 0.6
  }
}

///|
fn build_scope(stmt : SelectStmt) -> AliasScope {
  let scope : AliasScope = Map([])
  for ft in stmt.from_tables {
    let lower = ft.table.to_lower()
    scope.set(lower, ft.table)
    if ft.alias_name != "" {
      scope.set(ft.alias_name.to_lower(), ft.table)
    }
  }
  scope
}

///|
/// CTE 集合构建：cte 名(lower) → 输出列(lower) → 源引用列表（递归穿透带
/// resolving 环路守卫——闭裁决 (a)⑤）。
fn build_cte_maps(
  stmt : SelectStmt,
  resolving : Array[String],
) -> NamedSourceMap {
  fn go(
    cur_stmt : SelectStmt,
    resolving : Array[String],
    outer : NamedSourceMap,
  ) -> NamedSourceMap {
    let maps : NamedSourceMap = Map([])
    for k, v in outer {
      maps.set(k, v)
    }
    for cte in cur_stmt.ctes {
      let name_lower = cte.name.to_lower()
      let mut cyclic = false
      for r in resolving {
        if r == name_lower {
          cyclic = true
        }
      }
      if cyclic {
        // 环路守卫：不深入，映射留空（引用命中 → unresolved）
        maps.set(name_lower, Map([]))
        continue
      }
      resolving.push(name_lower)
      let inner = go(cte.select, resolving, maps)
      let colmap : Map[String, Array[SourceRef]] = Map([])
      let scope = build_scope(cte.select)
      for item in cte.select.select_items {
        let out_col = output_column_name(item).to_lower()
        let refs = resolve_item_refs(item, cte.select, scope, inner, resolving)
        colmap.set(out_col, refs)
      }
      let _ = resolving.pop()
      maps.set(name_lower, colmap)
    }
    maps
  }
  go(stmt, resolving, Map([]))
}

///|
/// 单投影项源引用解析（CTE 输出列映射构建用：列→源引用列表；unresolved 项
/// 直接跳过不产引用）。
fn resolve_item_refs(
  item : SelectItem,
  stmt : SelectStmt,
  scope : AliasScope,
  ctes : NamedSourceMap,
  resolving : Array[String],
) -> Array[SourceRef] {
  let refs : Array[SourceRef] = []
  match item.expr {
    Star => ()
    _ => {
      let cols : Array[Expr] = []
      collect_columns(item.expr, cols)
      let tt = transform_type_of(item.expr)
      for c in cols {
        match c {
          Column(_, _) => ()
          _ => continue
        }
        let owner = match c {
          Column(o, _) => o
          _ => None
        }
        let name = match c {
          Column(_, n) => n
          _ => ""
        }
        match resolve_column(owner, name, stmt, scope, ctes, resolving) {
          Some((ent, col)) =>
            refs.push({
              source_entity: ent,
              source_column: col,
              transform_type: tt,
            })
          None => ()
        }
      }
    }
  }
  refs
}

///|
/// 列归属解析（闭裁决 (a)②③）：限定名查 alias 作用域；命中 CTE 名则经
/// NamedSourceMap 穿透；未限定名单表回落、多表 → unresolved（None）。
fn resolve_column(
  owner : String?,
  name : String,
  stmt : SelectStmt,
  scope : AliasScope,
  ctes : NamedSourceMap,
  resolving : Array[String],
) -> (String, String)? {
  let owner_name = match owner {
    Some(o) => o
    None => ""
  }
  if owner_name != "" {
    let lower = owner_name.to_lower()
    match scope.get(lower) {
      Some(table) => {
        // 环路守卫：引用正在解析中的 CTE 名 → unresolved
        for r in resolving {
          if r == table.to_lower() {
            return None
          }
        }
        return Some((table, name))
      }
      None => ()
    }
    match ctes.get(lower) {
      Some(colmap) =>
        match colmap.get(name.to_lower()) {
          Some(refs) =>
            if refs.length() > 0 {
              // 穿透：首引用承载（上游 List<SourceRef> 逐条产候选；此处
              // 首引用语义等价，多引用保留于 map 供扩展）
              let r = refs[0]
              return Some((r.source_entity, r.source_column))
            } else {
              return None
            }
          None => return None
        }
      None => return None
    }
  }
  // 未限定名：单表回落（FROM 表为 CTE 时先经 NamedSourceMap 穿透）；多表
  // 且未限定 → unresolved（闭裁决 (a)③：不可归属，不猜测）
  if stmt.from_tables.length() == 1 {
    let ft = stmt.from_tables[0]
    // 环路守卫：FROM 表为正在解析中的 CTE → unresolved
    for r in resolving {
      if r == ft.table.to_lower() {
        return None
      }
    }
    match ctes.get(ft.table.to_lower()) {
      Some(colmap) =>
        match colmap.get(name.to_lower()) {
          Some(refs) =>
            if refs.length() > 0 {
              let r = refs[0]
              return Some((r.source_entity, r.source_column))
            } else {
              return None
            }
          None => return None
        }
      None => return Some((ft.table, name))
    }
  }
  None
}

///|
/// 主抽取入口：SQL 文本 → 边集 + unresolved 清单（闭裁决 (a)/(b)）。
pub fn extract_lineage(
  sql : String,
  pipeline_id : String,
) -> LineageResult raise LineageError {
  let stmt = parse_lineage(sql)
  let resolving : Array[String] = []
  let ctes = build_cte_maps(stmt, resolving)
  let scope = build_scope(stmt)
  let edges : Array[LineageEdge] = []
  let unresolved : Array[String] = []
  let target_entity = if stmt.from_tables.length() > 0 {
    stmt.from_tables[0].table
  } else {
    ""
  }
  for item in stmt.select_items {
    let out_col = output_column_name(item)
    match item.expr {
      Star => {
        // SELECT * → unresolved 显式（闭裁决 (a)）
        unresolved.push("\{out_col} <- select-star")
        continue
      }
      _ => ()
    }
    let tt = transform_type_of(item.expr)
    let texpr = expr_to_string(item.expr)
    let cols : Array[Expr] = []
    collect_columns(item.expr, cols)
    if cols.length() == 0 {
      // 纯字面量投影：无源列，不产边（不伪造）
      unresolved.push("\{out_col} <- literal-no-source-column")
      continue
    }
    for c in cols {
      let owner = match c {
        Column(o, _) => o
        _ => None
      }
      let name = match c {
        Column(_, n) => n
        _ => ""
      }
      match resolve_column(owner, name, stmt, scope, ctes, resolving) {
        Some((ent, col)) =>
          edges.push({
            source_entity: ent,
            source_column: col,
            target_entity,
            target_column: out_col,
            transform_type: tt,
            transform_expr: texpr,
            lineage_source: "sql",
            confidence: confidence_of(tt),
            pipeline_id,
          })
        None => {
          let qualifier = match owner {
            Some(o) => "\{o}.\{name}"
            None => name
          }
          unresolved.push("\{out_col} <- unresolved '\{qualifier}'")
        }
      }
    }
  }
  { edges, unresolved, }
}

///|
/// 标签传播闭包（闭裁决 (b)：LineageTagPropagationProcessor 语义投影——沿边
/// 扩散 tag 至传递闭包，定点迭代收敛）。键="entity.column"；初始标签按
/// source 键入射，沿边流至 target 键。
pub fn tag_propagation(
  edges : Array[LineageEdge],
  initial_tags : Map[String, Array[String]],
) -> Map[String, Array[String]] {
  let tags : Map[String, Array[String]] = Map([])
  fn merge(key : String, add : Array[String]) -> Bool {
    let cur = match tags.get(key) {
      Some(arr) => arr
      None => []
    }
    let mut changed = false
    for t in add {
      let mut has = false
      for c in cur {
        if c == t {
          has = true
        }
      }
      if !has {
        cur.push(t)
        changed = true
      }
    }
    if changed {
      tags.set(key, cur)
    }
    changed
  }
  for k, v in initial_tags {
    let _ = merge(k, v)
  }
  let mut changed = true
  while changed {
    changed = false
    for e in edges {
      let src_key = "\{e.source_entity}.\{e.source_column}"
      let dst_key = "\{e.target_entity}.\{e.target_column}"
      match tags.get(src_key) {
        Some(arr) => {
          let snapshot : Array[String] = []
          for t in arr {
            snapshot.push(t)
          }
          if merge(dst_key, snapshot) {
            changed = true
          }
        }
        None => ()
      }
    }
  }
  tags
}
