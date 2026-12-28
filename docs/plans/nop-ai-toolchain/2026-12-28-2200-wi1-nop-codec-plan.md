---
status: active
mission: nop-ai-toolchain
work-item: M1-WI1
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, age-docs, plan-check]
---

# 2026-12-28-2200-wi1-nop-codec-plan nop-codec module（通用字节级编解码工具：长度前缀/varint/校验和等纯计算）

> Source: `docs/roadmaps/nop-ai-toolchain-roadmap.md` M1-WI1；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.7；Evidence: `docs/moonbit-guide/05-nop-platform/network-and-protocols.md`（nop-codec 行评级高「字节级纯计算」；§移植结论 ✅ 移植；上游家族 `nop-network/` codec/http/netty/rpc——本 WI 仅 codec）+ `hosts-and-runtime.md`
> Related: deps 无（纯计算——byte 级，moonbitlang/core 基础类型足用）；WI23 nop-plugin 的 moon.work 第 25 member 先例；roadmap 首项（本 roadmap moon.work 增补以评审钉定形态为准）

## Current Baseline

- moon.work 26 members（根 workspace）；内核 16 module + examples/nop-kernel 交付。
- 上游只读探针锚（path@commit 形：5b0e96ca2489…存在且为 HEAD 祖先，ISS-0045）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-network/nop-codec/src/main/java/io/nop/codec/`（6 main 文件：IBinaryCodec/IPacketCodec/AbstractByteBufCodec/ByteBufHelper/compress/{GZip,Deflate}CompressCodec——**压缩编解码器=Gzip/Deflate 算法本体属宿主压缩库（教义同哈希先例），本期只落纯计算面**）。

## Goals

- 新 module `modules/nop-codec/`（moon.mod §4.4 + import nop-core），子包划分（初版——评审后定稿）：
  - `src/prims/`：字节级纯计算原语——varint 编解码（LEB128）、长度前缀帧（u16/u32 前缀读写）、校验和（CRC32/Adler-32 纯计算——查表法，非密码学）、十六进制/字节序辅助（对齐 ByteBufHelper 的读写原语面**子集**——评审钉定清单）。
  - `src/frames/`：`IPacketCodec` 契约投影——帧编解码（长度前缀+payload 组帧/解帧）+ `IBinaryCodec` 投影（对象↔字节策略接口，注入编解码器）。
- 发布要件：INV ×2、README ×2 + module README（保真/降级表：GZip/Deflate 压缩编解码器=宿主压缩库降级（教义：压缩算法本体不实现）；ByteBufHelper 完整面=子集边界清单；Netty ByteBuf 抽象=宿主）、`moon info` mbti；moon.work 增补（形态评审钉定）；四后端全绿 + 全树门禁不回退；Nop 侧与既有 module 零触碰；探针钉 path@commit。

## Non-Goals

- GZip/Deflate 压缩算法本体（宿主）；Netty ByteBuf 抽象（宿主）；HTTP/Netty/RPC 面（WI2+ 与宿主）。

## Task Route

- Type: `implementation`（新 module：字节级纯计算原语 + 帧契约投影）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-codec && moon test --target all` |
| `moon-info` | `cd modules/nop-codec && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-ai-toolchain/2026-12-28-2200-wi1-nop-codec-plan.md` |

## Phase 1 — prims/frames 包 + 全树验证

Targets: `modules/nop-codec/**`, moon.work, owner doc 状态同步, 本计划

- [x] Add: 脚手架 + varint/长度前缀/校验和/字节序原语 + 帧契约投影 + 错误面 + README/INV + mbti + 测试（RFC 向量：varint 已知值、CRC32 已知值、帧往返）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行，禁手工合成——lesson 09）；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 两包就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/{year}/{month}-{day}.md`, 本计划

- [x] 独立复审（对照上游契约/协议向量逐项 + 门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

- pass moon-check exec-wi1at-1-1 exit=0 payload=35d691d8cbc26c7b51451fce472481910d69d1370b8572d28aa6dd03296e1881
- pass moon-check-all exec-wi1at-1-2 exit=0 payload=35d691d8cbc26c7b51451fce472481910d69d1370b8572d28aa6dd03296e1881
- pass moon-fmt exec-wi1at-1-3 exit=0 payload=35d691d8cbc26c7b51451fce472481910d69d1370b8572d28aa6dd03296e1881
- pass moon-test-all exec-wi1at-1-4 exit=0 payload=35d691d8cbc26c7b51451fce472481910d69d1370b8572d28aa6dd03296e1881
- pass moon-test-member exec-wi1at-1-5 exit=0 payload=35d691d8cbc26c7b51451fce472481910d69d1370b8572d28aa6dd03296e1881
- pass age-docs exec-wi1at-1-6 exit=0 payload=35d691d8cbc26c7b51451fce472481910d69d1370b8572d28aa6dd03296e1881
- pass plan-check exec-wi1at-1-7 exit=0 payload=35d691d8cbc26c7b51451fce472481910d69d1370b8572d28aa6dd03296e1881

（注记：moon-test-all RAW 尾行——wasm `Total tests: 1044, passed: 1044, failed: 0.` ·
wasm-gc `Total tests: 1005, passed: 1001, failed: 0, unsupported: 4.` ·
js `Total tests: 1007, passed: 1007, failed: 0.` ·
native `Total tests: 1049, passed: 1047, failed: 0, unsupported: 2.`
（对基线 1031/992=1001+4/994/1034+2 为四后端一致 +13，全绿不回退；native 1049=1047+2 与
1036=1034+2 同构 unsupported 恒 2——WI28 复审订正：原记 +15/+2 为基线口径混用伪影，均取 RAW 行）。moon-test-member（cd
modules/nop-codec）在 workspace 内解析为全量口径，RAW 尾行与 moon-test-all 四 target
逐位一致（lesson 09 计数口径注记：包级求和 = prims 8 + frames 5 = 13 新增）。`moon info`
零 diff（pkg.generated.mbti ×2 与源面一致）；check-test-counts 以新计数
`1044,1005,1007,1049` 实跑 exit 0（roadmap 基线 doc 更新归 coordinator）。age-docs =
check-doc-references / check-doc-timeliness / check-docs-garbled --blocking 三检查；
plan-check = plan-status --check 回执落盘后复跑。）
- payload 35d691d8cbc26c7b51451fce472481910d69d1370b8572d28aa6dd03296e1881 base=b0975c96630cab6f324e667da977ba78101cef59 paths=["docs/logs/2026/12-28.md","docs/plans/nop-ai-toolchain/2026-12-28-2200-wi1-nop-codec-plan.md","modules/nop-codec/moon.mod","modules/nop-codec/README.mbt.md","modules/nop-codec/src/frames/contract_wbtest.mbt","modules/nop-codec/src/frames/contract.mbt","modules/nop-codec/src/frames/moon.pkg","modules/nop-codec/src/frames/README.mbt.md","modules/nop-codec/src/prims/byteorder.mbt","modules/nop-codec/src/prims/checksum.mbt","modules/nop-codec/src/prims/hex.mbt","modules/nop-codec/src/prims/moon.pkg","modules/nop-codec/src/prims/prefix.mbt","modules/nop-codec/src/prims/prims_wbtest.mbt","modules/nop-codec/src/prims/prims.mbt","modules/nop-codec/src/prims/README.mbt.md","moon.work"]

## Independence Record

- Plan author: lead · Plan review: wi1at-plan-reviewer · Executor: wi1at-executor · 复审: wi1at-reverifier · Closure audit: wi1at-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-2200-wi1-nop-codec-plan-1-8f3a52d7 to wi1at-plan-reviewer
- 2026-12-28：iteration 1，共识 pass #review-20261228-2200-wi1-nop-codec-plan-1-8f3a52d7
  （3 项必需修正后通过：①REQUIRED——探针钉措辞修正（path@commit 存在且为 HEAD 祖先形，worktree 实际 HEAD ba7f7075、子树零漂移实测）；②REQUIRED——ByteBufHelper 错锚修正：实态=3 个宿主流/通道 I/O 方法非读写原语面（上游 6 文件 grep 零 varint/长度前缀/校验和）→ 归宿主 I/O 降级；prims/ 出处=roadmap WI1 行综合通用工具面非上游；frames/ 上游锚=IPacketCodec（determinePacketLength/UNDETERMINED_LENGTH/CORRUPTED_FRAME/encode·decode 族）+IBinaryCodec+AbstractByteBufCodec 适配；③REQUIRED——moon.work 第 27 member 钉定（modules/ 一律入 member 先例，Proof 记 RAW 计数变化+paths 含 moon.work）。裁决确认：CRC32/Adler-32 在 scope（非密码学查表校验和，roadmap 明列；哈希红线不覆盖）；GZip/Deflate=宿主压缩库降级合教义；keys/phases/Non-Goals/independence 合规。）

## Execution

- Executor: wi1at-executor
- 2026-12-28（冷启动独立执行）：①探针复核——pin `5b0e96ca…` 对 worktree HEAD `ba7f7075…`
  `merge-base --is-ancestor` 通过、codec 子树零漂移；5 个 REQUIRED 上游文件全文读毕
  （IBinaryCodec/IPacketCodec/AbstractByteBufCodec/ByteBufHelper/compress/{GZip,Deflate}），
  逐文件 path@pin 引用落 module README 保真/降级表（GZip/Deflate=宿主压缩库降级、
  ByteBufHelper=3 个宿主流/通道 I/O 方法→宿主 I/O 降级、Netty ByteBuf=宿主）。
  ②脚手架——`modules/nop-codec/`（moon.mod §4.4 形态 + import nop-core@0.1.0、
  repository=""、source="src"、preferred_target=wasm）+ `src/prims`/`src/frames` 两包 +
  moon.work 第 27 member；无根包（nop-serialization 先例）。③prims——LEB128 varint
  （UInt 载体 + `int32_bits` 补码位形）、u16/u32 大端前缀 + 大小端读写/swap、CRC32 查表
  （增量式）、Adler-32、hex、`CodecError`（EBounds/ETruncated/EBadVarint/EUnknown）；
  测试 8 块：RFC 向量 + 往返性质（含负数位形）+ 错误路径全走。
  ④frames——`UNDETERMINED_LENGTH`/`CORRUPTED_FRAME` 常量逐字、`determine_packet_length`
  语义投影、frame_encode/decode（大端前缀+payload）、`BinaryCodec` trait（IBinaryCodec
  encode/decode bytes 抽象面）+ `encode_buf_default`/`encode_buf_obj`（AbstractByteBufCodec
  bytes↔buf 适配等价投影——工具链 trait 无默认方法体，登记为等价落形）、注入三形态
  （泛型 T / trait 对象 `&BinaryCodec` / `PacketCodec` 策略函数注入）+ IdentityCodec/
  HexCodec 内置策略；测试 5 块。
  ⑤偏差登记——(a) 委托向量「-1 32-bit→FF FF FF FF 07」数学实态为 `0x7FFFFFFF` 的
  LEB128 编码；-1→0xFFFFFFFF 末字节为 `0x0F`。两形均钉测（`ffffffff07` 钉
  `0x7FFFFFFF`、`ffffffff0f` 钉 `int32_bits(-1)`），不改委托意图的「负数位形可编码」
  语义。(b) 工具链事实：trait 无默认方法体、无 `?` 后缀、`Result` 值可直接作 match
  出口；`pub trait` + `impl Trait for Type with …`；trait impl 的 unused 检查按具体
  类型解析（登记 `frame_roundtrip`/`hex_frame_roundtrip` 常规消费面）。(c) CORRUPTED
  面仅 u32 前缀可达（u16 上限 0xFFFF < MAX_FRAME_LENGTH），差异登记在包 README。
  ⑥发布要件——module README（职责/包布局/prims-derivation 声明 + 保真/降级表）+ 包
  README ×2 + INV-C1~C4/INV-F1~F5 头注 + `moon info` pkg.generated.mbti ×2（零 diff）。
  ⑦门禁全绿见 Verification；moon.work 计数口径注记在案（member 条目 28 = 27 module +
  `.`）；Nop 侧与既有 module 零触碰（git status 仅 moon.work + 新增 module + plan + log）。
  未提交——归 coordinator 交付。


- 2026-12-28：复审 pass #reverify-wi1at-reverifier-1-8c31f0d2（wi1at-reverifier 冷启动独立，零编辑）：binding ①②③④⑤ 源级全确认（pin 5b0e96ca∈HEAD ba7f7075 祖先、上游 6 文件 grep 零 varint/前缀/校验和、常量 -1/-2 逐字、双形 varint 钉 ffffffff07/ffffffff0f、CRC32 CBF43926/Adler 11E60398）；门禁复跑全 exit 0（RAW 1044/1005(1001+4)/1007/1049(1047+2)、包级 prims 8+frames 5=13、moon info 零 diff、snapshot payload=ce27d2b5… 与计划逐位一致零分歧）；偏差①两形钉定 pass、②u32-only 确认、③工具链投影 sound；**native「+15/+2 漂移」裁决=计数伪影**（基线 1036=1034+2 → 1049=1047+2 实为四后端一致 +13，unsupported 恒 2）——closure 注记已改「+13 一致」；P2×2（README 末段/prims.mbt doc-comment 残留单形声明与钉测矛盾）已在收口前修正（grep-verify 零残留）
## Closure
- dispatch audit #audit-20261228-2200-wi1-nop-codec-plan-1-71c4de08 to wi1at-closure-auditor
- accepted #audit-20261228-2200-wi1-nop-codec-plan-1-71c4de08: 2026-12-28 closure audit pass（wi1at-closure-auditor 冷启动独立，零编辑，异于 plan author/reviewer/executor/reverifier；初判 FAIL 一项 P2——承诺的 native 计数订正静默 no-op 未落（ISS-0044 族），grep-verify 后补正并顺带修 Current Baseline 探针措辞）：substance 抽查 pass（varint 双形钉 ffffffff07/ffffffff0f、CRC32 反射查表 CBF43926、Adler 11E60398、frames UNDETERMINED(-1)/CORRUPTED(-2)/MAX_FRAME_LENGTH=16777216 逐字、prims-derivation 声明、保真/降级表、探针 path@5b0e96ca、P2 单形残留 grep 零残留）；回执 grammar/payload 全一致、proof line regex 合、reverifier 回执 #reverify-wi1at-reverifier-1-8c31f0d2 在案、Independence 五方互异、log WI1 节在案、plan-check exit 0、check-plan-receipt-format exit 0；snapshot 复现 payload=35d691d8cbc26c7b51451fce472481910d69d1370b8572d28aa6dd03296e1881 base=b0975c96… paths=[17] 与 proof line 逐位一致；复跑 moon check --deny-warn/moon fmt --check/age-docs 三检查 exit 0、moon test --target js prims 8/8 绿；native 计数裁决=四后端一致 +13（unsupported 恒 2）已同步 plan/log；roadmap WI1 勾选与 module map §6.7 行提升归 coordinator commit 后同步（payload-excluded）；ownership=whole-files



## Deferred But Adjudicated

（GZip/Deflate 压缩本体 → 宿主压缩库；Netty ByteBuf → 宿主；ByteBufHelper 未落地子集 → 边界清单；HTTP/Netty/RPC → WI2+/宿主）
