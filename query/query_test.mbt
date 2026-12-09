///|
fn build_sample_index() -> @inverted.InvertedIndex {
  let idx = @inverted.InvertedIndex::new()
  let m1 : Map[String, String] = Map([])
  m1.set("lang", "en")
  m1.set("tier", "core")
  idx.upsert(
    @inverted.Document::new(
      "doc_moon",
      "MoonBit Search Engine Architecture",
      "Pure MoonBit embedded fulltext and vector retrieval engine targeting WebAssembly.",
      tags=["moonbit", "wasm", "rag"],
      metadata=m1,
    ),
  )

  let m2 : Map[String, String] = Map([])
  m2.set("lang", "en")
  m2.set("tier", "guide")
  idx.upsert(
    @inverted.Document::new(
      "doc_bm25",
      "BM25F Ranking and Query Parsing",
      "How inverted indexes score multi-field documents with BM25F, phrase slop, and fuzzy matching.",
      tags=["bm25", "search"],
      metadata=m2,
    ),
  )

  let m3 : Map[String, String] = Map([])
  m3.set("lang", "en")
  m3.set("tier", "legacy")
  idx.upsert(
    @inverted.Document::new(
      "doc_rust",
      "Legacy Rust Lucene Notes",
      "Comparison of Tantivy and Lucene query syntax; deprecated draft notes.",
      tags=["rust", "legacy"],
      metadata=m3,
    ),
  )

  let m4 : Map[String, String] = Map([])
  m4.set("lang", "zh")
  m4.set("tier", "core")
  idx.upsert(
    @inverted.Document::new(
      "doc_zh",
      "中文混合检索与向量召回引擎",
      "纯 MoonBit 实现的本地离线 RAG 检索系统，支持中文分词、短语查询与倒排索引。",
      tags=["中文", "RAG", "moonbit"],
      metadata=m4,
    ),
  )

  let m5 : Map[String, String] = Map([])
  m5.set("lang", "en")
  m5.set("tier", "guide")
  idx.upsert(
    @inverted.Document::new(
      "doc_tok",
      "Bilingual Tokenizer Design",
      "Tokenization, token offsets, Porter stemming, and CJK bigram generation for fast search.",
      tags=["nlp", "tokenizer"],
      metadata=m5,
    ),
  )
  idx
}

///|
test "lexer handles operators, phrases, escapes, and boosts" {
  let res = @query.lex_query(
    "title:\"hybrid \\\"rag\\\"\"~2^3.5 AND (moon* OR !legacy)",
  )
  assert_true(res is Ok(_))
  match res {
    Ok(toks) => {
      assert_eq(toks[0].kind, Word("title"))
      assert_eq(toks[1].kind, Colon)
      assert_eq(toks[2].kind, Phrase("hybrid \"rag\""))
      assert_eq(toks[3].kind, Tilde)
      assert_eq(toks[4].kind, Word("2"))
      assert_eq(toks[5].kind, Caret)
      assert_eq(toks[6].kind, Word("3.5"))
      assert_eq(toks[7].kind, And)
      assert_eq(toks[8].kind, LParen)
      assert_eq(toks[9].kind, Word("moon"))
      assert_eq(toks[10].kind, Star)
      assert_eq(toks[11].kind, Or)
      assert_eq(toks[12].kind, Not)
      assert_eq(toks[13].kind, Word("legacy"))
      assert_eq(toks[14].kind, RParen)
      assert_eq(toks[15].kind, Eof)
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "lexer rejects unterminated quote and single ampersand/pipe" {
  assert_true(@query.lex_query("\"unterminated phrase") is Err(_))
  assert_true(@query.lex_query("a & b") is Err(_))
  assert_true(@query.lex_query("a | b") is Err(_))
}

///|
test "lexer keeps lowercase and/or/not as plain words" {
  match @query.lex_query("and or not AND OR NOT && || !") {
    Ok(toks) => {
      assert_eq(toks[0].kind, Word("and"))
      assert_eq(toks[1].kind, Word("or"))
      assert_eq(toks[2].kind, Word("not"))
      assert_eq(toks[3].kind, And)
      assert_eq(toks[4].kind, Or)
      assert_eq(toks[5].kind, Not)
      assert_eq(toks[6].kind, And)
      assert_eq(toks[7].kind, Or)
      assert_eq(toks[8].kind, Not)
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "parser enforces NOT > AND > OR precedence" {
  match @query.parse_query("a OR b AND NOT c") {
    Ok(ast) =>
      assert_eq(
        ast,
        Or(
          Term(field=None, text="a", boost=1.0),
          And(
            Term(field=None, text="b", boost=1.0),
            Not(Term(field=None, text="c", boost=1.0)),
          ),
        ),
      )
    Err(_) => fail("expected Ok")
  }
}

///|
test "parser respects parentheses and group boost" {
  match @query.parse_query("(a OR b)^2.5 AND c") {
    Ok(ast) =>
      assert_eq(
        ast,
        And(
          Boost(
            Or(
              Term(field=None, text="a", boost=1.0),
              Term(field=None, text="b", boost=1.0),
            ),
            2.5,
          ),
          Term(field=None, text="c", boost=1.0),
        ),
      )
    Err(_) => fail("expected Ok")
  }
}

///|
test "parser supports default AND vs default OR" {
  match @query.parse_query("moonbit wasm") {
    Ok(ast) =>
      assert_eq(
        ast,
        Or(
          Term(field=None, text="moonbit", boost=1.0),
          Term(field=None, text="wasm", boost=1.0),
        ),
      )
    Err(_) => fail("expected Ok")
  }
  match
    @query.parse_query(
      "moonbit wasm",
      options=@query.ParseOptions::new(default_op=And),
    ) {
    Ok(ast) =>
      assert_eq(
        ast,
        And(
          Term(field=None, text="moonbit", boost=1.0),
          Term(field=None, text="wasm", boost=1.0),
        ),
      )
    Err(_) => fail("expected Ok")
  }
}

///|
test "parser supports plus/minus shorthand modifiers" {
  match @query.parse_query("moonbit -deprecated +wasm") {
    Ok(ast) =>
      assert_eq(
        ast,
        And(
          And(
            Term(field=None, text="moonbit", boost=1.0),
            Not(Term(field=None, text="deprecated", boost=1.0)),
          ),
          Term(field=None, text="wasm", boost=1.0),
        ),
      )
    Err(_) => fail("expected Ok")
  }
}

///|
test "parser supports field groups, prefix, fuzzy, phrase slop, and match-all" {
  match
    @query.parse_query("title:(moon* OR \"search engine\"~2) AND bm25~1^2") {
    Ok(ast) => {
      assert_eq(
        ast,
        And(
          Or(
            Prefix(field=Some("title"), prefix="moon", boost=1.0),
            Phrase(field=Some("title"), text="search engine", slop=2, boost=1.0),
          ),
          Fuzzy(field=None, text="bm25", max_edits=1, boost=2.0),
        ),
      )
      // Verify canonical round-trip formatting
      let dsl = ast.to_dsl()
      assert_true(dsl.contains("title:moon*"))
      assert_true(dsl.contains("bm25~1^2"))
    }
    Err(_) => fail("expected Ok")
  }
  assert_eq(@query.parse_query("*"), Ok(MatchAll))
  assert_eq(@query.parse_query("   "), Ok(Empty))
}

///|
test "parser reports errors on malformed syntax and lenient mode recovers" {
  assert_true(@query.parse_query("(a AND b") is Err(_))
  assert_true(@query.parse_query("a^abc") is Err(_))
  assert_true(@query.parse_query("a^0") is Err(_))
  assert_true(@query.parse_query("title:") is Err(_))
  assert_true(@query.parse_query("a OR )") is Err(_))

  let recovered = @query.parse_query_lenient("(moonbit \"unclosed")
  assert_true(recovered != Empty)
  let terms = recovered.extract_terms()
  assert_true(terms.contains("moonbit"))
}

///|
test "extract_terms omits negated clauses" {
  match @query.parse_query("moonbit AND \"vector search\" -legacy NOT rust") {
    Ok(ast) => {
      let terms = ast.extract_terms()
      assert_true(terms.contains("moonbit"))
      assert_true(terms.contains("vector search"))
      assert_false(terms.contains("legacy"))
      assert_false(terms.contains("rust"))
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "eval boolean AND, OR, NOT, and minus exclusion" {
  let idx = build_sample_index()

  // AND narrows down to doc_moon only
  match @query.execute_query(idx, "moonbit AND webassembly") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_moon")
    }
    Err(_) => fail("expected Ok")
  }

  // Exclusion drops doc_rust
  match @query.execute_query(idx, "(search OR query) -deprecated") {
    Ok(hits) => {
      assert_true(hits.length() >= 2)
      for h in hits {
        assert_true(h.doc_id != "doc_rust")
      }
    }
    Err(_) => fail("expected Ok")
  }

  // MatchAll minus legacy tier
  match @query.execute_query(idx, "* -tier:legacy") {
    Ok(hits) => {
      assert_eq(hits.length(), 4)
      for h in hits {
        assert_true(h.doc_id != "doc_rust")
      }
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "eval field selectors: title, body, tag, id, and metadata" {
  let idx = build_sample_index()

  // "moonbit" is in title of doc_moon only, but in body of doc_zh
  match @query.execute_query(idx, "title:moonbit") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_moon")
    }
    Err(_) => fail("expected Ok")
  }

  match @query.execute_query(idx, "body:moonbit") {
    Ok(hits) => assert_eq(hits.length(), 2)
    Err(_) => fail("expected Ok")
  }

  // Tag & metadata filters
  match @query.execute_query(idx, "tag:rag AND lang:zh") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_zh")
    }
    Err(_) => fail("expected Ok")
  }

  match @query.execute_query(idx, "id:doc_bm25") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_bm25")
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "eval phrase, proximity slop, prefix wildcard, and fuzzy query" {
  let idx = build_sample_index()

  // Exact phrase in title
  match @query.execute_query(idx, "title:\"search engine\"") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_moon")
    }
    Err(_) => fail("expected Ok")
  }

  // Proximity slop allows 1 intervening token ("embedded fulltext [and] vector")
  match @query.execute_query(idx, "\"fulltext vector\"~1") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_moon")
    }
    Err(_) => fail("expected Ok")
  }

  // Prefix wildcard matches token / tokenizer / tokenization
  match @query.execute_query(idx, "tok*") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_tok")
    }
    Err(_) => fail("expected Ok")
  }

  // Fuzzy query recovers typo "retrival" -> "retrieval"
  match @query.execute_query(idx, "retrival~1") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_moon")
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "eval boost changes ranking order" {
  let idx = build_sample_index()

  // Without boost, both doc_rust and doc_tok match; strong boost on "tokenizer" lifts doc_tok to #1
  match @query.execute_query(idx, "tantivy OR tokenizer^5.0") {
    Ok(hits) => {
      assert_eq(hits.length(), 2)
      assert_eq(hits[0].doc_id, "doc_tok")
    }
    Err(_) => fail("expected Ok")
  }
  match @query.execute_query(idx, "tantivy^10.0 OR tokenizer") {
    Ok(hits) => {
      assert_eq(hits.length(), 2)
      assert_eq(hits[0].doc_id, "doc_rust")
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "eval bilingual CJK/EN complex DSL and soft-delete consistency" {
  let idx = build_sample_index()
  match @query.execute_query(idx, "(中文 OR 检索) AND moonbit -legacy") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_zh")
    }
    Err(_) => fail("expected Ok")
  }

  // Soft-deleting doc_zh immediately excludes it from DSL queries
  assert_true(idx.remove("doc_zh"))
  match @query.execute_query(idx, "lang:zh") {
    Ok(hits) => assert_eq(hits.length(), 0)
    Err(_) => fail("expected Ok")
  }

  // Lenient query executes cleanly even on malformed input
  let lenient_hits = @query.execute_query_lenient(
    idx, "(moonbit \"unterminated",
  )
  assert_true(lenient_hits.length() >= 1)
  assert_eq(lenient_hits[0].doc_id, "doc_moon")
}

///|
test "eval standalone NOT returns complement of matching documents" {
  let idx = build_sample_index()
  match @query.execute_query(idx, "NOT tier:core") {
    Ok(hits) => {
      assert_eq(hits.length(), 3)
      for h in hits {
        assert_true(h.doc_id != "doc_moon")
        assert_true(h.doc_id != "doc_zh")
      }
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "eval empty index and empty query return empty hits" {
  let empty_idx = @inverted.InvertedIndex::new()
  assert_eq(@query.execute_query(empty_idx, "moonbit"), Ok([]))
  let idx = build_sample_index()
  assert_eq(@query.execute_query(idx, "   "), Ok([]))
}

///|
test "lexer handles escaped quotes, backslashes, and full-width CJK spaces" {
  match @query.lex_query("中文\u{3000}AND\u{3000}\"a\\\\b\"") {
    Ok(toks) => {
      assert_eq(toks[0].kind, Word("中文"))
      assert_eq(toks[1].kind, And)
      assert_eq(toks[2].kind, Phrase("a\\b"))
      assert_eq(toks[3].kind, Eof)
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "lexer reports exact error offset for dangling escape and unexpected symbols" {
  match @query.lex_query("abc \"hi\\") {
    Err(e) => assert_true(e.position >= 4)
    Ok(_) => fail("expected Err")
  }
  match @query.lex_query("foo & bar") {
    Err(e) => assert_eq(e.position, 4)
    Ok(_) => fail("expected Err")
  }
  match @query.lex_query("foo | bar") {
    Err(e) => assert_eq(e.position, 4)
    Ok(_) => fail("expected Err")
  }
}

///|
test "parser handles double negation and unary plus" {
  match @query.parse_query("NOT NOT moonbit") {
    Ok(ast) =>
      assert_eq(ast, Not(Not(Term(field=None, text="moonbit", boost=1.0))))
    Err(_) => fail("expected Ok")
  }
  match @query.parse_query("+title:moonbit") {
    Ok(ast) =>
      assert_eq(ast, Term(field=Some("title"), text="moonbit", boost=1.0))
    Err(_) => fail("expected Ok")
  }
}

///|
test "parser clamps fuzzy edit distance to max 3 and supports bare tilde default" {
  match @query.parse_query("search~9") {
    Ok(ast) =>
      assert_eq(ast, Fuzzy(field=None, text="search", max_edits=3, boost=1.0))
    Err(_) => fail("expected Ok")
  }
  match
    @query.parse_query(
      "search~",
      options=@query.ParseOptions::new(default_fuzzy_edits=2),
    ) {
    Ok(ast) =>
      assert_eq(ast, Fuzzy(field=None, text="search", max_edits=2, boost=1.0))
    Err(_) => fail("expected Ok")
  }
}

///|
test "parser supports bare tilde phrase slop and rejects invalid slop" {
  match @query.parse_query("\"hybrid search\"~") {
    Ok(ast) =>
      assert_eq(
        ast,
        Phrase(field=None, text="hybrid search", slop=1, boost=1.0),
      )
    Err(_) => fail("expected Ok")
  }
  assert_true(@query.parse_query("\"hybrid search\"~xyz") is Err(_))
}

///|
test "parser supports nested parentheses and field-group overrides" {
  match @query.parse_query("body:(moonbit AND (title:search OR wasm))") {
    Ok(ast) =>
      assert_eq(
        ast,
        And(
          Term(field=Some("body"), text="moonbit", boost=1.0),
          Or(
            Term(field=Some("title"), text="search", boost=1.0),
            Term(field=Some("body"), text="wasm", boost=1.0),
          ),
        ),
      )
    Err(_) => fail("expected Ok")
  }
}

///|
test "to_dsl round-trip preserves AST semantics across complex queries" {
  let samples = [
    "title:moonbit AND NOT legacy", "(bm25 OR tfidf)^2.5 AND tag:rag", "\"search engine\"~2^1.5 OR retrival~1",
    "title:tok* AND (lang:en OR lang:zh)",
  ]
  for s in samples {
    match @query.parse_query(s) {
      Ok(ast1) => {
        let printed = ast1.to_dsl()
        match @query.parse_query(printed) {
          Ok(ast2) => assert_eq(ast1, ast2)
          Err(_) => fail("re-parsing formatted DSL failed: \{printed}")
        }
      }
      Err(_) => fail("initial parse failed: \{s}")
    }
  }
}

///|
test "eval double negation matches original positive set" {
  let idx = build_sample_index()
  match @query.execute_query(idx, "NOT NOT title:moonbit") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_moon")
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "eval field-scoped phrase, prefix, and fuzzy queries" {
  let idx = build_sample_index()
  // Phrase exists in body of doc_bm25, NOT in title
  match @query.execute_query(idx, "title:\"phrase slop\"") {
    Ok(hits) => assert_eq(hits.length(), 0)
    Err(_) => fail("expected Ok")
  }
  match @query.execute_query(idx, "body:\"phrase slop\"") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_bm25")
    }
    Err(_) => fail("expected Ok")
  }
  // Prefix on metadata field
  match @query.execute_query(idx, "tier:cor*") {
    Ok(hits) => assert_eq(hits.length(), 2)
    Err(_) => fail("expected Ok")
  }
  // Fuzzy restricted to title
  match @query.execute_query(idx, "title:bilingul~1") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_tok")
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "eval respects limit parameter and TfIdf scoring model" {
  let idx = build_sample_index()
  match @query.execute_query(idx, "*", limit=2) {
    Ok(hits) => assert_eq(hits.length(), 2)
    Err(_) => fail("expected Ok")
  }
  match
    @query.execute_query(
      idx,
      "moonbit OR search",
      model=@inverted.ScoringModel::TfIdf,
    ) {
    Ok(hits) => {
      assert_true(hits.length() >= 2)
      assert_true(hits[0].score > 0.0)
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "eval default AND mode requires all bare terms to match" {
  let idx = build_sample_index()
  let opts = @query.ParseOptions::new(default_op=And)
  match @query.execute_query(idx, "moonbit webassembly", options=opts) {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_moon")
    }
    Err(_) => fail("expected Ok")
  }
  match @query.execute_query(idx, "moonbit tantivy", options=opts) {
    Ok(hits) => assert_eq(hits.length(), 0)
    Err(_) => fail("expected Ok")
  }
}

///|
test "eval group boost scales nested clause scores" {
  let idx = build_sample_index()
  let base = match @query.execute_query(idx, "title:moonbit") {
    Ok(h) => h[0].score
    Err(_) => 0.0
  }
  let boosted = match @query.execute_query(idx, "(title:moonbit)^3.0") {
    Ok(h) => h[0].score
    Err(_) => 0.0
  }
  assert_true(boosted > base * 2.9 && boosted < base * 3.1)
}

///|
test "eval CJK phrase search via DSL" {
  let idx = build_sample_index()
  match @query.execute_query(idx, "\"中文分词\"") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_zh")
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "eval negated left-hand side of AND preserves positive score" {
  let idx = build_sample_index()
  let pos_only = match @query.execute_query(idx, "title:moonbit") {
    Ok(h) => h[0].score
    Err(_) => 0.0
  }
  match @query.execute_query(idx, "-legacy AND title:moonbit") {
    Ok(hits) => {
      assert_eq(hits.length(), 1)
      assert_eq(hits[0].doc_id, "doc_moon")
      assert_eq(hits[0].score, pos_only)
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "parser rejects invalid boost, missing paren, and trailing tokens" {
  assert_true(@query.parse_query("moonbit^") is Err(_))
  assert_true(@query.parse_query("moonbit^1.2.3") is Err(_))
  assert_true(@query.parse_query("title:(a OR b") is Err(_))
  assert_true(@query.parse_query("a AND") is Err(_))
  assert_true(@query.parse_query("OR a") is Err(_))
}

///|
test "extract_terms handles nested double negation and field prefixes" {
  match @query.parse_query("NOT (NOT moonbit) AND title:tok* AND -bad") {
    Ok(ast) => {
      let terms = ast.extract_terms()
      assert_true(terms.contains("moonbit"))
      assert_true(terms.contains("tok"))
      assert_false(terms.contains("bad"))
    }
    Err(_) => fail("expected Ok")
  }
}

///|
test "eval tag prefix and id prefix queries" {
  let idx = build_sample_index()
  match @query.execute_query(idx, "tag:moon*") {
    Ok(hits) => assert_eq(hits.length(), 2)
    Err(_) => fail("expected Ok")
  }
  match @query.execute_query(idx, "id:doc_*") {
    Ok(hits) => assert_eq(hits.length(), 5)
    Err(_) => fail("expected Ok")
  }
}
