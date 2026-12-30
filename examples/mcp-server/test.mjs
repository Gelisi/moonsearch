#!/usr/bin/env node
/**
 * Smoke test for the MoonSearch MCP Server.
 *
 * Spawns examples/mcp-server/server.mjs, sends JSON-RPC initialize / tools/list /
 * tools/call messages over stdio, and asserts the responses.
 *
 * Run from the repository root:
 *   node examples/mcp-server/test.mjs
 */

import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const serverPath = path.join(here, "server.mjs");

const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), "moonsearch-mcp-test-"));
fs.writeFileSync(
  path.join(tmpDir, "snapshots.md"),
  "# Delta Snapshots\n\nMSCH v3 delta frames persist incremental writes with CRC32 checksums.\n",
);
fs.writeFileSync(
  path.join(tmpDir, "hybrid.md"),
  "# 混合检索\n\nBM25F 倒排索引与 HNSW 向量召回通过 RRF 融合排序。\n",
);

const child = spawn(process.execPath, [serverPath], {
  stdio: ["pipe", "pipe", "pipe"],
  cwd: path.resolve(here, "../.."),
});

let buffer = "";
const waiters = new Map();
let stderr = "";

child.stderr.on("data", (chunk) => {
  stderr += chunk.toString();
});

child.stdout.on("data", (chunk) => {
  buffer += chunk.toString();
  let idx;
  while ((idx = buffer.indexOf("\n")) >= 0) {
    const line = buffer.slice(0, idx).trim();
    buffer = buffer.slice(idx + 1);
    if (!line) continue;
    const msg = JSON.parse(line);
    if (msg.id !== undefined && waiters.has(msg.id)) {
      const resolve = waiters.get(msg.id);
      waiters.delete(msg.id);
      resolve(msg);
    }
  }
});

let nextId = 1;
function request(method, params) {
  const id = nextId++;
  const promise = new Promise((resolve, reject) => {
    const timer = setTimeout(() => {
      waiters.delete(id);
      reject(new Error(`timeout waiting for ${method}; stderr=${stderr}`));
    }, 15000);
    waiters.set(id, (msg) => {
      clearTimeout(timer);
      resolve(msg);
    });
  });
  child.stdin.write(
    JSON.stringify({ jsonrpc: "2.0", id, method, params }) + "\n",
  );
  return promise;
}

function notify(method, params) {
  child.stdin.write(
    JSON.stringify({ jsonrpc: "2.0", method, params }) + "\n",
  );
}

function parseToolText(response) {
  assert.equal(response.result.isError, false, JSON.stringify(response));
  assert.equal(response.result.content[0].type, "text");
  return JSON.parse(response.result.content[0].text);
}

async function syncDirectory(dir, tags = ["mcp-test"]) {
  return parseToolText(
    await request("tools/call", {
      name: "index_directory",
      arguments: { path: dir, tags, reset: false },
    }),
  );
}

async function searchIds(query) {
  const result = parseToolText(
    await request("tools/call", {
      name: "search_hybrid_dsl",
      arguments: { query },
    }),
  );
  return result.hits.map((hit) => hit.doc_id).sort();
}

try {
  const init = await request("initialize", {
    protocolVersion: "2024-11-05",
    capabilities: {},
    clientInfo: { name: "mcp-test", version: "1.0.0" },
  });
  assert.equal(init.result.protocolVersion, "2024-11-05");
  assert.equal(init.result.serverInfo.name, "moonsearch-mcp");
  assert.ok(init.result.capabilities.tools);
  notify("notifications/initialized", {});

  const list = await request("tools/list", {});
  const names = list.result.tools.map((t) => t.name).sort();
  assert.deepEqual(names, [
    "index_directory",
    "retrieve_rag_context_multi_query",
    "search_hybrid_dsl",
  ]);
  const ragTool = list.result.tools.find(
    (tool) => tool.name === "retrieve_rag_context_multi_query",
  );
  const diverseOption = ragTool.inputSchema.properties.diverse_sources;
  assert.equal(diverseOption.type, "boolean");
  assert.equal(diverseOption.default, false);

  const idx = parseToolText(
    await request("tools/call", {
      name: "index_directory",
      arguments: { path: tmpDir, tags: ["mcp-test"] },
    }),
  );
  assert.equal(idx.indexed_files, 2);
  assert.equal(idx.added_files, 2);
  assert.equal(idx.id_prefix, "");
  assert.ok(idx.chunks >= 2);
  assert.equal(idx.stats.doc_count, idx.chunks);

  const search = parseToolText(
    await request("tools/call", {
      name: "search_hybrid_dsl",
      arguments: { query: "delta snapshots CRC32", limit: 3 },
    }),
  );
  assert.equal(search.error, "");
  assert.ok(search.hits.length >= 1);
  assert.ok(search.hits.some((h) => h.doc_id.startsWith("snapshots.md#")));

  const rag = parseToolText(
    await request("tools/call", {
      name: "retrieve_rag_context_multi_query",
      arguments: {
        queries: ["delta snapshot CRC32", "增量 Delta 帧"],
        limit: 3,
        max_chars: 900,
      },
    }),
  );
  assert.ok(rag.citations.length >= 1);
  assert.ok(rag.prompt_text.includes("[1]"));

  const repeated = await syncDirectory(tmpDir);
  assert.equal(repeated.unchanged_files, 2);
  assert.equal(repeated.indexed_files, 0);
  assert.equal(repeated.chunks, 0);
  assert.deepEqual(repeated.stats, idx.stats);

  const article = path.join(tmpDir, "snapshots.md");
  const fixedTime = new Date("2020-01-01T00:00:00Z");
  fs.writeFileSync(article, "# Alpha\nFreshwater\n\n## Beta\nObsolete\n");
  fs.utimesSync(article, fixedTime, fixedTime);
  const edited = await syncDirectory(tmpDir);
  assert.equal(edited.updated_files, 1);
  assert.equal(edited.unchanged_files, 1);
  assert.equal(edited.chunks, 2);
  assert.deepEqual(await searchIds("obsolete"), ["snapshots.md#1"]);
  assert.deepEqual(await searchIds("CRC32"), []);

  // A different file with identical size and modification time must be reindexed.
  fs.writeFileSync(article, "# Alpha\nFreshwater\n\n## Beta\nSeawater\n");
  fs.utimesSync(article, fixedTime, fixedTime);
  assert.equal((await syncDirectory(tmpDir)).updated_files, 1);
  assert.deepEqual(await searchIds("obsolete"), []);
  assert.deepEqual(await searchIds("seawater"), ["snapshots.md#1"]);

  fs.writeFileSync(article, "# Alpha\nFreshwater\n");
  const shortened = await syncDirectory(tmpDir);
  assert.equal(shortened.chunks, 1);
  assert.equal(shortened.stats.doc_count, idx.stats.doc_count);
  assert.equal(shortened.stats.vector_count, idx.stats.vector_count);
  assert.deepEqual(await searchIds("seawater"), []);

  const retagged = await syncDirectory(tmpDir, ["revised"]);
  assert.equal(retagged.updated_files, 2);
  assert.deepEqual(await searchIds("tag:revised AND freshwater"), [
    "snapshots.md#0",
  ]);

  // A hidden subdirectory can be indexed separately without being walked
  // as part of the first root. Both contain a snapshots.md.
  const other = path.join(tmpDir, ".other");
  fs.mkdirSync(other);
  fs.writeFileSync(path.join(other, "snapshots.md"), "# Ocean\nSaltwater\n");
  const second = await syncDirectory(other);
  assert.equal(second.added_files, 1);
  assert.ok(second.id_prefix);
  const otherId = second.id_prefix + "snapshots.md#0";
  assert.deepEqual(await searchIds("freshwater"), ["snapshots.md#0"]);
  assert.deepEqual(await searchIds("saltwater"), [otherId]);

  fs.unlinkSync(article);
  fs.truncateSync(path.join(tmpDir, "hybrid.md"));
  const pruned = await syncDirectory(tmpDir, ["revised"]);
  assert.equal(pruned.removed_files, 2);
  assert.equal(pruned.stats.doc_count, 1);
  assert.equal(pruned.stats.vector_count, 1);
  assert.deepEqual(await searchIds("freshwater"), []);
  assert.deepEqual(await searchIds("saltwater"), [otherId]);
  assert.equal((await syncDirectory(other)).unchanged_files, 1);

  // Whitespace-only files count towards the traversal limit without adding
  // hundreds of chunks to the in-memory engine.
  fs.unlinkSync(path.join(other, "snapshots.md"));
  for (let i = 0; i <= 500; i++) {
    fs.writeFileSync(path.join(other, `${i}.txt`), " ");
  }
  const partial = await syncDirectory(other);
  assert.equal(partial.truncated_at_limit, true);
  assert.equal(partial.scan_complete, false);
  assert.equal(partial.removed_files, 0);
  assert.deepEqual(await searchIds("saltwater"), [otherId]);
  fs.unlinkSync(path.join(other, "99.txt"));
  const complete = await syncDirectory(other);
  assert.equal(complete.truncated_at_limit, false);
  assert.equal(complete.scan_complete, true);
  assert.deepEqual(await searchIds("saltwater"), []);

  fs.writeFileSync(article, "# Return\nFreshwater\n");
  assert.equal((await syncDirectory(tmpDir)).added_files, 1);
  fs.writeFileSync(path.join(other, "0.txt"), "Saltwater");
  assert.equal((await syncDirectory(other)).updated_files, 1);
  assert.equal((await searchIds("saltwater")).length, 1);
  const reset = parseToolText(
    await request("tools/call", {
      name: "index_directory",
      arguments: { path: tmpDir },
    }),
  );
  assert.equal(reset.added_files, 1);
  assert.equal(reset.id_prefix, "");
  assert.deepEqual(await searchIds("freshwater"), ["snapshots.md#0"]);
  assert.deepEqual(await searchIds("saltwater"), []);

  // Two files with the same relative path in separate roots are distinct sources.
  fs.writeFileSync(article, "# Freshwater\nOrchard\n## Seawater\nGeology\n");
  await syncDirectory(tmpDir);
  const marine = path.join(tmpDir, ".marine");
  fs.mkdirSync(marine);
  fs.writeFileSync(
    path.join(marine, "snapshots.md"),
    "# Ocean\nSaltwater freshwater flora\n",
  );
  const marineSource = (await syncDirectory(marine)).id_prefix + "snapshots.md";
  const retrieve = (options = {}) =>
    request("tools/call", {
      name: ragTool.name,
      arguments: {
        queries: ["freshwater orchard", "seawater geology"],
        limit: 3,
        max_chars: 200,
        ...options,
      },
    });
  const sources = (ctx) => ctx.citations.map((c) => c.parent_doc);
  const grouped = parseToolText(await retrieve());
  assert.deepEqual(sources(grouped), [
    "snapshots.md",
    "snapshots.md",
    marineSource,
  ]);
  assert.deepEqual(
    parseToolText(await retrieve({ diverse_sources: false })),
    grouped,
  );
  const invalid = await retrieve({ diverse_sources: "false" });
  assert.equal(invalid.result.isError, true);
  assert.match(
    invalid.result.content[0].text,
    /diverse_sources must be a boolean/,
  );
  const diverse = parseToolText(await retrieve({ diverse_sources: true }));
  assert.deepEqual(sources(diverse), [
    "snapshots.md",
    marineSource,
    "snapshots.md",
  ]);
  assert.ok(diverse.total_chars <= 200);
  assert.equal(diverse.total_chars, Array.from(diverse.prompt_text).length);

  const bad = await request("tools/call", {
    name: "search_hybrid_dsl",
    arguments: { query: "(unclosed quote" },
  });
  assert.equal(bad.result.isError, true);

  const unknown = await request("tools/call", {
    name: "nope",
    arguments: {},
  });
  assert.equal(unknown.result.isError, true);

  console.log("MCP server smoke tests passed");
} finally {
  child.stdin.end();
  child.kill();
  fs.rmSync(tmpDir, { recursive: true, force: true });
}
