/// xmeta validate 通道（WI5 增量①②——上游实名锚：xmeta 经通用 xdsl-loader
/// 注册装载（RegisterModelDiscovery.java:166 / XLangCoreInitializer.java:76 /
/// app.registry.xml:225 `<xdsl-loader fileType="xmeta" schemaPath=
/// "/nop/schema/xmeta.xdef"/>`）；继承/Delta 面 = WI4 ✓ `src/delta/`
/// wire-only 复用（`resolve_extends` 同目录 `_` 前缀相对 base + loud
/// ERR_XDSL_NOT_FIND_SUPER_NODE + gen/post-extends 相位），挂载于 WI3
/// LayeredVfs 形（DeltaVfsLoader 门面）；信封 = WI3 validate 通道契约
/// `{exitCode, files:[{file,status}...], summary}`（KernelCliValidateCommand
/// .java:42/45/58/61 面）——探针 HEAD
/// /Volumes/data2/app/nop-entropy-wt/nop-entropy-master
/// @5b0e96ca2489a6df411fd9bd87d782e1d67149e2，ISS-0045 钉。
/// 模型边界投影（README 降级表登记）：xdsl 框架命名空间属性（`x:*`/`xmlns*`）
/// 为 loader 级消费面，校验前剥离；`x:gen-extends`/`x:post-extends` 子元素与
/// `meta-gen:*` gen 相位载体元素（cp 求值 = 宿主排除，WI4 降级表行）在解析
/// 链后不入模型走查。

///|
/// 通道结果（信封 + 拒绝详情旁路面：信封逐文件仅 [OK]/[FAIL] 词形，上游
/// 错误详情走日志不入 expected——xdef.md §b 口径；本旁路供测试断言 loud
/// 错误码/消息面）。
pub(all) struct XMetaChannelResult {
  result : @check.ValidateResult
  rejections : Array[(String, String)]
}

///|
/// xmeta validate 通道投影（KernelCliValidateCommand.call :38-65 xmeta 面）：
/// 未注册文件类型先拒（复用 WI3 `validate_channel` 面，注册词 = `xmeta`）；
/// 逐文件：读 case 文件 → 解析 XNode → WI4 `resolve_extends_vfs` 继承链
/// （挂载于独立 LayeredVfs 的 case 语料，`_` 前缀同目录相对 base）→ 框架
/// 面剥离 → WI3 `validate_xmeta_document` 对挂载的 xmeta.xdef 契约走查 →
/// 信封收集。缺失文件/缺失 base = UnknownBase（含 loud
/// ERR_XDSL_NOT_FIND_SUPER_NODE 消息面）；非 XML/契约违规 = FormatError。
pub fn xmeta_validate_channel(
  files~ : Array[String],
  schema_base~ : Array[(String, String)],
  case_files~ : Array[(String, String)],
) -> XMetaChannelResult raise {
  let registry = @check.VfsSchemaRegistry::new(base=schema_base)
  let compiled = @check.xmeta_schema_compiled(registry~)
  let vfs = @vfs.LayeredVfs::new()
  let loader = @delta.DeltaVfsLoader::new(vfs, tenant="xmeta-case")
  for entry in case_files {
    @delta.DeltaVfsLoader::mount_base(loader, vpath(entry.0), entry.1)
  }
  let domains = @check.StdDomainRegistry::new(handlers=[
    @check.StringDomain::new(),
    @check.IntDomain::new(),
    @check.BoolDomain::new(),
  ])
  let refs : &@check.RefIndex = EmptyRefIndex::new()
  let rejections : Array[(String, String)] = []
  let load = fn(file : String) -> @check.ValidateOutcome {
    let text = match @delta.DeltaVfsLoader::read(loader, vpath(file)) {
      Some(t) => t
      None => {
        rejections.push((file, "case file missing <" + file + ">"))
        return @check.OutReject(@check.UnknownBase(file, file))
      }
    }
    let node = @xml.xnode_from_text(text~) catch { _ => @xml.Text("") }
    if node is @xml.Text(_) {
      rejections.push((file, "case file <" + file + "> not valid XML"))
      return @check.OutReject(@check.FormatError("not valid XML"))
    }
    let node = match node {
      @xml.Elem(elem) => @xml.Elem(detach_gen_carriers(elem))
      other => other
    }
    // 装载闭包同样预剥离 base 文档的 gen 相位载体（上游 base 经 xdsl 装载链
    // 求值消费 meta-gen；本包 cp 求值 = 宿主排除——WI4 resolve_extends 链
    // wire 复用，base 装载在通道闭包内归一）
    let chain_load : (String) -> @xml.XNode raise @parse.XDefError = fn(
      path,
    ) raise @parse.XDefError {
      let bn = @delta.DeltaVfsLoader::load_xnode(loader, path)
      match bn {
        @xml.Elem(be) => @xml.Elem(detach_gen_carriers(be))
        other => other
      }
    }
    let mut chain_fail = ""
    let resolved = @delta.resolve_extends(
      node,
      chain_load,
      current_path=vpath(dir_of(file)),
    ) catch {
      e => {
        chain_fail = error_message_of(e)
        @xml.Text("")
      }
    }
    if chain_fail != "" {
      rejections.push((file, chain_fail))
      if chain_fail.contains("ERR_XDSL_NOT_FIND_SUPER_NODE") {
        return @check.OutReject(@check.UnknownBase(file, chain_fail))
      }
      return @check.OutReject(@check.FormatError(chain_fail))
    }
    let clean = match resolved {
      @xml.Elem(elem) => @xml.Elem(strip_xdsl_face(elem))
      @xml.Text(_) => resolved
    }
    let collector = @validate.ValidationCollector::new()
    let mut raised = false
    @check.validate_xmeta_document(
      clean,
      compiled~,
      collector~,
      domains~,
      refs~,
      condition_eval=fn(_) { true },
    ) catch {
      _ => raised = true
    }
    let violations = collector.all_errors()
    if violations.length() > 0 {
      let first = violations[0]
      rejections.push(
        (file, first.code + ": " + first.message + " @" + first.path),
      )
      @check.OutReject(@check.FormatError(first.code))
    } else if raised {
      rejections.push((file, "validation raised"))
      @check.OutReject(@check.FormatError("validation raised"))
    } else {
      @check.OutOk
    }
  }
  let result = @check.validate_channel(
    files~,
    registered_types=[@check.XMETA_FILE_TYPE],
    load~,
  )
  { result, rejections, }
}

///|
/// check-ref 空索引 stub（xmeta 通道无 check-ref 目标索引——上游 check-ref
/// 注入面缺省形；lookup 恒 false = 无引用目标索引）。
priv struct EmptyRefIndex {}

///|
fn EmptyRefIndex::new() -> EmptyRefIndex {
  EmptyRefIndex::{ }
}

///|
/// 空索引 trait 对象构造门面（测试/通道消费位——私有 stub 不出包面）。
pub fn empty_ref_index() -> &@check.RefIndex {
  EmptyRefIndex::new()
}

///|
impl @check.RefIndex for EmptyRefIndex with fn lookup(
  _self,
  target_select~,
  target_prop~,
  key~,
) -> Bool {
  let _ = target_select
  let _ = target_prop
  let _ = key
  false
}

///|
fn error_message_of(e : @parse.XDefError) -> String {
  match e {
    @parse.PSyntax(msg) => msg
    @parse.PRef(msg) => msg
    @parse.PUnsupported(msg) => msg
  }
}

///|
/// 同目录目录前缀（WI4 absolute_path 的 base 供形：末 '/' 及其前缀；无
/// '/' → 空串 = 相对解析落空 → loud 缺 base 拒绝）。

///|
/// gen 相位载体预剥离（模型边界投影——上游 `x:gen-extends`/`x:post-extends`
/// 子元素在 parse 期经 meta-gen xlib cp 求值消费、从不以载体形存在于模型；
/// 本包 cp 求值 = 宿主排除（WI4 降级表行），通道在继承链解析前剥离入口文档
/// 根上的两个相位子元素，避免 inline 源承接以载体标签覆写模型根。WI4
/// resolve_extends 相位序契约本体由 delta 包测试钉定，零触碰）。
pub fn detach_gen_carriers(elem : @xml.XElem) -> @xml.XElem {
  let children : Array[@xml.XNode] = []
  for child in elem.children {
    match child {
      @xml.Elem(ce) => {
        if ce.tag == @delta.GEN_EXTENDS_TAG || ce.tag == @delta.POST_EXTENDS_TAG {
          continue
        }
        children.push(child)
      }
      @xml.Text(t) => children.push(@xml.Text(t))
    }
  }
  { tag: elem.tag, attrs: elem.attrs, children, }
}

///|
/// 装载路径归一（LayeredVfs 挂载/读取的 '/' 前缀形；case 相对路径
/// `_vfs/...` 归一为 `/_vfs/...`——信封 file 字段仍按 case 相对路径逐字保留）。
pub fn vpath(path : String) -> String {
  if path.has_prefix("/") {
    path
  } else {
    "/" + path
  }
}

///|
fn dir_of(path : String) -> String {
  let mut idx = -1
  for i in 0..<path.length() {
    if path.get_char(i) == Some('/') {
      idx = i
    }
  }
  if idx < 0 {
    ""
  } else {
    path[0:idx + 1].to_owned()
  }
}

///|
/// xdsl 框架面剥离（模型边界投影）：`xmlns*` 属性（XML 声明面非模型属性）
/// 与 `x:*` 属性（XDslKeys loader 级消费面）剥除；`x:gen-extends`/
/// `x:post-extends` 子元素与 `meta-gen:*` gen 相位载体元素递归剔除（cp 求值
/// = 宿主排除，WI4 降级表行——载体元素不入模型走查）。
pub fn strip_xdsl_face(elem : @xml.XElem) -> @xml.XElem {
  let attrs : Map[String, String] = Map([])
  for name, value in elem.attrs {
    if name == "xmlns" || name.has_prefix("xmlns:") {
      continue
    }
    if name.has_prefix("x:") {
      continue
    }
    attrs.set(name, value)
  }
  let children : Array[@xml.XNode] = []
  for child in elem.children {
    match child {
      @xml.Elem(ce) => {
        if ce.tag == @delta.GEN_EXTENDS_TAG || ce.tag == @delta.POST_EXTENDS_TAG {
          continue
        }
        if ce.tag.has_prefix("meta-gen:") {
          continue
        }
        children.push(@xml.Elem(strip_xdsl_face(ce)))
      }
      @xml.Text(t) => children.push(@xml.Text(t))
    }
  }
  { tag: elem.tag, attrs, children, }
}
