///|
#derive(Eq, Debug)
pub struct VpNode {
  item_idx : Int32
  radius : Double
  left : Int32 // -1 if none (inside ball: d <= radius)
  right : Int32 // -1 if none (outside ball: d > radius)
}

///|
/// Exact Vantage-Point Tree (VP-Tree) for triangle-inequality metric spaces.
/// Supports `L2`, `L1`, and `Cosine` (mapped to unit-sphere chord Euclidean distance
/// `||u - v||_2 = sqrt(2 * (1 - cos))`, which strictly satisfies the triangle
/// inequality and guarantees 100% exact top-K recall with branch pruning).
pub struct VpTree {
  metric : Metric
  ids : Array[String]
  vectors : Array[Array[Double]]
  nodes : Array[VpNode]
  root : Int32
}

///|
fn vp_metric_dist(
  a : Array[Double],
  b : Array[Double],
  metric : Metric,
) -> Double {
  match metric {
    Cosine | L2 => l2_distance(a, b)
    L1 => l1_distance(a, b)
    Dot => l2_distance(a, b)
  }
}

///|
fn vp_prepare_vec(v : Array[Double], metric : Metric) -> Array[Double] {
  match metric {
    Cosine => normalize(v)
    _ => v.copy()
  }
}

///|
fn vp_tree_dist_to_public(d : Double, metric : Metric) -> Double {
  match metric {
    // On unit vectors, d^2 = 2 * (1 - cos) => cosine distance = 0.5 * d^2
    Cosine => 0.5 * d * d
    L2 | L1 => d
    Dot => d
  }
}

///|
fn build_vp_subtree(
  indices : Array[Int32],
  vectors : Array[Array[Double]],
  metric : Metric,
  nodes : Array[VpNode],
) -> Int32 {
  let n = indices.length()
  if n == 0 {
    return -1
  }
  if n == 1 {
    let node_id = nodes.length()
    nodes.push({ item_idx: indices[0], radius: 0.0, left: -1, right: -1, })
    return node_id
  }
  // Pick middle item as deterministic vantage point
  let pivot_pos = n / 2
  let vp_idx = indices[pivot_pos]
  let vp_vec = vectors[vp_idx]

  let dists : Array[(Int32, Double)] = []
  for i = 0; i < n; i = i + 1 {
    if i == pivot_pos {
      continue
    }
    let idx = indices[i]
    dists.push((idx, vp_metric_dist(vp_vec, vectors[idx], metric)))
  }
  dists.sort_by(fn(a, b) {
    if a.1 < b.1 {
      -1
    } else if a.1 > b.1 {
      1
    } else {
      a.0 - b.0
    }
  })

  let mid = dists.length() / 2
  let radius = dists[mid].1
  let left_indices : Array[Int32] = []
  let right_indices : Array[Int32] = []
  for i = 0; i < dists.length(); i = i + 1 {
    if i < mid {
      left_indices.push(dists[i].0)
    } else {
      right_indices.push(dists[i].0)
    }
  }

  let node_id = nodes.length()
  nodes.push({ item_idx: vp_idx, radius, left: -1, right: -1, })
  let left_child = build_vp_subtree(left_indices, vectors, metric, nodes)
  let right_child = build_vp_subtree(right_indices, vectors, metric, nodes)
  nodes[node_id] = {
    item_idx: vp_idx,
    radius,
    left: left_child,
    right: right_child,
  }
  node_id
}

///|
/// Build a balanced exact VP-Tree from `(id, vector)` pairs.
pub fn VpTree::build(
  items : Array[(String, Array[Double])],
  metric~ : Metric = Cosine,
) -> VpTree {
  let ids : Array[String] = []
  let vectors : Array[Array[Double]] = []
  let indices : Array[Int32] = []
  for i = 0; i < items.length(); i = i + 1 {
    ids.push(items[i].0)
    vectors.push(vp_prepare_vec(items[i].1, metric))
    indices.push(i)
  }
  let nodes : Array[VpNode] = []
  let root = build_vp_subtree(indices, vectors, metric, nodes)
  { metric, ids, vectors, nodes, root, }
}

///|
pub fn VpTree::len(self : VpTree) -> Int32 {
  self.ids.length()
}

///|
priv struct VpSearchState {
  k : Int32
  best : Array[(Int32, Double)] // maintained ascending by distance, len <= k
  mut tau : Double
  mut visited : Int32
}

///|
fn VpSearchState::consider(
  self : VpSearchState,
  item_idx : Int32,
  dist : Double,
) -> Unit {
  if self.best.length() < self.k || dist < self.tau {
    self.best.push((item_idx, dist))
    // Insertion sort step keeps small top-K array sorted
    let mut j = self.best.length() - 1
    while j > 0 && self.best[j].1 < self.best[j - 1].1 {
      let tmp = self.best[j - 1]
      self.best[j - 1] = self.best[j]
      self.best[j] = tmp
      j -= 1
    }
    if self.best.length() > self.k {
      let _ = self.best.pop()
    }
    if self.best.length() == self.k {
      self.tau = self.best[self.k - 1].1
    }
  }
}

///|
fn VpTree::search_node(
  self : VpTree,
  node_id : Int32,
  query : Array[Double],
  state : VpSearchState,
) -> Unit {
  if node_id < 0 {
    return
  }
  state.visited += 1
  let node = self.nodes[node_id]
  let d = vp_metric_dist(query, self.vectors[node.item_idx], self.metric)
  state.consider(node.item_idx, d)

  if node.left < 0 && node.right < 0 {
    return
  }

  let mu = node.radius
  if d < mu {
    if node.left >= 0 && d - state.tau <= mu {
      self.search_node(node.left, query, state)
    }
    if node.right >= 0 && d + state.tau >= mu {
      self.search_node(node.right, query, state)
    }
  } else {
    if node.right >= 0 && d + state.tau >= mu {
      self.search_node(node.right, query, state)
    }
    if node.left >= 0 && d - state.tau <= mu {
      self.search_node(node.left, query, state)
    }
  }
}

///|
/// Execute an exact K-nearest-neighbor query and also return the number of VP-Tree
/// nodes visited (to inspect triangle-inequality pruning efficiency).
pub fn VpTree::search_with_stats(
  self : VpTree,
  query : Array[Double],
  k~ : Int32 = 10,
) -> (Array[VectorHit], Int32) {
  if self.root < 0 || k <= 0 {
    return ([], 0)
  }
  let q = vp_prepare_vec(query, self.metric)
  let state : VpSearchState = { k, best: [], tau: 1.0e300, visited: 0, }
  self.search_node(self.root, q, state)
  let hits : Array[VectorHit] = []
  for pair in state.best {
    let pub_dist = vp_tree_dist_to_public(pair.1, self.metric)
    hits.push({
      id: self.ids[pair.0],
      score: distance_to_similarity(pub_dist, self.metric),
      distance: pub_dist,
    })
  }
  (sort_and_truncate_vector_hits(hits, k), state.visited)
}

///|
fn VpTree::search_node_filtered(
  self : VpTree,
  node_id : Int32,
  query : Array[Double],
  predicate : (String) -> Bool,
  state : VpSearchState,
) -> Unit {
  if node_id < 0 {
    return
  }
  state.visited += 1
  let node = self.nodes[node_id]
  let d = vp_metric_dist(query, self.vectors[node.item_idx], self.metric)
  if predicate(self.ids[node.item_idx]) {
    state.consider(node.item_idx, d)
  }

  if node.left < 0 && node.right < 0 {
    return
  }

  let mu = node.radius
  if d < mu {
    if node.left >= 0 && d - state.tau <= mu {
      self.search_node_filtered(node.left, query, predicate, state)
    }
    if node.right >= 0 && d + state.tau >= mu {
      self.search_node_filtered(node.right, query, predicate, state)
    }
  } else {
    if node.right >= 0 && d + state.tau >= mu {
      self.search_node_filtered(node.right, query, predicate, state)
    }
    if node.left >= 0 && d - state.tau <= mu {
      self.search_node_filtered(node.left, query, predicate, state)
    }
  }
}

///|
/// Execute an exact predicate-filtered K-nearest-neighbor query with triangle-inequality
/// pruning, returning `(hits, nodes_visited)`.
pub fn VpTree::search_filtered_with_stats(
  self : VpTree,
  query : Array[Double],
  predicate : (String) -> Bool,
  k~ : Int32 = 10,
) -> (Array[VectorHit], Int32) {
  if self.root < 0 || k <= 0 {
    return ([], 0)
  }
  let q = vp_prepare_vec(query, self.metric)
  let state : VpSearchState = { k, best: [], tau: 1.0e300, visited: 0, }
  self.search_node_filtered(self.root, q, predicate, state)
  let hits : Array[VectorHit] = []
  for pair in state.best {
    let pub_dist = vp_tree_dist_to_public(pair.1, self.metric)
    hits.push({
      id: self.ids[pair.0],
      score: distance_to_similarity(pub_dist, self.metric),
      distance: pub_dist,
    })
  }
  (sort_and_truncate_vector_hits(hits, k), state.visited)
}

///|
/// Execute an exact predicate-filtered K-nearest-neighbor query using VP-Tree pruning.
pub fn VpTree::search_filtered(
  self : VpTree,
  query : Array[Double],
  predicate : (String) -> Bool,
  k~ : Int32 = 10,
) -> Array[VectorHit] {
  self.search_filtered_with_stats(query, predicate, k~).0
}

///|
/// Execute an exact K-nearest-neighbor query using VP-Tree triangle-inequality pruning.
pub fn VpTree::search(
  self : VpTree,
  query : Array[Double],
  k~ : Int32 = 10,
) -> Array[VectorHit] {
  self.search_with_stats(query, k~).0
}
