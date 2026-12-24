///|
/// Configuration for the HNSW-lite multi-layer navigable small-world vector index.
#derive(Eq, Debug)
pub(all) struct HnswConfig {
  m : Int32
  m_max0 : Int32
  ef_construction : Int32
  ef_search : Int32
  metric : Metric
  seed : UInt64
}

///|
pub fn HnswConfig::default() -> HnswConfig {
  {
    m: 12,
    m_max0: 24,
    ef_construction: 64,
    ef_search: 48,
    metric: Cosine,
    seed: 0x9E3779B97F4A7C15UL,
  }
}

///|
pub fn HnswConfig::new(
  m~ : Int32 = 12,
  m_max0~ : Int32 = 24,
  ef_construction~ : Int32 = 64,
  ef_search~ : Int32 = 48,
  metric~ : Metric = Cosine,
  seed~ : UInt64 = 0x9E3779B97F4A7C15UL,
) -> HnswConfig {
  { m, m_max0, ef_construction, ef_search, metric, seed, }
}

///|
/// Hierarchical Navigable Small World (HNSW-lite) approximate nearest-neighbor
/// vector index implemented in pure zero-dependency MoonBit.
/// Supports incremental `upsert`, soft `remove`, exact fallback scan, and
/// reproducible deterministic graph construction via seeded Xorshift64 PRNG.
pub struct HnswIndex {
  config : HnswConfig
  ids : Array[String]
  vectors : Array[Array[Double]]
  deleted : Array[Bool]
  id_to_slot : Map[String, Int32]
  // neighbors[slot][layer] = list of neighbor slot indices
  neighbors : Array[Array[Array[Int32]]]
  mut entry_point : Int32
  mut max_level : Int32
  mut live_count : Int32
  mut rng_state : UInt64
}

///|
pub fn HnswIndex::new(
  config~ : HnswConfig = HnswConfig::default(),
) -> HnswIndex {
  let init_seed = if config.seed == 0UL {
    0x9E3779B97F4A7C15UL
  } else {
    config.seed
  }
  {
    config,
    ids: [],
    vectors: [],
    deleted: [],
    id_to_slot: Map([]),
    neighbors: [],
    entry_point: -1,
    max_level: -1,
    live_count: 0,
    rng_state: init_seed,
  }
}

///|
pub fn HnswIndex::len(self : HnswIndex) -> Int32 {
  self.live_count
}

///|
pub fn HnswIndex::get_vector(self : HnswIndex, id : String) -> Array[Double]? {
  match self.id_to_slot.get(id) {
    Some(slot) =>
      if self.deleted[slot] {
        None
      } else {
        Some(self.vectors[slot])
      }
    None => None
  }
}

///|
/// Return all currently active `(id, vector)` pairs.
pub fn HnswIndex::live_entries(
  self : HnswIndex,
) -> Array[(String, Array[Double])] {
  let out : Array[(String, Array[Double])] = []
  for slot = 0; slot < self.ids.length(); slot = slot + 1 {
    if !self.deleted[slot] {
      out.push((self.ids[slot], self.vectors[slot]))
    }
  }
  out
}

///|
/// Merge all live `(id, vector)` entries from `other` into `self`.
/// When `overwrite=false`, existing IDs in `self` are preserved.
/// Returns the number of vectors inserted or updated.
pub fn HnswIndex::merge(
  self : HnswIndex,
  other : HnswIndex,
  overwrite~ : Bool = true,
) -> Int32 {
  let mut merged = 0
  for pair in other.live_entries() {
    if !overwrite && self.get_vector(pair.0) is Some(_) {
      continue
    }
    self.upsert(pair.0, pair.1)
    merged += 1
  }
  merged
}

///|
fn HnswIndex::next_u64(self : HnswIndex) -> UInt64 {
  let mut x = self.rng_state
  x = x ^ (x << 13)
  x = x ^ (x >> 7)
  x = x ^ (x << 17)
  self.rng_state = x
  x
}

///|
fn HnswIndex::random_level(self : HnswIndex) -> Int32 {
  // Uniform u in (0, 1] derived from upper 53 bits of Xorshift64
  let bits = self.next_u64() >> 11
  let u = (bits.to_double() + 1.0) / 9007199254740992.0
  let m_f = if self.config.m > 2 { self.config.m.to_double() } else { 2.0 }
  let inv_ln_m = 1.0 / @math.ln(m_f)
  let lvl = (-@math.ln(u) * inv_ln_m).floor().to_int()
  if lvl < 0 {
    0
  } else if lvl > 16 {
    16
  } else {
    lvl
  }
}

///|
fn HnswIndex::prep_vec(self : HnswIndex, v : Array[Double]) -> Array[Double] {
  match self.config.metric {
    Cosine => normalize(v)
    _ => v.copy()
  }
}

///|
fn HnswIndex::dist_to_slot(
  self : HnswIndex,
  query_prepped : Array[Double],
  slot : Int32,
) -> Double {
  let target = self.vectors[slot]
  match self.config.metric {
    // Vectors are pre-normalized for Cosine
    Cosine => 1.0 - dot(query_prepped, target)
    Dot => -dot(query_prepped, target)
    L2 => l2_distance(query_prepped, target)
    L1 => l1_distance(query_prepped, target)
  }
}

///|
fn insert_sorted_pair(
  arr : Array[(Int32, Double)],
  slot : Int32,
  dist : Double,
  max_len : Int32,
) -> Unit {
  arr.push((slot, dist))
  let mut j = arr.length() - 1
  while j > 0 && arr[j].1 < arr[j - 1].1 {
    let tmp = arr[j - 1]
    arr[j - 1] = arr[j]
    arr[j] = tmp
    j -= 1
  }
  if max_len > 0 && arr.length() > max_len {
    let _ = arr.pop()
  }
}

///|
/// Greedy descent on an upper layer (ef = 1) starting from `ep`.
fn HnswIndex::greedy_descent_layer(
  self : HnswIndex,
  query : Array[Double],
  ep : Int32,
  layer : Int32,
) -> (Int32, Double) {
  let mut curr = ep
  let mut curr_d = self.dist_to_slot(query, curr)
  let mut improved = true
  while improved {
    improved = false
    if layer < self.neighbors[curr].length() {
      for nb in self.neighbors[curr][layer] {
        if self.deleted[nb] {
          continue
        }
        let d = self.dist_to_slot(query, nb)
        if d < curr_d {
          curr = nb
          curr_d = d
          improved = true
        }
      }
    }
  }
  (curr, curr_d)
}

///|
/// Beam search on `layer` returning up to `ef` closest nodes sorted ascending by distance.
fn HnswIndex::search_layer(
  self : HnswIndex,
  query : Array[Double],
  ep : Int32,
  ef : Int32,
  layer : Int32,
) -> Array[(Int32, Double)] {
  let visited : Map[Int32, Bool] = Map([])
  let ep_d = self.dist_to_slot(query, ep)
  visited.set(ep, true)

  // `candidates` holds unexpanded nodes sorted ascending by distance
  let candidates : Array[(Int32, Double)] = [(ep, ep_d)]
  // `results` holds best `ef` discovered nodes sorted ascending by distance
  let results : Array[(Int32, Double)] = [(ep, ep_d)]

  while !candidates.is_empty() {
    // Pop closest candidate (index 0)
    let curr = candidates.remove(0)
    let worst_d = results[results.length() - 1].1
    if curr.1 > worst_d && results.length() >= ef {
      break
    }
    if layer < self.neighbors[curr.0].length() {
      for nb in self.neighbors[curr.0][layer] {
        if self.deleted[nb] {
          continue
        }
        if visited.get(nb) is Some(_) {
          continue
        }
        visited.set(nb, true)
        let d = self.dist_to_slot(query, nb)
        let cur_worst = results[results.length() - 1].1
        if results.length() < ef || d < cur_worst {
          insert_sorted_pair(candidates, nb, d, 0)
          insert_sorted_pair(results, nb, d, ef)
        }
      }
    }
  }
  results
}

///|
/// Reconnect the same-layer neighbors of a freshly deleted slot so tombstoned
/// nodes stop acting as graph bridges. Each live neighbor drops the deleted
/// link and borrows the deleted node's remaining neighbors, pruned back to the
/// layer degree cap by vector distance.
fn HnswIndex::heal_removed(self : HnswIndex, slot : Int32) -> Unit {
  if self.live_count <= 0 {
    self.entry_point = -1
    self.max_level = -1
    return
  }
  let layers = self.neighbors[slot].length()
  let mut layer = 0
  while layer < layers {
    let dead_nbs = self.neighbors[slot][layer]
    let live_cands : Array[Int32] = []
    for nb in dead_nbs {
      if nb != slot && !self.deleted[nb] && layer < self.neighbors[nb].length() {
        if !live_cands.contains(nb) {
          live_cands.push(nb)
        }
      }
    }
    for nb in live_cands {
      let cap = if layer == 0 { self.config.m_max0 } else { self.config.m }
      let nb_list = self.neighbors[nb][layer]
      let merged : Array[Int32] = []
      for other in nb_list {
        if other != slot &&
          other != nb &&
          !self.deleted[other] &&
          layer < self.neighbors[other].length() &&
          !merged.contains(other) {
          merged.push(other)
        }
      }
      for cand in live_cands {
        if cand != nb &&
          !self.deleted[cand] &&
          layer < self.neighbors[cand].length() &&
          !merged.contains(cand) {
          merged.push(cand)
        }
      }
      if merged.is_empty() {
        self.neighbors[nb][layer] = []
      } else {
        let nb_vec = self.vectors[nb]
        let scored : Array[(Int32, Double)] = []
        for other in merged {
          scored.push((other, self.dist_to_slot(nb_vec, other)))
        }
        scored.sort_by(fn(a, b) {
          if a.1 < b.1 {
            -1
          } else if a.1 > b.1 {
            1
          } else {
            a.0 - b.0
          }
        })
        let pruned : Array[Int32] = []
        let lim = if cap > 0 && scored.length() > cap {
          cap
        } else {
          scored.length()
        }
        let mut i = 0
        while i < lim {
          pruned.push(scored[i].0)
          i += 1
        }
        self.neighbors[nb][layer] = pruned
      }
    }
    layer += 1
  }
  // Sweep live adjacency lists so no one-way or asymmetric stale edge keeps
  // pointing at the newly tombstoned slot.
  let mut sweep = 0
  while sweep < self.ids.length() {
    if !self.deleted[sweep] {
      let live_layers = self.neighbors[sweep].length()
      let mut sl = 0
      while sl < live_layers {
        let adj = self.neighbors[sweep][sl]
        let mut has_dead = false
        for nb in adj {
          if self.deleted[nb] {
            has_dead = true
            break
          }
        }
        if has_dead {
          let cleaned : Array[Int32] = []
          for nb in adj {
            if !self.deleted[nb] {
              cleaned.push(nb)
            }
          }
          self.neighbors[sweep][sl] = cleaned
        }
        sl += 1
      }
    }
    sweep += 1
  }
  if self.entry_point < 0 ||
    self.entry_point == slot ||
    self.deleted[self.entry_point] {
    let mut best = -1
    let mut best_lvl = -1
    let mut s = 0
    while s < self.ids.length() {
      if !self.deleted[s] {
        let lvl = self.neighbors[s].length() - 1
        if lvl > best_lvl || (lvl == best_lvl && (best < 0 || s < best)) {
          best = s
          best_lvl = lvl
        }
      }
      s += 1
    }
    self.entry_point = best
    self.max_level = best_lvl
  }
}

///|
/// Soft-delete a vector by ID and heal its same-layer adjacency lists. Returns
/// `true` if a live vector was removed.
pub fn HnswIndex::remove(self : HnswIndex, id : String) -> Bool {
  match self.id_to_slot.get(id) {
    Some(slot) =>
      if !self.deleted[slot] {
        self.deleted[slot] = true
        self.id_to_slot.remove(id)
        self.live_count -= 1
        self.heal_removed(slot)
        true
      } else {
        false
      }
    None => false
  }
}

///|
/// Number of tombstoned slots retained until `compact()`.
pub fn HnswIndex::tombstone_count(self : HnswIndex) -> Int32 {
  self.ids.length() - self.live_count
}

///|
/// Physically purge tombstones and rebuild a compact HNSW graph from all live
/// entries using the original configuration and seed (deterministic rebuild).
pub fn HnswIndex::compact(self : HnswIndex) -> Unit {
  if self.ids.length() == self.live_count {
    return
  }
  let live = self.live_entries()
  let init_seed = if self.config.seed == 0UL {
    0x9E3779B97F4A7C15UL
  } else {
    self.config.seed
  }
  self.ids.clear()
  self.vectors.clear()
  self.deleted.clear()
  self.id_to_slot.clear()
  self.neighbors.clear()
  self.entry_point = -1
  self.max_level = -1
  self.live_count = 0
  self.rng_state = init_seed
  for pair in live {
    self.upsert(pair.0, pair.1)
  }
}

///|
/// Insert or update a vector in the HNSW graph.
pub fn HnswIndex::upsert(
  self : HnswIndex,
  id : String,
  vector : Array[Double],
) -> Unit {
  let _ = self.remove(id)
  let prepped = self.prep_vec(vector)
  let slot = self.ids.length()
  let level = self.random_level()

  let node_layers : Array[Array[Int32]] = []
  for i = 0; i <= level; i = i + 1 {
    ignore(i)
    node_layers.push([])
  }

  self.ids.push(id)
  self.vectors.push(prepped)
  self.deleted.push(false)
  self.id_to_slot.set(id, slot)
  self.neighbors.push(node_layers)
  self.live_count += 1

  if self.entry_point < 0 {
    self.entry_point = slot
    self.max_level = level
    return
  }

  let mut curr_ep = self.entry_point
  let top_lvl = self.max_level

  // Phase 1: Greedy descent from top_lvl down to level + 1
  let mut l = top_lvl
  while l > level {
    let (next_ep, _) = self.greedy_descent_layer(prepped, curr_ep, l)
    curr_ep = next_ep
    l -= 1
  }

  // Phase 2: Beam search & bidirectional connection on layers min(level, top_lvl) .. 0
  let start_l = if level < top_lvl { level } else { top_lvl }
  let mut layer = start_l
  while layer >= 0 {
    let candidates = self.search_layer(
      prepped,
      curr_ep,
      self.config.ef_construction,
      layer,
    )
    if !candidates.is_empty() {
      curr_ep = candidates[0].0
    }
    let m_cap = if layer == 0 { self.config.m_max0 } else { self.config.m }
    let selected : Array[Int32] = []
    for pair in candidates {
      if pair.0 == slot {
        continue
      }
      selected.push(pair.0)
      if selected.length() >= m_cap {
        break
      }
    }
    self.neighbors[slot][layer] = selected

    // Link back from each neighbor and prune if degree exceeds m_cap
    for nb in selected {
      if layer >= self.neighbors[nb].length() {
        continue
      }
      let nb_list = self.neighbors[nb][layer]
      if !nb_list.contains(slot) {
        nb_list.push(slot)
      }
      if nb_list.length() > m_cap {
        let nb_vec = self.vectors[nb]
        let scored : Array[(Int32, Double)] = []
        for other in nb_list {
          scored.push((other, self.dist_to_slot(nb_vec, other)))
        }
        scored.sort_by(fn(a, b) {
          if a.1 < b.1 {
            -1
          } else if a.1 > b.1 {
            1
          } else {
            a.0 - b.0
          }
        })
        let pruned : Array[Int32] = []
        for i = 0; i < m_cap && i < scored.length(); i = i + 1 {
          pruned.push(scored[i].0)
        }
        self.neighbors[nb][layer] = pruned
      }
    }
    layer -= 1
  }

  if level > self.max_level {
    self.entry_point = slot
    self.max_level = level
  }
}

///|
/// Approximate K-nearest-neighbor search through the HNSW graph.
pub fn HnswIndex::search(
  self : HnswIndex,
  query : Array[Double],
  k~ : Int32 = 10,
  ef~ : Int32 = 0,
) -> Array[VectorHit] {
  if self.live_count == 0 || self.entry_point < 0 || k <= 0 {
    return []
  }
  let q = self.prep_vec(query)
  let mut curr_ep = self.entry_point
  let mut l = self.max_level
  while l > 0 {
    let (next_ep, _) = self.greedy_descent_layer(q, curr_ep, l)
    curr_ep = next_ep
    l -= 1
  }
  let eff_ef_base = if ef > 0 { ef } else { self.config.ef_search }
  // Expand ef slightly if tombstones exist so live top-K stays full
  let dead_count = self.ids.length() - self.live_count
  let min_ef = k + dead_count
  let eff_ef = if eff_ef_base > min_ef { eff_ef_base } else { min_ef }

  let cands = self.search_layer(q, curr_ep, eff_ef, 0)
  let hits : Array[VectorHit] = []
  for pair in cands {
    if !self.deleted[pair.0] {
      hits.push({
        id: self.ids[pair.0],
        score: distance_to_similarity(pair.1, self.config.metric),
        distance: pair.1,
      })
    }
  }
  sort_and_truncate_vector_hits(hits, k)
}

///|
/// Exact brute-force scan filtered by `predicate(doc_id)`.
pub fn HnswIndex::exact_scan_filtered(
  self : HnswIndex,
  query : Array[Double],
  predicate : (String) -> Bool,
  k~ : Int32 = 10,
) -> Array[VectorHit] {
  if self.live_count == 0 || k <= 0 {
    return []
  }
  let q = self.prep_vec(query)
  let hits : Array[VectorHit] = []
  for slot = 0; slot < self.ids.length(); slot = slot + 1 {
    if !self.deleted[slot] && predicate(self.ids[slot]) {
      let d = self.dist_to_slot(q, slot)
      hits.push({
        id: self.ids[slot],
        score: distance_to_similarity(d, self.config.metric),
        distance: d,
      })
    }
  }
  sort_and_truncate_vector_hits(hits, k)
}

///|
/// Pre-filtered approximate K-nearest-neighbor search through the HNSW graph.
/// Graph traversal explores non-matching bridge nodes to preserve connectivity,
/// collects only `predicate(id) == true` candidates, and automatically falls back
/// to `exact_scan_filtered` under extreme filter selectivity so top-K recall never starves.
pub fn HnswIndex::search_filtered(
  self : HnswIndex,
  query : Array[Double],
  predicate : (String) -> Bool,
  k~ : Int32 = 10,
  ef~ : Int32 = 0,
) -> Array[VectorHit] {
  if self.live_count == 0 || self.entry_point < 0 || k <= 0 {
    return []
  }
  let q = self.prep_vec(query)
  let mut curr_ep = self.entry_point
  let mut l = self.max_level
  while l > 0 {
    let (next_ep, _) = self.greedy_descent_layer(q, curr_ep, l)
    curr_ep = next_ep
    l -= 1
  }
  let base_ef = if ef > 0 { ef } else { self.config.ef_search }
  let wide_ef = if k * 4 > 64 { k * 4 } else { 64 }
  let eff_ef = if base_ef > wide_ef { base_ef } else { wide_ef }

  let cands = self.search_layer(q, curr_ep, eff_ef, 0)
  let hits : Array[VectorHit] = []
  for pair in cands {
    if !self.deleted[pair.0] && predicate(self.ids[pair.0]) {
      hits.push({
        id: self.ids[pair.0],
        score: distance_to_similarity(pair.1, self.config.metric),
        distance: pair.1,
      })
    }
  }
  if hits.length() < k && cands.length() < self.live_count {
    return self.exact_scan_filtered(query, predicate, k~)
  }
  sort_and_truncate_vector_hits(hits, k)
}

///|
/// Exact brute-force scan over all live vectors in the index (used for ground-truth
/// verification, Recall@K benchmarks, and small-corpus exact fallback).
pub fn HnswIndex::exact_scan(
  self : HnswIndex,
  query : Array[Double],
  k~ : Int32 = 10,
) -> Array[VectorHit] {
  if self.live_count == 0 || k <= 0 {
    return []
  }
  let q = self.prep_vec(query)
  let hits : Array[VectorHit] = []
  for slot = 0; slot < self.ids.length(); slot = slot + 1 {
    if self.deleted[slot] {
      continue
    }
    let d = self.dist_to_slot(q, slot)
    hits.push({
      id: self.ids[slot],
      score: distance_to_similarity(d, self.config.metric),
      distance: d,
    })
  }
  sort_and_truncate_vector_hits(hits, k)
}
