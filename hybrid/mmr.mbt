///|
/// Maximal Marginal Relevance (MMR) diversity reranker (Carbonell & Goldstein, 1998).
/// Greedily balances relevance and novelty to eliminate near-duplicate RAG chunks:
/// `MMR(d) = lambda * norm_rel(d) - (1 - lambda) * max_{s in Selected} cos_sim(vec(d), vec(s))`.
///
/// - `lambda = 1.0` preserves strict relevance order.
/// - `lambda = 0.0` maximizes pure diversity.
/// - `lambda = 0.7` (default) keeps top relevance while demoting redundant passages.
pub fn rerank_mmr(
  hits : Array[HybridHit],
  vectors : Map[String, Array[Double]],
  lambda~ : Double = 0.7,
  limit~ : Int32 = 10,
) -> Array[HybridHit] {
  let n = hits.length()
  if n == 0 || limit <= 0 {
    return []
  }
  let clamped_lambda = if lambda < 0.0 {
    0.0
  } else if lambda > 1.0 {
    1.0
  } else {
    lambda
  }
  let target = if limit < n { limit } else { n }
  if clamped_lambda >= 1.0 - 1.0e-9 {
    let out : Array[HybridHit] = []
    for i = 0; i < target; i = i + 1 {
      out.push(hits[i])
    }
    return out
  }

  // Normalize relevance scores into [0, 1] while preserving relative ratios for non-negative scores
  let mut min_s = hits[0].score
  let mut max_s = hits[0].score
  for h in hits {
    if h.score < min_s {
      min_s = h.score
    }
    if h.score > max_s {
      max_s = h.score
    }
  }
  let norm_rel : Array[Double] = Array::make(n, 1.0)
  if min_s >= 0.0 && max_s > 1.0e-12 {
    for i = 0; i < n; i = i + 1 {
      norm_rel[i] = hits[i].score / max_s
    }
  } else {
    let span = max_s - min_s
    for i = 0; i < n; i = i + 1 {
      norm_rel[i] = if span <= 1.0e-12 {
        1.0
      } else {
        (hits[i].score - min_s) / span
      }
    }
  }

  let selected_indices : Array[Int32] = []
  let chosen : Array[Bool] = Array::make(n, false)

  // Always seed with highest-relevance hit
  selected_indices.push(0)
  chosen[0] = true

  // Each round only adds one vector. Keep the previous maximum so that
  // each candidate/selection pair is compared once, even in larger RAG pools.
  let max_similarity : Array[Double] = Array::make(n, 0.0)
  while selected_indices.length() < target {
    let last = selected_indices[selected_indices.length() - 1]
    let newest = vectors.get(hits[last].doc_id)
    let mut best_idx = -1
    let mut best_mmr = -1.0e300

    for i = 0; i < n; i = i + 1 {
      if chosen[i] {
        continue
      }
      match (newest, vectors.get(hits[i].doc_id)) {
        (Some(vs), Some(vi)) => {
          let sim = @vector.cosine_similarity(vi, vs)
          if sim > max_similarity[i] {
            max_similarity[i] = sim
          }
        }
        _ => ()
      }
      let mmr = clamped_lambda * norm_rel[i] -
        (1.0 - clamped_lambda) * max_similarity[i]
      if mmr > best_mmr {
        best_mmr = mmr
        best_idx = i
      }
    }

    if best_idx < 0 {
      break
    }
    selected_indices.push(best_idx)
    chosen[best_idx] = true
  }

  let out : Array[HybridHit] = []
  for idx in selected_indices {
    out.push(hits[idx])
  }
  out
}

///|
/// Measure mean pairwise cosine diversity (`1 - avg pairwise cosine similarity`)
/// across a list of selected document IDs. Higher values indicate greater diversity.
pub fn average_pairwise_diversity(
  ids : Array[String],
  vectors : Map[String, Array[Double]],
) -> Double {
  let vecs : Array[Array[Double]] = []
  for id in ids {
    match vectors.get(id) {
      Some(v) => vecs.push(v)
      None => ()
    }
  }
  let n = vecs.length()
  if n < 2 {
    return 0.0
  }
  let mut pairs = 0
  let mut sim_sum = 0.0
  for i = 0; i < n; i = i + 1 {
    for j = i + 1; j < n; j = j + 1 {
      sim_sum += @vector.cosine_similarity(vecs[i], vecs[j])
      pairs += 1
    }
  }
  if pairs == 0 {
    0.0
  } else {
    1.0 - sim_sum / pairs.to_double()
  }
}
