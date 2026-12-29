/// W10 graphql_exec: schema 校验器——GDocument（W9 SDL AST）+ QueryDoc → 校验。
/// 规则：字段存在 / argument 名与必填匹配 / 字面量与参数类型匹配 /
/// 对象类型必须带选择集 / 叶子（标量/枚举）不得带选择集 / 模式引用类型存在。
/// 错误带点分路径（如 `user.notes.title`）。
/// api WI2 扩展（上游实名锚 pin `5b0e96ca…`）：
/// - 变量求值：`$var` 引用按请求 variables 求值，miss 时回填变量定义默认值
///   （上游 GraphQLSelectionResolver resolveValue + GraphQLOperation 变量面）；
/// - 指令消费投影：`@skip(if)` / `@include(if)` / `@Exclude`（SelectionBeanBuilder
///   L121-134 语义：被排除字段不进选择面 = 字段包含性可观察；`if` 求值按
///   ConvertHelper.toPrimitiveBoolean 缺省 true 语义）；
/// - 参数强制面（GraphQLArgumentValidator :29-110）：非空缺失 → FIELD_NULL_ARG、
///   mandatory-empty → FIELD_EMPTY_ARG；错误码入 ValError.code。

///|
fn is_builtin_scalar(name : String) -> Bool {
  match name {
    "Int" | "Float" | "String" | "Boolean" | "ID" => true
    _ => false
  }
}

///|
pub(all) struct VField {
  parent_type : String
  name : String
  alias_name : String? // 响应键 = alias or name（上游 aliasOrName 语义）
  args : Map[String, @gql.GValue] // 提供 + 变量求值 + 默认值回填
  field_type : @gql.GType
  children : Array[VField]
  path : String
}

///|
pub(all) struct VOperation {
  op : OpKind
  root : Array[VField]
}

///|
pub(all) struct ValError {
  path : String
  message : String
  code : String // 错误码面（见 errors.mbt；非钉定码为 ""）
  pos : Int32 // 源偏移（locations 由 request 管线经 line_col 投影）
}

///|
/// 校验入口（无请求变量形；variables 面 = validate_with_vars）。
pub fn validate(
  doc : @gql.GDocument,
  q : QOperation,
) -> Result[VOperation, Array[ValError]] {
  validate_with_vars(doc, q, None)
}

///|
/// 带请求 variables 的校验入口（parse_request 管线用）。vars = None 时 `$var`
/// 引用仅回填变量定义默认值，无默认则视同未提供。
pub fn validate_with_vars(
  doc : @gql.GDocument,
  q : QOperation,
  vars : Map[String, @gql.GValue]?,
) -> Result[VOperation, Array[ValError]] {
  let types : Map[String, @gql.GTypeDef] = Map([])
  let enums : Map[String, @gql.GEnumDef] = Map([])
  for def in doc.defs {
    match def {
      @gql.DType(t) => types.set(t.name, t)
      @gql.DEnum(e) => enums.set(e.name, e)
    }
  }
  let root_name = match q.op {
    OpQuery => "Query"
    OpMutation => "Mutation"
  }
  let errs : Array[ValError] = []
  let root = match types.get(root_name) {
    Some(t) =>
      validate_fields(
        "",
        t.name,
        t,
        q.root,
        types,
        enums,
        vars,
        q.var_defs,
        errs,
      )
    None => {
      errs.push({
        path: root_name,
        message: "root type `\{root_name}` not defined in schema",
        code: "",
        pos: -1,
      })
      []
    }
  }
  if errs.is_empty() {
    Ok({ op: q.op, root, })
  } else {
    Err(errs)
  }
}

///|
/// 类型解析：内置标量 / schema 对象 / schema 枚举 / 未知。
priv enum NamedKind {
  KScalar
  KObject(@gql.GTypeDef)
  KEnum
  KUnknown
}

///|
fn named_kind(
  name : String,
  types : Map[String, @gql.GTypeDef],
  enums : Map[String, @gql.GEnumDef],
) -> NamedKind {
  if is_builtin_scalar(name) {
    return KScalar
  }
  match types.get(name) {
    Some(t) => KObject(t)
    None =>
      match enums.get(name) {
        Some(_) => KEnum
        None => KUnknown
      }
  }
}

///|
/// 剥去 NonNull/List 包装取具名。
fn base_named(t : @gql.GType) -> String {
  match t {
    @gql.TNamed(n) => n
    @gql.TNonNull(inner) => base_named(inner)
    @gql.TList(inner) => base_named(inner)
  }
}

///|
fn is_non_null(t : @gql.GType) -> Bool {
  match t {
    @gql.TNonNull(_) => true
    _ => false
  }
}

///|
/// `$var` 求值：请求 variables 优先 → 变量定义默认值 → 未提供（None）。
fn resolve_qval(
  qv : QVal,
  vars : Map[String, @gql.GValue]?,
  var_defs : Array[QVarDef],
) -> @gql.GValue? {
  match qv {
    QLit(v) => Some(v)
    QVar(n) => {
      match vars {
        Some(m) =>
          match m.get(n) {
            Some(v) => return Some(v)
            None => ()
          }
        None => ()
      }
      for d in var_defs {
        if d.name == n {
          match d.default {
            Some(QLit(v)) => return Some(v)
            _ => return None
          }
        }
      }
      None
    }
  }
}

///|
/// 指令 `if` 参数布尔投影：ConvertHelper.toPrimitiveBoolean(ifValue, true)
/// 语义——VBool 直取，缺失/null/非布尔 → 缺省 true。
fn directive_bool(
  d : QDirective,
  vars : Map[String, @gql.GValue]?,
  var_defs : Array[QVarDef],
) -> Bool {
  for entry in d.args {
    let (n, qv) = entry
    if n == "if" {
      return match resolve_qval(qv, vars, var_defs) {
        Some(@gql.VBool(b)) => b
        _ => true
      }
    }
  }
  true
}

///|
/// 指令消费投影（SelectionBeanBuilder L121-134 语义）：shouldSkip(directives)
/// || !shouldInclude(directives) → 字段排除。
fn directive_excludes(
  dirs : Array[QDirective],
  vars : Map[String, @gql.GValue]?,
  var_defs : Array[QVarDef],
) -> Bool {
  for d in dirs {
    match d.name {
      // 上游 DIRECTIVE_EXCLUDE（GraphQLConstants :80）：显式排除投影
      "Exclude" => return true
      "skip" => if directive_bool(d, vars, var_defs) { return true }
      "include" => if !directive_bool(d, vars, var_defs) { return true }
      _ => ()
    }
  }
  false
}

///|
/// 参数字面量与 schema 参数类型匹配（子集规则：GValue 六变体 ↔ 内建标量；
/// 列表/输入对象字面量不在心形面，直接不匹配）。
fn literal_matches(
  v : @gql.GValue,
  t : @gql.GType,
  enums : Map[String, @gql.GEnumDef],
) -> Bool {
  match t {
    @gql.TNonNull(inner) =>
      match v {
        @gql.VNull => false
        _ => literal_matches(v, inner, enums)
      }
    @gql.TList(_) => false // 列表字面量显式不支持（心形排除）
    @gql.TNamed(n) =>
      match (v, n) {
        (@gql.VNull, _) => true
        (@gql.VInt(_), "Int") => true
        (@gql.VInt(_), "ID") => true
        (@gql.VInt(_), "Float") => true // Int 字面量向 Float 协变（GraphQL 语义）
        (@gql.VFloat(_), "Float") => true
        (@gql.VString(_), "String") => true
        (@gql.VString(_), "ID") => true
        (@gql.VBool(_), "Boolean") => true
        (@gql.VEnum(name), type_name) =>
          match enums.get(type_name) {
            Some(e) => e.values.contains(name)
            None => false
          }
        _ => false
      }
  }
}

///|
fn find_field(fields : Array[@gql.GField], name : String) -> @gql.GField? {
  for fd in fields {
    if fd.name == name {
      return Some(fd)
    }
  }
  None
}

///|
fn find_arg(args : Array[@gql.GArg], name : String) -> @gql.GArg? {
  for a in args {
    if a.name == name {
      return Some(a)
    }
  }
  None
}

///|
/// 校验一个类型的字段选择集；错误累积进 errs；path_prefix 为点分选择链路径
/// （根层传 ""）。指令排除的字段直接不进输出（字段包含性可观察）。
fn validate_fields(
  path_prefix : String,
  type_name : String,
  type_def : @gql.GTypeDef,
  fields : Array[QField],
  types : Map[String, @gql.GTypeDef],
  enums : Map[String, @gql.GEnumDef],
  vars : Map[String, @gql.GValue]?,
  var_defs : Array[QVarDef],
  errs : Array[ValError],
) -> Array[VField] {
  let out : Array[VField] = []
  for f in fields {
    // 指令消费投影：skip/include/Exclude 命中 → 字段整个不进选择面
    if directive_excludes(f.directives, vars, var_defs) {
      continue
    }
    let path = if path_prefix == "" {
      f.name
    } else {
      "\{path_prefix}.\{f.name}"
    }
    let schema_field = match find_field(type_def.fields, f.name) {
      Some(fd) => fd
      None => {
        errs.push({
          path,
          message: "unknown field `\{f.name}` on type `\{type_name}`",
          code: "",
          pos: f.pos,
        })
        continue
      }
    }
    // argument 面：未知参数 / 字面量类型不匹配 / 必填缺失 / 默认值回填
    let args : Map[String, @gql.GValue] = Map([])
    let mut arg_err = false
    for entry in f.args {
      let (arg_name, qv) = entry
      let schema_arg = find_arg(schema_field.args, arg_name)
      match schema_arg {
        None => {
          errs.push({
            path,
            message: "unknown argument `\{arg_name}` on field `\{type_name}.\{f.name}`",
            code: "",
            pos: f.pos,
          })
          arg_err = true
        }
        Some(a) =>
          match resolve_qval(qv, vars, var_defs) {
            // 未提供（变量 miss 且无默认）→ 视同未提供，走缺失/默认值面
            None =>
              if is_non_null(a.arg_type) {
                match qv {
                  QVar(_) => {
                    errs.push({
                      path,
                      message: "ERR_GRAPHQL_FIELD_NULL_ARG: missing required argument `\{arg_name}` on field `\{type_name}.\{f.name}` (variable `$` value not provided)",
                      code: ERR_GRAPHQL_FIELD_NULL_ARG,
                      pos: f.pos,
                    })
                    arg_err = true
                  }
                  QLit(_) => ()
                }
              }
            Some(@gql.VNull) =>
              // 上游 GraphQLArgumentValidator：null on NonNull → FIELD_NULL_ARG
              if is_non_null(a.arg_type) {
                errs.push({
                  path,
                  message: "ERR_GRAPHQL_FIELD_NULL_ARG: null value for non-null argument `\{arg_name}` on field `\{type_name}.\{f.name}`",
                  code: ERR_GRAPHQL_FIELD_NULL_ARG,
                  pos: f.pos,
                })
                arg_err = true
              } else {
                args.set(arg_name, @gql.VNull)
              }
            Some(v) =>
              if literal_matches(v, a.arg_type, enums) {
                args.set(arg_name, v)
              } else {
                errs.push({
                  path,
                  message: "type mismatch for argument `\{arg_name}` on field `\{type_name}.\{f.name}`",
                  code: "",
                  pos: f.pos,
                })
                arg_err = true
              }
          }
      }
    }
    for a in schema_field.args {
      if args.get(a.name) is None {
        match a.default {
          Some(d) => args.set(a.name, d)
          None =>
            if is_non_null(a.arg_type) {
              errs.push({
                path,
                message: "ERR_GRAPHQL_FIELD_NULL_ARG: missing required argument `\{a.name}` on field `\{type_name}.\{f.name}`",
                code: ERR_GRAPHQL_FIELD_NULL_ARG,
                pos: f.pos,
              })
              arg_err = true
            }
        }
      }
    }
    // mandatory-empty 面（上游 FIELD_EMPTY_ARG：mandatory && isEmptyObject；
    // 本仓 mandatory 投影 = 非空声明，empty 投影 = 空字符串）
    for a in schema_field.args {
      if is_non_null(a.arg_type) {
        match args.get(a.name) {
          Some(@gql.VString(s)) =>
            if s.is_empty() {
              errs.push({
                path,
                message: "ERR_GRAPHQL_FIELD_EMPTY_ARG: empty value for mandatory argument `\{a.name}` on field `\{type_name}.\{f.name}`",
                code: ERR_GRAPHQL_FIELD_EMPTY_ARG,
                pos: f.pos,
              })
              arg_err = true
            }
          _ => ()
        }
      }
    }
    if arg_err {
      continue
    }
    // 选择集形态：对象类型必须带子选择集；叶子（标量/枚举）不得带
    let named = base_named(schema_field.field_type)
    match named_kind(named, types, enums) {
      KUnknown => {
        errs.push({
          path,
          message: "unknown type `\{named}` referenced by field `\{f.name}`",
          code: "",
          pos: f.pos,
        })
        continue
      }
      KScalar | KEnum(_) =>
        if !f.sel.is_empty() {
          errs.push({
            path,
            message: "leaf field `\{f.name}` (`\{named}`) takes no selection set",
            code: "",
            pos: f.pos,
          })
          continue
        }
      KObject(child_def) => {
        if f.sel.is_empty() {
          errs.push({
            path,
            message: "field `\{f.name}` of object type `\{named}` requires a selection set",
            code: "",
            pos: f.pos,
          })
          continue
        }
        let children = validate_fields(
          path,
          named,
          child_def,
          f.sel,
          types,
          enums,
          vars,
          var_defs,
          errs,
        )
        out.push({
          parent_type: type_name,
          name: f.name,
          alias_name: f.alias_name,
          args,
          field_type: schema_field.field_type,
          children,
          path,
        })
        continue
      }
    }
    out.push({
      parent_type: type_name,
      name: f.name,
      alias_name: f.alias_name,
      args,
      field_type: schema_field.field_type,
      children: [],
      path,
    })
  }
  out
}
