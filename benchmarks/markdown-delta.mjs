// Deterministic size comparison and replay test, using the shipped JS API.
import assert from "node:assert/strict";
import * as ms from "../demo/moonsearch_web.js";

const sections = Array.from(
  { length: 100 },
  (_, i) => "# Section " + i + "\nMoonSearch 知识库 guide for document " + i + ".",
);
const index = () => JSON.parse(ms.ms_update_markdown_delta_json(
  "manual", sections.join("\n"), "docs",
));
const apply = frame => JSON.parse(ms.ms_apply_delta_b64(frame));
const size = base64 => Buffer.byteLength(base64, "base64");

ms.ms_reset();
assert.equal(ms.ms_index_markdown("manual", sections.join("\n"), "docs"), 100);
const base = ms.ms_export_snapshot_b64();
sections[42] = "# Section 42\nUpdated quasar observations. 新版星表。";
const change = index();
assert.equal(change.ok, true);
assert.deepEqual(
  [change.added, change.updated, change.unchanged, change.removed],
  [0, 1, 99, 0],
);
const updated = ms.ms_export_corpus_json();
sections.pop();
const deletion = index();
assert.equal(deletion.removed, 1);
const final = ms.ms_export_corpus_json();
const full = ms.ms_export_snapshot_b64();

assert.equal(JSON.parse(ms.ms_import_snapshot_b64(base)).ok, true);
assert.equal(apply(deletion.delta).ok, false);
assert.equal(apply(change.delta).upserted, 1);
assert.equal(ms.ms_export_corpus_json(), updated);
assert.equal(apply(change.delta).ok, false);
assert.equal(apply(deletion.delta).deleted, 1);
assert.equal(ms.ms_export_corpus_json(), final);
const hits = JSON.parse(ms.ms_search_json("quasar", "hybrid_dsl", 10, "", "", 100));
assert.deepEqual(hits.hits.map(h => h.doc_id), ["manual#42"]);
assert.equal(JSON.parse(ms.ms_stats_json()).vector_count, 99);

const bytes = size(change.delta) + size(deletion.delta);
assert.ok(bytes < size(full));
console.log(JSON.stringify({
  base_bytes: size(base),
  edit_bytes: size(change.delta),
  delete_bytes: size(deletion.delta),
  full_after_bytes: size(full),
  saved_percent: Number((100 * (1 - bytes / size(full))).toFixed(2)),
  replay_matches: true,
}, null, 2));
