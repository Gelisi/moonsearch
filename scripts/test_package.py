#!/usr/bin/env python3
"""Run the documented consumers against the actual archive or the public registry."""
import argparse
import re
import subprocess
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
VERSION = re.search(r'^version = "([^"]+)"', (ROOT / "moon.mod").read_text(), re.M)[1]
MODULE = "Gelisi/moonsearch"
DEPENDENCY = f"{MODULE}@{VERSION}"


def run(directory, *args):
    return subprocess.check_output(["moon", *args], cwd=directory, text=True).strip()


def check_files(package):
    # Exclude toolchain-generated interfaces and the local build tree.
    paths = subprocess.check_output(
        ["git", "ls-files", "--", "*.mbt", "moon.mod", "moon.pkg", "*/moon.pkg",
         "README*.md", "NOTICE", "LICENSE", "demo/*"], cwd=ROOT, text=True
    ).splitlines()
    for name in paths:
        if (ROOT / name).read_bytes() != (package / name).read_bytes():
            raise SystemExit(f"Package differs from checkout at {name}")
    print(f"Verified {len(paths)} source, manifest, README and demo files")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--registry", action="store_true", help="install the published version instead of building a zip")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix="moonsearch-package-") as folder:
        work = Path(folder)
        app = work / "consumer"
        app.mkdir()
        manifest = 'name = "local/moonsearch_consumer"\nversion = "0.1.0"\n'
        if args.registry:
            (app / "moon.mod").write_text(manifest)
            run(app, "add", DEPENDENCY)
            package = app / ".mooncakes" / MODULE
        else:
            run(ROOT, "package")
            package = work / "library"
            archive = ROOT / "_build" / "publish" / f"Gelisi-moonsearch-{VERSION}.zip"
            with zipfile.ZipFile(archive) as z:
                z.extractall(package)
            (app / "moon.mod").write_text(manifest + f'import {{ "{DEPENDENCY}", }}\n')
            run(work, "work", "init", "library", "consumer")
        check_files(package)
        for name in ["README.md", "README_zh.md"]:
            text = (package / name).read_text()
            if f"moon add {DEPENDENCY}\n" not in text:
                raise SystemExit(f"Incorrect install command in {name}")
            blocks = re.findall(r"^```moonbit\n(.*?)^```$", text, re.M | re.S)
            if len(blocks) < 2:
                raise SystemExit(f"Missing consumer example in {name}")
            for filename, code in zip(["moon.pkg", "main.mbt"], blocks[:2]):
                (app / filename).write_text(code)
            for target in ["wasm", "wasm-gc", "js"]:
                output = run(app, "run", ".", "--target", target)
                if output != "guide#0\nsources=2\nadded=1 reused=2 replayed=1":
                    raise SystemExit(f"Unexpected {name} output on {target}: {output!r}")
            print(f"{DEPENDENCY} passed {name} on wasm, wasm-gc and js")


if __name__ == "__main__":
    main()
