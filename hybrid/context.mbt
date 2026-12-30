///|
/// Configuration for assembling ranked RAG retrieval hits into a budget-constrained,
/// cited LLM prompt context window.
#derive(Eq, Debug)
pub(all) struct RagContextConfig {
  max_chars : Int32
  max_chunks : Int32
  group_by_parent : Bool
  include_citations : Bool
  min_score : Double
  separator : String
}

///|
pub fn RagContextConfig::default() -> RagContextConfig {
  {
    max_chars: 2400,
    max_chunks: 6,
    group_by_parent: true,
    include_citations: true,
    min_score: 0.0,
    separator: "\n\n",
  }
}

///|
pub fn RagContextConfig::new(
  max_chars~ : Int32 = 2400,
  max_chunks~ : Int32 = 6,
  group_by_parent~ : Bool = true,
  include_citations~ : Bool = true,
  min_score~ : Double = 0.0,
  separator~ : String = "\n\n",
) -> RagContextConfig {
  {
    max_chars,
    max_chunks,
    group_by_parent,
    include_citations,
    min_score,
    separator,
  }
}

///|
/// Provenance entry tracking a single chunk included in the assembled RAG context.
#derive(Eq, Debug)
pub(all) struct RagCitation {
  index : Int32
  doc_id : String
  parent_doc : String
  chunk_index : Int32
  title : String
  score : Double
  char_len : Int32
}

///|
/// Ready-to-inject LLM RAG context payload with structured provenance citations
/// and budget telemetry.
#derive(Eq, Debug)
pub(all) struct RagContext {
  prompt_text : String
  citations : Array[RagCitation]
  total_chars : Int32
  skipped_budget : Int32
  skipped_score : Int32
}

///|
priv enum CitationFormat {
  Full
  Compact
  Plain
}

///|
priv struct SelectedChunk {
  citation_format : CitationFormat
  doc_id : String
  parent_doc : String
  chunk_index : Int32
  title : String
  body : String
  score : Double
  original_rank : Int32
}

///|
fn parse_chunk_index(raw : String?) -> Int32 {
  match raw {
    None => 0
    Some(s) => {
      let chars = s.trim().to_owned().to_array()
      if chars.is_empty() {
        return 0
      }
      let mut acc = 0
      for c in chars {
        if !c.is_ascii_digit() {
          return 0
        }
        acc = acc * 10 + (c.to_int() - '0'.to_int())
      }
      acc
    }
  }
}

///|
fn truncate_chars(s : String, max_len : Int32) -> String {
  let sb = StringBuilder()
  let keep = if max_len > 3 { max_len - 3 } else { max_len }
  for c in s.iter().take(keep) {
    sb.write_char(c)
  }
  if max_len > 3 {
    sb.write_string("...")
  }
  sb.to_string()
}

///|
fn CitationFormat::header(
  self : CitationFormat,
  index : Int32,
  title : String,
  doc_id : String,
) -> String {
  match self {
    Full => "[\{index}] \{title} (\{doc_id})\n"
    Compact => "[\{index}] "
    Plain => ""
  }
}

///|
/// Assemble ranked `HybridHit` candidates into a budget-constrained LLM RAG context.
///
/// Behavior:
/// 1. Skips empty bodies, filters hits below `config.min_score` and deduplicates by `doc_id`.
/// 2. Greedily selects highest-relevance chunks that fit within `config.max_chunks`
///    and `config.max_chars` (truncating the top chunk cleanly if it alone exceeds `max_chars`).
/// 3. With `diverse_sources=true`, take one fitting chunk per source per round,
///    in first eligible hit order, overriding `group_by_parent`. Otherwise, when
///    `config.group_by_parent` is enabled, group selected chunks by their
///    `parent_doc` metadata (ordered by each parent's best hit score) and restore
///    natural `chunk_index` reading order within each document.
/// 4. Counts Unicode code points including separators and citation headers. If the
///    first header leaves no room for text, uses just the number or omits the
///    header. Structured citations always retain the full title and document ID.
pub fn build_rag_context(
  hits : Array[HybridHit],
  docs : Map[String, @inverted.Document],
  config~ : RagContextConfig = RagContextConfig::default(),
  diverse_sources~ : Bool = false,
) -> RagContext {
  if hits.is_empty() || config.max_chars <= 0 || config.max_chunks <= 0 {
    return {
      prompt_text: "",
      citations: [],
      total_chars: 0,
      skipped_budget: 0,
      skipped_score: 0,
    }
  }

  let sep_len = config.separator.char_length()
  let seen : Map[String, Bool] = Map([])
  let selected : Array[SelectedChunk] = []
  let mut used_chars = 0
  let mut skipped_budget = 0
  let mut skipped_score = 0

  // Map iteration order is irrelevant: keep a queue in first-hit order.
  // In ordinary mode one bucket preserves the original ranking.
  let sources : Map[String, Array[(HybridHit, @inverted.Document)]] = Map([])
  let pending : Array[Array[(HybridHit, @inverted.Document)]] = []
  for h in hits {
    if seen.get(h.doc_id) is Some(_) {
      continue
    }
    if h.score < config.min_score {
      skipped_score += 1
      continue
    }
    let doc = match docs.get(h.doc_id) {
      Some(d) => d
      None => continue
    }
    seen.set(h.doc_id, true)

    if doc.body.is_empty() {
      continue
    }
    let key = if diverse_sources {
      doc.metadata.get("parent_doc").unwrap_or(doc.id)
    } else {
      ""
    }
    match sources.get(key) {
      Some(bucket) => bucket.push((h, doc))
      None => {
        let bucket = [(h, doc)]
        sources.set(key, bucket)
        pending.push(bucket)
      }
    }
  }

  // A skipped chunk does not spend its source's turn. Only queue another
  // turn after a successful selection. Every eligible hit is visited once.
  let queue = pending.map(bucket => bucket.iter())
  let mut turn = 0
  while turn < queue.length() {
    let current = queue[turn]
    let (h, doc) = match current.next() {
      Some(pair) => pair
      None => {
        turn += 1
        continue
      }
    }
    if selected.length() >= config.max_chunks {
      skipped_budget += 1
      continue
    }

    let first = selected.is_empty()
    let extra_sep = if first { 0 } else { sep_len }
    let available = config.max_chars - used_chars - extra_sep
    let next_idx = selected.length() + 1
    let mut citation_format : CitationFormat = if config.include_citations {
      Full
    } else {
      Plain
    }
    let mut header_len = citation_format
      .header(next_idx, doc.title, doc.id)
      .char_length()
    // Only the first hit may be shortened. Reserve at least one body character.
    if first && header_len >= available {
      citation_format = Compact
      header_len = citation_format
        .header(next_idx, doc.title, doc.id)
        .char_length()
      if header_len >= available {
        citation_format = Plain
        header_len = 0
      }
    }
    if header_len >= available {
      skipped_budget += 1
      continue
    }
    let body_budget = available - header_len
    let body_len = doc.body.char_length()
    let body = if body_len <= body_budget {
      doc.body
    } else if first {
      truncate_chars(doc.body, body_budget)
    } else {
      skipped_budget += 1
      continue
    }
    selected.push({
      citation_format,
      doc_id: doc.id,
      parent_doc: doc.metadata.get("parent_doc").unwrap_or(doc.id),
      chunk_index: parse_chunk_index(doc.metadata.get("chunk_index")),
      title: doc.title,
      body,
      score: h.score,
      original_rank: selected.length(),
    })
    used_chars += extra_sep + header_len + body_len.min(body_budget)
    if diverse_sources {
      queue.push(current)
      turn += 1
    }
  }

  if selected.is_empty() {
    return {
      prompt_text: "",
      citations: [],
      total_chars: 0,
      skipped_budget,
      skipped_score,
    }
  }

  if config.group_by_parent && !diverse_sources {
    let parent_best : Map[String, Double] = Map([])
    let parent_first_rank : Map[String, Int32] = Map([])
    for item in selected {
      match parent_best.get(item.parent_doc) {
        Some(prev) =>
          if item.score > prev {
            parent_best.set(item.parent_doc, item.score)
          }
        None => {
          parent_best.set(item.parent_doc, item.score)
          parent_first_rank.set(item.parent_doc, item.original_rank)
        }
      }
    }
    selected.sort_by(fn(a, b) {
      if a.parent_doc == b.parent_doc {
        if a.chunk_index != b.chunk_index {
          a.chunk_index - b.chunk_index
        } else {
          a.doc_id.compare(b.doc_id)
        }
      } else {
        let sa = parent_best.get(a.parent_doc).unwrap_or(0.0)
        let sb = parent_best.get(b.parent_doc).unwrap_or(0.0)
        if sb > sa {
          1
        } else if sb < sa {
          -1
        } else {
          let ra = parent_first_rank.get(a.parent_doc).unwrap_or(0)
          let rb = parent_first_rank.get(b.parent_doc).unwrap_or(0)
          if ra != rb {
            ra - rb
          } else {
            a.parent_doc.compare(b.parent_doc)
          }
        }
      }
    })
  }

  let sb = StringBuilder()
  let citations : Array[RagCitation] = []
  for idx = 0; idx < selected.length(); idx = idx + 1 {
    let item = selected[idx]
    let cite_no = idx + 1
    let header = item.citation_format.header(cite_no, item.title, item.doc_id)
    if idx > 0 {
      sb.write_string(config.separator)
    }
    sb.write_string(header)
    sb.write_string(item.body)
    citations.push({
      index: cite_no,
      doc_id: item.doc_id,
      parent_doc: item.parent_doc,
      chunk_index: item.chunk_index,
      title: item.title,
      score: item.score,
      char_len: header.char_length() + item.body.char_length(),
    })
  }

  let prompt_text = sb.to_string()
  {
    prompt_text,
    citations,
    total_chars: prompt_text.char_length(),
    skipped_budget,
    skipped_score,
  }
}
