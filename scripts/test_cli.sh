#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$TMP_DIR/kb/docs"
cat > "$TMP_DIR/kb/docs/a.md" <<'EOF'
# MoonSearch CLI Guide

## Delta Snapshots

MSCH v3 delta frames persist incremental writes with CRC32 checksums.
EOF
cat > "$TMP_DIR/kb/docs/b.txt" <<'EOF'
Plain text notes about hybrid retrieval, BM25F, HNSW vectors and RRF fusion.
EOF
printf 'ignored\n' > "$TMP_DIR/kb/docs/image.png"

SNAP="$TMP_DIR/kb.b64"
INDEX_OUT="$(moon run cmd/cli --target wasm -- index "$TMP_DIR/kb" "$SNAP" --sq8 --tags=ci,docs)"
echo "$INDEX_OUT" | grep -q 'indexed_files=2'
echo "$INDEX_OUT" | grep -q 'chunks=2'
echo "$INDEX_OUT" | grep -q 'sq8=true'

INFO_OUT="$(moon run cmd/cli --target wasm -- info "$SNAP")"
echo "$INFO_OUT" | grep -q 'docs=2'
echo "$INFO_OUT" | grep -q 'vectors=2'

SEARCH_OUT="$(moon run cmd/cli --target wasm -- search "$SNAP" "delta snapshots" 5)"
echo "$SEARCH_OUT" | grep -q 'a.md#0'

RAG_OUT="$(moon run cmd/cli --target wasm -- rag "$SNAP" "增量 Delta 帧" 500)"
echo "$RAG_OUT" | grep -q '\[1\]'
echo "$RAG_OUT" | grep -q 'citations='

MULTI_OUT="$(moon run cmd/cli --target wasm -- multi-rag "$SNAP" 500 "delta snapshot" "delta 增量")"
echo "$MULTI_OUT" | grep -q '\[1\]'

set +e
BAD_OUT="$(moon run cmd/cli --target wasm -- search "$TMP_DIR/does-not-exist.b64" "x" 2>&1)"
BAD_CODE=$?
set -e
if [ "$BAD_CODE" -eq 0 ]; then
  echo "expected CLI search on missing snapshot to fail non-zero" >&2
  exit 1
fi
echo "$BAD_OUT" | grep -q 'error:'

echo "CLI smoke tests passed"
