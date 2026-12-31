-- OH 卡潜意识探索系统 · 表结构初始化脚本
-- 用法：mysql -u root -p < sql/schema.sql
-- 说明：库名 ohcard_explore，9 张核心表，InnoDB + utf8mb4/utf8mb4_unicode_ci；
--       一期不建外键，关联关系由业务层保证

CREATE DATABASE IF NOT EXISTS ohcard_explore
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE ohcard_explore;

-- 用户
CREATE TABLE IF NOT EXISTS t_user (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  account VARCHAR(64) NOT NULL UNIQUE,
  password_hash VARCHAR(100) NOT NULL,
  nickname VARCHAR(64),
  avatar VARCHAR(255),
  refresh_token VARCHAR(512),
  status TINYINT DEFAULT 1,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 卡牌（图卡 / 字卡）
CREATE TABLE IF NOT EXISTS t_card (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  type VARCHAR(16) NOT NULL COMMENT 'IMAGE/TEXT',
  image_url VARCHAR(255),
  text_content VARCHAR(255),
  tags VARCHAR(255),
  guide_text VARCHAR(500),
  sort_order INT DEFAULT 0,
  enabled TINYINT DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 议题
CREATE TABLE IF NOT EXISTS t_topic (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(64) NOT NULL,
  description VARCHAR(500),
  category VARCHAR(64),
  question_template TEXT,
  sort_order INT DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 探索会话（状态机 + 断点恢复）
CREATE TABLE IF NOT EXISTS t_session (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT NOT NULL,
  topic_id BIGINT,
  current_step VARCHAR(32) NOT NULL,
  draft_json JSON,
  status VARCHAR(16) DEFAULT 'ACTIVE',
  mood_before TINYINT,
  mood_after TINYINT,
  started_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  ended_at DATETIME
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 会话抽卡记录
CREATE TABLE IF NOT EXISTS t_session_card (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  session_id BIGINT NOT NULL,
  card_id BIGINT NOT NULL,
  card_type VARCHAR(16) NOT NULL,
  draw_order INT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 用户记录（文本 / 语音）
CREATE TABLE IF NOT EXISTS t_record (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  session_id BIGINT NOT NULL,
  question_key VARCHAR(64),
  content_type VARCHAR(16) NOT NULL COMMENT 'TEXT/AUDIO',
  text_content TEXT,
  audio_url VARCHAR(255),
  duration_sec INT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- AI 追问对话记录（含降级与风控标记）
CREATE TABLE IF NOT EXISTS t_ai_dialog (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  session_id BIGINT NOT NULL,
  prompt_digest VARCHAR(500),
  response_content TEXT,
  degraded TINYINT DEFAULT 0,
  cost_ms INT,
  risk_flag VARCHAR(16),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 会话小结
CREATE TABLE IF NOT EXISTS t_summary (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  session_id BIGINT NOT NULL,
  summary_text TEXT,
  keywords VARCHAR(512),
  mood_delta INT,
  generate_mode VARCHAR(16),
  share_status VARCHAR(16) DEFAULT 'PRIVATE',
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 敏感词 / 危机词（启动时加载到内存）
CREATE TABLE IF NOT EXISTS t_sensitive_word (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  word VARCHAR(128) NOT NULL,
  level VARCHAR(16) NOT NULL COMMENT 'HIGH/MID/TIP',
  action VARCHAR(32) NOT NULL,
  enabled TINYINT DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
