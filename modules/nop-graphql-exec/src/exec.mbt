/// W10 graphql_exec: executor 求值循环。
/// 语义（W4 §3.3/§3.4 子集口径）：校验后的 QueryDoc 自顶向下调 resolver、
/// 装配 Value 树；字段级 Err → errors 数组（带 path），数据位 VNull；非空
/// 声明字段取到 VNull / 字段错误 → 同路径记非空违规；子选择集 = 对返回
/// VMap/VList 的投影（叶子标量直通）。**mutation 事务粒度 = 每个操作文档
/// 一次 with_transaction**（文档内全部根 mutation 字段同一事务；任一根字段
/// 错误 → 整文档回滚，缺口⑥裁决落地）。
/// api WI2 扩展（上游实名锚 pin `5b0e96ca…`）：
/// - mutation 顶层串行链（GraphQLExecutor :387 serial 判定 + :434-438
///   thenCompose 链形）：顶层 mutation 字段「发起+后处理」串行链接，可观察
///   完成序 = 文档序，异常沿链传播；query 保持并行发起声明不变（本仓单线程
///   求值环中串行面仅 mutation 显式记录完成序，query 面零改动）。
/// - 响应信封（GraphQLResponseBean :38 extensions / :58 nop-status +
///   ApiConstants :289 nop-error-code + GraphQLErrorBean :23 locations）：
///   GqlResponse 增 extensions（错误时 nop-status/nop-error-code），
///   GqlError 增 code + locations（1-based line/col，源偏移投影面）。
/// - 求值面以 Fetcher（registry+client 的函数化投影）为会话边界，离线
///   可构造（契约证据向量承载）。

///|
pub(all) struct GqlError {
  message : String
  path : String
  code : String
  locations : Array[(Int32, Int32)] // (line, col) 1-based
}

///|
pub(all) struct GqlResponse {
  data : @vae.Value? // 出口边界 Value 树（VMap）；整体失败 → None
  errors : Array[GqlError]
  extensions : Map[String, String] // nop-status / nop-error-code 错误信封
}

///|
/// 求值会话边界：`"Type.field"` 键 → 值。Ok(FVal(v)) = resolver 值；
/// Ok(FMiss) = 注册表 miss（父投影/fail-closed 分派）；Err(msg) = 字段错误。
pub(all) enum Fetched {
  FVal(@vae.Value)
  FMiss
}

///|
pub type Fetcher = async (String, Map[String, @gql.GValue]) -> Result[
  Fetched,
  String,
]

///|
/// 响应键 = alias or name（上游 FieldSelection.aliasOrName 语义）。
fn resp_key(vf : VField) -> String {
  match vf.alias_name {
    Some(a) => a
    None => vf.name
  }
}

///|
/// 错误信封：errors 非空 → extensions 承载 nop-status/nop-error-code
/// （上游 GraphQLResponseBean.getStatus/setErrorCode 投影，status 投影 500）。
pub fn error_envelope(errs : Array[GqlError]) -> GqlResponse {
  let ext : Map[String, String] = Map([])
  if !errs.is_empty() {
    let mut code = ""
    for e in errs {
      if e.code != "" {
        code = e.code
        break
      }
    }
    if code == "" {
      code = "ERR_GRAPHQL_EXEC"
    }
    ext.set(NOP_GRAPHQL_EXTENSION_STATUS, "500")
    ext.set(NOP_GRAPHQL_EXTENSION_ERROR_CODE, code)
  }
  { data: None, errors: errs, extensions: ext, }
}

///|
fn val_errors_to_gql(errs : Array[ValError]) -> Array[GqlError] {
  let out : Array[GqlError] = []
  for e in errs {
    out.push({ message: e.message, path: e.path, code: e.code, locations: [], })
  }
  out
}

///|
/// query 执行：校验 → 注册表 fail-closed 求值 → Value 树。mutation 文档
/// 传入即拒绝（须走 execute_mutation_tx）。query 顶层字段并行发起声明
/// （GraphQLExecutor :387 注释语义「query保持并行发起不变」）。
pub async fn execute_query(
  c : &@pgpool.GenericClient,
  doc : @gql.GDocument,
  q : QOperation,
  reg : ResolverRegistry,
) -> GqlResponse {
  if q.op is OpMutation {
    return error_envelope([
      {
        message: "mutation document must run via execute_mutation_tx",
        path: "",
        code: "",
        locations: [],
      },
    ])
  }
  let vop = match validate(doc, q) {
    Ok(v) => v
    Err(errs) => return error_envelope(val_errors_to_gql(errs))
  }
  let fetch : Fetcher = async fn(key, args) {
    registry_fetch(reg, c, key, args)
  }
  let (data, errs) = eval_fields(fetch, vop.root, None, None)
  { data: Some(@vae.VMap(data)), errors: errs, extensions: Map([]), }
}

///|
/// mutation 执行：**每个操作文档一次 with_transaction**（W3 §6 缺口⑥）。
/// 校验通过后全部根字段在同一 Transaction 面上以**串行链**求值（上游
/// GraphQLExecutor :434-438 thenCompose 链形：每个顶层字段的完成——含后处理
/// ——先于下一字段的发起，异常沿链传播）；任一根字段错误 → callback 返回
/// Err → pool 回滚整个文档 → 响应 data = None + 回滚错误。
pub async fn execute_mutation_tx(
  pool : @pgpool.Pool,
  doc : @gql.GDocument,
  q : QOperation,
  reg : ResolverRegistry,
) -> GqlResponse {
  if q.op is OpQuery {
    return error_envelope([
      {
        message: "query document must run via execute_query",
        path: "",
        code: "",
        locations: [],
      },
    ])
  }
  let vop = match validate(doc, q) {
    Ok(v) => v
    Err(errs) => return error_envelope(val_errors_to_gql(errs))
  }
  let outcome = pool.with_transaction(tx => {
    let fetch : Fetcher = async fn(key, args) {
      registry_fetch(reg, tx, key, args)
    }
    let order : Array[String] = []
    let (data, errs) = eval_fields_serial(fetch, vop.root, None, order)
    if errs.is_empty() {
      Ok({ data: Some(@vae.VMap(data)), errors: [], extensions: Map([]), })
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
      error_envelope([
        {
          message: "transaction rolled back: \{msg}",
          path: "",
          code: "",
          locations: [],
        },
      ])
  }
}

///|
/// 注册表 + 会话面 → Fetcher 投影（lookup miss → FMiss；resolver Err → Err）。
async fn registry_fetch(
  reg : ResolverRegistry,
  c : &@pgpool.GenericClient,
  key : String,
  args : Map[String, @gql.GValue],
) -> Result[Fetched, String] {
  match reg.lookup(key) {
    Some(r) =>
      match r(c, args) {
        Ok(v) => Ok(FVal(v))
        Err(msg) => Err(msg)
      }
    None => Ok(FMiss)
  }
}

///|
/// query 求值一层字段集 → (VMap 形态的数据位, 字段错误列表)。
/// `order` = Some(recorder) 时按完成序记录响应键（mutation 串行链可观察序）；
/// query 面传 None（并行发起声明，无完成序记录）。
pub async fn eval_fields(
  fetch : Fetcher,
  fields : Array[VField],
  parent : @vae.Value?,
  order : Array[String]?,
) -> (Map[String, @vae.Value], Array[GqlError]) {
  let data : Map[String, @vae.Value] = Map([])
  let errs : Array[GqlError] = []
  for vf in fields {
    let (value, field_errs) = eval_field(fetch, vf, parent)
    data.set(resp_key(vf), value)
    match order {
      Some(rec) => rec.push(resp_key(vf))
      None => ()
    }
    for e in field_errs {
      errs.push(e)
    }
  }
  (data, errs)
}

///|
/// mutation 顶层串行链（GraphQLExecutor :387/:434-438 链形投影）：每个顶层
/// 字段的完整求值（含子投影后处理）先于下一字段发起；完成序按文档序记录，
/// 异常（字段错误）不中断链——错误收集进 errs、沿链继续（响应信封面），
/// 文档级回滚由 execute_mutation_tx 的 with_transaction 承载。
pub async fn eval_fields_serial(
  fetch : Fetcher,
  fields : Array[VField],
  parent : @vae.Value?,
  order : Array[String],
) -> (Map[String, @vae.Value], Array[GqlError]) {
  eval_fields(fetch, fields, parent, Some(order))
}

///|
/// 求值单字段：Fetcher 优先（`Type.field` 键），FMiss 时若父值是 VMap 则按
/// 名投影（子选择集无 resolver 的场景），否则 fail-closed 报错。
async fn eval_field(
  fetch : Fetcher,
  vf : VField,
  parent : @vae.Value?,
) -> (@vae.Value, Array[GqlError]) {
  let key = "\{vf.parent_type}.\{vf.name}"
  // 可空 miss 短路：父值为 VNull（可空字段直通）→ 子树整体 VNull、无错误
  match parent {
    Some(@vae.VNull) => return (@vae.VNull, [])
    _ => ()
  }
  let base : Result[@vae.Value, String] = match fetch(key, vf.args) {
    Ok(FVal(v)) => Ok(v)
    Ok(FMiss) =>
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
    Err(msg) => Err(msg)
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
                code: "",
                locations: [],
              },
            ],
          )
        }
        return (v, [])
      }
      // 子选择集：投影到 VMap / VList(VMap)
      match project(fetch, v, vf.children) {
        Ok(projected) => (projected, [])
        Err(msg) =>
          (
            @vae.VNull,
            [{ message: msg, path: vf.path, code: "", locations: [], }],
          )
      }
    }
    Err(msg) => {
      let message = if is_non_null(vf.field_type) {
        "\{msg} (non-null field `\{vf.path}` errored)"
      } else {
        msg
      }
      (@vae.VNull, [{ message, path: vf.path, code: "", locations: [], }])
    }
  }
}

///|
/// 子选择集投影：VMap → 逐子字段（子字段同样先查 Fetcher，miss 则从本层
/// VMap 取值）；VList → 逐元素投影（每个元素必须是 VMap）。
async fn project(
  fetch : Fetcher,
  v : @vae.Value,
  children : Array[VField],
) -> Result[@vae.Value, String] {
  match v {
    // null 直通：可空 miss 的子树整体 VNull（无错误）
    @vae.VNull => Ok(@vae.VNull)
    @vae.VMap(_) => {
      let (data, errs) = eval_fields(fetch, children, Some(v), None)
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
        match project(fetch, item, children) {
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
          errs.push({
            path: vf.path,
            message: "unregistered resolver: \{key}",
            code: "",
            pos: -1,
          })
        }
      }
      errs
    }
  }
}
