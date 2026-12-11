///|
/// Per-term scoring breakdown for debugging why a document achieved its rank.
#derive(Eq, Debug)
pub(all) struct TermExplanation {
  term : String
  doc_freq : Int32
  idf : Double
  title_tf : Int32
  body_tf : Int32
  title_len : Int32
  body_len : Int32
  pseudo_tf : Double
  query_weight : Double
  term_score : Double
}

///|
/// Full ranking explanation trace for a single document against a query.
#derive(Eq, Debug)
pub(all) struct ScoreExplanation {
  doc_id : String
  model : ScoringModel
  total_score : Double
  total_live_docs : Int32
  avg_title_len : Double
  avg_body_len : Double
  terms : Array[TermExplanation]
}

///|
/// Render a human-readable multi-line explanation report for debugging ranking behavior.
pub fn ScoreExplanation::to_pretty_string(self : ScoreExplanation) -> String {
  let sb = StringBuilder()
  let model_name = match self.model {
    Bm25 => "BM25F"
    Bm25Plus(delta~) => "BM25+(delta=\{delta})"
    TfIdf => "TF-IDF"
  }
  sb.write_string(
    "Explain(doc=\"\{self.doc_id}\", model=\{model_name}, total=\{self.total_score}, N=\{self.total_live_docs}, avg_title=\{self.avg_title_len}, avg_body=\{self.avg_body_len})\n",
  )
  for t in self.terms {
    sb.write_string(
      "  - term=\"\{t.term}\": score=\{t.term_score} (idf=\{t.idf}, df=\{t.doc_freq}, title_tf=\{t.title_tf}/\{t.title_len}, body_tf=\{t.body_tf}/\{t.body_len}, pseudo_tf=\{t.pseudo_tf}, q_w=\{t.query_weight})\n",
    )
  }
  sb.to_string()
}

///|
/// Compute a complete per-term BM25F or TF-IDF scoring breakdown for `doc_id`
/// against `query`. Returns `None` if `doc_id` is missing or soft-deleted.
pub fn InvertedIndex::explain(
  self : InvertedIndex,
  doc_id : String,
  query : String,
  model~ : ScoringModel = Bm25,
) -> ScoreExplanation? {
  let slot = match self.id_to_slot.get(doc_id) {
    Some(s) =>
      match self.docs[s] {
        Some(_) => s
        None => return None
      }
    None => return None
  }

  let avg_t = if self.live_docs > 0 && self.total_title_len > 0 {
    self.total_title_len.to_double() / self.live_docs.to_double()
  } else {
    1.0
  }
  let avg_b = if self.live_docs > 0 && self.total_body_len > 0 {
    self.total_body_len.to_double() / self.live_docs.to_double()
  } else {
    1.0
  }
  let dl_t = self.title_lengths[slot]
  let dl_b = self.body_lengths[slot]

  let q_terms = self.tokenizer.terms(query)
  let q_counts : Map[String, Int32] = Map([])
  let q_order : Array[String] = []
  for t in q_terms {
    if q_counts.get(t) is None {
      q_order.push(t)
    }
    q_counts.set(t, q_counts.get(t).unwrap_or(0) + 1)
  }

  let details : Array[TermExplanation] = []
  let mut total = 0.0

  for term in q_order {
    let q_mult = q_counts.get(term).unwrap_or(1)
    let q_weight = 1.0 + @math.ln(q_mult.to_double())
    let df = self.live_df(term)
    if df == 0 {
      details.push({
        term,
        doc_freq: 0,
        idf: 0.0,
        title_tf: 0,
        body_tf: 0,
        title_len: dl_t,
        body_len: dl_b,
        pseudo_tf: 0.0,
        query_weight: q_weight,
        term_score: 0.0,
      })
      continue
    }
    let idf = self.idf(df)
    let mut found_posting : Posting? = None
    match self.postings.get(term) {
      Some(list) =>
        for p in list {
          if p.doc_slot == slot {
            found_posting = Some(p)
            break
          }
        }
      None => ()
    }
    match found_posting {
      None =>
        details.push({
          term,
          doc_freq: df,
          idf,
          title_tf: 0,
          body_tf: 0,
          title_len: dl_t,
          body_len: dl_b,
          pseudo_tf: 0.0,
          query_weight: q_weight,
          term_score: 0.0,
        })
      Some(p) => {
        let norm_t = if p.title_tf > 0 {
          let denom = 1.0 -
            self.bm25.b +
            self.bm25.b * (dl_t.to_double() / avg_t)
          self.bm25.title_weight *
          p.title_tf.to_double() /
          (if denom > 0.01 { denom } else { 0.01 })
        } else {
          0.0
        }
        let norm_b = if p.body_tf > 0 {
          let denom = 1.0 -
            self.bm25.b +
            self.bm25.b * (dl_b.to_double() / avg_b)
          self.bm25.body_weight *
          p.body_tf.to_double() /
          (if denom > 0.01 { denom } else { 0.01 })
        } else {
          0.0
        }
        let pseudo_tf = norm_t + norm_b
        let base_s = match model {
          Bm25 =>
            idf *
            (pseudo_tf * (self.bm25.k1 + 1.0)) /
            (pseudo_tf + self.bm25.k1)
          Bm25Plus(delta~) => {
            let d = if delta > 0.0 { delta } else { 0.0 }
            if pseudo_tf > 0.0 {
              idf *
              (
                pseudo_tf * (self.bm25.k1 + 1.0) / (pseudo_tf + self.bm25.k1) +
                d
              )
            } else {
              0.0
            }
          }
          TfIdf => (1.0 + @math.ln(pseudo_tf + 1.0)) * idf
        }
        let ts = base_s * q_weight
        total += ts
        details.push({
          term,
          doc_freq: df,
          idf,
          title_tf: p.title_tf,
          body_tf: p.body_tf,
          title_len: dl_t,
          body_len: dl_b,
          pseudo_tf,
          query_weight: q_weight,
          term_score: ts,
        })
      }
    }
  }

  Some({
    doc_id,
    model,
    total_score: total,
    total_live_docs: self.live_docs,
    avg_title_len: avg_t,
    avg_body_len: avg_b,
    terms: details,
  })
}
