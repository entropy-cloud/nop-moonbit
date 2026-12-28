/// x:schema 元模型解析（上游 AbstractDslParser.java:274-295
/// ResourceComponentManager 加载链 + collectDepends 面投影——探针 HEAD
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master
/// @5b0e96ca2489a6df411fd9bd87d782e1d67149e2，ISS-0045 钉）。
/// MoonBit 形 = nop-vfs LayeredVfs 两层挂载（dsl WI2 VFS 契约 + xdef.md §b
/// 「case 输入不遮蔽内置 VFS」口径）：base 层挂内置元模型声明面（构造期注入
/// 闭包，装载后只读）；case 层独立挂载（InMemoryResourceStore）；解析
/// x:extends/x:schema base 时仅查 base 层（case 资源永不进入 base VFS，结构上
/// 不可遮蔽 base）。经本包既有 RefSchemaRegistry load_schema 槽位（check.mbt
/// 注入契约）接入 compile/validate 链。

///|
/// base 层读操作使用的固定租户段（LayeredVfs 显式租户组合门面要求非空 id；
/// 本包无租户面，固定哨兵值仅承载门面形参）。
const BASE_TENANT : String = "base"

///|
/// base 层只读元模型注册表（上游 ResourceComponentManager 模型装载链的声明面
/// 投影）：构造期把内置元模型闭包（(path, content) 对数组）经 mount_base 注入
/// LayeredVfs base 层；此后无写入口（INV：base 装载后只读）。load_schema 仅经
/// base 层解析——case 层即使挂载同名资源也不参与。
pub struct VfsSchemaRegistry {
  base_vfs : @vfs.LayeredVfs
  cache : Map[String, @model.XDefinition]
}

///|
/// 构造：注入 base 层闭包（上游 jar 内置 classpath VFS `/nop/schema/*.xdef` 的
/// MoonBit 声明面）。
pub fn VfsSchemaRegistry::new(
  base~ : Array[(String, String)],
) -> VfsSchemaRegistry raise @path.VfsError {
  let vfs = @vfs.LayeredVfs::new()
  // base 条目按固定租户段挂载（LayeredVfs 读取面 = 显式租户组合门面；
  // mount_base 写共享空间、mount_raw 写任意路径形——固定租户段保证
  // get_raw_resource 组合可达，且该段仅本注册表持有）
  for entry in base {
    vfs.mount_base("/tenant:" + BASE_TENANT + entry.0, entry.1)
  }
  { base_vfs: vfs, cache: Map([]), }
}

///|
/// RefSchemaRegistry load_schema 槽位实现（check.mbt INV-X6 注入契约的
/// VFS 形落地）：仅查 base 层；未命中 → PRef（上游
/// ERR_XDEF_UNKNOWN_DEFINITION_REF 显式拒绝面——XDefRefResolver.java:99）；
/// 装载结果缓存（同路径二次解析不重读 base 层）。
pub impl RefSchemaRegistry for VfsSchemaRegistry with fn load_schema(
  self,
  path~ : String,
) -> @model.XDefinition raise @parse.XDefError {
  match self.cache.get(path) {
    Some(def) => return def
    None => ()
  }
  let text = self.base_vfs.get_raw_resource(BASE_TENANT, path) catch {
    _ => raise @parse.XDefError::PRef("unknown schema <" + path + ">")
  }
  let node = @xml.xnode_from_text(text~) catch {
    _ =>
      raise @parse.XDefError::PSyntax(
        "base schema <" + path + "> not valid XML",
      )
  }
  let def = @parse.parse_definition(node, schema_url=path)
  self.cache.set(path, def)
  def
}

///|
/// case 层工作区（独立挂载面——上游 case 输入逐字节复制进 gitignored 工作区
/// 的 MoonBit 声明面，xdef.md §b）：与 base VFS 完全分离，load_case 永不回落
/// base 层、base 解析永不读 case 层（双层互不可见 = BASE-NOT-SHADOWED 结构
/// 保证）。
pub struct CaseWorkspace {
  files : @store.InMemoryResourceStore
}

///|
pub fn CaseWorkspace::new() -> CaseWorkspace {
  { files: @store.InMemoryResourceStore::new(), }
}

///|
/// case 输入挂载（逐字节文本面）。
pub fn CaseWorkspace::mount(
  self : CaseWorkspace,
  path : String,
  content : String,
) -> Unit raise @path.VfsError {
  self.files.mount(path, content)
}

///|
/// case 输入读取：仅查 case 层；未命中 → None（上游
/// ERR_COMPONENT_PARSE_MISSING_RESOURCE 显式拒绝面的 Option 形）。
pub fn CaseWorkspace::read(
  self : CaseWorkspace,
  path : String,
) -> String? raise @path.VfsError {
  if self.files.is_mounted(path) {
    Some(@store.ResourceStore::read(self.files, path))
  } else {
    None
  }
}

///|
/// 实例文档 x:schema 属性判别（上游 XDslKeys.SCHEMA 面投影——命名空间无关，
/// 本地名 "schema"、非 xmlns；与 parse 包 root_attr_schema 同形语义，本包侧
/// 独立实现以保持 parse 包面不变）。
fn instance_schema_attr(elem : @xml.XElem) -> String? {
  for name, value in elem.attrs {
    if name != "xmlns" && !name.has_prefix("xmlns:") {
      let idx = find_char(name, ':')
      let local_name = if idx >= 0 {
        substring_from(name, idx + 1)
      } else {
        name
      }
      if local_name == "schema" {
        return Some(value)
      }
    }
  }
  None
}

///|
/// x:schema 元模型解析链（上游 AbstractDslParser.java:274-295 投影）：case
/// 层读主输入 → 解析 XNode → 取 x:schema 属性 → 仅经 base 层注册表装载元模型。
/// 各缺失环节显式 PRef（missing case 文件 / 无 x:schema 声明 / base 未命中）。
pub fn resolve_instance_schema(
  workspace : CaseWorkspace,
  registry : &RefSchemaRegistry,
  entry_path~ : String,
) -> @model.XDefinition raise @parse.XDefError {
  let text = CaseWorkspace::read(workspace, entry_path) catch {
    _ =>
      raise @parse.XDefError::PRef("case file read fail <" + entry_path + ">")
  }
  let text = match text {
    Some(t) => t
    None =>
      raise @parse.XDefError::PRef("case file missing <" + entry_path + ">")
  }
  let node = @xml.xnode_from_text(text~) catch {
    _ =>
      raise @parse.XDefError::PSyntax(
        "case file <" + entry_path + "> not valid XML",
      )
  }
  let elem = match node {
    @xml.Elem(e) => e
    @xml.Text(_) =>
      raise @parse.XDefError::PSyntax("case file root must be element")
  }
  match instance_schema_attr(elem) {
    Some(schema_path) =>
      RefSchemaRegistry::load_schema(registry, path=schema_path)
    None =>
      raise @parse.XDefError::PRef("no x:schema attr on <" + entry_path + ">")
  }
}
