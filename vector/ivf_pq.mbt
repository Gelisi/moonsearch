///|
/// Combined configuration for the IVF-PQ8 residual vector index.
#derive(Eq, Debug)
pub(all) struct IvfPqConfig {
  ivf : IvfConfig
  pq : PqConfig
}

///|
pub fn IvfPqConfig::default() -> IvfPqConfig {
  { ivf: IvfConfig::default(), pq: PqConfig::default(), }
}

///|
pub fn IvfPqConfig::new(
  ivf~ : IvfConfig = IvfConfig::default(),
  pq~ : PqConfig = PqConfig::default(),
) -> IvfPqConfig {
  { ivf, pq, }
}

///|
/// Coarse IVF inverted buckets + per-cell residual PQ8 codes with O(M) ADC
/// lookup tables. Coarse centroids route a query to `nprobe` cells; vectors are
/// stored as residual PQ8 codes relative to their assigned centroid so the
/// coarse bucket materializes only the encoded residual payload (no f64 vectors).
pub struct IvfPq8Index {
  config : IvfPqConfig
  dim : Int32
  quantizer : PqQuantizer
  centroids : Array[Array[Double]]
  cells : Array[Array[Int32]]
  ids : Array[String]
  codes : Array[Array[Byte]]
}

///|
fn ivf_pq_prep(v : Array[Double], metric : Metric) -> Array[Double] {
  match metric {
    Cosine => normalize(v)
    _ => v.copy()
  }
}

///|
/// Difference `a - b` projected/padded to `dim` components.
fn ivf_pq_diff(
  a : Array[Double],
  b : Array[Double],
  dim : Int32,
) -> Array[Double] {
  let out : Array[Double] = Array::make(dim, 0.0)
  let mut d = 0
  while d < dim {
    let av = if d < a.length() { a[d] } else { 0.0 }
    let bv = if d < b.length() { b[d] } else { 0.0 }
    out[d] = av - bv
    d += 1
  }
  out
}

///|
/// Build an `IvfPq8Index`: deterministic K-Means++ coarse cells from `IvfConfig`,
/// then train PQ8 codebooks on residual vectors `v - centroid(cell(v))` and
/// encode every vector into `m` bytes.
pub fn IvfPq8Index::build(
  items : Array[(String, Array[Double])],
  config~ : IvfPqConfig = IvfPqConfig::default(),
) -> IvfPq8Index {
  let n = items.length()
  if n == 0 || items[0].1.is_empty() {
    return {
      config,
      dim: 0,
      quantizer: PqQuantizer::fit([]),
      centroids: [],
      cells: [],
      ids: [],
      codes: [],
    }
  }
  let ivf = IvfIndex::build(items, config=config.ivf)
  let dim = ivf.dim
  let n_ivf = ivf.ids.length()
  let slot_cell : Array[Int32] = Array::make(n_ivf, 0)
  let mut c = 0
  while c < ivf.cells.length() {
    for slot in ivf.cells[c] {
      slot_cell[slot] = c
    }
    c += 1
  }
  let residuals : Array[Array[Double]] = []
  let mut i = 0
  while i < n_ivf {
    let centroid = ivf.centroids[slot_cell[i]]
    residuals.push(ivf_pq_diff(ivf.vectors[i], centroid, dim))
    i += 1
  }
  let quantizer = PqQuantizer::fit(residuals, config=config.pq)
  let codes : Array[Array[Byte]] = []
  for residual in residuals {
    codes.push(quantizer.encode(residual))
  }
  {
    config,
    dim,
    quantizer,
    centroids: ivf.centroids,
    cells: ivf.cells,
    ids: ivf.ids,
    codes,
  }
}

///|
/// Reconstruct an `IvfPq8Index` directly from deserialized coarse centroids,
/// cell lists, PQ8 codebooks, IDs, and residual codes without retraining.
pub fn IvfPq8Index::from_parts(
  config : IvfPqConfig,
  dim : Int32,
  quantizer : PqQuantizer,
  centroids : Array[Array[Double]],
  cells : Array[Array[Int32]],
  ids : Array[String],
  codes : Array[Array[Byte]],
) -> IvfPq8Index {
  { config, dim, quantizer, centroids, cells, ids, codes, }
}

///|
pub fn IvfPq8Index::len(self : IvfPq8Index) -> Int32 {
  self.ids.length()
}

///|
pub fn IvfPq8Index::num_cells(self : IvfPq8Index) -> Int32 {
  self.centroids.length()
}

///|
pub fn IvfPq8Index::compression_ratio(self : IvfPq8Index) -> Double {
  self.quantizer.compression_ratio()
}

///|
/// Incrementally assign a vector to its nearest coarse centroid and append its
/// residual PQ8 code using the already-trained codebooks.
pub fn IvfPq8Index::add(
  self : IvfPq8Index,
  id : String,
  vector : Array[Double],
) -> Unit {
  if self.dim <= 0 || self.centroids.is_empty() || self.quantizer.m <= 0 {
    return
  }
  let v = ivf_pq_prep(vector, self.config.ivf.metric)
  let c = nearest_centroid(v, self.centroids, self.config.ivf.metric)
  let residual = ivf_pq_diff(v, self.centroids[c], self.dim)
  let slot = self.ids.length()
  self.ids.push(id)
  self.codes.push(self.quantizer.encode(residual))
  self.cells[c].push(slot)
}

///|
fn IvfPq8Index::cell_adc_table(
  self : IvfPq8Index,
  q : Array[Double],
  centroid : Array[Double],
  metric : Metric,
) -> Array[Array[Double]] {
  match metric {
    Dot => self.quantizer.build_distance_table(q, Dot)
    Cosine | L2 => {
      let residual = ivf_pq_diff(q, centroid, self.dim)
      self.quantizer.build_distance_table(residual, L2)
    }
    L1 => {
      let residual = ivf_pq_diff(q, centroid, self.dim)
      self.quantizer.build_distance_table(residual, L1)
    }
  }
}

///|
fn IvfPq8Index::slot_adc_distance(
  self : IvfPq8Index,
  q : Array[Double],
  centroid : Array[Double],
  table : Array[Array[Double]],
  slot : Int32,
  metric : Metric,
) -> Double {
  let code = self.codes[slot]
  match metric {
    Cosine => {
      let l2 = self.quantizer.adc_distance(table, code, L2)
      0.5 * l2 * l2
    }
    L2 => self.quantizer.adc_distance(table, code, L2)
    L1 => self.quantizer.adc_distance(table, code, L1)
    Dot => self.quantizer.adc_distance(table, code, Dot) - dot(q, centroid)
  }
}

///|
/// Search the `nprobe` nearest coarse cells using residual PQ8 ADC lookup
/// tables. Returns `(hits, candidates_scanned)`.
pub fn IvfPq8Index::search_with_stats(
  self : IvfPq8Index,
  query : Array[Double],
  k~ : Int32 = 10,
  nprobe~ : Int32 = 0,
) -> (Array[VectorHit], Int32) {
  if self.ids.is_empty() ||
    self.centroids.is_empty() ||
    self.quantizer.m <= 0 ||
    k <= 0 {
    return ([], 0)
  }
  let metric = self.config.ivf.metric
  let q = ivf_pq_prep(query, metric)
  let eff_probe_raw = if nprobe > 0 { nprobe } else { self.config.ivf.nprobe }
  let eff_probe = if eff_probe_raw > self.centroids.length() {
    self.centroids.length()
  } else if eff_probe_raw < 1 {
    1
  } else {
    eff_probe_raw
  }
  let cell_dists : Array[(Int32, Double)] = []
  let mut c = 0
  while c < self.centroids.length() {
    cell_dists.push((c, ivf_dist(q, self.centroids[c], metric)))
    c += 1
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
  let mut pi = 0
  while pi < eff_probe {
    let cid = cell_dists[pi].0
    let centroid = self.centroids[cid]
    let table = self.cell_adc_table(q, centroid, metric)
    for slot in self.cells[cid] {
      scanned += 1
      let dist = self.slot_adc_distance(q, centroid, table, slot, metric)
      hits.push({
        id: self.ids[slot],
        score: distance_to_similarity(dist, metric),
        distance: dist,
      })
    }
    pi += 1
  }
  (sort_and_truncate_vector_hits(hits, k), scanned)
}

///|
/// Adaptive predicate-filtered IVF-PQ8 search: probes nearest cells first and
/// expands until at least `k` predicate-matching vectors have been collected.
pub fn IvfPq8Index::search_filtered(
  self : IvfPq8Index,
  query : Array[Double],
  predicate : (String) -> Bool,
  k~ : Int32 = 10,
  nprobe~ : Int32 = 0,
) -> Array[VectorHit] {
  if self.ids.is_empty() ||
    self.centroids.is_empty() ||
    self.quantizer.m <= 0 ||
    k <= 0 {
    return []
  }
  let metric = self.config.ivf.metric
  let q = ivf_pq_prep(query, metric)
  let eff_probe_raw = if nprobe > 0 { nprobe } else { self.config.ivf.nprobe }
  let min_probe = if eff_probe_raw > self.centroids.length() {
    self.centroids.length()
  } else if eff_probe_raw < 1 {
    1
  } else {
    eff_probe_raw
  }
  let cell_dists : Array[(Int32, Double)] = []
  let mut c = 0
  while c < self.centroids.length() {
    cell_dists.push((c, ivf_dist(q, self.centroids[c], metric)))
    c += 1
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
  let mut pi = 0
  while pi < cell_dists.length() {
    if pi >= min_probe && hits.length() >= k {
      break
    }
    let cid = cell_dists[pi].0
    let centroid = self.centroids[cid]
    let table = self.cell_adc_table(q, centroid, metric)
    for slot in self.cells[cid] {
      if !predicate(self.ids[slot]) {
        continue
      }
      let dist = self.slot_adc_distance(q, centroid, table, slot, metric)
      hits.push({
        id: self.ids[slot],
        score: distance_to_similarity(dist, metric),
        distance: dist,
      })
    }
    pi += 1
  }
  sort_and_truncate_vector_hits(hits, k)
}

///|
pub fn IvfPq8Index::search(
  self : IvfPq8Index,
  query : Array[Double],
  k~ : Int32 = 10,
  nprobe~ : Int32 = 0,
) -> Array[VectorHit] {
  self.search_with_stats(query, k~, nprobe~).0
}
