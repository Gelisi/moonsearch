///|
/// Posting-list block size used for Block-Max WAND upper bounds.
const WAND_BLOCK_SIZE : Int32 = 64

///|
const WAND_MAX_TOP_K : Int32 = 512

///|
const WAND_SENTINEL : Int32 = 2147483647

///|
const WAND_EPSILON : Double = 1.0e-12

///|
/// Observability counters for Top-K pruning during a WAND search.
#derive(Eq, Debug)
pub(all) struct SearchPruningStats {
  /// Number of query terms that had at least one live posting.
  terms : Int32
  /// Number of candidate documents actually scored.
  docs_evaluated : Int32
  /// Number of times an entire range of low-scoring candidates was skipped.
  prune_steps : Int32
  /// Number of full 64-posting blocks skipped by single-term block-max pruning.
  blocks_skipped : Int32
}

///|
/// Query cursor over one term's document-slot-sorted posting list.
priv struct WandCursor {
  term : String
  postings : Array[Posting]
  idf : Double
  q_weight : Double
  max_score : Double
  block_max_pseudo : Array[Double]
  mut pos : Int32
  mut doc : Int32
}

///|
/// Move the cursor to the first live posting whose doc slot is >= `target`.
fn WandCursor::seek(
  self : WandCursor,
  docs : Array[Document?],
  target : Int32,
) -> Unit {
  if self.doc == WAND_SENTINEL {
    return
  }
  if self.doc >= target {
    return
  }
  let len = self.postings.length()
  // Fast path for ordinary one-posting advances avoids binary search overhead.
  let start_pos = if self.doc < 0 { self.pos } else { self.pos + 1 }
  if start_pos < len && self.postings[start_pos].doc_slot >= target {
    let mut idx = start_pos
    while idx < len {
      let slot = self.postings[idx].doc_slot
      if docs[slot] is Some(_) {
        self.pos = idx
        self.doc = slot
        return
      }
      idx += 1
    }
    self.pos = len
    self.doc = WAND_SENTINEL
    return
  }
  if start_pos >= len {
    self.pos = len
    self.doc = WAND_SENTINEL
    return
  }
  // `postings[start_pos]` is known to be below `target`. Gallop forward in
  // exponentially growing steps, then binary-search the final bracket; most
  // WAND pivots are close to the current posting, so this beats a full log-N
  // binary search over the remaining list.
  let left = start_pos + 1
  if left >= len {
    self.pos = len
    self.doc = WAND_SENTINEL
    return
  }
  let mut step = 1
  let mut hi = left
  while hi < len && self.postings[hi].doc_slot < target {
    step = step * 2
    hi = left + step - 1
  }
  let mut lo = left
  let mut hi_excl = if hi < len { hi + 1 } else { len }
  while lo < hi_excl {
    let mid = (lo + hi_excl) / 2
    if self.postings[mid].doc_slot < target {
      lo = mid + 1
    } else {
      hi_excl = mid
    }
  }
  let mut idx = lo
  while idx < len {
    let slot = self.postings[idx].doc_slot
    if docs[slot] is Some(_) {
      self.pos = idx
      self.doc = slot
      return
    }
    idx += 1
  }
  self.pos = len
  self.doc = WAND_SENTINEL
}

///|
/// Advance the cursor to the next live posting after the current one.
fn WandCursor::next(self : WandCursor, docs : Array[Document?]) -> Unit {
  let len = self.postings.length()
  let mut idx = self.pos + 1
  while idx < len {
    let slot = self.postings[idx].doc_slot
    if docs[slot] is Some(_) {
      self.pos = idx
      self.doc = slot
      return
    }
    idx += 1
  }
  self.pos = len
  self.doc = WAND_SENTINEL
}

///|
/// Conservative score upper bound for a pseudo-TF value. Monotonic scoring
/// models let a block's maximum pseudo-TF bound every posting in that block;
/// a tiny safety margin protects against floating-point rounding.
fn InvertedIndex::upper_score_from_pseudo_tf(
  self : InvertedIndex,
  pseudo_tf : Double,
  idf : Double,
  model : ScoringModel,
) -> Double {
  if pseudo_tf <= 0.0 {
    return 0.0
  }
  let score = self.score_from_pseudo_tf(pseudo_tf, idf, model)
  if score <= 0.0 {
    0.0
  } else {
    score * (1.0 + 1.0e-12) + 1.0e-15
  }
}

///|
/// Invalidate cached per-block pseudo-TF maxima after any index mutation.
fn InvertedIndex::ensure_block_cache(self : InvertedIndex) -> Unit {
  if self.block_cache_version != self.state_version {
    self.block_cache.clear()
    self.block_cache_version = self.state_version
  }
}

///|
/// Compute `max pseudo_tf` for every fixed-size posting block of a term.
/// Dead slots are ignored; a block with no live posting gets bound `0.0`.
fn InvertedIndex::compute_block_max_pseudo(
  self : InvertedIndex,
  postings : Array[Posting],
) -> Array[Double] {
  let out : Array[Double] = []
  let n = postings.length()
  if n == 0 {
    return out
  }
  let avg_t = self.avg_title_len()
  let avg_b = self.avg_body_len()
  let mut start = 0
  while start < n {
    let end_maybe = start + WAND_BLOCK_SIZE
    let end = if end_maybe < n { end_maybe } else { n }
    let mut max_pseudo = 0.0
    let mut i = start
    while i < end {
      let p = postings[i]
      if self.docs[p.doc_slot] is Some(_) {
        let pseudo = self.pseudo_tf_with_avgs(p, avg_t, avg_b)
        if pseudo > max_pseudo {
          max_pseudo = pseudo
        }
      }
      i += 1
    }
    out.push(max_pseudo)
    start = end
  }
  out
}

///|
fn InvertedIndex::get_block_max_pseudo(
  self : InvertedIndex,
  term : String,
  postings : Array[Posting],
) -> Array[Double] {
  match self.block_cache.get(term) {
    Some(arr) => arr
    None => {
      let arr = self.compute_block_max_pseudo(postings)
      self.block_cache.set(term, arr)
      arr
    }
  }
}

///|
fn hit_is_better(candidate : SearchHit, current : SearchHit) -> Bool {
  if candidate.score > current.score {
    true
  } else if candidate.score < current.score {
    false
  } else {
    candidate.doc_id.compare(current.doc_id) < 0
  }
}

///|
/// Insert a hit into the small sorted Top-K buffer (score desc, doc_id asc).
fn insert_top_hit(
  top : Array[SearchHit],
  limit : Int32,
  hit : SearchHit,
) -> Unit {
  if limit <= 0 {
    return
  }
  if top.length() < limit {
    top.push(hit)
    let mut i = top.length() - 1
    while i > 0 && hit_is_better(top[i], top[i - 1]) {
      let tmp = top[i]
      top[i] = top[i - 1]
      top[i - 1] = tmp
      i -= 1
    }
  } else if hit_is_better(hit, top[limit - 1]) {
    top[limit - 1] = hit
    let mut i = limit - 1
    while i > 0 && hit_is_better(top[i], top[i - 1]) {
      let tmp = top[i]
      top[i] = top[i - 1]
      top[i - 1] = tmp
      i -= 1
    }
  }
}

///|
/// Specialized single-term Top-K scan with per-block upper-bound skipping.
/// Common single-word queries avoid DAAT scheduling/seek overhead entirely.
fn InvertedIndex::search_wand_single_term(
  self : InvertedIndex,
  cursor : WandCursor,
  limit : Int32,
  model : ScoringModel,
  avg_t : Double,
  avg_b : Double,
) -> (Array[SearchHit], SearchPruningStats) {
  let postings = cursor.postings
  let n = postings.length()
  let top : Array[SearchHit] = []
  let mut docs_evaluated = 0
  let mut blocks_skipped = 0
  let mut pos = 0
  while pos < n {
    let block_idx = pos / WAND_BLOCK_SIZE
    let block_start = block_idx * WAND_BLOCK_SIZE
    let block_end_maybe = block_start + WAND_BLOCK_SIZE
    let block_end = if block_end_maybe < n { block_end_maybe } else { n }
    let threshold = if top.length() < limit {
      -1.0e300
    } else {
      top[limit - 1].score
    }
    let bm_pseudo = cursor.block_max_pseudo[block_idx]
    let bound = self.upper_score_from_pseudo_tf(bm_pseudo, cursor.idf, model) *
      cursor.q_weight
    if top.length() >= limit && bound + WAND_EPSILON < threshold {
      blocks_skipped += 1
      pos = block_end
      continue
    }
    let mut i = pos
    while i < block_end {
      let p = postings[i]
      match self.docs[p.doc_slot] {
        Some(doc) => {
          let pseudo = self.pseudo_tf_with_avgs(p, avg_t, avg_b)
          let score = self.score_from_pseudo_tf(pseudo, cursor.idf, model) *
            cursor.q_weight
          docs_evaluated += 1
          let mut qualifies = top.length() < limit
          if !qualifies {
            let worst = top[limit - 1]
            if score > worst.score ||
              (score == worst.score && doc.id.compare(worst.doc_id) < 0) {
              qualifies = true
            }
          }
          if qualifies {
            insert_top_hit(top, limit, {
              doc_id: doc.id,
              score,
              matched_terms: [cursor.term],
            })
          }
        }
        None => ()
      }
      i += 1
    }
    pos = block_end
  }
  (top, { terms: 1, docs_evaluated, prune_steps: 0, blocks_skipped, })
}

///|
/// Document-at-a-time Block-Max WAND Top-K search. Uses exact per-term max
/// scores for WAND pivot selection and per-64-posting block pseudo-TF maxima
/// to skip blocks/ranges that cannot enter the Top-K threshold. Results are
/// identical to `search_exhaustive` (including tie order and matched terms).
fn InvertedIndex::search_wand_impl(
  self : InvertedIndex,
  query : String,
  limit : Int32,
  model : ScoringModel,
) -> (Array[SearchHit], SearchPruningStats) {
  let empty_stats : SearchPruningStats = {
    terms: 0,
    docs_evaluated: 0,
    prune_steps: 0,
    blocks_skipped: 0,
  }
  if self.live_docs == 0 {
    return ([], empty_stats)
  }
  let q_terms = self.tokenizer.terms(query)
  if q_terms.is_empty() {
    return ([], empty_stats)
  }
  let q_counts : Map[String, Int32] = Map([])
  for t in q_terms {
    q_counts.set(t, q_counts.get(t).unwrap_or(0) + 1)
  }
  // Preserve the same term iteration order as the exhaustive baseline.
  let term_names : Array[String] = []
  let term_mults : Array[Int32] = []
  for term, q_mult in q_counts {
    term_names.push(term)
    term_mults.push(q_mult)
  }
  self.ensure_block_cache()
  let avg_t = self.avg_title_len()
  let avg_b = self.avg_body_len()
  let cursors : Array[WandCursor] = []
  let mut ti = 0
  while ti < term_names.length() {
    let term = term_names[ti]
    match self.postings.get(term) {
      None => ()
      Some(list) => {
        let df = self.live_df(term)
        if df > 0 {
          let idf = self.idf(df)
          let q_weight = 1.0 + @math.ln(term_mults[ti].to_double())
          let block_max_pseudo = self.get_block_max_pseudo(term, list)
          let mut max_pseudo = 0.0
          for bm in block_max_pseudo {
            if bm > max_pseudo {
              max_pseudo = bm
            }
          }
          let max_score = self.upper_score_from_pseudo_tf(
              max_pseudo, idf, model,
            ) *
            q_weight
          let cursor : WandCursor = {
            term,
            postings: list,
            idf,
            q_weight,
            max_score,
            block_max_pseudo,
            pos: 0,
            doc: -1,
          }
          cursor.seek(self.docs, 0)
          if cursor.doc != WAND_SENTINEL {
            cursors.push(cursor)
          }
        }
      }
    }
    ti += 1
  }
  if cursors.is_empty() {
    return ([], empty_stats)
  }
  if cursors.length() == 1 {
    return self.search_wand_single_term(cursors[0], limit, model, avg_t, avg_b)
  }
  if cursors.length() == 2 {
    return self.search_wand_two(
      cursors[0],
      cursors[1],
      limit,
      model,
      avg_t,
      avg_b,
    )
  }
  return self.search_wand_multi(cursors, limit, model, avg_t, avg_b)
}

///|
/// Execute a ranked full-text search using BM25F (default) or TF-IDF.
/// Top-K queries use exact Block-Max WAND pruning; unlimited / very large
/// limits fall back to the exhaustive baseline.
pub fn InvertedIndex::search(
  self : InvertedIndex,
  query : String,
  limit~ : Int32 = 10,
  model~ : ScoringModel = Bm25,
) -> Array[SearchHit] {
  self.search_with_stats(query, limit~, model~).0
}

///|
/// Execute a ranked full-text search and return pruning statistics alongside
/// the Top-K hits. See `search` for the result contract.
pub fn InvertedIndex::search_with_stats(
  self : InvertedIndex,
  query : String,
  limit~ : Int32 = 10,
  model~ : ScoringModel = Bm25,
) -> (Array[SearchHit], SearchPruningStats) {
  if self.live_docs == 0 {
    return (
      [],
      { terms: 0, docs_evaluated: 0, prune_steps: 0, blocks_skipped: 0, },
    )
  }
  if limit <= 0 || limit >= self.live_docs || limit > WAND_MAX_TOP_K {
    let hits = self.search_exhaustive(query, limit~, model~)
    return (
      hits,
      { terms: 0, docs_evaluated: 0, prune_steps: 0, blocks_skipped: 0, },
    )
  }
  self.search_wand_impl(query, limit, model)
}

///|
/// Insertion-sort the cursor order array by current doc slot (ties by cursor id).
fn sort_cursor_order(cursors : Array[WandCursor], order : Array[Int32]) -> Unit {
  let n = order.length()
  let mut i = 1
  while i < n {
    let key = order[i]
    let key_doc = cursors[key].doc
    let mut j = i - 1
    while j >= 0 {
      let oj = order[j]
      let dj = cursors[oj].doc
      let move_right = if dj > key_doc {
        true
      } else if dj < key_doc {
        false
      } else {
        oj > key
      }
      if move_right {
        order[j + 1] = oj
        j -= 1
      } else {
        break
      }
    }
    order[j + 1] = key
    i += 1
  }
}

///|
/// Multi-term document-at-a-time WAND Top-K search. When the pivot document
/// is strictly ahead of the smallest current document, every cursor below the
/// pivot is advanced at once: their combined max score is provably below the
/// current Top-K threshold, so all documents before the pivot can be skipped.
fn InvertedIndex::search_wand_multi(
  self : InvertedIndex,
  cursors : Array[WandCursor],
  limit : Int32,
  model : ScoringModel,
  avg_t : Double,
  avg_b : Double,
) -> (Array[SearchHit], SearchPruningStats) {
  let n = cursors.length()
  let top : Array[SearchHit] = []
  let order : Array[Int32] = []
  for i = 0; i < n; i = i + 1 {
    order.push(i)
  }
  let mut docs_evaluated = 0
  let mut prune_steps = 0
  let mut blocks_skipped = 0

  while true {
    sort_cursor_order(cursors, order)
    let mut active_count = 0
    while active_count < n && cursors[order[active_count]].doc != WAND_SENTINEL {
      active_count += 1
    }
    if active_count == 0 {
      break
    }
    let threshold = if top.length() < limit {
      -1.0e300
    } else {
      top[limit - 1].score
    }

    // Single remaining term: skip whole blocks below the Top-K cutoff.
    if active_count == 1 && top.length() >= limit {
      let c = cursors[order[0]]
      let block_idx = c.pos / WAND_BLOCK_SIZE
      let block_end_idx0 = (block_idx + 1) * WAND_BLOCK_SIZE - 1
      let block_end_idx = if block_end_idx0 < c.postings.length() {
        block_end_idx0
      } else {
        c.postings.length() - 1
      }
      let block_end_doc = c.postings[block_end_idx].doc_slot
      let bm_pseudo = c.block_max_pseudo[block_idx]
      let bound = self.upper_score_from_pseudo_tf(bm_pseudo, c.idf, model) *
        c.q_weight
      if bound + WAND_EPSILON < threshold {
        blocks_skipped += 1
        prune_steps += 1
        c.seek(self.docs, block_end_doc + 1)
        continue
      }
    }

    // WAND pivot selection: first cursor where cumulative global max reaches
    // the current threshold.
    let mut sum_max = 0.0
    let mut pivot_pos = -1
    let mut i = 0
    while i < active_count {
      let c = cursors[order[i]]
      sum_max += c.max_score
      if sum_max + WAND_EPSILON >= threshold {
        pivot_pos = i
        break
      }
      i += 1
    }
    if pivot_pos < 0 {
      break
    }
    let pivot_doc = cursors[order[pivot_pos]].doc

    if cursors[order[0]].doc < pivot_doc {
      // Every document before `pivot_doc` can only match cursors whose max
      // scores are part of the partial sum strictly below the threshold.
      let mut j = 0
      while j < active_count {
        let c = cursors[order[j]]
        if c.doc < pivot_doc {
          c.seek(self.docs, pivot_doc)
          j += 1
        } else {
          break
        }
      }
      prune_steps += 1
      continue
    }

    // All cursors at the front share the same document: score it by scanning
    // the cursor array in original query-term order. Matched terms are only
    // materialized for hits that actually enter the Top-K buffer.
    let mut score = 0.0
    let mut ci = 0
    while ci < n {
      let c = cursors[ci]
      if c.doc == pivot_doc {
        let p = c.postings[c.pos]
        let pseudo = self.pseudo_tf_with_avgs(p, avg_t, avg_b)
        let base = self.score_from_pseudo_tf(pseudo, c.idf, model)
        score += base * c.q_weight
      }
      ci += 1
    }
    docs_evaluated += 1
    match self.docs[pivot_doc] {
      Some(doc) => {
        let mut qualifies = top.length() < limit
        if !qualifies {
          let worst = top[limit - 1]
          if score > worst.score ||
            (score == worst.score && doc.id.compare(worst.doc_id) < 0) {
            qualifies = true
          }
        }
        if qualifies {
          let matched_terms : Array[String] = []
          let mut mi = 0
          while mi < n {
            let c = cursors[mi]
            if c.doc == pivot_doc {
              matched_terms.push(c.term)
            }
            mi += 1
          }
          insert_top_hit(top, limit, { doc_id: doc.id, score, matched_terms, })
        }
      }
      None => ()
    }
    let mut ai = 0
    while ai < n {
      let c = cursors[ai]
      if c.doc == pivot_doc {
        c.next(self.docs)
      }
      ai += 1
    }
  }
  (top, { terms: n, docs_evaluated, prune_steps, blocks_skipped, })
} ///|
/// Specialized two-term WAND loop: avoids order-array sorting and generic
/// pivot scans for the most common multi-term query shape.

///|
fn InvertedIndex::search_wand_two(
  self : InvertedIndex,
  c0 : WandCursor,
  c1 : WandCursor,
  limit : Int32,
  model : ScoringModel,
  avg_t : Double,
  avg_b : Double,
) -> (Array[SearchHit], SearchPruningStats) {
  let top : Array[SearchHit] = []
  let mut docs_evaluated = 0
  let mut prune_steps = 0
  let mut blocks_skipped = 0
  while true {
    let d0 = c0.doc
    let d1 = c1.doc
    let e0 = d0 == WAND_SENTINEL
    let e1 = d1 == WAND_SENTINEL
    if e0 && e1 {
      break
    }
    let threshold = if top.length() < limit {
      -1.0e300
    } else {
      top[limit - 1].score
    }
    if e0 || e1 {
      let c = if e0 { c1 } else { c0 }
      if c.max_score + WAND_EPSILON < threshold {
        prune_steps += 1
        break
      }
      if top.length() >= limit {
        let block_idx = c.pos / WAND_BLOCK_SIZE
        let block_end_idx0 = (block_idx + 1) * WAND_BLOCK_SIZE - 1
        let block_end_idx = if block_end_idx0 < c.postings.length() {
          block_end_idx0
        } else {
          c.postings.length() - 1
        }
        let block_end_doc = c.postings[block_end_idx].doc_slot
        let bm_pseudo = c.block_max_pseudo[block_idx]
        let bound = self.upper_score_from_pseudo_tf(bm_pseudo, c.idf, model) *
          c.q_weight
        if bound + WAND_EPSILON < threshold {
          blocks_skipped += 1
          prune_steps += 1
          c.seek(self.docs, block_end_doc + 1)
          continue
        }
      }
      let d = c.doc
      let p = c.postings[c.pos]
      let pseudo = self.pseudo_tf_with_avgs(p, avg_t, avg_b)
      let score = self.score_from_pseudo_tf(pseudo, c.idf, model) * c.q_weight
      docs_evaluated += 1
      match self.docs[d] {
        Some(doc) => {
          let mut qualifies = top.length() < limit
          if !qualifies {
            let worst = top[limit - 1]
            if score > worst.score ||
              (score == worst.score && doc.id.compare(worst.doc_id) < 0) {
              qualifies = true
            }
          }
          if qualifies {
            insert_top_hit(top, limit, {
              doc_id: doc.id,
              score,
              matched_terms: [c.term],
            })
          }
        }
        None => ()
      }
      c.next(self.docs)
      continue
    }

    // Both terms still have postings.
    if c0.max_score + c1.max_score + WAND_EPSILON < threshold {
      prune_steps += 1
      break
    }
    if d0 == d1 {
      let p0 = c0.postings[c0.pos]
      let p1 = c1.postings[c1.pos]
      let s0 = self.score_from_pseudo_tf(
          self.pseudo_tf_with_avgs(p0, avg_t, avg_b),
          c0.idf,
          model,
        ) *
        c0.q_weight
      let s1 = self.score_from_pseudo_tf(
          self.pseudo_tf_with_avgs(p1, avg_t, avg_b),
          c1.idf,
          model,
        ) *
        c1.q_weight
      let score = s0 + s1
      docs_evaluated += 1
      match self.docs[d0] {
        Some(doc) => {
          let mut qualifies = top.length() < limit
          if !qualifies {
            let worst = top[limit - 1]
            if score > worst.score ||
              (score == worst.score && doc.id.compare(worst.doc_id) < 0) {
              qualifies = true
            }
          }
          if qualifies {
            insert_top_hit(top, limit, {
              doc_id: doc.id,
              score,
              matched_terms: [c0.term, c1.term],
            })
          }
        }
        None => ()
      }
      c0.next(self.docs)
      c1.next(self.docs)
      continue
    }
    if d0 < d1 {
      if c0.max_score + WAND_EPSILON >= threshold {
        let p = c0.postings[c0.pos]
        let pseudo = self.pseudo_tf_with_avgs(p, avg_t, avg_b)
        let score = self.score_from_pseudo_tf(pseudo, c0.idf, model) *
          c0.q_weight
        docs_evaluated += 1
        match self.docs[d0] {
          Some(doc) => {
            let mut qualifies = top.length() < limit
            if !qualifies {
              let worst = top[limit - 1]
              if score > worst.score ||
                (score == worst.score && doc.id.compare(worst.doc_id) < 0) {
                qualifies = true
              }
            }
            if qualifies {
              insert_top_hit(top, limit, {
                doc_id: doc.id,
                score,
                matched_terms: [c0.term],
              })
            }
          }
          None => ()
        }
        c0.next(self.docs)
      } else {
        c0.seek(self.docs, d1)
        prune_steps += 1
      }
    } else if c1.max_score + WAND_EPSILON >= threshold {
      let p = c1.postings[c1.pos]
      let pseudo = self.pseudo_tf_with_avgs(p, avg_t, avg_b)
      let score = self.score_from_pseudo_tf(pseudo, c1.idf, model) * c1.q_weight
      docs_evaluated += 1
      match self.docs[d1] {
        Some(doc) => {
          let mut qualifies = top.length() < limit
          if !qualifies {
            let worst = top[limit - 1]
            if score > worst.score ||
              (score == worst.score && doc.id.compare(worst.doc_id) < 0) {
              qualifies = true
            }
          }
          if qualifies {
            insert_top_hit(top, limit, {
              doc_id: doc.id,
              score,
              matched_terms: [c1.term],
            })
          }
        }
        None => ()
      }
      c1.next(self.docs)
    } else {
      c1.seek(self.docs, d0)
      prune_steps += 1
    }
  }
  (top, { terms: 2, docs_evaluated, prune_steps, blocks_skipped, })
}
