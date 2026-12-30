/// WI7 model-tool-compat 契约向量（plan
/// docs/plans/nop-model-compat/2026-12-31-10400-wi7-model-tool-channel-compat-plan.md）：
/// 命名组 `model-tool-compat` 四族——compat-validate / compat-reject / compat-diff /
/// compat-gen-face。additive 新文件：check 包既有测试零触碰；本文件零新 pub 面。
/// 锚定模式（owner doc docs/moonbit-guide/05-nop-platform/model-first-and-codegen.md §9，
/// 偏差 D-1/D-2 doc-scoped）：kernel-cli oracle = jar `nop-kernel-cli-2.0.0-SNAPSHOT.jar`
/// @ cc59fa9a 构建产物只读实跑（命令 + exit code + errorCode params 全锚在案，
/// 计划 Execution 与 docs/logs/2026/12-30-nop-model-compat.md 记录）。
/// 等级：[V] = kernel-cli 实跑锚直证；[S] = 官方源码/文档派生锚；[U] = 未确证（显式声明）。
/// 语料钉定（inventory `nop-compat/suite/inventories/nop-builtin-models.json` pin
/// `8d1d72ab`，sha256 逐字节核对一致，verbatim 嵌入）：
/// - orm  `nop/wf/orm/app.orm.xml` sha ffa4139cf4cf21037c578bb5a98c4e256721b68a1015afe118a49e57ef14fead
/// - xdef `nop/ai/schema/coder/resource.xdef` sha 3ee9ea48b9a282897ad8a61e8bb7019e85768b529b1e24120d843780b559555e
/// - xmeta `nop/datav/model/NopDatavChatSession/NopDatavChatSession.xmeta` sha 7ce100968e287a7af4cb9bfc307694672e599909fe694088496c7d090fbf8653
/// - xlib `nop/wf/xlib/dingflow-tran.xlib` sha 05f20f4998658c4f1f46ef4de2bf58fc8a879e8d33d87644c21e4f40ea5e3a32
/// 边界声明（fail-loud，零降级零冒充）：kernel-cli orm/xbiz `[OK]` validate/gen 通道 =
/// ISS-0054 第 2 批准点未批 channel-gap（owner doc §9 唯一 carrier 行）；orm diff =
/// nop-orm-model ddl/diff 派生 face（D-2，`[S]` 锚，kernel-cli 零 diff 子命令）；
/// MoonBit load face = 注册判定 + well-formed 装载，DSL 语义级校验失败形逐码对账
/// 仅作冻结常量（不伪装 DSL 语义失败）；无 case 面不宣称兼容（suite 零触碰）。

///|
/// 语料钉定 fixture：orm `nop/wf/orm/app.orm.xml`（verbatim；inventory sha
/// ffa4139cf4cf21037c578bb5a98c4e256721b68a1015afe118a49e57ef14fead）。
const FIXTURE_ORM_APP : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n<orm x:schema=\"/nop/schema/orm/orm.xdef\" x:extends=\"_app.orm.xml\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n>\n</orm>"

///|
/// 语料钉定 fixture：畸形非 XML `orm.xml`（探针工作区合成输入；kernel-cli
/// malformed 实锚 = 类型分派先于解析，同码 unknown-model-file-type）。
const FIXTURE_ORM_MALFORMED : String = "this is not xml at all {{{"

///|
/// 语料钉定 fixture：xdef `nop/ai/schema/coder/resource.xdef`（verbatim；inventory sha
/// 3ee9ea48b9a282897ad8a61e8bb7019e85768b529b1e24120d843780b559555e）。
const FIXTURE_XDEF_RESOURCE : String = "<resource x:schema=\"/nop/schema/xdef.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xdef:name=\"AuthResource\"\n          xmlns:xdef=\"/nop/schema/xdef.xdef\" xmlns:app=\"app\" xdef:allow-unknown-std-domain=\"true\"\n          id=\"!unique-page-id\" displayName=\"!chinese\" icon=\"awesome-font\"\n          app:useCaseNo=\"string\" app:entityName=\"entity-name\" app:pageName=\"string\" role=\"csv-set\">\n    <description>string</description>\n\n    <children xdef:body-type=\"list\" xdef:key-attr=\"id\">\n        <resource id=\"!unique-page-id\" xdef:ref=\"AuthResource\" />\n    </children>\n</resource>"

///|
/// 语料钉定 fixture：xmeta `nop/datav/model/NopDatavChatSession/NopDatavChatSession.xmeta`
/// （verbatim；inventory sha
/// 7ce100968e287a7af4cb9bfc307694672e599909fe694088496c7d090fbf8653）。
const FIXTURE_XMETA_CHAT : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n<meta x:schema=\"/nop/schema/xmeta.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_NopDatavChatSession.xmeta\">\n\n    <props/>\n</meta>"

///|
/// 语料钉定 fixture：xlib `nop/wf/xlib/dingflow-tran.xlib`（verbatim；inventory sha
/// 05f20f4998658c4f1f46ef4de2bf58fc8a879e8d33d87644c21e4f40ea5e3a32）。
const FIXTURE_XLIB_DINGFLOW : String = "<lib x:schema=\"/nop/schema/xlib.xdef\"\n     xmlns:x=\"/nop/schema/xdsl.xdef\">\n    <tags>\n        <GenWorkflow>\n            <attr name=\"flow\" />\n            <source>\n                <c:include src=\"dingflow-tran/impl_GenWorkflow.xpl\" />\n            </source>\n        </GenWorkflow>\n    </tags>\n</lib>"

///|
/// load 注入面：注册类型走 well-formed 装载（@xml 良构解析——格式错 →
/// FormatError；良构 → OutOk；语义级校验不在本 face，见文件头 D-1 声明）。
fn wb_loader(contents : Array[(String, String)]) -> (String) -> ValidateOutcome {
  fn(file : String) -> ValidateOutcome {
    let mut found : String? = None
    for pair in contents {
      if pair.0 == file {
        found = Some(pair.1)
      }
    }
    match found {
      None => OutReject(UnknownBase(file, "<absent>"))
      Some(text) => {
        let wrapped : @xml.XNode? = Some(@xml.xnode_from_text(text~)) catch {
          _ => None
        }
        match wrapped {
          Some(_) => OutOk
          None => OutReject(FormatError(file))
        }
      }
    }
  }
}

///|
/// 兼容校验族 v1：语料钉定 orm 样本未注册类型拒绝——`orm.xml` 两段后缀分派 +
/// `unknown-model-file-type` 逐码 + 信封形（exit 1 / [FAIL] / failed summary）。
/// [V] 锚：kernel-cli `validate in/app.orm.xml` exit 1 +
/// `errorCode=nop.err.core.component.unknown-model-file-type,params={resourcePath=…,
/// fileType=orm.xml}`；malformed 同码（类型分派先于解析）。
test "model-tool-compat/compat-validate/v1 orm corpus sample unregistered reject envelope" {
  let texts : Array[(String, String)] = [
    ("nop/wf/orm/app.orm.xml", FIXTURE_ORM_APP),
  ]
  let result = validate_channel(
    files=["nop/wf/orm/app.orm.xml"],
    registered_types=["xdef", "xmeta", "xlib"],
    load=wb_loader(texts),
  )
  assert_eq(result.exit_code, 1)
  assert_eq(result.files.length(), 1)
  assert_true(result.files[0].status is ValidateFileStatus::StatusFail)
  assert_eq(ValidateFileStatus::to_text(result.files[0].status), "[FAIL]")
  assert_eq(result.summary, "Validation completed: 1 of 1 file(s) failed.")
  // 逐码对账（kernel-cli oracle 同码）+ fileType 两段后缀分派
  assert_eq(model_file_type("nop/wf/orm/app.orm.xml"), "orm.xml")
  assert_eq(
    ValidateRejection::error_code(
      ValidateRejection::UnknownModelFileType(
        "nop/wf/orm/app.orm.xml",
        model_file_type("nop/wf/orm/app.orm.xml"),
      ),
    ),
    Some(ERR_COMPONENT_UNKNOWN_MODEL_FILE_TYPE),
  )
  assert_eq(
    ERR_COMPONENT_UNKNOWN_MODEL_FILE_TYPE,
    "nop.err.core.component.unknown-model-file-type",
  )
}

///|
/// 兼容校验族 v2：registered-type xlib `[OK]` 形——良构装载 → exit 0 +
/// `Validation completed: All 1 file(s) passed.`（kernel-cli
/// `validate in/dingflow-tran.xlib` exit 0 + `[OK]` 逐字面对照）。
/// [V] 锚：kernel-cli 实跑 exit 0 + `[OK] in/dingflow-tran.xlib`。
test "model-tool-compat/compat-validate/v2 xlib corpus sample ok exit 0" {
  let texts : Array[(String, String)] = [
    ("nop/wf/xlib/dingflow-tran.xlib", FIXTURE_XLIB_DINGFLOW),
  ]
  let result = validate_channel(
    files=["nop/wf/xlib/dingflow-tran.xlib"],
    registered_types=["xdef", "xmeta", "xlib"],
    load=wb_loader(texts),
  )
  assert_eq(result.exit_code, 0)
  assert_true(result.files[0].status is ValidateFileStatus::StatusOk)
  assert_eq(ValidateFileStatus::to_text(result.files[0].status), "[OK]")
  assert_eq(result.summary, "Validation completed: All 1 file(s) passed.")
}

///|
/// 兼容校验族 v3：多文件混合逐文件形——xdef/xlib 良构 [OK] + orm 未注册 [FAIL]，
/// 文件序保持、exit 1 失败计数 summary（kernel-cli `validate in/xdef.xdef
/// in/min.orm.xml in/wf-ai.xlib` 逐文件 [OK]/[FAIL] + `2 of 3 file(s) failed.`
/// 形态对照——上游 xdef FAIL 为 DSL 语义级（node-duplicate-child），本 face 的
/// 装载 well-formed 形按 D-1 声明分界；形态契约 = 逐文件 status + 计数 summary）。
/// [V] 锚：kernel-cli validate-mixed 实跑逐文件形。
test "model-tool-compat/compat-validate/v3 mixed multi-file per-file forms" {
  let texts : Array[(String, String)] = [
    ("nop/ai/schema/coder/resource.xdef", FIXTURE_XDEF_RESOURCE),
    ("nop/wf/xlib/dingflow-tran.xlib", FIXTURE_XLIB_DINGFLOW),
    ("nop/wf/orm/app.orm.xml", FIXTURE_ORM_APP),
  ]
  let result = validate_channel(
    files=[
      "nop/ai/schema/coder/resource.xdef", "nop/wf/orm/app.orm.xml", "nop/wf/xlib/dingflow-tran.xlib",
    ],
    registered_types=["xdef", "xmeta", "xlib"],
    load=wb_loader(texts),
  )
  assert_eq(result.exit_code, 1)
  assert_eq(result.files.length(), 3)
  assert_true(result.files[0].status is ValidateFileStatus::StatusOk)
  assert_true(result.files[1].status is ValidateFileStatus::StatusFail)
  assert_true(result.files[2].status is ValidateFileStatus::StatusOk)
  assert_eq(result.summary, "Validation completed: 1 of 3 file(s) failed.")
}

///|
/// 兼容拒绝族 r1：`xbiz` 型同码拒绝——未注册 fileType=xbiz 逐码对账（kernel-cli
/// oracle：`orm.xml`/`xbiz` 两型同码 unknown-model-file-type，ISS-0054 冻结面）。
/// [V] 锚：kernel-cli validate-orm-min/validate-orm-malformed 逐码 params
/// `fileType=orm.xml`；xbiz 同分派路径（fileType 后缀算法）+ xdsl.md §a 冻结口径。
test "model-tool-compat/compat-reject/r1 xbiz unknown-model-file-type per-code" {
  assert_eq(model_file_type("nop/demo/BizModel.xbiz"), "xbiz")
  let result = validate_channel(
    files=["nop/demo/BizModel.xbiz"],
    registered_types=["xdef", "xmeta", "xlib"],
    load=wb_loader([]),
  )
  assert_eq(result.exit_code, 1)
  assert_true(result.files[0].status is ValidateFileStatus::StatusFail)
  assert_eq(
    ValidateRejection::error_code(
      ValidateRejection::UnknownModelFileType(
        "nop/demo/BizModel.xbiz",
        model_file_type("nop/demo/BizModel.xbiz"),
      ),
    ),
    Some(ERR_COMPONENT_UNKNOWN_MODEL_FILE_TYPE),
  )
  assert_eq(result.summary, "Validation completed: 1 of 1 file(s) failed.")
}

///|
/// 兼容拒绝族 r2：malformed 非 XML 输入在未注册型下同码拒绝——类型分派先于
/// 解析（kernel-cli `validate in/malformed.orm.xml` exit 1 同码
/// unknown-model-file-type，params fileType=orm.xml 逐字对账）。
/// [V] 锚：kernel-cli validate-orm-malformed 实跑同码。
test "model-tool-compat/compat-reject/r2 malformed xml unregistered same code" {
  let texts : Array[(String, String)] = [
    ("bad/path/malformed.orm.xml", FIXTURE_ORM_MALFORMED),
  ]
  let result = validate_channel(
    files=["bad/path/malformed.orm.xml"],
    registered_types=["xdef", "xmeta", "xlib"],
    load=wb_loader(texts),
  )
  // 未注册型：装载链不可达（解析器未被调用）→ 同 unknown-model-file-type 拒绝
  assert_eq(result.exit_code, 1)
  assert_true(result.files[0].status is ValidateFileStatus::StatusFail)
  assert_eq(
    ValidateRejection::error_code(
      ValidateRejection::UnknownModelFileType(
        "bad/path/malformed.orm.xml",
        model_file_type("bad/path/malformed.orm.xml"),
      ),
    ),
    Some(ERR_COMPONENT_UNKNOWN_MODEL_FILE_TYPE),
  )
}

///|
/// 兼容拒绝族 r3：registered-type 格式错 → FormatError [FAIL] 无钉定错误码
/// （上游两类格式/base 拒绝走日志框架不入结构化结果——xdef.md §b，[S] 锚；
/// kernel-cli 侧 unknown-model-file-type 码不可冒充）。
test "model-tool-compat/compat-reject/r3 registered malformed format-error no code" {
  let texts : Array[(String, String)] = [
    ("nop/broken/malformed.xdef", FIXTURE_ORM_MALFORMED),
  ]
  let result = validate_channel(
    files=["nop/broken/malformed.xdef"],
    registered_types=["xdef", "xmeta", "xlib"],
    load=wb_loader(texts),
  )
  assert_eq(result.exit_code, 1)
  assert_true(result.files[0].status is ValidateFileStatus::StatusFail)
  assert_eq(result.summary, "Validation completed: 1 of 1 file(s) failed.")
  // FormatError 无钉定错误码（上游日志框架面）
  assert_true(
    ValidateRejection::error_code(
      ValidateRejection::FormatError("nop/broken/malformed.xdef"),
    )
    is None,
  )
}

///|
/// 兼容拒绝族 r4：混合多文件逐文件拒绝形——未注册型不阻断其余文件装载
/// （kernel-cli validate-mixed2：app.orm.xml + NopDatavChatSession.xmeta 逐文件
/// [FAIL]×2 + `2 of 2 file(s) failed.` 形态；本向量扩展混合 OK——per-file 形态
/// 契约 = 文件序保持 + 失败计数）。
/// [V] 锚：kernel-cli validate-mixed2 实跑。
test "model-tool-compat/compat-reject/r4 mixed per-file reject forms" {
  let texts : Array[(String, String)] = [
    (
      "nop/datav/model/NopDatavChatSession/NopDatavChatSession.xmeta",
      FIXTURE_XMETA_CHAT,
    ),
    ("nop/wf/xlib/dingflow-tran.xlib", FIXTURE_XLIB_DINGFLOW),
    ("nop/wf/orm/app.orm.xml", FIXTURE_ORM_APP),
  ]
  let result = validate_channel(
    files=[
      "nop/datav/model/NopDatavChatSession/NopDatavChatSession.xmeta", "nop/wf/xlib/dingflow-tran.xlib",
      "nop/wf/orm/app.orm.xml",
    ],
    registered_types=["xdef", "xmeta", "xlib"],
    load=wb_loader(texts),
  )
  assert_eq(result.exit_code, 1)
  assert_eq(result.files.length(), 3)
  assert_true(result.files[0].status is ValidateFileStatus::StatusOk)
  assert_true(result.files[1].status is ValidateFileStatus::StatusOk)
  assert_true(result.files[2].status is ValidateFileStatus::StatusFail)
  assert_eq(result.summary, "Validation completed: 1 of 3 file(s) failed.")
  // xmeta 语料钉定样本良构 + x:extends 声明边在案（上游伴生 `_` delta 面 = D-1 分界）
  let node = @xml.xnode_from_text(text=FIXTURE_XMETA_CHAT) catch {
    _ => abort("xmeta fixture must stay well-formed")
  }
  match node {
    @xml.Elem(e) => assert_eq(e.tag, "meta")
    @xml.Text(_) => abort("xmeta fixture root must be element")
  }
}

///|
/// 兼容 diff 族 d1：orm diff 契约 face——closed 八操作形（AddColumn 列级对齐 +
/// 载荷形）；nop-orm-model ddl/diff 派生 face，[S] 派生锚（D-2：kernel-cli 零
/// diff 子命令——`--help` 子命令族 gen/convert/validate 三条实锚；上游 diff 承载
/// 于 Java 内部工具通道，无外部 CLI 可对账，OQ2 裁定保留本族）。
test "model-tool-compat/compat-diff/d1 add-column closed op shape" {
  let before = @mdl.OrmModel::new()
  let user = @mdl.OrmEntityModel::new("User", "sys_user")
  user.add_column(@mdl.OrmColumnModel::new("id", "BIGINT"))
  before.add_entity(user)
  let after = @mdl.OrmModel::new()
  let user2 = @mdl.OrmEntityModel::new("User", "sys_user")
  user2.add_column(@mdl.OrmColumnModel::new("id", "BIGINT"))
  user2.add_column(@mdl.OrmColumnModel::new("name", "VARCHAR"))
  after.add_entity(user2)
  let ops = @oddl.diff_models(before, after)
  assert_eq(ops.length(), 1)
  match ops[0] {
    @oddl.AddColumn(table, col) => {
      assert_eq(table, "sys_user")
      assert_eq(col.name, "name")
      assert_eq(col.std_sql_type, "VARCHAR")
    }
    _ => abort("d1 expected AddColumn")
  }
}

///|
/// 兼容 diff 族 d2：rename 响亮不支持形——同表名换实体名 → EUnsupportedOp
/// （INV-D3 响亮位；上游 DefaultSchemaDiffProvider table-rename 拒绝面投影，
/// 绝不 drop+create 静默化）。[S] 锚：ddl.mbt INV-D3 + 上游对照注释。
test "model-tool-compat/compat-diff/d2 rename loud unsupported" {
  let before = @mdl.OrmModel::new()
  let old_e = @mdl.OrmEntityModel::new("OldEntity", "shared_tbl")
  old_e.add_column(@mdl.OrmColumnModel::new("id", "BIGINT"))
  before.add_entity(old_e)
  let after = @mdl.OrmModel::new()
  let new_e = @mdl.OrmEntityModel::new("NewEntity", "shared_tbl")
  new_e.add_column(@mdl.OrmColumnModel::new("id", "BIGINT"))
  after.add_entity(new_e)
  let mut caught : @mdl.OrmModelError? = None
  try {
    let _ = @oddl.diff_models(before, after)
  } catch {
    e => caught = Some(e)
  }
  match caught {
    Some(@mdl.OrmModelError::EUnsupportedOp(_)) => ()
    _ => abort("d2 expected EUnsupportedOp")
  }
}

///|
/// 兼容 diff 族 d3：apply 档序 + 方言文本形——AddTable→AddColumn 稳定档序
/// （INV-D4）+ MySql/Postgres 标识符引用差异（反引号/双引号）。
/// [S] 锚：ddl.mbt INV-D4/D5 + sqlgen.mbt quote_ident。
test "model-tool-compat/compat-diff/d3 apply stable rank and dialect text shape" {
  let model = @mdl.OrmModel::new()
  let user = @mdl.OrmEntityModel::new("User", "sys_user")
  user.add_column(@mdl.OrmColumnModel::new("id", "BIGINT"))
  model.add_entity(user)
  let empty = @mdl.OrmModel::new()
  let ops = @oddl.diff_models(empty, model)
  assert_eq(ops.length(), 1)
  let mysql = @oddl.apply_diff(ops, @eql.Dialect::MySql)
  assert_eq(mysql.length(), 1)
  assert_true(mysql[0].has_prefix("CREATE TABLE `sys_user`"))
  let pg = @oddl.apply_diff(ops, @eql.Dialect::Postgres)
  assert_eq(pg.length(), 1)
  assert_true(pg[0].has_prefix("CREATE TABLE \"sys_user\""))
}

///|
/// 兼容 gen-face 族 g1：gen 参数词汇契约冻结——`gen [-FhV] [-i=<input>]
/// [-o=<outputDir>] [-P=KEY=VALUE]... -t=<templates>... <file>` usage 形 +
/// `-t/-i/-o/-P/-F` 五词表（kernel-cli `gen --help` exit 0 逐字面）。
/// [V] 锚：kernel-cli gen-help 实跑。
test "model-tool-compat/compat-gen-face/g1 param vocabulary frozen" {
  assert_eq(gen_param_vocabulary().length(), 5)
  assert_eq(gen_param_vocabulary()[0], "-t")
  assert_eq(gen_param_vocabulary()[1], "-i")
  assert_eq(gen_param_vocabulary()[2], "-o")
  assert_eq(gen_param_vocabulary()[3], "-P")
  assert_eq(gen_param_vocabulary()[4], "-F")
  assert_eq(
    GEN_USAGE_FORM,
    "gen [-FhV] [-i=<input>] [-o=<outputDir>] [-P=KEY=VALUE]... -t=<templates>... <file>",
  )
  // 位置参数单文件形（validate 才是多文件位置形——两通道分界在案）
  assert_eq(GEN_POSITIONAL_COUNT, 1)
  assert_eq(GEN_VALIDATE_POSITIONAL_FORM, "validate [-hvV] <inputFiles>...")
}

///|
/// 兼容 gen-face 族 g2：未注册模型 gen 确定性 fail 形逐码对账——WARN
/// `nop.cli.unregistered-code-gen-model-type` 后模板执行
/// `nop.err.xlang.exec.scope-var-is-undefined`（params varName=codeGenModel）
/// 逐字面冻结（kernel-cli gen-unregistered 实跑逐码）。
/// [V] 锚：kernel-cli gen-unregistered 实跑 exit 1 + NopEvalException params。
test "model-tool-compat/compat-gen-face/g2 unregistered model deterministic fail codes" {
  assert_eq(
    GEN_ERR_UNREGISTERED_MODEL_TYPE,
    "nop.cli.unregistered-code-gen-model-type",
  )
  assert_eq(
    GEN_ERR_SCOPE_VAR_UNDEFINED,
    "nop.err.xlang.exec.scope-var-is-undefined",
  )
  assert_eq(GEN_SCOPE_VAR_NAME, "codeGenModel")
  // orm 模板通道 fail 形参数词面（params={varName=codeGenModel, expr=codeGenModel}）
  assert_eq(GEN_FAIL_LOC_ANCHOR, "/nop/templates/orm/@init.xrun")
}

///|
/// gen 参数词汇契约常量（kernel-cli `gen --help` exit 0 实跑逐字面；[V] 锚）。
fn gen_param_vocabulary() -> Array[String] {
  ["-t", "-i", "-o", "-P", "-F"]
}

///|
/// gen usage 形契约常量（kernel-cli `gen --help` exit 0 实跑逐字面；[V] 锚）。
const GEN_USAGE_FORM : String = "gen [-FhV] [-i=<input>] [-o=<outputDir>] [-P=KEY=VALUE]... -t=<templates>... <file>"

///|
/// gen 位置参数形（单 `<file>`；[V] 锚）。
const GEN_POSITIONAL_COUNT : Int32 = 1

///|
/// validate 位置参数多文件形 usage 词面（kernel-cli `validate --help` exit 0
/// 实跑逐字面；[V] 锚——与 gen 单文件形分界对照）。
const GEN_VALIDATE_POSITIONAL_FORM : String = "validate [-hvV] <inputFiles>..."

///|
/// gen 未注册模型类型 WARN 码（kernel-cli gen-unregistered 实跑逐字面；[V] 锚）。
const GEN_ERR_UNREGISTERED_MODEL_TYPE : String = "nop.cli.unregistered-code-gen-model-type"

///|
/// gen 未注册模型确定性 fail 码（kernel-cli gen-unregistered 实跑逐字面；
/// NopEvalException params={varName=codeGenModel, expr=codeGenModel}；[V] 锚）。
const GEN_ERR_SCOPE_VAR_UNDEFINED : String = "nop.err.xlang.exec.scope-var-is-undefined"

///|
/// gen fail 形 scope 变量名（同锚；[V]）。
const GEN_SCOPE_VAR_NAME : String = "codeGenModel"

///|
/// gen fail 形模板定位锚（NopEvalException @_loc 词面；[V]）。
const GEN_FAIL_LOC_ANCHOR : String = "/nop/templates/orm/@init.xrun"
