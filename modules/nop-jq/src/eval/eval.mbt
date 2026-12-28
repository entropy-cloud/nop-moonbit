/// nop-jq eval 包：流式生成器求值器（INV-Q4~Q7）。
/// eval(node, input, out) 按生成器语义向 out 追加 0n 个输出（comma/pipe/iterate/foreach 为生成源）；
/// 错误以 raise 传播，穿 pipe/reduce 直至被 `?`（抑制→无输出）或 `//`（取右臂）捕获。
/// Value 域 = nop-core @value.Value（VNull/VBool/VInt/VDec/VStr/VList/VMap），经 nop-serialization json 编解码出入。
/// 语义源 = 公开 jq 1.7.1 规范；上游 nop-tools/nop-jq JqExecutor/JqBuiltins 仅结构参照，零 Java 转写。

///|
/// 词法环境：变量帧 + 用户函数帧（自尾向首查找，后绑定遮蔽先绑定；
/// 函数 def 遮蔽同名内建——查找先查用户帧）。
priv struct Env {
  vars : Array[(String, @value.Value)]
  funcs : Array[(String, Int32, FuncDef)]
}

///|
/// 用户函数：参数为 call-by-name 过滤器（绑定 = 零元用户函数，携带调用点环境）
priv struct FuncDef {
  params : Array[String]
  body : @syntax.Node
  defenv : Array[Env] // 单元素 cell：递归 def 先入帧再回填
}

///|
fn env_bind_var(env : Env, name : String, v : @value.Value) -> Env {
  let vars = env.vars.copy()
  vars.push((name, v))
  Env::{ vars, funcs: env.funcs, }
}

///|
fn env_lookup_var(env : Env, name : String) -> @value.Value raise {
  let mut i = env.vars.length() - 1
  while i >= 0 {
    let (n, v) = env.vars[i]
    if n == name {
      return v
    }
    i = i - 1
  }
  raise @syntax.JqError::EUnknown(msg="$\{name} is not defined")
}

///|
fn env_lookup_func(env : Env, name : String, arity : Int32) -> FuncDef? {
  let mut i = env.funcs.length() - 1
  while i >= 0 {
    let (n, a, fd) = env.funcs[i]
    if n == name && a == arity {
      return Some(fd)
    }
    i = i - 1
  }
  None
}

///|
/// 真值 = 非 false 且非 null（jq 语义）
pub fn truthy(v : @value.Value) -> Bool {
  match v {
    @value.VNull => false
    @value.VBool(b) => b
    _ => true
  }
}

///|
/// jq 全序：null < false < true < numbers < strings < arrays < objects；
/// 数值跨 VInt/VDec 提升；对象先比有序键集再按序比值。
pub fn jq_cmp(a : @value.Value, b : @value.Value) -> Int32 {
  fn rank(v : @value.Value) -> Int32 {
    match v {
      @value.VNull => 0
      @value.VBool(b) => if b { 2 } else { 1 }
      @value.VInt(_) => 3
      @value.VDec(_) => 3
      @value.VStr(_) => 4
      @value.VList(_) => 5
      @value.VMap(_) => 6
    }
  }
  let (ra, rb) = (rank(a), rank(b))
  if ra != rb {
    return if ra < rb { -1 } else { 1 }
  }
  match (a, b) {
    (@value.VNull, @value.VNull) => 0
    (@value.VBool(x), @value.VBool(y)) =>
      if x == y {
        0
      } else if !x {
        -1
      } else {
        1
      }
    (_, _) =>
      match (@value.to_dec(a), @value.to_dec(b)) {
        (Some(x), Some(y)) => @value.dec_compare(x, y).to_int()
        (_, _) =>
          match (a, b) {
            (@value.VStr(x), @value.VStr(y)) => str_cmp(x, y)
            (@value.VList(x), @value.VList(y)) => {
              let n = if x.length() < y.length() {
                x.length()
              } else {
                y.length()
              }
              let mut i = 0
              while i < n {
                let c = jq_cmp(x[i], y[i])
                if c != 0 {
                  return c
                }
                i = i + 1
              }
              if x.length() < y.length() {
                -1
              } else if x.length() > y.length() {
                1
              } else {
                0
              }
            }
            (@value.VMap(x), @value.VMap(y)) => {
              let xk = sorted_keys(x)
              let yk = sorted_keys(y)
              let xkv : Array[@value.Value] = []
              for k in xk {
                xkv.push(@value.VStr(k))
              }
              let ykv : Array[@value.Value] = []
              for k in yk {
                ykv.push(@value.VStr(k))
              }
              let kc = jq_cmp(@value.VList(xkv), @value.VList(ykv))
              if kc != 0 {
                return kc
              }
              let mut i = 0
              while i < xk.length() {
                match (x.get(xk[i]), y.get(xk[i])) {
                  (Some(vx), Some(vy)) => {
                    let c = jq_cmp(vx, vy)
                    if c != 0 {
                      return c
                    }
                  }
                  (_, _) => return 0
                }
                i = i + 1
              }
              0
            }
            (_, _) => 0
          }
      }
  }
}

///|
/// 码元（codepoint）序字符串比较（String::compare 非纯字典序，自承载——jpath 先例）
fn str_cmp(a : String, b : String) -> Int32 {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  let mut i = 0
  while i < n {
    let ca = a.get_char(i).unwrap()
    let cb = b.get_char(i).unwrap()
    if ca != cb {
      return if ca.to_int() < cb.to_int() { -1 } else { 1 }
    }
    i = i + 1
  }
  if a.length() < b.length() {
    -1
  } else if a.length() > b.length() {
    1
  } else {
    0
  }
}

///|
fn sorted_keys(m : Map[String, @value.Value]) -> Array[String] {
  let ks : Array[String] = []
  for k, _v in m {
    ks.push(k)
  }
  // 插入排序码元序（不依赖 Array::sort_by 可用面）
  for i in 1..<ks.length() {
    let k = ks[i]
    let mut j = i - 1
    while j >= 0 && str_cmp(ks[j], k) > 0 {
      ks[j + 1] = ks[j]
      j = j - 1
    }
    ks[j + 1] = k
  }
  ks
}

///|
/// jq 深度相等：数值跨 VInt/VDec，结构递归
pub fn jq_eq(a : @value.Value, b : @value.Value) -> Bool {
  jq_cmp(a, b) == 0
}

///|
/// 索引：字符串键=对象字段（VNull→VNull，缺失→VNull）；数值键=数组下标（负端 size+i，越界→VNull）
fn do_index(srcv : @value.Value, key : @value.Value) -> @value.Value raise {
  match (srcv, key) {
    (@value.VNull, _) => @value.VNull
    (@value.VMap(m), @value.VStr(k)) =>
      match m.get(k) {
        Some(v) => v
        None => @value.VNull
      }
    (_, @value.VStr(k)) =>
      raise @syntax.JqError::ETypeMismatch(
        msg="Cannot index \{type_name(srcv)} with \"\{k}\"",
      )
    (_, _) => {
      let i = int_of_num(key)
      match srcv {
        @value.VList(xs) =>
          if i >= 0 && i < xs.length() {
            xs[i]
          } else if i < 0 && i + xs.length() >= 0 {
            xs[i + xs.length()]
          } else {
            @value.VNull
          }
        _ =>
          raise @syntax.JqError::ETypeMismatch(
            msg="Cannot index \{type_name(srcv)} with number",
          )
      }
    }
  }
}

///|
/// 类型名（jq `type` 面）
pub fn type_name(v : @value.Value) -> String {
  match v {
    @value.VNull => "null"
    @value.VBool(_) => "boolean"
    @value.VInt(_) | @value.VDec(_) => "number"
    @value.VStr(_) => "string"
    @value.VList(_) => "array"
    @value.VMap(_) => "object"
  }
}

///|
/// 数值 → Int（截断；VInt 直取）
fn int_of_num(v : @value.Value) -> Int32 raise {
  match v {
    @value.VInt(i) => i.to_int()
    @value.VDec(d) => {
      let mut u = d.unscaled
      let mut s = d.scale
      while s > 0 {
        u = u / 10
        s = s - 1
      }
      u.to_int()
    }
    _ => raise @syntax.JqError::ETypeMismatch(msg="expected a number")
  }
}

///|
/// 主体求值：输出追加进 out（生成器/回调承载，无语言级 generator）
fn eval(
  node : @syntax.Node,
  input : @value.Value,
  env~ : Env,
  out : Array[@value.Value],
) -> Unit raise {
  match node {
    @syntax.NIdentity => out.push(input)
    @syntax.NField(src, name) =>
      for v in eval_collect(src, input, env) {
        out.push(field_of(v, name))
      }
    @syntax.NIndex(src, idx) =>
      for v in eval_collect(src, input, env) {
        for k in eval_collect(idx, input, env) {
          out.push(do_index(v, k))
        }
      }
    @syntax.NIterate(src) =>
      for v in eval_collect(src, input, env) {
        match v {
          @value.VList(xs) =>
            for x in xs {
              out.push(x)
            }
          @value.VMap(m) =>
            for _k, val in m {
              out.push(val)
            }
          _ =>
            raise @syntax.JqError::ETypeMismatch(
              msg="Cannot iterate over \{type_name(v)}",
            )
        }
      }
    @syntax.NSlice(src, from, to) =>
      for v in eval_collect(src, input, env) {
        let fs : Array[@value.Value] = match from {
          Some(n) => eval_collect(n, input, env)
          None => [@value.VNull]
        }
        for f in fs {
          let ts : Array[@value.Value] = match to {
            Some(n) => eval_collect(n, input, env)
            None => [@value.VNull]
          }
          for t in ts {
            out.push(do_slice(v, f, t))
          }
        }
      }
    @syntax.NOptional(inner) => eval(inner, input, out, env~) catch { _ => () }
    @syntax.NComma(a, b) => {
      eval(a, input, out, env~)
      eval(b, input, out, env~)
    }
    @syntax.NPipe(a, b) =>
      for v in eval_collect(a, input, env) {
        eval(b, v, out, env~)
      }
    @syntax.NLiteral(v) => out.push(v)
    @syntax.NArray(inner) =>
      match inner {
        None => out.push(@value.VList([]))
        Some(n) => out.push(@value.VList(eval_collect(n, input, env)))
      }
    @syntax.NObject(entries) => eval_object(entries, 0, [], input, out, env~)
    @syntax.NBinop(op, a, b) =>
      for va in eval_collect(a, input, env) {
        for vb in eval_collect(b, input, env) {
          out.push(apply_binop(op, va, vb))
        }
      }
    // （比较运算由 apply_binop 内部 jq_cmp 分派）
    @syntax.NAnd(a, b) =>
      for va in eval_collect(a, input, env) {
        if !truthy(va) {
          out.push(@value.VBool(false))
        } else {
          for vb in eval_collect(b, input, env) {
            out.push(@value.VBool(truthy(vb)))
          }
        }
      }
    @syntax.NOr(a, b) =>
      for va in eval_collect(a, input, env) {
        if truthy(va) {
          out.push(@value.VBool(true))
        } else {
          for vb in eval_collect(b, input, env) {
            out.push(@value.VBool(truthy(vb)))
          }
        }
      }
    @syntax.NNeg(a) =>
      for va in eval_collect(a, input, env) {
        out.push(neg_value(va))
      }
    @syntax.NIf(branches, els) => eval_if(branches, 0, els, input, out, env~)
    @syntax.NAlt(a, b) => {
      let lefts : Array[@value.Value] = []
      eval(a, input, lefts, env~) catch {
        _ => ()
      }
      let valid : Array[@value.Value] = []
      for v in lefts {
        if truthy(v) {
          valid.push(v)
        }
      }
      if valid.length() > 0 {
        for v in valid {
          out.push(v)
        }
      } else {
        eval(b, input, out, env~)
      }
    }
    @syntax.NVar(name) => out.push(env_lookup_var(env, name))
    @syntax.NAsBind(src, name, body) =>
      for v in eval_collect(src, input, env) {
        let env2 = env_bind_var(env, name, v)
        eval(body, v, out, env=env2)
      }
    @syntax.NDef(name, params, body, rest) => {
      let fd = FuncDef::{ params: params.copy(), body, defenv: [env], }
      let funcs = env.funcs.copy()
      funcs.push((name, params.length().to_int(), fd))
      let env2 = Env::{ vars: env.vars, funcs, }
      fd.defenv[0] = env2
      eval(rest, input, out, env=env2)
    }
    @syntax.NReduce(src, v, init, update) =>
      for start in eval_collect(init, input, env) {
        let mut acc = start
        for x in eval_collect(src, input, env) {
          let env2 = env_bind_var(env, v, x)
          let tmp : Array[@value.Value] = []
          eval(update, acc, tmp, env=env2)
          acc = if tmp.length() > 0 {
            tmp[tmp.length() - 1]
          } else {
            @value.VNull
          }
        }
        out.push(acc)
      }
    @syntax.NForeach(src, v, init, update, extract) =>
      for start in eval_collect(init, input, env) {
        let mut acc = start
        for x in eval_collect(src, input, env) {
          let env2 = env_bind_var(env, v, x)
          let tmp : Array[@value.Value] = []
          eval(update, acc, tmp, env=env2)
          for o in tmp {
            match extract {
              Some(ex) => eval(ex, o, out, env=env2)
              None => out.push(o)
            }
          }
          acc = if tmp.length() > 0 {
            tmp[tmp.length() - 1]
          } else {
            @value.VNull
          }
        }
      }
    @syntax.NCall(name, args) => call(name, args, input, out, env~)
  }
}

///|
fn field_of(v : @value.Value, name : String) -> @value.Value raise {
  match v {
    @value.VNull => @value.VNull
    @value.VMap(m) =>
      match m.get(name) {
        Some(x) => x
        None => @value.VNull
      }
    _ =>
      raise @syntax.JqError::ETypeMismatch(
        msg="Cannot index \{type_name(v)} with \"\{name}\"",
      )
  }
}

///|
/// 切片：数组/字符串；负端 size+i；双端 clamp；from>to → 空；null 输入 → null
fn do_slice(
  v : @value.Value,
  from : @value.Value,
  to : @value.Value,
) -> @value.Value raise {
  match v {
    @value.VNull => @value.VNull
    @value.VList(xs) => {
      let len = xs.length()
      let f = slice_bound(from, len, from_end=true)
      let t = slice_bound(to, len, from_end=false)
      // from>to → 空（jq 语义，不反swap）
      let lo = f
      let hi = t
      let out : Array[@value.Value] = []
      let mut i = if lo < 0 { 0 } else { lo }
      let stop = if hi > len { len } else { hi }
      while i < stop {
        out.push(xs[i])
        i = i + 1
      }
      @value.VList(out)
    }
    @value.VStr(s) => {
      let len = s.length()
      let f = slice_bound(from, len, from_end=true)
      let t = slice_bound(to, len, from_end=false)
      let lo = f
      let hi = t
      let start = if lo < 0 { 0 } else { lo }
      let stop = if hi > len { len } else { hi }
      let sb = StringBuilder()
      let mut i = start
      while i < stop {
        sb.write_char(s.get_char(i).unwrap())
        i = i + 1
      }
      @value.VStr(sb.to_string())
    }
    _ =>
      raise @syntax.JqError::ETypeMismatch(msg="Cannot slice \{type_name(v)}")
  }
}

///|
fn slice_bound(v : @value.Value, len : Int32, from_end~ : Bool) -> Int32 raise {
  if is_vnull(v) {
    return if from_end { 0 } else { len }
  }
  let i = int_of_num(v)
  let j = if i < 0 { i + len } else { i }
  if j < 0 {
    0
  } else if j > len {
    len
  } else {
    j
  }
}

///|
fn eval_object(
  entries : Array[@syntax.ObjEntry],
  i : Int32,
  acc : Array[(String, @value.Value)],
  input : @value.Value,
  env~ : Env,
  out : Array[@value.Value],
) -> Unit raise {
  if i == entries.length() {
    let m : Map[String, @value.Value] = Map([])
    for kv in acc {
      m[kv.0] = kv.1
    }
    out.push(@value.VMap(m))
    return
  }
  match entries[i] {
    @syntax.OKey(k, v) =>
      for val in eval_collect(v, input, env) {
        let acc2 = acc.copy()
        acc2.push((k, val))
        eval_object(entries, i + 1, acc2, input, out, env~)
      }
    @syntax.OVar(name) => {
      let v = env_lookup_var(env, name)
      let acc2 = acc.copy()
      acc2.push((name, v))
      eval_object(entries, i + 1, acc2, input, out, env~)
    }
    @syntax.OExprKey(e, vo) =>
      for k in eval_collect(e, input, env) {
        match k {
          @value.VStr(ks) => {
            let vals : Array[@value.Value] = match vo {
              Some(n) => eval_collect(n, input, env)
              None => [k]
            }
            for val in vals {
              let acc2 = acc.copy()
              acc2.push((ks, val))
              eval_object(entries, i + 1, acc2, input, out, env~)
            }
          }
          _ =>
            raise @syntax.JqError::ETypeMismatch(
              msg="Object keys must be strings",
            )
        }
      }
  }
}

///|
fn eval_collect(
  n : @syntax.Node,
  input : @value.Value,
  env : Env,
) -> Array[@value.Value] raise {
  let out : Array[@value.Value] = []
  eval(n, input, out, env~)
  out
}

///|
/// 全输出收集便利面（eval 的 Seq[Value] 具象）
fn eval_all(
  node : @syntax.Node,
  input : @value.Value,
  env~ : Env = Env::{ vars: [], funcs: [], },
) -> Array[@value.Value] raise {
  let out : Array[@value.Value] = []
  eval(node, input, out, env~)
  out
}

///|
/// 文本入口：query 解析 + 输入 JSON 文本解码（空串 = null 输入）→ 全输出。
/// JSON 解码失败 → EUserError（保持 @syntax.JqError 单一错误面）。
pub fn run_query(
  query~ : String,
  input_text~ : String = "",
) -> Array[@value.Value] raise {
  let node = @syntax.parse(query)
  let input : @value.Value = if input_text == "" {
    @value.VNull
  } else {
    @json.value_from_json_text(text=input_text) catch {
      _ =>
        raise @syntax.JqError::EUserError(
          value=@value.VStr("input is not valid JSON"),
        )
    }
  }
  eval_all(node, input, env=Env::{ vars: [], funcs: [], })
}

///|
fn eval_if(
  branches : Array[(@syntax.Node, @syntax.Node)],
  i : Int32,
  els : @syntax.Node?,
  input : @value.Value,
  env~ : Env,
  out : Array[@value.Value],
) -> Unit raise {
  if i == branches.length() {
    match els {
      Some(n) => eval(n, input, out, env~)
      None => out.push(input) // else 缺省 = identity（jq 语义）
    }
    return
  }
  let (cond, then) = branches[i]
  for c in eval_collect(cond, input, env) {
    if truthy(c) {
      eval(then, input, out, env~)
    } else {
      eval_if(branches, i + 1, els, input, out, env~)
    }
  }
}
