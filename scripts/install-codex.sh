#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PLUGIN_SRC="$ROOT_DIR/plugins/neican-pro"

if [[ ! -f "$PLUGIN_SRC/.codex-plugin/plugin.json" ]]; then
  echo "找不到 plugin manifest: $PLUGIN_SRC/.codex-plugin/plugin.json" >&2
  exit 1
fi

export NEICAN_PRO_PLUGIN_SRC="$PLUGIN_SRC"

python3 <<'PY'
import json
import os
import shutil
from pathlib import Path


def copy_plugin(src: Path, dest: Path) -> None:
    if dest.exists():
        shutil.rmtree(dest)
    ignore = shutil.ignore_patterns(".DS_Store", ".git", "__pycache__")
    shutil.copytree(src, dest, ignore=ignore)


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
    return "\n".join(out).strip()


def update_config(config_path: Path, plugin_name: str, home: Path) -> None:
    text = config_path.read_text() if config_path.exists() else ""
    text = remove_toml_table(text, "[marketplaces.personal]")
    text = remove_toml_table(text, f'[plugins."{plugin_name}@personal"]')

    blocks = []
    if text:
        blocks.append(text)
    blocks.append(
        "\n".join(
            [
                "[marketplaces.personal]",
                'source_type = "local"',
                f"source = {json.dumps(str(home), ensure_ascii=False)}",
            ]
        )
    )
    blocks.append(
        "\n".join(
            [
                f'[plugins."{plugin_name}@personal"]',
                "enabled = true",
            ]
        )
    )
    config_path.parent.mkdir(parents=True, exist_ok=True)
    config_path.write_text("\n\n".join(blocks).rstrip() + "\n")


def update_marketplace(marketplace_path: Path, plugin_name: str) -> None:
    if marketplace_path.exists():
        data = json.loads(marketplace_path.read_text())
    else:
        data = {
            "name": "personal",
            "interface": {"displayName": "Personal"},
            "plugins": [],
        }

    data.setdefault("name", "personal")
    data.setdefault("interface", {}).setdefault("displayName", "Personal")
    plugins = [p for p in data.get("plugins", []) if p.get("name") != plugin_name]
    plugins.append(
        {
            "name": plugin_name,
            "source": {
                "source": "local",
                "path": f"./.agents/plugins/plugins/{plugin_name}",
            },
            "policy": {
                "installation": "AVAILABLE",
                "authentication": "ON_INSTALL",
            },
            "category": "Productivity",
        }
    )
    data["plugins"] = plugins

    marketplace_path.parent.mkdir(parents=True, exist_ok=True)
    marketplace_path.write_text(
        json.dumps(data, ensure_ascii=False, indent=2) + "\n"
    )


home = Path(os.environ["HOME"]).expanduser()
plugin_src = Path(os.environ["NEICAN_PRO_PLUGIN_SRC"]).resolve()
manifest_path = plugin_src / ".codex-plugin" / "plugin.json"
manifest = json.loads(manifest_path.read_text())

plugin_name = manifest["name"]
version = manifest["version"]

installed_plugin = home / ".agents" / "plugins" / "plugins" / plugin_name
marketplace_path = home / ".agents" / "plugins" / "marketplace.json"
config_path = home / ".codex" / "config.toml"
cache_plugin = home / ".codex" / "plugins" / "cache" / "personal" / plugin_name / version

copy_plugin(plugin_src, installed_plugin)
copy_plugin(plugin_src, cache_plugin)
update_marketplace(marketplace_path, plugin_name)
update_config(config_path, plugin_name, home)

print(f"已安装 plugin: {installed_plugin}")
print(f"已更新 marketplace: {marketplace_path}")
print(f"已更新 Codex config: {config_path}")
print(f"已刷新 Codex cache: {cache_plugin}")
PY

echo "安装完成。建议继续运行: ./scripts/verify-install.sh"
