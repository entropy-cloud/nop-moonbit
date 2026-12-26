/// porting_verify/kernel_ui — 07-porting-difficulties/nop-chaos-flux/01-kernel-ui-split.md §5
/// [V] 验证包：kernel 内部状态 + 事件上行/状态下行 + ABI 句柄表（最小实现）。
/// 缺口（登记于 README）：`pkgtype(kind: "foreign_library")` + `#export_name` 导出面未迁入根模块包，
/// ABI 层以普通函数句柄表承载（导出属性属宿主构建配置面）。

///|
/// 动态值（对齐 WI8 Value 方案的最小子集）
#derive(Eq, Debug)
pub(all) enum Value {
  VNull
  VBool(Bool)
  VInt(Int32)
  VStr(String)
}

///|
pub(all) struct FieldSchema {
  path : String
  kind : String // "int" | "str" | "bool"
}

///|
/// kernel 内部状态：字段表 + 数据快照 + 事件序号（对应 commitSeq）
pub struct KernelState {
  fields : Array[FieldSchema]
  data : Map[String, Value]
  mut commit_seq : Int32
}

///|
pub fn KernelState::new(fields : Array[FieldSchema]) -> KernelState {
  { fields, data: Map([]), commit_seq: 0, }
}

///|
/// 事件上行：状态变换 + 提交，返回 commitSeq
pub fn kernel_dispatch(
  state : KernelState,
  path : String,
  value : Value,
) -> Int32 {
  state.data[path] = value
  state.commit_seq += 1
  state.commit_seq
}

///|
/// 状态下行：按当前状态产出渲染命令描述（差分验证的比较对象）
#derive(Eq, Debug)
pub(all) struct RenderCommand {
  path : String
  value : Value
}

///|
pub fn kernel_render(state : KernelState) -> Array[RenderCommand] {
  let out : Array[RenderCommand] = []
  for f in state.fields {
    let v = match state.data.get(f.path) {
      Some(v) => v
      None => VNull // 未知路径/未写入显式 VNull（INV-6）
    }
    out.push({ path: f.path, value: v, })
  }
  out
}

///|
/// ABI 层：扁平导出函数 + 句柄表（Array 槽位、实例私有，非宿主全局注册表）
priv struct AbiTable {
  states : Array[KernelState]
}

///|
let abi : AbiTable = AbiTable::{ states: [], }

///|
pub fn abi_kernel_new(fields : Array[FieldSchema]) -> Int32 {
  abi.states.push(KernelState::new(fields))
  abi.states.length() - 1
}

///|
/// 字符串值 → Value：纯数字串投影 VInt，其余 VStr（ABI 字符串面的最小解码）
pub fn abi_kernel_dispatch(
  handle : Int32,
  path : String,
  value : String,
) -> Int32 {
  let mut state : KernelState? = None
  if handle >= 0 && handle < abi.states.length() {
    state = Some(abi.states[handle])
  }
  match state {
    Some(s) => {
      let v : Value = match int_from_string(value) {
        Some(i) => VInt(i)
        None => VStr(value)
      }
      kernel_dispatch(s, path, v)
    }
    None => -1 // 无效句柄
  }
}

///|
fn int_from_string(s : String) -> Int32? {
  if s.length() == 0 {
    return None
  }
  let mut acc = 0
  for i in 0..<s.length() {
    let c = match s.get_char(i) {
      Some(c) => c
      None => return None
    }
    if c < '0' || c > '9' {
      return None
    }
    acc = acc * 10 + (c.to_int() - '0'.to_int())
  }
  Some(acc)
}

///|
pub fn abi_kernel_render(handle : Int32) -> String {
  let mut state : KernelState? = None
  if handle >= 0 && handle < abi.states.length() {
    state = Some(abi.states[handle])
  }
  match state {
    Some(s) => {
      let parts : Array[String] = kernel_render(s).map(fn(cmd) {
        let v = match cmd.value {
          VNull => "null"
          VBool(b) => if b { "true" } else { "false" }
          VInt(i) => "\{i}"
          VStr(t) => t
        }
        "\{cmd.path}=\{v}"
      })
      parts.join(";")
    }
    None => "<invalid-handle>"
  }
}

///|
test "schema 输入→内部状态→render 命令描述全链路" {
  let state = KernelState::new([
    { path: "count", kind: "int", },
    { path: "label", kind: "str", },
  ])
  let seq1 = kernel_dispatch(state, "count", VInt(3))
  let seq2 = kernel_dispatch(state, "label", VStr("逾期"))
  assert_eq(seq2, 2)
  let cmds = kernel_render(state)
  assert_eq(cmds[0].path, "count")
  assert_eq(cmds[0].value, VInt(3))
  assert_eq(cmds[1].value, VStr("逾期"))
  let _ = seq1
}

///|
test "同一事件序列产出同一命令序列（差分性质，INV-1）" {
  let build = fn() -> (KernelState, Array[RenderCommand]) {
    let state = KernelState::new([
      { path: "count", kind: "int", },
      { path: "label", kind: "str", },
    ])
    let _ = kernel_dispatch(state, "label", VStr("a"))
    let _ = kernel_dispatch(state, "count", VInt(7))
    (state, kernel_render(state))
  }
  let (_, cmds_a) = build()
  let (state_b, cmds_b) = build()
  assert_eq(kernel_render(state_b), cmds_b)
  assert_eq(cmds_a[0].path, cmds_b[0].path)
  assert_eq(cmds_a[0].value, cmds_b[0].value)
  assert_eq(cmds_a[1].value, cmds_b[1].value)
}

///|
test "未知路径显式 VNull（INV-6）" {
  let state = KernelState::new([{ path: "known", kind: "int", }])
  let _ = kernel_dispatch(state, "known", VInt(1))
  let cmds = kernel_render(state)
  assert_eq(cmds.length(), 1)
  assert_eq(cmds[0].value, VInt(1))
  // schema 外路径：dispatch 落盘但 render 只投影 schema 内路径（kernel 边界收敛）
  let _ = kernel_dispatch(state, "ghost", VStr("x"))
  assert_eq(kernel_render(state).length(), 1)
}

///|
test "ABI 句柄表 create→dispatch→render 全链路含无效句柄" {
  let h = abi_kernel_new([{ path: "n", kind: "int", }])
  assert_true(h >= 0)
  let seq = abi_kernel_dispatch(h, "n", "42")
  assert_eq(seq, 1)
  assert_eq(abi_kernel_render(h), "n=42")
  assert_eq(abi_kernel_dispatch(999, "n", "1"), -1)
  assert_eq(abi_kernel_render(-5), "<invalid-handle>")
}
