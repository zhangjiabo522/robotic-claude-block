# Claude / Anthropic Linux 一键拦截脚本

脚本为 [`block_claude.sh`](block_claude.sh)。原始项目作者为 **geri4（Harry Ying）**，上游地址是 [github.com/geri4/robotic](https://github.com/geri4/robotic)。

## 复制即用

```bash
curl -fL --proto '=https' --proto-redir '=https' \
  -o block_claude.sh \
  'https://gh-proxy.com/https://raw.githubusercontent.com/zhangjiabo522/robotic-claude-block/main/block_claude.sh' \
&& chmod +x block_claude.sh \
&& sudo ./block_claude.sh install --cn
```

脚本是单文件交付，不需要另外下载 `.py` 文件。启动时会自动安装缺失的 Python 3、curl 和 nftables，支持 apt、dnf、yum、pacman、apk、zypper。也可以先下载再检查。

```bash
curl -fL --proto '=https' --proto-redir '=https' \
  -o block_claude.sh \
  'https://gh-proxy.com/https://raw.githubusercontent.com/zhangjiabo522/robotic-claude-block/main/block_claude.sh'
chmod +x block_claude.sh
./block_claude.sh --help
sudo ./block_claude.sh install --cn
```

## 功能

- nftables 或 iptables 加 ip6tables
- ClaudeBot、Claude-SearchBot、Claude-User、Claude-Agent 特征
- Claude/Anthropic User-Agent、Referer、Origin 匹配
- Nginx 全部 `server` 块和 Apache 虚拟主机
- IPv4、IPv6、CIDR 和官方动态地址
- 中英双语 HTTP 403 页面
- 国内 Raw 镜像和离线内置快照
- systemd 或 init 开机恢复
- 原子替换、配置校验、失败回滚

## 常用命令

```bash
sudo ./block_claude.sh status
sudo ./block_claude.sh test
sudo ./block_claude.sh update --cn
sudo ./block_claude.sh install --offline
sudo ./block_claude.sh install --firewall-only
sudo ./block_claude.sh install --strict
sudo ./block_claude.sh install --all-domains
sudo ./block_claude.sh uninstall-firewall
sudo ./block_claude.sh uninstall
```

默认模式会让 Web 服务返回双语 403 页面。`--strict` 会让所有端口直接丢弃名单 IP。

## 国内镜像

```bash
sudo MIRROR_BASE=https://YOUR-MIRROR.example ./block_claude.sh update
sudo ./block_claude.sh update --mirror https://YOUR-MIRROR.example
```

## 预览

```bash
./block_claude.sh preview /tmp/claude-preview --offline
```

预览目录包括 nftables、iptables、Nginx、Apache、域名和地址文件。
