# MoonSearch v1.1.0 · Incremental Markdown sync

Install the [MoonBit package](https://mooncakes.io/docs/Gelisi/moonsearch) with `moon add Gelisi/moonsearch@0.10.0`. The corresponding GitHub tag is `v1.1.0`. Existing MSCH v3 snapshots and delta frames keep their format.

## What changed

- `add_markdown` now replaces the full source, reuses unchanged positions and removes obsolete chunks from both lexical and vector search. `remove_markdown` deletes a source by ID. `update_markdown` reports added, updated, unchanged and removed chunk counts.
- `update_markdown_delta_bytes` and `update_markdown_delta_base64` update the writer and emit a patch for a replica. Vector lookup now visits only the IDs in the patch. `apply_delta_snapshots_bytes` verifies the whole batch before mutating either index.
- The CLI supports `patch` and `apply`. Its `search` command now enforces strict DSL matches. The [MCP server](../examples/mcp-server/) can sync multiple directories in memory using `reset: false`.
- The [browser playground](https://gelisi.github.io/moonsearch/) shows counts, patch size and one-step undo/replay. The JS bridge adds `ms_index_markdown`, `ms_remove_markdown`, `ms_update_markdown_delta_json` and `ms_apply_delta_b64` since v1.0.0.

## Reproduce from a clone

Run this Bash example in the repository root. It indexes two sections, changes the second and removes it with a second patch. The original snapshot remains available.

```bash
work=$(mktemp -d)
mkdir "$work/kb"
printf '# Intro\nMoonSearch.\n# Sky\nQuasar.\n' > "$work/kb/guide.md"
moon run cmd/cli --target wasm -- index "$work/kb" "$work/base.b64"
printf '# Intro\nMoonSearch.\n# Sky\nNebula.\n' > "$work/kb/guide.md"
moon run cmd/cli --target wasm -- patch "$work/base.b64" guide.md \
  "$work/kb/guide.md" "$work/first.b64"
printf '# Intro\nMoonSearch.\n' > "$work/kb/guide.md"
moon run cmd/cli --target wasm -- patch "$work/base.b64" guide.md \
  "$work/kb/guide.md" "$work/second.b64" --from="$work/first.b64"
moon run cmd/cli --target wasm -- apply "$work/base.b64" "$work/new.b64" \
  "$work/first.b64" "$work/second.b64"
moon run cmd/cli --target wasm -- search "$work/new.b64" MoonSearch
```

Expect `frames=2 docs=1 vectors=1` and a single `guide.md#0` hit. Use the relative path from the original index as the source ID. Empty or heading-only content deletes that source. The CLI inherits existing tags unless you pass `--tags=` to clear or replace them. Both commands require a new output path. An applied snapshot is a new checkpoint. To continue an existing chain, pass all prior frames as ordered `--from=` arguments to `patch`.

## Replication contract

1. Export one full snapshot and restore the same bytes on the reader. Keep the writer on the same checkpoint. For exact equivalence with an SQ8 checkpoint, restore it on both sides before editing.
2. Use the delta-writing methods for every edit, or take a fresh checkpoint after ordinary writes. The low-level MoonBit API permits unbound frames when no base was established. CRC32 detects corruption and accidental mismatches between recorded checkpoints. It does not authenticate a sender or track out-of-band mutations.
3. Each frame advances the chain, including a no-op. Replay in order and retain the latest checkpoint. For large histories, use periodic checkpoints to bound memory and replay cost. Batch verification holds all decoded frames in memory.
4. IDs use `parent#N` with zero-based positions. Reordering sections or changing tags can rewrite multiple chunks. Supply tags on every MoonBit or JS update. `include_vectors=false` saves bytes when the reader uses matching deterministic embedding settings.

## Measured example

Run `node benchmarks/markdown-delta.mjs` with Node.js 18+. For the bundled 100-section document, changing one section and removing the last produced 1,170 B and 26 B frames. The resulting full snapshot was 120,088 B. With the 121,221 B starting snapshot already shared, that saves about 99% of the bytes for this update. The test checks identical exported documents, vector count, strict retrieval, and rejection of out-of-order or repeated frames. This measurement excludes Base64 transport overhead.

See the [verification guide](ACCEPTANCE_CHECKLIST.md) for the three-target test suite and [cookbook](COOKBOOK.md) for a browser integration.
