package com.aicall.user.dto;

import lombok.Data;
import lombok.Builder;

/**
 * 登录响应DTO
 * 
 * @author AI Assistant
 * @date 2025-09-09
 */
@Data
@Builder
public class LoginResponse {
    
    /**
     * JWT访问令牌
     */
    private String accessToken;
    
    /**
     * 令牌类型
     */
    private String tokenType;
    
    /**
     * 过期时间（秒）
     */
    private Long expiresIn;
    
    /**
     * 用户信息
     */
    private UserInfo userInfo;
    
    @Data
    @Builder
    public static class UserInfo {
        private Long userId;
        private String username;
        private String name;
        private String email;
        private String phone;
    }
}