<template>
  <div class="dashboard-container">
    <!-- 页面头部 -->
    <div class="page-header">
      <div class="header-left">
        <h1>贷后智能外呼机器人</h1>
        <p>统一工作台</p>
      </div>
      <div class="header-right">
        <el-dropdown @command="handleCommand">
          <span class="user-info">
            <el-avatar :size="32">{{ userStore.userInfo?.name?.charAt(0) }}</el-avatar>
            <span class="username">{{ userStore.userInfo?.name }}</span>
            <el-icon><ArrowDown /></el-icon>
          </span>
          <template #dropdown>
            <el-dropdown-menu>
              <el-dropdown-item command="profile">个人信息</el-dropdown-item>
              <el-dropdown-item command="logout" divided>退出登录</el-dropdown-item>
            </el-dropdown-menu>
          </template>
        </el-dropdown>
      </div>
    </div>

    <!-- 核心指标卡片 -->
    <div class="metrics-row">
      <el-row :gutter="16">
        <el-col :xs="24" :sm="12" :md="6" v-for="metric in metrics" :key="metric.key">
          <el-card class="metric-card" shadow="hover">
            <div class="metric-content">
              <div class="metric-icon" :class="metric.color">
                <el-icon :size="24"><component :is="metric.icon" /></el-icon>
              </div>
              <div class="metric-info">
                <div class="metric-value">{{ metric.value }}</div>
                <div class="metric-label">{{ metric.label }}</div>
              </div>
            </div>
          </el-card>
        </el-col>
      </el-row>
    </div>

    <!-- 图表区域 -->
    <div class="charts-row">
      <el-row :gutter="16">
        <el-col :xs="24" :md="16">
          <el-card title="任务完成趋势（近7日）" shadow="hover">
            <div class="chart-placeholder">
              <el-empty description="图表开发中" />
            </div>
          </el-card>
        </el-col>
        <el-col :xs="24" :md="8">
          <el-card title="催收结果分布" shadow="hover">
            <div class="chart-placeholder">
              <el-empty description="图表开发中" />
            </div>
          </el-card>
        </el-col>
      </el-row>
    </div>

    <!-- 进行中的任务 -->
    <div class="tasks-row">
      <el-card title="进行中的任务" shadow="hover">
        <template #extra>
          <el-button type="primary" @click="$router.push('/tasks')">
            查看全部
          </el-button>
        </template>
        
        <el-table :data="runningTasks" v-loading="tasksLoading">
          <el-table-column prop="name" label="任务名称" />
          <el-table-column prop="totalCount" label="客户总数" width="100" />
          <el-table-column prop="progress" label="进度" width="150">
            <template #default="scope">
              <el-progress 
                :percentage="Math.round((scope.row.completedCount / scope.row.totalCount) * 100)"
                :status="scope.row.completedCount === scope.row.totalCount ? 'success' : null"
              />
            </template>
          </el-table-column>
          <el-table-column prop="status" label="状态" width="100">
            <template #default="scope">
              <el-tag :type="getStatusType(scope.row.status)">
                {{ getStatusText(scope.row.status) }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="操作" width="200">
            <template #default="scope">
              <el-button size="small" @click="viewTask(scope.row)">详情</el-button>
              <el-button 
                size="small" 
                type="warning" 
                @click="pauseTask(scope.row)"
                v-if="scope.row.status === 'RUNNING'"
              >
                暂停
              </el-button>
              <el-button 
                size="small" 
                type="danger" 
                @click="stopTask(scope.row)"
              >
                终止
              </el-button>
            </template>
          </el-table-column>
        </el-table>
      </el-card>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { useUserStore } from '../stores/user'

const router = useRouter()
const userStore = useUserStore()

// 响应式数据
const tasksLoading = ref(false)

// 核心指标数据
const metrics = reactive([
  {
    key: 'connectionRate',
    label: '接通率',
    value: '85.6%',
    icon: 'Phone',
    color: 'blue'
  },
  {
    key: 'successRate',
    label: '催收成功率',
    value: '25.1%',
    icon: 'SuccessFilled',
    color: 'green'
  },
  {
    key: 'avgDuration',
    label: '平均通话时长',
    value: '98秒',
    icon: 'Timer',
    color: 'orange'
  },
  {
    key: 'todayAmount',
    label: '今日承诺还款',
    value: '¥1,250,000',
    icon: 'Money',
    color: 'red'
  }
])

// 进行中的任务数据（模拟数据）
const runningTasks = reactive([
  {
    id: 1,
    name: '9月M1逾期客户催收',
    totalCount: 5000,
    completedCount: 3000,
    successCount: 750,
    status: 'RUNNING'
  },
  {
    id: 2,
    name: '8月M2逾期客户催收',
    totalCount: 2000,
    completedCount: 1600,
    successCount: 320,
    status: 'RUNNING'
  }
])

// 方法
const handleCommand = async (command: string) => {
  switch (command) {
    case 'profile':
      ElMessage.info('个人信息功能开发中')
      break
    case 'logout':
      try {
        await ElMessageBox.confirm('确定要退出登录吗？', '提示', {
          confirmButtonText: '确定',
          cancelButtonText: '取消',
          type: 'warning'
        })
        
        await userStore.logout()
        router.push('/login')
      } catch (error) {
        // 用户取消
      }
      break
  }
}

const getStatusType = (status: string) => {
  switch (status) {
    case 'RUNNING': return 'success'
    case 'PAUSED': return 'warning'
    case 'COMPLETED': return 'info'
    case 'STOPPED': return 'danger'
    default: return ''
  }
}

const getStatusText = (status: string) => {
  switch (status) {
    case 'RUNNING': return '运行中'
    case 'PAUSED': return '已暂停'
    case 'COMPLETED': return '已完成'
    case 'STOPPED': return '已终止'
    default: return status
  }
}

const viewTask = (task: any) => {
  ElMessage.info(`查看任务：${task.name}`)
  // 跳转到任务详情页
}

const pauseTask = (task: any) => {
  ElMessage.warning(`暂停任务：${task.name}`)
  // 调用暂停任务API
}

const stopTask = async (task: any) => {
  try {
    await ElMessageBox.confirm(`确定要终止任务"${task.name}"吗？`, '警告', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    })
    
    ElMessage.success(`任务"${task.name}"已终止`)
    // 调用终止任务API
  } catch (error) {
    // 用户取消
  }
}

// 页面挂载时初始化数据
onMounted(() => {
  userStore.initUserInfo()
})
</script>

<style scoped>
.dashboard-container {
  padding: 20px;
  min-height: 100vh;
  background-color: #f5f5f5;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  padding: 20px;
  background: white;
  border-radius: 8px;
  box-shadow: 0 2px 4px rgba(0,0,0,0.1);
}

.header-left h1 {
  margin: 0;
  color: #333;
  font-size: 24px;
  font-weight: 600;
}

.header-left p {
  margin: 5px 0 0 0;
  color: #666;
  font-size: 14px;
}

.user-info {
  display: flex;
  align-items: center;
  cursor: pointer;
  padding: 5px 10px;
  border-radius: 6px;
  transition: background-color 0.3s;
}

.user-info:hover {
  background-color: #f5f5f5;
}

.username {
  margin: 0 8px 0 12px;
  color: #333;
}

.metrics-row {
  margin-bottom: 20px;
}

.metric-card {
  margin-bottom: 16px;
}

.metric-content {
  display: flex;
  align-items: center;
}

.metric-icon {
  width: 48px;
  height: 48px;
  display: flex;
  align-items: center;
  justify-content: center;
  border-radius: 8px;
  margin-right: 16px;
}

.metric-icon.blue { background-color: #e3f2fd; color: #1976d2; }
.metric-icon.green { background-color: #e8f5e8; color: #4caf50; }
.metric-icon.orange { background-color: #fff3e0; color: #ff9800; }
.metric-icon.red { background-color: #ffebee; color: #f44336; }

.metric-info {
  flex: 1;
}

.metric-value {
  font-size: 24px;
  font-weight: 600;
  color: #333;
  margin-bottom: 4px;
}

.metric-label {
  font-size: 14px;
  color: #666;
}

.charts-row {
  margin-bottom: 20px;
}

.chart-placeholder {
  height: 300px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.tasks-row {
  margin-bottom: 20px;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .dashboard-container {
    padding: 10px;
  }
  
  .page-header {
    flex-direction: column;
    text-align: center;
  }
  
  .header-right {
    margin-top: 10px;
  }
}
</style>