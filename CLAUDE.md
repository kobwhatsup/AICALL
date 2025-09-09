# Claude 开发文档 - 贷后智能外呼机器人

## 项目概述

本文档为 Claude AI 助手提供贷后智能外呼机器人系统的完整开发指南，包含架构设计、开发规范、实施计划等关键信息。

## 系统架构设计

### 微服务架构

系统采用微服务架构，各服务职责如下：

```
┌─────────────────────────────────────────────────────────┐
│                     前端应用层                            │
│              Vue.js / React + Ant Design                 │
└─────────────────────────────────────────────────────────┘
                            │
┌─────────────────────────────────────────────────────────┐
│                    API Gateway                           │
│              Spring Cloud Gateway + JWT                  │
└─────────────────────────────────────────────────────────┘
                            │
┌──────────────┬──────────────┬──────────────┬────────────┐
│  用户服务     │   任务服务    │   通话服务    │  AI服务    │
│  user-service │ task-service │ call-service │ ai-service │
└──────────────┴──────────────┴──────────────┴────────────┘
                            │
┌─────────────────────────────────────────────────────────┐
│                    数据存储层                            │
│        MySQL + Redis + MinIO + Elasticsearch            │
└─────────────────────────────────────────────────────────┘
```

### 核心服务说明

#### 1. 用户服务 (user-service)
- **职责**：用户认证、权限管理、角色管理
- **技术**：Spring Security + JWT + RBAC
- **数据表**：users, roles, permissions, user_roles

#### 2. 任务服务 (task-service)
- **职责**：外呼任务管理、客户名单管理、任务调度
- **技术**：Spring Batch + Quartz
- **数据表**：tasks, customers, task_customers, task_schedules

#### 3. 通话服务 (call-service)
- **职责**：通话控制、录音管理、实时监控
- **技术**：FreeSWITCH + WebSocket + WebRTC
- **数据表**：call_records, call_details, recordings

#### 4. AI服务 (ai-service)
- **职责**：ASR/TTS集成、NLP处理、对话管理
- **技术**：gRPC + TensorFlow + BERT
- **数据表**：dialog_flows, intents, knowledge_base

## 数据库设计

### 核心数据表

```sql
-- 用户表
CREATE TABLE users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20),
    status TINYINT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 任务表
CREATE TABLE tasks (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(200) NOT NULL,
    flow_id BIGINT NOT NULL,
    status VARCHAR(20) DEFAULT 'PENDING',
    total_count INT DEFAULT 0,
    completed_count INT DEFAULT 0,
    success_count INT DEFAULT 0,
    start_time DATETIME,
    end_time DATETIME,
    created_by BIGINT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 通话记录表
CREATE TABLE call_records (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    task_id BIGINT NOT NULL,
    customer_id BIGINT NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    call_time DATETIME NOT NULL,
    duration INT DEFAULT 0,
    status VARCHAR(20),
    result VARCHAR(50),
    recording_url VARCHAR(500),
    asr_text TEXT,
    quality_score INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_task_id (task_id),
    INDEX idx_customer_id (customer_id),
    INDEX idx_call_time (call_time)
);

-- 对话流程表
CREATE TABLE dialog_flows (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(200) NOT NULL,
    version VARCHAR(20) NOT NULL,
    flow_json JSON,
    status VARCHAR(20) DEFAULT 'DRAFT',
    published_at DATETIME,
    created_by BIGINT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
```

## 开发规范

### 代码规范

#### Java后端规范
```java
/**
 * 外呼任务服务实现
 * 
 * @author AI Assistant
 * @date 2025-09-09
 */
@Service
@Slf4j
@Transactional(rollbackFor = Exception.class)
public class TaskServiceImpl implements TaskService {
    
    @Autowired
    private TaskRepository taskRepository;
    
    @Override
    public TaskDTO createTask(TaskCreateRequest request) {
        // 1. 参数校验
        validateRequest(request);
        
        // 2. 业务逻辑
        Task task = Task.builder()
            .name(request.getName())
            .flowId(request.getFlowId())
            .status(TaskStatus.PENDING)
            .build();
        
        // 3. 数据持久化
        task = taskRepository.save(task);
        
        // 4. 发送消息
        eventPublisher.publishEvent(new TaskCreatedEvent(task));
        
        // 5. 返回结果
        return TaskConverter.toDTO(task);
    }
}
```

#### 前端规范
```javascript
// Vue 3 Composition API 示例
<script setup>
import { ref, reactive, onMounted } from 'vue'
import { useTaskStore } from '@/stores/task'
import { ElMessage } from 'element-plus'

// 状态管理
const taskStore = useTaskStore()
const loading = ref(false)
const formData = reactive({
  name: '',
  flowId: null,
  customerFile: null
})

// 创建任务
const handleCreateTask = async () => {
  loading.value = true
  try {
    await taskStore.createTask(formData)
    ElMessage.success('任务创建成功')
    router.push('/tasks')
  } catch (error) {
    ElMessage.error(error.message || '创建失败')
  } finally {
    loading.value = false
  }
}

// 生命周期
onMounted(() => {
  loadFlowList()
})
</script>
```

### API设计规范

#### RESTful API规范
```yaml
# 任务管理API
POST   /api/v1/tasks              # 创建任务
GET    /api/v1/tasks              # 获取任务列表
GET    /api/v1/tasks/{id}         # 获取任务详情
PUT    /api/v1/tasks/{id}         # 更新任务
DELETE /api/v1/tasks/{id}         # 删除任务
POST   /api/v1/tasks/{id}/start   # 启动任务
POST   /api/v1/tasks/{id}/pause   # 暂停任务
POST   /api/v1/tasks/{id}/stop    # 停止任务

# 统一响应格式
{
  "code": 0,
  "message": "success",
  "data": {
    // 业务数据
  },
  "timestamp": 1693900800000
}

# 错误响应
{
  "code": 40001,
  "message": "参数错误：任务名称不能为空",
  "data": null,
  "timestamp": 1693900800000
}
```

## 关键功能实现

### 1. 对话流程引擎

```python
# Python实现的对话流程引擎
class DialogFlowEngine:
    def __init__(self, flow_config):
        self.flow = json.loads(flow_config)
        self.current_node = None
        self.context = {}
    
    def start(self, customer_info):
        """启动对话流程"""
        self.context['customer'] = customer_info
        self.current_node = self.find_start_node()
        return self.execute_node()
    
    def process_input(self, user_input):
        """处理用户输入"""
        # 1. ASR转文本
        text = self.asr_service.recognize(user_input)
        
        # 2. 意图识别
        intent = self.nlu_service.get_intent(text)
        
        # 3. 查找下一个节点
        next_node = self.find_next_node(intent)
        
        # 4. 执行节点
        self.current_node = next_node
        return self.execute_node()
    
    def execute_node(self):
        """执行当前节点"""
        node_type = self.current_node['type']
        
        if node_type == 'speak':
            text = self.render_template(self.current_node['text'])
            audio = self.tts_service.synthesize(text)
            return {'action': 'speak', 'audio': audio}
        
        elif node_type == 'listen':
            return {'action': 'listen', 'timeout': 5000}
        
        elif node_type == 'transfer':
            return {'action': 'transfer', 'target': 'human'}
```

### 2. 智能质检系统

```java
@Component
public class QualityInspector {
    
    @Autowired
    private ComplianceChecker complianceChecker;
    
    @Autowired
    private EmotionAnalyzer emotionAnalyzer;
    
    public QualityReport inspect(CallRecord record) {
        QualityReport report = new QualityReport();
        
        // 1. 合规性检测
        ComplianceResult compliance = complianceChecker.check(record.getAsrText());
        report.setComplianceScore(compliance.getScore());
        report.setViolations(compliance.getViolations());
        
        // 2. 服务质量评估
        ServiceQuality quality = evaluateServiceQuality(record);
        report.setServiceScore(quality.getScore());
        
        // 3. 客户情绪分析
        EmotionResult emotion = emotionAnalyzer.analyze(record.getAudioUrl());
        report.setEmotionCurve(emotion.getCurve());
        
        // 4. 综合评分
        int totalScore = calculateTotalScore(compliance, quality, emotion);
        report.setTotalScore(totalScore);
        
        return report;
    }
    
    private ServiceQuality evaluateServiceQuality(CallRecord record) {
        ServiceQuality quality = new ServiceQuality();
        
        // 语速检测
        double speechRate = calculateSpeechRate(record);
        quality.setSpeechRate(speechRate);
        
        // 静音时长
        int silenceDuration = detectSilence(record);
        quality.setSilenceDuration(silenceDuration);
        
        // 打断次数
        int interruptions = countInterruptions(record);
        quality.setInterruptions(interruptions);
        
        return quality;
    }
}
```

### 3. 实时监控WebSocket

```javascript
// WebSocket实时监控实现
class CallMonitor {
  constructor(url) {
    this.ws = null
    this.url = url
    this.listeners = new Map()
  }
  
  connect() {
    this.ws = new WebSocket(this.url)
    
    this.ws.onopen = () => {
      console.log('监控连接已建立')
      this.subscribe(['call.started', 'call.ended', 'call.error'])
    }
    
    this.ws.onmessage = (event) => {
      const message = JSON.parse(event.data)
      this.handleMessage(message)
    }
    
    this.ws.onerror = (error) => {
      console.error('WebSocket错误:', error)
      this.reconnect()
    }
  }
  
  subscribe(events) {
    this.send({
      type: 'subscribe',
      events: events
    })
  }
  
  handleMessage(message) {
    const { type, data } = message
    
    switch(type) {
      case 'call.started':
        this.updateCallStatus(data.callId, 'IN_PROGRESS')
        break
      case 'call.ended':
        this.updateCallStatus(data.callId, 'COMPLETED')
        this.updateStatistics(data)
        break
      case 'call.error':
        this.handleCallError(data)
        break
    }
    
    // 触发监听器
    const listeners = this.listeners.get(type) || []
    listeners.forEach(listener => listener(data))
  }
  
  on(event, callback) {
    if (!this.listeners.has(event)) {
      this.listeners.set(event, [])
    }
    this.listeners.get(event).push(callback)
  }
}
```

## 部署架构

### 生产环境部署

```yaml
# Kubernetes部署配置
apiVersion: apps/v1
kind: Deployment
metadata:
  name: call-service
  namespace: ai-call-robot
spec:
  replicas: 3
  selector:
    matchLabels:
      app: call-service
  template:
    metadata:
      labels:
        app: call-service
    spec:
      containers:
      - name: call-service
        image: registry.cn-hangzhou.aliyuncs.com/ai-call/call-service:v1.0.0
        ports:
        - containerPort: 8080
        env:
        - name: SPRING_PROFILES_ACTIVE
          value: "prod"
        - name: DB_HOST
          valueFrom:
            secretKeyRef:
              name: db-secret
              key: host
        resources:
          requests:
            memory: "1Gi"
            cpu: "500m"
          limits:
            memory: "2Gi"
            cpu: "1000m"
        livenessProbe:
          httpGet:
            path: /actuator/health
            port: 8080
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /actuator/health/readiness
            port: 8080
          initialDelaySeconds: 20
          periodSeconds: 5
```

### 监控告警配置

```yaml
# Prometheus告警规则
groups:
  - name: ai-call-robot
    rules:
    - alert: HighErrorRate
      expr: rate(http_requests_total{status=~"5.."}[5m]) > 0.05
      for: 5m
      labels:
        severity: warning
      annotations:
        summary: "高错误率告警"
        description: "{{ $labels.instance }} 的错误率超过5%"
    
    - alert: LowCallSuccessRate
      expr: call_success_rate < 0.8
      for: 10m
      labels:
        severity: critical
      annotations:
        summary: "通话成功率过低"
        description: "通话成功率低于80%，当前值: {{ $value }}"
```

## 测试策略

### 单元测试

```java
@SpringBootTest
@AutoConfigureMockMvc
public class TaskControllerTest {
    
    @Autowired
    private MockMvc mockMvc;
    
    @MockBean
    private TaskService taskService;
    
    @Test
    public void testCreateTask() throws Exception {
        // Given
        TaskCreateRequest request = TaskCreateRequest.builder()
            .name("测试任务")
            .flowId(1L)
            .build();
        
        TaskDTO expectedResponse = TaskDTO.builder()
            .id(1L)
            .name("测试任务")
            .status("PENDING")
            .build();
        
        when(taskService.createTask(any())).thenReturn(expectedResponse);
        
        // When & Then
        mockMvc.perform(post("/api/v1/tasks")
                .contentType(MediaType.APPLICATION_JSON)
                .content(JsonUtils.toJson(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.code").value(0))
                .andExpect(jsonPath("$.data.name").value("测试任务"));
    }
}
```

### 集成测试

```python
# 对话流程集成测试
class DialogFlowIntegrationTest(unittest.TestCase):
    
    def setUp(self):
        self.engine = DialogFlowEngine(test_flow_config)
        self.mock_asr = Mock()
        self.mock_tts = Mock()
        self.mock_nlu = Mock()
    
    def test_complete_dialog_flow(self):
        # 启动对话
        response = self.engine.start({'name': '张三', 'amount': 1000})
        self.assertEqual(response['action'], 'speak')
        
        # 模拟用户确认身份
        self.mock_asr.recognize.return_value = "是我"
        self.mock_nlu.get_intent.return_value = "confirm"
        response = self.engine.process_input("audio_data")
        self.assertEqual(response['action'], 'speak')
        
        # 模拟用户承诺还款
        self.mock_asr.recognize.return_value = "好的，我今天就还"
        self.mock_nlu.get_intent.return_value = "promise_payment"
        response = self.engine.process_input("audio_data")
        self.assertIn("感谢您的配合", response['text'])
```

## 性能优化

### 数据库优化

```sql
-- 添加索引优化查询
ALTER TABLE call_records ADD INDEX idx_task_phone (task_id, phone_number);
ALTER TABLE call_records ADD INDEX idx_call_time_status (call_time, status);

-- 分区表设计
ALTER TABLE call_records 
PARTITION BY RANGE (TO_DAYS(call_time)) (
    PARTITION p202509 VALUES LESS THAN (TO_DAYS('2025-10-01')),
    PARTITION p202510 VALUES LESS THAN (TO_DAYS('2025-11-01')),
    PARTITION p202511 VALUES LESS THAN (TO_DAYS('2025-12-01'))
);

-- 慢查询优化
EXPLAIN SELECT 
    t.name,
    COUNT(cr.id) as call_count,
    AVG(cr.duration) as avg_duration,
    SUM(CASE WHEN cr.result = 'SUCCESS' THEN 1 ELSE 0 END) as success_count
FROM tasks t
LEFT JOIN call_records cr ON t.id = cr.task_id
WHERE t.created_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
GROUP BY t.id;
```

### 缓存策略

```java
@Service
public class CacheService {
    
    @Autowired
    private RedisTemplate<String, Object> redisTemplate;
    
    // 缓存任务信息
    @Cacheable(value = "task", key = "#id", unless = "#result == null")
    public TaskDTO getTask(Long id) {
        return taskRepository.findById(id)
            .map(TaskConverter::toDTO)
            .orElse(null);
    }
    
    // 缓存统计数据
    public DashboardStats getDashboardStats() {
        String key = "dashboard:stats:" + DateUtils.today();
        DashboardStats stats = (DashboardStats) redisTemplate.opsForValue().get(key);
        
        if (stats == null) {
            stats = calculateStats();
            redisTemplate.opsForValue().set(key, stats, 1, TimeUnit.MINUTES);
        }
        
        return stats;
    }
    
    // 缓存预热
    @PostConstruct
    public void preloadCache() {
        // 预加载热点数据
        List<DialogFlow> activeFlows = flowRepository.findByStatus("PUBLISHED");
        activeFlows.forEach(flow -> {
            String key = "flow:" + flow.getId();
            redisTemplate.opsForValue().set(key, flow, 1, TimeUnit.HOURS);
        });
    }
}
```

## 故障处理

### 熔断降级

```java
@Component
public class AIServiceClient {
    
    @HystrixCommand(
        fallbackMethod = "fallbackASR",
        commandProperties = {
            @HystrixProperty(name = "circuitBreaker.requestVolumeThreshold", value = "10"),
            @HystrixProperty(name = "circuitBreaker.errorThresholdPercentage", value = "50"),
            @HystrixProperty(name = "circuitBreaker.sleepWindowInMilliseconds", value = "5000")
        }
    )
    public String recognizeSpeech(byte[] audioData) {
        // 调用ASR服务
        return asrService.recognize(audioData);
    }
    
    public String fallbackASR(byte[] audioData) {
        // 降级处理：返回默认响应
        log.warn("ASR服务不可用，执行降级逻辑");
        return "抱歉，我没有听清楚，请再说一遍";
    }
}
```

### 限流控制

```java
@RestController
@RequestMapping("/api/v1/calls")
public class CallController {
    
    @RateLimiter(name = "call-api", fallbackMethod = "rateLimiterFallback")
    @PostMapping("/dial")
    public ResponseEntity<CallResponse> dial(@RequestBody CallRequest request) {
        // 发起外呼
        CallResponse response = callService.dial(request);
        return ResponseEntity.ok(response);
    }
    
    public ResponseEntity<CallResponse> rateLimiterFallback(CallRequest request, Exception ex) {
        return ResponseEntity.status(HttpStatus.TOO_MANY_REQUESTS)
            .body(CallResponse.error("请求过于频繁，请稍后再试"));
    }
}
```

## 安全措施

### 数据脱敏

```java
@Component
public class DataMaskingService {
    
    public String maskPhoneNumber(String phone) {
        if (StringUtils.isBlank(phone) || phone.length() < 11) {
            return phone;
        }
        return phone.substring(0, 3) + "****" + phone.substring(7);
    }
    
    public String maskIdCard(String idCard) {
        if (StringUtils.isBlank(idCard) || idCard.length() < 15) {
            return idCard;
        }
        return idCard.substring(0, 6) + "********" + idCard.substring(14);
    }
    
    @LogMasking
    public void logSensitiveData(CustomerInfo customer) {
        // 日志输出时自动脱敏
        log.info("Customer info: {}", customer);
    }
}
```

### 接口认证

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {
    
    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            .authorizeHttpRequests(authz -> authz
                .requestMatchers("/api/v1/auth/**").permitAll()
                .requestMatchers("/api/v1/admin/**").hasRole("ADMIN")
                .anyRequest().authenticated()
            )
            .addFilterBefore(jwtAuthenticationFilter(), UsernamePasswordAuthenticationFilter.class)
            .exceptionHandling(ex -> ex
                .authenticationEntryPoint(unauthorizedHandler)
            )
            .sessionManagement(session -> session
                .sessionCreationPolicy(SessionCreationPolicy.STATELESS)
            );
        
        return http.build();
    }
}
```

## 开发工具配置

### IDEA配置

```xml
<!-- .idea/codeStyles/Project.xml -->
<component name="ProjectCodeStyleConfiguration">
  <code_scheme name="Project" version="173">
    <JavaCodeStyleSettings>
      <option name="CLASS_COUNT_TO_USE_IMPORT_ON_DEMAND" value="999" />
      <option name="NAMES_COUNT_TO_USE_IMPORT_ON_DEMAND" value="999" />
    </JavaCodeStyleSettings>
    <codeStyleSettings language="JAVA">
      <option name="KEEP_LINE_BREAKS" value="false" />
      <option name="KEEP_FIRST_COLUMN_COMMENT" value="false" />
      <option name="KEEP_CONTROL_STATEMENT_IN_ONE_LINE" value="false" />
      <indentOptions>
        <option name="INDENT_SIZE" value="4" />
        <option name="TAB_SIZE" value="4" />
      </indentOptions>
    </codeStyleSettings>
  </code_scheme>
</component>
```

### Git配置

```bash
# .gitignore
# IDE
.idea/
*.iml
.vscode/
*.swp
*.swo

# Build
target/
dist/
build/
*.class
*.jar
*.war

# Logs
logs/
*.log

# Runtime
*.pid
*.seed
*.pid.lock

# Dependencies
node_modules/
.pnp/
.pnp.js

# Environment
.env
.env.local
.env.*.local

# OS
.DS_Store
Thumbs.db
```

## 持续集成/部署

### Jenkins Pipeline

```groovy
pipeline {
    agent any
    
    environment {
        DOCKER_REGISTRY = 'registry.cn-hangzhou.aliyuncs.com'
        IMAGE_NAME = 'ai-call/call-service'
        SONAR_HOST = 'http://sonar.internal.com'
    }
    
    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }
        
        stage('Build') {
            steps {
                sh 'mvn clean compile'
            }
        }
        
        stage('Test') {
            steps {
                sh 'mvn test'
                junit 'target/surefire-reports/*.xml'
            }
        }
        
        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQube') {
                    sh 'mvn sonar:sonar'
                }
            }
        }
        
        stage('Build Docker Image') {
            steps {
                script {
                    docker.build("${DOCKER_REGISTRY}/${IMAGE_NAME}:${BUILD_NUMBER}")
                }
            }
        }
        
        stage('Push to Registry') {
            steps {
                script {
                    docker.withRegistry("https://${DOCKER_REGISTRY}", 'docker-credentials') {
                        docker.image("${DOCKER_REGISTRY}/${IMAGE_NAME}:${BUILD_NUMBER}").push()
                        docker.image("${DOCKER_REGISTRY}/${IMAGE_NAME}:${BUILD_NUMBER}").push('latest')
                    }
                }
            }
        }
        
        stage('Deploy to K8s') {
            steps {
                script {
                    kubernetesDeploy(
                        configs: 'k8s/*.yaml',
                        kubeconfigId: 'kubeconfig',
                        enableConfigSubstitution: true
                    )
                }
            }
        }
    }
    
    post {
        success {
            dingtalk (
                robot: 'ai-call-robot',
                type: 'MARKDOWN',
                title: '构建成功',
                text: "### 构建成功\n- 项目：${JOB_NAME}\n- 版本：${BUILD_NUMBER}"
            )
        }
        failure {
            dingtalk (
                robot: 'ai-call-robot',
                type: 'MARKDOWN',
                title: '构建失败',
                text: "### 构建失败\n- 项目：${JOB_NAME}\n- 版本：${BUILD_NUMBER}\n- [查看日志](${BUILD_URL}console)"
            )
        }
    }
}
```

## 项目里程碑

### 第一阶段（1-2月）
- [x] 需求分析与系统设计
- [ ] 技术选型与架构搭建
- [ ] 基础框架开发
- [ ] 用户管理模块

### 第二阶段（3-4月）
- [ ] 外呼任务管理
- [ ] 对话流程设计器
- [ ] AI能力集成
- [ ] 通话控制模块

### 第三阶段（5-6月）
- [ ] 质检系统开发
- [ ] 统计报表功能
- [ ] 系统集成测试
- [ ] 性能优化

### 第四阶段（7-8月）
- [ ] 安全加固
- [ ] 部署与运维
- [ ] 用户培训
- [ ] 正式上线

## 注意事项

1. **合规要求**：严格遵守金融行业监管要求，确保催收行为合法合规
2. **数据安全**：客户敏感信息必须加密存储和传输
3. **系统稳定性**：核心服务需要实现高可用，避免单点故障
4. **性能要求**：支持高并发通话，响应延迟控制在100ms以内
5. **可扩展性**：采用微服务架构，便于后续功能扩展

## 联系方式

- 技术支持：tech@ai-call-robot.com
- 项目管理：pm@ai-call-robot.com
- 紧急联系：400-123-4567

---

*本文档由 Claude AI 助手生成，最后更新时间：2025-09-09*