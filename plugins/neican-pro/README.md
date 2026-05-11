# 内参 pro

`内参 pro` 是《serious AI 内参》的读者侧 personal plugin。它通过 `neican` CLI 和公开只读 API 查询最新期数、历史期数、文章条目、标签和搜索结果，帮助读者生成导读、主题阅读路线、公开阅读清单和订阅专享入口清单。

## 包含

- `neican-reader`：读者侧查询与导读 skill。

## 数据边界

本 plugin 只读取公开目录字段，不读取 Notion / Readwise 内部全文，不读取三级笔记或概念网络，也不写回任何数据库。

## 依赖

优先使用本机已安装的 `neican` 命令。如果找不到全局命令，skill 内的 wrapper 会尝试使用：

```bash
npx --yes @howieserious/neican@latest
```

## 典型用法

- “查看最新一期 AI 内参”
- “搜索内参里关于 agent workflow 的文章”
- “列出最近的开放阅读文章”
- “按标签整理一份 AI 硬件主题阅读路线”
