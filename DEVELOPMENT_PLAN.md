# 🗺️ AI Auto Code — 开发计划（给 AI 的第一份任务清单）

> 本计划为 **AI Agent（OpenCode）** 量身定制。所有任务按依赖关系排序，每个任务都包含明确的范围、验收标准和预期产出。  
> **人类维护者**：请将本计划拆分为 GitHub Issues，逐项分配给 AI 执行。

---

## 📋 总览

| 阶段 | 主题 | 预计工时（AI） | 依赖 |
| :--- | :--- | :--- | :--- |
| 1 | 项目初始化与环境配置 | 1 小时 | 无 |
| 2 | 数据库模型与迁移（Prisma + pgvector） | 2 小时 | 阶段 1 |
| 3 | Memory 模块（核心 CRUD + 向量检索） | 4 小时 | 阶段 2 |
| 4 | Validation 模块（Zod Schemas + 重试逻辑） | 2 小时 | 阶段 3（可选依赖） |
| 5 | Orchestrator 模块（LangGraph 基础状态机） | 6 小时 | 阶段 3, 4 |
| 6 | API 网关（NestJS 控制器 + OpenAPI） | 3 小时 | 阶段 3, 4, 5 |
| 7 | 前端仪表盘（Next.js + shadcn/ui 初始页面） | 4 小时 | 阶段 6（API 调用） |
| 8 | 集成测试与 CI 流水线 | 3 小时 | 所有模块 |
| 9 | Agent 工作流示例（端到端） | 4 小时 | 阶段 8 |

---

## 📄 详细任务分解（可作为 Issue 模板）

### 🧱 阶段 1：项目初始化与环境配置

**Issue Title**: `[Infra] Initialize NestJS + Next.js monorepo with pnpm workspaces`

**描述**：
设置 pnpm workspace，创建 `apps/backend` 和 `apps/frontend` 两个子项目，配置共享的 TypeScript、ESLint、Prettier。

**具体任务**：
- [ ] 根目录 `package.json` 定义 workspace
- [ ] `apps/backend/package.json` – NestJS 项目（使用 `@nestjs/cli`）
- [ ] `apps/frontend/package.json` – Next.js 14+（使用 `create-next-app`）
- [ ] 共享的 `tsconfig.base.json`（严格模式）
- [ ] 共享的 ESLint 配置（`@typescript-eslint/recommended`）
- [ ] 共享的 Prettier 配置
- [ ] `docker-compose.yml` 已存在（前文已提供，确认可用）
- [ ] `.env.example` 包含所有必需的环境变量
- [ ] `pnpm dev` 可以同时启动前后端（使用 `concurrently` 或 `turbo`）

**验收标准**：
- `pnpm install` 成功安装所有依赖
- `pnpm dev` 启动后，后端监听 `http://localhost:3000`，前端监听 `http://localhost:3001`（或默认端口）
- 访问后端 `/health` 返回 `{ "status": "ok" }`

---

### 🗄️ 阶段 2：数据库模型与迁移

**Issue Title**: `[Database] Define Prisma schema with User, Memory, Workflow models + pgvector extension`

**描述**：
在 `apps/backend/prisma/schema.prisma` 中定义数据模型，启用 pgvector 扩展。

**模型定义**（参考 `contracts/schemas.ts`）：
```prisma
model User {
  id        String   @id @default(uuid())
  email     String   @unique
  password  String   // 哈希后存储
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
  memories  Memory[]
  workflows Workflow[]
}

model Memory {
  id         String   @id @default(uuid())
  sessionId  String
  content    String   @db.Text
  embedding  Unsupported("vector(1536)")?  // pgvector 字段
  metadata   Json?
  userId     String   @map("user_id")
  user       User     @relation(fields: [userId], references: [id])
  createdAt  DateTime @default(now())
  updatedAt  DateTime @updatedAt
}

model Workflow {
  id          String   @id @default(uuid())
  name        String
  description String?
  graphConfig Json     // LangGraph 配置
  userId      String   @map("user_id")
  user        User     @relation(fields: [userId], references: [id])
  createdAt   DateTime @default(now())
  updatedAt   DateTime @updatedAt
}
```

**具体任务**：
- [ ] 在 `apps/backend` 中初始化 Prisma：`pnpx prisma init`
- [ ] 调整 `schema.prisma` 添加上述模型
- [ ] 启用 pgvector：在 `schema.prisma` 中执行 `CREATE EXTENSION IF NOT EXISTS vector;`（通过迁移）
- [ ] 创建迁移文件并应用：`pnpx prisma migrate dev --name init`
- [ ] 生成 Prisma Client：`pnpx prisma generate`
- [ ] 编写一个简单的种子脚本（`prisma/seed.ts`）创建测试用户

**验收标准**：
- `pnpx prisma migrate dev` 成功创建所有表
- `pnpx prisma studio` 可查看表结构
- 种子脚本成功插入至少一个用户

---

### 🧠 阶段 3：Memory 模块（核心 CRUD + 向量检索）

**Issue Title**: `[Backend] Implement Memory Module with CRUD and vector similarity search`

**描述**：
在 `apps/backend/src/memory` 下实现 Memory 服务、控制器和 DTO。使用 `pgvector` 进行向量存储和余弦相似度搜索。

**依赖**：
- 已安装 `@prisma/client`，`pgvector`（已启用）
- 需要集成 embedding 生成（例如 OpenAI `text-embedding-ada-002` 或本地模型）

**文件结构**：
```
apps/backend/src/memory/
├── memory.module.ts
├── memory.service.ts
├── memory.controller.ts
├── dto/
│   ├── create-memory.dto.ts
│   ├── update-memory.dto.ts
│   └── search-memory.dto.ts
└── memory.repository.ts  (封装 Prisma 操作)
```

**功能列表**：
- `createMemory(data)` – 存储内容，自动生成 embedding（如果未提供）
- `findMemoryById(id)` – 按 ID 获取
- `updateMemory(id, data)` – 更新内容并重新计算 embedding
- `deleteMemory(id)` – 删除
- `searchSimilar(query, limit)` – 输入文本，返回最相似的记忆（使用 `ORDER BY embedding <-> $1`）
- `listMemories(sessionId, page, limit)` – 分页列出会话的记忆

**验收标准**：
- 所有方法都有单元测试（覆盖率 ≥ 80%）
- `POST /memory` 创建记忆，返回 201
- `GET /memory/:id` 返回记忆
- `POST /memory/search` 返回相似记忆列表
- 使用真实的 embedding 调用（或 mock 用于测试）

---

### ✅ 阶段 4：Validation 模块

**Issue Title**: `[Backend] Implement Validation Module with Zod schemas and auto-retry`

**描述**：
创建 `apps/backend/src/validation` 模块，提供通用的验证和重试逻辑，供其他模块调用。

**功能**：
- 基于 `contracts/schemas.ts` 中的 Zod 模式，提供 `validateMemory`、`validateWorkflow` 等工具函数
- 实现 `validateWithRetry<T>(input, schema, maxRetries, fallback)` 函数，当验证失败时自动尝试修复（例如调用 LLM 重新生成符合 Schema 的输出）
- 提供 NestJS 管道 `ZodValidationPipe`，用于控制器级别验证

**文件结构**：
```
apps/backend/src/validation/
├── validation.module.ts
├── validation.service.ts
├── pipes/
│   └── zod-validation.pipe.ts
└── utils/
    └── retry-helper.ts
```

**验收标准**：
- `ZodValidationPipe` 能正确拒绝不合法的请求并返回 400 错误
- `validateWithRetry` 在给定 mock 修复函数的情况下能成功重试
- 所有函数有单元测试

---

### 🔀 阶段 5：Orchestrator 模块（LangGraph 基础状态机）

**Issue Title**: `[Backend] Implement Orchestrator Module with LangGraph for multi-agent workflows`

**描述**：
在 `apps/backend/src/orchestrator` 实现一个基础的状态机，用于定义和运行多 Agent 工作流。此阶段仅实现"顺序执行"和"条件分支"两种模式。

**依赖**：
- 安装 `@langchain/langgraph` 和 `langchain`
- 已具备 Memory 和 Validation 模块（用于 Agent 读写上下文）

**功能**：
- 定义 `WorkflowState` 类型（包含 `messages`、`currentStep`、`context`、`memory` 等）
- 实现 `PlannerAgent`、`CoderAgent`、`ReviewerAgent` 的简单占位逻辑（后续由具体 Agent 实现）
- 使用 `StateGraph` 构建一个线性工作流：`Planner -> Coder -> Reviewer`
- 提供 `runWorkflow(workflowId, initialInput)` 方法，返回最终状态

**文件结构**：
```
apps/backend/src/orchestrator/
├── orchestrator.module.ts
├── orchestrator.service.ts
├── orchestrator.controller.ts
├── graph/
│   ├── state.ts
│   ├── nodes/
│   │   ├── planner.node.ts
│   │   ├── coder.node.ts
│   │   └── reviewer.node.ts
│   └── workflow-builder.ts
└── dto/
    └── run-workflow.dto.ts
```

**验收标准**：
- `POST /orchestrator/run` 接受工作流定义和输入，返回状态流（或最终结果）
- 单元测试覆盖状态转换逻辑
- 集成测试使用 mock Agent 验证执行流程

---

### 🌐 阶段 6：API 网关

**Issue Title**: `[Backend] Expose RESTful API with OpenAPI documentation`

**描述**：
完善 NestJS 控制器，暴露所有核心功能（Memory CRUD、Workflow 执行），并使用 `@nestjs/swagger` 生成 OpenAPI 文档。

**具体任务**：
- 使用 `@nestjs/swagger` 装饰器标注所有 DTO 和控制器
- 启用 Swagger UI（`/api` 路径）
- 实现全局异常过滤器（统一错误格式）
- 实现认证中间件（JWT 验证），保护除 `/auth` 外的所有端点（`/auth` 留待后续实现）

**验收标准**：
- 访问 `/api` 显示 OpenAPI 文档
- 所有端点返回统一的 `{ success, data, error }` 格式
- 未认证请求返回 401

---

### 🎨 阶段 7：前端仪表盘（初始页面）

**Issue Title**: `[Frontend] Create minimal dashboard with login and memory list view`

**描述**：
在 `apps/frontend` 中搭建基础 UI，包括登录页面和记忆列表页面。使用 shadcn/ui 组件库。

**具体任务**：
- 安装 shadcn/ui 并设置主题
- 创建登录页面（`/login`）– 仅 UI，先不接后端
- 创建记忆列表页面（`/dashboard/memories`）– 调用后端 `GET /memory` API（使用 fetch）
- 实现基本的 API 客户端（`lib/api.ts`）
- 布局（Sidebar + Header）使用 shadcn 模板

**验收标准**：
- `pnpm dev` 前端可以访问登录页面
- 登录后（模拟）跳转到记忆列表
- 记忆列表能真实拉取后端数据（需后端运行）

---

### 🧪 阶段 8：集成测试与 CI 流水线

**Issue Title**: `[CI] Set up GitHub Actions workflow for automated testing and quality gates`

**描述**：
在 `.github/workflows/ci.yml` 中配置完整的 CI 流水线，包含所有质量门禁。

**具体任务**：
- 定义 workflow：`pull_request` 和 `push` 到 `main`
- 步骤：
  - 安装 pnpm
  - 安装依赖
  - 启动 PostgreSQL 和 Redis（使用 GitHub Actions 服务容器）
  - 运行 `pnpm prisma migrate deploy`（测试数据库）
  - 运行 `pnpm lint`
  - 运行 `pnpm type-check`
  - 运行 `pnpm test --coverage`，要求覆盖率 ≥ 80%
  - 运行 `pnpm audit`（阻断 critical 漏洞）
- 集成 PR-Agent（通过 GitHub App 或 action）
- 集成 CodiumAI（通过 action 或脚本）

**验收标准**：
- 提交 PR 后，CI 自动运行并通过所有检查
- 覆盖率报告上传到 Codecov 或 artifact
- PR-Agent 自动评论审查建议

---

### 🧩 阶段 9：端到端 Agent 工作流示例

**Issue Title**: `[Example] Create a sample workflow: Generate a README file using ContextHub`

**描述**：
编写一个完整的示例，展示 ContextHub 的核心功能：用户输入需求 → AI Agent 检索相关记忆 → 生成内容 → 保存记忆 → 返回结果。

**具体任务**：
- 在 `apps/backend/src/examples` 创建脚本
- 使用 `OrchestratorService` 定义一个"文档生成"工作流
- 集成真实的 LLM 调用（例如 Claude/GPT）
- 使用 Memory 模块存储和检索历史对话
- 输出结果并验证

**验收标准**：
- 运行 `pnpm example:readme` 能生成一份合理的 README 草稿
- 工作流执行日志清晰展示每个步骤
- 记忆被正确存储并可在后续查询中复用

---

## 🤖 如何执行本计划（人类操作指南）

1. **将每个任务作为一个独立的 GitHub Issue 创建**（使用上述"Issue Title"和"描述"）。
2. **标注依赖**：在 Issue 中注明依赖的前置任务（例如阶段 2 依赖阶段 1）。
3. **指派给 AI**：使用 OpenCode 的 `opencode issue` 或直接在终端中 `opencode "请实现 Issue #1"`。
4. **审查 PR**：按照 `CONTRIBUTING.md` 中的检查清单审查 AI 生成的 PR。
5. **迭代**：每个任务完成后，在下一个 Issue 开始前，确保所有测试通过并合并。

---

## 📎 附加建议

- **里程碑设置**：在 GitHub 中创建 Milestone `v0.1.0`，将所有阶段任务关联。
- **进度追踪**：使用 Projects board 可视化进度。
- **并行化**：阶段 3 和 4 可并行，阶段 5 依赖 3 和 4，阶段 6 依赖 3、4、5，阶段 7 依赖 6 的 API。

---

**第一个行动**：请在 GitHub 上创建 **阶段 1 的 Issue**，然后对 AI 说：
> "请按照 `DEVELOPMENT_PLAN.md` 中的阶段 1 任务实现项目初始化。"