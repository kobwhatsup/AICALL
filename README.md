# 贷后智能外呼机器人系统

## 项目概述

贷后智能外呼机器人是一款专为银行信用卡逾期客户催收场景设计的智能化SaaS产品。系统深度融合了语音识别（ASR）、自然语言处理（NLP）、语音合成（TTS）等前沿AI技术，能够以高度拟人化的语音与逾期客户进行自动、流畅、多轮的电话沟通，完成信息通知、还款提醒、意愿甄别、协商还款等一系列催收任务。

### 核心价值

- **降本增效**：大幅减少人工坐席依赖，预计节省超过60%的人力成本
- **提升效率**：机器人可7x24小时不间断工作，催收效率提升200%以上  
- **合规保障**：100%符合监管要求，内置合规规则引擎，杜绝暴力催收
- **标准化服务**：确保催收话术的标准化执行，提升客户体验

## 系统架构

### 技术栈

#### 前端技术
- **框架**：Vue.js 3.x / React 18.x
- **UI组件库**：Ant Design Vue / Element Plus
- **状态管理**：Vuex / Pinia
- **构建工具**：Vite
- **HTTP客户端**：Axios

#### 后端技术
- **开发语言**：Java (Spring Boot 2.7.x / Spring Cloud)
- **微服务框架**：Spring Cloud Alibaba
- **API网关**：Spring Cloud Gateway
- **服务注册与发现**：Nacos
- **配置中心**：Nacos Config
- **消息队列**：RabbitMQ / Kafka

#### 数据存储
- **关系型数据库**：MySQL 8.0 / PostgreSQL
- **缓存**：Redis
- **对象存储**：MinIO / 阿里云OSS
- **搜索引擎**：Elasticsearch

#### AI能力
- **语音识别（ASR）**：阿里云/腾讯云/科大讯飞云服务
- **语音合成（TTS）**：基于VITS的高保真语音合成
- **自然语言处理（NLP）**：基于BERT的意图识别与对话管理
- **通信网关**：FreeSWITCH / Kamailio

#### 基础设施
- **容器化**：Docker
- **容器编排**：Kubernetes
- **监控**：Prometheus + Grafana
- **日志**：ELK Stack (Elasticsearch, Logstash, Kibana)
- **链路追踪**：SkyWalking

## 核心功能模块

### 1. 统一工作台 (Dashboard)
- 实时业务数据监控
- 任务进度概览
- 坐席状态监控
- 催收金额统计
- 快捷功能入口

### 2. 外呼任务管理
- 批量创建外呼任务
- 客户名单导入（Excel/CSV）
- 任务生命周期管理
- 预测式外呼策略配置
- 自动重呼策略设置

### 3. 对话流程设计器
- 可视化拖拽式流程画布
- 丰富的标准节点库
- SSML语音标记支持
- 多轮对话意图识别
- A/B测试配置
- 流程版本管理

### 4. 通话记录与质检
- 全量通话记录存储
- 录音在线播放
- ASR实时转写
- 智能质检评分
- 合规性自动检测
- 客户情绪分析

### 5. 统计报表
- 多维度数据分析
- 任务效果报表
- 话术对比分析
- 质检统计报告
- 数据导出功能

### 6. 系统管理
- 用户权限管理（RBAC）
- 线路资源配置
- 知识库维护
- 操作日志审计
- API接口管理

## 性能指标

| 指标 | 目标值 | 说明 |
|------|--------|------|
| 并发通话能力 | ≥500路 | 支持水平扩展至万级 |
| 语音交互延迟 | <100ms | 端到端延迟 |
| ASR准确率 | >95% | 金融场景优化 |
| TTS自然度 | MOS≥4.5 | 接近真人语音 |
| 系统可用性 | 99.95% | 年故障时间<4.38小时 |
| 页面响应时间 | <2秒 | 核心页面加载 |

## 安全与合规

### 安全措施
- **数据传输加密**：TLS 1.2及以上版本
- **数据存储加密**：AES-256加密算法
- **访问控制**：基于角色的权限管理（RBAC）
- **安全审计**：全量操作日志记录，保存180天
- **Web安全防护**：防范OWASP Top 10攻击

### 合规认证
- 符合《个人信息保护法》要求
- 符合《商业银行信用卡业务监督管理办法》
- 符合《中国银行业协会信用卡催收工作指引（试行）》
- 支持等保2.0三级认证要求

## 快速开始

### 环境要求

- JDK 11+
- Node.js 16+
- MySQL 8.0+
- Redis 6.0+
- Docker 20.10+
- Kubernetes 1.21+（生产环境）

### 本地开发

1. **克隆项目**
```bash
git clone https://github.com/your-org/ai-call-robot.git
cd ai-call-robot
```

2. **后端启动**
```bash
cd backend
mvn clean install
mvn spring-boot:run
```

3. **前端启动**
```bash
cd frontend
npm install
npm run dev
```

4. **访问系统**
- 前端地址：http://localhost:3000
- 后端API：http://localhost:8080
- API文档：http://localhost:8080/swagger-ui.html

## 部署指南

### Docker部署

```bash
# 构建镜像
docker-compose build

# 启动服务
docker-compose up -d

# 查看日志
docker-compose logs -f
```

### Kubernetes部署

```bash
# 创建命名空间
kubectl create namespace ai-call-robot

# 部署应用
kubectl apply -f k8s/ -n ai-call-robot

# 查看部署状态
kubectl get pods -n ai-call-robot
```

## API接口

系统提供标准RESTful API接口，支持第三方系统集成：

- **任务管理API**：创建、查询、管理外呼任务
- **客户管理API**：导入、更新客户信息
- **通话记录API**：查询通话记录和录音
- **统计报表API**：获取各类统计数据
- **Webhook通知**：实时推送通话事件

详细API文档请访问：`/swagger-ui.html`

## 项目结构

```
ai-call-robot/
├── backend/                    # 后端服务
│   ├── api-gateway/           # API网关
│   ├── user-service/          # 用户服务
│   ├── task-service/          # 任务服务
│   ├── call-service/          # 通话服务
│   ├── ai-service/            # AI服务
│   └── common/                # 公共模块
├── frontend/                   # 前端应用
│   ├── src/
│   │   ├── components/        # 组件
│   │   ├── views/            # 页面
│   │   ├── store/            # 状态管理
│   │   ├── api/              # API接口
│   │   └── utils/            # 工具函数
├── docker/                     # Docker配置
├── k8s/                       # Kubernetes配置
├── docs/                      # 文档
└── scripts/                   # 脚本工具
```

## 开发团队

- 产品经理：负责需求分析和产品设计
- 技术架构师：负责系统架构设计
- 后端开发：负责服务端开发
- 前端开发：负责Web界面开发
- AI工程师：负责AI能力集成
- 测试工程师：负责质量保证
- 运维工程师：负责部署运维

## 版本历史

- **v1.0.0** (2025-09-06)：初始版本发布
  - 核心外呼功能
  - 基础话术配置
  - 简单统计报表

## 许可证

本项目采用商业许可，详情请联系商务团队。

## 联系我们

- 技术支持：tech-support@ai-call-robot.com
- 商务合作：business@ai-call-robot.com
- 官方网站：https://www.ai-call-robot.com

## 常见问题

请参考 [FAQ文档](./docs/FAQ.md)

## 贡献指南

请参考 [贡献指南](./CONTRIBUTING.md)