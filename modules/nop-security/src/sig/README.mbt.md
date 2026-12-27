// sig

签名校验编排契约包。**教义红线：零自有密码学**——verify 原语由宿主注入
（RSA/EC/哈希本体 = 宿主 FFI 成熟库），本包只落编排纯逻辑。

- `SignatureVerifier` trait（`pub(open)`）：`verify(alg~, key_id~, data~,
  signature~) -> Bool`——宿主成熟库注入实现。
- `verify_signature` 编排纯逻辑：key_ref 解析（`get_public_key` 派生面，None →
  `UnknownKeyRef`）→ 证书过期检查（注入时钟 → `KeyExpired`）→ 算法白名单
  （证书 labeled `key_alg_name`，不在名单显式拒绝且不触达原语 →
  `AlgorithmNotAllowed`）→ 注入 verify → `false` 归一 `VerificationFailed`；
  宿主侧异常面归一 `HostError`（消息承载）。
- `default_verify_algs()`：RSA-SHA256/ECDSA-SHA256 家族缺省名单
  （RS256/RS384/RS512/ES256/ES384/ES512/SHA256withRSA/SHA256withECDSA）。
- `SigError` `pub(all)` suberror：五变体错误归一面（静态构造对复审开放）。
