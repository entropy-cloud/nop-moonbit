# 排除与登录说明（checks）

本 case 声明 `profile.login`（运行时登录绑定）与/或 `profile.excludePointers`（双侧剔除）：

- **profile.login**：`/r/LoginApi__login`（nop/123 %dev 固定种子，loginType=1）。accessToken 为 per-boot JWT（含 exp/jti），只在运行时注入 `Authorization: Bearer`，**不进入** case.json / expected / record-meta 的任何字段。
- **profile.excludePointers** 及理由：
  - `items/0/createTime`、`items/0/updateTime`：Nop %dev H2 在**每次 boot** 时以当时时钟写入种子行的创建/更新时间（WI9 实测：值 = boot 时刻，跨 boot 不稳定）。行内容本身（id、userName 等）按 boot 一致种子稳定，故仅剔除这两个时间戳指针，不是全局容差。

指针按 WI9 语义在比较前从 expected 与 actual 双侧剔除（missing-after-exclusion 相等）；断言不受剔除影响，仍钉业务语义。
