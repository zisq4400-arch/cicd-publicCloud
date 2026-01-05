# 基于 Terraform 的阿里云多节点 DevOps CI/CD 与可观测性实践

## 项目简介

本项目基于 **阿里云 ECS + Terraform** 构建一套 **三节点 DevOps 基础设施架构**，通过 **容器化方式部署所有平台组件**，完整实现从 **代码提交 → CI/CD 流水线 → Kubernetes（ACK）部署 → 金丝雀发布 / 滚动更新 → 监控告警** 的 DevOps 全流程闭环。

项目目标不仅是搭建 CI/CD 平台，而是**真实还原生产环境中 DevOps 与 SRE 的核心工作场景**，覆盖基础设施即代码（IaC）、持续交付、灰度发布、可观测性与告警体系。

------

## 项目整体架构

### 架构概览

- **Terraform**：自动化创建阿里云 ECS、VPC、VSwitch、安全组
- **Docker / Docker Compose**：所有平台组件容器化运行
- **Jenkins**：CI/CD 流水线引擎
- **阿里云 ACK（Kubernetes）**：应用运行与发布平台
- **Prometheus + Grafana + Alertmanager**：监控与告警体系

### 节点角色划分

| 节点           | 角色        | 主要职责                           |
| -------------- | ----------- | ---------------------------------- |
| exec-server    | CI 执行节点 | Jenkins 执行、自动化部署、SSH 调度 |
| repo-server    | 仓库节点    | 代码 / 制品 / 构建产物管理         |
| monitor-server | 监控节点    | 集群与应用监控、告警通知           |

------

## 项目目录结构

```
.
├── exec-server/                     # CI 执行节点
│   ├── ssh-keypair/                 # Jenkins / 执行节点 SSH 密钥
│   ├── docker-compose-exec.yaml     # CI 执行环境编排
│   ├── init.sh                      # 节点初始化脚本
│   └── exec.sh                      # CI 执行与部署脚本
│
├── repo-server/                     # 代码 / 制品仓库节点
│   ├── docker-compose-repo.yaml     # 仓库服务编排
│   ├── init.sh                      # 仓库节点初始化
│   └── repo.sh                      # 仓库服务启动脚本
│
├── monitor-server/                  # 监控与告警节点
│   ├── docker-compose-monitor.yaml  # 监控栈编排
│   ├── prometheus.yml               # Prometheus 采集配置
│   ├── alertmanager.yml             # Alertmanager 配置
│   ├── alter_rules.yml              # 告警规则
│   ├── init.sh                      # 监控节点初始化
│   └── monitor.sh                   # 监控服务启动脚本
│
├── Dockerfile                       # 自定义基础镜像
├── Jenkinsfile                      # CI/CD 流水线定义
├── host.tf                          # Terraform ECS 多节点定义
└── README.md
```

------

## 基础设施自动化（Terraform）

- 使用 Terraform 自动创建：
  - 阿里云 ECS 多实例
  - VPC / VSwitch
  - 安全组与访问规则
- 节点创建完成后，通过 `null_resource + remote-exec` 完成初始化
- 实现 **基础设施即代码（IaC）**，支持快速重建与复现环境

------

## CI/CD 设计与实现

### CI/CD 流程说明

1. 开发者提交代码至仓库
2. Jenkins Pipeline 自动触发
3. 执行：
   - 代码拉取
   - 构建 / 镜像制作
   - 推送制品
4. 通过 Jenkins 连接 Kubernetes（ACK）
5. 执行部署策略：
   - 金丝雀发布
   - 滚动更新
6. 监控系统实时观测新版本运行状态
7. 若指标异常，通过 Alertmanager 触发告警
8. 根据策略逐步替换旧版本服务

### Jenkins 特点

- Jenkins 运行在 **exec-server 容器环境中**
- 使用 SSH 与其他节点及 Kubernetes 集群交互
- CI 执行环境完全容器化，避免环境污染