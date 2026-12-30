/// nop-compat runner — WI17 asset-* 十三族资源族加载面包装（plan
/// docs/plans/nop-model-compat/2026-12-31-13900-wi17-model-asset-families-batch-classification-full-load-plan.md）。
///
/// 外部可观察加载面包装（WI15 model_template_corpus.mbt 先例形）：底座复用
/// 不重写，零生产代码改动（additive wbtest 消费）。逐族加载口径（计划
/// Phase 1–3 Decision + OQ2/OQ4 执行期定案，见 model_asset_corpus_wbtest.mbt
/// 头注）：
/// - asset-graphql = 既有真实加载器 entropy-cloud/nop-graphql-schema parse
///   （ParseOutcome：errors 非空即无 AST，fail-closed 面）。
/// - asset-csv = 既有真实加载器 entropy-cloud/nop-duckdb/tabular parse_csv
///   （OQ2 复探钉定：tabular 面为 CSV 文本 → 结果集真实解析/表头/列一致性
///   面；nop-serialization/record 面为对象映射无 CSV 文本解析底座，弃）。
/// - asset-md = 既有 entropy-cloud/nop-markdown-ext/markdown 纯算法面
///   （INV-MD1–MD7 bounded subset：math-fence 谓词 + normalize + serialize
///   入口；执行期复探：端口内 commonmark 解析管线为 host 排除面——本族
///   「真实加载器」= 在树 markdown 面逐文件消费，非全量 commonmark 解析，
///   Decision 正文钉死）。
/// - css/html/java/js/ts/sql/txt/properties/other 文本项 = 外部可观察文本面
///   （verbatim 嵌入 + sha256 保真 + 良构形状锚；modules/ 全树复探无专用
///   加载器）。二进制/非无损 UTF-8 项（xlsx 全族 src、html 全族 src、other
///   族 ttf/png/docx 项）= 登记向量面 sha256 + byte_len + magic4（前 4 字节
///   hex 锚），字节保真由 sha256 向量 + check-model-hashes.mjs live-disk
///   守卫双闸承载（OQ4 裁定：xlsx 145 = 逐件全量向量，无抽样）。
///
/// OUT 边界（计划 Non-Goals 钉死）：css/js/ts/java 编译/执行语义、sql 执行
/// 语义、graphql 查询执行语义（exec 面归既有承载）、xlsx 写入/生成语义、
/// md 渲染管线 host 面——本面只承载良构解析/声明/登记向量，零求值运行时
/// 消费。
/// 构建副本（十三族 701 件）= registered carrier parity-wi4：只登记计数
/// （EXPECTED_*_BUILD_COUNT + 处置表行三方恒等），不做加载断言。
/// 放非测试文件以承载 moon.pkg 依赖（runner 测试铁律不变：测试本体零宿主
/// 读取，语料生成归 tools/gen-model-asset-corpus.mjs）。

///|
/// asset-graphql 族真实加载器入口包装（直通 ParseOutcome；errors 非空 =
/// 无 AST，fail-closed 面）。
pub fn graphql_corpus_outcome(text : String) -> @gql.ParseOutcome {
  @gql.parse(text)
}

///|
/// asset-csv 族真实加载器入口包装：CSV 文本 → 结果集（ParseError
/// fail-closed；默认配置 = 无表头假定，OQ2 钉定面）。
pub fn csv_corpus_parse(
  text : String,
) -> Result[@tabular.ResultSet, @tabular.ParseError] {
  @tabular.parse_csv(text, @tabular.CsvConfig::default())
}

///|
/// asset-md 族 markdown 面单文件探针结果（INV-MD1/MD2/MD4 可观察投影：
/// 反引号极值 / 数学围栏长度 / 归一化触发 / 段分布）。
#derive(Eq, Debug)
pub(all) struct MdCorpusFace {
  /// max_backtick_run_length（INV-MD2 前半）。
  backtick_run : Int32
  /// math_fence_length = max(3, run+1)（INV-MD2 后半）。
  fence_len : Int32
  /// should_normalize_math（INV-MD4 触发守卫）。
  normalize_math : Bool
  /// normalize_math_node 段分布：文本段数。
  text_segments : Int32
  /// normalize_math_node 段分布：数学段数。
  math_segments : Int32
}

///|
/// asset-md 族 markdown 面入口包装（全量函数，无失败通道；INV-MD7：非配对
/// `$` 保留不报错）。
pub fn md_corpus_face(text : String) -> MdCorpusFace {
  let segs = @md.normalize_math_node(text)
  let mut text_segs = 0
  let mut math_segs = 0
  for s in segs {
    match s {
      @md.Text(_) => text_segs = text_segs + 1
      @md.Math(_) => math_segs = math_segs + 1
    }
  }
  {
    backtick_run: @md.max_backtick_run_length(text),
    fence_len: @md.math_fence_length(text),
    normalize_math: @md.should_normalize_math(text),
    text_segments: text_segs,
    math_segments: math_segs,
  }
}
