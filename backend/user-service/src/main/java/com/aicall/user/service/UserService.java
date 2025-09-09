package com.aicall.user.service;

import com.aicall.user.dto.LoginRequest;
import com.aicall.user.dto.LoginResponse;
import com.aicall.user.entity.User;
import com.baomidou.mybatisplus.extension.service.IService;

/**
 * 用户服务接口
 * 
 * @author AI Assistant
 * @date 2025-09-09
 */
public interface UserService extends IService<User> {
    
    /**
     * 用户登录
     * 
     * @param loginRequest 登录请求
     * @return 登录响应
     */
    LoginResponse login(LoginRequest loginRequest);
    
    /**
     * 根据用户名查询用户
     * 
     * @param username 用户名
     * @return 用户信息
     */
    User findByUsername(String username);
    
    /**
     * 验证密码
     * 
     * @param rawPassword 明文密码
     * @param encodedPassword 加密密码
     * @return 是否匹配
     */
    boolean matchPassword(String rawPassword, String encodedPassword);
}