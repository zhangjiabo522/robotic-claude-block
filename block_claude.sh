#!/bin/sh
# Claude Block 2.2 | 保存成文件后运行 / Save to a file before running.
# Original project and blocklist author / 原始项目与名单作者: geri4 (Harry Ying)
# Upstream / 上游: https://github.com/geri4/robotic
set -eu
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export PATH

install_python() {
    if [ "$(id -u)" -eq 0 ]; then SUDO=""; else
        if command -v sudo >/dev/null 2>&1; then SUDO=sudo
        else echo '需要 root 或 sudo 安装 Python / root or sudo is required to install Python' >&2; exit 1
        fi
    fi
    echo '正在自动安装 Python 3 / Installing Python 3 automatically'
    if command -v apt-get >/dev/null 2>&1; then
        $SUDO apt-get update
        $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y python3
    elif command -v dnf >/dev/null 2>&1; then $SUDO dnf install -y python3
    elif command -v yum >/dev/null 2>&1; then $SUDO yum install -y python3
    elif command -v pacman >/dev/null 2>&1; then $SUDO pacman -Sy --noconfirm python
    elif command -v apk >/dev/null 2>&1; then $SUDO apk add python3
    elif command -v zypper >/dev/null 2>&1; then $SUDO zypper --non-interactive install python3
    else echo '未识别包管理器，请手动安装 Python 3.8+ / Package manager not recognized, install Python 3.8+ manually' >&2; exit 1
    fi
}

if ! command -v python3 >/dev/null 2>&1 || ! python3 -I -c 'import sys;sys.exit(sys.version_info<(3,8))'; then
    install_python
fi
if ! command -v python3 >/dev/null 2>&1 || ! python3 -I -c 'import sys;sys.exit(sys.version_info<(3,8))'; then
    echo 'Python 3.8+ 自动安装失败 / Automatic Python 3.8+ installation failed' >&2
    exit 1
fi
exec python3 -I -X utf8 - "$0" "$@" <<'CLAUDE_BLOCK_PY'
# Claude Block 2.2 — self-contained host input and HTTP guard.
import os, sys, json, ipaddress, re, shutil, subprocess, tempfile, stat, hashlib
import glob, fcntl, datetime, signal, shlex
from pathlib import Path
from urllib.parse import urlsplit

SELF = Path(sys.argv[1]).resolve()
ARGS = sys.argv[2:]
CN_DEFAULT = True
ROOT = Path('/etc/claude-block')
BIN = Path('/usr/local/sbin/claude-block')
UNIT = Path('/etc/systemd/system/claude-block.service')
RC = Path('/etc/init.d/claude-block')
MAN = ROOT / 'state.json'
TABLE = 'claude_block_v2'
CHAIN = 'CLAUDE_BLOCK_V2'
MARK = 'managed-by-claude-block-v2'
REPO = 'https://raw.githubusercontent.com/geri4/robotic/main/data/ips.txt'
MIRROR = 'https://gh-proxy.com/https://raw.githubusercontent.com'
BOTS = 'https://claude.com/crawling/bots.json'
SAIL = 'https://claude.com/.well-known/sail'
BUNDLED = ['34.152.124.140/32', '34.153.21.190/32', '34.162.27.34/32', '34.162.86.102/32', '34.162.90.102/32', '34.162.111.78/32', '34.162.153.71/32', '34.162.191.81/32', '34.162.230.222/32', '34.162.244.71/32', '34.186.252.4/32', '136.79.143.251/32', '136.83.20.215/32', '153.61.208.0/20', '160.79.104.0/21', '209.249.57.0/24', '216.73.216.0/22', '2607:6bc0::/48', '2607:6bc0:11::/48']
AGENT = ['34.27.226.157', '34.28.61.235', '34.29.102.120', '34.29.203.212', '34.31.25.14', '34.31.137.78', '34.42.69.222', '34.44.223.19', '34.46.30.34', '34.55.36.247', '34.57.207.183', '34.58.66.81', '34.59.145.199', '34.59.182.128', '34.60.73.195', '34.61.163.125', '34.61.190.66', '34.63.68.49', '34.66.140.38', '34.66.255.143', '34.67.187.248', '34.68.65.207', '34.68.82.238', '34.68.107.159', '34.69.31.131', '34.70.177.231', '34.70.237.116', '34.71.48.211', '34.71.122.171', '34.71.184.131', '34.72.159.41', '34.72.182.152', '34.121.187.210', '34.122.81.133', '34.123.121.245', '34.123.136.126', '34.123.155.247', '34.132.87.226', '34.135.170.31', '34.171.207.92', '34.173.160.231', '35.192.5.137', '35.192.250.119', '35.193.153.136', '35.202.185.39', '35.223.1.109', '35.224.193.113', '35.225.109.0', '35.238.4.124', '35.238.18.75', '35.238.220.6', '35.253.47.110', '104.155.151.33', '104.197.132.70', '104.197.251.118', '136.71.21.147', '136.111.126.195', '136.112.51.247', '136.112.162.37', '136.112.250.199', '136.113.65.222', '136.113.104.86', '136.114.50.187', '136.114.243.224', '136.115.198.245', '153.61.208.16']
EXTERNAL = ['hcaptcha.com', 'challenges.cloudflare.com', 'storage.googleapis.com', 'registry.npmjs.org', 'github.com', 'api.github.com', 'raw.githubusercontent.com', 'objects.githubusercontent.com', 'http-intake.logs.us5.datadoghq.com', 'browser-intake-us5-datadoghq.com', 'formulae.brew.sh', 'www.google.com', 'gstatic.com', 'fonts.googleapis.com', 'fonts.gstatic.com', 'cdnjs.cloudflare.com', 'cdn.jsdelivr.net', 'cdn.tailwindcss.com', 'code.jquery.com', 'unpkg.com', 'cdn.plot.ly', 'npmjs.com', 'npmjs.org', 'pypi.org', 'files.pythonhosted.org', 'pythonhosted.org', 'crates.io', 'index.crates.io', 'static.crates.io', 'archive.ubuntu.com', 'security.ubuntu.com', 'ports.ubuntu.com']
PAGE = '<!doctype html><html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="robots" content="noindex,nofollow"><meta name="color-scheme" content="light dark"><title>403 · 访问已拦截 / Access blocked</title><style>*{box-sizing:border-box}body{margin:0;min-height:100vh;min-height:100svh;display:grid;place-items:center;padding:24px;background:#f3f4f1;color:#1b2c32;font:16px/1.65 system-ui,-apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif}main{width:min(100%,620px);background:#fff;border:1px solid #d9e0de;border-radius:22px;box-shadow:0 18px 50px #1838310b;padding:clamp(24px,6vw,52px)}header{display:flex;align-items:center;gap:14px;font:600 14px/1.3 ui-monospace,monospace;letter-spacing:.08em;color:#a53a20}i{display:block;width:32px;height:32px;border-radius:50%;border:3px solid currentColor;position:relative}i:after{content:"";position:absolute;inset:12px 4px auto;height:3px;background:currentColor;border-radius:2px}h1{margin:28px 0 24px;font-size:clamp(28px,6vw,42px);line-height:1.28;letter-spacing:-.02em}h1 span{display:block;font-size:.7em;font-weight:500;color:#54666e}p{margin:12px 0}p[lang]{color:#54666e}footer{border-top:1px solid #dae2df;margin-top:30px;padding-top:20px;font-size:14px}footer span{display:block;color:#54666e}@media(prefers-color-scheme:dark){body{background:#10181c;color:#edf4f6}main{background:#19262c;border-color:#35454c}header{color:#ffad91}h1 span,p[lang],footer span{color:#b4c5ca}footer{border-color:#35454c}}</style></head><body><main><header><i aria-hidden="true"></i>HTTP 403 / FORBIDDEN</header><h1>访问已拦截<span lang="en">Access blocked</span></h1><p>本站限制来自 Claude 或 Anthropic 的访问。此请求的来源地址、浏览器标识或来源网站符合拦截规则。</p><p lang="en">This site restricts traffic from Claude and Anthropic. The source IP address, user agent or referring site matched a blocking rule.</p><footer>如有疑问，请联系网站管理员。<span lang="en">If you think this is a mistake, contact the site administrator.</span></footer></main></body></html>'
ZONES = ['anthropic.com','claude.ai','claude.com','claude.app','claudeusercontent.com','claudemcpcontent.com']
UA = r'(?:^|[^a-z0-9_-])(?:ClaudeBot|Claude-SearchBot|Claude-User|Claude-Agent|anthropic-ai|Claude-Web|claude-crawler|Claude(?=/))(?:$|[^a-z0-9_-])'
HELP = """Claude Block 2.2  |  Linux 网站与主机拦截 / Website and host guard
  sh block_claude.sh install       安装或重新扫描全部站点 / Install or rescan sites
  claude-block update             刷新名单并重扫站点 / Refresh lists and sites
  claude-block apply-local        离线恢复防火墙 / Restore saved firewall
  claude-block uninstall-firewall  暂停 IP 层规则 / Temporarily remove IP rules
  claude-block status             查询覆盖范围和规则 / Show coverage and rules
  claude-block test               检查规则及站点配置 / Check rules and web configs
  claude-block uninstall          删除本工具的配置 / Remove managed settings
  sh block_claude.sh preview DIR   只生成文件 / Render files without installing
选项 / Options
  --cn                            GitHub 使用国内加速地址 / Mirror GitHub data
  --mirror HOST_OR_HTTPS_BASE     自定义 Raw 镜像域名或前缀 / Custom raw mirror
  --direct                        直接访问 GitHub / Use GitHub directly
  --offline                       使用已存或内置快照 / Use cached or bundled data
  --strict                        所有端口丢弃名单 IP / Drop listed IPs on all ports
  --page                          Web 端口返回双语页面 / Serve bilingual 403 on web ports
  --firewall-only                 只开启防火墙 / Firewall only, no web integration
  --web auto|nginx|apache|both    自动或指定 Web 服务 / Detect or select web servers
  --nginx-conf FILE               Nginx 主配置路径 / Nginx main configuration
  --apache-conf FILE              Apache 主配置路径 / Apache main configuration
  --backend auto|nft|iptables     指定防火墙后端 / Choose firewall
  --ports auto|80,443             覆盖自动识别的 Web TCP 端口 / Override detected web ports
  --domains FILE                  追加来源域名，每行一个 / Add referral domains, one per line
  --all-domains                   包含上次清单的第三方依赖 / Include shared third-party referrers
  --first-party                   恢复六个域名及子域 / Reset to six domains and subdomains
  --no-boot | --boot              跳过或启用开机恢复 / Skip or enable boot restore
  --help                          显示帮助 / Show help
默认仅拦截 Claude 来源域名。没有支持的 Web 服务时仅丢弃 IP。
By default only Claude-related referrers are matched. Without a supported web server only IPs are blocked."""

def msg(zh,en,tail=''):
    print(zh+' / '+en+('  '+str(tail) if tail else ''),flush=True)
def fail(zh,en,tail=''):
    raise RuntimeError(zh+' / '+en+('  '+str(tail) if tail else ''))
def run(cmd,data=None,allow=False,limit=40):
    r=subprocess.run([str(x) for x in cmd], input=data, stdout=subprocess.PIPE,
                     stderr=subprocess.PIPE, timeout=limit)
    if r.returncode and not allow:
        fail('命令执行失败','Command failed',' '.join(map(str,cmd))+'\n'+(r.stderr or r.stdout).decode(errors='replace')[-1500:])
    return r
def text(cmd):
    return run(cmd).stdout.decode(errors='surrogateescape')
def digest(b): return hashlib.sha256(b).hexdigest()
def dump(v): return json.dumps(v,ensure_ascii=False,indent=2)+'\n'
def utc(): return datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')
def read(p): return Path(p).read_bytes().decode('utf-8','surrogateescape')
def asbytes(v): return v if isinstance(v,bytes) else v.encode('utf-8','surrogateescape')
def options(old):
    cfg=dict(mirror=MIRROR if CN_DEFAULT else '',strict=False,web='auto',backend='auto',
             ports=[],extra=[],no_boot=False,nginx_conf='',apache_conf='')
    cfg.update(old.get('config',{}))
    if cfg.get('backend') == 'auto' and old.get('backend'): cfg['backend'] = old['backend']
    if CN_DEFAULT and not old: cfg['mirror']=MIRROR
    cfg['extra']=list(cfg['extra'])
    envmirror=os.environ.get('MIRROR_BASE','').strip()
    if envmirror:
        if '://' not in envmirror: envmirror='https://'+envmirror
        u=urlsplit(envmirror)
        if u.scheme!='https' or not u.hostname or u.username or u.query or u.fragment or any(c.isspace() for c in envmirror):
            fail('MIRROR_BASE 必须是 HTTPS 镜像地址','MIRROR_BASE must be an HTTPS mirror URL')
        cfg['mirror']=envmirror.rstrip('/')
    offline=False
    args=list(ARGS[1:])
    if ACTION=='preview' and args: args.pop(0)
    while args:
        k=args.pop(0)
        if k=='--cn': cfg['mirror']=MIRROR
        elif k=='--direct': cfg['mirror']=''
        elif k=='--offline': offline=True
        elif k=='--strict': cfg['strict']=True
        elif k=='--page':
            cfg['strict']=False
            if cfg['web']=='none': cfg['web']='auto'
        elif k=='--firewall-only': cfg['web']='none'
        elif k=='--no-boot': cfg['no_boot']=True
        elif k=='--boot': cfg['no_boot']=False
        elif k=='--all-domains': cfg['extra']=sorted(set(cfg['extra']+EXTERNAL))
        elif k=='--first-party': cfg['extra']=[]
        elif k in ('--mirror','--web','--backend','--ports','--domains','--nginx-conf','--apache-conf') and args:
            v=args.pop(0)
            if k=='--domains':
                cfg['extra']+= [s.split('#')[0].strip().lower().rstrip('.').removeprefix('*.') if sys.version_info>=(3,9) else re.sub(r'^\*\.','',s.split('#')[0].strip().lower().rstrip('.')) for s in read(v).splitlines() if s.split('#')[0].strip()]
            elif k=='--ports':
                if v=='auto': cfg['ports']=[]
                elif re.fullmatch(r'[0-9]{1,5}(?:,[0-9]{1,5})*',v): cfg['ports']=sorted(set(map(int,v.split(','))))
                else: fail('端口格式错误','Invalid port list',v)
            elif k.endswith('-conf'): cfg[k[2:].replace('-','_')]=str(Path(v).resolve())
            elif k=='--mirror':
                if '://' not in v: v='https://'+v
                u=urlsplit(v)
                if u.scheme!='https' or not u.hostname or u.username or u.query or u.fragment or any(c.isspace() for c in v):
                    fail('镜像地址应为 HTTPS 或域名','Use HTTPS or a hostname for the mirror')
                cfg['mirror']=v.rstrip('/')
            else: cfg[k[2:]]=v
        else: fail('参数错误，请参考 --help','Invalid or incomplete option, see --help',k)
    if len(cfg['ports'])>128: fail('指定端口过多','Too many ports')
    if cfg['backend'] not in ('auto','nft','iptables') or cfg['web'] not in ('auto','nginx','apache','both','none'):
        fail('后端选项错误','Invalid backend option')
    if any(p<1 or p>65535 for p in cfg['ports']): fail('端口超出范围','Invalid port')
    cfg['extra']=sorted(set(cfg['extra'])-set(ZONES))
    if len(cfg['extra'])>128: fail('追加域名超过 128 个','More than 128 extra domains')
    for host in cfg['extra']:
        if not re.fullmatch(r'(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}',host) or len(host)>253:
            fail('来源域名格式错误','Invalid referral domain',host)
    return cfg,offline

def normalize(lines):
    groups={4:set(),6:set()}
    for raw in lines:
        if not isinstance(raw,str) or not re.fullmatch(r'[0-9a-fA-F:.]+(?:/[0-9]{1,3})?',raw):
            fail('IP 格式错误','Invalid IP entry',raw)
        n=ipaddress.ip_network(raw,strict=True)
        if not n.is_global or n.is_multicast or n.prefixlen < (16 if n.version==4 else 32):
            fail('非公网或过宽网段','Non-public or overly broad network',n)
        groups[n.version].add(n)
    if not any(groups.values()) or sum(map(len,groups.values()))>2048:
        fail('清单为空或过大','Empty or oversized list')
    merged=[n for g in groups.values() for n in ipaddress.collapse_addresses(g)]
    if any(n.prefixlen < (16 if n.version==4 else 32) for n in merged):
        fail('合并网段过宽','Merged network is too broad')
    return [str(n) for n in merged]

def fetch(url):
    msg('正在获取','Fetching',url)
    cmd=['curl','-q','-fsSL','--proto','=https','--proto-redir','=https','--connect-timeout','5',
         '--max-time','16','--max-filesize','524288','--max-redirs','4',url]
    r=run(cmd,allow=True,limit=22)
    if r.returncode or not 0<len(r.stdout)<=524288: raise ValueError('下载失败 / Download failed '+str(r.returncode))
    return r.stdout.decode('utf-8')

def sail_agent(raw):
    # Parse only documented, named service and prefix-set arrays. Reject schema drift.
    def array(body,key):
        m=re.search(r'(?ms)^'+key+r'\s*=\s*\[([^\]]*)\]',body)
        if not m: raise ValueError('SAIL '+key)
        t=re.sub(r',\s*$','',m[1].strip())
        return json.loads('['+t+']')
    sections=re.split(r'(?m)^\[\[(prefix_sets|services)\]\]\s*$',raw)
    names=[]; pools={}
    for kind,body in zip(sections[1::2],sections[2::2]):
        m=re.search(r'(?m)^name\s*=\s*"([^"]+)"',body)
        if not m: raise ValueError('SAIL name')
        if kind=='services' and m[1]=='Claude-Agent': names=array(body,'prefix_sets')
        elif kind=='prefix_sets': pools[m[1]]=array(body,'ipv4_prefixes')+array(body,'ipv6_prefixes')
    return normalize([a for name in names for a in pools[name]])

def lists(cfg,offline,old):
    prior=old.get('lists',{})
    data={'repo':BUNDLED,'bots':[],'agent':AGENT}
    meta={k:'2026-12-21 / bundled' for k in data}
    if prior: data=dict(prior); meta=dict(old['dates'])
    if offline:
        msg('使用离线快照，动态地址可能过期','Offline snapshot, dynamic addresses may be stale')
        return data,meta
    if not shutil.which('curl'):
        msg('未安装 curl，使用快照','curl missing, using snapshot')
        return data,meta
    repo=REPO.replace('https://raw.githubusercontent.com',cfg['mirror']) if cfg['mirror'] else REPO
    for k,url in (('repo',repo),('bots',BOTS),('agent',SAIL)):
        try:
            raw=fetch(url)
            if k=='repo':
                vals=normalize(raw.strip().splitlines())
                if not all(any(ipaddress.ip_address(a) in ipaddress.ip_network(n) for n in vals)
                           for a in ('160.79.104.10','2607:6bc0::10')): raise ValueError('缺少基准网段 / Unexpected repo feed')
                if cfg['mirror'] and vals!=normalize(BUNDLED) and vals!=normalize(data['repo']):
                    # Mirrors are not trusted to add arbitrary addresses to a root firewall.
                    msg('镜像已变化，正在与 GitHub 原站核对','Mirror changed, verifying against GitHub')
                    if normalize(fetch(REPO).strip().splitlines())!=vals:
                        raise ValueError('镜像和原站不一致 / Mirror differs from origin')
            elif k=='bots':
                items=json.loads(raw)['prefixes']
                if not isinstance(items,list) or not all(isinstance(i,dict) for i in items):
                    raise ValueError('bots.json schema')
                vals=[]
                for item in items:
                    if len(item)!=1: raise ValueError('bots.json')
                    key,v=next(iter(item.items()))
                    if key!='ipv%dPrefix'%ipaddress.ip_network(v).version: raise ValueError('bots.json family')
                    vals.append(v)
                vals=normalize(vals)
            else: vals=sail_agent(raw)
            data[k]=vals; meta[k]=utc()
        except (OSError,ValueError,KeyError,TypeError,RuntimeError,subprocess.TimeoutExpired) as e:
            msg('该来源使用已保存或内置数据','Using cached or bundled data for this source',str(e))
    return data,meta

def compute(data):
    # In online mode current crawler entries supersede the bundled crawler snapshot.
    base=normalize(data['repo'])
    if data['bots'] and base==normalize(BUNDLED):
        base=[s for s in base if s not in ['216.73.216.0/22', '34.162.230.222/32', '34.162.244.71/32', '34.162.191.81/32', '34.162.86.102/32', '136.79.143.251/32', '136.83.20.215/32', '34.162.111.78/32', '34.162.90.102/32', '34.162.27.34/32', '34.152.124.140/32', '34.153.21.190/32', '34.186.252.4/32', '34.162.153.71/32']]
    return normalize(base+data['bots']+data['agent'])

def protect_admin(nets):
    conn=os.environ.get('SSH_CONNECTION','').split() or os.environ.get('SSH_CLIENT','').split()
    if conn and any(ipaddress.ip_address(conn[0]) in ipaddress.ip_network(n) for n in nets):
        fail('当前 SSH 客户端位于名单中，未修改配置','Current SSH client matches the list, stopped before changes')

def nft_rules(nets,ports,existing=False):
    # Delete an existing managed table before declaring it. A new install uses
    # add+delete so the same batch also works when no table exists.
    rules=(['delete table inet '+TABLE] if existing else
           ['add table inet '+TABLE,'delete table inet '+TABLE])
    rules+=['table inet '+TABLE+' {']
    for v in (4,6):
        block=', '.join(n for n in nets if ipaddress.ip_network(n).version==v)
        rules+=[' set sources%d {'%v,'  type ipv%d_addr'%v,'  flags interval']
        if block: rules.append('  elements = { '+block+' }')
        rules.append(' }')
    rules+=[' chain input {','  type filter hook input priority -5; policy accept;',
            '  ct direction reply return comment "'+MARK+'"']
    if ports: rules+=['  tcp dport { '+', '.join(map(str,ports))+' } return']
    rules+=['  ip saddr @sources4 counter drop','  ip6 saddr @sources6 counter drop',' }','}']
    return '\n'.join(rules)+'\n'

def ipt_rules(nets,ports,v,exists=False,delete=False):
    entries=['*filter']
    if not delete:
        entries+=[':'+CHAIN+' - [0:0]','-F '+CHAIN]
        if not exists: entries+=['-I INPUT 1 -j '+CHAIN]
        entries+=['-A '+CHAIN+' -m conntrack --ctdir REPLY -m comment --comment '+MARK+' -j RETURN']
        entries+=['-A %s -p tcp --dport %s -j RETURN'%(CHAIN,p) for p in ports]
        entries+=['-A %s -s %s -j DROP'%(CHAIN,n) for n in nets if ipaddress.ip_network(n).version==v]
    elif exists: entries+=['-D INPUT -j '+CHAIN,'-F '+CHAIN,'-X '+CHAIN]
    return '\n'.join(entries+['COMMIT',''])

def backend(pref):
    if pref in ('auto','nft') and shutil.which('nft') and not run(['nft','list','tables'],allow=True).returncode: return 'nft'
    if pref in ('auto','iptables') and all(shutil.which(c) for c in
        ('iptables','ip6tables','iptables-restore','ip6tables-restore')): return 'iptables'
    fail('需要可用的 nftables 或双栈 iptables 及管理员权限','Need nftables or dual-stack iptables with network administration privileges')

def inspect_fw(kind,owned):
    found=[]
    if kind=='nft':
        exists=('table inet '+TABLE) in text(['nft','list','tables']).splitlines()
        if exists and (not owned or MARK not in text(['nft','list','table','inet',TABLE])):
            fail('同名 nft 表不属于本工具','Conflicting nft table',TABLE)
        return [exists]
    for cmd in ('iptables','ip6tables'):
        data=text([cmd,'-w','5','-S'])
        exists='-N '+CHAIN in data.splitlines()
        if exists and (not owned or not any(line.startswith('-A '+CHAIN+' ') and MARK in line for line in data.splitlines()) or data.splitlines().count('-A INPUT -j '+CHAIN)!=1):
            fail('同名链冲突或跳转被改动','Chain conflict or modified jump',cmd)
        found.append(exists)
    return found

def firewall(s,found,check=False,delete=False):
    k=s['backend']; ns=s['nets']; ps=s['exceptions']
    if k=='nft':
        if delete and not found[0]: return
        script=('delete table inet '+TABLE+'\n') if delete else nft_rules(ns,ps,found[0])
        run(['nft']+(['-c'] if check else [])+['-f','-'],script.encode())
    else:
        for v,exists in zip((4,6),found):
            if delete and not exists: continue
            cmd='iptables-restore' if v==4 else 'ip6tables-restore'
            run([cmd,'-w','5','--noflush']+(['--test'] if check else []),ipt_rules(ns,ps,v,exists,delete).encode())

def referer(zones):
    return (r'^https?://(?:[a-z0-9_-]+\.)*(?:'+'|'.join(z.replace('.',r'\.') for z in zones)
            +r')\.?(?::[0-9]+)?(?:[/?#]|$)')

def render(nets,zones):
    refs=[]
    group=[]
    for z in zones:
        if group and len(referer(group+[z]))>3200:
            refs.append(referer(group)); group=[]
        group.append(z)
    refs.append(referer(group))
    head=['geo $cb_v2_ip {','    default 0;']+['    '+n+' 1;' for n in nets]+['}']
    for var,name,regexes in [('user_agent','ua',[UA]),('referer','ref',refs),('origin','origin',refs)]:
        head+=['map $http_'+var+' $cb_v2_'+name+' {','    default 0;']+["    '~*"+regex+"' 1;" for regex in regexes]+['}']
    head+=["map \"$cb_v2_ip$cb_v2_ua$cb_v2_ref$cb_v2_origin\" $cb_v2_deny {",'    default 1;','    0000 0;','}']
    # A server-level rewrite runs before site redirects and routes. Only the private
    # location sets text/html. The site's normal MIME types and 403 pages are preserved.
    body="""if ($cb_v2_deny) { rewrite ^ /__cb_v2_denied__ last; }
location = /__cb_v2_denied__ {
    internal;
    default_type text/html;
    charset utf-8;
    add_header Cache-Control "private, no-store" always;
    return 403 '%s';
}
"""%PAGE
    # Apache evaluates <If> for requests to the main server and virtual hosts.
    # An inline ErrorDocument avoids internal redirects and rewrite loops.
    expr=["req_novary('User-Agent') =~ m!"+UA+"!i"]
    expr+=["req_novary('"+k+"') =~ m!"+ref+"!i" for k in ('Referer','Origin') for ref in refs]
    expr+=["-R '"+n+"'" for n in nets]
    html=PAGE.replace('"',"'")
    apache=''
    group=[]
    for term in expr+[None]:
        if group and (term is None or len(' || '.join(group+[term]))>6400):
            apache+=('<If "'+' || '.join(group)+'">\n    Require all denied\n    ErrorDocument 403 "'+html+'"' +
                '\n    <IfModule headers_module>\n        Header always set Cache-Control "private, no-store"\n    </IfModule>\n</If>\n')
            group=[]
        group.append(term)
    return {'nginx-http.inc':'\n'.join(head)+'\n','nginx-server.inc':body,'apache.inc':apache,
            'blocked.html':PAGE+'\n','prefixes.txt':'\n'.join(nets)+'\n','domains.txt':'\n'.join(zones)+'\n'}

def preview(cfg,off):
    if len(ARGS)<2 or ARGS[1].startswith('-'): fail('请指定新的输出目录','Specify a new output directory')
    dest=Path(ARGS[1]).resolve()
    if dest.exists() and any(dest.iterdir()): fail('预览目录须为空','Use an empty preview directory',dest)
    d,dates=lists(cfg,off,{})
    ns=compute(d); ps=[] if cfg['strict'] or cfg['web']=='none' else cfg['ports'] or [80,443]
    files=render(ns,ZONES+cfg['extra'])
    files.update({'firewall.nft':nft_rules(ns,ps),'sources.json':dump(dates)})
    for v in (4,6): files['ipv%d.restore'%v]=ipt_rules(ns,ps,v)
    dest.mkdir(parents=True,exist_ok=True)
    for name,data in files.items(): (dest/name).write_bytes(asbytes(data))
    msg('仅生成预览，未安装。网段数','Preview only, nothing installed. Prefixes',len(ns))
    print(dest)

def atomic(path,data,mode=0o644):
    path=Path(path)
    if path.is_symlink(): fail('跳过符号链接','Unexpected symbolic link',path)
    if data is None:
        path.unlink(missing_ok=True)
        return
    path.parent.mkdir(parents=True,exist_ok=True)
    fd,temp=tempfile.mkstemp(prefix='.cb-stage-',dir=path.parent)
    try:
        with os.fdopen(fd,'wb') as out:
            out.write(asbytes(data))
            if path.exists():
                st=path.stat()
                if not stat.S_ISREG(st.st_mode) or st.st_nlink!=1:
                    fail('需要普通文件，且无硬链接','Expected a regular file without hard links',path)
                os.fchown(fd,st.st_uid,st.st_gid)
                shutil.copystat(path,temp)
            os.fchmod(fd,mode)
            out.flush()
            os.fsync(fd)
        os.replace(temp,path)
    finally: Path(temp).unlink(missing_ok=True)

class Changes:
    def __init__(self): self.before={}
    def write(self,path,data,mode=None):
        path=Path(path)
        if path.is_symlink(): fail('文件路径指向符号链接','Path is a symbolic link',path)
        prev=path.read_bytes() if path.exists() else None
        pm=stat.S_IMODE(path.stat().st_mode) if prev is not None else 0o644
        mode=pm if mode is None else mode
        if data is not None: data=asbytes(data)
        if data==prev and pm==mode: return
        self.before.setdefault(path,(prev,pm))
        atomic(path,data,mode)
    def undo(self):
        for path,(original,mode) in reversed(list(self.before.items())):
            try: atomic(path,original,mode)
            except Exception as err: msg('回滚文件失败，请检查','File rollback failed, please check',str(path)+' '+str(err))

def web_servers(cfg):
    chosen=cfg['web']
    servers={}
    if chosen=='none': return servers
    nginx_candidates=[cfg['nginx_conf']] if cfg['nginx_conf'] else [
        '/etc/nginx/nginx.conf',
        '/www/server/nginx/conf/nginx.conf',
        '/usr/local/nginx/conf/nginx.conf',
        '/usr/local/openresty/nginx/conf/nginx.conf',
        '/opt/openresty/nginx/conf/nginx.conf',
    ]
    nginx=next((p for p in nginx_candidates if p and Path(p).is_file()),nginx_candidates[0])
    apache=cfg['apache_conf'] or next((p for p in ['/etc/apache2/apache2.conf','/etc/httpd/conf/httpd.conf','/etc/apache2/httpd.conf','/etc/httpd/conf/httpd.conf','/usr/local/apache2/conf/httpd.conf'] if Path(p).is_file()),'')
    nginx_bins=['nginx','/www/server/nginx/sbin/nginx','/usr/local/nginx/sbin/nginx','/usr/local/openresty/nginx/sbin/nginx']
    nginx_cmd=next((shutil.which(c) or c for c in nginx_bins if (('/' in c and os.access(c,os.X_OK)) or shutil.which(c))),None)
    for web,path,commands in [('nginx',nginx,[nginx_cmd] if nginx_cmd else []),('apache',apache,['apache2ctl','apachectl','httpd','apache2'])]:
        if chosen not in ('auto','both',web): continue
        cmd=next((exe for exe in commands if shutil.which(exe)),None)
        if cmd and path and Path(path).is_file():
            servers[web]=[cmd,str(Path(path).absolute())]
        elif chosen!='auto' or cfg[web+'_conf']:
            fail('找不到指定的服务或配置文件','Requested server or configuration not found',web)
    return servers

def web_command(web,desc,action):
    exe,conf=desc
    if web=='nginx':
        cmd=[exe,'-c',conf]+(['-s','reload'] if action=='reload' else ['-t'])
    else:
        cmd=[exe,'-f',conf]+(['-k','graceful'] if action=='reload' else ['-t'])
        if action=='includes': cmd+=['-D','DUMP_INCLUDES']
    return run(cmd)

def check_servers(servers):
    for w,d in servers.items(): web_command(w,d,'test')

def reload_servers(servers):
    for w,d in servers.items():
        msg('正在重载','Reloading',w)
        web_command(w,d,'reload')

def marker(name):
    directives={'http':'include "'+str(ROOT/'nginx-http.inc')+'";',
                'server':'include "'+str(ROOT/'nginx-server.inc')+'";',
                'apache':'Include "'+str(ROOT/'apache.inc')+'"'}
    return '\n# BEGIN '+MARK+' '+name+'\n'+directives[name]+'\n# END '+MARK+' '+name+'\n'

def strip_blocks(s,p):
    for name in ('http','server','apache'):
        s=s.replace(marker(name),'')
    if '# BEGIN '+MARK in s or '# END '+MARK in s:
        fail('标记内容已被手工更改，请检查','Managed section was edited, please check',p)
    return s

# Tokenize directives with their offsets so that comments, quoted strings,
# upstream servers and stream/mail blocks never receive HTTP configuration.
def nginx_tokens(s):
    tok=[]; i=0; n=len(s)
    while i<n:
        c=s[i]
        if c.isspace(): i+=1; continue
        if c=='#':
            e=s.find('\n',i); i=n if e<0 else e+1; continue
        if c in '{};':
            yield tok,c,i+1
            tok=[]; i+=1; continue
        part=[]; q=''
        while i<n:
            c=s[i]
            if c=='\\' and i+1<n:
                part.append(s[i+1]); i+=2; continue
            if q:
                if c==q: q=''
                else: part.append(c)
            elif c in ('"',"'"): q=c
            elif c=='$' and s[i:i+2]=='${':
                end=s.find('}',i+2)
                if end<0: fail('变量格式错误','Malformed variable')
                part.append(s[i:end+1]); i=end
            elif c.isspace() or c in '{};': break
            else: part.append(c)
            i+=1
        if q: fail('引号未闭合','Unclosed quote in Nginx configuration')
        tok.append(''.join(part))

def listen_port(spec):
    if spec.startswith('unix:'): return None
    if spec.isdigit(): p=int(spec)
    elif ':' in spec and spec.rsplit(':',1)[1].isdigit(): p=int(spec.rsplit(':',1)[1])
    elif '$' in spec: return None
    else: p=80
    return p if 1<=p<=65535 else None

def nginx_plan(desc,clean):
    main=Path(desc[1])
    edits={}; active=set(); servers=[]; nhttp=0
    def scan(path,context,site=None):
        nonlocal nhttp
        path=Path(path).resolve(strict=True)
        if path in active or len(active)>60: fail('配置循环引用','Include cycle',path)
        active.add(path)
        if path not in clean: clean[path]=strip_blocks(read(path),path)
        s=clean[path]
        stack=[(context,site)]
        for words,sep,end in nginx_tokens(s):
            scope,current=stack[-1]
            if sep=='}':
                if len(stack)==1: fail('配置块不完整','Unbalanced Nginx block',path)
                stack.pop(); continue
            if sep=='{':
                if scope=='root' and words==['http']:
                    nhttp+=1
                    edits.setdefault(path,{})[end]=marker('http')
                    stack.append(('http',None))
                elif scope=='http' and words==['server']:
                    edits.setdefault(path,{})[end]=marker('server')
                    servers.append([]); stack.append(('server',servers[-1]))
                else: stack.append(('skip',None))
                continue
            if scope=='skip' or not words: continue
            if words[0]=='include' and len(words)==2:
                spec=words[1]
                if not spec.startswith('/'): spec=str(main.parent/spec)
                paths=sorted(glob.glob(spec)) if glob.has_magic(spec) else [spec]
                for f in paths:
                    if Path(f).is_file(): scan(f,scope,current)
            elif scope=='server' and words[0]=='listen' and len(words)>1:
                current.append(None if 'quic' in words else listen_port(words[1]))
        if len(stack)!=1: fail('配置块未闭合','Unbalanced Nginx block',path)
        active.remove(path)
    scan(main,'root')
    if nhttp!=1 or not servers: fail('未发现 Nginx HTTP 站点','No Nginx HTTP server blocks found')
    result={}
    for p,blocks in edits.items():
        s=clean[p]
        for at,section in sorted(blocks.items(),reverse=True): s=s[:at]+section+s[at:]
        result[p]=s
    return result,{v for values in servers for v in (values or [80]) if v},len(servers)

def apache_plan(desc,clean):
    main=Path(desc[1]).resolve(strict=True)
    result=web_command('apache',desc,'includes')
    info=(result.stdout+b'\n'+result.stderr).decode(errors='replace')
    paths={main}
    for line in info.splitlines():
        match=re.search(r'^\s*\([^)]*\)\s+(/.+?)\s*$',line)
        if match and Path(match[1]).is_file(): paths.add(Path(match[1]).resolve())
    ports=set()
    for p in paths:
        for spec in re.findall(r'(?im)^[ \t]*Listen[ \t]+([^\s#]+)',read(p)):
            value=listen_port(spec.strip('"'))
            if value: ports.add(value)
    s=clean.get(main,strip_blocks(read(main),main))
    return {main:s+marker('apache')},ports

def plan_web(old,servers):
    clean={}
    for name in old.get('web_paths',[]):
        path=Path(name)
        if path.is_symlink(): fail('原配置路径已更改','Previous configuration is now a symlink',path)
        if path.is_file(): clean[path]=strip_blocks(read(path),path)
    wanted={}; ports=set(); count=0
    stale=set(clean)
    if 'nginx' in servers:
        changes,found,count=nginx_plan(servers['nginx'],clean)
        wanted.update(changes); ports.update(found)
    if 'apache' in servers:
        changes,found=apache_plan(servers['apache'],clean)
        wanted.update(changes); ports.update(found)
    return ({p:clean[p] for p in stale if p not in wanted},wanted,sorted(ports),count)

def stage_web(tx,stale,wanted,files,servers):
    for name in ('nginx-http.inc','nginx-server.inc','apache.inc'):
        if name.split('-')[0].split('.')[0] in servers:
            tx.write(ROOT/name,files[name],0o640)
    for path,data in {**stale,**wanted}.items(): tx.write(path,data)

def active_servers(old,servers):
    result=dict(old.get('servers',{}))
    for web,desc in servers.items():
        if web in result and desc[1]!=result[web][1]:
            fail('更换主配置前请先卸载','Uninstall before changing the main configuration path',web)
        result[web]=desc
    return result

def load_old():
    if not MAN.exists(): return {}
    try: v=json.loads(read(MAN))
    except Exception: fail('状态文件损坏','State file is invalid',MAN)
    if v.get('version')!=3: fail('状态版本不支持','Unsupported state version')
    return v

def lock():
    ROOT.mkdir(mode=0o750,parents=True,exist_ok=True)
    f=open(ROOT/'.lock','w+')
    try: fcntl.flock(f,fcntl.LOCK_EX|fcntl.LOCK_NB)
    except BlockingIOError: fail('已有另一个实例运行','Another instance is already running')
    return f

def ensure_root():
    if os.geteuid()!=0: fail('请使用 root 执行','Run this command as root')
    if sys.version_info<(3,8): fail('需要 Python 3.8+','Python 3.8+ is required')

def install_packages(packages):
    if not packages: return
    if os.geteuid()!=0: fail('自动安装依赖需要 root','Root is required to install dependencies')
    msg('正在自动安装依赖','Installing missing dependencies',','.join(packages))
    if shutil.which('apt-get'):
        run(['apt-get','update'],limit=180)
        run(['apt-get','install','-y']+packages,limit=180)
    elif shutil.which('dnf'): run(['dnf','install','-y']+packages,limit=180)
    elif shutil.which('yum'): run(['yum','install','-y']+packages,limit=180)
    elif shutil.which('pacman'): run(['pacman','-Sy','--noconfirm']+packages,limit=180)
    elif shutil.which('apk'): run(['apk','add']+packages,limit=180)
    elif shutil.which('zypper'): run(['zypper','--non-interactive','install']+packages,limit=180)
    else: fail('未识别 Linux 包管理器','Linux package manager not recognized')

def ensure_dependencies(cfg,offline):
    packages=[]
    if not offline and not shutil.which('curl'): packages.append('curl')
    if cfg['backend']=='nft' and not shutil.which('nft'):
        packages.append('nftables')
    elif cfg['backend']=='auto' and not shutil.which('nft') and not all(shutil.which(c) for c in ('iptables','ip6tables','iptables-restore','ip6tables-restore')):
        packages.append('nftables')
    elif cfg['backend']=='iptables' and not all(shutil.which(c) for c in ('iptables','ip6tables','iptables-restore','ip6tables-restore')):
        packages.append('iptables')
    # Package names are shared by the supported package-manager families.
    if packages: install_packages(sorted(set(packages)))
    if not offline and not shutil.which('curl'): fail('curl 自动安装失败','Automatic curl installation failed')

def write_state(cfg,dates,data,nets,webinfo,bk,ports,servers,web_paths):
    state={'version':3,'updated_at':utc(),'config':cfg,'dates':dates,'lists':data,'nets':nets,'backend':bk,
           'exceptions':ports,'web':webinfo,'servers':servers,'web_paths':web_paths,
           'fingerprint':digest('\n'.join(nets).encode())}
    atomic(MAN,dump(state),0o640)

def enable_boot(cfg):
    if cfg['no_boot']: return
    if shutil.which('systemctl') and Path('/run/systemd/system').exists():
        atomic(UNIT,'[Unit]\nDescription=Claude Anthropic block v3 / Claude Anthropic 网络拦截\nAfter=network-online.target\nWants=network-online.target\n\n[Service]\nType=oneshot\nExecStart='+str(BIN)+' apply-local\nRemainAfterExit=yes\n\n[Install]\nWantedBy=multi-user.target\n',0o644)
        run(['systemctl','daemon-reload'])
        run(['systemctl','reset-failed','claude-block.service'],allow=True)
        run(['systemctl','enable','claude-block.service'])
        msg('已启用开机恢复服务，当前规则已在安装阶段应用','Boot restore enabled; current rules were applied during installation')
    else:
        atomic(RC,'#!/bin/sh\ncase "$1" in start|restart) exec '+str(BIN)+' apply-local;; stop) exec '+str(BIN)+' uninstall-firewall;; *) exit 0;; esac\n',0o755)

def install():
    old=load_old(); cfg,off=options(old); ensure_dependencies(cfg,off); data,dates=lists(cfg,off,old); nets=compute(data); protect_admin(nets)
    bk=backend(cfg['backend']); exceptions=[] if cfg['strict'] or cfg['web']=='none' else (cfg['ports'] or [80,443])
    old_backend=old.get('backend'); old_found=inspect_fw(old_backend,True) if old_backend else ([False] if bk=='nft' else [False,False])
    cfg['backend']=bk
    if old_backend and old_backend!=bk: old_found=[False] if bk=='nft' else [False,False]
    servers=web_servers(cfg)
    # Without a detected HTTP server there is nowhere to serve the 403 page.
    # Drop every listed source address instead of leaving 80/443 unfiltered.
    if not servers and cfg['web']!='none' and not cfg['strict']: exceptions=[]
    files=render(nets,ZONES+cfg['extra']); tx=Changes(); web_paths=[]
    try:
        if servers:
            stale,wanted,ports,_=plan_web(old,servers)
            if not cfg['ports']: exceptions=sorted(set(ports)&{80,443}) or exceptions
            stage_web(tx,stale,wanted,files,servers); check_servers(servers); web_paths=[str(p) for p in set(stale)|set(wanted)]
        firewall({'backend':bk,'nets':nets,'exceptions':exceptions},old_found,True)
        if servers: reload_servers(servers)
        firewall({'backend':bk,'nets':nets,'exceptions':exceptions},old_found,False)
        atomic(ROOT/'blocked.html',PAGE+'\n',0o640); atomic(ROOT/'prefixes.txt','\n'.join(nets)+'\n',0o640)
        tx.write(BIN,SELF.read_bytes(),0o755); write_state(cfg,dates,data,nets,{},bk,exceptions,servers,web_paths); enable_boot(cfg)
        msg('安装完成','Installation complete','%d prefixes; backend=%s; web=%s'%(len(nets),bk,','.join(servers) or 'none'))
    except Exception: tx.undo(); raise

def remove_firewall_backend(k):
    if not k:return
    found=inspect_fw(k,True); firewall({'backend':k,'nets':[],'exceptions':[]},found,False,True)

def uninstall_firewall():
    old=load_old()
    if not old: msg('没有本地防火墙状态','No local firewall state'); return
    remove_firewall_backend(old.get('backend')); msg('已移除防火墙规则，保留网页配置和状态','Firewall rules removed; web configuration and state kept')

def apply_local():
    old=load_old()
    if not old: fail('没有本地状态，请先 install','No local state; run install first')
    found=inspect_fw(old['backend'],True); firewall({'backend':old['backend'],'nets':normalize(old['nets']),'exceptions':old.get('exceptions',[])},found,False); msg('已应用本地快照','Applied local snapshot',len(old['nets']))

def update(): install()

def status():
    old=load_old()
    if not old: print('未安装 / Not installed'); return
    print('version / 版本:',old['version'],'updated / 更新:',old['updated_at']); print('prefixes / 前缀:',len(old.get('nets',[])),'backend / 后端:',old.get('backend')); print('web / 网页:',','.join(old.get('servers',{})) or 'none','exceptions / 页面端口:',old.get('exceptions',[]))
    for k,v in old.get('dates',{}).items(): print(k,v)

def test():
    old=load_old()
    if not old: fail('未安装','Not installed')
    found=inspect_fw(old['backend'],True); firewall({'backend':old['backend'],'nets':old['nets'],'exceptions':old.get('exceptions',[])},found,True); check_servers(web_servers(old['config'])); msg('检查通过','Checks passed')

def uninstall():
    old=load_old()
    if not old:return
    remove_firewall_backend(old.get('backend')); tx=Changes()
    try:
        for path in old.get('web_paths',[]):
            p=Path(path)
            if p.exists(): tx.write(p,strip_blocks(read(p),p))
        if UNIT.exists(): run(['systemctl','disable','--now','claude-block.service'],allow=True)
        for p in (MAN,ROOT/'.lock',ROOT/'blocked.html',ROOT/'prefixes.txt',BIN,UNIT,RC,ROOT/'nginx-http.inc',ROOT/'nginx-server.inc',ROOT/'apache.inc'): tx.write(p,None)
        msg('已移除本工具配置','Managed configuration removed')
    except Exception: tx.undo(); raise

def usage():
    print(HELP)


ACTION=ARGS[0] if ARGS else 'install'
if ACTION in ('help','--help','-h'): usage(); raise SystemExit
if ACTION != 'preview':
    ensure_root(); lk=lock()
try:
    if ACTION=='install': install()
    elif ACTION=='update': update()
    elif ACTION=='apply-local': apply_local()
    elif ACTION=='uninstall-firewall': uninstall_firewall()
    elif ACTION=='status': status()
    elif ACTION=='test': test()
    elif ACTION in ('uninstall','remove'): uninstall()
    elif ACTION=='preview':
        cfg,off=options({}); preview(cfg,off)
    else: fail('未知命令','Unknown command',ACTION)
except (RuntimeError,ValueError,OSError,subprocess.TimeoutExpired,json.JSONDecodeError) as e:
    print('[ERROR/错误] '+str(e),file=sys.stderr); raise SystemExit(1)

CLAUDE_BLOCK_PY
