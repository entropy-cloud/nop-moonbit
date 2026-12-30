---
status: active
mission: nop-engine-compat
work-item: WI16
verify: [moon-check, moon-check-all, moon-fmt, moon-test-all, moon-test-record-codec, moon-test-record, moon-info, digest-consistency, report-cli, age-docs, plan-check, check-support-matrix]
---

# 2026-12-30-11200-wi16-binary-record-codec-format-conversion-compat-plan 二进制 record 编解码与格式转换外部契约兼容

> 来源：`docs/roadmaps/nop-engine-compat-roadmap.md` M2-WI16；设计：`docs/architecture/nop-compatibility-work-slicing.md` §4.3；Owner doc：`docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`
> 相关：依赖 nop-engines-formats WI24 ✓（`modules/nop-record-codec/`，ISS-0022 改名交付）、nop-parity-acceptance WI1 ✓——均已在 roadmap 勾选；同 roadmap WI1–WI15 全部 ✓。
> 协调者范围基线（planning probe 2026-12-30，实探在案）：(1) **诚实范围裁决**：MoonBit 侧二进制 record 能力 = `nop-record-codec` src/codec 单包 README 闭裁决 (a)–(e)——纯逻辑有界子集（framing length-field 前缀逐判定链镜像、ByteWriter/ByteReader 数组缓冲投影、定宽标量 be/le 1/2/3/4/8 + f64、FixedStr/LV 字段编码、RecordSchema/FieldValue record 闭面 encode/decode、CodecError 十变体逐码投影）；Netty 传输/ChannelHandler/粘包累积/ByteBuf、RecordObjectMeta 元模型驱动、type decider IEvalFunction 注入求值器、lengthFieldCodec 自定义、FLOAT(f32)、BitmapTag/CountArray/Dyn*/EOL/Static/Bean codec 全家、字段 hooks = 宿主或超子集降级（README 降级表在案）。本计划交付**契约层证据 + 可复用夹具 + 格式转换面证据**，不承诺二进制 wire 文件字节级 parity。(2) **通道冻结口径**：冻结 suite v1.1.0 零 binary/record-encoding driver/case；kernel-cli 子命令族 gen/convert/validate + watch/watch-zip/dbmigration 族，均无 binary record 编解码可达通道（ISS-0054 族；评审 P2-1 勘误：非「仅三子命令」）——二进制 wire parity 通道不可达，如实登记 channel-gap，不落 case、不伪装。(3) **格式转换面归属**：文本格式转换（XML/YAML/JSON record-mapping convert）已由本 roadmap WI6 + `nop-record` src/convert（cli:convert 面）交付——本计划不重复；本计划的「格式转换」= §4.3 语义：二进制帧 ↔ RecordValue 闭面往返 + 闭面 RecordValue → JSON 文本投影的外部可观察结果与损失规则（可复用 `nop-record` 已交付 StdDataType 转换矩阵面，零新宿主实现）。(4) 套件实态：runner 矩阵 8 surfaces + format 登记条目均 not-run(missing-capability)、caseOverrides 恒 10 → **本计划零 runner adapter、零 caseOverride 翻转**；format surface note 由本计划续写 WI16 carrier 口径（WI7/WI15 先例同形），不新增 surface。(5) payload 卫生：日志/回执 prose 不得内联完整 payload hash；receipt 节内不预写任何语法形行。(6) 独立性：本 roadmap WI1–WI15 全部历史 actor（neng1–neng6 前缀五元组 + eng-wi7 四 actor + eng-wi15 四 actor）列入本计划冷启动审计者排除清单。(7) worktree `../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`）；`nop-compat/suite/` 只读镜像零字节改动；Nop 侧全程只读。(8) open questions 裁定：plan-id `11200`（实探空位）；上游测试资源按「衍生向量 + 行锚标注、不字面拷贝」裁定（授权边界，open question 1）；owner doc §1/§4 旧名行不动、新 § 内以命名注记承接（open question 2）；format surface note 续写执行首日 guard 实跑定案（open question 3）；FLOAT(f32) 仅显式标注损失点向量、不新增位级投影（open question 4）。

## Current Baseline

- **MoonBit 侧实态（实探）**：`modules/nop-record-codec/src/codec`（buffer/frame/scalar/record/errors 五面 + codec_wbtest.mbt 19 测试，INV-C1~C6 包 README 钉定；module README 含 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 探针锚表 + ISS-0022 改名裁决 + 降级表）。`modules/nop-record` src/model + src/mapping + src/convert（WI23/WI9 交付；convert 面锚 Nop @ `cc59fa9ab0` cli:convert 全链）。两 module 均**无 WI7/WI15 形「Contract fixture roster」命名向量组**——本计划补契约向量夹具命名组。
- **上游实态（实探，pin `5b0e96ca`）**：`nop-format/nop-record-netty` 9 main java 全为 Netty 传输面（无字节编解码面=宿主）；真编解码面在 `nop-record` codec/impl/`ModelBasedPacketCodec.java`（framing 判定链/encode 回填）+ serialization/`ModelBasedBinaryRecordSerializer`/`ModelBasedBinaryRecordDeserializer` + LVFieldBinaryCodec/AbstractFixedLengthAsciiCodec + RecordErrors 码表。上游测试资源在案：`nop-record/src/test/resources/_vfs/test/record/`（test.packet-codec.xml + 19 个 *.record-file.xml 模型 + demo/eq/streaming 家族）与两个 codec 测试类——只读 oracle 素材，可作向量推导锚，不拷贝进仓（衍生向量 + 行锚标注）。
- **套件与 runner 实态（实探）**：`nop-compat/suite/` v1.1.0 零 binary/record-encoding driver/case；`support-matrix.json` 8 surfaces + format 登记条目均 not-run(missing-capability)；caseOverrides 恒 10；runner 无 binary adapter。INV-WI1-R1 禁止注册未声明 driver。
- **格式转换面归属（实探）**：suite `cli:convert` record-mapping 文本 case 已由 WI6/nop-record convert 承接；WI16 不触碰该面，交叉引用 only。
- **owner doc 实态（实探）**：`data-formats-and-records.md` 现有 §1–§8（§6 WI7 + D-1–D-12、§7 WI15 + 缺失 module 边界 + D-13–D-27、§8 证据）；§1/§4 仍按上游名写 `nop-record-netty`（ISS-0022 改名交付态未注记）——本计划在新 § 内以命名注记承接，不改写历史行。偏差清单 D 序号现至 **D-27**，本计划自 **D-28** 续号（源 = nop-record-codec module README 降级表）。
- **ISS-0054 边界**：items 1/2 OPEN——二进制 record 无 kernel-cli/quarkus 外部可达通道同族；本计划零触碰 Nop 侧、全程只读 oracle。
- **先例契约面**：WI7（§6）、WI15（§7 + 命名向量组 + note 续写 + 缺失 module 边界）——本计划为同 doc § 兄弟节，口径互补不重叠。

## Goals

- **owner doc 新 § 就位**：二进制 record 编解码与格式转换契约裁决落 owner doc 新 §（四态裁决表：支持 / 显式拒绝 / channel-gap / Deferred，current-tense；Nop 侧只读探针锚定），与 §6/§7 同形。覆盖：framing 契约面逐项（lengthFieldLength 1|2|3|4|8 闭域、offset/adjustment/initialBytesToStrip 非零拒绝、lengthEndian 缺省投影、帧长判定链 negative/too-small/too-large、encode 零填充+回填+字段宽度内低位截断）、缓冲投影面（ByteWriter/ByteReader be/le 定宽家族 + f64 位投影）、标量/字段编码面（TU8–TI64/TF64/TBool/FixedStr(n) 补空格/超长失败、LV len<=0 空 / len>length 拒绝）、record 闭面（schema 序字段编码、FieldMissing/UnknownFieldType 拒绝）、格式转换面（二进制帧 ↔ RecordValue 闭面往返 + RecordValue → JSON 投影的损失规则）；宿主排除登记；ISS-0022 命名注记；`not-run(missing-capability)` wire 通道唯一 carrier 登记与重开条件；可复用夹具清单与使用口径。含偏差清单（自 D-28 续号）。
- **可复用夹具交付**：codec 契约向量固化为命名向量组（codec-frame framing 参数矩阵×endian×offset×adjustment + 判定链逐分支、codec-buffer 定宽往返、codec-scalar 标量族闭域、codec-field FixedStr/LV、codec-record schema 序往返、codec-convert 帧↔RecordValue↔JSON 投影往返），沿用 WI15 内联 wbtest 命名组先例（独立 `codec_contract_fixtures_wbtest.mbt`），每向量带上游行锚与 `[V]/[S]/[U]` 等级，WI8/WI10 可按名引用。
- **显式拒绝/边界面完整一致**：宿主面、FLOAT(f32) 超子集降级、wire 通道不可达、畸形输入全部 fail-loud 登记，绝不静默降级或冒充兼容；format surface note 续写 WI16 carrier 口径。
- 证据：codec 契约向量全绿 + 矩阵守卫 + 全树门禁不回退 + owner doc 锚点自证。

## Non-Goals

- Nop 参考实现任何代码变更（ISS-0054 items 1/2 OPEN；Nop 侧全程只读）。
- `nop-compat/suite/` 只读镜像的任何直接修改；binary driver/case 扩容走 nop-parity-acceptance carrier。
- Netty 传输、粘包/拆包累积、ByteBuf、`RecordObjectMeta` 元模型驱动、IEvalFunction type decider/hooks、`BitmapTag/CountArray/Dyn*/EOL/Static/Bean` codec、`lengthFieldCodec` 的实现（宿主/超子集面；本计划只登记，不实现）。
- 文本格式转换（record-mapping XML/YAML/JSON convert）重复实现——WI6 + `nop-record` src/convert 已交付（交叉引用 only）。
- runner binary/format driver adapter 与 caseOverride 翻转（INV-WI1-R1）。
- 上游测试资源的字面拷贝入仓——只作只读推导锚。
- report 竖切片（归 WI8）、record-mapping 语义（归 WI6）、WI7/WI15 契约（已交付，交叉引用 only）。

## Task Route

- 类型：`implementation`（二进制 record 编解码契约投影证据 + 可复用夹具 + 格式转换面证据 + 通道边界登记）
- Owner Docs：`docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`（新 § 裁决表）、`docs/architecture/nop-compatibility-work-slicing.md` §4.3（设计）、`docs/architecture/nop-compat-suite.md`、`modules/nop-record-codec/README.mbt.md`、`modules/nop-record-codec/src/codec/README.mbt.md`、`modules/nop-record/README.mbt.md`
- Skill Selection Basis: `nop-git`；评审期可选用 `nop-grillme`。

## Infrastructure And Config Prereqs

工作必须在专属 worktree 执行：`../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`，自当期分支头含 WI15 交付分叉——Phase 1 首日显式确认/创建），主 checkout 不触碰；日志写 `docs/logs/{year}/{month}-{day}-nop-engine-compat.md`（slug 后缀）。

| key | command |
| --- | --- |
| `moon-check` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn` |
| `moon-check-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon check --deny-warn --target all` |
| `moon-fmt` | `export PATH="$HOME/.moon/bin:$PATH" && moon fmt --check` |
| `moon-test-all` | `export PATH="$HOME/.moon/bin:$PATH" && moon test --target all` |
| `moon-test-record-codec` | `cd modules/nop-record-codec && moon test --target all` |
| `moon-test-record` | `cd modules/nop-record && moon test --target all` |
| `moon-info` | `cd modules/nop-record-codec && moon info && cd ../nop-record && moon info` |
| `digest-consistency` | `node nop-compat/tools/check-digest-consistency.mjs` |
| `report-cli` | `export PATH="$HOME/.moon/bin:$PATH" && moon run nop-compat/report-cli` |
| `age-docs` | `node tools/check-doc-references.mjs && node tools/check-doc-timeliness.mjs && node tools/check-docs-garbled.mjs --blocking` |
| `plan-check` | `node tools/plan-status.mjs --check docs/plans/nop-engine-compat/2026-12-30-11200-wi16-binary-record-codec-format-conversion-compat-plan.md` |
| `check-support-matrix` | `node nop-compat/tools/check-support-matrix.mjs nop-compat/suite nop-compat/runner/support-matrix.json --report nop-compat/reports/latest.json` |

intra-phase guard（frontmatter 清单外显式路径守卫）：`node nop-compat/tools/check-support-matrix.mjs nop-compat/suite nop-compat/runner/support-matrix.json --report nop-compat/reports/latest.json`。Nop 侧 oracle（全程只读）：固定 checkout `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（@ `cc59fa9a`）与 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin `5b0e96ca`）；探针工作区在 gitignored `_tmp/`；可重放探针产物（lesson 12 增补口径）原样落 owner doc 锚。无端口/数据库/密钥前置。

## Phase 1 — 语义契约裁决：Nop 侧只读探针 + 四态裁决表落 owner doc

Targets: `docs/moonbit-guide/05-nop-platform/data-formats-and-records.md`（新 §），`docs/logs/{year}/{month}-{day}-nop-engine-compat.md`
Skill: none

- [x] 新增：Nop 侧只读语义探针（pin `5b0e96ca` / `cc59fa9a` checkout，仅补漏），逐项取证并钉实名锚：上游 `ModelBasedPacketCodec` framing 判定链/encode 回填逐行复核、`ModelBasedBinaryRecordSerializer/Deserializer` 字段序/type decider 面、LVFieldBinaryCodec/AbstractFixedLengthAsciiCodec 边界、RecordErrors 码表逐码、`nop-record-netty` 9 main java 宿主面复核、上游测试资源清单存在性与可推导性探针、kernel-cli/quarkus 子命令族与 binary record 通道缺失的存在性探针（表述以 P2-1 勘误口径）。**证据规则：每个裁决行锚实名文件/行号/冻结 case 口径；无法确证如实标 `unverified`。**
- [x] 新增：MoonBit 侧实态探针（只读）：`nop-record-codec` 现有 face（INV-C1~C6 + 19 测试）与 §4.3 分片义务的逐项缺口清单——「往返损失规则」在闭面子集上的可交付投影面裁决（frame encode/decode 往返、标量/FixedStr/LV 往返、record 闭面往返、帧↔RecordValue↔JSON 转换往返与损失点），产出夹具落位候选清单供 Phase 2/3 裁决。
- [x] 决策：四态裁决表逐构造落 owner doc 新 §（current-tense）：支持面、显式拒绝面（畸形输入 typed 拒绝形——TooLarge/TooSmall/Negative/Unsupported/NoEnoughData/AttributeNotImplemented/FieldMissing/UnknownFieldType/FixedStr 超长/LV 超长）、channel-gap 行（wire 通道不可达 + 宿主面 + 未取 codec 族——唯一 carrier 登记）、Deferred 行（reopening event = ISS-0054 类人类批准或 parity carrier 扩容或 nop-record-codec 扩面 WI）；含偏差清单表（自 D-28 续号）与可复用夹具清单占位。
- [x] 证明：裁决表每行可溯源；`digest-consistency` exit 0；`age-docs` exit 0；`plan-check` exit 0。

Exit Criteria:

- [x] owner doc 新 § 就位：四态裁决表 + 偏差清单 + 夹具清单占位 + 探针证据锚，冷启动读者可据此执行 Phase 2/3。
- [x] 「Owner-doc update required」已由本 Phase 本体满足；新风险项按 `docs/age-guides/issue-writing.md` 登记（不新开 issue 则显式声明无需）。
- [x] `docs/logs/` 更新（裁决记录一节）。

## Phase 2 — 编解码契约层证据 + 可复用夹具（nop-record-codec）

Targets: `modules/nop-record-codec/src/codec/`（契约向量夹具），module README/INV
Skill: nop-git

Phase 首日显式动作：确认 roadmap 专属 worktree `../worktrees/nop-moonbit-engine-compat`（branch `nop-engine-compat`）。

- [x] 决策：夹具组织形裁决（执行首日定案写入 Execution 记录）：契约向量按 §4.3 分片命名成组（codec-frame/codec-buffer/codec-scalar/codec-field/codec-record），沿用 WI15 内联 wbtest 命名组先例（独立 `codec_contract_fixtures_wbtest.mbt`），每向量带上游行锚注释与 `[V]/[S]/[U]` 等级标注，供 WI8/WI10 引用。
- [x] 新增：codec 契约向量夹具——framing 参数矩阵×endian×offset×adjustment + 判定链逐分支、定宽 be/le 家族 + f64 位投影、标量闭域、FixedStr 补空格/超长失败 + LV 空/超长拒绝、schema 序往返 + FieldMissing/UnknownFieldType；「字节编码一致/往返损失规则」以纯逻辑可交付面声明（Netty 传输/ByteBuf/累积 = 宿主，fail-loud 不实现）；FLOAT(f32) DOUBLE 承载损失点向量显式标注。
- [x] 证明：`moon-test-record-codec` 契约向量全绿（含显式宿主边界声明形）；`moon-check`/`moon-check-all`/`moon-fmt`/`moon-info` exit 0。

Exit Criteria:

- [x] codec 契约层夹具落地：向量组可被外部 WI 按名引用，锚点与等级齐备。
- [x] module README/INV 更新（夹具清单节 + 宿主排除项重申）。
- [x] `docs/logs/` 更新（实现一节）。

## Phase 3 — 格式转换面证据 + 通道边界登记/矩阵口径闭合

Targets: `modules/nop-record-codec/src/codec/`（转换向量），`nop-compat/runner/support-matrix.json`（format surface note 续写），`nop-compat/runner/README.md`
Skill: nop-git

- [x] 新增：格式转换契约向量夹具——codec-convert 组：二进制帧 → RecordValue → JSON 文本投影往返与损失规则钉定（复用 `nop-record` StdDataType 转换矩阵面；嵌入字段/嵌套 record/空 record/零字段 schema 形；转换损失点逐项显式标注），宿主面显式拒绝声明形。
- [x] 新增：通道边界登记——owner doc 新 § 内 `not-run(missing-capability)` 唯一 carrier 行（wire parity 通道不可达，ISS-0054 族行锚；重开条件在案）；`support-matrix.json` format surface note 续写 WI16 carrier 口径（零 caseOverride、不动既有条目；guard 实跑 exit 0——执行首日验证兼容，不兼容则登记位置改 owner-doc-only 并记录裁决）。
- [x] 证明：runner 侧零 adapter 零翻转实证（registry_generated.mbt 零 diff）；`moon-test-record-codec`/`moon-test-record` 全绿；`moon-check`/`moon-check-all`/`moon-fmt` exit 0；`report-cli` 报告 suiteVersion/digest 一致且 caseOverrides 恒 10。

Exit Criteria:

- [x] 格式转换面夹具落地 + wire 通道边界登记就位（one fact, one surface）。
- [x] `nop-compat/runner/README.md` 更新（format surface note 续写面说明）。
- [x] `docs/logs/` 更新（矩阵/登记一节）。

## Phase 4 — 证据固化 + 全树验证 + 冷启动独立审计收口

Targets: 契约测试向量（Phase 2/3 已落），`nop-compat/reports/latest.json`（如再生则入库），本计划
Skill: none

- [x] 证明：`moon-test-all` 全树四后端不回退（RAW 尾行计数记录 + `node tools/check-test-counts.mjs <counts>` exit 0，新基线计数实记）；`digest-consistency` exit 0；`age-docs` exit 0；`plan-check` exit 0。
- [x] 证明：证据等级 `[V]/[S]/[U]` 逐条标注；channel-gap 事实与「无 case 面不宣称兼容」写入 owner doc § 与执行记录；§4.3 交付口径声明 = 契约层证据 + 可复用夹具 + 通道边界登记（非 wire 字节 parity）。
- [x] 独立复审（冷启动子代理，命名排除 neng1–neng6 全部前缀 actor、eng-wi7 四 actor、eng-wi15 四 actor 及本计划起草者/执行者）：复核 codec 夹具向量锚点自证、矩阵 format note 口径、owner doc 裁决表与通道边界登记行、payload 不动点卫生、suite 镜像零改动 → 复审回执。
- [x] Follow-up（晋升触发器：ISS-0054 获批解锁 binary 通道，或 parity carrier 落 binary driver/case，或 nop-record-codec 扩面 WI 立项）：登记触发条件于 Deferred 段与 owner doc §。
- [x] 证明：复审通过（re-audit-until-pass；cold-start auditor 须异于本 roadmap WI1–WI15 全部历史 actor）；`node tools/check-plan-receipt-format.mjs` 0 malformed。

Exit Criteria:

- [x] 全部门禁 key（frontmatter `verify` 全清单）实跑 exit 0 并落 `## Verification` pass 行；scoped 面如实标注。
- [x] `nop-compat/suite/` 只读镜像零字节改动（实证 + 审计者复核）。
- [x] closure audit 由冷启动独立第三方出具 accepted 回执；record-note 评估完成（显式判定随交付落日志）。
- [x] `docs/logs/` 更新（验证收口一节）。

## Execution

- Executor: eng-wi16-executor
- **Phase 4 prep（runId exec-wi16-4-*，moon 0.1.20261207）**：全部门禁 key（frontmatter `verify` 12 项）实跑 exit 0，pass 行落 `## Verification`（wasm 2517/2517、wasm-gc 2460/2456+4 unsupported、js 2462/2462、native 2522/2520+2 unsupported；`check-test-counts.mjs 2517,2460,2462,2522` exit 0）；`moon info` 双包零 tracked mbti diff；`report-cli` regen 逐字节一致（caseOverrides 恒 10）；payload 双跑复现（fixed point）。复审 dispatch（Phase 4 box 3）与复审通过 box 留待冷启动独立审计者。
- **Phase 1 首日裁决（2026-12-30，worktree branch `nop-engine-compat` @ 07e5d40 起）**：
  - 新 § 编号钉定 = **§9**（P2-3；紧跟 §8 证据，与 §6/§7 同形兄弟节）。
  - P2-2 修正清单实测：上游测试资源路径 = `nop-format/nop-record/src/test/resources/_vfs/test/record/`，28 entries（`demo.record-file.xml` 1 + `test-*.record-file.xml` 19 + `test.record-file.xml`/`test.packet-codec.xml`/`test.record-file.xlsx`/`test.txt` + `tpl/` 4 record-template）；codec 测试类 7 个。
  - P2-1 口径实测：kernel-cli `KernelMainCommand` 子命令族 = gen/convert/validate；quarkus `nop-cli-core` 族另含 watch/watch-zip/dbmigration(11)；两棵 cli 树 grep binary-record 仅 `nop-vfs-index.txt` 模型类型注册条目，零 binary 编解码通道。
  - Nop 探针 RAW 落 Nop 侧 gitignored `_tmp/wi16-probe/`（probe-raw.log + ModelBasedPacketCodec.java + netty-main-java.txt + test-resources.txt；pin `5b0e96ca` 为 HEAD `bea260e40349` 祖先亲验，全部经 `git show 5b0e96ca:` 取证）。
  - owner doc §9 就位（四态表 6 支持 + 3 显式拒绝 + 3 channel-gap + 1 Deferred；偏差 D-28–D-36 自 README 降级表续号；夹具清单占位；ISS-0022 命名注记）。Phase 1 门禁：digest-consistency/plan-check/check-log-order exit 0；age-docs 三检查 exit 0（refs 172 docs——初跑因 `modules/…​.md` 反引号路径锚非 checker rootRelative 前缀 exit 1，改模块名 + 「module README」措辞后 exit 0）。

## Independence Record

- 计划作者：eng-wi16-planner · 计划评审：eng-wi16-plan-reviewer · 执行者：eng-wi16-executor · 复审/收口审计：eng-wi16-fix-auditor（五方互异；均排除 neng1–neng6 全部历史 actor、eng-wi7 四 actor 与 eng-wi15 四 actor）

## Draft Review Record

- dispatch review #review-20261230-2026-12-30-11200-wi16-binary-record-codec-format-conversion-compat-plan-1-9e7406ff to eng-wi16-plan-reviewer
- 2026-12-30：iteration 1，共识 pass #review-20261230-2026-12-30-11200-wi16-binary-record-codec-format-conversion-compat-plan-1-9e7406ff
  （冷启动复核：§4.3 义务逐条对读全覆盖；「格式转换 = 帧↔RecordValue↔JSON 投影、不重复 WI6 record-mapping」与 §4.3 一致非欠交付；nop-record-codec 五面 + 19 测试 + README 降级表宿主行在案；上游 @ 5b0e96ca（HEAD 祖先）codec 面全在、nop-record-netty 9 main java、test resources 在案；suite 零 binary driver/case；8 surfaces + format note；D 序至 D-27；ISS-0054 open；12 keys 全真实且 plan-status PASS、receipt 节净空。3 P2 执行期折叠：P2-1 kernel-cli 子命令表述勘误（已折叠入基线 (2)）；P2-2 上游测试资源路径/计数修正（执行探针以实际清单 nop-format/nop-record/…、demo+19 test-*.record-file.xml 为准）；P2-3 新 § 编号首日显式钉定（建议 §9，写入 Phase 1 决策）。2 minor：m1 §4.3 phase 3 义务并入 Phase 1–2（WI15 m2 同形可接受）；m2 check-support-matrix 补表行（已折叠）。status 可翻 active。）

## Verification

- pass moon-check exec-wi16-4-1 exit=0 payload=19ae2ac45aa84d34375ac3b28b53ed8275949b8fcc5e8111679461ff804f928b
- pass moon-check-all exec-wi16-4-2 exit=0 payload=19ae2ac45aa84d34375ac3b28b53ed8275949b8fcc5e8111679461ff804f928b
- pass moon-fmt exec-wi16-4-3 exit=0 payload=19ae2ac45aa84d34375ac3b28b53ed8275949b8fcc5e8111679461ff804f928b
- pass moon-test-all exec-wi16-4-4 exit=0 payload=19ae2ac45aa84d34375ac3b28b53ed8275949b8fcc5e8111679461ff804f928b
- pass moon-test-record-codec exec-wi16-4-5 exit=0 payload=19ae2ac45aa84d34375ac3b28b53ed8275949b8fcc5e8111679461ff804f928b
- pass moon-test-record exec-wi16-4-6 exit=0 payload=19ae2ac45aa84d34375ac3b28b53ed8275949b8fcc5e8111679461ff804f928b
- pass moon-info exec-wi16-4-7 exit=0 payload=19ae2ac45aa84d34375ac3b28b53ed8275949b8fcc5e8111679461ff804f928b
- pass digest-consistency exec-wi16-4-8 exit=0 payload=19ae2ac45aa84d34375ac3b28b53ed8275949b8fcc5e8111679461ff804f928b
- pass report-cli exec-wi16-4-9 exit=0 payload=19ae2ac45aa84d34375ac3b28b53ed8275949b8fcc5e8111679461ff804f928b
- pass age-docs exec-wi16-4-10 exit=0 payload=19ae2ac45aa84d34375ac3b28b53ed8275949b8fcc5e8111679461ff804f928b
- pass plan-check exec-wi16-4-11 exit=0 payload=19ae2ac45aa84d34375ac3b28b53ed8275949b8fcc5e8111679461ff804f928b
- pass check-support-matrix exec-wi16-4-12 exit=0 payload=19ae2ac45aa84d34375ac3b28b53ed8275949b8fcc5e8111679461ff804f928b
- payload 19ae2ac45aa84d34375ac3b28b53ed8275949b8fcc5e8111679461ff804f928b base=07e5d40ea133d08b8173594cd767b926dbd04440 paths=["docs/logs/2026/12-30-nop-engine-compat.md","docs/moonbit-guide/05-nop-platform/data-formats-and-records.md","docs/plans/nop-engine-compat/2026-12-30-11200-wi16-binary-record-codec-format-conversion-compat-plan.md","modules/nop-record-codec/src/codec/README.mbt.md","modules/nop-record-codec/src/codec/codec_contract_fixtures_wbtest.mbt","nop-compat/runner/README.md","nop-compat/runner/support-matrix.json"]

门禁实跑（moon 0.1.20261207，全树四后端不回退）：`moon test --target all` RAW tails = wasm 2517/2517、wasm-gc 2460 总量/2456 passed + 4 unsupported（存量）、js 2462/2462、native 2522 总量/2520 passed + 2 unsupported（存量）；`check-test-counts.mjs 2517,2460,2462,2522` exit 0。`report-cli` regen 后 `reports/latest.json` md5 逐字节一致（caseOverrides 恒 10）；`registry_generated.mbt` 零 diff；suite 只读镜像零字节改动。§4.3 交付口径 = 契约层证据 + 可复用夹具 + 通道边界登记（非 wire 字节 parity）；channel-gap 事实与「无 case 面不宣称兼容」落 owner doc §9。

## Closure

- dispatch audit #audit-20261230-2026-12-30-11200-wi16-binary-record-codec-format-conversion-compat-plan-1-d41a7e29 to eng-wi16-fix-auditor
- accepted #audit-20261230-2026-12-30-11200-wi16-binary-record-codec-format-conversion-compat-plan-1-d41a7e29: 复审 FIX AUDIT VERDICT pass（contract-layer + fixtures + boundary-registration 计划全项核实：上游锚 @pin 5b0e96ca git show 自证全命中（framing 判定链/encode 回填/writeField0·readField0/LV/FixedStr/RecordErrors 十码/9 netty main java/28 entries 修正清单/kernel-cli 子命令族）；夹具 6 组 7 测试独立重算 5 处全中（300&0xFF=0x2C、LV 0x10000 拒绝、schema 序字节 01 02 78 79 20、codec-convert JSON 精确字面量、FixedStr 超长）；owner doc §9 无编号冲突、D-28–D-36 续号、wire 单 carrier 三重开条件；矩阵 note 1 行外科式 diff、caseOverrides 恒10、registry 零 diff；十二键 RAW 实跑全绿 2517/2456+4/2462/2520+2；payload ba8bcc16… 7 路径双跑复现、12+1 行全携现值、16 项身份排除零匹配、prose 零完整 hash。1 minor 化妆级（夹具头注释组枚举缺 codec-convert，自节注释+双 roster 覆盖）不阻塞）payload=19ae2ac45aa84d34375ac3b28b53ed8275949b8fcc5e8111679461ff804f928b ownership=whole-files

## Deferred But Adjudicated

### 二进制 wire 字节级 parity（宿主面：Netty 传输/ByteBuf/累积；通道面：冻结 suite 零 binary driver/case）

- 分类：`watch-only residual`（channel-gap 面——kernel-cli/quarkus 无 binary record 可达通道，ISS-0054 族；module README 闭裁决宿主排除面）
- 未阻塞结项的原因：无确定性外部 oracle 通道（ISS-0054 items 1/2 OPEN）；冻结口径如实登记，不落 case，不冒充兼容。
- 需要后续计划：`no`（reopening event：ISS-0054 类人类批准或宿主传输能力立项后，经 parity carrier 另立计划）

### 宿主/超子集 codec 面（元模型驱动、type decider、BitmapTag/CountArray/Dyn*/EOL/Static/Bean、lengthFieldCodec、FLOAT f32）

- 分类：`watch-only residual`（missing-capability 面——module README 降级表已钉定；唯一 carrier 已登记）
- 未阻塞结项的原因：无 MoonBit carrier 且无兼容通道；显式登记 + 重开条件满足「不静默裁剪」义务。
- 需要后续计划：`yes`（Next plan: 触发条件 = nop-record-codec 扩面 WI 经 nop-engines-formats 立项交付后承接）

### binary driver/case 扩容

- 分类：`watch-only residual`
- 未阻塞结项的原因：冻结 suite v1.1.0 无 binary driver/case；扩容需 Nop 侧套件流程（nop-parity-acceptance carrier）。
- 需要后续计划：`yes`（Next plan: 触发条件 = nop-parity-acceptance 落 binary surface 扩容 case 载体后另立计划）

### 上游测试资源（*.record-file.xml 模型族）的深度消费

- 分类：`out-of-scope improvement`
- 未阻塞结项的原因：本计划只以存在性/可推导性探针 + 衍生向量行锚消费；元模型驱动面 = 宿主/扩面载体，非本片闭面。
- 需要后续计划：`no`（归 nop-record-codec 扩面 WI 载体）
