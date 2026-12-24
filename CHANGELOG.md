# Changelog

## v1.0.0 — 2026-12-22

First stable API release. All core retrieval, persistence, tooling, benchmark, and API-freeze work is complete locally; publication to mooncakes.io / npm / GitHub Releases requires the maintainer's registry credentials.

### Retrieval Kernel
- **BM25 Block-Max WAND Top-K pruning** (`inverted/wand.mbt`): 64-posting block upper bounds, single-term block skipping, two-term WAND, multi-term Block-Max WAND, galloping seek, `search_with_stats`, `search_exhaustive` oracle, and automatic fallback for small/large limits.
- **IVF-PQ8 residual joint index** (`vector/ivf_pq.mbt`): coarse IVF buckets + residual PQ8 ADC with `search`, `search_with_stats`, `search_filtered`, incremental `add`, and `compression_ratio`.
- **MIPQ codec** (`codec/ivf_pq_codec.mbt`): CRC32-verified IVF-PQ8 snapshot with zero retraining/reclustering.
- **HNSW tombstone healing**: deletion rewires live neighbors, cleans stale edges, reselects entry points, and supports deterministic `compact()` plus `tombstone_count()`.

### Persistence
- **MSCH v3** full snapshots with backward-compatible v1/v2 decode.
- **Incremental MSCH v3 delta frames** (`codec/delta_snapshot.mbt`): upserted documents + soft-delete IDs + optional vectors + CRC32, bound to the preceding snapshot/frame via `frame_checksum`, with `SearchEngine::to_delta_snapshot_bytes/base64`, `apply_delta_snapshot_bytes/base64`, and `apply_delta_snapshots_bytes`.

### Browser Bridge & Examples
- 4 new ESM exports (27 total) for external real embeddings: `ms_add_document_with_vector`, `ms_search_vector_json`, `ms_search_hybrid_vector_json`, `ms_search_vector_pq8_json`.
- `examples/transformers-js-rag/`: Transformers.js `all-MiniLM-L6-v2` (384d) / `bge-small-zh-v1.5` (512d) → HNSW / Hybrid RRF / PQ8 / MSCH v3 snapshot demo.
- `examples/mcp-server/`: zero-dependency MCP stdio server exposing `index_directory`, `search_hybrid_dsl`, and `retrieve_rag_context_multi_query`.

### Tooling & Benchmarks
- Standalone `cmd/cli` (index directory → MSCH v3 snapshot, search, rag, multi-rag, info) with helper unit tests and `scripts/test_cli.sh` smoke test.
- Deterministic `zh_tech_12` benchmark suite (`benchmarks/`), BEIR JSONL/TSV loader + runner with fixtures, raw + gzip snapshot sizes, dataset JSON export, and cross-engine `compare.mjs` (MiniSearch / Orama / FlexSearch / Lunr optional dependencies).
- `cmd/api-audit` + `docs/API_CONTRACT.txt` locking 378 public API lines across the 9 core packages.

### Hot-Path Optimizations
- Metric-specialized PQ8 ADC candidate loop (`pq_adc_sum`), duplicate-map-probe removal in RRF rank bookkeeping, allocation-free `HashEmbedder` feature hashing, `String::from_array` CJK bigrams, and preallocated `Tokenizer::terms` output — covered by bit-compatible parity tests.

### Verification
- `moon check --deny-warn`: 0 warnings / 0 errors
- `moon test --target wasm`: 331/331 passed
- `moon test --target wasm-gc`: 331/331 passed
- `moon test --target js`: 331/331 passed
- `moon run cmd/bench --target js` and `moon run benchmarks --target wasm/js` pass.

## v0.5.2 — 2026-12-14
- Browser Playground Multi-Query RAG & IR Eval Lab; 3 new ESM exports; 305 tests.

## v0.5.1 — 2026-12-11
- Batch IR evaluation (`EvalCase` / `EvalReport` / `evaluate_batch`), engine multi-query RAG, cookbook; 291 tests.

## v0.5.0 — 2026-12-08
- PQ8/MIVF/MPQ8 persistence, VP-Tree, IVF-Flat, decay/MMR metrics, cookbook & benchmark suite; 286 tests.
