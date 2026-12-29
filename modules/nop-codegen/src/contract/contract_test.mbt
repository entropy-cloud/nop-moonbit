///|
/// WI5 契约向量测试族（nop-model-compat 2026-12-29-9300 Closed Adjudication ④：
/// 八家族各 ≥1 契约向量 + EXPECTED_* fail-closed 计数守卫 + 篡改探针）。
/// 家族 1 实体 / 2 DAO / 3 xmeta / 4 xbiz / 5 API / 6 REST crud / 7 DDL /
/// 8 GraphQL 形。对账机制 = 契约 face（投影级，派生自已交付投影面 + inventory
/// 钉定摘要），不实时再生 Java 源码级产物（Adjudication ②）；模板驱动产出经
/// 既有 task.generate 编排面（XCodeGenerator extends TemplateFileGenerator
/// 对应面）+ 自持 per-family fixture 模板（镜像上游 orm-entity/orm/meta/api/
/// crud-api/deploy-sql 模板产出形）。

///|
/// 自持实体 fixture（镜像 corpus 形：NopAiChannelSession 族 camelCase prop +
/// snake 表名；pin 5b0e96ca…，ISS-0045）。
const ENT_XML : String = "<entity name=\"ChannelSession\" table=\"ai_channel_session\"><field name=\"id\" type=\"string\"/><field name=\"channelType\" type=\"string\"/><field name=\"sessionId\" type=\"string\"/><field name=\"version\" type=\"int\"/><field name=\"amount\" type=\"double\"/><field name=\"active\" type=\"bool\"/></entity>"

///|
/// per-family fixture 模板：orm-entity `_gen/_{simple}.java.xgen` 产出形
/// （PROP_NAME/PROP_ID 常量 + 注释标签，镜像上游 _NopAiChannelSession.java）。
const ENTITY_JAVABEAN_TPL : String = "package io.demo.dao.entity._gen;\n\npublic class _{{simple}} extends DynamicOrmEntity{\n{{#each fields}}    /* {{label}}: {{col}} {{sqlType}} */\n    public static final String PROP_NAME_{{name}} = \"{{name}}\";\n    public static final int PROP_ID_{{name}} = {{propId}};\n{{/each}}}\n"

///|
/// DAO 家族 fixture 模板：`{shortName}Mapper.java.xgen` 产出形。
const MAPPER_TPL : String = "package {{pkg}};\n\npublic interface {{simple}}Mapper {\n{{#each methods}}    {{sig}}\n{{/each}}\n}\n"

///|
/// DAO 家族 fixture 模板：`_dao.beans.xml.xgen` 产出形。
const DAO_BEANS_TPL : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n<beans x:schema=\"/nop/schema/beans.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n{{#each beans}}    <bean id=\"{{id}}\" class=\"{{class}}\"/>\n{{/each}}\n</beans>\n"

///|
/// xmeta 家族 fixture 模板：`{shortName}.xmeta.xgen` 产出形（x:schema 头 +
/// props 面逐 propId/displayName）。
const XMETA_TPL : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n<meta x:schema=\"/nop/schema/xmeta.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n    <props>\n{{#each fields}}        <prop name=\"{{name}}\" displayName=\"{{label}}\" propId=\"{{propId}}\"/>\n{{/each}}\n    </props>\n</meta>\n"

///|
/// xmeta 家族 fixture 模板：`_{shortName}.xmeta.xgen` delta 伴生产出形
/// （镜像 corpus `_NopDatavChatSession.xmeta` 头形）。
const XMETA_DELTA_TPL : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n<meta x:schema=\"/nop/schema/xmeta.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"ChannelSession.xmeta\">\n\n    <props/>\n</meta>\n"

///|
/// REST 家族 fixture 模板：`{shortName}Api.java.xgen` 产出形。
const CRUD_API_TPL : String = "package {{pkg}};\n\n@NopServiceApi\npublic interface {{simple}}Api {\n{{#each ops}}    {{ret}} {{name}}(@RequestBody {{req}} req);\n{{/each}}\n}\n"

///|
/// REST 家族 fixture 模板：Input/OutputBean 产出形。
const CRUD_BEAN_TPL : String = "package {{pkg}};\n\npublic class {{simple}}{{kind}} {\n{{#each fields}}    private {{type}} {{name}};\n{{/each}}\n}\n"

///|
/// helper：子串出现次数（fail-closed 计数断言承载）。
fn count_occurrences(s : String, sub : String) -> Int32 {
  let cs : Array[Char] = []
  for ch in s {
    cs.push(ch)
  }
  let bs : Array[Char] = []
  for ch in sub {
    bs.push(ch)
  }
  let n = cs.length()
  let m = bs.length()
  if m == 0 || n < m {
    return 0
  }
  let mut count = 0
  for i in 0..<=(n - m) {
    let mut ok = true
    for j in 0..<m {
      if cs[i + j] != bs[j] {
        ok = false
      }
    }
    if ok {
      count = count + 1
    }
  }
  count
}

///|
/// helper：包含断言。
fn assert_contains(s : String, sub : String) -> Unit raise {
  assert_true(s.contains(sub))
}

///|
/// helper：scope 构造（VMap 键值并入 each 内层作用域——MinimalRenderer 语义）。
fn vmap_of(pairs : Array[(String, String)]) -> @value.Value {
  let entries : Array[(String, @value.Value)] = []
  for p in pairs {
    entries.push((p.0, @value.VStr(p.1)))
  }
  @value.VMap(Map::from_array(entries))
}

///|
/// helper：单文件生成（模板驱动产出 = task.generate 编排 + MapTemplateLoader +
/// MinimalRenderer——XCodeGenerator 四要素对应面）。
fn gen_file(
  target~ : @task.InMemoryOutputTarget,
  root~ : String,
  tpl_path~ : String,
  tpl~ : String,
  target_path~ : String,
  scope~ : Map[String, @value.Value],
) -> String raise {
  let loader = @task.MapTemplateLoader::new(
    templates=Map::from_array([(tpl_path, tpl)]),
  )
  // 相对目标路径（去前导 "/"；task.resolve_target_path 绝对路径直通语义面）
  let rel = if target_path.has_prefix("/") {
    target_path[1:].to_owned()
  } else {
    target_path
  }
  let entry = @task.GenEntry::{
    template_path: tpl_path,
    target_path: rel,
    scope,
  }
  let report = @task.generate(
    @task.GenTask::new(target_root_path=root),
    target,
    loader,
    @render.MinimalRenderer::new(),
    entries=[entry],
  )
  assert_eq(report.written.length(), 1)
  match target.get(root + "/" + rel) {
    Some(t) => t
    None => fail("generated file missing: " + target_path)
  }
}

///|
/// helper：实体 fixture 的字段投影表（name/label/propId/sqlType；镜像
/// NopAiChannelSession 侧 PROP_ID 序 + 注释标签 + SQL 形）。
fn fixture_props() -> Array[Array[(String, String)]] {
  [
    [
      ("name", "id"),
      ("label", "主键"),
      ("propId", "1"),
      ("col", "id"),
      ("sqlType", "VARCHAR"),
    ],
    [
      ("name", "channelType"),
      ("label", "信道类型"),
      ("propId", "2"),
      ("col", "channel_type"),
      ("sqlType", "VARCHAR"),
    ],
    [
      ("name", "sessionId"),
      ("label", "会话ID"),
      ("propId", "3"),
      ("col", "session_id"),
      ("sqlType", "VARCHAR"),
    ],
    [
      ("name", "version"),
      ("label", "数据版本"),
      ("propId", "4"),
      ("col", "version"),
      ("sqlType", "INTEGER"),
    ],
    [
      ("name", "amount"),
      ("label", "金额"),
      ("propId", "5"),
      ("col", "amount"),
      ("sqlType", "DECIMAL"),
    ],
    [
      ("name", "active"),
      ("label", "是否启用"),
      ("propId", "6"),
      ("col", "active"),
      ("sqlType", "TINYINT"),
    ],
  ]
}

///|
/// helper：模板 each 项数组。
fn vlist_of(items : Array[Array[(String, String)]]) -> @value.Value {
  let vals : Array[@value.Value] = []
  for it in items {
    vals.push(vmap_of(it))
  }
  @value.VList(vals)
}

///|
/// 家族 1 · ORM entity：字段集/类型映射契约（gen.build_entity 校验接线 +
/// std-type 映射 + 字段序）+ `_gen/_{Simple}JavaBean` 可观察产出形契约
/// （PROP_ID 序/注释标签/计数 fail-closed）+ propId/标签经投影 face 携带
/// （nop-orm-model OrmColumnModel prop_id/display_name 面）。
test "wi5-orm-entity: field-set/type-mapping contract + _gen JavaBean observable shape" {
  // 守卫：fixture 钉定 digest（篡改探针见独立测试）
  assert_eq(@rpc.sha256_hex(ENT_XML), @contract.EXPECTED_ENTITY_FIXTURE_DIGEST)
  // 模型投影：字段集 + 类型映射（string/int/bool/double 全映射）
  let e = @gen.build_entity(model_xml=ENT_XML)
  assert_eq(e.name, "ChannelSession")
  assert_eq(e.table, "ai_channel_session")
  assert_eq(e.fields.length(), @contract.EXPECTED_ENTITY_FIELD_COUNT)
  assert_eq(e.fields[0].name, "id")
  assert_eq(e.fields[0].typ, "String")
  assert_eq(e.fields[3].name, "version")
  assert_eq(e.fields[3].typ, "Int")
  assert_eq(e.fields[4].name, "amount")
  assert_eq(e.fields[4].typ, "Double")
  assert_eq(e.fields[5].name, "active")
  assert_eq(e.fields[5].typ, "Bool")
  // 产出形契约：orm-entity _gen 模板驱动 → JavaBean 可观察结果
  let target = @task.InMemoryOutputTarget::new()
  let root = "/gen/demo-dao"
  let text = gen_file(
    target~,
    tpl_path="/nop/templates/orm-entity/_gen/_ChannelSession.java.xgen",
    tpl=ENTITY_JAVABEAN_TPL,
    target_path="/src/main/java/io/demo/dao/entity/_gen/_ChannelSession.java",
    scope=Map::from_array([
      ("simple", @value.VStr("ChannelSession")),
      ("fields", vlist_of(fixture_props())),
    ]),
    root~,
  )
  assert_contains(
    text, "public class _ChannelSession extends DynamicOrmEntity{",
  )
  assert_eq(
    count_occurrences(text, "public static final int PROP_ID_"),
    @contract.EXPECTED_ENTITY_FIELD_COUNT,
  )
  assert_contains(text, "/* 主键: id VARCHAR */")
  assert_contains(text, "PROP_NAME_channelType = \"channelType\"")
  assert_contains(text, "PROP_ID_sessionId = 3")
  assert_eq(
    count_occurrences(text, "public static final String PROP_NAME_"),
    @contract.EXPECTED_ENTITY_FIELD_COUNT,
  )
  // propId/标签经已交付 nop-orm-model 投影 face 携带
  let model = @mdl.OrmModel::new()
  let ent = @mdl.OrmEntityModel::new("ChannelSession", "ai_channel_session")
  let id_col = {
    ..@mdl.OrmColumnModel::new("id", "VARCHAR"),
    prop_id: Some(1),
    display_name: "主键",
  }
  id_col.primary = true
  ent.add_column(id_col)
  model.add_entity(ent)
  let col = model.require_entity("ChannelSession").columns[0]
  assert_eq(col.prop_id, Some(1))
  assert_eq(col.display_name, "主键")
  assert_true(col.primary)
}

///|
/// 家族 2 · DAO：Mapper 接口 face + `_dao.beans.xml` shape 契约
/// （模板驱动产出；方法/bean 计数 fail-closed）。
test "wi5-dao: mapper interface face + dao beans xml shape contract" {
  let target = @task.InMemoryOutputTarget::new()
  let root = "/gen/demo-dao"
  let methods = [
    [("sig", "List<ChannelSession> findAll(Collection<ChannelSession> set)")],
    [
      (
        "sig", "ChannelSession findFirst(java.util.function.Predicate<ChannelSession> predicate)",
      ),
    ],
    [("sig", "Page<ChannelSession> findPage(QueryBean q)")],
    [("sig", "void save(ChannelSession entity)")],
  ]
  let mapper = gen_file(
    target~,
    tpl_path="/nop/templates/orm/demo-dao/ChannelSessionMapper.java.xgen",
    tpl=MAPPER_TPL,
    target_path="/src/main/java/io/demo/dao/ChannelSessionMapper.java",
    scope=Map::from_array([
      ("pkg", @value.VStr("io.demo.dao")),
      ("simple", @value.VStr("ChannelSession")),
      ("methods", vlist_of(methods)),
    ]),
    root~,
  )
  assert_contains(mapper, "public interface ChannelSessionMapper {")
  assert_eq(
    count_occurrences(mapper, "    "),
    @contract.EXPECTED_DAO_MAPPER_METHOD_COUNT,
  )
  assert_contains(mapper, "Page<ChannelSession> findPage(QueryBean q)")
  let beans = gen_file(
    target~,
    tpl_path="/nop/templates/orm/beans/_dao.beans.xml.xgen",
    tpl=DAO_BEANS_TPL,
    target_path="/src/main/resources/_vfs/nop/demo/beans/_dao.beans.xml",
    scope=Map::from_array([
      (
        "beans",
        vlist_of([
          [
            ("id", "io.demo.dao.ChannelSessionMapper"),
            ("class", "io.demo.dao.ChannelSessionMapperImpl"),
          ],
        ]),
      ),
    ]),
    root~,
  )
  assert_contains(beans, "<beans x:schema=\"/nop/schema/beans.xdef\"")
  assert_eq(
    count_occurrences(beans, "<bean "),
    @contract.EXPECTED_DAO_BEAN_COUNT,
  )
  assert_contains(beans, "<bean id=\"io.demo.dao.ChannelSessionMapper\"")
}

///|
/// 家族 3 · xmeta：静态 xmeta 生成 shape 契约（x:schema 头 + props 面
/// propId/displayName 计数 fail-closed + `_` delta 伴生文件落位）。
test "wi5-xmeta: static xmeta generation shape contract (main + delta companion)" {
  let target = @task.InMemoryOutputTarget::new()
  let root = "/gen/demo-meta"
  let meta = gen_file(
    target~,
    tpl_path="/nop/templates/meta/nop/demo/ChannelSession.xmeta.xgen",
    tpl=XMETA_TPL,
    target_path="/target/classes/_vfs/nop/demo/model/ChannelSession/ChannelSession.xmeta",
    scope=Map::from_array([("fields", vlist_of(fixture_props()))]),
    root~,
  )
  assert_contains(meta, "<meta x:schema=\"/nop/schema/xmeta.xdef\"")
  assert_eq(
    count_occurrences(meta, "<prop "),
    @contract.EXPECTED_ENTITY_FIELD_COUNT,
  )
  assert_contains(
    meta, "<prop name=\"channelType\" displayName=\"信道类型\" propId=\"2\"/>",
  )
  let delta = gen_file(
    target~,
    tpl_path="/nop/templates/meta/nop/demo/_ChannelSession.xmeta.xgen",
    tpl=XMETA_DELTA_TPL,
    target_path="/target/classes/_vfs/nop/demo/model/ChannelSession/_ChannelSession.xmeta",
    scope=Map::from_array([]),
    root~,
  )
  assert_contains(delta, "x:extends=\"ChannelSession.xmeta\"")
  assert_eq(report_written_len(target), 2)
}

///|
/// helper：累计写出文件数（多 family 共用内存目标时的落盘计数）。
fn report_written_len(target : @task.InMemoryOutputTarget) -> Int32 {
  target.log.length()
}

///|
/// 家族 4 · xbiz：`{appName}-service` xbiz 生成 shape 契约——wire 已交付
/// nop-biz-model 投影面（corpus 912 pin + parse + graphql_face 投影 +
/// inventory sha256 逐位守卫）。
test "wi5-xbiz: xbiz generation shape contract via delivered biz-model projection" {
  // inventory 钉定计数（↔ 已交付 biz-model 常量位）
  assert_eq(
    @biz.XBI_FAMILY_ITEM_COUNT,
    @contract.EXPECTED_XBIZ_FAMILY_ITEM_COUNT,
  )
  assert_eq(
    @biz.biz_corpus_items().length(),
    @contract.EXPECTED_XBIZ_FAMILY_ITEM_COUNT,
  )
  // 语料投影响量（fail-closed：任一不符即红）
  let mut checked = 0
  for item in @biz.biz_corpus_items() {
    if item.text.contains("<query name=") {
      // inventory sha256 守卫（嵌入文本 ↔ inventory 记录逐位合）
      assert_eq(@rpc.sha256_hex(item.text), item.sha256)
      let model = match @biz.parse_xbiz_model(item.text) {
        Ok(m) => m
        Err(_) => fail("corpus xbiz parse failed")
      }
      let face = model.graphql_face()
      assert_true(face.queries.length() >= 1)
      // 投影分类封闭：query/mutation/subscription/internal 全量对账 actions
      assert_eq(
        face.queries.length() +
        face.mutations.length() +
        face.subscriptions.length() +
        face.internal_registered,
        model.actions.length(),
      )
      checked = checked + 1
    }
  }
  assert_true(checked >= 1)
  // x:extends delta 头形在场位（`_` 伴生族 corpus 形）
  let mut extends_seen = 0
  for item in @biz.biz_corpus_items() {
    if has_delta_extends(item.text) {
      extends_seen = extends_seen + 1
    }
  }
  assert_true(extends_seen >= 1)
}

///|
/// helper：xbiz 文本 delta 头形探针位（`_` 伴生族 corpus 形对账承载）。
fn has_delta_extends(text : String) -> Bool {
  text.contains("x:extends=\"_")
}

///|
/// 家族 5 · API：api 接口 + message-bean + 伴生 xmeta shape 契约——wire 已交付
/// nop-rpc-model ApiModel faces（corpus 4 pin + operation 投影 + ApiSpiFace
/// 模板落位面）。
test "wi5-api: api interface + message-bean + companion-xmeta shape contract via rpc-model" {
  assert_eq(
    @rpc.API_FAMILY_ITEM_COUNT,
    @contract.EXPECTED_API_FAMILY_ITEM_COUNT,
  )
  let items = @rpc.api_corpus_items()
  assert_eq(items.length(), @contract.EXPECTED_API_FAMILY_ITEM_COUNT)
  // sha 守卫 + parse + operation 投影（rule 语料锚：executeRule mutation）
  for item in items {
    assert_eq(@rpc.sha256_hex(item.text), item.sha256)
    let model = match @rpc.parse_api_model(item.text) {
      Ok(m) => m
      Err(_) => fail("corpus api parse failed")
    }
    assert_eq(@rpc.validate_api_model(model), [])
    let faces = model.operation_faces()
    assert_true(faces.length() >= 1)
  }
  let rule = match @rpc.parse_api_model(items[0].text) {
    Ok(m) => m
    Err(_) => fail("parse failed")
  }
  let ops = rule.operation_faces()
  assert_eq(ops[0].method_name, "executeRule")
  assert_true(ops[0].mutation)
  // 模板落位 face：api 接口 / message bean / _gen 伴生 bean / xmeta 三路径形
  let attrs = match @rpc.api_root_attrs(items[0].text) {
    Ok(a) => a
    Err(_) => fail("root attrs failed")
  }
  let ext = match @rpc.extract_ext_attrs(attrs) {
    Ok(x) => x
    Err(_) => fail("ext attrs failed")
  }
  let pkg = match rule.api_package_name {
    Some(p) => p
    None => fail("apiPackageName missing")
  }
  let spi = @rpc.ApiSpiFace::of(ext, pkg)
  assert_true(
    spi.service_interface_path.contains("templates/api/nop-rule-api/"),
  )
  assert_true(spi.service_interface_path.contains(".java.xgen"))
  assert_true(spi.message_bean_path.contains("/beans/<MessageName>.java.xgen"))
  assert_true(
    spi.message_gen_bean_path.contains("/beans/_gen/_<MessageName>.java.xgen"),
  )
}

///|
/// 家族 6 · REST：crud-api `{Simple}Api.java` + Input/OutputBean shape 契约
/// （模板驱动产出；操作/bean 计数 fail-closed；上游保留层标记位镜像）。
test "wi5-rest: crud api + input/output bean shape contract" {
  let target = @task.InMemoryOutputTarget::new()
  let root = "/gen/demo-api"
  let ops = [
    [("ret", "ChannelSessionDto"), ("name", "getById"), ("req", "IdInput")],
    [
      ("ret", "List<ChannelSessionDto>"),
      ("name", "queryList"),
      ("req", "QueryInput"),
    ],
    [
      ("ret", "Page<ChannelSessionDto>"),
      ("name", "findPage"),
      ("req", "QueryInput"),
    ],
    [("ret", "IdOutput"), ("name", "save"), ("req", "ChannelSessionInput")],
    [("ret", "void"), ("name", "delete"), ("req", "IdInput")],
  ]
  let api = gen_file(
    target~,
    tpl_path="/nop/templates/crud-api/io/demo/api/crud/ChannelSessionApi.java.xgen",
    tpl=CRUD_API_TPL,
    target_path="/src/main/java/io/demo/api/crud/ChannelSessionApi.java",
    scope=Map::from_array([
      ("pkg", @value.VStr("io.demo.api")),
      ("simple", @value.VStr("ChannelSession")),
      ("ops", vlist_of(ops)),
    ]),
    root~,
  )
  assert_contains(api, "public interface ChannelSessionApi {")
  assert_eq(
    count_occurrences(api, "(@RequestBody "),
    @contract.EXPECTED_REST_OP_COUNT,
  )
  assert_contains(
    api, "Page<ChannelSessionDto> findPage(@RequestBody QueryInput req);",
  )
  let bean_fields = [
    [("name", "channelType"), ("type", "String")],
    [("name", "sessionId"), ("type", "String")],
    [("name", "version"), ("type", "Integer")],
  ]
  let input = gen_file(
    target~,
    tpl_path="/nop/templates/crud-api/io/demo/api/crud/ChannelSessionInput.java.xgen",
    tpl=CRUD_BEAN_TPL,
    target_path="/src/main/java/io/demo/api/crud/bean/ChannelSessionInput.java",
    scope=Map::from_array([
      ("pkg", @value.VStr("io.demo.api")),
      ("simple", @value.VStr("ChannelSession")),
      ("kind", @value.VStr("Input")),
      ("fields", vlist_of(bean_fields)),
    ]),
    root~,
  )
  let output = gen_file(
    target~,
    tpl_path="/nop/templates/crud-api/io/demo/api/crud/ChannelSessionOutput.java.xgen",
    tpl=CRUD_BEAN_TPL,
    target_path="/src/main/java/io/demo/api/crud/bean/ChannelSessionOutput.java",
    scope=Map::from_array([
      ("pkg", @value.VStr("io.demo.api")),
      ("simple", @value.VStr("ChannelSession")),
      ("kind", @value.VStr("Output")),
      ("fields", vlist_of(bean_fields)),
    ]),
    root~,
  )
  assert_contains(input, "public class ChannelSessionInput {")
  assert_contains(output, "public class ChannelSessionOutput {")
  assert_eq(target.log.length(), 3)
  // 上游保留层标记镜像位（rpc-model FORCE_OVERRIDE_MARKER 同值位）
  assert_eq(
    @rpc.FORCE_OVERRIDE_MARKER,
    @contract.EXPECTED_FORCE_OVERRIDE_MARKER,
  )
}

///|
/// 家族 7 · DDL：dialect create-sql shape 契约——wire 已交付 nop-orm-model
/// DDL faces（封闭方言词表 21 + 双方言 CREATE TABLE 形 + 列/约束计数）。
test "wi5-ddl: dialect create-sql shape contract via orm-model ddl faces" {
  let names = @ddl.ddl_dialect_names()
  assert_eq(names.length(), @contract.EXPECTED_DDL_DIALECT_COUNT)
  let mut has_mysql = false
  let mut has_pg = false
  for n in names {
    if n == "mysql" {
      has_mysql = true
    }
    if n == "postgresql" {
      has_pg = true
    }
  }
  assert_true(has_mysql)
  assert_true(has_pg)
  // fixture（镜像 corpus 实体列形：主键 + 变长列 + 精度列）
  let model = @mdl.OrmModel::new()
  let user = @mdl.OrmEntityModel::new("ChannelSession", "ai_channel_session")
  let id = @mdl.OrmColumnModel::new("id", "VARCHAR")
  id.primary = true
  id.mandatory = true
  id.precision = Some(32)
  let name_col = @mdl.OrmColumnModel::new("channel_type", "VARCHAR")
  name_col.precision = Some(50)
  let amount = @mdl.OrmColumnModel::new("amount", "DECIMAL")
  amount.precision = Some(12)
  amount.scale = Some(2)
  user.add_column(id)
  user.add_column(name_col)
  user.add_column(amount)
  model.add_entity(user)
  // mysql 形：反引号 quote + CREATE TABLE
  let mysql = @ddl.create_tables_dialect(model, @ddl.ddl_dialect("mysql"))
  assert_eq(mysql.length(), 1)
  assert_contains(mysql[0], "CREATE TABLE `ai_channel_session` (")
  assert_contains(mysql[0], "`id` VARCHAR(32) NOT NULL")
  assert_contains(mysql[0], "PRIMARY KEY (`id`)")
  // postgresql 形：双引号 quote（同一投影 → 方言形变化）
  let pg = @ddl.create_tables_dialect(model, @ddl.ddl_dialect("postgresql"))
  assert_eq(pg.length(), 1)
  assert_contains(pg[0], "CREATE TABLE \"ai_channel_session\" (")
  assert_false(pg[0].contains("`"))
}

///|
/// 家族 8 · GraphQL：投影级契约 face——schema 无静态模板（上游由
/// nop-graphql-core 运行时从 xmeta/xbiz 构建，Adjudication ②），本向量钉定
/// 投影派生形：xbiz action → Query/Mutation/内部注册分类 + 实体字段 →
/// schema 字段名/类型映射（String/Int/Boolean/Float）。
test "wi8-graphql: projection-level schema shape contract (runtime-built declaration face)" {
  // xbiz 投影 → 操作名分类 face（运行时 schema 声明形的派生源）
  let xbiz = "<biz x:schema=\"/nop/schema/biz/xbiz.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:bo=\"bo\">\n" +
    "    <actions>\n" +
    "        <query name=\"findSession\">\n" +
    "            <arg name=\"id\" mandatory=\"true\" type=\"String\"/>\n" +
    "            <return type=\"ChannelSessionDto\"/>\n" +
    "        </query>\n" +
    "        <mutation name=\"changeState\" bo:triggerStateChange=\"true\"/>\n" +
    "        <action name=\"doInternal\"/>\n" +
    "    </actions>\n" +
    "</biz>"
  let face = match @biz.parse_xbiz_model(xbiz) {
    Ok(m) => m.graphql_face()
    Err(_) => fail("fixture xbiz parse failed")
  }
  assert_eq(face.queries.length(), 1)
  assert_eq(face.queries[0].name, "findSession")
  assert_eq(face.mutations.length(), 1)
  assert_eq(face.mutations[0].name, "changeState")
  assert_eq(face.internal_registered, @contract.EXPECTED_GRAPHQL_INTERNAL_COUNT)
  // 实体投影 → schema 字段名/类型映射面（gen 投影类型 → GraphQL 标量形）
  let e = @gen.build_entity(model_xml=ENT_XML)
  assert_eq(e.fields.length(), @contract.EXPECTED_GRAPHQL_FIELD_COUNT)
  let mut gql_fields = 0
  for f in e.fields {
    let gql_type = match f.typ {
      "String" => "String"
      "Int" => "Int"
      "Bool" => "Boolean"
      "Double" => "Float"
      other => fail("unmapped graphql scalar: " + other)
    }
    assert_true(
      gql_type == "String" ||
      gql_type == "Int" ||
      gql_type == "Boolean" ||
      gql_type == "Float",
    )
    gql_fields = gql_fields + 1
  }
  assert_eq(gql_fields, @contract.EXPECTED_GRAPHQL_FIELD_COUNT)
  // 操作计数对账：action 分类封闭（query+mutation+subscription+internal = 3）
  assert_eq(
    face.queries.length() +
    face.mutations.length() +
    face.subscriptions.length() +
    face.internal_registered,
    3,
  )
}

///|
/// 家族计数守卫：inventory 钉定常量族 fail-closed（家族总数 8 + pin commit
/// 40 字符形 + 各家族计数非零封闭）。
test "wi5-guard: family inventory pin constants fail-closed" {
  assert_eq(@contract.EXPECTED_CONTRACT_FAMILY_COUNT, 8)
  assert_eq(@contract.INVENTORY_PIN_COMMIT.length(), 40)
  assert_eq(@contract.EXPECTED_INVENTORY_ITEM_COUNT, 11008)
  assert_eq(@contract.EXPECTED_ASSET_JAVA_ITEM_COUNT, 394)
  assert_true(@contract.EXPECTED_ORM_FAMILY_ITEM_COUNT > 0)
  assert_true(@contract.EXPECTED_XMETA_FAMILY_ITEM_COUNT > 0)
  assert_true(@contract.EXPECTED_XBIZ_FAMILY_ITEM_COUNT > 0)
  assert_true(@contract.EXPECTED_API_FAMILY_ITEM_COUNT > 0)
  assert_true(@contract.EXPECTED_DDL_DIALECT_COUNT > 0)
}

///|
/// 篡改探针：digest 守卫活性——fixture 钉定 digest 不符即红 + 未知模板
/// fail-closed（GTemplateMissing）+ 非法路径拒绝（GBadPath）。
test "wi5-tamper: digest guard liveness + fail-closed generation guards" {
  // ① fixture 钉定 digest：原形合、篡改形即红（守卫在活）
  assert_eq(@rpc.sha256_hex(ENT_XML), @contract.EXPECTED_ENTITY_FIXTURE_DIGEST)
  let tampered = ENT_XML.replace_all(
    old="name=\"ChannelSession\"",
    new="name=\"ChannelSessionX\"",
  )
  assert_false(
    @rpc.sha256_hex(tampered) == @contract.EXPECTED_ENTITY_FIXTURE_DIGEST,
  )
  assert_true(tampered != ENT_XML)
  // ② 模板缺失 → GTemplateMissing（fail-closed 不静默降级）
  let target = @task.InMemoryOutputTarget::new()
  let loader = @task.MapTemplateLoader::new(templates=Map::from_array([]))
  let entry = @task.GenEntry::{
    template_path: "/nop/templates/orm-entity/_gen/_Missing.java.xgen",
    target_path: "_Missing.java",
    scope: Map::from_array([]),
  }
  let caught = try {
    let _ = @task.generate(
      @task.GenTask::new(target_root_path="/gen/out"),
      target,
      loader,
      @render.MinimalRenderer::new(),
      entries=[entry],
    )
    false
  } catch {
    @task.CodeGenError::GTemplateMissing(_) => true
    _ => false
  } noraise {
    _ => false
  }
  assert_true(caught)
  // ③ 越级路径拒绝 → GBadPath
  let path_caught = try {
    let _ = @task.resolve_target_path(root="/gen/out", path="../escape.java")
    false
  } catch {
    @task.CodeGenError::GBadPath(_) => true
    _ => false
  } noraise {
    _ => false
  }
  assert_true(path_caught)
}
