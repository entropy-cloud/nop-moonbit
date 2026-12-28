/// nop-rpc/core 测试矩阵（wbtest 白盒，共享包作用域）。
///
/// 覆盖：stub 服务 round-trip（INV-R1）/ invoker 解析序·委托·未知（INV-R2）/
/// /px/ split 矩阵（INV-R3）/ 白名单语义四向 + 无通配符语义（INV-R4）/
/// op 形校验（INV-R5）/ headers 捕获过滤 + 传播/排除常量集（INV-R6）/ 错误路径。

///|
/// 错误捕获助手（nop-auth catch_auth 先例形；fn 字面量 raise 需显式返回型标注）。
fn[T] catch_rpc(f : () -> T raise RpcError) -> RpcError? {
  let captured : Array[RpcError] = []
  try {
    let _ = f()
  } catch {
    e => captured.push(e)
  } noraise {
    _ => ()
  }
  match captured {
    [e, ..] => Some(e)
    [] => None
  }
}

///|
/// 测试桩服务：记录最近一次调用参数，按注入行为应答。
struct StubService {
  mut last_op : String
  mut last_req : Bytes
  behavior : (String, Bytes) -> Bytes raise RpcError
}

///|
fn StubService::new(
  behavior : (String, Bytes) -> Bytes raise RpcError,
) -> StubService {
  { last_op: "", last_req: b"", behavior, }
}

///|
impl RpcService for StubService with fn call(self, op : String, req : Bytes) -> Bytes raise {
  self.last_op = op
  self.last_req = req
  (self.behavior)(op, req)
}

///|
test "stub service round-trip：invoker 委托 service.call 并取回 Bytes（INV-R1/R2）" {
  let invoker = RpcInvoker::new()
  let stub = StubService::new(fn(op, _req) {
    let _ = op
    b"ok"
  })
  invoker.register_service("nop-auth-service", (stub : &RpcService))
  let out = invoker.invoke(
    "nop-auth-service", "NopAuthUser__findPage", b"\x01\x02",
  )
  assert_eq(out, b"ok")
  assert_eq(stub.last_op, "NopAuthUser__findPage")
}

///|
test "invoker delegate：op/req 原样传递到 service（INV-R2 委托面）" {
  let invoker = RpcInvoker::new()
  let stub = StubService::new(fn(_, req) { req })
  invoker.register_service("svc", (stub : &RpcService))
  let _ = invoker.invoke("svc", "Obj__method", b"payload")
  assert_eq(stub.last_req, b"payload")
  assert_eq(stub.last_op, "Obj__method")
}

///|
test "invoker unknown service：未登记名 → EUnknownService（INV-R2 名字级解析）" {
  let invoker = RpcInvoker::new()
  let stub = StubService::new(fn(_, req) { req })
  invoker.register_service("svc", (stub : &RpcService))
  assert_eq(
    catch_rpc(fn() -> Bytes raise RpcError {
      invoker.invoke("no-such", "Obj__method", b"")
    }),
    Some(EUnknownService("no-such")),
  )
}

///|
test "invoker invalid op：缺 __ 或空段 → EInvalidOpName（INV-R2 形校验先行）" {
  let invoker = RpcInvoker::new()
  let stub = StubService::new(fn(_, req) { req })
  invoker.register_service("svc", (stub : &RpcService))
  assert_eq(
    catch_rpc(fn() -> Bytes raise RpcError {
      invoker.invoke("svc", "findPage", b"")
    }),
    Some(EInvalidOpName("findPage")),
  )
  assert_eq(
    catch_rpc(fn() -> Bytes raise RpcError {
      invoker.invoke("svc", "Obj__", b"")
    }),
    Some(EInvalidOpName("Obj__")),
  )
  assert_eq(
    catch_rpc(fn() -> Bytes raise RpcError {
      invoker.invoke("svc", "__method", b"")
    }),
    Some(EInvalidOpName("__method")),
  )
}

///|
test "invoker error 透传：service 内 raise 沿链上行不吞（INV-R2）" {
  let invoker = RpcInvoker::new()
  let stub = StubService::new(fn(_, _req) -> Bytes raise RpcError {
    raise EUnknown("boom")
  })
  invoker.register_service("svc", (stub : &RpcService))
  assert_eq(
    catch_rpc(fn() -> Bytes raise RpcError {
      invoker.invoke("svc", "Obj__m", b"")
    }),
    Some(EUnknown("boom")),
  )
}

///|
test "registry：service_names 观测面（发现路由注册表）" {
  let invoker = RpcInvoker::new()
  let stub = StubService::new(fn(_, req) { req })
  invoker.register_service("svc-b", (stub : &RpcService))
  invoker.register_service("svc-a", (stub : &RpcService))
  let names = invoker.service_names()
  names.sort()
  assert_eq(names, ["svc-a", "svc-b"])
}

///|
test "/px/ split valid：组合路径拆解（INV-R3）" {
  assert_eq(
    split_pxy_path("/px/nop-auth-service/NopAuthUser__findPage"),
    ("nop-auth-service", "NopAuthUser__findPage"),
  )
}

///|
test "/px/ split 畸形矩阵：缺前缀/段数≠2/空段 → EBadPxyPath（INV-R3）" {
  assert_eq(
    catch_rpc(fn() -> (String, String) raise RpcError {
      split_pxy_path("/api/svc/Op__m")
    }),
    Some(EBadPxyPath("/api/svc/Op__m")),
  )
  assert_eq(
    catch_rpc(fn() -> (String, String) raise RpcError {
      split_pxy_path("/px/only-service")
    }),
    Some(EBadPxyPath("/px/only-service")),
  )
  assert_eq(
    catch_rpc(fn() -> (String, String) raise RpcError {
      split_pxy_path("/px/a/b/c")
    }),
    Some(EBadPxyPath("/px/a/b/c")),
  )
  assert_eq(
    catch_rpc(fn() -> (String, String) raise RpcError {
      split_pxy_path("/px//Op__m")
    }),
    Some(EBadPxyPath("/px//Op__m")),
  )
  assert_eq(
    catch_rpc(fn() -> (String, String) raise RpcError {
      split_pxy_path("/px/svc/")
    }),
    Some(EBadPxyPath("/px/svc/")),
  )
  assert_eq(
    catch_rpc(fn() -> (String, String) raise RpcError { split_pxy_path("/px/") }),
    Some(EBadPxyPath("/px/")),
  )
}

///|
test "白名单语义：空表=deny-all / 裸 *=allow-all / 精确项 / 非成员拒绝（INV-R4）" {
  assert_eq(validate_service_name("svc", []), false)
  assert_eq(validate_service_name("anything", ["*"]), true)
  assert_eq(validate_service_name("svc-a", ["svc-a", "svc-b"]), true)
  assert_eq(validate_service_name("svc-c", ["svc-a", "svc-b"]), false)
}

///|
test "白名单无通配符语义：'svc-*' 不前缀匹配、'a*b' 不子串匹配（INV-R4 上游非 matchSimplePattern）" {
  assert_eq(validate_service_name("svc-anything", ["svc-*"]), false)
  assert_eq(validate_service_name("axb", ["a*b"]), false)
  assert_eq(validate_service_name("svc-*", ["svc-*"]), true)
}

///|
test "op 形校验：合法 {bizObj}__{method} / 缺 __ / 空段 / 多段 __（INV-R5）" {
  assert_eq(validate_op_name("NopAuthUser__findPage"), true)
  assert_eq(validate_op_name("findPage"), false)
  assert_eq(validate_op_name("NopAuthUser__"), false)
  assert_eq(validate_op_name("__findPage"), false)
  assert_eq(validate_op_name("A__B__C"), false)
}

///|
test "headers 捕获过滤：四排除名单滤除、其余原样保留（INV-R6 捕获链）" {
  let all : Map[String, String] = {
    "connection": "keep-alive",
    "accept": "*/*",
    "accept-encoding": "gzip",
    "content-length": "42",
    "authorization": "Bearer t0",
    "x-access-token": "tok",
    "cookie": "c=1",
  }
  let headers = capture_headers(all)
  assert_eq(headers.get("connection"), None)
  assert_eq(headers.get("accept"), None)
  assert_eq(headers.get("accept-encoding"), None)
  assert_eq(headers.get("content-length"), None)
  assert_eq(headers.get("authorization"), Some("Bearer t0"))
  assert_eq(headers.get("x-access-token"), Some("tok"))
  assert_eq(headers.get("cookie"), Some("c=1"))
  let names = headers.names()
  assert_eq(names.length(), 3)
  assert_eq(names.contains("authorization"), true)
  assert_eq(names.contains("x-access-token"), true)
  assert_eq(names.contains("cookie"), true)
}

///|
test "传播头默认常量集：nop-svc-route/nop-tags/nop-client-addr 逐字（INV-R6 ApiConfigs 默认值）" {
  let headers = propagate_headers()
  assert_eq(headers.length(), 3)
  assert_eq(headers[0], "nop-svc-route")
  assert_eq(headers[1], "nop-tags")
  assert_eq(headers[2], "nop-client-addr")
}

///|
test "排除名单常量集：connection/accept/accept-encoding/content-length 逐字（INV-R6 捕获链排除集）" {
  let excluded = excluded_capture_headers()
  assert_eq(excluded.length(), 4)
  assert_eq(excluded[0], "connection")
  assert_eq(excluded[1], "accept")
  assert_eq(excluded[2], "accept-encoding")
  assert_eq(excluded[3], "content-length")
}

///|
test "RpcHeaders 载体面：set/get/names 与空捕获（INV-R6）" {
  let headers = RpcHeaders::new()
  assert_eq(headers.get("k"), None)
  headers.set("k", "v")
  assert_eq(headers.get("k"), Some("v"))
  assert_eq(capture_headers({}).names(), [])
}

///|
test "错误面构造：EInvalidServiceName / EUnknown 兜底变体可达（错误面封闭性）" {
  let a : RpcError = EInvalidServiceName("svc")
  let b : RpcError = EUnknown("fallback")
  assert_eq(a, EInvalidServiceName("svc"))
  assert_eq(b, EUnknown("fallback"))
}
