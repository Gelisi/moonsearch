#!/usr/bin/env node
/**
 * MoonSearch MCP Server (Local Knowledge Base)
 *
 * Zero-dependency Model Context Protocol server exposing:
 *   - index_directory
 *   - search_hybrid_dsl
 *   - retrieve_rag_context_multi_query
 *
 * Uses the prebuilt MoonSearch ES module bundle through the npm package entry.
 */

import { createHash } from "node:crypto";
import fs from "node:fs";
import path from "node:path";
import readline from "node:readline";
import * as ms from "@gelisi/moonsearch";

const SERVER_INFO = {
  name: "moonsearch-mcp",
  version: "1.2.0",
};

const TEXT_EXTENSIONS = new Set([
  ".md",
  ".mdx",
  ".markdown",
  ".txt",
  ".rst",
  ".adoc",
]);

const SKIP_DIRS = new Set([
  ".git",
  ".hg",
  ".svn",
  "node_modules",
  "dist",
  "build",
  "_build",
  "target",
  ".next",
  ".cache",
]);

const MAX_FILE_BYTES = 1024 * 1024;
const MAX_FILES = 500;
// Each canonical root owns its document IDs and the fingerprints of its files.
const roots = new Map();

const TOOLS = [
  {
    name: "index_directory",
    description:
      "Recursively index Markdown/text files from a local directory into MoonSearch (BM25F inverted index + HNSW vectors) with heading-aware Markdown chunking.",
    inputSchema: {
      type: "object",
      properties: {
        path: {
          type: "string",
          description: "Absolute or relative local directory path to index.",
        },
        tags: {
          type: "array",
          items: { type: "string" },
          description: "Optional tags attached to every indexed chunk.",
        },
        reset: {
          type: "boolean",
          description:
            "Reset all roots before indexing (default true). Set false to sync this directory, including deletions after a complete scan, and keep other roots.",
        },
      },
      required: ["path"],
    },
  },
  {
    name: "search_hybrid_dsl",
    description:
      "Search the indexed knowledge base with MoonSearch's strict Hybrid Query DSL (boolean AND/OR/NOT, field selectors, ranges, phrases, wildcards, fuzzy, and semantic vector fusion).",
    inputSchema: {
      type: "object",
      properties: {
        query: {
          type: "string",
          description:
            "Query DSL expression, e.g. 'title:wasm AND (hybrid OR 向量) AND -deprecated'.",
        },
        limit: { type: "number", description: "Maximum hits (default 8)." },
        lang: { type: "string", description: "Optional lang metadata filter." },
        tier: { type: "string", description: "Optional tier metadata filter." },
      },
      required: ["query"],
    },
  },
  {
    name: "retrieve_rag_context_multi_query",
    description:
      "Fan out multiple query rewrites (EN/ZH translations, HyDE paraphrases), fuse with N-way RRF + MMR, and assemble a budget-constrained cited LLM RAG context window.",
    inputSchema: {
      type: "object",
      properties: {
        queries: {
          type: "array",
          items: { type: "string" },
          description: "Query rewrite variants to fuse.",
        },
        limit: { type: "number", description: "Maximum chunks (default 6)." },
        max_chars: {
          type: "number",
          description: "Character budget for the assembled context (default 1600).",
        },
        diverse_sources: {
          type: "boolean",
          default: false,
          description: "Prefer one chunk per source file before selecting more chunks from the same file.",
        },
      },
      required: ["queries"],
    },
  },
];

function jsonSafeParse(text, fallback = null) {
  try {
    return JSON.parse(text);
  } catch {
    return fallback;
  }
}

function walkFiles(rootDir) {
  const scan = { files: [], truncated: false, errors: 0 };
  const visit = (dir) => {
    let entries;
    try {
      entries = fs.readdirSync(dir, { withFileTypes: true });
    } catch (err) {
      if (dir === rootDir) throw err;
      scan.errors++;
      return;
    }
    entries.sort((a, b) => a.name.localeCompare(b.name));
    for (const entry of entries) {
      if (scan.truncated) break;
      if (entry.name.startsWith(".") && entry.isDirectory()) continue;
      if (SKIP_DIRS.has(entry.name) && entry.isDirectory()) continue;
      const full = path.join(dir, entry.name);
      if (entry.isDirectory()) {
        visit(full);
      } else if (entry.isFile()) {
        const ext = path.extname(entry.name).toLowerCase();
        if (!TEXT_EXTENSIONS.has(ext)) continue;
        try {
          const stat = fs.statSync(full);
          if (stat.size === 0 || stat.size > MAX_FILE_BYTES) continue;
        } catch {
          scan.errors++;
          continue;
        }
        // A scan with exactly MAX_FILES eligible files is still complete.
        if (scan.files.length === MAX_FILES) {
          scan.truncated = true;
          break;
        }
        scan.files.push(full);
      }
    }
  };
  visit(rootDir);
  return scan;
}

function handleIndexDirectory(args) {
  const dirPath = String(args.path || "").trim();
  if (!dirPath) throw new Error("path is required");
  let resolved;
  try {
    resolved = fs.realpathSync(dirPath);
  } catch (err) {
    throw new Error(`cannot access path: ${err.message}`);
  }
  if (!fs.statSync(resolved).isDirectory()) {
    throw new Error(`not a directory: ${resolved}`);
  }
  const reset = args.reset !== false;
  const tags = Array.isArray(args.tags)
    ? args.tags.map(String).filter(Boolean)
    : [];
  const scan = walkFiles(resolved);
  if (reset) {
    ms.ms_reset();
    roots.clear();
  }
  if (!roots.has(resolved)) {
    // Hidden directories are excluded by walkFiles, so no relative ID from
    // the first root can overlap this namespace.
    const prefix = roots.size === 0 ? "" : `.moonsearch/${roots.size + 1}/`;
    roots.set(resolved, { prefix, files: new Map() });
  }
  const { prefix, files } = roots.get(resolved);
  const missing = new Set(files.keys());
  const tagCsv = tags.join(",");
  let chunks = 0;
  let added = 0;
  let updated = 0;
  let unchanged = 0;
  let removed = 0;
  for (const file of scan.files) {
    let content;
    try {
      content = fs.readFileSync(file);
    } catch {
      scan.errors++;
      continue;
    }
    const rel = path.relative(resolved, file).split(path.sep).join("/");
    missing.delete(rel);
    const previous = files.get(rel);
    const digest = createHash("sha256").update(content).digest("hex");
    if (previous?.digest === digest && previous.tagCsv === tagCsv) {
      unchanged++;
      continue;
    }
    chunks += ms.ms_index_markdown(
      prefix + rel,
      content.toString("utf8"),
      tagCsv,
    );
    files.set(rel, { digest, tagCsv });
    if (previous) updated++;
    else added++;
  }
  // Absence is evidence of deletion only after a complete traversal.
  const complete = !scan.truncated && scan.errors === 0;
  if (complete) {
    for (const rel of missing) {
      ms.ms_remove_markdown(prefix + rel);
      files.delete(rel);
      removed++;
    }
  }
  const stats = jsonSafeParse(ms.ms_stats_json(), {});
  return JSON.stringify(
    {
      root: resolved,
      id_prefix: prefix,
      indexed_files: added + updated,
      added_files: added,
      updated_files: updated,
      unchanged_files: unchanged,
      removed_files: removed,
      chunks,
      scan_complete: complete,
      truncated_at_limit: scan.truncated,
      read_errors: scan.errors,
      stats,
    },
    null,
    2,
  );
}

function handleSearchHybridDsl(args) {
  const query = String(args.query || "").trim();
  if (!query) throw new Error("query is required");
  const limit = Math.max(1, Math.min(50, Number(args.limit) || 8));
  const lang = String(args.lang || "");
  const tier = String(args.tier || "");
  const raw = ms.ms_search_json(
    query,
    "hybrid_dsl",
    limit,
    lang,
    tier,
    100,
  );
  const parsed = jsonSafeParse(raw, null);
  if (!parsed) throw new Error("search returned invalid JSON");
  if (parsed.error) throw new Error(parsed.error);
  return JSON.stringify(parsed, null, 2);
}

function handleRetrieveRagMultiQuery(args) {
  const queries = Array.isArray(args.queries)
    ? args.queries.map((q) => String(q).trim()).filter(Boolean)
    : [];
  if (queries.length === 0) throw new Error("queries must be a non-empty array");
  const { diverse_sources: diverseSources = false } = args;
  if (typeof diverseSources !== "boolean") {
    throw new Error("diverse_sources must be a boolean");
  }
  const limit = Math.max(1, Math.min(20, Number(args.limit) || 6));
  const maxChars = Math.max(
    200,
    Math.min(12000, Number(args.max_chars) || 1600),
  );
  const retrieve = diverseSources
    ? ms.ms_retrieve_rag_multi_query_diverse_json
    : ms.ms_retrieve_rag_multi_query_json;
  const raw = retrieve(
    queries.join("\n"),
    limit,
    "",
    "",
    70,
    true,
    maxChars,
  );
  const parsed = jsonSafeParse(raw, null);
  if (!parsed) throw new Error("RAG assembly returned invalid JSON");
  if (parsed.error) throw new Error(parsed.error);
  return JSON.stringify(parsed, null, 2);
}

function callTool(name, args) {
  switch (name) {
    case "index_directory":
      return handleIndexDirectory(args || {});
    case "search_hybrid_dsl":
      return handleSearchHybridDsl(args || {});
    case "retrieve_rag_context_multi_query":
      return handleRetrieveRagMultiQuery(args || {});
    default:
      throw new Error(`unknown tool: ${name}`);
  }
}

function send(message) {
  process.stdout.write(JSON.stringify(message) + "\n");
}

function respond(id, result) {
  send({ jsonrpc: "2.0", id, result });
}

function respondError(id, code, message) {
  send({ jsonrpc: "2.0", id, error: { code, message } });
}

function handleRequest(req) {
  const isNotification = req.id === undefined || req.id === null;
  const method = req.method;
  if (method === "notifications/initialized") return;
  if (method === "ping") {
    if (!isNotification) respond(req.id, {});
    return;
  }
  if (method === "initialize") {
    const protocolVersion =
      (req.params && req.params.protocolVersion) || "2024-11-05";
    respond(req.id, {
      protocolVersion,
      capabilities: { tools: { listChanged: false } },
      serverInfo: SERVER_INFO,
    });
    return;
  }
  if (method === "tools/list") {
    respond(req.id, { tools: TOOLS });
    return;
  }
  if (method === "tools/call") {
    const params = req.params || {};
    const name = params.name;
    try {
      const text = callTool(name, params.arguments || {});
      respond(req.id, {
        content: [{ type: "text", text }],
        isError: false,
      });
    } catch (err) {
      respond(req.id, {
        content: [{ type: "text", text: `Error: ${err.message || err}` }],
        isError: true,
      });
    }
    return;
  }
  if (!isNotification) {
    respondError(req.id, -32601, `Method not found: ${method}`);
  }
}

const rl = readline.createInterface({
  input: process.stdin,
  crlfDelay: Infinity,
});

rl.on("line", (line) => {
  const trimmed = line.trim();
  if (!trimmed) return;
  let req;
  try {
    req = JSON.parse(trimmed);
  } catch (err) {
    send({
      jsonrpc: "2.0",
      id: null,
      error: { code: -32700, message: `Parse error: ${err.message}` },
    });
    return;
  }
  if (Array.isArray(req)) {
    for (const item of req) handleRequest(item);
  } else {
    handleRequest(req);
  }
});

rl.on("close", () => {
  process.exit(0);
});
