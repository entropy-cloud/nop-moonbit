/// porting_verify/serialization — 07-porting-difficulties/nop-platform/07-serialization-and-resources.md §5
/// [V] 验证包：Value ↔ JSON 编解码往返 + 内存 VFS（mount/resolve/read + `..` 归一化 + 租户前缀）。

///|
/// 动态值模型（= Value enum 最小投影；VDec 精度语义属 WI8，此处不展开）
#derive(Debug)
pub(all) enum Value {
  VNull
  VBool(Bool)
  VInt(Int64)
  VStr(String)
  VList(Array[Value])
  VMap(Map[String, Value])
}

///|
/// Value → Json：整数走 repr 文本保真（INV-S1）
pub fn Value::to_json(self : Value) -> Json {
  match self {
    VNull => Json::null()
    VBool(b) => Json::boolean(b)
    VInt(i) => Json::number(i.to_double(), repr=i.to_string())
    VStr(s) => Json::string(s)
    VList(xs) => {
      let out : Array[Json] = []
      for x in xs {
        out.push(x.to_json())
      }
      Json::array(out)
    }
    VMap(m) => {
      let out : Map[String, Json] = Map([])
      for k, v in m {
        out[k] = v.to_json()
      }
      Json::object(out)
    }
  }
}

///|
/// 纯整数字符串 → Int64
fn int_from_repr(s : String) -> Int64? {
  if s.length() == 0 {
    return None
  }
  let body = if s[0] == '-' {
    let b = s[1:].to_owned()
    if b.length() == 0 {
      return None
    }
    b
  } else {
    s
  }
  let mut acc : Int64 = 0
  for i in 0..<body.length() {
    let c = match body.get_char(i) {
      Some(c) => c
      None => return None
    }
    if c < '0' || c > '9' {
      return None
    }
    acc = acc * 10L + (c.to_int() - '0'.to_int()).to_int64()
  }
  Some(if s[0] == '-' { -acc } else { acc })
}

///|
/// Json → Value：repr 精确还原；repr 缺失时整值 Double 回退 VInt，
/// 非整值 VStr 文本承载（损失显式）
pub fn value_from_json(j : Json) -> Value {
  match j {
    Json::Number(d, repr~) =>
      match repr {
        Some(r) =>
          match int_from_repr(r) {
            Some(i) => VInt(i)
            None =>
              if r.contains(".") || r.contains("e") || r.contains("E") {
                VStr(r)
              } else {
                VStr(r)
              }
          }
        None => {
          let i = d.to_int64()
          if d.abs() < 9007199254740992.0 && i.to_double() == d {
            VInt(i)
          } else {
            VStr(d.to_string())
          }
        }
      }
    Json::Null => VNull
    Json::True => VBool(true)
    Json::False => VBool(false)
    Json::String(s) => VStr(s)
    Json::Array(xs) => {
      let out : Array[Value] = []
      for x in xs {
        out.push(value_from_json(x))
      }
      VList(out)
    }
    Json::Object(m) => {
      let out : Map[String, Value] = Map([])
      for k, v in m {
        out[k] = value_from_json(v)
      }
      VMap(out)
    }
  }
}

///|
/// 编解码错误（suberror 显式化，对齐 WI6 契约）
#derive(Eq, Debug)
pub(all) suberror JsonCodecError {
  JsonDecodeFailed(String)
}

///|
pub fn value_from_json_text(text : String) -> Value raise JsonCodecError {
  let j = @json.parse(text, preserve_number_repr=true) catch {
    parse_error => raise JsonDecodeFailed(parse_error.to_string())
  }
  value_from_json(j)
}

///|
/// JSON 文本 → Value → JSON 文本 完整往返
pub fn json_round_trip(text : String) -> String raise Error {
  value_from_json_text(text).to_json().stringify()
}

///|
/// VFS 错误（路径语义违规显式分类）
#derive(Eq, Debug)
pub(all) suberror VfsError {
  VfsBadPath(String)
  VfsNotFound(String)
  VfsIsMount(String)
}

///|
/// 路径归一化纯函数：/ 前缀、解 . 与 ..、压缩重复分隔符；.. 越出根 = 显式错误（INV-R1）
pub fn normalize_path(path : String) -> String raise VfsError {
  if path.length() == 0 || path[0] != '/' {
    raise VfsBadPath(path)
  }
  let parts : Array[String] = []
  for seg in path.split("/") {
    if seg == "" || seg == "." {
      continue
    }
    if seg == ".." {
      if parts.length() == 0 {
        raise VfsBadPath(path) // .. 越出根
      }
      let _ = parts.pop()
      continue
    }
    parts.push(seg.to_owned())
  }
  if parts.length() == 0 {
    return "/"
  }
  "/" + parts.join("/")
}

///|
/// 内存分层 VFS：mount 写入（覆盖写允许）；read 直查命中 → 否则归一化重试
pub struct InMemoryVfs {
  files : Map[String, String]
}

///|
pub fn InMemoryVfs::new() -> InMemoryVfs {
  { files: Map([]), }
}

///|
pub fn InMemoryVfs::mount(
  self : InMemoryVfs,
  path : String,
  content : String,
) -> Unit raise VfsError {
  let p = normalize_path(path)
  if p == "/" {
    raise VfsIsMount(p)
  }
  self.files[p] = content
}

///|
pub fn InMemoryVfs::read(
  self : InMemoryVfs,
  path : String,
) -> String raise VfsError {
  match self.files.get(path) {
    Some(content) => return content
    None => ()
  }
  let p = normalize_path(path)
  match self.files.get(p) {
    Some(content) => content
    None => raise VfsNotFound(p)
  }
}

///|
/// 租户显式前缀（INV-R3，对应 ResourceTenantManager ThreadLocal 的显式化裁决）
pub fn tenant_path(tenant_id : String, path : String) -> String raise VfsError {
  "/tenant:" + tenant_id + normalize_path(path)
}

///|
test "基础往返：嵌套 map/list/中文/emoji" {
  let text = "{\"a\":{\"b\":[1,\"二\",\"😀\"]},\"c\":null,\"d\":true}"
  assert_eq(json_round_trip(text) catch { _ => "" }, text)
}

///|
test "100 组样例往返恒等（INV-S1）" {
  for i in 0..<100 {
    let text = "{\"i\":\{i},\"s\":\"v\{i}\"}"
    let out = json_round_trip(text) catch { _ => "" }
    assert_eq(out, text)
  }
}

///|
test "Int64 > 2^32 精度保真" {
  let big : Int64 = 9007199254740993L // 2^53 + 1
  let v : Value = VInt(big)
  let out = v.to_json().stringify()
  assert_true(out.contains("9007199254740993"))
  // 从文本还原仍是精确整数
  match value_from_json_text("{\"n\":9007199254740993}") {
    VMap(m) =>
      match m.get("n") {
        Some(VInt(i)) => assert_eq(i, 9007199254740993L)
        _ => fail("expected VInt")
      }
    _ => fail("expected map")
  }
}

///|
test "非整数值显式降级 VStr" {
  match value_from_json_text("{\"x\":1.5}") {
    VMap(m) =>
      match m.get("x") {
        Some(VStr(t)) => assert_eq(t, "1.5")
        _ => fail("expected VStr")
      }
    _ => fail("expected map")
  }
}

///|
test "解码错误显式化" {
  let outcome : Result[Value, Error] = Ok(value_from_json_text("{oops}")) catch {
    e => Err(e)
  }
  assert_true(
    match outcome {
      Err(JsonCodecError::JsonDecodeFailed(_)) => true
      _ => false
    },
  )
}

///|
test "路径归一化：`.`/`..`/重复分隔符" {
  assert_eq(normalize_path("/a/./b//c") catch { _ => "" }, "/a/b/c")
  assert_eq(normalize_path("/a/b/../c") catch { _ => "" }, "/a/c")
  assert_eq(normalize_path("/") catch { _ => "" }, "/")
  let outcome : Result[String, Error] = Ok(normalize_path("/a/../../b")) catch {
    e => Err(e)
  }
  assert_true(
    match outcome {
      Err(VfsError::VfsBadPath(_)) => true
      _ => false
    },
  )
  let rel : Result[String, Error] = Ok(normalize_path("a/b")) catch {
    e => Err(e)
  }
  assert_true(rel is Err(_))
}

///|
test "mount/read 直查 + 归一化重试 + 覆盖写" {
  let vfs = InMemoryVfs::new()
  vfs.mount("/app/x.json", "{\"v\":1}") catch {
    _ => fail("unexpected")
  }
  assert_eq(vfs.read("/app/x.json") catch { _ => "" }, "{\"v\":1}")
  // 归一化重试：非规范路径直查未命中，归一化后命中
  assert_eq(vfs.read("/app/./x.json") catch { _ => "" }, "{\"v\":1}")
  // 覆盖写
  vfs.mount("/app/x.json", "{\"v\":2}") catch {
    _ => fail("unexpected")
  }
  assert_eq(vfs.read("/app/x.json") catch { _ => "" }, "{\"v\":2}")
}

///|
test "租户前缀隔离：t1/t2/global 互不串扰" {
  let vfs = InMemoryVfs::new()
  vfs.mount(tenant_path("t1", "/cfg/app.json") catch { _ => "/x" }, "t1-data") catch {
    _ => fail("unexpected")
  }
  vfs.mount(tenant_path("t2", "/cfg/app.json") catch { _ => "/x" }, "t2-data") catch {
    _ => fail("unexpected")
  }
  vfs.mount("/cfg/app.json", "global-data") catch {
    _ => fail("unexpected")
  }
  assert_eq(
    vfs.read(tenant_path("t1", "/cfg/app.json") catch { _ => "/x" }) catch {
      _ => ""
    },
    "t1-data",
  )
  assert_eq(
    vfs.read(tenant_path("t2", "/cfg/app.json") catch { _ => "/x" }) catch {
      _ => ""
    },
    "t2-data",
  )
  assert_eq(vfs.read("/cfg/app.json") catch { _ => "" }, "global-data")
}

///|
test "VFS 错误结构化判别" {
  let vfs = InMemoryVfs::new()
  let nf : Result[String, Error] = Ok(vfs.read("/nope")) catch { e => Err(e) }
  assert_true(
    match nf {
      Err(VfsError::VfsNotFound(p)) => p == "/nope"
      _ => false
    },
  )
  let bad : Result[String, Error] = Ok(vfs.read("no-slash")) catch {
    e => Err(e)
  }
  assert_true(
    match bad {
      Err(VfsError::VfsBadPath(_)) => true
      _ => false
    },
  )
  let is_mount : Result[Unit, Error] = Ok(vfs.mount("/", "x")) catch {
    e => Err(e)
  }
  assert_true(
    match is_mount {
      Err(VfsError::VfsIsMount(_)) => true
      _ => false
    },
  )
}
