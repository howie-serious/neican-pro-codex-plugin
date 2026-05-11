---
name: neican-reader
description: 用于查询、检索和整理《serious AI 内参》的公开只读目录。当用户想看最新一期、查找某个主题/标签/文章、生成阅读清单、区分公开阅读和订阅专享入口，或围绕 AI 内参公开 API / neican CLI 做读者侧使用时使用；只读公开 API，不读取 Notion/Readwise 内部全文，不写回任何数据库。
---

# 内参读者 skill

## 使用场景

围绕《serious AI 内参》的读者侧查询和导读任务使用本 skill：

- 查看最新一期或指定期数的内参目录。
- 搜索某个主题、概念、人物、公司、工具或标签。
- 生成面向读者的阅读清单、开放阅读清单、订阅专享清单。
- 解释某篇内参条目的标题、阅读理由、来源、标签和入口类型。
- 基于公开目录整理趋势线索，例如最近几期都在关注哪些 agent / AI 硬件 / 教育话题。

本 skill 属于公开阅读入口层，不属于生产编辑层。不要用它清空 Folo、读取 Readwise 全文、加工三级笔记、提取概念网络、写回 Notion 或生成微信群阅读提醒。

## 数据边界

默认使用本机 `neican` CLI。它读取公开只读 API：

```text
https://seriousai.candobear.com/api/v1
```

公开 API 只返回目录字段：标题、作者、期数、日期、主题分组、Howie 的阅读理由、来源名称、`sourceUrl`、AI 内参入口 `accessUrl`、入口类型 `accessKind` / `accessLabel`、标签、质量分和番茄字段。

不要声称 API/CLI 已提供以下内容：

- Readwise Reader 内部链接。
- Notion / Reader 全文。
- 三级笔记正文。
- 概念网络正文。
- 订阅者专属正文或内部加工材料。

如果用户要全文或订阅者内容，输出可用的 `accessUrl` 入口并说明访问权限由对应页面控制。

## 命令入口

优先使用全局命令：

```bash
neican --help
```

如果当前环境找不到 `neican`，使用本 skill 内的 wrapper：

```bash
scripts/neican --help
```

wrapper 会优先调用全局 `neican`，找不到时回退到：

```bash
npx --yes @howieserious/neican@latest
```

默认给 agent 使用 `--json`，避免解析人类可读表格：

```bash
neican latest --json
neican issues --json
neican issue 260511 --json
neican items --json
neican item 260511-5 --json
neican tags --json
neican search "agent workflow" --limit 10 --json
```

需要 API 字段、endpoint 和错误边界时，读取 `references/neican-api-cli.md`。

## 工作流

### 1. 前置检查

先确认 CLI 可用：

```bash
command -v neican || true
neican --version
```

如果失败，改用 `scripts/neican --version`。如果 wrapper 也失败，说明需要安装 npm / npx 或直接用 HTTP API。

### 2. 最新一期

当用户说“今天”“最新一期”“看今天内参”时，直接读取最新一期，不按本地日期猜：

```bash
neican latest --json
```

输出时保留期号、日期、标题、今日洞察、主题分组和条目数量。按 API 返回顺序展示，不主观重排。

### 3. 指定期数

当用户给出 `YYMMDD`、期号或从 `issues` 中选出的 `id` 时：

```bash
neican issue <issueId> --json
```

不要用不存在的 ID 直接反复探测。当前线上静态站对不存在的 `issue/item` 可能返回 HTML，CLI 会报 JSON 解析错误。需要模糊匹配时，先读：

```bash
neican issues --json
```

确认存在的 `id` / `issueNo` 后再读取详情。

### 4. 主题搜索

当用户给出主题、关键词、人物、公司、工具或问题时：

```bash
neican search "<query>" --limit 10 --json
```

搜索结果来自公开条目的标题、标签、分组、作者、来源和阅读理由。它不是全文语义搜索，不要把未命中解释为内参没有讨论过该主题。

输出建议包含：

- 标题和条目 ID。
- 期数和日期。
- 分组。
- Howie 的阅读理由。
- 标签。
- `accessLabel` 和 `accessUrl`。

### 5. 标签和筛选

当用户要按标签、公开阅读、订阅专享、日期范围、来源或质量分筛选时，读取全集后本地过滤：

```bash
neican items --json
neican tags --json
```

筛选规则：

- 公开阅读：`accessKind === "public"` 或 `accessLabel === "公开阅读"`。
- 订阅专享：`accessKind === "subscriber"` 或 `accessLabel === "订阅专享"`。
- AI 内参入口：始终使用 `accessUrl`。
- 原文来源：只把 `sourceUrl` 当作元数据，不把它当成内参主入口。

### 6. 单篇条目

当用户给出 `itemId` 时，先确认 ID 来自搜索或列表，再读取：

```bash
neican item <itemId> --json
```

输出时不要补写原文摘要。只能基于条目字段解释这篇文章为什么被选入内参、属于哪一期、从哪里进入阅读。

## 输出规则

- 用中文回答，除非用户明确要求英文。
- 优先给读者可执行的清单：先读哪几篇、为什么、入口在哪里。
- 明确区分 `公开阅读` 和 `订阅专享`。
- Markdown 链接可以用于最终回答，但链接目标必须来自 `accessUrl` 或 `sourceUrl`，并标清用途。
- 不输出 Readwise、Notion 内部加工内容，也不编造全文摘要。
- 搜索或筛选结果为空时，说明查询范围只是公开目录字段，并建议换关键词、标签或扩大时间范围。

## 常见任务

### 生成今日导读

1. 运行 `neican latest --json`。
2. 按原分组输出每组 1-3 个重点条目。
3. 每条包含阅读理由、入口类型和链接。
4. 结尾给出“优先阅读顺序”，但不要改变原目录本身。

### 生成开放阅读清单

1. 运行 `neican items --json`。
2. 筛选 `accessKind === "public"`。
3. 按 `issueDate` 倒序、`order` 升序展示。
4. 每条只使用 `accessUrl` 作为阅读入口。

### 生成主题阅读路线

1. 运行 `neican search "<query>" --limit 20 --json`。
2. 必要时用 `neican tags --json` 找到更准确标签，再用 `items` 本地筛选。
3. 按时间或主题分组组织结果。
4. 给出“入门 / 深读 / 延伸”三段式清单时，必须说明这是基于公开目录字段的整理。
