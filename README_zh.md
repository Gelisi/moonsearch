# MoonSearch（`Gelisi/moonsearch`）

[![CI](https://github.com/Gelisi/moonsearch/actions/workflows/ci.yml/badge.svg)](https://github.com/Gelisi/moonsearch/actions/workflows/ci.yml)
[![在线演示](https://img.shields.io/badge/%E5%9C%A8%E7%BA%BF%E6%BC%94%E7%A4%BA-GitHub%20Pages-6ea8fe)](https://gelisi.github.io/moonsearch/)
[![mooncakes.io](https://img.shields.io/badge/mooncakes.io-Gelisi%2Fmoonsearch-a78bfa)](https://mooncakes.io/docs/Gelisi/moonsearch)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-blue.svg)](LICENSE)

[English](README.md) | 简体中文 | [场景实践手册（Cookbook）](docs/COOKBOOK.md) | [验收准备清单](docs/ACCEPTANCE_CHECKLIST.md)

**纯 MoonBit、零外部依赖的嵌入式混合搜索引擎与 RAG 检索库**，编译目标原生覆盖 `wasm`、`wasm-gc` 与 `js`。

在本地检索中英文文档、为大模型生成带引用的上下文，并从快照恢复索引。下例需要 `moonc 1.0.0-rc3` 或更新版本。JS 和 MCP 示例还需要 Node.js 18 或更新版本。

```bash
git clone https://github.com/Gelisi/moonsearch.git
cd moonsearch
moon run cmd/main --target wasm
```

**[一键对比多来源引用](https://gelisi.github.io/moonsearch/#source-diversity) · [v1.2.0 / Mooncakes 0.11.0](docs/RELEASE_NOTES_v1.2.0.md)**。在内置 API 手册里搜索 `tokenizer`，预算为 900 字符。默认模式引用同一篇文档的 3 节，勾选 **Prefer multiple sources** 后，3 条引用来自 3 篇文档。在仓库根目录运行 `node benchmarks/source-diversity.mjs` 可复现独立对照样例。

**[Markdown 增量同步](docs/RELEASE_NOTES_v1.1.0.md)** 在两端已有同一份基础快照的前提下，修改一节、删除一节，只需传输变更内容。[100 节样本](benchmarks/markdown-delta.mjs)实测两份补丁共 1,196 字节，更新后的全量快照为 120,088 字节。打开[在线演示](https://gelisi.github.io/moonsearch/)的 **Index or update Markdown**，编辑后可撤销、重放并对比大小。多目录知识库同步见 [MCP 示例](examples/mcp-server/)。

[安装与完整示例](#快速上手) · [复现验收步骤](docs/ACCEPTANCE_CHECKLIST.md) · [核心子包](#核心子包一览)

---

## 浏览器离线交互演示（零后端）

所有分词、BM25F/BM25+、严格混合 Query DSL、时效衰减、向量检索、打分溯源、RAG 上下文组装与快照校验均由 MoonBit 编译产物在浏览器本地运行；新增的 **Multi-Query RAG & IR Eval Lab** 标签页还可一键对比 Single-Query 与 Multi-Query 的 NDCG@5 / MRR@5 提升，并组装带引用的多查询 RAG 上下文：

- **在线体验地址**：**https://gelisi.github.io/moonsearch/**
- **场景实践手册**：**[docs/COOKBOOK.md](docs/COOKBOOK.md)**（静态文档离线搜索、本地 AI Agent RAG、边缘量化向量检索与 IR 评测）
- **真实语义向量示例**：**[examples/transformers-js-rag/](examples/transformers-js-rag/)**（Transformers.js `all-MiniLM-L6-v2` / `bge-small-zh-v1.5` 384d/512d 向量 → MoonSearch HNSW/PQ8 + MSCH v3 快照）
- **MCP Server 示例**：**[examples/mcp-server/](examples/mcp-server/)**（零依赖 stdio MCP Server，暴露 `index_directory` / `search_hybrid_dsl` / `retrieve_rag_context_multi_query`）· **独立 CLI**：`cmd/cli`
- **本地启动预览**：
  ```bash
  # 可选：从 MoonBit 源码重新构建浏览器 JS ESM 产物（自动保留 Apache-2.0 与 moonbitlang/core 声明）
  bash scripts/build_demo.sh

  python3 -m http.server 8080 --directory demo
  # 浏览器访问 http://localhost:8080
  ```

---

## 核心子包一览

| 子包 | 职责 | 核心能力 |
|---|---|---|
| `Gelisi/moonsearch` | 统一门面 | `SearchEngine` 一站式整合全文/BM25+、自定义同义词注册（`register_synonym_group/rule`）、拼写纠错、范围 DSL、严格混合 DSL（`search_hybrid_dsl`）、时效衰减（`rerank_with_decay` / `decay~`）、预过滤向量召回、多查询扇出与混合重排、`retrieve_rag_context` / `retrieve_rag_context_dsl`、多分片 `merge()` 与快照持久化 |
| `Gelisi/moonsearch/tokenizer` | 双语文本分析 | ASCII 规范化、英文 Porter 词干提取、中英停用词过滤、CJK 单字+二元语法、`CjkDict` 双向最大匹配中文词典分词（`bilingual_dict()`）、字符偏移、中英 `SynonymMap` 同义词扩展 |
| `Gelisi/moonsearch/chunker` | RAG 文档分块 | Markdown 多级标题面包屑、代码块（```` ``` ```` 与 `~~~`）保护、中英文句界滑动重叠切分 |
| `Gelisi/moonsearch/inverted` | 位置倒排索引 | 多字段 BM25F / BM25+ / TF-IDF、**64 文档分块上界的 Block-Max WAND Top-K 剪枝**（`search_with_stats` 可观测剪枝统计，`search_exhaustive` 作为对拍基线）、`explain()` 逐词打分溯源、扁平数组 `PrefixTrie` 前缀补全加速、短语与邻近度（slop）、Damerau-Levenshtein 模糊检索、拼写纠错 `suggest_correction`、分片 `merge()`、软删除与索引压缩 |
| `Gelisi/moonsearch/query` | 类 Lucene 查询 DSL | 词法与递归下降解析器（`NOT > AND > OR`）、字段限定、数值与字典序/ISO 日期区间（`[a TO b]`、`{a TO b}`、`>=`、`>`、`<=`、`*`）、通配符、模糊、加权（`^`），支持严格报错与宽容模式 |
| `Gelisi/moonsearch/vector` | 纯 MoonBit 向量检索 | Cosine / Dot / L2 / L1 度量、SQ8 标量量化（8x 压缩 + ADC）、**PQ8 乘积量化**（子空间 K-Means++ 码本、16x–64x 载荷压缩、O(M) 查表 ADC）、**IVF-PQ8 残差联合索引**（`IvfPq8Index`：粗排倒排桶 + 桶内残差 ADC）、精确 VP-Tree、确定性 K-Means++ IVF-Flat、HNSW-lite 图索引（含 `merge()`、tombstone healing 与确定性 `compact()` 重建）、全索引原生 `search_filtered()` 预过滤检索、离线双语 `HashEmbedder` |
| `Gelisi/moonsearch/hybrid` | 混合重排、衰减与评测 | 二路及任意 N 路 RRF（`fuse_ranked_lists`）/ Linear / Z-Score 融合、**Exponential / Gaussian / Linear 数值与 ISO-8601 日期衰减**（`parse_iso_date_days`、`apply_decay`）、NDCG@K / MRR@K / P@K / R@K / MAP 指标、MMR 多样性重排、按父文档顺序组装的 `build_rag_context`、元数据 `Filter` DSL、分面统计、中英 `<mark>` 高亮摘要 |
| `Gelisi/moonsearch/codec` | 二进制快照与 JSON | LEB128 Varint + Delta 倒排编解码与完整性验证、`MSCH` v3 全量快照（向后兼容 v1/v2 解码）、**增量 MSCH v3 Delta 帧**（`encode_delta_snapshot` / `decode_delta_snapshot`、`frame_checksum`）、`MIVF` 零重聚类 IVF-Flat 快照、**`MPQ8` 零重训练 PQ8 快照**与 **`MIPQ` IVF-PQ8 残差快照**、IEEE 802.3 CRC32 防篡改校验、RFC 4648 Base64、零依赖 RFC 8259 JSON 导入导出 |
| `Gelisi/moonsearch/web` | JS/浏览器桥接 | `foreign_library` 导出 **33 个 `#export_name` ESM 接口**（含 `ms_search_decay_json`、严格 `hybrid_dsl`、多查询检索/RAG/评测 `ms_search_multi_query_json` / `ms_retrieve_rag_multi_query_json` / `ms_evaluate_batch_json`、外部 Transformers.js 向量写入/检索/PQ8 `ms_add_document_with_vector` / `ms_search_vector_json` / `ms_search_hybrid_vector_json` / `ms_search_vector_pq8_json`、自身 API 文档库切换与实时分词对比器），直接驱动 `demo/index.html` |

---

## 快速上手

### 1. 在已有的 MoonBit 项目中安装依赖（`mooncakes.io`）

```bash
moon add Gelisi/moonsearch@0.11.0
```

### 2. 在克隆的仓库中校验、测试与评测

```bash
moon check --deny-warn
moon test --target wasm
moon test --target wasm-gc
moon test --target js

moon run cmd/main --target wasm
moon run cmd/bench --target wasm
```

### 3. 在独立项目中运行

下例可用 mooncakes.io 已发布的 `0.11.0` 运行。将下面两个代码块分别保存到可执行包的 `moon.pkg` 和 `main.mbt`，在该目录运行 `moon run . --target wasm`。预期输出为 `guide#0`、`sources=2` 和 `added=1 reused=2 replayed=1`。Markdown 补丁与命令行用法见[实践手册](docs/COOKBOOK.md)。

```moonbit
import {
  "Gelisi/moonsearch",
}

pkgtype(kind: "executable")
```

```moonbit
///|
fn main {
  let engine = @moonsearch.SearchEngine::new()
  let md =
    #|# MoonSearch
    #|## Hybrid retrieval
    #|BM25F and HNSW support local search.
    #|## 中文检索
    #|离线检索与知识库分块。
  ignore(engine.add_markdown("guide", md, tags=["rag"]))
  let hits = engine.search_hybrid_dsl("parent_doc:guide AND BM25F").unwrap()
  println(hits[0].doc_id)
  let base = engine.to_snapshot_base64(quantize_vectors=true)
  let restored = @moonsearch.SearchEngine::from_snapshot_base64(base).unwrap()
  let (edit, delta) = engine.update_markdown_delta_base64(
    "guide", md + "\n## Patches\nIncremental sync.", tags=["rag"],
  )
  let replay = restored.apply_delta_snapshot_base64(delta).unwrap()
  restored.add_document("notes", "BM25F notes", "BM25F retrieval.")
  let ctx = restored.retrieve_rag_context("BM25F", limit=2, diverse_sources=true)
  let sources : Map[String, Bool] = Map([])
  for citation in ctx.citations {
    sources.set(citation.parent_doc, true)
  }
  println("sources=\{sources.length()}")
  println("added=\{edit.added} reused=\{edit.unchanged} replayed=\{replay.added}")
}
```

---

## 可复现基准评测结果

2026 年 12 月 30 日使用 `moonc v1.0.0-rc3+59b6157b9` 运行 `moon run cmd/bench --target wasm`。数据仅反映内置样本，耗时会随机器负载变化。

- **向量索引、量化压缩与 5% 高选择性预过滤（20 次查询）**：
  - **VP-Tree（`N=500, D=16`, L2 / Cosine, `K=10`）**：精确 `Recall@10 = 1.000`，三角不等式剪枝率 **72.1%（L2） / 83.4%（Cosine）**
  - **IVF-Flat（`N=500, D=16`, 12 聚类, `nprobe = 3`, `K=10`）**：`Recall@10 = 1.000`，仅扫描 **25.0%** 向量（75.0% 剪枝）
  - **SQ8 ADC（`N=500, D=16`, Cosine, `K=10`）**：`Recall@10 = 0.935`，向量载荷 **8.0x 压缩**
  - **PQ8 乘积量化（`N=500, D=32`, Cosine, `ksub=32`, `K=10`）**：
    - `M=16`：`Recall@10 = 0.635`，自检 `self@1 = 20/20`，向量载荷 **16.0x 压缩**，`MPQ8` 总快照 `20,125` B（相对原始 `f64` 缩小 **6.36x**）
    - `M=8`：`Recall@10 = 0.495`，自检 `self@1 = 19/20`，向量载荷 **32.0x 压缩**，`MPQ8` 总快照 **`16,117` B**（相对原始 `128,000` B `f64` 缩小 **7.94x**，零重训练位精确恢复 `exact_restore=true`）
  - **5% 选择性过滤对比（`K=5`）**：朴素后过滤（top-20）`Recall@5 = 0.000` → **原生预过滤 HNSW / VP-Tree / IVF-Flat 全部达到 `Recall@5 = 1.000`**
- **双语与跨语种 RAG 排序（NDCG@5 / MRR@5 / MAP@5 / 多样性）**：
  - 纯 BM25F / BM25+ `0.811` → 纯 HNSW `0.795` → Hybrid RRF `0.835` → **Hybrid RRF + 中英同义词 `NDCG@5 = 0.985`、`MRR@5 = 1.000`、`MAP@5 = 0.979`**（相对纯 BM25F 提升 **+17.5 个百分点**）
  - 开启 MMR（`λ = 0.6`）后，结果对间多样性从 `0.570` 提升至 **`0.620`**（**+8.8%**），该样本的 NDCG@5 从 `0.985` 降至 `0.894`。
- **分词降噪、Trie 剪枝与时效衰减**：
  - **`CjkDict` 双向最大匹配**：中文技术句词元数由 1+2-gram 的 `64` 降至 **`9`**（**降低 85.9% 跨词噪声**）
  - **`PrefixTrie` 前缀剪枝**：在 269 词表上跨 5 个中英前缀平均仅访问 **`5.4` 个节点**（剪枝 **98.0%**）
  - **Block-Max WAND Top-K 剪枝**（10,000 文档合成语料，`K = 10`，10 条混合查询）：Top-K 结果与穷举基线完全一致（`max_score_err = 0`），本次 WASM 实测中位数加速 **8.92 倍**，P99 加速 **3.83 倍**（见 `cmd/bench` 第 10 项）
  - **ISO-8601 时效衰减与严格混合 DSL**：365 天半衰期指数衰减将 `2026-12-01` 文档（`doc_3`）提升至 `#1`；`strict_dsl=true` 精确过滤所有不满足区间或被排除的向量文档（返回 `3/4`，`top1=doc_3`）
- **二进制持久化（`MSCH v3` & `MIVF` & `MPQ8` & `MIPQ`）**：
  - **`MSCH v3`**（40 篇 × 128D）：倒排压缩 **`3.42x`**；SQ8 模式下总快照从 `56,900` B 降至 **`23,108` B**（缩小 **`2.46x`**）；增量 Delta 帧仅编码新增文档 + 软删 ID 集合 + 可选向量 + CRC32，并通过 `frame_checksum` 绑定前序快照/帧（同时向后兼容 v1/v2 解码）
- **可复现中文技术文档检索基准（`benchmarks/`）**：
  - 确定性 12 文档 × 10 条分级相关性查询套件，运行 `moon run benchmarks --target wasm` 输出 NDCG@10 / MRR@10 / MAP@10 / P@10 / R@10 与 P50/P99 延迟；实测 Hybrid RRF NDCG@10 = **0.9842**、Recall@10 = **1.0**，MSCH v3 快照 **21,410 B**（gzip **12,352 B**）/ SQ8 **17,058 B**（gzip **9,992 B**）；另提供 BEIR 格式 `corpus.jsonl`/`queries.jsonl`/`qrels.tsv` 解析器与 `benchmarks/beir` 运行器（含 fixtures 样例）、`benchmarks/export-dataset` + `benchmarks/dataset.json` 以及 `benchmarks/compare.mjs` 跨引擎对比脚本（MiniSearch / Orama / FlexSearch / Lunr，支持 `--self-test`），详见 [benchmarks/README.md](benchmarks/README.md)，配套 8 个自动化测试。
  - **热路径微优化（`v0.7.0`）**：PQ8 ADC 候选循环按度量一次性分支并复用 `pq_adc_sum`，消除逐候选 metric match 与重复查表；RRF 排名登记避免重复 Map 探测；`HashEmbedder` 直接流式哈希 `T:`/`G:` 特征，消除临时字符串与 padded 数组；Tokenizer 用 `String::from_array` 构建 CJK bigram 并预分配 `terms()` 输出，由 `vector/pq_adc_test.mbt`、`hybrid/fusion_opt_test.mbt`、`vector/embedder_opt_test.mbt`、`tokenizer/terms_opt_test.mbt` 5 个对拍测试覆盖。
  - **`MIVF` 零重聚类 IVF-Flat 快照**（500 × 16D, 12 质心）：SQ8 模式下从 `69,965` B 降至 **`14,221` B**（缩小 **`4.92x`**）
  - **`MPQ8` 零重训练 PQ8 快照**（500 × 32D, `M=8`）：含码本、文档 ID、压缩码与 CRC32 仅 **`16,117` B**（相对原始 `f64` 缩小 **`7.94x`**）
- **公共 API 契约审校**：`docs/API_CONTRACT.txt` 固化 9 个核心子包共 **390 行**公共 API，`moon run cmd/api-audit --target wasm` 自动检测删除/破坏性变更并接入 CI（3 个单元测试覆盖）。
- **测试覆盖**：**`355/355` 项测试**在 `wasm` / `wasm-gc` / `js` 三端全部通过，`moon check --deny-warn` 零警告。 调试版和发布版均通过。WASM 测试覆盖库代码 7,806 个插桩点中的 7,087 个（90.79%，含 web，排除命令行和基准目录）。运行 `bash scripts/coverage.sh` 可在 `_build/coverage/html/` 查看报告。

---

## 开源许可证与第三方声明

本项目采用 **Apache License 2.0** 开源，完整许可证文本见 [LICENSE](LICENSE)（`demo/` 目录同步附带 [demo/LICENSE](demo/LICENSE)）。

预构建浏览器 ES 模块产物 `demo/moonsearch_web.js` 包含由 MoonBit 编译器静态链接的 [`moonbitlang/core`](https://github.com/moonbitlang/core) 运行时与标准库代码（Copyright 2026 International Digital Economy Academy, Apache-2.0）。全部依据 Apache-2.0 第 4(d) 条所需的上游归属与第三方声明均完整收录于 [NOTICE](NOTICE) 与 [demo/NOTICE](demo/NOTICE)。
