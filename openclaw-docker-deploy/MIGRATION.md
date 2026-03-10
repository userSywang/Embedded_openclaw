# OpenClaw 迁移到 Docker 指南

本文档说明如何将当前 OpenClaw 环境迁移到 Docker 部署。

## 📋 迁移前准备

### 1. 确认当前环境

```bash
# 查看 OpenClaw 版本
openclaw --version

# 查看配置目录
ls -la ~/.openclaw/

# 查看工作区
ls -la ~/.openclaw/workspace/

# 查看当前运行的服务
systemctl --user status openclaw-gateway
```

### 2. 备份当前配置

```bash
# 停止当前服务
systemctl --user stop openclaw-gateway

# 备份配置目录
tar -czf openclaw-backup-$(date +%Y%m%d).tar.gz \
    ~/.openclaw/openclaw.json \
    ~/.openclaw/extensions/ \
    ~/.openclaw/workspace/
```

## 🚀 迁移步骤

### 步骤 1：准备部署包

```bash
cd ~/.openclaw/workspace/openclaw-docker-deploy

# 复制环境配置模板
cp .env.example .env

# 编辑 .env 文件
vim .env
```

### 步骤 2：配置环境变量

编辑 `.env` 文件，至少配置以下变量：

```bash
# 生成一个安全的 Token
openssl rand -hex 32

# 在 .env 中设置
OPENCLAW_GATEWAY_TOKEN=你的-token-在这里

# 配置目录（使用绝对路径）
OPENCLAW_CONFIG_DIR=/opt/openclaw/docker/config
OPENCLAW_WORKSPACE_DIR=/opt/openclaw/docker/workspace
```

### 步骤 3：复制现有配置

```bash
# 创建目标目录
mkdir -p /opt/openclaw/docker/config
mkdir -p /opt/openclaw/docker/workspace

# 复制配置文件
cp ~/.openclaw/openclaw.json /opt/openclaw/docker/config/
cp -r ~/.openclaw/extensions /opt/openclaw/docker/config/
cp -r ~/.openclaw/logs /opt/openclaw/docker/config/

# 复制工作区
cp -r ~/.openclaw/workspace/* /opt/openclaw/docker/workspace/
```

### 步骤 4：构建并启动

```bash
cd /opt/openclaw/docker

# 构建镜像（首次需要）
docker build -t openclaw:local .

# 或使用部署脚本
./deploy.sh

# 验证服务
docker compose ps
docker compose logs -f
```

### 步骤 5：迁移 systemd 服务（可选）

如果之前使用 systemd 管理服务，需要停止并禁用：

```bash
# 停止 systemd 服务
systemctl --user stop openclaw-gateway
systemctl --user disable openclaw-gateway

# 验证端口已释放
netstat -tlnp | grep 18789
```

## 🔧 迁移后验证

### 检查服务状态

```bash
# 容器状态
docker compose ps

# 健康检查
curl http://127.0.0.1:18789/healthz

# 查看日志
docker compose logs openclaw-gateway
```

### 测试 API

```bash
# 使用 Token 测试
curl -H "Authorization: Bearer 你的-TOKEN" \
     http://127.0.0.1:18789/status
```

### 验证扩展

```bash
# 进入容器
docker compose exec openclaw-gateway bash

# 检查扩展
ls -la /home/node/.openclaw/extensions/

# 测试命令
node openclaw.mjs channel list
```

## 📊 迁移对比

| 项目 | systemd 部署 | Docker 部署 |
|------|-------------|------------|
| 隔离性 | 低 | 高 |
| 可移植性 | 低 | 高 |
| 资源限制 | 手动配置 | 原生支持 |
| 备份恢复 | 手动 | 脚本化 |
| 升级 | 手动 | 镜像替换 |
| 多环境 | 困难 | 简单 |

## 🆘 回滚方案

如果 Docker 部署出现问题，可以快速回滚：

```bash
# 停止 Docker 服务
docker compose down

# 恢复 systemd 服务
systemctl --user start openclaw-gateway

# 或者恢复配置
./restore.sh backups/openclaw-backup-*.tar.gz
```

## 💡 最佳实践

### 1. 定期备份

```bash
# 添加 cron 任务
crontab -e

# 每天凌晨 3 点备份
0 3 * * * /opt/openclaw/docker/backup.sh
```

### 2. 日志轮转

```yaml
# docker-compose.yml 中添加
services:
  openclaw-gateway:
    logging:
      driver: "json-file"
      options:
        max-size: "10m"
        max-file: "3"
```

### 3. 监控告警

```bash
# 健康检查脚本
cat > /usr/local/bin/openclaw-health.sh << 'EOF'
#!/bin/bash
if ! curl -s http://127.0.0.1:18789/healthz > /dev/null; then
    echo "OpenClaw 健康检查失败" | mail -s "告警" admin@example.com
    docker compose restart
fi
EOF

chmod +x /usr/local/bin/openclaw-health.sh
```

## 📞 常见问题

### Q: 迁移后配置不生效？

A: 检查目录权限和路径：
```bash
# 检查权限
ls -la /opt/openclaw/docker/config/

# 应该是 node 用户可读写
chown -R 1000:1000 /opt/openclaw/docker/config/
```

### Q: 浏览器自动化失败？

A: 确保构建时启用了浏览器支持：
```bash
docker build --build-arg OPENCLAW_INSTALL_BROWSER=1 -t openclaw:local .
```

### Q: 如何更新到新版本？

A: 重新构建镜像：
```bash
# 拉取最新代码
git pull

# 重新构建
docker build -t openclaw:local .

# 重启服务
docker compose down
docker compose up -d
```

---

迁移完成后，你将获得一个完全容器化、可移植的 OpenClaw 环境！🎉
