#!/bin/bash
# Remove Trae Open With from Trae CN and/or VS Code.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXT_ID="piaomiaoguying.trae-open-with"
VERSION="1.0.0"
FOLDER="$EXT_ID-$VERSION-universal"
TARGET="trae"
DRY_RUN=0

usage() {
  cat <<'USAGE'
用法: ./uninstall.sh [--target trae|vscode|both] [--dry-run]
USAGE
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help|help) usage; exit 0 ;;
    *) echo "未知参数: $1" >&2; usage >&2; exit 2 ;;
  esac
done

case "$TARGET" in
  trae|vscode|both) ;;
  *) echo "--target 必须是 trae、vscode 或 both" >&2; exit 2 ;;
esac

targets() {
  case "$TARGET" in
    trae) echo trae ;;
    vscode) echo vscode ;;
    both) echo trae; echo vscode ;;
  esac
}

target_root() {
  case "$1" in
    trae) echo "$HOME/.trae-cn/extensions" ;;
    vscode) echo "$HOME/.vscode/extensions" ;;
  esac
}

timestamp=$(date +%Y%m%d%H%M%S)
backup_root="$HOME/.local/state/trae-open-with/backups"

remove_one() {
  local target="$1" root folder registry
  root="$(target_root "$target")"
  folder="$root/$FOLDER"
  registry="$root/extensions.json"
  echo "==> $target: $root"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] 删除 $folder"
    echo "[dry-run] 从 $registry 移除 $EXT_ID"
    return
  fi
  if [[ -e "$folder" ]]; then
    cp -R "$folder" "$backup_root/$target-$FOLDER.$timestamp.uninstall"
    rm -rf "$folder"
    echo "已删除: $folder"
  fi
  if [[ -f "$registry" ]]; then
    mkdir -p "$backup_root"
    cp "$registry" "$backup_root/$target-extensions.json.$timestamp.uninstall"
    python3 "$ROOT/scripts/extension-registry.py" remove "$registry" "$EXT_ID" "$VERSION" "$folder"
  fi
}

for target in $(targets); do
  remove_one "$target"
done

cat <<'NEXT'
扩展已移除。默认应用绑定不会自动恢复；需要时用 duti 改回。
NEXT
