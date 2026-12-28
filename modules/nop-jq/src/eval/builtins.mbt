/// nop-jq eval 包：封闭内建集（28 名，WI4 复审订正）+ 运算语义面（INV-Q5~Q7）。
/// 内建封闭集：select/map/length/keys/keys_unsorted/values/type/has/empty/error/not/
/// first/last/tostring/tonumber/add/join/contains/startswith/endswith/ltrimstr/rtrimstr/
/// tojson/fromjson/range/floor/ceil/fabs（error 0-1、first/last 0-1、range 1-2）。
/// 未列入 = 显式降级（module README 降级表）。

///|
/// 函数调用：先查用户 def 帧（遮蔽内建），再查封闭内建表，未知 → EUnknownBuiltin
fn call(
  name : String,
  args : Array[@syntax.Node],
  input : @value.Value,
  env~ : Env,
  out : Array[@value.Value],
) -> Unit raise {
  match env_lookup_func(env, name, args.length().to_int()) {
    Some(fd) => {
      let callenv = env
      let base = fd.defenv[0]
      let funcs = base.funcs.copy()
      for i in 0..<fd.params.length() {
        // call-by-name：参数过滤器携带调用点环境，绑定为零元用户函数
        funcs.push(
          (
            fd.params[i],
            0,
            FuncDef::{ params: [], body: args[i], defenv: [callenv], },
          ),
        )
      }
      let env2 = Env::{ vars: base.vars, funcs, }
      eval(fd.body, input, env=env2, out)
    }
    None => call_builtin(name, args, input, env~, out)
  }
}

///|
/// 内建分派（封闭集；arity 不符 → EArity）
fn call_builtin(
  name : String,
  args : Array[@syntax.Node],
  input : @value.Value,
  env~ : Env,
  out : Array[@value.Value],
) -> Unit raise {
  let arity = args.length()
  match (name, arity) {
    ("empty", 0) => ()
    ("error", 0) => raise @syntax.JqError::EUserError(value=input)
    ("error", 1) =>
      for m in eval_collect(args[0], input, env) {
        raise @syntax.JqError::EUserError(value=m)
      }
    ("not", 0) => out.push(@value.VBool(!truthy(input)))
    ("type", 0) => out.push(@value.VStr(type_name(input)))
    ("length", 0) => out.push(length_value(input))
    ("utf8bytelength", _) =>
      builtin_fail(name="utf8bytelength", reason="degraded (closed grammar)")
    ("keys", 0) => out.push(keys_value(input, sorted=true))
    ("keys_unsorted", 0) => out.push(keys_value(input, sorted=false))
    ("values", 0) =>
      // jq: values = select(. != null)
      if !is_vnull(input) {
        out.push(input)
      }
    ("has", 1) =>
      for k in eval_collect(args[0], input, env) {
        out.push(@value.VBool(has_key(input, k)))
      }
    ("select", 1) =>
      for c in eval_collect(args[0], input, env) {
        if truthy(c) {
          out.push(input)
        }
      }
    ("map", 1) => {
      let xs = require_array(input)
      let acc : Array[@value.Value] = []
      for x in xs {
        eval(args[0], x, env~, acc)
      }
      out.push(@value.VList(acc))
    }
    ("first", 0) => out.push(do_index(input, @value.VInt(0)))
    ("last", 0) => out.push(do_index(input, @value.VInt(-1)))
    ("first", 1) => {
      let vs = eval_collect(args[0], input, env)
      if vs.length() > 0 {
        out.push(vs[0])
      }
    }
    ("last", 1) => {
      let vs = eval_collect(args[0], input, env)
      if vs.length() > 0 {
        out.push(vs[vs.length() - 1])
      }
    }
    ("tostring", 0) => out.push(@value.VStr(value_to_string(input)))
    ("tonumber", 0) => out.push(tonumber_value(input))
    ("add", 0) => out.push(add_all(input))
    ("join", 1) =>
      for sep in eval_collect(args[0], input, env) {
        out.push(join_value(input, sep))
      }
    ("contains", 1) =>
      for b in eval_collect(args[0], input, env) {
        out.push(@value.VBool(contains_value(input, b)))
      }
    ("startswith", 1) =>
      for p in eval_collect(args[0], input, env) {
        out.push(@value.VBool(str_pred(input, p, kind="startswith")))
      }
    ("endswith", 1) =>
      for p in eval_collect(args[0], input, env) {
        out.push(@value.VBool(str_pred(input, p, kind="endswith")))
      }
    ("ltrimstr", 1) =>
      for p in eval_collect(args[0], input, env) {
        out.push(trim_str(input, p, left=true))
      }
    ("rtrimstr", 1) =>
      for p in eval_collect(args[0], input, env) {
        out.push(trim_str(input, p, left=false))
      }
    ("tojson", 0) => out.push(@value.VStr(input.to_json().stringify()))
    ("fromjson", 0) => out.push(fromjson_value(input))
    ("range", 1) => {
      let hi = single_out(args[0], input, env)
      emit_range(@value.VInt(0), hi, out)
    }
    ("range", 2) => {
      let lo = single_out(args[0], input, env)
      let hi = single_out(args[1], input, env)
      emit_range(lo, hi, out)
    }
    ("floor", 0) => out.push(round_num(input, floor=true))
    ("ceil", 0) => out.push(round_num(input, floor=false))
    ("fabs", 0) => out.push(fabs_value(input))
    (_, _) =>
      if is_builtin_name(name) {
        raise @syntax.JqError::EArity(name~, got=arity.to_int())
      } else {
        raise @syntax.JqError::EUnknownBuiltin(name~)
      }
  }
}

///|
/// 内建封闭集 28 名（error 0-1、first/last 0-1、range 1-2；未入集 = EUnknownBuiltin）
fn is_builtin_name(name : String) -> Bool {
  match name {
    "select"
    | "map"
    | "length"
    | "keys"
    | "keys_unsorted"
    | "values"
    | "type"
    | "has"
    | "empty"
    | "error"
    | "not"
    | "first"
    | "last"
    | "tostring"
    | "tonumber"
    | "add"
    | "join"
    | "contains"
    | "startswith"
    | "endswith"
    | "ltrimstr"
    | "rtrimstr"
    | "tojson"
    | "fromjson"
    | "range"
    | "floor"
    | "ceil"
    | "fabs" => true
    _ => false
  }
}

///|
fn single_out(
  n : @syntax.Node,
  input : @value.Value,
  env : Env,
) -> @value.Value raise {
  let vs = eval_collect(n, input, env)
  if vs.length() > 0 {
    vs[0]
  } else {
    @value.VNull
  }
}

///|
fn builtin_fail(name~ : String, reason~ : String) -> Unit raise {
  raise @syntax.JqError::EUnknownBuiltin(name="\{name} \{reason}")
}

///|
fn require_array(v : @value.Value) -> Array[@value.Value] raise {
  match v {
    @value.VList(xs) => xs
    _ =>
      raise @syntax.JqError::ETypeMismatch(
        msg="Cannot iterate over \{type_name(v)}",
      )
  }
}

///|
/// length：str=字符数、array/object=元素数、null=0、number=绝对值（jq 语义）；boolean 报错
fn length_value(v : @value.Value) -> @value.Value raise {
  match v {
    @value.VNull => @value.VInt(0)
    @value.VBool(_) =>
      raise @syntax.JqError::ETypeMismatch(msg="boolean has no length")
    @value.VInt(i) => @value.VInt(if i < 0 { -i } else { i })
    @value.VDec(d) =>
      @value.VDec(@value.Dec::{
        unscaled: if d.unscaled < 0 {
          -d.unscaled
        } else {
          d.unscaled
        },
        scale: d.scale,
      })
    @value.VStr(s) => @value.VInt(s.length().to_int64())
    @value.VList(xs) => @value.VInt(xs.length().to_int64())
    @value.VMap(m) => @value.VInt(m.length().to_int64())
  }
}

///|
/// keys：对象=键集（sorted=码元序 / unsorted=Map 迭代序）、数组=下标序列
fn keys_value(v : @value.Value, sorted~ : Bool) -> @value.Value raise {
  match v {
    @value.VMap(m) => {
      let keys : Array[String] = []
      for k, _val in m {
        keys.push(k)
      }
      if sorted {
        // 码元序（jq 语义）
        for i in 1..<keys.length() {
          let k = keys[i]
          let mut j = i - 1
          while j >= 0 && str_cmp(keys[j], k) > 0 {
            keys[j + 1] = keys[j]
            j = j - 1
          }
          keys[j + 1] = k
        }
      }
      let ks : Array[@value.Value] = []
      for k in keys {
        ks.push(@value.VStr(k))
      }
      @value.VList(ks)
    }
    @value.VList(xs) => {
      let idx : Array[@value.Value] = []
      for i in 0..<xs.length() {
        idx.push(@value.VInt(i.to_int64()))
      }
      @value.VList(idx)
    }
    _ => raise @syntax.JqError::ETypeMismatch(msg="\{type_name(v)} has no keys")
  }
}

///|
fn has_key(v : @value.Value, k : @value.Value) -> Bool raise {
  match (v, k) {
    (@value.VMap(m), @value.VStr(key)) => m.get(key) is Some(_)
    (@value.VList(xs), @value.VInt(i)) => i >= 0 && i < xs.length().to_int64()
    (_, _) =>
      raise @syntax.JqError::ETypeMismatch(
        msg="has() requires object/string or array/number",
      )
  }
}

///|
fn is_vnull(v : @value.Value) -> Bool {
  match v {
    @value.VNull => true
    _ => false
  }
}

///|
fn value_to_string(v : @value.Value) -> String {
  match v {
    @value.VStr(s) => s
    _ => v.to_json().stringify()
  }
}

///|
fn tonumber_value(v : @value.Value) -> @value.Value raise {
  match v {
    @value.VInt(_) | @value.VDec(_) => v
    @value.VStr(s) =>
      match parse_number_text(s) {
        Some(n) => n
        None =>
          raise @syntax.JqError::EUserError(
            value=@value.VStr("Cannot be parsed as a number"),
          )
      }
    _ =>
      raise @syntax.JqError::ETypeMismatch(
        msg="\{type_name(v)} cannot be parsed as a number",
      )
  }
}

///|
/// 数字文本 → VInt/VDec（整数走 VInt；其余定点 VDec；指数展开）
fn parse_number_text(s : String) -> @value.Value? {
  let trimmed = trim_spaces(s)
  if trimmed.length() == 0 {
    return None
  }
  let mant = StringBuilder()
  let mut i = 0
  let mut neg = false
  let first = trimmed.get_char(0).unwrap()
  if first == '-' || first == '+' {
    neg = first == '-'
    i = 1
  }
  let mut exp = 0
  let mut ok = false
  let mut dot = false
  while i < trimmed.length() {
    let c = trimmed.get_char(i).unwrap()
    if c >= '0' && c <= '9' {
      ok = true
      mant.write_char(c)
      if dot {
        exp = exp - 1
      }
    } else if c == '.' && !dot {
      dot = true
    } else if (c == 'e' || c == 'E') && ok {
      i = i + 1
      let mut eneg = false
      if i < trimmed.length() {
        let sc = trimmed.get_char(i).unwrap()
        if sc == '+' || sc == '-' {
          eneg = sc == '-'
          i = i + 1
        }
      }
      let mut ev = 0
      let mut eok = false
      while i < trimmed.length() {
        let ec = trimmed.get_char(i).unwrap()
        if ec >= '0' && ec <= '9' {
          eok = true
          ev = ev * 10 + (ec.to_int() - 48)
        } else {
          eok = false
          break
        }
        i = i + 1
      }
      if !eok {
        return None
      }
      exp = exp + (if eneg { -ev } else { ev })
      break
    } else {
      return None
    }
    i = i + 1
  }
  if !ok {
    return None
  }
  let digits = if neg { "-" + mant.to_string() } else { mant.to_string() }
  Some(number_from_digits(digits, exp))
}

///|
fn trim_spaces(s : String) -> String {
  let mut a = 0
  let b = s.length()
  while a < b {
    match s.get_char(a) {
      Some(' ') | Some('\t') | Some('\n') | Some('\r') => a = a + 1
      _ => break
    }
  }
  let mut e = b
  while e > a {
    match s.get_char(e - 1) {
      Some(' ') | Some('\t') | Some('\n') | Some('\r') => e = e - 1
      _ => break
    }
  }
  let sb = StringBuilder()
  for i in a..<e {
    sb.write_char(s.get_char(i).unwrap())
  }
  sb.to_string()
}

///|
/// digits（可带负号，无小数点）+ 10^exp 偏移 → VInt/VDec
fn number_from_digits(digits : String, exp : Int32) -> @value.Value {
  let u0 = match int64_digits(digits) {
    Some(u) => u
    None => 0L
  }
  let mut scale = -exp
  let mut u = u0
  while scale > 0 && u != 0 && u % 10 == 0 {
    u = u / 10
    scale = scale - 1
  }
  if scale <= 0 {
    let mut v = u
    while scale < 0 {
      v = v * 10
      scale = scale + 1
    }
    @value.VInt(v)
  } else {
    @value.VDec(@value.Dec::{ unscaled: u, scale, })
  }
}

///|
fn int64_digits(s : String) -> Int64? {
  let neg = s.get_char(0) == Some('-')
  let start = if neg { 1 } else { 0 }
  let mut v : Int64 = 0
  for i in start..<s.length() {
    match s.get_char(i) {
      Some(c) if c >= '0' && c <= '9' =>
        v = v * 10 + (c.to_int() - 48).to_int64()
      _ => return None
    }
  }
  Some(if neg { -v } else { v })
}

///|
/// add：数组元素按 jq `+` 语义折叠；空数组 → null
fn add_all(input : @value.Value) -> @value.Value raise {
  let xs = require_array(input)
  let mut acc : @value.Value? = None
  for x in xs {
    match acc {
      None => acc = Some(x)
      Some(a) => acc = Some(apply_binop(@syntax.BAdd, a, x))
    }
  }
  match acc {
    Some(v) => v
    None => @value.VNull
  }
}

///|
fn join_value(input : @value.Value, sep : @value.Value) -> @value.Value raise {
  let sep_s = match sep {
    @value.VStr(s) => s
    _ =>
      raise @syntax.JqError::ETypeMismatch(
        msg="join separator must be a string",
      )
  }
  let xs = require_array(input)
  let sb = StringBuilder()
  let mut first = true
  for x in xs {
    if !first {
      sb.write_string(sep_s)
    }
    first = false
    match x {
      @value.VNull => ()
      @value.VStr(s) => sb.write_string(s)
      @value.VList(_) | @value.VMap(_) =>
        raise @syntax.JqError::ETypeMismatch(
          msg="Cannot join with \{type_name(x)}",
        )
      _ => sb.write_string(value_to_string(x))
    }
  }
  @value.VStr(sb.to_string())
}

///|
/// contains：string 子串、array 逐元素包含、object 递归键值、标量 jq_eq；不可包含 → 报错（调用方转 EUserError）
fn contains_value(a : @value.Value, b : @value.Value) -> Bool {
  match (a, b) {
    (@value.VStr(x), @value.VStr(y)) => str_find(x, y) >= 0
    (@value.VList(xs), @value.VList(ys)) => {
      for y in ys {
        let mut found = false
        for x in xs {
          let c = contains_value(x, y)
          if c {
            found = true
            break
          }
        }
        if !found {
          return false
        }
      }
      true
    }
    (@value.VMap(m), @value.VMap(n)) => {
      for k, v in n {
        match m.get(k) {
          Some(mv) => {
            let c = contains_value(mv, v)
            if !c {
              return false
            }
          }
          None => return false
        }
      }
      true
    }
    (_, _) => jq_eq(a, b)
  }
}

///|
/// /// 子串查找（返回首码元下标；未命中 -1）
fn str_find(hay : String, needle : String) -> Int32 {
  if needle.length() == 0 {
    return 0
  }
  if needle.length() > hay.length() {
    return -1
  }
  let mut i = 0
  while i <= hay.length() - needle.length() {
    let mut j = 0
    let mut ok = true
    while j < needle.length() {
      if hay.get_char(i + j) != needle.get_char(j) {
        ok = false
        break
      }
      j = j + 1
    }
    if ok {
      return i
    }
    i = i + 1
  }
  -1
}

///|
fn str_pred(
  input : @value.Value,
  p : @value.Value,
  kind~ : String,
) -> Bool raise {
  let s = match input {
    @value.VStr(s) => s
    _ =>
      raise @syntax.JqError::ETypeMismatch(
        msg="\{kind} requires a string input",
      )
  }
  let p_s = match p {
    @value.VStr(p) => p
    _ =>
      raise @syntax.JqError::ETypeMismatch(
        msg="\{kind} requires a string argument",
      )
  }
  if kind == "startswith" {
    s.has_prefix(p_s)
  } else {
    s.has_suffix(p_s)
  }
}

///|
/// ltrimstr/rtrimstr：非字符串输入原样返回；命中前/后缀则剥除
fn trim_str(
  input : @value.Value,
  p : @value.Value,
  left~ : Bool,
) -> @value.Value raise {
  let p_s = match p {
    @value.VStr(p) => p
    _ =>
      raise @syntax.JqError::ETypeMismatch(
        msg="trimstr requires a string argument",
      )
  }
  match input {
    @value.VStr(s) => {
      let n = p_s.length()
      if left && s.has_prefix(p_s) && n > 0 {
        @value.VStr(str_drop(s, n, s.length()))
      } else if !left && s.has_suffix(p_s) && n > 0 {
        @value.VStr(str_drop(s, 0, s.length() - n))
      } else {
        @value.VStr(s)
      }
    }
    _ => input
  }
}

///|
fn str_drop(s : String, from : Int32, to : Int32) -> String {
  let sb = StringBuilder()
  let mut i = from
  let stop = if to > s.length() { s.length() } else { to }
  while i < stop {
    sb.write_char(s.get_char(i).unwrap())
    i = i + 1
  }
  sb.to_string()
}

///|
fn fromjson_value(v : @value.Value) -> @value.Value raise {
  match v {
    @value.VStr(s) =>
      @json.value_from_json_text(text=s) catch {
        _ =>
          raise @syntax.JqError::EUserError(
            value=@value.VStr("Invalid JSON text passed to fromjson"),
          )
      }
    _ =>
      raise @syntax.JqError::ETypeMismatch(
        msg="\{type_name(v)} cannot be parsed as JSON",
      )
  }
}

///|
/// range：VInt 步进整数；含 VDec → 定点步进
fn emit_range(
  lo : @value.Value,
  hi : @value.Value,
  out : Array[@value.Value],
) -> Unit raise {
  let dl = match @value.to_dec(lo) {
    Some(d) => d
    None =>
      raise @syntax.JqError::ETypeMismatch(msg="range bounds must be numbers")
  }
  let dh = match @value.to_dec(hi) {
    Some(d) => d
    None =>
      raise @syntax.JqError::ETypeMismatch(msg="range bounds must be numbers")
  }
  let mut cur = dl
  let one = @value.Dec::{ unscaled: 1L, scale: 0, }
  while @value.dec_compare(cur, dh) < 0 {
    if cur.scale == 0 {
      out.push(@value.VInt(cur.unscaled))
    } else {
      out.push(@value.VDec(cur))
    }
    cur = @value.dec_add(cur, one)
  }
}

///|
/// floor/ceil：定点截断定向（floor 向 -∞ / ceil 向 +∞）→ VInt；VInt 直通
fn round_num(v : @value.Value, floor~ : Bool) -> @value.Value raise {
  match v {
    @value.VInt(i) => @value.VInt(i)
    @value.VDec(d) => {
      let mut q = d.unscaled
      let mut s = d.scale
      while s > 0 {
        q = q / 10
        s = s - 1
      }
      let rem_exists = trunc_has_remainder(d)
      if rem_exists && !floor && d.unscaled > 0 {
        q = q + 1
      }
      if rem_exists && floor && d.unscaled < 0 {
        q = q - 1
      }
      @value.VInt(q)
    }
    _ =>
      raise @syntax.JqError::ETypeMismatch(
        msg="\{type_name(v)} number required",
      )
  }
}

///|
fn trunc_has_remainder(d : @value.Dec) -> Bool {
  let mut u = if d.unscaled < 0 { -d.unscaled } else { d.unscaled }
  let mut s = d.scale
  while s > 0 {
    u = u / 10
    s = s - 1
  }
  false_check(d, u)
}

///|
fn false_check(d : @value.Dec, trunc : Int64) -> Bool {
  // trunc * 10^scale != |unscaled| ⇒ 有残余小数
  let mut p : Int64 = 1
  let mut s = d.scale
  let mag = if d.unscaled < 0 { -d.unscaled } else { d.unscaled }
  while s > 0 {
    p = p * 10
    s = s - 1
  }
  trunc * p != mag
}

///|
fn fabs_value(v : @value.Value) -> @value.Value raise {
  match v {
    @value.VInt(i) => @value.VInt(if i < 0 { -i } else { i })
    @value.VDec(d) =>
      @value.VDec(@value.Dec::{
        unscaled: if d.unscaled < 0 {
          -d.unscaled
        } else {
          d.unscaled
        },
        scale: d.scale,
      })
    _ =>
      raise @syntax.JqError::ETypeMismatch(
        msg="\{type_name(v)} number required",
      )
  }
}

///|
/// 二元运算语义（jq）：
/// `+` 数值/字符串拼接/数组连接/对象浅合并/null 恒等；
/// `-` 数值相减/数组去差（按 jq_eq 逐个剔除右臂元素）；
/// `*` 数值乘/对象深合并/字符串×次数重复；`/` 数值除（整除→VInt，否则定点 VDec=精度降级注记面）；
/// `%` 截断为整数后取余。其余组合 → ETypeMismatch（显式降级）。
fn apply_binop(
  op : @syntax.Binop,
  a : @value.Value,
  b : @value.Value,
) -> @value.Value raise {
  // 比较运算：jq 全序
  match op {
    @syntax.BEq => return @value.VBool(jq_cmp(a, b) == 0)
    @syntax.BNe => return @value.VBool(jq_cmp(a, b) != 0)
    @syntax.BLt => return @value.VBool(jq_cmp(a, b) < 0)
    @syntax.BLe => return @value.VBool(jq_cmp(a, b) <= 0)
    @syntax.BGt => return @value.VBool(jq_cmp(a, b) > 0)
    @syntax.BGe => return @value.VBool(jq_cmp(a, b) >= 0)
    _ => ()
  }
  match op {
    @syntax.BAdd =>
      match (a, b) {
        (@value.VNull, x) => x
        (x, @value.VNull) => x
        (@value.VStr(x), @value.VStr(y)) => @value.VStr(x + y)
        (@value.VList(x), @value.VList(y)) => {
          let out = x.copy()
          for v in y {
            out.push(v)
          }
          @value.VList(out)
        }
        (@value.VMap(x), @value.VMap(y)) => {
          let out = Map([])
          for k, v in x {
            out[k] = v
          }
          for k, v in y {
            out[k] = v
          }
          @value.VMap(out)
        }
        (_, _) => num_binop(op, a, b)
      }
    @syntax.BSub =>
      match (a, b) {
        (@value.VList(x), @value.VList(y)) => {
          let out : Array[@value.Value] = []
          for v in x {
            let mut found = false
            for w in y {
              if jq_eq(v, w) {
                found = true
                break
              }
            }
            if !found {
              out.push(v)
            }
          }
          @value.VList(out)
        }
        (_, _) => num_binop(op, a, b)
      }
    @syntax.BMul =>
      match (a, b) {
        (@value.VMap(x), @value.VMap(y)) => @value.VMap(deep_merge(x, y))
        (@value.VStr(x), _) => string_repeat(x, b)
        (_, @value.VStr(y)) => string_repeat(y, a)
        (_, _) => num_binop(op, a, b)
      }
    @syntax.BDiv =>
      match (a, b) {
        (@value.VStr(_), @value.VStr(_)) =>
          raise @syntax.JqError::ETypeMismatch(
            msg="string division (split) degraded (closed grammar)",
          )
        (_, _) => num_binop(op, a, b)
      }
    _ => num_binop(op, a, b)
  }
}

///|
fn string_repeat(s : String, n : @value.Value) -> @value.Value raise {
  let count = match n {
    @value.VInt(i) => i.to_int()
    @value.VDec(d) => int_of_num(@value.VDec(d))
    _ =>
      raise @syntax.JqError::ETypeMismatch(
        msg="string repetition requires a number",
      )
  }
  if count <= 0 {
    return @value.VNull
  }
  let sb = StringBuilder()
  for _i in 0..<count {
    sb.write_string(s)
  }
  @value.VStr(sb.to_string())
}

///|
fn deep_merge(
  x : Map[String, @value.Value],
  y : Map[String, @value.Value],
) -> Map[String, @value.Value] {
  let out = Map([])
  for k, v in x {
    out[k] = v
  }
  for k, v in y {
    match (out.get(k), v) {
      (Some(@value.VMap(a)), @value.VMap(b)) =>
        out[k] = @value.VMap(deep_merge(a, b))
      (_, _) => out[k] = v
    }
  }
  out
}

///|
/// 数值运算：跨 VInt/VDec 提升后定点运算（README 精度降级注记：与 jq IEEE-double 除法/大数面存在偏差）
fn num_binop(
  op : @syntax.Binop,
  a : @value.Value,
  b : @value.Value,
) -> @value.Value raise {
  let da = match @value.to_dec(a) {
    Some(d) => d
    None =>
      raise @syntax.JqError::ETypeMismatch(
        msg="\{type_name(a)} and \{type_name(b)} cannot be \{op_name(op)}",
      )
  }
  let db = match @value.to_dec(b) {
    Some(d) => d
    None =>
      raise @syntax.JqError::ETypeMismatch(
        msg="\{type_name(a)} and \{type_name(b)} cannot be \{op_name(op)}",
      )
  }
  let both_int = is_vint(a) && is_vint(b)
  match op {
    @syntax.BAdd =>
      if both_int {
        @value.VInt(
          da.unscaled * pow10i(da.scale) + db.unscaled * pow10i(db.scale),
        )
      } else {
        @value.VDec(@value.dec_add(da, db))
      }
    @syntax.BSub =>
      if both_int {
        @value.VInt(
          da.unscaled * pow10i(da.scale) - db.unscaled * pow10i(db.scale),
        )
      } else {
        @value.VDec(@value.dec_sub(da, db))
      }
    @syntax.BMul =>
      if both_int {
        @value.VInt(da.unscaled * db.unscaled)
      } else {
        @value.VDec(@value.dec_mul(da, db))
      }
    @syntax.BDiv => {
      if trunc_i64(db) == 0L {
        raise @syntax.JqError::ETypeMismatch(
          msg="\{type_name(a)} and \{type_name(b)} cannot be divided because the divisor is zero",
        )
      }
      if both_int && da.unscaled % db.unscaled == 0L {
        @value.VInt(da.unscaled / db.unscaled)
      } else {
        @value.VDec(
          // 精度降级注记：jq 为 IEEE-double 除法；此处定点 scale=10 HALF_EVEN + 尾零归约
          normalize_dec(@value.dec_div_half_even(da, db, scale=10)),
        )
      }
    }
    @syntax.BMod => {
      let ia = trunc_i64(da)
      let ib = trunc_i64(db)
      if ib == 0L {
        raise @syntax.JqError::ETypeMismatch(msg="cannot mod by zero")
      }
      @value.VInt(ia % ib)
    }
    _ =>
      raise @syntax.JqError::ETypeMismatch(
        msg="\{type_name(a)} and \{type_name(b)} cannot be \{op_name(op)}",
      )
  }
}

///|
fn is_vint(v : @value.Value) -> Bool {
  match v {
    @value.VInt(_) => true
    _ => false
  }
}

///|
fn normalize_dec(d : @value.Dec) -> @value.Dec {
  let mut u = d.unscaled
  let mut s = d.scale
  while s > 0 && u != 0 && u % 10 == 0 {
    u = u / 10
    s = s - 1
  }
  @value.Dec::{ unscaled: u, scale: s, }
}

///|
fn trunc_i64(d : @value.Dec) -> Int64 {
  let mut u = d.unscaled
  let mut s = d.scale
  while s > 0 {
    u = u / 10
    s = s - 1
  }
  u
}

///|
fn pow10i(n : Int32) -> Int64 {
  let mut r : Int64 = 1
  for _i in 0..<n {
    r = r * 10
  }
  r
}

///|
fn op_name(op : @syntax.Binop) -> String {
  match op {
    @syntax.BAdd => "added"
    @syntax.BSub => "subtracted"
    @syntax.BMul => "multiplied"
    @syntax.BDiv => "divided"
    @syntax.BMod => "divided"
    _ => "compared"
  }
}

///|
/// 一元负号：数值取负；其余 ETypeMismatch
fn neg_value(v : @value.Value) -> @value.Value raise {
  match v {
    @value.VInt(i) => @value.VInt(-i)
    @value.VDec(d) =>
      @value.VDec(@value.Dec::{ unscaled: -d.unscaled, scale: d.scale, })
    _ =>
      raise @syntax.JqError::ETypeMismatch(
        msg="\{type_name(v)} cannot be negated",
      )
  }
}
