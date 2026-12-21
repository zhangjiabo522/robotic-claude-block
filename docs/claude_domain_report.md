# Claude / Anthropic 域名、IP、ASN盘点

查询时间为 **2026-12-21T20:39:17Z UTC**。域名 A/AAAA/CNAME 通过 Cloudflare DNS-over-HTTPS 查询。IP 到 ASN 的对应关系通过 Team Cymru DNS 查询。DNS 记录、CDN 路由和 ASN 会变化，下面是可复核的快照。

## 1. 本地仓库

- 仓库：`https://github.com/geri4/robotic`
- 本地路径：`/home/icy/Documents/Codex/2026-12-22/https-github-com-geri4-robotic-https/repo-robotic`
- 提交：`de5a80dbbee068fcfc524dd39e0ab44c615cfe44`（`fix: #1`）
- 文件：`README.md`、`anthropic.nft`、`data/anthropic.json`、`data/ips.txt`、`data/update.py`、`cloudflare/*`
- 校验：`python3 data/update.py --check` 输出 `Exports match data/anthropic.json`

仓库定位是封锁 Anthropic 源网络。它记录了 5 个 Anthropic 注册 ASN、爬虫 feed 和官方服务出口 CIDR，不是完整的域名枚举器。数据源字段包括 ARIN RDAP、RIPE Stat、`claude.com/crawling/bots.json` 和 Claude Platform IP 文档，详见仓库的 `data/update.py`。

## 2. 官方第一方域名集合

Claude Desktop 官方文档给出的宽泛集合为 `anthropic.com`、`*.anthropic.com`、`claude.ai`、`*.claude.ai`、`claude.com`、`*.claude.com`、`claude.app`、`*.claude.app`、`*.claudeusercontent.com`、`*.claudemcpcontent.com`。文档同时给出缩小后的具体主机列表，包括 `api.anthropic.com`、`s-cdn.anthropic.com`、`assets-proxy.anthropic.com`、`a.claude.ai`、`assets.claude.ai`、`downloads.claude.ai`、`*.livepreview.claude.ai`、`platform.claude.com`、`sso.claude.com` 和 `*.livepreview.claude.app`。[官方 Desktop 网络要求](https://code.claude.com/docs/en/desktop#network-access-requirements)

下面是本次解析到的第一方精确主机。表中也保留了 `a-api.anthropic.com`、`a-cdn.anthropic.com` 等运行中观察到的第一方别名，便于排查实际流量。通配符代表动态生成的子域，无法通过一次 DNS 查询列出“全部”。

| 域名 | A / AAAA | ASN |
|---|---|---|
| `anthropic.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `api.anthropic.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `s-cdn.anthropic.com` | 34.54.194.141 | AS396982 |
| `assets-proxy.anthropic.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `mcp-proxy.anthropic.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `a-api.anthropic.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `a-cdn.anthropic.com` | 34.36.57.103 | AS396982 |
| `claude.ai` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `a.claude.ai` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `assets.claude.ai` | 34.120.108.227 | AS396982 |
| `downloads.claude.ai` | 35.190.46.17<br>2600:1901:0:b25e:: | AS396982 |
| `releases.claude.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `platform.claude.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `sso.claude.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `claude.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `claude.app` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `code.claude.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `bridge.claudeusercontent.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `claudeusercontent.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `www.claudeusercontent.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `claudemcpcontent.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `www.anthropic.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `docs.anthropic.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `support.claude.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `status.anthropic.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `www-cdn.anthropic.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `assets.claude.com` | 160.79.104.10<br>2607:6bc0::10 | AS399358 |
| `statsig.anthropic.com` | 无 A/AAAA | — |

历史证书透明度记录还会包含 staging、test 和内部服务名。它们没有纳入这份运行清单，避免把历史或内部主机误当成当前放行项。

`statsig.anthropic.com` 出现在 Anthropic 官方帮助中心的批准域名列表中，但本次 DoH 查询没有返回 A、AAAA 或 CNAME。[官方帮助中心](https://support.claude.com/en/articles/12111783-create-and-edit-files-with-claude#approved-network-domains)

补充的官方 Claude Code 主机还包括 `mcp-proxy.anthropic.com`、`bridge.claudeusercontent.com`、`*.frame.claudeusercontent.com`、`code.claude.com` 和 `releases.claude.com`。[Claude Code 网络配置](https://code.claude.com/docs/en/network-config#network-access-requirements)

## 3. Claude-Agent、ClaudeBot 和 Claude-User 出口 IP

官方 `/.well-known/sail` 文件在本次查询中给出 81 个 prefix，其中 66 个属于 `agentic-browser-use`，14 个属于 `crawling`，1 个属于 `crawling-web-fetch`。其中 80 个解析到 AS396982 Google Cloud Platform，`216.73.216.0/22` 解析到 AS16509 Amazon。原始文件和 ASN 解析结果已保存到 [`claude_sail.toml`](claude_sail.toml) 与 [`claude_sail_inventory.json`](claude_sail_inventory.json)。[官方 sail 文件](https://claude.com/.well-known/sail)

官方爬虫 feed 目前给出 15 个 prefix，完整原文在 [`claude_bots.json`](claude_bots.json)。[官方 bots.json](https://claude.com/crawling/bots.json)

## 4. 仓库中的注册 ASN 与 CIDR

| ASN | 注册名 | 仓库当前路由 |
|---:|---|---|
| AS4167 | `AP-2440-4167` | 当前未观察到 prefix |
| AS60808 | `AP-2440-60808` | 209.249.57.0/24 |
| AS399358 | `ANTHROPIC` | 160.79.104.0/23, 2607:6bc0::/48, 2607:6bc0:11::/48 |
| AS400243 | `ANTHROPIC-2` | 当前未观察到 prefix |
| AS401551 | `ANTHROPIC-3` | 当前未观察到 prefix |

仓库的服务出口 prefix 为 `153.61.208.0/20` 和 `160.79.104.0/21`。前者当前路由到 AS396982 Google Cloud Platform，后者路由到 AS399358 Anthropic。仓库爬虫清单还包含 `34.152.124.140/32`、`34.153.21.190/32`、`34.162.27.34/32`、`34.162.86.102/32`、`34.162.90.102/32`、`34.162.111.78/32`、`34.162.153.71/32`、`34.162.191.81/32`、`34.162.230.222/32`、`34.162.244.71/32`、`34.186.252.4/32`、`136.79.143.251/32`、`136.83.20.215/32`、`153.61.208.192/27` 和 `216.73.216.0/22`。

Claude Platform 官方 IP 页面当前列出的 Anthropic 出口为 `160.79.104.0/21`、`153.61.208.0/20`，入口为 `160.79.104.0/23`、`153.61.224.0/22` 和 IPv6 `2607:6bc0::/48`，并列出已弃用的旧地址。[官方 IP 地址页面](https://platform.claude.com/docs/en/api/ip-addresses)

## 5. 官方文档列出的第三方依赖域名

这些域名不是 Anthropic 自有网段，是否需要放行取决于功能。完整 A/AAAA/CNAME/ASN 快照在 [`claude_domain_inventory.csv`](claude_domain_inventory.csv)，共 32 个第三方精确主机。

| 功能 | 域名 |
|---|---|
| 登录检查 | `hcaptcha.com`、`*.hcaptcha.com`、`challenges.cloudflare.com` |
| 插件与源码 | `github.com`、`api.github.com`、`raw.githubusercontent.com`、`objects.githubusercontent.com`、`registry.npmjs.org`、`npmjs.com`、`npmjs.org`、`pypi.org`、`files.pythonhosted.org`、`pythonhosted.org`、`crates.io`、`index.crates.io`、`static.crates.io` |
| 文件和云服务 | `storage.googleapis.com` |
| 遥测 | `http-intake.logs.us5.datadoghq.com`、`browser-intake-us5-datadoghq.com` |
| 工具与字体 | `www.google.com`、`*.gstatic.com`、`fonts.googleapis.com`、`fonts.gstatic.com`、`cdnjs.cloudflare.com`、`cdn.jsdelivr.net`、`cdn.tailwindcss.com`、`code.jquery.com`、`unpkg.com`、`cdn.plot.ly` |
| 系统更新 | `archive.ubuntu.com`、`security.ubuntu.com`、`ports.ubuntu.com`、`formulae.brew.sh` |

官方 Claude Desktop 防火墙页还列出了 `browser-intake-*`、Sentry 旧版本主机、插件市场主机和用户配置的 MCP/OTLP 主机。它们属于按版本、功能或租户变化的动态项，应以应用导出的 Egress 清单为最终准据。[官方 Firewall rules](https://claude.com/docs/third-party/claude-desktop/firewall)

## 6. 交付文件

- [`claude_domain_inventory.csv`](claude_domain_inventory.csv)：60 个精确域名的 A、AAAA、CNAME、ASN 和角色
- [`claude_dns_inventory.json`](claude_dns_inventory.json)：同一批域名的完整原始快照和 181 个唯一 IP 的 ASN 查询结果
- [`claude_sail.toml`](claude_sail.toml)：官方 Claude-Agent/ClaudeBot/Claude-User 出口 feed
- [`claude_sail_inventory.json`](claude_sail_inventory.json)：81 个 sail prefix 的 ASN 解析
- [`claude_bots.json`](claude_bots.json)：官方爬虫 IP feed
- [`repo_prefix_inventory.csv`](repo_prefix_inventory.csv)：仓库注册 ASN、服务 prefix、爬虫 prefix 汇总
