# AI Auto Code - Project Documentation

> **Project Ouroboros**: The AI-driven coding assistant with memory and validation.

## 📚 文档目录

### 🛠️ 开发指南

- [开发计划概览](./DEVELOPMENT_PLAN.md) - 9个阶段的开发路线图
- [系统架构](./ARCHITECTURE.md) - 架构设计决策
- [贡献指南](./CONTRIBUTING.md) - 如何参与项目贡献
- [AI代理指南](./AGENTS.md) - AI 代理开发规范

### 🗄️ 数据库与向量存储

- [第2阶段：Prisma 模型与迁移](./database-setup-phase2.md) - 详细的数据模型设计
- [Prisma + pgvector 迁移指南](./prisma-migration-guide.md) - 向量扩展配置

### 📄 数据协议

- [数据验证方案](../contracts/schemas.ts) - Zod 数据验证模式

### 🐳 部署配置

- [Docker 服务配置](../docker-compose.yml) - 容器化部署配置

## 🚀 快速上手

### 1. 环境准备

```bash
# 克隆项目
gh repo clone your-org/ai-auto-code
cd ai-auto-code

# 安装 pnpm 工作空间依赖
pnpm install

# 配置环境变量
cp .env.example .env
cp .env.example apps/backend/.env
```

### 2. 启动数据库容器

```bash
# 启动 PostgreSQL + pgvector 服务
docker-compose up -d postgres

# 监控容器启动状态
docker-compose logs -f postgres

# 验证向量扩展
"SELECT * FROM pg_extension WHERE extname = 'vector';"
```

### 3. 配置数据库

```bash
# 进入后端目录
cd apps/backend

# 生成Prisma客户端
npm run db:generate

# 执行数据库迁移，启用pgvector
npm run db:deploy

# 插入种子数据
npm run db:seed
```

### 4. 运行后端服务

```bash
# 启动 NestJS 服务
npm run backend:dev

# 检查服务健康状态
curl http://localhost:3000/health
# curl http://localhost:3000/db-health
```

## 📂 项目结构

```
ai-auto-code/
├── apps/                    # pnpm workspace
│   ├── backend/            # NestJS 后端项目
│   │   ├── src/
│   │   │   ├── app.controller.ts     # 健康检查端点
│   │   │   ├── app.module.ts        # 应用程序模块
│   │   │   ├── app.service.ts
│   │   │   └── database/             # 数据库配置
│   │   │       ├── database.config.ts   # 环境变量配置
│   │   │       ├── database.service.ts   # Prisma封装 + 健康检查
│   │   │       ├── database.module.ts    # NestJS模块配置
│   │   │       └── database.service.spec.ts # 单元测试
│   │   │
│   │   ├── prisma/                # 数据库迁移和models
│   │   │   ├── schema.prisma     # 数据模型定义
│   │   │   ├── migrate.sql       # pgvector启用脚本
│   │   │   └── seed.ts           # 种子数据
│   │   ├── scripts/
│   │   │   └── docs.sh           # 文档生成脚本
│   │   ├── package.json
│   │   ├── nest-cli.json
│   │   └── tsconfig.json
│   │
│   └── frontend/           # Next.js 前端界面
│
├── contracts/              # 共享类型/验证
│   └── schemas.ts          # Zod 数据模型
├── docs/                   # 静态文档
│   ├── index.md            # 当前文件
│   ├── database-setup-phase2.md   # 阶段2文档
│   ├── prisma-migration-guide.md  # 迁移指南
│   └── ai-voting-results.md
├── package.json            # pnpm workspace配置
├── pnpm-workspace.yaml     # 工作空间包定义
└── docker-compose.yml      # 容器编排配置
```

## 📊 开发阶段状态

- **当前阶段**: Phase 2 / 9 (数据库配置)
- **完成度**: 2/9 阶段

### 阶段清单

| 阶段 | 名称 | 状态 | 关键交付 |
|------|------|------|----------|
| 1 | 项目初始化 | ✅ 完成 | pnpm workspace, NestJS/Next.js 基础配置 |
| 2 | 数据库模型 | ✅ 完成 | Prisma schema + pgvector 扩展 |
| 3 | Memory模块  | ⏳ 待开发 | MemoryService CRUD + 向量检索 |
| 4 | Validation | ⏳ 待开发 | 基于 Zod 的数据验证 |
| 5 | Orchestrator | ⏳ 待开发 | LangGraph 工作流状态机 |
| 6 | API 网关  | ⏳ 待开发 | REST API/OpenAPI 文档 |
| 7 | 前端仪表盘 | ⏳ 待开发 | Next.js + shadcn/ui 界面 |
| 8 | 集成测试 | ⏳ 待开发 | 集成测试覆盖 |
| 9 | Agent示例 | ⏳ 待开发 | 端到端演示场景 |

## 🔗 关键链接

- [Prisma官方文档](https://www.prisma.io/docs)
- [pgvector向量扩展] https://github.com/pgvector/pgvector
- [NestJS文档] https://docs.nestjs.com
- [Next.js官方文档] https://nextjs.org/docs

## 💡 核心概念解释

### Ouroboros（衔尾蛇）
项目名称灵感源于神话中的衔尾蛇，自我吞噬又自我重生的符号。在AI语境中，这象征：
- 软件持续迭代的进化本质
- AI自我改进的循环
- 智能化建设而成的设计哲学

### pgvector
PostgreSQL 向量相似度检索扩展，支持：
- 向量存储（bytes/vector类型）
- 余弦/内积/欧氏距离相似度检索
- GPU 加速（大规模部署）

### Prisma
现代数据库 ORM/client，提供：
- TypeScript 安全查询
- 直观的数据模型定义
- 自动化迁移和客户端生成