# MoonSearch Reproducible Retrieval Benchmark (`zh_tech_12`)

A deterministic, zero-network benchmark suite for MoonSearch's retrieval stack:

- **Dataset**: 12 Chinese/English technical documents covering MSCH/Delta snapshots, Block-Max WAND, IVF-PQ8/MIPQ, HNSW healing, Query DSL, Markdown RAG chunking, Hybrid RRF/MMR, Transformers.js vectors, CjkDict, MCP/CLI, SQ8 and IR metrics.
- **Queries**: 10 graded relevance queries (3-level / 1-level relevance judgments) defined in source.
- **Metrics**: macro-averaged `NDCG@10`, `MRR@10`, `MAP@10`, `Precision@10`, `Recall@10`, plus P50 / P99 per-query latency measured with `@corebench.monotonic_clock`.
- **Reproducibility**: dataset, hash embedder, and K-Means++ seeds are deterministic. Only latency numbers vary with host load.

## Run

```bash
moon run benchmarks --target wasm
# or
moon run benchmarks --target js
```

The benchmark logic lives in the library package [`benchmarks/lib/`](lib/) so its dataset integrity, percentile calculation, retrieval quality floors, BEIR parsers, and gzip size helper are covered by `moon test` (7 tests).

## BEIR-format Dataset Runner

[`benchmarks/beir/`](beir/) reads standard BEIR `corpus.jsonl`, `queries.jsonl`, and `qrels.tsv` files (the parsers support `_id`/`id`, `text`/`query`, extra metadata fields, optional qrels header, and return structured errors on malformed input) and prints a NDCG@K / MRR@K / MAP@K / P@K / R@K table for BM25F, BM25+, Hybrid RRF, and Hybrid RRF + Synonyms:

```bash
moon run benchmarks/beir --target wasm -- \
  benchmarks/fixtures/sample_corpus.jsonl \
  benchmarks/fixtures/sample_queries.jsonl \
  benchmarks/fixtures/sample_qrels.tsv 5
```

The fixture run indexes 4 docs / 3 judged queries and measures Hybrid RRF `NDCG@5 = 1.0`; point the three paths at any BEIR SciFact / NFCorpus slice to evaluate it locally.

## Measured Results (local WASM target)

```text
Dataset: 12 docs | 10 graded queries | K=10 | vector_dim=64 | deterministic dataset & hash embedder
Index build: 39.99 ms | docs=12 vectors=12 vocab=804
Snapshot sizes: MSCH v3 lossless=21410 B (20.91 KB, gzip=12352 B) | SQ8=17058 B (16.66 KB, gzip=9992 B)
```

| Configuration | NDCG@10 | MRR@10 | MAP@10 | P@10 | R@10 | P50 (μs)* | P99 (μs)* |
|---|---:|---:|---:|---:|---:|---:|---:|
| BM25F | 0.9739 | 1.0000 | 0.9125 | 0.1600 | 0.9500 | 193.9 | 251.3 |
| BM25+ | 0.9744 | 1.0000 | 0.9143 | 0.1600 | 0.9500 | 155.7 | 214.1 |
| Hybrid RRF | **0.9842** | 1.0000 | **0.9283** | 0.1700 | **1.0000** | 436.7 | 504.8 |
| Hybrid RRF + Synonyms | 0.9829 | 1.0000 | 0.9233 | 0.1700 | **1.0000** | 668.2 | 895.7 |
| Hybrid RRF + Syn + MMR(0.6) | 0.9687 | 1.0000 | 0.8600 | 0.1700 | **1.0000** | 822.7 | 1703.2 |

\* Latency from a local WASM run in this session; re-run on your machine for up-to-date numbers. Quality metrics are deterministic.

## Notes & Next Steps

This suite currently provides a self-contained, continuously tested Chinese technical documentation slice, a BEIR-format JSONL/TSV loader + runner with fixtures, raw + gzip snapshot size reporting (via pure MoonBit core gzip), and MoonSearch-side metrics.

## Cross-Engine Comparison (`compare.mjs`)

`benchmarks/compare.mjs` evaluates MoonSearch (`demo/moonsearch_web.js`) together with MiniSearch, Orama, FlexSearch, and Lunr on the same exported `dataset.json` (12 docs, 10 graded queries), reporting build time, P50/P99 latency, NDCG@10 / MRR@10 / Recall@10, and raw/gzip bundle size.

```bash
# Keep dataset.json in sync with the MoonBit benchmark source of truth
moon run benchmarks/export-dataset --target wasm > benchmarks/dataset.json

# MoonSearch-only self-test (no npm dependencies required; used in CI)
node benchmarks/compare.mjs --self-test

# Full comparison (installs the four competitor engines under benchmarks/node_modules)
cd benchmarks && npm install && node compare.mjs
```

Missing competitor packages are reported as `n/a` instead of aborting the run, so the script stays usable offline.

## Incremental Markdown replication

Run `node benchmarks/markdown-delta.mjs` from the repository root. This test uses the shipped ES module with no npm dependencies. It edits one of 100 bilingual sections, deletes another and checks ordered replay against the writer. With an existing shared base, the two binary frames total 1,196 bytes versus 120,088 bytes for the new full snapshot. The [release notes](../docs/RELEASE_NOTES_v1.1.0.md) describe the checkpoint assumptions. Results depend on section positions, text length and embedding dimensions.
