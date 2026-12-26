# 排除与登录说明（checks）

本 case 声明 `profile.login`（运行时登录绑定）：`/r/LoginApi__login`（nop/123 %dev 固定种子，loginType=1）。accessToken 为 per-boot JWT（含 exp/jti），只在运行时注入 `Authorization: Bearer`，**不进入** case.json / expected / record-meta 的任何字段。本 case 无 excludePointers：响应不含 boot 时刻数据。
