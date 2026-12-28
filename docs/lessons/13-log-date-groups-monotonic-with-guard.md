# Lesson 13: 日志日期组单调递减且同组连续——三振晋级 guard

## 场景 / Scenario

append-only 日志文件的 `### YYYY-MM-DD` 节错位三振：WI28 F-2（porting-difficulties 面）→ 本 roadmap WI7 F-5（WI1 节埋中部）→ WI16 F-4（12-29 节埋在 12-28 组中部）。规则在 `docs/age-guides/log-writing.md` 明文在案，执行仍三度失序。

## 根因 / Root Cause

补记节按「想起来的顺序」追加，未锚定文件顶部当前日期组；事后归位靠人工扫描，无机械门。

## 正确做法 / Correct Practice

新节一律插入文件顶部日期组内（同日期新节置于该组顶部或按 reverse-chron 时序，组间日期严格递减）；写完跑 `node tools/check-log-order.mjs`（本条按 AGENTS 规则 9 三振条款直接晋级 guard，不再第四篇 lesson）。

## 判定规则 / Decision Rule

**日志文件内日期节序列必须满足：日期非严格递减（后节日期 ≤ 前节日期）且同一日期的所有节连续出现。违反即 guard 非零退出。**

## 相关文件 / Related Files

`tools/check-log-order.mjs`（本条晋级的常驻 guard）、`docs/age-guides/log-writing.md` L21、WI7 F-5 / WI15 F-1 / WI16 F-4 三份审计报告。
