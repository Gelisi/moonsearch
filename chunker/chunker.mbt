///|
/// A RAG-ready text chunk with parent document reference, structural heading
/// breadcrumb path, and character offsets into the original source.
#derive(Eq, Debug)
pub struct Chunk {
  doc_id : String
  chunk_index : Int32
  text : String
  headings : Array[String]
  start_offset : Int32
  end_offset : Int32
}

///|
/// Configuration for document chunking.
#derive(Eq, Debug)
pub(all) struct ChunkerConfig {
  max_chars : Int32
  overlap_chars : Int32
  min_chunk_chars : Int32
  preserve_code_blocks : Bool
  prepend_headings : Bool
}

///|
pub fn ChunkerConfig::default() -> ChunkerConfig {
  {
    max_chars: 512,
    overlap_chars: 64,
    min_chunk_chars: 24,
    preserve_code_blocks: true,
    prepend_headings: true,
  }
}

///|
pub fn ChunkerConfig::new(
  max_chars~ : Int32 = 512,
  overlap_chars~ : Int32 = 64,
  min_chunk_chars~ : Int32 = 24,
  preserve_code_blocks~ : Bool = true,
  prepend_headings~ : Bool = true,
) -> ChunkerConfig {
  let safe_max = if max_chars < 16 { 16 } else { max_chars }
  let safe_overlap = if overlap_chars < 0 {
    0
  } else if overlap_chars >= safe_max {
    safe_max / 2
  } else {
    overlap_chars
  }
  {
    max_chars: safe_max,
    overlap_chars: safe_overlap,
    min_chunk_chars,
    preserve_code_blocks,
    prepend_headings,
  }
}

///|
fn is_sentence_terminator(c : Char) -> Bool {
  c == '.' ||
  c == '!' ||
  c == '?' ||
  c == '。' ||
  c == '！' ||
  c == '？' ||
  c == '；' ||
  c == ';'
}

///|
/// Split plain text into sentences honoring both English and Chinese punctuation.
pub fn split_sentences(text : String) -> Array[(String, Int32, Int32)] {
  let chars = text.to_array()
  let n = chars.length()
  let out : Array[(String, Int32, Int32)] = []
  let mut start = 0
  let mut i = 0

  while i < n {
    let c = chars[i]
    let is_newline_break = c == '\n' && i + 1 < n && chars[i + 1] == '\n'
    if is_sentence_terminator(c) || is_newline_break {
      let mut end = i + 1
      if is_newline_break {
        while end < n && chars[end] == '\n' {
          end += 1
        }
      } else {
        // Attach closing quotes/brackets immediately following punctuation
        while end < n &&
              (
                chars[end] == '"' ||
                chars[end] == '\'' ||
                chars[end] == '”' ||
                chars[end] == '’' ||
                chars[end] == ')' ||
                chars[end] == '）' ||
                chars[end] == '」'
              ) {
          end += 1
        }
      }
      let seg = slice_chars(chars, start, end).trim().to_owned()
      if seg.length() > 0 {
        out.push((seg, start, end))
      }
      start = end
      i = end
    } else {
      i += 1
    }
  }
  if start < n {
    let seg = slice_chars(chars, start, n).trim().to_owned()
    if seg.length() > 0 {
      out.push((seg, start, n))
    }
  }
  out
}

///|
fn slice_chars(chars : Array[Char], start : Int32, end : Int32) -> String {
  let sb = StringBuilder()
  let safe_start = if start < 0 { 0 } else { start }
  let safe_end = if end > chars.length() { chars.length() } else { end }
  for i = safe_start; i < safe_end; i = i + 1 {
    sb.write_char(chars[i])
  }
  sb.to_string()
}

///|
/// Chunk plain text along sentence boundaries with sliding overlap.
pub fn chunk_text(
  doc_id : String,
  text : String,
  config~ : ChunkerConfig = ChunkerConfig::default(),
) -> Array[Chunk] {
  let sentences = split_sentences(text)
  if sentences.is_empty() {
    return []
  }

  let chunks : Array[Chunk] = []
  let n = sentences.length()
  let mut idx = 0
  let mut chunk_idx = 0

  while idx < n {
    let sb = StringBuilder()
    let mut cur_len = 0
    let start_idx = idx
    let chunk_start = sentences[idx].1
    let mut chunk_end = sentences[idx].2

    while idx < n {
      let (sent, _, s_end) = sentences[idx]
      let slen = sent.length()
      if cur_len > 0 && cur_len + 1 + slen > config.max_chars {
        break
      }
      if cur_len == 0 && slen > config.max_chars {
        // Oversized single sentence: hard-split by character window
        let sc = sent.to_array()
        let mut pos = 0
        let step = if config.max_chars - config.overlap_chars > 0 {
          config.max_chars - config.overlap_chars
        } else {
          config.max_chars
        }
        while pos < sc.length() {
          let end_p = if pos + config.max_chars < sc.length() {
            pos + config.max_chars
          } else {
            sc.length()
          }
          let piece = slice_chars(sc, pos, end_p).trim().to_owned()
          if piece.length() > 0 {
            chunks.push({
              doc_id,
              chunk_index: chunk_idx,
              text: piece,
              headings: [],
              start_offset: sentences[idx].1 + pos,
              end_offset: sentences[idx].1 + end_p,
            })
            chunk_idx += 1
          }
          if end_p >= sc.length() {
            break
          }
          pos += step
        }
        idx += 1
        cur_len = -1
        break
      }
      if cur_len > 0 {
        sb.write_char(' ')
        cur_len += 1
      }
      sb.write_string(sent)
      cur_len += slen
      chunk_end = s_end
      idx += 1
    }

    if cur_len > 0 {
      chunks.push({
        doc_id,
        chunk_index: chunk_idx,
        text: sb.to_string(),
        headings: [],
        start_offset: chunk_start,
        end_offset: chunk_end,
      })
      chunk_idx += 1

      if idx >= n {
        break
      }

      // Rewind by overlap_chars along whole sentences (making sure we always advance)
      if config.overlap_chars > 0 {
        let mut back_len = 0
        let mut rewind = idx - 1
        while rewind > start_idx &&
              back_len + sentences[rewind].0.length() <= config.overlap_chars {
          back_len += sentences[rewind].0.length() + 1
          rewind -= 1
        }
        let next_idx = rewind + 1
        if next_idx > start_idx && next_idx < idx {
          idx = next_idx
        }
      }
    }
  }

  chunks
}

///|
/// Parse an ATX Markdown heading line (`# Title`, `## Sub`, ...).
/// Returns `Some((level, title))` when matched, or `None`.
fn parse_heading_line(line : String) -> (Int32, String)? {
  let chars = line.to_array()
  let n = chars.length()
  let mut level = 0
  while level < n && level < 6 && chars[level] == '#' {
    level += 1
  }
  if level == 0 || level >= n || chars[level] != ' ' {
    return None
  }
  let title = slice_chars(chars, level + 1, n).trim().to_owned()
  if title.length() == 0 {
    None
  } else {
    Some((level, title))
  }
}

///|
fn is_fence_line(line : String) -> Bool {
  let trimmed = line.trim().to_owned()
  trimmed.has_prefix("```") || trimmed.has_prefix("~~~")
}

///|
fn format_heading_prefix(headings : Array[String]) -> String {
  if headings.is_empty() {
    return ""
  }
  let sb = StringBuilder()
  for i = 0; i < headings.length(); i = i + 1 {
    if i > 0 {
      sb.write_string(" > ")
    }
    sb.write_string(headings[i])
  }
  sb.write_char('\n')
  sb.to_string()
}

///|
fn clone_headings(stack : Array[(Int32, String)]) -> Array[String] {
  let out : Array[String] = []
  for item in stack {
    out.push(item.1)
  }
  out
}

///|
/// Split a Markdown document into structure-preserving RAG chunks:
/// - Tracks `#`..`######` heading breadcrumb hierarchy
/// - Never splits inside fenced code blocks (``` / ~~~)
/// - Applies sentence-aware sub-chunking when a section exceeds `max_chars`
pub fn chunk_markdown(
  doc_id : String,
  markdown : String,
  config~ : ChunkerConfig = ChunkerConfig::default(),
) -> Array[Chunk] {
  let raw_lines : Array[(String, Int32, Int32)] = []
  let chars = markdown.to_array()
  let n = chars.length()
  let mut line_start = 0
  for i = 0; i < n; i = i + 1 {
    if chars[i] == '\n' {
      raw_lines.push((slice_chars(chars, line_start, i), line_start, i))
      line_start = i + 1
    }
  }
  if line_start <= n {
    raw_lines.push((slice_chars(chars, line_start, n), line_start, n))
  }

  let sections : Array[(Array[String], String, Int32, Int32)] = []
  let heading_stack : Array[(Int32, String)] = []
  let buf = StringBuilder()
  let mut sec_start = 0
  let mut sec_end = 0
  let mut has_content = false
  let mut in_code_fence = false

  for entry in raw_lines {
    let (line, l_start, l_end) = entry
    if config.preserve_code_blocks && is_fence_line(line) {
      in_code_fence = !in_code_fence
    }
    if !in_code_fence {
      match parse_heading_line(line) {
        Some((lvl, title)) => {
          if has_content {
            let body = buf.to_string().trim().to_owned()
            if body.length() > 0 {
              sections.push(
                (clone_headings(heading_stack), body, sec_start, sec_end),
              )
            }
            buf.reset()
            has_content = false
          }
          while !heading_stack.is_empty() &&
                heading_stack[heading_stack.length() - 1].0 >= lvl {
            let _ = heading_stack.pop()
          }
          heading_stack.push((lvl, title))
          sec_start = l_start
          sec_end = l_end
          continue
        }
        None => ()
      }
    }
    if !has_content {
      if line.trim().length() > 0 {
        sec_start = l_start
        has_content = true
      }
    }
    if has_content {
      buf.write_string(line)
      buf.write_char('\n')
      sec_end = l_end
    }
  }

  if has_content {
    let body = buf.to_string().trim().to_owned()
    if body.length() > 0 {
      sections.push((clone_headings(heading_stack), body, sec_start, sec_end))
    }
  }

  let chunks : Array[Chunk] = []
  let mut chunk_idx = 0

  for sec in sections {
    let (headings, body, s_start, s_end) = sec
    let prefix = if config.prepend_headings {
      format_heading_prefix(headings)
    } else {
      ""
    }
    let full_text = prefix + body
    if full_text.length() <= config.max_chars ||
      (config.preserve_code_blocks && body.contains("```")) {
      chunks.push({
        doc_id,
        chunk_index: chunk_idx,
        text: full_text,
        headings,
        start_offset: s_start,
        end_offset: s_end,
      })
      chunk_idx += 1
    } else {
      let inner_budget = if config.max_chars - prefix.length() >= 32 {
        config.max_chars - prefix.length()
      } else {
        config.max_chars
      }
      let sub_cfg = ChunkerConfig::new(
        max_chars=inner_budget,
        overlap_chars=config.overlap_chars,
        min_chunk_chars=config.min_chunk_chars,
      )
      let sub_chunks = chunk_text(doc_id, body, config=sub_cfg)
      for sc in sub_chunks {
        chunks.push({
          doc_id,
          chunk_index: chunk_idx,
          text: prefix + sc.text,
          headings,
          start_offset: s_start + sc.start_offset,
          end_offset: s_start + sc.end_offset,
        })
        chunk_idx += 1
      }
    }
  }

  chunks
}
