// nop-security

`entropy-cloud/nop-security` 是 nop 平台 MoonBit 移植的密钥/证书/签名校验纯算法
module：KeyBean/KeySetBean 元数据模型（kid/kty/alg/use/otherClaims）+ KeyManager
trait（certId→元数据解析、注入 provider 的公钥派生、CompositeKeyManager
first-match-wins + duplicate-ID 告警、DefaultKeyManager keystore passthrough）+
KeySetHelper JWKS 派生（RFC 7518 minimal-octet base64url）+ SecurityHelper
key-prefix 命名约定 + CertInfo 描述模型与注入时钟的校验规则 + SignatureVerifier
验签编排契约（算法白名单 + 错误归一）。

## 教义红线（Doctrine Red Line）

**零自有密码学实现（ZERO self-implemented cryptography）。** 本 module 不含任何
密码学原语——RSA/EC/AES/哈希/DER-PEM 解析本体全部为宿主 FFI（成熟库），编排面只
做元数据、选择与派生数据的编码（base64url 为 RFC 4648 编码算法，非密码学原语）。

上游来源：`nop-core-framework/nop-security`（12 文件，只读探针逐文件核实）——
`key/IKeyManager.java`、`key/DefaultKeyManager.java`、`key/CompositeKeyManager.java`、
`key/KeyBean.java`、`key/KeySetBean.java`、`key/KeySetHelper.java`、
`rsa/CertInfo.java`、`utils/SecurityHelper.java`（必读八文件，全部探针引用；
`rsa/RsaHelper.java`/`utils/BcCertHelper.java`/`utils/BcHelper.java` 密码学本体
= 宿主 FFI 降级，`SecurityConstants.java` 常量面随迁 keys 包）。

## 包布局（`source = "src"`）

- `keys`（`entropy-cloud/nop-security/keys`）：KeyBean/KeySetBean（getKeyById 线性
  查找）+ KeyManager trait（certId→CertInfo 解析 / getPrivateKey 句柄面 /
  getCertificateIds；getPublicKey default = 注入 provider 派生）+
  DefaultKeyManager（keystore passthrough）+ CompositeKeyManager（first-match-wins
  by manager order + duplicate-ID 告警注入回调）+ KeySetHelper JWKS 派生 +
  SecurityHelper key-prefix 约定（`get_public_key_id`/`get_private_key_id` 纯字符串）。
- `cert`（`entropy-cloud/nop-security/cert`）：CertInfo 描述模型（上游八字段 +
  labeled beyond-fidelity 增列 key_alg_name/serial）+ `to_x500_name` 字符串装配
  （无 DER 依赖）+ 注入时钟过期/未生效判定 + 算法白名单 + CertLoader 注入 stub。
- `sig`（`entropy-cloud/nop-security/sig`）：SignatureVerifier trait（宿主注入
  verify 原语）+ `verify_signature` 编排纯逻辑（key_ref 解析 → KeyManager select
  → 过期检查 → 算法白名单 → 注入 verify → SigError 归一）。

依赖方向：`keys` → `cert`；`sig` → `keys`+`cert`；nop-core 为 moon.mod 声明依赖
（本期三包未消费其面，保留 module 图谱一致性）。四后端可用。

## 保真/降级表（上游 nop-security 16 文件逐面 owner 归属）

| 面 | 上游机制 | 本 module 归属 | 判定 |
| --- | --- | --- | --- |
| KeyBean/KeySetBean 元数据 | `key/KeyBean.java`/`KeySetBean.java`（kid/kty/alg/use/otherClaims，getKeyById 线性） | `keys` 全保真（otherClaims 以 String 值 map 承载；无过期/状态字段——上游实态） | ✅ 本期落地面 |
| KeyManager 契约 | `IKeyManager.java`（getCertificate/getPrivateKey/getCertificateIds + getPublicKey default） | `keys` trait 三方法 + `get_public_key` 自由函数承载 default（trait 默认实现体本工具链 parse 拒，WI6 先例族） | ✅ 保真（形态适配） |
| keystore 加载 | `DefaultKeyManager`（JKS/VirtualFileSystem/密码清理） | `keys` DefaultKeyManager = 注入内存快照 passthrough；**JKS/PKCS12 文件格式 + 加载 = 宿主** | ⬇ 宿主 FFI 降级 |
| 组合选择 | `CompositeKeyManager`（first-match-wins + duplicate-ID WARN F-C1-1） | `keys` CompositeKeyManager（warn 注入回调承载 LOG.warn） | ✅ 本期落地面 |
| JWKS 派生 | `KeySetHelper.getPublicKeySet` + `toMinimalUnsignedBytes`（RFC 7518 minimal-octet，两处正确性注释随迁） | `keys` 全保真（宿主供 raw RSA public numbers） | ✅ 本期落地面；**偏差**：上游 `Base64.getUrlEncoder()` 带 `=` padding，本移植按 RFC 7515 JWKS 约定输出无 padding base64url（严格 JWKS 客户端兼容面，声明性偏差） |
| key-prefix 命名 | `SecurityHelper.getPublicKeyId/getPrivateKeyId`（`_pub`/`_pri` 后缀纯字符串） | `keys` 全保真 | ✅ 本期落地面 |
| CertInfo 模型 | `rsa/CertInfo.java`（八字段描述 + toX500Name，无 DER 依赖） | `cert` 全保真（LocalDate → ISO 字符串；**beyond-fidelity 增列** key_alg_name/serial，已 labeled） | ✅ 保真 + labeled 增列 |
| RSA 签名/验签本体 | `RsaHelper.java` + `SecurityHelper.sign/veritySign/toRSAPublicKey`（JCA Signature/KeyFactory） | **不落**——密码学本体 = 宿主 FFI 成熟库（教义红线）；`sig` 只落编排契约 + 注入 verify 原语 | ⬇ 教义红线宿主降级 |
| BouncyCastle 证书解析 | `BcCertHelper.java`/`BcHelper.java`（DER/PEM/X500） | **不落**——DER/PEM 解析 = 宿主 FFI；CertInfo 由注入 loader 供给 | ⬇ 宿主 FFI 降级 |
| keystore 格式/KMS | JKS/PKCS12 KeyStore 本体 | **不落** = 宿主 | ⬇ 宿主降级 |
| TLS | —（上游无，面外） | 不落 = 宿主 | ⬇ 宿主降级 |
| 证书链完整验证 | —（上游无独立算法文件） | **beyond-fidelity 链序骨架校验不落**（Draft Review 标注为增列候选，本期仅落 expiry/白名单规则面） | ⬇ 宿主（Deferred） |

## 教义核查清单（复审用）

1. 本 module 源码无 RSA/EC/AES/哈希运算（base64url 为编码非密码学）——`grep` 面可复核。
2. 所有密钥材料/证书体解析入口均为注入 trait（`PublicKeyProvider`/`CertLoader`/
   `SignatureVerifier`），无本地实现。
3. KeyBean 无过期/状态字段（计划原 KeyEntry 设计被上游探针证伪，Draft Review 约束①重写）。
