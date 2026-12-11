# MoonSearch (`Gelisi/moonsearch`)

[![CI](https://github.com/Gelisi/moonsearch/actions/workflows/ci.yml/badge.svg)](https://github.com/Gelisi/moonsearch/actions/workflows/ci.yml)
[![Live Playground](https://img.shields.io/badge/Live%20Demo-GitHub%20Pages-6ea8fe)](https://gelisi.github.io/moonsearch/)
[![mooncakes.io](https://img.shields.io/badge/mooncakes.io-Gelisi%2Fmoonsearch-a78bfa)](https://mooncakes.io/docs/Gelisi/moonsearch)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-blue.svg)](LICENSE)

English | [简体中文](README_zh.md)

**Pure MoonBit, zero-dependency embedded hybrid search & RAG retrieval engine** targeting WebAssembly (`wasm`, `wasm-gc`) and JavaScript (`js`).

MoonSearch brings a complete local retrieval stack — bilingual CJK + English text analysis & synonym expansion, Markdown heading-aware RAG chunking, multi-field BM25F / BM25+ inverted indexing with arena `PrefixTrie` autocomplete, `explain()` debugging, corpus spellcheck ("Did You Mean?"), and multi-shard `merge()`, Lucene-style Boolean + Numeric/Date Range Query DSL, pure-MoonBit vector indexes (VP-Tree / IVF-Flat / HNSW-lite / SQ8), 2-way & N-way Multi-Query RRF/Linear/Z-Score hybrid fusion, MMR diversity reranking, IR evaluation metrics (NDCG/MRR/MAP/P@K/R@K), budget-constrained cited RAG context assembly, metadata filtering & facets, bilingual `<mark>` snippet highlighting, and CRC32-verified MSCH v2 binary snapshot persistence (lossless `f64` or SQ8-compressed vectors) — into a single modular MoonBit package with **zero external dependencies**.

---

## Live Offline Browser Playground

Try MoonSearch running **100% client-side in your browser** (zero backend server, compiled straight from MoonBit to ES module):

- **Online Demo**: **https://gelisi.github.io/moonsearch/**
- **Local Preview**:
  ```bash
  # Optional: rebuild JS ESM bundle from MoonBit source (preserving Apache-2.0 & moonbitlang/core notices)
  bash scripts/build_demo.sh

  python3 -m http.server 8080 --directory demo
  # Open http://localhost:8080
  ```

Features in the playground:
- Switch across **Hybrid RRF / Hybrid + Synonyms / Hybrid Linear / Hybrid Z-Score / BM25F / BM25F + Synonyms / Query DSL (incl. Range Queries) / Vector HNSW / Fuzzy / Phrase**
- Click **Explain BM25F** on any hit for a live per-term IDF / title TF / body TF / pseudo-TF breakdown
- Try typos like `hybrd quantizaton` for live **Did You Mean?** suggestions, or `大模型 向量` for cross-lingual EN↔ZH retrieval
- Adjust the **MMR λ diversity slider**, filter by live **facets**, assemble a character-budgeted **LLM RAG Context Window** with citations, index custom **Markdown**, and compare **Lossless vs SQ8 Compact MSCH v2** snapshots + **1-Bit Corruption CRC32** rejection live.

---

## Architecture

```text
                       +------------------------------------------+
                       |       Gelisi/moonsearch (Facade)         |
                       |   SearchEngine + retrieve_rag_context    |
                       +----+-------+-------+-------+-------+-----+
                            |       |       |       |       |
           +----------------+   +---+   +---+   +---+   +---+------------------+
           v                    v       v       v       v                      v
   +---------------+   +-----------+ +-------+ +----------+ +-----------+  +----------+
   |   tokenizer   |   |  chunker  | | query | |  vector  | |  hybrid   |  |  codec   |
   +---------------+   +-----------+ +-------+ +----------+ +-----------+  +----------+
   | EN Porter stem|   | MD header | | Lexer | | Cosine   | | N-way RRF |  | LEB128   |
   | EN/ZH stopwds |   | breadcrumb| | Parser| | Dot/L2/L1| | Lin/ZScore|  | Delta    |
   | CJK 1+2-grams |   | Code-safe | | AST   | | SQ8 ADC  | | MMR rerank|  | MSCH v1/2|
   | SynonymMap    |   | EN/ZH sent| | Ranges| | VP-Tree  | | NDCG/MRR/ |  | SQ8 Vecs |
   | Char offsets  |   | Overlap   | | Eval  | | IVF-Flat | | MAP/P@K   |  | CRC32    |
   +-------+-------+   +-----------+ +---+---+ | HNSW-lite| | Filters/  |  | Base64   |
           |                             |     | HashEmb  | | Highlight |  | JSON     |
           +-------------> +-------------+ <-- +----------+ | RAG Ctx   |  +----------+
                           |  inverted   |                  +-----------+
                           +-------------+
                           | BM25F/BM25+/TF-IDF, explain(), PrefixTrie,
                           | Phrase+Slop, Fuzzy, Spellcheck, Merge, Compact
                           +--------------------------------------------------+
                                                    |
                                                    v
                            web/ (17 ESM exports) -> demo/index.html (GitHub Pages)
```

---

## Packages

| Package | Purpose | Key Capabilities |
|---|---|---|
| `Gelisi/moonsearch` | Unified facade | `SearchEngine` integrating full-text, BM25+, synonyms, spellcheck, range DSL, vector, hybrid & multi-query RAG, `retrieve_rag_context`, shard `merge()`, facets, and MSCH v2 snapshots |
| `Gelisi/moonsearch/tokenizer` | Bilingual analyzer | ASCII lowercasing, English Porter stemmer, EN/ZH stopwords, CJK unigrams + sliding bigrams, exact offsets, bidirectional/directional `SynonymMap` |
| `Gelisi/moonsearch/chunker` | RAG document splitter | Markdown heading-hierarchy breadcrumbs, fenced code-block protection (```` ``` ```` & `~~~`), EN/ZH sentence-boundary sliding overlap |
| `Gelisi/moonsearch/inverted` | Positional inverted index | Multi-field BM25F, BM25+, & TF-IDF, `explain()` per-term debugger, arena `PrefixTrie` autocomplete, exact phrase + proximity slop, bounded Damerau-Levenshtein fuzzy, corpus spellcheck (`suggest_correction`), multi-shard `merge()`, soft delete, compaction |
| `Gelisi/moonsearch/query` | Lucene-style Query DSL | Lexer, recursive-descent parser (`NOT` > `AND` > `OR`), field selectors (`title:`, `tag:`, metadata), numeric & ISO-date ranges (`[a TO b]`, `{a TO b}`, `>=`, `>`, `<=`, `<`, `[* TO *]`), wildcards (`*`), fuzzy (`~`), boosts (`^`), strict & lenient modes |
| `Gelisi/moonsearch/vector` | Pure-MoonBit vector index | Cosine/Dot/L2/L1 metrics, SQ8 scalar quantization (8x compression + ADC), exact VP-Tree with triangle-inequality pruning, deterministic K-Means++ IVF-Flat, HNSW-lite graph ANN (with `merge()`), offline bilingual `HashEmbedder` |
| `Gelisi/moonsearch/hybrid` | RAG fusion, context & eval | 2-way & N-way RRF (`fuse_ranked_lists`) / Min-Max Linear / Z-Score fusion, NDCG@K / MRR@K / P@K / R@K / MAP metrics, MMR diversity reranking, parent-ordered budgeted `build_rag_context`, composable `Filter` DSL, `compute_facets`, CJK/EN merged-span `<mark>` snippet highlighter |
| `Gelisi/moonsearch/codec` | Persistence & serialization | LEB128 varint, sorted Delta+Varint posting encode & verified decode (`decode_compressed_postings`), versioned `"MSCH"` v1/v2 binary snapshots (lossless `f64` or SQ8-compressed vectors) with IEEE 802.3 CRC32 verification, RFC 4648 Base64, zero-dep RFC 8259 JSON export/import |
| `Gelisi/moonsearch/web` | Browser / JS bridge | `foreign_library` exporting 17 `#export_name` ESM functions (`web.js` + `web.d.ts`) |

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

```moonbit
let engine = @moonsearch.SearchEngine::new()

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

// 2. Lucene Query DSL with Boolean precedence, numeric ranges, and phrase slop
let dsl_hits = engine.search_dsl(
  "parent_doc:guide AND chunk_index:[0 TO 1] AND (中文 OR \"BM25F lexical\"~1)",
)

// 3. Per-term BM25F score explanation & "Did You Mean?" spellcheck
let explanation = engine.explain("guide#0", "BM25F hybrid")
let spell_hint = engine.did_you_mean("hybrd retrival")

// 4. Cross-lingual Hybrid RRF + Bilingual Synonyms + MMR + Budgeted LLM RAG Context
let rag_ctx = engine.retrieve_rag_context(
  "大模型 离线 混合检索",
  limit=5,
  mmr_lambda=Some(0.7),
  synonyms=Some(@tokenizer.SynonymMap::default_tech()),
  filter=Some(@hybrid.Filter::ContainsTag("rag")),
  context_config=@hybrid.RagContextConfig::new(max_chars=1200, max_chunks=4),
)

// 5. CRC32-verified MSCH v2 binary snapshot (lossless f64 or SQ8 compact for LocalStorage)
let compact_b64 = engine.to_snapshot_base64(quantize_vectors=true)
let restored = @moonsearch.SearchEngine::from_snapshot_base64(compact_b64)
```

---

## Reproducible Evaluation & Benchmarks (`v0.3.0`)

Measured directly from `moon run cmd/bench --target wasm` (MoonBit `v1.0.0-rc2`, zero external dependencies):

### Vector Index Recall & Pruning (`N = 500`, `D = 16`, `K = 10`, 20 probes)

| Index | Metric | Recall@10 | Notes |
|---|---|---|---|
| **VP-Tree** | L2 | **1.000** | Exact; avg **139.4 / 500** nodes visited (**72.1% pruned**) |
| **VP-Tree** | Cosine (chord L2) | **1.000** | Exact; avg **83.2 / 500** nodes visited (**83.4% pruned**) |
| **IVF-Flat** | Cosine (`12c, nprobe=3`) | **1.000** | Deterministic K-Means++; avg **125.1 / 500** scanned (**75.0% pruned**) |
| **SQ8 ADC** | Cosine | **0.935** | **8.0x** vector payload compression (`float64` → `uint8`) |
| **HNSW-lite** | Cosine (`ef = 16 / 32 / 64`) | **1.000** | Deterministic seeded multi-layer graph (`M=12, M0=24`) |

### Bilingual & Cross-Lingual RAG Retrieval Quality

| Strategy | NDCG@5 | MRR@5 / MAP@5 | Avg Pairwise Diversity | Notes |
|---|---|---|---|---|
| Lexical BM25F / BM25+ | `0.811` | — | — | Multi-field title/body/tag scoring |
| Vector HNSW only | `0.795` | — | — | Zero-API bilingual `HashEmbedder` |
| Hybrid RRF (`k = 60`) | `0.835` | — | — | Dual-channel rank consensus |
| Lexical BM25F + Synonyms | `0.948` | — | — | EN↔ZH `SynonymMap` bridges vocabulary gaps |
| **Hybrid RRF + Synonyms** | **`0.985`** | **`1.000` / `0.979`** | `0.577` | **+17.5 pts** NDCG@5 over BM25F alone |
| **Hybrid RRF + Syn + MMR (`λ = 0.6`)** | `0.891` | — | **`0.624`** | **+8.1% diversity** by demoting near-duplicate chunks |

### PrefixTrie Pruning & Binary `"MSCH"` v2 Snapshot Persistence

- **Arena `PrefixTrie` Autocomplete**: avg **`5.4` Trie nodes visited** across 5 EN/ZH prefixes on a `268`-term lexicon (**`98.0%` pruned** vs linear vocabulary scan).
- **Posting Table Compression** (`40 docs × 128D`, `vocab = 308`): **`3.42x`** smaller than fixed-width 32-bit postings via LEB128 Varint + Delta encoding, with full posting decode verification on restore.
- **Total Snapshot Size**: **`56,833` bytes** (lossless `f64` MSCH v2) → **`23,041` bytes** (**`2.47x` smaller total snapshot**, `-59.5%`) with SQ8 quantized vectors, 100% verified IEEE 802.3 CRC32 & v1 backward compatibility.
- **Test Verification**: **`201/201` tests passing** (including dedicated property/invariant suites across all packages) on `wasm`, `wasm-gc`, and `js` with `moon check --deny-warn`.

---

## License & Third-Party Notices

Licensed under the **Apache License, Version 2.0** — full license text in [LICENSE](LICENSE) (also colocated in [demo/LICENSE](demo/LICENSE)).

The prebuilt browser ES module bundle (`demo/moonsearch_web.js`) embeds compiled runtime and standard library code from [`moonbitlang/core`](https://github.com/moonbitlang/core) (Copyright 2026 International Digital Economy Academy, Apache-2.0), including `moonbitlang/core/builtin` `Map`, `StringBuilder`, `Array`, and runtime/math helpers. All required Apache-2.0 Section 4(d) upstream attributions and third-party notices are distributed in [NOTICE](NOTICE) and [demo/NOTICE](demo/NOTICE).
