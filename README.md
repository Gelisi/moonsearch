# MoonSearch (`Gelisi/moonsearch`)

[![CI](https://github.com/Gelisi/moonsearch/actions/workflows/ci.yml/badge.svg)](https://github.com/Gelisi/moonsearch/actions/workflows/ci.yml)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-blue.svg)](LICENSE)

**Pure MoonBit, zero-dependency embedded hybrid search & RAG retrieval engine** targeting WebAssembly (`wasm`, `wasm-gc`) and JavaScript (`js`).

MoonSearch brings a complete local retrieval stack — bilingual CJK + English text analysis, Markdown heading-aware RAG chunking, multi-field BM25F inverted indexing, Lucene-style Query DSL, exact VP-Tree / HNSW-lite / SQ8 vector search, RRF/Linear/Z-Score hybrid fusion, MMR diversity reranking, metadata filtering & facets, bilingual snippet highlighting, and CRC32-verified binary snapshot persistence — into a single modular MoonBit package with zero external dependencies.

---

## Architecture

```text
                       +--------------------------------------+
                       |     Gelisi/moonsearch (Facade)       |
                       |          SearchEngine API            |
                       +---+------+-------+-------+-------+---+
                           |      |       |       |       |
          +----------------+  +---+   +---+   +---+   +---+----------------+
          v                   v       v       v       v                    v
  +---------------+   +-----------+ +-------+ +--------+ +----------+  +---------+
  |   tokenizer   |   |  chunker  | | query | | vector | |  hybrid  |  |  codec  |
  +---------------+   +-----------+ +-------+ +--------+ +----------+  +---------+
  | EN Porter stem|   | MD header | | Lexer | | Cosine | | RRF /    |  | LEB128  |
  | EN/ZH stopwds |   | breadcrumbs| | Parser| | Dot/L2 | | Linear / |  | Varint  |
  | CJK 1+2-grams |   | EN/ZH sent| | AST   | | L1     | | Z-Score  |  | Delta   |
  | Char offsets  |   | overlap   | | Eval  | | SQ8    | | MMR      |  | MSCH v1 |
  +-------+-------+   +-----------+ +---+---+ | VP-Tree| | Filters  |  | CRC32   |
          |                             |     | HNSW   | | Facets   |  | Base64  |
          +-------------> +-----------+ <     | HashEmb| | Highlight|  | JSON    |
                          | inverted  |       +--------+ +----------+  +---------+
                          +-----------+
                          | BM25F / TF-IDF, Phrase+Slop, Fuzzy, Prefix, Compact
                          +----------------------------------------------------+
                                                    |
                                                    v
                            web/ (foreign_library ESM) -> demo/index.html
```

---

## Packages

| Package | Purpose | Key Capabilities |
|---|---|---|
| `Gelisi/moonsearch` | Unified facade | `SearchEngine` integrating full-text, DSL, vector, hybrid RAG, facets, and snapshot persistence |
| `Gelisi/moonsearch/tokenizer` | Bilingual analyzer | ASCII lowercasing, English Porter stemmer, EN/ZH stopwords, CJK unigrams + sliding bigrams, exact offsets |
| `Gelisi/moonsearch/chunker` | RAG document splitter | Markdown heading-hierarchy breadcrumbs, fenced code-block protection, EN/ZH sentence-boundary overlap |
| `Gelisi/moonsearch/inverted` | Positional inverted index | Multi-field BM25F & TF-IDF, exact phrase + proximity slop, bounded Damerau-Levenshtein fuzzy, prefix suggest, soft delete, compaction |
| `Gelisi/moonsearch/query` | Full-text Query DSL | Lexer, recursive-descent parser (`NOT` > `AND` > `OR`), field selectors (`title:`, `body:`, `tag:`, metadata), wildcards (`*`), fuzzy (`~`), boosts (`^`), strict & lenient modes |
| `Gelisi/moonsearch/vector` | Pure-MoonBit vector index | Cosine/Dot/L2/L1 metrics, SQ8 scalar quantization (8x compression + ADC), exact VP-Tree with triangle-inequality pruning, HNSW-lite graph ANN, deterministic bilingual `HashEmbedder` |
| `Gelisi/moonsearch/hybrid` | RAG fusion & reranking | RRF / Min-Max Linear / Z-Score fusion, NDCG@K, Maximal Marginal Relevance (MMR), composable `Filter` DSL, `compute_facets`, CJK/EN merged-span `<mark>` snippet highlighter |
| `Gelisi/moonsearch/codec` | Persistence & serialization | LEB128 varint, sorted Delta+Varint posting compression, versioned `"MSCH"` binary snapshots with IEEE 802.3 CRC32 verification, RFC 4648 Base64, zero-dep RFC 8259 JSON export/import |
| `Gelisi/moonsearch/web` | Browser / JS bridge | `foreign_library` exporting 13 `#export_name` ESM functions (`web.js` + `web.d.ts`) |

---

## Quick Start

### 1. Run Tests & CLI Showcase

```bash
moon check --deny-warn
moon test --target wasm
moon test --target wasm-gc
moon test --target js

moon run cmd/main --target wasm
moon run cmd/bench --target wasm
```

### 2. End-to-End MoonBit Usage

```moonbit
let engine = @moonsearch.SearchEngine::new()

// Chunk & index Markdown (auto-populates both BM25F inverted index and HNSW vector index)
let md =
  #|# MoonSearch Guide
  #|
  #|## Hybrid Retrieval
  #|Combining BM25F lexical search with HNSW vectors improves RAG accuracy.
  #|
  #|## 中文检索
  #|纯 MoonBit 引擎支持离线中文分词、混合排序与快照持久化。
let _ = engine.add_markdown("guide", md, tags=["moonbit", "rag"])

// Structured Query DSL
let dsl_hits = engine.search_dsl("parent_doc:guide AND (中文 OR \"BM25F lexical\"~1)")

// Hybrid RRF + MMR diversity reranking + highlighted snippets
let rag_hits = engine.search_hybrid(
  "中文 离线 混合检索",
  limit=5,
  mmr_lambda=Some(0.7),
  filter=Some(@hybrid.Filter::ContainsTag("rag")),
)

// Lossless CRC32-protected binary snapshot (Base64 for LocalStorage/IndexedDB)
let snapshot_b64 = engine.to_snapshot_base64()
let restored = @moonsearch.SearchEngine::from_snapshot_base64(snapshot_b64)
```

---

## Interactive Offline Browser Playground

`demo/index.html` runs 100% client-side in your browser using the compiled MoonBit ES module (`demo/moonsearch_web.js`) — no backend server or external CDN scripts required:

```bash
# Optional: rebuild JS ESM bundle directly from MoonBit source (preserving Apache-2.0 & moonbitlang/core notices)
bash scripts/build_demo.sh

# Serve demo/ locally (required for ES modules)
python3 -m http.server 8080 --directory demo
# Open http://localhost:8080
```

Try switching between **Hybrid RRF / Linear / Z-Score / BM25F / Query DSL / HNSW Vector / Fuzzy / Phrase**, adjusting the **MMR λ diversity slider**, filtering via **live facets**, indexing custom **Markdown**, and clicking **Simulate 1-Bit Corruption** to watch the `"MSCH"` CRC32 integrity check reject tampered snapshots live.

---

## Reproducible Evaluation & Benchmarks

Output recorded directly from `moon run cmd/bench --target wasm` (MoonBit `v1.0.0-rc2`, zero external dependencies):

### Vector Index Recall & Pruning (`N = 200`, `D = 16`, `K = 10`, 10 probes)

| Index | Metric | Recall@10 | Notes |
|---|---|---|---|
| **VP-Tree** | L2 | **1.000** | Exact; avg **62.7 / 200** nodes visited (**68.7% pruned**) |
| **VP-Tree** | Cosine (chord L2) | **1.000** | Exact; avg **60.1 / 200** nodes visited (**70.0% pruned**) |
| **SQ8 ADC** | Cosine | **0.920** | **8.0x** vector payload compression (float64 → uint8) |
| **HNSW-lite** | Cosine (`ef = 16 / 32 / 64`) | **1.000** | Deterministic seeded multi-layer graph (`M=12, M0=24`) |

### Bilingual EN/ZH RAG Retrieval Quality & Snapshot Compression

| Strategy | NDCG@5 | Avg Pairwise Diversity | Notes |
|---|---|---|---|
| Lexical BM25F only | `0.943` | — | Multi-field title/body/tag BM25F |
| Vector HNSW only | `0.973` | — | Zero-API bilingual `HashEmbedder` |
| Hybrid RRF (`k = 60`) | `0.973` | `0.548` | Dual-channel rank consensus |
| Hybrid RRF + MMR (`λ = 0.6`) | `0.893` | **`0.627`** | **+14.3% diversity** by demoting near-duplicate chunks |

- **Binary `"MSCH"` Snapshot Posting Compression**: **`2.69x`** smaller than naive fixed-width 32-bit postings via LEB128 Varint + Delta encoding, with 100% verified IEEE 802.3 CRC32 lossless round-trip (`105/105` tests passing across `wasm`, `wasm-gc`, and `js`).

---

## License & Third-Party Notices

Licensed under the **Apache License, Version 2.0** — full license text in [LICENSE](LICENSE) (also colocated in [demo/LICENSE](demo/LICENSE)).

The prebuilt browser ES module bundle (`demo/moonsearch_web.js`) embeds compiled runtime and standard library code from [`moonbitlang/core`](https://github.com/moonbitlang/core) (Copyright 2026 International Digital Economy Academy, Apache-2.0), including `moonbitlang/core/builtin` `Map`, `StringBuilder`, `Array`, and runtime/math helpers. All required Apache-2.0 Section 4(d) upstream attributions and third-party notices are distributed in [NOTICE](NOTICE) and [demo/NOTICE](demo/NOTICE).
