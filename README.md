# 内参 pro Codex Plugin

这是《serious AI 内参》的读者侧 Codex Personal Plugin 发布包。

它把 `neican` CLI 和公开只读 API 封装成 Codex 可调用的 `neican-reader` skill，让 Codex 可以查询最新一期、历史期数、公开阅读条目、订阅专享入口、标签和主题阅读路线。

## 快速安装

```bash
git clone https://github.com/howie-serious/neican-pro-codex-plugin.git
cd neican-pro-codex-plugin
./scripts/install-codex.sh
./scripts/verify-install.sh
```

如果你是在 Codex 里打开这个仓库，可以直接说：

```text
请读取 AGENTS.md，并安装这个 repo 里的 neican-pro Codex plugin。
```

安装完成后，重启 Codex 或开启一个新会话，再尝试：

```text
使用 $neican-reader 查询最新《serious AI 内参》，并给我今日导读。
```

## 它能做什么

- 查看最新一期或指定期数的 AI 内参目录。
- 搜索某个主题、人物、公司、工具或标签。
- 生成公开阅读清单、订阅专享入口清单和主题阅读路线。
- 根据公开目录字段整理读者侧导读。

## 数据边界

本 plugin 只读取公开目录字段：

- 标题、作者、期数、日期、主题分组。
- Howie 的阅读理由。
- 来源名称和 `sourceUrl`。
- AI 内参入口 `accessUrl`。
- 入口类型 `accessKind` / `accessLabel`。
- 标签、质量分和番茄字段。

本 plugin 不读取 Notion / Readwise 内部全文，不读取三级笔记或概念网络，也不会写回任何数据库。

## 依赖

- 已安装 Codex。
- 本机有 `python3`，用于安装脚本。
- 本机有全局 `neican` 命令，或有 `node` / `npx`。如果没有全局 `neican`，skill 内的 wrapper 会自动尝试：

```bash
npx --yes @howieserious/neican@latest
```

## 仓库结构

```text
.agents/plugins/marketplace.json      # repo 级 marketplace 描述
plugins/neican-pro/                   # plugin 源码
scripts/install-codex.sh              # 安装到当前用户的 Codex Personal Plugin
scripts/verify-install.sh             # 验证 marketplace / config / cache / CLI
scripts/uninstall-codex.sh            # 从当前用户 Codex 中移除
```

## 相关链接

- AI 内参网站：https://seriousai.candobear.com/
- API base：https://seriousai.candobear.com/api/v1
