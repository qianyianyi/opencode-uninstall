# 🔧 OpenCode 彻底卸载工具

一个用于完全移除 OpenCode 及其相关组件的 Bash 脚本。

## 🎯 功能特性

### 全面清理
- **进程管理**: 停止所有 OpenCode 相关进程
- **文件清理**: 删除二进制文件和配置文件
- **服务移除**: 清理 systemd 服务配置
- **包管理**: 支持多种包管理器卸载
- **日志清理**: 移除所有相关日志文件

### 安全特性
- **交互确认**: 执行前需要用户确认
- **详细日志**: 完整的操作记录
- **验证检查**: 卸载后验证清理结果
- **错误处理**: 完善的错误处理和恢复

## 🚀 快速开始

### 下载脚本
```bash
curl -O https://raw.githubusercontent.com/qianyianyi/opencode-uninstall/main/opencode-uninstall.sh
chmod +x opencode-uninstall.sh
```

### 执行卸载
```bash
./opencode-uninstall.sh
```

## 📋 卸载流程

### 1. 警告确认
```
⚠️  OpenCode 彻底卸载脚本
========================================

这个脚本将执行以下操作:
  • 停止 OpenCode 相关服务
  • 删除 OpenCode 二进制文件
  • 清理配置文件和数据
  • 移除系统服务
  • 清理日志和临时文件

警告: 此操作不可逆，所有数据将被删除！
```

### 2. 进程检查
- 检查运行的 OpenCode 进程
- 显示进程详情

### 3. 服务停止
- 停止 systemd 服务
- 停止用户服务
- 强制终止残留进程

### 4. 文件清理
- 删除二进制文件
- 清理配置文件目录
- 移除系统服务文件

### 5. 包管理器清理
- 支持 apt/yum/dnf/npm
- 自动检测并卸载

### 6. 日志清理
- 系统日志文件
- 用户目录日志
- 临时文件

### 7. 验证结果
- 检查进程状态
- 验证文件删除
- 确认配置清理

## 🛠️ 支持的系统

### 操作系统
- Ubuntu 18.04+
- Debian 9+
- CentOS 7+
- RHEL 7+
- Fedora

### 包管理器
- APT (Ubuntu/Debian)
- YUM (CentOS/RHEL)
- DNF (Fedora)
- NPM (Node.js)

## 🔍 卸载目标

### 文件位置
```
二进制文件:
  /usr/local/bin/opencode
  /usr/bin/opencode
  /opt/opencode
  ~/.local/bin/opencode
  ~/opencode

配置文件:
  ~/.opencode
  ~/.config/opencode
  /etc/opencode
  /var/lib/opencode
  /var/log/opencode

服务文件:
  /etc/systemd/system/opencode.service
  /usr/lib/systemd/system/opencode.service
  ~/.config/systemd/user/opencode.service
```

### 进程名称
- `opencode`
- 包含 `opencode` 的所有进程

## ⚠️ 注意事项

### 数据备份
**重要**: 卸载前请备份重要数据:
- 项目文件
- 配置文件
- 数据库数据

### 系统影响
- 卸载后无法恢复 OpenCode 功能
- 相关依赖可能仍需手动清理
- 建议重启系统以确保完全清理

### 权限要求
- 需要 sudo 权限执行系统操作
- 部分操作需要 root 权限

## 🔧 故障排除

### 常见问题

#### 权限不足
```bash
# 使用 sudo 执行
sudo ./opencode-uninstall.sh
```

#### 进程无法终止
```bash
# 手动终止进程
sudo pkill -9 -f opencode
```

#### 文件无法删除
```bash
# 手动删除文件
sudo rm -rf /path/to/opencode/files
```

### 手动清理
如果脚本无法完全清理，可手动执行:

```bash
# 停止服务
sudo systemctl stop opencode
sudo systemctl disable opencode

# 删除文件
sudo rm -rf /usr/local/bin/opencode
sudo rm -rf /etc/opencode
sudo rm -rf /var/lib/opencode

# 清理用户目录
rm -rf ~/.opencode
rm -rf ~/.config/opencode
```

## 📄 许可证

MIT License - 详见 [LICENSE](LICENSE) 文件

## 🤝 贡献

欢迎提交 Issue 和 Pull Request!

## 📞 支持

如有问题，请创建 Issue 或联系维护者。