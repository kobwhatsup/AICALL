<template>
  <div class="task-list-container">
    <!-- 页面头部 -->
    <div class="page-header">
      <h2>任务管理</h2>
      <el-button type="primary" @click="showCreateDialog = true">
        <el-icon><Plus /></el-icon>
        新建任务
      </el-button>
    </div>

    <!-- 搜索和筛选 -->
    <el-card class="search-card" shadow="never">
      <el-form :model="searchForm" :inline="true">
        <el-form-item label="任务名称">
          <el-input 
            v-model="searchForm.name" 
            placeholder="请输入任务名称"
            clearable
            style="width: 200px"
          />
        </el-form-item>
        <el-form-item label="状态">
          <el-select 
            v-model="searchForm.status" 
            placeholder="请选择状态"
            clearable
            style="width: 150px"
          >
            <el-option label="全部" value="" />
            <el-option label="待执行" value="PENDING" />
            <el-option label="执行中" value="RUNNING" />
            <el-option label="已暂停" value="PAUSED" />
            <el-option label="已完成" value="COMPLETED" />
            <el-option label="已终止" value="STOPPED" />
          </el-select>
        </el-form-item>
        <el-form-item label="创建时间">
          <el-date-picker
            v-model="searchForm.dateRange"
            type="daterange"
            range-separator="至"
            start-placeholder="开始日期"
            end-placeholder="结束日期"
            style="width: 240px"
          />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="handleSearch">搜索</el-button>
          <el-button @click="handleReset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 任务列表 -->
    <el-card shadow="never">
      <el-table :data="taskList" v-loading="loading" stripe>
        <el-table-column prop="name" label="任务名称" min-width="200" />
        <el-table-column prop="flowName" label="话术流程" width="150" />
        <el-table-column prop="status" label="状态" width="100">
          <template #default="scope">
            <el-tag :type="getStatusType(scope.row.status)">
              {{ getStatusText(scope.row.status) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="totalCount" label="客户总数" width="100" />
        <el-table-column prop="completedCount" label="已完成" width="100" />
        <el-table-column prop="successCount" label="成功数" width="100" />
        <el-table-column label="成功率" width="100">
          <template #default="scope">
            {{ scope.row.completedCount > 0 ? ((scope.row.successCount / scope.row.completedCount) * 100).toFixed(1) + '%' : '0%' }}
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="创建时间" width="160" />
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="scope">
            <el-button size="small" @click="viewTask(scope.row)">详情</el-button>
            <el-button 
              size="small" 
              type="success" 
              @click="startTask(scope.row)"
              v-if="scope.row.status === 'PENDING'"
            >
              启动
            </el-button>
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
              type="success" 
              @click="resumeTask(scope.row)"
              v-if="scope.row.status === 'PAUSED'"
            >
              继续
            </el-button>
            <el-button 
              size="small" 
              type="danger" 
              @click="stopTask(scope.row)"
              v-if="['RUNNING', 'PAUSED'].includes(scope.row.status)"
            >
              终止
            </el-button>
          </template>
        </el-table-column>
      </el-table>

      <!-- 分页 -->
      <div class="pagination-container">
        <el-pagination
          v-model:current-page="pagination.current"
          v-model:page-size="pagination.size"
          :total="pagination.total"
          :page-sizes="[10, 20, 50, 100]"
          layout="total, sizes, prev, pager, next, jumper"
          @size-change="handleSizeChange"
          @current-change="handleCurrentChange"
        />
      </div>
    </el-card>

    <!-- 创建任务对话框 -->
    <el-dialog
      v-model="showCreateDialog"
      title="创建外呼任务"
      width="600px"
      :before-close="handleCloseCreate"
    >
      <el-form 
        ref="createFormRef"
        :model="createForm" 
        :rules="createRules"
        label-width="120px"
      >
        <el-form-item label="任务名称" prop="name">
          <el-input v-model="createForm.name" placeholder="请输入任务名称" />
        </el-form-item>
        <el-form-item label="话术流程" prop="flowId">
          <el-select v-model="createForm.flowId" placeholder="请选择话术流程" style="width: 100%">
            <el-option 
              v-for="flow in flowList" 
              :key="flow.id" 
              :label="flow.name" 
              :value="flow.id" 
            />
          </el-select>
        </el-form-item>
        <el-form-item label="客户名单" prop="customerFile">
          <el-upload
            ref="uploadRef"
            :auto-upload="false"
            :limit="1"
            accept=".xlsx,.xls,.csv"
            :on-change="handleFileChange"
            :on-remove="handleFileRemove"
          >
            <el-button type="primary">
              <el-icon><Upload /></el-icon>
              选择文件
            </el-button>
            <template #tip>
              <div class="el-upload__tip">
                支持 Excel(.xlsx, .xls) 和 CSV 文件，文件大小不超过10MB
              </div>
            </template>
          </el-upload>
        </el-form-item>
        <el-form-item label="外呼时间段">
          <el-time-picker
            v-model="createForm.callTimeRange"
            is-range
            range-separator="至"
            start-placeholder="开始时间"
            end-placeholder="结束时间"
            format="HH:mm"
            value-format="HH:mm"
          />
        </el-form-item>
      </el-form>
      
      <template #footer>
        <el-button @click="showCreateDialog = false">取消</el-button>
        <el-button type="primary" :loading="createLoading" @click="handleCreate">
          创建任务
        </el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules, UploadFile } from 'element-plus'

// 响应式数据
const loading = ref(false)
const createLoading = ref(false)
const showCreateDialog = ref(false)
const createFormRef = ref<FormInstance>()
const uploadRef = ref()

// 搜索表单
const searchForm = reactive({
  name: '',
  status: '',
  dateRange: null as any
})

// 创建任务表单
const createForm = reactive({
  name: '',
  flowId: null,
  customerFile: null as File | null,
  callTimeRange: ['09:00', '18:00']
})

const createRules: FormRules = {
  name: [
    { required: true, message: '请输入任务名称', trigger: 'blur' }
  ],
  flowId: [
    { required: true, message: '请选择话术流程', trigger: 'change' }
  ]
}

// 分页信息
const pagination = reactive({
  current: 1,
  size: 20,
  total: 0
})

// 模拟任务数据
const taskList = reactive([
  {
    id: 1,
    name: '9月M1逾期客户催收',
    flowName: 'M1催收话术V2',
    status: 'RUNNING',
    totalCount: 5000,
    completedCount: 3000,
    successCount: 750,
    createTime: '2025-09-01 10:00'
  },
  {
    id: 2,
    name: '8月M2逾期客户催收',
    flowName: 'M2催收话术V1',
    status: 'COMPLETED',
    totalCount: 2000,
    completedCount: 2000,
    successCount: 400,
    createTime: '2025-08-20 09:00'
  }
])

// 模拟话术流程数据
const flowList = reactive([
  { id: 1, name: 'M1催收话术V2' },
  { id: 2, name: 'M2催收话术V1' },
  { id: 3, name: 'M3催收话术V1' }
])

// 方法
const getStatusType = (status: string) => {
  switch (status) {
    case 'PENDING': return ''
    case 'RUNNING': return 'success'
    case 'PAUSED': return 'warning'
    case 'COMPLETED': return 'info'
    case 'STOPPED': return 'danger'
    default: return ''
  }
}

const getStatusText = (status: string) => {
  switch (status) {
    case 'PENDING': return '待执行'
    case 'RUNNING': return '执行中'
    case 'PAUSED': return '已暂停'
    case 'COMPLETED': return '已完成'
    case 'STOPPED': return '已终止'
    default: return status
  }
}

const handleSearch = () => {
  pagination.current = 1
  loadTasks()
}

const handleReset = () => {
  searchForm.name = ''
  searchForm.status = ''
  searchForm.dateRange = null
  handleSearch()
}

const handleSizeChange = (size: number) => {
  pagination.size = size
  loadTasks()
}

const handleCurrentChange = (current: number) => {
  pagination.current = current
  loadTasks()
}

const loadTasks = () => {
  loading.value = true
  // 模拟API调用
  setTimeout(() => {
    pagination.total = taskList.length
    loading.value = false
  }, 500)
}

const viewTask = (task: any) => {
  ElMessage.info(`查看任务详情：${task.name}`)
}

const startTask = (task: any) => {
  ElMessage.success(`启动任务：${task.name}`)
  task.status = 'RUNNING'
}

const pauseTask = (task: any) => {
  ElMessage.warning(`暂停任务：${task.name}`)
  task.status = 'PAUSED'
}

const resumeTask = (task: any) => {
  ElMessage.success(`继续任务：${task.name}`)
  task.status = 'RUNNING'
}

const stopTask = async (task: any) => {
  try {
    await ElMessageBox.confirm(`确定要终止任务"${task.name}"吗？`, '警告', {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    })
    
    ElMessage.success(`任务"${task.name}"已终止`)
    task.status = 'STOPPED'
  } catch (error) {
    // 用户取消
  }
}

const handleFileChange = (file: UploadFile) => {
  createForm.customerFile = file.raw as File
}

const handleFileRemove = () => {
  createForm.customerFile = null
}

const handleCloseCreate = (done: () => void) => {
  if (createLoading.value) return
  
  createForm.name = ''
  createForm.flowId = null
  createForm.customerFile = null
  createForm.callTimeRange = ['09:00', '18:00']
  
  if (uploadRef.value) {
    uploadRef.value.clearFiles()
  }
  
  done()
}

const handleCreate = async () => {
  if (!createFormRef.value) return
  
  try {
    const valid = await createFormRef.value.validate()
    if (!valid) return
    
    createLoading.value = true
    
    // 模拟创建任务
    setTimeout(() => {
      ElMessage.success('任务创建成功')
      showCreateDialog.value = false
      loadTasks()
      createLoading.value = false
    }, 1000)
    
  } catch (error) {
    createLoading.value = false
  }
}

// 页面挂载时加载数据
onMounted(() => {
  loadTasks()
})
</script>

<style scoped>
.task-list-container {
  padding: 20px;
  min-height: 100vh;
  background-color: #f5f5f5;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.page-header h2 {
  margin: 0;
  color: #333;
}

.search-card {
  margin-bottom: 20px;
}

.pagination-container {
  display: flex;
  justify-content: center;
  margin-top: 20px;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .task-list-container {
    padding: 10px;
  }
  
  .page-header {
    flex-direction: column;
    gap: 10px;
  }
}
</style>