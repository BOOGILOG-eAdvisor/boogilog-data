-- 08_v2_seed.sql
-- v2 시안 새 기능용 가짜 데이터 (boogilog-data #12). 07_v2_tables_draft.sql 다음에 실행
-- 모두 시연용 가상 데이터. 학사일정 날짜는 학교 공지 확인 전 값
SET NAMES utf8mb4;
START TRANSACTION;

-- 관리자 계정 (비밀번호 demo1234, 관리자 화면 /v2/admin)
INSERT INTO users (id, email, password_hash, display_name, role, synthetic, created_at, updated_at) VALUES (100, 'admin@example.com', '$2b$10$8IndLJ1UX2bz/guTzkgSLegl.2O8V2N5Yjh7GuBmIcINFcS4ojq1u', '센터 관리자', 'ADMIN', TRUE, '2026-12-29 09:00:00', '2026-12-29 09:00:00');

-- 시안 이름 맞추기
UPDATE users SET display_name = '김한성', updated_at = '2026-12-29 09:00:00' WHERE id = 1;
UPDATE users SET display_name = '이도윤', updated_at = '2026-12-29 09:00:00' WHERE id = 2;
UPDATE users SET display_name = '최지우', updated_at = '2026-12-29 09:00:00' WHERE id = 3;
UPDATE users SET display_name = '강태오', updated_at = '2026-12-29 09:00:00' WHERE id = 4;
UPDATE users SET display_name = '정하린', updated_at = '2026-12-29 09:00:00' WHERE id = 6;
UPDATE users SET display_name = '윤서아', updated_at = '2026-12-29 09:00:00' WHERE id = 7;

-- 프로필: 성별(캐릭터), 소개, BGM, 흥미유형
UPDATE student_profiles SET gender = 'F', holland_code = 'IR', intro = '안녕하세요, 김한성입니다
웹공학·빅데이터 트랙 2학년
관심: 백엔드, 크롤링
요즘: Spring Boot 공부 중', bgm_title = '공부할 때 듣는 플레이리스트', updated_at = '2026-12-29 09:00:00' WHERE user_id = 1;
UPDATE student_profiles SET gender = 'M', holland_code = 'IC', intro = '이도윤 · 백엔드 개발자
웹공학·빅데이터 23학번
Spring Boot, MySQL, AWS
질문함 답변 주 1회', bgm_title = '출근길 플레이리스트', updated_at = '2026-12-29 09:00:00' WHERE user_id = 2;
UPDATE student_profiles SET gender = 'F', holland_code = 'AE', intro = '최지우 · 프론트엔드 개발자
웹공학·UX/UI 23학번
React, Figma
공모전 팀원 구해요', bgm_title = '작업할 때 듣는 노래', updated_at = '2026-12-29 09:00:00' WHERE user_id = 3;
UPDATE student_profiles SET gender = 'M', holland_code = 'IR', intro = '강태오 · AI 엔지니어
AI응용 23학번
PyTorch, OpenCV
캡스톤: 시각지능 서비스', bgm_title = NULL, updated_at = '2026-12-29 09:00:00' WHERE user_id = 4;
UPDATE student_profiles SET gender = 'M', holland_code = 'RC', intro = '융합보안 23학번
정보보안기사 준비 중', bgm_title = NULL, updated_at = '2026-12-29 09:00:00' WHERE user_id = 5;
UPDATE student_profiles SET gender = 'F', holland_code = 'RI', intro = '정하린 · 모바일 개발자
웹공학·모바일 24학번
Kotlin, React Native', bgm_title = '코딩 BGM', updated_at = '2026-12-29 09:00:00' WHERE user_id = 6;
UPDATE student_profiles SET gender = 'F', holland_code = 'AR', intro = '윤서아
컴퓨터공학부 1학년
게임이랑 그림 좋아해요', bgm_title = NULL, updated_at = '2026-12-29 09:00:00' WHERE user_id = 7;
UPDATE student_profiles SET gender = 'F', holland_code = 'AS', intro = '발레전공 23학번
정기공연 준비 중', bgm_title = NULL, updated_at = '2026-12-29 09:00:00' WHERE user_id = 8;
UPDATE student_profiles SET gender = 'F', holland_code = 'SA', intro = '한국어교육 23학번
교육실습 완료', bgm_title = NULL, updated_at = '2026-12-29 09:00:00' WHERE user_id = 9;
UPDATE student_profiles SET gender = 'M', holland_code = 'EC', intro = '경제금융투자 23학번
리서치 경진대회 참가', bgm_title = NULL, updated_at = '2026-12-29 09:00:00' WHERE user_id = 10;
UPDATE student_profiles SET gender = 'M', holland_code = 'SE', intro = '법&정책 24학번
정책 공모전 도전 중', bgm_title = NULL, updated_at = '2026-12-29 09:00:00' WHERE user_id = 11;
UPDATE student_profiles SET gender = 'F', holland_code = 'AE', intro = '패션디자인 23학번
졸업 컬렉션 준비', bgm_title = NULL, updated_at = '2026-12-29 09:00:00' WHERE user_id = 12;
UPDATE student_profiles SET gender = 'M', holland_code = 'AR', intro = '게임그래픽디자인 24학번
캐릭터 콘셉트아트', bgm_title = NULL, updated_at = '2026-12-29 09:00:00' WHERE user_id = 13;
UPDATE student_profiles SET gender = 'F', holland_code = 'AS', intro = '문학문화콘텐츠 23학번
지역문화 캡스톤', bgm_title = NULL, updated_at = '2026-12-29 09:00:00' WHERE user_id = 14;
UPDATE student_profiles SET gender = 'M', holland_code = 'ES', intro = '외식경영 23학번
메뉴 개발·창업', bgm_title = NULL, updated_at = '2026-12-29 09:00:00' WHERE user_id = 15;
UPDATE student_profiles SET gender = 'M', holland_code = 'AE', intro = '영상 24학번
촬영·편집', bgm_title = NULL, updated_at = '2026-12-29 09:00:00' WHERE user_id = 16;

-- 공개 설정 (1번은 시안 설정 화면 기본값)
UPDATE user_privacy_settings SET display_name_mode = 'REAL', field_visibility = '{"student_number": "TRACK", "track": "ALL", "roadmap": "ALL", "grade": "ME", "program_points": "TRACK", "goal": "ALL", "post": "ALL"}', small_group_guard = TRUE, updated_at = '2026-12-29 09:00:00' WHERE user_id = 1;
UPDATE user_privacy_settings SET display_name_mode = 'NICK' WHERE user_id IN (5, 9, 11);

-- questions (11행)
INSERT INTO questions (id, owner_user_id, author_user_id, anonymous, content, answer, answered_at, hidden, created_at) VALUES
  (1, 1, 7, TRUE, '빅데이터 트랙 2학년 때 뭐부터 들었어?', NULL, NULL, FALSE, '2026-12-27 21:10:00'),
  (2, 1, 7, FALSE, '학식 알림 서비스 크롤링 어떻게 했어요?', NULL, NULL, FALSE, '2026-12-24 19:40:00'),
  (3, 1, 6, TRUE, '코딩특강 난이도 어땠어?', '기초 알고리즘이라 1학년도 들을 만해요.', '2026-12-03 10:20:00', FALSE, '2026-12-02 13:00:00'),
  (4, 2, 6, TRUE, '3학년 1학기에 웹프레임워크1이랑 빅데이터프로그래밍 같이 들어도 괜찮을까요?', '같이 들었어요. 과제가 둘 다 프로젝트형이라 중간고사 주간만 조심하면 돼요.', '2026-12-21 09:30:00', FALSE, '2026-12-20 22:00:00'),
  (5, 2, 1, FALSE, '현장실습은 언제 신청하셨어요?', '3학년 겨울방학이요. 공고는 11월에 올라와서 그때 이력서 미리 준비했어요.', '2026-12-24 08:50:00', FALSE, '2026-12-14 18:00:00'),
  (6, 2, 7, TRUE, '캡스톤 팀은 어떻게 구하셨어요?', '트랙 게시판에서 구했어요. 웹·빅데이터 조합이 생각보다 적어서 금방 모였어요.', '2026-12-12 11:00:00', FALSE, '2026-12-11 20:00:00'),
  (7, 3, 1, FALSE, 'React 처음 공부할 때 어떤 강의 들었어요?', '웹프레임워크1 수업이랑 공식 문서 튜토리얼로 시작했어요.', '2026-12-19 10:00:00', FALSE, '2026-12-18 17:00:00'),
  (8, 3, 7, TRUE, 'UX/UI 융합전공 신청 어렵나요?', NULL, NULL, FALSE, '2026-12-26 15:00:00'),
  (9, 4, 1, FALSE, '컴퓨터비전 과목 수학 많이 필요해요?', '선형대수 기초 정도면 돼요. 과제는 OpenCV 코드 위주예요.', '2026-12-16 09:00:00', FALSE, '2026-12-15 14:00:00'),
  (10, 6, 1, TRUE, '선배 로드맵 Fork하면 바로 내 로드맵에 들어가요?', NULL, NULL, FALSE, '2026-12-28 23:10:00'),
  (11, 13, 7, FALSE, '게임그래픽 트랙은 그림 포트폴리오 꼭 있어야 해요?', '없어도 들어올 수 있어요. 1학년 기초 드로잉 수업부터 차근차근 하면 돼요.', '2026-12-17 12:00:00', FALSE, '2026-12-16 16:00:00');

-- notifications (12행)
INSERT INTO notifications (id, user_id, kind, content, link, read_at, created_at) VALUES
  (1, 1, 'PROGRAM', '겨울 AI Vibe Coding 특강 마감 D-3', 'https://hsportal.hansung.ac.kr', NULL, '2026-12-29 08:50:00'),
  (2, 1, 'QUESTION', '"빅데이터 트랙 2학년 때 뭐부터 들었어?"', '/v2/home', NULL, '2026-12-29 08:00:00'),
  (3, 1, 'GOAL', 'SQLD 합격 D-69 · 진도 70%', '/v2/home', NULL, '2026-12-29 07:00:00'),
  (4, 1, 'CALENDAR', '2026-2 성적 공개 D-7', '/v2/record', '2026-12-28 09:00:00', '2026-12-28 09:00:00'),
  (5, 1, 'LIKE', '학식 메뉴 알림 웹 프로젝트 ♥ 21', '/v2/posts', '2026-12-28 20:00:00', '2026-12-28 20:00:00'),
  (6, 1, 'CALENDAR', '교차신청 마감 02.12', '/v2/roadmap', '2026-12-27 09:00:00', '2026-12-27 09:00:00'),
  (7, 1, 'QUESTION', '이도윤 선배 답변 도착', '/v2/home/senior', '2026-12-24 08:50:00', '2026-12-24 08:50:00'),
  (8, 2, 'QUESTION', '새 질문 1개', '/v2/home', '2026-12-20 22:00:00', '2026-12-20 22:00:00'),
  (9, 3, 'QUESTION', '새 질문 1개', '/v2/home', NULL, '2026-12-26 15:00:00'),
  (10, 6, 'QUESTION', '새 질문 1개', '/v2/home', NULL, '2026-12-28 23:10:00'),
  (11, 7, 'CALENDAR', '2026-2 성적 공개 D-7', '/v2/record', NULL, '2026-12-29 09:00:00'),
  (12, 7, 'QUESTION', '최지우 선배 답변 기다리는 중', '/v2/explore', '2026-12-27 09:00:00', '2026-12-27 09:00:00');

-- goals (8행)
INSERT INTO goals (id, user_id, title, due_date, progress, created_at, updated_at) VALUES
  (1, 1, 'SQLD 합격', '2027-03-08', 70, '2026-12-01 12:00:00', '2026-12-29 09:00:00'),
  (2, 1, '2027-1 학점 3.8', '2027-06-20', 40, '2026-12-01 12:00:00', '2026-12-29 09:00:00'),
  (3, 1, '비교과 400P', '2027-08-31', 50, '2026-12-01 12:00:00', '2026-12-29 09:00:00'),
  (4, 2, '백엔드 인턴 지원', '2027-03-31', 60, '2026-12-01 12:00:00', '2026-12-29 09:00:00'),
  (5, 2, '정보처리기사 실기', '2027-04-25', 30, '2026-12-01 12:00:00', '2026-12-29 09:00:00'),
  (6, 3, '공모전 1개 수상', '2027-06-30', 20, '2026-12-01 12:00:00', '2026-12-29 09:00:00'),
  (7, 6, '앱 출시', '2027-02-28', 80, '2026-12-01 12:00:00', '2026-12-29 09:00:00'),
  (8, 7, '트랙 정하기', '2027-02-12', 30, '2026-12-01 12:00:00', '2026-12-29 09:00:00');

-- academic_calendar (7행)
INSERT INTO academic_calendar (id, title, starts_on, ends_on, kind, link, note) VALUES
  (1, '2026-2 성적 공개', '2027-01-05', NULL, 'GRADE', '/v2/record', '시연용, 학교 공지 확인 전'),
  (2, '2026-2 성적 정정 마감', '2027-01-08', NULL, 'GRADE', '/v2/record', '시연용, 학교 공지 확인 전'),
  (3, '2027-1 장바구니 신청', '2027-01-22', NULL, 'REGISTER', '/v2/roadmap', '시연용, 학교 공지 확인 전'),
  (4, '2027-1 수강신청', '2027-02-05', NULL, 'REGISTER', '/v2/courses', '시연용, 학교 공지 확인 전'),
  (5, '트랙 교차신청 마감', '2027-02-12', NULL, 'TRACK', '/v2/track', '시연용, 학교 공지 확인 전'),
  (6, '2027-1 수강 정정', '2027-02-23', NULL, 'REGISTER', '/v2/courses', '시연용, 학교 공지 확인 전'),
  (7, '겨울 AI Vibe Coding 특강 모집', '2027-01-02', '2027-01-09', 'PROGRAM', '/v2/programs', '시연용');

-- 비교과: 이름에 '온라인'이 있으면 ONLINE, 나머지는 미확인(NULL)
UPDATE extracurricular_programs SET delivery_mode = 'ONLINE' WHERE program_name LIKE '%온라인%';
-- 시안 화면에 나오는 비교과 (모집 기간·정원은 시연용)
UPDATE extracurricular_programs SET delivery_mode = 'ONLINE', apply_start = '2027-01-02', apply_end = '2027-01-09', capacity = 40, applied_count = 28 WHERE program_id = 'EX0050';
UPDATE extracurricular_programs SET delivery_mode = 'ONLINE', apply_start = '2027-01-05', apply_end = '2027-01-12', capacity = 40, applied_count = 12 WHERE program_id = 'EX0052';
UPDATE extracurricular_programs SET delivery_mode = 'MIXED', apply_start = '2027-01-06', apply_end = '2027-01-20', capacity = 30, applied_count = 9 WHERE program_id = 'EX0140';
UPDATE extracurricular_programs SET delivery_mode = 'OFFLINE', apply_start = '2027-01-10', apply_end = '2027-01-24', capacity = 20, applied_count = 4 WHERE program_id = 'EX0175';
UPDATE extracurricular_programs SET delivery_mode = 'OFFLINE', apply_start = '2027-02-23', apply_end = '2027-03-06', capacity = 60, applied_count = 0 WHERE program_id = 'EX0188';
UPDATE extracurricular_programs SET delivery_mode = 'OFFLINE', apply_start = '2027-02-23', apply_end = '2027-03-06', capacity = 50, applied_count = 0 WHERE program_id = 'EX0187';
UPDATE extracurricular_programs SET delivery_mode = 'ONLINE', apply_start = '2027-03-03', apply_end = '2027-03-13', capacity = 30, applied_count = 0 WHERE program_id = 'EX0148';
UPDATE extracurricular_programs SET delivery_mode = 'OFFLINE', apply_start = '2027-03-09', apply_end = '2027-03-20', capacity = 40, applied_count = 0 WHERE program_id = 'EX0152';

-- extracurricular_programs (2행)
INSERT INTO extracurricular_programs (program_id, program_name, support_area, activity_type, operating_period, points_guide, notes, pdf_page, recruitment_status, delivery_mode, apply_start, apply_end, capacity, applied_count) VALUES
  ('F001', '2026-겨울 온라인 학습법 특강 (영상 시청)', '학습역량강화', '특강·워크숍', '겨울방학', '5', '시연용 가상 프로그램', NULL, '시연용', 'ONLINE', '2027-01-02', '2027-01-31', NULL, 132),
  ('F002', '2026-겨울 진로 탐색 특강 (영상 시청)', '진로·취업', '특강·워크숍', '겨울방학', '5', '시연용 가상 프로그램', NULL, '시연용', 'ONLINE', '2027-01-05', '2027-01-31', NULL, 88);

-- career_assessments (9행)
INSERT INTO career_assessments (user_id, provider, assessment_type, result_summary, assessment_data, assessed_at, created_at) VALUES
  (1, '한성대 학생성공센터', 'HS진로개발진단 2026-1', '진로탐색 48 · 진로결정 51 · 진로준비 47 · 자기이해 52', '{"term": "2026-1", "t_scores": {"진로탐색": 48, "진로결정": 51, "진로준비": 47, "자기이해": 52}}', '2026-04-10 10:00:00', '2026-04-10 10:00:00'),
  (1, '한성대 학생성공센터', 'HS진로개발진단 2026-2', '진로탐색 42 · 진로결정 50 · 진로준비 49 · 자기이해 53', '{"term": "2026-2", "t_scores": {"진로탐색": 42, "진로결정": 50, "진로준비": 49, "자기이해": 53}}', '2026-10-15 10:00:00', '2026-10-15 10:00:00'),
  (7, '한성대 학생성공센터', 'HS진로개발진단 2026-1', '진로탐색 45 · 진로결정 40 · 진로준비 41 · 자기이해 47', '{"term": "2026-1", "t_scores": {"진로탐색": 45, "진로결정": 40, "진로준비": 41, "자기이해": 47}}', '2026-04-12 10:00:00', '2026-04-12 10:00:00'),
  (7, '한성대 학생성공센터', 'HS진로개발진단 2026-2', '진로탐색 47 · 진로결정 42 · 진로준비 43 · 자기이해 48', '{"term": "2026-2", "t_scores": {"진로탐색": 47, "진로결정": 42, "진로준비": 43, "자기이해": 48}}', '2026-10-16 10:00:00', '2026-10-16 10:00:00'),
  (2, '한성대 학생성공센터', 'HS진로개발진단 2026-2', '진로탐색 58 · 진로결정 61 · 진로준비 60 · 자기이해 57', '{"term": "2026-2", "t_scores": {"진로탐색": 58, "진로결정": 61, "진로준비": 60, "자기이해": 57}}', '2026-10-14 10:00:00', '2026-10-14 10:00:00'),
  (1, '고용24', '직업선호도검사 L형', '흥미유형 IR', '{"holland_code": "IR"}', '2026-11-20 15:00:00', '2026-11-20 15:00:00'),
  (2, '고용24', '직업선호도검사 L형', '흥미유형 IC', '{"holland_code": "IC"}', '2026-11-20 15:00:00', '2026-11-20 15:00:00'),
  (3, '고용24', '직업선호도검사 L형', '흥미유형 AE', '{"holland_code": "AE"}', '2026-11-20 15:00:00', '2026-11-20 15:00:00'),
  (7, '고용24', '직업선호도검사 L형', '흥미유형 AR', '{"holland_code": "AR"}', '2026-11-20 15:00:00', '2026-11-20 15:00:00');

COMMIT;
