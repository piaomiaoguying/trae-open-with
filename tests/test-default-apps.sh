#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
cat > "$TMP/duti" <<'FAKE'
#!/bin/sh
printf '%s\n' "$*" >> "$DUTI_LOG"
FAKE
chmod +x "$TMP/duti"
export DUTI_LOG="$TMP/calls.log"
export DUTI_BIN="$TMP/duti"
: > "$DUTI_LOG"

"$ROOT/scripts/default-apps.sh" apply --bundle com.test.browser >/dev/null
lines=$(wc -l < "$DUTI_LOG" | tr -d ' ')
[[ "$lines" == "3" ]] || { echo "expected 3 duti calls, got $lines: $(cat "$DUTI_LOG")" >&2; exit 1; }
grep -q -- "-s com.test.browser net.daringfireball.markdown all" "$DUTI_LOG"
grep -q -- "-s com.test.browser public.svg-image all" "$DUTI_LOG"
grep -q -- "-s com.test.browser com.adobe.pdf all" "$DUTI_LOG"

: > "$DUTI_LOG"
"$ROOT/scripts/default-apps.sh" apply --bundle com.test.browser --dry-run >/dev/null
[[ ! -s "$DUTI_LOG" ]] || { echo "dry-run called duti" >&2; exit 1; }
echo "default app tests passed"
