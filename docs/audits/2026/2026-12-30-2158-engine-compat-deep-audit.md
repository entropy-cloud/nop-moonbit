# Deep Audit — nop-engine-compat WI10（业务引擎/数据引擎/交换格式/协议面/报表竖切片交付）

- Auditor: eng-wi10-deep-auditor（冷启动独立深度审计者，2026-12-30）
- Cold-start declaration: 本审计者未起草、未评审、未执行任何被审计划；全部结论由本仓证据与只读 oracle 独立重推导。身份排除已遵守：与 neng1–neng6 全部历史 actor、eng-wi7 四方（eng-wi7-planner/plan-reviewer/executor/fix-auditor）、eng-wi15 四方、eng-wi16 四方、eng-wi8 四方、eng-wi9 五方无任何身份重叠。
- Audit object: M2 已交付实现面 — WI6 record/convert（plan 2026-12-29-9100）、WI7 excel/ooxml（10500）、WI15 pdf/svg/markdown（10700）、WI16 binary codec（11200）、WI8 report 竖切片（11500）、WI9 mqtt 协议（11800）；owner doc `data-formats-and-records.md` §6/§7/§9/§10、`network-and-protocols.md` §8；八个夹具 wbtest 文件。
- Oracles（只读）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin `5b0e96ca2489…`，ancestry 本审计者复验 `git merge-base --is-ancestor` = true）与 `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（@ `cc59fa9a`）。

## Dimension A — DSL 求值语义（业务引擎 → 报表竖切片忠实消费）

**A1（对账通过）** 规则面 first-match/multiMatch（`modules/nop-rule/src/tree/tree.mbt:5/:14/:172-177`：声明序 first-match，仅 `multi_match=true` 继续收集）、决策矩阵 cross/NULL_ACTION（`matrix/matrix.mbt:107 cell_key` / `:138 cells.get` 缺格静默跳过 = NULL_ACTION）、8 聚合法闭集（`matrix.mbt:20-28` AggMin/Max/Sum/Avg/WeightedAvg/First/Last/List）。报表 slice-e2e（`report_slice_fixtures_wbtest.mbt:433-692`）忠实使用：规则树两叶（谓词叶 + 缺省叶）逐行 first-match；矩阵同域判定 `execute_matrix` 断言 hit + cell_key(0,0) 命中、(0,1)/(1,0)/(1,1) 缺格不报错——与 §10 四态表「缺格 NULL_ACTION」行一致。

**A2（对账通过）** 表达式注入闭包面：WI6 裁决 (d)（when/computeExpr/valueExpr/itemFilterExpr = IEvalFunction → 求值引擎归 dsl 载体，本侧为 EvalFn 注入声明面）与 WI8 slice-e2e 实现一致——`b_model.value_action = Some(rt => rt.field("amount"))` + `XptRuntime::make` 注入 field 闭包（:658-670）；mapping 段 `compute_expr` 闭包（:562-564）。宿主/可移植边界无越界：零表达式引擎本体落位于被审 module（grep 无 XLang 求值实现）。

**A3（对账通过）** 双钩子/复合键为 WI1 交付面（mapping before/afterMapping、matrix cell_key 复合键），slice 消费了 cell_key 复合键；before/afterMapping 钩子在 slice 未 exercised，但 §10 支持表把钩子锚在 WI1 夹具组先例（tree/matrix/model cases）而非 slice——引用链诚实，非静默收窄。

**A4（对账通过）** 全链 typed 拒绝不折叠（D-40）：slice-reject 六向量逐段注入（RuleError EOutputEmpty/EWeightSizeMismatch/EDimOverflow → MappingError EFieldMandatory/EConvertFailed → CodecError 十变体之四 → XptFail MissingVarCell/MaxExpandRowsExceeded），终态断言错误码 + 阶段标识；四个 suberror 族互不相交（RErr/MErr/CErr/XErr 四个 attempt 载体分别捕获）。

## Dimension B — 宿主/可移植边界

**B1（对账通过）** 逐 module README 降级表 vs owner doc 四态表 vs 实际导出面，无静默收窄、无宿主面冒充可移植：
- Excel/OOXML：README 降级表「xlsx zip/XML 读写 + POI 运行时 = 宿主（(b)/(d) 排除）」= §6 channel-gap 行 = 实态（模块零 xlsx 读写 API；§6 live 探针 `unknown-model-file-type` exit 1）。D-1–D-12 偏差清单逐条钉定（isValidExcelDate 收窄、URI 投影不完整、自然序 javadoc 背离以代码为准等）。
- PDF/SVG/Markdown：§7 channel-gap 行（PDFBox 解析/渲染/生成 IO、AWT/XXml、commonmark 管线）= 三 module README (b)/(d) 行；PDFBox 计数锚 @pin 实测 pom+22 main java（§7 探针段本审计者抽验 §7 行存在，WI15 closure 已登记 22→21 勘误族——勘误属 prose 精度，非边界翻转）。五缺失 module（office-model 27 / office-doc-model 74 / mermaid 57 / converter 38 / tablesaw 9 main java @ pin）`not-run(missing-capability)` 唯一 carrier + 重开条件，未立项未实现。
- Codec：Netty 传输/ByteBuf/元模型驱动/type decider/FLOAT(f32) 超子集降级全登记（codec 夹具头 + §9）；单帧 decode 不完整 = NoEnoughData fail-loud（codec-frame 向量实锚）。
- MQTT：网络传输/连接生命周期/QoS 重传 = 宿主（§8 channel-gap 唯一 carrier）；QoS2/SUBSCRIBE·SUBACK 编解码显式 ProtocolViolation 拒绝（r3 双侧钉死）——降级以 typed 拒绝承载，非静默。
- Report：dataset/record IO、renderer 五族、ReportEngine 编排、api/service/dao/web = 宿主（README 降级表 :86-89 与 §10 channel-gap 行一致）；slice 求值编排由测试驱动器驱动、expand 语义在 module 内——README :58「parse/求值引擎本身 = 宿主接 nop-xlang」与 A2 注入闭包面一致。

**B2（对账通过）** 无 case 面不宣称兼容：`support-matrix.json` 九 surface 全 `not-run/missing-capability`；`format` 条目 note 含 WI7/WI15/WI16/WI8 四段 carrier 续写；`protocol` 条目 WI9 首建段齐备；零 caseOverrides（恒 10，均 dsl/cli 面先例）。`check-support-matrix` 3 参 guard 本审计者实跑 exit 0（232 registry cases coverage complete）。

## Dimension C — 字节与状态断言真实性（独立重算记录）

本审计者不依赖交付方重算，逐族独立重推导：

1. **MQTT 3.1.1 帧**（`mqtt_compat_fixtures_wbtest.mbt`）：f1 PUBLISH QoS0 remaining=2+3+2=7、字节 `30 07 00 03 61 2F 62 68 69` ✓；f2 QoS1 0x32/remaining 9/packetId 00 05 ✓；f3 CONNECT body=2+4+1+1+2+4=14=0x0E ✓；f4 PUBACK 40 02 00 07 / C0·D0·E0 00 ✓；f5 varint 四界 127→`7F`、16383→`FF 7F`、2097151→`FF FF 7F`、268435455→`FF FF FF 7F`（3.1.1 §2.2.3 每字节低 7 位 + continuation，逐值手算 ✓）。t2「sport/#」匹配「sport」父层语义 = 上游 `MqttTopicMatcher.java`（pin 处 `git show` 本审计者亲读 :52-53 `tLast && !fLast && filter.length()==fEnd+2 && charAt(fEnd+1)=='#'`）✓；'#' 中位 fail-closed false 与上游 `return fLast` 行为一致 ✓。
2. **Codec**：帧 `00 00 00 03 11 22 33`（u32be 零填充）✓；宽度截断 300 & 0xFF = 44 = 0x2C ✓；u16be/le、u24be/le、f64be(1.5)=`3F F8…`@35-36、f64le(-2.5)=`C0 04…00` LE 位形尾字节 @50=C0（逐 offset 手排布局：1+2+2+3+3+4+4+8+8=35 起）✓；scalar 字段 offset（TU16@0-1、TU24@2-4、TU32@5-8、TI32@9-12、TF64@13-20、TBool@21-22）✓；TI16(-2)=`FF FE` ✓；record schema 序 `01 02 78 79 20`（值乱序仍按 schema 序 + FixedStr 补空格）✓；codec-convert JSON `{"id":258,...,"blob":"DEAD"}`（0x0102=258）✓。
3. **SVG**：rotate(90,10,20) = T·R·T⁻¹ → (0,1,−1,0,30,10)（R(90) 作用于 (10,20) 得 (−20,10)，e=10−(−20)=30、f=20−10=10，手算 ✓）；concatenate 顺序 appended-first（translate(10,0)·scale(2) 作用 (1,1) → (12,2) ✓）；skewX(45) x+tan45·y=5 ✓；computeArc F.6.6 radii scaling：r=(10,10)、端点距 70.71 > 2r=20 → Λ=3.5355 → 35.355339 ✓（参数序 (x1,y1,rx,ry,angle,laf,sf,x2,y2) 与两向量自洽）；±360 sweep 反向 extent −90 ✓；singular invert fail-loud ✓。
4. **PDF**：pageOffset 算术——12 条目 ref N 真页 N+2，扫描采纳 off=2，页 3..14 全部有标题 → inserted=12/byExact=12/unmatched=0 自洽 ✓；Cohen-Sutherland 斜率 0.5 过左界 x=0 处 y=4+0.5×4=6 ✓；TOC 三形态（物理页/逻辑 3-1/中文卷 附件一-1，非数字 ref → pageNo=None）✓；NaN 守卫绑定 page REF 非 title（"V17 Revision Record .......... 9" 保留）✓。
5. **Excel**：serial 60 → 1900-03-01 lenient、59→02-28、61→03-01（上游 `ExcelDateHelper.java` pin 处 `git show` 本审计者亲读 L245-263：`wholeDays<61 → dayAdjust=0`，Java Calendar 1-based day 滚动 → 60/61 均落 Mar 1）✓；civil→serial `value>=60 → ++`（1900-03-01→61）✓；44927=2023-01-01 ✓；1904 dayAdjust=+1（serial 1→1904-01-02）✓；units 12700/9525/360000 ✓；builtin_formats 0=General、14=m/d/yy、49=@、50 条目 ✓。
6. **Markdown**：`collectUntilUnescapedDollar`（"cost: $5…" 返回 6；"a \$b $tail" 转义对透传、返回 6；尾部 lone backslash 自拷贝）✓；fence max(3, run+1)（run3→4、run5→6）✓；配对 $…$ 与 unpaired-$ 保留 ✓。
7. **Report e2e 产物串**：`"r0[TITLE#-1=REPORT];r1[A#0=HIGH,B#-1=120];r2[A#1=low,B#-1=80];r3[A#2=HIGH,B#-1=300]"` —— tiers=[HIGH,low,HIGH]、amounts=[120,80,300]、B 非展开格 expandIndex=−1、rt.field 闭包 row−1 索引逐格重排 ✓；status=ok rows=4 cols=3（1 头 + 1 模板 + 2 插入）✓；expandInplaceCount=2 复用（rows 6、rows[0]/[1]/[4] 非 newly_created、[2]/[3] 新建）✓；空展开删除 shouldRemoveEmpty ✓。
8. **MQTT [U] 诚实性抽查**：r6 声明 LengthError「公开通道不可达」——`frame.mbt:401 plen<0` 分支存在，但受前置 total≤buf.length 与 body 内界检约束，公开构造不可达的论证与 [U]（显式未确证）分级一致，未谎称 [V]。

## Dimension D — 后端矩阵与门禁（本审计者实跑 RAW）

```
RAW（eng-wi10-deep-auditor，2026-12-30，moon 0.1.20261207，HEAD 1f449db）：
moon test --target wasm     → Total tests: 2548, passed: 2548, failed: 0.
moon test --target wasm-gc  → Total tests: 2491, passed: 2487, failed: 0, unsupported: 4.
moon test --target js       → Total tests: 2493, passed: 2493, failed: 0.
moon test --target native   → Total tests: 2553, passed: 2551, failed: 0, unsupported: 2.
check-test-counts.mjs 2548,2491,2493,2553 → exit 0
check-digest-consistency.mjs → exit 0（all digest/pin/branch references consistent）
check-support-matrix.mjs suite matrix --report → exit 0（232 registry cases coverage complete）
report-cli regen → md5 280e573beea48eecad69e374a5b7b42a 前后逐字节一致
check-plan-receipt-format.mjs → 0 malformed
plan-status --check 11800-wi9 → receipt integrity: PASS
成员 scoped 复跑（nop-mqtt-codec / nop-report）→ 全绿无回退
```

与 WI9 回执 RAW（2548/2491=2487+4/2493/2553=2551+2）逐位一致：WI8→WI9 之后全树零漂移，门禁未回退。

## 附核验

- **suite 镜像零改动纪律**：`git log 8212e73..HEAD -- nop-compat/suite/` = 0 提交（WI6→WI9 六次交付全程零触碰只读镜像）；`check-digest-consistency` exit 0。
- **ISS-0054 边界**：WI6–WI9 探针产物全部落在 Nop 侧 gitignored `_tmp/`（实测 `_tmp/wi6-e2e`、`_tmp/wi7-probe`、`_tmp/wi8-probe`、`_tmp/wi9-probe`、`_tmp/wi16-probe`）。注意：`nop-entropy-master` 工作树存在与本审计对象无关的既有脏面（158 M / 33 D / 191 非临时条目，其中两个 tracked 产品资源：`migration.xdef` batchJob=v3 db-migration WI3，mtime 12-28；`nop-vfs-index.txt` 由 20:36 的无关 `2723-probe` 自动再生，diff 仅 ai-pricing/constraint 等 schema 登记，与 WI6–WI9 面零交集）——本审计者判定其归属其它工作流而非 engine-compat 探针，但归属判定属旁证推理，见 F-3 人类裁决项。
- **payload 卫生**：五份交付计划 prose 中完整 hash 仅出现在 `payload=`/`payload `回执行（grep 余项零命中）；夹具文件仅 pin 40 字符锚（合规引用形）。
- **计划/矩阵一致性**：`plan-status --list` engine-compat WI1–WI9/WI15/WI16 全部 deliveryReady=true；roadmap 已勾选面与计划收口回执一一对应。

## Findings

### F-1
- **Anchor**: `modules/nop-report/src/report/report_slice_fixtures_wbtest.mbt:14-15`（"replayable RAW in Nop-side gitignored `_tmp/wi8-probe/probe-raw.log`"）与 owner doc §10 首段（"探针工作区 = Nop-side gitignored `_tmp/wi8-probe/`（RAW：`probe-raw.log`）"）。
- **Evidence**: 该相对路径在两个只读 oracle checkout 均存在同名目录，但 `nop-entropy-master/_tmp/wi8-probe/` 为**空目录**（本审计者实测，Dec 30 21:07）；实际 RAW 位于 `nop-compat-migration/_tmp/wi8-probe/probe-raw.log`（11179 字节，Dec 30 21:07，本审计者已打开确认）。锚注未写明 checkout 名，冷启动读者在 pin checkout（nop-entropy-master）按锚寻址会落空目录。
- **Severity**: P2（证据可溯源但寻址歧义；RAW 本体存在、等级声明未失实——[V] 锚的 replayable 承诺在错误 checkout 上首跳失败）。
- **Why-new**: 未见于 WI8/WI9 计划、closure 回执或既有 bug/issue 记录（WI9 回执勘误族只覆盖计数与 HEAD 注记）。
- **Carrier**: → WI11（修复 = 夹具头/owner doc §10 锚注补 checkout 限定词「`nop-compat-migration` checkout 下 `_tmp/wi8-probe/probe-raw.log`」单行修正；或把 RAW 复制回 pin checkout `_tmp/` 并两处一致）。`Disposition: → WI11`

### F-2
- **Anchor**: `nop-compat/runner/support-matrix.json` moonbit `format` note，WI16 段与 WI8 段接缝。
- **Evidence**: 文本 run-on："…reopening = ISS-0054-class human approval or nop-parity-acceptance binary driver/case carrier or nop-record-codec expansion WI WI8 continues the carrier registration…"——WI16 段句末与 WI8 段句首粘连，缺分隔（句号/分号）。
- **Severity**: P3（纯 cosmetic；四段 carrier 语义各自完整、机器解析不受影响）。
- **Why-new**: WI16 closure 勘误族未含此条；WI8 closure 勘误只登记「WI8 段分隔符 cosmetic」于日志（回执已感知同类问题但本处仍未修）。
- **Carrier**: → WI11（单 token 分隔符修正，与 F-1 同批外科编辑）。`Disposition: → WI11`

### F-3（需人类裁决，非缺陷）
- **Anchor**: `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` 工作树。
- **Evidence**: 非 `_tmp/` 脏面 191 条（含 33 删除、两个 tracked 产品资源修改，见「附核验」）。内容归属旁证（mtime/内容/探针目录名）指向 db-migration v3 与无关 2723-probe，非 WI6–WI9；但 ISS-0054「Nop 侧零触碰」审计通常只承诺本工作流边界，跨工作流共享 checkout 的脏面归属无机器凭证。
- **Severity**: P2（边界卫生的归属判定超出本审计者独立可证范围）。
- **Why-new**: 首次登记。
- **Carrier**: 人类裁决——若确认归属其它工作流，无需 engine-compat 载体；若无法归属，应开 `docs/issues/` 记录并回滚两个产品资源 diff。`Disposition: → human adjudication`

## Conclusion

passes deep audit

- 四个审计维度（DSL 求值语义、宿主/可移植边界、字节与状态断言真实性、后端矩阵）全部独立复验通过：零 P0、零 P1。
- 独立重算覆盖 MQTT 帧/varint、codec 帧+缓冲+标量+record+JSON 投影、SVG transform 矩阵/computeArc、PDF pageOffset/裁剪、Excel 序列日期（含 1900 闰年 bug 双向）、markdown fence 谓词、report e2e 产物串——逐字节/逐值全部命中上游语义 @ pin 5b0e96ca 与 MQTT 3.1.1。
- 后端矩阵四后端实跑与最新回执逐位一致（2548/2491=2487+4/2493/2553=2551+2），全部门禁脚本 exit 0，report-cli regen 字节恒等，suite 镜像零改动，payload 卫生合规，[U]/[S] 分级诚实。
- Findings：F-1（P2，WI11）、F-2（P3，WI11）、F-3（P2，人类裁决——Nop 侧跨工作流脏面归属）。均不阻塞本判定；carrier 已按 audit-execution 规则落位。

## F-3 Lead Adjudication (2026-12-30)

- Lead verdict (recorded in roadmap ## Deep Audit Record): the 160 modified tracked files in the shared nop-entropy-master checkout are exclusively ai-dev/* trace/docs artifacts of the pre-existing plan-2721 trace-replay workstream (r21/r24 evidence family); `git diff` on migration.xdef and nop-vfs-index.txt shows zero content change (mtime drift only). Engine-compat probe artifacts are confined to gitignored `_tmp/wi*-probe/` directories. Attribution: pre-existing cross-workstream — not this roadmap; no issue, no revert required from engine-compat. WI11 carries this disposition as an erratum note.
