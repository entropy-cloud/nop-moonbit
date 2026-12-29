///|
/// WI5（nop-model-compat 2026-12-29-9300）外部生成物契约 face 冻结常量族。
/// 依据计划 Closed Adjudication ①-⑥：DELTA = 仅新增按家族契约向量（本包），
/// 既有 gen/render/task mbti 面零重做；对账一律 projection-level contract
/// face（派生自已交付投影面 + inventory 钉定摘要），不实时再生任何 Java 源码
/// 级产物；suite 零触碰。
///
/// inventory 钉定（ISS-0045 pin：nopDir HEAD 7ade1ff65c 祖先
/// 5b0e96ca2489a6df411fd9bd87d782e1d67149e2；
/// nop-compat/suite/inventories/nop-builtin-models.json，11008 items）。

///|
/// inventory 钉定 commit（40 字符形态）。
pub const INVENTORY_PIN_COMMIT : String = "5b0e96ca2489a6df411fd9bd87d782e1d67149e2"

///|
/// inventory 全量 items（nop-builtin-models.json declared.items）。
pub const EXPECTED_INVENTORY_ITEM_COUNT : Int32 = 11008

///|
/// inventory `asset-java` family（含 `_gen/` 产物，pin-digest 背书对账面）。
pub const EXPECTED_ASSET_JAVA_ITEM_COUNT : Int32 = 394

///|
/// 家族 1 · ORM entity：inventory `orm` family。
pub const EXPECTED_ORM_FAMILY_ITEM_COUNT : Int32 = 162

///|
/// 家族 3 · xmeta：inventory `xmeta` family。
pub const EXPECTED_XMETA_FAMILY_ITEM_COUNT : Int32 = 1028

///|
/// 家族 4 · xbiz：inventory `xbiz` family（↔ nop-biz-model XBI_FAMILY_ITEM_COUNT）。
pub const EXPECTED_XBIZ_FAMILY_ITEM_COUNT : Int32 = 912

///|
/// 家族 5 · API：inventory `api` family（↔ nop-rpc-model API_FAMILY_ITEM_COUNT）。
pub const EXPECTED_API_FAMILY_ITEM_COUNT : Int32 = 4

///|
/// 家族 6 · REST crud：fixture 操作契约计数（getById/queryList/findPage/save/delete）。
pub const EXPECTED_REST_OP_COUNT : Int32 = 5

///|
/// 家族 6 · REST crud：Input/OutputBean 落盘文件计数。
pub const EXPECTED_REST_BEAN_COUNT : Int32 = 2

///|
/// 家族 2 · DAO：Mapper 接口方法契约计数（findAll/findFirst/findPage/save）。
pub const EXPECTED_DAO_MAPPER_METHOD_COUNT : Int32 = 4

///|
/// 家族 2 · DAO：_dao.beans.xml bean 契约计数。
pub const EXPECTED_DAO_BEAN_COUNT : Int32 = 1

///|
/// 家族 7 · DDL：方言封闭词表计数（↔ nop-orm-model ddl_dialect_names().length()）。
pub const EXPECTED_DDL_DIALECT_COUNT : Int32 = 21

///|
/// 家族 1/3/8 共用：实体 fixture 字段契约计数（id/channelType/sessionId/version/amount/active）。
pub const EXPECTED_ENTITY_FIELD_COUNT : Int32 = 6

///|
/// 家族 8 · GraphQL：投影字段契约计数（同一实体 fixture 派生）。
pub const EXPECTED_GRAPHQL_FIELD_COUNT : Int32 = 6

///|
/// 家族 4 · xbiz：corpus 投影 face 内部 action 注册计数（fixture doInternal）。
pub const EXPECTED_GRAPHQL_INTERNAL_COUNT : Int32 = 1

///|
/// 契约家族总数（实体/DAO/xmeta/xbiz/API/REST/GraphQL 形/DDL）。
pub const EXPECTED_CONTRACT_FAMILY_COUNT : Int32 = 8

///|
/// 自持实体 fixture（镜像 corpus 形：NopAiChannelSession 族 camelCase prop +
/// 注释标签 + snake 表名）的钉定 sha256；篡改即红（守卫活性探针同测）。
pub const EXPECTED_ENTITY_FIXTURE_DIGEST : String = "76cfc1d4ecf6fd3ec58bf2e6d1aa912f8aaa15cf98a9841abe81f282b4e93b99"

///|
/// 上游生成头 `__XGEN_FORCE_OVERRIDE__` 保留层标记（rpc-model 同名常量镜像位）。
pub const EXPECTED_FORCE_OVERRIDE_MARKER : String = "__XGEN_FORCE_OVERRIDE__"
