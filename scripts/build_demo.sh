#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

moon build --target js --release web

JS_SRC="_build/js/release/build/web/web.js"
DTS_SRC="_build/js/release/build/web/web.d.ts"
JS_DST="demo/moonsearch_web.js"
DTS_DST="demo/moonsearch_web.d.ts"

cat <<'EOF' > "$JS_DST"
/*!
 * moonsearch_web.js — Prebuilt browser ES module bundle for Gelisi/moonsearch
 * SPDX-License-Identifier: Apache-2.0
 *
 * Copyright 2026 Gelisi
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at http://www.apache.org/licenses/LICENSE-2.0
 *
 * Upstream Notice (Apache-2.0 Sections 4(a) & 4(d)):
 * This compiled bundle embeds unmodified runtime and standard library code from
 * moonbitlang/core (https://github.com/moonbitlang/core), including its builtin
 * Map, StringBuilder, Array, and runtime/math implementations:
 *   Copyright 2026 International Digital Economy Academy
 *   Licensed under the Apache License, Version 2.0
 *   This product includes software developed at
 *   International Digital Economy Academy (https://www.idea.edu.cn/).
 *
 * The full verbatim Apache License, Version 2.0 text and all applicable upstream
 * third-party notices (moonbitlang/core, fdlibm, V8, Go, musl, Arm, FreeBSD,
 * Orson Peters) are distributed alongside this bundle in:
 *   - ./LICENSE and ../LICENSE
 *   - ./NOTICE  and ../NOTICE
 */

EOF

cat "$JS_SRC" >> "$JS_DST"
cp "$DTS_SRC" "$DTS_DST"
cp LICENSE demo/LICENSE
cp NOTICE demo/NOTICE

echo "Built $JS_DST with Apache-2.0 + moonbitlang/core notice banner and synced demo/LICENSE & demo/NOTICE."
