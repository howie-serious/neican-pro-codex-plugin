#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PLUGIN_SRC="$ROOT_DIR/plugins/neican-pro"
LIVE_CHECK=0
SKIP_CLI=0

for arg in "$@"; do
  case "$arg" in
    --live)
      LIVE_CHECK=1
      ;;
    --skip-cli)
      SKIP_CLI=1
      ;;
    *)
      echo "未知参数: $arg" >&2
      echo "用法: ./scripts/verify-install.sh [--live] [--skip-cli]" >&2
      exit 2
      ;;
  esac
done

export NEICAN_PRO_PLUGIN_SRC="$PLUGIN_SRC"
export NEICAN_PRO_LIVE_CHECK="$LIVE_CHECK"
export NEICAN_PRO_SKIP_CLI="$SKIP_CLI"

python3 <<'PY'
import json
import os
import re
import subprocess
import sys
from pathlib import Path


def fail(message: str) -> None:
    print(f"验证失败: {message}", file=sys.stderr)
    raise SystemExit(1)


def ok(message: str) -> None:
    print(f"OK: {message}")


home = Path(os.environ["HOME"]).expanduser()
plugin_src = Path(os.environ["NEICAN_PRO_PLUGIN_SRC"]).resolve()
manifest = json.loads((plugin_src / ".codex-plugin" / "plugin.json").read_text())

plugin_name = manifest["name"]
version = manifest["version"]

installed_plugin = home / ".agents" / "plugins" / "plugins" / plugin_name
marketplace_path = home / ".agents" / "plugins" / "marketplace.json"
config_path = home / ".codex" / "config.toml"
cache_plugin = home / ".codex" / "plugins" / "cache" / "personal" / plugin_name / version
cache_manifest = cache_plugin / ".codex-plugin" / "plugin.json"

if not installed_plugin.exists():
    fail(f"安装目录不存在: {installed_plugin}")
ok(f"安装目录存在: {installed_plugin}")

if not marketplace_path.exists():
    fail(f"marketplace 不存在: {marketplace_path}")
marketplace = json.loads(marketplace_path.read_text())
entry = next((p for p in marketplace.get("plugins", []) if p.get("name") == plugin_name), None)
if not entry:
    fail("marketplace.json 里没有 neican-pro 条目")
if entry.get("source", {}).get("path") != f"./.agents/plugins/plugins/{plugin_name}":
    fail("marketplace.json 里的 source.path 不符合 Personal Plugin 安装约定")
ok("marketplace 条目正确")

if not config_path.exists():
    fail(f"Codex config 不存在: {config_path}")
config = config_path.read_text()
if "[marketplaces.personal]" not in config:
    fail("config.toml 缺少 [marketplaces.personal]")
plugin_header = re.escape(f'[plugins."{plugin_name}@personal"]')
plugin_match = re.search(
    rf"^{plugin_header}\s*$([\s\S]*?)(?=^\[|\Z)",
    config,
    flags=re.MULTILINE,
)
if not plugin_match:
    fail(f"config.toml 缺少 [plugins.\"{plugin_name}@personal\"]")
if not re.search(r"^\s*enabled\s*=\s*true\s*$", plugin_match.group(1), flags=re.MULTILINE):
    fail("config.toml 里的 neican-pro@personal 未设置 enabled = true")
ok("Codex config 已启用 neican-pro@personal")

if not cache_manifest.exists():
    fail(f"cache manifest 不存在: {cache_manifest}")
cache_data = json.loads(cache_manifest.read_text())
if cache_data.get("name") != plugin_name or cache_data.get("version") != version:
    fail("cache manifest 的 name/version 与源码不一致")
ok(f"Codex cache 存在: {cache_plugin}")

prompts = manifest.get("interface", {}).get("defaultPrompt", [])
if len(prompts) > 3:
    fail("plugin.json interface.defaultPrompt 超过 3 条")
ok("plugin manifest 基础结构正确")

if os.environ["NEICAN_PRO_SKIP_CLI"] == "1":
    ok("已跳过 CLI 检查")
else:
    cli = cache_plugin / "skills" / "neican-reader" / "scripts" / "neican"
    if not cli.exists():
        fail(f"neican wrapper 不存在: {cli}")
    version_result = subprocess.run(
        [str(cli), "--version"],
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        timeout=60,
    )
    if version_result.returncode != 0:
        fail("neican wrapper 不可用。请安装 node/npx，或运行 npm install -g @howieserious/neican")
    ok(f"neican wrapper 可用: {version_result.stdout.strip()}")

    if os.environ["NEICAN_PRO_LIVE_CHECK"] == "1":
        live_result = subprocess.run(
            [str(cli), "latest", "--json"],
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            timeout=90,
        )
        if live_result.returncode != 0:
            fail(f"线上 API 检查失败: {live_result.stderr.strip()}")
        payload = json.loads(live_result.stdout)
        if not payload.get("id") or not payload.get("sections"):
            fail("线上 API 返回结构不符合预期")
        ok(f"线上 API 可用，最新期数: {payload.get('id')}")

print("验证完成。重启 Codex 或开启新会话后即可使用 $neican-reader。")
PY
