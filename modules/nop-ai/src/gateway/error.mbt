/// error.mbt：AiError 域 suberror（nop-core error 域规范：显式分类、可判别、raise 传播）。
/// 对应上游 NopAiCoreErrors / NopException 族的 MoonBit 受检投影。

///|
/// 本 module 错误域：
/// - ENoCandidate：全部候选被跳过/已尝试（上游 select 返回 null → 调用方 fail-loud 形）
/// - EBadConfig：构造参数/计划契约校验失败（上游 ERR_AI_AGENT_INVALID_ARG 形）
/// - ERetryBudgetExhausted：重试预算耗尽（上游无静默跳过：末次错误显式失败形）
/// - EUnknown：未分类运行期错误（fail-open 前的最后出口，显式不吞）
#derive(Eq, Debug)
pub(all) suberror AiError {
  ENoCandidate(String)
  EBadConfig(String)
  ERetryBudgetExhausted(String)
  EUnknown(String)
}

///|
/// AiError 的文本投影（观测/日志面）。
pub fn AiError::message(self : AiError) -> String {
  match self {
    AiError::ENoCandidate(msg) =>
      "no available candidate (all skipped or attempted): " + msg
    AiError::EBadConfig(msg) => "invalid configuration: " + msg
    AiError::ERetryBudgetExhausted(msg) =>
      "retry budget exhausted (last error): " + msg
    AiError::EUnknown(msg) => "unknown error: " + msg
  }
}
