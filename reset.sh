#!/usr/bin/env bash
# Reset the lab to its original content: restore the committed workspaces and delete anything the agent added.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
if [ -n "$(git ls-files workspaces 2>/dev/null | head -1)" ]; then
  git checkout HEAD -- workspaces && git clean -fdxq -- workspaces
  python3 verify.py workspaces
else
  bash setup.sh
fi
