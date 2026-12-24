///|
/// Rank / score fusion strategy for combining lexical (BM25F/TF-IDF) and dense vector hits.
#derive(Eq, Debug)
pub(all) enum FusionStrategy {
  /// Reciprocal Rank Fusion (Cormack et al., 2009):
  /// `score(d) = lex_weight / (k + rank_lex) + vec_weight / (k + rank_vec)`.
  Rrf(k~ : Double, lexical_weight~ : Double, vector_weight~ : Double)
  /// Min-max normalized linear weighted combination.
  Linear(lexical_weight~ : Double, vector_weight~ : Double)
  /// Mean/StdDev Z-score standardized weighted combination.
  ZScore(lexical_weight~ : Double, vector_weight~ : Double)
}

///|
/// Default balanced Reciprocal Rank Fusion (`k = 60.0`, equal weights `1.0 / 1.0`).
pub fn FusionStrategy::default_rrf() -> FusionStrategy {
  Rrf(k=60.0, lexical_weight=1.0, vector_weight=1.0)
}

///|
/// Unified hybrid search result exposing fused score, per-channel provenance,
/// ranks (`-1` if absent from a channel), matched lexical terms, and optional highlighted snippet.
#derive(Eq, Debug)
pub(all) struct HybridHit {
  doc_id : String
  score : Double
  lexical_score : Double
  vector_score : Double
  lexical_rank : Int32
  vector_rank : Int32
  matched_terms : Array[String]
  snippet : String
}

///|
fn normalize_minmax(values : Map[String, Double]) -> Map[String, Double] {
  let out : Map[String, Double] = Map([])
  if values.is_empty() {
    return out
  }
  let mut min_v = 1.0e300
  let mut max_v = -1.0e300
  for _, v in values {
    if v < min_v {
      min_v = v
    }
    if v > max_v {
      max_v = v
    }
  }
  let span = max_v - min_v
  for k, v in values {
    if span <= 1.0e-12 {
      out.set(k, if v > 0.0 { 1.0 } else { 0.0 })
    } else {
      out.set(k, (v - min_v) / span)
    }
  }
  out
}

///|
fn normalize_zscore(values : Map[String, Double]) -> Map[String, Double] {
  let out : Map[String, Double] = Map([])
  let n = values.length()
  if n == 0 {
    return out
  }
  let mut sum = 0.0
  for _, v in values {
    sum += v
  }
  let mean = sum / n.to_double()
  let mut var_acc = 0.0
  for _, v in values {
    let d = v - mean
    var_acc += d * d
  }
  let std = (var_acc / n.to_double()).sqrt()
  for k, v in values {
    if std <= 1.0e-12 {
      out.set(k, 0.5)
    } else {
      // Shift by +3.0 so standard scores stay cleanly positive for missing-channel comparison
      let z = (v - mean) / std + 3.0
      out.set(k, if z > 0.0 { z } else { 0.0 })
    }
  }
  out
}

///|
/// Combine ranked lexical hits and vector hits using RRF, Linear Min-Max, or Z-Score fusion.
pub fn fuse_hits(
  lexical : Array[@inverted.SearchHit],
  vector : Array[@vector.VectorHit],
  strategy~ : FusionStrategy = FusionStrategy::default_rrf(),
  limit~ : Int32 = 10,
) -> Array[HybridHit] {
  let lex_score_map : Map[String, Double] = Map([])
  let lex_rank_map : Map[String, Int32] = Map([])
  let lex_terms_map : Map[String, Array[String]] = Map([])
  let all_ids : Array[String] = []
  let seen : Map[String, Bool] = Map([])

  for i = 0; i < lexical.length(); i = i + 1 {
    let h = lexical[i]
    lex_score_map.set(h.doc_id, h.score)
    lex_rank_map.set(h.doc_id, i + 1)
    lex_terms_map.set(h.doc_id, h.matched_terms)
    if seen.get(h.doc_id) is None {
      seen.set(h.doc_id, true)
      all_ids.push(h.doc_id)
    }
  }

  let vec_score_map : Map[String, Double] = Map([])
  let vec_rank_map : Map[String, Int32] = Map([])
  for i = 0; i < vector.length(); i = i + 1 {
    let h = vector[i]
    vec_score_map.set(h.id, h.score)
    vec_rank_map.set(h.id, i + 1)
    if seen.get(h.id) is None {
      seen.set(h.id, true)
      all_ids.push(h.id)
    }
  }

  let fused : Array[HybridHit] = []
  match strategy {
    Rrf(k~, lexical_weight~, vector_weight~) => {
      let eff_k = if k > 0.0 { k } else { 60.0 }
      for id in all_ids {
        let lr = lex_rank_map.get(id).unwrap_or(-1)
        let vr = vec_rank_map.get(id).unwrap_or(-1)
        let mut s = 0.0
        if lr > 0 {
          s += lexical_weight / (eff_k + lr.to_double())
        }
        if vr > 0 {
          s += vector_weight / (eff_k + vr.to_double())
        }
        fused.push({
          doc_id: id,
          score: s,
          lexical_score: lex_score_map.get(id).unwrap_or(0.0),
          vector_score: vec_score_map.get(id).unwrap_or(0.0),
          lexical_rank: lr,
          vector_rank: vr,
          matched_terms: lex_terms_map.get(id).unwrap_or([]),
          snippet: "",
        })
      }
    }
    Linear(lexical_weight~, vector_weight~) => {
      let norm_l = normalize_minmax(lex_score_map)
      let norm_v = normalize_minmax(vec_score_map)
      for id in all_ids {
        let s = lexical_weight * norm_l.get(id).unwrap_or(0.0) +
          vector_weight * norm_v.get(id).unwrap_or(0.0)
        fused.push({
          doc_id: id,
          score: s,
          lexical_score: lex_score_map.get(id).unwrap_or(0.0),
          vector_score: vec_score_map.get(id).unwrap_or(0.0),
          lexical_rank: lex_rank_map.get(id).unwrap_or(-1),
          vector_rank: vec_rank_map.get(id).unwrap_or(-1),
          matched_terms: lex_terms_map.get(id).unwrap_or([]),
          snippet: "",
        })
      }
    }
    ZScore(lexical_weight~, vector_weight~) => {
      let norm_l = normalize_zscore(lex_score_map)
      let norm_v = normalize_zscore(vec_score_map)
      for id in all_ids {
        let s = lexical_weight * norm_l.get(id).unwrap_or(0.0) +
          vector_weight * norm_v.get(id).unwrap_or(0.0)
        fused.push({
          doc_id: id,
          score: s,
          lexical_score: lex_score_map.get(id).unwrap_or(0.0),
          vector_score: vec_score_map.get(id).unwrap_or(0.0),
          lexical_rank: lex_rank_map.get(id).unwrap_or(-1),
          vector_rank: vec_rank_map.get(id).unwrap_or(-1),
          matched_terms: lex_terms_map.get(id).unwrap_or([]),
          snippet: "",
        })
      }
    }
  }

  fused.sort_by(fn(a, b) {
    if b.score > a.score {
      1
    } else if b.score < a.score {
      -1
    } else {
      a.doc_id.compare(b.doc_id)
    }
  })

  if limit > 0 && fused.length() > limit {
    let out : Array[HybridHit] = []
    for i = 0; i < limit; i = i + 1 {
      out.push(fused[i])
    }
    out
  } else {
    fused
  }
}

///|
/// Compute Normalized Discounted Cumulative Gain (NDCG@K) for evaluating ranking quality
/// against graded ground-truth relevance judgments (`doc_id -> relevance >= 0`).
pub fn ndcg_at_k(
  hits : Array[HybridHit],
  relevance : Map[String, Double],
  k~ : Int32 = 10,
) -> Double {
  if k <= 0 || relevance.is_empty() {
    return 0.0
  }
  let ln2 = @math.ln(2.0)
  let mut dcg = 0.0
  let n = if hits.length() < k { hits.length() } else { k }
  for i = 0; i < n; i = i + 1 {
    let rel = relevance.get(hits[i].doc_id).unwrap_or(0.0)
    if rel > 0.0 {
      let denom = @math.ln((i + 2).to_double()) / ln2
      dcg += rel / denom
    }
  }

  let ideal_rels : Array[Double] = []
  for _, rel in relevance {
    if rel > 0.0 {
      ideal_rels.push(rel)
    }
  }
  ideal_rels.sort_by(fn(a, b) { if b > a { 1 } else if b < a { -1 } else { 0 } })
  let mut idcg = 0.0
  let ideal_n = if ideal_rels.length() < k { ideal_rels.length() } else { k }
  for i = 0; i < ideal_n; i = i + 1 {
    let denom = @math.ln((i + 2).to_double()) / ln2
    idcg += ideal_rels[i] / denom
  }
  if idcg <= 1.0e-12 {
    0.0
  } else {
    dcg / idcg
  }
}

///|
/// Ranked hit produced by general N-way Reciprocal Rank Fusion (`fuse_ranked_lists`).
/// `channel_ranks[i]` holds the 1-based rank in channel `i`, or `-1` if absent.
#derive(Eq, Debug)
pub(all) struct MultiChannelHit {
  doc_id : String
  score : Double
  channel_ranks : Array[Int32]
}

///|
/// General N-way weighted Reciprocal Rank Fusion across an arbitrary number of
/// ranked ID lists (`channels[i] = (ranked_doc_ids, channel_weight)`).
/// Ideal for multi-query RAG fan-out, HyDE query rewrites, or 3+ retriever ensembles.
pub fn fuse_ranked_lists(
  channels : Array[(Array[String], Double)],
  k~ : Double = 60.0,
  limit~ : Int32 = 10,
) -> Array[MultiChannelHit] {
  let num_ch = channels.length()
  if num_ch == 0 {
    return []
  }
  let eff_k = if k > 0.0 { k } else { 60.0 }
  let all_ids : Array[String] = []
  let scores : Map[String, Double] = Map([])
  let ranks : Map[String, Array[Int32]] = Map([])

  for ci = 0; ci < num_ch; ci = ci + 1 {
    let (doc_ids, weight) = channels[ci]
    let seen_in_ch : Map[String, Bool] = Map([])
    let mut rank = 0
    for id in doc_ids {
      if seen_in_ch.get(id) is Some(_) {
        continue
      }
      seen_in_ch.set(id, true)
      rank += 1
      if ranks.get(id) is None {
        all_ids.push(id)
        let arr = Array::make(num_ch, -1)
        arr[ci] = rank
        ranks.set(id, arr)
      } else {
        match ranks.get(id) {
          Some(arr) => arr[ci] = rank
          None => ()
        }
      }
      let contrib = weight / (eff_k + rank.to_double())
      scores.set(id, scores.get(id).unwrap_or(0.0) + contrib)
    }
  }

  let out : Array[MultiChannelHit] = []
  for id in all_ids {
    out.push({
      doc_id: id,
      score: scores.get(id).unwrap_or(0.0),
      channel_ranks: ranks.get(id).unwrap_or([]),
    })
  }
  out.sort_by(fn(a, b) {
    if b.score > a.score {
      1
    } else if b.score < a.score {
      -1
    } else {
      a.doc_id.compare(b.doc_id)
    }
  })

  if limit > 0 && out.length() > limit {
    let trimmed : Array[MultiChannelHit] = []
    for i = 0; i < limit; i = i + 1 {
      trimmed.push(out[i])
    }
    trimmed
  } else {
    out
  }
}

///|
/// Mean Reciprocal Rank (MRR@K): `1 / rank` of the first relevant document (`rel > 0`)
/// within the top `k` hits, or `0.0` if none appears.
pub fn mrr_at_k(
  hits : Array[HybridHit],
  relevance : Map[String, Double],
  k~ : Int32 = 10,
) -> Double {
  if k <= 0 || relevance.is_empty() {
    return 0.0
  }
  let n = if hits.length() < k { hits.length() } else { k }
  for i = 0; i < n; i = i + 1 {
    if relevance.get(hits[i].doc_id).unwrap_or(0.0) > 0.0 {
      return 1.0 / (i + 1).to_double()
    }
  }
  0.0
}

///|
/// Precision@K: fraction of top `k` retrieved hits that are relevant (`rel > 0`).
pub fn precision_at_k(
  hits : Array[HybridHit],
  relevance : Map[String, Double],
  k~ : Int32 = 10,
) -> Double {
  if k <= 0 || hits.is_empty() || relevance.is_empty() {
    return 0.0
  }
  let n = if hits.length() < k { hits.length() } else { k }
  let mut rel_found = 0
  for i = 0; i < n; i = i + 1 {
    if relevance.get(hits[i].doc_id).unwrap_or(0.0) > 0.0 {
      rel_found += 1
    }
  }
  rel_found.to_double() / k.to_double()
}

///|
/// Recall@K: fraction of all ground-truth relevant documents (`rel > 0`) retrieved
/// within the top `k` hits.
pub fn recall_at_k(
  hits : Array[HybridHit],
  relevance : Map[String, Double],
  k~ : Int32 = 10,
) -> Double {
  if k <= 0 || relevance.is_empty() {
    return 0.0
  }
  let mut total_rel = 0
  for _, rel in relevance {
    if rel > 0.0 {
      total_rel += 1
    }
  }
  if total_rel == 0 {
    return 0.0
  }
  let n = if hits.length() < k { hits.length() } else { k }
  let seen : Map[String, Bool] = Map([])
  let mut rel_found = 0
  for i = 0; i < n; i = i + 1 {
    let id = hits[i].doc_id
    if seen.get(id) is None && relevance.get(id).unwrap_or(0.0) > 0.0 {
      seen.set(id, true)
      rel_found += 1
    }
  }
  rel_found.to_double() / total_rel.to_double()
}

///|
/// Average Precision (AP, or AP@K when `k > 0`), the per-query building block of MAP.
pub fn average_precision(
  hits : Array[HybridHit],
  relevance : Map[String, Double],
  k~ : Int32 = 0,
) -> Double {
  if relevance.is_empty() || hits.is_empty() {
    return 0.0
  }
  let mut total_rel = 0
  for _, rel in relevance {
    if rel > 0.0 {
      total_rel += 1
    }
  }
  if total_rel == 0 {
    return 0.0
  }
  let limit = if k > 0 && k < hits.length() { k } else { hits.length() }
  let seen : Map[String, Bool] = Map([])
  let mut rel_so_far = 0
  let mut prec_sum = 0.0
  for i = 0; i < limit; i = i + 1 {
    let id = hits[i].doc_id
    if seen.get(id) is None && relevance.get(id).unwrap_or(0.0) > 0.0 {
      seen.set(id, true)
      rel_so_far += 1
      prec_sum += rel_so_far.to_double() / (i + 1).to_double()
    }
  }
  prec_sum / total_rel.to_double()
}
