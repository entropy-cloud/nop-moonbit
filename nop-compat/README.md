# nop-compat — Nop 兼容性测试套件（孵化中）

本目录是 Nop 平台兼容性测试套件在 `nop-moonbit` 的**孵化托管位置**。套件成熟后迁移到 `nop-entropy` 平台仓库的 `nop-compat` Maven 模块组；在迁移完成前，本目录是套件语料的 canonical 来源。

## 目标

- 通过 Nop 兼容性 = 在声明支持的外部界面/DSL 子集上，通过固定版本套件的全部 active cases。
- 套件是持续演进的活资产：任何被认定需要兼容的外部行为/测试都整理成套件格式持续加入并优化。
- 只覆盖外部可见行为（HTTP/REST/GraphQL/RPC、加载的 DSL/模型/模板/配置文件、持久化与交换格式等），不测试 `XNode`/AST/内部类方法 API；内部单测不要求 Nop 对照。

## 当前状态

- 套件格式 v1 已冻结：`suite/schema/{suite-1,case-1,report-1}.json`（JSON Schema draft-07 规范文档）、`suite/suite.json`（v0.1.0，surface 全集、comparator 目录、`suite.json` 内容摘要）、孵化期校验器 `tools/validate-suite.mjs`（严格 JSON 诊断 + 结构/ID/路径/摘要校验 + `--test` 自测）已落地；runner 核心（M1-WI3）已落地：`runner/` 单包 MoonBit 实现（suite/case 解析校验、四 comparator 含词面精确数值、8 类断言 + JSON Pointer、report 模型、driver/FsReader SPI、embed 表装载校验，56 例四后端单测）+ `tools/embed-suite.mjs` 生成器；**仍无 active cases 与 driver 契约实体**（由 roadmap 追踪）。
- 设计/契约：见 `docs/architecture/nop-compat-suite.md`（格式、子模块/目录、record/verify、迁移）。
- 兼容范围：`docs/architecture/nop-compatibility-scope.md`。
- 使用/贡献/审核流程：`docs/architecture/nop-compatibility-and-parity-testing.md`。
- 执行路线：`docs/roadmaps/nop-compat-suite-roadmap.md`。
- 隔离边界：`nop-compat/` 是测试资产，不是发布 module——不进入根 `moon.work`/`modules/` 的 `nop-*` 发布 module 清单，不随其发布；canonical 归属以本目录 README 与根 README 声明为准。

## 孵化期目录

```text
nop-compat/
├── README.md       # 本文件
├── suite/          # 语言中立套件资源（未来 nop-compat-suite）：suite.json v0.1.0、schema/{suite-1,case-1,report-1}.json 已落地；cases 仍为空
│   ├── schema/     # JSON Schema draft-07 规范文档（WI2 冻结：suite/case/report）
│   ├── drivers/    # per-surface/feature driver 语义契约（契约文档格式 §a–§d 已冻结，内容归 WI9/WI10/WI14）
│   ├── inventories/ # 固定 Nop commit 内置模型/DSL 全量清单（WI14 交付）
│   ├── cases/      # active cases 区（只放完整 active case；当前为空）
│   └── templates/case/ # 新 case 空白模板区（格式指针已更新，模板实体按需复制手写）
├── tools/          # 孵化期套件校验工具（validate-suite 校验器 + embed-suite 表生成器 + 自测；不随语料迁入 Nop，见其 README）
├── runner/         # MoonBit 侧 suite runner 核心（解析/comparator/断言/report/SPI/embed 校验已落地；外部边界 adapter 归 WI4/WI13；不随 corpus 迁入 Nop）
└── recorder/nop/   # 孵化期临时 Nop 参考 record/verify 工具（生成候选 expected / 跑 Nop 基线；迁移后由 nop-compat-nop 接管）
```

迁移目标与每个子目录/子模块的职责以 `docs/architecture/nop-compat-suite.md` 为准。
