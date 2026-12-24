///|
/// Configuration for Product Quantization (PQ8, Jégou et al. TPAMI 2011).
/// Splits each `D`-dimensional vector into `m` subspaces and quantizes each
/// subspace with `ksub` (`<= 256`) K-Means++ centroids so each vector compresses
/// into `m` bytes (e.g., `128D` float64 -> `16` bytes = `64x` compression).
#derive(Eq, Debug)
pub(all) struct PqConfig {
  m : Int32
  ksub : Int32
  max_iters : Int32
  metric : Metric
  seed : UInt64
}

///|
pub fn PqConfig::default() -> PqConfig {
  { m: 4, ksub: 16, max_iters: 15, metric: Cosine, seed: 0x517CC1B727220A95UL, }
}

///|
pub fn PqConfig::new(
  m~ : Int32 = 4,
  ksub~ : Int32 = 16,
  max_iters~ : Int32 = 15,
  metric~ : Metric = Cosine,
  seed~ : UInt64 = 0x517CC1B727220A95UL,
) -> PqConfig {
  let eff_m = if m < 1 { 1 } else { m }
  let eff_k = if ksub < 1 { 1 } else if ksub > 256 { 256 } else { ksub }
  let eff_iters = if max_iters < 1 { 1 } else { max_iters }
  { m: eff_m, ksub: eff_k, max_iters: eff_iters, metric, seed, }
}

///|
/// Trained Product Quantizer storing subspace partitions and K-Means++ codebooks.
#derive(Eq, Debug)
pub struct PqQuantizer {
  dim : Int32
  m : Int32
  sub_starts : Array[Int32]
  sub_lens : Array[Int32]
  // codebooks[subspace][centroid_idx][sub_dim]
  codebooks : Array[Array[Array[Double]]]
}

///|
fn pq_compute_partitions(
  dim : Int32,
  m : Int32,
) -> (Int32, Array[Int32], Array[Int32]) {
  if dim <= 0 {
    return (0, [], [])
  }
  let eff_m = if m < 1 { 1 } else if m > dim { dim } else { m }
  let base = dim / eff_m
  let rem = dim % eff_m
  let starts : Array[Int32] = []
  let lens : Array[Int32] = []
  let mut offset = 0
  for s = 0; s < eff_m; s = s + 1 {
    let slen = if s < rem { base + 1 } else { base }
    starts.push(offset)
    lens.push(slen)
    offset += slen
  }
  (eff_m, starts, lens)
}

///|
fn pq_sub_l2_sq(a : Array[Double], b : Array[Double]) -> Double {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  let mut acc = 0.0
  for i = 0; i < n; i = i + 1 {
    let d = a[i] - b[i]
    acc += d * d
  }
  acc
}

///|
fn pq_nearest_sub_centroid(
  sub : Array[Double],
  centroids : Array[Array[Double]],
) -> Int32 {
  let mut best_idx = 0
  let mut best_d = 1.0e300
  for c = 0; c < centroids.length(); c = c + 1 {
    let d = pq_sub_l2_sq(sub, centroids[c])
    if d < best_d {
      best_d = d
      best_idx = c
    }
  }
  best_idx
}

///|
fn pq_train_subspace(
  subs : Array[Array[Double]],
  sub_dim : Int32,
  ksub : Int32,
  max_iters : Int32,
  seed : UInt64,
) -> Array[Array[Double]] {
  let n = subs.length()
  if n == 0 || sub_dim <= 0 {
    return []
  }
  let k = if ksub > n { n } else if ksub < 1 { 1 } else { ksub }
  let mut rng = if seed == 0UL { 0x9E3779B97F4A7C15UL } else { seed }
  let next_u64 = fn() -> UInt64 {
    rng = rng ^ (rng << 13)
    rng = rng ^ (rng >> 7)
    rng = rng ^ (rng << 17)
    rng
  }
  let next_unit = fn() -> Double {
    (next_u64() >> 11).to_double() / 9007199254740992.0
  }

  // Deterministic K-Means++ initialization
  let centroids : Array[Array[Double]] = []
  let first = (next_u64() % n.to_uint64()).to_int()
  centroids.push(subs[first].copy())
  let min_dists : Array[Double] = Array::make(n, 1.0e300)

  for ci = 1; ci < k; ci = ci + 1 {
    ignore(ci)
    let last_c = centroids[centroids.length() - 1]
    let mut total_w = 0.0
    for i = 0; i < n; i = i + 1 {
      let d2 = pq_sub_l2_sq(subs[i], last_c)
      if d2 < min_dists[i] {
        min_dists[i] = d2
      }
      total_w += min_dists[i]
    }
    let mut chosen = 0
    if total_w <= 1.0e-18 {
      chosen = ci % n
    } else {
      let threshold = next_unit() * total_w
      let mut acc = 0.0
      chosen = n - 1
      for i = 0; i < n; i = i + 1 {
        acc += min_dists[i]
        if acc >= threshold {
          chosen = i
          break
        }
      }
    }
    centroids.push(subs[chosen].copy())
  }

  // Lloyd refinement iterations
  let assignments : Array[Int32] = Array::make(n, -1)
  for iter = 0; iter < max_iters; iter = iter + 1 {
    ignore(iter)
    let mut changed = false
    for i = 0; i < n; i = i + 1 {
      let c = pq_nearest_sub_centroid(subs[i], centroids)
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
    for c = 0; c < k; c = c + 1 {
      ignore(c)
      sums.push(Array::make(sub_dim, 0.0))
    }
    for i = 0; i < n; i = i + 1 {
      let c = assignments[i]
      counts[c] += 1
      let v = subs[i]
      for d = 0; d < sub_dim; d = d + 1 {
        sums[c][d] += v[d]
      }
    }
    for c = 0; c < k; c = c + 1 {
      if counts[c] > 0 {
        let inv = 1.0 / counts[c].to_double()
        for d = 0; d < sub_dim; d = d + 1 {
          centroids[c][d] = sums[c][d] * inv
        }
      } else {
        // Re-seed empty centroid using the farthest training sub-vector
        let mut far_idx = 0
        let mut far_d = -1.0
        for i = 0; i < n; i = i + 1 {
          let d2 = pq_sub_l2_sq(subs[i], centroids[assignments[i]])
          if d2 > far_d {
            far_d = d2
            far_idx = i
          }
        }
        centroids[c] = subs[far_idx].copy()
      }
    }
  }
  centroids
}

///|
/// Reconstruct a `PqQuantizer` directly from deserialized subspace codebooks.
pub fn PqQuantizer::from_parts(
  dim : Int32,
  codebooks : Array[Array[Array[Double]]],
) -> PqQuantizer {
  let (eff_m, sub_starts, sub_lens) = pq_compute_partitions(
    dim,
    codebooks.length(),
  )
  { dim, m: eff_m, sub_starts, sub_lens, codebooks, }
}

///|
/// Fit a `PqQuantizer` on a corpus of dense vectors using deterministic K-Means++
/// per subspace.
pub fn PqQuantizer::fit(
  vectors : Array[Array[Double]],
  config~ : PqConfig = PqConfig::default(),
) -> PqQuantizer {
  if vectors.is_empty() || vectors[0].is_empty() {
    return { dim: 0, m: 0, sub_starts: [], sub_lens: [], codebooks: [], }
  }
  let dim = vectors[0].length()
  let (eff_m, sub_starts, sub_lens) = pq_compute_partitions(dim, config.m)
  let codebooks : Array[Array[Array[Double]]] = []

  for s = 0; s < eff_m; s = s + 1 {
    let start = sub_starts[s]
    let slen = sub_lens[s]
    let subs : Array[Array[Double]] = []
    for v in vectors {
      let sub : Array[Double] = Array::make(slen, 0.0)
      for d = 0; d < slen; d = d + 1 {
        let idx = start + d
        if idx < v.length() {
          sub[d] = v[idx]
        }
      }
      subs.push(sub)
    }
    let sub_seed = config.seed ^ ((s + 1).to_uint64() * 0x9E3779B97F4A7C15UL)
    codebooks.push(
      pq_train_subspace(subs, slen, config.ksub, config.max_iters, sub_seed),
    )
  }
  { dim, m: eff_m, sub_starts, sub_lens, codebooks, }
}

///|
/// Encode a dense vector into `m` unsigned 8-bit subspace centroid codes.
pub fn PqQuantizer::encode(
  self : PqQuantizer,
  v : Array[Double],
) -> Array[Byte] {
  let out : Array[Byte] = Array::make(self.m, b'\x00')
  for s = 0; s < self.m; s = s + 1 {
    let start = self.sub_starts[s]
    let slen = self.sub_lens[s]
    let sub : Array[Double] = Array::make(slen, 0.0)
    for d = 0; d < slen; d = d + 1 {
      let idx = start + d
      if idx < v.length() {
        sub[d] = v[idx]
      }
    }
    let cid = pq_nearest_sub_centroid(sub, self.codebooks[s])
    out[s] = cid.to_byte()
  }
  out
}

///|
/// Reconstruct an approximate full-dimensional vector from PQ8 codes.
pub fn PqQuantizer::decode(
  self : PqQuantizer,
  codes : Array[Byte],
) -> Array[Double] {
  let out : Array[Double] = Array::make(self.dim, 0.0)
  let limit = if codes.length() < self.m { codes.length() } else { self.m }
  for s = 0; s < limit; s = s + 1 {
    let cb = self.codebooks[s]
    let cid = codes[s].to_int()
    if cid >= 0 && cid < cb.length() {
      let c = cb[cid]
      let start = self.sub_starts[s]
      let slen = self.sub_lens[s]
      for d = 0; d < slen; d = d + 1 {
        out[start + d] = c[d]
      }
    }
  }
  out
}

///|
/// Precompute the per-query `m x ksub` Asymmetric Distance Computation (ADC) lookup table.
pub fn PqQuantizer::build_distance_table(
  self : PqQuantizer,
  query : Array[Double],
  metric : Metric,
) -> Array[Array[Double]] {
  let q_eff = match metric {
    Cosine => normalize(query)
    _ => query
  }
  let table : Array[Array[Double]] = []
  for s = 0; s < self.m; s = s + 1 {
    let start = self.sub_starts[s]
    let slen = self.sub_lens[s]
    let cb = self.codebooks[s]
    let row : Array[Double] = Array::make(cb.length(), 0.0)
    for c = 0; c < cb.length(); c = c + 1 {
      let cent = cb[c]
      let mut acc = 0.0
      for d = 0; d < slen; d = d + 1 {
        let qv = if start + d < q_eff.length() { q_eff[start + d] } else { 0.0 }
        match metric {
          Dot => acc += qv * cent[d]
          Cosine | L2 => {
            let diff = qv - cent[d]
            acc += diff * diff
          }
          L1 => acc += (qv - cent[d]).abs()
        }
      }
      row[c] = acc
    }
    table.push(row)
  }
  table
}

///|
/// Sum the per-subspace ADC lookup entries for one encoded vector. Byte codes
/// are non-negative, so only the upper bound check against each table row is
/// needed; truncated code arrays safely sum the available prefixes.
fn pq_adc_sum(
  quantizer : PqQuantizer,
  table : Array[Array[Double]],
  codes : Array[Byte],
) -> Double {
  let limit = if codes.length() < quantizer.m {
    codes.length()
  } else {
    quantizer.m
  }
  let mut acc = 0.0
  for s = 0; s < limit; s = s + 1 {
    let row = table[s]
    let cid = codes[s].to_int()
    if cid < row.length() {
      acc += row[cid]
    }
  }
  acc
}

///|
/// Compute the approximate metric distance between a query (via its precomputed
/// ADC `table`) and a PQ8-encoded vector in `O(m)` table lookups.
pub fn PqQuantizer::adc_distance(
  self : PqQuantizer,
  table : Array[Array[Double]],
  codes : Array[Byte],
  metric : Metric,
) -> Double {
  let acc = pq_adc_sum(self, table, codes)
  match metric {
    Cosine => 0.5 * acc
    Dot => -acc
    L2 => if acc > 0.0 { acc.sqrt() } else { 0.0 }
    L1 => acc
  }
}

///|
/// Vector payload compression ratio relative to uncompressed 64-bit `Double` arrays.
pub fn PqQuantizer::compression_ratio(self : PqQuantizer) -> Double {
  if self.dim <= 0 || self.m <= 0 {
    1.0
  } else {
    (self.dim * 8).to_double() / self.m.to_double()
  }
}

///|
/// Compact Product-Quantized (PQ8) vector search index using fast O(M) ADC lookup tables.
pub struct PqIndex {
  config : PqConfig
  quantizer : PqQuantizer
  ids : Array[String]
  codes : Array[Array[Byte]]
}

///|
/// Build a `PqIndex` by training subspace codebooks on `items` and encoding all vectors.
pub fn PqIndex::build(
  items : Array[(String, Array[Double])],
  config~ : PqConfig = PqConfig::default(),
) -> PqIndex {
  let prepped : Array[Array[Double]] = []
  let ids : Array[String] = []
  for pair in items {
    ids.push(pair.0)
    match config.metric {
      Cosine => prepped.push(normalize(pair.1))
      _ => prepped.push(pair.1)
    }
  }
  let quantizer = PqQuantizer::fit(prepped, config~)
  let codes : Array[Array[Byte]] = []
  for v in prepped {
    codes.push(quantizer.encode(v))
  }
  { config, quantizer, ids, codes, }
}

///|
/// Reconstruct a `PqIndex` directly from deserialized codebooks, IDs, and PQ8 codes
/// with zero K-Means++ retraining.
pub fn PqIndex::from_parts(
  config : PqConfig,
  quantizer : PqQuantizer,
  ids : Array[String],
  codes : Array[Array[Byte]],
) -> PqIndex {
  { config, quantizer, ids, codes, }
}

///|
pub fn PqIndex::len(self : PqIndex) -> Int32 {
  self.ids.length()
}

///|
pub fn PqIndex::compression_ratio(self : PqIndex) -> Double {
  self.quantizer.compression_ratio()
}

///|
/// Incrementally encode and append a new `(id, vector)` using the trained codebooks.
pub fn PqIndex::add(
  self : PqIndex,
  id : String,
  vector : Array[Double],
) -> Unit {
  if self.quantizer.m <= 0 {
    return
  }
  let v = match self.config.metric {
    Cosine => normalize(vector)
    _ => vector
  }
  self.ids.push(id)
  self.codes.push(self.quantizer.encode(v))
}

///|
/// Predicate-filtered PQ8 ADC search: skips non-matching IDs prior to table summation.
pub fn PqIndex::search_filtered(
  self : PqIndex,
  query : Array[Double],
  predicate : (String) -> Bool,
  k~ : Int32 = 10,
) -> Array[VectorHit] {
  if self.ids.is_empty() || self.quantizer.m <= 0 || k <= 0 {
    return []
  }
  let metric = self.config.metric
  let table = self.quantizer.build_distance_table(query, metric)
  let quantizer = self.quantizer
  let hits : Array[VectorHit] = []
  // Branch on metric once per query instead of once per candidate vector.
  match metric {
    Dot =>
      for i = 0; i < self.ids.length(); i = i + 1 {
        if !predicate(self.ids[i]) {
          continue
        }
        let dist = -pq_adc_sum(quantizer, table, self.codes[i])
        hits.push({
          id: self.ids[i],
          score: distance_to_similarity(dist, Dot),
          distance: dist,
        })
      }
    Cosine =>
      for i = 0; i < self.ids.length(); i = i + 1 {
        if !predicate(self.ids[i]) {
          continue
        }
        let dist = 0.5 * pq_adc_sum(quantizer, table, self.codes[i])
        hits.push({
          id: self.ids[i],
          score: distance_to_similarity(dist, Cosine),
          distance: dist,
        })
      }
    L2 =>
      for i = 0; i < self.ids.length(); i = i + 1 {
        if !predicate(self.ids[i]) {
          continue
        }
        let acc = pq_adc_sum(quantizer, table, self.codes[i])
        let dist = if acc > 0.0 { acc.sqrt() } else { 0.0 }
        hits.push({
          id: self.ids[i],
          score: distance_to_similarity(dist, L2),
          distance: dist,
        })
      }
    L1 =>
      for i = 0; i < self.ids.length(); i = i + 1 {
        if !predicate(self.ids[i]) {
          continue
        }
        let dist = pq_adc_sum(quantizer, table, self.codes[i])
        hits.push({
          id: self.ids[i],
          score: distance_to_similarity(dist, L1),
          distance: dist,
        })
      }
  }
  sort_and_truncate_vector_hits(hits, k)
}

///|
/// Search the PQ8 index using precomputed Asymmetric Distance Computation (ADC).
pub fn PqIndex::search(
  self : PqIndex,
  query : Array[Double],
  k~ : Int32 = 10,
) -> Array[VectorHit] {
  self.search_filtered(query, fn(_) { true }, k~)
}
