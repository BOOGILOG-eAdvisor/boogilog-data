-- ERD v1 generated schema. Run only on a NEW disposable database.
SET NAMES utf8mb4;

CREATE TABLE `academic_units` (
  `unit_id` varchar(16) PRIMARY KEY,
  `college_name` text NOT NULL,
  `department_name` text,
  `unit_name` text NOT NULL,
  `unit_type` varchar(32) NOT NULL,
  `reference_year` smallint NOT NULL,
  `pdf_page` varchar(32),
  `review_status` text,
  `selection_eligible` boolean
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `course_catalog` (
  `course_code` varchar(16) PRIMARY KEY,
  `course_name` text,
  `name_status` ENUM('verified','spacing_variant','needs_review') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `course_source_records` (
  `course_code` varchar(16) NOT NULL,
  `academic_year` smallint NOT NULL,
  `semester` tinyint NOT NULL,
  `reported_name` text NOT NULL,
  `extracted_name` text,
  `review_status` text NOT NULL,
  `offering_status` text NOT NULL,
  `pdf_pages` text,
  `memo` text,
  PRIMARY KEY (`course_code`, `academic_year`, `semester`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `course_offerings` (
  `course_code` varchar(16) NOT NULL,
  `academic_year` smallint NOT NULL,
  `semester` tinyint NOT NULL,
  PRIMARY KEY (`course_code`, `academic_year`, `semester`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `curriculum_courses` (
  `source_row` int PRIMARY KEY,
  `source_unit_name` text NOT NULL,
  `academic_unit_id` varchar(16),
  `recommended_year` tinyint NOT NULL,
  `recommended_semester` tinyint NOT NULL,
  `completion_category` varchar(32) NOT NULL,
  `reported_course_code` varchar(16) NOT NULL,
  `catalog_course_code` varchar(16),
  `reported_course_name` text NOT NULL,
  `credits` decimal(4,1) NOT NULL,
  `source_type` text,
  `curriculum_year_note` text,
  `source_url` text,
  `review_status` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `extracurricular_programs` (
  `program_id` varchar(16) PRIMARY KEY,
  `program_name` text NOT NULL,
  `support_area` text,
  `activity_type` text,
  `operating_period` text,
  `points_guide` text,
  `notes` text,
  `pdf_page` text,
  `recruitment_status` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `graduation_rules` (
  `source_sheet` varchar(64) NOT NULL,
  `source_row` int NOT NULL,
  `rule_id` varchar(32),
  `category` text NOT NULL,
  `admission_scope` text,
  `completion_type` text,
  `target_scope` text,
  `rule_summary` text NOT NULL,
  `rule_unit` text,
  `source_reference` text,
  `caution` text,
  `source_basis` text,
  PRIMARY KEY (`source_sheet`, `source_row`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `course_prerequisites` (
  `course_code` varchar(16) NOT NULL,
  `prerequisite_code` varchar(16) NOT NULL,
  `verification_status` varchar(20) NOT NULL DEFAULT 'PENDING',
  `source_reference` text,
  PRIMARY KEY (`course_code`, `prerequisite_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `graduation_requirements` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `academic_unit_id` varchar(16),
  `admission_year_from` smallint,
  `admission_year_to` smallint,
  `completion_type` varchar(40),
  `admission_type` varchar(40),
  `requirement_key` varchar(50) NOT NULL,
  `comparison_operator` varchar(10) NOT NULL,
  `requirement_value` decimal(9,2) NOT NULL,
  `value_unit` varchar(20) NOT NULL,
  `source_sheet` varchar(64),
  `source_row` int,
  `verification_status` varchar(20) NOT NULL DEFAULT 'PENDING',
  `rule_note` text,
  KEY `idx_0` (`academic_unit_id`, `admission_year_from`, `admission_year_to`, `requirement_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `users` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `email` varchar(254) NOT NULL UNIQUE,
  `password_hash` varchar(255) NOT NULL,
  `display_name` varchar(80) NOT NULL,
  `role` varchar(20) NOT NULL DEFAULT 'STUDENT',
  `synthetic` boolean NOT NULL DEFAULT false,
  `created_at` datetime NOT NULL,
  `updated_at` datetime
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `student_profiles` (
  `user_id` bigint PRIMARY KEY,
  `student_number` varchar(30) NOT NULL UNIQUE,
  `admission_year` smallint NOT NULL,
  `current_grade` tinyint NOT NULL,
  `admission_unit_id` varchar(16),
  `admission_type` varchar(40),
  `desired_career` varchar(100),
  `interests` text,
  `bio` text,
  `avatar_key` varchar(60),
  `updated_at` datetime
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `user_privacy_settings` (
  `user_id` bigint PRIMARY KEY,
  `visibility` varchar(20) NOT NULL DEFAULT 'PRIVATE',
  `show_student_number` boolean NOT NULL DEFAULT false,
  `show_course_completions` boolean NOT NULL DEFAULT false,
  `show_program_points` boolean NOT NULL DEFAULT false,
  `updated_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `student_tracks` (
  `user_id` bigint NOT NULL,
  `track_slot` tinyint NOT NULL,
  `academic_unit_id` varchar(16) NOT NULL,
  PRIMARY KEY (`user_id`, `track_slot`),
  UNIQUE (`user_id`, `academic_unit_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `career_assessments` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `provider` varchar(100),
  `assessment_type` varchar(100),
  `result_summary` text,
  `assessment_data` json,
  `assessed_at` datetime,
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `course_completions` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `course_code` varchar(16),
  `reported_course_code` varchar(16),
  `course_name_snapshot` varchar(255) NOT NULL,
  `academic_year` smallint NOT NULL,
  `semester` tinyint NOT NULL,
  `completion_category` varchar(32),
  `earned_credits` decimal(4,1),
  `grade_value` varchar(10),
  `completion_status` varchar(20) NOT NULL,
  `attempt_no` tinyint NOT NULL DEFAULT 1,
  `created_at` datetime NOT NULL,
  UNIQUE (`user_id`, `reported_course_code`, `academic_year`, `semester`, `attempt_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `program_completions` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `program_id` varchar(16),
  `program_name_snapshot` varchar(255) NOT NULL,
  `academic_year` smallint NOT NULL,
  `semester` tinyint NOT NULL,
  `earned_points` decimal(9,2) NOT NULL,
  `completion_date` date,
  `created_at` datetime NOT NULL,
  KEY `idx_0` (`user_id`, `academic_year`, `semester`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `roadmaps` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `title` varchar(120) NOT NULL,
  `is_primary` boolean NOT NULL DEFAULT false,
  `postgrad_plan` text,
  `created_at` datetime NOT NULL,
  `updated_at` datetime,
  KEY `idx_0` (`user_id`, `is_primary`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `roadmap_blocks` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `roadmap_id` bigint NOT NULL,
  `block_type` varchar(25) NOT NULL,
  `course_code` varchar(16),
  `program_id` varchar(16),
  `course_completion_id` bigint,
  `program_completion_id` bigint,
  `target_year` tinyint NOT NULL,
  `target_semester` tinyint NOT NULL,
  `sort_order` int NOT NULL,
  `title` varchar(255) NOT NULL,
  `planned_credits` decimal(4,1),
  `planned_points` decimal(9,2),
  `status` varchar(20) NOT NULL DEFAULT 'PLANNED',
  `note` text,
  `recommendation_reason` text,
  UNIQUE (`roadmap_id`, `target_year`, `target_semester`, `sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `roadmap_forks` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `source_roadmap_id` bigint NOT NULL,
  `target_roadmap_id` bigint NOT NULL UNIQUE,
  `source_snapshot` json NOT NULL,
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `fork_changes` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `fork_id` bigint NOT NULL,
  `change_type` varchar(30) NOT NULL,
  `before_data` json,
  `after_data` json,
  `reason` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `posts` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `category` varchar(30) NOT NULL,
  `title` varchar(100) NOT NULL,
  `content` text NOT NULL,
  `ai_summary` text,
  `ai_status` varchar(20) NOT NULL DEFAULT 'NONE',
  `created_at` datetime NOT NULL,
  `updated_at` datetime,
  KEY `idx_0` (`user_id`, `created_at`),
  KEY `idx_1` (`user_id`, `category`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `room_objects` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `user_id` bigint NOT NULL,
  `type` varchar(30) NOT NULL,
  `post_id` bigint,
  `x` int,
  `y` int,
  `acquired_at` datetime NOT NULL,
  KEY `idx_0` (`user_id`, `acquired_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `pinned_posts` (
  `user_id` bigint NOT NULL,
  `slot` tinyint NOT NULL,
  `post_id` bigint NOT NULL,
  PRIMARY KEY (`user_id`, `slot`),
  UNIQUE (`user_id`, `post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `badges` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `code` varchar(50) NOT NULL UNIQUE,
  `name` varchar(100) NOT NULL,
  `description` text,
  `icon_key` varchar(100),
  `criteria` json
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `user_badges` (
  `user_id` bigint NOT NULL,
  `badge_id` bigint NOT NULL,
  `earned_at` datetime NOT NULL,
  `representative_slot` tinyint,
  PRIMARY KEY (`user_id`, `badge_id`),
  UNIQUE (`user_id`, `representative_slot`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `guestbook_entries` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `owner_user_id` bigint NOT NULL,
  `author_user_id` bigint NOT NULL,
  `content` text NOT NULL,
  `created_at` datetime NOT NULL,
  `deleted_at` datetime,
  KEY `idx_0` (`owner_user_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `direct_messages` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `sender_user_id` bigint NOT NULL,
  `recipient_user_id` bigint NOT NULL,
  `content` text NOT NULL,
  `sent_at` datetime NOT NULL,
  `read_at` datetime,
  KEY `idx_0` (`recipient_user_id`, `sent_at`),
  KEY `idx_1` (`sender_user_id`, `sent_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `user_blocks` (
  `blocker_user_id` bigint NOT NULL,
  `blocked_user_id` bigint NOT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`blocker_user_id`, `blocked_user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `content_reports` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `reporter_user_id` bigint NOT NULL,
  `reported_user_id` bigint NOT NULL,
  `guestbook_entry_id` bigint,
  `direct_message_id` bigint,
  `reason` text NOT NULL,
  `review_status` varchar(20) NOT NULL DEFAULT 'PENDING',
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `homepage_likes` (
  `liker_user_id` bigint NOT NULL,
  `owner_user_id` bigint NOT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`liker_user_id`, `owner_user_id`),
  KEY `idx_1` (`owner_user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `post_likes` (
  `user_id` bigint NOT NULL,
  `post_id` bigint NOT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`user_id`, `post_id`),
  KEY `idx_1` (`post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `homepage_visits` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `owner_user_id` bigint NOT NULL,
  `visitor_user_id` bigint,
  `visited_at` datetime NOT NULL,
  KEY `idx_0` (`owner_user_id`, `visited_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `activity_events` (
  `id` bigint PRIMARY KEY AUTO_INCREMENT,
  `user_id` bigint,
  `session_key` varchar(64),
  `event_type` varchar(60) NOT NULL,
  `entity_type` varchar(50),
  `entity_id` varchar(64),
  `metadata` json,
  `occurred_at` datetime NOT NULL,
  KEY `idx_0` (`event_type`, `occurred_at`),
  KEY `idx_1` (`user_id`, `occurred_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `extracurricular_alert_preferences` (
  `user_id` bigint PRIMARY KEY,
  `enabled` boolean NOT NULL DEFAULT false,
  `min_points` decimal(9,2),
  `activity_type` varchar(50),
  `updated_at` datetime
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

ALTER TABLE `course_source_records` ADD CONSTRAINT `fk_01` FOREIGN KEY (`course_code`) REFERENCES `course_catalog`(`course_code`);

ALTER TABLE `course_offerings` ADD CONSTRAINT `fk_02` FOREIGN KEY (`course_code`, `academic_year`, `semester`) REFERENCES `course_source_records`(`course_code`, `academic_year`, `semester`);

ALTER TABLE `curriculum_courses` ADD CONSTRAINT `fk_03` FOREIGN KEY (`academic_unit_id`) REFERENCES `academic_units`(`unit_id`);

ALTER TABLE `curriculum_courses` ADD CONSTRAINT `fk_04` FOREIGN KEY (`catalog_course_code`) REFERENCES `course_catalog`(`course_code`);

ALTER TABLE `course_prerequisites` ADD CONSTRAINT `fk_05` FOREIGN KEY (`course_code`) REFERENCES `course_catalog`(`course_code`);

ALTER TABLE `course_prerequisites` ADD CONSTRAINT `fk_06` FOREIGN KEY (`prerequisite_code`) REFERENCES `course_catalog`(`course_code`);

ALTER TABLE `graduation_requirements` ADD CONSTRAINT `fk_07` FOREIGN KEY (`academic_unit_id`) REFERENCES `academic_units`(`unit_id`);

ALTER TABLE `graduation_requirements` ADD CONSTRAINT `fk_08` FOREIGN KEY (`source_sheet`, `source_row`) REFERENCES `graduation_rules`(`source_sheet`, `source_row`);

ALTER TABLE `student_profiles` ADD CONSTRAINT `fk_09` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);

ALTER TABLE `user_privacy_settings` ADD CONSTRAINT `fk_10` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);

ALTER TABLE `student_profiles` ADD CONSTRAINT `fk_11` FOREIGN KEY (`admission_unit_id`) REFERENCES `academic_units`(`unit_id`);

ALTER TABLE `student_tracks` ADD CONSTRAINT `fk_12` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);

ALTER TABLE `student_tracks` ADD CONSTRAINT `fk_13` FOREIGN KEY (`academic_unit_id`) REFERENCES `academic_units`(`unit_id`);

ALTER TABLE `career_assessments` ADD CONSTRAINT `fk_14` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);

ALTER TABLE `course_completions` ADD CONSTRAINT `fk_15` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);

ALTER TABLE `course_completions` ADD CONSTRAINT `fk_16` FOREIGN KEY (`course_code`) REFERENCES `course_catalog`(`course_code`);

ALTER TABLE `program_completions` ADD CONSTRAINT `fk_17` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);

ALTER TABLE `program_completions` ADD CONSTRAINT `fk_18` FOREIGN KEY (`program_id`) REFERENCES `extracurricular_programs`(`program_id`);

ALTER TABLE `roadmaps` ADD CONSTRAINT `fk_19` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);

ALTER TABLE `roadmap_blocks` ADD CONSTRAINT `fk_20` FOREIGN KEY (`roadmap_id`) REFERENCES `roadmaps`(`id`);

ALTER TABLE `roadmap_blocks` ADD CONSTRAINT `fk_21` FOREIGN KEY (`course_code`) REFERENCES `course_catalog`(`course_code`);

ALTER TABLE `roadmap_blocks` ADD CONSTRAINT `fk_22` FOREIGN KEY (`program_id`) REFERENCES `extracurricular_programs`(`program_id`);

ALTER TABLE `roadmap_blocks` ADD CONSTRAINT `fk_23` FOREIGN KEY (`course_completion_id`) REFERENCES `course_completions`(`id`);

ALTER TABLE `roadmap_blocks` ADD CONSTRAINT `fk_24` FOREIGN KEY (`program_completion_id`) REFERENCES `program_completions`(`id`);

ALTER TABLE `roadmap_forks` ADD CONSTRAINT `fk_25` FOREIGN KEY (`source_roadmap_id`) REFERENCES `roadmaps`(`id`);

ALTER TABLE `roadmap_forks` ADD CONSTRAINT `fk_26` FOREIGN KEY (`target_roadmap_id`) REFERENCES `roadmaps`(`id`);

ALTER TABLE `fork_changes` ADD CONSTRAINT `fk_27` FOREIGN KEY (`fork_id`) REFERENCES `roadmap_forks`(`id`);

ALTER TABLE `posts` ADD CONSTRAINT `fk_28` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);

ALTER TABLE `room_objects` ADD CONSTRAINT `fk_29` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);

ALTER TABLE `room_objects` ADD CONSTRAINT `fk_30` FOREIGN KEY (`post_id`) REFERENCES `posts`(`id`);

ALTER TABLE `pinned_posts` ADD CONSTRAINT `fk_31` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);

ALTER TABLE `pinned_posts` ADD CONSTRAINT `fk_32` FOREIGN KEY (`post_id`) REFERENCES `posts`(`id`);

ALTER TABLE `user_badges` ADD CONSTRAINT `fk_33` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);

ALTER TABLE `user_badges` ADD CONSTRAINT `fk_34` FOREIGN KEY (`badge_id`) REFERENCES `badges`(`id`);

ALTER TABLE `guestbook_entries` ADD CONSTRAINT `fk_35` FOREIGN KEY (`owner_user_id`) REFERENCES `users`(`id`);

ALTER TABLE `guestbook_entries` ADD CONSTRAINT `fk_36` FOREIGN KEY (`author_user_id`) REFERENCES `users`(`id`);

ALTER TABLE `direct_messages` ADD CONSTRAINT `fk_37` FOREIGN KEY (`sender_user_id`) REFERENCES `users`(`id`);

ALTER TABLE `direct_messages` ADD CONSTRAINT `fk_38` FOREIGN KEY (`recipient_user_id`) REFERENCES `users`(`id`);

ALTER TABLE `user_blocks` ADD CONSTRAINT `fk_39` FOREIGN KEY (`blocker_user_id`) REFERENCES `users`(`id`);

ALTER TABLE `user_blocks` ADD CONSTRAINT `fk_40` FOREIGN KEY (`blocked_user_id`) REFERENCES `users`(`id`);

ALTER TABLE `content_reports` ADD CONSTRAINT `fk_41` FOREIGN KEY (`reporter_user_id`) REFERENCES `users`(`id`);

ALTER TABLE `content_reports` ADD CONSTRAINT `fk_42` FOREIGN KEY (`reported_user_id`) REFERENCES `users`(`id`);

ALTER TABLE `content_reports` ADD CONSTRAINT `fk_43` FOREIGN KEY (`guestbook_entry_id`) REFERENCES `guestbook_entries`(`id`);

ALTER TABLE `content_reports` ADD CONSTRAINT `fk_44` FOREIGN KEY (`direct_message_id`) REFERENCES `direct_messages`(`id`);

ALTER TABLE `homepage_likes` ADD CONSTRAINT `fk_45` FOREIGN KEY (`liker_user_id`) REFERENCES `users`(`id`);

ALTER TABLE `homepage_likes` ADD CONSTRAINT `fk_46` FOREIGN KEY (`owner_user_id`) REFERENCES `users`(`id`);

ALTER TABLE `post_likes` ADD CONSTRAINT `fk_47` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);

ALTER TABLE `post_likes` ADD CONSTRAINT `fk_48` FOREIGN KEY (`post_id`) REFERENCES `posts`(`id`);

ALTER TABLE `homepage_visits` ADD CONSTRAINT `fk_49` FOREIGN KEY (`owner_user_id`) REFERENCES `users`(`id`);

ALTER TABLE `homepage_visits` ADD CONSTRAINT `fk_50` FOREIGN KEY (`visitor_user_id`) REFERENCES `users`(`id`);

ALTER TABLE `activity_events` ADD CONSTRAINT `fk_51` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);

ALTER TABLE `extracurricular_alert_preferences` ADD CONSTRAINT `fk_52` FOREIGN KEY (`user_id`) REFERENCES `users`(`id`);
