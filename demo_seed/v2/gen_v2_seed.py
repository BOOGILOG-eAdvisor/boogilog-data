"""v2 시안 새 기능용 가짜 데이터 생성 (boogilog-data #12)

실행: python demo_seed/v2/gen_v2_seed.py
결과: 07_v2_tables_draft.sql (테이블·칸 초안, #10), 08_v2_seed.sql (가짜 데이터)
"""
import json
from pathlib import Path

OUT = Path(__file__).parent
NOW = "2026-12-29 09:00:00"


def q(v):
    if v is None:
        return "NULL"
    if isinstance(v, bool):
        return "TRUE" if v else "FALSE"
    if isinstance(v, (int, float)):
        return str(v)
    return "'" + str(v).replace("\\", "\\\\").replace("'", "''") + "'"


def insert(table, cols, rows):
    body = ",\n".join("  (" + ", ".join(q(v) for v in r) + ")" for r in rows)
    return f"-- {table} ({len(rows)}행)\nINSERT INTO {table} ({', '.join(cols)}) VALUES\n{body};\n"


# ---------------------------------------------------------------- 테이블 초안
DDL = """-- 07_v2_tables_draft.sql
-- v2 시안 새 기능 테이블·칸 초안 (boogilog-data #10 확정 전, 정헌 확인 후 수정 가능)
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
  KEY `idx_c_date` (`starts_on`)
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
  ADD COLUMN `small_group_guard` boolean NOT NULL DEFAULT true COMMENT '소수 조합 자동 보호';

ALTER TABLE `extracurricular_programs`
  ADD COLUMN `delivery_mode` varchar(10) NULL COMMENT 'ONLINE / OFFLINE / MIXED, NULL은 미확인',
  ADD COLUMN `apply_start` date NULL,
  ADD COLUMN `apply_end` date NULL,
  ADD COLUMN `capacity` int NULL COMMENT 'NULL은 무제한',
  ADD COLUMN `applied_count` int NULL;
"""

# ---------------------------------------------------------------- 가짜 데이터
# 시안 이름과 맞추기 (users 1·2·3·4·6·7)
NAMES = {1: "김한성", 2: "이도윤", 3: "최지우", 4: "강태오", 6: "정하린", 7: "윤서아"}

PROFILE = {  # user_id: (gender, holland, intro, bgm_title)
    1: ("F", "IR", "안녕하세요, 김한성입니다\n웹공학·빅데이터 트랙 2학년\n관심: 백엔드, 크롤링\n요즘: Spring Boot 공부 중", "공부할 때 듣는 플레이리스트"),
    2: ("M", "IC", "이도윤 · 백엔드 개발자\n웹공학·빅데이터 23학번\nSpring Boot, MySQL, AWS\n질문함 답변 주 1회", "출근길 플레이리스트"),
    3: ("F", "AE", "최지우 · 프론트엔드 개발자\n웹공학·UX/UI 23학번\nReact, Figma\n공모전 팀원 구해요", "작업할 때 듣는 노래"),
    4: ("M", "IR", "강태오 · AI 엔지니어\nAI응용 23학번\nPyTorch, OpenCV\n캡스톤: 시각지능 서비스", None),
    5: ("M", "RC", "융합보안 23학번\n정보보안기사 준비 중", None),
    6: ("F", "RI", "정하린 · 모바일 개발자\n웹공학·모바일 24학번\nKotlin, React Native", "코딩 BGM"),
    7: ("F", "AR", "윤서아\n컴퓨터공학부 1학년\n게임이랑 그림 좋아해요", None),
    8: ("F", "AS", "발레전공 23학번\n정기공연 준비 중", None),
    9: ("F", "SA", "한국어교육 23학번\n교육실습 완료", None),
    10: ("M", "EC", "경제금융투자 23학번\n리서치 경진대회 참가", None),
    11: ("M", "SE", "법&정책 24학번\n정책 공모전 도전 중", None),
    12: ("F", "AE", "패션디자인 23학번\n졸업 컬렉션 준비", None),
    13: ("M", "AR", "게임그래픽디자인 24학번\n캐릭터 콘셉트아트", None),
    14: ("F", "AS", "문학문화콘텐츠 23학번\n지역문화 캡스톤", None),
    15: ("M", "ES", "외식경영 23학번\n메뉴 개발·창업", None),
    16: ("M", "AE", "영상 24학번\n촬영·편집", None),
}

# (owner, author, anonymous, content, answer, created, answered)
QUESTIONS = [
    (1, 7, True, "빅데이터 트랙 2학년 때 뭐부터 들었어?", None, "2026-12-27 21:10:00", None),
    (1, 7, False, "학식 알림 서비스 크롤링 어떻게 했어요?", None, "2026-12-24 19:40:00", None),
    (1, 6, True, "코딩특강 난이도 어땠어?", "기초 알고리즘이라 1학년도 들을 만해요.", "2026-12-02 13:00:00", "2026-12-03 10:20:00"),
    (2, 6, True, "3학년 1학기에 웹프레임워크1이랑 빅데이터프로그래밍 같이 들어도 괜찮을까요?",
     "같이 들었어요. 과제가 둘 다 프로젝트형이라 중간고사 주간만 조심하면 돼요.", "2026-12-20 22:00:00", "2026-12-21 09:30:00"),
    (2, 1, False, "현장실습은 언제 신청하셨어요?",
     "3학년 겨울방학이요. 공고는 11월에 올라와서 그때 이력서 미리 준비했어요.", "2026-12-14 18:00:00", "2026-12-24 08:50:00"),
    (2, 7, True, "캡스톤 팀은 어떻게 구하셨어요?",
     "트랙 게시판에서 구했어요. 웹·빅데이터 조합이 생각보다 적어서 금방 모였어요.", "2026-12-11 20:00:00", "2026-12-12 11:00:00"),
    (3, 1, False, "React 처음 공부할 때 어떤 강의 들었어요?",
     "웹프레임워크1 수업이랑 공식 문서 튜토리얼로 시작했어요.", "2026-12-18 17:00:00", "2026-12-19 10:00:00"),
    (3, 7, True, "UX/UI 융합전공 신청 어렵나요?", None, "2026-12-26 15:00:00", None),
    (4, 1, False, "컴퓨터비전 과목 수학 많이 필요해요?",
     "선형대수 기초 정도면 돼요. 과제는 OpenCV 코드 위주예요.", "2026-12-15 14:00:00", "2026-12-16 09:00:00"),
    (6, 1, True, "선배 로드맵 Fork하면 바로 내 로드맵에 들어가요?", None, "2026-12-28 23:10:00", None),
    (13, 7, False, "게임그래픽 트랙은 그림 포트폴리오 꼭 있어야 해요?",
     "없어도 들어올 수 있어요. 1학년 기초 드로잉 수업부터 차근차근 하면 돼요.", "2026-12-16 16:00:00", "2026-12-17 12:00:00"),
]

# (user, kind, content, link, read, created)
NOTIS = [
    (1, "PROGRAM", "겨울 AI Vibe Coding 특강 마감 D-3", "https://hsportal.hansung.ac.kr", False, "2026-12-29 08:50:00"),
    (1, "QUESTION", "\"빅데이터 트랙 2학년 때 뭐부터 들었어?\"", "/v2/home", False, "2026-12-29 08:00:00"),
    (1, "GOAL", "SQLD 합격 D-69 · 진도 70%", "/v2/home", False, "2026-12-29 07:00:00"),
    (1, "CALENDAR", "2026-2 성적 공개 D-7", "/v2/record", True, "2026-12-28 09:00:00"),
    (1, "LIKE", "학식 메뉴 알림 웹 프로젝트 ♥ 21", "/v2/posts", True, "2026-12-28 20:00:00"),
    (1, "CALENDAR", "교차신청 마감 02.12", "/v2/roadmap", True, "2026-12-27 09:00:00"),
    (1, "QUESTION", "이도윤 선배 답변 도착", "/v2/home/senior", True, "2026-12-24 08:50:00"),
    (2, "QUESTION", "새 질문 1개", "/v2/home", True, "2026-12-20 22:00:00"),
    (3, "QUESTION", "새 질문 1개", "/v2/home", False, "2026-12-26 15:00:00"),
    (6, "QUESTION", "새 질문 1개", "/v2/home", False, "2026-12-28 23:10:00"),
    (7, "CALENDAR", "2026-2 성적 공개 D-7", "/v2/record", False, "2026-12-29 09:00:00"),
    (7, "QUESTION", "최지우 선배 답변 기다리는 중", "/v2/explore", True, "2026-12-27 09:00:00"),
]

# (user, title, due, progress)
GOALS = [
    (1, "SQLD 합격", "2027-03-08", 70),
    (1, "2027-1 학점 3.8", "2027-06-20", 40),
    (1, "비교과 400P", "2027-08-31", 50),
    (2, "백엔드 인턴 지원", "2027-03-31", 60),
    (2, "정보처리기사 실기", "2027-04-25", 30),
    (3, "공모전 1개 수상", "2027-06-30", 20),
    (6, "앱 출시", "2027-02-28", 80),
    (7, "트랙 정하기", "2027-02-12", 30),
]

# (title, start, end, kind, link, note)
CAL = [
    ("2026-2 성적 공개", "2027-01-05", None, "GRADE", "/v2/record", "시연용, 학교 공지 확인 전"),
    ("2026-2 성적 정정 마감", "2027-01-08", None, "GRADE", "/v2/record", "시연용, 학교 공지 확인 전"),
    ("2027-1 장바구니 신청", "2027-01-22", None, "REGISTER", "/v2/roadmap", "시연용, 학교 공지 확인 전"),
    ("2027-1 수강신청", "2027-02-05", None, "REGISTER", "/v2/courses", "시연용, 학교 공지 확인 전"),
    ("트랙 교차신청 마감", "2027-02-12", None, "TRACK", "/v2/track", "시연용, 학교 공지 확인 전"),
    ("2027-1 수강 정정", "2027-02-23", None, "REGISTER", "/v2/courses", "시연용, 학교 공지 확인 전"),
    ("겨울 AI Vibe Coding 특강 모집", "2027-01-02", "2027-01-09", "PROGRAM", "/v2/programs", "시연용"),
]

# 비교과: 시안 화면에 나오는 것 (id, mode, apply_start, apply_end, capacity, applied)
PROG = [
    ("EX0050", "ONLINE", "2027-01-02", "2027-01-09", 40, 28),
    ("EX0052", "ONLINE", "2027-01-05", "2027-01-12", 40, 12),
    ("EX0140", "MIXED", "2027-01-06", "2027-01-20", 30, 9),
    ("EX0175", "OFFLINE", "2027-01-10", "2027-01-24", 20, 4),
    ("EX0188", "OFFLINE", "2027-02-23", "2027-03-06", 60, 0),
    ("EX0187", "OFFLINE", "2027-02-23", "2027-03-06", 50, 0),
    ("EX0148", "ONLINE", "2027-03-03", "2027-03-13", 30, 0),
    ("EX0152", "OFFLINE", "2027-03-09", "2027-03-20", 40, 0),
]
# 5P 영상 프로그램 (OT 자료의 온라인 영상 시청형, 시연용 새 행)
NEW_PROG = [
    ("F001", "2026-겨울 온라인 학습법 특강 (영상 시청)", "학습역량강화", "특강·워크숍", "겨울방학", "5",
     "시연용 가상 프로그램", None, "시연용", "ONLINE", "2027-01-02", "2027-01-31", None, 132),
    ("F002", "2026-겨울 진로 탐색 특강 (영상 시청)", "진로·취업", "특강·워크숍", "겨울방학", "5",
     "시연용 가상 프로그램", None, "시연용", "ONLINE", "2027-01-05", "2027-01-31", None, 88),
]

# HS진로개발진단 (T점수), 시연용
DIAG = [  # user, term, assessed_at, scores
    (1, "2026-1", "2026-04-10 10:00:00", {"진로탐색": 48, "진로결정": 51, "진로준비": 47, "자기이해": 52}),
    (1, "2026-2", "2026-10-15 10:00:00", {"진로탐색": 42, "진로결정": 50, "진로준비": 49, "자기이해": 53}),
    (7, "2026-1", "2026-04-12 10:00:00", {"진로탐색": 45, "진로결정": 40, "진로준비": 41, "자기이해": 47}),
    (7, "2026-2", "2026-10-16 10:00:00", {"진로탐색": 47, "진로결정": 42, "진로준비": 43, "자기이해": 48}),
    (2, "2026-2", "2026-10-14 10:00:00", {"진로탐색": 58, "진로결정": 61, "진로준비": 60, "자기이해": 57}),
]

def seed():
    out = ["-- 08_v2_seed.sql",
           "-- v2 시안 새 기능용 가짜 데이터 (boogilog-data #12). 07_v2_tables_draft.sql 다음에 실행",
           "-- 모두 시연용 가상 데이터. 학사일정 날짜는 학교 공지 확인 전 값",
           "SET NAMES utf8mb4;", "START TRANSACTION;", ""]

    out.append("-- 관리자 계정 (비밀번호 demo1234, 관리자 화면 /v2/admin)")
    out.append("INSERT INTO users (id, email, password_hash, display_name, role, synthetic, created_at, updated_at) VALUES "
               "(100, 'admin@example.com', '$2b$10$8IndLJ1UX2bz/guTzkgSLegl.2O8V2N5Yjh7GuBmIcINFcS4ojq1u', '센터 관리자', 'ADMIN', TRUE, "
               f"{q(NOW)}, {q(NOW)});")
    out.append("")
    out.append("-- 시안 이름 맞추기")
    for uid, n in NAMES.items():
        out.append(f"UPDATE users SET display_name = {q(n)}, updated_at = {q(NOW)} WHERE id = {uid};")
    out.append("")

    out.append("-- 프로필: 성별(캐릭터), 소개, BGM, 흥미유형")
    for uid, (g, h, intro, bgm) in PROFILE.items():
        out.append(f"UPDATE student_profiles SET gender = {q(g)}, holland_code = {q(h)}, intro = {q(intro)}, "
                   f"bgm_title = {q(bgm)}, updated_at = {q(NOW)} WHERE user_id = {uid};")
    out.append("")

    out.append("-- 공개 설정 (1번은 시안 설정 화면 기본값)")
    pv1 = {"student_number": "TRACK", "track": "ALL", "roadmap": "ALL", "grade": "ME",
           "program_points": "TRACK", "goal": "ALL", "post": "ALL"}
    out.append(f"UPDATE user_privacy_settings SET display_name_mode = 'REAL', field_visibility = {q(json.dumps(pv1, ensure_ascii=False))}, "
               f"small_group_guard = TRUE, updated_at = {q(NOW)} WHERE user_id = 1;")
    out.append(f"UPDATE user_privacy_settings SET display_name_mode = 'NICK' WHERE user_id IN (5, 9, 11);")
    out.append("")

    out.append(insert("questions", ["id", "owner_user_id", "author_user_id", "anonymous", "content", "answer", "answered_at", "hidden", "created_at"],
                      [(i + 1, o, a, an, c, ans, at, False, cr) for i, (o, a, an, c, ans, cr, at) in enumerate(QUESTIONS)]))
    out.append(insert("notifications", ["id", "user_id", "kind", "content", "link", "read_at", "created_at"],
                      [(i + 1, u, k, c, l, (cr if r else None), cr) for i, (u, k, c, l, r, cr) in enumerate(NOTIS)]))
    out.append(insert("goals", ["id", "user_id", "title", "due_date", "progress", "created_at", "updated_at"],
                      [(i + 1, u, t, d, p, "2026-12-01 12:00:00", NOW) for i, (u, t, d, p) in enumerate(GOALS)]))
    out.append(insert("academic_calendar", ["id", "title", "starts_on", "ends_on", "kind", "link", "note"],
                      [(i + 1,) + c for i, c in enumerate(CAL)]))

    out.append("-- 비교과: 이름에 '온라인'이 있으면 ONLINE, 나머지는 미확인(NULL)")
    out.append("UPDATE extracurricular_programs SET delivery_mode = 'ONLINE' WHERE program_name LIKE '%온라인%';")
    out.append("-- 시안 화면에 나오는 비교과 (모집 기간·정원은 시연용)")
    for pid, m, s, e, cap, ap in PROG:
        out.append(f"UPDATE extracurricular_programs SET delivery_mode = {q(m)}, apply_start = {q(s)}, apply_end = {q(e)}, "
                   f"capacity = {q(cap)}, applied_count = {q(ap)} WHERE program_id = {q(pid)};")
    out.append("")
    out.append(insert("extracurricular_programs",
                      ["program_id", "program_name", "support_area", "activity_type", "operating_period", "points_guide",
                       "notes", "pdf_page", "recruitment_status", "delivery_mode", "apply_start", "apply_end", "capacity", "applied_count"],
                      NEW_PROG))

    rows = []
    for i, (u, term, at, sc) in enumerate(DIAG):
        summ = " · ".join(f"{k} {v}" for k, v in sc.items())
        rows.append((u, "한성대 학생성공센터", f"HS진로개발진단 {term}", summ,
                     json.dumps({"term": term, "t_scores": sc}, ensure_ascii=False), at, at))
    hol = {1: "IR", 2: "IC", 3: "AE", 7: "AR"}
    for u, h in hol.items():
        rows.append((u, "고용24", "직업선호도검사 L형", f"흥미유형 {h}",
                     json.dumps({"holland_code": h}, ensure_ascii=False), "2026-11-20 15:00:00", "2026-11-20 15:00:00"))
    out.append(insert("career_assessments", ["user_id", "provider", "assessment_type", "result_summary", "assessment_data", "assessed_at", "created_at"], rows))

    out.append("COMMIT;")
    return "\n".join(out) + "\n"


VERIFY = """-- 09_v2_verify.sql  (07, 08 실행 후 확인용)
SELECT 'questions' t, COUNT(*) n FROM questions
UNION ALL SELECT 'questions 답변 전', COUNT(*) FROM questions WHERE answer IS NULL
UNION ALL SELECT 'notifications', COUNT(*) FROM notifications
UNION ALL SELECT 'notifications 1번 안 읽음', COUNT(*) FROM notifications WHERE user_id = 1 AND read_at IS NULL
UNION ALL SELECT 'goals', COUNT(*) FROM goals
UNION ALL SELECT 'academic_calendar', COUNT(*) FROM academic_calendar
UNION ALL SELECT '비교과 방식 있음', COUNT(*) FROM extracurricular_programs WHERE delivery_mode IS NOT NULL
UNION ALL SELECT '비교과 전체', COUNT(*) FROM extracurricular_programs
UNION ALL SELECT '흥미유형 있음', COUNT(*) FROM student_profiles WHERE holland_code IS NOT NULL
UNION ALL SELECT '관리자 계정', COUNT(*) FROM users WHERE role = 'ADMIN'
UNION ALL SELECT 'HS진로개발진단', COUNT(*) FROM career_assessments WHERE assessment_type LIKE 'HS진로개발진단%';
"""

if __name__ == "__main__":
    (OUT / "07_v2_tables_draft.sql").write_text(DDL, encoding="utf-8")
    (OUT / "08_v2_seed.sql").write_text(seed(), encoding="utf-8")
    (OUT / "09_v2_verify.sql").write_text(VERIFY, encoding="utf-8")
    print("ok")
