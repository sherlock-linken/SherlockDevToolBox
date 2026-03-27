# v100 版本交付说明

## 1. 版本概述

- 版本号：`1.0.0+1`
- 版本代号：`v100`
- 产品名称：程序员百宝箱
- 支持平台：macOS / Windows

## 2. 交付内容

本版本交付两个核心工具：

- JSON 格式化工具
- ADB 设备管理工具

同时交付：

- 首页导航
- 本地配置保存
- 桌面窗口初始化
- 基础测试资产

## 3. 运行方式

### 开发运行

```bash
flutter pub get
flutter run -d macos
```

或：

```bash
flutter pub get
flutter run -d windows
```

### 构建发布

macOS：

```bash
flutter build macos --release
```

Windows：

```bash
flutter build windows --release
```

## 4. 用户使用说明

### JSON 格式化模块

- 支持直接粘贴 JSON 或混合文本
- 可执行格式化、压缩、校验、复制
- 如果处理日志场景，可先调整顶部“每行字符限制”

### ADB 管理模块

- 优先点击“自动检测”尝试发现 ADB
- 若失败，可手动选择 ADB 可执行文件
- 设置成功后刷新设备列表
- 选择目标设备，再选择或拖拽 APK 文件进行安装

## 5. 已知限制

- 不支持 Linux 正式交付
- 不支持多 APK 批量安装
- 不支持无线调试配对
- JSON 仅支持提取和文本格式化，不支持树形对比

## 6. 回退方式

- 若发布包异常，直接回退到上一稳定包
- 若本地配置异常，可从首页使用“重置配置”清空
- 若 ADB 异常，可重新指定路径或重启 ADB 服务

## 7. 维护建议

- 后续版本开始前先在 `docs/vXYZ/` 新建版本级文档
- 任何新功能都先补 PRD、技术结论和测试计划
- 后续应优先治理历史 integration / widget 测试稳定性
