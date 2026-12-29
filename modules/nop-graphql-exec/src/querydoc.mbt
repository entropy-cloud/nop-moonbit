/// W10 graphql_exec: 请求文档 parser（api WI2 翻转扩展）。
///
/// 评审 F3 承接（explicit change note）：WI16 首批交付的 querydoc 对
/// fragment/变量/别名/操作名 **显式拒绝**——本 WI 按计划 Goals 首条翻转为
/// additive 支持：命名 fragment（展开 + cycle 防护 + 链深≤maxDepth）、变量
/// 定义（$x: T = default）与变量引用、别名（alias: field）、操作名均受支持；
/// 指令 @skip/@include/@Exclude 名单在 parse 期校验（语义投影在 validate 期）。
/// **维持显式拒**（genuinely-unsupported，上游同形）：inline fragment
/// `... on Type`（ERR_GRAPHQL_PARSE_UNSUPPORTED_INLINE_FRAGMENT，上游
/// GraphQLDocumentParser :728-736 同路径）、负数字面量与列表字面量、块字符串。
/// 词法面改用本包 `lex_doc`（doclex.mbt，schema lexer 的超集）；上游引擎语义
/// 锚：单 operation 文档强制（GraphQLEngine :264-297）、doc 级变量并集校验与
/// cycle/深度防护（GraphQLSelectionResolver :69-84/:119-147/:320/:522）。
/// 错误消息形 `"unsupported/invalid query document: [CODE: ]detail"`——CODE
/// 见 errors.mbt 常量面。

///|
pub(all) enum OpKind {
  OpQuery
  OpMutation
}

///|
/// argument 值：字面量或变量引用（`$name`）。
pub(all) enum QVal {
  QLit(@gql.GValue)
  QVar(String)
}

///|
/// 指令：`@name(arg: value...)`（名单 skip/include/Exclude，parse 期名单校验）。
pub(all) struct QDirective {
  name : String
  args : Array[(String, QVal)]
  pos : Int32
}

///|
/// 变量定义：`$name: Type = default`（default 可省）。
pub(all) struct QVarDef {
  name : String
  var_type : @gql.GType
  default : QVal?
}

///|
/// 命名 fragment 定义：`fragment Name on Type { ... }`。
pub(all) struct QFragment {
  name : String
  on_type : String
  sel : Array[QField]
  pos : Int32
}

///|
/// 选择集字段。`spread = Some(name)` 为 fragment spread 占位（`...name`，
/// parse 末段展开为具体字段）；展开完成后 spread 恒 None。
pub(all) struct QField {
  name : String
  alias_name : String?
  args : Array[(String, QVal)]
  directives : Array[QDirective]
  sel : Array[QField]
  spread : String?
  pos : Int32
}

///|
pub(all) struct QOperation {
  op : OpKind
  root : Array[QField]
  name : String?
  var_defs : Array[QVarDef]
  fragments : Array[QFragment]
}

///|
pub(all) enum DocOutcome {
  DocOk(QOperation)
  DocErr(String, Int32)
}

///|
/// 指令白名单（上游 GraphQLConstants :80 DIRECTIVE_EXCLUDE = "Exclude"、
/// :132-133 DIRECTIVE_INCLUDE = "include" / DIRECTIVE_SKIP = "skip"）。
fn known_directive(name : String) -> Bool {
  match name {
    "skip" | "include" | "Exclude" => true
    _ => false
  }
}

///|
/// 查询深度上限（上游 GraphQLConfigs CFG_GRAPHQL_QUERY_MAX_DEPTH 缺省 7；
/// introspection override 10 属 introspection 面，此处不涉及）。
pub const DEFAULT_MAX_DEPTH : Int32 = 7

///|
/// 解析入口：`query Name($x: Int = 1) { alias: field(args) { sub } }`，
/// mutation 同形；文档级 `fragment F on T { ... }` 定义 + spread 展开。
/// inline fragment/负数/列表字面量/块字符串 → DocErr 显式拒绝。
pub fn parse_query_doc(src : String) -> DocOutcome {
  let errs : Array[(String, Int32)] = []
  let toks = lex_doc(src, errs)
  for e in errs {
    let (msg, pos) = e
    return reject(msg, pos)
  }
  let p = DocParser::{ toks, i: 0, }
  match p.parse_document() {
    Ok(op) => DocOk(op)
    Err((msg, pos)) => reject(msg, pos)
  }
}

///|
fn reject(msg : String, pos : Int32) -> DocOutcome {
  DocErr("unsupported/invalid query document: \{msg}", pos)
}

///|
fn coded(code : String, detail : String) -> String {
  "\{code}: \{detail}"
}

///|
priv struct DocParser {
  toks : Array[DTokPos]
  mut i : Int32
}

///|
fn DocParser::peek(self : DocParser) -> DTok {
  self.toks[self.i].tok
}

///|
fn DocParser::pos(self : DocParser) -> Int32 {
  self.toks[self.i].pos
}

///|
fn DocParser::advance(self : DocParser) -> Unit {
  if self.i < self.toks.length() - 1 {
    self.i += 1
  }
}

///|
fn DocParser::illegal_err(self : DocParser) -> (String, Int32) {
  (illegal_message(), self.pos())
}

///|
/// TIllegal 转译：词法白名单外字符（`-` 负数/块字符串/裸 `.` 等）统一按
/// 「不在子集」拒绝面登记，消息带原始词法信息。
fn illegal_message() -> String {
  "token not in request-document subset (illegal token at this position)"
}

///|
fn DocParser::parse_document(
  self : DocParser,
) -> Result[QOperation, (String, Int32)] {
  let mut op : QOperation? = None
  let frags : Array[QFragment] = []
  let mut done = false
  while !done {
    match self.peek() {
      DEOF => done = true
      DIdent("fragment") => {
        let f = self.parse_fragment_def()
        match f {
          Ok(frag) => frags.push(frag)
          Err(e) => return Err(e)
        }
      }
      DIdent("query") | DIdent("mutation") => {
        if op is Some(_) {
          return Err(
            (
              coded(
                ERR_GRAPHQL_DOC_OPERATION_SIZE_NOT_ONE,
                "document must contain exactly one operation (upstream GraphQLEngine.parseOperationFromText)",
              ),
              self.pos(),
            ),
          )
        }
        let r = self.parse_operation()
        match r {
          Ok(o) => op = Some(o)
          Err(e) => return Err(e)
        }
      }
      DIdent(_) =>
        return Err(("expected `query`, `mutation`, or `fragment`", self.pos()))
      DIllegal => return Err(self.illegal_err())
      _ => return Err(("expected `query` or `mutation` keyword", self.pos()))
    }
  }
  match self.peek() {
    DEOF => ()
    DIllegal => return Err(self.illegal_err())
    _ => return Err(("trailing content after document", self.pos()))
  }
  let the_op = match op {
    Some(o) => o
    None =>
      return Err(
        ("missing operation (expected `query` or `mutation`)", self.pos()),
      )
  }
  // fragment 展开：cycle 防护 + 链深/嵌套深 ≤ maxDepth（上游
  // GraphQLSelectionResolver.checkFragmentExpansion / resolveSelections 语义）
  let frag_map : Map[String, QFragment] = Map([])
  for f in frags {
    frag_map.set(f.name, f)
  }
  let root = match expand_fields(the_op.root, frag_map, 1, 0, []) {
    Ok(fields) => fields
    Err(e) => return Err(e)
  }
  // doc 级变量校验：全部引用（operation/fragment body）必须在文档变量定义
  // 并集内（上游 collectDocVars 语义，单 op 文档下并集 = 本 op 变量集）
  let declared : Map[String, Unit] = Map([])
  for d in the_op.var_defs {
    declared.set(d.name, ())
  }
  match check_vars_declared(root, declared) {
    Ok(_) => ()
    Err(e) => return Err(e)
  }
  Ok({
    op: the_op.op,
    root,
    name: the_op.name,
    var_defs: the_op.var_defs,
    fragments: frags,
  })
}

///|
fn DocParser::parse_fragment_def(
  self : DocParser,
) -> Result[QFragment, (String, Int32)] {
  self.advance() // consume `fragment`
  let name = match self.peek() {
    DIdent(s) => s
    DIllegal => return Err(self.illegal_err())
    _ => return Err(("expected fragment name", self.pos()))
  }
  self.advance()
  match self.peek() {
    DIdent("on") => self.advance()
    DIdent(_) =>
      return Err(("expected `on` in fragment definition", self.pos()))
    DIllegal => return Err(self.illegal_err())
    _ => return Err(("expected `on` in fragment definition", self.pos()))
  }
  let on_type = match self.peek() {
    DIdent(s) => s
    DIllegal => return Err(self.illegal_err())
    _ => return Err(("expected fragment type condition", self.pos()))
  }
  self.advance()
  match self.parse_directives() {
    Ok(_) => ()
    Err(e) => return Err(e)
  }
  let sel = match self.parse_selection_set() {
    Ok(fields) => fields
    Err(e) => return Err(e)
  }
  Ok({ name, on_type, sel, pos: self.pos(), })
}

///|
fn DocParser::parse_operation(
  self : DocParser,
) -> Result[QOperation, (String, Int32)] {
  let kw = match self.peek() {
    DIdent(s) => s
    DIllegal => return Err(self.illegal_err())
    _ => return Err(("expected `query` or `mutation` keyword", self.pos()))
  }
  let op = match kw {
    "query" => OpQuery
    "mutation" => OpMutation
    _ =>
      return Err(
        ("expected `query` or `mutation` keyword, got `\{kw}`", self.pos()),
      )
  }
  self.advance()
  // 操作名 `query Foo { … }`（WI2 起支持；WI16 心形拒绝面翻转）
  let mut name : String? = None
  match self.peek() {
    DIdent(s) => {
      name = Some(s)
      self.advance()
    }
    DIllegal => return Err(self.illegal_err())
    _ => ()
  }
  // 变量定义 `($x: Int = 1, $y: String!)`（WI2 起支持）
  let var_defs : Array[QVarDef] = []
  if self.peek() is DLParen {
    self.advance()
    while !(self.peek() is DRParen) {
      if self.peek() is DEOF {
        return Err(("unterminated variable definition list", self.pos()))
      }
      let vd = self.parse_var_def()
      match vd {
        Ok(d) => var_defs.push(d)
        Err(e) => return Err(e)
      }
    }
    self.advance() // consume DRParen
  }
  match self.peek() {
    DAt => return Err(("operation-level directives not in subset", self.pos()))
    DIllegal => return Err(self.illegal_err())
    DLCurly => ()
    _ => return Err(("expected `{` after operation keyword", self.pos()))
  }
  let root = match self.parse_selection_set() {
    Ok(fields) => fields
    Err(e) => return Err(e)
  }
  if root.is_empty() {
    return Err(("empty selection set", self.pos()))
  }
  Ok({ op, root, name, var_defs, fragments: [], })
}

///|
fn DocParser::parse_var_def(
  self : DocParser,
) -> Result[QVarDef, (String, Int32)] {
  let name = match self.peek() {
    DVar(s) => s
    DIllegal => return Err(self.illegal_err())
    _ => return Err(("expected `$name` in variable definition", self.pos()))
  }
  self.advance()
  match self.peek() {
    DColon => self.advance()
    DIllegal => return Err(self.illegal_err())
    _ => return Err(("expected `:` after variable name", self.pos()))
  }
  let var_type = match self.parse_gtype() {
    Ok(t) => t
    Err(e) => return Err(e)
  }
  let mut default : QVal? = None
  if self.peek() is DEq {
    self.advance()
    let v = self.parse_value()
    match v {
      Ok(val) => default = Some(val)
      Err(e) => return Err(e)
    }
  }
  Ok({ name, var_type, default, })
}

///|
/// 变量定义类型：Named(`!` 可选) | `[ inner `!`? ] (`!` 可选)——GType 复用。
fn DocParser::parse_gtype(
  self : DocParser,
) -> Result[@gql.GType, (String, Int32)] {
  let inner : @gql.GType = match self.peek() {
    DLBracket => {
      self.advance()
      let elem = match self.parse_gtype() {
        Ok(t) => t
        Err(e) => return Err(e)
      }
      match self.peek() {
        DRBracket => self.advance()
        DIllegal => return Err(self.illegal_err())
        _ => return Err(("expected `]` in list type", self.pos()))
      }
      @gql.TList(elem)
    }
    DIdent(s) => {
      self.advance()
      @gql.TNamed(s)
    }
    DIllegal => return Err(self.illegal_err())
    _ => return Err(("expected type reference", self.pos()))
  }
  if self.peek() is DBang {
    self.advance()
    Ok(@gql.TNonNull(inner))
  } else {
    Ok(inner)
  }
}

///|
/// 指令解析：名单校验（名单外 → ERR_GRAPHQL_UNKNOWN_DIRECTIVE）。
fn DocParser::parse_directives(
  self : DocParser,
) -> Result[Array[QDirective], (String, Int32)] {
  let dirs : Array[QDirective] = []
  while self.peek() is DAt {
    let pos = self.pos()
    self.advance()
    let name = match self.peek() {
      DIdent(s) => s
      DIllegal => return Err(self.illegal_err())
      _ => return Err(("expected directive name after `@`", self.pos()))
    }
    self.advance()
    if !known_directive(name) {
      return Err(
        (
          coded(ERR_GRAPHQL_UNKNOWN_DIRECTIVE, "unknown directive `\{name}`"),
          pos,
        ),
      )
    }
    let args : Array[(String, QVal)] = []
    if self.peek() is DLParen {
      self.advance()
      while !(self.peek() is DRParen) {
        if self.peek() is DEOF {
          return Err(("unterminated directive argument list", self.pos()))
        }
        let arg_name = match self.peek() {
          DIdent(s) => s
          DIllegal => return Err(self.illegal_err())
          _ => return Err(("expected argument name", self.pos()))
        }
        self.advance()
        match self.peek() {
          DColon => self.advance()
          DIllegal => return Err(self.illegal_err())
          _ => return Err(("expected `:` after argument name", self.pos()))
        }
        let v = self.parse_value()
        match v {
          Ok(val) => args.push((arg_name, val))
          Err(e) => return Err(e)
        }
      }
      self.advance() // consume DRParen
    }
    dirs.push({ name, args, pos, })
  }
  Ok(dirs)
}

///|
/// 选择集解析：字段（别名支持）与 fragment spread（`...name`）；inline
/// fragment `... on Type` 维持显式拒（上游 :728-736 同路径：`on` 判定后抛
/// ERR_GRAPHQL_PARSE_UNSUPPORTED_INLINE_FRAGMENT）。
fn DocParser::parse_selection_set(
  self : DocParser,
) -> Result[Array[QField], (String, Int32)] {
  guard self.peek() is DLCurly else { return Err(("expected `{`", self.pos())) }
  self.advance()
  let fields : Array[QField] = []
  while !(self.peek() is DRCurly) {
    if self.peek() is DEOF {
      return Err(("unterminated selection set", self.pos()))
    }
    let pos = self.pos()
    match self.peek() {
      DSpread => {
        self.advance()
        let fname = match self.peek() {
          DIdent(s) => s
          DIllegal => return Err(self.illegal_err())
          _ => return Err(("expected fragment name after `...`", self.pos()))
        }
        if fname == "on" {
          return Err(
            (
              coded(
                ERR_GRAPHQL_PARSE_UNSUPPORTED_INLINE_FRAGMENT,
                "inline fragment `... on Type` not in subset",
              ),
              pos,
            ),
          )
        }
        self.advance()
        let dirs = self.parse_directives()
        match dirs {
          Ok(d) =>
            fields.push({
              name: "",
              alias_name: None,
              args: [],
              directives: d,
              sel: [],
              spread: Some(fname),
              pos,
            })
          Err(e) => return Err(e)
        }
      }
      _ => {
        let f = self.parse_field()
        match f {
          Ok(f) => fields.push(f)
          Err(e) => return Err(e)
        }
      }
    }
  }
  self.advance() // consume DRCurly
  Ok(fields)
}

///|
fn DocParser::parse_field(self : DocParser) -> Result[QField, (String, Int32)] {
  let pos = self.pos()
  let mut name = match self.peek() {
    DIdent(s) => s
    DIllegal => return Err(self.illegal_err())
    _ => return Err(("expected field name", self.pos()))
  }
  self.advance()
  // 别名 `alias: field`（WI2 起支持；WI16 拒绝面翻转）
  let mut alias_name : String? = None
  match self.peek() {
    DColon => {
      alias_name = Some(name)
      self.advance()
      name = match self.peek() {
        DIdent(s) => s
        DIllegal => return Err(self.illegal_err())
        _ => return Err(("expected field name after alias `:`", self.pos()))
      }
      self.advance()
    }
    DIllegal => return Err(self.illegal_err())
    _ => ()
  }
  let dirs = self.parse_directives()
  let directives : Array[QDirective] = match dirs {
    Ok(d) => d
    Err(e) => return Err(e)
  }
  let args : Array[(String, QVal)] = []
  if self.peek() is DLParen {
    self.advance()
    while !(self.peek() is DRParen) {
      if self.peek() is DEOF {
        return Err(("unterminated argument list", self.pos()))
      }
      let arg_name = match self.peek() {
        DIdent(s) => s
        DIllegal => return Err(self.illegal_err())
        _ => return Err(("expected argument name", self.pos()))
      }
      self.advance()
      match self.peek() {
        DColon => self.advance()
        DIllegal => return Err(self.illegal_err())
        _ => return Err(("expected `:` after argument name", self.pos()))
      }
      let v = self.parse_value()
      match v {
        Ok(val) => args.push((arg_name, val))
        Err(e) => return Err(e)
      }
    }
    self.advance() // consume DRParen
  }
  let sel : Array[QField] = if self.peek() is DLCurly {
    match self.parse_selection_set() {
      Ok(fields) => fields
      Err(e) => return Err(e)
    }
  } else {
    []
  }
  Ok({ name, alias_name, args, directives, sel, spread: None, pos, })
}

///|
/// argument/指令 argument 值：字面量（GLit）或变量引用（QVar）。负数字面量
/// 与内联列表字面量维持显式拒（心形排除面，WI2 未翻转）。
fn DocParser::parse_value(self : DocParser) -> Result[QVal, (String, Int32)] {
  match self.peek() {
    DInt(v) => {
      self.advance()
      Ok(QLit(@gql.VInt(v)))
    }
    DFloat(v) => {
      self.advance()
      Ok(QLit(@gql.VFloat(v)))
    }
    DString(s) => {
      self.advance()
      Ok(QLit(@gql.VString(s)))
    }
    DVar(s) => {
      self.advance()
      Ok(QVar(s))
    }
    DIdent("true") => {
      self.advance()
      Ok(QLit(@gql.VBool(true)))
    }
    DIdent("false") => {
      self.advance()
      Ok(QLit(@gql.VBool(false)))
    }
    DIdent("null") => {
      self.advance()
      Ok(QLit(@gql.VNull))
    }
    DIdent(s) => {
      self.advance()
      Ok(QLit(@gql.VEnum(s)))
    }
    DLBracket => Err(("inline list literals not supported", self.pos()))
    DIllegal => Err(self.illegal_err())
    _ => Err(("expected argument value literal", self.pos()))
  }
}

///|
/// fragment 展开：spread → 定义体（cycle 防护：展开栈同名在栈 → 循环；
/// 链深 = 单路径 fragment 引用层数 ≤ maxDepth；嵌套深 = 选择集层数 ≤
/// maxDepth）。spread 指令与字段指令 AND 组合（skip/include 布尔投影单调，
/// 组合等价于单元级求值）。
fn expand_fields(
  fields : Array[QField],
  frags : Map[String, QFragment],
  depth : Int32,
  chain : Int32,
  stack : Array[String],
) -> Result[Array[QField], (String, Int32)] {
  if depth > DEFAULT_MAX_DEPTH {
    return Err(
      (
        coded(
          ERR_GRAPHQL_QUERY_EXCEED_MAX_DEPTH,
          "query depth \{depth} exceeds max depth \{DEFAULT_MAX_DEPTH}",
        ),
        -1,
      ),
    )
  }
  let out : Array[QField] = []
  for f in fields {
    match f.spread {
      Some(fname) => {
        for s in stack {
          if s == fname {
            return Err(
              (
                coded(
                  ERR_GRAPHQL_FRAGMENT_CYCLE,
                  "fragment cycle detected at `\{fname}`",
                ),
                f.pos,
              ),
            )
          }
        }
        let frag = match frags.get(fname) {
          Some(fr) => fr
          None =>
            return Err(
              (
                coded(
                  ERR_GRAPHQL_UNKNOWN_FRAGMENT,
                  "unknown fragment `\{fname}`",
                ),
                f.pos,
              ),
            )
        }
        if chain + 1 > DEFAULT_MAX_DEPTH {
          return Err(
            (
              coded(
                ERR_GRAPHQL_QUERY_EXCEED_MAX_DEPTH,
                "fragment chain depth \{chain + 1} exceeds max depth \{DEFAULT_MAX_DEPTH}",
              ),
              f.pos,
            ),
          )
        }
        let stack2 : Array[String] = []
        for s in stack {
          stack2.push(s)
        }
        stack2.push(fname)
        let inner = expand_fields(frag.sel, frags, depth, chain + 1, stack2)
        match inner {
          Ok(children) =>
            for g in children {
              let dirs : Array[QDirective] = []
              for d in f.directives {
                dirs.push(d)
              }
              for d in g.directives {
                dirs.push(d)
              }
              out.push({
                name: g.name,
                alias_name: g.alias_name,
                args: g.args,
                directives: dirs,
                sel: g.sel,
                spread: None,
                pos: g.pos,
              })
            }
          Err(e) => return Err(e)
        }
      }
      None => {
        let children : Array[QField] = if f.sel.is_empty() {
          []
        } else {
          match expand_fields(f.sel, frags, depth + 1, chain, stack) {
            Ok(c) => c
            Err(e) => return Err(e)
          }
        }
        out.push({
          name: f.name,
          alias_name: f.alias_name,
          args: f.args,
          directives: f.directives,
          sel: children,
          spread: None,
          pos: f.pos,
        })
      }
    }
  }
  Ok(out)
}

///|
/// doc 级变量引用校验：字段 args + 指令 args 中出现的 `$var` 必须在声明集
/// 内（上游 GraphQLSelectionResolver resolveValue → ERR_GRAPHQL_UNKNOWN_VAR
/// :522 同族）。
fn check_vars_declared(
  fields : Array[QField],
  declared : Map[String, Unit],
) -> Result[Unit, (String, Int32)] {
  for f in fields {
    for entry in f.args {
      let (_, qv) = entry
      match qv {
        QVar(n) =>
          if declared.get(n) is None {
            return Err(
              (
                coded(ERR_GRAPHQL_UNKNOWN_VAR, "unknown variable `$\{n}`"),
                f.pos,
              ),
            )
          }
        QLit(_) => ()
      }
    }
    for d in f.directives {
      for entry in d.args {
        let (_, qv) = entry
        match qv {
          QVar(n) =>
            if declared.get(n) is None {
              return Err(
                (
                  coded(ERR_GRAPHQL_UNKNOWN_VAR, "unknown variable `$\{n}`"),
                  d.pos,
                ),
              )
            }
          QLit(_) => ()
        }
      }
    }
    let r = check_vars_declared(f.sel, declared)
    match r {
      Ok(_) => ()
      Err(e) => return Err(e)
    }
  }
  Ok(())
}
