# neican API / CLI 参考

## 默认 API

```text
https://seriousai.candobear.com/api/v1
```

## CLI 命令

```bash
neican latest --json
neican issues --json
neican issue <issueId> --json
neican items --json
neican item <itemId> --json
neican tags --json
neican search "<query>" --limit 10 --json
```

支持覆盖 API base：

```bash
NEICAN_API_BASE=http://127.0.0.1:4321/api/v1 neican latest --json
neican latest --api-base http://127.0.0.1:4321/api/v1 --json
```

## Endpoint

```text
GET /meta.json
GET /issues.json
GET /issues/latest.json
GET /issues/{id}.json
GET /items.json
GET /items/{id}.json
GET /tags.json
GET /openapi.json
```

## Issue summary 字段

- `id`
- `date`
- `issueNo`
- `title`
- `insight`
- `path`
- `itemCount`

## Issue detail 字段

- `id`
- `date`
- `issueNo`
- `title`
- `insight`
- `path`
- `itemCount`
- `sections[]`

`sections[]` 包含：

- `title`
- `summary`
- `items[]`

## Item 字段

- `id`
- `title`
- `author`
- `reason`
- `quality`
- `tomatoes`
- `sourceName`
- `sourceUrl`
- `accessUrl`
- `accessKind`
- `accessLabel`
- `tags`
- `issueId`
- `issueNo`
- `issueTitle`
- `issueDate`
- `issuePath`
- `sectionTitle`
- `sectionSummary`
- `path`
- `order`

## 链接语义

- `accessUrl`：AI 内参阅读入口。标题主链接和阅读入口优先使用这个字段。
- `accessKind` / `accessLabel`：区分 `public` / `公开阅读` 与 `subscriber` / `订阅专享`。
- `sourceUrl`：原文来源链接。它是元数据，不是 AI 内参阅读入口。

## 已知错误边界

当前静态站对不存在的 `/issues/{id}.json` 或 `/items/{id}.json` 可能返回 HTML 页面，而不是 JSON 404。CLI 会表现为 JSON 解析错误。

规避方式：

1. 模糊查询时先运行 `neican issues --json` 或 `neican search "<query>" --json`。
2. 只对确认存在的 `issueId` / `itemId` 调用详情命令。

## 数据边界

API v1 只返回公开站允许展示的目录字段，不返回 Readwise 内部链接、全文、三级笔记、概念网络、订阅者正文或内部加工材料。
