#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/.trae-cn/extensions"
cat > "$TMP/.trae-cn/extensions/extensions.json" <<'JSON'
[
  {"identifier": {"id": "other.extension"}, "version": "1.0.0", "relativeLocation": "other.extension-1.0.0"}
]
JSON

HOME="$TMP" "$ROOT/install.sh" --target trae >/dev/null
folder="$TMP/.trae-cn/extensions/piaomiaoguying.trae-open-with-1.0.0-universal"
[[ -f "$folder/package.json" ]] || { echo "extension folder missing" >&2; exit 1; }
python3 - "$TMP/.trae-cn/extensions/extensions.json" <<'PY'
import json, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
ids = [(e.get("identifier") or {}).get("id") for e in data]
assert "piaomiaoguying.trae-open-with" in ids
assert "other.extension" in ids
assert ids.count("piaomiaoguying.trae-open-with") == 1
print("install registry ok")
PY

# Idempotent install
HOME="$TMP" "$ROOT/install.sh" --target trae >/dev/null
python3 - "$TMP/.trae-cn/extensions/extensions.json" <<'PY'
import json, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
ids = [(e.get("identifier") or {}).get("id") for e in data]
assert ids.count("piaomiaoguying.trae-open-with") == 1
PY

HOME="$TMP" "$ROOT/uninstall.sh" --target trae >/dev/null
[[ ! -e "$folder" ]] || { echo "extension folder not removed" >&2; exit 1; }
python3 - "$TMP/.trae-cn/extensions/extensions.json" <<'PY'
import json, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
ids = [(e.get("identifier") or {}).get("id") for e in data]
assert "piaomiaoguying.trae-open-with" not in ids
assert "other.extension" in ids
print("uninstall registry ok")
PY
echo "install tests passed"
