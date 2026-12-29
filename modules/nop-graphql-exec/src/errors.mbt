/// W10-graphql-exec（api WI2）：错误码常量面——上游实名锚 pin
/// `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`：
/// - `GraphQLEngine.java:264-297` 单 operation 文档强制 `ERR_GRAPHQL_DOC_OPERATION_SIZE_NOT_ONE`
/// - `GraphQLEngine.java:455` operationName 未知 → `ERR_GRAPHQL_UNKNOWN_OPERATION`
/// - `GraphQLDocumentParser.java:728-736` inline fragment 显式拒
///   `ERR_GRAPHQL_PARSE_UNSUPPORTED_INLINE_FRAGMENT`
/// - `GraphQLSelectionResolver.java:320/:522` UNKNOWN_FRAGMENT / UNKNOWN_VAR
///   （UNKNOWN_DIRECTIVE 同族 :69-84 import 面）
/// - `GraphQLArgumentValidator.java:29-110` FIELD_NULL_ARG / FIELD_EMPTY_ARG
/// - `GraphQLSelectionResolver.java` maxDepth 面 → `ERR_GRAPHQL_QUERY_EXCEED_MAX_DEPTH`
///   （链深/循环防护按上游 checkFragmentExpansion 语义，循环码本仓定义为
///   ERR_GRAPHQL_FRAGMENT_CYCLE——上游循环在 resolve 阶段静默、执行期 StackOverflow，
///   本仓改为 parse 期响亮，差异登记 README）
/// - 响应信封扩展键：`ApiConstants.java:289` GRAPHQL_EXTENSION_ERROR_CODE =
///   "nop-error-code" / GRAPHQL_EXTENSION_STATUS = "nop-status"

///|
pub const ERR_GRAPHQL_DOC_OPERATION_SIZE_NOT_ONE : String = "ERR_GRAPHQL_DOC_OPERATION_SIZE_NOT_ONE"

///|
pub const ERR_GRAPHQL_UNKNOWN_OPERATION : String = "ERR_GRAPHQL_UNKNOWN_OPERATION"

///|
pub const ERR_GRAPHQL_PARSE_UNSUPPORTED_INLINE_FRAGMENT : String = "ERR_GRAPHQL_PARSE_UNSUPPORTED_INLINE_FRAGMENT"

///|
pub const ERR_GRAPHQL_UNKNOWN_FRAGMENT : String = "ERR_GRAPHQL_UNKNOWN_FRAGMENT"

///|
pub const ERR_GRAPHQL_UNKNOWN_VAR : String = "ERR_GRAPHQL_UNKNOWN_VAR"

///|
pub const ERR_GRAPHQL_UNKNOWN_DIRECTIVE : String = "ERR_GRAPHQL_UNKNOWN_DIRECTIVE"

///|
pub const ERR_GRAPHQL_FRAGMENT_CYCLE : String = "ERR_GRAPHQL_FRAGMENT_CYCLE"

///|
pub const ERR_GRAPHQL_QUERY_EXCEED_MAX_DEPTH : String = "ERR_GRAPHQL_QUERY_EXCEED_MAX_DEPTH"

///|
pub const ERR_GRAPHQL_FIELD_NULL_ARG : String = "ERR_GRAPHQL_FIELD_NULL_ARG"

///|
pub const ERR_GRAPHQL_FIELD_EMPTY_ARG : String = "ERR_GRAPHQL_FIELD_EMPTY_ARG"

///|
pub const NOP_GRAPHQL_EXTENSION_STATUS : String = "nop-status"

///|
pub const NOP_GRAPHQL_EXTENSION_ERROR_CODE : String = "nop-error-code"
