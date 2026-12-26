# nop-compat incubation Nop reference recorder

本目录是 `nop-compat` 在 `nop-moonbit` 孵化期的**临时 Nop 参考 record/verify 工具**位置（由 `docs/roadmaps/nop-compat-suite-roadmap.md` WI4 实现）。它在固定 `nop-entropy` checkout/commit、配置/时钟/种子与外部命令下：

- `record`：读取 `nop-compat/suite/` 的 case `input/`，驱动 Nop 参考实现，把候选期望文件写入暂存目录并产出语义摘要；
- `verify`：只读 `suite/` 的 `input/`/`expected/`/断言，驱动 Nop 参考实现并按与端口 runner 相同的 comparator/assertion/codeCheck 合约核对，产出 `pass|fail|not-run|error` 报告（用于迁移前 Nop 基线）。

规则：

- 候选输出由套件维护者审核后再拷入 `nop-compat/suite/cases/.../expected/`；record 不直接覆盖已冻结的 expected，不定义第二套 case 格式。
- 该工具是 Nop 参考侧 oracle 工具（record/verify），不是端口 runner；MoonBit/其他端口禁止 record，只 verify。verify 模式用于 WI19 迁移前的 Nop 参考基线（全量 active cases）并随迁移由 `nop-compat-nop` 接管。
- 迁移到 `nop-entropy` 后由 `nop-compat-nop` 接管其职责；本目录的孵化逻辑随迁移归档/移除。
