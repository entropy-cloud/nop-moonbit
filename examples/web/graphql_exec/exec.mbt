/// W10 graphql_exec: executor 求值循环。
/// 语义（W4 §3.3/§3.4 子集口径）：校验后的 QueryDoc 自顶向下调 resolver、
/// 装配 Value 树；字段级 Err → errors 数组（带 path），数据位 VNull；非空
/// 声明字段取到 VNull / 字段错误 → 同路径记非空违规；子选择集 = 对返回
/// VMap/VList 的投影（叶子标量直通）。**mutation 事务粒度 = 每个操作文档
/// 一次 with_transaction**（文档内全部根 mutation 字段同一事务；任一根字段
/// 错误 → 整文档回滚，缺口⑥裁决落地）。

///|
pub(all) struct GqlError {
  message : String
  path : String
}

///|
pub(all) struct GqlResponse {
  data : @vae.Value? // 出口边界 Value 树（VMap）；整体失败 → None
  errors : Array[GqlError]
}

///|
fn errors_response(errs : Array[GqlError]) -> GqlResponse {
  { data: None, errors: errs, }
}

///|
fn val_errors_to_gql(errs : Array[ValError]) -> Array[GqlError] {
  let out : Array[GqlError] = []
  for e in errs {
    out.push({ message: e.message, path: e.path, })
  }
  out
}

///|
/// query 执行：校验 → 注册表 fail-closed 求值 → Value 树。mutation 文档
/// 传入即拒绝（须走 execute_mutation_tx）。
pub async fn execute_query(
  c : &@pgpool.GenericClient,
  doc : @gql.GDocument,
  q : QOperation,
  reg : ResolverRegistry,
) -> GqlResponse {
  if q.op is OpMutation {
    return errors_response([
      {
        message: "mutation document must run via execute_mutation_tx",
        path: "",
      },
    ])
  }
  let vop = match validate(doc, q) {
    Ok(v) => v
    Err(errs) => return errors_response(val_errors_to_gql(errs))
  }
  let (data, errs) = eval_fields(c, reg, vop.root, None)
  { data: Some(@vae.VMap(data)), errors: errs, }
}

///|
/// mutation 执行：**每个操作文档一次 with_transaction**（W3 §6 缺口⑥）。
/// 校验通过后全部根字段在同一 Transaction 面上求值；任一根字段错误 →
/// callback 返回 Err → pool 回滚整个文档 → 响应 data = None + 回滚错误。
pub async fn execute_mutation_tx(
  pool : @pgpool.Pool,
  doc : @gql.GDocument,
  q : QOperation,
  reg : ResolverRegistry,
) -> GqlResponse {
  if q.op is OpQuery {
    return errors_response([
      { message: "query document must run via execute_query", path: "", },
    ])
  }
  let vop = match validate(doc, q) {
    Ok(v) => v
    Err(errs) => return errors_response(val_errors_to_gql(errs))
  }
  let outcome = pool.with_transaction(tx => {
    let (data, errs) = eval_fields(tx, reg, vop.root, None)
    if errs.is_empty() {
      Ok({ data: Some(@vae.VMap(data)), errors: [], })
    } else {
      // 根字段错误 → 整文档回滚（mutation 原子性口径）
      let sb = StringBuilder()
      for i in 0..<errs.length() {
        if i > 0 {
          sb.write_string("; ")
        }
        sb.write_string("[\{errs[i].path}] \{errs[i].message}")
      }
      Err(sb.to_string())
    }
  })
  match outcome {
    Ok(resp) => resp
    Err(msg) =>
      errors_response([
        { message: "transaction rolled back: \{msg}", path: "", },
      ])
  }
}

///|
/// 求值一层字段集 → (VMap 形态的数据位, 字段错误列表)。
async fn eval_fields(
  c : &@pgpool.GenericClient,
  reg : ResolverRegistry,
  fields : Array[VField],
  parent : @vae.Value?,
) -> (Map[String, @vae.Value], Array[GqlError]) {
  let data : Map[String, @vae.Value] = Map([])
  let errs : Array[GqlError] = []
  for vf in fields {
    let (value, field_errs) = eval_field(c, reg, vf, parent)
    data.set(vf.name, value)
    for e in field_errs {
      errs.push(e)
    }
  }
  (data, errs)
}

///|
/// 求值单字段：注册表优先（`Type.field` 键），miss 时若父值是 VMap 则按
/// 名投影（子选择集无 resolver 的场景），否则 fail-closed 报错。
async fn eval_field(
  c : &@pgpool.GenericClient,
  reg : ResolverRegistry,
  vf : VField,
  parent : @vae.Value?,
) -> (@vae.Value, Array[GqlError]) {
  let key = "\{vf.parent_type}.\{vf.name}"
  // 可空 miss 短路：父值为 VNull（可空字段直通）→ 子树整体 VNull、无错误
  match parent {
    Some(@vae.VNull) => return (@vae.VNull, [])
    _ => ()
  }
  let base : Result[@vae.Value, String] = match reg.lookup(key) {
    Some(r) => r(c, vf.args)
    None =>
      match parent {
        Some(@vae.VMap(m)) =>
          match m.get(vf.name) {
            Some(v) => Ok(v)
            None =>
              Err(
                "field `\{vf.name}` missing in parent value (no resolver for `\{key}`)",
              )
          }
        _ => Err("no resolver registered for `\{key}`")
      }
  }
  match base {
    Ok(v) => {
      if vf.children.is_empty() {
        // 叶子：非空声明 + VNull → 非空违规
        if v is @vae.VNull && is_non_null(vf.field_type) {
          return (
            @vae.VNull,
            [
              {
                message: "null value on non-null field `\{vf.path}`",
                path: vf.path,
              },
            ],
          )
        }
        return (v, [])
      }
      // 子选择集：投影到 VMap / VList(VMap)
      match project(c, reg, v, vf.children) {
        Ok(projected) => (projected, [])
        Err(msg) => (@vae.VNull, [{ message: msg, path: vf.path, }])
      }
    }
    Err(msg) => {
      let message = if is_non_null(vf.field_type) {
        "\{msg} (non-null field `\{vf.path}` errored)"
      } else {
        msg
      }
      (@vae.VNull, [{ message, path: vf.path, }])
    }
  }
}

///|
/// 子选择集投影：VMap → 逐子字段（子字段同样先查注册表，miss 则从本层
/// VMap 取值）；VList → 逐元素投影（每个元素必须是 VMap）。
async fn project(
  c : &@pgpool.GenericClient,
  reg : ResolverRegistry,
  v : @vae.Value,
  children : Array[VField],
) -> Result[@vae.Value, String] {
  match v {
    // null 直通：可空 miss 的子树整体 VNull（无错误）
    @vae.VNull => Ok(@vae.VNull)
    @vae.VMap(_) => {
      let (data, errs) = eval_fields(c, reg, children, Some(v))
      if errs.is_empty() {
        Ok(@vae.VMap(data))
      } else {
        let sb = StringBuilder()
        for i in 0..<errs.length() {
          if i > 0 {
            sb.write_string("; ")
          }
          sb.write_string("[\{errs[i].path}] \{errs[i].message}")
        }
        Err(sb.to_string())
      }
    }
    @vae.VList(items) => {
      let out : Array[@vae.Value] = []
      for item in items {
        match project(c, reg, item, children) {
          Ok(projected) => out.push(projected)
          Err(msg) => return Err(msg)
        }
      }
      Ok(@vae.VList(out))
    }
    _ => Err("subselection on non-object value")
  }
}

///|
/// 注册表反查：schema 校验阶段确认「Query/Mutation 每个字段都有 resolver」
/// （W4 §3.2 装配面，fail-closed）。子对象字段允许无 resolver（投影语义）。
pub fn check_root_resolvers(
  doc : @gql.GDocument,
  q : QOperation,
  reg : ResolverRegistry,
) -> Array[ValError] {
  match validate(doc, q) {
    Err(errs) => errs
    Ok(vop) => {
      let errs : Array[ValError] = []
      for vf in vop.root {
        let key = "\{vf.parent_type}.\{vf.name}"
        if reg.lookup(key) is None {
          errs.push({ path: vf.path, message: "unregistered resolver: \{key}", })
        }
      }
      errs
    }
  }
}
