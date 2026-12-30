#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
out="_build/coverage"
moon coverage clean
moon test --target wasm --enable-coverage
mkdir -p "$out"
moon coverage report -f full_summary > "$out/files.txt"
moon coverage report -f html -o "$out/html"
test -s "$out/html/index.html"
# The benchmark and CLI executables also have process tests outside moon test.
awk '
  /\.mbt: [0-9]+\/[0-9]+$/ {
    split($NF, n, "/")
    hits += n[1]; points += n[2]
    if ($1 !~ /^(benchmarks|cmd)\//) {
      core_hits += n[1]; core_points += n[2]
    }
  }
  END {
    if (!points || !core_points) exit 1
    print "### MoonBit WASM coverage"
    print "| Scope | Covered points | Total points | Coverage |"
    print "| --- | ---: | ---: | ---: |"
    printf "| Full module | %d | %d | %.2f%% |\n", hits, points, 100*hits/points
    printf "| Library including web (excludes cmd/ and benchmarks/) | %d | %d | %.2f%% |\n", core_hits, core_points, 100*core_hits/core_points
  }
' "$out/files.txt" | tee "$out/summary.md"
if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
  cat "$out/summary.md" >> "$GITHUB_STEP_SUMMARY"
fi
