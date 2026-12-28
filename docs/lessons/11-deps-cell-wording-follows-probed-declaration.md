# Lesson 11: deps/状态列措辞以 moon.mod×moon.pkg 实测为先——「声明未消费」≠「预留边未声明」

## 场景 / Scenario

nop-data-service roadmap 的 module map §6.3–§6.4 deps/状态列措辞三例复发：WI5 深审 F-3（nop-orm-model / nop-dbtool 两行 nop-dao 标注与 WI26 口径矛盾）→ WI13 对账 F-1/F-2（nop-biz 行 nop-ioc、nop-rpc 行 serialization/biz 两处同族措辞错位）。WI26 口径规则行一直在案，仍三度复发。

## 根因 / Root Cause

- 「声明未消费」与「预留边未声明」是**两个不同判定**，形似故被互借：前者 = `moon.mod` 已声明 import 但包内零消费（如实登记的既存事实）；后者 = 未来确有消费规划但 `moon.mod` **未写**该依赖（WI26 口径的预留表达）。
- 写行时凭上一行/记忆转写措辞，未回到 `moon.mod` import 与 `moon.pkg` import 双面 grep 实测。

## 正确做法 / Correct Practice

写或改任何 deps cell / 状态列前，双面实测：`grep import modules/<m>/moon.mod`（声明面）+ 包级 `moon.pkg` import（消费面）。按 WI26 口径二选一：

- 已声明 + 零 import → 写「声明未消费」（如 nop-rpc nop-core 行）；
- 规划消费 + 未声明 → 写「预留边未声明」（如 orm-model/dbtool nop-dao 行）。

## 判定规则 / Decision Rule

**deps 措辞是实测结论不是文风偏好：每个 cell 落笔前必须对 moon.mod×moon.pkg 双面 probe，禁止从相邻行或记忆转写。措辞与实测不符即 finding，即使语义「大体对」。**

## 相关文件 / Related Files

`docs/architecture/nop-moonbit-module-map.md` §6（WI26 口径规则行）、WI5/WI6/WI13 审计报告与修复记录、`docs/lessons/09-test-counts-and-receipt-hygiene.md`（同族「转写未实测」失败模式）。
