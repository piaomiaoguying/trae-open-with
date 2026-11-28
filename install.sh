#!/bin/bash
# Install Trae Open With as a local unpacked extension for Trae CN and/or VS Code.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXT_ID="piaomiaoguying.trae-open-with"
VERSION="1.0.0"
FOLDER="$EXT_ID-$VERSION-universal"
TARGET="trae"
DRY_RUN=0

usage() {
  cat <<'USAGE'
用法: ./install.sh [--target trae|vscode|both] [--dry-run]

  --target trae  安装到 Trae CN (~/.trae-cn/extensions)，默认
  --target vscode 安装到 VS Code (~/.vscode/extensions)
  --target both  两边都装
  --dry-run      只打印将要执行的操作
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

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "只支持 macOS。" >&2
  exit 1
fi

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

install_one() {
  local target="$1"
  local root
  root="$(target_root "$target")"
  local folder="$root/$FOLDER"
  local registry="$root/extensions.json"

  echo "==> $target: $root"
  if [[ "$DRY_RUN" -eq 1 ]]; then
    echo "[dry-run] 复制 extension/ -> $folder"
    echo "[dry-run] 在 $registry 注册 $EXT_ID"
    return
  fi

  mkdir -p "$root" "$backup_root"
  if [[ -e "$folder" ]]; then
    cp -R "$folder" "$backup_root/$target-$FOLDER.$timestamp"
    rm -rf "$folder"
    echo "已备份旧扩展: $backup_root/$target-$FOLDER.$timestamp"
  fi
  if [[ -f "$registry" ]]; then
    cp "$registry" "$backup_root/$target-extensions.json.$timestamp"
    echo "已备份 registry: $backup_root/$target-extensions.json.$timestamp"
  fi

  cp -R "$ROOT/extension" "$folder"
  if ! python3 "$ROOT/scripts/extension-registry.py" install "$registry" "$EXT_ID" "$VERSION" "$folder"; then
    rm -rf "$folder"
    if [[ -f "$backup_root/$target-extensions.json.$timestamp" ]]; then
      cp "$backup_root/$target-extensions.json.$timestamp" "$registry"
    else
      rm -f "$registry"
    fi
    echo "注册扩展失败，已回滚" >&2
    exit 1
  fi
  python3 - "$registry" "$EXT_ID" <<'PY'
import json, sys
path, ext_id = sys.argv[1], sys.argv[2]
data = json.load(open(path, encoding="utf-8"))
if not any((entry.get("identifier") or {}).get("id") == ext_id for entry in data):
    raise SystemExit("registry 校验失败")
print("扩展已注册")
PY
}

for target in $(targets); do
  install_one "$target"
done

cat <<'NEXT'

下一步：
1. Trae CN / VS Code 执行 “Developer: Reload Window”。
2. 确认扩展面板出现 Trae Open With。
3. 如果你之前改过 techer.open-in-browser 或旧 open-with-wps，先禁用旧扩展，
   否则右键菜单里会出现两个“用浏览器打开”/“用WPS打开”。
4. 默认浏览器/WPS 打开目录：
   scripts/default-apps.sh check
   scripts/default-apps.sh apply --bundle com.microsoft.edgemac
NEXT
