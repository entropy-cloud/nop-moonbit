// keys

密钥元数据与选择逻辑包（上游 `io.nop.security.key` + `utils.SecurityHelper`
key-prefix 面）。**教义红线：零自有密码学**——密钥材料由宿主注入（provider/
句柄面），本包只做元数据、组合选择与 JWKS 编排编码。

- `KeyBean`（kid/kty/alg/key_use/otherClaims——上游字段 `use` 为本工具链保留字，
  移植面改名 `key_use`，JWKS JSON 键面仍为 `use`）+ `KeySetBean::get_key_by_id`
  线性首匹配（上游保真）。
- `KeyManager` trait（`pub(open)`）：get_certificate/get_private_key/
  get_certificate_ids；`get_public_key` = 上游 IKeyManager.getPublicKey default
  面（trait 默认实现体 parse 拒，自由函数承载）：cert→注入
  `PublicKeyProvider.rsa_numbers` → KeyBean（n/e minimal-octet base64url）。
- `DefaultKeyManager`：keystore passthrough（注入内存快照；JKS 加载 = 宿主降级）。
- `CompositeKeyManager`：manager 顺序 first-match-wins + duplicate-ID 告警
  （`warn` 注入回调承载上游 LOG.warn，F-C1-1 保真；首现序去重）。
- `KeySetHelper`：`get_public_key_set` JWKS 派生（alg=RS256/kid=certId/use=sig/
  kty=RSA；两处上游正确性注释随迁：modulus minimal-octets 必要性、指数取真实值
  不硬编码 AQAB）+ `to_minimal_unsigned_bytes` 前导零剥离 + `base64url_encode`
  （RFC 4648 §5 无 padding——上游 padded encoder 偏差已在 module README 声明）。
- `get_public_key_id`/`get_private_key_id`：上游 SecurityHelper key-prefix 约定
  （`_pub`/`_pri` 纯字符串逻辑）。
