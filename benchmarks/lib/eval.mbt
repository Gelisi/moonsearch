///|
/// Retrieval configurations compared by the benchmark suite.
#derive(Eq, Debug)
pub(all) enum BenchMode {
  Bm25
  Bm25Plus
  HybridRrf
  HybridSynonyms
  HybridSynonymsMmr
}

///|
pub fn BenchMode::label(self : BenchMode) -> String {
  match self {
    Bm25 => "BM25F"
    Bm25Plus => "BM25+"
    HybridRrf => "Hybrid RRF"
    HybridSynonyms => "Hybrid RRF + Synonyms"
    HybridSynonymsMmr => "Hybrid RRF + Syn + MMR(0.6)"
  }
}

///|
fn lexical_to_hybrid(
  hits : Array[@inverted.SearchHit],
) -> Array[@hybrid.HybridHit] {
  let out : Array[@hybrid.HybridHit] = []
  let mut rank = 0
  for h in hits {
    rank += 1
    out.push({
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
  out
}

///|
/// Execute one benchmark query under the requested retrieval configuration.
pub fn run_query(
  engine : @moonsearch.SearchEngine,
  query : String,
  k : Int32,
  mode : BenchMode,
) -> Array[@hybrid.HybridHit] {
  match mode {
    Bm25 =>
      lexical_to_hybrid(
        engine.search(query, limit=k, model=@inverted.ScoringModel::Bm25),
      )
    Bm25Plus =>
      lexical_to_hybrid(
        engine.search(
          query,
          limit=k,
          model=@inverted.ScoringModel::Bm25Plus(delta=1.0),
        ),
      )
    HybridRrf => engine.search_hybrid(query, limit=k, highlight=false)
    HybridSynonyms =>
      engine.search_hybrid(
        query,
        limit=k,
        highlight=false,
        synonyms=Some(engine.synonyms),
      )
    HybridSynonymsMmr =>
      engine.search_hybrid(
        query,
        limit=k,
        highlight=false,
        mmr_lambda=Some(0.6),
        synonyms=Some(engine.synonyms),
      )
  }
}

///|
/// Evaluate a retrieval configuration across the benchmark query suite with
/// macro-averaged NDCG@K, MRR@K, MAP@K, Precision@K, and Recall@K.
pub fn evaluate_mode(
  engine : @moonsearch.SearchEngine,
  queries : Array[BenchQuery],
  k : Int32,
  mode : BenchMode,
) -> @hybrid.EvalReport {
  let results : Array[Array[@hybrid.HybridHit]] = []
  let cases : Array[@hybrid.EvalCase] = []
  for q in queries {
    results.push(run_query(engine, q.query, k, mode))
    cases.push(@hybrid.EvalCase::new(q.query, q.relevance))
  }
  @hybrid.evaluate_batch(results, cases, k~)
}

///|
/// Linear-interpolated percentile (p in [0, 1]) without mutating `values`.
pub fn percentile(values : Array[Double], p : Double) -> Double {
  if values.is_empty() {
    return 0.0
  }
  let sorted = values.copy()
  sorted.sort_by(fn(a, b) { a.compare(b) })
  let clamped_p = p.clamp(min=0.0, max=1.0)
  let idx = ((sorted.length() - 1).to_double() * clamped_p)
    .to_int()
    .clamp(min=0, max=sorted.length() - 1)
  sorted[idx]
}
