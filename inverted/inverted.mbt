///|
/// Scoring algorithm selection for full-text retrieval.
#derive(Eq, Debug)
pub(all) enum ScoringModel {
  Bm25
  TfIdf
}

///|
/// Parameters controlling BM25 / BM25F scoring behavior.
#derive(Eq, Debug)
pub(all) struct Bm25Config {
  k1 : Double
  b : Double
  title_weight : Double
  body_weight : Double
}

///|
pub fn Bm25Config::default() -> Bm25Config {
  { k1: 1.2, b: 0.75, title_weight: 2.5, body_weight: 1.0, }
}

///|
/// Document record stored inside the inverted index.
#derive(Eq, Debug)
pub struct Document {
  id : String
  title : String
  body : String
  tags : Array[String]
  metadata : Map[String, String]
}

///|
pub fn Document::new(
  id : String,
  title : String,
  body : String,
  tags~ : Array[String] = [],
  metadata~ : Map[String, String] = Map([]),
) -> Document {
  { id, title, body, tags, metadata, }
}

///|
/// Positional posting entry for one term within one internal document slot.
#derive(Eq, Debug)
pub struct Posting {
  doc_slot : Int32
  title_tf : Int32
  body_tf : Int32
  positions : Array[Int32]
}

///|
/// Ranked search hit returned by the inverted index.
#derive(Eq, Debug)
pub struct SearchHit {
  doc_id : String
  score : Double
  matched_terms : Array[String]
}

///|
/// Multi-field positional inverted index supporting BM25F, TF-IDF,
/// exact phrase / proximity search, bounded fuzzy matching, prefix autocomplete,
/// live document updates, soft deletes, and index compaction.
pub struct InvertedIndex {
  tokenizer : @tokenizer.Tokenizer
  bm25 : Bm25Config
  docs : Array[Document?]
  id_to_slot : Map[String, Int32]
  title_lengths : Array[Int32]
  body_lengths : Array[Int32]
  postings : Map[String, Array[Posting]]
  mut live_docs : Int32
  mut total_title_len : Int32
  mut total_body_len : Int32
}

///|
pub fn InvertedIndex::new(
  tokenizer~ : @tokenizer.Tokenizer = @tokenizer.Tokenizer::new(),
  bm25~ : Bm25Config = Bm25Config::default(),
) -> InvertedIndex {
  {
    tokenizer,
    bm25,
    docs: [],
    id_to_slot: Map([]),
    title_lengths: [],
    body_lengths: [],
    postings: Map([]),
    live_docs: 0,
    total_title_len: 0,
    total_body_len: 0,
  }
}

///|
/// Return the number of active (non-deleted) documents in the index.
pub fn InvertedIndex::doc_count(self : InvertedIndex) -> Int32 {
  self.live_docs
}

///|
/// Return the number of unique indexed terms in the lexicon.
pub fn InvertedIndex::vocab_size(self : InvertedIndex) -> Int32 {
  self.postings.length()
}

///|
/// Look up an active document by its external ID.
pub fn InvertedIndex::get_document(
  self : InvertedIndex,
  doc_id : String,
) -> Document? {
  match self.id_to_slot.get(doc_id) {
    Some(slot) => self.docs[slot]
    None => None
  }
}

///|
/// Soft-delete a document by ID. Returns `true` if a live document was removed.
pub fn InvertedIndex::remove(self : InvertedIndex, doc_id : String) -> Bool {
  match self.id_to_slot.get(doc_id) {
    Some(slot) =>
      match self.docs[slot] {
        Some(_) => {
          self.docs[slot] = None
          self.id_to_slot.remove(doc_id)
          self.live_docs -= 1
          self.total_title_len -= self.title_lengths[slot]
          self.total_body_len -= self.body_lengths[slot]
          self.title_lengths[slot] = 0
          self.body_lengths[slot] = 0
          true
        }
        None => false
      }
    None => false
  }
}

///|
/// Insert or update a document in the positional inverted index.
pub fn InvertedIndex::upsert(self : InvertedIndex, doc : Document) -> Unit {
  let _ = self.remove(doc.id)
  let slot = self.docs.length()
  self.docs.push(Some(doc))
  self.id_to_slot.set(doc.id, slot)

  let title_tokens = self.tokenizer.tokenize(doc.title)
  let body_tokens = self.tokenizer.tokenize(doc.body)
  let title_len = title_tokens.length()
  let body_len = body_tokens.length()
  self.title_lengths.push(title_len)
  self.body_lengths.push(body_len)
  self.live_docs += 1
  self.total_title_len += title_len
  self.total_body_len += body_len

  // Combine per-term frequencies and unified positions (body shifted after title + gap)
  let title_tf_map : Map[String, Int32] = Map([])
  let body_tf_map : Map[String, Int32] = Map([])
  let pos_map : Map[String, Array[Int32]] = Map([])

  for t in title_tokens {
    title_tf_map.set(t.text, title_tf_map.get(t.text).unwrap_or(0) + 1)
    match pos_map.get(t.text) {
      Some(arr) => arr.push(t.position)
      None => pos_map.set(t.text, [t.position])
    }
  }

  let body_pos_offset = title_len + 10
  for t in body_tokens {
    body_tf_map.set(t.text, body_tf_map.get(t.text).unwrap_or(0) + 1)
    let p = body_pos_offset + t.position
    match pos_map.get(t.text) {
      Some(arr) => arr.push(p)
      None => pos_map.set(t.text, [p])
    }
  }

  // Also index tags into title-weight bucket for high discoverability
  let tag_offset = body_pos_offset + body_len + 10
  let mut tag_pos = 0
  for tag in doc.tags {
    for t in self.tokenizer.tokenize(tag) {
      title_tf_map.set(t.text, title_tf_map.get(t.text).unwrap_or(0) + 1)
      let p = tag_offset + tag_pos
      match pos_map.get(t.text) {
        Some(arr) => arr.push(p)
        None => pos_map.set(t.text, [p])
      }
      tag_pos += 1
    }
  }

  for term, positions in pos_map {
    let posting : Posting = {
      doc_slot: slot,
      title_tf: title_tf_map.get(term).unwrap_or(0),
      body_tf: body_tf_map.get(term).unwrap_or(0),
      positions,
    }
    match self.postings.get(term) {
      Some(list) => list.push(posting)
      None => self.postings.set(term, [posting])
    }
  }
}

///|
/// Compact the index in-place by physically purging soft-deleted tombstones
/// and reclaiming dead posting entries.
pub fn InvertedIndex::compact(self : InvertedIndex) -> Unit {
  let active : Array[Document] = []
  for item in self.docs {
    match item {
      Some(doc) => active.push(doc)
      None => ()
    }
  }
  self.docs.clear()
  self.id_to_slot.clear()
  self.title_lengths.clear()
  self.body_lengths.clear()
  self.postings.clear()
  self.live_docs = 0
  self.total_title_len = 0
  self.total_body_len = 0
  for doc in active {
    self.upsert(doc)
  }
}

///|
fn InvertedIndex::live_df(self : InvertedIndex, term : String) -> Int32 {
  match self.postings.get(term) {
    None => 0
    Some(list) => {
      let mut df = 0
      for p in list {
        if self.docs[p.doc_slot] is Some(_) {
          df += 1
        }
      }
      df
    }
  }
}

///|
fn InvertedIndex::idf(self : InvertedIndex, df : Int32) -> Double {
  let n = self.live_docs.to_double()
  let d = df.to_double()
  @math.ln((n - d + 0.5) / (d + 0.5) + 1.0)
}

///|
fn InvertedIndex::score_posting(
  self : InvertedIndex,
  p : Posting,
  idf : Double,
  model : ScoringModel,
) -> Double {
  let avg_t = if self.live_docs > 0 && self.total_title_len > 0 {
    self.total_title_len.to_double() / self.live_docs.to_double()
  } else {
    1.0
  }
  let avg_b = if self.live_docs > 0 && self.total_body_len > 0 {
    self.total_body_len.to_double() / self.live_docs.to_double()
  } else {
    1.0
  }

  let dl_t = self.title_lengths[p.doc_slot].to_double()
  let dl_b = self.body_lengths[p.doc_slot].to_double()

  // Weighted pseudo-TF (BM25F field combination)
  let norm_t = if p.title_tf > 0 {
    let denom = 1.0 - self.bm25.b + self.bm25.b * (dl_t / avg_t)
    self.bm25.title_weight *
    p.title_tf.to_double() /
    (if denom > 0.01 { denom } else { 0.01 })
  } else {
    0.0
  }
  let norm_b = if p.body_tf > 0 {
    let denom = 1.0 - self.bm25.b + self.bm25.b * (dl_b / avg_b)
    self.bm25.body_weight *
    p.body_tf.to_double() /
    (if denom > 0.01 { denom } else { 0.01 })
  } else {
    0.0
  }
  let pseudo_tf = norm_t + norm_b

  match model {
    Bm25 => {
      let k1 = self.bm25.k1
      idf * (pseudo_tf * (k1 + 1.0)) / (pseudo_tf + k1)
    }
    TfIdf => (1.0 + @math.ln(pseudo_tf + 1.0)) * idf
  }
}

///|
fn sort_and_truncate_hits(
  hits : Array[SearchHit],
  limit : Int32,
) -> Array[SearchHit] {
  hits.sort_by(fn(a, b) {
    if b.score > a.score {
      1
    } else if b.score < a.score {
      -1
    } else {
      a.doc_id.compare(b.doc_id)
    }
  })
  if limit > 0 && hits.length() > limit {
    let out : Array[SearchHit] = []
    for i = 0; i < limit; i = i + 1 {
      out.push(hits[i])
    }
    out
  } else {
    hits
  }
}

///|
/// Execute a ranked full-text search using BM25F (default) or TF-IDF.
pub fn InvertedIndex::search(
  self : InvertedIndex,
  query : String,
  limit~ : Int32 = 10,
  model~ : ScoringModel = Bm25,
) -> Array[SearchHit] {
  if self.live_docs == 0 {
    return []
  }
  let q_terms = self.tokenizer.terms(query)
  if q_terms.is_empty() {
    return []
  }
  // Deduplicate query terms while preserving query term boost count
  let q_counts : Map[String, Int32] = Map([])
  for t in q_terms {
    q_counts.set(t, q_counts.get(t).unwrap_or(0) + 1)
  }

  let scores : Map[Int32, Double] = Map([])
  let matched : Map[Int32, Array[String]] = Map([])

  for term, q_mult in q_counts {
    match self.postings.get(term) {
      None => ()
      Some(list) => {
        let df = self.live_df(term)
        if df == 0 {
          continue
        }
        let idf = self.idf(df)
        let q_weight = 1.0 + @math.ln(q_mult.to_double())
        for p in list {
          if self.docs[p.doc_slot] is None {
            continue
          }
          let s = self.score_posting(p, idf, model) * q_weight
          scores.set(p.doc_slot, scores.get(p.doc_slot).unwrap_or(0.0) + s)
          match matched.get(p.doc_slot) {
            Some(arr) => arr.push(term)
            None => matched.set(p.doc_slot, [term])
          }
        }
      }
    }
  }

  let hits : Array[SearchHit] = []
  for slot, score in scores {
    match self.docs[slot] {
      Some(doc) =>
        hits.push({
          doc_id: doc.id,
          score,
          matched_terms: matched.get(slot).unwrap_or([]),
        })
      None => ()
    }
  }
  sort_and_truncate_hits(hits, limit)
}

///|
/// Check whether positional lists for `terms` occur in sequential order within `slop` gaps.
fn matches_phrase_positions(
  term_positions : Array[Array[Int32]],
  slop : Int32,
) -> Bool {
  let k = term_positions.length()
  if k == 0 {
    return false
  }
  if k == 1 {
    return !term_positions[0].is_empty()
  }
  for start_pos in term_positions[0] {
    let mut prev = start_pos
    let mut ok = true
    for i = 1; i < k; i = i + 1 {
      let mut found = false
      for cand in term_positions[i] {
        let delta = cand - prev
        if delta >= 1 && delta <= 1 + slop {
          prev = cand
          found = true
          break
        }
      }
      if !found {
        ok = false
        break
      }
    }
    if ok {
      return true
    }
  }
  false
}

///|
/// Exact phrase (`slop = 0`) or proximity (`slop > 0`) search using positional postings.
pub fn InvertedIndex::search_phrase(
  self : InvertedIndex,
  phrase : String,
  slop~ : Int32 = 0,
  limit~ : Int32 = 10,
) -> Array[SearchHit] {
  if self.live_docs == 0 {
    return []
  }
  // Keep ordered non-duplicate-position sequence
  let toks = self.tokenizer.tokenize(phrase)
  if toks.is_empty() {
    return []
  }
  // Select one representative token per logical position (preferring bigrams or primary token)
  let ordered_terms : Array[String] = []
  let mut last_pos = -1
  for t in toks {
    if t.position != last_pos {
      ordered_terms.push(t.text)
      last_pos = t.position
    }
  }
  if ordered_terms.is_empty() {
    return []
  }

  // Intersect candidate doc slots across all phrase terms
  let term_slot_maps : Array[Map[Int32, Posting]] = []
  let idfs : Array[Double] = []
  for term in ordered_terms {
    match self.postings.get(term) {
      None => return []
      Some(list) => {
        let m : Map[Int32, Posting] = Map([])
        for p in list {
          if self.docs[p.doc_slot] is Some(_) {
            m.set(p.doc_slot, p)
          }
        }
        if m.is_empty() {
          return []
        }
        idfs.push(self.idf(m.length()))
        term_slot_maps.push(m)
      }
    }
  }

  let hits : Array[SearchHit] = []
  for slot, first_posting in term_slot_maps[0] {
    let pos_lists : Array[Array[Int32]] = [first_posting.positions]
    let postings_for_doc : Array[Posting] = [first_posting]
    let mut all_present = true
    for i = 1; i < term_slot_maps.length(); i = i + 1 {
      match term_slot_maps[i].get(slot) {
        Some(p) => {
          pos_lists.push(p.positions)
          postings_for_doc.push(p)
        }
        None => {
          all_present = false
          break
        }
      }
    }
    if all_present && matches_phrase_positions(pos_lists, slop) {
      let mut score = 0.0
      for i = 0; i < postings_for_doc.length(); i = i + 1 {
        score += self.score_posting(postings_for_doc[i], idfs[i], Bm25)
      }
      match self.docs[slot] {
        Some(doc) =>
          hits.push({
            doc_id: doc.id,
            score: score * 1.25, // phrase coherence boost
            matched_terms: ordered_terms,
          })
        None => ()
      }
    }
  }
  sort_and_truncate_hits(hits, limit)
}

///|
/// Typo-tolerant fuzzy search expanding query terms up to `max_edits` Damerau-Levenshtein edits.
pub fn InvertedIndex::search_fuzzy(
  self : InvertedIndex,
  query : String,
  max_edits~ : Int32 = 1,
  limit~ : Int32 = 10,
) -> Array[SearchHit] {
  if self.live_docs == 0 {
    return []
  }
  let q_terms = self.tokenizer.terms(query)
  if q_terms.is_empty() {
    return []
  }

  let scores : Map[Int32, Double] = Map([])
  let matched : Map[Int32, Array[String]] = Map([])

  for qt in q_terms {
    for vocab_term, list in self.postings {
      let allowed = if qt.length() <= 3 { 0 } else { max_edits }
      match fuzzy_distance_bounded(qt, vocab_term, allowed) {
        None => ()
        Some(dist) => {
          let df = self.live_df(vocab_term)
          if df == 0 {
            continue
          }
          let idf = self.idf(df)
          let decay = 1.0 / (1.0 + dist.to_double() * 0.65)
          for p in list {
            if self.docs[p.doc_slot] is None {
              continue
            }
            let s = self.score_posting(p, idf, Bm25) * decay
            scores.set(p.doc_slot, scores.get(p.doc_slot).unwrap_or(0.0) + s)
            match matched.get(p.doc_slot) {
              Some(arr) => if !arr.contains(vocab_term) { arr.push(vocab_term) }
              None => matched.set(p.doc_slot, [vocab_term])
            }
          }
        }
      }
    }
  }

  let hits : Array[SearchHit] = []
  for slot, score in scores {
    match self.docs[slot] {
      Some(doc) =>
        hits.push({
          doc_id: doc.id,
          score,
          matched_terms: matched.get(slot).unwrap_or([]),
        })
      None => ()
    }
  }
  sort_and_truncate_hits(hits, limit)
}

///|
/// Prefix autocomplete returning top indexed terms starting with `prefix`,
/// ranked by live document frequency descending.
pub fn InvertedIndex::suggest(
  self : InvertedIndex,
  prefix : String,
  limit~ : Int32 = 8,
) -> Array[String] {
  let norm = prefix.trim().to_owned().to_lower()
  if norm.length() == 0 {
    return []
  }
  let candidates : Array[(String, Int32)] = []
  for term, _ in self.postings {
    if term.has_prefix(norm) {
      let df = self.live_df(term)
      if df > 0 {
        candidates.push((term, df))
      }
    }
  }
  candidates.sort_by(fn(a, b) {
    if b.1 != a.1 {
      b.1 - a.1
    } else {
      a.0.compare(b.0)
    }
  })
  let out : Array[String] = []
  let max_n = if limit > 0 && limit < candidates.length() {
    limit
  } else {
    candidates.length()
  }
  for i = 0; i < max_n; i = i + 1 {
    out.push(candidates[i].0)
  }
  out
}
