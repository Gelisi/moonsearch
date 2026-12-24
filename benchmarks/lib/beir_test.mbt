///|
test "beir parser reads corpus/queries JSONL with extra metadata and returns structured errors" {
  let corpus_jsonl =
    #|{"_id":"d1","title":"MSCH Delta","text":"Incremental snapshot frames with CRC32.","metadata":{"lang":"en"}}
    #|
    #|{"_id":"d2","title":"中文分词","text":"CjkDict 双向最大匹配中文分词。","metadata":{}}
  let corpus = @lib.parse_beir_corpus(corpus_jsonl).unwrap()
  assert_eq(corpus.length(), 2)
  assert_eq(corpus[0].id, "d1")
  assert_eq(corpus[0].title, "MSCH Delta")
  assert_true(corpus[0].text.contains("CRC32"))
  assert_eq(corpus[1].id, "d2")
  assert_eq(corpus[1].title, "中文分词")

  let queries_jsonl =
    #|{"_id":"q1","text":"delta snapshot crc32"}
    #|{"id":"q2","query":"中文分词"}
  let queries = @lib.parse_beir_queries(queries_jsonl).unwrap()
  assert_eq(queries.length(), 2)
  assert_eq(queries[0], { id: "q1", text: "delta snapshot crc32", })
  assert_eq(queries[1], { id: "q2", text: "中文分词", })

  assert_true(@lib.parse_beir_corpus("{bad json") is Err(_))
  assert_true(@lib.parse_beir_corpus("{\"_id\":\"x\"}") is Err(_))
  assert_true(@lib.parse_beir_queries("{\"_id\":\"q\"}") is Err(_))
}

///|
test "beir qrels parser handles header, multiple queries, and malformed rows" {
  let tsv =
    #|query-id	corpus-id	score
    #|q1	d1	2
    #|q1	d2	1
    #|q2	d2	3
  let qrels = @lib.parse_beir_qrels(tsv).unwrap()
  assert_eq(qrels.length(), 2)
  assert_eq(qrels.get("q1").unwrap().get("d1"), Some(2.0))
  assert_eq(qrels.get("q1").unwrap().get("d2"), Some(1.0))
  assert_eq(qrels.get("q2").unwrap().get("d2"), Some(3.0))
  assert_true(@lib.parse_beir_qrels("q1\td1") is Err(_))
  assert_true(@lib.parse_beir_qrels("q1\td1\tnotnum") is Err(_))
}

///|
test "beir records convert into engine docs and benchmark queries and evaluate" {
  let corpus_text =
    #|{"_id":"d1","title":"Delta Snapshots","text":"MSCH v3 delta frames persist incremental writes with CRC32."}
    #|{"_id":"d2","title":"Hybrid Retrieval","text":"BM25F and HNSW vectors fused with RRF."}
  let corpus = @lib.parse_beir_corpus(corpus_text).unwrap()
  let queries_text =
    #|{"_id":"q1","text":"MSCH delta CRC32"}
    #|{"_id":"q2","text":"hybrid RRF vectors"}
    #|{"_id":"q_unjudged","text":"no judgments"}
  let queries = @lib.parse_beir_queries(queries_text).unwrap()
  let qrels_text =
    #|query-id	corpus-id	score
    #|q1	d1	3
    #|q2	d2	2
  let qrels = @lib.parse_beir_qrels(qrels_text).unwrap()
  let docs = @lib.beir_documents(corpus)
  let bench_queries = @lib.beir_bench_queries(queries, qrels)
  assert_eq(docs.length(), 2)
  assert_eq(bench_queries.length(), 2)
  assert_eq(bench_queries[0].query, "MSCH delta CRC32")
  let engine = @moonsearch.SearchEngine::new(vector_dim=32)
  assert_eq(engine.add_documents(docs), 2)
  let report = @lib.evaluate_mode(
    engine,
    bench_queries,
    5,
    @lib.BenchMode::HybridRrf,
  )
  assert_eq(report.query_count, 2)
  assert_true(report.mean_ndcg >= 0.9)
  assert_true(report.mean_mrr >= 0.9)
}
