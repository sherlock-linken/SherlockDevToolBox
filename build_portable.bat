@echo off
chcp 65001
echo 开始构建Windows便携版...

echo 清理之前的构建...
flutter clean

echo 获取依赖...
flutter pub get

echo 构建Windows Release版本...
flutter build windows --release

if not exist "build\windows\x64\runner\Release" (
    echo 错误: Windows构建失败
    pause
    exit /b 1
)

echo 创建便携版包...
powershell -ExecutionPolicy Bypass -File create_portable.ps1

echo 构建完成！
pause