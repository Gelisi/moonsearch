#!/usr/bin/env bash
set -euo pipefail
moon version --all
version="$(moonc -v)"
# Accept rc3+, stable 1.0.0, and later versions. Ignore build hashes and dates.
if [[ "$version" =~ ^v?([0-9]+)\.([0-9]+)\.([0-9]+)(-[^+[:space:]]+)?([+[:space:]]|$) ]]; then
  major="${BASH_REMATCH[1]}"
  minor="${BASH_REMATCH[2]}"
  patch="${BASH_REMATCH[3]}"
  pre="${BASH_REMATCH[4]:-}"
  if (( major > 1 || (major == 1 && (minor > 0 || patch > 0)) )); then
    exit 0
  fi
  if (( major == 1 )); then
    if [[ -z "$pre" ]] || { [[ "$pre" =~ ^-rc\.?([0-9]+)$ ]] && (( BASH_REMATCH[1] >= 3 )); }; then
      exit 0
    fi
  fi
fi
echo "MoonSearch requires moonc 1.0.0-rc3 or newer. Found $version" >&2
exit 1
