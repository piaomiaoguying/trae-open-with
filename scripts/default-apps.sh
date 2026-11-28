#!/bin/bash
# Bind common document types to a macOS app with duti.
set -euo pipefail

DUTI_BIN="${DUTI_BIN:-duti}"
BUNDLE_ID="${BUNDLE_ID:-com.microsoft.edgemac}"
DRY_RUN=0
ACTION="check"

usage() {
  cat <<'USAGE'
用法: ./default-apps.sh [check|apply] [--bundle <bundle-id>] [--dry-run]

  check   查看 .md / .svg / .pdf 当前默认应用
  apply   用 duti 绑定到 --bundle 指定的应用（默认 com.microsoft.edgemac）
  --dry-run  只打印将执行的命令
  --bundle   目标 app bundle id，例如 com.microsoft.edgemac
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    check|apply) ACTION="$1"; shift ;;
    --bundle) BUNDLE_ID="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help|help) usage; exit 0 ;;
    *) echo "未知参数: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if ! command -v "$DUTI_BIN" >/dev/null 2>&1; then
  echo "找不到 duti。先安装：brew install duti" >&2
  exit 1
fi

# 扩展名 / UTI。不同 macOS 版本可能把 md 注册成不同 UTI，可用 mdls 确认。
TYPES=(
  "md net.daringfireball.markdown"
  "svg public.svg-image"
  "pdf com.adobe.pdf"
)

if [[ "$ACTION" == "check" ]]; then
  for pair in "${TYPES[@]}"; do
    ext="${pair%% *}"
    echo "== $ext"
    "$DUTI_BIN" -x "$ext" || true
  done
  exit 0
fi

for pair in "${TYPES[@]}"; do
  ext="${pair%% *}"
  uti="${pair#* }"
  echo "== $ext -> $BUNDLE_ID ($uti)"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] $DUTI_BIN -s $BUNDLE_ID $uti all"
  else
    "$DUTI_BIN" -s "$BUNDLE_ID" "$uti" all
  fi
done
echo "完成。Finder 里如果仍显示旧图标，重新登录或重建 Launch Services 缓存。"
