/// Stream SQL frontend contract projection (WI4 Closed Adjudication DELTA ①):
/// upstream io.nop.stream.sql @ pin
/// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2 (READ-ONLY).
///
/// - parse/EqlExprSupport.java: one parse entry over the shared EQL surface —
///   blank input returns None (the underlying parser's contract; callers
///   requiring an expression fail fast on None).
/// - compile/StreamSqlCompiler.java: the v1 subset fail-fast matrix — every
///   unsupported construct fails fast (no AST walk branch silently drops a
///   construct); TUMBLE → keyBy(groupKeys) + window(duration) + aggregate
///   (composite entry, fnId = sql-row-agg); no TUMBLE + GROUP BY →
///   continuous reduce with last-value-wins final-value semantics (D1);
///   global aggregation (no GROUP BY) → fail-fast; managed type closed set.
/// - eval/StreamSqlAggregations.java: the builtin aggregate catalog
///   (sum/count/avg/min/max + declaration-face maxBy/distinct); unknown ids
///   resolve to None so the caller's fail-fast surfaces — never a silent
///   fallback; non-count aggregates without an argument fail fast.
///
/// The declared face compiles statements onto the delivered
/// operator/window declaration faces; the full SQL engine (EQL AST printer,
/// xpl bodies, record-level evaluation) = host boundary.

///|
pub(all) suberror SqlError {
  /// parse failure of the expression/statement subset
  EParseError(String)
  /// fail-fast matrix: unsupported construct (CTE/UNION/JOIN/ORDER BY/LIMIT/
  /// SELECT DISTINCT/SELECT *) — upstream nop.err.stream.invalid-arg face
  EUnsupportedConstruct(String)
  /// global aggregation without GROUP BY / without TUMBLE window
  EGlobalAggregation(String)
  /// aggregate fnId not in the builtin catalog (bean lookup = host)
  EUnknownAggregate(String)
  /// non-count aggregate without an argument
  EAggMissingArg(String)
  /// schema type outside the managed closed set
  EUnknownSchemaType(String)
}

///|
/// Binary operator face of the expression subset.
#derive(Eq, Debug)
pub(all) enum BinOp {
  OpAdd
  OpSub
  OpMul
  OpDiv
  OpEq
  OpNe
  OpLt
  OpLe
  OpGt
  OpGe
  OpAnd
  OpOr
}

///|
/// SqlExpr — expression AST projection of the EQL subset the stream SQL
/// v1 grammar needs (column refs, literals, arithmetic/comparison/logic,
/// IS NULL / NOT, aggregate calls).
#derive(Eq, Debug)
pub(all) enum SqlExpr {
  ECol(String)
  EInt(Int64)
  EStr(String)
  EBool(Bool)
  EBin(BinOp, SqlExpr, SqlExpr)
  ENot(SqlExpr)
  EIsNull(SqlExpr)
  /// aggregate call: fnId, argument (None = star / no-arg), distinct flag
  EAgg(String, SqlExpr?, Bool, Bool)
}

///|
fn char_str(ch : Char) -> String {
  let sb = StringBuilder()
  sb.write_char(ch)
  sb.to_string()
}

///|
fn lower(s : String) -> String {
  s.to_lower()
}

///|
fn is_clause_kw(s : String) -> Bool {
  let k = lower(s)
  match k {
    "where"
    | "group"
    | "having"
    | "tumble"
    | "union"
    | "intersect"
    | "except"
    | "order"
    | "limit"
    | "join"
    | "inner"
    | "left"
    | "right"
    | "outer"
    | "on"
    | "as"
    | "select"
    | "from" => true
    _ => false
  }
}

///|
fn upper_kw(s : String) -> String {
  s.to_upper()
}

///|
fn eq_ignore_case(a : String, b : String) -> Bool {
  a.to_lower() == b.to_lower()
}

///|
/// StreamSqlAggregation — catalog entry (upstream eval/StreamSqlAggregations).
pub(all) struct StreamSqlAggregation {
  fn_id : String
  /// count(*) allows no argument (upstream allowsNoArg)
  allows_no_arg : Bool
}

///|
/// resolve(fnId): None for unknown ids — the bean-container-first resolution
/// order treats None as "not ours" (caller fail-fast, never silent fallback).
pub fn resolve(fn_id : String) -> StreamSqlAggregation? {
  match fn_id {
    "sum" => Some({ fn_id, allows_no_arg: false, })
    "count" => Some({ fn_id, allows_no_arg: true, })
    "avg" => Some({ fn_id, allows_no_arg: false, })
    "min" => Some({ fn_id, allows_no_arg: false, })
    "max" => Some({ fn_id, allows_no_arg: false, })
    // WI9 declaration-face ids (no SQL grammar form)
    "maxBy" => Some({ fn_id, allows_no_arg: false, })
    "distinct" => Some({ fn_id, allows_no_arg: false, })
    _ => None
  }
}

///|
/// builtinIds — deterministic (sorted) catalog id set for diagnostics and
/// declaration-surface validation.
pub fn builtin_ids() -> Array[String] {
  ["avg", "count", "distinct", "max", "maxBy", "min", "sum"]
}

///|
/// Managed type name closed set (upstream StreamSqlCompiler MANAGED_TYPES,
/// D7 §1.3) — anything else fails fast.
pub fn is_managed_type(t : String) -> Bool {
  match t {
    "string"
    | "int"
    | "bigint"
    | "smallint"
    | "tinyint"
    | "float"
    | "double"
    | "boolean"
    | "bytes" => true
    _ => false
  }
}

///|
/// validate_schema — schema type closed-set guard (fail-fast on unknown).
pub fn validate_schema(schema : Map[String, String]) -> Unit raise SqlError {
  for pair in schema {
    if !is_managed_type(pair.1) {
      raise EUnknownSchemaType(
        "schema column '\{pair.0}' has non-managed type '\{pair.1}'",
      )
    }
  }
}

///|
/// StreamSqlSelect — parsed statement face of the v1 subset.
pub(all) struct StreamSqlSelect {
  /// SELECT output items (expr + optional out_alias)
  items : Array[(SqlExpr, String?)]
  /// FROM table name = source bean name
  from : String
  where_ : SqlExpr?
  group_by : Array[String]
  having : SqlExpr?
  /// TUMBLE(duration ms) window declaration (None = no window)
  tumble_ms : Int64?
}

///|
/// CompiledStreamSql — the statement → delivered operator/window declaration
/// faces (aggregation dispatch r2 B3 face).
pub(all) enum CompiledStreamSql {
  /// TUMBLE path: keyBy(keys) + window(duration) + aggregate over the
  /// synthesized composite aggregator entry (fnId = sql-row-agg)
  WindowAgg(StreamSqlSelect, Int64, String)
  /// continuous path: map(accumulator) + keyBy + reduce(merge) + map(row) —
  /// LAST-VALUE-WINS final-value semantics (D1)
  ContinuousReduce(StreamSqlSelect)
}

///|
fn expr_is_agg(e : SqlExpr) -> Bool {
  match e {
    EAgg(_, _, _, _) => true
    EBin(_, l, r) => expr_is_agg(l) || expr_is_agg(r)
    ENot(inner) => expr_is_agg(inner)
    EIsNull(inner) => expr_is_agg(inner)
    _ => false
  }
}

///|
fn collect_agg_ids(e : SqlExpr, out : Array[String]) -> Unit {
  match e {
    EAgg(fn_id, _, _, _) => out.push(fn_id)
    EBin(_, l, r) => {
      collect_agg_ids(l, out)
      collect_agg_ids(r, out)
    }
    ENot(inner) | EIsNull(inner) => collect_agg_ids(inner, out)
    _ => ()
  }
}

///|
/// Compile the statement onto the delivered faces (upstream StreamSqlCompiler
/// dispatch + fail-fast matrix). `sink_bean` must be non-blank (the product
/// appends this sink).
pub fn compile_select(
  stmt : StreamSqlSelect,
  schema : Map[String, String],
  sink_bean : String,
) -> CompiledStreamSql raise SqlError {
  if sink_bean.is_empty() {
    raise EUnsupportedConstruct("sinkBean must not be blank")
  }
  validate_schema(schema)
  // fail-fast: GROUP BY without any aggregate
  let has_agg = {
    let mut found = false
    for pair in stmt.items {
      if expr_is_agg(pair.0) {
        found = true
      }
    }
    found
  }
  if !stmt.group_by.is_empty() && !has_agg {
    raise EUnsupportedConstruct("GROUP BY without aggregate is not supported")
  }
  // HAVING without GROUP BY (and not on a TUMBLE window aggregate) fails fast
  if stmt.having is Some(_) && stmt.group_by.is_empty() {
    raise EUnsupportedConstruct("HAVING without GROUP BY is not supported")
  }
  // validate aggregate calls: catalog lookup + argument guard
  let agg_ids : Array[String] = []
  for pair in stmt.items {
    collect_agg_ids(pair.0, agg_ids)
  }
  for fn_id in agg_ids {
    match resolve(fn_id) {
      Some(desc) =>
        // argument presence is enforced at parse time; count(*) is the only
        // no-arg call (EAgg arg None + star)
        ignore(desc)
      None =>
        raise EUnknownAggregate(
          "unknown aggregate fnId '\{fn_id}': builtin ids are avg,count,distinct,max,maxBy,min,sum",
        )
    }
  }
  match stmt.tumble_ms {
    Some(dur) => WindowAgg(stmt, dur, "sql-row-agg")
    None => {
      if has_agg && stmt.group_by.is_empty() {
        raise EGlobalAggregation(
          "global aggregation (no GROUP BY) is not supported",
        )
      }
      ContinuousReduce(stmt)
    }
  }
}

///|
/// Token — lexical face of the subset grammar.
pub(all) enum Token {
  TIdent(String)
  TNumber(Int64)
  TString(String)
  /// punctuation: one of ( ) , * .
  TPunct(String)
  /// operator: + - * / = <> != < <= > >=
  TOp(String)
}

///|
fn is_ident_start(ch : Char) -> Bool {
  (ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') || ch == '_'
}

///|
fn is_ident_char(ch : Char) -> Bool {
  is_ident_start(ch) || (ch >= '0' && ch <= '9')
}

///|
/// tokenize the subset grammar (identifiers/keywords fold case-sensitively —
/// SQL keywords are matched case-insensitively at the parser level).
pub fn tokenize(text : String) -> Array[Token] raise SqlError {
  let out : Array[Token] = []
  let chars : Array[Char] = []
  for ch in text {
    chars.push(ch)
  }
  let n = chars.length()
  let mut i = 0
  while i < n {
    let ch = chars[i]
    if ch == ' ' || ch == '\t' || ch == '\n' || ch == '\r' {
      i = i + 1
    } else if is_ident_start(ch) {
      let sb = StringBuilder()
      sb.write_char(ch)
      i = i + 1
      while i < n && is_ident_char(chars[i]) {
        sb.write_char(chars[i])
        i = i + 1
      }
      out.push(TIdent(sb.to_string()))
    } else if ch >= '0' && ch <= '9' {
      let mut v : Int64 = 0
      while i < n && chars[i] >= '0' && chars[i] <= '9' {
        v = v * 10L + (chars[i].to_int() - 48).to_int64()
        i = i + 1
      }
      out.push(TNumber(v))
    } else if ch == '\'' {
      let sb = StringBuilder()
      i = i + 1
      let mut closed = false
      while i < n {
        if chars[i] == '\'' {
          closed = true
          i = i + 1
          break
        }
        sb.write_char(chars[i])
        i = i + 1
      }
      if !closed {
        raise EParseError("unterminated string literal")
      }
      out.push(TString(sb.to_string()))
    } else {
      match ch {
        '(' | ')' | ',' | '.' => {
          out.push(TPunct(char_str(ch)))
          i = i + 1
        }
        '+' | '-' | '*' => {
          out.push(TOp(char_str(ch)))
          i = i + 1
        }
        '<' =>
          if i + 1 < n && (chars[i + 1] == '=' || chars[i + 1] == '>') {
            out.push(TOp(char_str(ch) + char_str(chars[i + 1])))
            i = i + 2
          } else {
            out.push(TOp("<"))
            i = i + 1
          }
        '>' =>
          if i + 1 < n && chars[i + 1] == '=' {
            out.push(TOp(">="))
            i = i + 2
          } else {
            out.push(TOp(">"))
            i = i + 1
          }
        '=' => {
          out.push(TOp("="))
          i = i + 1
        }
        '!' =>
          if i + 1 < n && chars[i + 1] == '=' {
            out.push(TOp("!="))
            i = i + 2
          } else {
            raise EParseError("unexpected character '!'")
          }
        _ => raise EParseError("unexpected character '\{ch}'")
      }
    }
  }
  out
}

///|
/// Recursive-descent parser over the token stream.
priv struct Parser {
  toks : Array[Token]
  mut pos : Int32
}

///|
fn Parser::peek(self : Parser) -> Token? {
  if self.pos < self.toks.length() {
    Some(self.toks[self.pos])
  } else {
    None
  }
}

///|
fn Parser::next(self : Parser) -> Token raise SqlError {
  match self.peek() {
    Some(t) => {
      self.pos = self.pos + 1
      t
    }
    None => raise EParseError("unexpected end of input")
  }
}

///|
fn Parser::expect_kw(self : Parser, kw : String) -> Unit raise SqlError {
  match self.next() {
    TIdent(s) =>
      if !eq_ignore_case(s, kw) {
        raise EParseError("expected \{kw}, got \{s}")
      }
    _ => raise EParseError("expected \{kw}, got unexpected token")
  }
}

///|
fn Parser::accept_kw(self : Parser, kw : String) -> Bool {
  match self.peek() {
    Some(TIdent(s)) =>
      if eq_ignore_case(s, kw) {
        self.pos = self.pos + 1
        true
      } else {
        false
      }
    _ => false
  }
}

///|
fn Parser::accept_star(self : Parser) -> Bool {
  match self.peek() {
    Some(TOp("*")) => {
      self.pos = self.pos + 1
      true
    }
    _ => false
  }
}

///|
fn Parser::accept_punct(self : Parser, p : String) -> Bool {
  match self.peek() {
    Some(TPunct(s)) =>
      if s == p {
        self.pos = self.pos + 1
        true
      } else {
        false
      }
    _ => false
  }
}

///|
fn Parser::parse_primary(self : Parser) -> SqlExpr raise SqlError {
  match self.next() {
    TNumber(v) => EInt(v)
    TString(s) => EStr(s)
    TIdent(kw) => {
      if eq_ignore_case(kw, "true") {
        return EBool(true)
      }
      if eq_ignore_case(kw, "false") {
        return EBool(false)
      }
      if eq_ignore_case(kw, "not") {
        return ENot(self.parse_cmp())
      }
      if eq_ignore_case(kw, "null") {
        raise EParseError("NULL literal is not part of the subset face")
      }
      // aggregate call / column ref
      match self.peek() {
        Some(TPunct("(")) => {
          self.pos = self.pos + 1
          // star argument: count(*)
          if self.accept_star() {
            if !self.accept_punct(")") {
              raise EParseError("expected ) after *")
            }
            return EAgg(lower(kw), None, false, false)
          }
          if self.accept_punct(")") {
            // empty argument list: only count allows the no-arg form
            let fn_id = lower(kw)
            match resolve(fn_id) {
              Some(desc) =>
                if desc.allows_no_arg {
                  return EAgg(fn_id, None, false, false)
                } else {
                  raise EAggMissingArg(
                    "aggregate '\{fn_id}' requires an argument",
                  )
                }
              None => raise EParseError("unknown function \{kw}")
            }
          }
          // DISTINCT aggregate face (WI17)
          let mut distinct = false
          if eq_ignore_case(kw, "count") && self.accept_kw("distinct") {
            distinct = true
          }
          let arg = self.parse_or()
          if !self.accept_punct(")") {
            raise EParseError("expected ) after aggregate argument")
          }
          EAgg(lower(kw), Some(arg), distinct, false)
        }
        _ => {
          let fn_id = lower(kw)
          if !(resolve(fn_id) is None) {
            // aggregate without argument: only count allows it
            if fn_id == "count" {
              EAgg(fn_id, None, false, false)
            } else {
              raise EAggMissingArg("aggregate '\{fn_id}' requires an argument")
            }
          } else {
            ECol(kw)
          }
        }
      }
    }
    TPunct("(") => {
      let e = self.parse_or()
      if !self.accept_punct(")") {
        raise EParseError("expected )")
      }
      e
    }
    TOp(_) | TPunct(_) => raise EParseError("unexpected token in expression")
  }
}

///|
fn Parser::parse_mul(self : Parser) -> SqlExpr raise SqlError {
  let mut left = self.parse_primary()
  let mut go = true
  while go {
    match self.peek() {
      Some(TOp(op)) =>
        if op == "*" || op == "/" {
          self.pos = self.pos + 1
          let right = self.parse_primary()
          let bop = if op == "*" { OpMul } else { OpDiv }
          left = EBin(bop, left, right)
        } else {
          go = false
        }
      _ => go = false
    }
  }
  left
}

///|
fn Parser::parse_add(self : Parser) -> SqlExpr raise SqlError {
  let mut left = self.parse_mul()
  let mut go = true
  while go {
    match self.peek() {
      Some(TOp(op)) =>
        if op == "+" || op == "-" {
          self.pos = self.pos + 1
          let right = self.parse_mul()
          let bop = if op == "+" { OpAdd } else { OpSub }
          left = EBin(bop, left, right)
        } else {
          go = false
        }
      _ => go = false
    }
  }
  left
}

///|
fn Parser::parse_cmp(self : Parser) -> SqlExpr raise SqlError {
  let left = self.parse_add()
  // IS NULL face
  if self.accept_kw("is") {
    let _ = self.accept_kw("not")
    self.expect_kw("null")
    return EIsNull(left)
  }
  match self.peek() {
    Some(TOp(op)) => {
      self.pos = self.pos + 1
      let right = self.parse_add()
      let bop = match op {
        "=" => OpEq
        "<>" | "!=" => OpNe
        "<" => OpLt
        "<=" => OpLe
        ">" => OpGt
        ">=" => OpGe
        _ => raise EParseError("unexpected operator \{op}")
      }
      EBin(bop, left, right)
    }
    _ => left
  }
}

///|
fn Parser::parse_and(self : Parser) -> SqlExpr raise SqlError {
  let mut left = self.parse_cmp()
  let mut go = true
  while go {
    if self.accept_kw("and") {
      left = EBin(OpAnd, left, self.parse_cmp())
    } else {
      go = false
    }
  }
  left
}

///|
fn Parser::parse_or(self : Parser) -> SqlExpr raise SqlError {
  let mut left = self.parse_and()
  let mut go = true
  while go {
    if self.accept_kw("or") {
      left = EBin(OpOr, left, self.parse_and())
    } else {
      go = false
    }
  }
  left
}

///|
/// parseExpr — EqlExprSupport.parseExpr projection: blank input returns
/// None (the underlying parser's contract); a full expression must be
/// consumed or the parse fails.
pub fn parse_expr(text : String) -> SqlExpr? raise SqlError {
  if text.trim() == "" {
    return None
  }
  let p = { toks: tokenize(text), pos: 0, }
  let e = p.parse_or()
  if p.peek() is Some(_) {
    raise EParseError("trailing tokens after expression")
  }
  Some(e)
}

///|
/// parseSelect — statement face of the v1 subset:
/// SELECT items FROM table [WHERE e] [GROUP BY cols] [HAVING e] [TUMBLE(ms)].
/// CTE/UNION/JOIN/ORDER BY/LIMIT/SELECT DISTINCT are outside the declared
/// face and fail fast.
pub fn parse_select(text : String) -> StreamSqlSelect raise SqlError {
  let p = { toks: tokenize(text), pos: 0, }
  // CTE (WITH ... AS) is outside the declared face
  match p.peek() {
    Some(TIdent(kw)) =>
      if eq_ignore_case(kw, "with") {
        raise EUnsupportedConstruct(
          "stream SQL v1 subset does not support WITH",
        )
      }
    _ => ()
  }
  p.expect_kw("select")
  // SELECT DISTINCT fails fast (bag semantics only; DISTINCT aggregates are
  // supported since WI17 via the aggregate-call face)
  if p.accept_kw("distinct") {
    raise EUnsupportedConstruct("SELECT DISTINCT is not supported")
  }
  let items : Array[(SqlExpr, String?)] = []
  let mut first = true
  let mut go = true
  while go {
    if !first {
      if !p.accept_punct(",") {
        raise EParseError("expected , between select items")
      }
    }
    first = false
    // SELECT * fails fast (compiled row carrier is keyed by output names)
    match p.peek() {
      Some(TOp("*")) => raise EUnsupportedConstruct("SELECT * is not supported")
      _ => ()
    }
    let e = p.parse_or()
    let mut out_alias : String? = None
    if p.accept_kw("as") {
      match p.next() {
        TIdent(s) => out_alias = Some(s)
        _ => raise EParseError("expected out_alias, got unexpected token")
      }
    }
    items.push((e, out_alias))
    go = p.peek() is Some(TPunct(","))
  }
  p.expect_kw("from")
  let from = match p.next() {
    TIdent(s) => s
    _ => raise EParseError("expected table name, got unexpected token")
  }
  // optional table alias (single identifier); JOIN is rejected by the
  // trailing-keyword fail-fast below
  match p.peek() {
    Some(TIdent(s)) => if !is_clause_kw(s) { p.pos = p.pos + 1 }
    _ => ()
  }
  let mut where_ : SqlExpr? = None
  if p.accept_kw("where") {
    where_ = Some(p.parse_or())
  }
  let group_by : Array[String] = []
  if p.accept_kw("group") {
    p.expect_kw("by")
    let mut g = true
    while g {
      match p.next() {
        TIdent(s) => group_by.push(s)
        _ => raise EParseError("expected group key, got unexpected token")
      }
      g = p.accept_punct(",")
    }
  }
  let mut having : SqlExpr? = None
  if p.accept_kw("having") {
    having = Some(p.parse_or())
  }
  let mut tumble_ms : Int64? = None
  if p.accept_kw("tumble") {
    if !p.accept_punct("(") {
      raise EParseError("expected ( after TUMBLE")
    }
    let dur = match p.next() {
      TNumber(v) => v
      _ => raise EParseError("expected TUMBLE duration, got unexpected token")
    }
    if !p.accept_punct(")") {
      raise EParseError("expected ) after TUMBLE duration")
    }
    tumble_ms = Some(dur)
  }
  // fail-fast matrix: any other trailing keyword is an unsupported construct
  match p.peek() {
    Some(TIdent(kw)) => {
      let k = lower(kw)
      if k == "union" ||
        k == "intersect" ||
        k == "except" ||
        k == "order" ||
        k == "limit" ||
        k == "join" ||
        k == "with" ||
        k == "inner" ||
        k == "left" ||
        k == "right" ||
        k == "outer" {
        raise EUnsupportedConstruct(
          "stream SQL v1 subset does not support \{upper_kw(kw)}",
        )
      }
      raise EParseError("unexpected trailing token \{kw}")
    }
    Some(_) => raise EParseError("unexpected trailing token")
    None => ()
  }
  { items, from, where_, group_by, having, tumble_ms, }
}

///|
/// compile — EqlExprSupport.parseExpr + StreamSqlCompiler.compile declared
/// face over one statement text: parse → statement → compile onto the
/// delivered faces.
pub fn compile(
  sql : String,
  schema : Map[String, String],
  sink_bean : String,
) -> CompiledStreamSql raise SqlError {
  compile_select(parse_select(sql), schema, sink_bean)
}
