# OpenClaw Docker 部署包

当前环境配置导出：2026-03-10
OpenClaw 版本：2026.3.3

## 📦 文件清单

```
openclaw-docker-deploy/
├── Dockerfile              # 定制 Dockerfile（基于官方）
├── docker-compose.yml      # Docker Compose 配置
├── .env.example            # 环境变量模板
├── deploy.sh               # 一键部署脚本
├── backup.sh               # 配置备份脚本
├── restore.sh              # 配置恢复脚本
└── README.md               # 部署说明
```

---

## 🚀 快速部署

### 前置要求

- Docker 20.10+
- Docker Compose 2.0+
- 2GB+ 可用内存
- 5GB+ 磁盘空间

### 一键部署

```bash
# 1. 克隆/复制部署包到目标机器
cd openclaw-docker-deploy

# 2. 复制环境变量模板
cp .env.example .env

# 3. 编辑 .env 文件（配置端口、API Key 等）
vim .env

# 4. 运行部署脚本
chmod +x deploy.sh
./deploy.sh

# 5. 验证运行
docker compose ps
docker compose logs -f openclaw-gateway
```

---

## 📋 配置说明

### 环境变量 (.env)

| 变量 | 说明 | 默认值 |
|------|------|--------|
| `OPENCLAW_IMAGE` | Docker 镜像名 | `openclaw:local` |
| `OPENCLAW_GATEWAY_PORT` | Gateway 端口 | `18789` |
| `OPENCLAW_GATEWAY_TOKEN` | API 认证 Token | (必填) |
| `OPENCLAW_CONFIG_DIR` | 配置目录路径 | `./config` |
| `OPENCLAW_WORKSPACE_DIR` | 工作区路径 | `./workspace` |
| `OPENCLAW_GATEWAY_BIND` | 绑定地址 | `lan` |

### 目录结构

```
~/.openclaw/docker/
├── config/                 # OpenClaw 配置 (~/.openclaw)
│   ├── openclaw.json       # 主配置
│   ├── extensions/         # 扩展插件
│   ├── logs/               # 日志
│   └── ...
└── workspace/              # 工作区 (~/.openclaw/workspace)
    ├── AGENTS.md
    ├── SOUL.md
    ├── USER.md
    ├── MEMORY.md
    ├── skills/
    └── memory/
```

---

## 🔧 高级配置

### 构建镜像

```bash
# 基础构建
docker build -t openclaw:local .

# 带浏览器支持（用于浏览器自动化）
docker build --build-arg OPENCLAW_INSTALL_BROWSER=1 -t openclaw:local .

# 带 Docker CLI（用于沙箱功能）
docker build --build-arg OPENCLAW_INSTALL_DOCKER_CLI=1 -t openclaw:local .

# 完整功能（浏览器 + Docker CLI）
docker build \
  --build-arg OPENCLAW_INSTALL_BROWSER=1 \
  --build-arg OPENCLAW_INSTALL_DOCKER_CLI=1 \
  -t openclaw:local .
```

### 数据持久化

配置和工作区数据通过 volume 挂载到宿主机：

```yaml
volumes:
  - /path/to/config:/home/node/.openclaw
  - /path/to/workspace:/home/node/.openclaw/workspace
```

### 网络配置

**模式 1：仅本地访问（安全）**
```env
OPENCLAW_GATEWAY_BIND=127.0.0.1
```

**模式 2：局域网访问**
```env
OPENCLAW_GATEWAY_BIND=lan
OPENCLAW_GATEWAY_TOKEN=your-secure-token
```

**模式 3：公网访问（需要额外安全措施）**
```env
OPENCLAW_GATEWAY_BIND=0.0.0.0
OPENCLAW_GATEWAY_TOKEN=your-secure-token
# 建议配合反向代理 + HTTPS
```

---

## 🛠️ 运维命令

```bash
# 查看状态
docker compose ps

# 查看日志
docker compose logs -f

# 重启服务
docker compose restart

# 停止服务
docker compose down

# 停止并删除数据（危险！）
docker compose down -v

# 进入容器 CLI
docker compose exec openclaw-cli bash

# 备份配置
./backup.sh

# 恢复配置
./restore.sh backup-2026-03-10.tar.gz
```

---

## 📊 资源需求

| 组件 | CPU | 内存 | 磁盘 |
|------|-----|------|------|
| 基础运行 | 0.5 核 | 512MB | 2GB |
| 推荐配置 | 1 核 | 1GB | 5GB |
| 带浏览器 | 2 核 | 2GB | 8GB |

---

## 🔐 安全建议

1. **始终设置 `OPENCLAW_GATEWAY_TOKEN`** - 未授权访问会导致安全风险
2. **避免绑定 0.0.0.0** - 除非有反向代理和认证
3. **定期备份配置** - 使用 `backup.sh` 脚本
4. **限制容器权限** - 默认已配置 `no-new-privileges`
5. **更新镜像** - 定期拉取最新版本

---

## 🆘 故障排查

### 容器无法启动

```bash
# 查看详细日志
docker compose logs openclaw-gateway

# 检查配置文件权限
ls -la ./config
ls -la ./workspace

# 验证端口占用
netstat -tlnp | grep 18789
```

### 配置丢失

```bash
# 从备份恢复
./restore.sh latest

# 或手动复制
cp -r ~/.openclaw ./config/
cp -r ~/.openclaw/workspace ./workspace/
```

### 浏览器自动化失败

确保构建时添加了浏览器支持：
```bash
docker build --build-arg OPENCLAW_INSTALL_BROWSER=1 -t openclaw:local .
```

---

## 📞 支持

- 官方文档：https://docs.openclaw.ai
- GitHub: https://github.com/openclaw/openclaw
- Discord: https://discord.com/invite/clawd
