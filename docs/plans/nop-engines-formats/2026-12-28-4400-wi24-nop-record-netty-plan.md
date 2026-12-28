---
status: active
mission: nop-engines-formats
work-item: WI24
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-member, moon-info, age-docs, plan-check]
---

# 2026-12-28-4400-wi24-nop-record-netty-plan nop-record-codec module（二进制 record 编解码——字节编解码可移植核心，Netty 传输宿主；roadmap 名 `nop-record-netty`，ISS-0022 命名裁决改名）

> Source: `docs/roadmaps/nop-engines-formats-roadmap.md` WI24；Owner: `docs/architecture/nop-moonbit-module-map.md` §6.6（deps nop-core/nop-record）；Evidence: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`
> Related: deps WI22 ✓ + WI23（nop-record ✓）；moon.work 第 56 member。上游 `nop-format/nop-record-netty`（9 main java，小模块）。

## Current Baseline

- moon.work 55 members；WI1-23 交付。
- 上游只读探针锚（实 40 字符 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 存在且为 HEAD `640305046a` 祖先，ISS-0045 形，评审者亲验）。
- 闭裁决（评审 pin `5b0e96ca24`）：
  - (a) 编码器面（record→bytes）：落上游 `nop-format/nop-record`（非 `nop-record-netty`）——`serialization/ModelBasedBinaryRecordSerializer` + `codec/impl/`（`LVFieldBinaryCodec`/`DynLVFieldBinaryCodec`/`CountArrayBinaryCodec`/`AbstractFixedLengthAsciiCodec` 等），字段序/类型由 `RecordObjectMeta` 驱动（`encodeToBuf`：`impl/ModelBasedPacketCodec.java:216`）。
  - (b) 解码器面（bytes→record）：`serialization/ModelBasedBinaryRecordDeserializer` + `impl/ModelBasedPacketCodec.java:167 decodeFromBuf`；边界/截断错误面=`RecordErrors`（`ERR_RECORD_FIELD_LENGTH_IS_TOO_LARGE/SMALL/NEGATIVE`、`ERR_RECORD_UNSUPPORTED_PACKET_LENGTH_FIELD_LENGTH`）+ `PacketCodecHandler` 的 `aggMaxMessageSize`/`allowedDecodeErrorCount`（nop-netty，宿主语义参照不移植）。
  - (c) 缓冲投影：ByteBuf=宿主——上游唯一 ByteBuf 触点为 `nop-record/…/record/netty/ByteBufBinaryDataReader.java`/`ByteBufBinaryDataWriter.java`；裁决=注入 reader/writer 缓冲接口（数组面），码面只消费接口+`Array[Byte]`。
  - (d) framing 语义=length-field 前缀（`maxFrameLength`/`lengthFieldOffset`/`lengthFieldLength`/`lengthAdjustment`/`initialBytesToStrip`=0 非零即报错、`lengthEndian` 字节序，`ModelBasedPacketCodec.java:58-77`）；粘包/拆包累积=`PacketCodecHandler`（`nop-network/nop-netty`）=宿主语义，非本 WI 移植面。
  - (e) deps/owner 行坐实：`ModelBasedPacketCodec` import `io.nop.core.lang.eval.IEvalFunction`（nop-core）+ `io.nop.record.model.*`（nop-record）✓；`decode/encodeTypeDecider`=IEvalFunction → 裁决=nop-xlang 注入求值器（WI23 形）。排除面：上游 `nop-record-netty` 9 main java 全为 Netty 传输面——`handlers/PacketStateMachineHandler.java:12`（ChannelDuplexHandler）、`handlers/PacketProcess.java`、`server/ModelBasedTcpServer.java:50-70`、`server/ModelBasedTcpClient.java`、`server/ModelBasedTcpServerConfig.java`、`server/ModelBasedTcpClientConfig.java`、`proxy/TransferServerProxy.java:84-86`、`NettyExtConstants.java` → 全宿主，该模块无字节编解码面。
- 命名注记（ISS-0022，module map §6.6）：roadmap 名 `nop-record-netty` 与 naming §3.2"名字表达能力不表达实现细节"相抵；本 WI 裁决=改名 `nop-record-codec`（WI23 已交付独立 `nop-record`，并入徒增 churn）。

## Goals

- 新 module `modules/nop-record-codec/`（moon.mod §4.4，import 按裁决），子包划分（评审后定稿，1 包）：
  - 字节编解码纯函数（编码：record→字节帧；解码：字节→record，含边界/错误面；字节缓冲投影——ByteBuf=宿主→注入 buffer 接口或数组面）。
- 发布要件：INV、README + module README（保真/降级表：Netty ChannelHandler/EventLoop=宿主；网络传输=宿主；粘包/拆包 framing=按裁决）、`moon info` mbti；moon.work 第 56 member；四后端全绿 + 全树门禁不回退；Nop 侧零触碰；探针钉 path@commit。

## Non-Goals

- Netty ChannelHandler/EventLoop（宿主）；网络传输（宿主）；连接管理（宿主）。

## Task Route

- Type: `implementation`（新 module：字节编解码纯逻辑）

## Infrastructure And Config Prereqs

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-member` | `cd modules/nop-record-codec && moon test --target all` |
| `moon-info` | `cd modules/nop-record-codec && moon info` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engines-formats/2026-12-28-4400-wi24-nop-record-netty-plan.md` |

## Phase 1 — 编解码包 + 全树验证

Targets: `modules/nop-record-codec/**`, moon.work, owner doc 状态同步, 本计划

- [x] Add: 脚手架 + moon.work 第 56 member + 编码/解码纯函数 + 缓冲投影 + 错误面 + README/INV + mbti + 测试（编解码 roundtrip 向量、边界/截断错误路径）。
- [x] Proof: 全树 `moon test --target all` 不回退且新增全绿（RAW 尾行）；`node tools/check-test-counts.mjs <新基线>` exit 0；`moon-check/age-docs/plan-check` exit 0；Nop 侧零触碰。

Exit Criteria:

- [x] 编解码包就位、全树四后端绿、发布要件齐。

## Phase 2 — 复审 + 收口

Targets: `docs/logs/2026/12-28.md`, 本计划

- [x] 独立复审（对照上游编解码语义逐项+门禁复跑）→ 复审回执；计划回执；日志一节。
- [x] Proof: 复审 pass；`plan-check` exit 0。

Exit Criteria:

- [x] 复审 pass；全树门禁不回退；`plan-check` exit 0。

## Verification

（执行者按 gate key 落 `- pass <key> <runId> exit=<code> payload=<hash>` 行，置于本节内）

- pass moon-check exec-nef24-1-1 exit=0 payload=7a4b1a2e9c2ae1d4c052b09bb4388b744fc3a58c6b98fe8a2fd800881aa31912
- pass moon-check-all exec-nef24-1-2 exit=0 payload=7a4b1a2e9c2ae1d4c052b09bb4388b744fc3a58c6b98fe8a2fd800881aa31912
- pass moon-fmt exec-nef24-1-3 exit=0 payload=7a4b1a2e9c2ae1d4c052b09bb4388b744fc3a58c6b98fe8a2fd800881aa31912
- pass moon-test-all exec-nef24-1-4 exit=0 payload=7a4b1a2e9c2ae1d4c052b09bb4388b744fc3a58c6b98fe8a2fd800881aa31912
- pass moon-test-member exec-nef24-1-5 exit=0 payload=7a4b1a2e9c2ae1d4c052b09bb4388b744fc3a58c6b98fe8a2fd800881aa31912
- pass moon-info exec-nef24-1-6 exit=0 payload=7a4b1a2e9c2ae1d4c052b09bb4388b744fc3a58c6b98fe8a2fd800881aa31912
- pass age-docs exec-nef24-1-7 exit=0 payload=7a4b1a2e9c2ae1d4c052b09bb4388b744fc3a58c6b98fe8a2fd800881aa31912
- pass plan-check exec-nef24-1-8 exit=0 payload=7a4b1a2e9c2ae1d4c052b09bb4388b744fc3a58c6b98fe8a2fd800881aa31912
- pass check-plan-receipt-format exec-nef24-1-9 exit=0 payload=7a4b1a2e9c2ae1d4c052b09bb4388b744fc3a58c6b98fe8a2fd800881aa31912
- pass check-test-counts exec-nef24-1-10 exit=0 payload=7a4b1a2e9c2ae1d4c052b09bb4388b744fc3a58c6b98fe8a2fd800881aa31912
- pass check-log-order exec-nef24-1-11 exit=0 payload=7a4b1a2e9c2ae1d4c052b09bb4388b744fc3a58c6b98fe8a2fd800881aa31912
- payload 7a4b1a2e9c2ae1d4c052b09bb4388b744fc3a58c6b98fe8a2fd800881aa31912 base=caf309e53504b77838772e82a8656e593abba574 paths=["docs/architecture/nop-moonbit-module-map.md","docs/logs/2026/12-28.md","docs/plans/nop-engines-formats/2026-12-28-4400-wi24-nop-record-netty-plan.md","modules/nop-record-codec/moon.mod","modules/nop-record-codec/README.mbt.md","modules/nop-record-codec/src/codec/buffer.mbt","modules/nop-record-codec/src/codec/codec_wbtest.mbt","modules/nop-record-codec/src/codec/errors.mbt","modules/nop-record-codec/src/codec/frame.mbt","modules/nop-record-codec/src/codec/moon.pkg","modules/nop-record-codec/src/codec/README.mbt.md","modules/nop-record-codec/src/codec/record.mbt","modules/nop-record-codec/src/codec/scalar.mbt","moon.work"]

RAW 尾行（`moon test --target <t> | tail -1`，全树）：

- wasm `Total tests: 1706, passed: 1706, failed: 0.` · wasm-gc `Total tests: 1667, passed: 1663, failed: 0, unsupported: 4.` · js `Total tests: 1669, passed: 1669, failed: 0.` · native `Total tests: 1711, passed: 1709, failed: 0, unsupported: 2.`（= 新基线 1706/1667=1663+4/1669/1711=1709+2，对基线 1687/1648=1644+4/1650/1692=1690+2 均匀 +19 零回退）

## Independence Record

- Plan author: lead · Plan review: nef24-plan-reviewer · Executor: nef24-executor · 复审: nef24-reverifier · Closure audit: nef24-closure-auditor（互异、冷启动）

## Draft Review Record

- dispatch review #review-20261228-4400-wi24-nop-record-netty-plan-1-00a31c0b to nef24-plan-reviewer

- 2026-12-28：iteration 1，共识 pass #review-20261228-4400-wi24-nop-record-netty-plan-1-00a31c0b
  - nef24-plan-reviewer 冷启动独立评审：上游 pin `5b0e96ca` 祖先性亲验（HEAD `640305046a`）；探明上游 `nop-record-netty` 9 main java 全为 Netty 传输面（无字节编解码面），编解码/framing 真面在上游 `nop-record`（codec/serialization/record-netty reader-writer），计划已按裁决改 pin；(a)-(e) 闭裁决落 Current Baseline；ISS-0022 命名裁决=`nop-record-codec`（gate key moon-test-member/moon-info、Targets、Deliverable 同步）；moon.work 现 55 member、增列后第 56 ✓；`## Verification` 位置保持 WI23 形（Phase 2 与 Independence Record 之间）；Non-Goals/Keys/独立性五方互异在案。

## Execution
- Executor: nef24-executor

- 2026-12-28：executor nef24-executor 冷启动独立执行 Phase 1（runId exec-nef24-1）。上游只读探针锚（path@commit，ISS-0045 形）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-format/nop-record/` 与 `…/nop-format/nop-record-netty/` @`5b0e96ca2489a6df411fd9bd87d782e1d67149e2`（40 位真值，本执行 `git merge-base --is-ancestor` 对上游 HEAD `640305046a` 亲验祖先；仅只读探针零改动）。KEY 裁决落地：上游 `nop-record-netty` 9 main java 全为 Netty 传输面（PacketStateMachineHandler.java:12/PacketProcess/ModelBasedTcpServer:50-70/ModelBasedTcpClient + Config×2/TransferServerProxy:84-86/NettyExtConstants）——ISS-0022 改名交付 `modules/nop-record-codec/`；真编解码面在上游 `nop-record`。闭裁决 (a)-(e) 逐项落地：**(a)** 编码面 = record.mbt encode_record/encode_field（ModelBasedBinaryRecordSerializer 闭面投影，schema 序 = RecordObjectMeta 字段序投影）+ scalar.mbt 闭子集（TU8/TI8/TU16/TI16/TU24/TU32/TI32/TU64/TI64/TF64/TBool/TFixedStr(n)/TLVBytes，impl LVFieldBinaryCodec len<=0→空投影 + AbstractFixedLengthAsciiCodec 补空格面）；**(b)** 解码面 = decode_record/decode_field + frame.mbt determine_packet_length（ModelBasedPacketCodec.java:96-161 判定链逐步镜像：不足 endOffset→NoEnoughData、raw<0→FieldLengthNegative、< endOffset→FieldLengthTooSmall、> max→FieldLengthTooLarge）+ errors.mbt CodecError 十变体 suberror（RecordErrors TOO_LARGE/TOO_SMALL/NEGATIVE/UNSUPPORTED_PACKET_LENGTH_FIELD_LENGTH/DECODE_LENGTH_IS_TOO_LONG/FIELD_IS_MANDATORY/UNKNOWN_OBJ_TYPE/ATTRIBUTE_NOT_IMPLEMENTED 逐码）；**(c)** 缓冲投影 = buffer.mbt ByteWriter/ByteReader 可增长数组 write/read-index 面（ByteBufBinaryDataReader/Writer=宿主唯一 ByteBuf 触点，裁决注入接口）；**(d)** framing = FrameConfig（max_frame_length/length_field_offset/length_field_length∈{1,2,3,4,8}/length_adjustment/initial_bytes_to_strip=0 硬限/length_endian）+ encode_frame（:216 encodeToBuf 镜像：零区→体→writerIndex 回退回填 `endIndex - endOffset - adjustment`，Netty 定宽低位截断）+ decode_frame（:167 单帧面，粘包/拆包累积=宿主）；**(e)** moon.mod 按 owner 行声明 nop-core + nop-record、src/codec 包级实测零 import（record face=局部闭面 schema/value structs、type decider=注入闭包）——WI11「声明未消费」登记。新 module §4.4 元数据（repository=""、source="src"、preferred_target="wasm"）；moon.work 第 56 member；INV-C1~C6 包头注 + 包 README + module README（关键发现四条 + 7 文件探针钉表 + 降级表 10 行）+ `moon info` mbti ×1（gitignored，二次运行无 diff）；19 测试（缓冲 be/le+f64 位投影 1 / 标量向量 3 / FixedStr+LV+类型不匹配 3 / framing 矩阵+too-large+too-small+negative 4 / truncated+unsupported+strip 3 / record roundtrip+missing+type-mismatch+空 4 / packet 闭链 1）。门禁 11 键全 pass（见 Verification）；RAW 尾行 uniform +19。偏差：①encode_frame 对 `体长 - adjustment < 0` 显式 FieldLengthNegative 失败（上游 encode 路径假定为正、Netty 定宽截断——显式失败投影，frame.mbt 注释载）；②FLOAT(f32) 标量编码超子集（工具链无 f32 位投影 API）——DOUBLE 承载，module README 降级表登记；③lengthFieldCodec（自定义长度字段编解码）超子集——固定 1/2/3/4/8 定宽（8=有符号 long 同上游 getLong）；④snapshot payload 哈希算法 = sha256(concat(各 path 文件字节, paths 表序))，plan 文件取**不含回执行（`- pass`/`- payload` 行）**的形态参与（回执行自引用排除，WI17 先例扩展：proof 行不参与哈希以闭自指环）；⑤Phase 2 复审不自签——复审回执留 nef24-reverifier。


- 2026-12-28：复审 pass（附 P1 快照定点）#reverify-nef24-reverifier-1-7b30e527（nef24-reverifier 冷启动独立，零编辑）：闭裁决 (a)-(e) 逐项上游 pin 5b0e96ca 亲验全 pass（determine_packet_length vs :96-161 判定链逐步镜像（UNDETERMINED_LENGTH 单帧投影/宿主累积）；encode_frame vs :216-233 回填算术独立复算（adjustment=-4 body=3 lfl=2→raw=7→decode 5=实际字节，低位截断）；widths 1/2/3/4 无符号+8 有符号长=getUnadjustedFrameLength:252-269 default→UNSUPPORTED；标量子集 LV/FixedStr pad 语义；RecordErrors 十变体逐码行号注释核验；零 import grep+WI11/§6.6 改名行/moon.work 56th）；偏差①②③⑤ sound（④见 P1）；实质抽检 pass（framing 9 配置矩阵×roundtrip/u32 全程 Int64 载体/截断→NoEnoughData）；门禁全复跑 exit 0（1706/1667=1663+4/1669/1711=1709+2、member、moon info 无 diff、age-docs/counts/receipt-format/log-order）；nit（P3）：计划 9-java 清单漏 ProxyHandler.java（同纯 Netty 传输，裁决不受影响）；**P1 快照定点（偏差④实证）**：plan 载 payload=fe5067fd…/base=f6fcab5e…（WI23 payload 非 git commit，`git cat-file -t` 失败，工具不可复现——执行者用了自述算法非 commit-plan --snapshot）；工具实测 payload=7b30e52772ee78532a8805191d10a48f53dfdf207dcc3242e6e41c5c2bcf7a0e base=caf309e53504b77838772e82a8656e593abba574——收口须以工具输出重落 payload/pass 行后再 completed（教训候选：偏差④自述哈希算法与工具产物背离，lesson-10 族）
## Closure
- dispatch audit #audit-nef24-closure-auditor-1-f5d62324 to nef24-closure-auditor
- accepted #audit-nef24-closure-auditor-1-f5d62324: 2026-12-28 WI24 nop-record-codec（ISS-0022 改名）冷启动独立收口审计 pass（nef24-closure-auditor 零编辑，HEAD caf309e5）：snapshot 14 声明路径逐位复现 payload=7a4b1a2e9c2ae1d4c052b09bb4388b744fc3a58c6b98fe8a2fd800881aa31912 base=caf309e5（执行者偏差④自述哈希→工具产物重锚：reverifier P1 在案，复审回执散文载教训注记——lesson-10 族：固定点必须用 commit-plan 工具输出）；实质抽检全 pass（determine_packet_length 判定链 :96-161 逐步序；encode_frame 回填算术 adjustment=-4 独立复算自洽+低 N 位截断；标量子集 TU8..TI64/TF64/TBool/TFixedStr 0x20 pad/LV len<=0→empty；CodecError 十变体 RecordErrors 逐码+NoEnoughData=宿主累积投影；零 import（仅 moonbitlang/core utf8）+WI11 登记/§6.6 改名行/moon.work 56th/log WI24 节）；回执面 pass（9 pass 行+payload 行直置 Verification、复审回执 #reverify-nef24-reverifier-1-7b30e527 含 P1 修定散文、Draft Review 机读对 canonical、Executor 在案、Independence 五方互异、plan-status exit 0、receipt-format 16 plans 0 malformed）；复跑 moon check --deny-warn(221 tasks)/moon fmt --check/age-docs 三检 exit 0、js 1669/1669。roadmap WI24 勾选 post-commit（payload 外）。 payload=7a4b1a2e9c2ae1d4c052b09bb4388b744fc3a58c6b98fe8a2fd800881aa31912 ownership=whole-files



## Deferred But Adjudicated

（Netty ChannelHandler/EventLoop → 宿主；网络传输/连接管理 → 宿主；未圈定面 → 后续 WI 扩展）
