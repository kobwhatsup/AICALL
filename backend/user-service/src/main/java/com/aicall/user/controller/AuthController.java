package com.aicall.user.controller;

import com.aicall.common.core.domain.R;
import com.aicall.user.dto.LoginRequest;
import com.aicall.user.dto.LoginResponse;
import com.aicall.user.service.UserService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

/**
 * 认证控制器
 * 
 * @author AI Assistant
 * @date 2025-09-09
 */
@Slf4j
@RestController
@RequestMapping("/api/v1/auth")
@Api(tags = "用户认证")
public class AuthController {
    
    @Autowired
    private UserService userService;
    
    @PostMapping("/login")
    @ApiOperation("用户登录")
    public R<LoginResponse> login(@RequestBody @Validated LoginRequest loginRequest) {
        try {
            log.info("用户登录: {}", loginRequest.getUsername());
            LoginResponse response = userService.login(loginRequest);
            return R.success("登录成功", response);
        } catch (Exception e) {
            log.error("登录失败: {}", e.getMessage(), e);
            return R.fail(e.getMessage());
        }
    }
    
    @PostMapping("/logout")
    @ApiOperation("用户登出")
    public R<Void> logout() {
        // JWT是无状态的，登出只需要前端清除token即可
        // 如果需要实现token黑名单，可以将token加入Redis黑名单
        return R.success("登出成功");
    }
    
    @GetMapping("/info")
    @ApiOperation("获取用户信息")
    public R<LoginResponse.UserInfo> getUserInfo() {
        // 这里应该从JWT中解析用户信息
        // 暂时返回成功，后续需要完善JWT过滤器
        return R.success("获取成功");
    }
}