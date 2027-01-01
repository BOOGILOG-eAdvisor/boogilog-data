-- 07_v2_tables_draft.sql
-- v2 기능 테이블 및 컬럼 확정 (boogilog-data #10)
-- 01 → 02 → demo_seed → 04 → 05 다음에 한 번 실행

CREATE TABLE IF NOT EXISTS `questions` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `owner_user_id` bigint NOT NULL COMMENT '질문 받은 부기홈 주인',
  `author_user_id` bigint NOT NULL COMMENT '질문한 사람 (익명이어도 저장, 화면에만 숨김)',
  `anonymous` boolean NOT NULL DEFAULT false,
  `content` text NOT NULL,
  `answer` text,
  `answered_at` datetime,
  `hidden` boolean NOT NULL DEFAULT false COMMENT '주인이 숨김',
  `created_at` datetime NOT NULL,
  KEY `idx_q_owner` (`owner_user_id`, `created_at`),
  CONSTRAINT `fk_q_owner` FOREIGN KEY (`owner_user_id`) REFERENCES `users`(`id`),
  CONSTRAINT `fk_q_author` FOREIGN KEY (`author_user_id`) REFERENCES `users`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `notifications` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `kind` varchar(20) NOT NULL COMMENT 'PROGRAM / QUESTION / GOAL / CALENDAR / LIKE',
  `content` varchar(200) NOT NULL,
  `link` varchar(500),
  `read_at` datetime,
  `created_at` datetime NOT NULL,
  KEY `idx_n_user` (`user_id`, `created_at`),
  KEY `idx_n_unread` (`user_id`, `read_at`, `created_at`),
  CONSTRAINT `fk_n_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `goals` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `title` varchar(100) NOT NULL,
  `due_date` date,
  `progress` tinyint NOT NULL DEFAULT 0 COMMENT '0~100',
  `created_at` datetime NOT NULL,
  `updated_at` datetime,
  KEY `idx_g_user` (`user_id`),
  CONSTRAINT `chk_goals_progress` CHECK (`progress` BETWEEN 0 AND 100),
  CONSTRAINT `fk_g_user` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `roadmap_badges` (
  `roadmap_id` bigint PRIMARY KEY COMMENT '관리자 추천 로드맵 표시 (api가 없으면 자동 생성)',
  `badge` varchar(20) NOT NULL COMMENT 'ALUMNI / PROFESSOR',
  `updated_by` bigint,
  `updated_at` timestamp NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS `academic_calendar` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `title` varchar(100) NOT NULL,
  `starts_on` date NOT NULL,
  `ends_on` date,
  `kind` varchar(20) NOT NULL COMMENT 'GRADE / REGISTER / TRACK / PROGRAM',
  `link` varchar(500),
  `note` varchar(200),
  KEY `idx_c_date` (`starts_on`),
  CONSTRAINT `chk_calendar_dates` CHECK (`ends_on` IS NULL OR `ends_on` >= `starts_on`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

ALTER TABLE `student_profiles`
  ADD COLUMN `gender` varchar(10) NULL COMMENT 'F / M (캐릭터 선택)',
  ADD COLUMN `intro` text NULL COMMENT '부기홈 소개',
  ADD COLUMN `bgm_title` varchar(100) NULL,
  ADD COLUMN `bgm_url` varchar(500) NULL,
  ADD COLUMN `holland_code` varchar(2) NULL COMMENT '고용24 직업선호도 흥미유형 (R I A S E C 중 1~2개)';

ALTER TABLE `user_privacy_settings`
  ADD COLUMN `display_name_mode` varchar(10) NOT NULL DEFAULT 'REAL' COMMENT 'REAL / NICK / ANON',
  ADD COLUMN `field_visibility` json NULL COMMENT '항목별 공개: ALL / TRACK / ME',
  ADD COLUMN `small_group_guard` boolean NOT NULL DEFAULT true COMMENT '소수 조합 자동 보호',
  ADD CONSTRAINT `chk_display_name_mode` CHECK (`display_name_mode` IN ('REAL', 'NICK', 'ANON'));

ALTER TABLE `extracurricular_programs`
  ADD COLUMN `delivery_mode` varchar(10) NULL COMMENT 'ONLINE / OFFLINE / MIXED, NULL은 미확인',
  ADD COLUMN `apply_start` date NULL,
  ADD COLUMN `apply_end` date NULL,
  ADD COLUMN `capacity` int NULL COMMENT 'NULL은 무제한',
  ADD COLUMN `applied_count` int NULL,
  ADD CONSTRAINT `chk_delivery_mode` CHECK (`delivery_mode` IN ('ONLINE', 'OFFLINE', 'MIXED')),
  ADD CONSTRAINT `chk_apply_dates` CHECK (`apply_start` IS NULL OR `apply_end` IS NULL OR `apply_end` >= `apply_start`),
  ADD CONSTRAINT `chk_program_counts` CHECK ((`capacity` IS NULL OR `capacity` >= 0) AND (`applied_count` IS NULL OR `applied_count` >= 0));
