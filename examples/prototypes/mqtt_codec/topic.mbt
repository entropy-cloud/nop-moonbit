/// topic 校验与路由/ACL（纯函数面，对应语料 IotMqttTopicRouter / MqttSubscribeAcl）。
/// 通配符规则（MQTT v3.1.1 + 语料路由键匹配语义）：
/// - 订阅 filter：`+` 单层（必须独占一层），`#` 必须是最后一级且独占一级；
/// - 发布 topic：禁一切通配符且非空；
/// - 层级匹配：`sport/+/score1` 匹配 `sport/tennis/score1`，不匹配 `sport/tennis/score2`；
///   `sport/#` 匹配 `sport` 本身（v3.1.1 父级匹配语义）。

///|
/// topic 按 `/` 切级（String.split 产 Iter[StringView]，收敛为 Array[String]）。
fn topic_levels(s : String) -> Array[String] {
  let arr : Array[String] = []
  for v in s.split("/") {
    arr.push(v.to_owned())
  }
  arr
}

///|
/// 订阅 filter 校验：逐级检查 `+`/`#` 独占性与 `#` 末位约束。
pub fn validate_subscribe_topic(filter : String) -> Result[Unit, MqttError] {
  if filter.length() == 0 {
    return Err(InvalidTopic(filter))
  }
  let levels = topic_levels(filter)
  let n = levels.length()
  for i in 0..<n {
    let lv = levels[i]
    if lv == "#" && i != n - 1 {
      return Err(InvalidTopic(filter))
    }
    if (lv == "+" || lv == "#") && lv.length() != 1 {
      return Err(InvalidTopic(filter))
    }
    if lv.length() > 1 && (lv.contains("+") || lv.contains("#")) {
      return Err(InvalidTopic(filter))
    }
  }
  Ok(())
}

///|
/// 发布 topic 校验：禁通配符且非空（MqttTopicRoute 路由键面）。
pub fn validate_publish_topic(topic : String) -> Result[Unit, MqttError] {
  if topic.length() == 0 {
    return Err(InvalidTopic(topic))
  }
  if topic.contains("+") || topic.contains("#") {
    return Err(InvalidTopic(topic))
  }
  Ok(())
}

///|
/// 层级匹配：filter（含通配符）对具体 topic 的 v3.1.1 匹配语义。
/// filter 已假定经 validate_subscribe_topic 校验；越界使用 fail-closed 返回 false。
pub fn topic_matches(filter : String, topic : String) -> Bool {
  if validate_subscribe_topic(filter) is Err(_) {
    return false
  }
  let fs = topic_levels(filter)
  let ts = topic_levels(topic)
  let mut fi = 0
  let mut ti = 0
  while fi < fs.length() {
    let flv = fs[fi]
    if flv == "#" {
      // `sport/#` 匹配 `sport` 本身与任意深层
      return true
    }
    if ti >= ts.length() {
      return false
    }
    if flv != "+" && flv != ts[ti] {
      return false
    }
    fi = fi + 1
    ti = ti + 1
  }
  ti == ts.length()
}

///|
/// 订阅 ACL 判定（fail-closed，语料 MqttSubscribeAcl 语义：判负 = 拒绝订阅/断连）：
/// 允许 pattern 列表中任一匹配即放行；空列表 = 全拒。
pub fn acl_subscribe(patterns : Array[String], topic : String) -> Bool {
  for p in patterns {
    if topic_matches(p, topic) {
      return true
    }
  }
  false
}
