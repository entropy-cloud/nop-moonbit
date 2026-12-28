/// rag.mbt：RAG 数据模型 struct 面（裁决 2）。
///
/// 上游锚：nop-ai-rag/src/main/java/io/nop/ai/core/api/vectorstore/
/// {IVectorStore,VectorQueryBean,VectorStoreOptions,VectorStoreResult}.java；
/// classifier 面 ITextClassifier/ClassificationResult/ScoredLabel/EmbeddingExampleConfig。
/// 向量后端 PgVector = 宿主；InMemory = 测试替身（本包最小实现承载 trait 活性）。

///|
/// 余弦相似度（RelevanceScore/CosineSimilarity 投影）：维度不等或零向量 → None
/// （上游 NaN 语义的类型化投影——不可比显式化，不静默给 0）。
pub fn cosine_similarity(a : Array[Double], b : Array[Double]) -> Double? {
  if a.length() != b.length() {
    return None
  }
  let mut dot = 0.0
  let mut norm_a = 0.0
  let mut norm_b = 0.0
  for i in 0..<a.length() {
    dot = dot + a[i] * b[i]
    norm_a = norm_a + a[i] * a[i]
    norm_b = norm_b + b[i] * b[i]
  }
  if norm_a == 0.0 || norm_b == 0.0 {
    return None
  }
  Some(dot / (norm_a.sqrt() * norm_b.sqrt()))
}

///|
/// 向量库选项（VectorStoreOptions 字段投影：collection/index/partition/tenant；
/// embeddingOptions = 宿主面）。
#derive(Eq, Debug)
pub(all) struct VectorStoreOptions {
  collection_name : String
  index_name : String?
  partition_names : Array[String]
  tenant_id : String?
}

///|
/// 向量查询（VectorQueryBean 字段投影；condition TreeBean / outputFields = 查询树面
/// 降级声明）。max_results 默认 10（DEFAULT_MAX_RESULTS 实态）。
pub const DEFAULT_MAX_RESULTS = 10

///|
#derive(Eq, Debug)
pub(all) struct VectorQueryBean {
  text : String?
  query_vector : Array[Double]
  max_results : Int32
  min_score : Double?
  with_vector : Bool
}

///|
pub fn VectorQueryBean::default(
  query_vector : Array[Double],
) -> VectorQueryBean {
  {
    text: None,
    query_vector,
    max_results: DEFAULT_MAX_RESULTS,
    min_score: None,
    with_vector: true,
  }
}

///|
/// 检索结果（VectorStoreResult 投影：ids List<Object> → Array[String] 有序投影）。
#derive(Eq, Debug)
pub(all) struct VectorStoreResult {
  ids : Array[String]
  content : String?
  score : Double
}

///|
/// 向量库端口（IVectorStore 投影；后端 InMemory/PgVector = 注入实现）。
pub(open) trait IVectorStore {
  /// 添加文档（id 必须唯一；空 id 或向量维度 0 → EBadConfig 由 add_checked 承载）。
  fn add(
    self : Self,
    id : String,
    content : String,
    vector : Array[Double],
    options~ : VectorStoreOptions,
  ) -> Unit
  /// 查询：按余弦相似度降序；min_score 过滤；max_results 截断；
  /// 不可比（维度不等/零向量）文档跳过。
  fn query(self : Self, query : VectorQueryBean, options~ : VectorStoreOptions) -> Array[
    VectorStoreResult,
  ]
}

///|
/// 校验式添加门面：空 id / 空向量 fail-loud（EBadConfig），通过后委托 trait add。
pub fn store_add_checked(
  store : &IVectorStore,
  id : String,
  content : String,
  vector : Array[Double],
  options~ : VectorStoreOptions,
) -> Unit raise @gateway.AiError {
  if id == "" {
    raise @gateway.EBadConfig("vector doc id is required")
  }
  if vector.is_empty() {
    raise @gateway.EBadConfig("vector must not be empty")
  }
  IVectorStore::add(store, id, content, vector, options~)
}

///|
/// InMemory 向量存储（测试替身；追加序存储，无持久化 = 宿主面）。
pub(all) struct InMemoryVectorStore {
  docs : Array[StoredDoc]
}

///|
#derive(Eq, Debug)
pub(all) struct StoredDoc {
  id : String
  content : String
  vector : Array[Double]
}

///|
pub fn InMemoryVectorStore::new() -> InMemoryVectorStore {
  { docs: [], }
}

///|
/// 已存文档数。
pub fn InMemoryVectorStore::size(self : InMemoryVectorStore) -> Int32 {
  self.docs.length()
}

///|
pub impl IVectorStore for InMemoryVectorStore with fn add(
  self,
  id : String,
  content : String,
  vector : Array[Double],
  options~ : VectorStoreOptions,
) -> Unit {
  ignore(options)
  // 同 id 覆盖（Upsert 语义；上游向量库惯例投影）
  let mut replaced = false
  let kept : Array[StoredDoc] = []
  for doc in self.docs {
    if doc.id == id {
      kept.push({ id, content, vector, })
      replaced = true
    } else {
      kept.push(doc)
    }
  }
  if !replaced {
    kept.push({ id, content, vector, })
  }
  self.docs.clear()
  for doc in kept {
    self.docs.push(doc)
  }
}

///|
pub impl IVectorStore for InMemoryVectorStore with fn query(
  self,
  query : VectorQueryBean,
  options~ : VectorStoreOptions,
) -> Array[VectorStoreResult] {
  ignore(options)
  // 线性扫描打分 → 降序选择排序（小 n；不引入排序库依赖）
  let scored : Array[(Double, Int32)] = []
  for i in 0..<self.docs.length() {
    match cosine_similarity(query.query_vector, self.docs[i].vector) {
      Some(score) => {
        let pass_min = match query.min_score {
          Some(min_score) => score >= min_score
          None => true
        }
        if pass_min {
          scored.push((score, i))
        }
      }
      None => ()
    }
  }
  let remaining = scored
  let results : Array[VectorStoreResult] = []
  let limit = if query.max_results < remaining.length() {
    query.max_results
  } else {
    remaining.length()
  }
  for _ in 0..<limit {
    // 取当前最大
    let mut best = 0
    for j in 1..<remaining.length() {
      if remaining[j].0 > remaining[best].0 {
        best = j
      }
    }
    let doc = self.docs[remaining[best].1]
    results.push({
      ids: [doc.id],
      content: Some(doc.content),
      score: remaining[best].0,
    })
    remaining.swap(best, remaining.length() - 1)
    let _ = remaining.pop()
  }
  results
}

///|
/// 分类标签打分（ScoredLabel 投影）。
#derive(Eq, Debug)
pub(all) struct ScoredLabel {
  label : String
  score : Double
}

///|
/// 分类结果（ClassificationResult 投影；labels 打分降序声明词汇）。
#derive(Eq, Debug)
pub(all) struct ClassificationResult {
  labels : Array[ScoredLabel]
}

///|
/// 嵌入示例配置（EmbeddingExampleConfig struct 契约：text/label 对）。
#derive(Eq, Debug)
pub(all) struct EmbeddingExampleConfig {
  text : String
  label : String
}

///|
/// 文本分类器端口（ITextClassifier 投影；实现 = 宿主或注入）。
pub(open) trait ITextClassifier {
  fn classify(self : Self, text : String) -> ClassificationResult
}
