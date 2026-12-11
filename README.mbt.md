# Gelisi/moonsearch

Pure MoonBit, zero-dependency embedded hybrid search & RAG retrieval engine targeting `wasm`, `wasm-gc`, and `js`.

- **Live Offline Browser Playground**: https://gelisi.github.io/moonsearch/
- **Repository**: https://github.com/Gelisi/moonsearch

## Subpackages

- **`Gelisi/moonsearch`** — Unified `SearchEngine` facade integrating full-text, synonyms, spellcheck (`did_you_mean`), Query DSL, vector search, hybrid fusion, MMR reranking, `retrieve_rag_context`, facets, highlighting, and MSCH v2 snapshot persistence.
- **`Gelisi/moonsearch/tokenizer`** — Bilingual CJK + English analyzer with Porter stemming, EN/ZH stopwords, CJK unigrams + sliding bigrams, exact character offsets, and bilingual `SynonymMap` query expansion.
- **`Gelisi/moonsearch/chunker`** — Markdown heading-hierarchy chunker (code-block safe for ```` ``` ```` and `~~~`) and EN/ZH sentence-boundary chunker with sliding overlap.
- **`Gelisi/moonsearch/inverted`** — Positional multi-field BM25F / TF-IDF inverted index with `explain()` per-term debugger, phrase/proximity slop, bounded Damerau-Levenshtein fuzzy matching, corpus spellcheck (`suggest_correction`), prefix autocomplete, soft delete, and compaction.
- **`Gelisi/moonsearch/query`** — Lexer, recursive-descent parser (`NOT` > `AND` > `OR`, field selectors, numeric & ISO-date ranges `[a TO b]` / `{a TO b}` / `>=` / `>` / `<=` / `<`, wildcards, phrase slop, fuzzy, boosts), AST formatter, and strict/lenient evaluator.
- **`Gelisi/moonsearch/vector`** — Cosine/Dot/L2/L1 metrics, SQ8 scalar quantization (8x payload compression + ADC), exact VP-Tree, deterministic K-Means++ IVF-Flat, HNSW-lite graph ANN, and offline bilingual `HashEmbedder`.
- **`Gelisi/moonsearch/hybrid`** — RRF / Linear / Z-Score fusion, NDCG@K, Maximal Marginal Relevance (MMR), parent-ordered budgeted `build_rag_context`, metadata `Filter` DSL, faceted counts, and overlapping-span-safe `<mark>` snippet highlighting.
- **`Gelisi/moonsearch/codec`** — LEB128 varint + Delta posting encode & verified decode (`decode_compressed_postings`), versioned `"MSCH"` v1/v2 binary snapshots (lossless `f64` or SQ8-compressed vectors) with IEEE 802.3 CRC32 verification, RFC 4648 Base64, and RFC 8259 JSON export/import.
- **`Gelisi/moonsearch/web`** — `foreign_library` exporting 17 JS ESM bindings powering the zero-backend offline browser playground (`demo/index.html`).

## Quick Example

```moonbit
let engine = @moonsearch.SearchEngine::new()
let _ = engine.add_markdown("guide", "# MoonSearch\n\n## RAG\nPure MoonBit hybrid search.", tags=["rag"])
let _ = engine.search_dsl("parent_doc:guide AND chunk_index:[0 TO 2]")
let _ = engine.retrieve_rag_context("大模型 hybrid search", synonyms=Some(@tokenizer.SynonymMap::default_tech()))
let b64 = engine.to_snapshot_base64(quantize_vectors=true)
```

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
