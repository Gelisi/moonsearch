# Gelisi/moonsearch

Pure MoonBit, zero-dependency embedded hybrid search & RAG retrieval engine targeting `wasm`, `wasm-gc`, and `js`.

## Subpackages

- **`Gelisi/moonsearch`** — Unified `SearchEngine` facade combining full-text, Query DSL, vector search, hybrid fusion, MMR diversity reranking, facets, highlighting, and snapshot persistence.
- **`Gelisi/moonsearch/tokenizer`** — Bilingual CJK + English analyzer with Porter stemming, EN/ZH stopwords, CJK unigrams + bigrams, and character offsets.
- **`Gelisi/moonsearch/chunker`** — Markdown heading-hierarchy chunker (code-block safe) and EN/ZH sentence-boundary chunker with overlap.
- **`Gelisi/moonsearch/inverted`** — Positional multi-field BM25F / TF-IDF inverted index with phrase/proximity search, bounded Damerau-Levenshtein fuzzy matching, prefix autocomplete, soft delete, and compaction.
- **`Gelisi/moonsearch/query`** — Lexer, recursive-descent parser (`NOT` > `AND` > `OR`, field selectors, wildcards, phrase slop, fuzzy, boosts), AST formatter, and strict/lenient evaluator.
- **`Gelisi/moonsearch/vector`** — Cosine/Dot/L2/L1 metrics, SQ8 scalar quantization (8x payload compression + ADC), exact VP-Tree, HNSW-lite graph ANN, and deterministic bilingual `HashEmbedder`.
- **`Gelisi/moonsearch/hybrid`** — RRF / Linear / Z-Score fusion, NDCG@K, Maximal Marginal Relevance (MMR), metadata `Filter` DSL, faceted counts, and overlapping-span-safe `<mark>` snippet highlighting.
- **`Gelisi/moonsearch/codec`** — LEB128 varint + Delta posting compression, versioned `"MSCH"` binary snapshots with IEEE 802.3 CRC32 verification, RFC 4648 Base64, and RFC 8259 JSON export/import.
- **`Gelisi/moonsearch/web`** — `foreign_library` JS ESM bindings powering the zero-backend offline browser playground (`demo/index.html`).

## Commands

```bash
moon check --deny-warn
moon test --target wasm
moon test --target wasm-gc
moon test --target js
moon run cmd/main --target wasm
moon run cmd/bench --target wasm
```

## License & Third-Party Notices

Licensed under the Apache License, Version 2.0 (see `LICENSE` and `demo/LICENSE`). The prebuilt browser bundle (`demo/moonsearch_web.js`) embeds compiled standard library code from `moonbitlang/core` (Copyright 2026 International Digital Economy Academy, Apache-2.0); complete upstream attributions are provided in `NOTICE` and `demo/NOTICE`.
