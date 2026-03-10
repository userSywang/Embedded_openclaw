#!/bin/bash
# OpenClaw 配置备份脚本
# 用法：./backup.sh [备份文件名]

set -e

# 颜色定义
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }

# 配置
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR=${OPENCLAW_CONFIG_DIR:-./config}
WORKSPACE_DIR=${OPENCLAW_WORKSPACE_DIR:-./workspace}
BACKUP_DIR="${SCRIPT_DIR}/backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="${1:-openclaw-backup-${TIMESTAMP}.tar.gz}"

# 创建备份目录
mkdir -p "$BACKUP_DIR"

log_info "开始备份 OpenClaw 配置..."
log_info "  配置目录：$CONFIG_DIR"
log_info "  工作区：$WORKSPACE_DIR"

# 检查目录是否存在
if [ ! -d "$CONFIG_DIR" ]; then
    log_warn "配置目录不存在：$CONFIG_DIR"
fi

if [ ! -d "$WORKSPACE_DIR" ]; then
    log_warn "工作区目录不存在：$WORKSPACE_DIR"
fi

# 创建备份
cd "$SCRIPT_DIR"
tar -czf "${BACKUP_DIR}/${BACKUP_FILE}" \
    --exclude='*.log' \
    --exclude='logs/*' \
    --exclude='.git/*' \
    --exclude='node_modules/*' \
    --exclude='.pnpm-store/*' \
    -C "$(dirname $CONFIG_DIR)" "$(basename $CONFIG_DIR)" \
    -C "$(dirname $WORKSPACE_DIR)" "$(basename $WORKSPACE_DIR)" 2>/dev/null || true

log_success "备份完成：${BACKUP_DIR}/${BACKUP_FILE}"

# 显示备份大小
BACKUP_SIZE=$(du -h "${BACKUP_DIR}/${BACKUP_FILE}" | cut -f1)
log_info "备份大小：$BACKUP_SIZE"

# 保留最近 10 个备份
log_info "清理旧备份（保留最近 10 个）..."
cd "$BACKUP_DIR"
ls -t openclaw-backup-*.tar.gz 2>/dev/null | tail -n +11 | xargs -r rm -f

log_success "备份脚本执行完成"
