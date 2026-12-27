# drivers/cli/db-migration.md — ORM 迁移生成契约（nop-cli.genmigration 通道）

## §a 职责与外部边界

本 driver 覆盖 Nop 数据库迁移工具面的外部可见行为：把两个真实 ORM 模型版本交给固定 Nop 参考实现的 `nop-cli.genmigration`（quarkus nop-runner/nop-cli jar，nop-cli-core CliGenMigrationCommand）实际 diff，钉住生成的 migration.xml 字节形态。这是 WI12 DDL/迁移可达性实测的落地面：**无需 live 数据库**——迁移条目从 ORM 模型差分纯离线生成（实测：对真实 sys_user/sys_customer 模型加入 EMAIL 列，确定性产出 `addColumn` changeset）。

**通道实测（WI12，Nop commit `799ecd1e4fc9`）**：
- `gen-migration -o <old> -n <new> -v <version> -f <out>`：模型加载经 VFS 解析，`x:extends` 相对引用必须与被引文件同目录（`app.orm.xml extends _app.orm.xml` 形态需一并复制，否则 `nop.err.core.component.parse-missing-resource`）。
- `db-migration` 子命令组的其余形态（`migrate/plan/validate/...` 需 live DB 连接）超出单 case 确定性语义（外部 DB 生命周期无法以文件语料钉住），本 WI 如实推迟、不落 case（见 plan §Execution）。
- WI14 补充：`db-migration migrate` 对真实 JDBC H2 的可观察 case 由 `cli.migrate.h2` action 承载（见 §b「migrate 通道」），不再是无限期推迟；其余真实 DB 方言（注册表 18 个 .dialect.xml 的 real-db 分类，见 inventories/nop-builtin-models.json `dialectRegistry`）逐个登记 `requires` + 报告词汇 `not-run(host-unavailable)`，不落不可验证 case。
- quarkus nop-cli 的 convert 失败形态 exit code 不可靠（见 drivers/cli/convert.md §a），gen-migration 成功形态 exit 0 且产物落盘，不受该问题影响。

## §b action 词汇与 step input/expected 形态

- `cli.genmigration`：对两个 ORM 模型版本做差分并生成迁移文件（工作区 gitignored `_tmp/nop-compat-record/<safe-case-id>/`，输入逐字节复制、运行后清理）。
  - `input.params.old` / `input.params.new`：两个 ORM 模型文件（case 相对路径，必须都在复制清单内；`params.files` 缺省为 `[old, new]`）；`input.params.version`：迁移版本字符串（确定性钉，必填）。
  - 执行通道：`java -jar nop-runner/nop-cli/target/nop-cli-*.jar gen-migration -o <work-rel-old> -n <work-rel-new> -v <version> -f <absWorkRoot>/migration.xml`（cwd = Nop checkout）。
  - `expected` 文件：结构化结果 JSON `{exitCode, errorMessage, errorCodes, outputs:[{file, sha256, text}...]}`，语义同 drivers/cli/convert.md §b；产物 `migration.xml` 以全文 + sha256 钉住（`x:schema="/nop/schema/db-migration/migration.xdef"`）。

### §b.1 WI14 全量内置 ORM case 族（`cli.genmigration`，每 `_vfs` orm.xml 一个 case）

- WI14 以脚本机械生成（`nop-compat/tools/gen-orm-cases.mjs`，清单 `inventories/nop-builtin-models.json` 为输入）：**每个**内置 `_vfs` orm.xml 一个 `cli:db-migration#orm-<slug>` case，`old` = 共享空基线（`<orm x:schema="/nop/schema/orm/orm.xdef" ... />`，逐字节复制），`new` = 上游模型逐字节副本（byte-stability 优先于仓库体积；`x:extends` 同目录基文件闭包一并复制为 `params.files`，保证每个 case 独立可跑）。`version` 固定 `wi14-0.6.0`。
- 语义口径：gen-migration 经生产加载器（DslModelHelper.loadOrmModel 同路径）真实加载/校验两个模型再差分——expected 即该模型在固定 Nop 参考实现上的加载/差分行为冻结。加载失败形态如实录制（exitCode/errorCode/errorMessage 为确定性 FAIL oracle），断言按录制结果分形：成功形（exitCode=0、outputs=[migration.xml]）或确定性失败形（exitCode=录制值 + `/errorCodes/0` exists）。
- 惰性基文件形态（如 `x:extends="super"`）不是可复制文件，不进 `params.files`；其解析行为由录制结果如实钉住。

### §b.2 migrate 通道（`cli.migrate.h2`，WI14）

- 一个 step 内完成确定性链条（gitignored work root 内，scratch H2 **file** DB）：
  1. `gen-migration` empty→baseline → `migrations/<base>.migration.xml`（base 版本 = `params.version` 首个点段前缀，如 `wi14-0.6.0` → `wi14`——MigrationVersionComparator 语义下前缀严格小于扩展版本，保证顺序）；
  2. `gen-migration` baseline→model → `migrations/<version>.migration.xml`；
  3. `db-migration migrate --locations /migrations --query-space default`（`-Dnop.db.migration.enabled=true`、`-Dnop.core.resource.dir-override-vfs=<workRoot>`、`-Dnop.datasource.jdbc-url=jdbc:h2:file:<workRoot>/db`；quarkus nop-cli jar 自带 H2 驱动，booted VFS 上下文使 dict/xdef/xmeta 引用闭包经生产加载器解析）；
  4. 归一化 schema 投影：同 jar 的 `org.h2.tools.Shell` 对 `INFORMATION_SCHEMA.columns`（列/序/可空/类型/长度）与 `table_constraints`（PK/unique）两段查询，`TABLE_SCHEMA='PUBLIC'` 且排除迁移台账表 `NOP_DB_MIGRATION%`，按序 ORDER BY；输出剥除 `(N rows, N ms)` 页脚与行尾空白，落 `schema.txt`。
- 结构化输出：`{exitCode, errorMessage, errorCodes, outputs:[{file, sha256, text}...]}`，outputs = 两个 migration 文件 + `schema.txt`（scratch DB 文件 `db.mv.db`/`db.trace.db` 字节不确定，永不入 oracle）。参考实现案例：`cases/cli/db-migration/h2-migrate-observable`（双录确定性已验证）。

## §c 断言/codeChecks 适用面

同 drivers/cli/convert.md §c（`json-pointer-equals`、`array-length`、`exists`/`absent`、`error-code`）。无本面 code check ID。

## §d requires/not-run 口径

前提：固定 Nop checkout + `nop-runner/nop-cli/target/nop-cli-*.jar`（record-meta `nopCliJar` path+sha256 单独钉住，字节漂移 = error/oracle untrusted）+ java。缺一 → `not-run(host-unavailable)`；MoonBit 端无迁移生成器 → `not-run(missing-capability)`。migrate 通道（§b.2）另需 H2（随 nop-cli uber jar 提供，无外部依赖）与本地文件系统；其余真实 DB 方言的 migrate/plan/validate 形态需对应 live 数据库宿主 → `requires` + `not-run(host-unavailable)`，不落不可验证 case。
