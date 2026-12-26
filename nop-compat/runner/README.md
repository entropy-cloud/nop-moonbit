# nop-compat runner（MoonBit 侧消费实现）

本目录承载孵化期的 MoonBit suite runner 与外部边界 adapter（规划中；由 `docs/roadmaps/nop-compat-suite-roadmap.md` 的 WI3 起实现）。它读取 `../suite/` 的固定版本语料，按 `docs/architecture/nop-compat-suite.md` 的 step/comparator/assertion/report 契约运行，并输出逐 case 结果。

边界：

- 只 verify 套件，不生成或改写 `suite/expected`（expected 由 Nop 参考侧 record）；
- 不定义套件格式或第二套 case ID；格式以 `suite/` schema 与设计文档为准；
- 不把兼容性测试混入已发布的 MoonBit `nop-*` 运行时 module；迁移到 `nop-entropy` 后，Nop 侧 Java runner/core 在 `nop-compat-core`/`nop-compat-junit`/`nop-compat-nop`，本目录保留为 MoonBit adapter 消费方。
