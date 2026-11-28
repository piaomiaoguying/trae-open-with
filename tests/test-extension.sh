#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
node --check "$ROOT/extension/extension.js"

python3 - "$ROOT/extension/package.json" <<'PY'
import json, sys
pkg = json.load(open(sys.argv[1], encoding="utf-8"))
assert pkg["name"] == "trae-open-with"
assert pkg["publisher"] == "piaomiaoguying"
assert pkg["license"] == "MIT"
commands = {c["command"] for c in pkg["contributes"]["commands"]}
assert commands == {"trae-open-with.openBrowser", "trae-open-with.openWps"}
menus = pkg["contributes"]["menus"]
for where in ("explorer/context", "editor/context", "editor/title/context"):
    assert len(menus[where]) == 2, where
    assert all(item["group"] == "navigation" for item in menus[where])
props = pkg["contributes"]["configuration"]["properties"]
assert "trae-open-with.browserApp" in props
assert "trae-open-with.wpsApp" in props
assert "dependencies" not in pkg
print("manifest ok")
PY

if grep -R -n -E '/Users/[^/]+/' "$ROOT/extension" >/dev/null; then
  echo "personal path found in extension" >&2
  exit 1
fi
echo "extension tests passed"
