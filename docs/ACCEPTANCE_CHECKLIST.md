# 验收准备清单（Acceptance Checklist）

面向 2026 年 12 月月度比赛验收（仓库快照时间：2026-12-31 23:59）。

| # | 验收要求 | 项目对应证据 |
|---|---|---|
| 1 | 项目以 MoonBit 为主要实现语言，moonc 版本不低于 `1.0.0-rc3` | 9 个核心子包及全部 CLI / 示例均为纯 MoonBit 实现；CI 通过官方安装脚本使用最新工具链并执行 `moon version --all`；本地开发验证在 `moonc v1.0.0-rc2+` 完成 |
| 2 | GitHub 仓库公开可访问，提交记录清晰 | 仓库 `https://github.com/Gelisi/moonsearch`；提交按 `feat:` / `perf:` / `bench:` / `ci:` / `release:` 语义化拆分（`v0.5.1` → `v1.0.0`） |
| 3 | 源代码结构清晰，能完成声明的核心功能 | 9 个核心子包：`tokenizer` / `chunker` / `inverted` / `query` / `vector` / `hybrid` / `codec` / `web` + 根 facade `SearchEngine`；详见 README Architecture 与各子包 `.mbti` |
| 4 | 提供 README，说明目标、安装、使用方法、示例并可复现 | [README.md](../README.md)、[README_zh.md](../README_zh.md)、[docs/COOKBOOK.md](COOKBOOK.md)、`scripts/` 与 `benchmarks/`；安装 `moon add Gelisi/moonsearch` |
| 5 | 使用持续集成工具覆盖检查、构建、测试流程 | [.github/workflows/ci.yml](../.github/workflows/ci.yml)：`moon check --deny-warn`、`moon test` × `wasm` / `wasm-gc` / `js`、API 契约审计、CLI smoke、MCP smoke、benchmark、BEIR fixture、`moon build --target js --release web` |
| 6 | 提供至少一个可运行示例或最小使用样例 | `cmd/main`（最小全功能 showcase）、[examples/transformers-js-rag/](../examples/transformers-js-rag/)（Transformers.js 384d/512d 真实向量 + HNSW/PQ8）、[examples/mcp-server/](../examples/mcp-server/)（MCP stdio server）、`cmd/cli` |
| 7 | 提供完整测试，覆盖核心功能路径 | **331/331 tests passing** on `wasm` / `wasm-gc` / `js`，覆盖分词、Chunker、BM25F/WAND、Query DSL、向量索引/PQ8/IVF-PQ8、HNSW healing、融合/衰减/MMR、RAG 上下文、MSCH v3/MIVF/MPQ8/MIPQ 编解码与损坏校验、Web Bridge、CLI、benchmark、BEIR、API 契约 |
| 8 | 发布到 mooncakes.io | 已发布 **`Gelisi/moonsearch@0.9.0`**（mooncakes 目前限制发布 major > 0，因此以 0.9.0 发布完整功能）；包页面：`https://mooncakes.io/docs/Gelisi/moonsearch` |
| 9 | 采用 OSI 认可的开源许可证 | Apache License 2.0（根目录 [LICENSE](../LICENSE)、[NOTICE](../NOTICE)、`demo/LICENSE`、`demo/NOTICE` 完整保留 `moonbitlang/core` 等上游声明） |

## 一键本地复现命令

```bash
moon check --deny-warn
moon run cmd/api-audit --target wasm
moon test --target wasm
moon test --target wasm-gc
moon test --target js
moon run cmd/main --target wasm
moon run cmd/bench --target js
moon run benchmarks --target wasm
moon run benchmarks/beir --target wasm -- \
  benchmarks/fixtures/sample_corpus.jsonl \
  benchmarks/fixtures/sample_queries.jsonl \
  benchmarks/fixtures/sample_qrels.tsv 5
moon build --target js --release web
```

## 浏览器示例与离线 Playground

```bash
bash scripts/build_demo.sh
python3 -m http.server 8080 --directory demo
# 打开 http://localhost:8080
```

真实语义向量示例：`python3 -m http.server 8080` 后打开 `http://localhost:8080/examples/transformers-js-rag/`。
