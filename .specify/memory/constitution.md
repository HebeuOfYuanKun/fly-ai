<!--
  Sync Impact Report
  ===================
  Version change: 0.0.0 → 1.0.0
  Bump rationale: MAJOR — 首次正式制定项目宪法，所有原则从模板占位符替换为具体内容

  Modified principles:
    - [PRINCIPLE_1_NAME] → I. 代码质量 (Code Quality)
    - [PRINCIPLE_2_NAME] → II. 测试标准 (Testing Standards)
    - [PRINCIPLE_3_NAME] → III. 用户体验一致性 (UX Consistency)
    - [PRINCIPLE_4_NAME] → IV. 性能要求 (Performance Requirements)

  Added sections:
    - Core Principles: 4 条具体原则
    - 质量门禁 (Quality Gates)
    - 开发工作流 (Development Workflow)
    - Governance

  Removed sections:
    - [PRINCIPLE_5_NAME] — 合并至其他原则中
    - 模板占位符全部替换

  Templates requiring updates:
    - .specify/templates/plan-template.md ✅ 无需修改（Constitution Check 已为动态引用）
    - .specify/templates/spec-template.md ✅ 无需修改（Success Criteria 已包含性能与 UX 指标）
    - .specify/templates/tasks-template.md ✅ 无需修改（Polish Phase 已包含性能优化与安全加固）
    - .specify/templates/checklist-template.md ✅ 无需修改（动态生成，依赖宪法原则）

  Deferred TODOs: 无
-->

# Fly AI Constitution

## Core Principles

### I. 代码质量 (Code Quality) — 不可妥协

代码是团队的长期资产，质量直接决定项目的可维护性和迭代速度。

- 所有代码 MUST 通过静态分析检查（Linter/Formatter），零警告方可合并
- 严禁 `SELECT *`，SQL 查询 MUST 明确列出字段名
- ORM 查询 MUST 使用类型安全的 Lambda 写法，严禁硬编码字符串
- 严禁使用 `BeanUtils.copyProperties`，MUST 使用 Getter/Setter 手动赋值或 MapStruct
- 时间日期 MUST 使用 `java.time` 系列 API，严禁 `java.util.Date`
- 命名规范：类名 PascalCase、方法/变量 camelCase、常量 UPPER_SNAKE_CASE、包名全小写
- 实体类严禁使用表前缀或 `DO` 后缀；主键默认雪花算法
- 每个公开方法 MUST 包含中文 Javadoc，说明功能、参数与返回值
- 拒绝过度抽象：优先使用现有方法，简单逻辑保持线性可读性，不为拆分而拆分
- 循环内严禁创建新对象（如 `StringBuilder` MUST 在循环外初始化）
- Controller 层完成的校验（`@Validated`），Service 层严禁重复检查
- 更新操作需清空字段时，MUST 使用 `UpdateWrapper.set(key, null)`，严禁直接 `setXxx(null)`

**原理**: 高质量代码降低认知负担、减少回归缺陷、加速新成员上手。技术债务的成本随时间指数增长，前期严格把控是最经济的策略。

### II. 测试标准 (Testing Standards) — 不可妥协

测试是需求的可执行文档，是重构的安全网，是持续交付的基石。

- 所有用户故事 MUST 具备独立可测试性：单独实现任意一个故事都能形成可验证的 MVP
- 测试金字塔结构 MUST 遵循：单元测试 > 集成测试 > 端到端测试（数量递减）
- 单元测试覆盖率 MUST 不低于 80%，核心业务逻辑覆盖率 MUST 不低于 90%
- 每个 API 端点 MUST 具备契约测试（Contract Test），验证请求/响应结构
- 集成测试 MUST 覆盖以下场景：跨服务通信、数据库读写、外部依赖交互、共享 Schema 变更
- 测试 MUST 具备幂等性：可重复运行，不依赖外部状态或执行顺序
- 测试命名 MUST 清晰表达意图：`should_returnError_when_userNotFound` 而非 `test1`
- 验收场景 MUST 使用 Given-When-Then 格式，确保需求可追溯
- CI 流水线中所有测试 MUST 通过方可合并，零容忍 flaky test

**原理**: 没有测试保障的代码是不可信的。测试不是开发的负担，而是交付信心的来源。测试覆盖率不是目标本身，而是衡量需求理解深度的指标。

### III. 用户体验一致性 (UX Consistency) — 不可妥协

一致的用户体验是产品专业性的体现，降低用户认知成本，提升操作效率。

- API 响应格式 MUST 全局统一：`{"code": int, "message": string, "data": object}`
- 错误码体系 MUST 全局统一定义，按业务域分段（如 1xxxx 用户模块、2xxxx 订单模块）
- HTTP 状态码使用 MUST 语义正确：200 成功、400 参数错误、401 未认证、403 无权限、404 不存在、500 服务端错误
- 分页接口 MUST 使用统一结构：`{"records": [], "total": int, "page": int, "size": int}`
- 字段命名 MUST 前后端一致：接口文档中的字段名即为前端使用的字段名，严禁私自映射
- 日期时间格式 MUST 统一为 ISO 8601（`yyyy-MM-dd'T'HH:mm:ss`），时区明确标注
- 逻辑布尔值在数据库（TINYINT/BIT）与接口（Boolean）中 MUST 类型一致
- 用户可感知的操作 MUST 提供明确反馈（成功提示/错误信息/加载状态）
- 国际化设计 SHOULD 从第一天考虑，所有面向用户的文案 MUST 支持外部化配置

**原理**: 不一致的体验会侵蚀用户信任。每一个不一致的细节都是用户的额外认知负担。统一的契约降低前后端协作成本，减少因理解偏差导致的缺陷。

### IV. 性能要求 (Performance Requirements) — 不可妥协

性能是用户体验的隐形维度，也是系统可扩展性的基础。

- 常规 API 响应时间 MUST 控制在 200ms 以内（P95），复杂查询不超过 1s
- 数据库查询 MUST 有索引支持，慢查询（>500ms）MUST 记录并纳入优化跟踪
- 列表/搜索接口 MUST 强制分页，单次查询返回数据量上限为 200 条
- 批量操作 MUST 使用批处理（Batch），严禁循环单条写入
- N+1 查询问题 MUST 在代码审查中专项检查，发现即修复
- 静态资源 MUST 启用缓存策略（ETag/Cache-Control），热点数据 SHOULD 使用多级缓存
- JVM 应用 MUST 配置合理的堆内存参数，GC 停顿时间 SHOULD 控制在 50ms 以内
- 系统 MUST 在预期峰值负载的 2 倍下保持稳定运行
- 大文件上传/下载 MUST 使用流式处理，严禁全量加载到内存
- 性能基准测试 MUST 在关键版本发布前执行，结果与上一版本对比，劣化超过 10% MUST 阻断发布

**原理**: 性能问题在后期修复的成本远高于设计阶段预防。性能不是优化阶段的事，而是每一行代码、每一次查询、每一个设计决策的日常考量。

## 质量门禁 (Quality Gates)

每个功能从规划到交付 MUST 通过以下门禁，任何一项不通过即阻断流程：

| 阶段 | 门禁项 | 通过标准 |
|------|--------|---------|
| 规划 | 需求可测试性 | 每个用户故事有 Given-When-Then 验收场景 |
| 规划 | 性能指标定义 | 关键接口有明确的响应时间与吞吐量目标 |
| 设计 | 宪法合规检查 | 技术方案不违反四项核心原则 |
| 设计 | 数据模型审查 | 索引策略明确，无明显 N+1 风险 |
| 实现 | 静态分析通过 | Linter 零警告，Formatter 格式一致 |
| 实现 | 测试覆盖率达标 | 整体 ≥80%，核心逻辑 ≥90% |
| 实现 | API 契约验证 | 请求/响应结构与接口文档一致 |
| 发布 | 性能基准对比 | 无超过 10% 的性能劣化 |
| 发布 | 端到端验证 | P1 用户故事全部通过验收测试 |

## 开发工作流 (Development Workflow)

### 代码审查要求

- 所有代码变更 MUST 通过至少一位非作者的审查方可合并
- 审查 MUST 覆盖以下检查项：宪法原则合规性、测试充分性、性能影响评估、UX 一致性
- 审查意见 MUST 在 24 小时内响应（工作日）
- 安全敏感代码（认证/授权/数据加密）MUST 由至少两位审查者通过

### 分支与提交规范

- 功能分支命名：`###-feature-name`（如 `001-user-auth`）
- 提交信息 MUST 遵循约定式提交（Conventional Commits）：`type(scope): description`
- 每个提交 SHOULD 原子化：一个提交解决一个问题，便于回滚与追溯
- 严禁将未通过 CI 的代码合入主分支

### 文档同步

- API 变更 MUST 同步更新接口文档
- 数据模型变更 MUST 同步更新 ER 图或数据字典
- 宪法原则变更 MUST 触发全量模板合规性检查

## Governance

本宪法是项目的最高技术准则，所有技术决策、代码审查和架构选型 MUST 以本宪法为依据。

- 宪法优先于一切非正式惯例和个人偏好
- 对宪法的修订 MUST 经过以下流程：
  1. 提出修正案（Pull Request），说明变更原因与影响范围
  2. 至少一位核心成员审查并同意
  3. 更新版本号（遵循语义化版本规则）
  4. 同步更新所有受影响的模板和文档
- 所有 PR/代码审查 MUST 验证宪法合规性
- 复杂性引入 MUST 有明确的业务价值证明，无法证明时优先选择简单方案
- 宪法合规性检查 SHOULD 每季度执行一次全面审计

**Version**: 1.0.0 | **Ratified**: 2026-02-24 | **Last Amended**: 2026-02-24
