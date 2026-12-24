/// W9：AST → SDL 文本最小 printer（round-trip 支撑）。
/// 输出为规范化文本（无逗号分隔、无多余空白），重 parse 后按 Eq 比较等价。

///|
fn print_type(t : GType) -> String {
  match t {
    TNamed(s) => s
    TNonNull(inner) => "\{print_type(inner)}!"
    TList(inner) => "[\{print_type(inner)}]"
  }
}

///|
/// 字符串输出按文法转义集（§2 EBNF：\" \\ \n \t）重转义——否则 round-trip 在
/// 含转义字符的默认值上断裂（审计 round 1 blocking 修复）
fn escape_string(s : String) -> String {
  let sb = StringBuilder()
  for c in s {
    match c {
      '"' => sb.write_string("\\\"")
      '\\' => sb.write_string("\\\\")
      '\n' => sb.write_string("\\n")
      '\t' => sb.write_string("\\t")
      _ => sb.write_char(c)
    }
  }
  sb.to_string()
}

///|
fn print_value(v : GValue) -> String {
  match v {
    VInt(n) => "\{n}"
    VFloat(x) => "\{x}"
    VString(s) => "\"\{escape_string(s)}\""
    VBool(true) => "true"
    VBool(false) => "false"
    VNull => "null"
    VEnum(name) => name
  }
}

///|
fn print_arg(a : GArg) -> String {
  match a.default {
    Some(v) => "\{a.name}: \{print_type(a.arg_type)} = \{print_value(v)}"
    None => "\{a.name}: \{print_type(a.arg_type)}"
  }
}

///|
fn print_field(f : GField) -> String {
  let args = if f.args.is_empty() {
    ""
  } else {
    let parts : Array[String] = []
    for a in f.args {
      parts.push(print_arg(a))
    }
    "(\{parts.join(", ")})"
  }
  "\{f.name}\{args}: \{print_type(f.field_type)}"
}

///|
/// document 打印：每定义一行头 + 块体；round-trip 等价性由重 parse Eq 比较判定
pub fn print_document(doc : GDocument) -> String {
  let sb = StringBuilder()
  let mut first = true
  for d in doc.defs {
    if first == false {
      sb.write_char('\n')
    }
    first = false
    match d {
      DType(t) => {
        sb.write_string("type \{t.name} {")
        for f in t.fields {
          sb.write_string(" \{print_field(f)}")
        }
        sb.write_string(" }")
      }
      DEnum(e) => {
        sb.write_string("enum \{e.name} {")
        for v in e.values {
          sb.write_string(" \{v}")
        }
        sb.write_string(" }")
      }
    }
  }
  sb.to_string()
}
