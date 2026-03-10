#!/bin/bash
# OpenClaw Docker 一键部署脚本
# 用法：./deploy.sh

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# 检查前置条件
check_prerequisites() {
    log_info "检查前置条件..."
    
    # 检查 Docker
    if ! command -v docker &> /dev/null; then
        log_error "Docker 未安装，请先安装 Docker"
        exit 1
    fi
    
    # 检查 Docker Compose
    if ! command -v docker compose &> /dev/null && ! command -v docker-compose &> /dev/null; then
        log_error "Docker Compose 未安装，请先安装 Docker Compose"
        exit 1
    fi
    
    # 检查 .env 文件
    if [ ! -f ".env" ]; then
        log_warn ".env 文件不存在，从 .env.example 复制"
        cp .env.example .env
        log_error "请编辑 .env 文件配置必要参数，特别是 OPENCLAW_GATEWAY_TOKEN"
        exit 1
    fi
    
    # 检查 OPENCLAW_GATEWAY_TOKEN
    source .env
    if [ -z "$OPENCLAW_GATEWAY_TOKEN" ]; then
        log_error "OPENCLAW_GATEWAY_TOKEN 未设置，请在 .env 文件中配置"
        exit 1
    fi
    
    log_success "前置检查通过"
}

# 创建目录结构
create_directories() {
    log_info "创建目录结构..."
    
    # 配置目录
    CONFIG_DIR=${OPENCLAW_CONFIG_DIR:-./config}
    WORKSPACE_DIR=${OPENCLAW_WORKSPACE_DIR:-./workspace}
    
    mkdir -p "$CONFIG_DIR"
    mkdir -p "$WORKSPACE_DIR"
    
    # 设置权限
    chmod 755 "$CONFIG_DIR"
    chmod 755 "$WORKSPACE_DIR"
    
    log_success "目录创建完成"
    log_info "  配置目录：$CONFIG_DIR"
    log_info "  工作区：$WORKSPACE_DIR"
}

# 构建镜像
build_image() {
    log_info "构建 Docker 镜像..."
    
    # 检查是否需要构建
    if [ "$OPENCLAW_IMAGE" = "openclaw:local" ]; then
        log_info "使用本地构建镜像..."
        
        # 构建命令
        BUILD_ARGS=""
        if [ -n "$OPENCLAW_INSTALL_BROWSER" ]; then
            BUILD_ARGS="$BUILD_ARGS --build-arg OPENCLAW_INSTALL_BROWSER=$OPENCLAW_INSTALL_BROWSER"
        fi
        if [ -n "$OPENCLAW_INSTALL_DOCKER_CLI" ]; then
            BUILD_ARGS="$BUILD_ARGS --build-arg OPENCLAW_INSTALL_DOCKER_CLI=$OPENCLAW_INSTALL_DOCKER_CLI"
        fi
        
        docker build -t ${OPENCLAW_IMAGE:-openclaw:local} $BUILD_ARGS .
        
        log_success "镜像构建完成"
    else
        log_info "使用远程镜像：$OPENCLAW_IMAGE"
        docker pull $OPENCLAW_IMAGE || log_warn "镜像拉取失败，将尝试本地构建"
    fi
}

# 启动服务
start_services() {
    log_info "启动 OpenClaw 服务..."
    
    # 使用 docker compose 或 docker-compose
    if command -v docker compose &> /dev/null; then
        COMPOSE_CMD="docker compose"
    else
        COMPOSE_CMD="docker-compose"
    fi
    
    $COMPOSE_CMD up -d
    
    log_success "服务启动完成"
}

# 健康检查
health_check() {
    log_info "等待服务启动..."
    sleep 10
    
    log_info "检查服务健康状态..."
    
    GATEWAY_PORT=${OPENCLAW_GATEWAY_PORT:-18789}
    
    # 检查容器状态
    if command -v docker compose &> /dev/null; then
        COMPOSE_CMD="docker compose"
    else
        COMPOSE_CMD="docker-compose"
    fi
    
    $COMPOSE_CMD ps
    
    # 检查 Gateway 响应
    if curl -s "http://127.0.0.1:$GATEWAY_PORT/healthz" &> /dev/null; then
        log_success "Gateway 健康检查通过"
    else
        log_warn "Gateway 健康检查失败，请查看日志：docker compose logs openclaw-gateway"
    fi
}

# 显示访问信息
show_access_info() {
    echo ""
    log_success "=========================================="
    log_success "  OpenClaw 部署完成！"
    log_success "=========================================="
    echo ""
    log_info "服务状态：docker compose ps"
    log_info "查看日志：docker compose logs -f"
    log_info "停止服务：docker compose down"
    echo ""
    log_info "访问地址：http://localhost:${OPENCLAW_GATEWAY_PORT:-18789}"
    log_info "API Token: $OPENCLAW_GATEWAY_TOKEN"
    echo ""
    log_warn "请妥善保管 API Token，不要泄露给他人"
    echo ""
}

# 主函数
main() {
    echo ""
    log_info "=========================================="
    log_info "  OpenClaw Docker 一键部署"
    log_info "=========================================="
    echo ""
    
    check_prerequisites
    create_directories
    build_image
    start_services
    health_check
    show_access_info
}

# 执行
main "$@"
