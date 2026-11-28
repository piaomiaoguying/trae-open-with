#!/usr/bin/env python3
"""Install/remove a local unpacked extension in a VS Code-compatible registry."""
import json
import os
import sys


def load(path: str):
    if not os.path.exists(path):
        return []
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    if not isinstance(data, list):
        raise SystemExit(f"{path} is not a JSON array")
    return data


def main() -> int:
    if len(sys.argv) != 6:
        print("usage: extension-registry.py install|remove <extensions.json> <id> <version> <folder>", file=sys.stderr)
        return 2
    action, registry_path, ext_id, version, folder = sys.argv[1:]
    if action not in ("install", "remove"):
        print(f"unknown action: {action}", file=sys.stderr)
        return 2
    entries = load(registry_path)
    before = len(entries)
    entries = [
        entry for entry in entries
        if not (
            isinstance(entry, dict)
            and (
                (entry.get("identifier") or {}).get("id") == ext_id
                or entry.get("relativeLocation") == os.path.basename(folder)
            )
        )
    ]
    if action == "install":
        entries.append({
            "identifier": {"id": ext_id},
            "version": version,
            "location": {
                "$mid": 1,
                "path": os.path.abspath(folder),
                "scheme": "file",
            },
            "relativeLocation": os.path.basename(folder),
            "metadata": {
                "source": "gallery",
                "targetPlatform": "universal",
            },
        })
    with open(registry_path, "w", encoding="utf-8") as f:
        json.dump(entries, f, ensure_ascii=False, indent=2)
        f.write("\n")
    print(f"{action}: {before} -> {len(entries)} entries")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
