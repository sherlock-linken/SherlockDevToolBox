# v100 测试计划

## 1. 目标

验证 `v100` 在 macOS / Windows 上能完成首发版本两大核心模块的主路径和关键异常路径。

## 2. 测试范围

### 2.1 在测范围

- 首页导航
- JSON 格式化模块
- ADB 管理模块
- 配置持久化
- 基础路由和应用启动

### 2.2 不在测范围

- Linux 平台正式交付验证
- 多窗口场景
- 多语言
- 大规模性能压测
- 复杂权限沙箱场景

## 3. 测试策略

### 3.1 单元 / ViewModel 测试

目的：验证核心规则与状态流。

重点：

- JSON 提取与格式化规则
- 多行裁剪规则
- ADB 路径初始化与保存
- 设备选择、安装前置校验、错误状态流转

### 3.2 Widget / Page 测试

目的：验证主要控件、按钮启用状态和关键反馈。

重点：

- JSON 页面按钮状态
- ADB 页面安装按钮状态
- 设备列表选择行为
- 页面可见内容与状态切换

### 3.3 集成测试

目的：验证首页到模块的完整路由链路和基础模块组合行为。

## 4. 测试环境

- macOS 开发机一台
- Windows 开发机一台
- Android 真机或模拟器至少一台
- 本机存在可执行的 `adb`，或能手动指定有效路径

## 5. 入场条件

- 应用可编译
- 路由可正常注册
- 基础配置服务可初始化
- 测试所需模拟服务或设备准备完成

## 6. 出场条件

- P0 / P1 缺陷清零
- 主链路全部通过
- 关键失败路径已验证
- 已形成版本测试记录

## 7. 风险点

- ADB 路径在不同平台安装位置差异大
- 设备状态和命令输出格式受系统环境影响
- 首发版本测试资源有限，widget / integration 测试需防止脆弱断言

## 8. 建议执行命令

```bash
flutter analyze lib/modules/json_formatter lib/modules/adb_manager
flutter test test/modules/json_formatter/controllers/json_formatter_controller_test.dart
flutter test test/modules/json_formatter/views/json_formatter_page_test.dart
flutter test test/modules/adb_manager/controllers/adb_manager_controller_test.dart
```
