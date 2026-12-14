# MoonSearch（`Gelisi/moonsearch`）

[![CI](https://github.com/Gelisi/moonsearch/actions/workflows/ci.yml/badge.svg)](https://github.com/Gelisi/moonsearch/actions/workflows/ci.yml)
[![在线演示](https://img.shields.io/badge/%E5%9C%A8%E7%BA%BF%E6%BC%94%E7%A4%BA-GitHub%20Pages-6ea8fe)](https://gelisi.github.io/moonsearch/)
[![mooncakes.io](https://img.shields.io/badge/mooncakes.io-Gelisi%2Fmoonsearch-a78bfa)](https://mooncakes.io/docs/Gelisi/moonsearch)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache--2.0-blue.svg)](LICENSE)

[English](README.md) | 简体中文 | [场景实践手册（Cookbook）](docs/COOKBOOK.md)

**纯 MoonBit、零外部依赖的嵌入式混合搜索引擎与 RAG 检索库**，编译目标原生覆盖 `wasm`、`wasm-gc` 与 `js`。

MoonSearch 将完整的本地检索引擎与 AI Agent RAG 检索层封装为模块化、零外部依赖的纯 MoonBit 包：涵盖中英双语文本分析（`CjkDict` 双向最大匹配中文词典分词、英文 Porter 词干、可自定义注册的中英同义词映射）、Markdown 标题感知分块、多字段 BM25F / BM25+ / TF-IDF 位置倒排索引（含 `PrefixTrie` 自动补全、`explain()` 逐词打分溯源、语料拼写纠错与分片 `merge()`）、类 Lucene 布尔与数值/日期区间查询 DSL 及严格混合 DSL（`search_hybrid_dsl(..., strict_dsl=true)`）、纯 MoonBit 预过滤向量索引（VP-Tree / IVF-Flat / HNSW-lite / SQ8 / **PQ8 乘积量化**）、二路及 N 路 RRF / Linear / Z-Score 融合、**Exponential / Gaussian / Linear 数值与 ISO-8601 时效衰减重排**、MMR 多样性重排、IR 评测指标（NDCG / MRR / MAP / P@K / R@K）、按预算组装的带引用 LLM RAG 上下文构建器、元数据过滤与分面统计、中英 `<mark>` 高亮摘要，以及带 CRC32 防篡改校验的 `"MSCH"` v2、`"MIVF"` 与 **`"MPQ8"`** 二进制快照持久化。

---

## 浏览器离线交互演示（零后端）

所有分词、BM25F/BM25+、严格混合 Query DSL、时效衰减、向量检索、打分溯源、RAG 上下文组装与快照校验均由 MoonBit 编译产物在浏览器本地运行：

- **在线体验地址**：**https://gelisi.github.io/moonsearch/**
- **场景实践手册**：**[docs/COOKBOOK.md](docs/COOKBOOK.md)**（静态文档离线搜索、本地 AI Agent RAG、边缘量化向量检索与 IR 评测）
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
| `Gelisi/moonsearch/inverted` | 位置倒排索引 | 多字段 BM25F / BM25+ / TF-IDF、`explain()` 逐词打分溯源、扁平数组 `PrefixTrie` 前缀补全加速、短语与邻近度（slop）、Damerau-Levenshtein 模糊检索、拼写纠错 `suggest_correction`、分片 `merge()`、软删除与索引压缩 |
| `Gelisi/moonsearch/query` | 类 Lucene 查询 DSL | 词法与递归下降解析器（`NOT > AND > OR`）、字段限定、数值与字典序/ISO 日期区间（`[a TO b]`、`{a TO b}`、`>=`、`>`、`<=`、`*`）、通配符、模糊、加权（`^`），支持严格报错与宽容模式 |
| `Gelisi/moonsearch/vector` | 纯 MoonBit 向量检索 | Cosine / Dot / L2 / L1 度量、SQ8 标量量化（8x 压缩 + ADC）、**PQ8 乘积量化**（子空间 K-Means++ 码本、16x–64x 载荷压缩、O(M) 查表 ADC）、精确 VP-Tree、确定性 K-Means++ IVF-Flat、HNSW-lite 图索引（含 `merge()`）、全 5 类索引原生 `search_filtered()` 预过滤检索、离线双语 `HashEmbedder` |
| `Gelisi/moonsearch/hybrid` | 混合重排、衰减与评测 | 二路及任意 N 路 RRF（`fuse_ranked_lists`）/ Linear / Z-Score 融合、**Exponential / Gaussian / Linear 数值与 ISO-8601 日期衰减**（`parse_iso_date_days`、`apply_decay`）、NDCG@K / MRR@K / P@K / R@K / MAP 指标、MMR 多样性重排、按父文档顺序组装的 `build_rag_context`、元数据 `Filter` DSL、分面统计、中英 `<mark>` 高亮摘要 |
| `Gelisi/moonsearch/codec` | 二进制快照与 JSON | LEB128 Varint + Delta 倒排编解码与完整性验证、`MSCH` v1/v2 快照、`MIVF` 零重聚类 IVF-Flat 快照与 **`MPQ8` 零重训练 PQ8 快照**、IEEE 802.3 CRC32 防篡改校验、RFC 4648 Base64、零依赖 RFC 8259 JSON 导入导出 |
| `Gelisi/moonsearch/web` | JS/浏览器桥接 | `foreign_library` 导出 **20 个 `#export_name` ESM 接口**（含 `ms_search_decay_json`、严格 `hybrid_dsl`、自身 API 文档库切换与实时分词对比器），直接驱动 `demo/index.html` |

---

## 快速上手

### 1. 安装依赖（`mooncakes.io`）

```bash
moon add Gelisi/moonsearch
```

### 2. 本地校验、三端测试与基准评测

```bash
moon check --deny-warn
moon test --target wasm
moon test --target wasm-gc
moon test --target js

moon run cmd/main --target wasm
moon run cmd/bench --target wasm
```

### 3. 典型使用场景示例

完整三类申报场景（静态文档离线搜索、本地 AI Agent RAG、边缘量化向量检索）请参见 **[docs/COOKBOOK.md](docs/COOKBOOK.md)**：

```moonbit
let engine = @moonsearch.SearchEngine::new()
engine.register_synonym_group(["mbt", "moonbit"])

// 1. Markdown 标题感知切块并自动写入 BM25F 倒排索引与 HNSW 向量索引
let md =
  #|# MoonSearch 指南
  #|
  #|## 混合检索与 RAG
  #|融合 BM25F 与 HNSW 向量召回，显著提升 LLM 知识库检索精度。
  #|
  #|## 边缘离线持久化
  #|MSCH v2、MIVF 与 MPQ8 快照内置 CRC32 防篡改校验。
let _ = engine.add_markdown("guide", md, tags=["moonbit", "rag"])

// 2. 严格混合查询 DSL + ISO-8601 时效衰减（布尔排除与区间同时约束词法与向量通道）
let today = @hybrid.parse_iso_date_days("2026-12-14").unwrap()
let recency = @hybrid.DecayConfig::exponential(origin=today, scale=365.0, weight=0.5)
let hits = engine.search_hybrid_dsl(
  "parent_doc:guide AND chunk_index:[0 TO 1] AND (混合检索 OR vector) AND -legacy",
  decay=Some(("published", recency)),
  strict_dsl=true,
)

// 3. 逐词打分溯源与拼写纠错
let exp = engine.explain("guide#0", "BM25F 检索")
let dym = engine.did_you_mean("hybrd retrival")

// 4. 跨语种同义词 + RRF + MMR + 按字符预算组装带编号引用的 LLM 上下文
let ctx = engine.retrieve_rag_context(
  "大模型 离线 向量检索",
  limit=5,
  mmr_lambda=Some(0.7),
  synonyms=Some(engine.synonyms),
  context_config=@hybrid.RagContextConfig::new(max_chars=1200, max_chunks=4),
)

// 5. MSCH v2 SQ8 压缩快照序列化与无损校验恢复
let b64 = engine.to_snapshot_base64(quantize_vectors=true)
let restored = @moonsearch.SearchEngine::from_snapshot_base64(b64)
```

---

## 可复现基准评测结果（`v0.5.0`）

以下数据均由 `moon run cmd/bench --target wasm` 在 `moonc v1.0.0-rc2` 下实测产出：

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
  - 开启 MMR（`λ = 0.6`）后，结果对间多样性从 `0.577` 提升至 **`0.624`**（**+8.1%**）
- **分词降噪、Trie 剪枝与时效衰减**：
  - **`CjkDict` 双向最大匹配**：中文技术句词元数由 1+2-gram 的 `64` 降至 **`9`**（**降低 85.9% 跨词噪声**）
  - **`PrefixTrie` 前缀剪枝**：在 268 词表上跨 5 个中英前缀平均仅访问 **`5.4` 个节点**（剪枝 **98.0%**）
  - **ISO-8601 时效衰减与严格混合 DSL**：365 天半衰期指数衰减将 `2026-12-01` 文档（`doc_3`）提升至 `#1`；`strict_dsl=true` 精确过滤所有不满足区间或被排除的向量文档（返回 `3/4`，`top1=doc_3`）
- **二进制持久化（`MSCH v2` & `MIVF` & `MPQ8`）**：
  - **`MSCH v2`**（40 篇 × 128D）：倒排压缩 **`3.42x`**；SQ8 模式下总快照从 `56,833` B 降至 **`23,041` B**（缩小 **`2.47x`**）
  - **`MIVF` 零重聚类 IVF-Flat 快照**（500 × 16D, 12 质心）：SQ8 模式下从 `69,965` B 降至 **`14,221` B**（缩小 **`4.92x`**）
  - **`MPQ8` 零重训练 PQ8 快照**（500 × 32D, `M=8`）：含码本、文档 ID、压缩码与 CRC32 仅 **`16,117` B**（相对原始 `f64` 缩小 **`7.94x`**）
- **测试覆盖**：**`286/286` 项测试**在 `wasm` / `wasm-gc` / `js` 三端全部通过，`moon check --deny-warn` 零警告。

---

## 开源许可证与第三方声明

本项目采用 **Apache License 2.0** 开源，完整许可证文本见 [LICENSE](LICENSE)（`demo/` 目录同步附带 [demo/LICENSE](demo/LICENSE)）。

预构建浏览器 ES 模块产物 `demo/moonsearch_web.js` 包含由 MoonBit 编译器静态链接的 [`moonbitlang/core`](https://github.com/moonbitlang/core) 运行时与标准库代码（Copyright 2026 International Digital Economy Academy, Apache-2.0）。全部依据 Apache-2.0 第 4(d) 条所需的上游归属与第三方声明均完整收录于 [NOTICE](NOTICE) 与 [demo/NOTICE](demo/NOTICE)。
