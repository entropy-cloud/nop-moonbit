/// W10 graphql_exec: schema 校验器——GDocument（W9 AST）+ QueryDoc → 校验。
/// 规则：字段存在 / argument 名与必填匹配 / 字面量与参数类型匹配 /
/// 对象类型必须带选择集 / 叶子（标量/枚举）不得带选择集 / 模式引用类型存在。
/// 错误带点分路径（如 `user.notes.title`）；注册表反查在 executor 侧
/// fail-closed（lookup miss → 字段错误）。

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
  args : Map[String, @gql.GValue] // 提供 + 默认值回填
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
}

///|
/// 校验入口。根类型约定：query → `Query`、mutation → `Mutation`（W4 §2.2）。
pub fn validate(
  doc : @gql.GDocument,
  q : QOperation,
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
    Some(t) => validate_fields("", t.name, t, q.root, types, enums, errs)
    None => {
      errs.push({
        path: root_name,
        message: "root type `\{root_name}` not defined in schema",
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
/// （根层传 ""）。
fn validate_fields(
  path_prefix : String,
  type_name : String,
  type_def : @gql.GTypeDef,
  fields : Array[QField],
  types : Map[String, @gql.GTypeDef],
  enums : Map[String, @gql.GEnumDef],
  errs : Array[ValError],
) -> Array[VField] {
  let out : Array[VField] = []
  for f in fields {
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
        })
        continue
      }
    }
    // argument 面：未知参数 / 字面量类型不匹配 / 必填缺失 / 默认值回填
    let args : Map[String, @gql.GValue] = Map([])
    let mut arg_err = false
    for entry in f.args {
      let (arg_name, v) = entry
      let schema_arg = find_arg(schema_field.args, arg_name)
      match schema_arg {
        None => {
          errs.push({
            path,
            message: "unknown argument `\{arg_name}` on field `\{type_name}.\{f.name}`",
          })
          arg_err = true
        }
        Some(a) =>
          if literal_matches(v, a.arg_type, enums) {
            args.set(arg_name, v)
          } else {
            errs.push({
              path,
              message: "type mismatch for argument `\{arg_name}` on field `\{type_name}.\{f.name}`",
            })
            arg_err = true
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
                message: "missing required argument `\{a.name}` on field `\{type_name}.\{f.name}`",
              })
              arg_err = true
            }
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
        })
        continue
      }
      KScalar | KEnum(_) =>
        if !f.sel.is_empty() {
          errs.push({
            path,
            message: "leaf field `\{f.name}` (`\{named}`) takes no selection set",
          })
          continue
        }
      KObject(child_def) => {
        if f.sel.is_empty() {
          errs.push({
            path,
            message: "field `\{f.name}` of object type `\{named}` requires a selection set",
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
          errs,
        )
        out.push({
          parent_type: type_name,
          name: f.name,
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
      args,
      field_type: schema_field.field_type,
      children: [],
      path,
    })
  }
  out
}
