import { defineStore } from 'pinia'
import { ref } from 'vue'
import { login as apiLogin, logout as apiLogout, getUserInfo } from '../api/user'
import type { LoginRequest, UserInfo } from '../api/user'
import { ElMessage } from 'element-plus'

export const useUserStore = defineStore('user', () => {
  // 状态
  const userInfo = ref<UserInfo | null>(null)
  const token = ref<string>('')
  const isLoggedIn = ref(false)

  // 登录
  const login = async (loginData: LoginRequest): Promise<boolean> => {
    try {
      const response = await apiLogin(loginData)
      
      if (response.data) {
        const { accessToken, userInfo: user } = response.data
        
        // 保存到状态
        token.value = accessToken
        userInfo.value = user
        isLoggedIn.value = true
        
        // 保存到本地存储
        localStorage.setItem('access_token', accessToken)
        localStorage.setItem('user_info', JSON.stringify(user))
        
        ElMessage.success('登录成功')
        return true
      }
      
      return false
    } catch (error: any) {
      console.error('Login error:', error)
      ElMessage.error(error.message || '登录失败')
      return false
    }
  }

  // 登出
  const logout = async (): Promise<void> => {
    try {
      await apiLogout()
    } catch (error) {
      console.error('Logout error:', error)
    } finally {
      // 清除状态
      token.value = ''
      userInfo.value = null
      isLoggedIn.value = false
      
      // 清除本地存储
      localStorage.removeItem('access_token')
      localStorage.removeItem('user_info')
      
      ElMessage.success('退出成功')
    }
  }

  // 初始化用户信息（从本地存储恢复）
  const initUserInfo = (): void => {
    const savedToken = localStorage.getItem('access_token')
    const savedUserInfo = localStorage.getItem('user_info')
    
    if (savedToken && savedUserInfo) {
      try {
        token.value = savedToken
        userInfo.value = JSON.parse(savedUserInfo)
        isLoggedIn.value = true
      } catch (error) {
        console.error('Parse user info error:', error)
        // 清除无效的本地存储
        localStorage.removeItem('access_token')
        localStorage.removeItem('user_info')
      }
    }
  }

  // 更新用户信息
  const updateUserInfo = async (): Promise<void> => {
    try {
      const response = await getUserInfo()
      if (response.data) {
        userInfo.value = response.data
        localStorage.setItem('user_info', JSON.stringify(response.data))
      }
    } catch (error) {
      console.error('Update user info error:', error)
    }
  }

  return {
    userInfo,
    token,
    isLoggedIn,
    login,
    logout,
    initUserInfo,
    updateUserInfo
  }
})