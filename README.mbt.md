# Gelisi/moonsearch

Pure MoonBit, zero-dependency embedded hybrid search & RAG retrieval engine targeting `wasm`, `wasm-gc`, and `js`.

- **Live Offline Browser Playground**: https://gelisi.github.io/moonsearch/
- **Usage Cookbook**: https://github.com/Gelisi/moonsearch/blob/main/docs/COOKBOOK.md
- **Examples**: `examples/transformers-js-rag/` (Transformers.js 384d/512d vectors → HNSW/PQ8), `examples/mcp-server/` (zero-dependency MCP stdio server)
- **CLI**: `moon run cmd/cli --target wasm -- index docs docs.b64 --sq8`
- **Repository**: https://github.com/Gelisi/moonsearch

## Subpackages

- **`Gelisi/moonsearch`** — Unified `SearchEngine` facade integrating full-text (BM25F/BM25+/TF-IDF + Block-Max WAND), custom `register_synonym_group/rule`, spellcheck (`did_you_mean`), Query DSL, strict/lenient hybrid Query DSL (`search_hybrid_dsl`, `strict_dsl~`), numeric & ISO-8601 recency decay (`rerank_with_decay`, `decay~`), pre-filtered vector search (`search_vector_filtered` / `search_semantic_filtered`), hybrid & multi-query RRF (`search_multi_query`), MMR reranking, `retrieve_rag_context` / `retrieve_rag_context_dsl`, multi-shard `merge()`, facets, highlighting, and MSCH v3 snapshot + incremental delta persistence (`to_snapshot_bytes`, `to_delta_snapshot_bytes`, `apply_delta_snapshot_bytes`, `apply_delta_snapshots_bytes`).
- **`Gelisi/moonsearch/tokenizer`** — Bilingual CJK + English analyzer with Porter stemming, EN/ZH stopwords, CJK unigrams + sliding bigrams, `CjkDict` FMM/BMM/Bidirectional Chinese word segmenter (`TokenizerConfig::bilingual_dict()`), exact character offsets, and bilingual `SynonymMap` query expansion.
- **`Gelisi/moonsearch/chunker`** — Markdown heading-hierarchy chunker (code-block safe for ```` ``` ```` and `~~~`) and EN/ZH sentence-boundary chunker with sliding overlap.
- **`Gelisi/moonsearch/inverted`** — Positional multi-field BM25F / BM25+ / TF-IDF inverted index with exact **Block-Max WAND Top-K pruning** (`search_with_stats`, 64-posting block upper bounds, `search_exhaustive` oracle), `explain()` per-term debugger, arena `PrefixTrie` autocomplete, phrase/proximity slop, bounded Damerau-Levenshtein fuzzy matching, corpus spellcheck (`suggest_correction`), multi-shard `merge()`, soft delete, and compaction.
- **`Gelisi/moonsearch/query`** — Lexer, recursive-descent parser (`NOT` > `AND` > `OR`, field selectors, numeric & lexicographic/ISO-date ranges `[a TO b]` / `{a TO b}` / `>=` / `>` / `<=` / `<`, wildcards, phrase slop, fuzzy, boosts), AST formatter, and strict/lenient evaluator.
- **`Gelisi/moonsearch/vector`** — Cosine/Dot/L2/L1 metrics, SQ8 scalar quantization (8x payload compression + ADC), **PQ8 Product Quantization** (16x–64x payload compression, K-Means++ subspace codebooks, O(M) ADC lookup tables), **IVF-PQ8 residual joint index** (`IvfPq8Index`: coarse inverted buckets + residual ADC), exact VP-Tree, deterministic K-Means++ IVF-Flat, HNSW-lite graph ANN (with `merge()`, tombstone healing, and deterministic `compact()` rebuild), native `search_filtered()` across all indexes, and offline bilingual `HashEmbedder`.
- **`Gelisi/moonsearch/hybrid`** — 2-way & N-way RRF (`fuse_ranked_lists`) / Linear / Z-Score fusion, **Exponential/Gaussian/Linear numeric & ISO-8601 date decay** (`parse_iso_date_days`, `apply_decay`), NDCG@K / MRR@K / P@K / R@K / MAP metrics, Maximal Marginal Relevance (MMR), parent-ordered budgeted `build_rag_context`, metadata `Filter` DSL, faceted counts, and overlapping-span-safe `<mark>` snippet highlighting.
- **`Gelisi/moonsearch/codec`** — LEB128 varint + Delta posting encode & verified decode (`decode_compressed_postings`), versioned `"MSCH"` v3 full snapshots (backward-compatible v1/v2 decode), **incremental MSCH v3 delta frames** (`encode_delta_snapshot` / `decode_delta_snapshot`, `frame_checksum`), `"MIVF"` zero-reclustering IVF-Flat snapshots, **`"MPQ8"` zero-retraining PQ8 snapshots**, & **`"MIPQ"` IVF-PQ8 residual snapshots** with IEEE 802.3 CRC32 verification, RFC 4648 Base64, and RFC 8259 JSON export/import.
- **`Gelisi/moonsearch/web`** — `foreign_library` exporting 33 JS ESM bindings (including `ms_search_decay_json`, strict `hybrid_dsl`, multi-query search/RAG/evaluation (`ms_search_multi_query_json`, `ms_retrieve_rag_multi_query_json`, `ms_evaluate_batch_json`), external Transformers.js vector ingestion and HNSW/PQ8 search (`ms_add_document_with_vector`, `ms_search_vector_json`, `ms_search_hybrid_vector_json`, `ms_search_vector_pq8_json`), self-indexed API docs switcher, and live CJK tokenizer inspector) powering the zero-backend offline browser playground (`demo/index.html`).

## Multi-source RAG in 0.11.0

Run `moon add Gelisi/moonsearch@0.11.0` inside a MoonBit module. Pass `diverse_sources=true` to `retrieve_rag_context`, `retrieve_rag_context_dsl`, or `retrieve_rag_context_multi_query` to take one fitting passage per source each round. The default remains off. [Try the API handbook example](https://gelisi.github.io/moonsearch/#source-diversity).

## Incremental Markdown updates in 0.10.0

Use `update_markdown` for per-position counts. Use `update_markdown_delta_bytes` or `update_markdown_delta_base64` to update and emit a patch in one operation. Start replicas from the same full snapshot and replay every frame in order. Pass empty Markdown to delete a source. See the [1.1.0 guide](https://github.com/Gelisi/moonsearch/blob/v1.1.0/docs/RELEASE_NOTES_v1.1.0.md) for the CLI and browser examples.

## Quick Example

```mbt check
///|
test "retrieve a Markdown section and replay a delta against the same SQ8 snapshot" {
  let engine = @moonsearch.SearchEngine::new()
  ignore(
    engine.add_markdown(
      "guide", "# Hybrid\nBM25F and HNSW.\n# 中文\n离线检索。",
    ),
  )
  let hits = engine.search_hybrid_dsl("parent_doc:guide AND BM25F").unwrap()
  assert_eq(hits[0].doc_id, "guide#0")
  let base = engine.to_snapshot_base64(quantize_vectors=true)
  let restored = @moonsearch.SearchEngine::from_snapshot_base64(base).unwrap()
  let (edit, delta) = engine.update_markdown_delta_base64(
    "guide", "# Hybrid\nBM25F and HNSW.",
  )
  assert_eq(edit.unchanged, 1)
  assert_eq(edit.removed, 1)
  assert_eq(restored.apply_delta_snapshot_base64(delta).unwrap().deleted, 1)
  assert_eq(restored.all_doc_ids(), ["guide#0"])
}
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
