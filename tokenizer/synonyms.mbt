///|
/// Bilingual EN/ZH query synonym dictionary supporting both bidirectional
/// equivalence groups (`wasm` <-> `webassembly`, `llm` <-> `大模型`) and
/// one-way directional expansions (`k8s` -> `kubernetes`).
pub struct SynonymMap {
  rules : Map[String, Array[String]]
}

///|
pub fn SynonymMap::new() -> SynonymMap {
  { rules: Map([]), }
}

///|
fn normalize_syn_key(raw : String) -> String {
  raw.trim().to_owned().to_lower()
}

///|
/// Add a one-way expansion rule: searching `source` also expands `expansions`.
pub fn SynonymMap::add_rule(
  self : SynonymMap,
  source : String,
  expansions : Array[String],
) -> Unit {
  let key = normalize_syn_key(source)
  if key.length() == 0 {
    return
  }
  let list = match self.rules.get(key) {
    Some(existing) => existing
    None => {
      let arr : Array[String] = []
      self.rules.set(key, arr)
      arr
    }
  }
  for raw in expansions {
    let norm = normalize_syn_key(raw)
    if norm.length() > 0 && norm != key && !list.contains(norm) {
      list.push(norm)
    }
  }
}

///|
/// Add a bidirectional equivalence group: every term in `terms` expands to every other term.
pub fn SynonymMap::add_group(self : SynonymMap, terms : Array[String]) -> Unit {
  let clean : Array[String] = []
  for raw in terms {
    let norm = normalize_syn_key(raw)
    if norm.length() > 0 && !clean.contains(norm) {
      clean.push(norm)
    }
  }
  for i = 0; i < clean.length(); i = i + 1 {
    let others : Array[String] = []
    for j = 0; j < clean.length(); j = j + 1 {
      if i != j {
        others.push(clean[j])
      }
    }
    self.add_rule(clean[i], others)
  }
}

///|
/// Return the number of trigger keys registered in this `SynonymMap`.
pub fn SynonymMap::len(self : SynonymMap) -> Int32 {
  self.rules.length()
}

///|
/// Expand a single normalized term into its registered synonym targets (excluding itself).
pub fn SynonymMap::expand_term(
  self : SynonymMap,
  raw : String,
) -> Array[String] {
  let key = normalize_syn_key(raw)
  match self.rules.get(key) {
    Some(list) => list.copy()
    None => []
  }
}

///|
/// Built-in bilingual developer & AI/RAG synonym preset bridging common English
/// abbreviations and Chinese terminology.
pub fn SynonymMap::default_tech() -> SynonymMap {
  let m = SynonymMap::new()
  m.add_group(["wasm", "webassembly"])
  m.add_group(["js", "javascript"])
  m.add_group(["ts", "typescript"])
  m.add_group(["llm", "大模型", "大语言模型"])
  m.add_group(["rag", "检索增强生成"])
  m.add_group(["db", "database", "数据库"])
  m.add_group(["vec", "vector", "向量"])
  m.add_group(["ai", "人工智能"])
  m.add_rule("k8s", ["kubernetes"])
  m.add_rule("fts", ["fulltext", "全文检索"])
  m
}

///|
/// Analyze a raw query string with `tokenizer` and expand matching trigger phrases/terms
/// into weighted `(analyzed_term, weight)` pairs:
/// - Direct query terms receive weight `1.0`.
/// - Expanded synonym terms receive `synonym_weight` (default `0.65`).
/// If a term appears both directly and via expansion, the higher weight wins.
pub fn SynonymMap::expand_query(
  self : SynonymMap,
  query : String,
  tokenizer~ : Tokenizer = Tokenizer::new(),
  synonym_weight~ : Double = 0.65,
) -> Array[(String, Double)] {
  let weights : Map[String, Double] = Map([])
  let order : Array[String] = []
  let eff_w = if synonym_weight < 0.05 {
    0.05
  } else if synonym_weight > 1.0 {
    1.0
  } else {
    synonym_weight
  }

  let record = fn(term : String, w : Double) -> Unit {
    match weights.get(term) {
      Some(old) => if w > old { weights.set(term, w) }
      None => {
        weights.set(term, w)
        order.push(term)
      }
    }
  }

  // 1. Direct analyzed query terms (weight 1.0)
  let base_terms = tokenizer.terms(query)
  for t in base_terms {
    record(t, 1.0)
  }

  // 2. Match multi-character/CJK/ASCII trigger keys appearing in the lowercased query
  let lower_q = query.to_lower()
  let raw_words : Array[String] = []
  let sb = StringBuilder()
  for c in lower_q {
    if is_word_char(c) || is_cjk_char(c) {
      sb.write_char(c)
    } else if sb.to_string().length() > 0 {
      raw_words.push(sb.to_string())
      sb.reset()
    }
  }
  if sb.to_string().length() > 0 {
    raw_words.push(sb.to_string())
  }

  let trigger_candidates : Array[String] = []
  for w in raw_words {
    if !trigger_candidates.contains(w) {
      trigger_candidates.push(w)
    }
  }
  for t in base_terms {
    if !trigger_candidates.contains(t) {
      trigger_candidates.push(t)
    }
  }

  // Also check CJK synonym keys contained inside unspaced Chinese runs
  for key, targets in self.rules {
    let mut triggered = trigger_candidates.contains(key)
    if !triggered && key.length() >= 2 {
      let chars = key.to_array()
      if !chars.is_empty() && is_cjk_char(chars[0]) && lower_q.contains(key) {
        triggered = true
      }
    }
    if triggered {
      for syn in targets {
        for st in tokenizer.terms(syn) {
          record(st, eff_w)
        }
      }
    }
  }

  let out : Array[(String, Double)] = []
  for term in order {
    out.push((term, weights.get(term).unwrap_or(1.0)))
  }
  out
}
