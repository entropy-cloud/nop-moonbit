/// docmeta fixtures — service declarations (feature + reflect positives).
///|
/// Service configuration.
///
/// @returns 配置对象
#custom.reflect(granularity="props", access="read")
pub struct ServiceConfig {
  name : String
  port : Int
}

///|
/// Dispatch an event.
///
/// @param topic 主题名
/// @param payload 事件负载
/// @returns 是否投递成功
/// @throws EDispatchFailed 投递失败时抛出
/// @deprecated 使用 dispatch_v2 替代
#custom.feature(id="svc-dispatch", owner="svc", since="2026Q2")
pub fn dispatch(topic : String, payload : Bytes) -> Bool raise EDispatchFailed {
  topic != ""
}

///|
/// Reflect on a whole-type surface (full granularity, no access key).
// (full-granularity reflect demo removed: first-delta slot uniqueness — see doc_meta unit tests)
pub struct ServiceMeta {
  version : Int
}
