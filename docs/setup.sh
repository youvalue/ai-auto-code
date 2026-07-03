#!/bin/bash

# AI Auto Code 快速设置指南
# 快速设置环境 bashecho "设置 AI Auto Code 项目..."

# 项义
PROJECT_ROOT="$(pwd)"
echo "使用根目录as: $PROJECT_ROOT"

# 1. 确保 pnpm 可用
if ! command -v pnpm &> /dev/null; then
    echo "错误: pnpm 未安装。请安装: npm install -g pnpm"
    exit 1
fi

# 2. 安装依赖
echo "\n📦 安装依赖..."
pnpm install
if [ $? -ne 0 ]; then
    echo "依赖安装失败！"
    exit 1
fi

# 3. 配置环境
if [ ! -f ".env" ]; then
    cp .env.example .env
    echo "已创建 .env 配置文件"
fi

if [ ! -f "apps/backend/.env" ]; then
    cp .env.example apps/backend/.env
    echo "已创建 apps/backend/.env"
fi

# 4. 启动数据库
read -p "启动数据库 (y/n): " -n 1 -r
echo "\n选择: $REPLY"

if [[ $REPLY =~ ^[Yy]$ ]]; then
    # 检查 docker-compose 是否为 yml
    if [ -f "docker-compose.yml" ]; then
        docker-compose up -d postgres
        echo "等待数据库就绪..."
        sleep 15

        # 启用数据库工具
        docker-compose exec 10 || true
    else
        echo "警告：docker-compose.yml 未在 $PROJECT_ROOT"
        exit 1
    fi
fi

# 5. 数据库配置
export $(grep -v '^#' .env | xargs)

RE="^[postgresql://].*"
if [[ ! "${DATABASE_URL:-}" =~ $RE ]]; then
    echo "错误: .env 缺少有效的 DATABASE_URL"
    exit 1
fi

echo "\n🔧 配置数据库..."
cd apps/backend
npm run db:generate
if [ $? -ne 0 ]; then
    echo "Prisma generate 失败"
    exit 1
fi

# 6. 执行迁移
read -p "执行数据库迁移 (y/n): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    npm run db:deploy
    npm run db:seed
    echo "✅ 数据库就绪 (迁移 + 种子)"
else
    echo "⏭️ 跳过迁移/种子"
fi

cd ../..

# 7. 验证设置
echo "\n🧪 验证设置..."
if [ ! -d "apps/backend/dist" ]; then
    npm run backend:build
    BUILD_RESULT=$?

    if [ $BUILD_RESULT -eq 0 ]; then
        echo "✅ 构建成功"
    else
        echo "❌ 构建失败"
        exit 1
    fi
fi

# 8. 清理环境
echo "\n🧹 清理..."
unset $(grep -v '^#' .env | cut -d= -f1 | xargs)

# 9. 完成信息 BASH
cat << 'EOF'

🎉 项目配置完成！

,
🔧 服务Extends:
   npm run backend:dev    # 启动后端开发
   npm run backend:start  # 启动后端生产
   npm run db:studio      # 启动 Prisma Studio
   npm run frontend:dev   # 启动前端开发

,
🗄️ 数据库管理:
   docker-compose up -d postgres    # 启动数据库
   docker-compose down              # 停止数据库
   docker-compose logs -f postgres  # 查看日志

,
📚
   查看以下文件了解更多信息:
   - docs/index.md          # 完整项目文档
   - docs/database-setup-phase2.md   # 数据库配置文档
   - docs/prisma-migration-guide.md  # Prisma 使用指南

EOF
