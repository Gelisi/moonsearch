///|
/// Return true when `rel` has a supported Markdown/text extension
/// (case-insensitive): `.md`, `.markdown`, `.mdx`, `.txt`, `.rst`.
pub fn is_indexable(rel : String) -> Bool {
  let lower = rel.to_lower()
  lower.has_suffix(".md") ||
  lower.has_suffix(".markdown") ||
  lower.has_suffix(".mdx") ||
  lower.has_suffix(".txt") ||
  lower.has_suffix(".rst")
}

///|
/// Parse an `Int32` CLI argument, falling back to `default` when invalid.
pub fn parse_int_or(text : String, default : Int32) -> Int32 {
  @string.from_str(text) catch {
    _ => default
  }
}

///|
/// Parse `--sq8` and `--tags=a,b` options starting at `start` in `args`.
pub fn parse_index_options(
  args : ArrayView[String],
  start : Int32,
) -> (Bool, Array[String]) {
  let mut sq8 = false
  let tags : Array[String] = []
  for i = start; i < args.length(); i = i + 1 {
    let arg = args[i]
    if arg == "--sq8" {
      sq8 = true
    } else if arg.has_prefix("--tags=") {
      let csv = arg[7:].to_owned()
      for part in csv.split(",") {
        let t = part.trim().to_owned()
        if t.length() > 0 {
          tags.push(t)
        }
      }
    }
  }
  (sq8, tags)
}

///|
/// Index a single Markdown/text file into `engine` with heading-aware chunking,
/// updating `stats` = [indexed_files, total_chunks]. Unsupported extensions,
/// empty files, and files over 1 MiB are skipped.
pub fn index_text(
  engine : @moonsearch.SearchEngine,
  rel : String,
  text : String,
  tags : Array[String],
  stats : Array[Int32],
) -> Unit {
  if is_indexable(rel) && text.length() > 0 && text.length() <= 1_000_000 {
    let chunks = engine.add_markdown(rel, text, tags~)
    stats[0] += 1
    stats[1] += chunks.length()
  }
}
