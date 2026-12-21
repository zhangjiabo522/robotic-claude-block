# Claude / Anthropic Linux 拦截工具

这是一个基于 [geri4/robotic](https://github.com/geri4/robotic) 的 Linux 一键拦截扩展。

原始项目作者是 **geri4（Harry Ying）**。原仓库中的 IP 名单、nftables 规则和 Cloudflare 导出继续保留，本仓库新增双语安装脚本和域名、IP、ASN 盘点资料。

## 直接下载并安装

国内服务器可以复制下面整段命令。脚本是单文件交付，不需要另外下载 `.py` 文件。启动时会自动安装缺失的 Python 3、curl 和 nftables，支持 apt、dnf、yum、pacman、apk、zypper。

```bash
curl -fL --proto '=https' --proto-redir '=https' \
  -o block_claude.sh \
  'https://gh-proxy.com/https://github.com/zhangjiabo522/robotic-claude-block/raw/refs/heads/main/block_claude.sh' \
&& chmod +x block_claude.sh \
&& sudo ./block_claude.sh install --cn
```

GitHub 原站下载方式如下。

```bash
curl -fL --proto '=https' --proto-redir '=https' \
  -o block_claude.sh \
  'https://github.com/zhangjiabo522/robotic-claude-block/raw/refs/heads/main/block_claude.sh' \
&& chmod +x block_claude.sh \
&& sudo ./block_claude.sh install --direct
```

直接安装到 `/usr/local/sbin` 可以使用下面的命令。

```bash
sudo install -d -m 0755 /usr/local/sbin \
&& curl -fL --proto '=https' --proto-redir '=https' \
  -o /tmp/block_claude.sh \
  'https://gh-proxy.com/https://github.com/zhangjiabo522/robotic-claude-block/raw/refs/heads/main/block_claude.sh' \
&& sudo install -m 0755 /tmp/block_claude.sh /usr/local/sbin/block_claude.sh \
&& sudo /usr/local/sbin/block_claude.sh install --cn
```

## 常用命令

```bash
# 查看当前状态
sudo ./block_claude.sh status

# 检查防火墙与网站配置
sudo ./block_claude.sh test

# 更新仓库名单、ClaudeBot 和 Claude-Agent 地址
sudo ./block_claude.sh update --cn

# 网络受限时使用内置快照
sudo ./block_claude.sh install --offline

# 只启用 IP 防火墙，不修改 Nginx 或 Apache
sudo ./block_claude.sh install --firewall-only

# 所有端口都丢弃名单 IP
sudo ./block_claude.sh install --strict

# 同时拦截 DNS 盘点中的第三方来源域名
sudo ./block_claude.sh install --all-domains

# 暂停 IP 层规则，保留网站配置和本地状态
sudo ./block_claude.sh uninstall-firewall

# 删除本工具创建的防火墙、网页配置和开机服务
sudo ./block_claude.sh uninstall
```

默认模式下，Nginx 和 Apache 会匹配 Claude/Anthropic User-Agent、Referer、Origin 以及名单 IP，并返回中英双语 HTTP 403 页面。没有检测到 Web 服务时，名单 IP 会在所有端口丢弃。

## 国内镜像

脚本默认使用下面的 Raw 镜像获取仓库名单。

```text
https://gh-proxy.com/https://raw.githubusercontent.com
```

自定义镜像需要提供 Raw 基址，脚本会自动追加 `geri4/robotic/main/data/ips.txt`。

```bash
sudo MIRROR_BASE=https://YOUR-MIRROR.example ./block_claude.sh update
sudo ./block_claude.sh update --mirror https://YOUR-MIRROR.example
```

镜像内容会先进行格式检查。镜像返回错误页面或地址内容异常时，脚本保留已保存的名单或使用内置快照。

## 预览配置

预览不会修改系统。

```bash
./block_claude.sh preview /tmp/claude-preview --offline
find /tmp/claude-preview -maxdepth 1 -type f -print
```

## 文件说明

- [`block_claude.sh`](block_claude.sh) 双语一键安装脚本
- [`BLOCK_CLAUDE_README.md`](BLOCK_CLAUDE_README.md) 脚本详细说明
- [`docs/claude_domain_report.md`](docs/claude_domain_report.md) 域名、IP、ASN 盘点报告
- [`docs/claude_domain_inventory.csv`](docs/claude_domain_inventory.csv) 域名 DNS 和 ASN CSV
- [`docs/claude_dns_inventory.json`](docs/claude_dns_inventory.json) 完整 DNS/IP/ASN JSON
- [`docs/claude_bots.json`](docs/claude_bots.json) 官方 ClaudeBot 地址
- [`docs/claude_sail.toml`](docs/claude_sail.toml) 官方 Claude Sail 地址
- [`ATTRIBUTION.md`](ATTRIBUTION.md) 原作者署名与上游说明

## 数据来源

- [geri4/robotic](https://github.com/geri4/robotic)
- [Claude crawler feed](https://claude.com/crawling/bots.json)
- [Claude Sail feed](https://claude.com/.well-known/sail)
- [Claude Platform IP addresses](https://platform.claude.com/docs/en/api/ip-addresses)
- [Claude Desktop network requirements](https://code.claude.com/docs/en/desktop#network-access-requirements)

## 兼容性

脚本需要 Python 3.8 或更高版本。首次安装会自动补齐 Python 3、curl 和防火墙工具。支持常见 Debian、Ubuntu、RHEL、CentOS、Rocky、Alma、Fedora、Arch、Alpine 和 openSUSE 系统。

配置只写入本工具创建的标记块、`claude_block_v2` nftables 表或 `CLAUDE_BLOCK_V2` iptables 链。网站配置会先校验，失败时回滚已写入内容。
