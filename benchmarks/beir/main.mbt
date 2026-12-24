///|
fn usage() -> Unit {
  let text =
    #|Usage:
    #|  moon run benchmarks/beir --target wasm -- <corpus.jsonl> <queries.jsonl> <qrels.tsv> [K]
    #|
    #|Runs MoonSearch BM25F / Hybrid RRF / Hybrid + Synonyms on a BEIR-format
    #|dataset slice (e.g. SciFact or NFCorpus exported as JSONL + TSV).
  println(text)
}

///|
async fn main {
  let raw_args = @env.args()
  let args : Array[String] = []
  for i = 1; i < raw_args.length(); i = i + 1 {
    args.push(raw_args[i])
  }
  if args.length() < 3 {
    usage()
    @env.exit(1)
  }
  let k = if args.length() >= 4 {
    let parsed : Int32 = @string.from_str(args[3]) catch { _ => 10 }
    parsed
  } else {
    10
  }
  let corpus_text = @fs.read_text(args[0]) catch {
    err => {
      println("error: failed to read corpus: \{err}")
      @env.exit(1)
    }
  }
  let queries_text = @fs.read_text(args[1]) catch {
    err => {
      println("error: failed to read queries: \{err}")
      @env.exit(1)
    }
  }
  let qrels_text = @fs.read_text(args[2]) catch {
    err => {
      println("error: failed to read qrels: \{err}")
      @env.exit(1)
    }
  }
  let corpus = match @lib.parse_beir_corpus(corpus_text) {
    Ok(v) => v
    Err(err) => {
      println("error: \{err}")
      @env.exit(1)
    }
  }
  let queries = match @lib.parse_beir_queries(queries_text) {
    Ok(v) => v
    Err(err) => {
      println("error: \{err}")
      @env.exit(1)
    }
  }
  let qrels = match @lib.parse_beir_qrels(qrels_text) {
    Ok(v) => v
    Err(err) => {
      println("error: \{err}")
      @env.exit(1)
    }
  }
  let bench_queries = @lib.beir_bench_queries(queries, qrels)
  if bench_queries.is_empty() {
    println("error: no judged queries matched queries.jsonl")
    @env.exit(1)
  }
  let docs = @lib.beir_documents(corpus)
  let engine = @moonsearch.SearchEngine::new(vector_dim=64)
  let t0 = @corebench.monotonic_clock_start()
  let indexed = engine.add_documents(docs)
  let build_us = @corebench.monotonic_clock_end(t0)
  println("=================================================================")
  println("  MoonSearch BEIR-format Retrieval Benchmark")
  println("=================================================================")
  println(
    "Dataset: \{args[0]}, \{args[1]}, \{args[2]} | indexed \{indexed}/\{docs.length()} docs | \{bench_queries.length()} judged queries | K=\{k}",
  )
  let lossless = engine.to_snapshot_bytes(quantize_vectors=false)
  let sq8 = engine.to_snapshot_bytes(quantize_vectors=true)
  println(
    "Index build: \{build_us / 1000.0} ms | vocab=\{engine.vocab_size()} | MSCH v3=\{lossless.length()} B (gzip=\{@lib.gzip_size(lossless)} B) | SQ8=\{sq8.length()} B (gzip=\{@lib.gzip_size(sq8)} B)",
  )
  println("")
  println("| Configuration | NDCG@K | MRR@K | MAP@K | P@K | R@K |")
  println("|---|---|---|---|---|---|")
  let modes : Array[@lib.BenchMode] = [
    @lib.BenchMode::Bm25,
    @lib.BenchMode::Bm25Plus,
    @lib.BenchMode::HybridRrf,
    @lib.BenchMode::HybridSynonyms,
  ]
  for mode in modes {
    let report = @lib.evaluate_mode(engine, bench_queries, k, mode)
    println(
      "| \{mode.label()} | \{report.mean_ndcg} | \{report.mean_mrr} | \{report.mean_map} | \{report.mean_precision} | \{report.mean_recall} |",
    )
  }
}
