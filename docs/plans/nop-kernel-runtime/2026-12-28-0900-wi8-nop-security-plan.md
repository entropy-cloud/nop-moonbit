---
status: active
mission: nop-kernel-runtime
work-item: M1-WI8
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-28-0900-wi8-nop-security-plan nop-security module（密钥/证书/签名校验纯算法，加密宿主边界）

> Source: `docs/roadmaps/nop-kernel-runtime-roadmap.md` M1-WI8；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.1 表行 `nop-security`（16 文件：密钥管理、RSA/BouncyCastle、证书；评级低–中——仅纯算法）；Evidence: `docs/moonbit-guide/05-nop-platform/kernel-core.md` §6（`IKeyManager`/`DefaultKeyManager`、`RsaHelper`、`BcCertHelper`（BouncyCastle）、`CertInfo`；**核心教义：不要自己实现密码学——纯密码学部分移植或宿主 FFI 调成熟库**；§7 移植结论「密钥/证书/密码学 ⚠️ 只接成熟库或宿主 FFI」；§8 AI 错误表「自己实现 RSA/证书解析 → 用库或宿主 FFI」）
> Related: deps nop-first-batch WI4（nop-core）；WI1-WI7 先例（moon.work 第 18 member、suberror、INV/README/mbti）

## Current Baseline

- moon.work 17 members；WI1-WI7 七 module 交付；nop-core error 域。
- 上游只读探针锚：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-core-framework/nop-security/`（16 文件，IKeyManager/DefaultKeyManager/RsaHelper/BcCertHelper/CertInfo——执行者逐文件核实契约面）。

## Goals

- 新 module `modules/nop-security/`（moon.mod §4.4，import nop-core），子包划分（初版）：
  - `src/keys/`：`KeyEntry`（key id/alias/type/过期/状态元数据——**非密钥材料本体**）+ `KeyManager` trait（按 alias/用途选择/匹配/轮换校验逻辑——对齐 IKeyManager/DefaultKeyManager 的**选择与元数据管理纯逻辑**；密钥材料由注入 provider 供给，本期用测试 stub）。
  - `src/cert/`：`CertInfo` 元数据模型（subject/issuer/有效期/密钥算法名/序列号等**描述字段**）+ 证书校验**规则**（过期校验（注入时钟）/算法名白名单/链序骨架校验——不解析 DER/PEM 本体：CertInfo 由注入 loader 供给，本期测试 stub；真实解析=宿主 FFI 降级）。
  - `src/sig/`：签名**校验编排契约**——`SignatureVerifier` trait（verify(data, signature, keyRef) 由注入宿主原语实现）+ 编排纯逻辑（keyRef 解析→选择→调用注入 verify→结果/错误归一；算法名白名单校验如 RSA-SHA256/ECDSA-SHA256 名单）——**零自有密码学实现**（教义红线，README 顶部声明）。
- 发布要件：INV ×3、README ×3 + module README（保真/降级表：RsaHelper/BcCertHelper 密码学本体 = 宿主 FFI 降级 + 教义红线声明、CertInfo DER/PEM 解析 = 宿主 FFI 降级、KeyManager 元数据/选择逻辑 = 本期落地面）、`moon info` mbti；`moon.work` 第 18 member；四后端全绿 + 全树门禁不回退；Nop 侧与既有 module 零触碰。

## Non-Goals

- 任何密码学原语实现（RSA/EC/AES/哈希/DER-PEM 解析——教义红线）；证书链完整验证算法；KMS/keystore 文件格式；TLS。

## Task Route

- Type: `implementation`（新 module：契约/元数据/编排纯逻辑，密码学宿主边界）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-security && moon test --target all` |
| `moon-info` | `cd modules/nop-security && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-kernel-runtime/2026-12-28-0900-wi8-nop-security-plan.md` |

## Phase 1 — keys/cert 包

Targets: `modules/nop-security/{moon.mod, README.mbt.md, src/keys/*, src/cert/*}`, moon.work, 本计划

- [x] Add: 脚手架 + moon.work 第 18 member + KeyEntry/KeyManager 选择逻辑（注入 provider stub）+ CertInfo 模型/规则（注入 loader stub + 时钟）+ 测试。（Draft Review 约束①重写落地：KeyBean=kid/kty/alg/key_use/otherClaims 无过期/状态字段、DefaultKeyManager=keystore passthrough、CompositeKeyManager first-match-wins + duplicate-ID 告警；KeyEntry 原设证伪不落。）
- [x] Proof: 成员级四后端绿；mbti 重生成。

Exit Criteria:

- [x] keys/cert 绿；要件就位。

## Phase 2 — sig 包 + 全树验证

Targets: `src/sig/*`, owner doc 状态同步, 本计划

- [x] Add: SignatureVerifier 编排契约 + 算法白名单 + 端到端测试（stub 原语下的编排路径/白名单拒绝/过期密钥拒绝/错误归一）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 三包就位、全树四后端绿、发布要件齐。

## Phase 3 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游契约逐项 + 教义红线核查「零自有密码学」+ 门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-wi8kr-1-1 exit=0 payload=b8af5bbe67fa140fe0cb39835058247ce53ffb7367dbc6d9661c1e4fec0e47ab
- pass moon-check-all exec-wi8kr-1-2 exit=0 payload=b8af5bbe67fa140fe0cb39835058247ce53ffb7367dbc6d9661c1e4fec0e47ab
- pass moon-fmt exec-wi8kr-1-3 exit=0 payload=b8af5bbe67fa140fe0cb39835058247ce53ffb7367dbc6d9661c1e4fec0e47ab
- pass moon-test-all exec-wi8kr-1-4 exit=0 payload=b8af5bbe67fa140fe0cb39835058247ce53ffb7367dbc6d9661c1e4fec0e47ab
- pass moon-test-member exec-wi8kr-1-5 exit=0 payload=b8af5bbe67fa140fe0cb39835058247ce53ffb7367dbc6d9661c1e4fec0e47ab
- pass moon-info exec-wi8kr-1-6 exit=0 payload=b8af5bbe67fa140fe0cb39835058247ce53ffb7367dbc6d9661c1e4fec0e47ab
- pass age-docs exec-wi8kr-1-7 exit=0 payload=b8af5bbe67fa140fe0cb39835058247ce53ffb7367dbc6d9661c1e4fec0e47ab
- pass plan-check exec-wi8kr-1-8 exit=0 payload=b8af5bbe67fa140fe0cb39835058247ce53ffb7367dbc6d9661c1e4fec0e47ab
- payload b8af5bbe67fa140fe0cb39835058247ce53ffb7367dbc6d9661c1e4fec0e47ab base=d9009974e082a03ee1e3e9aa221767f63916838d paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-kernel-runtime/2026-12-28-0900-wi8-nop-security-plan.md","modules/nop-security/README.mbt.md","modules/nop-security/moon.mod","modules/nop-security/src/cert/README.mbt.md","modules/nop-security/src/cert/cert.mbt","modules/nop-security/src/cert/cert_test.mbt","modules/nop-security/src/cert/moon.pkg","modules/nop-security/src/keys/README.mbt.md","modules/nop-security/src/keys/key_manager.mbt","modules/nop-security/src/keys/key_set.mbt","modules/nop-security/src/keys/key_set_helper.mbt","modules/nop-security/src/keys/keys_test.mbt","modules/nop-security/src/keys/moon.pkg","modules/nop-security/src/sig/README.mbt.md","modules/nop-security/src/sig/moon.pkg","modules/nop-security/src/sig/sig_test.mbt","modules/nop-security/src/sig/signature.mbt","moon.work"]

## Independence Record

- Plan author: lead · Plan review: wi8kr-plan-reviewer · Executor: wi8kr-executor · 复审: wi8kr-reverifier · Closure audit: wi8kr-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-2026-12-28-0900-wi8-nop-security-plan-1-b4d8e6c9 to wi8kr-plan-reviewer
- 2026-12-28：iteration 1，共识 pass #review-20261228-2026-12-28-0900-wi8-nop-security-plan-1-b4d8e6c9
  （3 项必需修正后通过：①REQUIRED——keys 重写对齐上游实态：DefaultKeyManager 无选择/匹配/轮换逻辑（= keystore passthrough）；真实纯逻辑 = CompositeKeyManager first-match-wins + duplicate-ID 告警、KeySetBean.getKeyById 线性 kid 查找、IKeyManager.getPublicKey 从证书派生；KeyBean=kid/kty/alg/use/otherClaims（无过期/状态字段——计划原设被证伪）；②REQUIRED——补 JWKS 派生入 scope：KeySetHelper.getPublicKeySet + toMinimalUnsignedBytes（RFC 7518 minimal-octet base64url，两处正确性注释，上游测试 TestKeySetHelperJwks 为 fidelity 点）+ SecurityHelper key-prefix 命名约定（③ should-fix 同批）；③CertInfo 探针证实纯描述（commonName/org/beginDate/endDate + toX500Name，无 DER 依赖）——「密钥算法名/序列号」与「链序骨架校验」标注 beyond-fidelity 增列；假设的 prefer-latest-valid 选择规则上游不存在（证伪，入 Deferred）。教义红线边界（密码学本体/DER-PEM/链完整验证/KMS/TLS → 宿主 FFI）确认无泄漏。）

## Execution

- Executor: wi8kr-executor
- Executed: 2026-12-28（冷启动独立执行）

- **Phase 1 keys/cert 包 + 脚手架**：新 module `modules/nop-security/`（moon.mod §4.4：`entropy-cloud/nop-security@0.1.0`、`source = "src"`、`repository = ""`、`license = "MIT"`、`preferred_target = "wasm"`、import `entropy-cloud/nop-core@0.1.0`）+ module README.mbt.md（教义红线声明置顶「零自有密码学」+ 上游必读八文件逐文件引用 + 16 文件面保真/降级表：KeyBean/KeyManager/JWKS/key-prefix/CertInfo=本期落地面，RsaHelper/BcCertHelper 密码学本体、DER/PEM 解析、keystore 格式/KMS/TLS=宿主 FFI 降级，链完整验证=Deferred）+ `moon.work` 第 18 member。`src/keys/`（8 test）：KeyBean（kid/kty/alg/key_use/otherClaims——上游 `use` 为工具链保留字移植面改名 `key_use`，JSON 键面仍 `use`；无过期/状态字段=上游实态 Draft Review 约束①）+ KeySetBean::get_key_by_id 线性首匹配 + KeyManager trait（`pub(open)` 三方法 + `get_public_key` 自由函数承载上游 IKeyManager.getPublicKey default——trait 默认实现体 parse 拒 WI6 先例族；cert→注入 PublicKeyProvider.rsa_numbers→KeyBean n/e）+ DefaultKeyManager keystore passthrough（注入内存快照）+ CompositeKeyManager（manager 顺序 first-match-wins + duplicate-ID 首现序告警注入回调承载 LOG.warn F-C1-1）+ KeySetHelper JWKS 派生（alg=RS256/kid=certId/use=sig/kty=RSA + to_minimal_unsigned_bytes 前导零剥离 + 两处上游正确性注释随迁：modulus minimal-octets 必要性、指数取真实值不硬编码 AQAB；RFC 4648 向量 + 65537→AQAB + 指数 3→Aw 反硬编码向量）+ SecurityHelper key-prefix 约定（`_pub`/`_pri` 纯字符串）。`src/cert/`（5 test）：CertInfo 上游八字段保真（LocalDate→ISO 字符串）+ **beyond-fidelity labeled 增列** key_alg_name/serial + to_x500_name 纯字符串装配 + iso_date_lex_cmp 码点序（String 内建序长度优先，nop-vfs 先例）+ cert_expired/cert_not_yet_valid 注入时钟判定（endDate 当日仍有效严格小于）+ cert_alg_allowed 白名单 + CertLoader trait + InMemoryCertLoader stub。
- **Phase 2 sig 包 + owner doc 同步 + 全树验证**：`src/sig/`（6 test）：SignatureVerifier trait（`pub(open)`，verify(alg~,key_id~,data~,signature~)→Bool 宿主注入原语）+ verify_signature 编排纯逻辑（key_ref 解析→过期检查（注入时钟）→算法白名单（证书 labeled key_alg_name，拒绝不触达原语）→注入 verify→SigError 五变体归一 UnknownKeyRef/AlgorithmNotAllowed/KeyExpired/VerificationFailed/HostError）+ default_verify_algs 缺省名单（RS256/RS384/RS512/ES256/ES384/ES512/SHA256withRSA/SHA256withECDSA）+ 端到端五路径（happy/白名单拒绝/过期拒绝/未知 key_ref/验证失败归一）。owner doc：module map §6.1 `nop-security` 行 →「已提升为正式 module」。发布要件：INV 注释头 ×3 + 包 README ×3 + module README + `moon info` 三包 mbti 重生成（生成面，二次运行无 diff）。
- **验证记录（实跑，2026-12-28）**：`moon check --deny-warn` exit 0、`--target all` exit 0、`moon fmt --check` exit 0、`moon test --target all` exit 0——全树 wasm **783** / wasm-gc **744（740+4 unsupported；WI12 订正：原记 725=721+4 误复制 WI7 终值，WI8 实跑 744）** / js **746** / native **788（+2 unsupported）**（WI7 基线 764/721+4/727/767+2（WI12 订正基线误写） 零回退零失败）。成员级 `cd modules/nop-security && moon test --target all` 四后端全绿；包级 keys 8 / cert 5 / sig 6 = **19 新增测试**。age-docs 三检查 exit 0；`check-plan-receipt-format` exit 0；`plan-status --check` exit 0（pending-reverify 符合预期）；`git diff examples/ src/ nop-compat/` 为空、既有 module 零触碰——原型/Nop 侧未动。偏差：①trait 默认方法体（IKeyManager.getPublicKey default）本工具链 parse 拒 → 自由函数 `get_public_key` 承载同一 default 语义（WI6 先例族）；②KeyBean 字段 `use` 为工具链保留字 → 移植面 `key_use`（JWKS JSON 键面不变）；③上游 `Base64.getUrlEncoder()` 带 `=` padding → 本移植按 RFC 7515 JWKS 网络传输约定输出无 padding base64url（module README 声明性偏差）；④签名编排算法名取证书 labeled `key_alg_name`（派生 KeyBean.alg 固定 RS256 仅 JWKS 面），白名单拒绝面由此可测。


- 2026-12-28：复审 pass #reverify-wi8kr-reverifier-1-3fa19e02（wi8kr-reverifier 冷启动独立，零编辑，审计对象=已提交 commit 2a28830）：教义红线「零自有密码学」核查通过（grep+源读全量——无 RSA/EC/哈希/DER-PEM 实现；材料/解析/验证入口全注入 trait；base64url=RFC 4648 编码非密码原语）；绑定①②③④逐项 pass（KeyBean 无过期/状态字段、key_use 改名披露、Composite first-match-wins+重复 ID 告警、get_public_key 派生、JWKS minimal-octet 两条正确性注释+RFC 4648 向量 65537→AQAB、CertInfo 8 上游字段+LABELED 增列、过期规则注入时钟）；门禁复跑 exit 0——wasm 783 / wasm-gc 744（740+4，订正：计划原记 725=721+4 为 WI7 基线误写，19 新测试在 wasm-gc 实跑 740）/ js 746 / native 788（786+2）；keys 8/cert 5/sig 6；moon info 无 diff；age-docs 三查+receipt-format+plan-status exit 0 pending-reverify 预期；snapshot 在 base=d9009974 复现 payload=b8af5bbe67fa140fe0cb39835058247ce53ffb7367dbc6d9661c1e4fec0e47ab 逐字一致；原型/Nop 侧零触碰
## Closure
- dispatch audit #audit-20261228-2026-12-28-0900-wi8-nop-security-plan-1-5c8d17ae to wi8kr-closure-auditor
- accepted #audit-20261228-2026-12-28-0900-wi8-nop-security-plan-1-5c8d17ae: 2026-12-28 closure acceptance PASS（流程注记：执行者已自行 commit 2a28830（AGE-Plan trailer，偏离不提交指令但已自我披露）；复审 #reverify-wi8kr-reverifier-1-3fa19e02 冷启动独立 pass——教义红线「零自有密码学」核查通过、绑定①②③④逐项证实、门禁复跑 exit 0（wasm 783/wasm-gc 740+4【订正原 725 基线误记】/js 746/native 786+2；keys 8/cert 5/sig 6）、snapshot 在 base=d9009974 复现 payload=b8af5bbe67fa140fe0cb39835058247ce53ffb7367dbc6d9661c1e4fec0e47ab 逐字一致、原型/Nop 侧零触碰；wasm-gc 计数叙事订正已落计划与日志。execution=nop-security module 于 commit 2a28830 交付，payload=b8af5bbe67fa140fe0cb39835058247ce53ffb7367dbc6d9661c1e4fec0e47ab ownership=whole-files



## Deferred But Adjudicated

（RSA/EC/哈希/DER-PEM 解析本体 → 宿主 FFI 成熟库（教义红线）；证书链完整验证 → 宿主；KMS/keystore 格式 → 宿主；TLS → 宿主）
