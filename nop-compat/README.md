# nop-compat — Nop 兼容性测试套件（孵化中）

本目录是 Nop 平台兼容性测试套件在 `nop-moonbit` 的**孵化托管位置**。套件成熟后迁移到 `nop-entropy` 平台仓库的 `nop-compat` Maven 模块组；在迁移完成前，本目录是套件语料的 canonical 来源。

## 目标

- 通过 Nop 兼容性 = 在声明支持的外部界面/DSL 子集上，通过固定版本套件的全部 active cases。
- 套件是持续演进的活资产：任何被认定需要兼容的外部行为/测试都整理成套件格式持续加入并优化。
- 只覆盖外部可见行为（HTTP/REST/GraphQL/RPC、加载的 DSL/模型/模板/配置文件、持久化与交换格式等），不测试 `XNode`/AST/内部类方法 API；内部单测不要求 Nop 对照。

## 当前状态

- 规范与目录骨架已建立：`suite/` 下 `schema/`、`drivers/`、`cases/`、`templates/case/` 四个目录已落位（各含一行职责 README）；**尚无 active cases、schema 实现或可运行 runner**（由 roadmap 追踪）。`suite.json` 与 case.json 模板内容由 WI2 冻结，暂不落盘。
- 设计/契约：见 `docs/architecture/nop-compat-suite.md`（格式、子模块/目录、record/verify、迁移）。
- 兼容范围：`docs/architecture/nop-compatibility-scope.md`。
- 使用/贡献/审核流程：`docs/architecture/nop-compatibility-and-parity-testing.md`。
- 执行路线：`docs/roadmaps/nop-compat-suite-roadmap.md`。
- 隔离边界：`nop-compat/` 是测试资产，不是发布 module——不进入根 `moon.work`/`modules/` 的 `nop-*` 发布 module 清单，不随其发布；canonical 归属以本目录 README 与根 README 声明为准。

## 孵化期目录

```text
nop-compat/
├── README.md       # 本文件
├── suite/          # 语言中立套件资源（未来 nop-compat-suite）：schema/drivers/cases/templates 目录已落位（各含职责 README）；suite.json 与 case 模板由 roadmap WI2 冻结
│   ├── schema/     # JSON Schema 区（WI2 冻结）
│   ├── drivers/    # per-surface/feature driver 语义契约
│   ├── inventories/ # 固定 Nop commit 内置模型/DSL 全量清单（WI14 交付）
│   ├── cases/      # active cases 区（只放完整 active case；当前为空）
│   └── templates/case/ # 新 case 空白模板区（模板内容归 WI2）
├── runner/         # MoonBit 侧 suite runner 与 adapter（本仓消费实现，不随 corpus 迁入 Nop）
└── recorder/nop/   # 孵化期临时 Nop 参考 record/verify 工具（生成候选 expected / 跑 Nop 基线；迁移后由 nop-compat-nop 接管）
```

迁移目标与每个子目录/子模块的职责以 `docs/architecture/nop-compat-suite.md` 为准。
