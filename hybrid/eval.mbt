///|
/// A single query + graded relevance ground-truth judgment map (`doc_id -> rel >= 0`)
/// used by `evaluate_batch` and `SearchEngine::evaluate_retrieval`.
#derive(Eq, Debug)
pub(all) struct EvalCase {
  query : String
  relevance : Map[String, Double]
}

///|
/// Construct a benchmark evaluation case from a query string and relevance map.
pub fn EvalCase::new(
  query : String,
  relevance : Map[String, Double],
) -> EvalCase {
  { query, relevance, }
}

///|
/// Macro-averaged Information Retrieval evaluation metrics across an `EvalCase` suite.
#derive(Eq, Debug)
pub(all) struct EvalReport {
  query_count : Int32
  k : Int32
  mean_ndcg : Double
  mean_mrr : Double
  mean_map : Double
  mean_precision : Double
  mean_recall : Double
}

///|
/// Convert N-way `MultiChannelHit` results (e.g., from `fuse_ranked_lists` or
/// `SearchEngine::search_multi_query`) into `HybridHit` values so they can flow
/// seamlessly into `apply_decay`, `rerank_mmr`, `build_rag_context`, and IR metrics.
pub fn multi_channel_to_hybrid_hits(
  hits : Array[MultiChannelHit],
) -> Array[HybridHit] {
  let out : Array[HybridHit] = []
  for h in hits {
    let ch0_rank : Int32 = if h.channel_ranks.length() > 0 {
      h.channel_ranks[0]
    } else {
      -1
    }
    let ch1_rank : Int32 = if h.channel_ranks.length() > 1 {
      h.channel_ranks[1]
    } else {
      -1
    }
    out.push({
      doc_id: h.doc_id,
      score: h.score,
      lexical_score: h.score,
      vector_score: 0.0,
      lexical_rank: ch0_rank,
      vector_rank: ch1_rank,
      matched_terms: [],
      snippet: "",
    })
  }
  out
}

///|
/// Compute macro-averaged NDCG@K, MRR@K, MAP@K, Precision@K, and Recall@K across
/// aligned pairs of `(results[i], cases[i])`.
pub fn evaluate_batch(
  results : Array[Array[HybridHit]],
  cases : Array[EvalCase],
  k~ : Int32 = 10,
) -> EvalReport {
  let count = if results.length() < cases.length() {
    results.length()
  } else {
    cases.length()
  }
  if count <= 0 || k <= 0 {
    return {
      query_count: 0,
      k,
      mean_ndcg: 0.0,
      mean_mrr: 0.0,
      mean_map: 0.0,
      mean_precision: 0.0,
      mean_recall: 0.0,
    }
  }
  let mut sum_ndcg = 0.0
  let mut sum_mrr = 0.0
  let mut sum_map = 0.0
  let mut sum_p = 0.0
  let mut sum_r = 0.0
  for i = 0; i < count; i = i + 1 {
    let hits = results[i]
    let rel = cases[i].relevance
    sum_ndcg += ndcg_at_k(hits, rel, k~)
    sum_mrr += mrr_at_k(hits, rel, k~)
    sum_map += average_precision(hits, rel, k~)
    sum_p += precision_at_k(hits, rel, k~)
    sum_r += recall_at_k(hits, rel, k~)
  }
  let n = count.to_double()
  {
    query_count: count,
    k,
    mean_ndcg: sum_ndcg / n,
    mean_mrr: sum_mrr / n,
    mean_map: sum_map / n,
    mean_precision: sum_p / n,
    mean_recall: sum_r / n,
  }
}
