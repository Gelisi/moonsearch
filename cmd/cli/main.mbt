///|
fn usage() -> Unit {
  let text =
    #|MoonSearch CLI (v1.2.0)
    #|
    #|Usage:
    #|  moon run cmd/cli --target wasm -- index <dir> <snapshot.b64> [--sq8] [--tags=a,b]
    #|  moon run cmd/cli --target wasm -- patch <base.b64> <parent_id> <file> <delta.b64> [--tags=a,b] [--from=prior.b64 ...]
    #|  moon run cmd/cli --target wasm -- apply <base.b64> <out.b64> <delta.b64> [more.b64 ...]
    #|  moon run cmd/cli --target wasm -- search <snapshot.b64> <query> [limit]
    #|  moon run cmd/cli --target wasm -- rag [--diverse] <snapshot.b64> <query> [max_chars]
    #|  moon run cmd/cli --target wasm -- multi-rag [--diverse] <snapshot.b64> <max_chars> <query1> [query2 ...]
    #|  moon run cmd/cli --target wasm -- info <snapshot.b64>
    #|
    #|Search uses strict hybrid DSL. Both lexical and vector hits must match.
    #|Use --diverse immediately after rag or multi-rag to take one chunk per
    #|source each round. Without it, selected chunks are grouped by source.
    #|For patch, use the relative file path as parent_id (e.g. docs/guide.md).
    #|An empty file deletes the source. Existing tags are kept unless --tags= is supplied.
    #|Repeat --from in order to append to a delta chain. Apply writes a new full snapshot.
    #|Both patch and apply require a new output path.
  println(text)
}

///|
async fn index_dir(
  dir : String,
  prefix : String,
  tags : Array[String],
  engine : @moonsearch.SearchEngine,
  stats : Array[Int32],
) -> Unit {
  if stats[0] >= 300 || stats[1] >= 20_000 {
    return
  }
  let entries = @fs.readdir(dir, sort=true) catch { _ => return }
  for name in entries {
    if stats[0] >= 300 || stats[1] >= 20_000 {
      return
    }
    let full = if dir.has_suffix("/") { dir + name } else { dir + "/" + name }
    let rel = if prefix.length() == 0 { name } else { prefix + "/" + name }
    let kind = @fs.kind(full) catch { _ => continue }
    if kind is Directory {
      if name.has_prefix(".") ||
        name == "node_modules" ||
        name == "_build" ||
        name == "target" ||
        name == "dist" {
        continue
      }
      index_dir(full, rel, tags, engine, stats)
    } else if kind is Regular && @cli_lib.is_indexable(rel) {
      let text = @fs.read_text(full) catch { _ => continue }
      @cli_lib.index_text(engine, rel, text, tags, stats)
    }
  }
}

///|
async fn read_input(path : String, kind : String) -> String {
  @fs.read_text(path) catch {
    err => {
      println("error: failed to read \{kind} '\{path}': \{err}")
      @env.exit(1)
    }
  }
}

///|
async fn load_snapshot(path : String) -> @moonsearch.SearchEngine {
  let b64 = read_input(path, "snapshot")
  match @moonsearch.SearchEngine::from_snapshot_base64(b64) {
    Ok(engine) => engine
    Err(_) => {
      println("error: invalid or corrupted MSCH snapshot '\{path}'")
      @env.exit(1)
    }
  }
}

///|
/// Never truncate a source file, base snapshot or earlier delta, even via
/// a symlink or a second name for the same file.
async fn write_new(path : String, b64 : String) -> Unit {
  @fs.write_text(path, b64, create_mode=CreateNew) catch {
    err => {
      println("error: cannot create '\{path}', use a new output path: \{err}")
      @env.exit(1)
    }
  }
}

///|
async fn replay(engine : @moonsearch.SearchEngine, path : String) -> Unit {
  match engine.apply_delta_snapshot_base64(read_input(path, "delta")) {
    Ok(_) => ()
    Err(ChecksumMismatch(..)) => {
      println(
        "error: delta checksum mismatch '\{path}', check the base snapshot and frame order",
      )
      @env.exit(1)
    }
    Err(_) => {
      println("error: invalid or corrupted MSCH delta '\{path}'")
      @env.exit(1)
    }
  }
}

///|
async fn patch_markdown(args : Array[String]) -> Unit {
  if args.length() < 5 || args[2].trim().is_empty() {
    usage()
    @env.exit(1)
  }
  let engine = load_snapshot(args[1])
  let parent = args[2]
  let mut replace_tags = false
  for i = 5; i < args.length(); i = i + 1 {
    let opt = args[i]
    if opt.has_prefix("--from=") && opt.length() > 7 {
      replay(engine, opt[7:].to_owned())
    } else if opt.has_prefix("--tags=") {
      replace_tags = true
    } else {
      println("error: invalid patch option '\{opt}'")
      @env.exit(1)
    }
  }
  let (_, tags) = @cli_lib.parse_index_options(args[:], 5)
  if !replace_tags {
    for id in engine.index.markdown_chunk_ids(parent) {
      if engine.get_document(id) is Some(doc) {
        tags.append(doc.tags)
        break
      }
    }
  }
  let markdown = read_input(args[3], "Markdown file")
  let (changes, delta) = engine.update_markdown_delta_base64(
    parent,
    markdown,
    tags~,
  )
  write_new(args[4], delta)
  println(
    "added=\{changes.added} updated=\{changes.updated} unchanged=\{changes.unchanged} removed=\{changes.removed} delta_chars=\{delta.length()}",
  )
}

///|
async fn apply_deltas(args : Array[String]) -> Unit {
  if args.length() < 4 {
    usage()
    @env.exit(1)
  }
  let engine = load_snapshot(args[1])
  for i = 3; i < args.length(); i = i + 1 {
    replay(engine, args[i])
  }
  // Publish the new snapshot only after the entire chain has been verified.
  let b64 = engine.to_snapshot_base64()
  write_new(args[2], b64)
  println(
    "frames=\{args.length() - 3} docs=\{engine.doc_count()} vectors=\{engine.vector_count()} snapshot_chars=\{b64.length()}",
  )
}

///|
async fn main {
  let raw_args = @env.args()
  let args : Array[String] = []
  for i = 1; i < raw_args.length(); i = i + 1 {
    args.push(raw_args[i])
  }
  if args.is_empty() || args[0] == "--help" || args[0] == "help" {
    usage()
    return
  }
  let cmd = args[0]
  if cmd == "patch" {
    patch_markdown(args)
    return
  }
  if cmd == "apply" {
    apply_deltas(args)
    return
  }
  if cmd == "index" {
    if args.length() < 3 {
      usage()
      @env.exit(1)
    }
    let dir = args[1]
    let snapshot_path = args[2]
    let (sq8, tags) = @cli_lib.parse_index_options(args[:], 3)
    let engine = @moonsearch.SearchEngine::new()
    let stats : Array[Int32] = [0, 0]
    index_dir(dir, "", tags, engine, stats)
    let b64 = engine.to_snapshot_base64(quantize_vectors=sq8)
    @fs.write_text(snapshot_path, b64) catch {
      err => {
        println("error: failed to write snapshot: \{err}")
        @env.exit(1)
      }
    }
    println(
      "indexed_files=\{stats[0]} chunks=\{stats[1]} docs=\{engine.doc_count()} vectors=\{engine.vector_count()} snapshot_chars=\{b64.length()} sq8=\{sq8}",
    )
    return
  }
  // Recognize the flag only before the snapshot, never in query text.
  let diverse_sources = (cmd == "rag" || cmd == "multi-rag") &&
    args.length() > 1 &&
    args[1] == "--diverse"
  if diverse_sources {
    ignore(args.remove(1))
    if args.length() < (if cmd == "rag" { 3 } else { 4 }) {
      println("error: --diverse requires a snapshot and the query arguments")
      usage()
      @env.exit(1)
    }
  }
  if cmd == "search" || cmd == "rag" || cmd == "info" {
    if args.length() < 2 {
      usage()
      @env.exit(1)
    }
    let engine = load_snapshot(args[1])
    if cmd == "info" {
      println(
        "docs=\{engine.doc_count()} vectors=\{engine.vector_count()} vocab=\{engine.vocab_size()}",
      )
      return
    }
    if args.length() < 3 {
      usage()
      @env.exit(1)
    }
    let query = args[2]
    if cmd == "search" {
      let limit = if args.length() >= 4 {
        @cli_lib.parse_int_or(args[3], 10)
      } else {
        10
      }
      match
        engine.search_hybrid_dsl(query, limit~, highlight=true, strict_dsl=true) {
        Ok(hits) =>
          for h in hits {
            let title = match engine.get_document(h.doc_id) {
              Some(doc) => doc.title
              None => h.doc_id
            }
            let snippet = h.snippet
              .replace(old="<mark>", new="")
              .replace(old="</mark>", new="")
            println("\{h.doc_id}\t\{h.score}\t\{title}\t\{snippet}")
          }
        Err(e) => {
          println("DSL error at \{e.position}: \{e.message}")
          @env.exit(1)
        }
      }
    } else {
      let max_chars = if args.length() >= 4 {
        @cli_lib.parse_int_or(args[3], 1600)
      } else {
        1600
      }
      let ctx = engine.retrieve_rag_context(
        query,
        limit=6,
        diverse_sources~,
        mmr_lambda=Some(0.7),
        context_config=@hybrid.RagContextConfig::new(max_chars~, max_chunks=6),
      )
      println(ctx.prompt_text)
      println(
        "\n--- citations=\{ctx.citations.length()} chars=\{ctx.total_chars} ---",
      )
    }
    return
  }
  if cmd == "multi-rag" {
    if args.length() < 4 {
      usage()
      @env.exit(1)
    }
    let engine = load_snapshot(args[1])
    let max_chars = @cli_lib.parse_int_or(args[2], 1600)
    let queries : Array[String] = []
    for i = 3; i < args.length(); i = i + 1 {
      queries.push(args[i])
    }
    let ctx = engine.retrieve_rag_context_multi_query(
      queries,
      limit=6,
      diverse_sources~,
      mmr_lambda=Some(0.7),
      synonyms=Some(engine.synonyms),
      context_config=@hybrid.RagContextConfig::new(max_chars~, max_chunks=6),
    )
    println(ctx.prompt_text)
    println(
      "\n--- citations=\{ctx.citations.length()} chars=\{ctx.total_chars} ---",
    )
    return
  }
  println("error: unknown command '\{cmd}'")
  usage()
  @env.exit(1)
}
