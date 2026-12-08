#!/usr/bin/env bash
# Build (or rebuild) every workspace for Use Cases 1-5 on Linux/macOS. Safe to re-run.
# Workspaces default to ../deloitte-lab-workspaces (override with LAB_WORKSPACES=...).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WS="${LAB_WORKSPACES:-$(dirname "$HERE")/deloitte-lab-workspaces}"
command -v python3 >/dev/null || { echo "python3 is required" >&2; exit 1; }
PY=python3
if ! python3 -c "import PIL" 2>/dev/null; then
  python3 -m venv "$HERE/.venv" && "$HERE/.venv/bin/pip" install --quiet --disable-pip-version-check pillow
  PY="$HERE/.venv/bin/python"
fi
echo "Workspaces: $WS"
rm -rf "$WS"
"$PY" "$HERE/generate_lab.py" "$WS"
"$PY" "$HERE/verify.py" "$WS"
