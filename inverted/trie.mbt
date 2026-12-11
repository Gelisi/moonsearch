///|
priv struct TrieNode {
  children : Map[Char, Int32]
  mut is_terminal : Bool
  mut term : String
  mut weight : Int32
}

///|
fn TrieNode::empty() -> TrieNode {
  { children: Map([]), is_terminal: false, term: "", weight: 0, }
}

///|
/// Arena-allocated Unicode Prefix Trie supporting O(|prefix| + |subtree|)
/// autocomplete, weighted ranking, deletion, and longest-common-prefix queries
/// across both ASCII and CJK vocabularies.
pub struct PrefixTrie {
  priv nodes : Array[TrieNode]
  priv mut count : Int32
}

///|
pub fn PrefixTrie::new() -> PrefixTrie {
  { nodes: [TrieNode::empty()], count: 0, }
}

///|
pub fn PrefixTrie::len(self : PrefixTrie) -> Int32 {
  self.count
}

///|
pub fn PrefixTrie::is_empty(self : PrefixTrie) -> Bool {
  self.count == 0
}

///|
pub fn PrefixTrie::clear(self : PrefixTrie) -> Unit {
  self.nodes.clear()
  self.nodes.push(TrieNode::empty())
  self.count = 0
}

///|
/// Insert a term (or update its weight if already present).
pub fn PrefixTrie::insert(
  self : PrefixTrie,
  term : String,
  weight~ : Int32 = 1,
) -> Unit {
  if term.length() == 0 {
    return
  }
  let mut cur = 0
  for c in term {
    match self.nodes[cur].children.get(c) {
      Some(next_id) => cur = next_id
      None => {
        let next_id = self.nodes.length()
        self.nodes.push(TrieNode::empty())
        self.nodes[cur].children.set(c, next_id)
        cur = next_id
      }
    }
  }
  if !self.nodes[cur].is_terminal {
    self.nodes[cur].is_terminal = true
    self.nodes[cur].term = term
    self.count += 1
  }
  self.nodes[cur].weight = weight
}

///|
/// Check whether `term` is currently stored as an active terminal in the trie.
pub fn PrefixTrie::contains(self : PrefixTrie, term : String) -> Bool {
  if term.length() == 0 {
    return false
  }
  let mut cur = 0
  for c in term {
    match self.nodes[cur].children.get(c) {
      Some(next_id) => cur = next_id
      None => return false
    }
  }
  self.nodes[cur].is_terminal
}

///|
/// Soft-remove `term` from the trie. Returns `true` if the term existed.
pub fn PrefixTrie::remove(self : PrefixTrie, term : String) -> Bool {
  if term.length() == 0 {
    return false
  }
  let mut cur = 0
  for c in term {
    match self.nodes[cur].children.get(c) {
      Some(next_id) => cur = next_id
      None => return false
    }
  }
  if self.nodes[cur].is_terminal {
    self.nodes[cur].is_terminal = false
    self.nodes[cur].term = ""
    self.nodes[cur].weight = 0
    self.count -= 1
    true
  } else {
    false
  }
}

///|
fn PrefixTrie::collect_subtree(
  self : PrefixTrie,
  start_node : Int32,
  out : Array[(String, Int32)],
) -> Int32 {
  let stack : Array[Int32] = [start_node]
  let mut visited = 0
  while !stack.is_empty() {
    let idx = stack.unsafe_pop()
    visited += 1
    let node = self.nodes[idx]
    if node.is_terminal {
      out.push((node.term, node.weight))
    }
    for _, child_id in node.children {
      stack.push(child_id)
    }
  }
  visited
}

///|
/// Collect all stored terms beginning with `prefix`, returning `(terms, nodes_visited)`.
/// Terms are sorted by `(weight DESC, term ASC)`.
pub fn PrefixTrie::collect_prefix_with_stats(
  self : PrefixTrie,
  prefix : String,
) -> (Array[String], Int32) {
  if self.count == 0 {
    return ([], 0)
  }
  let mut cur = 0
  let mut visited = 1
  for c in prefix {
    match self.nodes[cur].children.get(c) {
      Some(next_id) => {
        cur = next_id
        visited += 1
      }
      None => return ([], visited)
    }
  }
  let raw : Array[(String, Int32)] = []
  let sub_visited = self.collect_subtree(cur, raw)
  raw.sort_by(fn(a, b) { if b.1 != a.1 { b.1 - a.1 } else { a.0.compare(b.0) } })
  let terms : Array[String] = []
  for pair in raw {
    terms.push(pair.0)
  }
  (terms, visited + sub_visited - 1)
}

///|
/// Return up to `limit` terms starting with `prefix` (or all matching terms if `limit <= 0`),
/// ordered by `(weight DESC, term ASC)`.
pub fn PrefixTrie::search_prefix(
  self : PrefixTrie,
  prefix : String,
  limit~ : Int32 = 0,
) -> Array[String] {
  let (all, _) = self.collect_prefix_with_stats(prefix)
  if limit <= 0 || all.length() <= limit {
    return all
  }
  let out : Array[String] = []
  for i = 0; i < limit; i = i + 1 {
    out.push(all[i])
  }
  out
}

///|
fn PrefixTrie::subtree_has_terminal(self : PrefixTrie, node_id : Int32) -> Bool {
  let stack : Array[Int32] = [node_id]
  while !stack.is_empty() {
    let idx = stack.unsafe_pop()
    let node = self.nodes[idx]
    if node.is_terminal {
      return true
    }
    for _, child_id in node.children {
      stack.push(child_id)
    }
  }
  false
}

///|
/// Compute the longest common prefix shared by all active terms currently in the trie.
pub fn PrefixTrie::longest_common_prefix(self : PrefixTrie) -> String {
  if self.count == 0 {
    return ""
  }
  let sb = StringBuilder()
  let mut cur = 0
  while true {
    let node = self.nodes[cur]
    if node.is_terminal {
      break
    }
    let mut active_count = 0
    let mut next_char : Char = ' '
    let mut next_id = -1
    for ch, cid in node.children {
      if self.subtree_has_terminal(cid) {
        active_count += 1
        next_char = ch
        next_id = cid
        if active_count > 1 {
          break
        }
      }
    }
    if active_count != 1 {
      break
    }
    sb.write_char(next_char)
    cur = next_id
  }
  sb.to_string()
}
