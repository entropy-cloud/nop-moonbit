/// nop-dbtool/migration：migration.xml 模型 + serializer——上游探针钉同包头注：
/// `model/DbMigrationModel.java`（version/author/description/changeset 载体 +
/// legacyWarnings 面）+ `gen/MigrationChangeGenerator.toMigrationXml`
/// （x:schema="/nop/schema/db-migration/migration.xdef"，author="gen-migration"，
/// description 固定句）+ change 族 `model/*Change.java`（本投影封闭八类）。
///
/// INV-MM1（封闭 change 集）：createTable/dropTable/renameColumn/addColumn/
/// dropColumn/alterColumn 六族——MigrationChangeGenerator 投影面；其余上游 change
/// 类型（index/view/sql/data/custom/…）不在本计划投影范围（Closed Adjudication
/// 排除族 + gen 面裁决），按上游「index/unique-key/foreign-key and data entries
/// are out of scope and must be authored manually」登记。
/// INV-MM2（id 确定性）：change id 前缀逐字 `gen-create-table-`/`gen-drop-table-`/
/// `gen-rename-column-<table>-<old>-to-<new>`/`gen-add-column-`/`gen-drop-column-`/
/// `gen-alter-column-`（MigrationChangeGenerator 逐字）。
/// INV-MM3（serializer 确定性）：固定属性序 + 固定缩进；待人工 review 面 =
/// description 逐字 "generated from ORM model diff; human review required"。

///|
/// 列定义（model/ColumnDefinition.java 投影：name/type/size/decimalDigits/
/// nullable/primaryKey/defaultValue）。
#derive(Eq, @debug.Debug)
pub(all) struct MigrationColumnDef {
  name : String
  col_type : String
  size : Int32?
  decimal_digits : Int32?
  nullable : Bool
  primary_key : Bool
  default_value : @vae.Value?
}

///|
/// 封闭 change 族（INV-MM1）。
#derive(Eq, @debug.Debug)
pub(all) enum DbChange {
  CreateTable(String, Array[MigrationColumnDef])
  DropTable(String)
  RenameColumn(String, String, String)
  AddColumn(String, Array[MigrationColumnDef])
  DropColumn(String, String)
  AlterColumn(String, String, String, Int32?, Int32?, Bool?, @vae.Value?)
}

///|
/// change 类型词（executor CHANGE_TYPE 常量族投影：createTable/dropTable/
/// renameColumn/addColumn/dropColumn/alterColumn）。
pub fn DbChange::change_type(self : DbChange) -> String {
  match self {
    CreateTable(_, _) => "createTable"
    DropTable(_) => "dropTable"
    RenameColumn(_, _, _) => "renameColumn"
    AddColumn(_, _) => "addColumn"
    DropColumn(_, _) => "dropColumn"
    AlterColumn(_, _, _, _, _, _, _) => "alterColumn"
  }
}

///|
/// 确定性 change id（INV-MM2）。
pub fn DbChange::change_id(self : DbChange) -> String {
  match self {
    CreateTable(table, _) => "gen-create-table-\{table}"
    DropTable(table) => "gen-drop-table-\{table}"
    RenameColumn(table, old_col, new_col) =>
      "gen-rename-column-\{table}-\{old_col}-to-\{new_col}"
    AddColumn(table, cols) => {
      let first = match cols.get(0) {
        Some(c) => c.name
        None => ""
      }
      "gen-add-column-\{table}-\{first}"
    }
    DropColumn(table, col) => "gen-drop-column-\{table}-\{col}"
    AlterColumn(table, col, _, _, _, _, _) => "gen-alter-column-\{table}-\{col}"
  }
}

///|
/// 迁移模型（DbMigrationModel.java 投影）。
#derive(Eq, @debug.Debug)
pub(all) struct DbMigrationModel {
  version : String
  author : String
  description : String
  changeset : Array[DbChange]
}

///|
pub fn DbMigrationModel::new(version : String) -> DbMigrationModel {
  {
    version,
    author: "gen-migration",
    description: "generated from ORM model diff; human review required",
    changeset: [],
  }
}

///|
/// escape XML 属性/文本的最小实体面（& < > "）。
fn xml_escape(s : String) -> String {
  let buf = StringBuilder()
  for ch in s {
    match ch {
      '&' => buf.write_string("&amp;")
      '<' => buf.write_string("&lt;")
      '>' => buf.write_string("&gt;")
      '"' => buf.write_string("&quot;")
      _ => buf.write_char(ch)
    }
  }
  buf.to_string()
}

///|
/// Value → 默认值文本投影（字符串字面量带引号、数值/布尔裸字面、函数名裸字——
/// 与 WI2 sync 默认值字面量口径一致；VNull/未登记结构化形态不在投影面）。
fn default_value_text(v : @vae.Value?) -> String {
  match v {
    None => ""
    Some(@vae.VStr(s)) => "'\{xml_escape(s)}'"
    Some(@vae.VBool(b)) => b.to_string()
    Some(@vae.VInt(i)) => i.to_string()
    Some(@vae.VDec(d)) => @vae.dec_to_string(d)
    Some(_) => ""
  }
}

///|
/// migration.xml serializer（INV-MM3；toMigrationXml 投影）。
pub fn to_migration_xml(model : DbMigrationModel) -> String {
  let buf = StringBuilder()
  buf.write_string(
    "<migration x:schema=\"/nop/schema/db-migration/migration.xdef\" version=\"",
  )
  buf.write_string(xml_escape(model.version))
  buf.write_string("\" author=\"")
  buf.write_string(xml_escape(model.author))
  buf.write_string("\" description=\"")
  buf.write_string(xml_escape(model.description))
  buf.write_string("\">\n")
  for change in model.changeset {
    append_change_xml(change, buf)
  }
  buf.write_string("</migration>\n")
  buf.to_string()
}

///|
fn append_col_def_xml(col : MigrationColumnDef, buf : StringBuilder) -> Unit {
  buf.write_string("    <column name=\"")
  buf.write_string(xml_escape(col.name))
  buf.write_string("\" type=\"")
  buf.write_string(xml_escape(col.col_type))
  match col.size {
    Some(size) => buf.write_string("\" size=\"\{size}")
    None => ()
  }
  match col.decimal_digits {
    Some(d) => buf.write_string("\" decimalDigits=\"\{d}")
    None => ()
  }
  buf.write_string("\" nullable=\"\{col.nullable}\"")
  if col.primary_key {
    buf.write_string(" primaryKey=\"true\"")
  }
  if !(default_value_text(col.default_value) == "") {
    buf.write_string(" defaultValue=\"")
    buf.write_string(xml_escape(default_value_text(col.default_value)))
    buf.write_string("\"")
  }
  buf.write_string("/>\n")
}

///|
fn append_change_xml(change : DbChange, buf : StringBuilder) -> Unit {
  let id = xml_escape(change.change_id())
  match change {
    CreateTable(table, cols) => {
      buf.write_string(
        "  <createTable id=\"\{id}\" name=\"\{xml_escape(table)}\">\n",
      )
      for col in cols {
        append_col_def_xml(col, buf)
      }
      buf.write_string("  </createTable>\n")
    }
    DropTable(table) =>
      buf.write_string(
        "  <dropTable id=\"\{id}\" name=\"\{xml_escape(table)}\"/>\n",
      )
    RenameColumn(table, old_col, new_col) =>
      buf.write_string(
        "  <renameColumn id=\"\{id}\" tableName=\"\{xml_escape(table)}\" columnName=\"\{xml_escape(old_col)}\" newColumnName=\"\{xml_escape(new_col)}\"/>\n",
      )
    AddColumn(table, cols) => {
      buf.write_string(
        "  <addColumn id=\"\{id}\" tableName=\"\{xml_escape(table)}\">\n",
      )
      for col in cols {
        append_col_def_xml(col, buf)
      }
      buf.write_string("  </addColumn>\n")
    }
    DropColumn(table, col) =>
      buf.write_string(
        "  <dropColumn id=\"\{id}\" tableName=\"\{xml_escape(table)}\" columnName=\"\{xml_escape(col)}\"/>\n",
      )
    AlterColumn(
      table,
      col,
      new_type,
      new_size,
      new_decimal_digits,
      new_nullable,
      new_default_value,
    ) => {
      buf.write_string(
        "  <alterColumn id=\"\{id}\" tableName=\"\{xml_escape(table)}\" columnName=\"\{xml_escape(col)}\"",
      )
      if new_type != "" {
        buf.write_string(" newType=\"\{xml_escape(new_type)}\"")
      }
      match new_size {
        Some(s) => buf.write_string(" newSize=\"\{s}\"")
        None => ()
      }
      match new_decimal_digits {
        Some(d) => buf.write_string(" newDecimalDigits=\"\{d}\"")
        None => ()
      }
      match new_nullable {
        Some(n) => buf.write_string(" newNullable=\"\{n}\"")
        None => ()
      }
      if !(default_value_text(new_default_value) == "") {
        buf.write_string(
          " newDefaultValue=\"\{xml_escape(default_value_text(new_default_value))}\"",
        )
      }
      buf.write_string("/>\n")
    }
  }
}
