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
}

///|
pub fn SearchEngine::new(
  tokenizer_config~ : @tokenizer.TokenizerConfig = @tokenizer.TokenizerConfig::default(),
  bm25_config~ : @inverted.Bm25Config = @inverted.Bm25Config::default(),
  chunker_config~ : @chunker.ChunkerConfig = @chunker.ChunkerConfig::default(),
  vector_dim~ : Int32 = 128,
  hnsw_config~ : @vector.HnswConfig = @vector.HnswConfig::default(),
) -> SearchEngine {
  let tok = @tokenizer.Tokenizer::new(config=tokenizer_config)
  {
    index: @inverted.InvertedIndex::new(tokenizer=tok, bm25=bm25_config),
    chunker_config,
    vector_index: @vector.HnswIndex::new(config=hnsw_config),
    embedder: @vector.HashEmbedder::new(dim=vector_dim, tokenizer=tok),
  }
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
/// Automatically split a Markdown document into heading-aware RAG chunks and index every chunk
/// into both the inverted index and the embedded vector index.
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
    let vec = self.embedder.embed_document(title, c.text, tags~)
    self.vector_index.upsert(cid, vec)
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
pub fn SearchEngine::remove(self : SearchEngine, doc_id : String) -> Bool {
  let r1 = self.index.remove(doc_id)
  let r2 = self.vector_index.remove(doc_id)
  r1 || r2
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
pub fn SearchEngine::vector_count(self : SearchEngine) -> Int32 {
  self.vector_index.len()
}

///|
pub fn SearchEngine::vocab_size(self : SearchEngine) -> Int32 {
  self.index.vocab_size()
}
