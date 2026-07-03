# Deployment Configuration

This file details how to set up and deploy the AI Auto Code project.

## 🐳 容器配置说明

### docker-compose.yml

```yaml
version: '3.8'
services:
  postgres:
    image: pgvector/pgvector:pg16

    # 通过环境变量设置PostgreSQL
    environment:
      POSTGRES_USER: postgres
      POSTGRES_PASSWORD: postgres
      POSTGRES_DB: ai_auto_code

    # 端口映射: 客<->容器
    ports:
      - "5432:5432"

    # 数据持久化
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./apps/backend/prisma/migrate.sql:/docker-entrypoint-initdb.d/migrate.sql

    # 服务健康检查
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres"]
      interval: 10s
      timeout: 3s
      retries: 5
      start_period: 40s

volumes:
  postgres_data:  # 命名卷用于数据持久化
```

### 卷说明

| 卷 | 用途 | 存储位置 |
|----|------|----------|
| `postgres_data` | 数据库数据文件 | `/var/lib/postgresql/data` |
| `migrate.sql` | 初始化SQL脚本 | Docker启动时自动执行 |

## 🔐 环境变量

### 数据库配置

```env
DATABASE_URL="postgresql://postgres:postgres@localhost:5432/ai_auto_code?schema=public"
```

格式: `postgresql://用户名:密码@host:端口/数据库名?schema=模式名`

### 配置说明

| 参数 | 示例值 | 说明 |
|------|--------|------|
| host | localhost | 数据库服务器地址 |
| port | 5432 | 数据库端口 |
| schema | public | PostgreSQL namespace|

## 📈 性能调优

### 内存配置

```bash
# 分配 4GB+ 内存给容器
docker run  -m 4g --memory-swap=4g postgres
```

### 向量索引

```sql
-- 调整 lists 参数获得最佳性能
CREATE INDEX idx_memory_embedding ON "Memory"
  USING ivfflat (embedding vector_cosine_ops)
  WITH (lists = 1000);  -- 10万记录
```

## 🔄 运维命令

### 备份

```bash
# 导出SQL
 docker-compose exec postgres pg_dump -U postgres ai_auto_code > backup.sql

# 压缩备份
gzip backup.sql
```

### 恢复

```bash
# 停止应用
docker-compose stop backend

# 清库重建
docker-compose exec postgres dropdb -U postgres ai_auto_code
 docker-compose exec postgres createdb -U postgres ai_auto_code

# 导入数据
gunzip < backup.sql.gz | docker-compose exec -T postgres psql -U postgres ai_auto_code
```

## 🖥️ 生产部署考虑

### 1. 安全
- 将密码存储在环境变量
- 禁用默认 postgres 用户
- 配置防火墙规则

### 2. 监控
docker container stats 监控资源

```bash
# 资源使用
docker stats postgres

# 日志监控
tail -f /var/log/postgresql/postgresql-16-main.log
```