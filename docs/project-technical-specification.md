# 项目技术规格说明

## 1. 文档目的

本文档用于定义 `programmer_toolbox` 的长期技术规格，作为后续团队开发、版本规划、重构和维护的基线。

## 2. 项目定位

`programmer_toolbox` 是一个面向程序员的本地桌面工具箱，当前包含两个可交付模块：

- JSON 格式化工具
- ADB 设备管理工具

项目不依赖远程后端服务，不涉及账户体系、云端存储或服务端接口，核心能力全部运行在本地桌面进程中。

## 3. 技术栈

### 3.1 基础栈

- 客户端框架：Flutter
- 开发语言：Dart 3.8+
- 状态管理 / 路由 / 依赖注入：GetX
- 本地配置存储：SharedPreferences
- 桌面能力：`window_manager`
- 文件选择：`file_picker`
- 拖拽能力：`desktop_drop`
- 本地进程执行：`process` + `dart:io`

### 3.2 目标平台

- macOS
- Windows

当前代码中没有 Linux 平台的正式交付承诺。

## 4. 启动与运行模型

应用启动流程如下：

1. `main()` 初始化 Flutter 运行时。
2. 初始化窗口管理器并设置桌面窗口大小、最小尺寸、居中和标题栏样式。
3. 注册核心基础服务：`PlatformService`、`ConfigService`。
4. 通过 `GetMaterialApp` 启动应用并注册路由。
5. 默认进入首页，再从首页进入具体工具模块。

推荐本地运行命令：

```bash
flutter pub get
flutter run -d macos
```

Windows 开发运行：

```bash
flutter pub get
flutter run -d windows
```

## 5. 模块清单

### 5.1 首页模块

职责：

- 展示可用工具列表
- 提供模块导航入口
- 提供重置配置和关于对话框

主要文件：

- `lib/modules/home/home_page.dart`
- `lib/modules/home/home_controller.dart`
- `lib/modules/home/home_binding.dart`

### 5.2 JSON 格式化模块

职责：

- 从混合文本中提取 JSON
- 对 JSON 做格式化、压缩、校验
- 支持多行日志裁剪规则
- 支持复制输出结果

主要文件：

- `lib/modules/json_formatter/views/json_formatter_page.dart`
- `lib/modules/json_formatter/viewmodels/json_formatter_view_model.dart`
- `lib/modules/json_formatter/services/json_formatter_service.dart`
- `lib/modules/json_formatter/json_formatter_binding.dart`

### 5.3 ADB 管理模块

职责：

- 检测和校验 ADB 可执行文件路径
- 查询已连接 Android 设备
- 获取设备真实型号
- 支持选择 APK 文件并安装到指定设备
- 支持重启 ADB Server

主要文件：

- `lib/modules/adb_manager/views/adb_manager_page.dart`
- `lib/modules/adb_manager/viewmodels/adb_manager_view_model.dart`
- `lib/modules/adb_manager/services/adb_service.dart`
- `lib/modules/adb_manager/adb_manager_binding.dart`

## 6. 核心基础设施

### 6.1 `PlatformService`

职责：

- 封装跨平台命令执行
- 在系统 PATH 和常见 SDK 目录中查找可执行文件
- 处理平台差异，例如可执行文件扩展名和环境变量展开

### 6.2 `ConfigService`

职责：

- 管理应用级本地配置
- 负责 ADB 路径等持久化数据读写
- 提供模块级配置字段的读写扩展点

### 6.3 路由系统

路由由 `AppPages` + `AppRoutes` 统一维护，采用 GetX `GetPage` 方式注册。

当前已知路由：

- `/`：首页
- `/json-formatter`：JSON 格式化
- `/adb-manager`：ADB 管理
- `/unknown`：未知路由兜底页

## 7. 数据与状态规格

### 7.1 本地持久化数据

当前持久化内容有限，主要包括：

- `lastAdbPath`：最近一次有效的 ADB 路径
- `moduleSettings`：模块级扩展设置容器

### 7.2 运行时状态

运行时状态以模块内 ViewModel 的响应式字段为主，例如：

- 输入文本
- 输出文本
- 当前错误状态
- 当前设备列表
- 选中设备
- 当前 APK 路径
- 当前加载状态

## 8. 外部依赖边界

### 8.1 系统依赖

ADB 管理模块依赖本机存在可执行的 `adb`。如果系统 PATH 不可用，则依赖用户手动指定路径。

### 8.2 文件系统依赖

- 选择 ADB 文件时需要读取本地文件路径
- 选择 APK 文件时需要读取本地 APK 文件路径
- 配置通过 SharedPreferences 写入本地持久化存储

### 8.3 不存在的依赖

以下能力当前明确不在项目范围内：

- 后端 API
- 数据库
- 登录鉴权
- 网络同步
- 多用户协作

## 9. 非功能性要求

- 桌面窗口应可正常显示并具备最小尺寸约束
- 主要操作应给出明确状态或错误反馈
- 模块必须可单独测试
- 任何工具操作失败时不能导致应用整体崩溃
- 无远程依赖时应支持离线运行

## 10. 当前已知技术债

- 历史测试中存在一批与当前代码不一致的用例和分析告警，需要后续专项治理
- 首页模块仍是 `HomeController` 命名，未完全统一到 `ViewModel` 风格
- 文案尚未统一抽离到更细的模块级文案层
- 桌面布局目前以横向双栏为主，移动端与 Linux 暂无正式支持目标

## 11. 后续版本技术扩展原则

- 新工具模块必须遵循现有 `module / binding / viewmodel / service` 结构
- 新增系统能力优先经由 `core/services` 或 `core/base` 扩展，不允许在页面内直接堆系统调用
- 如果未来引入远程接口，必须先新增接口契约文档，再进入实现
