///|
/// One graded relevance query in the reproducible Chinese technical docs benchmark.
#derive(Eq, Debug)
pub(all) struct BenchQuery {
  id : String
  query : String
  relevance : Map[String, Double]
}

///|
/// Return the deterministic 12-document Chinese/English technical documentation
/// corpus used by `benchmarks/`. Covers the retrieval stack described in README.
pub fn docs() -> Array[@inverted.Document] {
  [
    @inverted.Document::new(
      "msch-snapshot",
      "MSCH v3 增量 Delta 快照与 CRC32 校验",
      "MSCH v3 全量快照使用 LEB128 Varint 与 Delta 压缩倒排表，并支持增量 Delta 帧：只编码新增文档、软删 ID 集合与可选向量，base_checksum 绑定前序快照或帧，CRC32 防篡改校验，适合 IndexedDB 与 Edge KV 追加日志。",
      tags=["codec", "snapshot", "delta", "中文"],
    ),
    @inverted.Document::new(
      "wand-pruning",
      "Block-Max WAND 倒排索引 Top-K 剪枝",
      "Block-Max WAND 为 64 篇文档的倒排块维护局部最大 pseudo-TF 上界，结合 search_with_stats 剪枝统计与 search_exhaustive 穷举基线对拍，在保证 Top-K 完全一致的同时显著降低 BM25 查询延迟。",
      tags=["inverted", "wand", "bm25", "中文"],
    ),
    @inverted.Document::new(
      "ivf-pq8",
      "IVF-PQ8 残差乘积量化索引与 MIPQ 快照",
      "IvfPq8Index 先通过 IVF 粗排桶定位候选簇，再对相对质心的残差向量做 PQ8 乘积量化与 O(M) ADC 查表；MIPQ 快照保存粗质心、桶列表、码本与 m 字节残差码，实现零重训练恢复。",
      tags=["vector", "pq8", "ivf", "mipq", "中文"],
    ),
    @inverted.Document::new(
      "hnsw-healing",
      "HNSW-lite 图索引 tombstone healing 与 compact",
      "HNSW-lite 删除节点时执行同层邻接重连 tombstone healing，清理其他存活节点的陈旧邻接边并重选存活 entry point；compact 按确定性种子从存活节点重建索引，tombstone_count 可观测待压缩墓碑数量。",
      tags=["vector", "hnsw", "deletion", "中文"],
    ),
    @inverted.Document::new(
      "query-dsl",
      "Lucene 风格布尔与区间查询 DSL",
      "Query DSL 支持 AND、OR、NOT 优先级、字段限定、数值与 ISO 日期区间、短语 slop、通配符、Damerau-Levenshtein 模糊匹配与加权；strict_dsl 模式把 AST 过滤同时施加到词法与向量通道。",
      tags=["query", "dsl", "fuzzy", "中文"],
    ),
    @inverted.Document::new(
      "markdown-chunker",
      "Markdown 标题感知 RAG 分块与上下文预算",
      "Markdown 分块器维护多级标题面包屑，保护围栏代码块不被截断，按中英文句界滑动重叠切分，并按字符预算组装按父文档排序并带编号引用的 RAG 上下文。",
      tags=["chunker", "markdown", "rag", "中文"],
    ),
    @inverted.Document::new(
      "hybrid-rrf",
      "BM25F 与向量 RRF 混合检索及 MMR 多样性",
      "混合检索通过 Reciprocal Rank Fusion 融合 BM25F 词法排序与 HNSW 向量语义召回，支持中英同义词扩展、时效衰减与 MMR 多样性重排，减少 RAG 上下文中的近重复片段。",
      tags=["hybrid", "rrf", "mmr", "中文"],
    ),
    @inverted.Document::new(
      "transformers-js",
      "Transformers.js 浏览器端真实语义向量",
      "Transformers.js 在浏览器中加载 all-MiniLM-L6-v2 的 384d 向量或 bge-small-zh-v1.5 的 512d 中文语义向量 ONNX 模型，通过 ms_add_document_with_vector 灌入 MoonSearch HNSW，并对比 Hybrid RRF 与 PQ8 检索。",
      tags=["transformers", "vector", "browser", "中文"],
    ),
    @inverted.Document::new(
      "cjk-dict",
      "CjkDict 双向最大匹配中文分词与 Porter 词干",
      "分词器支持中文 CjkDict 正向 FMM、逆向 BMM 与双向最大匹配，过滤中英停用词，并对英文词项执行 Porter 词干提取与双语同义词映射。",
      tags=["tokenizer", "cjk", "stemmer", "中文"],
    ),
    @inverted.Document::new(
      "mcp-server",
      "本地知识库 MCP Server 与独立 CLI 工具",
      "零依赖 MCP stdio JSON-RPC Server 暴露 index_directory、search_hybrid_dsl 与 retrieve_rag_context_multi_query 工具；独立 CLI 支持递归索引 Markdown 文档、导出 MSCH 快照、混合检索与 RAG 上下文输出。",
      tags=["mcp", "cli", "agent", "中文"],
    ),
    @inverted.Document::new(
      "sq8-quantization",
      "SQ8 标量量化与异步 ADC 检索",
      "SQ8 标量量化使用每个维度的最小值与缩放因子把 float64 向量编码为 8 位码字，实现约 8 倍载荷压缩，并通过非对称 ADC 距离计算保持较高召回率。",
      tags=["vector", "sq8", "quantization", "中文"],
    ),
    @inverted.Document::new(
      "eval-metrics",
      "NDCG@K、MRR 与 MAP 离线检索评测",
      "离线检索评测使用分级相关性计算 NDCG@K、MRR@K、MAP@K、Precision@K 与 Recall@K，对多条查询宏平均后比较 BM25F、向量与混合检索的排序质量。",
      tags=["eval", "metrics", "ndcg", "中文"],
    ),
  ]
}

///|
/// Return the deterministic graded-relevance query suite for `docs()`.
pub fn queries() -> Array[BenchQuery] {
  [
    {
      id: "q1",
      query: "MSCH v3 增量 Delta 帧 CRC32",
      relevance: Map([("msch-snapshot", 3.0), ("mcp-server", 1.0)]),
    },
    {
      id: "q2",
      query: "Block-Max WAND 剪枝 search_with_stats",
      relevance: Map([("wand-pruning", 3.0)]),
    },
    {
      id: "q3",
      query: "IVF-PQ8 残差 ADC 零重训练 MIPQ",
      relevance: Map([("ivf-pq8", 3.0), ("sq8-quantization", 1.0)]),
    },
    {
      id: "q4",
      query: "HNSW 删除 tombstone healing compact",
      relevance: Map([("hnsw-healing", 3.0)]),
    },
    {
      id: "q5",
      query: "Transformers.js 384d 512d 浏览器语义向量",
      relevance: Map([("transformers-js", 3.0), ("hybrid-rrf", 1.0)]),
    },
    {
      id: "q6",
      query: "NDCG MRR MAP 离线评测指标",
      relevance: Map([("eval-metrics", 3.0)]),
    },
    {
      id: "q7",
      query: "Markdown 标题面包屑分块 RAG 引用",
      relevance: Map([("markdown-chunker", 3.0), ("hybrid-rrf", 1.0)]),
    },
    {
      id: "q8",
      query: "本地知识库 MCP stdio JSON-RPC index_directory",
      relevance: Map([("mcp-server", 3.0), ("query-dsl", 1.0)]),
    },
    {
      id: "q9",
      query: "CjkDict 中文分词 同义词 Porter 词干",
      relevance: Map([("cjk-dict", 3.0), ("hybrid-rrf", 1.0)]),
    },
    {
      id: "q10",
      query: "SQ8 标量量化 8 位压缩 ADC",
      relevance: Map([("sq8-quantization", 3.0), ("ivf-pq8", 1.0)]),
    },
  ]
}
