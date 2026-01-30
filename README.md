# SherlockDevToolBox - 程序员百宝箱

一个基于Flutter的跨平台桌面应用程序，为程序员提供常用的开发工具。

## 🚀 功能特性

### 📝 JSON格式化工具
- **智能JSON提取**: 从混合文本中自动识别和提取JSON数据
- **格式化美化**: 将压缩的JSON转换为易读的格式
- **JSON压缩**: 移除不必要的空格和换行符
- **JSON验证**: 检查JSON格式的有效性
- **多行文本处理**: 支持自定义字符限制的多行文本处理
- **一键复制**: 快速复制格式化结果到剪贴板

### 📱 ADB设备管理
- **自动检测ADB**: 智能扫描系统中的Android SDK路径
- **设备列表管理**: 显示所有连接的Android设备
- **设备信息获取**: 显示设备型号和连接状态
- **APK安装**: 支持拖拽安装APK文件到Android设备
- **路径配置**: 支持手动配置ADB路径

## 🛠️ 技术架构

- **框架**: Flutter 3.24.0+
- **状态管理**: GetX
- **架构模式**: MVC (Model-View-Controller)
- **平台支持**: macOS, Windows
- **测试**: 单元测试 + 属性测试 (Property-Based Testing)

## 📦 安装和使用

### macOS
1. 下载Release中的macOS版本
2. 解压并将.app文件拖拽到Applications目录
3. 双击启动应用

### Windows
1. 下载Release中的Windows便携版
2. 解压到任意目录
3. 双击`programmer_toolbox.exe`启动

## 🔧 开发环境搭建

### 前提条件
- Flutter SDK 3.24.0+
- Dart SDK 3.8.1+
- 对于macOS: Xcode 15+
- 对于Windows: Visual Studio 2022

### 安装步骤

1. **克隆仓库**
```bash
git clone https://github.com/sherlock-linken/SherlockDevToolBox.git
cd SherlockDevToolBox
```

2. **安装依赖**
```bash
flutter pub get
```

3. **启用桌面支持**
```bash
# macOS
flutter config --enable-macos-desktop

# Windows
flutter config --enable-windows-desktop
```

4. **运行应用**
```bash
# 开发模式
flutter run -d macos  # 或 -d windows

# 构建Release版本
flutter build macos --release  # 或 flutter build windows --release
```

## 🧪 测试

项目采用双重测试策略：

### 运行所有测试
```bash
flutter test
```

### 运行特定测试
```bash
# 单元测试
flutter test test/modules/

# 集成测试
flutter test test/integration/

# 属性测试
flutter test test/modules/json_formatter/controllers/json_formatter_controller_test.dart
```

## 📁 项目结构

```
lib/
├── core/                    # 核心基础设施
│   ├── base/               # 基础类和接口
│   ├── constants/          # 常量定义
│   ├── models/             # 数据模型
│   ├── services/           # 核心服务
│   └── utils/              # 工具类
├── modules/                # 功能模块
│   ├── json_formatter/     # JSON格式化模块
│   ├── adb_manager/        # ADB管理模块
│   └── home/               # 主页模块
├── routes/                 # 路由配置
└── main.dart              # 应用入口

test/
├── core/                   # 核心功能测试
├── modules/                # 模块测试
└── integration/            # 集成测试
```

## 🔄 构建便携版

### macOS
```bash
# 构建应用
flutter build macos --release

# 安装到桌面或Applications
./install_app.sh
```

### Windows
```bash
# 在Windows机器上运行
build_portable.bat

# 或使用GitHub Actions自动构建
```

## 🤝 贡献指南

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启 Pull Request

## 📋 开发规范

- 遵循Flutter官方代码规范
- 使用GetX进行状态管理
- 每个功能模块都要有对应的测试
- 提交前运行`flutter analyze`和`flutter test`

## 🐛 问题反馈

如果遇到问题，请在[Issues](https://github.com/sherlock-linken/SherlockDevToolBox/issues)中反馈，包含以下信息：

- 操作系统版本
- Flutter版本
- 错误信息截图
- 复现步骤

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情

## 🙏 致谢

- [Flutter](https://flutter.dev/) - 跨平台UI框架
- [GetX](https://pub.dev/packages/get) - 状态管理库
- [window_manager](https://pub.dev/packages/window_manager) - 窗口管理

## 📈 版本历史

### v1.0.0 (2025-01-30)
- ✨ 初始版本发布
- 🎯 JSON格式化功能
- 📱 ADB设备管理功能
- 🖥️ macOS和Windows支持
- 🧪 完整的测试覆盖

---

**开发者**: Sherlock  
**邮箱**: [你的邮箱]  
**项目地址**: https://github.com/sherlock-linken/SherlockDevToolBox