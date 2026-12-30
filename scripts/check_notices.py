#!/usr/bin/env python3
"""Verify bundled notices against the MoonBit toolchain used for this build."""
import argparse
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CORE = Path(os.environ.get("MOON_HOME") or Path.home() / ".moon") / "lib/core/NOTICE"
BEGIN = b"Begin verbatim NOTICE from moonbitlang/core\n" + b"-" * 80 + b"\n"
END = b"-" * 80 + b"\nEnd verbatim NOTICE from moonbitlang/core"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--update", action="store_true", help="refresh the embedded core notice and demo copies")
    args = parser.parse_args()
    notice = ROOT / "NOTICE"
    current = notice.read_bytes()
    if current.count(BEGIN) != 1 or current.count(END) != 1:
        raise SystemExit("Expected a single marked moonbitlang/core section in NOTICE")
    header, section = current.split(BEGIN)
    _, footer = section.split(END)
    upstream = CORE.read_bytes()
    if not upstream.strip():
        raise SystemExit(f"Empty upstream notice at {CORE}")
    expected = header + BEGIN + upstream
    if not expected.endswith(b"\n"):
        expected += b"\n"
    expected += END + footer
    files = {
        notice: expected,
        ROOT / "demo/NOTICE": expected,
        ROOT / "demo/LICENSE": (ROOT / "LICENSE").read_bytes(),
    }
    stale = []
    for path, data in files.items():
        if not path.is_file() or path.read_bytes() != data:
            if args.update:
                path.write_bytes(data)
            else:
                stale.append(str(path.relative_to(ROOT)))
    if stale:
        raise SystemExit(f"Outdated {', '.join(stale)}. Run python3 scripts/check_notices.py --update and review the diff.")
    print(f"Verified moonbitlang/core at {CORE} and the demo license files")


if __name__ == "__main__":
    main()
