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
priv struct SelectedChunk {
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
fn char_count(s : String) -> Int32 {
  s.to_array().length()
}

///|
fn truncate_chars(s : String, max_len : Int32) -> String {
  if max_len <= 0 {
    return ""
  }
  let chars = s.to_array()
  if chars.length() <= max_len {
    return s
  }
  if max_len <= 3 {
    let sb = StringBuilder()
    for i = 0; i < max_len; i = i + 1 {
      sb.write_char(chars[i])
    }
    return sb.to_string()
  }
  let sb = StringBuilder()
  for i = 0; i < max_len - 3; i = i + 1 {
    sb.write_char(chars[i])
  }
  sb.write_string("...")
  sb.to_string()
}

///|
fn format_chunk_block(
  citation_index : Int32,
  title : String,
  doc_id : String,
  body : String,
  include_citations : Bool,
) -> String {
  if include_citations {
    "[\{citation_index}] \{title} (\{doc_id})\n\{body}"
  } else {
    body
  }
}

///|
/// Assemble ranked `HybridHit` candidates into a budget-constrained LLM RAG context.
///
/// Behavior:
/// 1. Filters hits below `config.min_score` and deduplicates by `doc_id`.
/// 2. Greedily selects highest-relevance chunks that fit within `config.max_chunks`
///    and `config.max_chars` (truncating the top chunk cleanly if it alone exceeds `max_chars`).
/// 3. When `config.group_by_parent` is enabled, groups selected chunks by their
///    `parent_doc` metadata (ordered by each parent's best hit score) and restores
///    natural `chunk_index` reading order within each document.
/// 4. Formats numbered citations (`[1] Title (doc_id)`) and returns exact character telemetry.
pub fn build_rag_context(
  hits : Array[HybridHit],
  docs : Map[String, @inverted.Document],
  config~ : RagContextConfig = RagContextConfig::default(),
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

  let sep_len = char_count(config.separator)
  let seen : Map[String, Bool] = Map([])
  let selected : Array[SelectedChunk] = []
  let mut used_chars = 0
  let mut skipped_budget = 0
  let mut skipped_score = 0

  for i = 0; i < hits.length(); i = i + 1 {
    let h = hits[i]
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

    if selected.length() >= config.max_chunks {
      skipped_budget += 1
      continue
    }

    let parent_doc = doc.metadata.get("parent_doc").unwrap_or(doc.id)
    let chunk_index = parse_chunk_index(doc.metadata.get("chunk_index"))
    let next_idx = selected.length() + 1
    let header_len = if config.include_citations {
      char_count("[\{next_idx}] \{doc.title} (\{doc.id})\n")
    } else {
      0
    }
    let extra_sep = if selected.is_empty() { 0 } else { sep_len }
    let full_block_len = header_len + char_count(doc.body)

    if used_chars + extra_sep + full_block_len <= config.max_chars {
      selected.push({
        doc_id: doc.id,
        parent_doc,
        chunk_index,
        title: doc.title,
        body: doc.body,
        score: h.score,
        original_rank: i,
      })
      used_chars += extra_sep + full_block_len
    } else if selected.is_empty() {
      // Never return an empty context if the top chunk alone exceeds max_chars
      let avail_body = config.max_chars - header_len
      let clipped_body = if avail_body > 0 {
        truncate_chars(doc.body, avail_body)
      } else {
        ""
      }
      selected.push({
        doc_id: doc.id,
        parent_doc,
        chunk_index,
        title: doc.title,
        body: clipped_body,
        score: h.score,
        original_rank: i,
      })
      used_chars = header_len + char_count(clipped_body)
    } else {
      skipped_budget += 1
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

  if config.group_by_parent {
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
    let block = format_chunk_block(
      cite_no,
      item.title,
      item.doc_id,
      item.body,
      config.include_citations,
    )
    if idx > 0 {
      sb.write_string(config.separator)
    }
    sb.write_string(block)
    citations.push({
      index: cite_no,
      doc_id: item.doc_id,
      parent_doc: item.parent_doc,
      chunk_index: item.chunk_index,
      title: item.title,
      score: item.score,
      char_len: char_count(block),
    })
  }

  let prompt_text = sb.to_string()
  {
    prompt_text,
    citations,
    total_chars: char_count(prompt_text),
    skipped_budget,
    skipped_score,
  }
}
