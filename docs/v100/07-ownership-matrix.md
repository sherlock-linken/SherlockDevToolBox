# 所有权矩阵

当前阶段：`v100` 首发版本开发

角色：项目经理
- 允许修改：`docs/**`、`README.md`、共享流程文件、版本说明文件
- 禁止修改：未评审前的模块业务实现文件
- 持有的共享文件：`pubspec.yaml`、`lib/routes/**`、`lib/core/**`

角色：总技术负责人
- 允许修改：技术方案、技术结论文档、架构基线文档
- 禁止修改：页面细节实现、测试脚本实现
- 持有的共享技术文件 / 契约文件：`docs/project-technical-specification.md`、`docs/architecture-baseline.md`、`docs/v100/03-technical-lead-conclusion.md`

角色：客户端工程师A
- 允许修改：`lib/modules/json_formatter/**`
- 禁止修改：`lib/modules/adb_manager/**`、共享核心服务
- 依赖：`lib/core/**`、`lib/routes/**`

角色：客户端工程师B
- 允许修改：`lib/modules/adb_manager/**`
- 禁止修改：`lib/modules/json_formatter/**`、共享核心服务
- 依赖：`lib/core/**`、`lib/routes/**`

角色：功能测试工程师
- 允许修改：`test/**`、测试计划和测试记录文件
- 禁止修改：生产代码

角色：代码审查员
- 只读范围：全仓库

角色：UI验收师
- 只读范围：页面截图、设计基线、可视化页面文件

冲突防线：
- `lib/core/**`、`lib/routes/**`、`pubspec.yaml`、`README.md` 绝不允许并发修改
- `docs/project-technical-specification.md`、`docs/architecture-baseline.md` 必须由项目经理或总技术负责人裁决后修改
- 同一模块的 `view / viewmodel / service / binding` 同阶段默认归同一客户端工程师负责，避免跨文件拉扯
