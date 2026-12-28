/// nop-dbtool/migration：迁移版本序投影——上游探针钉（path@commit 存在且为 HEAD
/// 祖先形，ISS-0045）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master
/// @5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 下
/// `nop-persistence/nop-db-migration/src/main/java/io/nop/db/migration/core/
/// MigrationVersionComparator.java`（逐句投影）。
///
/// INV-MV1（版本分类）：repeatable = `R__` 前缀；versioned = `V{maj}.{min}.{patch}
/// __{desc}`（`V`/`v` 前缀剥离后取 `__` 前段为语义版本，无 `__` 取全串）。
/// INV-MV2（比较序）：null 最小 → versioned 在前按语义版本升序（逐段数值比较，
/// 缺段 = 缺小；本版 core String 内建序长度优先——lesson-14 面内化：数值段手工
/// 解析比较，绝不用平台 String 序）→ repeatable 在后按 description（`__` 后段）
/// 字典序。§b.2 依赖「前缀版本 < 扩展版本」的严格小于保证顺序。
/// INV-MV3（排序合同面禁平台 sort，lesson-14）：`sort_migrations` = 包内插入排序。

///|
/// R__ 前缀 = repeatable 迁移（MigrationVersionComparator.isRepeatable）。
pub fn is_repeatable(version : String) -> Bool {
  string_starts_with(version, "R__")
}

///|
/// `V1.0.0__create_table` → `"1.0.0"`；repeatable/null → `"0"`（extractSemanticVersion）。
pub fn extract_semantic_version(version : String?) -> String {
  match version {
    None => "0"
    Some(v) =>
      if is_repeatable(v) {
        "0"
      } else {
        let v = if string_starts_with(v, "V") || string_starts_with(v, "v") {
          string_substring(v, 1, v.length())
        } else {
          v
        }
        match string_index_of(v, "__") {
          Some(i) => if i > 0 { string_substring(v, 0, i) } else { v }
          None => v
        }
      }
  }
}

///|
/// `__` 后段 = description；无分隔 = ""（extractDescription）。
pub fn extract_description(version : String?) -> String {
  match version {
    None => ""
    Some(v) =>
      match string_index_of(v, "__") {
        Some(i) =>
          if i > 0 {
            string_substring(v, i + 2, v.length())
          } else {
            ""
          }
        None => ""
      }
  }
}

///|
/// 版本键比较（compareVersions）：null 最小；versioned 在前语义升序；repeatable
/// 在后按 description 字典序。返回负/零/正。
pub fn compare_versions(v1 : String?, v2 : String?) -> Int32 {
  match (v1, v2) {
    (None, None) => 0
    (None, _) => -1
    (_, None) => 1
    (Some(a), Some(b)) => {
      let r1 = is_repeatable(a)
      let r2 = is_repeatable(b)
      if !r1 && r2 {
        return -1
      }
      if r1 && !r2 {
        return 1
      }
      if r1 {
        return lex_cmp(
          extract_description(Some(a)),
          extract_description(Some(b)),
        )
      }
      compare_semver(
        extract_semantic_version(Some(a)),
        extract_semantic_version(Some(b)),
      )
    }
  }
}

///|
/// 语义版本升序（StringHelper.compareVersions 投影）：`.` 分段逐段数值比较，
/// 缺段 = 缺小；非数值段按字典序回退。
fn compare_semver(a : String, b : String) -> Int32 {
  let pa = split_dot(a)
  let pb = split_dot(b)
  let n = if pa.length() < pb.length() { pa.length() } else { pb.length() }
  for i in 0..<n {
    let c = compare_segment(pa[i], pb[i])
    if c != 0 {
      return c
    }
  }
  if pa.length() < pb.length() {
    return -1
  }
  if pa.length() > pb.length() {
    return 1
  }
  0
}

///|
fn compare_segment(a : String, b : String) -> Int32 {
  let na = parse_int_prefix(a)
  let nb = parse_int_prefix(b)
  match (na, nb) {
    (Some(x), Some(y)) =>
      if x < y {
        -1
      } else if x > y {
        1
      } else {
        lex_cmp(a, b)
      }
    (Some(_), None) => -1
    (None, Some(_)) => 1
    (None, None) => lex_cmp(a, b)
  }
}

///|
fn parse_int_prefix(s : String) -> Int64? {
  if s == "" {
    return None
  }
  let mut acc : Int64 = 0
  for ch in s {
    if ch < '0' || ch > '9' {
      return None
    }
    acc = acc * 10 + (ch.to_int() - 48).to_int64()
  }
  Some(acc)
}

///|
fn split_dot(s : String) -> Array[String] {
  let parts : Array[String] = []
  let mut start = 0
  let mut i = 0
  for ch in s {
    if ch == '.' {
      parts.push(string_substring(s, start, i))
      start = i + 1
    }
    i += 1
  }
  parts.push(string_substring(s, start, i))
  parts
}

///|
/// 逐码点字典序比较（Java String.compareTo 投影；平台 String 内建序长度优先，
/// ndb2 先例同形）。
fn lex_cmp(a : String, b : String) -> Int32 {
  let ai : Array[Char] = []
  for ch in a {
    ai.push(ch)
  }
  let bi : Array[Char] = []
  for ch in b {
    bi.push(ch)
  }
  let n = if ai.length() < bi.length() { ai.length() } else { bi.length() }
  for i in 0..<n {
    if ai[i] != bi[i] {
      return if ai[i] < bi[i] { -1 } else { 1 }
    }
  }
  if ai.length() < bi.length() {
    return -1
  }
  if ai.length() > bi.length() {
    return 1
  }
  0
}

///|
fn string_starts_with(s : String, prefix : String) -> Bool {
  s.length() >= prefix.length() &&
  string_substring(s, 0, prefix.length()) == prefix
}

///|
fn string_index_of(s : String, needle : String) -> Int32? {
  if needle.length() > s.length() {
    return None
  }
  for i in 0..<=(s.length() - needle.length()) {
    if string_substring(s, i, i + needle.length()) == needle {
      return Some(i)
    }
  }
  None
}

///|
/// 按码点下标切片（ASCII 锚字符串专用；上游版本键为 ASCII）。
fn string_substring(s : String, start : Int32, end_ : Int32) -> String {
  let buf = StringBuilder()
  let mut idx = 0
  for ch in s {
    if idx >= start && idx < end_ {
      buf.write_char(ch)
    }
    idx += 1
  }
  buf.to_string()
}

///|
/// 迁移模型排序（MigrationVersionComparator.INSTANCE 同构）：versioned 语义升序
/// 在前，repeatable 按 description 在后；稳定插入排序（INV-MV3）。
pub fn sort_migration_versions(versions : Array[String]) -> Array[String] {
  let ret : Array[String] = []
  for v in versions {
    insert_ordered(ret, v)
  }
  ret
}

///|
fn insert_ordered(arr : Array[String], v : String) -> Unit {
  let mut i = arr.length()
  arr.push(v)
  while i > 0 {
    if compare_versions(Some(arr[i - 1]), Some(v)) > 0 {
      arr[i] = arr[i - 1]
      i -= 1
    } else {
      break
    }
  }
  arr[i] = v
}
