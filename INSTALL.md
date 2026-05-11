# 安装说明

这个仓库采用“发布包 repo + 本机 Personal Plugin 安装”的方式。

安装脚本会把 `plugins/neican-pro` 安装到当前用户自己的 Codex 环境中，并同时完成三层配置：

1. `~/.agents/plugins/marketplace.json`
2. `~/.codex/config.toml`
3. `~/.codex/plugins/cache/personal/neican-pro/<version>/`

这三层都完成后，Codex 才能稳定发现并启用这个 Personal Plugin。

## 一键安装

```bash
./scripts/install-codex.sh
./scripts/verify-install.sh
```

安装脚本是幂等的，可以重复执行。重复执行时会覆盖本 plugin 的已安装副本和 cache 副本，但不会删除其他 plugin。

## 安装后验证

```bash
./scripts/verify-install.sh
```

如果你还想验证公开 API 能否访问：

```bash
./scripts/verify-install.sh --live
```

`--live` 会调用 `neican latest --json`，因此需要网络可访问 `https://seriousai.candobear.com/api/v1`。

## 卸载

```bash
./scripts/uninstall-codex.sh
```

卸载脚本会移除：

- `~/.agents/plugins/plugins/neican-pro`
- `~/.codex/plugins/cache/personal/neican-pro`
- `~/.agents/plugins/marketplace.json` 里的 `neican-pro` 条目
- `~/.codex/config.toml` 里的 `[plugins."neican-pro@personal"]`

它不会删除你的 Codex、其他 plugin、其他 marketplace 配置或这个 Git 仓库。

## 常见问题

### Codex 里看不到 plugin

先运行：

```bash
./scripts/verify-install.sh
```

如果三层检查都通过，重启 Codex 或开启新会话。Codex 对插件列表和 skill 列表可能有缓存。

### `neican` 命令不存在

正常情况下 wrapper 会自动使用：

```bash
npx --yes @howieserious/neican@latest
```

如果你的机器没有 `npx`，可以先安装 Node.js，或手动安装 CLI：

```bash
npm install -g @howieserious/neican
```

### 这个 plugin 需要 Notion 或 Readwise 吗

不需要。`neican-pro` 是读者侧插件，只访问公开 API。它不是《AI 内参》的编辑、写回、运营提醒 workflow。
