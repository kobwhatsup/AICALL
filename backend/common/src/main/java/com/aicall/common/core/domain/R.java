package com.aicall.common.core.domain;

import lombok.Data;
import java.io.Serializable;

/**
 * 统一响应结果封装
 * 
 * @author AI Assistant
 * @date 2025-09-09
 */
@Data
public class R<T> implements Serializable {
    
    private static final long serialVersionUID = 1L;
    
    /**
     * 成功状态码
     */
    public static final int SUCCESS = 0;
    
    /**
     * 失败状态码
     */
    public static final int FAIL = 1;
    
    /**
     * 响应码
     */
    private int code;
    
    /**
     * 响应消息
     */
    private String message;
    
    /**
     * 响应数据
     */
    private T data;
    
    /**
     * 时间戳
     */
    private long timestamp;
    
    public R() {
        this.timestamp = System.currentTimeMillis();
    }
    
    public R(int code, String message, T data) {
        this.code = code;
        this.message = message;
        this.data = data;
        this.timestamp = System.currentTimeMillis();
    }
    
    /**
     * 成功响应
     */
    public static <T> R<T> success() {
        return new R<>(SUCCESS, "success", null);
    }
    
    /**
     * 成功响应（带数据）
     */
    public static <T> R<T> success(T data) {
        return new R<>(SUCCESS, "success", data);
    }
    
    /**
     * 成功响应（带消息和数据）
     */
    public static <T> R<T> success(String message, T data) {
        return new R<>(SUCCESS, message, data);
    }
    
    /**
     * 失败响应
     */
    public static <T> R<T> fail(String message) {
        return new R<>(FAIL, message, null);
    }
    
    /**
     * 失败响应（带错误码）
     */
    public static <T> R<T> fail(int code, String message) {
        return new R<>(code, message, null);
    }
    
    /**
     * 判断是否成功
     */
    public boolean isSuccess() {
        return SUCCESS == this.code;
    }
}