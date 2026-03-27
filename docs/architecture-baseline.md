# 架构基线

## 1. 架构结论

当前项目应以“桌面客户端 + 模块化 MVVM”作为长期基线。

这份基线不是抽象建议，而是后续维护必须遵循的默认组织方式。

## 2. 分层模型

### 2.1 Core 层

位置：`lib/core/`

职责：

- 承载平台无关或跨模块共享的基础设施
- 包含常量、模型、基础接口、通用服务和工具函数
- 不承载具体业务页面逻辑

子目录职责：

- `base/`：基础接口和抽象定义
- `constants/`：应用级常量
- `models/`：数据模型
- `services/`：跨模块服务
- `utils/`：无状态工具类

### 2.2 Module 层

位置：`lib/modules/<module_name>/`

每个功能模块应保持以下角色清晰分离：

- `views/`：页面和组件，只处理渲染、事件转发和 UI 副作用
- `viewmodels/`：模块状态、命令和业务流程协调
- `services/`：模块内服务，封装领域能力或底层操作
- `binding.dart`：模块依赖注册入口

### 2.3 Route 层

位置：`lib/routes/`

职责：

- 维护统一路由表
- 定义初始路由和未知路由兜底
- 负责模块页面与模块依赖绑定的连接

## 3. MVVM 约束

### 3.1 View

View 允许做的事：

- 构建页面结构和组件树
- 监听 ViewModel 响应式状态
- 处理纯 UI 副作用，例如 Snackbar、剪贴板、对话框
- 管理纯界面控制器，例如 `TextEditingController`

View 禁止做的事：

- 直接执行系统命令
- 直接读写配置存储
- 直接解析业务数据
- 在页面内部自行拼出业务规则

### 3.2 ViewModel

ViewModel 允许做的事：

- 维护页面状态
- 协调模块业务流程
- 调用 service
- 输出 UI 可消费的状态和事件

ViewModel 禁止做的事：

- 直接持有 Widget 或 BuildContext
- 直接拼装复杂界面布局
- 依赖页面生命周期之外的 UI 组件实例

### 3.3 Service

Service 允许做的事：

- 封装平台命令、文件处理、数据转换等可复用能力
- 对外暴露稳定方法
- 把底层异常转换为模块能理解的错误

Service 禁止做的事：

- 操作页面状态
- 直接调用 GetX 路由或 Snackbar
- 混入视图层文案逻辑

## 4. 当前模块落点

### 4.1 JSON 格式化模块

当前已符合 MVVM 主体结构：

- `JsonFormatterPage` 负责视图和 UI 事件消费
- `JsonFormatterViewModel` 负责状态、格式化命令和输出事件
- `JsonFormatterService` 负责提取、格式化、压缩和校验能力

### 4.2 ADB 管理模块

当前已符合 MVVM 主体结构：

- `AdbManagerPage` 与 widgets 负责视图分区
- `AdbManagerViewModel` 负责路径初始化、设备刷新、安装流程和状态管理
- `AdbService` 负责与 `adb` 命令行交互

### 4.3 首页模块

首页仍使用 `HomeController` 命名，但其职责实际接近 ViewModel。后续可在不改行为的前提下统一命名风格。

## 5. 依赖方向

只允许以下依赖方向：

- `views -> viewmodels`
- `viewmodels -> services`
- `services -> core`
- `binding -> services/viewmodels`
- `routes -> pages/bindings`

不允许以下反向依赖：

- `service -> viewmodel`
- `service -> view`
- `viewmodel -> view`
- `core -> module`

## 6. 模块边界规则

- 模块间不得直接读写彼此内部状态
- 跨模块共享能力必须上移到 `core`
- 新增模块时，不允许把独有逻辑直接塞入 `core`
- 每个模块必须能单独通过 binding 完成依赖注入

## 7. 文案与配置规则

- 用户可见文案优先收敛到常量或模块级配置位置
- 配置读写必须经由 `ConfigService`
- ADB 路径之外的新增模块设置应优先写入 `moduleSettings`

## 8. 路由与导航规则

- 页面跳转统一通过 GetX 路由
- 路由常量统一由 `AppConstants` 或 `AppRoutes` 维护
- 不允许在页面里硬编码魔法路由字符串

## 9. 重构约束

后续重构必须遵守：

- 先保证行为等价，再讨论命名或结构纯度
- 先给模块补文档和测试，再做跨模块抽象
- 任何跨模块共享抽象都要证明至少被两个模块稳定复用
