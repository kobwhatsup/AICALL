import http from './http'
import type { ApiResponse } from './http'

// 登录请求接口
export interface LoginRequest {
  username: string
  password: string
}

// 用户信息接口
export interface UserInfo {
  userId: number
  username: string
  name: string
  email: string
  phone: string
}

// 登录响应接口
export interface LoginResponse {
  accessToken: string
  tokenType: string
  expiresIn: number
  userInfo: UserInfo
}

/**
 * 用户登录
 */
export const login = (data: LoginRequest): Promise<ApiResponse<LoginResponse>> => {
  return http.post('/api/v1/auth/login', data)
}

/**
 * 用户登出
 */
export const logout = (): Promise<ApiResponse<void>> => {
  return http.post('/api/v1/auth/logout')
}

/**
 * 获取用户信息
 */
export const getUserInfo = (): Promise<ApiResponse<UserInfo>> => {
  return http.get('/api/v1/auth/info')
}