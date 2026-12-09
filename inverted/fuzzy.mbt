///|
/// Compute the Optimal String Alignment (restricted Damerau-Levenshtein) edit distance
/// between two strings, supporting insertions, deletions, substitutions, and adjacent transpositions.
pub fn damerau_levenshtein(a : String, b : String) -> Int {
  let ac = a.to_array()
  let bc = b.to_array()
  let m = ac.length()
  let n = bc.length()
  if m == 0 {
    return n
  }
  if n == 0 {
    return m
  }
  let cols = n + 1
  let dp = Array::make((m + 1) * cols, 0)
  for i = 0; i <= m; i = i + 1 {
    dp[i * cols] = i
  }
  for j = 0; j <= n; j = j + 1 {
    dp[j] = j
  }
  for i = 1; i <= m; i = i + 1 {
    for j = 1; j <= n; j = j + 1 {
      let cost = if ac[i - 1] == bc[j - 1] { 0 } else { 1 }
      let del = dp[(i - 1) * cols + j] + 1
      let ins = dp[i * cols + (j - 1)] + 1
      let sub = dp[(i - 1) * cols + (j - 1)] + cost
      let mut best = if del < ins { del } else { ins }
      if sub < best {
        best = sub
      }
      if i > 1 &&
        j > 1 &&
        ac[i - 1] == bc[j - 2] &&
        ac[i - 2] == bc[j - 1] {
        let trans = dp[(i - 2) * cols + (j - 2)] + 1
        if trans < best {
          best = trans
        }
      }
      dp[i * cols + j] = best
    }
  }
  dp[m * cols + n]
}

///|
/// Fast bounded check: returns `Some(dist)` if `damerau_levenshtein(a, b) <= max_dist`,
/// pruning immediately when length difference exceeds `max_dist`.
pub fn fuzzy_distance_bounded(a : String, b : String, max_dist : Int) -> Int? {
  if max_dist < 0 {
    return None
  }
  let diff = a.length() - b.length()
  let abs_diff = if diff < 0 { -diff } else { diff }
  if abs_diff > max_dist {
    return None
  }
  let d = damerau_levenshtein(a, b)
  if d <= max_dist {
    Some(d)
  } else {
    None
  }
}
