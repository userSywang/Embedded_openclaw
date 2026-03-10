#!/bin/bash
# OpenClaw 配置恢复脚本
# 用法：./restore.sh <备份文件>

set -e

# 颜色定义
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# 检查参数
if [ -z "$1" ]; then
    log_error "请指定备份文件"
    echo "用法：$0 <备份文件>"
    echo "示例：$0 backups/openclaw-backup-20260310_120000.tar.gz"
    exit 1
fi

BACKUP_FILE="$1"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 检查备份文件
if [ ! -f "$BACKUP_FILE" ]; then
    # 尝试在 backups 目录查找
    if [ -f "${SCRIPT_DIR}/backups/$BACKUP_FILE" ]; then
        BACKUP_FILE="${SCRIPT_DIR}/backups/$BACKUP_FILE"
    else
        log_error "备份文件不存在：$BACKUP_FILE"
        exit 1
    fi
fi

# 配置
CONFIG_DIR=${OPENCLAW_CONFIG_DIR:-./config}
WORKSPACE_DIR=${OPENCLAW_WORKSPACE_DIR:-./workspace}

log_info "开始恢复 OpenClaw 配置..."
log_info "  备份文件：$BACKUP_FILE"
log_info "  配置目录：$CONFIG_DIR"
log_info "  工作区：$WORKSPACE_DIR"

# 确认恢复
log_warn "恢复操作将覆盖现有配置！"
read -p "确定要继续吗？(y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    log_info "恢复已取消"
    exit 0
fi

# 备份当前配置（以防万一）
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
if [ -d "$CONFIG_DIR" ] || [ -d "$WORKSPACE_DIR" ]; then
    log_info "备份当前配置..."
    ./backup.sh "pre-restore-backup-${TIMESTAMP}.tar.gz"
fi

# 创建目录
mkdir -p "$CONFIG_DIR"
mkdir -p "$WORKSPACE_DIR"

# 恢复配置
log_info "解压备份文件..."
tar -xzf "$BACKUP_FILE" -C "$SCRIPT_DIR"

log_success "配置恢复完成"
log_info "请重启服务以应用配置：docker compose restart"
