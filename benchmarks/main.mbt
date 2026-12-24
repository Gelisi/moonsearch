///|
fn main {
  let docs = @lib.docs()
  let queries = @lib.queries()
  let k = 10
  let engine = @moonsearch.SearchEngine::new(vector_dim=64)

  let build_start = @corebench.monotonic_clock_start()
  let indexed = engine.add_documents(docs)
  let build_us = @corebench.monotonic_clock_end(build_start)
  if indexed != docs.length() {
    fail("benchmark index failed to index all documents")
  }

  println("=================================================================")
  println(
    "  MoonSearch Reproducible Public-Style Retrieval Benchmark (zh_tech_12)",
  )
  println("=================================================================")
  println(
    "Dataset: \{docs.length()} docs | \{queries.length()} graded queries | K=\{k} | vector_dim=64 | deterministic dataset & hash embedder",
  )
  println(
    "Index build: \{build_us / 1000.0} ms | docs=\{engine.doc_count()} vectors=\{engine.vector_count()} vocab=\{engine.vocab_size()}",
  )
  let snap_lossless = engine.to_snapshot_bytes(quantize_vectors=false)
  let snap_sq8 = engine.to_snapshot_bytes(quantize_vectors=true)
  println(
    "Snapshot sizes: MSCH v3 lossless=\{snap_lossless.length()} B (\{snap_lossless.length().to_double() / 1024.0} KB, gzip=\{@lib.gzip_size(snap_lossless)} B) | SQ8=\{snap_sq8.length()} B (\{snap_sq8.length().to_double() / 1024.0} KB, gzip=\{@lib.gzip_size(snap_sq8)} B)",
  )
  println("")
  println(
    "| Configuration | NDCG@10 | MRR@10 | MAP@10 | P@10 | R@10 | P50 (us) | P99 (us) |",
  )
  println("|---|---|---|---|---|---|---|---|")

  let modes : Array[@lib.BenchMode] = [
    @lib.BenchMode::Bm25,
    @lib.BenchMode::Bm25Plus,
    @lib.BenchMode::HybridRrf,
    @lib.BenchMode::HybridSynonyms,
    @lib.BenchMode::HybridSynonymsMmr,
  ]
  let repeat_iters = 25
  for mode in modes {
    let report = @lib.evaluate_mode(engine, queries, k, mode)
    let latencies : Array[Double] = []
    for q in queries {
      let t0 = @corebench.monotonic_clock_start()
      for i = 0; i < repeat_iters; i = i + 1 {
        ignore(i)
        ignore(@lib.run_query(engine, q.query, k, mode))
      }
      let avg_us = @corebench.monotonic_clock_end(t0) / repeat_iters.to_double()
      latencies.push(avg_us)
    }
    let p50 = @lib.percentile(latencies, 0.5)
    let p99 = @lib.percentile(latencies, 0.99)
    println(
      "| \{mode.label()} | \{report.mean_ndcg} | \{report.mean_mrr} | \{report.mean_map} | \{report.mean_precision} | \{report.mean_recall} | \{p50} | \{p99} |",
    )
  }
  println("")
  println(
    "Notes: latency is measured with @corebench.monotonic_clock on this machine and",
  )
  println("varies with host load; quality metrics are fully deterministic.")
}
