# 03-mooncakes-coordinate-upgrade-api-break-check

> Date: 2026-12-24
> Severity: medium（升级后组合可编译不代表可运行——旧坐标 README 的迁移指引可能已过时）

## 场景 / Scenario

W8 fullstack 示例把语料 fullstack-moonbit（2026-08 旧坐标：`hackwaly/moonback@0.8.1`、`moonbitlang/async@0.21.0`、rabbita 0.15.4、warren 0.5.0）整体升级到 2026-12-24 registry 解析版本（moonback 0.10.0、rabbita 0.20.0、warren 0.6.1、bundle 0.1.0）。全组合升级后编译通过，但 warren 0.6.1 的 bundle 工作流与 rabbita 0.20.0 的 `Server(assets?)` 形参语义均已断代，语料 0.5.0 README 的迁移指引不再适用。

## 根因 / Root Cause

- 语料 README 与示例代码反映的是**克隆时刻的版本**，而 `moon add`/`moon install` 按当前 registry 解析最新 minor——0.x 生态 minor 间破坏性变更常见，两者必然错位。
- 断代面藏在两处最容易被「编译通过」掩盖的地方：① CLI 工作流机制（warren bundle 从 `warren_assets.mbt` 桩改为 `moon.pkg.in` 模板 + `moonbit-community/bundle`）；② API 形参语义（rabbita assets 从 `Map[String, Bytes]` 改为 async path reader）——签名形似但语义已换。

## 正确做法 / Correct Practice

- 升级 mooncakes 依赖坐标时，先做**断代面核对**再装配：对照语料版本与解析版本之间的 README/changelog/`moon.mod` 依赖块，逐个点名本次用到的 CLI 子命令与 API 入口。
- 以 `moon add` 实际解析版本为一手事实登记（版本 + 日期），文档中的 API 描述必须标注「在解析版本下实测」；语料版本只作对照锚。
- 编译通过 ≠ 契约保持：SSR/hydration 这类跨端契约要按不变量逐条 live 断言（如 WARREN_* 环境变量 + 注入脚本 + `/index.js` 引用），不变量成立才算升级成立。
- 语料 README 迁移指引对更高版本不成立时，在交付文档中显式登记「断代点 + 实测新流程」，不沿用旧指引。

## 判定规则 / Decision Rule

**升级依赖坐标 = 一次小规模迁移审计：列出「本示例消费的每个 CLI 机制 / API 入口」清单，逐项在解析版本下实测；签名同形也必须验语义，旧 README 指引不作为新版事实来源。**
复盘时先问：「这个入口在新版本下我实测过吗，还是旧文档这么写的？」
