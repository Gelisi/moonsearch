import * as ms from "../../demo/moonsearch_web.js";

const DEFAULT_CORPUS = `=== moonbit-arch ===
title: MoonSearch 纯 MoonBit 混合检索架构
tags: moonbit,hybrid,rag
lang: zh
MoonSearch 使用纯 MoonBit 实现 BM25F 倒排索引、CJK 双向最大匹配分词、HNSW-lite 向量索引、查询 DSL 与 RRF 融合排序，可直接编译为 WASM 与 JavaScript 在浏览器离线运行。

=== browser-vector ===
title: Browser Offline Semantic Vector Search
tags: vector,wasm,browser
lang: en
MoonSearch runs fully client-side in browsers and Web Workers. Dense HNSW, VP-Tree, IVF-Flat, SQ8, and PQ8 indexes enable semantic recall without any backend vector database.

=== transformers-bridge ===
title: Transformers.js BGE and MiniLM Embeddings
tags: transformers,semantic,embedding
lang: en
Transformers.js loads ONNX sentence embedding models such as all-MiniLM-L6-v2 and bge-small-zh-v1.5 in the browser. Their 384d or 512d dense vectors can be added directly to MoonSearch via ms_add_document_with_vector.

=== pq8-compression ===
title: PQ8 乘积量化与残差 ADC 检索
tags: pq8,quantization,compression
lang: zh
PQ8 将 512 维浮点向量切分为多个子空间，用 8 位码字替代 float64 向量，可实现数十倍压缩，并通过 O(M) ADC 查表快速计算近似距离。

=== hybrid-rrf ===
title: BM25F 与向量 RRF 混合排序
tags: hybrid,rrf,bm25
lang: zh
混合检索同时利用关键词 BM25F 精确命中与真实语义向量的泛化召回，通过 Reciprocal Rank Fusion 融合两个通道的排名，提升问答与 RAG 检索质量。

=== rag-context ===
title: 预算受限的 RAG 上下文组装
tags: rag,context,citation
lang: zh
检索增强生成需要把最相关的文档片段按父文档顺序组装进字符预算受限的提示词上下文，并附带编号引用，避免上下文窗口溢出。

=== edge-persistence ===
title: MSCH v3 Snapshot and Delta Persistence
tags: persistence,crc32,snapshot
lang: en
MoonSearch persists the inverted index and dense vector table into CRC32-verified MSCH v3 snapshots, and supports lightweight incremental delta frames for IndexedDB or Edge KV append logs.

=== knowledge-base ===
title: 本地知识库语义搜索最佳实践
tags: rag,knowledge-base
lang: zh
本地知识库可以先离线加载嵌入模型生成文档向量，在浏览器中构建 HNSW 索引，再对用户问题生成查询向量，结合关键词过滤与混合排序返回带引用的答案依据。
`;

const TRANSFORMERS_CDN =
  "https://cdn.jsdelivr.net/npm/@huggingface/transformers@3";

const state = {
  extractor: null,
  modelId: "",
  dim: 0,
  docs: [],
  indexed: false,
};

const $ = (id) => document.getElementById(id);
const corpusInput = $("corpus-input");
const modelSelect = $("model-select");
const btnIndex = $("btn-index");
const btnSearch = $("btn-search");
const btnSnapshot = $("btn-snapshot");
const btnSnapshotClear = $("btn-snapshot-clear");
const indexStatus = $("index-status");
const searchStatus = $("search-status");
const snapshotStatus = $("snapshot-status");
const statsBadges = $("stats-badges");
const resultsEl = $("results");
const logEl = $("log");

corpusInput.value = DEFAULT_CORPUS;

function log(message) {
  const time = new Date().toLocaleTimeString();
  logEl.textContent = `[${time}] ${message}\n${logEl.textContent}`;
}

function setStatus(el, text, kind = "") {
  el.textContent = text;
  el.className = `status ${kind}`.trim();
}

function parseCorpus(raw) {
  const docs = [];
  const chunks = raw.split(/^===\s*(.+?)\s*===\s*$/m);
  for (let i = 1; i < chunks.length; i += 2) {
    const id = chunks[i].trim();
    const block = (chunks[i + 1] || "").trim();
    if (!block) continue;
    const lines = block.split(/\r?\n/);
    let title = id;
    const tags = [];
    let lang = "";
    const bodyLines = [];
    for (const line of lines) {
      if (line.startsWith("title:")) {
        title = line.slice(6).trim();
      } else if (line.startsWith("tags:")) {
        tags.push(
          ...line
            .slice(5)
            .split(",")
            .map((s) => s.trim())
            .filter(Boolean),
        );
      } else if (line.startsWith("lang:")) {
        lang = line.slice(5).trim();
      } else {
        bodyLines.push(line);
      }
    }
    docs.push({
      id,
      title,
      body: bodyLines.join("\n").trim(),
      tags,
      lang,
    });
  }
  return docs;
}

function vectorToCsv(vec) {
  // Fixed 7 decimal places keeps payloads compact while preserving cosine similarity.
  return Array.from(vec, (x) => Number(x).toFixed(7)).join(",");
}

async function loadExtractor(modelId) {
  if (state.extractor && state.modelId === modelId) {
    return state.extractor;
  }
  setStatus(indexStatus, `正在从 CDN 加载 Transformers.js 与模型 ${modelId}（首次下载可能需要几十秒）…`);
  const tf = await import(/* @vite-ignore */ TRANSFORMERS_CDN);
  tf.env.allowLocalModels = false;
  const extractor = await tf.pipeline("feature-extraction", modelId, {
    dtype: "q8",
  });
  state.extractor = extractor;
  state.modelId = modelId;
  return extractor;
}

async function embed(text) {
  const output = await state.extractor(text, {
    pooling: "mean",
    normalize: true,
  });
  return Array.from(output.data);
}

function renderBadges(stats, dim) {
  const items = [
    ["文档", stats.doc_count],
    ["向量", stats.vector_count],
    ["词表", stats.vocab_size],
    ["向量维度", dim],
    ["倒排压缩", `${Number(stats.posting_compression_ratio).toFixed(2)}x`],
    ["MSCH bytes", stats.snapshot_bytes],
    ["SQ8 bytes", stats.sq8_snapshot_bytes],
  ];
  statsBadges.innerHTML = items
    .map(
      ([k, v]) =>
        `<span class="badge">${escapeHtml(String(k))} <b>${escapeHtml(String(v))}</b></span>`,
    )
    .join("");
}

function escapeHtml(text) {
  return String(text)
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function renderHits(hits, emptyText) {
  if (!hits || hits.length === 0) {
    return `<div class="small">${escapeHtml(emptyText || "无结果")}</div>`;
  }
  return hits
    .map((h, idx) => {
      const doc = state.docs.find((d) => d.id === h.doc_id);
      const rawBody = h.snippet
        ? h.snippet.replace(/<\/?mark>/g, "")
        : doc
          ? doc.body
          : "";
      const body = escapeHtml(rawBody).slice(0, 260);
      return `
        <div class="result-card">
          <div class="result-title">${idx + 1}. ${escapeHtml(h.title || h.doc_id)}</div>
          <div class="result-meta">
            <span class="badge"><b>${escapeHtml(h.doc_id)}</b></span>
            <span class="badge">score <b class="score">${Number(h.score).toFixed(4)}</b></span>
            ${h.lexical_rank > 0 ? `<span class="badge">lex #${h.lexical_rank}</span>` : ""}
            ${h.vector_rank > 0 ? `<span class="badge">vec #${h.vector_rank}</span>` : ""}
            ${h.lang ? `<span class="badge">${escapeHtml(h.lang)}</span>` : ""}
          </div>
          <div class="result-body">${body || escapeHtml(h.snippet || "")}</div>
        </div>`;
    })
    .join("");
}

function renderComparison(query, dense, hybrid, pq8) {
  const pqCompression = pq8.compression_ratio
    ? `${Number(pq8.compression_ratio).toFixed(1)}x`
    : "n/a";
  resultsEl.innerHTML = `
    <div class="result-card">
      <div class="mode-title">
        <h3>Dense HNSW（外部真实向量）</h3>
        <span class="small">${escapeHtml(query)}</span>
      </div>
      <div class="results">${renderHits(dense.hits, dense.error || "无结果")}</div>
    </div>
    <div class="result-card">
      <div class="mode-title">
        <h3>Hybrid BM25F + HNSW（RRF 融合）</h3>
        <span class="small">lexical rank + semantic rank</span>
      </div>
      <div class="results">${renderHits(hybrid.hits, hybrid.error || "无结果")}</div>
    </div>
    <div class="result-card">
      <div class="mode-title">
        <h3>PQ8 Product Quantized Search</h3>
        <span class="small">compression ratio ≈ ${pqCompression}</span>
      </div>
      <div class="results">${renderHits(pq8.hits, pq8.error || "无结果")}</div>
    </div>
  `;
}

btnIndex.addEventListener("click", async () => {
  btnIndex.disabled = true;
  btnSearch.disabled = true;
  btnSnapshot.disabled = true;
  btnSnapshotClear.disabled = true;
  try {
    const modelId = modelSelect.value;
    const docs = parseCorpus(corpusInput.value);
    if (docs.length === 0) {
      throw new Error("语料为空，请使用 === id === 分隔文档块。");
    }
    state.docs = docs;
    const extractor = await loadExtractor(modelId);
    ms.ms_reset();
    let dim = 0;
    let done = 0;
    for (const doc of docs) {
      const text = `${doc.title}\n${doc.body}`;
      const vec = await embed(text);
      dim = vec.length;
      const res = JSON.parse(
        ms.ms_add_document_with_vector(
          doc.id,
          doc.title,
          doc.body,
          vectorToCsv(vec),
          doc.tags.join(","),
          doc.lang,
          "core",
        ),
      );
      if (!res.ok) {
        throw new Error(`添加文档 ${doc.id} 失败: ${res.error}`);
      }
      done += 1;
      setStatus(
        indexStatus,
        `正在生成向量并写入 HNSW：${done}/${docs.length}（${modelId}, ${dim}d）…`,
      );
    }
    state.dim = dim;
    state.indexed = true;
    const stats = JSON.parse(ms.ms_stats_json());
    renderBadges(stats, dim);
    setStatus(
      indexStatus,
      `索引完成：${docs.length} 篇文档，${dim} 维真实语义向量已灌入 MoonSearch HNSW。`,
      "ok",
    );
    log(`已用 ${modelId} 生成 ${docs.length} × ${dim}d 向量并建索引。`);
    btnSearch.disabled = false;
    btnSnapshot.disabled = false;
    btnSnapshotClear.disabled = false;
    btnIndex.disabled = false;
    await runSearch();
  } catch (err) {
    console.error(err);
    setStatus(indexStatus, `失败：${err.message || err}`, "error");
    log(`建索引失败：${err.message || err}`);
    btnIndex.disabled = false;
  }
});

async function runSearch() {
  if (!state.indexed) return;
  btnSearch.disabled = true;
  try {
    const query = $("query-input").value.trim();
    if (!query) throw new Error("请输入查询文本。");
    setStatus(searchStatus, "正在生成查询向量并检索…");
    const qvec = await embed(query);
    const qcsv = vectorToCsv(qvec);
    const dense = JSON.parse(ms.ms_search_vector_json(qcsv, 5, "", ""));
    const hybrid = JSON.parse(
      ms.ms_search_hybrid_vector_json(query, qcsv, 5, "", "", 100),
    );
    const pq8 = JSON.parse(ms.ms_search_vector_pq8_json(qcsv, 5, "", ""));
    renderComparison(query, dense, hybrid, pq8);
    setStatus(
      searchStatus,
      `完成：HNSW ${dense.hits.length} 条 · Hybrid ${hybrid.hits.length} 条 · PQ8 ${pq8.hits.length} 条`,
      "ok",
    );
    log(
      `查询「${query}」完成：PQ8 compression=${Number(pq8.compression_ratio).toFixed(1)}x`,
    );
  } catch (err) {
    console.error(err);
    setStatus(searchStatus, `检索失败：${err.message || err}`, "error");
  } finally {
    btnSearch.disabled = false;
  }
}

btnSearch.addEventListener("click", runSearch);
$("query-input").addEventListener("keydown", (e) => {
  if (e.key === "Enter") runSearch();
});

btnSnapshot.addEventListener("click", () => {
  try {
    const full = ms.ms_export_snapshot_b64();
    const sq8 = ms.ms_export_snapshot_sq8_b64();
    localStorage.setItem("moonsearch_transformers_snapshot_b64", full);
    localStorage.setItem("moonsearch_transformers_sq8_b64", sq8);
    setStatus(
      snapshotStatus,
      `已写入 localStorage：MSCH v3 无损 ${full.length} chars，SQ8 ${sq8.length} chars。`,
      "ok",
    );
    log(`MSCH v3 快照已保存：lossless=${full.length}, sq8=${sq8.length}`);
  } catch (err) {
    setStatus(snapshotStatus, `导出失败：${err.message || err}`, "error");
  }
});

btnSnapshotClear.addEventListener("click", () => {
  localStorage.removeItem("moonsearch_transformers_snapshot_b64");
  localStorage.removeItem("moonsearch_transformers_sq8_b64");
  setStatus(snapshotStatus, "已清空 localStorage 中的快照。", "ok");
});
