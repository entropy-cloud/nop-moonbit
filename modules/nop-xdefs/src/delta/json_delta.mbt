/// JSON 差量面契约（上游探针：nop-kernel/nop-core/src/main/java/io/nop/core/
/// lang/json/delta/DeltaJsonLoader.java:38-90 + delta/JsonExtender.java:64-110——
/// 探针 HEAD @5b0e96ca2489a6df411fd9bd87d782e1d67149e2，ISS-0045 钉）。
/// 契约面：csv `x:extends` 静态 base 链逐层 merge（:104-110）、相对路径转绝对
/// （toAbsolutePaths :95-98）、处理后标记 `x:override = replace` 不再参与其它
/// 合并（:88-89）、`x:gen-extends` 提取面（DeltaJsonLoader.getGenExtends :56-90
/// ——cp 求值 = 宿主排除，提取后按已删 delta 键承载）、cleanDelta 去键面；
/// base 缺失 → loud ERR_XDSL_NOT_FIND_SUPER_NODE 族拒绝（与 XML 面同族）。

///|
/// JsonMerger.merge 声明面投影：map 键逐项合并——双方同为 map → 递归合并；
/// 否则 delta 值覆盖；仅 base 有的键保留。非 map delta → delta 整体覆盖。
pub fn json_merge(base : @value.Value, delta : @value.Value) -> @value.Value {
  match (base, delta) {
    (@value.VMap(bm), @value.VMap(dm)) => {
      let out : Map[String, @value.Value] = Map([])
      for k, v in bm {
        out.set(k, v)
      }
      for k, v in dm {
        match out.get(k) {
          Some(bv) => out.set(k, json_merge(bv, v))
          None => out.set(k, v)
        }
      }
      @value.VMap(out)
    }
    (_, d) => d
  }
}

///|
/// 差量键集（CoreConstants.ATTR_X_* + JsonCleaner.cleanDelta 去键面的并集）。
fn delta_keys() -> Array[String] {
  ["x:extends", "x:gen-extends", "x:post-extends", "x:override"]
}

///|
/// cleanDelta 面：剥离差量键（clean~ 默认 true = 上游 DeltaJsonLoader
/// resolveExtends 默认 isCleanDelta）。
pub fn json_clean_delta(
  obj : @value.Value,
  clean~ : Bool = true,
) -> @value.Value {
  if !clean {
    return obj
  }
  match obj {
    @value.VMap(m) => {
      let out : Map[String, @value.Value] = Map([])
      for k, v in m {
        let mut is_delta = false
        for dk in delta_keys() {
          if k == dk {
            is_delta = true
          }
        }
        if !is_delta {
          out.set(k, v)
        }
      }
      @value.VMap(out)
    }
    _ => obj
  }
}

///|
/// JsonExtender.xtend 投影：csv `x:extends` → 相对路径转绝对（base_path 同目录
/// 规则，`_` 前缀同目录相对 base 同形）→ 静态 base 链逐层 merge（装载缺失 →
/// loud ERR_XDSL_NOT_FIND_SUPER_NODE，经 load 注入）→ 并入本对象条目 → 处理过
/// x:extends 后标记 `x:override = "replace"`（:88-89，不再参与其它合并）→
/// cleanDelta 去键。无 `x:extends` → 原样返回（上游 extendsList 为空分支）。
pub fn json_resolve_extends(
  obj : @value.Value,
  load : (String) -> @value.Value raise @parse.XDefError,
  base_path~ : String = "",
  clean~ : Bool = true,
) -> @value.Value raise @parse.XDefError {
  let map = match obj {
    @value.VMap(m) => m
    _ => return obj
  }
  let extends_value = map.get("x:extends")
  let extends_list : Array[String] = match extends_value {
    Some(@value.VStr(text)) => csv_set(text)
    _ => []
  }
  if extends_list.length() == 0 {
    return json_clean_delta(obj, clean~)
  }
  let mut base : @value.Value? = None
  for p in extends_list {
    let path = absolute_path(base_path, p)
    let src = load(path)
    base = match base {
      None => Some(src)
      Some(acc) => Some(json_merge(acc, src))
    }
  }
  let base = match base {
    Some(b) => b
    None => return json_clean_delta(obj, clean~)
  }
  let own : Map[String, @value.Value] = Map([])
  for k, v in map {
    let mut is_delta = false
    for dk in delta_keys() {
      if k == dk {
        is_delta = true
      }
    }
    if !is_delta {
      own.set(k, v)
    }
  }
  let merged = json_merge(base, @value.VMap(own))
  match merged {
    @value.VMap(m) => {
      // 处理过 x:extends 之后，标记节点为 replace，不再参与其他合并处理
      // （JsonExtender.java:88-89）。
      m.set("x:override", @value.VStr("replace"))
      json_clean_delta(@value.VMap(m), clean~)
    }
    _ => json_clean_delta(merged, clean~)
  }
}
