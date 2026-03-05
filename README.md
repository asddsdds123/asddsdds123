# OpenClaw 部署配置

使用 Docker Compose 一键部署 [OpenClaw](https://github.com/openclaw/openclaw) 个人 AI 助手，配置使用 Kimi（月之暗面 Moonshot AI）模型。

## 快速开始

### 前置要求

- Docker 及 Docker Compose v2
- Kimi API Key（从 [Moonshot 平台](https://platform.moonshot.cn/) 获取）

### 部署步骤

```bash
# 1. 复制环境变量配置
cp .env.example .env

# 2. 编辑 .env，填入你的 Kimi API Key
nano .env

# 3. 一键部署
./deploy.sh
```

部署成功后访问 `http://127.0.0.1:18789/` 即可使用。

## 常用命令

| 命令 | 说明 |
|------|------|
| `docker compose logs -f` | 查看实时日志 |
| `docker compose down` | 停止服务 |
| `docker compose restart` | 重启服务 |
| `docker compose ps` | 查看运行状态 |
| `docker compose pull && docker compose up -d` | 更新到最新版本 |

## 文件结构

```
├── docker-compose.yml   # Docker Compose 编排配置
├── .env.example         # 环境变量模板
├── .env                 # 实际环境变量（不提交到 Git）
├── deploy.sh            # 一键部署脚本
├── config/              # OpenClaw 配置目录
└── README.md            # 本文件
```

## 切换 LLM 模型

编辑 `.env` 文件中的模型配置即可切换不同的 LLM 提供商，支持 Kimi、Claude、GPT-4 等。
