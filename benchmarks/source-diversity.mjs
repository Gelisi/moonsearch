// Controlled source coverage check. Disable MMR to isolate source selection.
import assert from "node:assert/strict";
import * as ms from "../demo/moonsearch_web.js";

ms.ms_reset();
const chapters = Array.from(
  { length: 6 },
  (_, i) => "# Atlas " + i + "\nAtlas atlas atlas atlas.",
);
assert.equal(ms.ms_index_markdown("manual.md", chapters.join("\n\n"), ""), 6);
assert.equal(ms.ms_index_markdown("survey.md", "# Survey\nAtlas field notes from the shoreline.", ""), 1);
assert.equal(ms.ms_index_markdown("map.md", "# Map\nAn atlas of the islands.", ""), 1);

const limit = 3;
const budget = 300;
function run(retrieve, query) {
  const ctx = JSON.parse(retrieve(query, limit, "", "", 100, false, budget));
  assert.equal(ctx.citations.length, limit);
  assert.equal(Array.from(ctx.prompt_text).length, ctx.total_chars);
  assert.ok(ctx.total_chars <= budget);
  return ctx.citations.map(c => c.parent_doc);
}
for (const [query, grouped, diverse] of [
  ["atlas", ms.ms_retrieve_rag_context_json, ms.ms_retrieve_rag_context_diverse_json],
  ["atlas\nAtlas", ms.ms_retrieve_rag_multi_query_json, ms.ms_retrieve_rag_multi_query_diverse_json],
]) {
  const before = run(grouped, query);
  const after = run(diverse, query);
  assert.deepEqual(before, ["manual.md", "manual.md", "manual.md"]);
  assert.equal(after[0], "manual.md");
  assert.deepEqual(new Set(after), new Set(["manual.md", "survey.md", "map.md"]));
  console.log(JSON.stringify({ query, limit, budget, before, after }));
}

// Adding unrelated material must not cause vector-only outsiders below
// the top six to take slots away from the three relevant documents.
ms.ms_add_document("noise", "Storage", "Binary compression notes.", "", "", "");
for (const retrieve of [ms.ms_retrieve_rag_context_diverse_json, ms.ms_retrieve_rag_multi_query_diverse_json]) {
  const ctx = JSON.parse(retrieve("atlas", 6, "", "", 100, false, 900));
  assert.equal(ctx.citations.length, 6);
  assert.deepEqual(new Set(ctx.citations.map(c => c.parent_doc)), new Set(["manual.md", "map.md", "survey.md"]));
}
