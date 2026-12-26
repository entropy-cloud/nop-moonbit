# 排除与登录说明（checks）

本 case 声明 `profile.login`（运行时登录绑定）与/或 `profile.excludePointers`（双侧剔除）：

- **profile.login**：`/r/LoginApi__login`（nop/123 %dev 固定种子，loginType=1）。accessToken 为 per-boot JWT（含 exp/jti），只在运行时注入 `Authorization: Bearer`，**不进入** case.json / expected / record-meta 的任何字段。
- **profile.excludePointers** 及理由：
  - `items/0/createTime`、`items/0/updateTime`：Nop %dev H2 在**每次 boot** 时以当时时钟写入种子行的创建/更新时间（WI9 实测：值 = boot 时刻，跨 boot 不稳定）。行内容 userName 等按 boot 一致种子稳定；但 WI10 复测（fresh `e2e-server.sh auth start` boot，H2 `jdbc:h2:mem:test` 每 boot 重播种）实测 `items/0/id`/`items/0/userId`（%dev 种子行的随机 UUID 主键）跨 boot 不稳定——与 WI9 记录的『按 boot 稳定』观察不符，按实证扩展剔除：`createTime`/`updateTime`（boot 时钟）+ `id`/`userId`（per-boot 随机 UUID）。业务语义仍由断言钉住（`total=1`、`userName="nop"`），不是全局容差。

指针按 WI9 语义在比较前从 expected 与 actual 双侧剔除（missing-after-exclusion 相等）；断言不受剔除影响，仍钉业务语义。
