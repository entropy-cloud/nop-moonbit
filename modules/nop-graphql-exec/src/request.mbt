/// W10-graphql-exec（api WI2）：请求信封解析面——上游
/// `GraphQLRequestBean.java:22-24`（operationName/query/variables）+
/// `GraphQLEngine.parseOperationFromText :264-297`（单 operation 文档强制）
/// + `:455 initRpcContext`（operationName 未知 → ERR_GRAPHQL_UNKNOWN_OPERATION）
/// 投影。Parity stance（评审裁定）：钉上游语义——单 op 强制 + operationName
/// 未知拒绝；GraphQL 规范的 multi-op 选择器**不实现、不设 defer 载体**。
/// 校验链 = parse_query_doc（含 fragment 展开/doc 级校验）→ operationName
/// 对账 → validate_with_vars（变量求值 + 指令投影 + 参数强制）。

///|
/// 请求信封 bean 面（GraphQLRequestBean :22-24 投影；extensions 槽不在此面）。
pub(all) struct GqlRequest {
  query : String
  variables : Map[String, @gql.GValue]
  operation_name : String?
}

///|
/// 请求解析出口：Ok = 校验通过的求值计划；Err = (消息, 源偏移, locations)。
pub(all) enum RequestOutcome {
  RequestOk(VOperation)
  RequestErr(String, Int32, Array[(Int32, Int32)])
}

///|
/// 源偏移 → (line, col)，均 1-based（GraphQLErrorBean.locations 投影面）。
pub fn line_col(src : String, pos : Int32) -> (Int32, Int32) {
  let mut line = 1
  let mut col = 1
  let mut i = 0
  let len = src.length()
  while i < len && i < pos {
    match src.get_char(i) {
      Some('\n') => {
        line = line + 1
        col = 1
      }
      Some(_) => col = col + 1
      None => ()
    }
    i = i + 1
  }
  (line, col)
}

///|
/// 请求信封解析入口。schema = SDL 文档（W4 §2.2 根类型约定 Query/Mutation）。
pub fn parse_request(
  schema : @gql.GDocument,
  req : GqlRequest,
) -> RequestOutcome {
  match parse_query_doc(req.query) {
    DocErr(msg, pos) => RequestErr(msg, pos, [line_col(req.query, pos)])
    DocOk(op) => {
      // operationName 对账：文档内 operation 与请求 operationName 不一致 =
      // 上游 schemaLoader.getOperationDefinition miss → UNKNOWN_OPERATION
      match req.operation_name {
        Some(n) =>
          match op.name {
            Some(doc_name) =>
              if doc_name != n {
                return RequestErr(
                  "\{ERR_GRAPHQL_UNKNOWN_OPERATION}: unknown operation `\{n}`",
                  0,
                  [],
                )
              }
            None =>
              return RequestErr(
                "\{ERR_GRAPHQL_UNKNOWN_OPERATION}: unknown operation `\{n}`",
                0,
                [],
              )
          }
        None => ()
      }
      match validate_with_vars(schema, op, Some(req.variables)) {
        Ok(vop) => RequestOk(vop)
        Err(errs) => {
          let e = errs[0]
          RequestErr(
            e.message,
            e.pos,
            if e.pos >= 0 {
              [line_col(req.query, e.pos)]
            } else {
              []
            },
          )
        }
      }
    }
  }
}
