#!/usr/bin/env bash
set -euo pipefail

python3 <<'PY'
import json
import os
import shutil
from pathlib import Path


def remove_toml_table(text: str, header: str) -> str:
    lines = text.splitlines()
    out = []
    i = 0
    while i < len(lines):
        if lines[i].strip() == header:
            i += 1
            while i < len(lines):
                stripped = lines[i].strip()
                if stripped.startswith("[") and stripped.endswith("]"):
                    break
                i += 1
            continue
        out.append(lines[i])
        i += 1
    return "\n".join(out).strip() + "\n" if out else ""


home = Path(os.environ["HOME"]).expanduser()
plugin_name = "neican-pro"

installed_plugin = home / ".agents" / "plugins" / "plugins" / plugin_name
marketplace_path = home / ".agents" / "plugins" / "marketplace.json"
config_path = home / ".codex" / "config.toml"
cache_root = home / ".codex" / "plugins" / "cache" / "personal" / plugin_name

if installed_plugin.exists():
    shutil.rmtree(installed_plugin)
    print(f"已删除安装目录: {installed_plugin}")

if cache_root.exists():
    shutil.rmtree(cache_root)
    print(f"已删除 cache: {cache_root}")

if marketplace_path.exists():
    data = json.loads(marketplace_path.read_text())
    data["plugins"] = [p for p in data.get("plugins", []) if p.get("name") != plugin_name]
    marketplace_path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")
    print(f"已更新 marketplace: {marketplace_path}")

if config_path.exists():
    text = config_path.read_text()
    text = remove_toml_table(text, f'[plugins."{plugin_name}@personal"]')
    config_path.write_text(text)
    print(f"已更新 Codex config: {config_path}")

print("卸载完成。")
PY
