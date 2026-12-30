# Changelog

## [v1.2.0](docs/RELEASE_NOTES_v1.2.0.md) — 2026-12-30

Mooncakes version `0.11.0`.

- Fail CLI calls with malformed DSL or missing required arguments. Valid empty searches still succeed.
- Test debug and release builds on Linux, macOS and Windows. Report coverage, verify the embedded core notice, and run both README examples against the packaged zip.

- Add optional source diversity to single, DSL and multi-query RAG. Use `diverse_sources=true`, the CLI flag `--diverse`, or **Prefer multiple sources** in the [playground](https://gelisi.github.io/moonsearch/#source-diversity). The MCP example accepts the same boolean setting.
- Keep prompt text within Unicode character budgets even when a citation header is too long. Preserve full titles and IDs in structured citations.
- Cache maximum cosine similarities during MMR selection. Each candidate is compared only with the most recent selection each round.
- Check source coverage for both single and multi-query JS retrieval in CI.

## [v1.1.0](docs/RELEASE_NOTES_v1.1.0.md) — 2026-12-29

Mooncakes version `0.10.0`.

- Generate a per-section change report and an MSCH v3 patch in one Markdown update. Chain replay validates all frames before committing changes.
- The CLI supports `patch` and `apply`, and enforces strict query matches. The browser supports single-edit undo and replay.
- Markdown updates reuse unchanged sections and remove obsolete chunks from both indexes. Use `remove_markdown` to remove a whole source.
- The JS bridge adds `ms_index_markdown` for batch writes and `ms_remove_markdown` for deletion. The playground supports updating and deleting sources.
- MCP directory sync with `reset: false` detects edits, tag changes and deletions while keeping different roots separate. Incomplete scans preserve unseen files.
- CI checks the compiler version, formatting and runnable English and Chinese README examples. The comparison benchmark now validates bundle byte counts.

## v1.0.0 — 2026-12-22

First stable GitHub API release. The corresponding mooncakes.io package is `Gelisi/moonsearch@0.9.0`.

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
