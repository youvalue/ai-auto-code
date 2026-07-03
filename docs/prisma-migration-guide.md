# Prisma 配置和数据库迁移指南

## 📋 数据库配置

### 环境变量配置

在 `.env` 文件中配置数据库连接：

```env
DATABASE_URL="postgresql://postgres:postgres@localhost:5432/ai_auto_code?schema=public"
```

### Prisma Client 配置

`prisma/schema.prisma` 文件已配置：

```prisma
datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}
```

## 🗄️ 数据模型说明

### User 模型
- `id`: UUID 主键
- `email`: 唯一邮箱
- `password`: 哈希密码
- `createdAt`, `updatedAt`: 时间戳
- 关系: `memories`, `workflows`

### Memory 模型
- `embedding`: pgvector 1536维向量，用于相似性搜索
- `metadata`: JSON 格式存储元数据
- `sessionId`: 会话标识
- 关系: 属于一个 User

### Workflow 模型
- `graphConfig`: JSON 存储 LangGraph 工作流配置
- 关系: 属于一个 User

## 🔧 数据库扩展设置

### PostgreSQL 容器启动
使用 docker-compose 启动 PostgreSQL + pgvector：

```bash
docker-compose up -d postgres
```

### pgvector 扩展启用

创建迁移文件：`prisma/migrations/001_enable_vector_extension.sql`

```sql
-- Enable pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- Create vector indices for efficient similarity search
CREATE INDEX IF NOT EXISTS idx_memory_embedding ON "Memory" USING ivfflat (embedding vector_cosine_ops) WITH (lists = 100);

-- Add comment for documentation
COMMENT ON COLUMN "Memory".embedding IS 'Vector embedding of the content for similarity search, 1536 dimensions (OpenAI text-embedding-ada-002)';
```

## 🚀 数据库迁移操作

### 创建和运行迁移

```bash
# 进入后端目录
cd apps/backend

# 创建迁移文件
pnpm db:migrate

# 应用迁移到数据库
pnpm db:deploy

# 生成 Prisma Client
pnpm db:generate

# 运行种子数据
pnpm db:seed
```

### 查看数据库

```bash
# 启动 Prisma Studio (浏览器中查看数据)
pnmp db:studio
```

## 🧪 测试数据库连接

运行数据库连接测试：

```bash
# 构建后端
npm run backend:build

# 启动后端服务
npm run backend:start

# 测试健康检查端点
curl http://localhost:3000/health
```

## 📊 数据库索引优化

### 向量搜索索引
对于大规模向量数据，建议配置 IVF 索引：

```sql
-- 优化向量搜索索引参数
CREATE INDEX idx_memory_embedding 
ON "Memory" 
USING ivfflat (embedding vector_cosine_ops) 
WITH (lists = 1000);  -- 根据数据量调整 lists 参数
```

### 性能监控
监控向量搜索性能：

```sql
-- 检查索引使用情况
EXPLAIN ANALYZE 
SELECT * FROM "Memory" 
ORDER BY embedding <=> '[0.1, 0.2, ...]'::vector 
LIMIT 10;
```

## 🆘 常见问题解决

### 1. 无法连接到数据库
- 检查 PostgreSQL 服务是否正在运行
- 验证 `DATABASE_URL` 配置是否正确
- 检查防火墙设置

### 2. pgvector 扩展未找到
- 确保使用 `pgvector/pgvector:pg16` 镜像
- 手动启用扩展：`CREATE EXTENSION IF NOT EXISTS vector;`

### 3. 向量维度不匹配
- OpenAI embeddings 默认 1536 维
- 确保 schema 中的 vector 维度配置正确：`vector(1536)`

### 4. 迁移失败
- 检查数据库权限
- 清理之前的迁移状态
- 重新生成 Prisma Client

## 📁 项目结构

```
prisma/
├── schema.prisma           # 数据模型定义
├── migrations/             # 数据库迁移
├── seed.ts                 # 种子数据脚本
└── migrate.sql             # pgvector 扩展SQL

database/
├── database.module.ts      # NestJS 数据库模块
├── database.service.ts     # 数据库服务封装
└── database.config.ts      # 数据库配置
```

## 🔄 部署注意事项

### Docker 部署
确保在 docker-compose 或 Kubernetes 配置中设置正确的环境变量。

### 生产环境配置
- 启用 SSL 连接
- 调整连接池参数
- 配置适当的向量索引参数
- 设置监控和告警