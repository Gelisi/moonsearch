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

  const idx = parseToolText(
    await request("tools/call", {
      name: "index_directory",
      arguments: { path: tmpDir, tags: ["mcp-test"] },
    }),
  );
  assert.equal(idx.indexed_files, 2);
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
