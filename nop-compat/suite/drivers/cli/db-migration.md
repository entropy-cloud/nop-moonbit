# drivers/cli/db-migration.md — ORM 迁移生成契约（nop-cli.genmigration 通道）

## §a 职责与外部边界

本 driver 覆盖 Nop 数据库迁移工具面的外部可见行为：把两个真实 ORM 模型版本交给固定 Nop 参考实现的 `nop-cli.genmigration`（quarkus nop-runner/nop-cli jar，nop-cli-core CliGenMigrationCommand）实际 diff，钉住生成的 migration.xml 字节形态。这是 WI12 DDL/迁移可达性实测的落地面：**无需 live 数据库**——迁移条目从 ORM 模型差分纯离线生成（实测：对真实 sys_user/sys_customer 模型加入 EMAIL 列，确定性产出 `addColumn` changeset）。

**通道实测（WI12，Nop commit `799ecd1e4fc9`）**：
- `gen-migration -o <old> -n <new> -v <version> -f <out>`：模型加载经 VFS 解析，`x:extends` 相对引用必须与被引文件同目录（`app.orm.xml extends _app.orm.xml` 形态需一并复制，否则 `nop.err.core.component.parse-missing-resource`）。
- `db-migration` 子命令组的其余形态（`migrate/plan/validate/...` 需 live DB 连接）超出单 case 确定性语义（外部 DB 生命周期无法以文件语料钉住），本 WI 如实推迟、不落 case（见 plan §Execution）。
- quarkus nop-cli 的 convert 失败形态 exit code 不可靠（见 drivers/cli/convert.md §a），gen-migration 成功形态 exit 0 且产物落盘，不受该问题影响。

## §b action 词汇与 step input/expected 形态

- `cli.genmigration`：对两个 ORM 模型版本做差分并生成迁移文件（工作区 gitignored `_tmp/nop-compat-record/<safe-case-id>/`，输入逐字节复制、运行后清理）。
  - `input.params.old` / `input.params.new`：两个 ORM 模型文件（case 相对路径，必须都在复制清单内；`params.files` 缺省为 `[old, new]`）；`input.params.version`：迁移版本字符串（确定性钉，必填）。
  - 执行通道：`java -jar nop-runner/nop-cli/target/nop-cli-*.jar gen-migration -o <work-rel-old> -n <work-rel-new> -v <version> -f <absWorkRoot>/migration.xml`（cwd = Nop checkout）。
  - `expected` 文件：结构化结果 JSON `{exitCode, errorMessage, errorCodes, outputs:[{file, sha256, text}...]}`，语义同 drivers/cli/convert.md §b；产物 `migration.xml` 以全文 + sha256 钉住（`x:schema="/nop/schema/db-migration/migration.xdef"`）。

## §c 断言/codeChecks 适用面

同 drivers/cli/convert.md §c（`json-pointer-equals`、`array-length`、`exists`/`absent`、`error-code`）。无本面 code check ID。

## §d requires/not-run 口径

前提：固定 Nop checkout + `nop-runner/nop-cli/target/nop-cli-*.jar`（record-meta `nopCliJar` path+sha256 单独钉住，字节漂移 = error/oracle untrusted）+ java。缺一 → `not-run(host-unavailable)`；MoonBit 端无迁移生成器 → `not-run(missing-capability)`。需 live 数据库的迁移形态（migrate/plan/validate against a real DB）不在本契约内，登记为推迟而非缺口。
