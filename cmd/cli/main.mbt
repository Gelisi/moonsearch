///|
fn usage() -> Unit {
  let text =
    #|MoonSearch CLI (v1.0.0)
    #|
    #|Usage:
    #|  moon run cmd/cli --target wasm -- index <dir> <snapshot.b64> [--sq8] [--tags=a,b]
    #|  moon run cmd/cli --target wasm -- search <snapshot.b64> <query> [limit]
    #|  moon run cmd/cli --target wasm -- rag <snapshot.b64> <query> [max_chars]
    #|  moon run cmd/cli --target wasm -- multi-rag <snapshot.b64> <max_chars> <query1> [query2 ...]
    #|  moon run cmd/cli --target wasm -- info <snapshot.b64>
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
  if cmd == "index" {
    if args.length() < 3 {
      usage()
      return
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
  if cmd == "search" || cmd == "rag" || cmd == "info" {
    if args.length() < 2 {
      usage()
      return
    }
    let snapshot_path = args[1]
    let b64 = @fs.read_text(snapshot_path) catch {
      err => {
        println("error: failed to read snapshot: \{err}")
        @env.exit(1)
      }
    }
    let engine = match @moonsearch.SearchEngine::from_snapshot_base64(b64) {
      Ok(e) => e
      Err(_) => {
        println("error: invalid or corrupted MSCH snapshot")
        @env.exit(1)
      }
    }
    if cmd == "info" {
      println(
        "docs=\{engine.doc_count()} vectors=\{engine.vector_count()} vocab=\{engine.vocab_size()}",
      )
      return
    }
    if args.length() < 3 {
      usage()
      return
    }
    let query = args[2]
    if cmd == "search" {
      let limit = if args.length() >= 4 {
        @cli_lib.parse_int_or(args[3], 10)
      } else {
        10
      }
      match engine.search_hybrid_dsl(query, limit~, highlight=true) {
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
        Err(e) => println("DSL error at \{e.position}: \{e.message}")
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
      return
    }
    let snapshot_path = args[1]
    let b64 = @fs.read_text(snapshot_path) catch {
      err => {
        println("error: failed to read snapshot: \{err}")
        @env.exit(1)
      }
    }
    let engine = match @moonsearch.SearchEngine::from_snapshot_base64(b64) {
      Ok(e) => e
      Err(_) => {
        println("error: invalid or corrupted MSCH snapshot")
        @env.exit(1)
      }
    }
    let max_chars = @cli_lib.parse_int_or(args[2], 1600)
    let queries : Array[String] = []
    for i = 3; i < args.length(); i = i + 1 {
      queries.push(args[i])
    }
    let ctx = engine.retrieve_rag_context_multi_query(
      queries,
      limit=6,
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
