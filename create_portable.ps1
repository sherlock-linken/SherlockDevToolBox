# 创建便携版目录
$portableDir = "programmer_toolbox_windows_portable"
if (Test-Path $portableDir) {
    Remove-Item $portableDir -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $portableDir

# 复制构建文件
Copy-Item -Path "build/windows/x64/runner/Release/*" -Destination $portableDir -Recurse -Force

# 创建启动脚本
@"
@echo off
chcp 65001 > nul
echo 正在启动程序员百宝箱...
start "" "programmer_toolbox.exe"
"@ | Out-File -FilePath "$portableDir/启动程序员百宝箱.bat" -Encoding ASCII

# 创建README文件
@"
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
构建时间：$(Get-Date)
"@ | Out-File -FilePath "$portableDir/README.txt" -Encoding UTF8

# 创建ZIP包
$zipName = "programmer_toolbox_windows_portable_v1.0.0.zip"
if (Test-Path $zipName) {
    Remove-Item $zipName -Force
}
Compress-Archive -Path $portableDir -DestinationPath $zipName -Force

Write-Host "构建完成！"
Write-Host "便携版目录: $portableDir"
Write-Host "ZIP包: $zipName"

$fileSize = (Get-Item $zipName).Length
$fileSizeMB = [math]::Round($fileSize / 1MB, 2)
Write-Host "文件大小: $fileSizeMB MB"