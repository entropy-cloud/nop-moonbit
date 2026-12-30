/// inventory `asset-sql` family 全量语料（16 items = src 8 +
/// 构建副本 8（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-asset-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；src 文本项从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_asset_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// 二进制项（NUL 字节在位：xlsx 全族 src；other 族 ttf/png/docx 项）不经
/// 字符串字面量承载（无法无损 round-trip）→ 登记向量面 sha256 + byte_len
/// + magic4（前 4 字节 hex 锚），字节保真由 sha256 向量 + live-disk 守卫
/// 双闸承载（WI17 OQ3/OQ4 执行期裁定）。MoonBit 测试面无文件系统：
/// live-load 由生成器读取（本工具链无块字符串语法，逐行转义拼接承载）。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim；
/// 文本项 text=verbatim 嵌入）。
#derive(Eq, Debug)
pub(all) struct SqlCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 sql_text_0
let sql_text_0 : String = "-- v1 ledger shape A with one unmappable row: the version column is nullable\n" +
  "-- here, so a row with a null version can exist. The shape is still detected as\n" +
  "-- V1_A (8 columns with success), the upgrade imports the mappable row and must\n" +
  "-- stop at IMPORTED, never DONE.\n" +
  "CREATE TABLE nop_db_migration_history (\n" +
  "    version VARCHAR(200),\n" +
  "    description VARCHAR(500),\n" +
  "    type VARCHAR(20),\n" +
  "    checksum VARCHAR(100),\n" +
  "    installed_on TIMESTAMP,\n" +
  "    execution_time BIGINT,\n" +
  "    success BOOLEAN,\n" +
  "    installed_by VARCHAR(100)\n" +
  ");\n" +
  "\n" +
  "INSERT INTO nop_db_migration_history\n" +
  "    (version, description, type, checksum, installed_on, execution_time, success, installed_by)\n" +
  "VALUES\n" +
  "    ('1.0.0', 'ok', 'VERSIONED', 'md5-x', TIMESTAMP '2024-01-01 10:00:00', 1, TRUE, 'alice'),\n" +
  "    (NULL, 'bad', NULL, NULL, NULL, NULL, NULL, NULL);\n" +
  ""

///|
///文本常量 sql_text_1
let sql_text_1 : String = "-- v1 ledger shape A: the hand-written 8-column DDL (version primary key,\n" +
  "-- success boolean, no error_message). It mixes every import edge: success\n" +
  "-- true/false/null, a null checksum/type/installed_on/execution_time row, a\n" +
  "-- repeatable version, and a 200-character version.\n" +
  "CREATE TABLE nop_db_migration_history (\n" +
  "    version VARCHAR(200) NOT NULL PRIMARY KEY,\n" +
  "    description VARCHAR(500),\n" +
  "    type VARCHAR(20),\n" +
  "    checksum VARCHAR(100),\n" +
  "    installed_on TIMESTAMP,\n" +
  "    execution_time BIGINT,\n" +
  "    success BOOLEAN,\n" +
  "    installed_by VARCHAR(100)\n" +
  ");\n" +
  "\n" +
  "INSERT INTO nop_db_migration_history\n" +
  "    (version, description, type, checksum, installed_on, execution_time, success, installed_by)\n" +
  "VALUES\n" +
  "    ('1.0.0', 'init', 'VERSIONED', 'md5-a', TIMESTAMP '2024-01-01 10:00:00', 12, TRUE, 'alice'),\n" +
  "    ('1.0.1', 'broken', 'VERSIONED', 'md5-b', TIMESTAMP '2024-01-02 10:00:00', 34, FALSE, 'bob'),\n" +
  "    ('1.0.2', NULL, NULL, NULL, NULL, NULL, NULL, NULL),\n" +
  "    ('R__seed', 'seed', NULL, 'md5-r', TIMESTAMP '2024-01-03 10:00:00', 0, TRUE, 'carol'),\n" +
  "    (RPAD('LONG', 200, 'X'), 'long version', NULL, NULL, TIMESTAMP '2024-01-04 10:00:00', NULL, TRUE, 'dave');\n" +
  ""

///|
///文本常量 sql_text_2
let sql_text_2 : String = "-- v1 ledger shape B whose version uniqueness is a raw unique index named\n" +
  "-- uk_version (rather than a unique constraint). Index names are schema-global\n" +
  "-- on H2; the v2 index names are table-qualified, so this v1 index stays on the\n" +
  "-- backup table untouched after the rename.\n" +
  "CREATE TABLE nop_db_migration_history (\n" +
  "    id VARCHAR(36) NOT NULL PRIMARY KEY,\n" +
  "    version VARCHAR(100) NOT NULL,\n" +
  "    description VARCHAR(500),\n" +
  "    type VARCHAR(20) NOT NULL,\n" +
  "    checksum VARCHAR(64),\n" +
  "    installed_on TIMESTAMP NOT NULL,\n" +
  "    execution_time INTEGER NOT NULL,\n" +
  "    success BOOLEAN NOT NULL,\n" +
  "    installed_by VARCHAR(100),\n" +
  "    context VARCHAR(100),\n" +
  "    labels VARCHAR(500),\n" +
  "    error_message CLOB,\n" +
  "    create_time TIMESTAMP\n" +
  ");\n" +
  "CREATE UNIQUE INDEX uk_version ON nop_db_migration_history (version);\n" +
  "\n" +
  "INSERT INTO nop_db_migration_history\n" +
  "    (id, version, description, type, checksum, installed_on, execution_time, success,\n" +
  "     installed_by, context, labels, error_message, create_time)\n" +
  "VALUES\n" +
  "    ('id-1', '1.0.0', 'init', 'VERSIONED', 'md5-b1', TIMESTAMP '2024-02-01 10:00:00', 7, TRUE,\n" +
  "     'alice', 'dev', 'a,b', 'boom', TIMESTAMP '2024-02-01 09:00:00'),\n" +
  "    ('id-2', '1.0.1', 'second', 'VERSIONED', 'md5-b2', TIMESTAMP '2024-02-02 10:00:00', 9, FALSE,\n" +
  "     'bob', NULL, NULL, NULL, NULL);\n" +
  ""

///|
///文本常量 sql_text_3
let sql_text_3 : String = "-- v1 ledger shape B: the old 13-column ORM entity (id primary key, version\n" +
  "-- unique key, success, error_message/context/labels/create_time). The id must\n" +
  "-- be dropped by the upgrade; the v1-only columns are preserved.\n" +
  "CREATE TABLE nop_db_migration_history (\n" +
  "    id VARCHAR(36) NOT NULL PRIMARY KEY,\n" +
  "    version VARCHAR(100) NOT NULL,\n" +
  "    description VARCHAR(500),\n" +
  "    type VARCHAR(20) NOT NULL,\n" +
  "    checksum VARCHAR(64),\n" +
  "    installed_on TIMESTAMP NOT NULL,\n" +
  "    execution_time INTEGER NOT NULL,\n" +
  "    success BOOLEAN NOT NULL,\n" +
  "    installed_by VARCHAR(100),\n" +
  "    context VARCHAR(100),\n" +
  "    labels VARCHAR(500),\n" +
  "    error_message CLOB,\n" +
  "    create_time TIMESTAMP,\n" +
  "    CONSTRAINT uk_version UNIQUE (version)\n" +
  ");\n" +
  "\n" +
  "INSERT INTO nop_db_migration_history\n" +
  "    (id, version, description, type, checksum, installed_on, execution_time, success,\n" +
  "     installed_by, context, labels, error_message, create_time)\n" +
  "VALUES\n" +
  "    ('id-1', '1.0.0', 'init', 'VERSIONED', 'md5-b1', TIMESTAMP '2024-02-01 10:00:00', 7, TRUE,\n" +
  "     'alice', 'dev', 'a,b', 'boom', TIMESTAMP '2024-02-01 09:00:00'),\n" +
  "    ('id-2', '1.0.1', 'second', 'VERSIONED', 'md5-b2', TIMESTAMP '2024-02-02 10:00:00', 9, FALSE,\n" +
  "     'bob', NULL, NULL, NULL, NULL);\n" +
  ""

///|
///文本常量 sql_text_4
let sql_text_4 : String = "-- WI10 journey seed: a dedicated v1 ledger (hand-written shape A DDL) with exactly\n" +
  "-- one SUCCEEDED row (0.9.0) and the business table that row represents.\n" +
  "-- Deliberately NOT shape-a.sql: that fixture imports FAILED / DIRTY / repeatable rows,\n" +
  "-- and a DIRTY row would block the whole journey before its first migrate.\n" +
  "CREATE TABLE nop_db_migration_history (\n" +
  "    version VARCHAR(200) NOT NULL PRIMARY KEY,\n" +
  "    description VARCHAR(500),\n" +
  "    type VARCHAR(20),\n" +
  "    checksum VARCHAR(100),\n" +
  "    installed_on TIMESTAMP,\n" +
  "    execution_time BIGINT,\n" +
  "    success BOOLEAN,\n" +
  "    installed_by VARCHAR(100)\n" +
  ");\n" +
  "\n" +
  "INSERT INTO nop_db_migration_history\n" +
  "    (version, description, type, checksum, installed_on, execution_time, success, installed_by)\n" +
  "VALUES\n" +
  "    ('0.9.0', 'legacy baseline', 'VERSIONED', 'md5-legacy', TIMESTAMP '2024-01-01 10:00:00', 7, TRUE, 'legacy');\n" +
  "\n" +
  "CREATE TABLE wi10_legacy_order (\n" +
  "    id INT NOT NULL PRIMARY KEY,\n" +
  "    note VARCHAR(50)\n" +
  ");\n" +
  "\n" +
  "INSERT INTO wi10_legacy_order (id, note) VALUES (1, 'kept');\n" +
  ""

///|
///文本常量 sql_text_5
let sql_text_5 : String = "INSERT INTO sims_college(COLLEGE_ID,COLLEGE_NAME,SHORT_NAME,TENANT_ID) VALUES('sql-only-01','SQL Only College','SQL-O','123');\n" +
  ""

///|
///文本常量 sql_text_6
let sql_text_6 : String = "INSERT INTO sims_college(COLLEGE_ID,COLLEGE_NAME,SHORT_NAME,TENANT_ID) VALUES('sql-col-01','SQL College','SQL-01','123');\n" +
  ""

///|
///文本常量 sql_text_7
let sql_text_7 : String = "-- SQL quickstart query (WI23): running aggregate over the orders stream.\n" +
  "SELECT item, sum(amount) AS total FROM orders GROUP BY item\n" +
  ""

///|
/// `asset-sql` family 全量 src 文本项表（pin 顺序 = inventory 顺序）。
pub fn sql_corpus_items() -> Array[SqlCorpusItem] {
  [
    {
      path: "nop-persistence/nop-db-migration/src/test/resources/_vfs/nop/db-migration/upgrade/shape-a-null-version.sql",
      rel_path: "nop/db-migration/upgrade/shape-a-null-version.sql",
      sha256: "6a8f3bf164e46094a3d8b40b58e2e4f60dd616f6bc267932b236bb4490183ef6",
      text: sql_text_0,
    },
    {
      path: "nop-persistence/nop-db-migration/src/test/resources/_vfs/nop/db-migration/upgrade/shape-a.sql",
      rel_path: "nop/db-migration/upgrade/shape-a.sql",
      sha256: "323843b003afb343e56cfb020fd43f506aa91595e57985a53749d151ea013c62",
      text: sql_text_1,
    },
    {
      path: "nop-persistence/nop-db-migration/src/test/resources/_vfs/nop/db-migration/upgrade/shape-b-raw-index.sql",
      rel_path: "nop/db-migration/upgrade/shape-b-raw-index.sql",
      sha256: "fe06a6a1984df24c70b0ca2fff4e7b05284a89664a6ebaba8b4146f0239bb713",
      text: sql_text_2,
    },
    {
      path: "nop-persistence/nop-db-migration/src/test/resources/_vfs/nop/db-migration/upgrade/shape-b.sql",
      rel_path: "nop/db-migration/upgrade/shape-b.sql",
      sha256: "be848e3265c9b5624eaf06bc81cd705dce770fabc039be53401a48c04ae0f0d5",
      text: sql_text_3,
    },
    {
      path: "nop-persistence/nop-db-migration/src/test/resources/_vfs/nop/db-migration/wi10-journey/v1-seed.sql",
      rel_path: "nop/db-migration/wi10-journey/v1-seed.sql",
      sha256: "b2ec6030ba0a74e2bf2a2155b1ccd71513702fef96ab01070a36d1a8fb229a05",
      text: sql_text_4,
    },
    {
      path: "nop-persistence/nop-orm/src/test/resources/_vfs/_test-init-data-sql/init.sql",
      rel_path: "_test-init-data-sql/init.sql",
      sha256: "422d17778682f42848b8ee92168d2f82ffb9ab04f2f9240957cf5fa57ca7dacd",
      text: sql_text_5,
    },
    {
      path: "nop-persistence/nop-orm/src/test/resources/_vfs/_test-init-data/init.sql",
      rel_path: "_test-init-data/init.sql",
      sha256: "988f5fce05a3f59673780253969786f9d8d2c01dda5da65bd465ff60c5892f19",
      text: sql_text_6,
    },
    {
      path: "nop-stream/nop-stream-sql/src/test/resources/_vfs/nop/stream/sql/test/sql-quickstart.query.sql",
      rel_path: "nop/stream/sql/test/sql-quickstart.query.sql",
      sha256: "f3d5ffc0d51997ec58d0c381f21f8246c237d6cd5f62e9e55c39506879ace0ab",
      text: sql_text_7,
    },
  ]
}

///|
/// inventory `asset-sql` family 全量 item 数（total = src + build）。
pub const EXPECTED_SQL_COUNT : Int32 = 16

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_SQL_SRC_COUNT : Int32 = 8

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_SQL_BUILD_COUNT : Int32 = 8
