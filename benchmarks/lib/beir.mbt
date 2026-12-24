///|
/// One BEIR-format corpus document (`corpus.jsonl`: `_id`, `title`, `text`).
#derive(Eq, Debug)
pub(all) struct BeirDoc {
  id : String
  title : String
  text : String
}

///|
/// One BEIR-format query (`queries.jsonl`: `_id`/`id`, `text`).
#derive(Eq, Debug)
pub(all) struct BeirQuery {
  id : String
  text : String
}

///|
/// Parse a BEIR `corpus.jsonl` string (one JSON object per line) into
/// `BeirDoc` records. Missing required fields, invalid JSON, or invalid UTF-8
/// raise structured errors.
pub fn parse_beir_corpus(jsonl : String) -> Result[Array[BeirDoc], String] {
  let out : Array[BeirDoc] = []
  let mut line_no = 0
  for line in jsonl.split("\n") {
    line_no += 1
    let trimmed = line.trim().to_owned()
    if trimmed.length() == 0 {
      continue
    }
    let json = @json.parse(trimmed) catch {
      err => return Err("invalid JSON at line \{line_no}: \{err}")
    }
    match json {
      { "_id": String(id), "title": String(title), "text": String(text), .. } =>
        out.push({ id, title, text, })
      { "id": String(id), "title": String(title), "text": String(text), .. } =>
        out.push({ id, title, text, })
      _ =>
        return Err(
          "missing required corpus fields (_id, title, text) at line \{line_no}",
        )
    }
  }
  Ok(out)
}

///|
/// Parse a BEIR `queries.jsonl` string (one JSON object per line) into
/// `BeirQuery` records. Supports `_id` and `text` as well as `id` and `query`.
pub fn parse_beir_queries(jsonl : String) -> Result[Array[BeirQuery], String] {
  let out : Array[BeirQuery] = []
  let mut line_no = 0
  for line in jsonl.split("\n") {
    line_no += 1
    let trimmed = line.trim().to_owned()
    if trimmed.length() == 0 {
      continue
    }
    let json = @json.parse(trimmed) catch {
      err => return Err("invalid JSON at line \{line_no}: \{err}")
    }
    match json {
      { "id": String(id), "text": String(text), .. } => out.push({ id, text, })
      { "_id": String(id), "text": String(text), .. } => out.push({ id, text, })
      { "id": String(id), "query": String(text), .. } => out.push({ id, text, })
      { "_id": String(id), "query": String(text), .. } =>
        out.push({ id, text, })
      _ =>
        return Err(
          "missing required query fields (_id/id, text) at line \{line_no}",
        )
    }
  }
  Ok(out)
}

///|
/// Parse a BEIR `qrels.tsv` string (`query-id<TAB>corpus-id<TAB>score`, optional
/// header row) into `query_id -> (doc_id -> relevance score)`.
pub fn parse_beir_qrels(
  tsv : String,
) -> Result[Map[String, Map[String, Double]], String] {
  let out : Map[String, Map[String, Double]] = Map([])
  let mut line_no = 0
  for line in tsv.split("\n") {
    line_no += 1
    let trimmed = line.trim().to_owned()
    if trimmed.length() == 0 {
      continue
    }
    let cols = trimmed.split("\t").collect()
    if cols.length() < 3 {
      return Err("malformed qrels line \{line_no}: expected 3 TSV columns")
    }
    let qid = cols[0].trim().to_owned()
    let did = cols[1].trim().to_owned()
    if line_no == 1 && (qid == "query-id" || qid == "query_id") {
      continue
    }
    if qid.length() == 0 || did.length() == 0 {
      return Err("empty query or doc id in qrels at line \{line_no}")
    }
    let score_text = cols[2].trim().to_owned()
    let score : Double = @string.from_str(score_text) catch {
      _ => return Err("invalid relevance score at line \{line_no}")
    }
    match out.get(qid) {
      Some(rel) => rel.set(did, score)
      None => {
        let rel : Map[String, Double] = Map([])
        rel.set(did, score)
        out.set(qid, rel)
      }
    }
  }
  Ok(out)
}

///|
/// Convert parsed BEIR corpus documents into MoonSearch documents.
pub fn beir_documents(corpus : Array[BeirDoc]) -> Array[@inverted.Document] {
  let out : Array[@inverted.Document] = []
  for doc in corpus {
    out.push(@inverted.Document::new(doc.id, doc.title, doc.text))
  }
  out
}

///|
/// Join parsed BEIR queries with qrels into benchmark queries, keeping only
/// queries that have at least one graded relevance judgment.
pub fn beir_bench_queries(
  queries : Array[BeirQuery],
  qrels : Map[String, Map[String, Double]],
) -> Array[BenchQuery] {
  let out : Array[BenchQuery] = []
  for q in queries {
    match qrels.get(q.id) {
      Some(rel) =>
        if rel.length() > 0 {
          out.push({ id: q.id, query: q.text, relevance: rel, })
        }
      None => ()
    }
  }
  out
}
