#!/bin/bash

# Windows便携版构建脚本
# 用于在macOS上交叉编译Windows版本

echo "开始构建Windows便携版..."

# 检查Flutter是否支持Windows
if ! flutter config | grep -q "enable-windows-desktop: true"; then
    echo "启用Windows桌面支持..."
    flutter config --enable-windows-desktop
fi

# 清理之前的构建
echo "清理之前的构建..."
flutter clean

# 获取依赖
echo "获取依赖..."
flutter pub get

# 构建Windows Release版本
echo "构建Windows Release版本..."
flutter build windows --release

# 检查构建是否成功
if [ ! -d "build/windows/x64/runner/Release" ]; then
    echo "错误: Windows构建失败"
    exit 1
fi

# 创建便携版目录
PORTABLE_DIR="programmer_toolbox_windows_portable"
echo "创建便携版目录: $PORTABLE_DIR"

# 删除旧的便携版目录（如果存在）
rm -rf "$PORTABLE_DIR"

# 创建新的便携版目录
mkdir -p "$PORTABLE_DIR"

# 复制主要文件
echo "复制应用文件..."
cp -r build/windows/x64/runner/Release/* "$PORTABLE_DIR/"

# 创建启动脚本
echo "创建启动脚本..."
cat > "$PORTABLE_DIR/启动程序员百宝箱.bat" << 'EOF'
@echo off
chcp 65001 > nul
echo 正在启动程序员百宝箱...
start "" "programmer_toolbox.exe"
EOF

# 创建README文件
echo "创建README文件..."
cat > "$PORTABLE_DIR/README.txt" << 'EOF'
程序员百宝箱 - Windows便携版
================================

使用说明：
1. 双击 "programmer_toolbox.exe" 或 "启动程序员百宝箱.bat" 启动程序
2. 首次运行可能需要几秒钟加载时间
3. 如果遇到问题，请确保Windows系统已安装Visual C++ Redistributable

功能介绍：
- JSON格式化：支持JSON文本的格式化、压缩和验证
- ADB设备管理：管理Android设备，支持APK安装

系统要求：
- Windows 10 或更高版本
- x64架构

版本：1.0.0
构建时间：$(date)
EOF

# 创建zip包
echo "创建zip包..."
ZIP_NAME="programmer_toolbox_windows_portable_v1.0.0.zip"

# 删除旧的zip文件（如果存在）
rm -f "$ZIP_NAME"

# 创建zip包
if command -v zip >/dev/null 2>&1; then
    zip -r "$ZIP_NAME" "$PORTABLE_DIR"
else
    echo "警告: 未找到zip命令，请手动压缩 $PORTABLE_DIR 目录"
fi

echo "构建完成！"
echo "便携版目录: $PORTABLE_DIR"
if [ -f "$ZIP_NAME" ]; then
    echo "ZIP包: $ZIP_NAME"
    echo "文件大小: $(du -h "$ZIP_NAME" | cut -f1)"
fi

echo ""
echo "使用说明："
echo "1. 将 $ZIP_NAME 发送给用户"
echo "2. 用户解压后运行 programmer_toolbox.exe 即可使用"
echo "3. 无需安装，解压即用"