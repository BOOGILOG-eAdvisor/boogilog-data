-- 09_v2_verify.sql  (07, 08 실행 후 확인용)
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
