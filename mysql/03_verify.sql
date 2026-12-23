-- Run after school seed and demo_seed/boogilog_demo_seed.sql in the new database.
SELECT DATABASE() AS active_database;
SELECT COUNT(*) AS table_count FROM information_schema.tables
WHERE table_schema=DATABASE() AND table_type='BASE TABLE';
SELECT COUNT(*) AS synthetic_users FROM users WHERE synthetic=TRUE;
SELECT id, display_name, synthetic FROM users ORDER BY id;
SELECT * FROM course_offerings WHERE course_code IN ('V020012','V022003','R016014') ORDER BY course_code, semester;
SELECT COUNT(*) AS posts FROM posts;
SELECT COUNT(*) AS roadmaps FROM roadmaps;
SELECT COUNT(*) AS roadmap_blocks FROM roadmap_blocks;
SELECT COUNT(*) AS prerequisite_count FROM course_prerequisites;
