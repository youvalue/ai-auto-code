# Project Ouroboros: ContextHub 架构设计

## 核心原则 (来自 AI 投票共识)
1. **Contract-First**: 模块间通信必须通过 Zod Schema 严格定义
2. **Observability by Default**: 所有 Agent 操作强制埋点
3. **Test Coverage Gate**: 核心模块测试覆盖率 ≥ 80%

## 系统架构图 (Mermaid)
```mermaid
graph TD
    subgraph "Frontend (Next.js)"
        UI[Admin Dashboard]
    end

    subgraph "Backend (NestJS)"
        API[API Gateway]
        Memory[Memory Module]
        Orchestrator[Orchestrator Module]
        Validator[Validation Module]
    end

    subgraph "Agent Layer (LangGraph)"
        Graph[State Graph]
        Coder[Coder Agent]
        Reviewer[Reviewer Agent]
        QA[QA Agent]
    end

    subgraph "Data Layer"
        PG[(PostgreSQL + pgvector)]
        Redis[(Redis Cache)]
    end

    UI --> API
    API --> Orchestrator
    Orchestrator --> Graph
    Graph --> Coder
    Graph --> Reviewer
    Graph --> QA
    Memory --> PG
    Memory --> Redis
    Validator --> PG
    Coder --> PG
    Reviewer --> PG
    QA --> PG
    Coder --> OpenAI
    Reviewer --> OpenAI
    QA --> OpenAI

    subgraph "External Services"
        OpenAI[OpenAI API]

## 🗄️ Stage 2 Implementation Details

### Database Layer (Implemented)
```
Data Flow: NestJS Backend → DatabaseService → PrismaClient → PostgreSQL
Vector Search: Raw SQL → pgvector → Memory Embedding Index
```

### Key Configurations

1. **Vector Storage** (`prisma/schema.prisma`)
   - Type: bytes (1536 dimensions)
   - Storage: vector[] 8-bit values
   - Index: IVF (Inverted Flat File)

2. **Query Optimization** (`prisma/migrate.sql`)
   - Primary index: CREATE INDEX ON "Memory" USING ivfflat (embedding vector_cosine_ops)
  AT: CREATE INDEX ON "Memory" (userId, sessionId, createdAt)

3. **Type Safety** (`src/database/database.config.ts`)
   - Environment variables typed
   - Connection URL validated
   - SSL connection secure mode

### Project Structure
```
auto-code/
├── apps/backend/src/database/
│   ├── database.config.ts       ← 数据库環境配置
│   ├── database.service.ts      ← Prisma 封装+健康检查
│   ├── database.module.ts       ← NestJS 模块注册
│   └── database.service.spec.ts ← 单元测试(覆盖率)
├── prisma/
│   ├── schema.prisma          ← 数据模型定义
│   ├── migrate.sql            ← pgvector 扩展SQL
│   └── seed.ts                ← 数据初始
└── docs/
    ├── index.md               ← 项目总览
    ├── database-setup-phase2.md    ← 实现详细文档
    ├── prisma-migration-guide.md   ← 迁移手册
    └── deployment-guide.md      ← Docker 部署

### Verification Steps

```bash
# Container initialization
docker-compose up -d postgres

# Database setup
cd apps/backend
npm run db:generate
npm run db:deploy

# Build & Test
npm run backend:build
npm run test

# Service start
npm run backend:dev
curl http://localhost:3000/db-health
```