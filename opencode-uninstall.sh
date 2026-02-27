#!/bin/bash
# OpenCode 彻底卸载脚本
# 作者: 椿卷
# 描述: 完全移除 OpenCode 及其相关组件

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() { echo -e "${GREEN}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }
info() { echo -e "${BLUE}[NOTE]${NC} $1"; }

# 显示警告信息
show_warning() {
    echo ""
    echo "========================================"
    echo "⚠️  OpenCode 彻底卸载脚本"
    echo "========================================"
    echo ""
    echo "这个脚本将执行以下操作:"
    echo "  • 停止 OpenCode 相关服务"
    echo "  • 删除 OpenCode 二进制文件"
    echo "  • 清理配置文件和数据"
    echo "  • 移除系统服务"
    echo "  • 清理日志和临时文件"
    echo ""
    echo "${RED}警告: 此操作不可逆，所有数据将被删除！${NC}"
    echo ""
}

# 确认操作
confirm_action() {
    read -p "是否继续执行卸载? (y/N): " CONFIRM
    if [[ ! $CONFIRM =~ ^[Yy]$ ]]; then
        log "操作已取消"
        exit 0
    fi
}

# 检查 OpenCode 进程
check_opencode_processes() {
    log "检查 OpenCode 进程..."
    
    PROCESS_COUNT=$(ps aux | grep -i opencode | grep -v grep | wc -l)
    if [ $PROCESS_COUNT -gt 0 ]; then
        warn "发现 $PROCESS_COUNT 个 OpenCode 相关进程:"
        ps aux | grep -i opencode | grep -v grep | head -5
    else
        log "未发现运行的 OpenCode 进程"
    fi
}

# 停止 OpenCode 服务
stop_services() {
    log "停止 OpenCode 服务..."
    
    # 停止 systemd 服务（如果存在）
    if systemctl list-unit-files | grep -q opencode; then
        sudo systemctl stop opencode 2>/dev/null || true
        sudo systemctl disable opencode 2>/dev/null || true
        log "已停止 systemd 服务"
    fi
    
    # 停止用户服务
    if systemctl --user list-unit-files | grep -q opencode; then
        systemctl --user stop opencode 2>/dev/null || true
        systemctl --user disable opencode 2>/dev/null || true
        log "已停止用户服务"
    fi
    
    # 强制终止进程
    pkill -f opencode 2>/dev/null || true
    sleep 2
    
    # 再次检查并强制终止
    if pgrep -f opencode > /dev/null; then
        warn "仍有进程运行，强制终止..."
        pkill -9 -f opencode 2>/dev/null || true
    fi
}

# 删除二进制文件
remove_binaries() {
    log "删除 OpenCode 二进制文件..."
    
    # 常见安装位置
    BINARY_PATHS=(
        "/usr/local/bin/opencode"
        "/usr/bin/opencode"
        "/opt/opencode"
        "$HOME/.local/bin/opencode"
        "$HOME/opencode"
    )
    
    for path in "${BINARY_PATHS[@]}"; do
        if [ -f "$path" ] || [ -d "$path" ]; then
            sudo rm -rf "$path"
            log "已删除: $path"
        fi
    done
}

# 清理配置文件
remove_configs() {
    log "清理配置文件和数据..."
    
    # 配置文件目录
    CONFIG_PATHS=(
        "$HOME/.opencode"
        "$HOME/.config/opencode"
        "/etc/opencode"
        "/var/lib/opencode"
        "/var/log/opencode"
    )
    
    for path in "${CONFIG_PATHS[@]}"; do
        if [ -d "$path" ]; then
            sudo rm -rf "$path"
            log "已删除配置目录: $path"
        fi
    done
}

# 移除系统服务
remove_systemd_services() {
    log "移除系统服务..."
    
    # 系统服务文件
    SERVICE_FILES=(
        "/etc/systemd/system/opencode.service"
        "/usr/lib/systemd/system/opencode.service"
        "$HOME/.config/systemd/user/opencode.service"
    )
    
    for service_file in "${SERVICE_FILES[@]}"; do
        if [ -f "$service_file" ]; then
            sudo rm -f "$service_file"
            log "已删除服务文件: $service_file"
        fi
    done
    
    # 重新加载 systemd
    if sudo systemctl daemon-reload 2>/dev/null; then
        log "已重新加载 systemd"
    fi
    
    if systemctl --user daemon-reload 2>/dev/null; then
        log "已重新加载用户 systemd"
    fi
}

# 清理包管理器安装
remove_package_installs() {
    log "检查包管理器安装..."
    
    # 检查不同的包管理器
    if command -v apt > /dev/null; then
        if apt list --installed 2>/dev/null | grep -q opencode; then
            warn "发现 apt 安装的 OpenCode，执行卸载..."
            sudo apt remove --purge -y opencode 2>/dev/null || true
        fi
    fi
    
    if command -v yum > /dev/null; then
        if yum list installed 2>/dev/null | grep -q opencode; then
            warn "发现 yum 安装的 OpenCode，执行卸载..."
            sudo yum remove -y opencode 2>/dev/null || true
        fi
    fi
    
    if command -v dnf > /dev/null; then
        if dnf list installed 2>/dev/null | grep -q opencode; then
            warn "发现 dnf 安装的 OpenCode，执行卸载..."
            sudo dnf remove -y opencode 2>/dev/null || true
        fi
    fi
    
    if command -v npm > /dev/null; then
        if npm list -g 2>/dev/null | grep -q opencode; then
            warn "发现 npm 全局安装的 OpenCode，执行卸载..."
            sudo npm uninstall -g opencode 2>/dev/null || true
        fi
    fi
}

# 清理日志文件
clean_logs() {
    log "清理日志文件..."
    
    # 查找可能的日志文件
    find /var/log -name "*opencode*" -type f 2>/dev/null | while read logfile; do
        sudo rm -f "$logfile"
        log "已删除日志文件: $logfile"
    done
    
    # 用户目录日志
    find $HOME -name "*opencode*log*" -type f 2>/dev/null | while read logfile; do
        rm -f "$logfile"
        log "已删除日志文件: $logfile"
    done
}

# 清理临时文件
clean_temp_files() {
    log "清理临时文件..."
    
    # 临时目录
    TEMP_PATHS=(
        "/tmp/opencode"
        "/var/tmp/opencode"
        "$HOME/tmp/opencode"
    )
    
    for path in "${TEMP_PATHS[@]}"; do
        if [ -d "$path" ]; then
            sudo rm -rf "$path"
            log "已删除临时目录: $path"
        fi
    done
}

# 验证卸载结果
verify_uninstall() {
    log "验证卸载结果..."
    
    # 检查进程
    if pgrep -f opencode > /dev/null; then
        error "仍有 OpenCode 进程在运行!"
        return 1
    else
        log "✓ 无运行的 OpenCode 进程"
    fi
    
    # 检查二进制文件
    if command -v opencode > /dev/null; then
        error "仍能找到 OpenCode 二进制文件!"
        return 1
    else
        log "✓ 未找到 OpenCode 二进制文件"
    fi
    
    # 检查配置文件
    CONFIG_EXISTS=false
    for path in "$HOME/.opencode" "$HOME/.config/opencode" "/etc/opencode"; do
        if [ -d "$path" ]; then
            warn "仍存在配置目录: $path"
            CONFIG_EXISTS=true
        fi
    done
    
    if [ "$CONFIG_EXISTS" = false ]; then
        log "✓ 未找到主要配置目录"
    fi
    
    return 0
}

# 显示完成信息
show_completion() {
    echo ""
    echo "========================================"
    echo "🎉 OpenCode 卸载完成！"
    echo "========================================"
    echo ""
    echo "📊 卸载摘要:"
    echo "  • 停止所有相关服务"
    echo "  • 删除二进制文件"
    echo "  • 清理配置和数据"
    echo "  • 移除系统服务"
    echo "  • 清理日志和临时文件"
    echo ""
    echo "🔍 建议后续操作:\