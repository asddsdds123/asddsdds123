#!/usr/bin/env bash
set -euo pipefail

# ===========================================
# OpenClaw 一键部署脚本
# ===========================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log()   { echo -e "${GREEN}[OpenClaw]${NC} $*"; }
warn()  { echo -e "${YELLOW}[警告]${NC} $*"; }
error() { echo -e "${RED}[错误]${NC} $*" >&2; }

# 检查依赖
check_deps() {
    log "检查系统依赖..."

    if ! command -v docker &>/dev/null; then
        error "未安装 Docker。请先安装: https://docs.docker.com/get-docker/"
        exit 1
    fi

    if ! docker compose version &>/dev/null; then
        error "未安装 Docker Compose v2。请升级 Docker 或安装 docker-compose-plugin。"
        exit 1
    fi

    log "依赖检查通过。"
}

# 配置环境变量
setup_env() {
    if [ ! -f .env ]; then
        log "创建 .env 配置文件..."
        cp .env.example .env

        warn "请编辑 .env 文件，填入你的 Kimi API Key："
        warn "  1. 访问 https://platform.moonshot.cn/ 获取 API Key"
        warn "  2. 编辑 .env 文件: nano .env"
        warn "  3. 将 OPENAI_API_KEY 设置为你的 Moonshot API Key"
        echo ""
        read -p "是否已准备好 API Key？(y/n): " ready
        if [ "$ready" != "y" ] && [ "$ready" != "Y" ]; then
            log "请配置好 .env 后重新运行此脚本。"
            exit 0
        fi
    else
        log "检测到已有 .env 配置文件。"
    fi
}

# 启动服务
start_services() {
    log "拉取 OpenClaw 镜像..."
    docker compose pull

    log "启动 OpenClaw 服务..."
    docker compose up -d

    log "等待服务启动..."
    sleep 5

    # 健康检查
    local retries=10
    local count=0
    while [ $count -lt $retries ]; do
        if curl -fsS http://127.0.0.1:${OPENCLAW_PORT:-18789}/healthz &>/dev/null; then
            log "OpenClaw 启动成功！"
            echo ""
            echo "==========================================="
            echo "  OpenClaw 已成功部署！"
            echo "  访问地址: http://127.0.0.1:${OPENCLAW_PORT:-18789}/"
            echo "  健康检查: http://127.0.0.1:${OPENCLAW_PORT:-18789}/healthz"
            echo "==========================================="
            echo ""
            echo "常用命令:"
            echo "  查看日志:   docker compose logs -f"
            echo "  停止服务:   docker compose down"
            echo "  重启服务:   docker compose restart"
            echo "  查看状态:   docker compose ps"
            echo ""
            return 0
        fi
        count=$((count + 1))
        sleep 3
    done

    warn "服务可能还在启动中，请查看日志: docker compose logs -f"
}

# 主流程
main() {
    log "开始部署 OpenClaw..."
    echo ""

    check_deps
    setup_env
    start_services
}

cd "$(dirname "$0")"
main "$@"
