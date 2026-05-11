# AGENTS.md

## 项目目标

这个 repo 是 `neican-pro` Codex Personal Plugin 的朋友版发布包。它的目标是让另一个 Codex 用户 clone repo 后，可以让 Codex 读取本文件并完成本机安装。

## 安装规则

当用户要求安装本 repo 的 plugin 时，优先执行：

```bash
./scripts/install-codex.sh
./scripts/verify-install.sh
```

不要只复制 `plugins/neican-pro` 目录，也不要只改 `marketplace.json`。Codex Personal Plugin 必须同时完成三层：

- `~/.agents/plugins/marketplace.json` 里有 `neican-pro` 条目。
- `~/.codex/config.toml` 里有 `[plugins."neican-pro@personal"]` 且 `enabled = true`。
- `~/.codex/plugins/cache/personal/neican-pro/<version>/` 下有 cache 副本。

## 验证规则

安装后必须运行：

```bash
./scripts/verify-install.sh
```

如果用户要求验证线上数据访问，再运行：

```bash
./scripts/verify-install.sh --live
```

## 能力边界

`neican-pro` 是读者侧 plugin，只读公开 API 和公开目录字段。不要用它读取 Notion / Readwise 内部全文，不要写回数据库，不要把它当作内参编辑或运营提醒 workflow。

## 文档语言

本 repo 面向 Codex / agent / skill / plugin 的说明文档默认使用中文。命令、路径、配置键、API 字段和包名保持原文。
