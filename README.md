# moonsearch

> Pure MoonBit zero-dependency embedded hybrid search & RAG retrieval engine — built for ultra-lightweight WebAssembly, edge runtimes, local knowledge bases, and AI agents.
>
> 纯 MoonBit 零依赖嵌入式混合搜索引擎与 RAG 检索库：面向超轻量 WASM、边缘计算、静态文档站离线搜索与 AI Agent 检索沙箱。

## Architecture

```
Documents / Markdown
        │
        ├──▶ chunker    (Markdown heading-aware & EN/ZH sentence RAG chunking)
        │
        ├──▶ tokenizer  (Bilingual CJK n-gram + English Porter stemmer + stopwords + offsets)
        │
        ├──▶ inverted   (Positional inverted index, BM25 / BM25F / TF-IDF, phrase, proximity, fuzzy, prefix)
        │
        ├──▶ query      [Milestone 3] Recursive-descent Boolean / Field / Phrase / Fuzzy DSL parser
        │
        ├──▶ vector     [Milestone 4] Cosine / L2 / SQ8 + VP-Tree exact ANN + HNSW-lite + offline embedder
        │
        ├──▶ hybrid     [Milestone 5] RRF / Linear fusion + MMR diversity reranking + filters + snippets
        │
        └──▶ codec      [Milestone 6] Delta + LEB128 Varint posting compression + CRC32 binary snapshot
```

## Implemented Modules (Milestones 1–2)

| Package | Highlights |
|---|---|
| `Gelisi/moonsearch/tokenizer` | Bilingual CJK (unigram + bigram) & English analyzer, Porter-style light stemmer, configurable EN/ZH stopwords, exact position & char offsets |
| `Gelisi/moonsearch/chunker` | Markdown heading-hierarchy splitter (preserves fenced code blocks & heading breadcrumb trails), EN/ZH sentence-boundary recursive chunker with overlap |
| `Gelisi/moonsearch/inverted` | Multi-field positional inverted index, Okapi BM25 / BM25F / TF-IDF scoring, exact phrase & proximity (`~slop`), bounded Damerau-Levenshtein fuzzy search, prefix autocomplete, live update/delete & compaction |
| `Gelisi/moonsearch` | Unified ergonomic `SearchEngine` facade (`add_document`, `add_markdown`, `search`, `search_phrase`, `search_fuzzy`, `suggest`, `remove`, `compact`) |
| `Gelisi/moonsearch/cmd/main` | Runnable bilingual English + Chinese search & RAG chunking CLI showcase |

## Roadmap (2026 MoonBit Hackathon)

- [x] **M1**: Bilingual CJK/EN `tokenizer` & Markdown/sentence `chunker` + unit tests
- [x] **M2**: Positional `inverted` index (BM25 / BM25F / TF-IDF, phrase, proximity, fuzzy, prefix, compaction) + facade & CI
- [ ] **M3**: Recursive-descent `query` DSL parser (`AND/OR/NOT`, `title:`, `"phrase"~N`, `prefix*`, `fuzzy~1`)
- [ ] **M4**: Pure MoonBit `vector` index (Cosine/L2/Dot/L1, SQ8 quantization, VP-Tree, HNSW-lite, deterministic offline hash embedder)
- [ ] **M5**: `hybrid` fusion & reranking (RRF, linear fusion, MMR diversity reranker, metadata filter DSL, faceted counts, match snippet highlighter)
- [ ] **M6**: `codec` binary snapshot serialization (Delta + Varint posting compression + CRC32 checksum + JSON interop)
- [ ] **M7**: Interactive zero-backend WASM browser offline search playground (`demo/`) + Recall@K/NDCG/latency benchmark suite + `mooncakes.io` release

## Quick Start

```bash
moon check
moon test
moon run cmd/main
```

## License

Apache-2.0
