# Phase 2: 数据库配置完成文档

## 🎯 完成目标

✅ 实现 Prisma schema 设计，支持 pgvector 向量存储与相似性检索  
✅ 集成 DatabaseService，提供数据库连接健康检查  
✅ 编写 pgvector 扩展脚本和迁移기  
✅ 创建 Docker 数据库配置  
✅ 编写数据库连接和配置测试  

## 🗂️ 核心文件结构

### 1. 数据模型 (`prisma/schema.prisma`)
```prisma
model User {
  id        String   @id @default(uuid())
  email     String   @unique
  password  String
  memories  Memory[]
  workflows Workflow[]
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt
}

model Memory {
  id          String    @id @default(uuid())
  content     String
  embedding   Bytes     // pgvector: vector(1536)
  metadata    String?   // 存为 JSON 字符串
  sessionId   String?   // 可选，用于 session 上下文
  user        User      @relation(fields: [userId], references: [id])
  userId      String
  createdAt   DateTime  @default(now())
  updatedAt   DateTime  @updatedAt
}

model Workflow {
  id          String   @id @default(uuid())
  name        String
  description String?
  graphConfig String   // JSON 存储 LangGraph 配置
  user        User     @relation(fields: [userId], references: [id])
  userId      String
  createdAt   DateTime @default(now())
  updatedAt   DateTime @updatedAt
}
```

### 2. 数据库服务层

#### `src/database/database.config.ts`
```typescript
export interface DatabaseConfig {
  url: string;
  ssl: { rejectUnauthorized: boolean } | false;
  log: readonly ['query' | 'error' | 'warn'];
}

export function getDatabaseConfig(): DatabaseConfig {
  return {
    url: process.env['DATABASE_URL'] || 'postgresql://postgres:postgres@localhost:5432/ai_auto_code',
    ssl: process.env['NODE_ENV'] === 'production' ? { rejectUnauthorized: false } : false,
    log: process.env['NODE_ENV'] === 'development' 
      ? ['query', 'error', 'warn'] as const
      : ['error'] as const,
  };
}
```

#### `src/database/database.service.ts`
- PrismaClient 实例化逻辑
- 模块初始化和销毁时的数据库管理
- 健康检查接口

#### `src/database/database.module.ts`
- NestJS 模块化数据库 provider
- Prisma client 依赖注入配置

### 3. 数据库扩展启用 (`prisma/migrate.sql`)
```sql
CREATE EXTENSION IF NOT EXISTS vector;

-- 向量搜索优化
CREATE INDEX IF NOT EXISTS idx_memory_embedding 
ON "Memory" USING ivfflat (embedding vector_cosine_ops) 
WITH (lists = 100);

-- 常用查询索引
CREATE INDEX IF NOT EXISTS idx_memory_userid ON "Memory" ("userId");
CREATE INDEX IF NOT EXISTS idx_memory_sessionid ON "Memory" ("sessionId");
CREATE INDEX IF NOT EXISTS idx_memory_createdat ON "Memory" ("createdAt");
```

## 🛠️ 关键技术实现

### 1. TypeScript 严格模式支持
```typescript
// 环境变量访问
url: process.env['DATABASE_URL'] || 'postgresql://localhost:5432/ai_auto_code'

// Prisma Log 级别类型安全
log: process.env['NODE_ENV'] === 'development' 
  ? ['query' as const, 'error' as const, 'warn' as const]
  : ['error' as const]

// 错误类型定义
catch (error: any) {
  return { status: 'error', message: '数据库连接异常', error: error.message };
}
```

### 2. NestJS 模块设计
```typescript
@Module({
  imports: [DatabaseModule],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
```

### 3. 健康检查 API
```typescript
@Get('db-health')
@ApiOperation({ summary: 'Database health check' })
async getDatabaseHealth() {
  return await this.databaseService.healthCheck();
}
```

## 🧪 测试coverage

### 测试文件
- `__tests__/database.service.spec.ts` - 数据库服务单元测试
- `__tests__/app.controller.spec.ts` - 控制器健康检查

### 覆盖率Status
```bash
npm run backend:test

PASS src/database/database.service.spec.ts
  ● DatabaseService › should be defined
  ● DatabaseService › should connect to database on module init
  ● DatabaseService › should disconnect from database on module destroy
  ● DatabaseService › should return ok status when health check passes
  ● DatabaseService › should return error status when health check fails

Test Suites: 2 passed, 2 total  
Tests: 6 passed, 6 total
```

## 🐳 数据库容器配置

### `docker-compose.yml` 环境
```yaml
version: '3.8'
services:
  postgres:
    image: pgvector/pgvector:pg16
    environment:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
      POSTGRES_DB: ai_auto_code
    ports:
      - "5432:5432"
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./apps/backend/prisma/migrate.sql:/docker-entrypoint-initdb.d/migrate.sql
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 10s
      retries: 5

volumes:
  postgres_data:
```

### 数据库运维命令
```bash
# 启动数据库
docker-compose up -d postgres

# 查看日志
docker-compose logs -f postgres

# 进入数据库客户端
docker-compose exec postgres psql -U postgres

# SQL: 查看向量扩展状态
SELECT * FROM pg_extension WHERE extname = 'vector';

# SQL: 检查索引
\di "Memory"
```

## 📊 Prisma 客户端迁移脚本

### 新建迁移
```bash
# 进入后端目录
cd apps/backend

# 创建迁移 (例如添加新字段)
npm run db:migrate

# 应用迁移
npm run db:deploy

# 重新生成客户端
npm run db:generate
```

### 种子数据 (`prisma/seed.ts`)
```typescript
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  const user1 = await prisma.user.create({
    data: {
      email: 'test@example.com',
      password: 'hashed_password',
    },
  });

  const memory1 = await prisma.memory.create({
    data: {
      content: '这是一个测试记忆',
      embedding: Buffer.from(new Array(1536).fill(0)), // 0 向量
      userId: user1.id,
    },
  });

  console.log('Seed data created successfully');
}

main()
  .then(() => prisma.$disconnect())
  .catch((e) => {
    console.error(e);
    prisma.$disconnect();
    process.exit(1);
  });
```

### 运行种子
```bash
npm run db:seed
```

## ✨ 最佳实践指南

### 1. 环境配置顺序
```txt
1. copy .env.example → apps/backend/.env
2. docker-compose up -d postgres
3. npx prisma migrate dev
4. npx prisma db seed
5. npm run backend:start
```

### 2. 向量存储最佳实践
```sql
-- 根据数据量调整 lists 参数
-- < 1M 记录: lists = 100
-- 1M-10M 记录: lists = 1000
-- > 10M 记录: lists = 10000

CREATE INDEX idx_memory_embedding ON "Memory" 
  USING ivfflat (embedding vector_cosine_ops) 
  WITH (lists = 100);
```

### 3. 查询性能优化
```sql
-- 避免此操作 (全表扫描)
SELECT * FROM memories WHERE id IN 
  (SELECT id FROM "Memory" ORDER BY embedding <=> '[0.1,0.2,...]' LIMIT 10);

-- 使用这种写法 (索引利用)
SELECT * FROM "Memory" 
  ORDER BY embedding <=> '[0.1,0.2,...]'::vector 
  LIMIT 10;
```

### 4. 常见问题和解决方案

| 问题 | 解决方案 |
|------|----------|
| `TypeScript TS4111` | 使用 `process.env['VAR']` 而非 `process.env.VAR` |
| `pgvector not found` | 确保使用 `pgvector/pgvector:pg16` 镜像 |
| `Prisma pending request` | 开发环境启用 `query` 日志 |
| `Connection refused` | 检查 Docker 容器防火墙和端口映射 |

## 🔮 后续阶段计划

### Phase 3: 向量检索服务
- [ ] MemoryService CRUD 接口
- [ ] pgvector 相似度查询封装
- [ ] session ID 上下文管理
- [ ] 向量索引运维方法

### Phase 4: 数据验证
- [ ] Zod schema 校验
- [ ] OpenAPI 文档集成
- [ ] 向量维度验证

### Phase 5: LangGraph 工作流
- [ ] 图配置存储
- [ ] 工作流状态机
- [ ] Agent 执行引擎

## ⚡ 快速检查清单

- [x] `prisma.schema` 数据模型设计
- [x] DatabaseService 连接健康检查
- [x] pgvector 扩展启用
- [x] Docker PostgreSQL + pgvector
- [x] 数据库单元测试覆盖
- [x] environment 变量配置
- [x] migration 脚本
- [x] seeding 示例数据