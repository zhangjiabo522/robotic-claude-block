# Claude / Anthropic Linux 一键拦截脚本

脚本文件为 [`block_claude.sh`](block_claude.sh)。默认使用国内 GitHub Raw 镜像 `gh-proxy.com` 拉取仓库名单，同时直接获取 Anthropic 官方 `bots.json` 和 `/.well-known/sail` 动态 feed。脚本会校验下载内容，防止镜像返回错误页面或未经核对的地址。

## 安装

```bash
chmod +x block_claude.sh
sudo ./block_claude.sh install
```

脚本会自动选择可用的 `nftables`，没有 nftables 时使用 `iptables` + `ip6tables`。

默认行为如下：

- 拦截仓库 IP、ClaudeBot、Claude-User、Claude-SearchBot 和 Claude-Agent 官方地址
- 自动识别 Nginx 或 Apache，并只在正确的 `http`、`server` 或 Apache 配置上下文写入标记块
- 匹配 Claude/Anthropic User-Agent、Referer、Origin 时返回中英双语 HTTP 403 页面
- 其他端口对名单 IP 丢弃
- 保存状态到 `/etc/claude-block`
- systemd 系统启用开机恢复
- 重复执行安全更新规则，不重复植入配置，更新失败时回滚已写入的网页配置

## 国内服务器镜像

默认镜像为：

```text
https://gh-proxy.com/https://raw.githubusercontent.com
```

自定义 Raw 镜像基址。脚本会在基址后追加 `geri4/robotic/main/data/ips.txt`：

```bash
sudo MIRROR_BASE=https://YOUR-MIRROR.example ./block_claude.sh update

# 或使用命令参数
sudo ./block_claude.sh update --mirror https://YOUR-MIRROR.example
```

只使用离线内置快照：

```bash
sudo ./block_claude.sh install --offline
```

直接访问 GitHub：

```bash
sudo ./block_claude.sh install --direct
```

## 常用选项

```bash
# 只安装 IP 防火墙，不修改 Nginx/Apache
sudo ./block_claude.sh install --firewall-only

# 所有端口都丢弃名单 IP，80/443 不返回网页
sudo ./block_claude.sh install --strict

# 把 DNS 名单中的第三方依赖域名也作为 Referer/Origin 拦截项
sudo ./block_claude.sh install --all-domains

# 添加自定义来源域名，每行一个
sudo ./block_claude.sh update --domains domains.txt

# 查看、检查、更新、卸载
sudo ./block_claude.sh status
sudo ./block_claude.sh test
sudo ./block_claude.sh update
sudo ./block_claude.sh uninstall
```

`--strict` 与双语页面互斥。要让浏览器收到双语拦截页，保留默认模式并使用 Nginx 或 Apache。IP 层拦截只能丢弃连接，不能在连接已经被丢弃后再返回页面。脚本不会把代理、转发或出站流量加入主机输入规则。

## 离线预览

不会修改系统：

```bash
./block_claude.sh preview /tmp/claude-preview --offline
```

预览目录包含 `firewall.nft`、`ipv4.restore`、`ipv6.restore`、`nginx-http.inc`、`nginx-server.inc`、`apache.inc`、`prefixes.txt` 和 `domains.txt`。

## 兼容性

脚本使用 Python 3.8+、curl、nftables 或 iptables。适用于常见 Debian/Ubuntu、RHEL/CentOS/Rocky/Alma、Fedora、Arch 等 Linux 环境。网页配置会先测试，失败时回滚已经写入的配置。若缺少 curl，可用 `--offline` 使用脚本内置快照。

脚本只修改自己创建的标记块、`claude_block_v2` nft 表或 `CLAUDE_BLOCK_V2` iptables 链。配置文件使用临时文件和原子替换，并拒绝符号链接路径。卸载会移除这些内容，不会清空用户其他防火墙规则。`uninstall-firewall` 仅暂停 IP 层规则并保留网页配置。

## 数据来源

- [robotic 仓库](https://github.com/geri4/robotic)
- [Claude crawler feed](https://claude.com/crawling/bots.json)
- [Claude Agent sail feed](https://claude.com/.well-known/sail)
- [Anthropic IP 地址文档](https://platform.claude.com/docs/en/api/ip-addresses)
- [Claude Desktop 网络要求](https://code.claude.com/docs/en/desktop#network-access-requirements)
