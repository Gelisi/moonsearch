///|
/// Configuration for the IVF-Flat (Inverted File) coarse-quantizer ANN index.
#derive(Eq, Debug)
pub(all) struct IvfConfig {
  nlist : Int32
  nprobe : Int32
  max_iters : Int32
  metric : Metric
  seed : UInt64
}

///|
pub fn IvfConfig::default() -> IvfConfig {
  {
    nlist: 8,
    nprobe: 2,
    max_iters: 12,
    metric: Cosine,
    seed: 0x243F6A8885A308D3UL,
  }
}

///|
pub fn IvfConfig::new(
  nlist~ : Int32 = 8,
  nprobe~ : Int32 = 2,
  max_iters~ : Int32 = 12,
  metric~ : Metric = Cosine,
  seed~ : UInt64 = 0x243F6A8885A308D3UL,
) -> IvfConfig {
  { nlist, nprobe, max_iters, metric, seed, }
}

///|
/// Inverted File (IVF-Flat) approximate nearest-neighbor vector index using
/// deterministic K-Means++ / Spherical K-Means++ coarse clustering.
/// Probes only the `nprobe` closest coarse Voronoi cells at query time.
pub struct IvfIndex {
  config : IvfConfig
  dim : Int32
  centroids : Array[Array[Double]]
  cells : Array[Array[Int32]]
  ids : Array[String]
  vectors : Array[Array[Double]]
}

///|
fn ivf_prep(v : Array[Double], metric : Metric) -> Array[Double] {
  match metric {
    Cosine => normalize(v)
    _ => v.copy()
  }
}

///|
fn ivf_dist(a : Array[Double], b : Array[Double], metric : Metric) -> Double {
  match metric {
    Cosine => 1.0 - dot(a, b)
    Dot => -dot(a, b)
    L2 => l2_distance(a, b)
    L1 => l1_distance(a, b)
  }
}

///|
fn xorshift64(state : UInt64) -> UInt64 {
  let mut x = if state == 0UL { 0x9E3779B97F4A7C15UL } else { state }
  x = x ^ (x << 13)
  x = x ^ (x >> 7)
  x = x ^ (x << 17)
  x
}

///|
fn nearest_centroid(
  v : Array[Double],
  centroids : Array[Array[Double]],
  metric : Metric,
) -> Int32 {
  let mut best_c = 0
  let mut best_d = 1.0e300
  for c = 0; c < centroids.length(); c = c + 1 {
    let d = ivf_dist(v, centroids[c], metric)
    if d < best_d {
      best_d = d
      best_c = c
    }
  }
  best_c
}

///|
/// Build an `IvfIndex` from `(id, vector)` pairs using deterministic K-Means++
/// centroid seeding followed by Lloyd's refinement iterations.
pub fn IvfIndex::build(
  items : Array[(String, Array[Double])],
  config~ : IvfConfig = IvfConfig::default(),
) -> IvfIndex {
  let n = items.length()
  if n == 0 || items[0].1.is_empty() {
    return { config, dim: 0, centroids: [], cells: [], ids: [], vectors: [], }
  }
  let dim = items[0].1.length()
  let ids : Array[String] = []
  let vectors : Array[Array[Double]] = []
  for pair in items {
    ids.push(pair.0)
    vectors.push(ivf_prep(pair.1, config.metric))
  }

  let k_raw = if config.nlist < 1 { 1 } else { config.nlist }
  let k = if k_raw > n { n } else { k_raw }
  let mut rng = if config.seed == 0UL {
    0x243F6A8885A308D3UL
  } else {
    config.seed
  }

  // Phase 1: Deterministic K-Means++ seeding
  let centroids : Array[Array[Double]] = []
  rng = xorshift64(rng)
  let first_idx = (rng % n.to_uint64()).to_int()
  centroids.push(vectors[first_idx].copy())

  let min_d2 : Array[Double] = Array::make(n, 1.0e300)
  for ci = 1; ci < k; ci = ci + 1 {
    let last_c = centroids[ci - 1]
    let mut sum_d2 = 0.0
    for i = 0; i < n; i = i + 1 {
      let d2 = l2_distance_sq(vectors[i], last_c)
      if d2 < min_d2[i] {
        min_d2[i] = d2
      }
      sum_d2 += min_d2[i]
    }
    let mut chosen = ci % n
    if sum_d2 > 1.0e-12 {
      rng = xorshift64(rng)
      let u = (rng >> 11).to_double() / 9007199254740992.0
      let target = u * sum_d2
      let mut acc = 0.0
      for i = 0; i < n; i = i + 1 {
        acc += min_d2[i]
        if acc >= target {
          chosen = i
          break
        }
      }
    }
    centroids.push(vectors[chosen].copy())
  }

  // Phase 2: Lloyd's iterations (Spherical K-Means normalization for Cosine)
  let assignments : Array[Int32] = Array::make(n, -1)
  let max_it = if config.max_iters < 1 { 1 } else { config.max_iters }
  for iter = 0; iter < max_it; iter = iter + 1 {
    ignore(iter)
    let mut changed = false
    for i = 0; i < n; i = i + 1 {
      let c = nearest_centroid(vectors[i], centroids, config.metric)
      if assignments[i] != c {
        assignments[i] = c
        changed = true
      }
    }
    if !changed {
      break
    }
    let sums : Array[Array[Double]] = []
    let counts : Array[Int32] = Array::make(k, 0)
    for ci = 0; ci < k; ci = ci + 1 {
      ignore(ci)
      sums.push(Array::make(dim, 0.0))
    }
    for i = 0; i < n; i = i + 1 {
      let c = assignments[i]
      counts[c] += 1
      let v = vectors[i]
      let lim = if v.length() < dim { v.length() } else { dim }
      for d = 0; d < lim; d = d + 1 {
        sums[c][d] += v[d]
      }
    }
    for c = 0; c < k; c = c + 1 {
      if counts[c] > 0 {
        let inv = 1.0 / counts[c].to_double()
        let next_c : Array[Double] = Array::make(dim, 0.0)
        for d = 0; d < dim; d = d + 1 {
          next_c[d] = sums[c][d] * inv
        }
        centroids[c] = match config.metric {
          Cosine => normalize(next_c)
          _ => next_c
        }
      }
    }
  }

  // Phase 3: Populate inverted Voronoi cell lists
  let cells : Array[Array[Int32]] = []
  for ci = 0; ci < k; ci = ci + 1 {
    ignore(ci)
    cells.push([])
  }
  for i = 0; i < n; i = i + 1 {
    let c = nearest_centroid(vectors[i], centroids, config.metric)
    cells[c].push(i)
  }

  { config, dim, centroids, cells, ids, vectors, }
}

///|
/// Reconstruct an `IvfIndex` directly from pre-clustered centroids, cells, IDs,
/// and vectors without re-running K-Means++ (used by binary snapshot codecs).
pub fn IvfIndex::from_parts(
  config : IvfConfig,
  dim : Int32,
  centroids : Array[Array[Double]],
  cells : Array[Array[Int32]],
  ids : Array[String],
  vectors : Array[Array[Double]],
) -> IvfIndex {
  { config, dim, centroids, cells, ids, vectors, }
}

///|
pub fn IvfIndex::len(self : IvfIndex) -> Int32 {
  self.ids.length()
}

///|
pub fn IvfIndex::num_cells(self : IvfIndex) -> Int32 {
  self.centroids.length()
}

///|
/// Incrementally assign and append a new `(id, vector)` into its nearest coarse cell.
pub fn IvfIndex::add(
  self : IvfIndex,
  id : String,
  vector : Array[Double],
) -> Unit {
  if self.centroids.is_empty() {
    let v = ivf_prep(vector, self.config.metric)
    self.ids.push(id)
    self.vectors.push(v)
    self.centroids.push(v.copy())
    self.cells.push([0])
    return
  }
  let v = ivf_prep(vector, self.config.metric)
  let slot = self.ids.length()
  self.ids.push(id)
  self.vectors.push(v)
  let c = nearest_centroid(v, self.centroids, self.config.metric)
  self.cells[c].push(slot)
}

///|
/// Search the `nprobe` nearest coarse cells and return `(hits, candidates_scanned)`.
pub fn IvfIndex::search_with_stats(
  self : IvfIndex,
  query : Array[Double],
  k~ : Int32 = 10,
  nprobe~ : Int32 = 0,
) -> (Array[VectorHit], Int32) {
  if self.ids.is_empty() || self.centroids.is_empty() || k <= 0 {
    return ([], 0)
  }
  let q = ivf_prep(query, self.config.metric)
  let eff_probe_raw = if nprobe > 0 { nprobe } else { self.config.nprobe }
  let eff_probe = if eff_probe_raw > self.centroids.length() {
    self.centroids.length()
  } else if eff_probe_raw < 1 {
    1
  } else {
    eff_probe_raw
  }

  let cell_dists : Array[(Int32, Double)] = []
  for c = 0; c < self.centroids.length(); c = c + 1 {
    cell_dists.push((c, ivf_dist(q, self.centroids[c], self.config.metric)))
  }
  cell_dists.sort_by(fn(a, b) {
    if a.1 < b.1 {
      -1
    } else if a.1 > b.1 {
      1
    } else {
      a.0 - b.0
    }
  })

  let hits : Array[VectorHit] = []
  let mut scanned = 0
  for pi = 0; pi < eff_probe; pi = pi + 1 {
    let cid = cell_dists[pi].0
    for slot in self.cells[cid] {
      scanned += 1
      let d = ivf_dist(q, self.vectors[slot], self.config.metric)
      hits.push({
        id: self.ids[slot],
        score: distance_to_similarity(d, self.config.metric),
        distance: d,
      })
    }
  }
  (sort_and_truncate_vector_hits(hits, k), scanned)
}

///|
/// Adaptive predicate-filtered IVF-Flat search: probes the `nprobe` closest coarse
/// cells first and progressively expands to additional cells if fewer than `k`
/// predicate-matching vectors have been found.
pub fn IvfIndex::search_filtered(
  self : IvfIndex,
  query : Array[Double],
  predicate : (String) -> Bool,
  k~ : Int32 = 10,
  nprobe~ : Int32 = 0,
) -> Array[VectorHit] {
  if self.ids.is_empty() || self.centroids.is_empty() || k <= 0 {
    return []
  }
  let q = ivf_prep(query, self.config.metric)
  let eff_probe_raw = if nprobe > 0 { nprobe } else { self.config.nprobe }
  let min_probe = if eff_probe_raw > self.centroids.length() {
    self.centroids.length()
  } else if eff_probe_raw < 1 {
    1
  } else {
    eff_probe_raw
  }

  let cell_dists : Array[(Int32, Double)] = []
  for c = 0; c < self.centroids.length(); c = c + 1 {
    cell_dists.push((c, ivf_dist(q, self.centroids[c], self.config.metric)))
  }
  cell_dists.sort_by(fn(a, b) {
    if a.1 < b.1 {
      -1
    } else if a.1 > b.1 {
      1
    } else {
      a.0 - b.0
    }
  })

  let hits : Array[VectorHit] = []
  for pi = 0; pi < cell_dists.length(); pi = pi + 1 {
    if pi >= min_probe && hits.length() >= k {
      break
    }
    let cid = cell_dists[pi].0
    for slot in self.cells[cid] {
      if !predicate(self.ids[slot]) {
        continue
      }
      let d = ivf_dist(q, self.vectors[slot], self.config.metric)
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
/// Approximate K-nearest-neighbor search probing the `nprobe` closest coarse cells.
pub fn IvfIndex::search(
  self : IvfIndex,
  query : Array[Double],
  k~ : Int32 = 10,
  nprobe~ : Int32 = 0,
) -> Array[VectorHit] {
  self.search_with_stats(query, k~, nprobe~).0
}
