# MoonSearch v1.2.0 · Multi-source RAG and release checks

This GitHub tag corresponds to [Gelisi/moonsearch 0.11.0 on Mooncakes](https://mooncakes.io/docs/Gelisi/moonsearch). From an existing MoonBit module, run `moon add Gelisi/moonsearch@0.11.0`. The [English](../README.md#quick-start) and [Chinese](../README_zh.md#快速上手) quick starts both print `sources=2` and verify patch replay.

## Changes since v1.1.0

- Single-query, DSL and multi-query RAG accept `diverse_sources=true`. Each round takes one fitting passage per source. The default still groups by parent. The original shortlist admits semantic results. Additional candidates require a lexical match in at least one query.
- Very small character budgets keep the first passage within the limit, even with an oversized title or ID. Structured citations retain full provenance. MMR reuses prior maximum similarities.
- The CLI accepts `rag --diverse` and `multi-rag --diverse`. Invalid DSL and missing arguments now return a nonzero exit status. A valid search with no matches succeeds with empty output.
- The [MCP example](../examples/mcp-server/) accepts a boolean `diverse_sources`. The two new JS bindings are `ms_retrieve_rag_context_diverse_json` and `ms_retrieve_rag_multi_query_diverse_json`. Existing JS signatures and MSCH v3 files are unchanged.

[Open the comparison](https://gelisi.github.io/moonsearch/#source-diversity) and toggle **Prefer multiple sources**. With the API handbook and a 900-character budget, three citations cover one source by default and three with the option enabled. This example measures source coverage. Relevance depends on the query and corpus.

## Reproduce the checks

Run these commands from a clean checkout of this tag with MoonBit rc3 or later, Node.js 18+, Python 3 and Bash.

```bash
bash scripts/check_toolchain.sh
python3 scripts/check_notices.py
python3 scripts/test_package.py
bash scripts/coverage.sh
bash scripts/test_cli.sh
node examples/mcp-server/test.mjs
node benchmarks/source-diversity.mjs
```

The package check builds a zip, opens it in a temporary MoonBit workspace, checks its source and license files against the checkout and runs both quick starts on WASM, WASM-GC and JS. Use `python3 scripts/test_package.py --registry` on this tag to repeat the check with the published package. CI runs both debug and release tests on Linux, macOS and Windows, and uploads an HTML coverage report.

[Acceptance checklist](ACCEPTANCE_CHECKLIST.md) · [Benchmarks](../benchmarks/README.md) · [Cookbook](COOKBOOK.md)
