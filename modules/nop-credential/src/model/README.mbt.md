# src/model — 凭证模型/授权判定包

闭裁决单包（(a)-(c)）：四实体字段闭面 + api POJO ×3 + CredentialOwnership
判定纯函数 + CredentialType 类型面 + saveCredential 纯校验 + grant/单条访问
决策规则 + CredentialError 十变体。逐文件探针钉与关键发现见 module README
（`modules/nop-credential/README.mbt.md`）；归属判定全部为注入参数下的纯
函数（UserContext + admin-roles 注入），NULL scope ≡ system，不可见 →
NOT_FOUND fail-closed。OAuth 流程/加密/存储/配置加载/编排 = 宿主。

文件分工：`record.mbt`（(a) 字段面 + POJO）、`ownership.mbt`（(b) 判定面）、
`credential_type.mbt`（(b) 类型面）、`validate.mbt`（(b)(c) 校验 + 决策
规则）、`errors.mbt`（(c) 错误面）、`model_wbtest.mbt`（黑盒测试 20）。
