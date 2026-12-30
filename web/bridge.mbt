///|
priv struct EngineHolder {
  mut engine : @moonsearch.SearchEngine
  mut patch_ready : Bool
}

///|
let state : EngineHolder = {
  engine: @moonsearch.SearchEngine::new(),
  patch_ready: false,
}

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
fn parse_vector_csv(csv : String) -> Array[Double]? {
  let trimmed = csv.trim().to_owned()
  if trimmed.length() == 0 {
    return None
  }
  let out : Array[Double] = []
  for part in trimmed.split(",") {
    let txt = part.trim().to_owned()
    if txt.length() == 0 {
      return None
    }
    let v : Double = @string.from_str(txt) catch { _ => return None }
    out.push(v)
  }
  if out.is_empty() {
    None
  } else {
    Some(out)
  }
}

///|
fn format_search_result_json(
  err_msg : String,
  mode : String,
  items : Array[String],
  extra_fields~ : String = "",
) -> String {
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
  sb.write_string("]")
  sb.write_string(extra_fields)
  sb.write_string("}")
  sb.to_string()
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
/// Varint+Delta posting compression ratio, lossless MSCH v3 bytes, and SQ8 MSCH v3 bytes).
#export_name("ms_stats_json")
pub fn ms_stats_json() -> String {
  let ratio = @codec.posting_compression_ratio(state.engine.index)
  let snap_len = @codec.encode_snapshot(
    state.engine.index,
    vectors=Some(state.engine.vector_index),
    quantize_vectors=false,
  ).length()
  let sq8_len = @codec.encode_snapshot(
    state.engine.index,
    vectors=Some(state.engine.vector_index),
    quantize_vectors=true,
  ).length()
  "{\"doc_count\":\{state.engine.doc_count()},\"vector_count\":\{state.engine.vector_count()},\"vocab_size\":\{state.engine.vocab_size()},\"posting_compression_ratio\":\{ratio},\"snapshot_bytes\":\{snap_len},\"sq8_snapshot_bytes\":\{sq8_len}}"
}

///|
/// Reset the search engine to an empty state.
#export_name("ms_reset")
pub fn ms_reset() -> String {
  state.patch_ready = false
  state.engine = @moonsearch.SearchEngine::new()
  ms_stats_json()
}

///|
/// Reset and seed the engine with a curated bilingual EN/ZH technical corpus for the browser playground.
#export_name("ms_init_demo")
pub fn ms_init_demo() -> String {
  state.patch_ready = false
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
      "Compact MSCH v3 Binary Snapshots with Varint, Delta Frames, SQ8, and CRC32",
      "Index persistence uses LEB128 varints and sorted DocID/position delta compression inside a versioned MSCH v3 binary envelope with optional SQ8 vector compression, incremental delta frames, IEEE 802.3 CRC32 integrity verification, and Base64 transport.",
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
      "索引持久化与防篡改校验：MSCH v3 快照、增量 Delta 帧与 JSON 互操作",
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
  state.patch_ready = false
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
/// Index or replace one Markdown source without serializing the entire corpus.
/// For directory imports, call ms_stats_json once after all updates.
#export_name("ms_index_markdown")
pub fn ms_index_markdown(
  doc_id : String,
  markdown : String,
  tags_csv : String,
) -> Int32 {
  state.patch_ready = false
  state.engine.add_markdown(doc_id, markdown, tags=split_csv(tags_csv)).length()
}

///|
/// Replace a Markdown source and return the new chunk count and full stats.
#export_name("ms_add_markdown")
pub fn ms_add_markdown(
  doc_id : String,
  markdown : String,
  tags_csv : String,
) -> String {
  let count = ms_index_markdown(doc_id, markdown, tags_csv)
  "{\"chunks\":\{count},\"stats\":\{ms_stats_json()}}"
}

///|
/// Update one source and emit an MSCH v3 patch based on a shared checkpoint.
#export_name("ms_update_markdown_delta_json")
pub fn ms_update_markdown_delta_json(
  doc_id : String,
  markdown : String,
  tags_csv : String,
) -> String {
  if !state.patch_ready {
    return "{\"ok\":false,\"error\":\"Export or import a base snapshot first\"}"
  }
  let (report, delta) = state.engine.update_markdown_delta_base64(
    doc_id,
    markdown,
    tags=split_csv(tags_csv),
  )
  "{\"ok\":true,\"added\":\{report.added},\"updated\":\{report.updated},\"unchanged\":\{report.unchanged},\"removed\":\{report.removed},\"delta\":\{json_escape(delta)}}"
}

///|
/// Replay one frame on an engine restored from a base snapshot.
#export_name("ms_apply_delta_b64")
pub fn ms_apply_delta_b64(b64 : String) -> String {
  if !state.patch_ready {
    return "{\"ok\":false,\"error\":\"Export or import a base snapshot first\"}"
  }
  match state.engine.apply_delta_snapshot_base64(b64) {
    Ok(r) =>
      "{\"ok\":true,\"upserted\":\{r.added},\"deleted\":\{r.deleted},\"missing_deleted\":\{r.missing_deleted}}"
    Err(e) => "{\"ok\":false,\"error\":\{json_escape(codec_error_message(e))}}"
  }
}

///|
/// Remove all chunks of one Markdown source and return the number removed.
#export_name("ms_remove_markdown")
pub fn ms_remove_markdown(doc_id : String) -> String {
  let count = state.engine.remove_markdown(doc_id)
  if count > 0 {
    state.patch_ready = false
  }
  "{\"removed\":\{count}}"
}

///|
/// Soft-delete a document by ID and return updated stats JSON.
#export_name("ms_remove_document")
pub fn ms_remove_document(id : String) -> String {
  let removed = state.engine.remove(id)
  if removed {
    state.patch_ready = false
  }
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
  state.patch_ready = true
  state.engine.to_snapshot_base64()
}

///|
/// Export the complete engine state as a Base64-encoded `"MSCH"` v3 binary snapshot
/// with SQ8-quantized vectors (compact edge/LocalStorage representation).
#export_name("ms_export_snapshot_sq8_b64")
pub fn ms_export_snapshot_sq8_b64() -> String {
  state.patch_ready = true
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
  retrieve_rag_context_json(
    query, limit, lang_filter, tier_filter, mmr_lambda_x100, use_synonyms, max_chars,
    false,
  )
}

///|
/// Take one fitting chunk per source per round in the cited RAG prompt.
#export_name("ms_retrieve_rag_context_diverse_json")
pub fn ms_retrieve_rag_context_diverse_json(
  query : String,
  limit : Int32,
  lang_filter : String,
  tier_filter : String,
  mmr_lambda_x100 : Int32,
  use_synonyms : Bool,
  max_chars : Int32,
) -> String {
  retrieve_rag_context_json(
    query, limit, lang_filter, tier_filter, mmr_lambda_x100, use_synonyms, max_chars,
    true,
  )
}

///|
fn retrieve_rag_context_json(
  query : String,
  limit : Int32,
  lang_filter : String,
  tier_filter : String,
  mmr_lambda_x100 : Int32,
  use_synonyms : Bool,
  max_chars : Int32,
  diverse_sources : Bool,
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
    diverse_sources~,
    filter~,
    mmr_lambda=mmr,
    synonyms=syns,
    context_config=@hybrid.RagContextConfig::new(
      max_chars=eff_chars,
      max_chunks=eff_limit,
    ),
  )
  let sb = StringBuilder()
  sb.write_char('{')
  write_rag_context_fields(sb, ctx)
  sb.write_char('}')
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
    UnexpectedDeltaFrame =>
      "Expected a full snapshot, got an incremental delta frame"
    ExpectedDeltaFrame =>
      "Expected an incremental delta frame, got a full snapshot"
  }
}

///|
/// Restore the engine state from a Base64-encoded `"MSCH"` binary snapshot.
#export_name("ms_import_snapshot_b64")
pub fn ms_import_snapshot_b64(b64 : String) -> String {
  match @moonsearch.SearchEngine::from_snapshot_base64(b64) {
    Ok(restored) => {
      state.engine = restored
      state.patch_ready = true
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
  state.patch_ready = false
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
      "# Gelisi/moonsearch/hybrid & codec\n\n## Fusion, Decay, MMR, IR Metrics & RAG Context\nfuse_hits (RRF/Linear/Z-Score), fuse_ranked_lists (N-way RRF), apply_decay (Exponential/Gaussian/Linear numeric & ISO-8601 date recency reranking), strict Hybrid DSL, rerank_mmr, build_rag_context, Filter DSL, facets, highlight_snippet, and NDCG/MRR/MAP/P@K/R@K metrics.\n\n## MSCH v3, MIVF & MPQ8 Binary Persistence\nencode_snapshot / decode_snapshot (Varint+Delta verified postings, lossless f64 or SQ8 vectors, CRC32, Base64), incremental MSCH v3 delta frames (encode_delta_snapshot / decode_delta_snapshot), MIVF zero-reclustering IVF snapshots, MPQ8 zero-retraining PQ8 snapshots, and RFC 8259 JSON export/import.",
      ["hybrid", "codec", "msch", "mivf", "mpq8", "decay", "rag", "api"],
      "en",
      "core",
    ),
    (
      "zh-api-handbook",
      "# MoonSearch 中文 API 速查\n\n## 中文词典分词、时效衰减与严格混合 DSL\n支持 CjkDict 双向最大匹配中文分词、中英同义词注册与扩展、Exponential/Gaussian/Linear 时效衰减重排、严格布尔/区间混合检索（search_hybrid_dsl）与多查询扇出融合。\n\n## 预过滤向量、PQ8 乘积量化与二进制持久化\n支持 HNSW/VP-Tree/IVF-Flat/SQ8/PQ8 预过滤向量检索（16x-64x 压缩），以及 MSCH v3（含增量 Delta 帧）、MIVF 与 MPQ8 零重训练二进制快照与 CRC32 校验。",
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
    Ok(n) => {
      if n > 0 {
        state.patch_ready = false
      }
      "{\"ok\":true,\"imported\":\{n},\"error\":\"\",\"stats\":\{ms_stats_json()}}"
    }
    Err(e) =>
      "{\"ok\":false,\"imported\":0,\"error\":\{json_escape(codec_error_message(e))},\"stats\":\{ms_stats_json()}}"
  }
}

///|
/// Split a multi-query input by newlines or commas, trimming and dropping empty entries.
fn split_query_list(text : String) -> Array[String] {
  let out : Array[String] = []
  let sb = StringBuilder()
  for c in text {
    if c == ',' || c == '，' || c == '\n' || c == '\r' {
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
/// Write the JSON fields of a `RagContext` payload without the outer braces.
fn write_rag_context_fields(
  sb : StringBuilder,
  ctx : @hybrid.RagContext,
) -> Unit {
  sb.write_string("\"prompt_text\":")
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
  sb.write_string("]")
}

///|
/// Execute a multi-query hybrid search (fan-out + N-way RRF + optional MMR) and
/// return JSON `{error, mode, queries, rrf_k, hits}` with highlighted snippets.
#export_name("ms_search_multi_query_json")
pub fn ms_search_multi_query_json(
  queries_csv : String,
  limit : Int32,
  lang_filter : String,
  tier_filter : String,
  mmr_lambda_x100 : Int32,
  use_synonyms : Bool,
  rrf_k : Double,
) -> String {
  let queries = split_query_list(queries_csv)
  let eff_limit = if limit <= 0 { 10 } else { limit }
  let filter = build_filter(lang_filter, tier_filter)
  let mmr : Double? = if mmr_lambda_x100 >= 0 && mmr_lambda_x100 < 100 {
    Some(mmr_lambda_x100.to_double() / 100.0)
  } else {
    None
  }
  let syns : @tokenizer.SynonymMap? = if use_synonyms {
    Some(state.engine.synonyms)
  } else {
    None
  }
  let eff_rrf_k = if rrf_k <= 0.0 { 60.0 } else { rrf_k }
  let hits = state.engine.search_multi_query_hybrid(
    queries,
    limit=eff_limit,
    rrf_k=eff_rrf_k,
    filter~,
    mmr_lambda=mmr,
    highlight=true,
    synonyms=syns,
  )
  let sb = StringBuilder()
  sb.write_string("{\"error\":\"\",\"mode\":\"multi_query_rrf\",\"queries\":")
  sb.write_string(format_string_array(queries))
  sb.write_string(",\"rrf_k\":")
  sb.write_string(eff_rrf_k.to_string())
  sb.write_string(",\"hits\":[")
  for i = 0; i < hits.length(); i = i + 1 {
    if i > 0 {
      sb.write_char(',')
    }
    let h = hits[i]
    sb.write_string(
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
  sb.write_string("]}")
  sb.to_string()
}

///|
/// Assemble a budget-constrained, cited LLM RAG context from multiple query
/// rewrites via Multi-Query hybrid fan-out (N-way RRF + optional MMR/synonyms).
#export_name("ms_retrieve_rag_multi_query_json")
pub fn ms_retrieve_rag_multi_query_json(
  queries_csv : String,
  limit : Int32,
  lang_filter : String,
  tier_filter : String,
  mmr_lambda_x100 : Int32,
  use_synonyms : Bool,
  max_chars : Int32,
) -> String {
  retrieve_rag_multi_query_json(
    queries_csv, limit, lang_filter, tier_filter, mmr_lambda_x100, use_synonyms,
    max_chars, false,
  )
}

///|
/// Take one fitting chunk per source per round in the cited RAG prompt.
#export_name("ms_retrieve_rag_multi_query_diverse_json")
pub fn ms_retrieve_rag_multi_query_diverse_json(
  queries_csv : String,
  limit : Int32,
  lang_filter : String,
  tier_filter : String,
  mmr_lambda_x100 : Int32,
  use_synonyms : Bool,
  max_chars : Int32,
) -> String {
  retrieve_rag_multi_query_json(
    queries_csv, limit, lang_filter, tier_filter, mmr_lambda_x100, use_synonyms,
    max_chars, true,
  )
}

///|
fn retrieve_rag_multi_query_json(
  queries_csv : String,
  limit : Int32,
  lang_filter : String,
  tier_filter : String,
  mmr_lambda_x100 : Int32,
  use_synonyms : Bool,
  max_chars : Int32,
  diverse_sources : Bool,
) -> String {
  let queries = split_query_list(queries_csv)
  let eff_limit = if limit <= 0 { 6 } else { limit }
  let eff_chars = if max_chars <= 0 { 1600 } else { max_chars }
  let filter = build_filter(lang_filter, tier_filter)
  let mmr : Double? = if mmr_lambda_x100 >= 0 && mmr_lambda_x100 < 100 {
    Some(mmr_lambda_x100.to_double() / 100.0)
  } else {
    None
  }
  let syns : @tokenizer.SynonymMap? = if use_synonyms {
    Some(state.engine.synonyms)
  } else {
    None
  }
  let ctx = state.engine.retrieve_rag_context_multi_query(
    queries,
    limit=eff_limit,
    diverse_sources~,
    filter~,
    mmr_lambda=mmr,
    synonyms=syns,
    context_config=@hybrid.RagContextConfig::new(
      max_chars=eff_chars,
      max_chunks=eff_limit,
    ),
  )
  let sb = StringBuilder()
  sb.write_string("{\"queries\":")
  sb.write_string(format_string_array(queries))
  sb.write_char(',')
  write_rag_context_fields(sb, ctx)
  sb.write_char('}')
  sb.to_string()
}

///|
/// One parsed evaluation case from the browser IR lab suite.
priv struct EvalSuiteCase {
  query : String
  rewrites : Array[String]
  relevance : Map[String, Double]
}

///|
/// Parse `doc_id:weight,...` relevance judgments into a graded relevance map.
fn parse_relevance_map(spec : String) -> Result[Map[String, Double], String] {
  let parts = split_csv(spec)
  if parts.is_empty() {
    return Err("empty relevance list")
  }
  let relevance : Map[String, Double] = Map([])
  for part in parts {
    match part.split_once(":") {
      Some((doc_view, weight_view)) => {
        let doc_id = doc_view.trim().to_owned()
        let weight_text = weight_view.trim().to_owned()
        if doc_id.length() == 0 {
          return Err("empty doc_id in relevance entry '\{part}'")
        }
        let weight : Double = @string.from_str(weight_text) catch {
          _ =>
            return Err(
              "invalid relevance weight '\{weight_text}' for doc '\{doc_id}'",
            )
        }
        if weight < 0.0 {
          return Err("relevance weight must be >= 0 for doc '\{doc_id}'")
        }
        relevance.set(doc_id, weight)
      }
      None => return Err("expected doc_id:weight, got '\{part}'")
    }
  }
  Ok(relevance)
}

///|
/// Parse a multi-line IR evaluation suite. Each non-comment line has the form
/// `single query || rewrite 1 | rewrite 2 || doc_id:weight,doc_id:weight`.
fn parse_eval_suite(spec : String) -> Result[Array[EvalSuiteCase], String] {
  let cases : Array[EvalSuiteCase] = []
  let mut line_no = 0
  for raw in spec.split("\n") {
    line_no += 1
    let line = raw.trim().to_owned()
    if line.length() == 0 || line.has_prefix("#") {
      continue
    }
    let parts : Array[String] = []
    for part in line.split("||") {
      parts.push(part.trim().to_owned())
    }
    if parts.length() != 3 {
      return Err(
        "line \{line_no}: expected 'single query || rewrite 1 | rewrite 2 || doc_id:weight,...'",
      )
    }
    let query = parts[0]
    if query.length() == 0 {
      return Err("line \{line_no}: empty single query")
    }
    let rewrites : Array[String] = []
    for part in parts[1].split("|") {
      let item = part.trim().to_owned()
      if item.length() > 0 {
        rewrites.push(item)
      }
    }
    if rewrites.is_empty() {
      rewrites.push(query)
    }
    let relevance = match parse_relevance_map(parts[2]) {
      Ok(map) => map
      Err(msg) => return Err("line \{line_no}: \{msg}")
    }
    cases.push({ query, rewrites, relevance, })
  }
  Ok(cases)
}

///|
fn write_eval_report_json(
  sb : StringBuilder,
  report : @hybrid.EvalReport,
) -> Unit {
  sb.write_string("{\"mean_ndcg\":")
  sb.write_string(report.mean_ndcg.to_string())
  sb.write_string(",\"mean_mrr\":")
  sb.write_string(report.mean_mrr.to_string())
  sb.write_string(",\"mean_map\":")
  sb.write_string(report.mean_map.to_string())
  sb.write_string(",\"mean_precision\":")
  sb.write_string(report.mean_precision.to_string())
  sb.write_string(",\"mean_recall\":")
  sb.write_string(report.mean_recall.to_string())
  sb.write_char('}')
}

///|
fn write_eval_delta_json(
  sb : StringBuilder,
  single : @hybrid.EvalReport,
  multi : @hybrid.EvalReport,
) -> Unit {
  sb.write_string("{\"ndcg\":")
  sb.write_string((multi.mean_ndcg - single.mean_ndcg).to_string())
  sb.write_string(",\"mrr\":")
  sb.write_string((multi.mean_mrr - single.mean_mrr).to_string())
  sb.write_string(",\"map\":")
  sb.write_string((multi.mean_map - single.mean_map).to_string())
  sb.write_string(",\"precision\":")
  sb.write_string((multi.mean_precision - single.mean_precision).to_string())
  sb.write_string(",\"recall\":")
  sb.write_string((multi.mean_recall - single.mean_recall).to_string())
  sb.write_char('}')
}

///|
fn write_ranked_hits_json(
  sb : StringBuilder,
  hits : Array[@hybrid.HybridHit],
) -> Unit {
  sb.write_char('[')
  for i = 0; i < hits.length(); i = i + 1 {
    if i > 0 {
      sb.write_char(',')
    }
    sb.write_string("{\"doc_id\":")
    sb.write_string(json_escape(hits[i].doc_id))
    sb.write_string(",\"score\":")
    sb.write_string(hits[i].score.to_string())
    sb.write_char('}')
  }
  sb.write_char(']')
}

///|
fn write_relevance_entries_json(
  sb : StringBuilder,
  relevance : Map[String, Double],
) -> Unit {
  let entries : Array[(String, Double)] = []
  for doc_id, weight in relevance {
    entries.push((doc_id, weight))
  }
  entries.sort_by(fn(a, b) { a.0.compare(b.0) })
  sb.write_char('[')
  for i = 0; i < entries.length(); i = i + 1 {
    if i > 0 {
      sb.write_char(',')
    }
    sb.write_string("{\"doc_id\":")
    sb.write_string(json_escape(entries[i].0))
    sb.write_string(",\"weight\":")
    sb.write_string(entries[i].1.to_string())
    sb.write_char('}')
  }
  sb.write_char(']')
}

///|
fn write_case_metrics_json(
  sb : StringBuilder,
  hits : Array[@hybrid.HybridHit],
  relevance : Map[String, Double],
  k : Int32,
) -> Unit {
  sb.write_string("{\"ndcg\":")
  sb.write_string(@hybrid.ndcg_at_k(hits, relevance, k~).to_string())
  sb.write_string(",\"mrr\":")
  sb.write_string(@hybrid.mrr_at_k(hits, relevance, k~).to_string())
  sb.write_string(",\"map\":")
  sb.write_string(@hybrid.average_precision(hits, relevance, k~).to_string())
  sb.write_string(",\"precision\":")
  sb.write_string(@hybrid.precision_at_k(hits, relevance, k~).to_string())
  sb.write_string(",\"recall\":")
  sb.write_string(@hybrid.recall_at_k(hits, relevance, k~).to_string())
  sb.write_char('}')
}

///|
fn format_eval_error_json(msg : String, k : Int32) -> String {
  let zero = @hybrid.evaluate_batch([], [], k~)
  let sb = StringBuilder()
  sb.write_string("{\"error\":")
  sb.write_string(json_escape(msg))
  sb.write_string(",\"k\":")
  sb.write_string(k.to_string())
  sb.write_string(",\"query_count\":0,\"single\":")
  write_eval_report_json(sb, zero)
  sb.write_string(",\"multi\":")
  write_eval_report_json(sb, zero)
  sb.write_string(",\"delta\":")
  write_eval_delta_json(sb, zero, zero)
  sb.write_string(",\"cases\":[]}")
  sb.to_string()
}

///|
/// Evaluate a multi-line IR suite with Single-Query hybrid retrieval vs
/// Multi-Query (rewrite fan-out + N-way RRF) and return JSON with macro-averaged
/// NDCG/MRR/MAP/P@K/R@K, deltas, and per-case rankings/metrics.
/// Suite line format: `single query || rewrite 1 | rewrite 2 || doc_id:weight,...`.
#export_name("ms_evaluate_batch_json")
pub fn ms_evaluate_batch_json(
  suite_spec : String,
  k : Int32,
  lang_filter : String,
  tier_filter : String,
  use_synonyms : Bool,
) -> String {
  let eff_k = if k <= 0 { 5 } else { k }
  let parsed = match parse_eval_suite(suite_spec) {
    Ok(cases) => cases
    Err(msg) => return format_eval_error_json(msg, eff_k)
  }
  if parsed.is_empty() {
    return format_eval_error_json("evaluation suite is empty", eff_k)
  }
  let filter = build_filter(lang_filter, tier_filter)
  let syns : @tokenizer.SynonymMap? = if use_synonyms {
    Some(state.engine.synonyms)
  } else {
    None
  }
  let cases : Array[@hybrid.EvalCase] = []
  let single_results : Array[Array[@hybrid.HybridHit]] = []
  let multi_results : Array[Array[@hybrid.HybridHit]] = []
  for spec in parsed {
    cases.push(@hybrid.EvalCase::new(spec.query, spec.relevance))
    single_results.push(
      state.engine.search_hybrid(
        spec.query,
        limit=eff_k,
        filter~,
        highlight=false,
        synonyms=syns,
      ),
    )
    multi_results.push(
      state.engine.search_multi_query_hybrid(
        spec.rewrites,
        limit=eff_k,
        filter~,
        highlight=false,
        synonyms=syns,
      ),
    )
  }
  let single_report = @hybrid.evaluate_batch(single_results, cases, k=eff_k)
  let multi_report = @hybrid.evaluate_batch(multi_results, cases, k=eff_k)
  let sb = StringBuilder()
  sb.write_string("{\"error\":\"\",\"k\":")
  sb.write_string(eff_k.to_string())
  sb.write_string(",\"query_count\":")
  sb.write_string(parsed.length().to_string())
  sb.write_string(",\"single\":")
  write_eval_report_json(sb, single_report)
  sb.write_string(",\"multi\":")
  write_eval_report_json(sb, multi_report)
  sb.write_string(",\"delta\":")
  write_eval_delta_json(sb, single_report, multi_report)
  sb.write_string(",\"cases\":[")
  for i = 0; i < parsed.length(); i = i + 1 {
    if i > 0 {
      sb.write_char(',')
    }
    let spec = parsed[i]
    sb.write_string("{\"query\":")
    sb.write_string(json_escape(spec.query))
    sb.write_string(",\"rewrites\":")
    sb.write_string(format_string_array(spec.rewrites))
    sb.write_string(",\"relevance\":")
    write_relevance_entries_json(sb, spec.relevance)
    sb.write_string(",\"single_ranked\":")
    write_ranked_hits_json(sb, single_results[i])
    sb.write_string(",\"multi_ranked\":")
    write_ranked_hits_json(sb, multi_results[i])
    sb.write_string(",\"single\":")
    write_case_metrics_json(sb, single_results[i], spec.relevance, eff_k)
    sb.write_string(",\"multi\":")
    write_case_metrics_json(sb, multi_results[i], spec.relevance, eff_k)
    sb.write_char('}')
  }
  sb.write_string("]}")
  sb.to_string()
}

///|
/// Upsert a document with an externally generated dense embedding supplied as
/// comma-separated floating-point values (e.g. a 384d Transformers.js BGE or
/// MiniLM vector). Returns `{"ok":true,"dim":N,"stats":{...}}` or an error JSON.
#export_name("ms_add_document_with_vector")
pub fn ms_add_document_with_vector(
  id : String,
  title : String,
  body : String,
  vector_csv : String,
  tags_csv : String,
  lang : String,
  tier : String,
) -> String {
  let vec = match parse_vector_csv(vector_csv) {
    Some(v) => v
    None =>
      return "{\"ok\":false,\"error\":\"invalid vector csv\",\"stats\":\{ms_stats_json()}}"
  }
  let meta : Map[String, String] = Map([])
  if lang.trim().to_owned().length() > 0 {
    meta.set("lang", lang.trim().to_owned())
  }
  if tier.trim().to_owned().length() > 0 {
    meta.set("tier", tier.trim().to_owned())
  }
  state.patch_ready = false
  state.engine.add_document_with_vector(
    id,
    title,
    body,
    vec,
    tags=split_csv(tags_csv),
    metadata=meta,
  )
  "{\"ok\":true,\"dim\":\{vec.length()},\"stats\":\{ms_stats_json()}}"
}

///|
/// Dense HNSW vector search using an externally generated query embedding
/// (comma-separated floats) with optional language/tier metadata filters.
#export_name("ms_search_vector_json")
pub fn ms_search_vector_json(
  query_vector_csv : String,
  limit : Int32,
  lang_filter : String,
  tier_filter : String,
) -> String {
  let eff_limit = if limit <= 0 { 10 } else { limit }
  let filter = build_filter(lang_filter, tier_filter)
  let qvec = match parse_vector_csv(query_vector_csv) {
    Some(v) => v
    None =>
      return format_search_result_json(
        "invalid query vector",
        "external_vector",
        [],
      )
  }
  let raw = match filter {
    Some(f) => state.engine.search_vector_filtered(qvec, f, limit=eff_limit)
    None => state.engine.search_vector(qvec, limit=eff_limit)
  }
  let items : Array[String] = []
  let mut rank = 0
  for h in raw {
    match state.engine.index.get_document(h.id) {
      Some(_) => {
        rank += 1
        items.push(
          format_hit_json(h.id, h.score, 0.0, h.score, -1, rank, [], ""),
        )
      }
      None => ()
    }
  }
  format_search_result_json("", "external_vector", items)
}

///|
/// Hybrid BM25F + external-embedding HNSW retrieval (RRF fusion) using an
/// externally generated query vector, with optional metadata filters and MMR.
#export_name("ms_search_hybrid_vector_json")
pub fn ms_search_hybrid_vector_json(
  query : String,
  query_vector_csv : String,
  limit : Int32,
  lang_filter : String,
  tier_filter : String,
  mmr_lambda_x100 : Int32,
) -> String {
  let eff_limit = if limit <= 0 { 10 } else { limit }
  let filter = build_filter(lang_filter, tier_filter)
  let qvec = match parse_vector_csv(query_vector_csv) {
    Some(v) => v
    None =>
      return format_search_result_json(
        "invalid query vector",
        "hybrid_external_vector",
        [],
      )
  }
  let mmr : Double? = if mmr_lambda_x100 >= 0 && mmr_lambda_x100 < 100 {
    Some(mmr_lambda_x100.to_double() / 100.0)
  } else {
    None
  }
  let hits = state.engine.search_hybrid(
    query,
    limit=eff_limit,
    filter~,
    mmr_lambda=mmr,
    highlight=true,
    query_vector=Some(qvec),
  )
  let items : Array[String] = []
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
  format_search_result_json("", "hybrid_external_vector", items)
}

///|
/// PQ8 product-quantized dense search over live vectors using an external query
/// embedding (comma-separated floats). Builds a deterministic compressed PQ8
/// index on demand and reports its `compression_ratio` alongside the hits.
#export_name("ms_search_vector_pq8_json")
pub fn ms_search_vector_pq8_json(
  query_vector_csv : String,
  limit : Int32,
  lang_filter : String,
  tier_filter : String,
) -> String {
  let eff_limit = if limit <= 0 { 10 } else { limit }
  let filter = build_filter(lang_filter, tier_filter)
  let qvec = match parse_vector_csv(query_vector_csv) {
    Some(v) => v
    None =>
      return format_search_result_json(
        "invalid query vector",
        "external_vector_pq8",
        [],
      )
  }
  let entries : Array[(String, Array[Double])] = []
  for pair in state.engine.vector_index.live_entries() {
    let pass = match filter {
      Some(f) =>
        match state.engine.index.get_document(pair.0) {
          Some(doc) => f.matches(doc)
          None => false
        }
      None => true
    }
    if pass && !pair.1.is_empty() {
      entries.push(pair)
    }
  }
  if entries.is_empty() {
    return format_search_result_json(
      "",
      "external_vector_pq8",
      [],
      extra_fields=",\"compression_ratio\":1.0",
    )
  }
  let pq = @vector.PqIndex::build(
    entries,
    config=@vector.PqConfig::new(m=8, ksub=16, max_iters=10),
  )
  let raw = pq.search(qvec, k=eff_limit)
  let items : Array[String] = []
  let mut rank = 0
  for h in raw {
    match state.engine.index.get_document(h.id) {
      Some(_) => {
        rank += 1
        items.push(
          format_hit_json(h.id, h.score, 0.0, h.score, -1, rank, [], ""),
        )
      }
      None => ()
    }
  }
  format_search_result_json(
    "",
    "external_vector_pq8",
    items,
    extra_fields=",\"compression_ratio\":\{pq.compression_ratio()}",
  )
}
