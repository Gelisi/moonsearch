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

import fs from "node:fs";
import path from "node:path";
import readline from "node:readline";
import * as ms from "@gelisi/moonsearch";

const SERVER_INFO = {
  name: "moonsearch-mcp",
  version: "1.0.0",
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
            "Reset the in-memory engine before indexing (default true).",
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
  const out = [];
  const visit = (dir) => {
    if (out.length >= MAX_FILES) return;
    let entries;
    try {
      entries = fs.readdirSync(dir, { withFileTypes: true });
    } catch {
      return;
    }
    entries.sort((a, b) => a.name.localeCompare(b.name));
    for (const entry of entries) {
      if (out.length >= MAX_FILES) break;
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
          continue;
        }
        out.push(full);
      }
    }
  };
  visit(rootDir);
  return out;
}

function handleIndexDirectory(args) {
  const dirPath = String(args.path || "").trim();
  if (!dirPath) throw new Error("path is required");
  const resolved = path.resolve(dirPath);
  let stat;
  try {
    stat = fs.statSync(resolved);
  } catch (err) {
    throw new Error(`cannot access path: ${err.message}`);
  }
  if (!stat.isDirectory()) {
    throw new Error(`not a directory: ${resolved}`);
  }
  const reset = args.reset !== false;
  const tags = Array.isArray(args.tags)
    ? args.tags.map(String).filter(Boolean)
    : [];
  if (reset) {
    ms.ms_reset();
  }
  const files = walkFiles(resolved);
  const tagCsv = tags.join(",");
  let chunks = 0;
  let indexedFiles = 0;
  for (const file of files) {
    let content;
    try {
      content = fs.readFileSync(file, "utf8");
    } catch {
      continue;
    }
    const rel = path.relative(resolved, file).split(path.sep).join("/");
    const result = jsonSafeParse(
      ms.ms_add_markdown(rel, content, tagCsv),
      null,
    );
    if (result && typeof result.chunks === "number") {
      chunks += result.chunks;
      indexedFiles += 1;
    }
  }
  const stats = jsonSafeParse(ms.ms_stats_json(), {});
  return JSON.stringify(
    {
      root: resolved,
      indexed_files: indexedFiles,
      chunks,
      truncated_at_limit: files.length >= MAX_FILES,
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
  const limit = Math.max(1, Math.min(20, Number(args.limit) || 6));
  const maxChars = Math.max(
    200,
    Math.min(12000, Number(args.max_chars) || 1600),
  );
  const raw = ms.ms_retrieve_rag_multi_query_json(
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
