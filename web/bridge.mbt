///|
priv struct EngineHolder {
  mut engine : @moonsearch.SearchEngine
}

///|
let state : EngineHolder = { engine: @moonsearch.SearchEngine::new(), }

///|
fn json_escape(s : String) -> String {
  let sb = StringBuilder()
  sb.write_char('"')
  for c in s {
    if c == '"' {
      sb.write_string("\\\"")
    } else if c == '\\' {
      sb.write_string("\\\\")
    } else if c == '\n' {
      sb.write_string("\\n")
    } else if c == '\r' {
      sb.write_string("\\r")
    } else if c == '\t' {
      sb.write_string("\\t")
    } else {
      sb.write_char(c)
    }
  }
  sb.write_char('"')
  sb.to_string()
}

///|
fn split_csv(csv : String) -> Array[String] {
  let out : Array[String] = []
  let sb = StringBuilder()
  for c in csv {
    if c == ',' || c == '，' {
      let item = sb.to_string().trim().to_owned()
      if item.length() > 0 {
        out.push(item)
      }
      sb.reset()
    } else {
      sb.write_char(c)
    }
  }
  let tail = sb.to_string().trim().to_owned()
  if tail.length() > 0 {
    out.push(tail)
  }
  out
}

///|
fn build_filter(lang_filter : String, tier_filter : String) -> @hybrid.Filter? {
  let clauses : Array[@hybrid.Filter] = []
  let lf = lang_filter.trim().to_owned()
  let tf = tier_filter.trim().to_owned()
  if lf.length() > 0 && lf != "all" {
    clauses.push(@hybrid.Filter::Eq("lang", lf))
  }
  if tf.length() > 0 && tf != "all" {
    clauses.push(@hybrid.Filter::Eq("tier", tf))
  }
  if clauses.is_empty() {
    None
  } else if clauses.length() == 1 {
    Some(clauses[0])
  } else {
    Some(@hybrid.Filter::And(clauses))
  }
}

///|
fn format_string_array(arr : Array[String]) -> String {
  let sb = StringBuilder()
  sb.write_char('[')
  for i = 0; i < arr.length(); i = i + 1 {
    if i > 0 {
      sb.write_char(',')
    }
    sb.write_string(json_escape(arr[i]))
  }
  sb.write_char(']')
  sb.to_string()
}

///|
fn format_hit_json(
  doc_id : String,
  score : Double,
  lexical_score : Double,
  vector_score : Double,
  lexical_rank : Int32,
  vector_rank : Int32,
  matched_terms : Array[String],
  snippet : String,
) -> String {
  let (title, tags, lang, tier, year) = match
    state.engine.index.get_document(doc_id) {
    Some(doc) =>
      (
        doc.title,
        doc.tags,
        doc.metadata.get("lang").unwrap_or(""),
        doc.metadata.get("tier").unwrap_or(""),
        doc.metadata.get("year").unwrap_or(""),
      )
    None => (doc_id, [], "", "", "")
  }
  let sb = StringBuilder()
  sb.write_string("{\"doc_id\":")
  sb.write_string(json_escape(doc_id))
  sb.write_string(",\"title\":")
  sb.write_string(json_escape(title))
  sb.write_string(",\"score\":")
  sb.write_string(score.to_string())
  sb.write_string(",\"lexical_score\":")
  sb.write_string(lexical_score.to_string())
  sb.write_string(",\"vector_score\":")
  sb.write_string(vector_score.to_string())
  sb.write_string(",\"lexical_rank\":")
  sb.write_string(lexical_rank.to_string())
  sb.write_string(",\"vector_rank\":")
  sb.write_string(vector_rank.to_string())
  sb.write_string(",\"lang\":")
  sb.write_string(json_escape(lang))
  sb.write_string(",\"tier\":")
  sb.write_string(json_escape(tier))
  sb.write_string(",\"year\":")
  sb.write_string(json_escape(year))
  sb.write_string(",\"tags\":")
  sb.write_string(format_string_array(tags))
  sb.write_string(",\"matched_terms\":")
  sb.write_string(format_string_array(matched_terms))
  sb.write_string(",\"snippet\":")
  sb.write_string(json_escape(snippet))
  sb.write_char('}')
  sb.to_string()
}

///|
/// Return live engine telemetry as JSON (doc count, vector count, vocab size,
/// Varint+Delta posting compression ratio, lossless MSCH v2 bytes, and SQ8 MSCH v2 bytes).
#export_name("ms_stats_json")
pub fn ms_stats_json() -> String {
  let ratio = @codec.posting_compression_ratio(state.engine.index)
  let snap_len = state.engine.to_snapshot_bytes(quantize_vectors=false).length()
  let sq8_len = state.engine.to_snapshot_bytes(quantize_vectors=true).length()
  "{\"doc_count\":\{state.engine.doc_count()},\"vector_count\":\{state.engine.vector_count()},\"vocab_size\":\{state.engine.vocab_size()},\"posting_compression_ratio\":\{ratio},\"snapshot_bytes\":\{snap_len},\"sq8_snapshot_bytes\":\{sq8_len}}"
}

///|
/// Reset the search engine to an empty state.
#export_name("ms_reset")
pub fn ms_reset() -> String {
  state.engine = @moonsearch.SearchEngine::new()
  ms_stats_json()
}

///|
/// Reset and seed the engine with a curated bilingual EN/ZH technical corpus for the browser playground.
#export_name("ms_init_demo")
pub fn ms_init_demo() -> String {
  state.engine = @moonsearch.SearchEngine::new()
  let seed : Array[
    (String, String, String, Array[String], String, String, String),
  ] = [
    (
      "moonsearch-arch",
      "MoonSearch Hybrid Retrieval Architecture",
      "MoonSearch is a pure zero-dependency MoonBit embedded search and RAG engine combining BM25F inverted indexing, Query DSL parsing, HNSW-lite and IVF-Flat vector search, Reciprocal Rank Fusion, and MMR diversity reranking.",
      ["moonbit", "rag", "wasm", "hybrid"],
      "en",
      "core",
      "2026",
    ),
    (
      "bm25f-ranking",
      "Multi-Field BM25F, Explain Debugger, and Phrase Search",
      "Okapi BM25F applies field-level length normalization and weights title hits higher than body occurrences. Positional posting lists enable exact phrase queries, proximity slop matching, and per-term explain() debugging.",
      ["bm25", "inverted-index", "search"],
      "en",
      "core",
      "2026",
    ),
    (
      "query-dsl-guide",
      "Boolean Query DSL, Numeric Ranges, Wildcards, and Fuzzy Matching",
      "The recursive-descent parser supports AND, OR, NOT precedence, field selectors like title:wasm or lang:zh, numeric and date range queries (year:[2025 TO 2026], year:>=2026), prefix wildcards (tok*), Damerau-Levenshtein fuzzy edits (retrival~1), and boosts (^2.5).",
      ["dsl", "parser", "fuzzy", "range"],
      "en",
      "guide",
      "2026",
    ),
    (
      "vector-hnsw-vptree",
      "Pure MoonBit HNSW-Lite, IVF-Flat, Exact VP-Tree, and SQ8 Quantization",
      "Dense retrieval supports Cosine, Dot, L2, and L1 metrics. VP-Tree guarantees 100% exact Recall@K with triangle-inequality pruning, IVF-Flat uses deterministic K-Means++ centroids, HNSW-lite accelerates ANN search, and SQ8 compresses float64 vectors by 8x.",
      ["vector", "hnsw", "vptree", "ivf", "sq8"],
      "en",
      "core",
      "2026",
    ),
    (
      "rag-mmr-diversity",
      "Preventing Redundant LLM RAG Context Windows with MMR",
      "Maximal Marginal Relevance (MMR) and parent-ordered RAG context builders balance query relevance against pairwise cosine similarity across selected chunks so LLM context windows avoid repeating near-duplicate passages.",
      ["rag", "llm", "mmr", "rerank"],
      "en",
      "guide",
      "2025",
    ),
    (
      "binary-codec-msch",
      "Compact MSCH v2 Binary Snapshots with Varint, Delta, SQ8, and CRC32",
      "Index persistence uses LEB128 varints and sorted DocID/position delta compression inside a versioned MSCH v2 binary envelope with optional SQ8 vector compression, IEEE 802.3 CRC32 integrity verification, and Base64 transport.",
      ["codec", "persistence", "crc32", "sq8"],
      "en",
      "core",
      "2026",
    ),
    (
      "zh-hybrid-engine",
      "纯 MoonBit 中英双语混合搜索引擎与同义词扩展",
      "MoonSearch 零外部依赖，内置中英双语分词器与中英同义词映射（如 大模型/LLM、向量/vector、wasm/WebAssembly），可直接编译为极小体积的 WASM 与 JS 模块在浏览器完全离线运行。",
      ["中文", "moonbit", "wasm", "混合检索"],
      "zh",
      "core",
      "2026",
    ),
    (
      "zh-rag-chunker",
      "Markdown 标题感知 RAG 文档切片与上下文组装",
      "面向大模型知识库的文档分块器自动识别 Markdown 多级标题面包屑，保护代码块不被截断，按中英文句界进行滑动重叠切分，并按预算组装带编号引用的上下文与高亮摘要。",
      ["中文", "rag", "切片", "高亮"],
      "zh",
      "guide",
      "2025",
    ),
    (
      "zh-vector-quantize",
      "浏览器离线向量检索：VP-Tree、IVF-Flat、HNSW 与 SQ8 标量量化",
      "无需后端向量数据库即可在客户端执行语义召回。内置确定性字符 N-gram 哈希向量化器，并支持导入外部 BGE 或 OpenAI 向量进行余弦相似度检索与混合排序。",
      ["中文", "向量", "hnsw", "离线"],
      "zh",
      "core",
      "2026",
    ),
    (
      "zh-snapshot-storage",
      "索引持久化与防篡改校验：MSCH v2 快照与 JSON 互操作",
      "通过 LEB128 变长整数与差值编码压缩倒排表，可选 SQ8 向量压缩并结合 CRC32 校验和与 Base64 编码，一键存入浏览器 LocalStorage 或 IndexedDB，刷新页面毫秒级无损恢复。",
      ["中文", "持久化", "快照"],
      "zh",
      "guide",
      "2025",
    ),
  ]
  for item in seed {
    let meta : Map[String, String] = Map([])
    meta.set("lang", item.4)
    meta.set("tier", item.5)
    meta.set("year", item.6)
    state.engine.add_document(
      item.0,
      item.1,
      item.2,
      tags=item.3,
      metadata=meta,
    )
  }
  ms_stats_json()
}

///|
/// Upsert a single document from the web UI and return updated stats JSON.
#export_name("ms_add_document")
pub fn ms_add_document(
  id : String,
  title : String,
  body : String,
  tags_csv : String,
  lang : String,
  tier : String,
) -> String {
  let meta : Map[String, String] = Map([])
  if lang.trim().to_owned().length() > 0 {
    meta.set("lang", lang.trim().to_owned())
  }
  if tier.trim().to_owned().length() > 0 {
    meta.set("tier", tier.trim().to_owned())
  }
  state.engine.add_document(
    id,
    title,
    body,
    tags=split_csv(tags_csv),
    metadata=meta,
  )
  ms_stats_json()
}

///|
/// Split a Markdown document into heading-aware RAG chunks, index all chunks,
/// and return `{"chunks": N, "stats": {...}}`.
#export_name("ms_add_markdown")
pub fn ms_add_markdown(
  doc_id : String,
  markdown : String,
  tags_csv : String,
) -> String {
  let chunks = state.engine.add_markdown(
    doc_id,
    markdown,
    tags=split_csv(tags_csv),
  )
  "{\"chunks\":\{chunks.length()},\"stats\":\{ms_stats_json()}}"
}

///|
/// Soft-delete a document by ID and return updated stats JSON.
#export_name("ms_remove_document")
pub fn ms_remove_document(id : String) -> String {
  let removed = state.engine.remove(id)
  "{\"removed\":\{removed},\"stats\":\{ms_stats_json()}}"
}

///|
fn run_search_json(
  query : String,
  mode : String,
  limit : Int32,
  lang_filter : String,
  tier_filter : String,
  mmr_lambda_x100 : Int32,
  decay : (String, @hybrid.DecayConfig)?,
) -> String {
  let eff_limit = if limit <= 0 { 10 } else { limit }
  let filter = build_filter(lang_filter, tier_filter)
  let mmr : Double? = if mmr_lambda_x100 >= 0 && mmr_lambda_x100 < 100 {
    Some(mmr_lambda_x100.to_double() / 100.0)
  } else {
    None
  }
  let q_terms = state.engine.index.tokenizer.terms(query)
  let scan_limit = match decay {
    Some(_) => if eff_limit * 4 > 40 { eff_limit * 4 } else { 40 }
    None => eff_limit * 2
  }

  let items : Array[String] = []
  let mut err_msg = ""

  let push_hybrid_hits = fn(hits : Array[@hybrid.HybridHit]) -> Unit {
    for h in hits {
      items.push(
        format_hit_json(
          h.doc_id,
          h.score,
          h.lexical_score,
          h.vector_score,
          h.lexical_rank,
          h.vector_rank,
          h.matched_terms,
          h.snippet,
        ),
      )
    }
  }

  let finish_single_channel = fn(cands : Array[@hybrid.HybridHit]) -> Unit {
    let ordered = match decay {
      Some((key, cfg)) => state.engine.rerank_with_decay(cands, key, cfg)
      None => cands
    }
    let count = if ordered.length() < eff_limit {
      ordered.length()
    } else {
      eff_limit
    }
    for i = 0; i < count; i = i + 1 {
      let h = ordered[i]
      let snip = match state.engine.index.get_document(h.doc_id) {
        Some(doc) =>
          @hybrid.highlight_snippet(
            doc.body,
            if h.matched_terms.is_empty() {
              q_terms
            } else {
              h.matched_terms
            },
            tokenizer=state.engine.index.tokenizer,
          )
        None => ""
      }
      items.push(
        format_hit_json(
          h.doc_id,
          h.score,
          h.lexical_score,
          h.vector_score,
          h.lexical_rank,
          h.vector_rank,
          h.matched_terms,
          snip,
        ),
      )
    }
  }

  if mode == "hybrid_rrf" ||
    mode == "hybrid_synonyms" ||
    mode == "hybrid_linear" ||
    mode == "hybrid_zscore" {
    let strategy : @hybrid.FusionStrategy = if mode == "hybrid_linear" {
      Linear(lexical_weight=0.6, vector_weight=0.4)
    } else if mode == "hybrid_zscore" {
      ZScore(lexical_weight=0.6, vector_weight=0.4)
    } else {
      @hybrid.FusionStrategy::default_rrf()
    }
    let syns : @tokenizer.SynonymMap? = if mode == "hybrid_synonyms" {
      Some(state.engine.synonyms)
    } else {
      None
    }
    let hits = state.engine.search_hybrid(
      query,
      limit=eff_limit,
      strategy~,
      filter~,
      decay~,
      mmr_lambda=mmr,
      highlight=true,
      synonyms=syns,
    )
    push_hybrid_hits(hits)
  } else if mode == "hybrid_dsl" {
    match
      state.engine.search_hybrid_dsl(
        query,
        limit=eff_limit,
        filter~,
        decay~,
        mmr_lambda=mmr,
        highlight=true,
        strict_dsl=true,
      ) {
      Err(e) => err_msg = "\{e.message} (at offset \{e.position})"
      Ok(hits) => push_hybrid_hits(hits)
    }
  } else if mode == "dsl" {
    match state.engine.search_dsl(query, limit=scan_limit) {
      Err(e) => err_msg = "\{e.message} (at offset \{e.position})"
      Ok(raw) => {
        let cands : Array[@hybrid.HybridHit] = []
        let mut rank = 0
        for h in raw {
          match state.engine.index.get_document(h.doc_id) {
            Some(doc) => {
              let pass = match filter {
                Some(f) => f.matches(doc)
                None => true
              }
              if !pass {
                continue
              }
              rank += 1
              cands.push({
                doc_id: h.doc_id,
                score: h.score,
                lexical_score: h.score,
                vector_score: 0.0,
                lexical_rank: rank,
                vector_rank: -1,
                matched_terms: h.matched_terms,
                snippet: "",
              })
            }
            None => ()
          }
        }
        finish_single_channel(cands)
      }
    }
  } else if mode == "semantic" {
    let raw = match filter {
      Some(f) =>
        state.engine.search_semantic_filtered(query, f, limit=scan_limit)
      None => state.engine.search_semantic(query, limit=scan_limit)
    }
    let cands : Array[@hybrid.HybridHit] = []
    let mut rank = 0
    for h in raw {
      match state.engine.index.get_document(h.id) {
        Some(_) => {
          rank += 1
          cands.push({
            doc_id: h.id,
            score: h.score,
            lexical_score: 0.0,
            vector_score: h.score,
            lexical_rank: -1,
            vector_rank: rank,
            matched_terms: [],
            snippet: "",
          })
        }
        None => ()
      }
    }
    finish_single_channel(cands)
  } else {
    let raw = if mode == "tfidf" {
      state.engine.search(
        query,
        limit=scan_limit,
        model=@inverted.ScoringModel::TfIdf,
      )
    } else if mode == "bm25plus" {
      state.engine.search(
        query,
        limit=scan_limit,
        model=@inverted.ScoringModel::Bm25Plus(delta=1.0),
      )
    } else if mode == "synonyms" {
      state.engine.search_with_synonyms(query, limit=scan_limit)
    } else if mode == "fuzzy" {
      state.engine.search_fuzzy(query, max_edits=1, limit=scan_limit)
    } else if mode == "phrase" {
      state.engine.search_phrase(query, slop=1, limit=scan_limit)
    } else {
      state.engine.search(query, limit=scan_limit)
    }
    let cands : Array[@hybrid.HybridHit] = []
    let mut rank = 0
    for h in raw {
      match state.engine.index.get_document(h.doc_id) {
        Some(doc) => {
          let pass = match filter {
            Some(f) => f.matches(doc)
            None => true
          }
          if !pass {
            continue
          }
          rank += 1
          cands.push({
            doc_id: h.doc_id,
            score: h.score,
            lexical_score: h.score,
            vector_score: 0.0,
            lexical_rank: rank,
            vector_rank: -1,
            matched_terms: h.matched_terms,
            snippet: "",
          })
        }
        None => ()
      }
    }
    finish_single_channel(cands)
  }

  let sb = StringBuilder()
  sb.write_string("{\"error\":")
  sb.write_string(json_escape(err_msg))
  sb.write_string(",\"mode\":")
  sb.write_string(json_escape(mode))
  sb.write_string(",\"hits\":[")
  for i = 0; i < items.length(); i = i + 1 {
    if i > 0 {
      sb.write_char(',')
    }
    sb.write_string(items[i])
  }
  sb.write_string("]}")
  sb.to_string()
}

///|
/// Execute a search query in the selected retrieval mode and return JSON:
/// `mode` in `"hybrid_rrf" | "hybrid_dsl" | "hybrid_synonyms" | "hybrid_linear" | "hybrid_zscore" | "bm25" | "bm25plus" | "synonyms" | "tfidf" | "dsl" | "semantic" | "fuzzy" | "phrase"`.
/// Pass `mmr_lambda_x100` in `[0..100]` (`>= 100` disables MMR reranking).
#export_name("ms_search_json")
pub fn ms_search_json(
  query : String,
  mode : String,
  limit : Int32,
  lang_filter : String,
  tier_filter : String,
  mmr_lambda_x100 : Int32,
) -> String {
  run_search_json(
    query,
    mode,
    limit,
    lang_filter,
    tier_filter,
    mmr_lambda_x100,
    None,
  )
}

///|
/// Execute a search query with optional exponential numeric/date recency decay reranking.
/// Set `decay_weight_x100 <= 0` or empty `decay_key` to disable decay.
#export_name("ms_search_decay_json")
pub fn ms_search_decay_json(
  query : String,
  mode : String,
  limit : Int32,
  lang_filter : String,
  tier_filter : String,
  mmr_lambda_x100 : Int32,
  decay_key : String,
  decay_origin : Double,
  decay_scale : Double,
  decay_weight_x100 : Int32,
) -> String {
  let clean_key = decay_key.trim().to_owned()
  let decay : (String, @hybrid.DecayConfig)? = if clean_key.length() > 0 &&
    decay_weight_x100 > 0 {
    let w = if decay_weight_x100 >= 100 {
      1.0
    } else {
      decay_weight_x100.to_double() / 100.0
    }
    Some(
      (
        clean_key,
        @hybrid.DecayConfig::exponential(
          origin=decay_origin,
          scale=if decay_scale <= 0.0 { 1.0 } else { decay_scale },
          decay=0.5,
          weight=w,
        ),
      ),
    )
  } else {
    None
  }
  run_search_json(
    query, mode, limit, lang_filter, tier_filter, mmr_lambda_x100, decay,
  )
}

///|
/// Return prefix autocomplete suggestions as a JSON array of strings.
#export_name("ms_suggest_json")
pub fn ms_suggest_json(prefix : String, limit : Int32) -> String {
  format_string_array(state.engine.suggest(prefix, limit~))
}

///|
/// Return facet aggregations (`lang`, `tier`, `tags`) as JSON.
#export_name("ms_facets_json")
pub fn ms_facets_json(lang_filter : String, tier_filter : String) -> String {
  let filter = build_filter(lang_filter, tier_filter)
  let facets = state.engine.facets(["lang", "tier", "tags"], filter~)
  let sb = StringBuilder()
  sb.write_char('{')
  let keys = ["lang", "tier", "tags"]
  for ki = 0; ki < keys.length(); ki = ki + 1 {
    if ki > 0 {
      sb.write_char(',')
    }
    let k = keys[ki]
    sb.write_string(json_escape(k))
    sb.write_string(":[")
    let buckets = facets.get(k).unwrap_or([])
    for bi = 0; bi < buckets.length(); bi = bi + 1 {
      if bi > 0 {
        sb.write_char(',')
      }
      sb.write_string("{\"value\":")
      sb.write_string(json_escape(buckets[bi].value))
      sb.write_string(",\"count\":")
      sb.write_string(buckets[bi].count.to_string())
      sb.write_char('}')
    }
    sb.write_char(']')
  }
  sb.write_char('}')
  sb.to_string()
}

///|
/// Export the complete engine state (docs + compressed postings + vectors + CRC32)
/// as a Base64-encoded `"MSCH"` binary snapshot.
#export_name("ms_export_snapshot_b64")
pub fn ms_export_snapshot_b64() -> String {
  state.engine.to_snapshot_base64()
}

///|
/// Export the complete engine state as a Base64-encoded `"MSCH"` v2 binary snapshot
/// with SQ8-quantized vectors (compact edge/LocalStorage representation).
#export_name("ms_export_snapshot_sq8_b64")
pub fn ms_export_snapshot_sq8_b64() -> String {
  state.engine.to_snapshot_base64(quantize_vectors=true)
}

///|
/// Return per-term BM25F or TF-IDF scoring explanation JSON for `(doc_id, query)`.
#export_name("ms_explain_json")
pub fn ms_explain_json(
  doc_id : String,
  query : String,
  model : String,
) -> String {
  let scoring : @inverted.ScoringModel = if model == "tfidf" {
    TfIdf
  } else if model == "bm25plus" {
    Bm25Plus(delta=1.0)
  } else {
    Bm25
  }
  match state.engine.explain(doc_id, query, model=scoring) {
    None => "{\"found\":false,\"doc_id\":\{json_escape(doc_id)},\"terms\":[]}"
    Some(exp) => {
      let model_str = match exp.model {
        Bm25 => "BM25F"
        Bm25Plus(delta~) => "BM25+(\{delta})"
        TfIdf => "TF-IDF"
      }
      let sb = StringBuilder()
      sb.write_string("{\"found\":true,\"doc_id\":")
      sb.write_string(json_escape(exp.doc_id))
      sb.write_string(",\"model\":")
      sb.write_string(json_escape(model_str))
      sb.write_string(",\"total_score\":")
      sb.write_string(exp.total_score.to_string())
      sb.write_string(",\"total_live_docs\":")
      sb.write_string(exp.total_live_docs.to_string())
      sb.write_string(",\"avg_title_len\":")
      sb.write_string(exp.avg_title_len.to_string())
      sb.write_string(",\"avg_body_len\":")
      sb.write_string(exp.avg_body_len.to_string())
      sb.write_string(",\"terms\":[")
      for i = 0; i < exp.terms.length(); i = i + 1 {
        if i > 0 {
          sb.write_char(',')
        }
        let t = exp.terms[i]
        sb.write_string("{\"term\":")
        sb.write_string(json_escape(t.term))
        sb.write_string(",\"doc_freq\":")
        sb.write_string(t.doc_freq.to_string())
        sb.write_string(",\"idf\":")
        sb.write_string(t.idf.to_string())
        sb.write_string(",\"title_tf\":")
        sb.write_string(t.title_tf.to_string())
        sb.write_string(",\"body_tf\":")
        sb.write_string(t.body_tf.to_string())
        sb.write_string(",\"title_len\":")
        sb.write_string(t.title_len.to_string())
        sb.write_string(",\"body_len\":")
        sb.write_string(t.body_len.to_string())
        sb.write_string(",\"pseudo_tf\":")
        sb.write_string(t.pseudo_tf.to_string())
        sb.write_string(",\"query_weight\":")
        sb.write_string(t.query_weight.to_string())
        sb.write_string(",\"term_score\":")
        sb.write_string(t.term_score.to_string())
        sb.write_char('}')
      }
      sb.write_string("]}")
      sb.to_string()
    }
  }
}

///|
/// Return corpus-grounded spelling correction ("Did You Mean?") JSON for `query`.
#export_name("ms_did_you_mean_json")
pub fn ms_did_you_mean_json(query : String) -> String {
  match state.engine.did_you_mean(query, max_edits=2) {
    None =>
      "{\"has_suggestion\":false,\"original_query\":\{json_escape(query)},\"suggested_query\":\{json_escape(query)},\"corrections\":[]}"
    Some(sug) => {
      let sb = StringBuilder()
      sb.write_string("{\"has_suggestion\":true,\"original_query\":")
      sb.write_string(json_escape(sug.original_query))
      sb.write_string(",\"suggested_query\":")
      sb.write_string(json_escape(sug.suggested_query))
      sb.write_string(",\"corrections\":[")
      for i = 0; i < sug.corrections.length(); i = i + 1 {
        if i > 0 {
          sb.write_char(',')
        }
        let c = sug.corrections[i]
        sb.write_string("{\"original\":")
        sb.write_string(json_escape(c.original))
        sb.write_string(",\"suggestion\":")
        sb.write_string(json_escape(c.suggestion))
        sb.write_string(",\"distance\":")
        sb.write_string(c.distance.to_string())
        sb.write_string(",\"doc_freq\":")
        sb.write_string(c.doc_freq.to_string())
        sb.write_char('}')
      }
      sb.write_string("]}")
      sb.to_string()
    }
  }
}

///|
/// Assemble a budget-constrained, parent-ordered, cited LLM RAG prompt context JSON.
#export_name("ms_retrieve_rag_context_json")
pub fn ms_retrieve_rag_context_json(
  query : String,
  limit : Int32,
  lang_filter : String,
  tier_filter : String,
  mmr_lambda_x100 : Int32,
  use_synonyms : Bool,
  max_chars : Int32,
) -> String {
  let eff_limit = if limit <= 0 { 6 } else { limit }
  let eff_chars = if max_chars <= 0 { 1600 } else { max_chars }
  let filter = build_filter(lang_filter, tier_filter)
  let mmr : Double? = if mmr_lambda_x100 >= 0 && mmr_lambda_x100 < 100 {
    Some(mmr_lambda_x100.to_double() / 100.0)
  } else {
    None
  }
  let syns : @tokenizer.SynonymMap? = if use_synonyms {
    Some(@tokenizer.SynonymMap::default_tech())
  } else {
    None
  }
  let ctx = state.engine.retrieve_rag_context(
    query,
    limit=eff_limit,
    filter~,
    mmr_lambda=mmr,
    synonyms=syns,
    context_config=@hybrid.RagContextConfig::new(
      max_chars=eff_chars,
      max_chunks=eff_limit,
    ),
  )
  let sb = StringBuilder()
  sb.write_string("{\"prompt_text\":")
  sb.write_string(json_escape(ctx.prompt_text))
  sb.write_string(",\"total_chars\":")
  sb.write_string(ctx.total_chars.to_string())
  sb.write_string(",\"skipped_budget\":")
  sb.write_string(ctx.skipped_budget.to_string())
  sb.write_string(",\"skipped_score\":")
  sb.write_string(ctx.skipped_score.to_string())
  sb.write_string(",\"citations\":[")
  for i = 0; i < ctx.citations.length(); i = i + 1 {
    if i > 0 {
      sb.write_char(',')
    }
    let ci = ctx.citations[i]
    sb.write_string("{\"index\":")
    sb.write_string(ci.index.to_string())
    sb.write_string(",\"doc_id\":")
    sb.write_string(json_escape(ci.doc_id))
    sb.write_string(",\"parent_doc\":")
    sb.write_string(json_escape(ci.parent_doc))
    sb.write_string(",\"chunk_index\":")
    sb.write_string(ci.chunk_index.to_string())
    sb.write_string(",\"title\":")
    sb.write_string(json_escape(ci.title))
    sb.write_string(",\"score\":")
    sb.write_string(ci.score.to_string())
    sb.write_string(",\"char_len\":")
    sb.write_string(ci.char_len.to_string())
    sb.write_char('}')
  }
  sb.write_string("]}")
  sb.to_string()
}

///|
fn codec_error_message(err : @codec.CodecError) -> String {
  match err {
    InvalidMagic => "Invalid snapshot magic header (expected MSCH)"
    UnsupportedVersion(v) => "Unsupported snapshot version: \{v}"
    TruncatedInput => "Truncated binary snapshot payload"
    ChecksumMismatch(expected~, actual~) =>
      "CRC32 checksum mismatch (expected \{expected}, got \{actual})"
    MalformedVarint => "Malformed LEB128 varint in snapshot"
    MalformedUtf8 => "Malformed UTF-8 byte sequence"
    MalformedBase64 => "Malformed Base64 string"
    MalformedJson(msg) => "JSON parse error: \{msg}"
  }
}

///|
/// Restore the engine state from a Base64-encoded `"MSCH"` binary snapshot.
#export_name("ms_import_snapshot_b64")
pub fn ms_import_snapshot_b64(b64 : String) -> String {
  match @moonsearch.SearchEngine::from_snapshot_base64(b64) {
    Ok(restored) => {
      state.engine = restored
      "{\"ok\":true,\"error\":\"\",\"stats\":\{ms_stats_json()}}"
    }
    Err(e) =>
      "{\"ok\":false,\"error\":\{json_escape(codec_error_message(e))},\"stats\":\{ms_stats_json()}}"
  }
}

///|
/// Reset and load MoonSearch's own 9-subpackage bilingual API & architecture handbook
/// via Markdown heading-aware RAG chunking, letting users search MoonSearch's own docs live.
#export_name("ms_init_api_docs")
pub fn ms_init_api_docs() -> String {
  state.engine = @moonsearch.SearchEngine::new()
  let docs : Array[(String, String, Array[String], String, String)] = [
    (
      "pkg-tokenizer",
      "# Gelisi/moonsearch/tokenizer\n\n## Bilingual Analyzer\nASCII lowercasing, English Porter stemming, EN/ZH stopwords, CJK unigrams + sliding bigrams, and exact Unicode codepoint offsets.\n\n## CjkDict Word Segmentation\nCjkDict::default_tech() provides Forward (FMM), Backward (BMM), and Bidirectional Maximum Matching Chinese word segmentation via TokenizerConfig::bilingual_dict().\n\n## Bilingual SynonymMap\nSynonymMap::default_tech() bridges EN/ZH technical synonyms such as wasm/WebAssembly, llm/大模型, vector/向量, and rag/检索增强生成.",
      ["tokenizer", "cjk", "synonyms", "api"],
      "en",
      "core",
    ),
    (
      "pkg-chunker",
      "# Gelisi/moonsearch/chunker\n\n## Markdown Heading Chunker\nchunk_markdown() preserves multi-level heading breadcrumbs (H1-H6) and protects fenced code blocks (backticks and tildes) from false heading splits.\n\n## Bilingual Sentence Overlap\nchunk_text() and split_sentences() split long Chinese and English documents along sentence boundaries with configurable max_chars and overlap_chars.",
      ["chunker", "markdown", "rag", "api"],
      "en",
      "core",
    ),
    (
      "pkg-inverted",
      "# Gelisi/moonsearch/inverted\n\n## BM25F, BM25+, and TF-IDF\nInvertedIndex supports multi-field BM25F, long-document-friendly BM25Plus(delta=1.0), TF-IDF, exact phrase + slop queries, bounded Damerau-Levenshtein fuzzy search, and soft delete + compaction.\n\n## PrefixTrie, Explain, Spellcheck & Merge\nArena PrefixTrie accelerates suggest() and prefix wildcards. explain() returns per-term IDF/TF breakdowns, suggest_correction() powers Did-You-Mean, and merge() combines shards.",
      ["inverted", "bm25", "trie", "explain", "api"],
      "en",
      "core",
    ),
    (
      "pkg-query",
      "# Gelisi/moonsearch/query\n\n## Lucene-Style Query DSL\nRecursive-descent parser supporting NOT > AND > OR precedence, field selectors (title:, body:, tag:, metadata), quoted phrases with slop, prefix wildcards (*), fuzzy edits (~), boosts (^), and strict vs lenient modes.\n\n## Numeric & Date Range Queries\nSupports inclusive/exclusive bracket intervals ([2024 TO 2026], {0.5 TO 1.0], [* TO *]) and comparison shorthands (year:>=2025, date:>=2026-01-01).",
      ["query", "dsl", "range", "api"],
      "en",
      "guide",
    ),
    (
      "pkg-vector",
      "# Gelisi/moonsearch/vector\n\n## Pure MoonBit Vector Indexes\nSupports Cosine, Dot, L2, and L1 metrics across exact VP-Tree (triangle-inequality pruning), deterministic K-Means++ IVF-Flat, HNSW-lite graph ANN, SQ8 scalar quantization (8x compression + ADC), PQ8 Product Quantization (16x-64x subspace codebook compression + O(M) ADC lookup tables), and offline bilingual HashEmbedder.\n\n## Pre-Filtered Vector Search\nsearch_filtered(query, predicate, k~) across HNSW, VP-Tree, IVF-Flat, SQ8, and PQ8 prevents selective-filter recall starvation.",
      ["vector", "hnsw", "vptree", "ivf", "sq8", "pq8", "api"],
      "en",
      "core",
    ),
    (
      "pkg-hybrid-codec",
      "# Gelisi/moonsearch/hybrid & codec\n\n## Fusion, Decay, MMR, IR Metrics & RAG Context\nfuse_hits (RRF/Linear/Z-Score), fuse_ranked_lists (N-way RRF), apply_decay (Exponential/Gaussian/Linear numeric & ISO-8601 date recency reranking), strict Hybrid DSL, rerank_mmr, build_rag_context, Filter DSL, facets, highlight_snippet, and NDCG/MRR/MAP/P@K/R@K metrics.\n\n## MSCH v2, MIVF & MPQ8 Binary Persistence\nencode_snapshot / decode_snapshot (Varint+Delta verified postings, lossless f64 or SQ8 vectors, CRC32, Base64), MIVF zero-reclustering IVF snapshots, MPQ8 zero-retraining PQ8 snapshots, and RFC 8259 JSON export/import.",
      ["hybrid", "codec", "msch", "mivf", "mpq8", "decay", "rag", "api"],
      "en",
      "core",
    ),
    (
      "zh-api-handbook",
      "# MoonSearch 中文 API 速查\n\n## 中文词典分词、时效衰减与严格混合 DSL\n支持 CjkDict 双向最大匹配中文分词、中英同义词注册与扩展、Exponential/Gaussian/Linear 时效衰减重排、严格布尔/区间混合检索（search_hybrid_dsl）与多查询扇出融合。\n\n## 预过滤向量、PQ8 乘积量化与二进制持久化\n支持 HNSW/VP-Tree/IVF-Flat/SQ8/PQ8 预过滤向量检索（16x-64x 压缩），以及 MSCH v2、MIVF 与 MPQ8 零重训练二进制快照与 CRC32 校验。",
      ["中文", "api", "rag", "向量", "pq8", "衰减", "持久化"],
      "zh",
      "guide",
    ),
  ]
  for item in docs {
    let chunks = @chunker.chunk_markdown(
      item.0,
      item.1,
      config=@chunker.ChunkerConfig::new(max_chars=360, overlap_chars=40),
    )
    for c in chunks {
      let cid = "\{item.0}#\{c.chunk_index}"
      let title = if c.headings.is_empty() {
        item.0
      } else {
        c.headings[c.headings.length() - 1]
      }
      let meta : Map[String, String] = Map([])
      meta.set("parent_doc", item.0)
      meta.set("chunk_index", c.chunk_index.to_string())
      meta.set("lang", item.3)
      meta.set("tier", item.4)
      meta.set("year", "2026")
      state.engine.add_document(cid, title, c.text, tags=item.2, metadata=meta)
    }
  }
  ms_stats_json()
}

///|
/// Tokenize arbitrary EN/ZH text using either default CJK 1+2-gram mode (`use_dict=false`)
/// or `CjkDict::default_tech()` Bidirectional Max-Matching mode (`use_dict=true`), returning
/// JSON tokens with exact character offsets for the live Analyzer Inspector.
#export_name("ms_tokenize_json")
pub fn ms_tokenize_json(text : String, use_dict : Bool) -> String {
  let tok = if use_dict {
    @tokenizer.Tokenizer::new(
      config=@tokenizer.TokenizerConfig::bilingual_dict(),
    )
  } else {
    @tokenizer.Tokenizer::new()
  }
  let toks = tok.tokenize(text)
  let mode_name = if use_dict { "cjk_dict_bmm" } else { "cjk_1_2gram" }
  let sb = StringBuilder()
  sb.write_string("{\"mode\":")
  sb.write_string(json_escape(mode_name))
  sb.write_string(",\"count\":")
  sb.write_string(toks.length().to_string())
  sb.write_string(",\"tokens\":[")
  for i = 0; i < toks.length(); i = i + 1 {
    if i > 0 {
      sb.write_char(',')
    }
    let t = toks[i]
    sb.write_string("{\"text\":")
    sb.write_string(json_escape(t.text))
    sb.write_string(",\"position\":")
    sb.write_string(t.position.to_string())
    sb.write_string(",\"start\":")
    sb.write_string(t.start_offset.to_string())
    sb.write_string(",\"end\":")
    sb.write_string(t.end_offset.to_string())
    sb.write_string(",\"is_cjk\":")
    sb.write_string(if t.is_cjk { "true" } else { "false" })
    sb.write_char('}')
  }
  sb.write_string("]}")
  sb.to_string()
}

///|
/// Export all live documents as RFC 8259 JSON.
#export_name("ms_export_corpus_json")
pub fn ms_export_corpus_json() -> String {
  state.engine.export_json()
}

///|
/// Import an RFC 8259 JSON document array into the live engine.
#export_name("ms_import_corpus_json")
pub fn ms_import_corpus_json(json : String) -> String {
  match state.engine.import_json(json) {
    Ok(n) =>
      "{\"ok\":true,\"imported\":\{n},\"error\":\"\",\"stats\":\{ms_stats_json()}}"
    Err(e) =>
      "{\"ok\":false,\"imported\":0,\"error\":\{json_escape(codec_error_message(e))},\"stats\":\{ms_stats_json()}}"
  }
}
