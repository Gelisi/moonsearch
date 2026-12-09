///|
/// Vector similarity / distance metric.
#derive(Eq, Debug)
pub(all) enum Metric {
  Cosine
  Dot
  L2
  L1
}

///|
/// Ranked vector search hit carrying both normalized similarity score (higher is better)
/// and raw metric distance (lower is closer).
#derive(Eq, Debug)
pub(all) struct VectorHit {
  id : String
  score : Double
  distance : Double
}

///|
/// Inner (dot) product of two dense vectors (truncates to min shared length).
pub fn dot(a : Array[Double], b : Array[Double]) -> Double {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  let mut acc = 0.0
  for i = 0; i < n; i = i + 1 {
    acc += a[i] * b[i]
  }
  acc
}

///|
/// Euclidean L2 norm `||v||_2`.
pub fn l2_norm(v : Array[Double]) -> Double {
  let mut acc = 0.0
  for x in v {
    acc += x * x
  }
  acc.sqrt()
}

///|
/// Return a unit-length L2-normalized copy of `v` (or all-zero copy if norm == 0).
pub fn normalize(v : Array[Double]) -> Array[Double] {
  let norm = l2_norm(v)
  let out : Array[Double] = Array::make(v.length(), 0.0)
  if norm <= 1.0e-12 {
    return out
  }
  let inv = 1.0 / norm
  for i = 0; i < v.length(); i = i + 1 {
    out[i] = v[i] * inv
  }
  out
}

///|
/// Cosine similarity in `[-1.0, 1.0]`; returns `0.0` if either vector has zero norm.
pub fn cosine_similarity(a : Array[Double], b : Array[Double]) -> Double {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  let mut ab = 0.0
  let mut aa = 0.0
  let mut bb = 0.0
  for i = 0; i < n; i = i + 1 {
    let x = a[i]
    let y = b[i]
    ab += x * y
    aa += x * x
    bb += y * y
  }
  let denom = (aa * bb).sqrt()
  if denom <= 1.0e-12 {
    0.0
  } else {
    let c = ab / denom
    if c > 1.0 {
      1.0
    } else if c < -1.0 {
      -1.0
    } else {
      c
    }
  }
}

///|
/// Squared Euclidean distance `||a - b||_2^2`.
pub fn l2_distance_sq(a : Array[Double], b : Array[Double]) -> Double {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  let mut acc = 0.0
  for i = 0; i < n; i = i + 1 {
    let d = a[i] - b[i]
    acc += d * d
  }
  acc
}

///|
/// Euclidean L2 distance `||a - b||_2`.
pub fn l2_distance(a : Array[Double], b : Array[Double]) -> Double {
  l2_distance_sq(a, b).sqrt()
}

///|
/// Manhattan L1 distance `sum_i |a_i - b_i|`.
pub fn l1_distance(a : Array[Double], b : Array[Double]) -> Double {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  let mut acc = 0.0
  for i = 0; i < n; i = i + 1 {
    acc += (a[i] - b[i]).abs()
  }
  acc
}

///|
/// Metric distance (lower is closer):
/// - `Cosine`: `1.0 - cosine_similarity(a, b)` in `[0.0, 2.0]`
/// - `Dot`: `-dot(a, b)`
/// - `L2`: Euclidean distance
/// - `L1`: Manhattan distance
pub fn distance(
  a : Array[Double],
  b : Array[Double],
  metric : Metric,
) -> Double {
  match metric {
    Cosine => 1.0 - cosine_similarity(a, b)
    Dot => -dot(a, b)
    L2 => l2_distance(a, b)
    L1 => l1_distance(a, b)
  }
}

///|
/// Convert a raw metric distance back into a higher-is-better similarity score.
pub fn distance_to_similarity(dist : Double, metric : Metric) -> Double {
  match metric {
    Cosine => 1.0 - dist
    Dot => -dist
    L2 | L1 => 1.0 / (1.0 + (if dist < 0.0 { 0.0 } else { dist }))
  }
}

///|
/// Compute higher-is-better similarity directly between two vectors.
pub fn similarity(
  a : Array[Double],
  b : Array[Double],
  metric : Metric,
) -> Double {
  distance_to_similarity(distance(a, b, metric), metric)
}

///|
/// Sort vector hits by ascending distance (tie-broken by ID) and truncate to `k`.
pub fn sort_and_truncate_vector_hits(
  hits : Array[VectorHit],
  k : Int32,
) -> Array[VectorHit] {
  hits.sort_by(fn(a, b) {
    if a.distance < b.distance {
      -1
    } else if a.distance > b.distance {
      1
    } else {
      a.id.compare(b.id)
    }
  })
  if k > 0 && hits.length() > k {
    let out : Array[VectorHit] = []
    for i = 0; i < k; i = i + 1 {
      out.push(hits[i])
    }
    out
  } else {
    hits
  }
}

///|
/// Compute Recall@K between an approximate result list and exact ground truth.
pub fn recall_at_k(
  approx : Array[VectorHit],
  exact : Array[VectorHit],
) -> Double {
  if exact.is_empty() {
    return 1.0
  }
  let truth : Map[String, Bool] = Map([])
  for h in exact {
    truth.set(h.id, true)
  }
  let mut matched = 0
  for h in approx {
    if truth.get(h.id) is Some(_) {
      matched += 1
    }
  }
  matched.to_double() / exact.length().to_double()
}
