#!/bin/bash

# macOS应用安装脚本
# 将构建好的.app文件复制到Applications目录或桌面

APP_NAME="程序员百宝箱"
SOURCE_APP="build/macos/Build/Products/Release/programmer_toolbox.app"
DESKTOP_PATH="$HOME/Desktop"
APPLICATIONS_PATH="/Applications"

echo "🚀 macOS应用安装脚本"
echo "================================"

# 检查构建文件是否存在
if [ ! -d "$SOURCE_APP" ]; then
    echo "❌ 错误: 找不到构建的应用文件"
    echo "请先运行: flutter build macos --release"
    exit 1
fi

echo "✅ 找到应用文件: $SOURCE_APP"

# 显示应用信息
APP_SIZE=$(du -sh "$SOURCE_APP" | cut -f1)
echo "📦 应用大小: $APP_SIZE"

echo ""
echo "请选择安装位置："
echo "1) 桌面 (推荐，方便访问)"
echo "2) Applications目录 (系统标准位置)"
echo "3) 自定义位置"
echo "4) 仅显示路径，不复制"

read -p "请输入选择 (1-4): " choice

case $choice in
    1)
        DEST_PATH="$DESKTOP_PATH/$APP_NAME.app"
        echo "📋 复制到桌面..."
        ;;
    2)
        DEST_PATH="$APPLICATIONS_PATH/$APP_NAME.app"
        echo "📋 复制到Applications目录..."
        echo "⚠️  可能需要管理员权限"
        ;;
    3)
        read -p "请输入目标路径: " custom_path
        DEST_PATH="$custom_path/$APP_NAME.app"
        echo "📋 复制到自定义位置..."
        ;;
    4)
        echo "📍 应用位置: $(pwd)/$SOURCE_APP"
        echo "💡 你可以直接双击这个路径的应用来运行"
        echo "💡 或者将其拖拽到Dock栏以便快速访问"
        exit 0
        ;;
    *)
        echo "❌ 无效选择"
        exit 1
        ;;
esac

# 删除目标位置的旧版本（如果存在）
if [ -d "$DEST_PATH" ]; then
    echo "🗑️  删除旧版本..."
    rm -rf "$DEST_PATH"
fi

# 复制应用
echo "📦 复制应用文件..."
if cp -R "$SOURCE_APP" "$DEST_PATH"; then
    echo "✅ 安装成功！"
    echo ""
    echo "🎉 $APP_NAME 已安装到: $DEST_PATH"
    echo ""
    echo "使用方法："
    echo "• 双击应用图标启动"
    echo "• 或者从Launchpad中找到并启动"
    echo "• 可以拖拽到Dock栏以便快速访问"
    echo ""
    
    # 询问是否立即启动
    read -p "是否立即启动应用？(y/n): " launch_now
    if [[ $launch_now =~ ^[Yy]$ ]]; then
        echo "🚀 启动应用..."
        open "$DEST_PATH"
    fi
    
    echo ""
    echo "💡 提示："
    echo "• 应用已经是独立的，不需要Flutter环境"
    echo "• 可以安全删除源代码目录"
    echo "• 如需卸载，直接删除 $DEST_PATH 即可"
    
else
    echo "❌ 复制失败"
    if [[ $choice == 2 ]]; then
        echo "💡 尝试使用sudo权限："
        echo "sudo cp -R '$SOURCE_APP' '$DEST_PATH'"
    fi
    exit 1
fi