# 测试策略

## 1. 测试目标

测试目标不是单纯提高用例数量，而是确保桌面工具在常见输入、异常输入和本机依赖异常下仍能稳定工作。

## 2. 测试分层

### 2.1 Core 层测试

覆盖内容：

- JSON 工具函数
- 平台工具函数
- 通用模型和基础服务

目标：验证最小单元逻辑稳定，不依赖页面层。

### 2.2 Module ViewModel 测试

覆盖内容：

- 输入输出状态变更
- 成功路径
- 错误路径
- 配置读写和模块初始化逻辑

目标：保证模块主业务流程稳定。

### 2.3 Widget / Page 测试

覆盖内容：

- 页面关键控件可见性
- 按钮状态切换
- 用户输入和操作反馈
- 关键交互入口

目标：保证主要交互没有明显断裂。

### 2.4 Integration 测试

覆盖内容：

- 路由连接是否有效
- 模块之间导航链路是否可用
- 核心流程的组合行为

目标：保证项目作为完整应用可以联通运行。

## 3. 当前重点测试对象

### 3.1 JSON 格式化模块

必须覆盖：

- 混合文本中的 JSON 提取
- 多行输入裁剪规则
- 格式化成功路径
- 无效 JSON 错误路径
- 输出复制条件

### 3.2 ADB 管理模块

必须覆盖：

- ADB 路径检测与校验
- 已保存路径恢复
- 设备列表刷新
- 设备选择与取消选择
- APK 安装前置校验
- ADB 服务重启

## 4. 版本前最小验证集

每次提测前至少执行：

```bash
flutter analyze lib/modules/json_formatter lib/modules/adb_manager
flutter test test/modules/json_formatter/controllers/json_formatter_controller_test.dart
flutter test test/modules/json_formatter/views/json_formatter_page_test.dart
flutter test test/modules/adb_manager/controllers/adb_manager_controller_test.dart
```

如果改动触达首页或路由，还应补跑相关 page / integration 测试。

## 5. 回归要求

以下场景任一受影响时，必须补回归：

- 路由变更
- 配置结构变更
- ViewModel 字段或命令变更
- ADB 路径校验规则变更
- JSON 提取 / 压缩 / 校验逻辑变更

## 6. 缺陷分级建议

- P0：应用无法启动、主模块无法进入
- P1：主功能不可用或结果错误
- P2：异常路径处理错误、状态显示错误、用户反馈缺失
- P3：样式、文案或次要交互不一致

## 7. 已知现状

当前仓库测试资源较多，但存在历史遗留问题：

- 一部分 integration 测试与现状代码不完全一致
- 个别 widget 测试依赖较脆弱
- 测试命名和真实覆盖对象存在历史 `Controller` 命名残留

后续应分两步治理：

1. 先保证核心模块 ViewModel 测试稳定可执行
2. 再系统清理 integration 和 widget 测试的历史问题
