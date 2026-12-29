///|
/// Scoring algorithm selection for full-text retrieval.
#derive(Eq, Debug)
pub(all) enum ScoringModel {
  Bm25
  /// BM25+ (Lv & Zhai, CIKM 2011): adds a lower-bound `delta` (typically `1.0`)
  /// to the normalized term-frequency saturation term to prevent over-penalizing
  /// very long documents.
  Bm25Plus(delta~ : Double)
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
pub(all) struct SearchHit {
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
  trie : PrefixTrie
  mut live_docs : Int32
  mut total_title_len : Int32
  mut total_body_len : Int32
  // Derived from live documents, including imports, shard merges and snapshot restores.
  priv markdown_chunks : Map[String, Map[Int32, String]]
  priv mut state_version : Int32
  priv mut block_cache_version : Int32
  priv block_cache : Map[String, Array[Double]]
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
    trie: PrefixTrie::new(),
    live_docs: 0,
    total_title_len: 0,
    total_body_len: 0,
    markdown_chunks: Map([]),
    state_version: 0,
    block_cache_version: -1,
    block_cache: Map([]),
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
/// Only canonical IDs with matching metadata belong to a Markdown source.
/// A structured document named "guide#7" alone is not a chunk.
fn Document::markdown_key(self : Document) -> (String, Int32)? {
  guard self.metadata.get("parent_doc") is Some(parent) else { return None }
  guard self.metadata.get("chunk_index") is Some(raw) else { return None }
  let index : Int32 = @string.from_str(raw) catch { _ => return None }
  if index < 0 || raw != index.to_string() || self.id != "\{parent}#\{raw}" {
    return None
  }
  Some((parent, index))
}

///|
/// Snapshot the live chunk IDs for one Markdown parent, optionally starting
/// at a given chunk index. The result can be traversed while deleting chunks.
pub fn InvertedIndex::markdown_chunk_ids(
  self : InvertedIndex,
  parent : String,
  start~ : Int32 = 0,
) -> Array[String] {
  let ids : Array[String] = []
  if self.markdown_chunks.get(parent) is Some(chunks) {
    for index, id in chunks {
      if index >= start {
        ids.push(id)
      }
    }
  }
  ids
}

///|
/// Soft-delete a document by ID. Returns `true` if a live document was removed.
pub fn InvertedIndex::remove(self : InvertedIndex, doc_id : String) -> Bool {
  match self.id_to_slot.get(doc_id) {
    Some(slot) =>
      match self.docs[slot] {
        Some(doc) => {
          if doc.markdown_key() is Some((parent, index)) {
            if self.markdown_chunks.get(parent) is Some(chunks) {
              chunks.remove(index)
              if chunks.is_empty() {
                self.markdown_chunks.remove(parent)
              }
            }
          }
          self.docs[slot] = None
          self.id_to_slot.remove(doc_id)
          self.live_docs -= 1
          self.total_title_len -= self.title_lengths[slot]
          self.total_body_len -= self.body_lengths[slot]
          self.title_lengths[slot] = 0
          self.body_lengths[slot] = 0
          self.state_version += 1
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
  if doc.markdown_key() is Some((parent, index)) {
    match self.markdown_chunks.get(parent) {
      Some(chunks) => chunks.set(index, doc.id)
      None => self.markdown_chunks.set(parent, Map([(index, doc.id)]))
    }
  }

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
      None => {
        self.postings.set(term, [posting])
        self.trie.insert(term)
      }
    }
  }
  self.state_version += 1
}

///|
/// Merge all live documents from `other` into `self`.
/// When `overwrite=true` (default), documents in `other` replace existing ones
/// with the same ID; when `overwrite=false`, existing IDs in `self` are preserved.
/// Returns the number of documents merged.
pub fn InvertedIndex::merge(
  self : InvertedIndex,
  other : InvertedIndex,
  overwrite~ : Bool = true,
) -> Int32 {
  let mut merged = 0
  for doc in other.live_documents() {
    if !overwrite && self.get_document(doc.id) is Some(_) {
      continue
    }
    self.upsert(doc)
    merged += 1
  }
  merged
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
  self.markdown_chunks.clear()
  self.title_lengths.clear()
  self.body_lengths.clear()
  self.postings.clear()
  self.trie.clear()
  self.live_docs = 0
  self.total_title_len = 0
  self.total_body_len = 0
  self.block_cache.clear()
  self.block_cache_version = -1
  for doc in active {
    self.upsert(doc)
  }
  self.state_version += 1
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
fn InvertedIndex::avg_title_len(self : InvertedIndex) -> Double {
  if self.live_docs > 0 && self.total_title_len > 0 {
    self.total_title_len.to_double() / self.live_docs.to_double()
  } else {
    1.0
  }
}

///|
fn InvertedIndex::avg_body_len(self : InvertedIndex) -> Double {
  if self.live_docs > 0 && self.total_body_len > 0 {
    self.total_body_len.to_double() / self.live_docs.to_double()
  } else {
    1.0
  }
}

///|
/// Weighted BM25F pseudo-TF for a posting using precomputed live averages.
fn InvertedIndex::pseudo_tf_with_avgs(
  self : InvertedIndex,
  p : Posting,
  avg_t : Double,
  avg_b : Double,
) -> Double {
  let dl_t = self.title_lengths[p.doc_slot].to_double()
  let dl_b = self.body_lengths[p.doc_slot].to_double()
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
  norm_t + norm_b
}

///|
/// Apply the selected scoring model to a pseudo-TF value and term IDF.
fn InvertedIndex::score_from_pseudo_tf(
  self : InvertedIndex,
  pseudo_tf : Double,
  idf : Double,
  model : ScoringModel,
) -> Double {
  match model {
    Bm25 => {
      let k1 = self.bm25.k1
      idf * (pseudo_tf * (k1 + 1.0)) / (pseudo_tf + k1)
    }
    Bm25Plus(delta~) => {
      let k1 = self.bm25.k1
      let d = if delta > 0.0 { delta } else { 0.0 }
      if pseudo_tf > 0.0 {
        idf * (pseudo_tf * (k1 + 1.0) / (pseudo_tf + k1) + d)
      } else {
        0.0
      }
    }
    TfIdf => (1.0 + @math.ln(pseudo_tf + 1.0)) * idf
  }
}

///|
fn InvertedIndex::score_posting(
  self : InvertedIndex,
  p : Posting,
  idf : Double,
  model : ScoringModel,
) -> Double {
  let avg_t = self.avg_title_len()
  let avg_b = self.avg_body_len()
  let pseudo_tf = self.pseudo_tf_with_avgs(p, avg_t, avg_b)
  self.score_from_pseudo_tf(pseudo_tf, idf, model)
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
/// Exhaustive ranked full-text search baseline (scores every live posting and
/// sorts all matches). Kept as the exact oracle for WAND / Block-Max pruning
/// differential tests and benchmarking.
pub fn InvertedIndex::search_exhaustive(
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
/// Prefix autocomplete accelerated by `PrefixTrie`, returning top indexed terms
/// starting with `prefix` ranked by live document frequency descending, together
/// with the number of Trie nodes visited.
pub fn InvertedIndex::suggest_with_stats(
  self : InvertedIndex,
  prefix : String,
  limit~ : Int32 = 8,
) -> (Array[String], Int32) {
  let norm = prefix.trim().to_owned().to_lower()
  if norm.length() == 0 {
    return ([], 0)
  }
  let (trie_terms, visited) = self.trie.collect_prefix_with_stats(norm)
  let candidates : Array[(String, Int32)] = []
  for term in trie_terms {
    let df = self.live_df(term)
    if df > 0 {
      candidates.push((term, df))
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
  (out, visited)
}

///|
/// Prefix autocomplete returning top indexed terms starting with `prefix`,
/// ranked by live document frequency descending.
pub fn InvertedIndex::suggest(
  self : InvertedIndex,
  prefix : String,
  limit~ : Int32 = 8,
) -> Array[String] {
  self.suggest_with_stats(prefix, limit~).0
}

///|
/// Return all currently active (non-deleted) internal document slots.
pub fn InvertedIndex::all_live_slots(self : InvertedIndex) -> Array[Int32] {
  let out : Array[Int32] = []
  for slot = 0; slot < self.docs.length(); slot = slot + 1 {
    if self.docs[slot] is Some(_) {
      out.push(slot)
    }
  }
  out
}

///|
/// Return all currently active documents in slot order.
pub fn InvertedIndex::live_documents(self : InvertedIndex) -> Array[Document] {
  let out : Array[Document] = []
  for item in self.docs {
    match item {
      Some(doc) => out.push(doc)
      None => ()
    }
  }
  out
}

///|
/// Look up the external document ID for an internal slot.
pub fn InvertedIndex::slot_to_doc_id(
  self : InvertedIndex,
  slot : Int32,
) -> String? {
  if slot < 0 || slot >= self.docs.length() {
    return None
  }
  match self.docs[slot] {
    Some(doc) => Some(doc.id)
    None => None
  }
}

///|
/// Look up an active document by its internal slot.
pub fn InvertedIndex::slot_document(
  self : InvertedIndex,
  slot : Int32,
) -> Document? {
  if slot < 0 || slot >= self.docs.length() {
    return None
  }
  self.docs[slot]
}

///|
/// Return all unique indexed vocabulary terms sorted lexicographically.
pub fn InvertedIndex::all_terms(self : InvertedIndex) -> Array[String] {
  let out : Array[String] = []
  for term, _ in self.postings {
    out.push(term)
  }
  out.sort_by(fn(a, b) { a.compare(b) })
  out
}

///|
/// Return a copy of live postings for an exact analyzed term.
pub fn InvertedIndex::postings_for(
  self : InvertedIndex,
  term : String,
) -> Array[Posting] {
  match self.postings.get(term) {
    None => []
    Some(list) => {
      let out : Array[Posting] = []
      for p in list {
        if self.docs[p.doc_slot] is Some(_) {
          out.push(p)
        }
      }
      out
    }
  }
}

///|
fn InvertedIndex::score_posting_field(
  self : InvertedIndex,
  p : Posting,
  idf : Double,
  field : String?,
  model : ScoringModel,
) -> Double {
  match field {
    None => self.score_posting(p, idf, model)
    Some(f) => {
      let fl = f.to_lower()
      if fl == "title" {
        if p.title_tf <= 0 {
          return 0.0
        }
        let avg_t = if self.live_docs > 0 && self.total_title_len > 0 {
          self.total_title_len.to_double() / self.live_docs.to_double()
        } else {
          1.0
        }
        let dl_t = self.title_lengths[p.doc_slot].to_double()
        let denom = 1.0 - self.bm25.b + self.bm25.b * (dl_t / avg_t)
        let pseudo_tf = self.bm25.title_weight *
          p.title_tf.to_double() /
          (if denom > 0.01 { denom } else { 0.01 })
        match model {
          Bm25 =>
            idf *
            (pseudo_tf * (self.bm25.k1 + 1.0)) /
            (pseudo_tf + self.bm25.k1)
          Bm25Plus(delta~) => {
            let d = if delta > 0.0 { delta } else { 0.0 }
            idf *
            (pseudo_tf * (self.bm25.k1 + 1.0) / (pseudo_tf + self.bm25.k1) + d)
          }
          TfIdf => (1.0 + @math.ln(pseudo_tf + 1.0)) * idf
        }
      } else if fl == "body" {
        if p.body_tf <= 0 {
          return 0.0
        }
        let avg_b = if self.live_docs > 0 && self.total_body_len > 0 {
          self.total_body_len.to_double() / self.live_docs.to_double()
        } else {
          1.0
        }
        let dl_b = self.body_lengths[p.doc_slot].to_double()
        let denom = 1.0 - self.bm25.b + self.bm25.b * (dl_b / avg_b)
        let pseudo_tf = self.bm25.body_weight *
          p.body_tf.to_double() /
          (if denom > 0.01 { denom } else { 0.01 })
        match model {
          Bm25 =>
            idf *
            (pseudo_tf * (self.bm25.k1 + 1.0)) /
            (pseudo_tf + self.bm25.k1)
          Bm25Plus(delta~) => {
            let d = if delta > 0.0 { delta } else { 0.0 }
            idf *
            (pseudo_tf * (self.bm25.k1 + 1.0) / (pseudo_tf + self.bm25.k1) + d)
          }
          TfIdf => (1.0 + @math.ln(pseudo_tf + 1.0)) * idf
        }
      } else {
        self.score_posting(p, idf, model)
      }
    }
  }
}

///|
fn doc_title_has_term(
  tok : @tokenizer.Tokenizer,
  doc : Document,
  term : String,
) -> Bool {
  if doc.tags.is_empty() {
    return true
  }
  for t in tok.terms(doc.title) {
    if t == term {
      return true
    }
  }
  false
}

///|
fn merge_slot_hit(
  acc : Map[Int32, (Double, Array[String])],
  slot : Int32,
  delta : Double,
  term : String,
) -> Unit {
  match acc.get(slot) {
    Some((old_s, terms)) => {
      if !terms.contains(term) {
        terms.push(term)
      }
      acc.set(slot, (old_s + delta, terms))
    }
    None => acc.set(slot, (delta, [term]))
  }
}

///|
/// Score all live document slots matching a single raw term (with optional field selector).
/// Supports built-in fields `title`, `body`, `tag`/`tags`, `id`, as well as arbitrary
/// document metadata keys (e.g., `lang:zh`, `category:rag`).
pub fn InvertedIndex::term_slot_scores(
  self : InvertedIndex,
  raw_term : String,
  field~ : String? = None,
  model~ : ScoringModel = Bm25,
) -> Map[Int32, (Double, Array[String])] {
  let out : Map[Int32, (Double, Array[String])] = Map([])
  if self.live_docs == 0 {
    return out
  }
  match field {
    Some(f) => {
      let fl = f.to_lower()
      let needle = raw_term.trim().to_owned().to_lower()
      if needle.length() == 0 {
        return out
      }
      if fl == "id" {
        for slot = 0; slot < self.docs.length(); slot = slot + 1 {
          match self.docs[slot] {
            Some(doc) =>
              if doc.id.to_lower() == needle {
                merge_slot_hit(out, slot, 2.0, "id:\{doc.id}")
              }
            None => ()
          }
        }
        return out
      }
      if fl == "tag" || fl == "tags" {
        let q_terms = self.tokenizer.terms(raw_term)
        for slot = 0; slot < self.docs.length(); slot = slot + 1 {
          match self.docs[slot] {
            Some(doc) => {
              let mut matched = false
              for tag in doc.tags {
                if tag.to_lower() == needle {
                  matched = true
                  break
                }
                for tt in self.tokenizer.terms(tag) {
                  if q_terms.contains(tt) {
                    matched = true
                    break
                  }
                }
                if matched {
                  break
                }
              }
              if matched {
                merge_slot_hit(out, slot, 1.5, "tag:\{needle}")
              }
            }
            None => ()
          }
        }
        return out
      }
      if fl != "title" && fl != "body" {
        // Metadata field lookup (matches exact key or lowercased key)
        for slot = 0; slot < self.docs.length(); slot = slot + 1 {
          match self.docs[slot] {
            Some(doc) =>
              match doc.metadata.get(f) {
                Some(v) =>
                  if v.to_lower() == needle {
                    merge_slot_hit(out, slot, 1.5, "\{f}:\{v}")
                  }
                None =>
                  match doc.metadata.get(fl) {
                    Some(v) =>
                      if v.to_lower() == needle {
                        merge_slot_hit(out, slot, 1.5, "\{fl}:\{v}")
                      }
                    None => ()
                  }
              }
            None => ()
          }
        }
        return out
      }
    }
    None => ()
  }

  let q_terms = self.tokenizer.terms(raw_term)
  if q_terms.is_empty() {
    return out
  }
  let is_title_only = match field {
    Some(f) => f.to_lower() == "title"
    None => false
  }
  for term in q_terms {
    match self.postings.get(term) {
      None => ()
      Some(list) => {
        let df = self.live_df(term)
        if df == 0 {
          continue
        }
        let idf = self.idf(df)
        for p in list {
          match self.docs[p.doc_slot] {
            None => ()
            Some(doc) => {
              if is_title_only && !doc_title_has_term(self.tokenizer, doc, term) {
                continue
              }
              let s = self.score_posting_field(p, idf, field, model)
              if s > 0.0 {
                merge_slot_hit(out, p.doc_slot, s, term)
              }
            }
          }
        }
      }
    }
  }
  out
}

///|
/// Score all live document slots matching an exact phrase or proximity query
/// with optional field scope (`title` or `body`).
pub fn InvertedIndex::phrase_slot_scores(
  self : InvertedIndex,
  phrase : String,
  field~ : String? = None,
  slop~ : Int32 = 0,
) -> Map[Int32, (Double, Array[String])] {
  let out : Map[Int32, (Double, Array[String])] = Map([])
  if self.live_docs == 0 {
    return out
  }
  let toks = self.tokenizer.tokenize(phrase)
  if toks.is_empty() {
    return out
  }
  let ordered_terms : Array[String] = []
  let mut last_pos = -1
  for t in toks {
    if t.position != last_pos {
      ordered_terms.push(t.text)
      last_pos = t.position
    }
  }
  if ordered_terms.is_empty() {
    return out
  }

  let term_slot_maps : Array[Map[Int32, Posting]] = []
  let idfs : Array[Double] = []
  for term in ordered_terms {
    match self.postings.get(term) {
      None => return out
      Some(list) => {
        let m : Map[Int32, Posting] = Map([])
        for p in list {
          if self.docs[p.doc_slot] is Some(_) {
            m.set(p.doc_slot, p)
          }
        }
        if m.is_empty() {
          return out
        }
        idfs.push(self.idf(m.length()))
        term_slot_maps.push(m)
      }
    }
  }

  let fl = match field {
    Some(f) => f.to_lower()
    None => ""
  }

  for slot, first_posting in term_slot_maps[0] {
    let title_len = self.title_lengths[slot]
    let body_start = title_len + 10
    let body_end = body_start + self.body_lengths[slot]
    let pos_lists : Array[Array[Int32]] = []
    let postings_for_doc : Array[Posting] = []
    let mut all_present = true

    for i = 0; i < term_slot_maps.length(); i = i + 1 {
      let maybe_p = if i == 0 {
        Some(first_posting)
      } else {
        term_slot_maps[i].get(slot)
      }
      match maybe_p {
        None => {
          all_present = false
          break
        }
        Some(p) => {
          let filtered : Array[Int32] = []
          for pos in p.positions {
            if fl == "title" {
              if pos < title_len {
                filtered.push(pos)
              }
            } else if fl == "body" {
              if pos >= body_start && pos < body_end {
                filtered.push(pos)
              }
            } else {
              filtered.push(pos)
            }
          }
          if filtered.is_empty() {
            all_present = false
            break
          }
          pos_lists.push(filtered)
          postings_for_doc.push(p)
        }
      }
    }
    if all_present && matches_phrase_positions(pos_lists, slop) {
      let mut score = 0.0
      for i = 0; i < postings_for_doc.length(); i = i + 1 {
        score += self.score_posting_field(
          postings_for_doc[i],
          idfs[i],
          field,
          Bm25,
        )
      }
      if score > 0.0 {
        out.set(slot, (score * 1.25, ordered_terms.copy()))
      }
    }
  }
  out
}

///|
/// Score all live document slots matching any indexed vocabulary term starting with `prefix`.
pub fn InvertedIndex::prefix_slot_scores(
  self : InvertedIndex,
  prefix : String,
  field~ : String? = None,
  model~ : ScoringModel = Bm25,
) -> Map[Int32, (Double, Array[String])] {
  let out : Map[Int32, (Double, Array[String])] = Map([])
  if self.live_docs == 0 {
    return out
  }
  let norm = prefix.trim().to_owned().to_lower()
  if norm.length() == 0 {
    return out
  }
  let is_title_only = match field {
    Some(f) => f.to_lower() == "title"
    None => false
  }
  // Support metadata/tag prefix matching too
  match field {
    Some(f) => {
      let fl = f.to_lower()
      if fl == "id" {
        for slot = 0; slot < self.docs.length(); slot = slot + 1 {
          match self.docs[slot] {
            Some(doc) =>
              if doc.id.to_lower().has_prefix(norm) {
                merge_slot_hit(out, slot, 1.5, "id:\{doc.id}")
              }
            None => ()
          }
        }
        return out
      }
      if fl == "tag" || fl == "tags" {
        for slot = 0; slot < self.docs.length(); slot = slot + 1 {
          match self.docs[slot] {
            Some(doc) =>
              for tag in doc.tags {
                if tag.to_lower().has_prefix(norm) {
                  merge_slot_hit(out, slot, 1.4, "tag:\{tag}")
                  break
                }
              }
            None => ()
          }
        }
        return out
      }
      if fl != "title" && fl != "body" {
        for slot = 0; slot < self.docs.length(); slot = slot + 1 {
          match self.docs[slot] {
            Some(doc) =>
              match doc.metadata.get(f) {
                Some(v) =>
                  if v.to_lower().has_prefix(norm) {
                    merge_slot_hit(out, slot, 1.4, "\{f}:\{v}")
                  }
                None => ()
              }
            None => ()
          }
        }
        return out
      }
    }
    None => ()
  }

  let matching_terms = self.trie.search_prefix(norm)
  for vocab_term in matching_terms {
    match self.postings.get(vocab_term) {
      None => ()
      Some(list) => {
        let df = self.live_df(vocab_term)
        if df == 0 {
          continue
        }
        let idf = self.idf(df)
        for p in list {
          match self.docs[p.doc_slot] {
            None => ()
            Some(doc) => {
              if is_title_only &&
                !doc_title_has_term(self.tokenizer, doc, vocab_term) {
                continue
              }
              let s = self.score_posting_field(p, idf, field, model)
              if s > 0.0 {
                merge_slot_hit(out, p.doc_slot, s, vocab_term)
              }
            }
          }
        }
      }
    }
  }
  out
}

///|
/// Score all live document slots matching fuzzy Damerau-Levenshtein expansions of `raw_term`.
pub fn InvertedIndex::fuzzy_slot_scores(
  self : InvertedIndex,
  raw_term : String,
  field~ : String? = None,
  max_edits~ : Int32 = 1,
) -> Map[Int32, (Double, Array[String])] {
  let out : Map[Int32, (Double, Array[String])] = Map([])
  if self.live_docs == 0 {
    return out
  }
  let q_terms = self.tokenizer.terms(raw_term)
  if q_terms.is_empty() {
    return out
  }
  let is_title_only = match field {
    Some(f) => f.to_lower() == "title"
    None => false
  }
  for qt in q_terms {
    for vocab_term, list in self.postings {
      let allowed = if qt.length() <= 2 { 0 } else { max_edits }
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
            match self.docs[p.doc_slot] {
              None => ()
              Some(doc) => {
                if is_title_only &&
                  !doc_title_has_term(self.tokenizer, doc, vocab_term) {
                  continue
                }
                let s = self.score_posting_field(p, idf, field, Bm25) * decay
                if s > 0.0 {
                  merge_slot_hit(out, p.doc_slot, s, vocab_term)
                }
              }
            }
          }
        }
      }
    }
  }
  out
}

///|
/// Convert a slot-score map into sorted, truncated `Array[SearchHit]`.
pub fn InvertedIndex::hits_from_slot_scores(
  self : InvertedIndex,
  scores : Map[Int32, (Double, Array[String])],
  limit~ : Int32 = 10,
) -> Array[SearchHit] {
  let hits : Array[SearchHit] = []
  for slot, pair in scores {
    match self.docs[slot] {
      Some(doc) =>
        hits.push({ doc_id: doc.id, score: pair.0, matched_terms: pair.1, })
      None => ()
    }
  }
  sort_and_truncate_hits(hits, limit)
}

///|
/// Execute a synonym-expanded ranked search where direct query terms carry weight `1.0`
/// and expanded bilingual synonyms carry `synonym_weight` (default `0.65`).
pub fn InvertedIndex::search_with_synonyms(
  self : InvertedIndex,
  query : String,
  synonyms : @tokenizer.SynonymMap,
  synonym_weight~ : Double = 0.65,
  limit~ : Int32 = 10,
  model~ : ScoringModel = Bm25,
) -> Array[SearchHit] {
  if self.live_docs == 0 {
    return []
  }
  let weighted_terms = synonyms.expand_query(
    query,
    tokenizer=self.tokenizer,
    synonym_weight~,
  )
  if weighted_terms.is_empty() {
    return []
  }

  let acc : Map[Int32, (Double, Array[String])] = Map([])
  for pair in weighted_terms {
    let (term, w) = pair
    match self.postings.get(term) {
      None => ()
      Some(list) => {
        let df = self.live_df(term)
        if df == 0 {
          continue
        }
        let idf = self.idf(df)
        for p in list {
          if self.docs[p.doc_slot] is None {
            continue
          }
          let s = self.score_posting(p, idf, model) * w
          if s > 0.0 {
            merge_slot_hit(acc, p.doc_slot, s, term)
          }
        }
      }
    }
  }
  self.hits_from_slot_scores(acc, limit~)
}
