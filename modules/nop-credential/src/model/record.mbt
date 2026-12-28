// Closed entity field faces (Closed Adjudication (a)) — upstream
// nop-credential/nop-credential-dao/src/main/java/io/nop/credential/dao/entity/_gen/.
//
// _NopCredential.java PROP_ID 1-15 exactly (adjudicated face):
//   credentialId(1, PK) / name(2) / typeName(3) / data(4) / status(5) /
//   delFlag(6) / usageScope(7) / lastUsedAt(8) / expireAt(9) / testResult(10) /
//   version(11) / createTime(12) / createdBy(13) / updateTime(14) /
//   updatedBy(15)
// Upstream at the pinned commit additionally carries remark(16) / scope(17) /
// ownerId(18) beyond the adjudicated 15-field closure (W11 ownership
// evolution); the ownership face consumes scope/ownerId as injected decision
// parameters (README key findings), so those three props are not ported here.
// DynamicOrmEntity / PROP_ID_TO_NAME mechanism face = host ORM (not ported).

///|
pub const PROP_ID_CREDENTIAL_ID : Int32 = 1

///|
pub const PROP_ID_NAME : Int32 = 2

///|
pub const PROP_ID_TYPE_NAME : Int32 = 3

///|
pub const PROP_ID_DATA : Int32 = 4

///|
pub const PROP_ID_STATUS : Int32 = 5

///|
pub const PROP_ID_DEL_FLAG : Int32 = 6

///|
pub const PROP_ID_USAGE_SCOPE : Int32 = 7

///|
pub const PROP_ID_LAST_USED_AT : Int32 = 8

///|
pub const PROP_ID_EXPIRE_AT : Int32 = 9

///|
pub const PROP_ID_TEST_RESULT : Int32 = 10

///|
pub const PROP_ID_VERSION : Int32 = 11

///|
pub const PROP_ID_CREATE_TIME : Int32 = 12

///|
pub const PROP_ID_CREATED_BY : Int32 = 13

///|
pub const PROP_ID_UPDATE_TIME : Int32 = 14

///|
pub const PROP_ID_UPDATED_BY : Int32 = 15

///|
/// _NopCredential field face (PROP_ID 1-15). Timestamps are epoch-millis
/// Int64 projections; delFlag keeps the upstream Byte/Integer tri-state
/// (None = NULL row, not deleted); data = ciphertext blob text (plaintext
/// boundary = host crypto — upstream setData(encrypt(...)) / setData(null)
/// mechanics = host).
pub(all) struct NopCredential {
  credential_id : String
  name : String
  type_name : String
  data : String?
  status : String?
  del_flag : Int32?
  usage_scope : String?
  last_used_at : Int64?
  expire_at : Int64?
  test_result : String?
  version : Int32?
  create_time : Int64?
  created_by : String?
  update_time : Int64?
  updated_by : String?
}

///|
/// _NopCredentialAuth.java L25-52 field face: authId(1, PK) / credentialId(2)
/// / roleId(3) / createTime(4) / createdBy(5); ref credential = host ORM
/// relation face (not ported as an object reference).
pub(all) struct NopCredentialAuth {
  auth_id : String
  credential_id : String
  role_id : String
  create_time : Int64?
  created_by : String?
}

///|
/// _NopCredentialUsage.java L25-45 field face: usageId(1, PK) /
/// credentialId(2) / consumerRef(3) / createTime(4); ref credential = host.
pub(all) struct NopCredentialUsage {
  usage_id : String
  credential_id : String
  consumer_ref : String
  create_time : Int64?
}

///|
/// _NopCredentialOauthState.java L25-49 field face: state(1, PK) /
/// credentialId(2) / userId(3) / expireAt(4) / consumed(5) / createTime(6) /
/// createdBy(7). Field face only — the state lifecycle (consume-on-use,
/// expiry, cleanup) = host OAuth flow (Closed Adjudication (e)).
pub(all) struct NopCredentialOauthState {
  state : String
  credential_id : String
  user_id : String
  expire_at : Int64?
  consumed : Bool?
  create_time : Int64?
  created_by : String?
}

///|
/// api POJO face CredentialData.java (53L): typeName (optional, W16-impl
/// additive) + fields map; null fields map normalizes to an empty map
/// (upstream constructor L34-37).
pub(all) struct CredentialData {
  type_name : String?
  fields : Map[String, String]
}

///|
/// Upstream CredentialData(fields) one-arg constructor (typeName = null).
pub fn CredentialData::make(fields : Map[String, String]) -> CredentialData {
  { type_name: None, fields, }
}

///|
/// Upstream getField(name): fields.get(name).
pub fn CredentialData::get_field(
  self : CredentialData,
  name : String,
) -> String? {
  self.fields.get(name)
}

///|
/// api POJO face MaskedCredential.java (30L): masked fields map; null
/// normalizes to an empty map (upstream constructor L23-25).
pub(all) struct MaskedCredential {
  fields : Map[String, String]
}

///|
/// api POJO face TestResult.java (41L): success / message / testedAt
/// (Timestamp -> epoch-millis Int64 projection). Upstream W2 behavior:
/// success=false + descriptive message (not a silent no-op).
pub(all) struct TestResult {
  success : Bool
  message : String
  tested_at : Int64?
}
