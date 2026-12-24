# MoonSearch v1.0.0 Release Notes

MoonSearch (`Gelisi/moonsearch`) reaches **v1.0.0** with a frozen, audited public API and a complete local retrieval / RAG stack implemented in pure MoonBit with zero runtime dependencies.

## Highlights

- **Kernel completeness**: BM25F/BM25+ with 64-posting Block-Max WAND Top-K pruning, Lucene-style Query DSL + strict hybrid DSL, HNSW/VP-Tree/IVF-Flat/SQ8/PQ8/IVF-PQ8 vector indexes, RRF/Linear/Z-Score fusion, recency decay, MMR, facets, highlighting, IR metrics, and budgeted cited RAG context assembly.
- **Persistence**: CRC32-verified MSCH v3 snapshots (v1/v2 compatible), incremental delta frames, MIVF, MPQ8, and MIPQ formats; Base64 and JSON interop.
- **Real semantic vectors**: 27 browser ESM exports including external vector ingestion/search and a Transformers.js 384d/512d RAG example.
- **Ecosystem tools**: standalone `cmd/cli`, zero-dependency MCP stdio server, root `@gelisi/moonsearch` npm package manifest with TypeScript types.
- **Reproducible engineering**: deterministic Chinese technical benchmark (`zh_tech_12`), BEIR-format loader/runner, raw+gzip size reporting, cross-engine comparator, and API contract audit in CI.
- **Quality**: 331 tests passing on `wasm`, `wasm-gc`, and `js`; `moon check --deny-warn` clean; 378 public API lines locked in `docs/API_CONTRACT.txt`.

## Verification

```bash
moon check --deny-warn
moon test --target wasm
moon test --target wasm-gc
moon test --target js
moon run cmd/bench --target js
moon run benchmarks --target wasm
moon run cmd/api-audit --target wasm
```

## Publish Checklist (requires credentials)

```bash
moon login && moon publish
# npm publish (after login to npm with access to @gelisi scope)
# Create GitHub Release v1.0.0 with this note
```
