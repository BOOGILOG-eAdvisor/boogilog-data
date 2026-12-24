-- 05_hompy_columns.sql
-- 윤경 api PR #19(게시글 공개 범위·선택 입력 칸)에 맞춰 posts 테이블에 칸 5개 추가.
-- 이걸 안 하면 mysql 프로필(ddl-auto: validate)에서 서버가 안 켜짐.
-- 01_schema.sql → 02 → 04 다음에 한 번만 실행.

ALTER TABLE `posts`
  ADD COLUMN `achieved`   boolean      NOT NULL DEFAULT false   COMMENT '수상·합격 여부 (true일 때만 트로피·합격 배지)' AFTER `content`,
  ADD COLUMN `visibility` varchar(10)  NOT NULL DEFAULT 'PUBLIC' COMMENT 'PUBLIC / PRIVATE (PRIVATE는 글쓴이만 조회)' AFTER `achieved`,
  ADD COLUMN `my_role`    varchar(100) NULL                     COMMENT '선택: 내 역할' AFTER `visibility`,
  ADD COLUMN `result_url` varchar(500) NULL                     COMMENT '선택: 결과물 링크' AFTER `my_role`,
  ADD COLUMN `learned`    text         NULL                     COMMENT '선택: 배운 점' AFTER `result_url`;
