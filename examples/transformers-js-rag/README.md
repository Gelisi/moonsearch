# Transformers.js × MoonSearch 真实语义向量 RAG 示例

在浏览器中加载 [`Transformers.js`](https://github.com/huggingface/transformers.js) 的 ONNX 句向量模型（`all-MiniLM-L6-v2` 384d / `bge-small-zh-v1.5` 512d），为语料生成**真实语义向量**，通过 MoonSearch 的 ESM Bridge 写入 HNSW 索引，并同时对比：

1. **Dense HNSW**：使用外部 384d / 512d 真实查询向量的余弦相似度检索（`ms_search_vector_json`）；
2. **Hybrid BM25F + HNSW（RRF）**：关键词 BM25F 与真实语义向量的 RRF 融合排序（`ms_search_hybrid_vector_json`）；
3. **PQ8 乘积量化检索**：将向量压缩为 8 位码字后做 ADC 查表检索，实时显示压缩比（`ms_search_vector_pq8_json`）；
4. **MSCH v3 快照持久化**：一键导出无损与 SQ8 压缩快照并存入浏览器 `localStorage`。

## 目录结构

```text
examples/transformers-js-rag/
├── index.html   # 页面 UI（模型选择、语料编辑、三路检索对比）
├── app.js       # Transformers.js + MoonSearch ESM Bridge 胶水代码
└── README.md
```

## 运行方式

在仓库根目录启动任意静态文件服务器：

```bash
python3 -m http.server 8080
# 打开 http://localhost:8080/examples/transformers-js-rag/
```

> 必须通过 HTTP(S) 访问（ES Module 与 WebAssembly 在 `file://` 下受限）。首次点击「加载模型并生成向量建索引」时会从 jsDelivr 下载 `@huggingface/transformers` 与模型权重，之后由浏览器缓存。

## 使用到的 ESM Bridge 导出

| 导出函数 | 说明 |
| --- | --- |
| `ms_reset()` | 清空当前浏览器内嵌引擎 |
| `ms_add_document_with_vector(id, title, body, vector_csv, tags_csv, lang, tier)` | 将文档与外部生成的浮点向量（逗号分隔）写入 BM25F 倒排索引与 HNSW 向量索引 |
| `ms_search_vector_json(query_vector_csv, limit, lang_filter, tier_filter)` | 外部查询向量的 Dense HNSW 检索 |
| `ms_search_hybrid_vector_json(query, query_vector_csv, limit, lang_filter, tier_filter, mmr_lambda_x100)` | BM25F + 外部真实向量的 RRF 混合检索 |
| `ms_search_vector_pq8_json(query_vector_csv, limit, lang_filter, tier_filter)` | 基于实时向量构建 PQ8 索引并返回检索结果与 `compression_ratio` |
| `ms_export_snapshot_b64()` / `ms_export_snapshot_sq8_b64()` | 导出包含真实 384d/512d 向量的 MSCH v3 无损 / SQ8 快照 |

## 与离线 `HashEmbedder` 的区别

MoonSearch 默认的内置 `HashEmbedder` 零依赖、确定性高，适合离线关键词演示；但它只做字符/词项哈希，不具备真实语义泛化能力。本示例通过 `ms_add_document_with_vector` 将 `Transformers.js` 产出的真实语义向量直接灌入 `SearchEngine` 的 HNSW 索引，同时保留 MoonSearch 的 BM25F 倒排检索、元数据过滤、RRF 融合与 MSCH v3 快照能力，适合构建真正可用的浏览器端本地知识库 RAG。
