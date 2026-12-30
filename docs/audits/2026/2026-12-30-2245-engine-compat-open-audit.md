# Open-Ended Audit — nop-engine-compat WI12（对抗式审查：隐藏语义漂移 / 宿主冒充 / 弱证明）

- Auditor: eng-wi12-open-auditor（冷启动独立开放式审计者，2026-12-30）
- Cold-start declaration: 本审计者未起草、未评审、未执行、未修复、未审计被审计划的任何部分；全部结论由本仓证据 + 只读 oracle 独立重推导， adversarial 取向 = 审 WI10 深度审核**未查**的面（WI10 已重算字节向量与门禁，本审计不重复其重算域，只在其盲区对抗采样）。
- Identity exclusion: 与 eng-wi10-deep-auditor、eng-wi11-executor（draft author）、eng-wi11-plan-reviewer、eng-wi11-fixer、eng-wi11-fix-auditor、coordinator lead、neng1–neng6 全部历史 actor、eng-wi7/eng-wi15/eng-wi16/eng-wi8/eng-wi9 全部 actor 无任何身份重叠。
- Audit object: M2 全交付面 — WI6 9100 / WI7 10500 / WI15 10700 / WI16 11200 / WI8 11500 / WI9 11800 六计划 + WI11 12000 修复计划回执；owner doc `data-formats-and-records.md` §6/§7/§9/§10、`network-and-protocols.md` §8；module map 相关行；`nop-compat/runner/support-matrix.json` format/protocol 条目。
- Oracles（只读）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（pin `5b0e96ca`）与 `/Volumes/data2/app/nop-entropy-wt/nop-compat-migration`（@ `cc59fa9a`）；主 checkout 全程只读（本报告与 /tmp 探针除外）。

## Dimension 0 — 门禁复跑（本审计者实跑 RAW）

```
RAW（eng-wi12-open-auditor，2026-12-30，main @ c3195f3）：
moon test --target wasm     → Total tests: 2548, passed: 2548, failed: 0.
moon test --target wasm-gc  → Total tests: 2491, passed: 2487, failed: 0, unsupported: 4.
moon test --target js       → Total tests: 2493, passed: 2493, failed: 0.
moon test --target native   → Total tests: 2553, passed: 2551, failed: 0, unsupported: 2.
node tools/check-test-counts.mjs 2548,2491,2493,2553 → exit 0
node nop-compat/tools/check-digest-consistency.mjs   → exit 0（all digest/pin/branch references consistent）
node nop-compat/tools/check-support-matrix.mjs nop-compat/suite nop-compat/runner/support-matrix.json --report nop-compat/reports/latest.json → exit 0（232 registry cases, moonbit coverage complete）
moon run nop-compat/report-cli regen → nop-compat/reports/latest.json md5 前后均为 280e573beea48eecad69e374a5b7b42a（逐字节一致，零漂移）
```

与审计基线 2548/2491=2487+4/2493/2553=2551+2 逐位一致，md5 与 WI8/WI11 回执一致：WI11 修复后全树零漂移成立。

## Dimension A — 隐藏语义漂移（对抗采样与证伪）

**A1（证伪成立 → F-1）LV 解码侧「len > max 拒绝」不存在于实现面。**
owner doc §9 四态表「显式拒绝」行声明支持形「LV len > max（ERR_RECORD_DECODE_LENGTH_IS_TOO_LONG）」（上承 `LVFieldBinaryCodec.java` decode L37-40 的 wire len 对字段声明 length 的拒绝）。实际 MoonBit 面：`decode_field` TLVBytes 分支（`modules/nop-record-codec/src/codec/scalar.mbt:197-204`）只有 `len == 0 → 空体` 与 `read_bytes(len)` 两个形态——**没有任何已声明 max 的概念参数**；wire 声明的 len 被静默接受，仅在缓冲不足时落 NoEnoughData。夹具侧同名组（`codec_contract_fixtures_wbtest.mbt:277-334`）组头注释锚「len>max → ERR_RECORD_DECODE_LENGTH_IS_TOO_LONG L37-40 [S]」，但其 LV「超长拒绝」向量实为 **encode 侧体长 > 0xFFFF** 检查（`scalar.mbt:150-156`）——语义是「编码值超 u16 长度字段位宽」，与上游 L37-40 的「解码 wire len 超 meta 字段声明 length」不是同一构造。可重放探针（本审计者实跑，RAW 见下）证明 wire len=0x00FF、体仅 3 字节时解码路径产物为 **NoEnoughData 而非 DecodeLengthTooLong**。判定：§9 该拒绝形行按现文读为过度声明（declared-length 拒绝面 = D-31 元模型收窄的隐含后果，但 §9 行文未如实限定到 encode 侧）；非宿主冒充、非行为错误（NoEnoughData fail-loud 仍成立），属文档承诺 > 实现的语义漂移。

**A2（证伪成立 → F-2）normative 面残留 stale PDFBox 计数「22 main java」。**
WI15 closure 回执已登记勘误「PDFBox 计数 22→21」，但勘误只落在计划回执 prose 与日志；**normative 面（owner doc §7 探针段与四态表 channel-gap 行）与 support-matrix format note 至今仍写 22**。本审计者 @pin 复放：`git grep -l "org.apache.pdfbox" 5b0e96ca -- nop-format/nop-pdf | grep src/main` = **21** 个 .java（pom.xml 另计），142 main java 总量 ✓。同段「extract/parser 五件」实为 4、「tabula 八件」实为 7（逐文件点名复数）。边界裁决（PDFBox = 宿主）不因此翻转，但「勘误已登记、权威面未回写」违反 one-fact-one-surface，且被 WI10 深审知情放过（B1 记「勘误属 prose 精度」却未落 carrier）。同族：§7 commonmark 行「5 main java … 6 main java 429 行」自相矛盾（WI15 回执同批勘误 pom+6，owner doc 未改）。

**A3（漂移成立 → F-3）D-10 偏差行误述实现。**
§6 偏差清单 D-10 写「compare(BigInteger) → Int64 投影（超 Int64 数字段名落闭面之外）」。实际 `compare_numeric_runs`（`part_name.mbt:446-476`）是 **前导零修剪 + 长度比较 + 逐位数字差**，与上游 BigInteger 对非负数字段**数学等价且无 Int64 溢出上界**——登记的收窄在代码里并不存在（part-name 校验 M1.6 限 pchar，数字段无符号，等价成立）。方向为「声明弱于实现」的文档失真（非行为风险），但偏差清单作为对账契约面必须与代码一致。

**A4（对账通过，抽验）宿主冒充反向核查**：`office_xml_relation.mbt` 仅为 `(type, rel, defaultName)` 三元组闭表 struct（非 XML 解析器）——§6 channel-gap「XML 解析/生成 = 宿主」行未被便携逻辑暗中穿透；`combine` 双斜杠空串 quirk（`packaging_uri.mbt:99-115`）与上游 L237 verbatim 对读一致；relativize javadoc 实参转置（D-7）与 pin 处 `PackagingURIHelper.java:250-253` javadoc 对读确认；part-name 自然序 `compare_part_names`（`part_name.mbt:406-441`）与上游 `PackagePartName.compare`（pin 处 :449-490）逐分支对读一致（equalsIgnoreCase 先行 / lowercase 先于数字段 / BigInteger 等值后长度尾差），夹具向量 `compare_part_names("/f007.png","/f7.png")=2` 手算复核 ✓。ASCII-only lower 与上游 Locale.ROOT 之差被 M1.6 pchar 校验封死在闭面之外，非可达漂移。

**A5（对账通过）跨 module 桥面（§10 vs report_slice_fixtures_wbtest.mbt）**：值域桥确为 wbtest 内联声明面（§10 明文披露），Int64→Int32 越界 fail-loud（wbtest :76-104/:287-324 断言 `bridge.int32-overflow`）与 D-37 一致；slice-reject 四 suberror 族互不相交（RErr/MErr/CErr/XErr 四 attempt 载体）与 D-40 一致；record Value→codec FieldValue 无 VMap/VDec 形（闭面直投）与 §10 MoonBit 侧导出面对读一致。

## Dimension B — 宿主冒充

**B1（对账通过）**「支持」行无宿主委托：九 surface support-matrix 全 `not-run/missing-capability`；format note 实含 WI7/WI15/WI16/WI8 四段续写（protocol 条目 WI9 一段；两点合计五段，与 lead 给定口径一致）；probe 存在性复验——`nop-compat-migration/_tmp/wi7-probe/probe.log`、`_tmp/wi8-probe/probe-raw.log`、`_tmp/wi9-probe/probe-raw.log`、`nop-entropy-master/_tmp/wi16-probe/`、`_tmp/wi6-e2e/` 全部在树（gitignored），F-1(WI10) 修复后的 checkout 限定词已落 §10 首段与 wbtest :14-15 注释，寻址不再落空目录。**B2（对账通过）**可移植逻辑未误登记宿主：五缺失 module 计数 @pin 本审计者逐个复放 = 27/74/57/38/9 全中；POI 绑定 13 文件复放全中；PDF/SVG/markdown 宿主计数（21/4/6 main）复放一致（22 为 F-2 stale 行文）。

## Dimension C — 弱证明（六计划 + WI11 回执）

**C1（对账通过）**七计划回执均带四后端 RAW 尾行计数 + check-test-counts 基线链（WI6 2295/2256/2258/2300 → … → WI11 2548/2491/2493/2553），本审计者对末环实跑零漂移；payload 固定点、closure audit 互异命名链齐备；`check-plan-receipt-format` 未单跑（WI11 回执含 0 malformed 记录，格式面未发现异常）。**C2（对账通过）**[U] 抽查：mqtt r6 LengthError「公开通道不可达」与 codec FLOAT(f32)/嵌套 record [U] 声明形均诚实标注「不可达/宿主面」，未谎称 [V]。**C3（弱化 → F-2 携带）**「erratum 只落回执不回写权威面」是本批唯一的弱证明形态缺陷：勘误的可追溯性成立（回执可查），但 normative 面继续分发已被勘误的事实（见 A2）。

## Dimension D — 交接面/一致性

**D1（对账通过）**roadmap Deep Audit Record 回执 ↔ WI10 报告 ↔ WI11 fix plan 三方对读一致（F-1/F-2/F-3、carrier 落位、lead 裁决段、`git diff docs/audits/ docs/roadmaps/` 空）。**D2（F-4）module map 计数快照歧义**：nop-mqtt-codec 行「29 测试」抽验**准确**（contract 10 + compat 19）；但 nop-report 行「src/report 单包 33 测试」对读实态 45（report_wbtest 33 + slice 12）、§9「INV-C1~C6 + 19 测试实态」对读实态 26（codec_wbtest 19 + contract fixtures 7）——两行后文虽提及后继夹具组，但计数措辞（「单包 N 测试」/「实态」）使冷读者按模块总数理解即落空。属一致性快照标注问题，非事实错误。

---

## Findings

### F-1
- **Severity**: P2（owner-doc 支持形承诺 > 实现面；无行为错误、无宿主冒充）
- **Domain**: 隐藏语义漂移（§9 显式拒绝行 / codec 夹具组注释）
- **Evidence & replayable probe**:
  - read-back：`modules/nop-record-codec/src/codec/scalar.mbt:197-204`（TLVBytes decode 无 declared-length 面）、`:150-156`（encode 侧 0xFFFF 检查）、`codec_contract_fixtures_wbtest.mbt:277-334`（组注释锚 L37-40 vs 向量实为 encode 形）
  - executable probe（本审计者实跑 RAW）：`/tmp/wi12-open-audit-probe/lv_audit_probe_wbtest.mbt`（全源见报告附节）——拷贝 `modules/nop-record-codec` 至 /tmp、剔除 registry deps、追加探针文件后 `moon test --target wasm` → `PROBE RESULT: NoEnoughData (no declared-length face: wire len silently accepted)`；Total tests: 27, passed: 27, failed: 0
  - 上游锚：pin `5b0e96ca` `LVFieldBinaryCodec.java` decode L28-44（`length > 0 && len > length` 分支）
- **Why-new**: WI10 未审 decode 侧 LV 语义；既有偏差清单 D-28–D-36 无此条；ISS-0054 族无涉。
- **Carrier**: → WI13 修复（owner doc §9 显式拒绝行限定为「FixedStr 超长 + encode 侧体长 > u16 位宽」或补 D-3x 偏差行「LV declared-length 解码拒绝 = 元模型收窄面，decode 静默接受 wire len、NoEnoughData 兜底」+ 夹具组注释同步更正）。

### F-2
- **Severity**: P2（normative 权威面残留已勘误事实，违反 one-fact-one-surface）
- **Domain**: 隐藏语义漂移 + 弱证明（勘误未回写权威面）
- **Evidence & replayable probe**: `cd /Volumes/data2/app/nop-entropy-wt/nop-entropy-master && git grep -l "org.apache.pdfbox" 5b0e96ca -- nop-format/nop-pdf | grep "src/main" | wc -l` → **21**（非 22）；逐文件点名：extract/parser 4（非「五件」）、tabula 7（非「八件」）；markdown main = 6（§7 行文 5/6 自相矛盾）。142 main java 总量 ✓。stale 面清单：`data-formats-and-records.md` §7 探针段（「pom.xml + 22 main java」）+ §7 四态表行（「22 main java @pin」）+ `nop-compat/runner/support-matrix.json` format note（「22 main java」）。
- **Why-new**: WI15 closure 回执登记了 22→21 勘误但只落回执/日志；WI10 深审知情未落 carrier；WI11 未含。
- **Carrier**: → WI13 修复（三处 22→21 + 五件→四件/八件→七件 + 5/6 统一；support-matrix note 属矩阵触碰面，随 WI13 门禁复跑）。

### F-3
- **Severity**: P3（文档失真，方向=声明弱于实现，无行为风险）
- **Domain**: 隐藏语义漂移（§6 D-10 偏差行）
- **Evidence & replayable probe**: read-back `modules/nop-ooxml/src/ooxml/part_name.mbt:446-476`（前导零修剪 + 长度 + 逐位数字差 = 对 pchar 闭面内非负数字段 BigInteger-exact）vs §6 D-10「Int64 投影…落闭面之外」。
- **Why-new**: D-1–D-41 与既有审计均未对读该行与实现。
- **Carrier**: → WI13 修复（D-10 行改为「BigInteger → 前导零修剪 + 长度 + 逐位比较（pchar 闭面内等价，无 Int64 上界）」或直接撤行）。

### F-4
- **Severity**: P3（一致性快照歧义，非事实错误）
- **Domain**: 交接面/一致性（module map / owner doc 计数措辞）
- **Evidence & replayable probe**: `grep -c "^test " modules/nop-report/src/report/report_wbtest.mbt` = 33、`.../report_slice_fixtures_wbtest.mbt` = 12（模块总 45）；`grep -c "^test " modules/nop-record-codec/src/codec/codec_wbtest.mbt` = 19、`.../codec_contract_fixtures_wbtest.mbt` = 7（模块总 26）；mqtt 29 = 10+19 ✓（抽验通过）。
- **Why-new**: module map 行与 §9 均未经 WI12 前任何审计对读现态总数。
- **Carrier**: → WI13 修复（「33 测试」→「33+12（WI8 slice）= 45 测试」；§9「19 测试实态」→「19+7 = 26 测试」），或按 doc-organization 记 `docs/issues/` 快照口径条目（二选一，倾向 WI13 就地更正）。

---

## Conclusion

- 无 P0/P1。F-1/F-2 为 P2 文档-实现/权威面漂移（行为面 fail-loud 与边界裁决均不受影响），F-3/F-4 为 P3 文档精度；全部 findings 已按 carrier 规则落位 → WI13。
- 宿主/可移植边界无冒充无静默收窄；七计划回执证据链真实可回放（RAW 探针在树、门禁零漂移、md5 逐字节一致）。
- Residual watchfulness: (1) F-1 的 decode 无界接受 wire len——若未来放开 RecordObjectMeta 元模型面须先补 declared-length 拒绝；(2)「erratum 只落回执」模式已在 WI15/WI10 两度出现，建议 lesson 化「勘误必须回写权威面」；(3) `/tmp/wi12-lv-probe`、`/tmp/wi12-open-audit-probe` 探针工作区为本审计临时产物（主仓零触碰）。

**Verdict: passes open-ended audit**

## 附：可重放探针全源（F-1）

```moonbit
// /tmp/wi12-open-audit-probe/lv_audit_probe_wbtest.mbt
// 复放步骤：cp -r modules/nop-record-codec /tmp/probe && 追加本文件至 src/codec/
// （剔除 moon.mod 的 registry import 两行）后：cd /tmp/probe && moon test --target wasm
test "probe: LV wire len 0x00FF with only 3 body bytes → NoEnoughData, NOT TooLong" {
  let buf : FixedArray[Byte] = FixedArray::make(5, b'\x00')
  buf[0] = b'\x00'
  buf[1] = b'\xFF'
  buf[2] = b'\x41'
  buf[3] = b'\x42'
  buf[4] = b'\x43'
  let r = ByteReader::new(buf)
  let mut got = ""
  try {
    let _ = decode_field(r, TLVBytes)
    got = "returned-ok (no rejection at all)"
  } catch {
    CodecError::NoEnoughData(_) => got = "NoEnoughData (no declared-length face: wire len silently accepted)"
    CodecError::DecodeLengthTooLong(_) => got = "DecodeLengthTooLong"
    _ => got = "other"
  }
  println("PROBE RESULT: \{got}")
  assert_eq(got.contains("TooLong"), false)
}
// RAW（eng-wi12-open-auditor，2026-12-30）：
// PROBE RESULT: NoEnoughData (no declared-length face: wire len silently accepted)
// Total tests: 27, passed: 27, failed: 0.
```
