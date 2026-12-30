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

run_cli() {
  moon run cmd/cli --target wasm -- "$@"
}

expect_cli_error() {
  local output
  if output="$(run_cli "$@" 2>&1)"; then
    echo "expected CLI $1 to fail" >&2
    exit 1
  fi
  grep -Fq 'error:' <<<"$output"
}

expect_cli_error search "$TMP_DIR/does-not-exist.b64" "x"

# A malformed query is a failure. A valid query with no hits is a success.
if message="$(run_cli search "$SNAP" '(atlas' 2>&1)"; then
  echo 'invalid DSL unexpectedly succeeded' >&2
  exit 1
fi
grep -Fq 'DSL error at 6:' <<<"$message"
no_hits="$(run_cli search "$SNAP" nonexistentword)"
test -z "$no_hits"
for command in index search info rag multi-rag; do
  if run_cli "$command" >/dev/null 2>&1; then
    echo "missing arguments to $command unexpectedly succeeded" >&2
    exit 1
  fi
done
run_cli --help | grep -Fq 'Usage:'

# One long source would normally take the first several citation slots.
# Both RAG commands should instead include both sources by citation two.
mkdir "$TMP_DIR/sources"
for i in 1 2 3 4 5 6; do
  printf '# Atlas %s\nAtlas atlas atlas atlas.\n\n' "$i"
done > "$TMP_DIR/sources/a.md"
printf '# Record\nSupplement to atlas.\n' > "$TMP_DIR/sources/b.md"
SOURCES="$TMP_DIR/sources.b64"
run_cli index "$TMP_DIR/sources" "$SOURCES" | grep -Fq 'chunks=7'
BASELINE="$(run_cli rag "$SOURCES" atlas 500)"
grep -Eq '^\[2\] .*\(a\.md#' <<<"$BASELINE"
DIVERSE="$(run_cli rag --diverse "$SOURCES" atlas 500)"
MULTI_DIVERSE="$(run_cli multi-rag --diverse "$SOURCES" 500 atlas Atlas)"
for result in "$DIVERSE" "$MULTI_DIVERSE"; do
  grep -Eq '^\[1\] .*\(a\.md#' <<<"$result"
  grep -Eq '^\[2\] .*\(b\.md#0\)' <<<"$result"
  grep -Fq 'citations=6' <<<"$result"
done
expect_cli_error rag --diverse "$SOURCES"
expect_cli_error multi-rag --diverse "$SOURCES" 500

# Append to an SQ8 snapshot, keeping the tags and the first chunk intact.
PARENT="docs/a.md"
SOURCE="$TMP_DIR/kb/$PARENT"
FIRST="$TMP_DIR/first.b64"
SECOND="$TMP_DIR/second.b64"
THIRD="$TMP_DIR/third.b64"
MERGED="$TMP_DIR/merged.b64"
cp "$SNAP" "$TMP_DIR/original.b64"
printf '\n## Obsolete\nQuasar observations.\n' >> "$SOURCE"
PATCH_OUT="$(run_cli patch "$SNAP" "$PARENT" "$SOURCE" "$FIRST")"
grep -Fq 'added=1 updated=0 unchanged=1 removed=0' <<<"$PATCH_OUT"
run_cli apply "$SNAP" "$TMP_DIR/long.b64" "$FIRST" | grep -Fq 'frames=1 docs=3 vectors=3'
run_cli search "$TMP_DIR/long.b64" "tag:ci AND quasar" | grep -Fq "$PARENT#1"

# Build a true chain against the preceding frame checksum, then replay it.
printf '# Current\nNebula observations.\n' > "$SOURCE"
PATCH_OUT="$(run_cli patch "$SNAP" "$PARENT" "$SOURCE" "$SECOND" --from="$FIRST" --tags=latest)"
grep -Fq 'added=0 updated=1 unchanged=0 removed=1' <<<"$PATCH_OUT"
run_cli apply "$SNAP" "$MERGED" "$FIRST" "$SECOND" | grep -Fq 'frames=2 docs=2 vectors=2'
run_cli search "$MERGED" "tag:latest AND nebula" | grep -Fq "$PARENT#0"
test -z "$(run_cli search "$MERGED" quasar)"

# An empty update removes the parent without touching unrelated files.
: > "$SOURCE"
run_cli patch "$SNAP" "$PARENT" "$SOURCE" "$THIRD" --from="$FIRST" --from="$SECOND" | grep -Fq 'removed=1'
run_cli apply "$SNAP" "$TMP_DIR/deleted.b64" "$FIRST" "$SECOND" "$THIRD" | grep -Fq 'frames=3 docs=1 vectors=1'
run_cli search "$TMP_DIR/deleted.b64" "BM25F" | grep -Fq 'docs/b.txt#0'

# Mismatched, repeated and malformed frames never leave a partial result.
BAD="$TMP_DIR/failed.b64"
expect_cli_error apply "$SNAP" "$BAD" "$SECOND"
expect_cli_error apply "$SNAP" "$BAD" "$FIRST" "$FIRST"
expect_cli_error apply "$SNAP" "$BAD" "$FIRST" "$SOURCE"
expect_cli_error patch "$SNAP" "$PARENT" "$TMP_DIR/missing.md" "$BAD"
expect_cli_error patch "$SNAP" "$PARENT" "$SOURCE" "$BAD" --from="$SECOND"
test ! -e "$BAD"
expect_cli_error apply "$SNAP" "$SNAP" "$FIRST"
expect_cli_error patch "$SNAP" "$PARENT" "$SOURCE" "$SNAP"
cmp "$SNAP" "$TMP_DIR/original.b64"

echo "CLI smoke tests passed"
