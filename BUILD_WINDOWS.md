# Windows便携版构建指南

## 前提条件

1. **Windows 10/11** 系统
2. **Flutter SDK** (推荐版本 3.24.0 或更高)
3. **Visual Studio 2022** 或 **Visual Studio Build Tools 2022**
4. **Git** (可选，用于克隆代码)

## 安装步骤

### 1. 安装Flutter

1. 下载Flutter SDK: https://flutter.dev/docs/get-started/install/windows
2. 解压到 `C:\flutter` 目录
3. 将 `C:\flutter\bin` 添加到系统PATH环境变量
4. 运行 `flutter doctor` 检查安装

### 2. 安装Visual Studio

1. 下载Visual Studio 2022 Community: https://visualstudio.microsoft.com/
2. 安装时选择 "使用C++的桌面开发" 工作负载
3. 确保包含 "Windows 10/11 SDK" 和 "CMake工具"

### 3. 启用Windows桌面支持

```bash
flutter config --enable-windows-desktop
```

## 构建步骤

### 1. 获取源代码

```bash
# 如果使用Git
git clone <repository-url>
cd programmer_toolbox

# 或者直接解压源代码包到 programmer_toolbox 目录
```

### 2. 安装依赖

```bash
flutter pub get
```

### 3. 构建Release版本

```bash
flutter build windows --release
```

### 4. 创建便携版包

运行以下PowerShell脚本：

```powershell
# 创建便携版目录
$portableDir = "programmer_toolbox_windows_portable"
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
Compress-Archive -Path $portableDir -DestinationPath $zipName -Force

Write-Host "构建完成！"
Write-Host "便携版目录: $portableDir"
Write-Host "ZIP包: $zipName"

$fileSize = (Get-Item $zipName).Length
$fileSizeMB = [math]::Round($fileSize / 1MB, 2)
Write-Host "文件大小: $fileSizeMB MB"
```

### 5. 一键构建脚本

将以下内容保存为 `build_portable.bat`：

```batch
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
```

将以下内容保存为 `create_portable.ps1`：

```powershell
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
```

## 故障排除

### 常见问题

1. **构建失败 - Visual Studio未找到**
   - 确保安装了Visual Studio 2022和C++工作负载
   - 运行 `flutter doctor` 检查配置

2. **构建失败 - Windows SDK未找到**
   - 在Visual Studio Installer中安装Windows 10/11 SDK

3. **应用无法启动**
   - 确保目标Windows系统安装了Visual C++ Redistributable
   - 下载地址: https://aka.ms/vs/17/release/vc_redist.x64.exe

4. **文件过大**
   - Release构建通常在20-50MB之间
   - 如果过大，检查是否包含了不必要的文件

## 分发说明

1. 将生成的ZIP文件发送给用户
2. 用户解压到任意目录
3. 双击 `programmer_toolbox.exe` 或 `启动程序员百宝箱.bat` 运行
4. 无需安装，解压即用

## 注意事项

- 便携版包含所有必要的运行时文件
- 首次启动可能需要几秒钟初始化时间
- 建议在Windows 10 1903或更高版本上运行
- 如果遇到权限问题，尝试以管理员身份运行