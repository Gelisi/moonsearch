#!/usr/bin/env node
/**
 * Cross-engine retrieval benchmark for MoonSearch vs MiniSearch / Orama /
 * FlexSearch / Lunr on the deterministic `zh_tech_12` dataset.
 *
 * Usage (from repository root):
 *   moon run benchmarks/export-dataset --target wasm > benchmarks/dataset.json
 *   cd benchmarks && npm install      # optional: install competitor packages
 *   node compare.mjs                  # full comparison (missing deps show n/a)
 *   node compare.mjs --self-test      # MoonSearch-only contract check (no deps)
 */

import fs from "node:fs";
import path from "node:path";
import zlib from "node:zlib";
import { fileURLToPath } from "node:url";
import { performance } from "node:perf_hooks";
import * as ms from "../demo/moonsearch_web.js";

const HERE = path.dirname(fileURLToPath(import.meta.url));
const DATASET_PATH = path.join(HERE, "dataset.json");
const K = 10;
const REPEATS = 5;

function loadDataset() {
  const data = JSON.parse(fs.readFileSync(DATASET_PATH, "utf8"));
  if (!Array.isArray(data.docs) || !Array.isArray(data.queries)) {
    throw new Error("dataset.json must contain docs[] and queries[]");
  }
  return data;
}

function ndcgAtK(rankedIds, relevance, k = K) {
  const dcg = rankedIds.slice(0, k).reduce((acc, id, i) => {
    const rel = Number(relevance[id] || 0);
    if (rel <= 0) return acc;
    return acc + rel / Math.log2(i + 2);
  }, 0);
  const ideal = Object.values(relevance)
    .map(Number)
    .filter((r) => r > 0)
    .sort((a, b) => b - a)
    .slice(0, k);
  const idcg = ideal.reduce((acc, rel, i) => acc + rel / Math.log2(i + 2), 0);
  return idcg <= 1e-12 ? 0 : dcg / idcg;
}

function mrrAtK(rankedIds, relevance, k = K) {
  const n = Math.min(k, rankedIds.length);
  for (let i = 0; i < n; i += 1) {
    if (Number(relevance[rankedIds[i]] || 0) > 0) return 1 / (i + 1);
  }
  return 0;
}

function recallAtK(rankedIds, relevance, k = K) {
  const total = Object.values(relevance).filter((r) => Number(r) > 0).length;
  if (total === 0) return 0;
  const seen = new Set();
  for (const id of rankedIds.slice(0, k)) {
    if (Number(relevance[id] || 0) > 0) seen.add(id);
  }
  return seen.size / total;
}

function percentile(values, p) {
  if (values.length === 0) return 0;
  const sorted = [...values].sort((a, b) => a - b);
  const idx = Math.min(
    sorted.length - 1,
    Math.max(0, Math.trunc((sorted.length - 1) * p)),
  );
  return sorted[idx];
}

function fileSize(bytes) {
  return {
    rawKB: bytes / 1024,
    gzipKB: zlib.gzipSync(bytes).length / 1024,
  };
}

function resolveModuleSize(pkgName) {
  try {
    const entry = fileURLToPath(import.meta.resolve(pkgName));
    return fileSize(fs.statSync(entry).size ? fs.readFileSync(entry) : Buffer.alloc(0));
  } catch {
    try {
      const pkgJsonPath = fileURLToPath(
        import.meta.resolve(`${pkgName}/package.json`),
      );
      const pkgDir = path.dirname(pkgJsonPath);
      const pkg = JSON.parse(fs.readFileSync(pkgJsonPath, "utf8"));
      const main =
        (typeof pkg.browser === "string" && pkg.browser) ||
        (typeof pkg.module === "string" && pkg.module) ||
        (typeof pkg.main === "string" && pkg.main) ||
        "index.js";
      const full = path.resolve(pkgDir, main);
      return fileSize(fs.readFileSync(full));
    } catch {
      return { rawKB: NaN, gzipKB: NaN };
    }
  }
}

async function runAdapter(adapter, dataset) {
  const buildStart = performance.now();
  const searcher = await adapter.build(dataset.docs);
  const buildMs = performance.now() - buildStart;
  const latencies = [];
  let ndcgSum = 0;
  let mrrSum = 0;
  let recallSum = 0;
  for (const q of dataset.queries) {
    const t0 = performance.now();
    for (let i = 0; i < REPEATS; i += 1) {
      await searcher(q.query);
    }
    latencies.push(((performance.now() - t0) / REPEATS) * 1000);
    const ranked = await searcher(q.query);
    ndcgSum += ndcgAtK(ranked, q.relevance);
    mrrSum += mrrAtK(ranked, q.relevance);
    recallSum += recallAtK(ranked, q.relevance);
  }
  const n = dataset.queries.length || 1;
  return {
    name: adapter.name,
    buildMs,
    p50Us: percentile(latencies, 0.5),
    p99Us: percentile(latencies, 0.99),
    ndcg10: ndcgSum / n,
    mrr10: mrrSum / n,
    recall10: recallSum / n,
    ...adapter.size,
  };
}

function makeMoonSearchAdapter(bundleSize) {
  return {
    name: "MoonSearch (BM25F WASM ESM)",
    size: bundleSize,
    build(docs) {
      ms.ms_reset();
      for (const d of docs) {
        ms.ms_add_document(
          d.id,
          d.title,
          d.body,
          (d.tags || []).join(","),
          "",
          "",
        );
      }
      return (query) => {
        const res = JSON.parse(ms.ms_search_json(query, "bm25", K, "", "", 100));
        if (res.error) throw new Error(res.error);
        return res.hits.map((h) => h.doc_id);
      };
    },
  };
}

function makeMiniSearchAdapter() {
  return {
    name: "MiniSearch",
    get size() {
      return resolveModuleSize("minisearch");
    },
    async build(docs) {
      const mod = await import("minisearch");
      const MiniSearch = mod.default ?? mod.MiniSearch ?? mod;
      const engine = new MiniSearch({
        fields: ["title", "body"],
        storeFields: [],
      });
      engine.addAll(docs.map((d) => ({ id: d.id, title: d.title, body: d.body })));
      return (query) =>
        engine.search(query).slice(0, K).map((r) => String(r.id));
    },
  };
}

function makeLunrAdapter() {
  return {
    name: "Lunr",
    get size() {
      return resolveModuleSize("lunr");
    },
    async build(docs) {
      const mod = await import("lunr");
      const lunr = mod.default ?? mod;
      const idx = lunr(function () {
        this.ref("id");
        this.field("title");
        this.field("body");
        for (const d of docs) {
          this.add({ id: d.id, title: d.title, body: d.body });
        }
      });
      return (query) => {
        try {
          return idx
            .search(query)
            .slice(0, K)
            .map((r) => String(r.ref));
        } catch {
          return [];
        }
      };
    },
  };
}

function makeFlexSearchAdapter() {
  return {
    name: "FlexSearch",
    get size() {
      return resolveModuleSize("flexsearch");
    },
    async build(docs) {
      const mod = await import("flexsearch");
      const FlexSearch = mod.default ?? mod;
      const Document = FlexSearch.Document ?? mod.Document;
      const index = new Document({
        document: { id: "id", index: ["title", "body"] },
      });
      for (const d of docs) {
        index.add({ id: d.id, title: d.title, body: d.body });
      }
      return (query) => {
        const raw = index.search(query, {
          index: ["title", "body"],
          limit: K,
        });
        const ids = [];
        const seen = new Set();
        const groups = Array.isArray(raw) ? raw : [];
        for (const group of groups) {
          const list = Array.isArray(group?.result) ? group.result : [];
          for (const id of list) {
            const sid = String(id);
            if (!seen.has(sid)) {
              seen.add(sid);
              ids.push(sid);
            }
          }
        }
        return ids.slice(0, K);
      };
    },
  };
}

function makeOramaAdapter() {
  return {
    name: "Orama",
    get size() {
      return resolveModuleSize("@orama/orama");
    },
    async build(docs) {
      const mod = await import("@orama/orama");
      const create = mod.create;
      const insertMultiple = mod.insertMultiple;
      const search = mod.search;
      const db = await create({
        schema: {
          id: "string",
          title: "string",
          body: "string",
        },
      });
      await insertMultiple(
        db,
        docs.map((d) => ({
          id: d.id,
          title: d.title,
          body: d.body,
        })),
      );
      return async (query) => {
        const res = await search(db, { term: query, limit: K });
        return (res.hits || [])
          .map((h) => String(h.document?.id ?? h.id))
          .slice(0, K);
      };
    },
  };
}

function printTable(rows) {
  console.log(
    "| Engine | Build (ms) | P50 (us) | P99 (us) | NDCG@10 | MRR@10 | Recall@10 | Bundle raw (KB) | Bundle gzip (KB) |",
  );
  console.log("|---|---:|---:|---:|---:|---:|---:|---:|---:|");
  for (const r of rows) {
    if (r.error) {
      console.log(`| ${r.name} | n/a | n/a | n/a | n/a | n/a | n/a | n/a | n/a |`);
      console.log(`<!-- ${r.name}: ${r.error} -->`);
      continue;
    }
    const fmtSize = (v) => (Number.isFinite(v) ? v.toFixed(2) : "n/a");
    console.log(
      `| ${r.name} | ${r.buildMs.toFixed(2)} | ${r.p50Us.toFixed(1)} | ${r.p99Us.toFixed(1)} | ${r.ndcg10.toFixed(4)} | ${r.mrr10.toFixed(4)} | ${r.recall10.toFixed(4)} | ${fmtSize(r.rawKB)} | ${fmtSize(r.gzipKB)} |`,
    );
  }
}

async function main() {
  const selfTest = process.argv.includes("--self-test");
  const dataset = loadDataset();
  if (dataset.docs.length !== 12 || dataset.queries.length !== 10) {
    throw new Error(
      `unexpected dataset size: docs=${dataset.docs.length} queries=${dataset.queries.length}`,
    );
  }
  const bundle = fs.readFileSync(path.join(HERE, "../demo/moonsearch_web.js"));
  const bundleSize = fileSize(bundle.length);
  const rows = [];
  const moonAdapter = makeMoonSearchAdapter(bundleSize);
  const moon = await runAdapter(moonAdapter, dataset);
  rows.push(moon);

  if (selfTest) {
    if (!(moon.ndcg10 >= 0.95 && moon.mrr10 >= 0.95 && moon.recall10 >= 0.9)) {
      throw new Error(
        `MoonSearch self-test failed: ndcg=${moon.ndcg10} mrr=${moon.mrr10} recall=${moon.recall10}`,
      );
    }
    console.log("| Engine | Build (ms) | P50 (us) | P99 (us) | NDCG@10 | MRR@10 | Recall@10 | Bundle raw (KB) | Bundle gzip (KB) |");
    console.log("|---|---:|---:|---:|---:|---:|---:|---:|---:|");
    console.log(
      `| ${moon.name} | ${moon.buildMs.toFixed(2)} | ${moon.p50Us.toFixed(1)} | ${moon.p99Us.toFixed(1)} | ${moon.ndcg10.toFixed(4)} | ${moon.mrr10.toFixed(4)} | ${moon.recall10.toFixed(4)} | ${moon.rawKB.toFixed(2)} | ${moon.gzipKB.toFixed(2)} |`,
    );
    console.log("compare.mjs self-test passed");
    return;
  }

  const adapters = [
    moonAdapter,
    makeMiniSearchAdapter(),
    makeLunrAdapter(),
    makeFlexSearchAdapter(),
    makeOramaAdapter(),
  ];
  for (const adapter of adapters.slice(1)) {
    try {
      rows.push(await runAdapter(adapter, dataset));
    } catch (err) {
      rows.push({ name: adapter.name, error: err.message || String(err) });
    }
  }
  printTable(rows);
}

main().catch((err) => {
  console.error(err.stack || err.message || String(err));
  process.exit(1);
});
