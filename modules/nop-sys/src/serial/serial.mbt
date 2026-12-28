///|
/// 编码规则模式模板 + 序列段推进纯投影。
/// 契约来源（path@commit 钉定，ISS-0045）：
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master@
/// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2 下
/// nop-sys/nop-sys-dao/src/main/java/io/nop/sys/dao/coderule/DefaultCodeRule.java
/// 与 nop-sys/nop-sys-dao/src/main/java/io/nop/sys/dao/seq/SysSequenceGenerator.java。
///
/// 闭裁决 (a)：模板 = `{@name:options}` 逐变量渲染（DefaultCodeRule.generate
/// :117-136），变量闭集九元：year/month/dayOfMonth/hour/minute/second（左补零
/// :50-56）、randNumber:N（:59-73）、seq:N（:75-95，超宽显式抛不回绕）、
/// prop:path[,len]（:97-113）；MAX_COUNT=20（:28）；日期源=注入 params.getNow()。
/// 无重置周期实现——NopSysSequence 的 maxValue/resetType 列 generator 零读取，
/// schema-only，不移植（闭裁决 (a) ②/README 降级表）。

///|
/// INV-S1 变量名闭集（DefaultCodeRule 构造器注册面 :44-52）。
pub const VAR_YEAR : String = "year"

///|
pub const VAR_MONTH : String = "month"

///|
pub const VAR_DAY_OF_MONTH : String = "dayOfMonth"

///|
pub const VAR_HOUR : String = "hour"

///|
pub const VAR_MINUTE : String = "minute"

///|
pub const VAR_SECOND : String = "second"

///|
pub const VAR_RAND_NUMBER : String = "randNumber"

///|
pub const VAR_SEQ : String = "seq"

///|
pub const VAR_PROP : String = "prop"

///|
/// MAX_COUNT=20（DefaultCodeRule.java:28，rand/seq 双守 :60-62/:79-81）。
pub const MAX_COUNT : Int32 = 20

///|
/// 模板 token：字面量或变量（name[:options]，两侧 trim，generate :121-128）。
#derive(Eq, Debug)
pub(all) enum RuleToken {
  Lit(String)
  Var(String, String)
}

///|
/// SerialError suberror 面（NopSysErrors 投影）。
#derive(Eq, Debug)
pub(all) suberror SerialError {
  /// ERR_SYS_UNKNOWN_PREFIX_IN_CODE_RULE_PATTERN（:130-133）。
  EUnknownVariable(String, String)
  /// ERR_SYS_CHAR_COUNT_EXCEED_LIMIT（rand :61-64 / seq :80-83）。
  ECharCountExceed(String, Int32)
  /// ERR_SYS_SEQ_VALUE_EXCEED_LIMIT（:87-93 源注释：截取末 N 位会与历史编码
  /// 静默重复——数据级错误，必须显式失败提示扩大位数）。
  ESeqValueExceed(Int64, String, Int32)
  /// ConvertHelper 解析失败（seq :77-79 / prop len :102-105）。
  EBadOption(String, String)
  /// 注入值缺失投影（seq/rand 值由宿主注入，缺值显式报错不静默空串）。
  EValueMissing(String)
}

///|
/// 日期变量源（LocalDateTime 注入投影，可测性注入——params.getNow()）。
#derive(Eq, Debug)
pub(all) struct DateTimeParts {
  year : Int32
  month : Int32
  day_of_month : Int32
  hour : Int32
  minute : Int32
  second : Int32
}

///|
/// 渲染注入面（CodeRuleParams 投影）：日期 + 序列值 + 随机数 + 属性作用域。
/// rand 为宿主 secureRandom 十进制串（BigInteger(1,bytes).toString 投影），
/// seq 为宿主 seqGenerator.getAsLong() 结果，props 为 scope.getValueByPropPath。
#derive(Eq, Debug)
pub(all) struct RuleVars {
  now : DateTimeParts
  seq : Int64?
  rand : String?
  props : Map[String, String]
}

///|
pub fn RuleVars::new(now : DateTimeParts) -> RuleVars {
  { now, seq: None, rand: None, props: Map([]), }
}

///|
fn chars_of(s : String) -> Array[Char] {
  let arr : Array[Char] = []
  for i in 0..<s.length() {
    arr.push(s.get_char(i).unwrap())
  }
  arr
}

///|
fn str_slice(s : String, begin : Int32, end : Int32) -> String {
  let chars = chars_of(s)
  let buf = StringBuilder()
  let stop = if end < chars.length() { end } else { chars.length() }
  for i in begin..<stop {
    buf.write_char(chars[i])
  }
  buf.to_string()
}

///|
/// StringHelper.leftPad(str, len, '0') 投影。
pub fn left_pad(str : String, len : Int32) -> String {
  let buf = StringBuilder()
  let missing = len - str.length()
  for _k in 0..<missing {
    buf.write_char('0')
  }
  buf.write_string(str)
  buf.to_string()
}

///|
fn pad_int(v : Int32, len : Int32) -> String {
  left_pad(v.to_string(), len)
}

///|
/// options 非负十进制整数解析（ConvertHelper.toPrimitiveInt 投影；
/// 非法 → EBadOption(name, options)）。
fn parse_count(name : String, options : String) -> Int32 raise SerialError {
  let chars = chars_of(options)
  if chars.length() == 0 {
    raise EBadOption(name, options)
  }
  let mut v = 0
  for c in chars {
    if c < '0' || c > '9' {
      raise EBadOption(name, options)
    }
    v = v * 10 + (c.to_int() - 48)
  }
  v
}

///|
/// INV-S2 模式解析（renderTemplate2 扫描投影）：`{@name:options}`，
/// name/options 取首个 `:` 分段并 trim（:121-128）；未闭合 `{@` 按字面量
/// 透传。本函数只做结构切分，变量名闭集校验在 render 逐变量处发生
/// （上游 resolve 时点 :129-133）。
pub fn parse_pattern(pattern : String) -> Array[RuleToken] {
  let tokens : Array[RuleToken] = []
  let buf = StringBuilder()
  let chars = chars_of(pattern)
  let n = chars.length()
  let mut i = 0
  while i < n {
    if chars[i] == '{' && i + 1 < n && chars[i + 1] == '@' {
      let mut j = i + 2
      let mut closed = false
      while j < n {
        if chars[j] == '}' {
          closed = true
          break
        }
        j = j + 1
      }
      if !closed {
        buf.write_char(chars[i])
        i = i + 1
        continue
      }
      let inner = str_slice(pattern, i + 2, j)
      let seg = split_options(inner)
      if buf.to_string().length() > 0 {
        tokens.push(Lit(buf.to_string()))
        buf.reset()
      }
      tokens.push(Var(seg[0], seg[1]))
      i = j + 1
    } else {
      buf.write_char(chars[i])
      i = i + 1
    }
  }
  if buf.to_string().length() > 0 {
    tokens.push(Lit(buf.to_string()))
  }
  tokens
}

///|
/// name[:options] 首个 `:` 分段 + trim（generate :121-128；pos>0 才分段——
/// 前导冒号整体按 name 处理，上游 indexOf(':') > 0 同形）。
fn split_options(inner : String) -> Array[String] {
  let chars = chars_of(inner)
  let mut pos = -1
  for k, c in chars {
    if c == ':' {
      pos = k
      break
    }
  }
  if pos > 0 {
    let name = str_slice(inner, 0, pos).trim().to_owned()
    let options = str_slice(inner, pos + 1, chars.length()).trim().to_owned()
    [name, options]
  } else {
    [inner.trim().to_owned(), ""]
  }
}

///|
/// 日期变量解析（构造器注册面 :44-52：year pad 4，其余 pad 2）。
fn resolve_date(name : String, now : DateTimeParts) -> String? {
  if name == VAR_YEAR {
    Some(pad_int(now.year, 4))
  } else if name == VAR_MONTH {
    Some(pad_int(now.month, 2))
  } else if name == VAR_DAY_OF_MONTH {
    Some(pad_int(now.day_of_month, 2))
  } else if name == VAR_HOUR {
    Some(pad_int(now.hour, 2))
  } else if name == VAR_MINUTE {
    Some(pad_int(now.minute, 2))
  } else if name == VAR_SECOND {
    Some(pad_int(now.second, 2))
  } else {
    None
  }
}

///|
/// INV-S3 randNumber:N 投影（generateRand :59-73）：count>MAX_COUNT 显式抛；
/// 宿主随机十进制串 >count 位取前 count 位（substring :66-69），否则左补零。
fn resolve_rand(options : String, vars : RuleVars) -> String raise SerialError {
  let count = parse_count(VAR_RAND_NUMBER, options)
  if count > MAX_COUNT {
    raise ECharCountExceed(VAR_RAND_NUMBER, count)
  }
  let str = match vars.rand {
    Some(s) => s
    None => raise EValueMissing(VAR_RAND_NUMBER)
  }
  if str.length() > count {
    str_slice(str, 0, count)
  } else {
    left_pad(str, count)
  }
}

///|
/// INV-S4 seq:N 投影（generateSeq :75-95）：count>MAX_COUNT 显式抛；
/// 序列值位数 >count 显式抛 ESeqValueExceed 不静默回绕（源注释 :85-94：
/// 序列全局单调递增且无按周期重置逻辑，截取末 N 位会与历史编码静默重复）；
/// 否则左补零。
fn resolve_seq(
  options : String,
  pattern : String,
  vars : RuleVars,
) -> String raise SerialError {
  let count = parse_count(VAR_SEQ, options)
  if count > MAX_COUNT {
    raise ECharCountExceed(VAR_SEQ, count)
  }
  let seq = match vars.seq {
    Some(v) => v
    None => raise EValueMissing(VAR_SEQ)
  }
  let str = seq.to_string()
  if str.length() > count {
    raise ESeqValueExceed(seq, pattern, count)
  }
  left_pad(str, count)
}

///|
/// INV-S5 prop:path[,len] 投影（generateFromProp :97-113）：len>0 时
/// 短则左补零、长则右取 len 位；缺 prop 值=上游 StringHelper.toString(…,"")
/// 空串同形（不报错）。
fn resolve_prop(options : String, vars : RuleVars) -> String raise SerialError {
  let chars = chars_of(options)
  let mut pos = -1
  for k, c in chars {
    if c == ',' {
      pos = k
      break
    }
  }
  let mut len = -1
  let mut prop_name = options
  if pos > 0 {
    let len_text = str_slice(options, pos + 1, chars.length()).trim().to_owned()
    len = parse_count(VAR_PROP, len_text)
    prop_name = str_slice(options, 0, pos)
  }
  let mut value = match vars.props.get(prop_name) {
    Some(v) => v
    None => ""
  }
  if len > 0 {
    if value.length() < len {
      value = left_pad(value, len)
    } else {
      value = str_slice(value, value.length() - len, value.length())
    }
  }
  value
}

///|
/// INV-S6 render 纯函数（generate :115-136 投影）：逐 token 渲染；
/// 未知变量名显式抛 EUnknownVariable（:130-133）。日期源注入、seq/rand/prop
/// 值注入——DB 原子分配/随机源=宿主（Non-Goals）。
pub fn render(pattern : String, vars : RuleVars) -> String raise SerialError {
  let tokens = parse_pattern(pattern)
  let buf = StringBuilder()
  for token in tokens {
    match token {
      Lit(text) => buf.write_string(text)
      Var(name, options) => {
        let text = match resolve_date(name, vars.now) {
          Some(text) => text
          None =>
            if name == VAR_RAND_NUMBER {
              resolve_rand(options, vars)
            } else if name == VAR_SEQ {
              resolve_seq(options, pattern, vars)
            } else if name == VAR_PROP {
              resolve_prop(options, vars)
            } else {
              raise EUnknownVariable(pattern, name)
            }
        }
        buf.write_string(text)
      }
    }
  }
  buf.to_string()
}

///|
/// INV-S7 SeqItem 段推进（SysSequenceGenerator.SeqItem :87-99 + generateLong
/// :228-234 投影）：cacheSize>0 且 usedCount<cacheSize 时返回 nextValue、
/// usedCount+1、nextValue+=stepSize；段耗尽返回 None（DB 取段=宿主
/// syncFromDb）。字段闭集：name/dbSeq/loadName/cacheSize/stepSize/usedCount/
/// nextValue/useUuid/snowflake（dbSeq/loadName/useUuid/snowflake 为宿主路由
/// 标记，结构面保留）。
#derive(Eq, Debug)
pub(all) struct SeqItem {
  name : String
  db_seq : Bool
  load_name : String
  cache_size : Int32
  step_size : Int32
  used_count : Int64
  next_value : Int64
  use_uuid : Bool
  snowflake : Bool
}

///|
/// SeqItem::from_entity 投影（SeqItem(NopSysSequence) + update :113-127）：
/// stepSize 缺省 1、<=0 归 1；nextValue 缺省 0；cacheSize 缺省 0
/// （doSyncFromDb :302-304 null 拆箱守卫投影）。
pub fn SeqItem::from_entity(
  name~ : String,
  seq_type~ : String,
  is_uuid~ : Bool,
  next_value~ : Int64?,
  step_size~ : Int32?,
  cache_size~ : Int32?,
  db_seq~ : Bool = false,
) -> SeqItem {
  let mut step = match step_size {
    Some(v) => v
    None => 1
  }
  if step <= 0 {
    step = 1
  }
  {
    name,
    db_seq,
    load_name: name,
    cache_size: match cache_size {
      Some(v) => v
      None => 0
    },
    step_size: step,
    used_count: 0L,
    next_value: match next_value {
      Some(v) => v
      None => 0L
    },
    use_uuid: is_uuid,
    snowflake: seq_type == "snowflake",
  }
}

///|
/// INV-S8 段内取号纯投影（generateLong :228-234）：窗口有量返回
/// Some((value, item'))；无窗口或耗尽返回 None（宿主走 DB syncFromDb）。
pub fn SeqItem::take(self : SeqItem) -> (Int64, SeqItem)? {
  if self.cache_size > 0 && self.used_count < self.cache_size.to_int64() {
    let value = self.next_value
    let item = {
      ..self,
      used_count: self.used_count + 1L,
      next_value: self.next_value + self.step_size.to_int64(),
    }
    Some((value, item))
  } else {
    None
  }
}

///|
/// INV-S9 DB 取段回写投影（doSyncFromDb :295-318）：ret=装载行 nextValue；
/// item.usedCount=1；item.nextValue=ret+stepSize（单步——可发窗口
/// [ret, ret+cache*step) 逐 step 发放）；DB 行回写 next=ret+(cacheSize>0 ?
/// cacheSize*stepSize : stepSize) = 宿主面（本投影不承载 DB 行写）。
pub fn SeqItem::sync_from_db(
  self : SeqItem,
  db_next_value : Int64,
  db_cache_size : Int32,
) -> (Int64, SeqItem) {
  let ret = db_next_value
  let item = {
    ..self,
    cache_size: db_cache_size,
    used_count: 1L,
    next_value: db_next_value + self.step_size.to_int64(),
  }
  (ret, item)
}

///|
/// INV-S10 SEQ_DEFAULT 回退项 copyConfigFrom 投影（:106-116）：配置快照
/// 同源，cache_size 强制 0（usedCount/nextValue 归零）强制首次取号走 DB
/// 装载行；loadName 继承源 item 的 DB 装载行。
pub fn SeqItem::copy_config_from(self : SeqItem, other : SeqItem) -> SeqItem {
  {
    ..self,
    db_seq: other.db_seq,
    use_uuid: other.use_uuid,
    snowflake: other.snowflake,
    step_size: other.step_size,
    load_name: other.load_name,
    cache_size: 0,
    used_count: 0L,
    next_value: 0L,
  }
}
