#!/usr/bin/env bash
# Run the two MoonBit code blocks from each quick start in a temporary package.
set -euo pipefail
cd "$(dirname "$0")/.."
example="$(mktemp -d cmd/readmeXXXXXX)"
trap 'rm -rf "$example"' EXIT
for readme in README.md README_zh.md; do
  awk -v dir="$example" '
    /^```moonbit$/ { block++; inside = 1; next }
    /^```$/ { inside = 0 }
    inside && block == 1 { print > (dir "/moon.pkg") }
    inside && block == 2 { print > (dir "/main.mbt") }
    END { if (block < 2 || inside) exit 1 }
  ' "$readme"
  moon check "$example" --deny-warn
  output="$(moon run "$example" --target wasm)"
  if [[ "$output" != $'guide#0\nsources=2\nadded=1 reused=2 replayed=1' ]]; then
    printf 'Unexpected output from %s\n%s\n' "$readme" "$output" >&2
    exit 1
  fi
  printf '%s passed\n' "$readme"
done
