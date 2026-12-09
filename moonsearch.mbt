///|
/// Unified embedded search & RAG retrieval engine facade.
pub struct SearchEngine {
  index : @inverted.InvertedIndex
  chunker_config : @chunker.ChunkerConfig
}

///|
pub fn SearchEngine::new(
  tokenizer_config~ : @tokenizer.TokenizerConfig = @tokenizer.TokenizerConfig::default(),
  bm25_config~ : @inverted.Bm25Config = @inverted.Bm25Config::default(),
  chunker_config~ : @chunker.ChunkerConfig = @chunker.ChunkerConfig::default(),
) -> SearchEngine {
  let tok = @tokenizer.Tokenizer::new(config=tokenizer_config)
  {
    index: @inverted.InvertedIndex::new(tokenizer=tok, bm25=bm25_config),
    chunker_config,
  }
}

///|
/// Index or update a single structured document.
pub fn SearchEngine::add_document(
  self : SearchEngine,
  id : String,
  title : String,
  body : String,
  tags~ : Array[String] = [],
  metadata~ : Map[String, String] = Map([]),
) -> Unit {
  self.index.upsert(@inverted.Document::new(id, title, body, tags~, metadata~))
}

///|
/// Automatically split a Markdown document into heading-aware RAG chunks and index every chunk.
/// Returns the generated chunks.
pub fn SearchEngine::add_markdown(
  self : SearchEngine,
  doc_id : String,
  markdown : String,
  tags~ : Array[String] = [],
) -> Array[@chunker.Chunk] {
  let chunks = @chunker.chunk_markdown(
    doc_id,
    markdown,
    config=self.chunker_config,
  )
  for c in chunks {
    let cid = "\{doc_id}#\{c.chunk_index}"
    let title = if c.headings.is_empty() {
      doc_id
    } else {
      c.headings[c.headings.length() - 1]
    }
    let meta : Map[String, String] = Map([])
    meta.set("parent_doc", doc_id)
    meta.set("chunk_index", c.chunk_index.to_string())
    self.index.upsert(
      @inverted.Document::new(cid, title, c.text, tags~, metadata=meta),
    )
  }
  chunks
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
pub fn SearchEngine::remove(self : SearchEngine, doc_id : String) -> Bool {
  self.index.remove(doc_id)
}

///|
pub fn SearchEngine::compact(self : SearchEngine) -> Unit {
  self.index.compact()
}

///|
pub fn SearchEngine::doc_count(self : SearchEngine) -> Int32 {
  self.index.doc_count()
}

///|
pub fn SearchEngine::vocab_size(self : SearchEngine) -> Int32 {
  self.index.vocab_size()
}
