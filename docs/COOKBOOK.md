# MoonSearch Cookbook (`v0.6.0`)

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

// Load a pre-built MSCH v3 SQ8 Base64 snapshot (or index documents live)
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

// Multi-query N-way RRF search + cited RAG context (browser bridge)
const multiHits = JSON.parse(
  ms.ms_search_multi_query_json(
    "BM25F hybrid vector\n向量 混合 检索 BM25F",
    5, "", "", 70, true, 60.0
  )
);
const multiRag = JSON.parse(
  ms.ms_retrieve_rag_multi_query_json(
    "BM25F hybrid vector\n向量 混合 检索 BM25F",
    4, "", "", 70, true, 900
  )
);
// Online IR lab: compare single-query vs multi-query on a graded suite
const evalReport = JSON.parse(
  ms.ms_evaluate_batch_json(
    "BM25F phrase proximity slop || BM25F phrase proximity slop | Boolean query DSL range || bm25f-ranking:1,query-dsl-guide:1",
    5, "", "", true
  )
);
console.log(multiHits.hits, multiRag.citations, evalReport.delta);
```

---

### Updating a Markdown source (mooncakes.io 0.10.0)

Reserve `parent#N` IDs for generated chunks. Resubmitting a source replaces its current sections. Passing empty or heading-only Markdown clears the source. The engine tracks ownership through imports, merges, compaction and snapshot restores. Changed sections are re-embedded while unchanged ones retain their vectors.

```moonbit
let engine = @moonsearch.SearchEngine::new()
ignore(engine.add_markdown("guide", "# Current\nSearch.\n# Old\nQuasar."))
ignore(engine.add_markdown("guide", "# Current\nSearch."))
assert_eq(engine.search("quasar"), [])
assert_eq(engine.vector_count(), 1)
assert_eq(engine.remove_markdown("guide"), 1)
```

For JS batches, `ms_index_markdown(id, markdown, tags_csv)` returns the chunk count without creating snapshots. Call `ms_stats_json()` once at the end. `ms_remove_markdown(id)` returns a JSON string containing the removed chunk count. See the [MCP directory sync example](../examples/mcp-server/).

For an incremental replica, begin from one shared snapshot. A normal write invalidates the JS checkpoint. Export or restore a new snapshot before starting another chain. Keep the Base64 payloads in order, including no-op updates.

```js
import * as ms from "./demo/moonsearch_web.js";

ms.ms_reset();
ms.ms_index_markdown("guide", "# One\nStable\n# Two\nRetired", "docs");
const base = ms.ms_export_snapshot_b64();
const edit = JSON.parse(ms.ms_update_markdown_delta_json("guide", "# One\nStable", "docs"));
if (!edit.ok) throw new Error(edit.error);
console.log(edit.unchanged, edit.removed); // 1, 1

// Simulate a reader in the same JS module by restoring the saved checkpoint.
const reader = JSON.parse(ms.ms_import_snapshot_b64(base));
if (!reader.ok) throw new Error(reader.error);
const replay = JSON.parse(ms.ms_apply_delta_b64(edit.delta));
if (!replay.ok) throw new Error(replay.error);
console.log(replay.deleted); // 1
```

See [v1.1.0 release notes](RELEASE_NOTES_v1.1.0.md) for CLI commands and checkpoint rules.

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
  #|支持 MSCH v3（全量 + 增量 Delta 帧）、MIVF 与 MPQ8 二进制快照，内置 CRC32 防篡改校验。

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

### 2D. Cite several sources on GitHub main

[Compare both prompts in the playground](https://gelisi.github.io/moonsearch/#source-diversity). A single long source can fill every citation slot. To give other matching documents room, enable `diverse_sources` on any of the three RAG methods.

```moonbit
let ctx = engine.retrieve_rag_context("tokenizer", limit=3, diverse_sources=true)
for citation in ctx.citations {
  println(citation.parent_doc)
}
```

- Each round takes one fitting passage per `parent_doc` in first-hit order. Standalone documents use their own ID. The prompt retains round order even if `group_by_parent` is set. One source can still fill the window if nothing else fits.
- The engine considers up to `min(4 × limit, limit + 24)` ranked hits. Vector-only candidates remain eligible inside the first `limit`. Extra candidates need a lexical match in at least one query. Use `strict_dsl=true` with the DSL method for hard constraints. The low-level `@hybrid.build_rag_context` only uses the hits you supply.
- `min_score`, `max_chunks`, `limit` and `max_chars` still apply. Headers and separators count toward the Unicode code point budget. If the first header would leave no room for text, the prompt uses just the number or omits the header. Read `citations` for full provenance.
- JS callers can substitute `ms_retrieve_rag_context_diverse_json` or `ms_retrieve_rag_multi_query_diverse_json` with the same arguments as their grouped counterparts. For MCP use [the boolean option](../examples/mcp-server/README.md).

Run `node benchmarks/source-diversity.mjs` to check both single and multi-query coverage with MMR off. More sources can help when comparing documents. Coverage alone does not measure relevance.

---

## Recipe 3: Edge Structured & Quantized Vector Retrieval

### 3A. Choosing the Right Pure-MoonBit Vector Index

| Index | Exactness | Payload Size (`D=32`) | Best Use Case | Snapshot Format |
|---|---|---|---|---|
| `VpTree` | 100% Exact | `256 B/vec` (`f64`) | Small–medium corpora needing guaranteed exact Recall@K with triangle-inequality pruning | `MSCH` v3 |
| `HnswIndex` | High ANN | `256 B/vec` (`f64`) | Default inside `SearchEngine`; supports incremental `upsert`, `remove`, `merge`, `search_filtered` | `MSCH` v3 (f64 or SQ8) + delta frames |
| `IvfIndex` | Tunable (`nprobe`) | `256 B/vec` (`f64`) | Clustered batch corpora with deterministic K-Means++ partitioning & zero-reclustering restore | `MIVF` (f64 or SQ8) |
| `Sq8Index` | High ADC | `32 B/vec` (**8x**) | Memory-constrained edge runtimes needing minimal recall loss | `MSCH` v3 / `MIVF` SQ8 |
| `PqIndex` | Compact ADC | `8–16 B/vec` (**16x–32x**) | Tightest RAM / LocalStorage budgets (`M` bytes per vector, O(M) lookup-table ADC) | `MPQ8` |
| `IvfPq8Index` | Coarse + residual ADC | `m B/vec` (**16x–64x**) | Large clustered corpora needing both coarse bucket pruning and tiny residual codes | `MIPQ` |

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

### 3C. Multi-Shard Merge & Compact Engine Snapshots (`MSCH` v3)

```moonbit
// Merge independently built language or date shards
let _ = shard_main.merge(shard_zh, overwrite=true)

// Persist full engine (documents + Varint/Delta verified postings + SQ8 vectors + CRC32)
let compact_b64 = shard_main.to_snapshot_base64(quantize_vectors=true)
let restored = @moonsearch.SearchEngine::from_snapshot_base64(compact_b64).unwrap()
```

### 3D. Incremental MSCH v3 Delta Frames (IndexedDB / Edge KV Append Logs)

Keep a periodic full `MSCH v3` snapshot and append tiny delta frames for newly added/updated documents and soft-deleted IDs. Each frame binds to the preceding snapshot/frame payload CRC32 (`base_checksum`), and both ends are protected by the IEEE 802.3 CRC32 trailer:

```moonbit
// Build a full base snapshot (engine records its frame_checksum automatically)
let base_bytes = engine.to_snapshot_bytes(quantize_vectors=true)
let restored = @moonsearch.SearchEngine::from_snapshot_bytes(base_bytes).unwrap()

// Mutate the live engine, then encode a lightweight delta frame
ignore(engine.remove("legacy-doc"))
let new_doc = @inverted.Document::new(
  "delta-1",
  "增量文档",
  "只编码新增文档、软删 ID 集合、可选向量与 CRC32 校验。",
)
ignore(engine.add_documents([new_doc]))
let delta_b64 = engine.to_delta_snapshot_base64([new_doc], deleted_ids=["legacy-doc"])

// Apply with base fingerprint verification (mismatch returns ChecksumMismatch)
let report = restored.apply_delta_snapshot_base64(delta_b64).unwrap()
println("added=\{report.added}, deleted=\{report.deleted}")

// Or apply a chain of frames in one call
let total = restored.apply_delta_snapshots_bytes([frame1_bytes, frame2_bytes]).unwrap()
```

Low-level codec APIs (`@codec.encode_delta_snapshot` / `@codec.decode_delta_snapshot` / `@codec.frame_checksum`) are also available when persisting raw frames without an engine.

### 3E. Real 384d/512d Semantic Vectors from Transformers.js

See [`examples/transformers-js-rag/`](../examples/transformers-js-rag/) for a complete browser example that generates real semantic embeddings with `all-MiniLM-L6-v2` (384d) or `bge-small-zh-v1.5` (512d), feeds them through `ms_add_document_with_vector`, and compares Dense HNSW, BM25F + Vector RRF hybrid retrieval, and PQ8 compressed search.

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

### CLI & Local MCP Server

MoonSearch ships a standalone CLI (`cmd/cli`) that indexes a local Markdown/text directory into an `MSCH v3` Base64 snapshot, then supports hybrid DSL search and cited RAG context assembly:

```bash
# 1. Recursively chunk + index docs/ into an SQ8-compressed MSCH v3 snapshot
moon run cmd/cli --target wasm -- index docs docs.b64 --sq8 --tags=docs

# 2. Strict Hybrid Query DSL search (prints doc_id, score, title, highlighted snippet)
moon run cmd/cli --target wasm -- search docs.b64 "MSCH delta snapshot" 5

# 3. Cited RAG context with a 1200-character budget
moon run cmd/cli --target wasm -- rag docs.b64 "增量 Delta 帧与 CRC32" 1200

# 4. Multi-query RRF + MMR RAG context
moon run cmd/cli --target wasm -- multi-rag docs.b64 1200 "delta snapshot CRC32" "增量 Delta 帧"

# GitHub main also supports per-source rounds
moon run cmd/cli --target wasm -- rag --diverse docs.b64 "snapshot" 1200
moon run cmd/cli --target wasm -- multi-rag --diverse docs.b64 1200 "snapshot" "快照"
```

For agent integrations, [`examples/mcp-server/`](../examples/mcp-server/) provides a zero-dependency MCP stdio Server exposing `index_directory`, `search_hybrid_dsl`, and `retrieve_rag_context_multi_query` to Claude Desktop / Cursor / Antigravity, while the root `package.json` exposes the prebuilt ES module as the `@gelisi/moonsearch` npm package entry.
