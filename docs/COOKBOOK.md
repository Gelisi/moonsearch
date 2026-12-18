# MoonSearch Cookbook (`v0.5.0`)

Practical, copy-pasteable recipes for MoonSearch's three primary deployment targets:
1. **Static Documentation & Blog Offline Search** (Browser / WASM / JS ESM)
2. **Local Knowledge Base & AI Agent RAG** (Hybrid DSL, Recency Decay, MMR, Budgeted Citations)
3. **Edge Structured & Quantized Vector Retrieval** (VP-Tree, IVF-Flat, HNSW-lite, SQ8, PQ8 & Binary Snapshots)
4. **Quantitative Retrieval Evaluation & Debugging** (`explain()`, `NDCG@K`, `MRR@K`, `MAP`)

Every API shown below is pure MoonBit with zero external dependencies and runs identically on `wasm`, `wasm-gc`, and `js`.

---

## Recipe 1: Static Docs & Blog Offline Search

### 1A. Bilingual CJK/EN Indexing with `CjkDict` Word Segmentation

By default, MoonSearch indexes CJK text with unigrams + sliding bigrams for maximum recall. When indexing Chinese technical documentation where compact index size and clean term boundaries matter, switch to `TokenizerConfig::bilingual_dict()` (Bidirectional Maximum-Matching with `CjkDict::default_tech()`, plus optional custom domain terms):

```moonbit
// Extend the built-in tech dictionary with your own product terms
let dict = @tokenizer.CjkDict::default_tech()
dict.add_words(["月兔编译器", "静态站点", "增量构建"])

let engine = @moonsearch.SearchEngine::new(
  tokenizer_config=@tokenizer.TokenizerConfig::bilingual_dict(dict=Some(dict)),
)

engine.add_document(
  "getting-started",
  "MoonBit 静态站点离线搜索指南",
  "使用纯 MoonBit 编译为 WebAssembly 或 ES 模块，无需后端即可提供毫秒级全文检索、自动补全与拼写纠错。",
  tags=["docs", "wasm", "中文"],
  metadata=Map([("lang", "zh"), ("section", "guide"), ("year", "2026")]),
)

// Prefix autocomplete powered by arena PrefixTrie
let completions = engine.suggest("moon", limit=6)

// Corpus-grounded "Did You Mean?" spellcheck
match engine.did_you_mean("webasembly retrival") {
  Some(s) => println("Did you mean: \{s.suggested_query}")
  None => ()
}
```

### 1B. Embedding the Prebuilt Browser ES Module (`demo/moonsearch_web.js`)

Build the browser bundle from source (this script also embeds the required Apache-2.0 + `moonbitlang/core` notice header and syncs `demo/LICENSE` and `demo/NOTICE`):

```bash
bash scripts/build_demo.sh
```

Then import the ES module directly in any static site (Vite, Astro, Docusaurus, plain HTML):

```js
import * as ms from "./moonsearch_web.js";

// Load a pre-built MSCH v2 SQ8 Base64 snapshot (or index documents live)
ms.ms_reset();
ms.ms_add_document(
  "intro",
  "MoonSearch Offline Docs",
  "Zero-backend bilingual search running directly inside the browser.",
  "docs,wasm",
  "en",
  "core"
);

// Strict Hybrid DSL query (boolean + range + vector fusion) with recency decay
const res = JSON.parse(
  ms.ms_search_decay_json(
    'title:MoonSearch AND -deprecated',
    "hybrid_dsl",
    10,
    "",     // lang filter ("" = all)
    "",     // tier filter ("" = all)
    70,     // MMR lambda = 0.70 (100 disables MMR)
    "year", // numeric or ISO-date metadata key
    2026.0, // decay origin
    1.0,    // decay scale (half-life)
    50      // decay weight = 50% (0 disables decay)
  )
);
console.log(res.hits);
```

---

## Recipe 2: Local Knowledge Base & AI Agent RAG

### 2A. Markdown Heading-Aware Chunking + Custom Bilingual Synonyms

`add_markdown()` automatically tracks H1–H6 heading breadcrumbs, keeps fenced code blocks intact (both ```` ``` ```` and `~~~`), and splits long sections along Chinese/English sentence boundaries with sliding overlap:

```moonbit
let engine = @moonsearch.SearchEngine::new(
  chunker_config=@chunker.ChunkerConfig::new(max_chars=500, overlap_chars=60),
)

// Register project-specific synonyms alongside built-in EN/ZH tech synonyms
engine.register_synonym_group(["mbt", "moonbit", "月兔"])
engine.register_synonym_rule("pq8", ["product quantization", "乘积量化"])

let markdown =
  #|# Agent Knowledge Base
  #|
  #|## Architecture
  #|MoonSearch combines BM25F/BM25+ lexical ranking with HNSW vector search.
  #|
  #|## 离线持久化
  #|支持 MSCH v2、MIVF 与 MPQ8 二进制快照，内置 CRC32 防篡改校验。

let chunks = engine.add_markdown("kb-arch", markdown, tags=["rag", "agent"])
println("Indexed \{chunks.length()} chunks")
```

### 2B. Strict Hybrid Query DSL + ISO-8601 Recency Decay + Cited LLM Context

Combine hard structured constraints (`strict_dsl=true` prevents negated or out-of-range documents from leaking via semantic vector recall), ISO-8601 date recency decay, MMR diversity reranking, and character-budgeted LLM prompt assembly in a single call:

```moonbit
let today_days = @hybrid.parse_iso_date_days("2026-12-14").unwrap()
let recency = @hybrid.DecayConfig::exponential(
  origin=today_days,
  scale=180.0,   // 6-month half-life
  offset=14.0,   // 14-day grace window with factor = 1.0
  decay=0.5,
  weight=0.5,    // blends 50% relevance + 50% recency multiplier
)

match
  engine.retrieve_rag_context_dsl(
    "published:>=2025-01-01 AND (hybrid OR 混合检索) AND -deprecated",
    limit=6,
    filter=Some(@hybrid.Filter::ContainsTag("rag")),
    decay=Some(("published", recency)),
    mmr_lambda=Some(0.7),
    model=@inverted.ScoringModel::Bm25Plus(delta=1.0),
    strict_dsl=true,
    context_config=@hybrid.RagContextConfig::new(
      max_chars=1800,
      max_chunks=5,
      group_by_parent=true,
      include_citations=true,
    ),
  ) {
  Ok(ctx) => {
    println(ctx.prompt_text) // Ready to inject into an LLM system/user prompt
    println("Citations: \{ctx.citations.length()}, chars: \{ctx.total_chars}")
  }
  Err(err) => println("DSL parse error at \{err.position}: \{err.message}")
}
```

### 2C. Multi-Query RAG Fan-Out & Cited Context Assembly

When an AI agent generates multiple query rewrites (e.g., English + Chinese + HyDE paraphrase), fuse all channels via N-way Reciprocal Rank Fusion and assemble a cited LLM context window directly:

```moonbit
let hits = engine.search_multi_query_hybrid(
  [
    "how to compress vector snapshots on browser edge",
    "浏览器 离线 向量 量化 快照 压缩",
    "PQ8 SQ8 MPQ8 CRC32 binary persistence",
  ],
  limit=5,
  synonyms=Some(engine.synonyms),
)

let multi_ctx = engine.retrieve_rag_context_multi_query(
  ["PQ8 subspace codebooks", "MPQ8 CRC32 persistence"],
  limit=4,
  synonyms=Some(engine.synonyms),
)
```

---

## Recipe 3: Edge Structured & Quantized Vector Retrieval

### 3A. Choosing the Right Pure-MoonBit Vector Index

| Index | Exactness | Payload Size (`D=32`) | Best Use Case | Snapshot Format |
|---|---|---|---|---|
| `VpTree` | 100% Exact | `256 B/vec` (`f64`) | Small–medium corpora needing guaranteed exact Recall@K with triangle-inequality pruning | `MSCH` v2 |
| `HnswIndex` | High ANN | `256 B/vec` (`f64`) | Default inside `SearchEngine`; supports incremental `upsert`, `remove`, `merge`, `search_filtered` | `MSCH` v2 (f64 or SQ8) |
| `IvfIndex` | Tunable (`nprobe`) | `256 B/vec` (`f64`) | Clustered batch corpora with deterministic K-Means++ partitioning & zero-reclustering restore | `MIVF` (f64 or SQ8) |
| `Sq8Index` | High ADC | `32 B/vec` (**8x**) | Memory-constrained edge runtimes needing minimal recall loss | `MSCH` v2 / `MIVF` SQ8 |
| `PqIndex` | Compact ADC | `8–16 B/vec` (**16x–32x**) | Tightest RAM / LocalStorage budgets (`M` bytes per vector, O(M) lookup-table ADC) | `MPQ8` |

### 3B. Training, Pre-Filtering & Persisting a `PQ8` Index (`MPQ8`)

```moonbit
// Train PQ8 with M=8 subspaces x 32 centroids/subspace (32x compression for 32D f64)
let pq = @vector.PqIndex::build(
  embeddings,
  config=@vector.PqConfig::new(m=8, ksub=32, max_iters=15, metric=Cosine),
)

// Pre-filtered ADC search (never starves under selective metadata predicates)
let top_hits = pq.search_filtered(
  query_vec,
  fn(id) { id.has_prefix("doc_2026_") },
  k=10,
)

// Zero-retraining binary persistence with IEEE 802.3 CRC32 verification
let bytes = @codec.encode_pq_snapshot(pq)
let b64 = @codec.encode_base64(bytes)

// Restore instantly in browser / edge worker without re-running K-Means
let restored = @codec.decode_pq_snapshot(@codec.decode_base64(b64).unwrap()).unwrap()
```

### 3C. Multi-Shard Merge & Compact Engine Snapshots (`MSCH` v2)

```moonbit
// Merge independently built language or date shards
let _ = shard_main.merge(shard_zh, overwrite=true)

// Persist full engine (documents + Varint/Delta verified postings + SQ8 vectors + CRC32)
let compact_b64 = shard_main.to_snapshot_base64(quantize_vectors=true)
let restored = @moonsearch.SearchEngine::from_snapshot_base64(compact_b64).unwrap()
```

---

## Recipe 4: Quantitative Retrieval Evaluation & Score Debugging

Use `@hybrid` IR metrics and `explain()` to verify ranking changes empirically before shipping:

```moonbit
// 1. Inspect exact per-term IDF, title/body TF, pseudo-TF, and term contributions
match engine.explain("kb-arch#0", "BM25F HNSW", model=Bm25Plus(delta=1.0)) {
  Some(exp) => println(exp.to_pretty_string())
  None => ()
}

// 2. Score ranking lists against graded relevance judgments
let rel : Map[String, Double] = Map([("kb-arch#0", 3.0), ("kb-arch#1", 2.0)])
let hits = engine.search_hybrid("BM25F HNSW", limit=5)

let ndcg = @hybrid.ndcg_at_k(hits, rel, k=5)
let mrr = @hybrid.mrr_at_k(hits, rel, k=5)
let map5 = @hybrid.average_precision(hits, rel, k=5)
let p5 = @hybrid.precision_at_k(hits, rel, k=5)
let r5 = @hybrid.recall_at_k(hits, rel, k=5)

// 3. Batch-evaluate an entire benchmark query suite in one call
let cases = [
  @hybrid.EvalCase::new("BM25F HNSW", rel),
  @hybrid.EvalCase::new("PQ8 MPQ8", Map([("kb-vec#0", 2.0)])),
]
let report = engine.evaluate_retrieval(cases, k=5, synonyms=Some(engine.synonyms))
println("Macro NDCG@5: \{report.mean_ndcg}, MRR@5: \{report.mean_mrr}")
```

Run the full built-in benchmark suite at any time:

```bash
moon run cmd/bench --target wasm
```
