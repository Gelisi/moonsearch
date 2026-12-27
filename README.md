# MoonSearch (`Gelisi/moonsearch`)

[![CI](https://github.com/Gelisi/moonsearch/actions/workflows/ci.yml/badge.svg)](https://github.com/Gelisi/moonsearch/actions/workflows/ci.yml)
[![Live Playground](https://img.shields.io/badge/Live%20Demo-GitHub%20Pages-6ea8fe)](https://gelisi.github.io/moonsearch/)
[![mooncakes.io](https://img.shields.io/badge/mooncakes.io-Gelisi%2Fmoonsearch-a78bfa)](https://mooncakes.io/docs/Gelisi/moonsearch)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-blue.svg)](LICENSE)

English | [简体中文](README_zh.md) | [Usage Cookbook](docs/COOKBOOK.md) | [Acceptance Checklist](docs/ACCEPTANCE_CHECKLIST.md)

**Pure MoonBit, zero-dependency embedded hybrid search & RAG retrieval engine** targeting WebAssembly (`wasm`, `wasm-gc`) and JavaScript (`js`).

MoonSearch brings a complete local retrieval stack — bilingual CJK + English text analysis (`CjkDict` Bidirectional Max-Match Chinese word segmentation, Porter stemming, & customizable EN/ZH synonyms), Markdown heading-aware RAG chunking, multi-field BM25F / BM25+ inverted indexing with **Block-Max WAND Top-K pruning**, arena `PrefixTrie` autocomplete, `explain()` debugging, corpus spellcheck ("Did You Mean?"), and multi-shard `merge()`, Lucene-style Boolean + Numeric/Date Range Query DSL (plus strict Hybrid DSL fusing AST filters with pre-filtered HNSW vectors), pure-MoonBit pre-filtered vector indexes (VP-Tree / IVF-Flat / HNSW-lite with tombstone healing / SQ8 / PQ8 Product Quantization / **IVF-PQ8 residual joint index**), 2-way & N-way Multi-Query RRF/Linear/Z-Score hybrid fusion, Exponential/Gaussian/Linear numeric & ISO-8601 date recency decay reranking, MMR diversity reranking, IR evaluation metrics (NDCG/MRR/MAP/P@K/R@K), budget-constrained cited RAG context assembly, metadata filtering & facets, bilingual `<mark>` snippet highlighting, and CRC32-verified `"MSCH"` v3 (full snapshots + incremental delta frames), `"MIVF"`, `"MPQ8"`, & `"MIPQ"` binary snapshot persistence — into a single modular MoonBit package with **zero external dependencies**.

---

## Live Offline Browser Playground

Try MoonSearch running **100% client-side in your browser** (zero backend server, compiled straight from MoonBit to ES module):

- **Online Demo**: **https://gelisi.github.io/moonsearch/**
- **Step-by-Step Recipes**: **[docs/COOKBOOK.md](docs/COOKBOOK.md)** (Static Docs Search, Local AI Agent RAG, Edge Quantized Vector Retrieval, IR Evaluation)
- **Real Semantic Embeddings Example**: **[examples/transformers-js-rag/](examples/transformers-js-rag/)** (Transformers.js `all-MiniLM-L6-v2` / `bge-small-zh-v1.5` 384d/512d vectors → MoonSearch HNSW/PQ8 + MSCH v3 snapshots)
- **MCP Server Example**: **[examples/mcp-server/](examples/mcp-server/)** (zero-dependency stdio MCP server exposing `index_directory`, `search_hybrid_dsl`, `retrieve_rag_context_multi_query`) · **CLI**: `cmd/cli`
- **Local Preview**:
  ```bash
  # Optional: rebuild JS ESM bundle from MoonBit source (preserving Apache-2.0 & moonbitlang/core notices)
  bash scripts/build_demo.sh

  python3 -m http.server 8080 --directory demo
  # Open http://localhost:8080
  ```

Features in the playground (`v1.0.0`):
- Toggle between the **Bilingual Demo Corpus** and **MoonSearch's own 9-subpackage API & Architecture Handbook** (indexed live via Markdown heading-aware chunking)
- Switch across **Hybrid RRF / Hybrid DSL (Strict) / Hybrid + Synonyms / Hybrid Linear / Hybrid Z-Score / BM25F / BM25+ / BM25F + Synonyms / Query DSL (Range Queries) / Vector HNSW / Fuzzy / Phrase**
- Tune **MMR λ diversity** and **Exponential Recency Decay (`year`)** weights in real time alongside live **Language / Tier / Tag Facets**
- Compare default CJK 1+2-gram vs **`CjkDict` Bidirectional Max-Matching** side-by-side in the **Live Bilingual Tokenizer Inspector**
- Click **Explain BM25F** on any hit for a live per-term IDF / title TF / body TF / pseudo-TF breakdown (automatically matching `BM25+` when active)
- Try typos like `hybrd quantizaton` for live **Did You Mean?** suggestions, `year:[2026 TO 2026] AND (hybrid OR vector) AND -fuzzy` for **Strict Hybrid DSL**, or `大模型 向量` for cross-lingual EN↔ZH retrieval
- Assemble a character-budgeted **LLM RAG Context Window** with citations, index custom **Markdown**, and compare **Lossless vs SQ8 Compact MSCH v3** snapshots + **1-Bit Corruption CRC32** rejection live.
- Switch to the **Multi-Query RAG & IR Eval Lab** tab to fuse multiple query rewrites with N-way RRF, compare **Single-Query vs Multi-Query NDCG@5 / MRR@5** gains live on an editable graded-relevance suite, and build cited multi-query RAG context.

---

## Architecture

```text
                       +------------------------------------------+
                       |       Gelisi/moonsearch (Facade)         |
                       | SearchEngine · Hybrid DSL · RAG Context  |
                       +----+-------+-------+-------+-------+-----+
                            |       |       |       |       |
           +----------------+   +---+   +---+   +---+   +---+------------------+
           v                    v       v       v       v                      v
   +---------------+   +-----------+ +-------+ +----------+ +-----------+  +----------+
   |   tokenizer   |   |  chunker  | | query | |  vector  | |  hybrid   |  |  codec   |
   +---------------+   +-----------+ +-------+ +----------+ +-----------+  +----------+
   | EN Porter stem|   | MD header | | Lexer | | Cosine   | | N-way RRF |  | LEB128   |
   | EN/ZH stopwds |   | breadcrumb| | Parser| | Dot/L2/L1| | Lin/ZScore|  | Delta    |
   | CjkDict BMM   |   | Code-safe | | AST   | | SQ8 / PQ8| | Decay(ISO)|  | MSCH v1-3|
   | SynonymMap    |   | EN/ZH sent| | Ranges| | VP-Tree  | | MMR rerank|  | MIVF/MPQ8|
   | Char offsets  |   | Overlap   | | Eval  | | IVF-Flat | | NDCG/MRR/ |  | CRC32    |
   +-------+-------+   +-----------+ +---+---+ | HNSW-lite| | MAP/P@K   |  | Base64   |
           |                             |     | HashEmb  | | Filters/  |  | JSON     |
           +-------------> +-------------+ <-- +----------+ | Highlight |  +----------+
                           |  inverted   |                  | RAG Ctx   |
                           +-------------+                  +-----------+
                           | BM25F/BM25+/TF-IDF, explain(), PrefixTrie,
                           | Phrase+Slop, Fuzzy, Spellcheck, Merge, Compact
                           +--------------------------------------------------+
                                                    |
                                                    v
                            web/ (27 ESM exports) -> demo/index.html (GitHub Pages)
```

---

## Packages

| Package | Purpose | Key Capabilities |
|---|---|---|
| `Gelisi/moonsearch` | Unified facade | `SearchEngine` integrating full-text (`BM25F`/`BM25+`/`TF-IDF` + Block-Max WAND), custom `register_synonym_group/rule`, spellcheck, range DSL, strict/lenient Hybrid DSL (`search_hybrid_dsl`, `strict_dsl~`), inline & standalone recency decay (`rerank_with_decay`), pre-filtered vector search, hybrid & multi-query RAG, `retrieve_rag_context` / `retrieve_rag_context_dsl`, shard `merge()`, facets, and MSCH v3 snapshots + incremental delta frames |
| `Gelisi/moonsearch/tokenizer` | Bilingual analyzer | ASCII lowercasing, English Porter stemmer, EN/ZH stopwords, CJK unigrams + sliding bigrams, `CjkDict` FMM/BMM/Bidirectional Chinese word segmenter (`bilingual_dict()`), exact offsets, bidirectional/directional `SynonymMap` |
| `Gelisi/moonsearch/chunker` | RAG document splitter | Markdown heading-hierarchy breadcrumbs, fenced code-block protection (```` ``` ```` & `~~~`), EN/ZH sentence-boundary sliding overlap |
| `Gelisi/moonsearch/inverted` | Positional inverted index | Multi-field BM25F, BM25+, & TF-IDF, exact **Block-Max WAND Top-K pruning** (64-posting block upper bounds + `search_with_stats`), `search_exhaustive` oracle, `explain()` per-term debugger, arena `PrefixTrie` autocomplete, exact phrase + proximity slop, bounded Damerau-Levenshtein fuzzy, corpus spellcheck (`suggest_correction`), multi-shard `merge()`, soft delete, compaction |
| `Gelisi/moonsearch/query` | Lucene-style Query DSL | Lexer, recursive-descent parser (`NOT` > `AND` > `OR`), field selectors (`title:`, `tag:`, metadata), numeric & lexicographic/ISO-date ranges (`[a TO b]`, `{a TO b}`, `>=`, `>`, `<=`, `<`, `[* TO *]`), wildcards (`*`), fuzzy (`~`), boosts (`^`), strict & lenient modes |
| `Gelisi/moonsearch/vector` | Pure-MoonBit vector index | Cosine/Dot/L2/L1 metrics, SQ8 scalar quantization (8x compression + ADC), **PQ8 Product Quantization** (deterministic K-Means++ subspace codebooks, 16x–64x compression, O(M) ADC lookup tables), **IVF-PQ8 residual joint index** (`IvfPq8Index`, coarse buckets + residual ADC), exact VP-Tree, deterministic K-Means++ IVF-Flat, HNSW-lite graph ANN (with `merge()`, tombstone healing, and deterministic `compact()`), native `search_filtered()` across all indexes, offline bilingual `HashEmbedder` |
| `Gelisi/moonsearch/hybrid` | RAG fusion, decay & eval | 2-way & N-way RRF (`fuse_ranked_lists`) / Min-Max Linear / Z-Score fusion, **Exponential / Gaussian / Linear numeric & ISO-8601 date decay** (`parse_iso_date_days`, `apply_decay`), NDCG@K / MRR@K / P@K / R@K / MAP metrics, MMR diversity reranking, parent-ordered budgeted `build_rag_context`, composable `Filter` DSL, `compute_facets`, CJK/EN merged-span `<mark>` snippet highlighter |
| `Gelisi/moonsearch/codec` | Persistence & serialization | LEB128 varint, sorted Delta+Varint posting encode & verified decode (`decode_compressed_postings`), versioned `"MSCH"` v3 full snapshots (backward-compatible v1/v2 decode), **incremental MSCH v3 delta frames** (`encode_delta_snapshot` / `decode_delta_snapshot`, `frame_checksum`), `"MIVF"` zero-reclustering IVF-Flat snapshots, **`"MPQ8"` zero-retraining PQ8 snapshots**, & **`"MIPQ"` IVF-PQ8 residual snapshots** with IEEE 802.3 CRC32 verification, RFC 4648 Base64, zero-dep RFC 8259 JSON export/import |
| `Gelisi/moonsearch/web` | Browser / JS bridge | `foreign_library` exporting **27 `#export_name` ESM functions** (`web.js` + `web.d.ts`), including `ms_search_decay_json`, strict `hybrid_dsl`, multi-query search/RAG/evaluation (`ms_search_multi_query_json`, `ms_retrieve_rag_multi_query_json`, `ms_evaluate_batch_json`), external Transformers.js vector ingestion/search/PQ8 (`ms_add_document_with_vector`, `ms_search_vector_json`, `ms_search_hybrid_vector_json`, `ms_search_vector_pq8_json`), self-indexed API handbook, and live CJK tokenizer inspector |

---

## Quick Start

### 1. Install from `mooncakes.io`

```bash
moon add Gelisi/moonsearch
```

### 2. Run Tests, CLI Showcase & Benchmarks

```bash
moon check --deny-warn
moon test --target wasm
moon test --target wasm-gc
moon test --target js

moon run cmd/main --target wasm
moon run cmd/bench --target wasm
```

### 3. End-to-End MoonBit Usage

See **[docs/COOKBOOK.md](docs/COOKBOOK.md)** for full scenario guides (Static Docs, Local AI Agent RAG, Edge Quantized Vectors, IR Evaluation).

```moonbit
let engine = @moonsearch.SearchEngine::new()
engine.register_synonym_group(["mbt", "moonbit"])

// 1. Chunk & index Markdown (auto-populates both BM25F inverted index and HNSW vector index)
let md =
  #|# MoonSearch Guide
  #|
  #|## Hybrid Retrieval
  #|Combining BM25F lexical search with HNSW vectors improves LLM RAG accuracy.
  #|
  #|## 中文检索
  #|纯 MoonBit 引擎支持离线中文分词、同义词扩展、混合排序与快照持久化。
let _ = engine.add_markdown("guide", md, tags=["moonbit", "rag"])

// 2. Strict Hybrid Query DSL (Lucene ranges + boolean NOT enforced on BOTH lexical and vector channels)
let today = @hybrid.parse_iso_date_days("2026-12-14").unwrap()
let recency = @hybrid.DecayConfig::exponential(origin=today, scale=365.0, weight=0.5)
let dsl_hits = engine.search_hybrid_dsl(
  "parent_doc:guide AND chunk_index:[0 TO 1] AND (中文 OR \"BM25F lexical\"~1) AND -legacy",
  decay=Some(("published", recency)),
  strict_dsl=true,
)

// 3. Per-term BM25F score explanation & "Did You Mean?" spellcheck
let explanation = engine.explain("guide#0", "BM25F hybrid")
let spell_hint = engine.did_you_mean("hybrd retrival")

// 4. Cross-lingual Hybrid RRF + Bilingual Synonyms + MMR + Budgeted LLM RAG Context
let rag_ctx = engine.retrieve_rag_context(
  "大模型 离线 混合检索",
  limit=5,
  mmr_lambda=Some(0.7),
  synonyms=Some(engine.synonyms),
  filter=Some(@hybrid.Filter::ContainsTag("rag")),
  context_config=@hybrid.RagContextConfig::new(max_chars=1200, max_chunks=4),
)

// 5. CRC32-verified MSCH v3 binary snapshot (lossless f64 or SQ8 compact for LocalStorage)
let compact_b64 = engine.to_snapshot_base64(quantize_vectors=true)
let restored = @moonsearch.SearchEngine::from_snapshot_base64(compact_b64)

// 6. Incremental MSCH v3 delta frames (append-only writes on IndexedDB / Edge KV)
let base_bytes = engine.to_snapshot_bytes()
let new_doc = @inverted.Document::new("delta-1", "Delta Title", "Delta body.")
let delta_b64 = engine.to_delta_snapshot_base64([new_doc], deleted_ids=["legacy-doc"])
let report = restored.apply_delta_snapshot_base64(delta_b64) // verifies base CRC32 + CRC32 trailer
```

---

## Reproducible Evaluation & Benchmarks (`v0.5.0`)

Measured directly from `moon run cmd/bench --target wasm` (MoonBit `v1.0.0-rc2`, while CI installs the latest `1.0.0-rc3+` toolchain):

### Vector Index Recall, Pruning, Quantization & Selective Pre-Filtering (20 probes)

| Index / Mode | Dataset / Metric | Recall | Notes |
|---|---|---|---|
| **VP-Tree** (`K=10`) | `N=500, D=16`, L2 | **1.000** | Exact; avg **139.4 / 500** nodes visited (**72.1% pruned**) |
| **VP-Tree** (`K=10`) | `N=500, D=16`, Cosine | **1.000** | Exact; avg **83.2 / 500** nodes visited (**83.4% pruned**) |
| **IVF-Flat** (`12c, nprobe=3`, `K=10`) | `N=500, D=16`, Cosine | **1.000** | Deterministic K-Means++; avg **125.1 / 500** scanned (**75.0% pruned**) |
| **SQ8 ADC** (`K=10`) | `N=500, D=16`, Cosine | **0.935** | **8.0x** vector payload compression (`float64` → `uint8`) |
| **PQ8 ADC** (`M=16, ksub=32`, `K=10`) | `N=500, D=32`, Cosine | `0.635` | **16.0x** payload compression; **20/20** self@1; **`MPQ8` 20,125 B (6.36x vs raw `f64`)** |
| **PQ8 ADC** (`M=8, ksub=32`, `K=10`) | `N=500, D=32`, Cosine | `0.495` | **32.0x** payload compression; **19/20** self@1; **`MPQ8` 16,117 B (7.94x vs raw `f64`)** |
| **HNSW-lite** (`ef = 16 / 32 / 64`, `K=10`) | `N=500, D=16`, Cosine | **1.000** | Deterministic seeded multi-layer graph (`M=12, M0=24`) |
| Naive Post-Filter (`top-20`, 5% sel., `K=5`) | `N=500, D=16`, Cosine | `0.000` | Suffers total recall starvation under selective predicates |
| **Pre-Filtered HNSW / VP-Tree / IVF** (5% sel., `K=5`) | `N=500, D=16`, Cosine | **1.000** | Native `search_filtered()` eliminates selective-filter starvation |

### Bilingual & Cross-Lingual RAG Retrieval Quality

| Strategy | NDCG@5 | MRR@5 / MAP@5 | Avg Pairwise Diversity | Notes |
|---|---|---|---|---|
| Lexical BM25F / BM25+ | `0.811` | — | — | Multi-field title/body/tag scoring |
| Vector HNSW only | `0.795` | — | — | Zero-API bilingual `HashEmbedder` |
| Hybrid RRF (`k = 60`) | `0.835` | — | — | Dual-channel rank consensus |
| Lexical BM25F + Synonyms | `0.948` | — | — | EN↔ZH `SynonymMap` bridges vocabulary gaps |
| **Hybrid RRF + Synonyms** | **`0.985`** | **`1.000` / `0.979`** | `0.577` | **+17.5 pts** NDCG@5 over BM25F alone |
| **Hybrid RRF + Syn + MMR (`λ = 0.6`)** | `0.891` | — | **`0.624`** | **+8.1% diversity** by demoting near-duplicate chunks |

### CjkDict Segmentation, PrefixTrie Pruning, Decay & Binary Persistence (`MSCH v3` / `MIVF` / `MPQ8`)

- **`CjkDict` Bidirectional Word Segmentation**: cuts Chinese technical token stream from `64` (1+2-gram) down to **`9` clean domain words** (**`-85.9%` token noise**).
- **Arena `PrefixTrie` Autocomplete**: avg **`5.4` Trie nodes visited** across 5 EN/ZH prefixes on a `268`-term lexicon (**`98.0%` pruned** vs linear vocabulary scan).
- **Block-Max WAND Top-K Pruning** (`10,000`-doc synthetic corpus, `K = 10`, 10 mixed queries): exact Top-K match (`max_score_err = 0`) with **median ≈ `15.5×` / P99 ≈ `3.6×`** latency reduction vs the exhaustive baseline (`cmd/bench` §10, local JS run; P99 varies with machine load).
- **ISO-8601 Recency Decay & Strict Hybrid DSL**: 365-day exponential decay promotes the `2026-12-01` doc (`doc_3`) ahead of older equal-vector docs; `strict_dsl=true` excludes 100% of negated/out-of-range vectors (`3/4` returned, `top1=doc_3`).
- **Binary `"MSCH"` v3 Snapshot** (`40 docs × 128D`, `vocab = 309`): **`3.42x`** posting compression (LEB128 Varint + Delta, fully decoded & verified); SQ8 mode shrinks total snapshot from `56,900` B → **`23,108` B** (**`2.46x` smaller**, `-59.4%`). Incremental MSCH v3 delta frames encode only upserted documents + soft-delete IDs + optional vectors + CRC32, bound to the preceding snapshot/frame via `frame_checksum`, while remaining backward-compatible with v1/v2 full snapshots.
- **Binary `"MIVF"` Zero-Reclustering Snapshot** (`500 × 16D`, `12` cells): SQ8 mode shrinks standalone IVF-Flat snapshot from `69,965` B → **`14,221` B** (**`4.92x` smaller**) with instant CRC32-verified restore.
- **Binary `"MPQ8"` Zero-Retraining Snapshot** (`500 × 32D`, `M=8, ksub=32`): full CRC32-verified snapshot (codebooks + IDs + codes) is **`16,117` B** (**`7.94x` smaller** than `128,000` B raw `f64` vectors) with bit-exact ADC restore (`exact_restore=true`).
- **Binary `"MIPQ"` IVF-PQ8 Residual Snapshot**: coarse centroids, Varint+Delta cell lists, residual codebooks + `m`-byte codes round-trip byte-exact with zero retraining/reclustering.
- **Reproducible Retrieval Benchmark (`benchmarks/`)**: deterministic 12-doc / 10-query Chinese technical docs suite plus a BEIR-format `corpus.jsonl`/`queries.jsonl`/`qrels.tsv` loader + runner (fixtures included) with raw + gzip snapshot sizes, and a cross-engine `benchmarks/compare.mjs` runner for MiniSearch / Orama / FlexSearch / Lunr on the exported `dataset.json`; see [benchmarks/README.md](benchmarks/README.md) and run `moon run benchmarks --target wasm`. Covered by 8 automated tests.
- **Hot-Path Micro-Optimizations (`v0.7.0`)**: PQ8 ADC candidate loop branches on the distance metric once per query (shared `pq_adc_sum` helper, no per-candidate metric match or duplicate table lookups); RRF rank bookkeeping avoids duplicate map probes; `HashEmbedder` hashes `T:`/`G:` features directly without temporary strings/padded arrays; tokenizer builds CJK bigrams via `String::from_array` and preallocates `terms()` output — verified by 5 new parity tests (`vector/pq_adc_test.mbt`, `hybrid/fusion_opt_test.mbt`, `vector/embedder_opt_test.mbt`, `tokenizer/terms_opt_test.mbt`).
- **Public API Contract Audit**: [docs/API_CONTRACT.txt](docs/API_CONTRACT.txt) snapshots all **378** public API lines across the 9 core packages; `moon run cmd/api-audit --target wasm` verifies removals/breakages and runs in CI (covered by 3 unit tests).
- **Test Verification**: **`331/331` tests passing** across `wasm`, `wasm-gc`, and `js` with `moon check --deny-warn`.

---

## License & Third-Party Notices

Licensed under the **Apache License, Version 2.0** — full license text in [LICENSE](LICENSE) (also colocated in [demo/LICENSE](demo/LICENSE)).

The prebuilt browser ES module bundle (`demo/moonsearch_web.js`) embeds compiled runtime and standard library code from [`moonbitlang/core`](https://github.com/moonbitlang/core) (Copyright 2026 International Digital Economy Academy, Apache-2.0), including `moonbitlang/core/builtin` `Map`, `StringBuilder`, `Array`, and runtime/math helpers. All required Apache-2.0 Section 4(d) upstream attributions and third-party notices are distributed in [NOTICE](NOTICE) and [demo/NOTICE](demo/NOTICE).
