-- Run in the NEW schema after 01,02,demo,04,05. Read-only checks.
SELECT COUNT(*) AS offerings_2026 FROM course_offerings WHERE academic_year=2026;
SELECT COUNT(*) AS uxui_rows FROM curriculum_courses WHERE academic_unit_id='T031';
SELECT COUNT(*) AS graduation_requirement_rows FROM graduation_requirements;
SELECT course_code, academic_year, semester FROM course_offerings
WHERE course_code IN ('V020002','V020010','V020012') ORDER BY course_code, semester;
SELECT academic_unit_id, requirement_key, requirement_value, verification_status
FROM graduation_requirements WHERE completion_type='심화전공'
ORDER BY academic_unit_id, requirement_key;
SELECT COUNT(*) AS synthetic_users FROM users WHERE synthetic=TRUE;
SELECT COUNT(*) AS orphan_offerings FROM course_offerings o
LEFT JOIN course_source_records s USING (course_code,academic_year,semester)
WHERE s.course_code IS NULL;
SELECT COLUMN_NAME FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='posts'
AND COLUMN_NAME IN ('achieved','visibility','my_role','result_url','learned')
ORDER BY COLUMN_NAME;
