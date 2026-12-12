///|
/// Per-dimension min-max Scalar Quantizer (SQ8) compressing 64-bit `Double`
/// embeddings into 8-bit unsigned codes (`[0..255]`, ~8x memory reduction).
#derive(Eq, Debug)
pub struct Sq8Quantizer {
  dim : Int32
  mins : Array[Double]
  scales : Array[Double]
}

///|
/// Calibrate an `Sq8Quantizer` from a training corpus of dense vectors.
pub fn Sq8Quantizer::fit(vectors : Array[Array[Double]]) -> Sq8Quantizer {
  if vectors.is_empty() || vectors[0].is_empty() {
    return { dim: 0, mins: [], scales: [], }
  }
  let dim = vectors[0].length()
  let mins : Array[Double] = Array::make(dim, vectors[0][0])
  let maxs : Array[Double] = Array::make(dim, vectors[0][0])
  for d = 0; d < dim; d = d + 1 {
    mins[d] = vectors[0][d]
    maxs[d] = vectors[0][d]
  }
  for i = 1; i < vectors.length(); i = i + 1 {
    let v = vectors[i]
    let limit = if v.length() < dim { v.length() } else { dim }
    for d = 0; d < limit; d = d + 1 {
      let x = v[d]
      if x < mins[d] {
        mins[d] = x
      }
      if x > maxs[d] {
        maxs[d] = x
      }
    }
  }
  let scales : Array[Double] = Array::make(dim, 1.0)
  for d = 0; d < dim; d = d + 1 {
    let span = maxs[d] - mins[d]
    scales[d] = if span > 1.0e-12 { span / 255.0 } else { 0.0 }
  }
  { dim, mins, scales, }
}

///|
/// Quantize a float vector into 8-bit codes.
pub fn Sq8Quantizer::encode(
  self : Sq8Quantizer,
  v : Array[Double],
) -> Array[Byte] {
  let out : Array[Byte] = Array::make(self.dim, b'\x00')
  let limit = if v.length() < self.dim { v.length() } else { self.dim }
  for d = 0; d < limit; d = d + 1 {
    let scale = self.scales[d]
    if scale <= 0.0 {
      out[d] = b'\x00'
    } else {
      let scaled = (v[d] - self.mins[d]) / scale
      let rounded = (scaled + 0.5).floor().to_int()
      let clamped = if rounded < 0 {
        0
      } else if rounded > 255 {
        255
      } else {
        rounded
      }
      out[d] = clamped.to_byte()
    }
  }
  out
}

///|
/// Reconstruct an approximate `Double` vector from SQ8 codes.
pub fn Sq8Quantizer::decode(
  self : Sq8Quantizer,
  codes : Array[Byte],
) -> Array[Double] {
  let out : Array[Double] = Array::make(self.dim, 0.0)
  let limit = if codes.length() < self.dim { codes.length() } else { self.dim }
  for d = 0; d < limit; d = d + 1 {
    out[d] = self.mins[d] + codes[d].to_int().to_double() * self.scales[d]
  }
  out
}

///|
/// Asymmetric Distance Computation (ADC): squared Euclidean distance between a
/// full-precision query vector and an SQ8-compressed code without allocating.
pub fn Sq8Quantizer::asymmetric_l2_sq(
  self : Sq8Quantizer,
  query : Array[Double],
  codes : Array[Byte],
) -> Double {
  let limit = if query.length() < self.dim { query.length() } else { self.dim }
  let n = if codes.length() < limit { codes.length() } else { limit }
  let mut acc = 0.0
  for d = 0; d < n; d = d + 1 {
    let approx = self.mins[d] + codes[d].to_int().to_double() * self.scales[d]
    let diff = query[d] - approx
    acc += diff * diff
  }
  acc
}

///|
/// Asymmetric dot product between a full-precision query and an SQ8-compressed vector.
pub fn Sq8Quantizer::asymmetric_dot(
  self : Sq8Quantizer,
  query : Array[Double],
  codes : Array[Byte],
) -> Double {
  let limit = if query.length() < self.dim { query.length() } else { self.dim }
  let n = if codes.length() < limit { codes.length() } else { limit }
  let mut acc = 0.0
  for d = 0; d < n; d = d + 1 {
    let approx = self.mins[d] + codes[d].to_int().to_double() * self.scales[d]
    acc += query[d] * approx
  }
  acc
}

///|
/// Theoretical payload compression ratio relative to uncompressed 64-bit `Double` arrays.
pub fn Sq8Quantizer::compression_ratio(self : Sq8Quantizer) -> Double {
  if self.dim <= 0 {
    1.0
  } else {
    8.0
  }
}

///|
/// Compact SQ8-quantized flat scan index for memory-constrained edge / WASM deployments.
pub struct Sq8Index {
  metric : Metric
  quantizer : Sq8Quantizer
  ids : Array[String]
  codes : Array[Array[Byte]]
}

///|
/// Build an `Sq8Index` from `(id, vector)` pairs.
/// For `Cosine` metric, vectors are L2-normalized before quantization so ADC dot
/// product directly estimates cosine similarity.
pub fn Sq8Index::build(
  items : Array[(String, Array[Double])],
  metric~ : Metric = Cosine,
) -> Sq8Index {
  let prepped : Array[Array[Double]] = []
  let ids : Array[String] = []
  for pair in items {
    ids.push(pair.0)
    match metric {
      Cosine => prepped.push(normalize(pair.1))
      _ => prepped.push(pair.1)
    }
  }
  let quantizer = Sq8Quantizer::fit(prepped)
  let codes : Array[Array[Byte]] = []
  for v in prepped {
    codes.push(quantizer.encode(v))
  }
  { metric, quantizer, ids, codes, }
}

///|
pub fn Sq8Index::len(self : Sq8Index) -> Int32 {
  self.ids.length()
}

///|
/// Search the quantized index using Asymmetric Distance Computation (ADC).
pub fn Sq8Index::search(
  self : Sq8Index,
  query : Array[Double],
  k~ : Int32 = 10,
) -> Array[VectorHit] {
  if self.ids.is_empty() || k <= 0 {
    return []
  }
  let q = match self.metric {
    Cosine => normalize(query)
    _ => query
  }
  let hits : Array[VectorHit] = []
  for i = 0; i < self.ids.length(); i = i + 1 {
    let dist = match self.metric {
      Cosine => 1.0 - self.quantizer.asymmetric_dot(q, self.codes[i])
      Dot => -self.quantizer.asymmetric_dot(q, self.codes[i])
      L2 => self.quantizer.asymmetric_l2_sq(q, self.codes[i]).sqrt()
      L1 => {
        let dec = self.quantizer.decode(self.codes[i])
        l1_distance(q, dec)
      }
    }
    hits.push({
      id: self.ids[i],
      score: distance_to_similarity(dist, self.metric),
      distance: dist,
    })
  }
  sort_and_truncate_vector_hits(hits, k)
}

///|
/// Predicate-filtered SQ8 search: evaluates `predicate(id)` before computing ADC
/// distances, skipping non-matching quantized codes entirely.
pub fn Sq8Index::search_filtered(
  self : Sq8Index,
  query : Array[Double],
  predicate : (String) -> Bool,
  k~ : Int32 = 10,
) -> Array[VectorHit] {
  if self.ids.is_empty() || k <= 0 {
    return []
  }
  let q = match self.metric {
    Cosine => normalize(query)
    _ => query
  }
  let hits : Array[VectorHit] = []
  for i = 0; i < self.ids.length(); i = i + 1 {
    if !predicate(self.ids[i]) {
      continue
    }
    let dist = match self.metric {
      Cosine => 1.0 - self.quantizer.asymmetric_dot(q, self.codes[i])
      Dot => -self.quantizer.asymmetric_dot(q, self.codes[i])
      L2 => self.quantizer.asymmetric_l2_sq(q, self.codes[i]).sqrt()
      L1 => {
        let dec = self.quantizer.decode(self.codes[i])
        l1_distance(q, dec)
      }
    }
    hits.push({
      id: self.ids[i],
      score: distance_to_similarity(dist, self.metric),
      distance: dist,
    })
  }
  sort_and_truncate_vector_hits(hits, k)
}
