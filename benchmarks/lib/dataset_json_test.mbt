///|
test "dataset_json serializes all docs and graded queries as valid JSON" {
  let text = @lib.dataset_json()
  let json = @json.parse(text) catch {
    _ => fail("dataset_json is not valid JSON")
  }
  match json {
    { "docs": Array(docs), "queries": Array(queries), .. } => {
      assert_eq(docs.length(), 12)
      assert_eq(queries.length(), 10)
      match docs[0] {
        { "id": String(id), "title": String(_), "body": String(_), .. } =>
          assert_eq(id, "msch-snapshot")
        _ => fail("unexpected doc shape in dataset JSON")
      }
      match queries[0] {
        {
          "id": String(id),
          "query": String(q),
          "relevance": { "msch-snapshot": Number(score, ..), .. },
          ..
        } => {
          assert_eq(id, "q1")
          assert_true(q.contains("Delta"))
          assert_true(score.to_int() == 3)
        }
        _ => fail("unexpected query shape in dataset JSON")
      }
      // Ensure no CJK escaping/corruption occurred
      assert_true(text.contains("混合检索"))
    }
    _ => fail("dataset_json top-level shape invalid")
  }
}
