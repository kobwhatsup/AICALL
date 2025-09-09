-- 创建数据库
CREATE DATABASE IF NOT EXISTS aicall_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS nacos DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE aicall_db;

-- 用户表
CREATE TABLE IF NOT EXISTS sys_user (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '用户ID',
    username VARCHAR(50) NOT NULL COMMENT '用户名',
    password VARCHAR(255) NOT NULL COMMENT '密码',
    name VARCHAR(100) COMMENT '姓名',
    email VARCHAR(100) COMMENT '邮箱',
    phone VARCHAR(20) COMMENT '手机号',
    status TINYINT DEFAULT 1 COMMENT '状态（0-禁用 1-正常）',
    deleted TINYINT DEFAULT 0 COMMENT '删除标志（0-未删除 1-已删除）',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    create_by BIGINT COMMENT '创建人',
    update_by BIGINT COMMENT '更新人',
    PRIMARY KEY (id),
    UNIQUE KEY uk_username (username),
    KEY idx_phone (phone),
    KEY idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 角色表
CREATE TABLE IF NOT EXISTS sys_role (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '角色ID',
    role_name VARCHAR(50) NOT NULL COMMENT '角色名称',
    role_code VARCHAR(50) NOT NULL COMMENT '角色编码',
    description VARCHAR(200) COMMENT '描述',
    status TINYINT DEFAULT 1 COMMENT '状态（0-禁用 1-正常）',
    deleted TINYINT DEFAULT 0 COMMENT '删除标志',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_role_code (role_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色表';

-- 用户角色关联表
CREATE TABLE IF NOT EXISTS sys_user_role (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT 'ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    role_id BIGINT NOT NULL COMMENT '角色ID',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_user_role (user_id, role_id),
    KEY idx_user_id (user_id),
    KEY idx_role_id (role_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户角色关联表';

-- 任务表
CREATE TABLE IF NOT EXISTS task (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '任务ID',
    name VARCHAR(200) NOT NULL COMMENT '任务名称',
    flow_id BIGINT NOT NULL COMMENT '话术流程ID',
    status VARCHAR(20) DEFAULT 'PENDING' COMMENT '状态',
    total_count INT DEFAULT 0 COMMENT '客户总数',
    completed_count INT DEFAULT 0 COMMENT '已完成数',
    success_count INT DEFAULT 0 COMMENT '成功数',
    start_time DATETIME COMMENT '开始时间',
    end_time DATETIME COMMENT '结束时间',
    created_by BIGINT COMMENT '创建人',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_status (status),
    KEY idx_flow_id (flow_id),
    KEY idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='任务表';

-- 客户表
CREATE TABLE IF NOT EXISTS customer (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '客户ID',
    task_id BIGINT NOT NULL COMMENT '任务ID',
    name VARCHAR(100) NOT NULL COMMENT '客户姓名',
    phone VARCHAR(20) NOT NULL COMMENT '手机号',
    id_card VARCHAR(20) COMMENT '身份证号',
    overdue_amount DECIMAL(10,2) COMMENT '逾期金额',
    overdue_days INT COMMENT '逾期天数',
    status VARCHAR(20) DEFAULT 'PENDING' COMMENT '状态',
    call_count INT DEFAULT 0 COMMENT '拨打次数',
    last_call_time DATETIME COMMENT '最后拨打时间',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_task_id (task_id),
    KEY idx_phone (phone),
    KEY idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='客户表';

-- 通话记录表
CREATE TABLE IF NOT EXISTS call_record (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '记录ID',
    task_id BIGINT NOT NULL COMMENT '任务ID',
    customer_id BIGINT NOT NULL COMMENT '客户ID',
    phone_number VARCHAR(20) NOT NULL COMMENT '电话号码',
    call_time DATETIME NOT NULL COMMENT '通话时间',
    duration INT DEFAULT 0 COMMENT '通话时长（秒）',
    status VARCHAR(20) COMMENT '通话状态',
    result VARCHAR(50) COMMENT '通话结果',
    recording_url VARCHAR(500) COMMENT '录音地址',
    asr_text TEXT COMMENT 'ASR转写文本',
    quality_score INT COMMENT '质检分数',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    KEY idx_task_id (task_id),
    KEY idx_customer_id (customer_id),
    KEY idx_call_time (call_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='通话记录表';

-- 对话流程表
CREATE TABLE IF NOT EXISTS dialog_flow (
    id BIGINT NOT NULL AUTO_INCREMENT COMMENT '流程ID',
    name VARCHAR(200) NOT NULL COMMENT '流程名称',
    version VARCHAR(20) NOT NULL COMMENT '版本号',
    flow_json JSON COMMENT '流程JSON',
    status VARCHAR(20) DEFAULT 'DRAFT' COMMENT '状态',
    published_at DATETIME COMMENT '发布时间',
    created_by BIGINT COMMENT '创建人',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_status (status),
    KEY idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='对话流程表';

-- 插入初始数据
INSERT INTO sys_user (username, password, name, email, phone, status) VALUES
('admin', '$2a$10$EqP7kCzPHzF3VqBqHqBZ5uW0zLXGPx1XYpRmbQGGQhSXFqX0PH.Ky', '系统管理员', 'admin@aicall.com', '13800138000', 1),
('operator', '$2a$10$EqP7kCzPHzF3VqBqHqBZ5uW0zLXGPx1XYpRmbQGGQhSXFqX0PH.Ky', '运营人员', 'operator@aicall.com', '13800138001', 1);

INSERT INTO sys_role (role_name, role_code, description) VALUES
('系统管理员', 'ADMIN', '系统管理员，拥有所有权限'),
('运营人员', 'OPERATOR', '运营人员，负责任务和话术管理'),
('质检员', 'QC', '质检员，负责通话质检');

INSERT INTO sys_user_role (user_id, role_id) VALUES
(1, 1),
(2, 2);