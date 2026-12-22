#!/bin/bash
# Gets the engine, NX 18, at the version this port was made with and applies this repository's patches. Safe to run again.
set -euo pipefail
cd "$(dirname "$0")/.."
commit=ef81b67a30cd5d1e33c880fce44b331f79fa51fe   # NX 18, branch x3-preview, 2026-12-22
if [ ! -d nx18/.git ]; then git clone https://github.com/kencalx/NX18.git nx18; fi
cd nx18
if [ -f .botw190-patched ]; then echo "already set up: delete the nx18 folder to start over"; exit 0; fi
git cat-file -e "$commit^{commit}" 2>/dev/null || git fetch -q origin x3-preview
git checkout -q "$commit"
for p in ../patches/*.patch; do echo "applying $(basename "$p")"; git apply --index "$p"; done
git reset -q
touch .botw190-patched; echo .botw190-patched >> .git/info/exclude
PY=${PYTHON:-python3}
"$PY" -c 'import sys; sys.exit(sys.version_info < (3, 12))' || { echo "Python 3.12 or later is needed (PYTHON=/path/to/python3 tools/setup.sh)"; exit 1; }
[ -d .venv ] || "$PY" -m venv .venv
.venv/bin/python -m pip install -q lz4 "capstone>=5,<6" fonttools nsz zbic "backports.zstd; python_version < '3.14'"
for t in xcodegen zstd; do command -v $t >/dev/null || echo "missing: $t (brew install $t)"; done
echo "ready: tools/build.sh <game folder> <prod.keys>"
