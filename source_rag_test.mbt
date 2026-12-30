///|
fn source_fixture() -> @moonsearch.SearchEngine {
  let engine = @moonsearch.SearchEngine::new()
  let _ = engine.add_markdown(
    "manual",
    "# Atlas 1\nAtlas atlas atlas atlas.\n# Atlas 2\nAtlas atlas atlas atlas.\n# Atlas 3\nAtlas atlas atlas atlas.",
    tags=["docs"],
  )
  engine.add_document("map", "Map", "An atlas of the islands.", tags=["docs"])
  engine
}

///|
test "single and multi-query RAG look beyond the requested limit for another source" {
  let engine = source_fixture()
  let baseline = engine.retrieve_rag_context("atlas", limit=2, mmr_lambda=None)
  assert_eq(baseline.citations.map(c => c.parent_doc), ["manual", "manual"])
  assert_eq(
    baseline,
    engine.retrieve_rag_context(
      "atlas",
      limit=2,
      mmr_lambda=None,
      diverse_sources=false,
    ),
  )
  let ctx = engine.retrieve_rag_context(
    "atlas",
    limit=2,
    mmr_lambda=None,
    diverse_sources=true,
  )
  assert_eq(ctx.citations.map(c => c.parent_doc), ["manual", "map"])
  assert_eq(
    ctx,
    engine.retrieve_rag_context(
      "atlas",
      limit=2,
      mmr_lambda=None,
      diverse_sources=true,
    ),
  )
  let multi = engine.retrieve_rag_context_multi_query(
    ["atlas", "atlas"],
    limit=2,
    mmr_lambda=None,
    diverse_sources=true,
  )
  assert_eq(multi.citations.map(c => c.parent_doc), ["manual", "map"])
  let short = engine.retrieve_rag_context(
    "atlas",
    limit=3,
    diverse_sources=true,
    context_config=@hybrid.RagContextConfig::new(max_chunks=1),
  )
  assert_eq(short.citations.length(), 1)
  assert_eq(
    engine.retrieve_rag_context("atlas", limit=0, diverse_sources=true).citations,
    [],
  )
  assert_eq(
    engine.retrieve_rag_context_multi_query([], diverse_sources=true).citations,
    [],
  )
}

///|
test "source diversity preserves strict DSL constraints, parse errors and tags" {
  let engine = source_fixture()
  engine.add_document("private", "Atlas", "Atlas atlas atlas.", tags=["private"])
  engine.add_document("noise", "Oceans", "Remote coastlines.", tags=["docs"])
  let filter = Some(@hybrid.Filter::ContainsTag("docs"))
  let ctx = engine
    .retrieve_rag_context_dsl(
      "atlas",
      filter~,
      strict_dsl=true,
      limit=4,
      diverse_sources=true,
      mmr_lambda=None,
    )
    .unwrap()
  assert_eq(ctx.citations.map(c => c.parent_doc), [
    "manual", "map", "manual", "manual",
  ])
  assert_true(
    engine.retrieve_rag_context_dsl("(atlas", diverse_sources=true) is Err(_),
  )
  for
    result in [
      engine.retrieve_rag_context("atlas", filter~, diverse_sources=true),
      engine.retrieve_rag_context_multi_query(
        ["atlas", "map"],
        filter~,
        diverse_sources=true,
      ),
    ] {
    assert_true(result.citations.length() >= 2)
    for citation in result.citations {
      assert_false(citation.doc_id == "private")
    }
  }
}

///|
test "source rounds follow updates and snapshot restore without stale citations" {
  let engine = source_fixture()
  let restored = @moonsearch.SearchEngine::from_snapshot_bytes(
    engine.to_snapshot_bytes(),
  ).unwrap()
  let before = restored.retrieve_rag_context("atlas", diverse_sources=true)
  assert_eq(before, engine.retrieve_rag_context("atlas", diverse_sources=true))
  let _ = restored.remove_markdown("manual")
  let after = restored.retrieve_rag_context("atlas", diverse_sources=true)
  assert_eq(after.citations.map(c => c.parent_doc), ["map"])
}

///|
test "expanded pools do not promote weak vector-only neighbours for source diversity" {
  let engine = @moonsearch.SearchEngine::new()
  let _ = engine.add_markdown(
    "manual", "# Atlas\nAtlas atlas atlas.\n# Atlas 2\nAtlas atlas atlas.",
  )
  engine.add_document("noise", "Backup", "Data compression notes.")
  for
    ctx in [
      engine.retrieve_rag_context(
        "atlas",
        limit=2,
        mmr_lambda=None,
        diverse_sources=true,
      ),
      engine
      .retrieve_rag_context_dsl(
        "atlas",
        limit=2,
        mmr_lambda=None,
        diverse_sources=true,
      )
      .unwrap(),
      engine.retrieve_rag_context_multi_query(
        ["atlas", "Atlas"],
        limit=2,
        mmr_lambda=None,
        diverse_sources=true,
      ),
    ] {
    assert_eq(ctx.citations.map(c => c.parent_doc), ["manual", "manual"])
  }
  let semantic = engine.retrieve_rag_context(
    "nebula",
    limit=1,
    diverse_sources=true,
  )
  assert_eq(semantic.citations.length(), 1)
}
