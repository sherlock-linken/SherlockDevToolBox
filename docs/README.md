# 文档总览

`docs/` 用于沉淀项目级长期有效的工程规范、架构基线和协作流程。
`docs/v100/` 用于沉淀 `1.0.0` 首个版本的需求、技术结论、测试与交付文档。

## 全项目文档

- `project-technical-specification.md`：项目技术规格总说明，定义技术栈、运行方式、模块边界和基础设施。
- `architecture-baseline.md`：当前代码架构基线，定义分层方式、目录职责和模块组织原则。
- `engineering-standards.md`：工程开发规范，定义编码、状态管理、文档、命名、配置和提交流程要求。
- `development-workflow.md`：团队开发工作流，定义需求、技术评审、实现、评审、测试、验收的标准路径。
- `testing-strategy.md`：项目测试策略，定义测试分层、执行命令、准入门槛和回归要求。

## `v100` 版本文档

- `README.md`：版本文档索引。
- `01-product-requirement-document.md`：产品需求文档（PRD）。
- `02-user-stories-and-acceptance.md`：用户故事、主链路和验收标准。
- `03-technical-lead-conclusion.md`：总技术负责人技术结论。
- `04-test-plan.md`：版本测试计划。
- `05-test-cases.md`：版本级测试用例与覆盖矩阵。
- `06-process-execution-log.md`：按团队开发流程反推的过程执行记录。
- `07-ownership-matrix.md`：角色与文件边界的所有权矩阵。
- `08-release-handoff.md`：面向交付和维护的版本说明。
- `09-code-review-report.md`：版本级代码审查结论。
- `10-functional-test-report.md`：版本级功能测试结果。

## 使用原则

- 项目级文档优先回答“长期怎么做”。
- 版本级文档优先回答“本次为什么做、做到什么程度、怎么验收”。
- 新版本应新增新的 `docs/vXYZ/` 目录，不要覆盖 `v100` 既有基线。
- 当代码与文档冲突时，先修正文档，再决定是否修改代码。
