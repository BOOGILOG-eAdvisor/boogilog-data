-- Align MySQL ERD numeric types with Java Integer entities.
-- Run once on the selected development database.

ALTER TABLE academic_units
    MODIFY reference_year INT NOT NULL;

ALTER TABLE course_offerings DROP FOREIGN KEY fk_02;

ALTER TABLE course_source_records
    MODIFY academic_year INT NOT NULL,
    MODIFY semester INT NOT NULL;

ALTER TABLE course_offerings
    MODIFY academic_year INT NOT NULL,
    MODIFY semester INT NOT NULL;

ALTER TABLE course_offerings ADD CONSTRAINT fk_02
    FOREIGN KEY (course_code, academic_year, semester)
    REFERENCES course_source_records (course_code, academic_year, semester);

ALTER TABLE curriculum_courses
    MODIFY recommended_year INT NOT NULL,
    MODIFY recommended_semester INT NOT NULL;

ALTER TABLE graduation_requirements
    MODIFY admission_year_from INT,
    MODIFY admission_year_to INT;

ALTER TABLE student_profiles
    MODIFY admission_year INT NOT NULL,
    MODIFY current_grade INT NOT NULL;

ALTER TABLE student_tracks
    MODIFY track_slot INT NOT NULL;

ALTER TABLE course_completions
    MODIFY academic_year INT NOT NULL,
    MODIFY semester INT NOT NULL,
    MODIFY attempt_no INT NOT NULL DEFAULT 1;

ALTER TABLE program_completions
    MODIFY academic_year INT NOT NULL,
    MODIFY semester INT NOT NULL;

ALTER TABLE roadmap_blocks
    MODIFY target_year INT NOT NULL,
    MODIFY target_semester INT NOT NULL;
