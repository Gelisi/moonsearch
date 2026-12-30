///|
/// Unified embedded search & RAG retrieval engine facade combining:
/// - Bilingual CJK/EN tokenizer & Porter stemmer
/// - Markdown heading-aware RAG chunker
/// - Multi-field BM25F / TF-IDF positional inverted index
/// - Full-text Query DSL parser & evaluator
/// - Embedded HNSW-lite vector index + deterministic bilingual hash embedder
pub struct SearchEngine {
  index : @inverted.InvertedIndex
  chunker_config : @chunker.ChunkerConfig
  vector_index : @vector.HnswIndex
  embedder : @vector.HashEmbedder
  synonyms : @tokenizer.SynonymMap
  mut base_snapshot_crc : UInt32?
}

///|
pub fn SearchEngine::new(
  tokenizer_config~ : @tokenizer.TokenizerConfig = @tokenizer.TokenizerConfig::default(),
  bm25_config~ : @inverted.Bm25Config = @inverted.Bm25Config::default(),
  chunker_config~ : @chunker.ChunkerConfig = @chunker.ChunkerConfig::default(),
  vector_dim~ : Int32 = 128,
  hnsw_config~ : @vector.HnswConfig = @vector.HnswConfig::default(),
  synonyms~ : @tokenizer.SynonymMap = @tokenizer.SynonymMap::default_tech(),
) -> SearchEngine {
  let tok = @tokenizer.Tokenizer::new(config=tokenizer_config)
  {
    index: @inverted.InvertedIndex::new(tokenizer=tok, bm25=bm25_config),
    chunker_config,
    vector_index: @vector.HnswIndex::new(config=hnsw_config),
    embedder: @vector.HashEmbedder::new(dim=vector_dim, tokenizer=tok),
    synonyms,
    base_snapshot_crc: None,
  }
}

///|
/// Register a bidirectional synonym equivalence group on this engine's default synonym map.
pub fn SearchEngine::register_synonym_group(
  self : SearchEngine,
  terms : Array[String],
) -> Unit {
  self.synonyms.add_group(terms)
}

///|
/// Register a one-way synonym expansion rule (`source -> expansions`) on this engine's default synonym map.
pub fn SearchEngine::register_synonym_rule(
  self : SearchEngine,
  source : String,
  expansions : Array[String],
) -> Unit {
  self.synonyms.add_rule(source, expansions)
}

///|
/// Index or update a single structured document in both the inverted index
/// and the embedded vector index (using the built-in bilingual hash embedder).
pub fn SearchEngine::add_document(
  self : SearchEngine,
  id : String,
  title : String,
  body : String,
  tags~ : Array[String] = [],
  metadata~ : Map[String, String] = Map([]),
) -> Unit {
  self.index.upsert(@inverted.Document::new(id, title, body, tags~, metadata~))
  let vec = self.embedder.embed_document(title, body, tags~)
  self.vector_index.upsert(id, vec)
}

///|
/// Index or update a structured document with an externally supplied dense embedding vector.
pub fn SearchEngine::add_document_with_vector(
  self : SearchEngine,
  id : String,
  title : String,
  body : String,
  embedding : Array[Double],
  tags~ : Array[String] = [],
  metadata~ : Map[String, String] = Map([]),
) -> Unit {
  self.index.upsert(@inverted.Document::new(id, title, body, tags~, metadata~))
  self.vector_index.upsert(id, embedding)
}

///|
/// Batch-insert or update an array of structured documents into both the
/// inverted index and embedded vector index. Returns the number indexed.
pub fn SearchEngine::add_documents(
  self : SearchEngine,
  docs : Array[@inverted.Document],
) -> Int32 {
  for doc in docs {
    self.add_document(
      doc.id,
      doc.title,
      doc.body,
      tags=doc.tags,
      metadata=doc.metadata,
    )
  }
  docs.length()
}

///|
/// Retrieve an active document by ID.
pub fn SearchEngine::get_document(
  self : SearchEngine,
  doc_id : String,
) -> @inverted.Document? {
  self.index.get_document(doc_id)
}

///|
/// Return all currently active document IDs in insertion/slot order.
pub fn SearchEngine::all_doc_ids(self : SearchEngine) -> Array[String] {
  let out : Array[String] = []
  for doc in self.index.live_documents() {
    out.push(doc.id)
  }
  out
}

///|
/// Merge another `SearchEngine` shard (both inverted index documents and dense
/// vector entries) into `self`. Preserves externally supplied custom vectors
/// from `other`. Returns the number of merged documents.
pub fn SearchEngine::merge(
  self : SearchEngine,
  other : SearchEngine,
  overwrite~ : Bool = true,
) -> Int32 {
  let mut merged = 0
  for doc in other.index.live_documents() {
    if !overwrite && self.index.get_document(doc.id) is Some(_) {
      continue
    }
    match other.vector_index.get_vector(doc.id) {
      Some(vec) =>
        self.add_document_with_vector(
          doc.id,
          doc.title,
          doc.body,
          vec,
          tags=doc.tags,
          metadata=doc.metadata,
        )
      None =>
        self.add_document(
          doc.id,
          doc.title,
          doc.body,
          tags=doc.tags,
          metadata=doc.metadata,
        )
    }
    merged += 1
  }
  merged
}

///|
/// Per-chunk counts for replacing a Markdown source. Positions are identified
/// by parent ID and chunk index, so a moved section can count as updated.
#derive(Eq, Debug)
pub(all) struct MarkdownUpdate {
  added : Int32
  updated : Int32
  unchanged : Int32
  removed : Int32
}

///|
priv struct MarkdownChanges {
  chunks : Array[@chunker.Chunk]
  report : MarkdownUpdate
  written : Array[@inverted.Document]
  deleted : Array[String]
}

///|
/// One diff drives both live indexes and the optional delta frame.
fn SearchEngine::replace_markdown(
  self : SearchEngine,
  doc_id : String,
  markdown : String,
  tags : Array[String],
) -> MarkdownChanges {
  let chunks = @chunker.chunk_markdown(
    doc_id,
    markdown,
    config=self.chunker_config,
  )
  let deleted = self.index.markdown_chunk_ids(doc_id, start=chunks.length())
  let written : Array[@inverted.Document] = []
  let mut added = 0
  for c in chunks {
    let cid = "\{doc_id}#\{c.chunk_index}"
    let title = if c.headings.is_empty() {
      doc_id
    } else {
      c.headings[c.headings.length() - 1]
    }
    let meta = Map([
      ("parent_doc", doc_id),
      ("chunk_index", c.chunk_index.to_string()),
    ])
    let doc = @inverted.Document::new(cid, title, c.text, tags~, metadata=meta)
    match self.get_document(cid) {
      None => added += 1
      Some(old) =>
        if old == doc && self.vector_index.get_vector(cid) is Some(_) {
          continue
        }
    }
    self.index.upsert(doc)
    self.vector_index.upsert(
      cid,
      self.embedder.embed_document(title, c.text, tags~),
    )
    written.push(doc)
  }
  // Preserve the same operation order as apply_delta_snapshot_bytes.
  for id in deleted {
    ignore(self.remove(id))
  }
  let report : MarkdownUpdate = {
    added,
    updated: written.length() - added,
    unchanged: chunks.length() - written.length(),
    removed: deleted.length(),
  }
  { chunks, report, written, deleted, }
}

///|
/// Replace a Markdown source in both indexes. Reuse unchanged chunks and
/// remove obsolete ones, including all chunks when the source becomes empty.
/// Generated document IDs of the form "doc_id#N" are reserved for this source.
pub fn SearchEngine::add_markdown(
  self : SearchEngine,
  doc_id : String,
  markdown : String,
  tags~ : Array[String] = [],
) -> Array[@chunker.Chunk] {
  self.replace_markdown(doc_id, markdown, tags).chunks
}

///|
/// Replace a Markdown source, reporting new, changed, reused and removed chunks.
pub fn SearchEngine::update_markdown(
  self : SearchEngine,
  doc_id : String,
  markdown : String,
  tags~ : Array[String] = [],
) -> MarkdownUpdate {
  self.replace_markdown(doc_id, markdown, tags).report
}

///|
/// Update both indexes and emit only changed chunks and deleted IDs as an
/// MSCH v3 frame. First export or restore a shared full snapshot, then use
/// only delta writes until the next checkpoint. Even a no-op emits a frame
/// and advances the chain. Omit vectors to re-embed on a matching replica.
pub fn SearchEngine::update_markdown_delta_bytes(
  self : SearchEngine,
  doc_id : String,
  markdown : String,
  tags~ : Array[String] = [],
  include_vectors~ : Bool = true,
) -> (MarkdownUpdate, Array[Byte]) {
  let changes = self.replace_markdown(doc_id, markdown, tags)
  let frame = self.to_delta_snapshot_bytes(
    changes.written,
    deleted_ids=changes.deleted,
    include_vectors~,
  )
  (changes.report, frame)
}

///|
/// Base64 transport for update_markdown_delta_bytes, with identical semantics.
pub fn SearchEngine::update_markdown_delta_base64(
  self : SearchEngine,
  doc_id : String,
  markdown : String,
  tags~ : Array[String] = [],
  include_vectors~ : Bool = true,
) -> (MarkdownUpdate, String) {
  let (report, frame) = self.update_markdown_delta_bytes(
    doc_id,
    markdown,
    tags~,
    include_vectors~,
  )
  (report, @codec.encode_base64(frame))
}

///|
/// Remove every live chunk of a Markdown source from both indexes.
/// Return the number removed. Missing parents are a no-op.
pub fn SearchEngine::remove_markdown(
  self : SearchEngine,
  doc_id : String,
) -> Int32 {
  let ids = self.index.markdown_chunk_ids(doc_id)
  for id in ids {
    ignore(self.remove(id))
  }
  ids.length()
}

///|
/// Full-text BM25F (default) or TF-IDF search.
pub fn SearchEngine::search(
  self : SearchEngine,
  query : String,
  limit~ : Int32 = 10,
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
) -> Array[@inverted.SearchHit] {
  self.index.search(query, limit~, model~)
}

///|
/// Explain per-term BM25F or TF-IDF scoring contributions for a single document.
pub fn SearchEngine::explain(
  self : SearchEngine,
  doc_id : String,
  query : String,
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
) -> @inverted.ScoreExplanation? {
  self.index.explain(doc_id, query, model~)
}

///|
/// Bilingual synonym-expanded full-text search.
/// Uses the engine's registered synonym map by default (seeded with `SynonymMap::default_tech()`),
/// or an explicit `synonyms` map when provided.
pub fn SearchEngine::search_with_synonyms(
  self : SearchEngine,
  query : String,
  synonyms? : @tokenizer.SynonymMap,
  synonym_weight~ : Double = 0.65,
  limit~ : Int32 = 10,
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
) -> Array[@inverted.SearchHit] {
  let syn_map = match synonyms {
    Some(custom) => custom
    None => self.synonyms
  }
  self.index.search_with_synonyms(
    query,
    syn_map,
    synonym_weight~,
    limit~,
    model~,
  )
}

///|
/// Suggest corpus-grounded spelling corrections ("Did You Mean?") for misspelled query terms.
pub fn SearchEngine::did_you_mean(
  self : SearchEngine,
  query : String,
  max_edits~ : Int32 = 2,
) -> @inverted.SpellSuggestion? {
  self.index.suggest_correction(query, max_edits~)
}

///|
/// Exact phrase or proximity search.
pub fn SearchEngine::search_phrase(
  self : SearchEngine,
  phrase : String,
  slop~ : Int32 = 0,
  limit~ : Int32 = 10,
) -> Array[@inverted.SearchHit] {
  self.index.search_phrase(phrase, slop~, limit~)
}

///|
/// Typo-tolerant fuzzy search.
pub fn SearchEngine::search_fuzzy(
  self : SearchEngine,
  query : String,
  max_edits~ : Int32 = 1,
  limit~ : Int32 = 10,
) -> Array[@inverted.SearchHit] {
  self.index.search_fuzzy(query, max_edits~, limit~)
}

///|
/// Execute a structured Query DSL expression (boolean AND/OR/NOT, field selectors,
/// quoted phrases with slop, prefix wildcards, fuzzy edit distance, and term boosts).
pub fn SearchEngine::search_dsl(
  self : SearchEngine,
  dsl : String,
  limit~ : Int32 = 10,
  options~ : @query.ParseOptions = @query.ParseOptions::default(),
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
) -> Result[Array[@inverted.SearchHit], @query.ParseError] {
  @query.execute_query(self.index, dsl, limit~, options~, model~)
}

///|
/// Execute a Query DSL expression leniently (gracefully falls back to bag-of-words
/// if the user input contains incomplete quotes or unbalanced parentheses).
pub fn SearchEngine::search_dsl_lenient(
  self : SearchEngine,
  dsl : String,
  limit~ : Int32 = 10,
  options~ : @query.ParseOptions = @query.ParseOptions::default(),
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
) -> Array[@inverted.SearchHit] {
  @query.execute_query_lenient(self.index, dsl, limit~, options~, model~)
}

///|
/// Prefix autocomplete suggestions.
pub fn SearchEngine::suggest(
  self : SearchEngine,
  prefix : String,
  limit~ : Int32 = 8,
) -> Array[String] {
  self.index.suggest(prefix, limit~)
}

///|
/// Approximate nearest-neighbor vector search using a raw dense query embedding.
pub fn SearchEngine::search_vector(
  self : SearchEngine,
  query_vector : Array[Double],
  limit~ : Int32 = 10,
  ef~ : Int32 = 0,
) -> Array[@vector.VectorHit] {
  self.vector_index.search(query_vector, k=limit, ef~)
}

///|
/// Built-in semantic vector search using the embedded bilingual hash embedder.
pub fn SearchEngine::search_semantic(
  self : SearchEngine,
  query : String,
  limit~ : Int32 = 10,
  ef~ : Int32 = 0,
) -> Array[@vector.VectorHit] {
  let qvec = self.embedder.embed(query)
  self.vector_index.search(qvec, k=limit, ef~)
}

///|
/// Pre-filtered dense vector search using a structured `@hybrid.Filter` predicate.
pub fn SearchEngine::search_vector_filtered(
  self : SearchEngine,
  query_vector : Array[Double],
  filter : @hybrid.Filter,
  limit~ : Int32 = 10,
  ef~ : Int32 = 0,
) -> Array[@vector.VectorHit] {
  let pred = fn(doc_id : String) -> Bool {
    match self.index.get_document(doc_id) {
      Some(doc) => filter.matches(doc)
      None => false
    }
  }
  self.vector_index.search_filtered(query_vector, pred, k=limit, ef~)
}

///|
/// Pre-filtered semantic vector search using the built-in bilingual hash embedder
/// and a structured `@hybrid.Filter` predicate.
pub fn SearchEngine::search_semantic_filtered(
  self : SearchEngine,
  query : String,
  filter : @hybrid.Filter,
  limit~ : Int32 = 10,
  ef~ : Int32 = 0,
) -> Array[@vector.VectorHit] {
  let qvec = self.embedder.embed(query)
  self.search_vector_filtered(qvec, filter, limit~, ef~)
}

///|
/// Rerank an array of `HybridHit`s by applying a numeric or ISO-8601 date decay
/// curve over metadata field `key`.
pub fn SearchEngine::rerank_with_decay(
  self : SearchEngine,
  hits : Array[@hybrid.HybridHit],
  key : String,
  config : @hybrid.DecayConfig,
) -> Array[@hybrid.HybridHit] {
  if hits.is_empty() {
    return []
  }
  let docs : Map[String, @inverted.Document] = Map([])
  for h in hits {
    match self.index.get_document(h.doc_id) {
      Some(doc) => docs.set(h.doc_id, doc)
      None => ()
    }
  }
  @hybrid.apply_decay(hits, docs, key, config)
}

///|
fn SearchEngine::finish_hybrid_pipeline(
  self : SearchEngine,
  raw_lex : Array[@inverted.SearchHit],
  q_terms : Array[String],
  embed_text : String?,
  limit : Int32,
  strategy : @hybrid.FusionStrategy,
  filter : @hybrid.Filter?,
  allowed_ids : Map[String, Bool]?,
  decay : (String, @hybrid.DecayConfig)?,
  mmr_lambda : Double?,
  highlight : Bool,
  highlight_config : @hybrid.HighlightConfig,
  query_vector : Array[Double]?,
) -> Array[@hybrid.HybridHit] {
  if limit <= 0 || self.doc_count() == 0 {
    return []
  }
  let cand_k = if limit * 4 > 40 { limit * 4 } else { 40 }
  let qvec_opt : Array[Double]? = match query_vector {
    Some(v) => Some(v)
    None =>
      match embed_text {
        Some(text) =>
          if text.trim().length() > 0 {
            Some(self.embedder.embed(text))
          } else {
            None
          }
        None => None
      }
  }
  let filtered_vec : Array[@vector.VectorHit] = match qvec_opt {
    None => []
    Some(qvec) =>
      match (filter, allowed_ids) {
        (None, None) => self.vector_index.search(qvec, k=cand_k)
        (Some(f), None) => {
          let pred = fn(doc_id : String) -> Bool {
            match self.index.get_document(doc_id) {
              Some(doc) => f.matches(doc)
              None => false
            }
          }
          self.vector_index.search_filtered(qvec, pred, k=cand_k)
        }
        (None, Some(allowed)) => {
          let pred = fn(doc_id : String) -> Bool { allowed.contains(doc_id) }
          self.vector_index.search_filtered(qvec, pred, k=cand_k)
        }
        (Some(f), Some(allowed)) => {
          let pred = fn(doc_id : String) -> Bool {
            if !allowed.contains(doc_id) {
              return false
            }
            match self.index.get_document(doc_id) {
              Some(doc) => f.matches(doc)
              None => false
            }
          }
          self.vector_index.search_filtered(qvec, pred, k=cand_k)
        }
      }
  }
  let filtered_lex : Array[@inverted.SearchHit] = match filter {
    None => raw_lex
    Some(f) => {
      let acc : Array[@inverted.SearchHit] = []
      for h in raw_lex {
        match self.index.get_document(h.doc_id) {
          Some(doc) =>
            if f.matches(doc) {
              acc.push(h)
              if acc.length() >= cand_k {
                break
              }
            }
          None => ()
        }
      }
      acc
    }
  }
  let pool_limit = match (mmr_lambda, decay) {
    (Some(_), _) | (_, Some(_)) => cand_k
    (None, None) => limit
  }
  let fused = @hybrid.fuse_hits(
    filtered_lex,
    filtered_vec,
    strategy~,
    limit=pool_limit,
  )
  self.post_process_hits(
    fused, q_terms, limit, decay, mmr_lambda, highlight, highlight_config,
  )
}

///|
fn SearchEngine::post_process_hits(
  self : SearchEngine,
  hits : Array[@hybrid.HybridHit],
  q_terms : Array[String],
  limit : Int32,
  decay : (String, @hybrid.DecayConfig)?,
  mmr_lambda : Double?,
  highlight : Bool,
  highlight_config : @hybrid.HighlightConfig,
) -> Array[@hybrid.HybridHit] {
  let decayed = match decay {
    None => hits
    Some((key, cfg)) => self.rerank_with_decay(hits, key, cfg)
  }
  let ranked = match mmr_lambda {
    None =>
      if decayed.length() > limit {
        let trimmed : Array[@hybrid.HybridHit] = []
        for i = 0; i < limit; i = i + 1 {
          trimmed.push(decayed[i])
        }
        trimmed
      } else {
        decayed
      }
    Some(lam) => {
      let vec_map : Map[String, Array[Double]] = Map([])
      for h in decayed {
        match self.vector_index.get_vector(h.doc_id) {
          Some(v) => vec_map.set(h.doc_id, v)
          None => ()
        }
      }
      @hybrid.rerank_mmr(decayed, vec_map, lambda=lam, limit~)
    }
  }
  if !highlight {
    return ranked
  }
  let out : Array[@hybrid.HybridHit] = []
  for h in ranked {
    let snippet = match self.index.get_document(h.doc_id) {
      Some(doc) =>
        @hybrid.highlight_snippet(
          doc.body,
          q_terms,
          tokenizer=self.index.tokenizer,
          config=highlight_config,
        )
      None => ""
    }
    out.push({
      doc_id: h.doc_id,
      score: h.score,
      lexical_score: h.lexical_score,
      vector_score: h.vector_score,
      lexical_rank: h.lexical_rank,
      vector_rank: h.vector_rank,
      matched_terms: h.matched_terms,
      snippet,
    })
  }
  out
}

///|
fn SearchEngine::run_hybrid_dsl_node(
  self : SearchEngine,
  node : @query.QueryNode,
  limit : Int32,
  strategy : @hybrid.FusionStrategy,
  filter : @hybrid.Filter?,
  decay : (String, @hybrid.DecayConfig)?,
  mmr_lambda : Double?,
  highlight : Bool,
  highlight_config : @hybrid.HighlightConfig,
  query_vector : Array[Double]?,
  model : @inverted.ScoringModel,
  strict_dsl : Bool,
) -> Array[@hybrid.HybridHit] {
  if limit <= 0 || self.doc_count() == 0 {
    return []
  }
  let cand_k = if limit * 4 > 40 { limit * 4 } else { 40 }
  let lex_cand_k = if strict_dsl || filter is Some(_) {
    self.doc_count()
  } else {
    cand_k
  }
  let raw_lex = @query.execute_node(self.index, node, limit=lex_cand_k, model~)
  let allowed_ids : Map[String, Bool]? = if strict_dsl {
    if raw_lex.is_empty() {
      return []
    }
    let m : Map[String, Bool] = Map([])
    for h in raw_lex {
      m.set(h.doc_id, true)
    }
    Some(m)
  } else {
    None
  }
  let positive_terms = node.extract_terms()
  let embed_text : String? = if positive_terms.is_empty() {
    None
  } else {
    let sb = StringBuilder()
    for i = 0; i < positive_terms.length(); i = i + 1 {
      if i > 0 {
        sb.write_char(' ')
      }
      sb.write_string(positive_terms[i])
    }
    Some(sb.to_string())
  }
  self.finish_hybrid_pipeline(
    raw_lex, positive_terms, embed_text, limit, strategy, filter, allowed_ids, decay,
    mmr_lambda, highlight, highlight_config, query_vector,
  )
}

///|
/// Look past a run of chunks from the same source without making candidate
/// expansion unbounded. The caller's limit still caps the final citation count.
fn SearchEngine::rag_pool_size(
  self : SearchEngine,
  limit : Int32,
  diverse_sources : Bool,
) -> Int32 {
  if !diverse_sources || limit <= 0 {
    return limit
  }
  let n = self.doc_count()
  let base = limit.min(n)
  base + (base.min(8) * 3).min(n - base)
}

///|
/// Only extend the shortlist with hits supported by a lexical match. Otherwise
/// a low-ranked vector neighbour can displace a relevant passage solely by
/// belonging to another source. Keep semantic hits inside the original limit.
fn rag_shortlist(
  hits : Array[@hybrid.HybridHit],
  limit : Int32,
  matched : (@hybrid.HybridHit) -> Bool,
) -> Array[@hybrid.HybridHit] {
  if hits.length() <= limit {
    return hits
  }
  let shortlist = []
  for rank, h in hits {
    if rank < limit || matched(h) {
      shortlist.push(h)
    }
  }
  shortlist
}

///|
fn SearchEngine::build_rag_context_from_hits(
  self : SearchEngine,
  hits : Array[@hybrid.HybridHit],
  context_config : @hybrid.RagContextConfig,
  limit : Int32,
  diverse_sources : Bool,
) -> @hybrid.RagContext {
  let docs : Map[String, @inverted.Document] = Map([])
  for h in hits {
    match self.index.get_document(h.doc_id) {
      Some(doc) => docs.set(h.doc_id, doc)
      None => ()
    }
  }
  let config = if diverse_sources {
    { ..context_config, max_chunks: context_config.max_chunks.min(limit), }
  } else {
    context_config
  }
  @hybrid.build_rag_context(hits, docs, config~, diverse_sources~)
}

///|
/// Unified hybrid RAG retrieval combining BM25F / BM25+ / TF-IDF lexical retrieval
/// and HNSW vector search via RRF / Linear / Z-Score fusion, optional bilingual synonym
/// expansion, optional metadata filtering, optional MMR diversity reranking, and
/// bilingual context-window match highlighting.
pub fn SearchEngine::search_hybrid(
  self : SearchEngine,
  query : String,
  limit~ : Int32 = 10,
  strategy~ : @hybrid.FusionStrategy = @hybrid.FusionStrategy::default_rrf(),
  filter~ : @hybrid.Filter? = None,
  decay~ : (String, @hybrid.DecayConfig)? = None,
  mmr_lambda~ : Double? = None,
  highlight~ : Bool = true,
  highlight_config~ : @hybrid.HighlightConfig = @hybrid.HighlightConfig::default(),
  query_vector~ : Array[Double]? = None,
  synonyms~ : @tokenizer.SynonymMap? = None,
  synonym_weight~ : Double = 0.65,
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
) -> Array[@hybrid.HybridHit] {
  if limit <= 0 || self.doc_count() == 0 {
    return []
  }
  let cand_k = if limit * 4 > 40 { limit * 4 } else { 40 }
  let lex_cand_k = match filter {
    Some(_) => self.doc_count()
    None => cand_k
  }
  let raw_lex = match synonyms {
    Some(syn) =>
      self.index.search_with_synonyms(
        query,
        syn,
        synonym_weight~,
        limit=lex_cand_k,
        model~,
      )
    None => self.index.search(query, limit=lex_cand_k, model~)
  }
  let expanded_terms : Array[String] = match synonyms {
    Some(syn) => {
      let pairs = syn.expand_query(
        query,
        tokenizer=self.index.tokenizer,
        synonym_weight~,
      )
      let acc : Array[String] = []
      for p in pairs {
        acc.push(p.0)
      }
      acc
    }
    None => self.index.tokenizer.terms(query)
  }
  let embed_text = match synonyms {
    Some(_) => {
      let sb = StringBuilder()
      sb.write_string(query)
      for t in expanded_terms {
        sb.write_char(' ')
        sb.write_string(t)
      }
      Some(sb.to_string())
    }
    None => Some(query)
  }
  self.finish_hybrid_pipeline(
    raw_lex,
    expanded_terms,
    embed_text,
    limit,
    strategy,
    filter,
    None,
    decay,
    mmr_lambda,
    highlight,
    highlight_config,
    query_vector,
  )
}

///|
/// Hybrid retrieval powered by a structured Lucene Query DSL expression (boolean
/// AND/OR/NOT, field selectors, numeric/date ranges, quoted phrases with slop,
/// wildcards, fuzzy terms, and boosts) fused with semantic HNSW vector search.
/// Only non-negated AST terms are embedded and highlighted.
/// Pass `strict_dsl=true` to constrain vector candidates exclusively to documents
/// satisfying the full DSL expression (preventing negated or out-of-range docs
/// from entering via the semantic channel).
pub fn SearchEngine::search_hybrid_dsl(
  self : SearchEngine,
  dsl : String,
  limit~ : Int32 = 10,
  strategy~ : @hybrid.FusionStrategy = @hybrid.FusionStrategy::default_rrf(),
  filter~ : @hybrid.Filter? = None,
  decay~ : (String, @hybrid.DecayConfig)? = None,
  mmr_lambda~ : Double? = None,
  highlight~ : Bool = true,
  highlight_config~ : @hybrid.HighlightConfig = @hybrid.HighlightConfig::default(),
  query_vector~ : Array[Double]? = None,
  options~ : @query.ParseOptions = @query.ParseOptions::default(),
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
  strict_dsl~ : Bool = false,
) -> Result[Array[@hybrid.HybridHit], @query.ParseError] {
  match @query.parse_query(dsl, options~) {
    Ok(node) =>
      Ok(
        self.run_hybrid_dsl_node(
          node, limit, strategy, filter, decay, mmr_lambda, highlight, highlight_config,
          query_vector, model, strict_dsl,
        ),
      )
    Err(e) => Err(e)
  }
}

///|
/// Lenient Query DSL + HNSW hybrid retrieval (falls back gracefully on malformed
/// quotes or unbalanced parentheses instead of returning a `ParseError`).
pub fn SearchEngine::search_hybrid_dsl_lenient(
  self : SearchEngine,
  dsl : String,
  limit~ : Int32 = 10,
  strategy~ : @hybrid.FusionStrategy = @hybrid.FusionStrategy::default_rrf(),
  filter~ : @hybrid.Filter? = None,
  decay~ : (String, @hybrid.DecayConfig)? = None,
  mmr_lambda~ : Double? = None,
  highlight~ : Bool = true,
  highlight_config~ : @hybrid.HighlightConfig = @hybrid.HighlightConfig::default(),
  query_vector~ : Array[Double]? = None,
  options~ : @query.ParseOptions = @query.ParseOptions::default(),
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
  strict_dsl~ : Bool = false,
) -> Array[@hybrid.HybridHit] {
  let node = @query.parse_query_lenient(dsl, options~)
  self.run_hybrid_dsl_node(
    node, limit, strategy, filter, decay, mmr_lambda, highlight, highlight_config,
    query_vector, model, strict_dsl,
  )
}

///|
/// One-shot RAG retrieval pipeline: executes hybrid RRF/MMR search (with optional
/// metadata filtering, numeric/recency decay, bilingual synonym expansion, and
/// configurable lexical scoring model) and assembles the resulting chunks into a
/// budget-constrained, parent-ordered, cited LLM context window.
/// Set `diverse_sources=true` to look beyond the top `limit` hits and take
/// one fitting chunk per source per round, preserving that order in the prompt.
/// Only hits with lexical evidence can enter from beyond the original limit.
pub fn SearchEngine::retrieve_rag_context(
  self : SearchEngine,
  query : String,
  limit~ : Int32 = 8,
  strategy~ : @hybrid.FusionStrategy = @hybrid.FusionStrategy::default_rrf(),
  filter~ : @hybrid.Filter? = None,
  decay~ : (String, @hybrid.DecayConfig)? = None,
  mmr_lambda~ : Double? = Some(0.7),
  synonyms~ : @tokenizer.SynonymMap? = None,
  synonym_weight~ : Double = 0.65,
  query_vector~ : Array[Double]? = None,
  context_config~ : @hybrid.RagContextConfig = @hybrid.RagContextConfig::default(),
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
  diverse_sources~ : Bool = false,
) -> @hybrid.RagContext {
  let hits = self.search_hybrid(
    query,
    limit=self.rag_pool_size(limit, diverse_sources),
    strategy~,
    filter~,
    decay~,
    mmr_lambda~,
    highlight=false,
    query_vector~,
    synonyms~,
    synonym_weight~,
    model~,
  )
  let candidates = rag_shortlist(hits, limit, h => h.lexical_rank > 0)
  self.build_rag_context_from_hits(
    candidates, context_config, limit, diverse_sources,
  )
}

///|
/// One-shot structured Query DSL + Vector RAG retrieval pipeline returning a
/// budget-constrained, parent-ordered, cited LLM context window.
/// Set `diverse_sources=true` to look beyond the top `limit` hits and take
/// one fitting chunk per source per round, preserving that order in the prompt.
/// Only hits with lexical evidence can enter from beyond the original limit.
pub fn SearchEngine::retrieve_rag_context_dsl(
  self : SearchEngine,
  dsl : String,
  limit~ : Int32 = 8,
  strategy~ : @hybrid.FusionStrategy = @hybrid.FusionStrategy::default_rrf(),
  filter~ : @hybrid.Filter? = None,
  decay~ : (String, @hybrid.DecayConfig)? = None,
  mmr_lambda~ : Double? = Some(0.7),
  query_vector~ : Array[Double]? = None,
  options~ : @query.ParseOptions = @query.ParseOptions::default(),
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
  strict_dsl~ : Bool = false,
  context_config~ : @hybrid.RagContextConfig = @hybrid.RagContextConfig::default(),
  diverse_sources~ : Bool = false,
) -> Result[@hybrid.RagContext, @query.ParseError] {
  match
    self.search_hybrid_dsl(
      dsl,
      limit=self.rag_pool_size(limit, diverse_sources),
      strategy~,
      filter~,
      decay~,
      mmr_lambda~,
      highlight=false,
      query_vector~,
      options~,
      model~,
      strict_dsl~,
    ) {
    Ok(hits) =>
      Ok(
        self.build_rag_context_from_hits(
          rag_shortlist(hits, limit, h => h.lexical_rank > 0),
          context_config,
          limit,
          diverse_sources,
        ),
      )
    Err(e) => Err(e)
  }
}

///|
/// Multi-Query RAG fan-out: executes hybrid retrieval for each query rewrite in
/// `queries` (e.g., EN/ZH translations or HyDE expansions) and fuses all result
/// lists via N-way Reciprocal Rank Fusion (`@hybrid.fuse_ranked_lists`).
pub fn SearchEngine::search_multi_query(
  self : SearchEngine,
  queries : Array[String],
  limit~ : Int32 = 10,
  rrf_k~ : Double = 60.0,
  filter~ : @hybrid.Filter? = None,
  synonyms~ : @tokenizer.SynonymMap? = None,
) -> Array[@hybrid.MultiChannelHit] {
  if queries.is_empty() || limit <= 0 || self.doc_count() == 0 {
    return []
  }
  let per_q_limit = if limit * 3 > 30 { limit * 3 } else { 30 }
  let channels : Array[(Array[String], Double)] = []
  for q in queries {
    let hits = self.search_hybrid(
      q,
      limit=per_q_limit,
      filter~,
      highlight=false,
      synonyms~,
    )
    let ids : Array[String] = []
    for h in hits {
      ids.push(h.doc_id)
    }
    channels.push((ids, 1.0))
  }
  @hybrid.fuse_ranked_lists(channels, k=rrf_k, limit~)
}

///|
/// Multi-Query RAG hybrid search returning full `HybridHit` results with optional
/// recency/numeric decay, MMR diversity reranking, and `<mark>` snippet highlighting
/// across the union of all query rewrite terms.
pub fn SearchEngine::search_multi_query_hybrid(
  self : SearchEngine,
  queries : Array[String],
  limit~ : Int32 = 10,
  rrf_k~ : Double = 60.0,
  strategy~ : @hybrid.FusionStrategy = @hybrid.FusionStrategy::default_rrf(),
  filter~ : @hybrid.Filter? = None,
  decay~ : (String, @hybrid.DecayConfig)? = None,
  mmr_lambda~ : Double? = None,
  highlight~ : Bool = true,
  highlight_config~ : @hybrid.HighlightConfig = @hybrid.HighlightConfig::default(),
  synonyms~ : @tokenizer.SynonymMap? = None,
  synonym_weight~ : Double = 0.65,
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
) -> Array[@hybrid.HybridHit] {
  self.run_multi_query_hybrid(
    queries,
    original_limit=limit,
    limit~,
    rrf_k~,
    strategy~,
    filter~,
    decay~,
    mmr_lambda~,
    highlight~,
    highlight_config~,
    synonyms~,
    synonym_weight~,
    model~,
  )
}

///|
fn SearchEngine::run_multi_query_hybrid(
  self : SearchEngine,
  queries : Array[String],
  limit~ : Int32,
  rrf_k~ : Double,
  strategy~ : @hybrid.FusionStrategy,
  filter~ : @hybrid.Filter?,
  decay~ : (String, @hybrid.DecayConfig)?,
  mmr_lambda~ : Double?,
  highlight~ : Bool,
  highlight_config~ : @hybrid.HighlightConfig,
  synonyms~ : @tokenizer.SynonymMap?,
  synonym_weight~ : Double,
  model~ : @inverted.ScoringModel,
  original_limit~ : Int32,
) -> Array[@hybrid.HybridHit] {
  if queries.is_empty() || limit <= 0 || self.doc_count() == 0 {
    return []
  }
  let cand_k = if limit * 4 > 40 { limit * 4 } else { 40 }
  let matched : Map[String, Bool] = Map([])
  let channels : Array[(Array[String], Double)] = []
  let union_terms : Array[String] = []
  let seen_terms : Map[String, Bool] = Map([])
  for q in queries {
    let hits = self.search_hybrid(
      q,
      limit=cand_k,
      strategy~,
      filter~,
      highlight=false,
      synonyms~,
      synonym_weight~,
      model~,
    )
    let ids : Array[String] = []
    for h in hits {
      ids.push(h.doc_id)
      // N-way RRF stores rewrite ranks, so record lexical evidence beforehand.
      if limit > original_limit && h.lexical_rank > 0 {
        matched.set(h.doc_id, true)
      }
    }
    channels.push((ids, 1.0))
    if highlight {
      for t in self.index.tokenizer.terms(q) {
        if seen_terms.get(t) is None {
          seen_terms.set(t, true)
          union_terms.push(t)
        }
      }
    }
  }
  let pool_limit = match (mmr_lambda, decay) {
    (Some(_), _) | (_, Some(_)) => cand_k
    (None, None) => limit
  }
  let fused_multi = @hybrid.fuse_ranked_lists(
    channels,
    k=rrf_k,
    limit=pool_limit,
  )
  let base_hits = @hybrid.multi_channel_to_hybrid_hits(fused_multi)
  let ranked = self.post_process_hits(
    base_hits, union_terms, limit, decay, mmr_lambda, highlight, highlight_config,
  )
  rag_shortlist(ranked, original_limit, h => matched.contains(h.doc_id))
}

///|
/// One-shot Multi-Query RAG context builder: fans out across query rewrites (e.g.,
/// bilingual EN/ZH translations or HyDE expansions), fuses via N-way RRF, applies
/// optional recency decay and MMR diversity reranking, and assembles a
/// budget-constrained, parent-ordered, cited LLM prompt context window.
/// Set `diverse_sources=true` to look beyond the top `limit` hits and take
/// one fitting chunk per source per round, preserving that order in the prompt.
/// Only hits with lexical evidence can enter from beyond the original limit.
pub fn SearchEngine::retrieve_rag_context_multi_query(
  self : SearchEngine,
  queries : Array[String],
  limit~ : Int32 = 8,
  rrf_k~ : Double = 60.0,
  strategy~ : @hybrid.FusionStrategy = @hybrid.FusionStrategy::default_rrf(),
  filter~ : @hybrid.Filter? = None,
  decay~ : (String, @hybrid.DecayConfig)? = None,
  mmr_lambda~ : Double? = Some(0.7),
  synonyms~ : @tokenizer.SynonymMap? = None,
  synonym_weight~ : Double = 0.65,
  context_config~ : @hybrid.RagContextConfig = @hybrid.RagContextConfig::default(),
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
  diverse_sources~ : Bool = false,
) -> @hybrid.RagContext {
  let hits = self.run_multi_query_hybrid(
    queries,
    original_limit=limit,
    highlight_config=@hybrid.HighlightConfig::default(),
    limit=self.rag_pool_size(limit, diverse_sources),
    rrf_k~,
    strategy~,
    filter~,
    decay~,
    mmr_lambda~,
    highlight=false,
    synonyms~,
    synonym_weight~,
    model~,
  )
  self.build_rag_context_from_hits(hits, context_config, limit, diverse_sources)
}

///|
/// Evaluate this `SearchEngine` quantitatively against a suite of `EvalCase`
/// queries and graded relevance judgments, returning macro-averaged
/// NDCG@K, MRR@K, MAP@K, Precision@K, and Recall@K.
pub fn SearchEngine::evaluate_retrieval(
  self : SearchEngine,
  cases : Array[@hybrid.EvalCase],
  k~ : Int32 = 10,
  strategy~ : @hybrid.FusionStrategy = @hybrid.FusionStrategy::default_rrf(),
  filter~ : @hybrid.Filter? = None,
  decay~ : (String, @hybrid.DecayConfig)? = None,
  mmr_lambda~ : Double? = None,
  synonyms~ : @tokenizer.SynonymMap? = None,
  synonym_weight~ : Double = 0.65,
  model~ : @inverted.ScoringModel = @inverted.ScoringModel::Bm25,
) -> @hybrid.EvalReport {
  if cases.is_empty() || k <= 0 {
    return @hybrid.evaluate_batch([], [], k~)
  }
  let results : Array[Array[@hybrid.HybridHit]] = []
  for c in cases {
    results.push(
      self.search_hybrid(
        c.query,
        limit=k,
        strategy~,
        filter~,
        decay~,
        mmr_lambda~,
        highlight=false,
        synonyms~,
        synonym_weight~,
        model~,
      ),
    )
  }
  @hybrid.evaluate_batch(results, cases, k~)
}

///|
/// Compute faceted value-frequency counts across live (optionally filtered) documents.
pub fn SearchEngine::facets(
  self : SearchEngine,
  keys : Array[String],
  filter~ : @hybrid.Filter? = None,
) -> Map[String, Array[@hybrid.FacetBucket]] {
  let docs = self.index.live_documents()
  let active = match filter {
    Some(f) => @hybrid.filter_documents(docs, f)
    None => docs
  }
  @hybrid.compute_facets(active, keys)
}

///|
pub fn SearchEngine::remove(self : SearchEngine, doc_id : String) -> Bool {
  let r1 = self.index.remove(doc_id)
  let r2 = self.vector_index.remove(doc_id)
  r1 || r2
}

///|
pub fn SearchEngine::compact(self : SearchEngine) -> Unit {
  self.index.compact()
  self.vector_index.compact()
}

///|
pub fn SearchEngine::doc_count(self : SearchEngine) -> Int32 {
  self.index.doc_count()
}

///|
pub fn SearchEngine::vector_count(self : SearchEngine) -> Int32 {
  self.vector_index.len()
}

///|
pub fn SearchEngine::vocab_size(self : SearchEngine) -> Int32 {
  self.index.vocab_size()
}

///|
/// Serialize the entire search engine (live documents, Varint+Delta compressed postings,
/// dense vector table, and CRC32 trailer) into a compact binary `"MSCH"` v3 snapshot.
/// Pass `quantize_vectors=true` to compress vectors with SQ8 scalar quantization.
/// Exporting also records the snapshot's CRC32 fingerprint on the engine so
/// subsequent `to_delta_snapshot_bytes` calls automatically chain onto it.
pub fn SearchEngine::to_snapshot_bytes(
  self : SearchEngine,
  quantize_vectors~ : Bool = false,
) -> Array[Byte] {
  let bytes = @codec.encode_snapshot(
    self.index,
    vectors=Some(self.vector_index),
    quantize_vectors~,
  )
  self.base_snapshot_crc = @codec.frame_checksum(bytes)
  bytes
}

///|
/// Serialize the search engine snapshot into a Base64 string suitable for browser
/// LocalStorage, JSON APIs, or text config storage.
pub fn SearchEngine::to_snapshot_base64(
  self : SearchEngine,
  quantize_vectors~ : Bool = false,
) -> String {
  @codec.encode_base64(self.to_snapshot_bytes(quantize_vectors~))
}

///|
/// Restore a `SearchEngine` losslessly from a binary `"MSCH"` snapshot after
/// verifying its magic header, version, and CRC32 checksum.
pub fn SearchEngine::from_snapshot_bytes(
  bytes : Array[Byte],
  tokenizer_config~ : @tokenizer.TokenizerConfig = @tokenizer.TokenizerConfig::default(),
  bm25_config~ : @inverted.Bm25Config = @inverted.Bm25Config::default(),
  chunker_config~ : @chunker.ChunkerConfig = @chunker.ChunkerConfig::default(),
  vector_dim~ : Int32 = 128,
  hnsw_config~ : @vector.HnswConfig = @vector.HnswConfig::default(),
) -> Result[SearchEngine, @codec.CodecError] {
  let snap = match @codec.decode_snapshot(bytes) {
    Ok(s) => s
    Err(e) => return Err(e)
  }
  let eff_dim = if !snap.vectors.is_empty() && !snap.vectors[0].1.is_empty() {
    snap.vectors[0].1.length()
  } else {
    vector_dim
  }
  let engine = SearchEngine::new(
    tokenizer_config~,
    bm25_config~,
    chunker_config~,
    vector_dim=eff_dim,
    hnsw_config~,
  )
  let vec_map : Map[String, Array[Double]] = Map([])
  for pair in snap.vectors {
    vec_map.set(pair.0, pair.1)
  }
  for doc in snap.documents {
    match vec_map.get(doc.id) {
      Some(v) =>
        engine.add_document_with_vector(
          doc.id,
          doc.title,
          doc.body,
          v,
          tags=doc.tags,
          metadata=doc.metadata,
        )
      None =>
        engine.add_document(
          doc.id,
          doc.title,
          doc.body,
          tags=doc.tags,
          metadata=doc.metadata,
        )
    }
  }
  engine.base_snapshot_crc = @codec.frame_checksum(bytes)
  Ok(engine)
}

///|
/// Restore a `SearchEngine` from a Base64-encoded `"MSCH"` binary snapshot.
pub fn SearchEngine::from_snapshot_base64(
  b64 : String,
  tokenizer_config~ : @tokenizer.TokenizerConfig = @tokenizer.TokenizerConfig::default(),
  bm25_config~ : @inverted.Bm25Config = @inverted.Bm25Config::default(),
  chunker_config~ : @chunker.ChunkerConfig = @chunker.ChunkerConfig::default(),
  vector_dim~ : Int32 = 128,
  hnsw_config~ : @vector.HnswConfig = @vector.HnswConfig::default(),
) -> Result[SearchEngine, @codec.CodecError] {
  match @codec.decode_base64(b64) {
    Ok(bytes) =>
      SearchEngine::from_snapshot_bytes(
        bytes,
        tokenizer_config~,
        bm25_config~,
        chunker_config~,
        vector_dim~,
        hnsw_config~,
      )
    Err(e) => Err(e)
  }
}

///|
/// Export all live documents in the engine as an RFC 8259 JSON array.
pub fn SearchEngine::export_json(self : SearchEngine) -> String {
  @codec.export_documents_json(self.index.live_documents())
}

///|
/// Import a JSON array of documents into the engine (indexing both lexical and vector stores).
/// Returns the number of imported documents.
pub fn SearchEngine::import_json(
  self : SearchEngine,
  json : String,
) -> Result[Int32, @codec.CodecError] {
  match @codec.import_documents_json(json) {
    Ok(docs) => {
      for doc in docs {
        self.add_document(
          doc.id,
          doc.title,
          doc.body,
          tags=doc.tags,
          metadata=doc.metadata,
        )
      }
      Ok(docs.length())
    }
    Err(e) => Err(e)
  }
}

///|
/// Report returned after applying one or more incremental `"MSCH"` v3 delta
/// frames to a `SearchEngine`.
#derive(Eq, Debug)
pub(all) struct DeltaApplyReport {
  added : Int32
  deleted : Int32
  missing_deleted : Int32
}

///|
/// Return the CRC32 fingerprint of the full snapshot or preceding delta frame
/// this engine currently builds on (`None` for freshly constructed engines).
pub fn SearchEngine::snapshot_base_checksum(self : SearchEngine) -> UInt32? {
  self.base_snapshot_crc
}

///|
/// Encode a lightweight incremental `"MSCH"` v3 delta frame from `documents` to
/// upsert and `deleted_ids` to soft-delete. Vectors for the upserted documents
/// are pulled from the engine's vector index unless `include_vectors=false`.
///
/// By default the frame is bound to the engine's current base fingerprint and
/// advances it to the new frame's CRC32, allowing sequential delta frames to
/// chain on top of one full snapshot.
pub fn SearchEngine::to_delta_snapshot_bytes(
  self : SearchEngine,
  documents : Array[@inverted.Document],
  deleted_ids~ : Array[String] = [],
  include_vectors~ : Bool = true,
  base_checksum~ : UInt32? = None,
) -> Array[Byte] {
  let bind_crc : UInt32? = match base_checksum {
    Some(c) => Some(c)
    None => self.base_snapshot_crc
  }
  let bytes = @codec.encode_delta_snapshot(
    documents,
    deleted_ids~,
    vectors=if include_vectors { Some(self.vector_index) } else { None },
    base_checksum=bind_crc,
  )
  self.base_snapshot_crc = @codec.frame_checksum(bytes)
  bytes
}

///|
/// Encode a lightweight incremental `"MSCH"` v3 delta frame as a Base64 string
/// for IndexedDB / Edge KV append logs.
pub fn SearchEngine::to_delta_snapshot_base64(
  self : SearchEngine,
  documents : Array[@inverted.Document],
  deleted_ids~ : Array[String] = [],
  include_vectors~ : Bool = true,
  base_checksum~ : UInt32? = None,
) -> String {
  @codec.encode_base64(
    self.to_delta_snapshot_bytes(
      documents,
      deleted_ids~,
      include_vectors~,
      base_checksum~,
    ),
  )
}

///|
/// Verify and apply an incremental `"MSCH"` v3 delta frame to this engine.
/// Upserted documents are indexed first (with embedded vectors when present),
/// then soft-delete IDs are removed (delete wins on conflicting IDs).
///
/// If both the frame and the engine carry base fingerprints they must match,
/// protecting against applying a delta to the wrong base snapshot. The
/// engine's base fingerprint advances to the applied frame's CRC32.
pub fn SearchEngine::apply_delta_snapshot_bytes(
  self : SearchEngine,
  bytes : Array[Byte],
) -> Result[DeltaApplyReport, @codec.CodecError] {
  let delta = match @codec.decode_delta_snapshot(bytes) {
    Ok(d) => d
    Err(e) => return Err(e)
  }
  if check_delta_base(self.base_snapshot_crc, delta) is Err(e) {
    return Err(e)
  }
  Ok(self.apply_verified_delta(delta, @codec.frame_checksum(bytes)))
}

///|
fn check_delta_base(
  base : UInt32?,
  delta : @codec.DeltaSnapshot,
) -> Result[Unit, @codec.CodecError] {
  if delta.base_checksum is Some(expected) &&
    base is Some(actual) &&
    expected != actual {
    return Err(@codec.ChecksumMismatch(expected~, actual~))
  }
  Ok(())
}

///|
fn SearchEngine::apply_verified_delta(
  self : SearchEngine,
  delta : @codec.DeltaSnapshot,
  checksum : UInt32?,
) -> DeltaApplyReport {
  let vec_map : Map[String, Array[Double]] = Map([])
  for pair in delta.vectors {
    vec_map.set(pair.0, pair.1)
  }
  for doc in delta.documents {
    match vec_map.get(doc.id) {
      Some(v) =>
        self.add_document_with_vector(
          doc.id,
          doc.title,
          doc.body,
          v,
          tags=doc.tags,
          metadata=doc.metadata,
        )
      None =>
        self.add_document(
          doc.id,
          doc.title,
          doc.body,
          tags=doc.tags,
          metadata=doc.metadata,
        )
    }
  }
  let mut deleted = 0
  let mut missing_deleted = 0
  for id in delta.deleted_ids {
    if self.remove(id) {
      deleted += 1
    } else {
      missing_deleted += 1
    }
  }
  self.base_snapshot_crc = checksum
  { added: delta.documents.length(), deleted, missing_deleted, }
}

///|
/// Decode a Base64 `"MSCH"` v3 delta frame and apply it to this engine.
pub fn SearchEngine::apply_delta_snapshot_base64(
  self : SearchEngine,
  b64 : String,
) -> Result[DeltaApplyReport, @codec.CodecError] {
  match @codec.decode_base64(b64) {
    Ok(bytes) => self.apply_delta_snapshot_bytes(bytes)
    Err(e) => Err(e)
  }
}

///|
/// Decode and verify the entire chain before mutating either index. On a
/// decode or checksum error the documents, vectors and base remain unchanged.
/// Memory use includes the decoded contents of all supplied frames.
pub fn SearchEngine::apply_delta_snapshots_bytes(
  self : SearchEngine,
  frames : Array[Array[Byte]],
) -> Result[DeltaApplyReport, @codec.CodecError] {
  let verified : Array[(@codec.DeltaSnapshot, UInt32?)] = []
  let mut base = self.base_snapshot_crc
  for bytes in frames {
    let delta = match @codec.decode_delta_snapshot(bytes) {
      Ok(d) => d
      Err(e) => return Err(e)
    }
    if check_delta_base(base, delta) is Err(e) {
      return Err(e)
    }
    base = @codec.frame_checksum(bytes)
    verified.push((delta, base))
  }
  let mut added = 0
  let mut deleted = 0
  let mut missing_deleted = 0
  for entry in verified {
    let report = self.apply_verified_delta(entry.0, entry.1)
    added += report.added
    deleted += report.deleted
    missing_deleted += report.missing_deleted
  }
  Ok({ added, deleted, missing_deleted, })
}
