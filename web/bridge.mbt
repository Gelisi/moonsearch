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
  let (title, tags, lang, tier) = match
    state.engine.index.get_document(doc_id) {
    Some(doc) =>
      (
        doc.title,
        doc.tags,
        doc.metadata.get("lang").unwrap_or(""),
        doc.metadata.get("tier").unwrap_or(""),
      )
    None => (doc_id, [], "", "")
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
/// Varint+Delta posting compression ratio, and MSCH binary snapshot byte size).
#export_name("ms_stats_json")
pub fn ms_stats_json() -> String {
  let ratio = @codec.posting_compression_ratio(state.engine.index)
  let snap_len = state.engine.to_snapshot_bytes().length()
  "{\"doc_count\":\{state.engine.doc_count()},\"vector_count\":\{state.engine.vector_count()},\"vocab_size\":\{state.engine.vocab_size()},\"posting_compression_ratio\":\{ratio},\"snapshot_bytes\":\{snap_len}}"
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
  let seed : Array[(String, String, String, Array[String], String, String)] = [
    (
      "moonsearch-arch",
      "MoonSearch Hybrid Retrieval Architecture",
      "MoonSearch is a pure zero-dependency MoonBit embedded search and RAG engine combining BM25F inverted indexing, Query DSL parsing, HNSW-lite vector search, Reciprocal Rank Fusion, and MMR diversity reranking.",
      ["moonbit", "rag", "wasm", "hybrid"],
      "en",
      "core",
    ),
    (
      "bm25f-ranking",
      "Multi-Field BM25F and Positional Phrase Search",
      "Okapi BM25F applies field-level length normalization and weights title hits higher than body occurrences. Positional posting lists enable exact phrase queries and bounded proximity slop matching.",
      ["bm25", "inverted-index", "search"],
      "en",
      "core",
    ),
    (
      "query-dsl-guide",
      "Boolean Query DSL, Wildcards, and Fuzzy Matching",
      "The recursive-descent parser supports AND, OR, NOT precedence, field selectors like title:wasm or lang:zh, prefix wildcards (tok*), Damerau-Levenshtein fuzzy edits (retrival~1), and term boosts (^2.5).",
      ["dsl", "parser", "fuzzy"],
      "en",
      "guide",
    ),
    (
      "vector-hnsw-vptree",
      "Pure MoonBit HNSW-Lite, Exact VP-Tree, and SQ8 Quantization",
      "Dense retrieval supports Cosine, Dot, L2, and L1 metrics. VP-Tree guarantees 100% exact Recall@K with triangle-inequality pruning, HNSW-lite accelerates high-dimensional ANN search, and SQ8 compresses float64 vectors by 8x.",
      ["vector", "hnsw", "vptree", "sq8"],
      "en",
      "core",
    ),
    (
      "rag-mmr-diversity",
      "Preventing Redundant RAG Context Windows with MMR",
      "Maximal Marginal Relevance (MMR) balances query relevance against pairwise cosine similarity across already-selected chunks so LLM context windows avoid repeating near-duplicate passages.",
      ["rag", "mmr", "rerank"],
      "en",
      "guide",
    ),
    (
      "binary-codec-msch",
      "Compact MSCH Binary Snapshots with Varint, Delta, and CRC32",
      "Index persistence uses LEB128 varints and sorted DocID/position delta compression inside a versioned MSCH binary envelope protected by an IEEE 802.3 CRC32 integrity checksum and Base64 transport.",
      ["codec", "persistence", "crc32"],
      "en",
      "core",
    ),
    (
      "zh-hybrid-engine",
      "纯 MoonBit 中英双语混合搜索引擎设计",
      "MoonSearch 零外部依赖，内置中英双语分词器（支持中文单字与二元语法滑动窗口、英文 Porter 词干提取与停用词表），可直接编译为极小体积的 WASM 与 JS 模块在浏览器完全离线运行。",
      ["中文", "moonbit", "wasm", "混合检索"],
      "zh",
      "core",
    ),
    (
      "zh-rag-chunker",
      "Markdown 标题感知 RAG 文档切片与高亮摘要",
      "面向大模型知识库的文档分块器自动识别 Markdown 多级标题面包屑，保护代码块不被截断，按中英文句界进行滑动重叠切分，并在召回后生成无标签冲突的上下文高亮摘要。",
      ["中文", "rag", "切片", "高亮"],
      "zh",
      "guide",
    ),
    (
      "zh-vector-quantize",
      "浏览器离线向量检索：VP-Tree、HNSW 与 SQ8 标量量化",
      "无需后端向量数据库即可在客户端执行语义召回。内置确定性字符 N-gram 哈希向量化器，并支持导入外部 BGE 或 OpenAI 向量进行余弦相似度检索与混合排序。",
      ["中文", "向量", "hnsw", "离线"],
      "zh",
      "core",
    ),
    (
      "zh-snapshot-storage",
      "索引持久化与防篡改校验：MSCH 快照与 JSON 互操作",
      "通过 LEB128 变长整数与差值编码压缩倒排表，结合 CRC32 校验和与 Base64 编码，一键存入浏览器 LocalStorage 或 IndexedDB，刷新页面毫秒级无损恢复全部文档与向量。",
      ["中文", "持久化", "快照"],
      "zh",
      "guide",
    ),
  ]
  for item in seed {
    let meta : Map[String, String] = Map([])
    meta.set("lang", item.4)
    meta.set("tier", item.5)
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
/// Execute a search query in the selected retrieval mode and return JSON:
/// `mode` in `"hybrid_rrf" | "hybrid_linear" | "hybrid_zscore" | "bm25" | "tfidf" | "dsl" | "semantic" | "fuzzy" | "phrase"`.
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
  let eff_limit = if limit <= 0 { 10 } else { limit }
  let filter = build_filter(lang_filter, tier_filter)
  let mmr : Double? = if mmr_lambda_x100 >= 0 && mmr_lambda_x100 < 100 {
    Some(mmr_lambda_x100.to_double() / 100.0)
  } else {
    None
  }
  let q_terms = state.engine.index.tokenizer.terms(query)

  let items : Array[String] = []
  let mut err_msg = ""

  if mode == "hybrid_rrf" || mode == "hybrid_linear" || mode == "hybrid_zscore" {
    let strategy : @hybrid.FusionStrategy = if mode == "hybrid_linear" {
      Linear(lexical_weight=0.6, vector_weight=0.4)
    } else if mode == "hybrid_zscore" {
      ZScore(lexical_weight=0.6, vector_weight=0.4)
    } else {
      @hybrid.FusionStrategy::default_rrf()
    }
    let hits = state.engine.search_hybrid(
      query,
      limit=eff_limit,
      strategy~,
      filter~,
      mmr_lambda=mmr,
      highlight=true,
    )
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
  } else if mode == "dsl" {
    match state.engine.search_dsl(query, limit=eff_limit * 2) {
      Err(e) => err_msg = "\{e.message} (at offset \{e.position})"
      Ok(raw) => {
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
              let snip = @hybrid.highlight_snippet(
                doc.body,
                if h.matched_terms.is_empty() {
                  q_terms
                } else {
                  h.matched_terms
                },
                tokenizer=state.engine.index.tokenizer,
              )
              items.push(
                format_hit_json(
                  h.doc_id,
                  h.score,
                  h.score,
                  0.0,
                  rank,
                  -1,
                  h.matched_terms,
                  snip,
                ),
              )
              if items.length() >= eff_limit {
                break
              }
            }
            None => ()
          }
        }
      }
    }
  } else if mode == "semantic" {
    let raw = state.engine.search_semantic(query, limit=eff_limit * 2)
    let mut rank = 0
    for h in raw {
      match state.engine.index.get_document(h.id) {
        Some(doc) => {
          let pass = match filter {
            Some(f) => f.matches(doc)
            None => true
          }
          if !pass {
            continue
          }
          rank += 1
          let snip = @hybrid.highlight_snippet(
            doc.body,
            q_terms,
            tokenizer=state.engine.index.tokenizer,
          )
          items.push(
            format_hit_json(h.id, h.score, 0.0, h.score, -1, rank, [], snip),
          )
          if items.length() >= eff_limit {
            break
          }
        }
        None => ()
      }
    }
  } else {
    let raw = if mode == "tfidf" {
      state.engine.search(
        query,
        limit=eff_limit * 2,
        model=@inverted.ScoringModel::TfIdf,
      )
    } else if mode == "fuzzy" {
      state.engine.search_fuzzy(query, max_edits=1, limit=eff_limit * 2)
    } else if mode == "phrase" {
      state.engine.search_phrase(query, slop=1, limit=eff_limit * 2)
    } else {
      state.engine.search(query, limit=eff_limit * 2)
    }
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
          let snip = @hybrid.highlight_snippet(
            doc.body,
            if h.matched_terms.is_empty() {
              q_terms
            } else {
              h.matched_terms
            },
            tokenizer=state.engine.index.tokenizer,
          )
          items.push(
            format_hit_json(
              h.doc_id,
              h.score,
              h.score,
              0.0,
              rank,
              -1,
              h.matched_terms,
              snip,
            ),
          )
          if items.length() >= eff_limit {
            break
          }
        }
        None => ()
      }
    }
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
