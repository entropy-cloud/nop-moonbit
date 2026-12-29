# nop-dbtool/contract

外部输出契约投影 + reverse-db 边界 + CLI 命令面投影（WI4，INV-CO1~CO6 /
INV-RV1~RV4 / INV-CC1~CC4 见各文件头注）。

上游锚（pin `5b0e96ca`）：`nop-dbtool-core` DataBaseMeta/JdbcMetaDiscovery
（探测外部形；unknown-type L343-358 = 降级投影非拒绝）、`OrmDbDiffer.
isUselessDiff` L342（useless 过滤）、type-change 上游零字面（响亮语义投影）、
`nop-dao` oracle-reverse.dialect.xml（DATE→DATETIME、
alterColumnRequiresFullDefinition=true、supportDdlTransaction=false）、
nop-cli-core 实名命令（reverse-db / gen-migration / db-migration
migrate·plan·validate·generate）。

## wire 裁决（Closed Adjudication ⑤）

本包零复制零重做：diff/过滤/响亮 = WI2 `nop-orm-model/ddl`
diff_models_checked / filter_useless_ops / check_column_changes_loud；
sync-DDL = 本 module `sync` 包 sync_ddl；退出码 = WI3 `migration` 包
exit_code_for / merge_exit / validate_exit_code。

## 投影面

- `diff_ops_external` / `diff_ddl_external`：diff/useless-diff/type-change
  外部输出形（type-change = 响亮投影，上游无字面输出族）。
- `sync_ddl_external`：同步 DDL 外部输出形（零重做 wire）。
- `meta_summary` / `unknown_type_std`：探测外部形 + unknown-type 降级投影
  （永不 raise——与 reverse-db 拒绝面互斥分立）。
- `reverse_db_dialect` / `remap_reverse_native` / `reverse_ddl_reject`：
  reverse-db 词表单项（oracle-reverse）+ 语义三位锚 + DDL 显式拒绝
  （fail-closed DELTA 投影——上游无对应命令面；oracle proper = 接受面）。
- `cli_dbtool_commands` / `cli_db_migration_subcommands` / `cli_exit_code_for`
  等：CLI 命令词逐字投影 + 退出码 wire（排除 CliDiffCommand/export/import）。

测试：11 test 块（契约向量族：输出形快照/过滤形/响亮形/降级形/拒绝形/remap/
命令词/退出码 wire）。
